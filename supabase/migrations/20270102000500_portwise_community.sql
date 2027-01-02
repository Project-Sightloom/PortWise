-- Community, moderation and roles. Apply after the account migration, to a
-- dedicated PortWise test project only. Not applied or tested anywhere yet.
-- Clients get no table access: every read and write goes through a function.

grant usage on schema pw_private to anon;

create table pw_private.owner (
  one boolean primary key default true check (one),
  user_id uuid not null references auth.users(id) on delete restrict
);
comment on table pw_private.owner is
  'Insert the single owner by hand in the SQL editor. No function writes it.';

create table pw_private.roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in
    ('data','moderator','verifier','support','emergency')),
  expires_at timestamptz,
  granted_at timestamptz not null default now(),
  primary key (user_id, role)
);

create table pw_private.posts (
  id uuid primary key default gen_random_uuid(),
  author uuid not null references auth.users(id) on delete cascade,
  anonymous boolean not null default false,
  category text not null check (category in ('portUpdate','tip','question',
    'sharedTrip','review','price','photo','correction')),
  port text not null default '' check (char_length(port) <= 80),
  title text not null check (char_length(title) between 1 and 100),
  body text not null check (char_length(body) between 1 and 2000),
  status text not null default 'pending' check (status in
    ('pending','verified','recentlyConfirmed','outdated','disputed')),
  hidden boolean not null default false,
  created_at timestamptz not null default now()
);
create index on pw_private.posts (created_at desc) where not hidden;

create table pw_private.replies (
  id uuid primary key default gen_random_uuid(),
  post uuid not null references pw_private.posts(id) on delete cascade,
  author uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 1000),
  hidden boolean not null default false,
  created_at timestamptz not null default now()
);
create index on pw_private.replies (post, created_at);

create table pw_private.votes (
  post uuid not null references pw_private.posts(id) on delete cascade,
  voter uuid not null references auth.users(id) on delete cascade,
  primary key (post, voter)
);

create table pw_private.reports (
  post uuid not null references pw_private.posts(id) on delete cascade,
  reporter uuid not null references auth.users(id) on delete cascade,
  reason text not null check (char_length(reason) between 1 and 300),
  open boolean not null default true,
  created_at timestamptz not null default now(),
  primary key (post, reporter)
);

-- A block on a named post hides that member's named posts. A block on an
-- anonymous post hides only that post, so blocking cannot reveal who wrote it.
create table pw_private.blocks (
  blocker uuid not null references auth.users(id) on delete cascade,
  author uuid references auth.users(id) on delete cascade,
  post uuid references pw_private.posts(id) on delete cascade,
  check ((author is null) <> (post is null))
);
create index on pw_private.blocks (blocker);

create table pw_private.limits (
  kind text primary key,
  cooldown interval not null,
  daily int not null check (daily > 0)
);
insert into pw_private.limits values
  ('post', '5 minutes', 10), ('anonymous', '10 minutes', 5),
  ('reply', '1 minute', 50), ('report', '1 minute', 20),
  ('edit', '1 minute', 20);

create table pw_private.actions (
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null,
  at timestamptz not null default now()
);
create index on pw_private.actions (user_id, kind, at desc);

-- Members who may read but not post, edit or reply until the time given.
create table pw_private.restrictions (
  user_id uuid primary key references auth.users(id) on delete cascade,
  until timestamptz not null
);

create table pw_private.audit (
  id bigint generated always as identity primary key,
  actor uuid not null,
  action text not null,
  target text not null,
  at timestamptz not null default now()
);

alter table pw_private.owner enable row level security;
alter table pw_private.roles enable row level security;
alter table pw_private.posts enable row level security;
alter table pw_private.replies enable row level security;
alter table pw_private.votes enable row level security;
alter table pw_private.reports enable row level security;
alter table pw_private.blocks enable row level security;
alter table pw_private.limits enable row level security;
alter table pw_private.actions enable row level security;
alter table pw_private.restrictions enable row level security;
alter table pw_private.audit enable row level security;
revoke all on all tables in schema pw_private from public, anon, authenticated;

-- A signed-in, confirmed, unbanned member with a live session.
create function pw_private.member()
returns uuid language plpgsql stable security definer set search_path = ''
as $$
declare who uuid := auth.uid();
begin
  if who is null or not exists (
    select 1 from auth.users u
    join auth.sessions s on s.user_id = u.id
    where u.id = who and s.id = (auth.jwt()->>'session_id')::uuid
      and (s.not_after is null or s.not_after > now())
      and u.deleted_at is null and not coalesce(u.is_anonymous, false)
      and (u.banned_until is null or u.banned_until <= now())
      and u.email_confirmed_at is not null
      and pw_private.email_allowed(u.email)
  ) then
    raise insufficient_privilege using message = 'Verified account required';
  end if;
  return who;
end $$;

-- Counts one action, refusing it inside the cooldown or over the daily limit.
create function pw_private.spend(who uuid, what text)
returns void language plpgsql security definer set search_path = ''
as $$
declare rule pw_private.limits%rowtype;
begin
  -- Serialises one member's requests so parallel calls cannot slip through.
  perform pg_advisory_xact_lock(hashtextextended(who::text || what, 0));
  select * into strict rule from pw_private.limits where kind = what;
  if exists (select 1 from pw_private.actions where user_id = who
        and kind = what and at > now() - rule.cooldown)
     or (select count(*) from pw_private.actions where user_id = who
        and kind = what and at > now() - interval '1 day') >= rule.daily then
    raise exception 'Please wait' using errcode = 'PT429';
  end if;
  insert into pw_private.actions(user_id, kind) values (who, what);
end $$;

create function pw_private.name_of(who uuid)
returns text language sql stable security definer set search_path = ''
as $$ select full_name from pw_private.profiles where user_id = who $$;

-- Readable by guests. Never returns the author of an anonymous post.
create function pw_private.feed()
returns jsonb language sql stable security definer set search_path = ''
as $$
  select coalesce(jsonb_agg(row order by row->>'postedOn' desc), '[]'::jsonb)
  from (
    select jsonb_build_object(
      'id', p.id, 'category', p.category, 'port', p.port, 'title', p.title,
      'body', p.body, 'status', p.status, 'postedOn', p.created_at,
      'author', case when p.anonymous then null
                else coalesce(pw_private.name_of(p.author), '') end,
      'anonymous', p.anonymous,
      'helpful', (select count(*) from pw_private.votes v where v.post = p.id),
      'mine', coalesce(p.author = auth.uid(), false)
    ) as row
    from pw_private.posts p
    where not p.hidden and not exists (
      select 1 from pw_private.blocks b
      where b.blocker = auth.uid()
        and (b.post = p.id or (b.author = p.author and not p.anonymous)))
    order by p.created_at desc
    limit 100
  ) latest
$$;

create function pw_private.replies_to(target uuid)
returns jsonb language sql stable security definer set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
      'author', coalesce(pw_private.name_of(r.author), ''),
      'body', r.body, 'postedOn', r.created_at) order by r.created_at),
    '[]'::jsonb)
  from pw_private.replies r
  join pw_private.posts p on p.id = r.post and not p.hidden
  where r.post = target and not r.hidden and not exists (
    select 1 from pw_private.blocks b
    where b.blocker = auth.uid() and b.author = r.author)
$$;

create function pw_private.community(operation text, fields jsonb)
returns void language plpgsql security definer set search_path = ''
as $$
declare
  who uuid := pw_private.member();
  target uuid := (fields->>'post')::uuid;
  hide boolean := coalesce((fields->>'anonymous')::boolean, false);
  heading text := btrim(fields->>'title');
  words text := btrim(fields->>'body');
begin
  if not exists (select 1 from pw_private.profiles where user_id = who) then
    raise insufficient_privilege using message = 'Complete your profile first';
  end if;
  if operation in ('post', 'edit', 'reply') and exists (
      select 1 from pw_private.restrictions
      where user_id = who and until > now()) then
    raise insufficient_privilege using message = 'Posting is paused';
  end if;
  case operation
    when 'post' then
      -- Checked on every anonymous post, as eligibility can be revoked.
      if hide and not exists (select 1 from pw_private.verifications
          where user_id = who and state = 'verified') then
        raise insufficient_privilege using message = 'Verified sailors only';
      end if;
      if exists (select 1 from pw_private.posts where author = who
          and title = heading and body = words
          and created_at > now() - interval '1 day') then
        raise exception 'Duplicate post' using errcode = 'PT429';
      end if;
      perform pw_private.spend(who, 'post');
      if hide then perform pw_private.spend(who, 'anonymous'); end if;
      insert into pw_private.posts(author, anonymous, category, port, title,
          body)
        values (who, hide, fields->>'category',
          coalesce(btrim(fields->>'port'), ''), heading, words);
    when 'edit' then
      perform pw_private.spend(who, 'edit');
      -- The new text has not been checked by anyone.
      update pw_private.posts
        set title = heading, body = words, status = 'pending'
        where id = target and author = who and not hidden;
      if not found then raise insufficient_privilege; end if;
    when 'delete' then
      delete from pw_private.posts where id = target and author = who;
      if not found then raise insufficient_privilege; end if;
    when 'reply' then
      perform pw_private.spend(who, 'reply');
      insert into pw_private.replies(post, author, body)
        select p.id, who, words from pw_private.posts p
        where p.id = target and not p.hidden;
      if not found then raise exception 'Post not available'; end if;
    when 'vote' then
      insert into pw_private.votes(post, voter) values (target, who)
        on conflict do nothing;
      if not found then
        delete from pw_private.votes where post = target and voter = who;
      end if;
    when 'report' then
      perform pw_private.spend(who, 'report');
      insert into pw_private.reports(post, reporter, reason)
        values (target, who, btrim(fields->>'reason'))
        on conflict do nothing;
    when 'block' then
      insert into pw_private.blocks(blocker, author, post)
        select who,
               case when p.anonymous then null else p.author end,
               case when p.anonymous then p.id end
        from pw_private.posts p where p.id = target and p.author <> who;
    when 'unblock' then
      -- All at once: a list would show who wrote a blocked anonymous post.
      delete from pw_private.blocks where blocker = who;
    else raise insufficient_privilege using message = 'Operation denied';
  end case;
end $$;

-- The caller's current roles. Expiry is checked on every use.
create function pw_private.my_roles()
returns text[] language sql stable security definer set search_path = ''
as $$
  select case
    when exists (select 1 from pw_private.owner where user_id = auth.uid())
      then array['owner','moderator','verifier']
    else coalesce(array(select role from pw_private.roles
      where user_id = auth.uid()
        and (expires_at is null or expires_at > now())), '{}')
  end
$$;

-- Privileged actions need the role and a second sign-in factor.
create function pw_private.require_role(needed text)
returns uuid language plpgsql stable security definer set search_path = ''
as $$
declare who uuid := pw_private.member();
begin
  if not (needed = any (pw_private.my_roles()))
     or coalesce(auth.jwt()->>'aal', '') <> 'aal2' then
    raise insufficient_privilege using message = 'Not allowed';
  end if;
  return who;
end $$;

create function pw_private.admin(operation text, fields jsonb)
returns jsonb language plpgsql security definer set search_path = ''
as $$
declare
  who uuid;
  target uuid;
  days int := (fields->>'days')::int;
begin
  case operation
    when 'reports' then
      who := pw_private.require_role('moderator');
      return (select coalesce(jsonb_agg(jsonb_build_object(
          'id', p.id, 'title', p.title, 'body', p.body,
          'author', coalesce(pw_private.name_of(p.author), ''),
          'reasons', (select jsonb_agg(r.reason) from pw_private.reports r
                      where r.post = p.id and r.open))), '[]'::jsonb)
        from pw_private.posts p where exists (select 1 from pw_private.reports r
          where r.post = p.id and r.open));
    when 'hide', 'dismiss' then
      who := pw_private.require_role('moderator');
      target := (fields->>'id')::uuid;
      if operation = 'hide' then
        update pw_private.posts set hidden = true where id = target;
      end if;
      update pw_private.reports set open = false where post = target;
    when 'restrict' then
      who := pw_private.require_role('moderator');
      select author into target from pw_private.posts
        where id = (fields->>'id')::uuid;
      -- The owner and the moderators themselves cannot be stopped this way.
      if target is null or target = who
         or exists (select 1 from pw_private.owner where user_id = target)
         or exists (select 1 from pw_private.roles where user_id = target) then
        raise insufficient_privilege using message = 'Not allowed';
      end if;
      insert into pw_private.restrictions(user_id, until)
        values (target, now() + interval '7 days')
        on conflict (user_id) do update set until = excluded.until;
    when 'unrestrict' then
      who := pw_private.require_role('moderator');
      target := (fields->>'id')::uuid;
      delete from pw_private.restrictions where user_id = target;
    when 'restrictions' then
      who := pw_private.require_role('moderator');
      return (select coalesce(jsonb_agg(jsonb_build_object(
          'id', r.user_id, 'name', coalesce(pw_private.name_of(r.user_id), ''),
          'until', r.until) order by r.until), '[]'::jsonb)
        from pw_private.restrictions r where r.until > now());
    when 'status' then
      who := pw_private.require_role('moderator');
      target := (fields->>'id')::uuid;
      update pw_private.posts set status = fields->>'status' where id = target;
    when 'verifications' then
      who := pw_private.require_role('verifier');
      return (select coalesce(jsonb_agg(jsonb_build_object(
          'id', v.request_id, 'name', p.full_name, 'rank', p.rank_code,
          'state', v.state) order by v.requested_at), '[]'::jsonb)
        from pw_private.verifications v
        join pw_private.profiles p using (user_id)
        where v.state in ('pending','verified'));
    when 'decide' then
      who := pw_private.require_role('verifier');
      target := (fields->>'id')::uuid;
      -- No one reviews their own identity.
      if exists (select 1 from pw_private.verifications
          where request_id = target and user_id = who) then
        raise insufficient_privilege using message = 'Not allowed';
      end if;
      perform pw_private.decide_review(target, fields->>'decision', who::text);
    when 'roles' then
      who := pw_private.require_role('owner');
      return (select coalesce(jsonb_agg(jsonb_build_object(
          'id', r.user_id, 'email', u.email, 'role', r.role,
          'expires', r.expires_at)), '[]'::jsonb)
        from pw_private.roles r join auth.users u on u.id = r.user_id);
    when 'grant' then
      who := pw_private.require_role('owner');
      select id into target from auth.users
        where lower(email) = lower(btrim(fields->>'email'))
          and email_confirmed_at is not null and deleted_at is null;
      if target is null or target = who then
        raise exception 'No such member';
      end if;
      if days is not null and days not in (7, 30, 90) then
        raise exception 'Invalid duration';
      end if;
      insert into pw_private.roles(user_id, role, expires_at)
        values (target, fields->>'role', now() + days * interval '1 day')
        on conflict (user_id, role)
        do update set expires_at = excluded.expires_at, granted_at = now();
    when 'revoke' then
      who := pw_private.require_role('owner');
      target := (fields->>'id')::uuid;
      delete from pw_private.roles
        where user_id = target and role = fields->>'role';
    when 'audit' then
      who := pw_private.require_role('owner');
      return (select coalesce(jsonb_agg(latest.entry), '[]'::jsonb) from (
        select jsonb_build_object('action', a.action, 'target', a.target,
          'actor', coalesce(pw_private.name_of(a.actor), a.actor::text),
          'at', a.at) as entry
        from pw_private.audit a order by a.id desc limit 100) latest);
    else raise insufficient_privilege using message = 'Operation denied';
  end case;
  insert into pw_private.audit(actor, action, target)
    values (who, operation, coalesce(target::text, ''));
  return '[]'::jsonb;
end $$;

-- Public entry points. They run as the caller and only forward.
create function public.portwise_feed() returns jsonb
language sql stable security invoker set search_path = ''
as $$ select pw_private.feed() $$;

create function public.portwise_replies(post uuid) returns jsonb
language sql stable security invoker set search_path = ''
as $$ select pw_private.replies_to(post) $$;

create function public.portwise_community(operation text, fields jsonb)
returns void language sql security invoker set search_path = ''
as $$ select pw_private.community(operation, fields) $$;

create function public.portwise_roles() returns text[]
language sql stable security invoker set search_path = ''
as $$ select pw_private.my_roles() $$;

create function public.portwise_admin(operation text, fields jsonb default '{}')
returns jsonb language sql security invoker set search_path = ''
as $$ select pw_private.admin(operation, fields) $$;

revoke all on all functions in schema pw_private from public, anon;
grant execute on function pw_private.feed(), pw_private.replies_to(uuid)
  to anon, authenticated;
grant execute on function pw_private.community(text,jsonb),
  pw_private.my_roles(), pw_private.admin(text,jsonb) to authenticated;
-- The account migration's grant, restored after the blanket revoke above.
grant execute on function pw_private.email_allowed(text) to supabase_auth_admin;
grant execute on function pw_private.account(text,text,text,text)
  to authenticated;

revoke all on function public.portwise_feed(), public.portwise_replies(uuid),
  public.portwise_community(text,jsonb), public.portwise_roles(),
  public.portwise_admin(text,jsonb) from public, anon, authenticated;
grant execute on function public.portwise_feed(),
  public.portwise_replies(uuid) to anon, authenticated;
grant execute on function public.portwise_community(text,jsonb),
  public.portwise_roles(), public.portwise_admin(text,jsonb) to authenticated;

-- A member removes their own account. Their profile, posts, replies, votes,
-- reports and roles go with it through the cascades above.
create function pw_private.delete_account()
returns void language plpgsql security definer set search_path = ''
as $$
declare who uuid := pw_private.member();
begin
  delete from auth.users where id = who;
end $$;
create function public.portwise_delete_account() returns void
language sql security invoker set search_path = ''
as $$ select pw_private.delete_account() $$;
revoke all on function pw_private.delete_account(),
  public.portwise_delete_account() from public, anon, authenticated;
grant execute on function pw_private.delete_account(),
  public.portwise_delete_account() to authenticated;

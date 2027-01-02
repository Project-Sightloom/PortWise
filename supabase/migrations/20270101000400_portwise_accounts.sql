-- Source only. Apply to a dedicated PortWise test project before configuring Auth.
create schema pw_private;
revoke all on schema pw_private from public, anon, authenticated;
grant usage on schema pw_private to authenticated, supabase_auth_admin;

create table pw_private.email_domains (
  domain text primary key check (domain = lower(domain) and domain ~ '^[a-z0-9.-]+$')
);
insert into pw_private.email_domains(domain) values
  ('gmail.com'), ('yahoo.com'), ('outlook.com'), ('hotmail.com'),
  ('icloud.com'), ('proton.me'), ('protonmail.com');

create table pw_private.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null check (char_length(full_name) between 1 and 100
    and full_name !~ '[[:cntrl:]]' and full_name ~ '[[:alpha:]]'),
  kind text not null check (kind in ('visitor', 'seafarer')),
  rank_code text check (rank_code is null or (kind = 'seafarer' and
    rank_code in ('deck','engine','electrical','catering','other'))),
  last_request_at timestamptz,
  updated_at timestamptz not null default now()
);

-- One current decision per person. No identity scans or vessel details.
create table pw_private.verifications (
  user_id uuid primary key references pw_private.profiles(user_id) on delete cascade,
  request_id uuid not null unique default gen_random_uuid(),
  state text not null check (state in ('pending','verified','rejected','revoked')),
  requested_at timestamptz not null default now(),
  decided_at timestamptz,
  reviewer text
);
create index portwise_review_queue on pw_private.verifications(requested_at)
  where state = 'pending';

-- Invalidate even if a concurrent first save takes the ON CONFLICT path.
create function pw_private.reset_review()
returns trigger language plpgsql security invoker set search_path = ''
as $$
begin
  delete from pw_private.verifications where user_id = new.user_id;
  return new;
end $$;
revoke all on function pw_private.reset_review() from public, anon, authenticated;
create trigger reset_review after update of full_name, kind on pw_private.profiles
  for each row when (old.full_name is distinct from new.full_name
                     or old.kind is distinct from new.kind)
  execute function pw_private.reset_review();

alter table pw_private.email_domains enable row level security;
alter table pw_private.profiles enable row level security;
alter table pw_private.verifications enable row level security;
revoke all on all tables in schema pw_private from public, anon, authenticated;

create function pw_private.email_allowed(address text)
returns boolean language sql stable security definer set search_path = ''
as $$
  select coalesce(
    char_length(address) <= 254
    and address ~ '^[^@[:space:]]+@[A-Za-z0-9.-]+$'
    and exists (select 1 from pw_private.email_domains
      where domain = lower(split_part(address, '@', 2))),
    false
  )
$$;
revoke all on function pw_private.email_allowed(text) from public, anon, authenticated;
grant execute on function pw_private.email_allowed(text) to supabase_auth_admin;

-- Enable as the Supabase Before User Created hook. Account RPCs check again.
create function public.portwise_before_signup(event jsonb)
returns jsonb language plpgsql security invoker set search_path = ''
as $$
begin
  if not pw_private.email_allowed(event->'user'->>'email') then
    return jsonb_build_object('error', jsonb_build_object(
      'http_code', 403, 'message', 'Email provider is not supported.'));
  end if;
  return '{}'::jsonb;
end $$;
revoke all on function public.portwise_before_signup(jsonb) from public, anon, authenticated;
grant usage on schema public to supabase_auth_admin;
grant execute on function public.portwise_before_signup(jsonb) to supabase_auth_admin;

-- Only the trusted review process can call this. An obsolete request ID
-- cannot approve a replacement profile. No client role gets EXECUTE.
create function pw_private.decide_review(request uuid, decision text, actor text)
returns void language plpgsql security invoker set search_path = ''
as $$
begin
  if nullif(btrim(actor), '') is null or char_length(actor) > 120 then
    raise exception 'reviewer required';
  end if;
  update pw_private.verifications v
     set state = decision, decided_at = now(), reviewer = actor
   where v.request_id = request
     and ((v.state = 'pending' and decision in ('verified','rejected'))
       or (v.state = 'verified' and decision = 'revoked'));
  if not found then raise exception 'review no longer actionable'; end if;
end $$;
revoke all on function pw_private.decide_review(uuid,text,text) from public, anon, authenticated;

create function pw_private.account(
  operation text, display_name text, member_kind text, designation text
) returns jsonb language plpgsql security definer set search_path = ''
as $$
declare
  who uuid := auth.uid();
  profile pw_private.profiles%rowtype;
  review text;
  clean_name text := btrim(display_name);
begin
  -- Validate current server state, never editable profile metadata or a
  -- client-supplied user ID. Reject stale, banned and anonymous sessions.
  if who is null or not exists (
    select 1 from auth.users u
    join auth.sessions s on s.user_id = u.id
    where u.id = who and s.id = (auth.jwt()->>'session_id')::uuid
      and (s.not_after is null or s.not_after > now())
      and u.deleted_at is null and not coalesce(u.is_anonymous, false)
      and (u.banned_until is null or u.banned_until <= now())
      and u.email_confirmed_at is not null
      and pw_private.email_allowed(u.email)
      and exists (
        select 1 from auth.identities i
        where i.user_id = who and lower(i.identity_data->>'email') = lower(u.email)
          and (i.provider = 'email' or
            (i.provider = 'google' and i.identity_data->>'email_verified' = 'true'))
      )
  ) then
    raise insufficient_privilege using message = 'Verified account required';
  end if;

  select * into profile from pw_private.profiles where user_id = who for update;
  case operation
    when 'read' then null;
    when 'save' then
      if clean_name is null or clean_name ~ U&'[\202A-\202E\2066-\2069]'
         or member_kind is null then raise exception 'Invalid profile'; end if;
      insert into pw_private.profiles(user_id, full_name, kind, rank_code)
        values (who, clean_name, member_kind, designation)
      on conflict (user_id) do update
        set full_name = excluded.full_name, kind = excluded.kind,
            rank_code = excluded.rank_code, updated_at = now()
      returning * into profile;
    when 'request' then
      if profile.kind is distinct from 'seafarer' then
        raise insufficient_privilege using message = 'Seafarer profile required';
      end if;
      if not exists (select 1 from pw_private.verifications where user_id = who) then
        if profile.last_request_at > now() - interval '1 minute' then
          raise exception 'Please wait' using errcode = 'PT429';
        end if;
        insert into pw_private.verifications(user_id, state) values (who, 'pending');
        update pw_private.profiles set last_request_at = now() where user_id = who;
      end if;
    when 'withdraw' then
      delete from pw_private.verifications where user_id = who and state = 'pending';
    else raise insufficient_privilege using message = 'Operation denied';
  end case;

  select state into review from pw_private.verifications where user_id = who;
  return jsonb_build_object(
    'id', who, 'name', profile.full_name, 'role', profile.kind,
    'rank', profile.rank_code, 'verification', coalesce(review, 'none')
  );
end $$;
revoke all on function pw_private.account(text,text,text,text) from public, anon;
grant execute on function pw_private.account(text,text,text,text) to authenticated;

create function public.portwise_account(
  operation text, display_name text default null, member_kind text default null,
  designation text default null
) returns jsonb language sql security invoker set search_path = ''
as $$
  select pw_private.account(operation, display_name, member_kind, designation)
$$;
revoke all on function public.portwise_account(text,text,text,text) from public, anon;
grant execute on function public.portwise_account(text,text,text,text) to authenticated;

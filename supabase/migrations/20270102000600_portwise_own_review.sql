-- Marks the reviewer's own request, so the app explains it instead of
-- offering buttons that 'decide' refuses. Nothing else in the function changes.
create or replace function pw_private.admin(operation text, fields jsonb)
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
          'state', v.state, 'own', v.user_id = who)
          order by v.requested_at), '[]'::jsonb)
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

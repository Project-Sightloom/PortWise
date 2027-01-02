-- Run in a disposable database after both migrations.
begin;
do $$
begin
  if has_function_privilege('anon', 'public.portwise_community(text,jsonb)', 'EXECUTE')
     or has_function_privilege('anon', 'public.portwise_admin(text,jsonb)', 'EXECUTE')
     or not has_function_privilege('anon', 'public.portwise_feed()', 'EXECUTE')
     or has_table_privilege('authenticated', 'pw_private.posts', 'SELECT')
     or has_table_privilege('authenticated', 'pw_private.roles', 'INSERT')
     or has_table_privilege('authenticated', 'pw_private.owner', 'INSERT')
     or has_table_privilege('authenticated', 'pw_private.restrictions', 'SELECT')
     or has_function_privilege('authenticated', 'pw_private.spend(uuid,text)', 'EXECUTE')
  then raise exception 'unexpected privilege'; end if;
end $$;
set local role authenticated;
do $$
begin
  begin
    perform public.portwise_admin('grant', '{"email":"a@gmail.com","role":"moderator"}');
    raise exception 'granted without identity';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.portwise_admin('restrict', '{}');
    raise exception 'restricted without identity';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.portwise_community('post', '{"title":"x","body":"y","category":"tip"}');
    raise exception 'posted without identity';
  exception when insufficient_privilege then null;
  end;
end $$;
rollback;

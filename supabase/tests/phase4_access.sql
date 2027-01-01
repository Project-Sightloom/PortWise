-- Run in a disposable local database after applying the account migration.
begin;
do $$
begin
  if has_function_privilege('anon', 'public.portwise_account(text,text,text,text)', 'EXECUTE')
     or has_function_privilege('authenticated', 'public.portwise_before_signup(jsonb)', 'EXECUTE')
     or has_table_privilege('authenticated', 'pw_private.profiles', 'UPDATE')
     or has_table_privilege('authenticated', 'pw_private.verifications', 'SELECT')
     or has_table_privilege('authenticated', 'pw_private.verifications', 'INSERT')
     or has_table_privilege('authenticated', 'pw_private.verifications', 'UPDATE')
     or has_function_privilege('authenticated', 'pw_private.decide_review(uuid,text,text)', 'EXECUTE')
  then raise exception 'unexpected privilege'; end if;
  if not pw_private.email_allowed('test@GMAIL.COM')
     or pw_private.email_allowed('test@gmail.com.example')
     or pw_private.email_allowed('test@fake@gmail.com')
     or pw_private.email_allowed('test@yopmail.com')
     or pw_private.email_allowed(null)
  then raise exception 'domain policy failure'; end if;
end $$;
set local role authenticated;
do $$
begin
  begin
    perform public.portwise_account('request');
    raise exception 'accepted missing identity';
  exception when insufficient_privilege then null;
  end;
end $$;
rollback;

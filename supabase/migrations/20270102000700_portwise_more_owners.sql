-- Allows more than one owner. Each is still added by hand in the SQL editor:
-- no function writes this table and clients have no access to it.
alter table pw_private.owner drop constraint owner_pkey;
alter table pw_private.owner drop column one;
alter table pw_private.owner add primary key (user_id);
comment on table pw_private.owner is
  'Insert each owner by hand in the SQL editor. No function writes it.';

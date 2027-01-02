# PortWise account integration

Phase 4 source for a dedicated test project. No hosted database or provider configuration is included. For an offline walkthrough use the [debug fixture](../docs/features/auth.md). Guest launch, the local port repository and SOS require no service.

## Before connecting a test project

1. Use an isolated project you control. Review and apply [the account migration](migrations/20270101000400_portwise_accounts.sql) there. Keep `pw_private` out of exposed schemas. The app calls only `public.portwise_account` for profile operations. Run [the denial checks](tests/phase4_access.sql) in a disposable test database.
2. In Auth enable email confirmation, set a minimum password length of 12, disable anonymous sign-in and leave SMS disabled. Enable `public.portwise_before_signup` as the [Before User Created hook](https://supabase.com/docs/guides/auth/auth-hooks/before-user-created-hook). Confirm the allowlist in `pw_private.email_domains` with the owner. Signup filtering depends on the hook. Account access checks the current list again.
3. Use the [email template code](https://supabase.com/docs/guides/auth/auth-email-templates) `{{ .Token }}` in both Confirm signup and Reset password. The app expects numeric codes entered in the app. Use test inboxes controlled by the project team. Keep [Auth limits](https://supabase.com/docs/guides/auth/rate-limits) enabled. Check [SMTP restrictions](https://supabase.com/docs/guides/auth/auth-smtp) and costs before expanding delivery. No paid provider is required for the debug fixture.
4. Configure [Google OAuth](https://supabase.com/docs/guides/auth/social-login/auth-google) using the provider callback shown by the project. Store the provider secret only in Auth settings. Allow the exact mobile return URI `com.portwise.navyrix://auth/callback` and the exact HTTPS web app path on its own origin. Do not use wildcard production redirects. The client accepts a PKCE code only at the expected destination. A web or cold-start return may land on Home. Open Settings to reach the account.
5. Supply only `PORTWISE_SUPABASE_URL` and `PORTWISE_PUBLISHABLE_KEY` as Flutter compile-time defines. Use the HTTPS project origin without a trailing slash and an `sb_publishable_` key. No service key or provider secret belongs in Dart, build flags, the repository or logs. Both defines must be absent for the offline sample. A partial configuration fails closed.
6. Resolve dependencies on the owner SDK and review the lockfile and advisories before live testing. The Android release manifest now includes INTERNET for this optional path. Confirm network traffic, callback handling and the merged manifest on the target device.

## Session and review boundaries

Android uses secure storage to restore the Supabase session until sign-out or expiry. Web sessions stay in memory. Supabase manages the temporary PKCE verifier across browser redirects. Profile and review status come from the server. Only a confirmed, allowed email with a current session can access the account RPC. The current user comes from the authenticated request. The RPC accepts no client-supplied owner ID, verified flag or administrative role.

The private decision function is reserved for a future trusted review service. Use synthetic test identities only. Do not collect ID documents. Approval of real people needs an agreed verification method and reviewer controls. Before public account rollout complete the [release checklist](../docs/legal-release.md), including account deletion, the public request URL, retention, privacy review and abuse monitoring. Authentication alone does not enable community posting.

## Controlled acceptance cases

- Without a connection, open SOS from Welcome, the account screen and after a failed sign-in. Return to Home and confirm the same guest preferences.
- With separate controlled accounts, confirm signup, duplicate registration handling, denied domains including lookalikes, wrong and expired codes, recovery and Google return. Never record passwords or codes.
- Save a full name, switch between visitor and seafarer and verify the rank clears for visitors. Sign out and switch accounts. No previous name or review state may appear.
- Request twice, withdraw and try the obsolete request identifier in the controlled reviewer harness. It must not change a later request. Confirm the same result after changing the applicant name or role. Test revoked sessions and direct client attempts to update a decision.

## Community, moderation and admin

1. After the account migration, apply [the community migration](migrations/20270102000500_portwise_community.sql), then [the own-review change](migrations/20270102000600_portwise_own_review.sql) and [the more-owners change](migrations/20270102000700_portwise_more_owners.sql), and run [its denial checks](tests/phase10_access.sql) in a disposable database.
2. In Auth enable TOTP multi-factor sign-in. Every admin action requires it.
3. Create your own account in the app and complete the profile. Then, once, in the SQL editor, make yourself the owner (replace the email):

```sql
insert into pw_private.owner(user_id)
select id from auth.users where email = 'YOUR_EMAIL';
```

4. The Admin console then appears in Settings. It asks for the authenticator code, then lets you review sailors and reports and grant the moderator or verification roles.

Open before public launch: a verification method for sailors, a web page for account deletion requests (Google Play requires one), moderation contact and retention periods.

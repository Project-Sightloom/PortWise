# Backend security and abuse prevention

Approved PortWise requirements. Implementation, recovery procedures and security tests remain pending.

## Access boundaries

| Account | Allowed access |
| --- | --- |
| Guest | Browse published guides and community posts, use Explore, maps, AR, downloaded content, local trip planning, translation and SOS. |
| Registered member | Guest features plus own records, optional authorized sync, invited trips, posts, reviews and proposed corrections. |
| Verified sailor | Member features plus verified badge and optional public anonymity. Authorized moderators can trace posts for accountability. Verification gives no admin privileges. |
| Delegated admin | Only assigned queues and actions within the active scope and time window. No role management. |
| Owner (Super Admin) | Sole access to Role & Access Management, full administrative audit history, security dashboard and emergency session revocation. |

Follow [admin roles](features/admin-roles.md) for delegation periods and revocation, and [admin review](features/admin-console.md) for approval, audit and rollback. Keep role controls hidden from everyone except the owner. Enforce authorization separately on every privileged request, including after expiry or revocation. No role may read passwords, private medical cards or the personal document vault.

## Accounts and data

- Follow [authentication](features/auth.md) for trusted sign-in, email ownership and disposable-domain checks. Require authenticator-based MFA for all admins including the owner. Offer it to ordinary users. Require fresh authentication for sensitive actions. Plan and test owner recovery before enabling admin access.
- Let users review their sessions, revoke a device remotely and receive suspicious sign-in alerts. Allow privacy mode to mask sensitive on-screen details. Limit login attempts and detect duplicate or suspicious accounts.
- Apply server authorization and Supabase row-level security to exposed data. For each resource and operation, deny access unless explicitly granted. Test ownership, invitation acceptance, membership removal and admin scope. Keep privileged keys exclusively on trusted servers.
- Keep the [private vault](database.md) encrypted locally and outside backups, sync and diagnostics. Keep private location, credentials and document contents out of logs. Do not expose private expenses or ship details when publishing an itinerary.

## Abuse prevention

Use the [community limits](features/community-moderation.md) as the single source of cooldowns and daily caps. Enforce them server-side across devices, including for verified sailors. Handle duplicate submissions and simultaneous requests. Show remaining wait time. Keep private messaging disabled initially.

Filter repeated content, scams and suspicious links. Validate upload size, type and content, remove location metadata from photos before publication and restrict file access. Support reporting, blocking, temporary restrictions, suspension and appeals. Rate-limit excessive API usage. Evaluate app integrity signals as risk indicators and review false positives on supported devices.

Show the owner suspicious activity, blocked requests and alerts with minimal identifying data. Record the acting administrator, action, reason, time and outcome. Preserve a review trail without storing secrets.

**SOS must stay available** during login failures, suspension, cooldowns, integrity warnings and offline use. Preserve local emergency information and manual contact options. This exception grants no access to private data or administrative actions.

## Release checks

Test denials using separate accounts, revoked roles with existing sessions, MFA recovery, concurrent posting, unauthorized file access, metadata removal, session logout and SOS access without contacting live emergency services. Review [security tools](development-resources.md#security-for-ai-assisted-development) before running staged secret, dependency, app permission, database and privacy checks. Record scope, failures and remaining risks.

See [Supabase RLS](https://supabase.com/docs/guides/database/postgres/row-level-security), [MFA](https://supabase.com/docs/guides/auth/auth-mfa), [API keys](https://supabase.com/docs/guides/api/api-keys) and [authentication limits](https://supabase.com/docs/guides/auth/rate-limits).

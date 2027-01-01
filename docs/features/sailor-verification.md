# Sailor verification

Normal accounts can browse, post publicly, comment, vote and share itineraries. Only verified sailors can hide public identity and display verified sailor badge. Anonymous to public, accountable to authorized moderators. Evaluate CDC/seafarer identity documents and privacy-preserving alternatives before selecting verification method; minimize collection, restrict access, define retention/deletion and never expose documents publicly. Verification does not establish accuracy of posts. Separate SailorVerification, VerificationBadge and AnonymousPosting modules. Verification method and compliance unverified.

## Phase 4 boundary

The member can request review after saving a seafarer profile, see a pending decision and withdraw it. The reviewer receives no document, ship identifier or location. Saving a different name or role invalidates the current request. Rank alone carries no authority. Changing an account does not transfer a decision. A pending, declined or revoked request grants no badge or anonymity.

The [private review operation](../../supabase/migrations/20270101000400_portwise_accounts.sql) accepts a current request identifier from a trusted backend. No mobile or web account is authorised to call it. Production approval stays disabled until a method, retention rules, reviewer access and an audited approval process are agreed. The later community service must independently check current eligibility for each anonymous post.

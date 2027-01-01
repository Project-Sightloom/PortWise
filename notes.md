# PortWise development notes

## 1 January 2027 · Planning

Read this log before editing. Keep product scope in [project.md](project.md) and detailed requirements in linked docs and record decisions, completed work, test results and blockers here. Use lowercase filenames consistently.

### Completed

- [x] Reviewed the shared planning conversation and checked the repository for existing instructions and project notes.
- [x] Recorded the approved Android and website scope, package name, free access, worldwide coverage and multilingual requirements.
- [x] Verified that the committed project.md matches the intended text on main.

This update covers documentation only. No application build, backend setup, installation or production change was performed.

### Decisions

- Start with a rule-based trip planner to avoid a paid AI dependency.
- Keep ship and local time comparison inside Plan Trip; Home shows selected port local time only.
- Keep emergency information available without an account. Separate official contact verification from community suggestions.

### Proposed development checklist

- [ ] Check package availability and trademark clearance. Confirm the Android minimum version and initial languages.
- [ ] Review data licences, attribution, offline permissions, hosting limits and costs. Record selected tools, versions and security checks before installing.
- [ ] Define the port, terminal, place and emergency contact records. Include source, verification date and offline freshness.
- [ ] Build a first complete flow from port search to saved itinerary and return reminder. Use clearly labelled test data.
- [ ] Test the planner with different ship and local times, midnight crossings, last shuttles, missing schedules, insufficient time and offline restarts.
- [ ] Verify emergency numbers against official sources for each covered location. Test login-free access, denied GPS permission and no network without calling live emergency services.
- [ ] Test private sharing, access controls, community moderation, translations, screen readers and large text on Android and web.
- [ ] Review privacy, security, accessibility and store requirements before release.

### Open risks

Worldwide coverage, live prices and emergency contacts remain unverified. Free access for sailors does not guarantee zero hosting costs. No release is scheduled.

## UI and performance planning update

- [x] Created and read back nine separate planning documents linked from project.md.
- [x] Recorded curved animated dock, theme cord, original assets, compact Home, GPS-optional browsing, SOS jurisdiction separation, modular architecture, cache/search/offline and performance targets.
- [ ] Verify provider terms, cache intervals, Android compatibility, asset licenses and performance targets before implementation.
- [ ] Plan Explore screen next.

Documentation only; no code, assets, dependencies or backend changes. Search document creation succeeded despite a tool-call limit; read-back confirmed its content. Performance and live data remain untested.

## Explore planning update

- [x] Created and verified seven separate Explore and trip-flow documents.
- [x] Recorded independent modules, map pins, optional GPS, floating trip bar, efficient circular routing and active-trip stop skipping/recalculation.
- [ ] Verify routing engine, map licenses, offline routing and notification behavior before implementation.
- [ ] Plan Plan Trip screen next.

Documentation only; no code or backend changes.

## Plan Trip planning update

- [x] Created and verified Plan Trip, group trips and expenses documents.
- [x] Recorded manual/smart trip creation, private sharing, offline expense tracking and independent modules.
- [ ] Verify sharing security, routing, offline sync and expense calculations before implementation.
- [ ] Plan Community screen next.

Documentation only; no code, dependencies or backend changes.

## Community planning update

- [x] Created and verified three Community planning documents.
- [x] Restricted anonymous posting to verified sailors; recorded configurable server-side cooldowns and daily limits, independent modules and no initial private messaging.
- [ ] Verify identity method, privacy, moderation, translation/storage costs and rate-limit behavior.
- [ ] Plan Saved screen next.

Documentation only; no implementation or backend changes.

## Saved planning update

- [x] Created and verified Saved, downloads and document vault planning documents.
- [x] Recorded independent modules, bookmark/download separation, custom collections, selective offline packs and private encrypted documents.
- [x] Approved planning for all five main navigation screens recorded.
- [ ] Verify offline map licensing, download sizes, storage limits and encryption.
- [ ] Plan Settings, Help and SOS next.

Documentation only; no implementation or backend changes.

## Settings planning update

- [x] Created and verified three Settings planning documents.
- [x] Recorded appearance, dashboard customization, travel preferences, cache preservation, privacy and independent modules.
- [ ] Verify Android permissions, privacy compliance and backup security.
- [ ] Plan Help and SOS next.

Documentation only; no implementation or backend changes.

## Help planning update

- [x] Created and verified Help planning document, independent modules, offline articles and consent-based support diagnostics.
- [ ] Verify support costs, privacy and spam limits.
- [ ] Plan SOS next.

Documentation only; no implementation.

## Emergency planning update

- [x] Created and verified SOS and full text/voice translator planning documents.
- [x] Recorded actual-location jurisdiction search, manual fallback, verified contacts, private medical data and reusable translation modules.
- [ ] Verify official worldwide contacts, licensing, offline translation/voice support, privacy, encryption and safety tests.
- [ ] Plan login and onboarding next.

Documentation only; no implementation or backend changes.

## Authentication and onboarding planning update

- [x] Created and verified authentication and onboarding documents.
- [x] Recorded direct verified-provider sign-in, trusted domain allowlist, disposable email blocking, manual ownership verification security exception, guest migration and permissions.
- [x] All nine core screen plans recorded.
- [ ] Verify current auth provider capabilities, costs, allowlist edge cases, account linking and privacy compliance.
- [x] Plan branding, database, data sources, security, stack, development roadmap and testing.

Documentation only; no implementation or backend changes.

- [x] Updated onboarding with required registered full name, optional conditional seafarer rank, editable provider-name prefill and guest exception; verified documentation.

## Admin planning update

- [x] Documented approved in-app admin console, review-before-publish, audit and rollback.
- [x] Documented owner-only role management and scoped delegated access.
- [ ] Verify role enforcement, secure owner bootstrap/recovery, MFA, expiry/revocation, atomic approvals and rollback tests.
- [ ] Complete database schema and access policies.
- [x] Logo and splash artwork approved. See [assets](docs/assets.md).

Documentation only; no backend or account changes.

- [x] Recorded approved database architecture and verified documentation.
- [x] Recorded first-launch privacy/permission proposal with optional access and least-privilege alternatives.
- [ ] Verify current Android/Google Play permissions, privacy policy and legal requirements; implement and test denial paths.
- [ ] Next: free data sources and APIs.

- [x] Clarified native Android permission dialogs instead of custom access screen, including notifications; denial must not block onboarding. Platform behavior pending testing.

- [x] Approved provider strategy and automatic quota-aware failover documented.
- [ ] Verify provider licensing, commercial quotas, coverage and costs; test failover and recovery.
- [x] Stack and development resources selected for planning.

- [x] Original native Android proposal superseded by the Flutter decision below.
- [ ] Verify versions, licences, compatibility and install/test dependencies.
- [ ] Vet individual tools and memory systems before installation.

## Development resource inventory · main

- [x] Reviewed existing plans, app manifest and provider rules. Recorded the 66 approved repository references and six supporting resources in [development resources](docs/development-resources.md). Linked the inventory from project.md.
- [x] Checked Public APIs and both Android and Flutter Awesome Apps directories. Recorded provider constraints and offline interaction examples in research.md. The directory owner was unspecified, so both platforms were covered.
- [x] Kept archived entries for historical context only. The Flutter app and native Android plan differ. No framework migration, dependency installation, live API test or paid service activation.
- [x] Checked 66 unique repository rows, six supporting links and new relative targets. `git diff --cached --check` passed on a temporary GitHub-sourced docs snapshot. Read back inventory, research and project files on main. External links were not exhaustively retested.
- [ ] Before implementation, vet the exact tools needed for the first feature. Add new resources when a gap is found.

## Legal and security planning · main

- [x] Reviewed the onboarding, privacy settings and existing inventory. Added security references 67–77 for AI-assisted coding, mobile, server and supply-chain review. Selection does not enable tools.
- [x] Recorded the owner-supplied public developer identity and contact in docs/legal-release.md. Linked the first-launch and Settings requirements and distinguished contextual notices from store declarations.
- [x] Checked inventory numbering, links between the edited documents and formatting in a documentation-only snapshot.
- [ ] Confirm production data flows, retention, audience, providers and applicable law before approving final policy text. Implement and test the listed screens only when development resumes.

This update is planning only. No app, scanner, public policy site or deployment changes are included.

- [x] Cross-checked the existing About section in docs/features/privacy-settings.md. Specified the three direct legal rows, search aliases, offline guest access and back navigation in docs/features/settings.md. No extra submenu or duplicate policy text.

## Approved branding · main from 8f6b8e5

- [x] Stored the two approved source PNGs under assets/branding and assets/splash. Verified PNG decoding, dimensions and matching Git blob IDs. Recorded provenance and checksums in assets/licenses.md.
- [x] Updated docs/assets.md, docs/design-system.md and project.md to replace the branding hold and document the cinematic launch, first-run, returning and reduced-motion flows.
- [ ] Prepare adaptive launcher and store exports, separate motion layers and test launch behavior after development is authorized. No runtime changes in this update.

## Approved design and adaptive Android planning · main from 37f06fb

- [x] Recorded approved themes, colors, type and dimensions in docs/design-system.md. Calculated light accent contrast against white at about 2.16 to 1. Use dark ink on orange and retain non-color selection cues.
- [x] Reviewed Android and Play guidance. Linked docs/adaptive-layouts.md from project.md. Use window size and posture so Fold, Flip, tablet and split-screen changes preserve the active task.
- [x] Checked planning links and formatting. This update changes documentation only.
- [ ] Verify minimum OS, optional hardware, target API, native libraries and actual Play catalogue coverage before release. Run the adaptive layout test matrix once development is authorized.

## Flutter stack approved · main from f93375b

- [x] Matched the decision to the existing Flutter manifest. Continue Flutter and Dart with Supabase Auth and PostgreSQL, mobile SQLite, Android first and iOS compatibility from the start. Preserve the companion website.
- [x] Updated docs/technology-stack.md, docs/architecture.md and project.md. Added six Flutter references (78–83) in docs/development-resources.md. Retained native references for platform-specific work.
- [x] Checked documentation links, inventory numbering and diff. Planning only. No Flutter commands, code changes, dependency installs, cloud provisioning or builds.
- [ ] Next plan backend access rules for guests, members, verified sailors, admins and the owner. Confirm plugin compatibility and iOS build readiness before claiming platform support.

## AR Camera approved · main from 68c434b

- [x] Reviewed Explore, Maps, trip flow, translation, offline and privacy plans. Added docs/features/ar-camera.md and linked the existing plans. First release targets basic overlays and offline translation. Advanced tracking depends on support and validation.
- [x] Added ten candidates to docs/development-resources.md as six GitHub repositories and four pub.dev packages. No dependencies installed or cloud processing enabled.
- [x] Checked relative links, candidate IDs, document formatting and scope. No application code or Flutter commands in this update.
- [ ] Before adoption review exact SDK versions, licensing, model support, privacy and device compatibility. Test the AR acceptance cases on physical hardware when development is authorized. Backend access planning is recorded below.

## Security and modular files approved · main from 7b1eac4

- [x] Checked existing coding instructions, authentication, roles and community limits. Recorded the approved requirements in docs/security.md and linked them from project.md.
- [x] Clarified separate file ownership in docs/architecture.md for Home, AR and security. Keep shared logic centralized and follow AGENTS.md.
- [x] Checked document links and diff formatting. No implementation, Flutter commands or live backend changes.
- [ ] Define owner recovery and verify permissions, abuse controls and offline SOS when development is authorized. Notifications planning is recorded below.

## Notifications and development skills approved · main from 92ad4a0

- [x] Recorded offline trip reminders, notification controls and battery-aware background tasks in docs/features/notifications.md. Linked Settings and project.md. Reuse the planner departure time.
- [x] Added resources 90–92 and the Skills Directory review caveat in docs/development-resources.md. Checked IDs, document links, example times and diff formatting.
- [ ] Test delivery, permissions, deduplication and restart behavior on devices when development is authorized. Next plan offline downloads and conflict handling.

Planning only. No app changes, services, installs or deployments.

## Offline downloads and Smart Sync approved · main from 112c9a8

- [x] Reviewed existing Saved, download, cache and notification requirements. Extended docs/features/downloads.md with four packages, opt-in upcoming ports and recovery. Linked the shared manager from Saved and Settings.
- [x] Defined Ship Internet Mode in docs/features/data-settings.md and account-scoped sync and conflict review in docs/offline.md. Updated project.md.
- [x] Checked new links, package choices and documentation formatting. No runtime code, installations, backend changes or Flutter commands.
- [ ] Verify redistribution rights, actual storage estimates, routing support, usage accounting and interrupted or conflicting sync on devices.

## Development roadmap approved · main from 6293c43

- [x] Recorded all 12 phases, the APK handoff and release checklist in docs/roadmap.md. Linked the roadmap from project.md.
- [x] Checked phase order, documentation links and formatting. This approval covers planning only. No development, Flutter commands, builds, deployments or cloud provisioning.
- [ ] First implementation milestone after authorization is Phase 1. Check the existing Flutter baseline, plan the smallest modular changes and record the first APK and test evidence when available.

## Phase 1 implementation checkpoint

- [x] Owner authorized implementation and push before laptop testing.
- [x] Inspected existing starter and architecture. Replaced counter demo with modular local shell, SOS entry and explicit unavailable states; added widget regression test.
- [ ] Run Flutter formatting, analyze, tests and Android APK build on owner laptop. No SDK execution or device verification in this session.
- [ ] Vet dependencies and tools; existing manifest unchanged. Complete security and offline storage boundaries, localization and accessibility review before marking Phase 1 complete.
- No live services, permissions, emergency numbers or paid dependencies added. Phase 1 remains incomplete.

## Phase 1 foundation follow-up

- [x] Centralized routing; system light/dark defaults; accessible SOS target; local-only repository and storage contract with explicit unavailable result and retry; unit tests for missing and failing local reads.
- [x] No new packages, permissions, credentials, network clients or live services added. SQLite implementation and server authorization remain later-phase work; no sensitive storage is enabled.
- [ ] Dependency/tool provenance and vulnerability audit, formatting, analyzer, widget/unit tests, device accessibility and APK remain unverified. Existing dependency manifest and lock unchanged. Owner requested laptop testing only after implementation.
- [ ] Review remaining Phase 1 acceptance checks and resolve failures before completion. No claim of working APK.

## Phase 1 implementation handoff candidate

- [x] Removed unused material_ui direct dependency from manifest; lockfile deliberately left for SDK resolution on laptop. Do not treat old lockfile as audited.
- [x] Android main manifest reviewed: no requested runtime permissions; disabled cleartext traffic and application backup as conservative defaults; updated launcher label. Merged manifest still needs verification.
- [x] Added large-text SOS widget test. Reviewed current shell scope against roadmap; no live emergency actions, network clients, sensitive storage or privileged credentials introduced.
- [ ] Laptop: flutter pub get (regenerate lockfile), dart format lib test, flutter analyze, flutter test, flutter build apk --debug. Check merged permissions, offline launch, SOS, retry, large text, dark mode and adaptive devices. Commit resolved lockfile and formatting after successful checks.
- [ ] External dependency advisory and tool provenance checks remain unverified; no third-party tools installed. No SDK or APK execution performed. Phase 1 implementation candidate is not a verified phase completion.

## Phase 1 Material migration

Owner Windows verification: four tests passed, APK built, seven deprecated Material import notices. Migrated seven imports and restored original dependency constraint per official Flutter migration guide. Rerun all checks after migration; device and advisory checks pending. Lockfile resolution on laptop.

## Phase 1 owner verification checkpoint

- Source migration commit: 1f62cb63d295684fe7059118f0a90eca54b3c9c3. Owner reported dependency resolution, analyzer zero issues, 4/4 automated tests passed, debug APK built in 10.3 seconds on Windows. APK path app/build/app/outputs/flutter-apk/app-debug.apk.
- Owner reported 12/12 Android device checks passed: install/launch, unavailable state, retry, SOS, back navigation, airplane-mode launch, offline SOS, GPS disabled, dark mode, maximum font size, landscape and relaunch.
- Functional verification passed on owner's phone. Remaining: dependency advisory audit, tool provenance, merged manifest, expanded/foldable device matrix and local resolved lockfile/formatting reconciliation. No live SOS, network or sensitive storage enabled. Do not claim full security audit or release readiness.

## Phase 1 audit checkpoint — 1 January 2027

- [x] Formatting synchronized in e4366f7a892213cbce9716b4d17a00bbdad88038; owner previously reported analyzer clean, 4/4 tests and 12/12 phone checks passed.
- [x] Owner built and installed profile APK (57.2 MB); release test APK built (41.5 MB), not installed or production signed. Debug PSS 446524 KiB; profile PSS 302503 KiB. Single snapshots, not a leak or battery test.
- [x] Reviewed manifest merger reports and actual APK permission dumps: profile declares INTERNET and AndroidX internal receiver permission; release declares only internal receiver permission. Neither declares ACCESS_LOCAL_NETWORK; installed-system origin remains unverified. Main manifest backup and cleartext protections reviewed; compiled attribute values not independently checked.
- [x] OSV-Scanner 2.8.1 installed by owner via winget with verified installer hash; 32 pubspec.lock entries, zero findings. OSV Maven API queries for 49 resolved Android runtime coordinates returned zero findings and zero reported failures. Advisory coverage is limited; build-time dependencies and Flutter engine coverage not established.
- [ ] Track Gradle legacy DSL/Kotlin warnings, production signing, tool provenance and license/security review. No additional tool installed. Claude-Mem documentation confirms Apache-2.0 and local hooks/worker; Hindsight installation requires an LLM provider and PostgreSQL (embedded option available). Neither is approved for installation until exact code, permissions, costs and compatibility are vetted. Use this log meanwhile.
- Owner approved deferring comprehensive manual device, accessibility, sustained performance and battery checks to Phase 12. Retain focused automated regression and security checks during development; do not label deferred checks passed. Phase 1 functional foundation verified; release readiness not established. Next: Phase 2 design system after recording remaining tool review.

## Development tool selection — 1 January 2027

- [x] Reviewed upstream README/license documentation for Ponytail (MIT), ECC (MIT), AgentShield (MIT), Claude-Mem (Apache-2.0) and Hindsight (MIT). Existing AGENTS.md already incorporates minimal-change, TDD, review and memory workflows; reuse rather than duplicate.
- [x] Select instruction-only workflow for this connector-based environment. OSV-Scanner 2.8.1 is the only newly installed scanner with owner test evidence. No additional executable or hooks installed.
- AgentShield official source: https://github.com/affaan-m/agentshield (ecc-agentshield); local scan candidate, no auto-fix or paid Opus pipeline. ECC official channels: https://github.com/affaan-m/ECC; avoid unofficial packages. Ponytail: https://github.com/DietrichGebert/ponytail; hooks require host support.
- Claude-Mem capture includes prompts, tool inputs/outputs and paths; compression can involve external inference. Hindsight supports local llama.cpp inference, but model license, hardware and storage isolation need verification. Keep both disabled; notes.md remains shared memory. No cloud account or spending.
- Exact release source review, package dependency/advisory scans, npm/PyPI/MCP provenance and execution tests remain mandatory before any optional installation. Documentation review is not executable security clearance. No compatible persistent coding-agent installation target established in this session.
- Next: Phase 2 design system; optional tool installation is not a runtime dependency. Comprehensive manual device checks remain scheduled for Phase 12.

## Phase 2 design foundation checkpoint

- [x] Read approved design and existing Home/SOS/root/tests. Added separate palette, spacing, typography, theme and shared reading layout; wired both screens and root; added light/dark SOS regression tests.
- [x] Theme persistence and offline fonts continued in the following checkpoints.
- [ ] Run formatter, analyzer, tests and APK build on owner SDK. Runtime acceptance remains separate from implementation. Detailed manual matrix remains Phase 12.

## Phase 2 appearance persistence checkpoint

- [x] Added theme preference adapter, controller, inherited scope and accessible appearance menu. Root observes one controller; failed writes preserve previous mode; startup falls back to system after read failure or timeout. Added controller tests.
- Selected official Flutter shared_preferences 2.5.6 (BSD-3-Clause; Android SDK 24+, web supported), https://pub.dev/packages/shared_preferences. Only non-sensitive theme string stored. Exact resolved transitive audit, SDK compatibility, lockfile and runtime tests pending owner SDK. No runtime font network requests.
- [x] Superseded by the Phase 2 implementation below. GitHub base64 blob transfer supports binary assets.

## Phase 2 implementation on main (base d73797c6)

- [x] Compared the source against the design and adaptive layout specifications. Keep onboarding in Phase 3 and full navigation in Phase 6.
- [x] Bundled Manrope, Inter and IBM Plex Mono with OFL 1.1 notices. All three Git blob IDs matched the pinned upstream originals. Checked font tables for Latin text and weight ranges. Other scripts use platform fallback where needed. See assets/licenses.md.
- [x] Added shared status and reading widgets, an original vector harbour illustration, themed controls, saved-choice indicator, motion preferences, system bar styles and fold-aware layout. The compact layout keeps actions pinned and lets long headings scroll. Home distinguishes failed reads from missing local data. SOS still makes no calls.
- [x] Added generated localisation configuration and English, Hindi and Arabic resources for the current shell. English is the fallback. Use Flutter's SDK delegates and the existing intl version for UTC output. No new permission or network service.
- [x] Reviewed source and added regression cases for contrast, appearance restoration and device brightness, resize, keyboard, large text, RTL, a hinge, failed reads, retry, source, UTC and offline SOS. The 24 labels match across all three catalogues. The minimum calculated contrast among ten selected foreground/background pairs was 4.98:1. These are source checks only.
- [ ] Runtime verification deferred by owner request. No cloud execution, build, CI, Flutter tests or analyzer run. The existing lockfile predates shared_preferences. Next local dependency resolution should refresh pubspec.lock and generate the l10n source. Review the resolved packages, language rendering, keyboard and screen reader behavior on device before release. Keep the broader device matrix in Phase 12.

## Phase 3 launch and guest entry (base a89e8fd9)

- [x] Read the asset, onboarding, privacy, settings and roadmap requirements. Keep the approved masters and the existing GitHub-only workflow. No remote build, CI or app execution.
- [x] Exported five Android densities and a transparent adaptive foreground, set a navy launch window including API 31+, and replaced web and PWA branding. Registered the unchanged cinematic master in Flutter. The mark fits the adaptive safe circle in the exported asset.
- [x] Added LaunchGate with parallel preference reads, a one-shot cinematic scene and reduced-motion still. The foreground clip uses the approved master. A manual replay is available from Settings. No minimum splash delay. The full motion can be shorter at startup on fast devices.
- [x] Added separate privacy acknowledgement and terms agreement before permission education and guest entry. SOS and offline documents remain available without accepting. The optional guest language, currency and self-reported role are saved with two document versions in one local record. Settings lets guests read or search notices, update options and confirm removal of this record. No OS permission requests, account creation, network integration or deployment. Authentication belongs to Phase 4.
- [x] Added regression cases for first launch, document version changes, unavailable storage, SOS before acceptance, guest setup, return and reset. Source review covered asset references, relative imports, generated localisation target and 85 entries per language. No new package.
- [ ] Unverified by owner instruction — no cloud app execution, analyzer, build, CI, Flutter tests or device checks. Verify icon masks, motion and accessibility on the owner device later. The local guest documents dated 2027-01-01 are development copy only. Legal and translation review, region-specific eligibility and retention rules and support handling remain release work. No public policy published.

## Phase 4 accounts (base eecc3b50 on main)

- [x] Reviewed the roadmap, optional authentication, profile, privacy, verification and access requirements. Keep guest data local and SOS independent. Do not provision services, run a cloud build, execute CI or change a live project.
- [x] Prepared an unapplied SQL migration and denial cases. The authenticated RPC checks the current session, verified identity and exact approved domain. Private tables have RLS and no direct client grants. Only the trusted review path can approve a current request. Name or role changes invalidate old requests. No document collection or automatic verification.
- [x] Added account entry from Welcome and Settings, preserving local guest options. A debug-only sample profile works without credentials. Live mode uses email/password, confirmation, recovery and Google PKCE, session-only tokens and server-owned status. No sample sign-in in release or configured mode. The Home shortcut returns incomplete profiles to setup.
- [x] Updated version 2 privacy and terms notices, localised screens, Android HTTPS permission and callback handling. The optional Supabase Flutter client is pinned to 2.18.6 (MIT). Reviewed upstream API source and storage options. No SDK installation, project creation, service activation, data migration or email sent here.
- [x] Source review checked references, 150 keys in each of English, Hindi and Arabic, and client/server operation names. Added controller, profile, widget and SQL denial cases. See supabase/README.md for setup and acceptance cases.
- [ ] Runtime is unverified. Owner requested no cloud execution, builds or CI. No dependency resolution, analyzer, Flutter or SQL test run, OAuth callback, email delivery or device check. Refresh the lockfile and review transitive advisories on the owner SDK before live use. No live backend, identity proofing or approval process is enabled. Production needs approved review controls and the legal release checklist. Phase 5 remains separate.

## Cold launch splash fix (base 8b8dbf23)

- [x] The owner saw the updated icon but no cinematic launch. The registered PNG is present. The old gate could dismiss the image placeholder when preferences finished before the first decoded frame.
- [x] Added widget regression cases for a decoded 852-pixel-wide frame with fast preference restoration, both first launch and returning guest, reduced motion, early SOS and skip before restoration.
- [x] LaunchGate now waits for both local state and the single decoded scene, with tap to skip, immediate error fallback and a 6-second stall bound. Removed first-frame coupling in main and the onboarding controller. Settings replay remains independent and the wide privacy layout uses a still.
- [x] Reviewed startup references and bundled asset registration. No Android resource, account or permission changes. No cloud execution, Flutter tests, build or CI run per owner instruction. Cold launch on the owner phone remains unverified.

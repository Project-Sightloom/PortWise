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

## Initial environment audit — 1 January 2027 (base 765de33)

Goal: audit the setup only. No application code, dependency, tool, setting or remote change.

### Checklist
- [x] Global and project instructions loaded. Auto memory enabled in user settings.
- [x] Project, architecture, docs, Git state and remote inspected.
- [x] Skills, plugins, agents, hooks, MCP servers and Android tools inventoried.
- [x] Analyzer, tests, format check and dependency advisory scan run.
- [x] Added root CLAUDE.md (imports AGENTS.md) and this entry.
- [ ] Owner decisions listed under Next.

### Verified results (Windows)
- Flutter 3.50.4 stable, Dart 3.14.4, JDK 17, Android SDK (platforms up to 37.2, build-tools up to 38.0.0-rc2, NDK, emulator with one AVD). `flutter doctor`: Android and web OK; only Visual Studio missing (needed for Windows desktop, which is not a target).
- One physical Android 17 phone visible over wireless debugging. Nothing installed or launched on it.
- `flutter analyze --no-pub`: 2 info notices (`account_controller.dart:12` initializing formal, `arrival_scene.dart:1` unnecessary import). No errors or warnings.
- `flutter test --no-pub`: 33 passed, 1 FAILED.
- `dart format` check: 39 of 70 files would change (nothing written).
- OSV-Scanner 2.8.1 on the current local `app/pubspec.lock`: 94 packages, no known issues. Dart lockfile only; Gradle/Android dependencies not rescanned.
- Pattern search of tracked files for common key formats: no matches (limited check, not a full secret scan).
- Not run: APK build, web build, device or emulator test, SQL tests.

### Open bug
- `test/features/home/presentation/home_screen_test.dart` fails with `LocaleDataException` from `port_panel.dart:36` (`DateFormat`). The test supplies only `AppLocalizations.delegate`, while the app supplies `AppLocalizations.localizationsDelegates`. Likely a test setup defect (inference, not yet proven by a fix or device check).

### Architecture as found
- Feature-first Flutter app: `app/` (root, router), `core/`, `features/{account,emergency,home,legal,onboarding,settings}`, `shared/widgets`; English, Hindi, Arabic.
- State uses Flutter controllers; no third-party state library. `shared_preferences` 2.5.6 and `supabase_flutter` 2.18.6.
- Main manifest requests INTERNET; backup and cleartext traffic disabled. Release build still signs with the debug key.
- Home port data is an empty local store. Phases 5–12 not started. No live backend.

### Git and GitHub
- `main` level with `origin/main` (github.com/Project-Sightloom/PortWise). Repository is publicly readable (anonymous access succeeded).
- `gh` not logged in and Git Credential Manager listed no GitHub account, so push access is unverified.
- Pre-existing uncommitted changes, left untouched: `app/pubspec.lock` (resolved new packages), `app/.metadata` and `app/analysis_options.yaml` (Windows platform added), untracked `.idea/` and `app/windows/`.
- No root `.gitignore`, no CI workflows, no project Git hooks.

### Tool registry (user level, not part of the repo)
- Plugin claude-mem 18.4.0, enabled, installed 1 January 2027. Hooks on session start, prompts, every tool use and stop; provider `claude` (model haiku), so it uses model quota. Onboarding still pending. Cloud Sync is paid ($12/month after trial): not activated. This conflicts with the earlier "keep memory hooks disabled" decision; owner to decide.
- Hook `rtk hook claude` (rtk 0.44.2) on Bash commands.
- MCP: claude-mem search and `rea` (reverse engineering, run through npx) connected; `context7` needs authentication.
- Many Google Cloud, Vercel and other skills and about 270 agent files; most are unrelated to PortWise. Useful ones: android-cli, adaptive, edge-to-edge, r8-analyzer, code-review, security-review.
- Settings worth reviewing: `skipDangerousModePermissionPrompt` and `skipAutoPermissionPrompt` are on; allow list includes `Bash(./scripts/install.sh *)`.
- Not installed: Ponytail, ECC plugin, AgentShield, Hindsight.

### Tooling gaps and free-first plan (nothing installed)
1. Gitleaks (MIT, local): secret scan before commits. Recommended.
2. `adb`, `emulator`, `sdkmanager` are not on PATH (present inside the Android SDK). Optional PATH addition; Flutter already finds them.
3. Context7 sign-in (free tier, limits apply) for current library docs.
4. Supabase CLI plus Docker, only when Phase 4/5 SQL tests are due. Check disk/RAM and licences first; Docker Desktop has its own licence terms.
5. GitHub sign-in (`gh auth login`) before any push.
6. Skip Ponytail, ECC, AgentShield and Hindsight for now; AGENTS.md already covers their workflows.

### Next
1. Owner: keep or disable claude-mem; keep the repository public or make it private.
2. Fix the failing Home test, then formatting (separate commits).
3. Review and commit or discard the lockfile and Windows-platform changes.
4. Update stale "planning stage" wording in project.md, docs/architecture.md and the Supabase line in AGENTS.md.

## claude-mem disabled for Claude Code — 1 January 2027

- [x] Owner asked to turn it off. Ran `claude plugin disable claude-mem@thedotmack --scope user` and stopped its background worker. Recorded data was not deleted. Supersedes the "enabled" entry in the audit above.
- To turn it back on: `claude plugin enable claude-mem@thedotmack`.
- [x] The audit missed that Codex also had claude-mem. Owner asked to turn it off there too: disabled the remaining plugin entry and removed its 9 hooks from Codex user settings; the RTK hook stays. Backups sit beside both files with the suffix .before-claude-mem-off.bak. Restart Codex; not tested inside Codex.

## Environment setup follow-up — 1 January 2027

Supersedes the audit lines on GitHub sign-in and Context7.

- [x] Auto memory enabled; index and one memory file present.
- [x] claude-mem: disabled in Claude Code and Codex, no worker or port listener, no files written after it was stopped. One claude-mem MCP process from an earlier session was still running, so the desktop app has not been fully restarted.
- [x] RTK 0.44.2: hook rewrites `git status` to `rtk git status` for Bash commands (PowerShell is not covered). `rtk gain`: 53 commands, 2.2K tokens saved (14.6%), machine-wide.
- [x] GitHub CLI signed in (ADMIN on the repository). Repository is PUBLIC. Git itself uses Credential Manager with no stored GitHub account; a push was not tested.
- [x] Ponytail, ECC, AgentShield: not installed. Not needed; AGENTS.md covers their workflows.
- [x] MCP: context7 and `rea` connected. `rea` runs through npx and is unrelated to app development.
- [x] Secret pattern scan (repository files including untracked, 115 commits of history, main Claude/Codex/claude-mem/git/npm configs): no matches. Pattern check only; credential stores were not opened.
- Unreviewed global npm agent tools exist (including omniroute and n8n); not used by PortWise.

### Still open
- [ ] Owner: fully quit and reopen the Claude desktop app.
- [ ] Owner: keep the repository public or make it private.
- [ ] Optional installs, awaiting approval: `winget install --id Gitleaks.Gitleaks -e` (8.30.1, MIT, recommended). Supabase CLI only when SQL tests are due. `gh auth setup-git` so Git reuses the CLI sign-in.

## Gitleaks installed — 1 January 2027

- [x] Owner approved. Installed Gitleaks 8.30.1 (MIT, https://github.com/gitleaks/gitleaks) with winget; installer hash verified. Remove with `winget uninstall --id Gitleaks.Gitleaks`.
- [x] `gitleaks git . --redact`: 115 commits, no leaks.
- [x] `gitleaks dir . --redact`: 82 findings, all in git-ignored build and browser-cache folders (`app/.dart_tool`, `app/build`). Likely library and browser data (not inspected). None can be committed without forcing.
- Before a commit, after staging named files: `gitleaks git --staged --redact`. No automatic hook added.

## Setup summary — 1 January 2027 (current state)

- Gitleaks 8.30.1: history (115 commits) clean; folder scan 82 findings, all in git-ignored files.
- Git sign-in: ran `gh auth setup-git` (user Git config; backup `.gitconfig.before-gh-setup.bak` if a file existed). Read access and `git push --dry-run` succeeded; nothing pushed. Repository is PUBLIC.
- Ponytail and ECC: not installed. Covered by AGENTS.md plus `/code-review`, `/simplify`, `/security-review` and the planner agent. Gaps: no Flutter-specific or TDD/debugging skill, no CI. None blocks setup.
- MCP: context7 and rea connected in Claude Code; also configured in Codex (not tested there). claude-mem disabled.
- RTK: Claude hook rewrite verified; Codex hook present, untested. Savings 2.3K tokens (14.7%) machine-wide, 2.1K (21.2%) in this project; RTK's own estimate.
- Open: owner decision on repository visibility.

## Skills and productivity setup — 1 January 2027

- [x] Installed 14 project skills (13 third-party pinned copies, 1 project checklist); no hooks. Details and reasons for skips: [docs/TOOLS.md](docs/TOOLS.md). RTK hook rewrite rechecked.
- [x] Gitleaks findings: 82, all in git-ignored files. 54 are one Google-style key in the Chrome test profile's request log (appears to be Chrome's own; not in tracked source). 15 are "private key" header text inside compiled library code with no key body. 13 are browser-internal values in the test profile (judged from context). No project credential identified. Nothing deleted.
- [x] Drafted shorter instructions in `.claude/proposals/shorter-instructions.md` (local only). Not applied.
- [ ] Owner: approve or reject the proposal; decide repository visibility; decide whether to commit `.claude/skills/`, `docs/TOOLS.md`, `CLAUDE.md` and these notes.

## Skill gap review — 1 January 2027

- Nothing installed. Recommended two custom project skills (awaiting approval): `money-accuracy` and `portwise-ui`. No official Flutter money or performance skill found; `zakariaf/flutter-skills` money skill (MIT, 88 stars) is a useful reference only. `edge-to-edge` and `adaptive` target Jetpack Compose, not Flutter. No chart requirement found in the docs checked.
- [x] Owner approved: created `money-accuracy` and `portwise-ui` in `.claude/skills/`. Checked names, descriptions and referenced paths; not yet tried on a real task. Supersedes "awaiting approval" above.

## Shorter instructions applied — 1 January 2027

- [x] Backups (outside the repo) in the user's `.claude/backups/instructions-2027-01-01/`: global CLAUDE.md, context7 rule, AGENTS.md, TOOLS.md.
- [x] Global CLAUDE.md 17,063 → 6,399 characters; context7 rule (1,750) moved into the backup folder; AGENTS.md 9,442 → 7,785 (tool table moved to docs/TOOLS.md). Total 28,255 → 14,184, about 3,500 tokens per session (estimate at 4 characters per token). Supersedes the proposal file.
- [x] Fresh CLI session startup listed all 16 project skills, a memory path, context7 and rea connected, no claude-mem. RTK hook rewrite works.
- [ ] Not verified: a fresh session answering from the new instructions (standalone CLI sign-in expired). Check in a new app session.
- [ ] Open: repository visibility; commit or not; restart the desktop app.

## Final environment audit — 1 January 2027 (verified inventory)

Skill details, sources and commits: [docs/TOOLS.md](docs/TOOLS.md). Full name list (local, not committed): `.claude/audit/inventory.md`.

| Item | Status | Verdict |
| --- | --- | --- |
| 16 PortWise skills | Discoverable; not yet used on a task | keep |
| flutter-add-integration-test | Partial: no `integration_test` dev dependency, no Dart MCP | keep |
| flutter-fix-layout-issues, dart-run-static-analysis | Mention Dart MCP (not configured); CLI works | keep |
| systematic-debugging | Two upstream helper scripts deliberately not copied | keep |
| 133 global, 15 synced skills; 270 agents | Installed, mostly untested and unrelated | optional; review later |
| find-skills, skill-creator | Used this session | keep |
| agent-browser | Skill present, CLI not installed (partial) | optional |
| rea 'list_adb_devices' | Failed: adb not on PATH (set `REA_ADB_PATH`) | optional |
| context7 MCP | Live query succeeded | keep |
| claude-mem 18.4.0 | Disabled; data kept (6.6 MB); old search process still running | restart app |
| Codex native memory | Enabled in Codex config | owner decide |
| Hindsight, Ponytail/ECC plugins, Dart MCP, GitHub/Supabase MCP, CI | Not installed | Dart MCP recommended |
| mobile-agent-testers (pierridotite, MIT, 99c4ecb) | Not installed. CI emulators only, no physical phones; needs model credentials as GitHub secrets | optional, later |
| agentmemory (rohitg00, Apache-2.0, ece58c7, npm 0.9.41) | Not installed | do not add now |

- Shorter instructions were already applied earlier today (this audit changed nothing). Rules no longer stated explicitly: prefer CLI over an equivalent MCP server; visual regression testing; GitHub Actions/CI; release signing; backup and recovery; battery profiling. Owner decide whether to restore.
- Skill gaps: `money-accuracy` has no independent-verification step and no return-to-ship time calculations; `portwise-ui` has no chart guidance (no chart requirement found).
- RTK 0.44.2 measured on three commands (raw→filtered characters): git status 575→180, git diff 4627→4217, git log -5 1077→588.
- This log is about 43 KB; summarise older entries at some point (do not delete).
- [x] Owner approved: restored the six dropped rules to the global instructions (previous copy in the same backup folder). Supersedes the "no longer stated" line above.

## Runtime verification and Home test fix — 1 January 2027

- [x] **Restart requirement completed.** A new session loaded the global CLAUDE.md, project CLAUDE.md and AGENTS.md (InstructionsLoaded probe, temporary settings only); auto memory on; 16/16 skills listed; RTK hook rewrites; claude-mem plugin not registered, no port listener, no data written since 20:06. Supersedes earlier restart items.
- Note: one claude-mem search (not hook) process remains under a session started at 19:58, before the plugin was disabled; it ends with that session.
- [x] Fixed the Home screen test: it supplied only `AppLocalizations.delegate`, so date formatting was uninitialised. It now uses `AppLocalizations.localizationsDelegates`, as the app does. Closes the "Open bug" above.
- `flutter test`: 34/34 passed. `flutter analyze`: the same 2 info notices. Format check of the edited file: clean. Not run: Chrome tests, APK build, device test. Nothing committed.

## Test fix review and debug build — 1 January 2027

- [x] Review: assertions unchanged; only the test setup changed, to the delegate list `app.dart` uses. The test and `DateFormat` arrived together in a89e8fd, so it was broken from the start, not outdated. A temporary en/hi/ar check of the success state passed 3/3 (file removed).
- [x] `dart analyze`: 2 info notices. `flutter test`: 34/34. `flutter build apk --debug`: succeeded, about 210 MB at `app/build/app/outputs/flutter-apk/app-debug.apk`. Not installed or run on a device. No tracked files changed by the build.
- Open: no permanent Hindi/Arabic success-state test; app still uses an empty port store, so that date path does not run in the app yet; formatting drift and debug-key release signing remain.

## Toolchain finalisation — 1 January 2027

- [x] Added permanent Hindi/Arabic port panel tests (closes the open item above). `flutter test`: 36/36. `flutter analyze`: 2 info notices.
- [x] Integration testing: added dev dependency `integration_test` (Flutter 3.50.4 SDK, BSD-3-Clause; lockfile gained flutter_driver, fuchsia_remote_debug_protocol, process 5.0.6, sync_http 0.3.2, webdriver 3.2.0; no existing version changed). `app/integration_test/sos_launch_test.dart` passed 1/1 on a temporary read-only emulator, since stopped. Run: `flutter test integration_test -d <emulator-id>`. Always name the emulator so it does not use a phone.
- [x] CI prepared, not pushed, never run on GitHub: `.github/workflows/ci.yml` (history secret scan with checksum-pinned Gitleaks 8.30.1, analyze, test, debug APK; read-only token; actions/checkout v7.0.1 and actions/setup-java v6.3.0, both MIT, pinned by commit; Flutter cloned from the official tag). No format gate until existing drift is fixed. No integration tests in CI.
- Pushing it needs `gh auth refresh -s workflow` and Git using that sign-in. Commit `pubspec.yaml` and `pubspec.lock` together with it.
- Ponytail (`ponytail`, `ponytail-review`, `ponytail-audit`) and ECC (`flutter-dart-code-review`, `accessibility`): no essential component missing; nothing added.
- mobile-agent-testers 0.3.1: not installed. Flutter-compatible, but runs only on GitHub runners from a separate repo with model credentials as secrets, and each run uses paid or subscription model usage.
- Agent memory (agentmemory): not activated; no demonstrated benefit over native memory plus this file, and it adds hooks and a server.
- Open: the owner referred to "token-efficient build and testing rules provided above" for the global CLAUDE.md, but no such text was received. Global file unchanged.
- Modular file rule already stated in AGENTS.md and the global CLAUDE.md; no automated check.
- [x] Global CLAUDE.md: token-efficient build and testing rules merged into one section (the earlier appended section was found already in the file; the "text not received" item above is closed). Backup: global-CLAUDE.before-token-rules.md. No app code changed, no build.

## Phase 2 component styles and layout tests — 1 January 2027

- [x] Owner: repository stays public for the competition. Supersedes earlier "public or private" open items.
- [x] Added `app/lib/core/theme/app_component_themes.dart` (inputs/dropdown fields, outlined buttons, dialogs, snack bars), wired in `app_theme.dart`. Input and button edges use the secondary text colour for 3:1 contrast; the approved border colour stays on cards and disabled edges.
- Checkboxes keep Material defaults (approved primary colour already applies). Dropdown popup corners are not themeable globally and are unchanged.
- [x] New tests: `test/core/theme/component_theme_test.dart`; Home columns at 599/600/1280, Flip horizontal hinge, Arabic + Ocean Night + large text in `test/shared/adaptive_layout_test.dart`.
- Results: style tests failed before the code, passed after. Full suite 45/45 before two focus-border tests were added; style file then 8/8. Analyze: same 2 info notices. New files formatted; `app_theme.dart` was already unformatted at HEAD and was left so.
- Full Home design (dock, pull cord, greeting, port clock) remains Phase 6.
- [ ] Next: on-screen check of both themes, large text and edge-to-edge on a narrow and a wide emulator window (makes a debug build; ask first). Nothing committed.

## Phase 2 on-screen check — 1 January 2027 (temporary read-only emulator, debug build)

- [x] Seen: privacy, optional access, welcome (light); Home in light, dark, large text (2x), Arabic + large text, wide 1280dp window (light and dark); Settings, saved message, reset dialog. No clipping or overflow seen; SOS stayed visible.
- [x] Found and fixed: dialog/snack bar styles lost line height (test added first). Full suite 49/49; analyze: same 2 info notices. Dialog rechecked; snack bar fix not re-seen on screen.
- Minor, not fixed: "Legal" heading touches the search box in Settings; Optional access intro uses heading-sized text.
- Not checked: Flip/Fold on a device or foldable emulator, three-button navigation, landscape phone, Hindi, screen reader, physical phone. Broad matrix stays in Phase 12.
- [ ] Next: owner review of screenshots, then decide on commit and the two minor items. Nothing committed.

## Phase 2 layout fixes — 1 January 2027

- [x] Supersedes the two "Minor, not fixed" items above. Settings: added the 12dp section gap token between the "Legal" heading and search (the gap was missing; 0dp measured). Optional access: intro now uses body text (`bodyLarge`) instead of the section heading style. No new shared widget: existing tokens covered both.
- [x] Regression tests first (both failed, then passed): `app/test/features/settings/presentation/layout_regression_test.dart`. Targeted run (new file, onboarding, shared) 17/17; analyze: same 2 info notices. Full suite and APK not rerun; last full run 49/49 before these fixes. The two fixes have not been seen on screen.
- [ ] Device checks pending: the two fixes, snack bar line spacing, Hindi, landscape phone, three-button navigation, keyboard open, screen reader, owner's physical phone. Fold/Flip device matrix stays in Phase 12.
- [ ] Next Phase 2 task: one closing emulator pass (the fixes, Hindi, landscape, three-button navigation, keyboard open) on a fresh debug APK, then hand that APK to the owner for a phone check and mark Phase 2 complete if it passes.
- Repository stays public. Nothing committed or pushed.

## Phase 3 status review — 1 January 2027

- [x] Owner: defer the remaining Phase 2 checks and proceed. Phase 2 is not marked verified; the closing emulator and phone checks stay open, and the full suite has not run since the two layout fixes.
- [x] Compared `docs/features/onboarding.md`, `docs/assets.md` and `docs/legal-release.md` with the code (source reading only). Phase 3 flow is already built: splash, icon, privacy and terms with summary, SOS bypass, permission education, welcome, guest preferences, reduced motion, replay. No missing Phase 3 build item found. No permissions are requested because no shipped feature needs one.
- [ ] Phase 3 open: cold launch, returning launch, icon mask and reduced motion on a device; legal and translation review, age eligibility and retention before release.
- Observed, unchanged: `docs/assets.md` says not to draw static artwork in code, but `harbour_heading.dart` paints the Home illustration. Owner to decide.
- Next (owner choice): Phase 4 live test backend (needs an owner-created Supabase project), or Phase 6 Home and dock using labelled sample data.

## Splash check — 1 January 2027 (emulator recording, existing debug APK, no code change)

- Confirmed not edge to edge: navy borders on all four sides. Cause: `splash_screen.dart` wraps the art in `SafeArea`; `port_arrival.dart` uses `BoxFit.contain` at a fixed 852:1846 ratio.
- Animation runs (about 1.8 s) but reads as a fade-in: camera zoom is 3 to 4 percent, the ship only scales and never travels, glints are faint. Real ship movement needs layered art (scene without ship plus ship cutout) or a rendered clip; one flat still cannot provide it.
- Also seen: the large system splash icon jumps to a smaller logo before the art appears.
- [ ] Next: fix full-screen layout; owner chooses the animation route.

## Phase 6 Home, dock and pull cord - 1 January 2027 (not committed)

- [x] Splash: layered-art preview made and rejected by owner. Owner is making a video; splash full-screen fix still open.
- [x] Home: greeting from phone time, port-local clock, refresh of saved data (no online sync exists), logo header, SOS, theme, settings. Help page not built.
- [x] Sample port "Kochi (sample)" only in debug builds, labelled as not real (`sample_port_local_store.dart`).
- [x] Dock (`features/shell/`): five tabs, moving notch and circle; other tabs say not available yet. Back returns to Home.
- [x] Pull cord (`shared/widgets/theme_cord.dart`): 48 px pull toggles light/dark; tap menu kept.
- Tests: 65/65 passed; analyze shows the 2 older info notices. Debug APK built.
- Emulator seen: Home light and dark, sample clock, cord pull, theme kept after restart, Explore tab, dock.
- [ ] Open: dock jump and cord spring not seen in motion; phone, Hindi, Arabic, landscape, tablet, Fold/Flip on device. Dock does not yet avoid a vertical hinge. Dock labels stop growing at 1.3x text. "Good night" wording as a greeting: owner to confirm.

## Video splash and ship's wheel - 1 January 2027 (not built, not tested, not committed)

- Owner instruction: no build and no test until they say so.
- [x] Splash plays the owner's 3 s video full screen (`arrival_video.dart`), first frame as the still; rotating ship's wheel below "by NAVYRIX" (`helm_spinner.dart`). System bars hidden during splash. Tap skip and SOS kept. Reduced motion or playback failure shows the still.
- [x] Removed `arrival_scene.dart`, `vessel_clip.dart`, `water_glints.dart`. Added `video_player` 2.14.1.
- [ ] Unverified: compile, analyze, tests, device playback, wheel position. Splash tests may need updating.
- [ ] Risk: video is 2796 px tall; some low-end phones may not decode it. A 1080 x 2340 export is safer.
- [ ] Owner: record which tool made the video and confirm its terms allow app use.

## Help button - 1 January 2027 (analyze only; not built, not tested; pushed as 1881450)

- [x] Help icon on Home opens `features/help/`: searchable offline articles in en/hi/ar, developer contact, SOS.
- [ ] Later (needs backend): bug reports, suggestions, support history, service status, tutorials (`docs/features/help.md`).
- [x] Correction: the dock already avoids fold hinges, because `app/app_viewport.dart` keeps the whole app in one pane. Not checked on a foldable.
- `flutter analyze`: only one older info notice.

## Phase 7 Explore, first part - 1 January 2027 (analyze only; not built, not tested; committed and pushed as 1881450)

- [x] Previous work committed locally as 68ff8e9 (not pushed). AGENTS.md, app/.metadata, app/windows and editor folders left out.
- [x] Explore: search, categories, free-only filter, place details, My Trip picks kept across tabs (not across restarts). Sample places are invented, labelled, debug builds only.
- [ ] Map view: needs owner choice of map provider. Radius, price steps, sort, AR, photos, hours and reviews not built.
- [ ] No tests written for Explore (owner: no testing for now).

## Phase 7 map - 1 January 2027 (analyze only; not built, not tested; pushed as 1881450)

- [x] Map screen from Explore (OpenStreetMap), sample pins at made-up positions, pin summary, add to trip, details. Privacy text added in en/hi/ar.
- [ ] Unverified on any device. Legal review: privacy text changed but notice version not raised, so existing users are not asked again.
- [ ] Before release: consider a switchable tile provider; public OpenStreetMap servers give no guarantee.

## Map plan - owner idea, 1 January 2027 (not built)

- [ ] When trip planning exists: open the map on the trip's port area and stop panning/zooming far outside it.
- flutter_map 8.4.0 already caches viewed tiles on Android (app cache folder, 1 GB default limit; consider a smaller one). The phone may clear it.
- Expired tiles are re-checked online and are not shown without internet, so this is not a real offline map. OpenStreetMap forbids pre-downloading areas; true offline needs another source (e.g. Protomaps).

## Map around the user - 1 January 2027 (analyze only; not built, not tested)

- [x] Owner decision: OpenStreetMap, map held to 100 miles around the user's location (mapRadiusMiles). Replaces the port-area idea above for now.
- [x] Location asked when the map opens; refused or unavailable keeps the old view of the places.
- [ ] No tests for the area calculation or location states (owner: no testing for now). Play data safety form must list approximate location before release.

## Phase 7 completion - 1 January 2027 (analyze only; not built, not tested, committed and pushed)

- [x] Categories, budget/distance/visit-time filters with custom values, open now or at a time, travel mode, recommended, checked recently, offline, saved only; sort nearest/cheapest/popular.
- [x] Place details: price, hours, travel estimates, pickup, link, reviews, source; save, copy to share, show on map, suggest correction (shows developer contact).
- [x] My Trip and Saved kept on the device.
- Connect real data by passing a PlaceLoader to ExploreScreen (data/place_loader.dart). Sample places are invented.
- [ ] Not built: real photos (none licensed), AR camera (roadmap Phase 9), gate/start selection, port/city directory beyond place data. No tests written (owner: no testing for now).

## Phase 8 trip planner and expenses - 2 January 2027 (analyze only; not built, not tested, committed and pushed)

- [x] Plan tab: setup (ship position from GPS or map tap, all aboard, ship time, buffer, travel mode, budget, companions), rule-based suggestions, up to 8 stops ordered by earliest safe return; unsafe plans cannot start.
- [x] Active trip: visited, skip, add back, add stop, pause, return to ship, recalculate, change mode, end to history (last 20). Saved on the device in trip/data/trip_store.dart.
- [x] Expenses: whole minor units, equal or custom split, balances and budget per currency. No exchange rates, so currencies are never added together.
- Decision: leg times are estimates (straight line x 1.3, slow fixed speeds, in trip/domain/travel_estimate.dart) and labelled as such. Owner to replace when real routing exists.
- Tests written in test/features/trip/ but NOT run (owner: no testing for now). main_shell_test not re-run.
- [ ] Not built: trip notification (Phase 11), road routing and route line on map, several saved drafts or upcoming trips, solo/group and interest choices as separate settings (suggestions ignore interests in the UI), currency conversion.
- [ ] Legal/translation review: new Hindi and Arabic text unchecked. Trip data and companion names are stored on the phone; privacy text not yet updated.

## Phase 9 AR camera, translation and sensors - 2 January 2027 (analyze only; not built, not tested, committed and pushed)

- [x] Translator (`features/translate/`): 29 languages, detect, swap, download models (Wi-Fi unless allowed), read aloud, copy. Opened from Explore.
- [x] Scan a sign or menu: one photo, Latin or Devanagari script, photo deleted after reading, text reviewed before translating.
- [x] AR camera (`features/ar/`): photography warning, nearby labels, pin with turn arrow, radius, list fallback; no arrows without a reliable compass or accurate position. Android only for arrows.
- Decision: no return-to-gate arrow, because no verified gate data exists (`docs/features/ar-camera.md`). No ARCore.
- Change: ACCESS_FINE_LOCATION added (AR needs it); Android may now offer precise location on the map too. Privacy text added in en/hi/ar; notice version not raised.
- Tests written in test/features/ar/ but NOT run. Native dependencies never built.
- [ ] Not built: voice input, two-way conversation, translation history, emergency phrases (none verified), model removal screen, menu price conversion, radar, torch, zoom, Chinese/Japanese/Korean/Arabic sign reading.
- [ ] Before release: check the release APK size and permissions, Google attribution design, Play data safety form (camera, precise location, ML Kit metrics). Release build still uses the debug signing key.

## Phase 10 first part: Community and Saved - 2 January 2027 (analyze only; not built, not tested, not committed)

- [x] Community tab: feed through a PostLoader (empty until a server exists), search, categories, verification status, save post, drafts kept on the device. Sample posts only in debug builds, labelled.
- [x] Saved tab: saved places and posts, search, collections, past trips. Placeholder screen removed; all five tabs are real.
- Decision: no local imitation of posting, replies, votes, reports, anonymity, rate limits or admin roles. The server must enforce them.
- Tests written in test/features/community/ and saved/, main_shell_test updated; NOT run (owner: no testing for now).
- [ ] Next: SQL for posts, moderation, rate limits and owner-only roles (row-level security), then posting and the admin console. Needs an owner-created Supabase test project to apply and test.
- [ ] Not built: downloads and storage usage (Phase 11), bookmark backup, post translation, shared-trip copy.

## Phase 10 server and admin, Phase 11, release setup - 2 January 2027 (analyze only; not built, not tested, not committed)
- Owner order: write all code first, then create and connect Supabase.
- Added: `20270102000500_portwise_community.sql` (posts, replies, votes, reports, blocks, rate limits, owner/moderator/verifier roles with expiry and TOTP, audit, account deletion) and `phase10_access.sql`. SQL never run.
- Client: `core/server/`, community server + post screen, publish from drafts, `features/admin/`, delete account, SOS location/contacts/medical card/guides, return reminders, privacy and terms sections (notice version not raised; nothing released yet).
- Release: signing reads untracked `app/android/key.properties` (storeFile, storePassword, keyAlias, keyPassword); without it release is unsigned, never debug-signed. Core library desugaring on.
- Not built: port download packages, Ship Internet Mode, Smart Sync (no real port data or packages to download); admin data/corrections queues; appeals, restrictions, comment voting, photo upload.
- Unverified: all of the above on device; SQL (incl. delete from auth.users); Hindi/Arabic text; Android build with new plugins; emergency screen tests with secure storage; osv-scanner and gitleaks not run on this change.

## Audit of Phases 2-11 and fixes - 2 January 2027 (analyze only; not built, not tested, not committed)
- Result: 2, 3, 7, 8, 9 coded for their core; 4 and 10 coded but need Supabase; 5 mostly not coded (weather, marine, currency, provider failover: owner postponed); 6 and 11 partly.
- Added: port list and choice (`features/ports/`, 74 ports, codes checked against UN/LOCODE, offline time with daylight saving via `core/time/zone_offset.dart`), Home trip and spending card (`ActiveTripScope`), own places on the map for trips, interest filter for suggestions, show-large and remove-language in Translate, open official website, edit own post, post port field, unblock everyone, 7-day posting stop and its list, admin history, delete all device data, retry for unreadable storage, six help articles.
- Fixed: route search now stops hopeless orders early (same result); reminders and "leave by" count the longer journey back (`leave_by.dart`); skipped stops cannot be restored past 8; notification icon and translated channel name; server `audit` operation had an ambiguous `target` column; permission text no longer mentions voice or contacts access.
- Tests written, not run: `test/features/ports/port_test.dart`, two in `route_planner_test.dart`.
- Still not built: weather/currency/marine, verified places and ports, photos, route line on the map, road routing, draft trips, voice input, translation history, phrases, menu price conversion, photo upload, comment voting, appeals, admin data queues, port downloads, Ship Internet Mode, Smart Sync, quiet hours, embassy/emergency numbers (need verified data), Home card reorder.
- Unverified: everything above on a device; SQL never run; Hindi/Arabic text needs a native reader; gitleaks and osv-scanner not run on the uncommitted changes.

## Phase 5 weather, sea and currency — 2 January 2027 (base 257af0b)

- **Goal and progress:** coded with free keyless services only; no Supabase needed. Home shows weather and money for the chosen port, with a forecast/sea screen, a two-way converter and weather for the trip in progress.
- **Decisions:** `core/data/live_data.dart` owns saving, age, failover, pauses after bad answers and shared requests. Forecast: Open-Meteo, then MET Norway. Sea: Open-Meteo only, no free worldwide backup found. Rates: Frankfurter, then ExchangeRate-API. Weather is reused for 35 minutes and rates for 6 hours. Old answers are labelled. Rates stay decimal text and round once, half up. Trips send the nearest listed port's position, or the ship area to 0.1 degree.
- **Ports:** 155 (was 74). Names and positions from github.com/tayljordan/ports (MIT, NGA World Port Index 2019), added only where UN/LOCODE has the port. Its depths, tides and sizes are NOT used: depths grow as ports get smaller and one mean tide is 90 m. Do not import them.
- **Moved:** `trip/domain/money.dart` to `core/money/money.dart`; `explore/data/website.dart` to `core/net/website.dart`.
- **Verification:** `flutter analyze --no-pub` shows only the old account_controller info. Each of the five endpoints was called once from a script and returned the expected fields and every currency. Tests written in `test/core/live_data_test.dart`, `test/features/weather`, `test/features/currency`, `port_test.dart` but NOT run (owner's instruction). No build, no device or browser check. Hindi and Arabic not reviewed by a native reader.
- **Risks:** Open-Meteo's free terms end if ads or subscriptions are added. MET Norway asks for contact details in the User-Agent; only the app ID is sent. Limits apply per user address, with no uptime promise.
- **Remaining:** tides, official weather alerts, verified gate/terminal/local-rule details; shared server cache and provider monitoring after Supabase.
- **Next:** owner approval to run tests and a debug build. Committed with Phases 10 and 11 on the owner's request before any of them were tested.

## Supabase connection - started 2 January 2027

- Fixed before first use: `reset_review` in the account migration was quoted with `$` instead of `$$`, so the migration could not run. The fixed SQL now runs on the hosted project.
- Plan: free project in Mumbai, both migrations through the official Supabase CLI 3.8.0 (MIT, run with npx), denial checks, then Google sign-in. No password or secret is pasted into chat or the repository.
- Email codes need custom SMTP: free projects created after 3 June 2026 cannot edit email templates with the built-in sender, and it mails only team members.
- Done: hosted project PortWise (Mumbai, free). Both migrations applied; phase4 and phase10 denial checks passed; 14 private tables all with row-level security; outside calls reach only the public feed.
- Done: sign-in settings in `supabase/config.toml` pushed (12-character passwords, app return address, email-provider hook, no anonymous sign-in).
- App values are in `app/supabase.local.json` (ignored by Git). Run with `flutter run --dart-define-from-file=supabase.local.json`.
- The Supabase MCP server was not added: read-only, and the CLI does the same work.
- Next: owner creates the Google OAuth client and enters it in Supabase; then owner row, admin second factor, and a device test. Email codes wait for SMTP.
- Google provider enabled by the owner; Google accepts the return address. No real sign-in yet, so the client secret is unproven.

## First test run and device build of Phases 5, 10 and 11 - 2 January 2027

- Bugs found by the tests and fixed: `route_planner.dart` inferred `List<dynamic>`, which the analyzer accepted and the compiler refused; Home had no main button, and Retry did not reread the saved port, when that port could not be read.
- Build fix: `compileSdk = 37` (flutter_local_notifications and core-ktx need it). minSdk and targetSdk unchanged.
- Verification: 112 tests passed; analyze shows only the old account_controller info; debug arm64 APK built with the Supabase values, installed over the old build on an Android 17 phone and opened on Home with no Flutter error in the log.
- READ_EXTERNAL_STORAGE (implied by the camera plugin) removed; absent from the second build installed on the phone.
- Not checked on the device: sign-in, weather and currency screens, community, admin, SOS dialling, reminders, translation. No release build.
- Watch: flutter_tts still applies the old Kotlin plugin, which future Flutter versions will refuse.
- Google sign-in and profile save work on the phone against the live project. The single account was made the owner.
- Owner reports that the admin page opened on the phone after the authenticator step.
- Owner saw "You are not allowed to do that" in the admin console. Replayed with the owner's live second-factor session: all five lists load. The only verification request is the owner's own, and `decide` refuses self-review by design, so tapping Approve or Reject there is the likely trigger. The page wrongly offers those buttons. Owner chose a note on the row. Migration `20270102000600_portwise_own_review.sql` (applied live) adds `own` to each row; the app shows `adminOwnRequest` (en/hi/ar) instead of buttons. Self-approval is still refused. 116 tests passed, phase10 access test passed, new build installed and opened; the note itself not yet seen on the phone.
- Owner asked for a second owner account. Migration `20270102000700_portwise_more_owners.sql` applied live. Owner rows are added by hand; account details stay out of Git.
- Next: try weather, currency, community and reminders on the phone.

## Shore leave interface, SOS and session restoration · 2 January 2027 · base 7bccaf5
- [x] Compared the references with the screens. Found debug fixtures, disabled session persistence, zero card margins and missing emergency directory. Work on a separate branch. No production changes.
- [x] Restore sessions privately, keep admin verification and hide fixtures.
- [x] Bundle sourced numbers and implement local siren without calling anyone.
- [x] Update Home, Explore, shared controls, trip forms, community, settings and admin. Review real data coverage.
- [x] Check trip cutoff and source labels. Estimate from port reference point, never a gate. A one-second overrun fails the buffer. Group close pins by touch area. Keep past user records, including mixed or expense-bearing trips. Preserve demo-only trips with no expenses off-screen.
- [x] Verify Android channel compilation and initial narrow layouts. Test the populated guide and return from admin separately from live services.
- [x] Reuse the port picker for a personal upcoming ports list on Home. No invented schedule or terminal notices. The current port stays unchanged when adding a future stop.
- [x] Flutter regression suite passed 128/128 after the final directory additions. Flutter analysis reported no issues. Formatting passed for all 68 changed Dart files and git diff checks passed. Layout tests include 320 logical pixels at 160% text in English, Hindi and Arabic, keyboard SOS, resize and fold checks. Inspected phone-sized light and dark test renders with network content unavailable.
- Home and Explore use the owner's harbour image, shared light and dark layouts, a shared selected port and its local time. Saved now renders local places independently of community posts. Home does not invent a terminal name, gate closure, upcoming vessel calls or place photos. Live services can still be unavailable. Map tiles require internet.
- Directory checks covered 155 ports in 44 countries or territories. There are 1,384 GeoNames entries with CC BY credit. These are nearby points, not an official terminal access guide. The directory has at least one service in 231 countries or territories, including separate regions for Iraq. All 155 listed ports have police, ambulance and fire entries through their country. No fallback number is guessed. See assets/licenses/Directory.txt and the in-app source links.
- SOS checks used fake calls and an Android channel test double. Suggestions use the current mobile network. Confirm location manually near borders and at sea. The app does not place a call or transmit a distress message. Siren uses the selected audio output and current media volume. Tap again to stop. The Android activity also releases audio on pause.
- Secure storage tests used mock storage. Old builds did not retain the Android session, so one new login may be needed. Staff still have an authenticator challenge on opening the console. No production accounts, database migrations, release or CI run were needed.
- Build limitation. The Flutter Android bundle stopped at build_hooks because the Android SDK is absent. Both Kotlin files compiled independently against the Flutter embedding and Android API classes with a local Kotlin compiler. No new app packages. Reused the Flutter SDK and restored dependency archives verified against the project's lockfile hashes.
- [ ] Physical device sign-in, force stop and reopen, sign-out, admin challenge and community posting with the configured backend. Verify the siren on speaker and headphones, interruption and muting, roaming and offline selection. Check the dialler without placing emergency calls, map tiles, live weather, rates and the release build.

## Publication 150 offline directory · 2 January 2027 · fix/portwise-shore-leave
- [x] Checked the supplied UpdatedPub150.csv and NGA field definitions. Found 3,809 records, 109 columns, missing and inconsistent location codes and three repeated WPI numbers. Preserve distinct terminals and existing device keys.
- [x] Generate the directory and source credit. Verify country, identity and time handling separately from facilities.
- [x] Connect search, port details, map, saved ports and emergency country lookup. Keep unknown fields explicit.
- [x] Verified a byte-identical reimport. The 3,809 rows represent 3,808 WPI sites in 194 country or territory codes, including 55 in India. Preserved all 155 old keys and 1,384 nearby places. One separate legacy Shanghai area remains. A WPI site is not necessarily a passenger terminal. 30 time zones are unavailable. See docs/data-providers.md for provenance, refresh steps and limitations.
- [x] Fixed an exact code search collision with a longer port name, kept the map centre independent of the ship fix and restored two-decimal weather queries after adopting more precise coordinates. Initial test failures reproduced all three. No new app dependencies. The temporary test browser is recorded in docs/TOOLS.md.
- [x] 132 Flutter tests passed, including saved terminals, SOS lookup and 320-pixel layouts at 160% text in English, Hindi and Arabic. Analysis passed, all 22 changed Dart files formatted, staged diff and credential pattern checks clean. The full formatter also flagged 20 unrelated unchanged files. No bulk edits. Android SDK and physical-device checks still unavailable.
- [x] Added independent government sources for ten WPI sites across American Samoa, Christmas Island, The Gambia, Guinea and Syria. The Guinean agency lists accident numbers while UK guidance cautions that service may be unavailable. The app explains this limitation in all three languages. Emergency sources and links are in docs/data-providers.md.
- [x] Verified all 55 Indian sites map to the three service labels. Among WPI sites, 3,728 have all three entries, 52 have some and 28 have none (KP 10, AQ 8, CD 3, GS 3, UM 3, IO 1). The count refers to directory entries, not guaranteed availability. A missing line stays unavailable. No real emergency calls.
- [x] Final local run after SOS changes passed 133 tests and Flutter analysis. All 23 changed Dart files passed formatting. Six directory tests passed in Chrome. The broader browser widget run stalled on the first saved-terminal test and was stopped. That test passed in the standard Flutter suite. The Android debug build reported no Android SDK. No paid services, release or database changes.
- [x] Confirmed the remote development branch still points to the previous starting commit and the first import commit has the expected parent and identical file tree. Keep this work on fix/portwise-shore-leave.
- [ ] Before any public release check the source snapshot against the current NGA download and redistribution terms. Check the browser widget suite, permissions, offline UI, dialler and siren on a configured Android device. Confirm local service availability and times with the terminal.

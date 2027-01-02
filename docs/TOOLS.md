# Development tools

## Offline directory checks on 2 January 2027

- Python standard library only for the [Publication 150 importer](data-providers.md). The app receives a generated directory. No runtime importer, paid data service, new permission or app package.
- The local Chromium launcher had no browser binary. For web tests only, extracted Google [Chrome for Testing](https://github.com/GoogleChromeLabs/chrome-for-testing) headless shell 159.0.8154.112 from the stable Linux x64 manifest outside the project. Matched the object checksum and checked the bundled Chromium licence. Used with an isolated browser profile for localhost tests. Free, with no personal account or extension. Discard the temporary test directory after the session.

Verified 1 January 2027. Development aids only; none ships in the app.

## Project skills (`.claude/skills/`)

Plain instruction files (third-party ones copied from the pinned commit); no plugins, hooks or scripts. Third-party folders include their licence. To remove one, delete its folder. To update, review the upstream change first.

| Skills | Source @ commit | Licence | Covers |
| --- | --- | --- | --- |
| flutter-apply-architecture-best-practices, flutter-build-responsive-layout, flutter-fix-layout-issues, flutter-add-widget-test, flutter-add-integration-test | [flutter/skills](https://github.com/flutter/skills) @ 4525385 | BSD-3-Clause | Architecture, responsive UI, tests |
| dart-run-static-analysis | [dart-lang/skills](https://github.com/dart-lang/skills) @ f8b0bb9 | BSD-3-Clause | Analysis |
| ponytail, ponytail-review, ponytail-audit | [Ponytail](https://github.com/DietrichGebert/ponytail) @ c018488 | MIT | Smallest change, review, audit |
| flutter-dart-code-review, accessibility | [ECC](https://github.com/affaan-m/ECC) @ d2ea884 | MIT | Review, performance, accessibility |
| systematic-debugging, test-driven-development | [Superpowers](https://github.com/obra/superpowers) @ 522986d | MIT | Debugging, TDD |
| android-security-check | This project, based on [OWASP MASVS](https://mas.owasp.org/MASVS/) categories | Project | Android security checklist |
| money-accuracy | This project | Project | Exact amounts, rates and splits |
| portwise-ui | This project | Project | Design system and screen states |

Project rules in `AGENTS.md` override any skill. In particular: no second state-management library, no new package just because a skill suggests it, and review `git diff` after `dart fix --apply`.

Known limits: some Flutter skills mention Dart/Flutter MCP tools that are not configured, so use the CLI. Only `.md` files were copied, so references to upstream scripts or sibling skills may not resolve. Skills were reviewed by metadata, pattern and hidden-character checks; only parts of the longer ones were read.

## Skipped

- Ponytail and ECC plugin installers, hooks, agents and memory: redundant and could conflict with RTK.
- ECC `tdd-workflow`: centred on JavaScript tooling. `dart-flutter-patterns`: pushes extra packages. `android-clean-architecture`: Kotlin.
- ECC security and planning workflows: built-in `/security-review` and planner cover them.
- Community MASVS skill packs: small, unreviewed projects.

## Command-line tools

| Tool | Version | Licence | Purpose |
| --- | --- | --- | --- |
| Gitleaks | 8.30.1 | MIT | Secret scan: `gitleaks git --staged --redact` |
| OSV-Scanner | 2.8.1 | Apache-2.0 | Dependency advisories |
| RTK | 0.44.2 | Not checked | Shortens Bash output through a user hook |

Connected MCP servers: Context7 (library docs; free limits apply). claude-mem is disabled by owner decision.

## Evaluated sources (moved from AGENTS.md)

Background only; where it differs from the sections above, the sections above are current.

| Source | Use and limits |
| --- | --- |
| [Ponytail](https://github.com/DietrichGebert/ponytail) · MIT | Question unnecessary code. Review changes and audit related paths for hidden duplication, failure modes and missing tests. |
| [ECC](https://github.com/affaan-m/ECC) · MIT | Select planner, TDD guide, code reviewer and security reviewer as needed. Review hooks and scanner scope before enabling. |
| [Superpowers](https://github.com/obra/superpowers) · MIT | Choose a focused debugging or verification skill when needed. Avoid overlapping workflows. |
| [Context7](https://github.com/upstash/context7) · MIT repository | Retrieve targeted library documentation and confirm it upstream. Never send private code in queries. Check service limits. |
| [Context Mode](https://github.com/mksglu/context-mode) | Reference for controlling large outputs. Restricted licence. Exclude from default installation. |
| [claude-mem](https://github.com/thedotmack/claude-mem) · Apache-2.0 repository | Optional local session recall. Check editor support, capture scope, deletion and model costs before recording anything. |
| [Hindsight](https://github.com/hindsightai/hindsight) · MIT repository | Optional shared recall. Prefer isolated local storage and a local model such as Ollama. Hosted inference may require a provider key and incur charges. |

## App dependency added 1 January 2027

- video_player 2.14.1 (pub.dev, Flutter team, BSD-3-Clause): plays the bundled splash video. Free, no account, no network use for bundled files. Brings video_player_android 2.13.1, video_player_web 2.4.0, video_player_avfoundation 2.12.6. Remove with `flutter pub remove video_player`.
- flutter_map 8.4.0 (BSD-3-Clause) and latlong2 0.10.1 (Apache-2.0), added 1 January 2027: show OpenStreetMap tiles in Explore. Free, no account or key. Tile use follows operations.osmfoundation.org/policies/tiles (app id sent as User-Agent, visible credit, no offline download; best-effort service, no guarantee). Remove with `flutter pub remove flutter_map latlong2`.
- geolocator 14.2.0 (MIT, Baseflow), added 1 January 2027: approximate location to centre the map. Free. Android uses Google Play services location when present. Permission: ACCESS_COARSE_LOCATION only; position is not stored or sent. Remove with `flutter pub remove geolocator` and delete the manifest permission.

## App dependencies added 2 January 2027 (Phase 9)

Versions, licences and publishers checked on pub.dev that day. Not yet built or run. Remove with `flutter pub remove <name>` and delete the matching manifest entries.

- camera 0.12.2 (flutter.dev, BSD-3-Clause): sign scanning and AR preview. Permission CAMERA; the plugin's audio and storage permissions are removed in the manifest.
- sensors_plus 7.1.1 (fluttercommunity.dev, BSD-3-Clause): compass heading for AR arrows. No permission.
- google_mlkit_translation, google_mlkit_text_recognition, google_mlkit_language_id 1.0.3 (flutter-ml.dev, MIT community wrappers): on-device translation, OCR and language detection, plus `com.google.mlkit:text-recognition-devanagari:16.0.1`. Free, no key. Google's ML Kit terms apply: translations must show Google attribution, and the SDK may send usage metrics. They add to APK size (not measured). minSdk 21.
- flutter_tts 4.2.5 (eyedeadevelopment.com, MIT): read aloud with the phone's voices. No permission.

## App dependencies added 2 January 2027 (Phase 11)

Licences and publishers read from the pub.dev score API on 2 January 2027. All free. Vulnerability scan not yet rerun on the new lockfile. Remove by deleting the line in `app/pubspec.yaml` and its callers.

| Package | Version | Licence | Publisher | Purpose and data access |
| --- | --- | --- | --- | --- |
| flutter_local_notifications | 23.2.0 | BSD-3-Clause | dexterx.dev | Return reminders. Notification permission, restart receiver |
| timezone | 0.11.2 | BSD-2-Clause | tools.dart.dev | Required by the reminder scheduler |
| flutter_secure_storage | 11.2.0 | BSD-3-Clause | steenbakker.dev | Encrypted contacts and medical card on the phone |
| url_launcher | 6.3.3 or later | BSD-3-Clause | flutter.dev | Opens the dialler |
| com.android.tools:desugar_jdk_libs | 2.1.4 | GPL-2.0 with Classpath Exception | Google | Build-time Java support the reminder plugin needs |

## Online data and dependency added 2 January 2027 (Phase 5)

All free, without an account or key. Terms read that day. Nothing about the user is added to requests; each service sees the internet address.

- http 1.7.0 (dart.dev, BSD-3-Clause): HTTPS requests; it was already present indirectly. Vulnerability scan not rerun. Remove with `flutter pub remove http` after removing `core/net/fetch_json.dart`.
- Open-Meteo forecast and marine: CC BY 4.0, credit link shown. Free only without ads or subscriptions; under 10,000 calls a day.
- MET Norway Locationforecast 2.0 (backup): CC BY 4.0, credit link shown, app ID sent as User-Agent.
- Frankfurter v2 (central bank reference rates) and ExchangeRate-API open endpoint (backup, credit link required).
- github.com/tayljordan/ports v2.0.0 (MIT): port names and positions only. Notice bundled in `app/assets/licenses/WorldPortData.txt`.

- Supabase CLI 3.8.0 (github.com/supabase/cli, MIT), run with `npx supabase@3.8.0`, 2 January 2027: applies migrations and sign-in settings. Free. Login token kept by the CLI on the laptop; revoke it in the Supabase account settings.

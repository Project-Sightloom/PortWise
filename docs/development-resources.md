# PortWise development resources

The inventory contains 92 repository references (1–92), four AR package references (AR1–AR4) and six supporting resources. Use this list when planning, building and reviewing each feature. Add new entries when a specific gap appears. Keep the original IDs stable.

## How to use the list

- Select the smallest useful set for each task. Compare overlapping tools and reuse platform capabilities first. A listing alone does not authorize installation, data sharing, paid services or reuse of assets.
- The [approved stack](technology-stack.md) uses the existing Flutter app. Keep Kotlin and Compose entries as Android-specific references. Use the Flutter choices below for shared application work.
- Before adoption check the exact release, source, permissions, hooks, maintenance, vulnerabilities, commercial licence and attribution. Skip unlicensed or unsuitable tools. Record the decision, version, cost, data access and removal steps in [notes](../notes.md). Keep private project data out of external tools.
- Use original branding and illustrations. Review Home with real port names, denied location, cached data and no active trip. Keep SOS reachable. Test rapid dock switching, partial cord release, reduced motion, large text and RTL. Compare the approved screen with device captures before accepting a new screenshot baseline.
- For new providers and app examples, consult [research](../research.md) and [provider rules](data-providers.md). Append future tools with their purpose and review status.

## Engineering and memory

| ID | GitHub source | Intended use |
| --- | --- | --- |
| 1 | [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) | Avoid duplicate code and unnecessary dependencies |
| 2 | [affaan-m/ECC](https://github.com/affaan-m/ECC) | Planning, tests and security review |
| 3 | [thedotmack/claude-mem](https://github.com/thedotmack/claude-mem) | Optional local recall after privacy review |
| 4 | [vectorize-io/hindsight](https://github.com/vectorize-io/hindsight) | Optional self-hosted recall after model cost review |
| 5 | [upstash/context7](https://github.com/upstash/context7) | Look up library docs, then verify upstream |
| 6 | [android/skills](https://github.com/android/skills) | Android platform workflows |
| 7 | [GuillemRoca/agent-skills-android](https://github.com/GuillemRoca/agent-skills-android) | Android accessibility and release checklists |
| 8 | [mflib/android-agent-skills](https://github.com/mflib/android-agent-skills) | Compare Android workflows for gaps |

## Design and review

| ID | GitHub source | Intended use |
| --- | --- | --- |
| 9 | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | Critique hierarchy and remove generic visual patterns |
| 10 | [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | Explore typography and spacing options |
| 11 | [google-labs-code/design.md](https://github.com/google-labs-code/design.md) | Record approved design choices and reasoning |
| 12 | [google-labs-code/stitch-skills](https://github.com/google-labs-code/stitch-skills) | Evaluate mockup workflows before sharing any data |
| 13 | [RubenGlez/mobile-design](https://github.com/RubenGlez/mobile-design) | Review one-handed use, gestures and localization |
| 14 | [orbitextechlab/taste-mobile-app-skill](https://github.com/orbitextechlab/taste-mobile-app-skill) | Compare screen composition approaches |
| 15 | [charliesbot/android-design](https://github.com/charliesbot/android-design) | Study Android design conventions |
| 16 | [yschimke/skills](https://github.com/yschimke/skills) | Compose preview and design review |
| 17 | [yschimke/compose-ai-tools](https://github.com/yschimke/compose-ai-tools) | Compose rendering tools |
| 18 | [lukas-hinterleitner/visual-app-skills](https://github.com/lukas-hinterleitner/visual-app-skills) | Compare emulator captures with approved mockups |
| 19 | [Huc91/pixel-perfect-skill](https://github.com/Huc91/pixel-perfect-skill) | Study visual comparison methods |
| 20 | [figma/mcp-server-guide](https://github.com/figma/mcp-server-guide) | Reference for optional design handoff |
| 21 | [hamen/compose_skill](https://github.com/hamen/compose_skill) | Audit Compose state and layout |
| 22 | [santimattius/performance-compose-skills](https://github.com/santimattius/performance-compose-skills) | Review Compose rendering performance |

## Components and motion

| ID | GitHub source | Intended use |
| --- | --- | --- |
| 23 | [exyte/AndroidAnimatedNavigationBar](https://github.com/exyte/AndroidAnimatedNavigationBar) | Study bouncing dock indicator movement |
| 24 | [canopas/compose-animations-examples](https://github.com/canopas/compose-animations-examples) | Study spring return for the theme cord |
| 25 | [airbnb/lottie-android](https://github.com/airbnb/lottie-android) | Evaluate playback of original animations |
| 26 | [lucide-icons/lucide](https://github.com/lucide-icons/lucide) | Candidate utility icons with licence notices |
| 27 | [material-foundation/material-color-utilities](https://github.com/material-foundation/material-color-utilities) | Check theme palettes and contrast |
| 28 | [airbnb/Showkase](https://github.com/airbnb/Showkase) | Browse Compose component variants |
| 29 | [android/compose-samples](https://github.com/android/compose-samples) | Study custom theme and navigation patterns |
| 30 | [android/adaptive-apps-samples](https://github.com/android/adaptive-apps-samples) | Test foldable and tablet layouts |
| 31 | [material-components/material-components-android](https://github.com/material-components/material-components-android) | Legacy Android Views reference only |

## Architecture and performance

| ID | GitHub source | Intended use |
| --- | --- | --- |
| 32 | [android/nowinandroid](https://github.com/android/nowinandroid) | Modular offline data flow |
| 33 | [android/architecture-samples](https://github.com/android/architecture-samples) | Separate UI state from data access |
| 34 | [android/nav3-recipes](https://github.com/android/nav3-recipes) | Preserve tab state and trip sheet navigation |
| 35 | [android/platform-samples](https://github.com/android/platform-samples) | Platform integration examples |
| 36 | [android/socialite](https://github.com/android/socialite) | Community and messaging patterns |
| 37 | [cashapp/molecule](https://github.com/cashapp/molecule) | Compare state handling if a concrete gap appears |
| 38 | [slackhq/compose-lints](https://github.com/slackhq/compose-lints) | Compose code checks |
| 39 | [AndroidPoet/compose-guard](https://github.com/AndroidPoet/compose-guard) | Compare rules before adding another checker |
| 40 | [android/performance-samples](https://github.com/android/performance-samples) | Benchmark startup and dropped frames |

## Maps and offline use

| ID | GitHub source | Intended use |
| --- | --- | --- |
| 41 | [maplibre/maplibre-compose](https://github.com/maplibre/maplibre-compose) | Compose integration candidate |
| 42 | [maplibre/maplibre-native](https://github.com/maplibre/maplibre-native) | Evaluate Android rendering separately from tile rights |
| 43 | [organicmaps/organicmaps](https://github.com/organicmaps/organicmaps) | Study offline downloads and route interactions |

## Testing

| ID | GitHub source | Intended use |
| --- | --- | --- |
| 44 | [takahirom/roborazzi](https://github.com/takahirom/roborazzi) | Compare approved Android screenshots |
| 45 | [cashapp/paparazzi](https://github.com/cashapp/paparazzi) | Alternative JVM screenshot renderer |
| 46 | [mobile-dev-inc/Maestro](https://github.com/mobile-dev-inc/Maestro) | Exercise port search through offline trip restart |
| 47 | [mobile-next/mobile-mcp](https://github.com/mobile-next/mobile-mcp) | Optional automation on an isolated test emulator |
| 48 | [appium/appium-inspector](https://github.com/appium/appium-inspector) | Inspect controls when automation fails |
| 49 | [google/Accessibility-Test-Framework-for-Android](https://github.com/google/Accessibility-Test-Framework-for-Android) | Detect accessibility problems alongside manual TalkBack tests |
| 50 | [sergio-sastre/ComposablePreviewScanner](https://github.com/sergio-sastre/ComposablePreviewScanner) | Discover previews, check existing test integration first |
| 51 | [google/android-emulator-container-scripts](https://github.com/google/android-emulator-container-scripts) | Evaluate isolated emulator infrastructure |

## Typography

| ID | GitHub source | Intended use |
| --- | --- | --- |
| 52 | [google/fonts](https://github.com/google/fonts) | Locate fonts and verify each family licence |
| 53 | [googlefonts/roboto-flex](https://github.com/googlefonts/roboto-flex) | Test variable type at compact sizes |
| 54 | [notofonts/devanagari](https://github.com/notofonts/devanagari) | Check Hindi labels and clipping |
| 55 | [notofonts/arabic](https://github.com/notofonts/arabic) | Check Arabic shaping and right-to-left layouts |
| 56 | [googlefonts/opensans](https://github.com/googlefonts/opensans) | Compare readability at large text sizes |

## Product references

| ID | GitHub source | Intended use |
| --- | --- | --- |
| 57 | [Automattic/pocket-casts-android](https://github.com/Automattic/pocket-casts-android) | Study persistent controls across screens |
| 58 | [FossifyOrg/Calendar](https://github.com/FossifyOrg/Calendar) | Study date selection and calendar navigation |

## Historical references only — excluded from installation

| ID | GitHub source | Intended use |
| --- | --- | --- |
| 59 | [android/animation-samples](https://github.com/android/animation-samples) | Animation archive |
| 60 | [mikepenz/compose-buddy](https://github.com/mikepenz/compose-buddy) | Preview tooling archive |
| 61 | [chrisbanes/tivi](https://github.com/chrisbanes/tivi) | App architecture archive |
| 62 | [material-foundation/material-theme-builder](https://github.com/material-foundation/material-theme-builder) | Theme tooling archive |
| 63 | [mozilla-mobile/firefox-android](https://github.com/mozilla-mobile/firefox-android) | Older Android app archive |
| 64 | [google/modernstorage](https://github.com/google/modernstorage) | Storage archive |
| 65 | [googlefonts/noto-fonts](https://github.com/googlefonts/noto-fonts) | Legacy font collection |
| 66 | [googlefonts/atkinson-hyperlegible-next](https://github.com/googlefonts/atkinson-hyperlegible-next) | Archived type project |

## Security for AI-assisted development

Use these as defensive review candidates for PortWise. Start with human review of generated changes. Never give an agent production credentials, run an unreviewed hook or upload a private build to a public scanner. Apply the adoption checks above to every tool.

| ID | GitHub source | Intended use |
| --- | --- | --- |
| 67 | [OWASP/secure-agent-playbook](https://github.com/OWASP/secure-agent-playbook) | Review the scope and permissions of agent skills. Use security guidance during planning and review. |
| 68 | [OWASP/CheatSheetSeries](https://github.com/OWASP/CheatSheetSeries) | Use the [AI coding checklist](https://github.com/OWASP/CheatSheetSeries/blob/master/cheatsheets/Secure_Coding_with_AI_Cheat_Sheet.md) to verify generated dependencies, input handling and authorization. |
| 69 | [raroque/vibe-security-skill](https://github.com/raroque/vibe-security-skill) | Community checklist only. Review generated backend rules and accidental exposure of secrets. Confirm findings against official guidance. |
| 70 | [OWASP/masvs](https://github.com/OWASP/masvs) | Define mobile requirements for local documents, identity, networking and privacy. |
| 71 | [OWASP/mastg](https://github.com/OWASP/mastg) | Map those requirements to authorized tests of our own builds using synthetic data. |
| 72 | [gitleaks/gitleaks](https://github.com/gitleaks/gitleaks) | Check staged changes for secrets with redacted output. |
| 73 | [google/osv-scanner](https://github.com/google/osv-scanner) | Check supported lockfiles against known advisories. Record coverage gaps. |
| 74 | [ossf/scorecard](https://github.com/ossf/scorecard) | Review upstream maintenance and supply-chain practices alongside manual checks. |
| 75 | [zizmorcore/zizmor](https://github.com/zizmorcore/zizmor) | Check GitHub Actions permissions, inputs and dependency pinning when workflows exist. |
| 76 | [supabase/splinter](https://github.com/supabase/splinter) | Review database policies in staging. Also test denials for guests, other users and non-admins. |
| 77 | [MobSF/Mobile-Security-Framework-MobSF](https://github.com/MobSF/Mobile-Security-Framework-MobSF) | Inspect our release APK locally for unexpected permissions, exported components and sensitive logging. |

Review generated code and the tests together. Verify that clients cannot grant themselves sailor or admin roles. Keep private documents out of logs, backups, reports and prompts. Before release, reconcile build findings with the [legal checklist](legal-release.md). A tool entry does not mean that it has run.

## Flutter and Dart

| ID | GitHub source | Intended use |
| --- | --- | --- |
| 78 | [flutter/flutter](https://github.com/flutter/flutter) | Flutter widgets and animations in place of Compose UI. Use widget and golden tests for shared screens. |
| 79 | [flutter/packages](https://github.com/flutter/packages) | Review first-party plugins and go_router for navigation, deep links and tab state. |
| 80 | [flutter/devtools](https://github.com/flutter/devtools) | Inspect Flutter layouts, rendering time and memory. Retain native diagnostics when needed. |
| 81 | [supabase/supabase-flutter](https://github.com/supabase/supabase-flutter) | Evaluate the shared client for authentication and authorized data access. |
| 82 | [simolus3/drift](https://github.com/simolus3/drift) | Evaluate typed SQLite access and migrations in place of Android-only Room. |
| 83 | [flutter/agent-plugins](https://github.com/flutter/agent-plugins) | Review Flutter and Dart development skills before enabling individual tools. |

Start with Dart analysis and Flutter tests. Keep Compose lint and screenshot tools scoped to any actual native Compose code. These entries are research references and candidates, not installed dependencies.

## AR Camera and translation

Ten candidates for the [AR Camera plan](features/ar-camera.md). Review the minimum OS, licences, model terms, telemetry, maintenance, runtime costs and device support before adoption. Select compatible components without running two camera or location sessions.

| ID | Source | Intended use |
| --- | --- | --- |
| 84 | [Baseflow/flutter-geolocator](https://github.com/Baseflow/flutter-geolocator) | Location, distance and bearing for nearby places |
| 85 | [fluttercommunity/plus_plugins](https://github.com/fluttercommunity/plus_plugins) | Evaluate sensors_plus for motion and tilt |
| 86 | [google-ar/arcore-android-sdk](https://github.com/google-ar/arcore-android-sdk) | Optional Android spatial tracking and support checks |
| 87 | [flutter-ml/google_ml_kit_flutter](https://github.com/flutter-ml/google_ml_kit_flutter) | Community bridge for on-device OCR, language identification and translation |
| 88 | [tesseract-ocr/tesseract](https://github.com/tesseract-ocr/tesseract) | Alternative local recognition for scripts with gaps |
| 89 | [tesseract-ocr/tessdata_fast](https://github.com/tesseract-ocr/tessdata_fast) | Test lightweight models including Arabic on real signs |
| AR1 | [camera](https://pub.dev/packages/camera) | Flutter camera preview, zoom, torch and image stream |
| AR2 | [ar_location_view](https://pub.dev/packages/ar_location_view) | Evaluate point-of-interest projection and label collision handling |
| AR3 | [precise_compass](https://pub.dev/packages/precise_compass) | Evaluate heading quality against measured device behavior |
| AR4 | [arkit_plugin](https://pub.dev/packages/arkit_plugin) | Optional iOS spatial tracking |

Check [AR Optional setup](https://developers.google.com/ar/develop/java/enable-arcore), [ARKit availability](https://developer.apple.com/documentation/arkit/verifying-device-support-and-user-permission), [OCR script coverage](https://developers.google.com/ml-kit/vision/text-recognition/v2/languages) and [translation model management](https://developers.google.com/ml-kit/language/translation/android). Verify actual camera stream formats, rotation and recognition latency across target devices. Check SDK and model terms independently of the Flutter wrapper licence.

## Additional development skills

Use [Skills Directory](https://www.skillsdirectory.com/) for discovery. Check upstream source, bundled scripts, licence and permissions independently of the [directory grade](https://www.skillsdirectory.com/security/methodology). Keep Impeccable under its existing ID 9.

| ID | Source | Intended use |
| --- | --- | --- |
| 90 | [thienqo/flutter-skills](https://github.com/thienqo/flutter-skills) | Adaptive design, animation, navigation, accessibility, localization, performance and review. |
| 91 | [makifbaysal/tasktrooper](https://github.com/makifbaysal/tasktrooper) | Evaluate the Flutter testing checklist for widget, screenshot, text scale and theme coverage. No agent platform installation required for review. |
| 92 | [supabase/agent-skills](https://github.com/supabase/agent-skills) | Review PostgreSQL schema design, indexes, query efficiency, row-level security and tests. |

## Supporting resources

- [Style Dictionary](https://www.npmjs.com/package/style-dictionary) for shared design values if several targets need generated outputs.
- [Mobile A11y Lens](https://pypi.org/project/mobile-a11y-lens/) for optional local checks using synthetic screenshots and model access disabled.
- [Official MCP Registry](https://registry.modelcontextprotocol.io/) to cross-check tool identities with upstream.
- [Compose screenshot testing](https://developer.android.com/studio/preview/compose-screenshot-testing) for native preview comparisons.
- [Compose animation testing](https://developer.android.com/develop/ui/compose/animation/testing) for timed dock and cord assertions.
- [Android pseudolocales](https://developer.android.com/guide/topics/resources/pseudolocales) for long strings and mirrored layouts.

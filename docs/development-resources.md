# PortWise development resources

The approved starting inventory contains 66 repository references and six supporting resources. Use this list when planning, building and reviewing each feature. Add new entries when a specific gap appears. Keep the original IDs stable.

## How to use the list

- Select the smallest useful set for each task. Compare overlapping tools and reuse platform capabilities first. A listing alone does not authorize installation, data sharing, paid services or reuse of assets.
- The [Android plan](technology-stack.md) describes Kotlin and Compose. The [current app manifest](../app/pubspec.yaml) uses Flutter. Apply design and testing ideas across platforms. Keep Compose implementations as references unless the native stack is selected for that work. This inventory makes no migration decision.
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

## Supporting resources

- [Style Dictionary](https://www.npmjs.com/package/style-dictionary) for shared design values if several targets need generated outputs.
- [Mobile A11y Lens](https://pypi.org/project/mobile-a11y-lens/) for optional local checks using synthetic screenshots and model access disabled.
- [Official MCP Registry](https://registry.modelcontextprotocol.io/) to cross-check tool identities with upstream.
- [Compose screenshot testing](https://developer.android.com/studio/preview/compose-screenshot-testing) for native preview comparisons.
- [Compose animation testing](https://developer.android.com/develop/ui/compose/animation/testing) for timed dock and cord assertions.
- [Android pseudolocales](https://developer.android.com/guide/topics/resources/pseudolocales) for long strings and mirrored layouts.

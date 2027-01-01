# Approved PortWise technology stack

**Flutter + Dart + Supabase.** Continue the [existing Flutter project](../app/pubspec.yaml) in Android Studio. Launch Android first and design for iOS from the first feature. Keep the companion website in scope. This decision supersedes the native Kotlin and Jetpack Compose app proposal.

## Shared application

- Build the [approved interface](design-system.md), themes, navigation dock, pull cord and [adaptive layouts](adaptive-layouts.md) with Flutter widgets and the original [assets](assets.md). Keep Home and Explore consistent with the approved previews.
- Follow the [modular architecture](architecture.md). Share Dart models, view models, repositories, trip planning, expense calculations, validation, cache and sync rules. Keep widgets independent of the database and external providers.
- Use Supabase Auth and PostgreSQL with server-enforced row-level access as planned in the [database design](database.md). Only public client configuration belongs in the app. Never embed privileged credentials. Keep guest port browsing and SOS independent of account creation.
- Use SQLite for mobile offline storage. Evaluate Drift before adoption. Keep private documents and medical records in a separate encrypted local vault, excluded from sync and backups. Assess web storage separately.
- Preserve the [provider fallback rules](data-providers.md). Verify routing, map attribution, offline rights, commercial terms and operating costs before enabling providers.

## Platform boundaries

| Target | Plan |
| --- | --- |
| Android first | Preserve application ID `com.portwise.navyrix`. Test APKs and prepare a signed AAB for Play when authorized. API 26 remains provisional as the minimum. Verify current Play requirements and actual device coverage before release. |
| iOS later | Share the Flutter app and Dart logic. Verify each plugin on iOS before relying on it. Plan separate signing, entitlements, permission descriptions, account redirects, notifications, privacy declarations and device tests. Use macOS and Xcode for builds. |
| Companion web | Share suitable logic and branding. Verify browser support, links, storage and permissions separately. |

Use small platform adapters for maps, location, camera and QR, files and PDFs, translation, speech, notifications, background work, secure storage, dialer and message composer. Prefer a vetted cross-platform plugin. Use Kotlin or Swift only for platform gaps. No second native UI implementation is planned.

## Development checks

Review [Flutter tooling candidates](development-resources.md#flutter-and-dart) for licence, maintenance, permissions, security, platform support and costs before installing. Use Dart formatting and analysis, unit tests for shared rules, widget and golden tests for both themes, integration tests for complete journeys, and profiling on representative hardware. Verify denied permissions, offline state, large text, RTL and fold transitions. Keep platform-specific security checks for each release.

This decision authorizes planning only. No new package installation, backend provisioning, signing, paid service or deployment is implied.

[Flutter architecture](https://docs.flutter.dev/app-architecture/guide) · [Adaptive UI](https://docs.flutter.dev/ui/adaptive-responsive/best-practices) · [Flutter testing](https://docs.flutter.dev/testing/overview) · [Supabase Flutter](https://supabase.com/docs/guides/getting-started/quickstarts/flutter) · [iOS release](https://docs.flutter.dev/deployment/ios)

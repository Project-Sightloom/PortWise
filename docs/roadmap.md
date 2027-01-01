# PortWise development and testing roadmap

**Phase 1 functional foundation verified on owner hardware; comprehensive manual testing deferred to Phase 12 by owner approval.** Follow the [Flutter and Dart stack](technology-stack.md) for Android first, preserving iOS compatibility. Use the [project index](../project.md) for feature requirements. Each phase builds on the previous working app.

Start with modular files, offline storage boundaries, security controls and SOS access without login or GPS. Later phases complete those features. Use clearly labelled test data until verified services are available. Never present sample contacts, gate access or alerts as live information.

## Twelve phases

| Phase | Scope | What to demonstrate in the test APK |
| --- | --- | --- |
| 1 | Project structure, coding standards and security foundation | Launch a minimal app shell offline, with feature boundaries and an accessible SOS entry. Show unavailable states for missing data. |
| 2 | Design system, themes, fonts and reusable components | Compare both approved themes, text scaling and edge-to-edge layouts on narrow and expanded windows. |
| 3 | Cinematic splash, icon, privacy and onboarding | Verify first launch, returning launch, reduced motion, guest entry and readable offline legal documents. |
| 4 | Authentication, profiles and sailor verification | Test guest access, sign-in, profile completion and pending verification with controlled test accounts or fixtures. |
| 5 | Database, providers, automatic failover and cache | Connect authorized test services, verify account isolation and demonstrate bounded fallback, stale labels and offline reads. |
| 6 | Home, animated dock and pull cord | Verify phone-time greeting, port-local clock, sync and SOS placement, tab switching and partial cord release. |
| 7 | Explore, maps, search and place details | Search without GPS, switch list and map, select a place and retain trip selections. |
| 8 | Trip planner, navigation and expenses | Reorder by accessibility, skip a stop and recalculate the return plan without losing expenses. |
| 9 | AR camera, translation and sensors | Test basic overlays, downloaded translation and fallback with missing permissions or unreliable sensors. Keep advanced tracking optional. |
| 10 | Community, Saved and Admin Console | Test offline saved items, role limits, anonymous posting eligibility, moderation and owner-only grants. |
| 11 | SOS, notifications, downloads and Smart Sync | Test offline SOS using simulated actions, return reminders, interrupted downloads, Ship Internet Mode and conflicting edits. |
| 12 | Release testing, optimization and Play preparation | Complete the release checks below, test a signed release build and prepare the Android App Bundle for separate publication approval. |

## Required at every phase

- Review code and visuals against [architecture](architecture.md) and the [design system](design-system.md). Give each independent screen, widget, controller, repository, service, model and substantial calculation a separate file. Reuse shared logic.
- Run formatting, static analysis, focused tests and regression tests for existing flows. Check affected behavior with focused automated tests; defer the comprehensive manual device and accessibility matrix to Phase 12. Record any inapplicable, deferred or blocked checks with reasons.
- Review permissions, dependencies, secrets and [security boundaries](security.md). Review performance risks during implementation; conduct sustained memory, battery and responsiveness measurements in Phase 12. Distinguish measurements from estimates.
- Commit the scoped changes and update [notes](../notes.md) with test results, outstanding issues and the next step. Avoid committing signing keys, private data or credentials.
- Provide a working Android test APK for the owner at each phase. Identify the source commit, build version, artifact location, test steps and known limitations. Record install and launch evidence when available; owner manual testing may be consolidated in Phase 12. Flag missing builds or untested behavior explicitly; do not claim a verified handoff without evidence.

## Final release checks

- [ ] Exercise the [device matrix](adaptive-layouts.md) across low-end hardware, supported Android versions, 60/90/120 Hz displays, cutouts, gesture and three-button navigation, rotation, split screen and fold transitions.
- [ ] Test multiple languages, RTL, large text, screen readers, reduced motion and both themes. Verify that long names and time-zone changes preserve the active trip.
- [ ] Test denied and inaccurate GPS, missing sensors, quota exhaustion, server outages, interrupted downloads, stale data, offline restarts, background recovery and delayed notifications.
- [ ] Verify account isolation, revoked admin permissions, app integrity behavior and uninterrupted emergency access. Use simulated emergency actions only.
- [ ] Complete the [legal release checklist](legal-release.md), asset and provider licence checks, signed release installation, upgrade and launch tests. Recheck current Play requirements before submission.

Roadmap approval does not start development, provision services, authorize spending or publish a release.

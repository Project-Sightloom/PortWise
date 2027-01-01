# Onboarding

Short skippable welcome, continue as guest, free account creation or sign in. Optional language, currency and role preferences; selecting seafarer does not verify identity. Request permissions only when needed: location for nearby/SOS/routes, microphone for voice translation, camera for photos/QR, selected photos for attachments, notifications for reminders. Denial preserves unrelated features. Guest data preserved on registration, deduplicate/merge, optional consent-based cloud sync; no automatic upload of medical cards/private documents. Modules: WelcomeScreen, LanguageSelection, CurrencySelection, UserPreferences, PermissionEducation, OnboardingState, OnboardingRepository and tests. Final artwork separate generated assets. Supported languages, provider policies and permissions pending verification.

## Profile fields

Full name required for registered profile completion; prefill from trusted sign-in provider when available, editable. Guest access remains possible without name. Show optional rank/designation only when Seafarer is selected; include deck, engine, electrical, catering and other ranks, editable later. Rank is self-reported and does not confer sailor verification. Do not expose profile name/rank automatically in anonymous posts. Validate name without excluding legitimate international names.

## First-launch privacy and access proposal

Splash -> privacy policy and terms acknowledgement -> permission education/setup -> welcome/login/guest -> registered profile -> Home. Show purpose of location, camera, microphone, contacts, calls, messages and notifications. Permissions optional; denial/skip preserves unrelated features; request runtime permissions in context, not blanket mandatory grants. Prefer system contact picker/manual entry, dialer and messaging composer without call log/SMS/contact-list access. No automatic calls/messages. Separate optional consent from terms; policy version and acknowledgement, accessible from Settings. Final legal text and current Android/Play requirements pending verification.

## Native permission UI clarification

Replace custom allow-access screen with Android-native system permission dialogs after privacy acknowledgement, including notifications on applicable Android versions. Respect denial and continue onboarding; request only justified permissions, defer contextual requests where needed. Use system contact picker, dialer and messaging composer rather than unnecessary sensitive permissions. Actual system appearance and availability vary by Android version. Verify current platform and Play requirements before implementation.

See [legal documents and disclosures](../legal-release.md) for first-launch copy requirements, guest access, optional consent and the SOS bypass.

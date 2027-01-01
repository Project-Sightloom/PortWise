# PortWise legal documents and in-app disclosures

Approved placement and content requirements for the planned app. This is a product specification. Final wording, effective dates and translations depend on the shipped features and legal review.

**Developer** MSDDIRTBAGS

**Privacy and support** R.NAVYRIX@GMAIL.COM

Show this identity in the Privacy Policy, Terms and Settings → About. Offer a selectable email address even without an email app. Never ask for passwords, verification codes, medical files or identity documents by email.

## What users see

| Where | Visible information and actions |
| --- | --- |
| After splash, before sign-in | Open the Privacy Policy with a short plain-language summary first. Show Terms & Conditions, full text, developer contact and the option to leave. Label agreement to terms clearly. Keep optional choices separate and off by default. Provide direct access to SOS without acceptance, sign-in or GPS. |
| Settings → About | Show Privacy Policy, Terms & Conditions and Open Source Licences as [direct Settings rows](features/settings.md). Include Community Guidelines, Safety & Travel, Third-party services and Contact in the relevant sections. Guests can read the bundled documents offline. |
| Settings → Privacy & Account | Show permissions, optional sync and consent controls, data retention, export, correction, account deletion and separate local data removal. Explain exactly what each action changes. Guests can clear local data without creating an account. |
| Before optional access | Explain the data, purpose, recipient, retention and alternative before collection. Use native permission prompts only when needed. Denial must preserve unrelated functions. |
| Before posting, uploading or messaging | Require agreement to the Community Guidelines before contributing. Show who will see the content. Make report and block actions available in context. |
| Map, trip, weather, currency and alert details | Show source, last update, local time context and stale or unavailable status. Display provider attribution where required, including on offline maps. Identify estimated costs and return times. |
| SOS and translation | Keep warnings concise and adjacent to actions. Do not block help with a modal. Show the jurisdiction and verification status. Confirm recipient and message before sharing. |

## Contents and user controls

### Privacy Policy and children's privacy

- Identify the operator, contact, purposes, actual data categories, sources, recipients, processing locations, retention, safeguards and how users exercise rights. Explain what stays on the device and what leaves it for guest and signed-in use. Describe any applicable lawful bases and international transfer safeguards.
- Cover profile and optional rank, authentication, sailor verification, location, itinerary, shared expenses, contributions, moderation records, attachments, emergency preferences, voice and translation, support and diagnostic logs only as implemented. Describe third-party sign-in and optional sync separately. Keep private medical cards and documents encrypted locally and out of sync, backups and logs. Verify this before promising it.
- Document the intended audience and age eligibility for each supported region. Resolve children's access, parental authorization where applicable, reporting and deletion before enabling affected features. Never assume that selecting a sailor role proves age or identity.
- Provide simple ways to request access, correction, export, erasure, withdrawal and grievance review as applicable. State the request channel, verification process, response timeframe and escalation route. Explain separately how support correspondence is handled.

### Permissions and consent

Explain location for nearby places, routing and SOS with manual port selection available. Explain camera and selected photos for QR or attachments, microphone for voice input with typed input available, and notifications for reminders. Prefer a system contact picker or manual number entry. Use the dialer and message composer for user-confirmed actions. Avoid blanket contact, call-log or SMS access.

Before voice or text goes to an external translation service, identify the service and offer a way to cancel. Explain any change in recipients caused by provider fallback. Do not silently switch to a provider with incompatible privacy terms. Keep terms acceptance, notice acknowledgement, optional consent and OS permission state distinct. Make withdrawal as easy to find as opt-in.

### AR Camera and scanning

Before [AR Camera](features/ar-camera.md) starts, explain photography restrictions, camera use and the option to continue with Map or List. Request location only for features that need it. Keep live frames and detected text in memory for the active task. Do not save frames, scans or precise location metadata by default. Explain where a user-approved capture is saved and how to delete it. Do not use camera access as permission to share.

If ML Kit is selected, distinguish on-device input processing from SDK metrics and model downloads. Verify [ML Kit privacy terms](https://developers.google.com/ml-kit/terms) and [translation attribution](https://developers.google.com/ml-kit/language/translation/translation-terms) against the release build. Review [ARCore disclosure requirements](https://developers.google.com/ar/develop/privacy-requirements) for enabled features. Require separate review and approval before any cloud processing of camera or location data. Check store declarations and capture behavior on both platforms.

### Retention and deletion

Before launch approve a schedule for each stored category, including cached searches, offline packs, profiles, verification evidence, expenses, messages, reports, audit records, backups and support requests. Record the storage location, purpose, deletion trigger, actual time limit, exceptions and processor cleanup. Never invent a retention period.

For accounts, provide a discoverable in-app deletion flow and a public web request route. Explain the effect on shared trips, public posts, local downloads and backups before confirmation. Distinguish deletion from signing out or deactivation. Disclose justified exceptions, remaining retention periods and completion status. Verify deletion with a test account, including associated processor data.

### Terms & Conditions and end-user licence

Cover eligibility, guest and account use, user responsibilities, permitted software use, ownership, third-party licence rights, availability, changes, termination, complaints and dispute handling. Preserve statutory consumer rights. Include only the rights needed to host and moderate contributions. Use a separate EULA screen only if distribution terms require it. Review applicable law and jurisdiction before release.

### Community Guidelines

Prohibit harassment, scams, spam, impersonation, unsafe misinformation, unlawful content and publication of private details. Explain verified-sailor eligibility, public anonymity versus moderator visibility, message limits, reporting, blocking, review, sanctions and appeals. Require admin approval for public data corrections. Keep official safety information separate from community reports.

### Safety, travel and emergency information

Suggested short copy for review

- **SOS** — “PortWise cannot dispatch help. In an emergency, contact local emergency services directly.”
- **Location** — “Check your current location before calling. The port you are browsing may be somewhere else.”
- **Trip** — “Return times are estimates. Confirm gate access and your return deadline with your vessel or terminal.”
- **Translation** — “Check names, numbers and locations before playing or sending a translation.”

Never infer an emergency number from the selected browsing port. Never report a call or message as delivered without confirmation. Explain that weather, routes, translations and exchange rates may be incomplete or outdated. PortWise is a shore-leave guide, not a vessel navigation system.

### Third-party services and open-source licences

List only shipped services and assets. For each active or fallback provider record data sent, purpose, privacy link, attribution, cache and offline rights. Include maps, weather, routing, rates, translation, sign-in and hosting as applicable. For bundled software, fonts, icons, photos, datasets and animations, record version, origin, copyright, licence text and required notices. Supplement generated package notices with manual asset notices. Development tools and unshipped research candidates stay out of the user-facing list.

## Release checks

- [ ] Compare actual release permissions, SDKs, network traffic, logs and backup behavior with the policy. Resolve audience, countries, retention periods and processor terms. Obtain legal review for applicable markets.
- [ ] Publish an accessible, non-editable public privacy webpage without login or geographic restriction. Match the app identity and text in the store listing. Verify the public deletion route if accounts are offered. No web publication is authorized by this plan.
- [ ] Complete Google Play Data safety and audience declarations from verified data flows. Keep these submission tasks out of first launch.
- [ ] Version each document with an effective date and change summary. Keep accessible local copies in supported languages. Record only necessary version and decision metadata. Obtain fresh consent when required before changed processing.
- [ ] Test offline and guest access, large text, screen readers, RTL, permission refusal, consent withdrawal, account deletion, reporting and emergency access without making actual calls. Verify notices after changing providers or packages.

## Official references to recheck at launch

- [Google Play User Data](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en), [account deletion](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en), [Data safety](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en), [community content](https://support.google.com/googleplay/android-developer/answer/9876937?hl=en) and [Families](https://support.google.com/googleplay/android-developer/answer/9893335?hl=en)
- [Android runtime permissions](https://developer.android.com/training/permissions/requesting)
- [India DPDP Rules](https://www.meity.gov.in/static/uploads/2025/11/53450e6e5dc0bfa85ebd78686cadad39.pdf) and [phased commencement](https://www.meity.gov.in/static/uploads/2025/11/c56ceae6c383460ca69577428d36828b.pdf)
- [EU GDPR](https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng) where applicable

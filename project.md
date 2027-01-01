# PortWise

**Planning stage.** The features below describe the intended app. See the [approved 12-phase roadmap](docs/roadmap.md) for development order, test APK handoffs and release checks.

PortWise helps seafarers decide where they can go during shore leave, what it will cost and when they need to head back. It covers ports worldwide and supports multiple languages. Singapore is an example, not a coverage limit.

## Product decisions

- Flutter and Dart for Android first (`com.portwise.navyrix`), with iOS compatibility from the start and a companion website
- Supabase for backend services
- All features free for users, including offline downloads and emergency help
- Prefer open-source tools and licensed public data. Track infrastructure costs separately.

## Navigation

| Screen | What sailors can do |
| --- | --- |
| Home | Compact selected-port dashboard; see [Home requirements](docs/features/home.md). |
| Explore | Search ports, terminals, permitted pickup points, transport, shops, food, attractions and seafarer services in List, Map or AR Camera. |
| Plan Trip | Build a shore leave itinerary for one sailor or a crew. |
| Community | Review places, suggest corrections and reuse shared itineraries. |
| Saved | Open downloaded port guides, maps, addresses, tickets and plans offline. |

See [navigation requirements](docs/navigation.md) for dock order, top bar, animations and SOS access.

## Smart Shore Leave Planner

Start with a rule-based planner that works without a paid AI service. Ask for the starting gate, available time, all-aboard deadline, time basis, budget, interests and return buffer.

1. Confirm ship time and port time separately. Show both dates when they differ.
2. Estimate the return journey including traffic, shuttle or launch schedules, terminal access and security clearance. Reserve the safety buffer before scheduling activities.
3. Fit open destinations, travel and costs into the remaining time. Offer indoor or alternative stops when weather or closures affect a plan.
4. Show the latest departure for the ship, countdown and offline reminders. If time is insufficient, decline the trip. Flag missing critical return information instead of guessing.
5. Support live budget tracking, shared expenses, private itinerary sharing, saved pickup points and a local-language destination card for taxi drivers.

For example, with all aboard at 16:00, a 90-minute buffer and 45 minutes for the full return journey, leave the attraction by 13:45 to reach the ship by 14:30. These example times use one clock.

## Port and place information

Show photos, reviews, opening hours, ticket prices in local currency and USD, official booking links, directions, distance from the selected gate, transport costs, travel times and last verification date. Distinguish unknown prices from free admission.

Filter by budget, free entry, open now, walking distance, radius, sailor recommendations, recent verification, short visits and offline availability. Allow offline saving and suggested edits.

Offer guest browsing, language selection, right-to-left layouts and offline language packs. Cover commercial terminals, anchorages, fishing harbours and marinas. Include local SIMs, Wi-Fi, ATMs, currency exchange, shuttle schedules and official immigration guidance. Offer USD 5, 10 and 20 price filters and 5, 10, 25 and 50 km radii.

## Weather and currency

Show local hourly and seven-day forecasts, weather at arrival and during shore leave, wind, visibility, waves, swell, currents, tide stations and official alerts where available. Distinguish offshore estimates from harbour observations. Show units, source, validity and cache age. Direct sailors to official maritime safety information for navigation.

Show the local value of USD 1, a two-way calculator and optional home currency. Cache timestamped rates centrally and on device. Flag stale data and distinguish indicative rates from exchange-counter prices.

## Community updates

Put Add information, Suggest an edit, Report an issue and Still accurate? on each port page. Accept missing terminals, permitted photos and offline drafts with optional sync. Require a free account to submit and allow a hidden public identity only for verified sailors. Track pending, verified, recent, outdated and disputed reports. Provide moderation, spam controls, history and rollback. Keep sensitive vessel and restricted access details out of public posts. Review safety-critical changes against official sources regardless of votes or contributor badges.

## Emergency help

- Organize contacts by country and port for police, fire, ambulance, coast guard, maritime rescue coordination centres, port security, hospitals, consulates, ITF inspectors, welfare and mental health services.
- Support private ship, agent and personal contacts, a private medical card, hospital directions, multilingual messages, lost passport guidance and missed ship assistance.
- Confirm the current jurisdiction separately from the selected destination. Show GPS accuracy and time, allow manual location selection and encrypt optional medical records on device. Offer a dialer, GPS coordinates and user-controlled location sharing. Explain when calls or messages require connectivity.
- Cache verified contacts with their source and review date. Community edits require official verification before publication. Never invent missing numbers.
- Protect sensitive records and keep personal locations and itineraries private by default.

## Proposed data and mapping tools

Evaluate MapLibre with OpenStreetMap data, PMTiles for offline maps, Valhalla or OSRM for routing, and Wikidata or Wikivoyage for destination information. Prefer official sources for tickets, restrictions and emergency contacts. Check licences, attribution, offline redistribution, update frequency and hosting costs before integration.

See [research.md](research.md) for sources and [notes.md](notes.md) for progress and verification gaps.

## Branding

The [PortWise icon and Cinematic Port Arrival splash](docs/assets.md) are approved. Preserve both source images when preparing platform exports and animation.

## Detailed planning documents

[Architecture](docs/architecture.md) · [Design system](docs/design-system.md) · [Edge-to-edge and adaptive layouts](docs/adaptive-layouts.md) · [Assets](docs/assets.md) · [Caching](docs/caching.md) · [Search](docs/search.md) · [Performance](docs/performance.md) · [Offline](docs/offline.md).

These documents own their respective detailed requirements; the project overview retains product scope and planner safety rules.

### Explore and trip flow

[AR Camera](docs/features/ar-camera.md) adds nearby labels, trip guidance, camera translation with optional menu price estimates and verified return-gate guidance. Plan basic overlays and downloaded translation for the first release. Keep advanced tracking optional and retain Map and List without AR support.

Detailed requirements: [Explore](docs/features/explore.md), [place details](docs/features/place-details.md), [terminals](docs/features/port-terminals.md), [maps](docs/features/maps.md), [filters](docs/features/filters.md), [transport](docs/features/transport.md), [trip flow](docs/features/trip-flow.md). These documents own detailed UI and flow requirements; existing planner safety rules remain authoritative.

### Plan Trip details

[Plan Trip](docs/features/plan-trip.md), [group trips](docs/features/group-trips.md) and [expenses](docs/features/expenses.md) own detailed screen and module requirements. Reuse trip-flow and existing planner safety rules.

### Community details

[Community](docs/features/community.md), [sailor verification](docs/features/sailor-verification.md) and [moderation and rate limits](docs/features/community-moderation.md) own detailed requirements.

### Saved library details

[Saved](docs/features/saved.md), [port packages and Download Manager](docs/features/downloads.md), [Smart Sync](docs/offline.md#smart-sync), [Ship Internet Mode](docs/features/data-settings.md#ship-internet-mode) and [document vault](docs/features/document-vault.md) own detailed requirements.

### Settings details

[Settings](docs/features/settings.md), [data settings](docs/features/data-settings.md), [notifications and background tasks](docs/features/notifications.md) and [privacy settings](docs/features/privacy-settings.md) own detailed requirements.

### Help and support

See [Help and support](docs/features/help.md) for detailed requirements.

### Emergency and translation details

See [Emergency](docs/features/emergency.md) and [Translation](docs/features/translation.md) for approved location-based SOS and full text/voice translation requirements.

### Authentication and onboarding

See [Authentication](docs/features/auth.md) and [Onboarding](docs/features/onboarding.md) for approved requirements and trusted-provider sign-in rules.

### Administration

See [Admin Console](docs/features/admin-console.md) and [Admin Roles](docs/features/admin-roles.md). Proposed database architecture: Supabase PostgreSQL and local SQLite; private medical and document vault encrypted locally.

### Database

Approved logical architecture: [database.md](docs/database.md). First-launch privacy and permissions proposal in onboarding documentation.

### Data providers

See [data providers and automatic failover](docs/data-providers.md). Licensed free providers first, automatic quota-aware fallback, no automatic paid upgrades.

### Technology stack

See [approved Flutter, Dart and Supabase stack](docs/technology-stack.md).

### Development resources

Use the [approved resource inventory](docs/development-resources.md) for feature planning, design review, implementation and testing. Expand it as needs arise. See [provider and app research](research.md) for public data and product references.

### Legal and security review

[Approved backend security and abuse prevention](docs/security.md) covers permissions, MFA, session management, moderation and uninterrupted SOS access. Follow the [one responsibility per file rule](docs/architecture.md#one-responsibility-per-file) across features.

See [legal documents and in-app disclosures](docs/legal-release.md) for placement, developer contact and release checks. Use [security resources 67–77](docs/development-resources.md#security-for-ai-assisted-development) for AI-assisted code review, mobile, database and supply-chain checks.

# Offline

Downloaded port guides, maps, saved plans, addresses, tickets and verified emergency contacts available offline; public data requires neither GPS nor login. Show cache age and last sync; allow updates/removal and handle storage limits. Use only permitted offline data; standard OSM tile service is not an offline download source. Local reminders and drafts where supported; distinguish actions requiring connectivity. See caching.md and root research.md.

## AR and port language packs

Offer an optional language pack with each port download. Suggest relevant languages and let users confirm the selection, size, network preference and available space before downloading. Show readiness separately for place data, routing, text recognition, translation and voice. Provide retry, update and removal controls. Preserve shared models needed by other downloads or explain the impact before removing them.

[AR Camera](features/ar-camera.md) can use downloaded places without a network when location and orientation are usable. Only show offline route guidance when a suitable route is available. If models are missing, explain what needs downloading and retain manual input. Never silently upload a scan to replace a missing model.

## Port readiness

Use [port packages](features/downloads.md) with [Ship Internet Mode](features/data-settings.md). Keep downloaded places, restaurants, shopping, transport, gates, maps and emergency contacts searchable offline where available. Allow trip planning and expense entry from available local data. Distinguish map availability from routing capability. Show the source and observation time of cached weather, alerts and exchange rates. Never present cached values as live. Flag missing return information rather than estimating a safe route without evidence.

## Smart Sync

Keep public package refresh separate from optional personal cloud sync. Guests can work entirely locally. Only queue personal changes for the authorized account and enabled data categories. Exclude the private medical and document vault. Clearing temporary cache must leave pending changes and explicit downloads intact.

1. Save offline edits locally. When sync is enabled, record the pending change with a stable operation ID and the version last seen.
2. On eligible reconnection or manual sync, recheck session, membership and network preferences. Resume pending trips and expenses automatically when allowed. Stop uploads on sign-out, permission loss or sync opt-out. Never replay another account's pending changes.
3. Retry safely after timeouts using the same operation ID. An expense accepted before a lost response must appear exactly once. Fetch changes incrementally where supported.
4. If the same record changed on both devices, keep both versions for review. Show the conflicting values, including amount and currency for expenses. Require an explicit choice for incompatible edits or deletion conflicts. Recheck authorization before applying the decision.
5. Distinguish pending, syncing, needs review, failed and synced states. Update the last successful sync time only after confirmation. Use bounded retries and [background task rules](features/notifications.md).

Keep the sync queue, conflict resolution, account scope and status presentation in separate files. Reuse existing repositories. Test airplane-mode restart, lost acknowledgements, two-device edits, sync opt-out, account switching and revoked trip membership.

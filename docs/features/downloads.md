# Download management

Choose port guide, places, map, photos, transport, emergency contacts and language phrases independently; show estimated size before download. Wi-Fi-only option, pause/resume, queue, progress, storage manager, update all, optional auto-update and incremental updates where supported. Removing offline copies preserves bookmarks. Offline search, freshness and source labels. Emergency access remains available without account; warn if verified contacts are missing or stale. Respect redistribution licenses, storage limits and connectivity; verify integrity and handle interrupted downloads. Separate OfflineLibrary, DownloadManager, DownloadQueue, DownloadProgress, IncrementalUpdates and StorageManager modules. Actual sizes and map licensing unverified; reuse root offline and caching policies.

## Port packages

Offer all four choices free to guests and account holders. Show included content, unavailable items, estimated transfer size and required free space before starting. Use the current package manifest and already installed components. Show unknown estimates explicitly.

| Package | Contents |
| --- | --- |
| Lite | Essential port and gate information, verified emergency contacts and limited images |
| Standard | Lite plus licensed maps, local places and services, transport and compressed photos |
| Complete | Standard plus available detailed maps, more photos, selected language packs and supported offline routing data |
| Custom | Select individual components and languages. Show dependencies and recalculate size before confirmation. |

Show the same Download Manager from [Saved](saved.md) and [Settings](data-settings.md). Show each port's progress, last update, update availability and occupied space. Support pause, resume, cancel, retry, update and confirmed removal. Keep temporary cache cleanup separate. Removing a package must preserve bookmarks, trips, tickets, expenses and shared components still in use.

## Upcoming ports and recovery

Auto-download is opt-in. Let the user select how many upcoming ports to prepare, the package preference and Wi-Fi-only behavior. Follow itinerary order, deduplicate repeated ports and recheck the queue when the voyage changes. Suggest cleanup after the voyage. Never silently remove saved content.

Pause on connectivity loss. Resume eligible work when network, storage, budget and background execution permit. Resume partial transfers only if the source supports it and the version still matches. Otherwise restart the affected component. Prefer supported incremental updates. Verify integrity before replacing the last working copy. Isolate corrupt parts and offer repair. Show partial readiness if a component fails.

Test interrupted transfers, version changes, insufficient storage, failed verification, cancellation, shared language packs, reordered voyages and restart. Follow the [offline policy](../offline.md) for stale information and private data.

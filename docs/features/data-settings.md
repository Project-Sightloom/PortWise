# Data and connectivity settings

Data saver, image quality, Wi-Fi-only downloads, automatic refresh controls, offline map storage limit, clear search history and temporary cache, optional backup/sync. Clearing cache must preserve saved trips, tickets and explicitly downloaded guides. Separate DataSaverSettings, StorageSettings, CacheManager and SyncSettings; reuse downloads/cache services.

## Ship Internet Mode

Offer a dedicated toggle, a daily download limit, estimated PortWise data usage by category, remaining allowance and Sync now. Share the [Download Manager](downloads.md) and its Wi-Fi-only preference with Saved. Treat ship Wi-Fi as potentially metered.

- Limit automatic image loading, prefer compressed responses where supported and defer nonessential refreshes. Prefer small verified emergency and essential port updates over photos when transfers are permitted.
- Check the allowance before starting or resuming a transfer. Pause eligible downloads at the limit, show the reason and allow the user to review the next transfer. Manual sync must respect network and budget choices. Show any override separately for explicit confirmation.
- Never gate access to stored emergency contacts or SOS on an allowance, account or successful sync. Show offline age and unavailable live updates.
- Keep the mode preference, usage accounting and queue policy in separate files. Reuse one policy across automatic and manual downloads. Test limited ship Wi-Fi, cellular handover, exhausted allowance and retry after reconnect.

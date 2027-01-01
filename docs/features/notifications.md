# Notifications and background tasks

Approved plan for PortWise. Allow local reminders for guest and registered trips. Keep promotional notifications out. Continuous background location is off by default.

## Trip reminders

Use the [planner](../../project.md#smart-shore-leave-planner) and [active trip](trip-flow.md) as the only sources of trip timing and route changes. Label the time basis, including ship versus port time. Never invent a deadline, route or shuttle schedule.

| Event | Default timing |
| --- | --- |
| Upcoming trip | 30 minutes before the planned start |
| Return reminders | 60, 30 and 15 minutes before the calculated departure for the ship |
| Leave now | At the calculated departure |
| Route change | When a relevant change is detected |
| Insufficient return time | Warn in the active app as soon as detected and request a notification when allowed |

Make reminder offsets configurable. With all aboard at 18:00, a 60-minute buffer and 45 minutes of return travel on the same clock, departure is 16:15. Schedule 15:15, 15:45, 16:00 and 16:15. If required inputs are missing, explain the gap and avoid misleading reminders.

Schedule known reminders locally for offline use. Reconcile on edits, changes of stop or transport, deadline or time-zone changes, restart and permission changes. Preserve the intended instant if the phone zone changes. Replace obsolete requests and deduplicate by trip, event and offset. Skip past reminders on resume and show the latest actionable state once. Cancel pending trip reminders when the trip ends or is cancelled.

Offer an optional ongoing trip notification where supported. Show next destination, stops remaining and return deadline with Open Trip and Return to Ship shortcuts. Respect lock-screen privacy. Recheck trip status and gate information when opening a shortcut.

## Other events and controls

- Relevant port gate closures, important weather alerts and shuttle changes. Include the source and age. Offline users cannot receive fresh server alerts without connectivity.
- Community replies, correction decisions, sailor verification status, account security events, completed downloads and relevant admin announcements. Avoid repeated alerts for unchanged information.
- Settings → Notifications includes category toggles, sound, vibration, quiet hours, reminder offsets, notification history and lock-screen privacy. Link to the shared Wi-Fi-only download preference in [data settings](data-settings.md). Let users choose whether return alerts should be requested during quiet hours. Respect device settings.
- Explain permission when the user enables reminders. If denied, keep in-app trip status and warnings available, show that notifications are off and offer settings access. SOS stays available independently. Never promise exact delivery.

## Background work and verification

Use battery-aware, bounded retries for pending authorized sync, cached weather refresh, relevant port alerts and interrupted download recovery. Follow [cache rules](../caching.md) and [offline preferences](../offline.md). Avoid continuous polling or requesting GPS just to refresh alerts. Keep local scheduling separate from network refresh. Do not show private notifications for a previous account after sign-out.

Give the reminder planner, platform scheduler, notification preferences, history, trip actions and each independent background job separate files. Reuse trip timing, sync, authorization and download services.

Check Android and iOS separately for denied permission, device restart, time-zone changes, midnight crossings, battery restrictions, offline start, late events, quiet hours, duplicate delivery, cancelled trips and lock-screen redaction. No scheduler or push service has been configured by this plan.

References include [Android notification permission](https://developer.android.com/develop/ui/views/notifications/notification-permission), [Android alarm scheduling](https://developer.android.com/develop/background-work/services/alarms/schedule) and [Apple local notifications](https://developer.apple.com/documentation/usernotifications/scheduling-a-notification-locally-from-your-app).

# Edge-to-edge and adaptive layouts

PortWise should work across as many compatible Android phones, foldables, flip phones and tablets as practical. Apply this plan to every screen, including launch, privacy, SOS, maps, forms, dialogs and the admin console. These are acceptance criteria for implementation.

## Edge-to-edge

- Extend backgrounds, photos and maps behind visible system bars. Adapt status and navigation icon contrast to the actual background in both themes. Preserve the approved splash lockup and credit without stretching the source.
- Apply system bar, display cutout and window caption insets once at the appropriate edge. Keep the header, cord, dock including bounce, SOS, map controls, attribution and bottom actions clear of cutouts, rounded corners and gesture zones. Keep the last scrollable item reachable above fixed controls.
- Handle gesture and three-button navigation and the keyboard separately. Avoid double bottom padding. Bring the active field and submit action into view. Let system back gestures work alongside map panning and sheet dragging.

## Automatic layout changes

Use the current app window, usable height, font scale and any reported separating or occluding hinge. Recompute on resize, device rotation, folding, unfolding and split-screen changes. Avoid model lists, fixed aspect ratios and orientation locks. Use these initial layout choices and test actual content fit.

| Available window | PortWise behavior |
| --- | --- |
| Compact width below 600dp | Use a single column with the [approved dock](navigation.md). In Explore use a map and collapsible trip sheet. Wrap long port names. |
| Medium width from 600dp to below 840dp | Let Home use two columns only when space allows. Keep a single pane for narrow or short windows and large text. |
| Expanded width from 840dp | Show Explore map and places or itinerary side by side. Use list and detail for Saved. Constrain reading width for legal text and forms. Center the dock within usable space. |
| Fold in book posture | Use each sufficiently large pane for a complete task. Keep essential pins, text, controls and the Home button off the hinge. If space is tight use one usable pane. |
| Flip in tabletop posture | Prefer map or preview above the horizontal fold and reachable controls below. Allow independent scrolling. Fall back to one usable area if either half is too short. |
| Cover screen | Where the device allows the app to run, use the available window. Do not assume every manufacturer enables full apps on the outer screen. |

Keep the five destinations and Home in the middle. If a hinge crosses the dock, move the intact dock into one usable pane. At extreme text scales allow labels and layout to grow without clipping, reducing touch targets or losing accessible names.

## Continuity and device coverage

- Preserve the selected tab, port, map center and zoom, selected place, filters, scroll, active trip, stop order, form drafts and unsaved expenses during resizing or activity recreation. Avoid saving sensitive fields in plain text. Do not replay splash, restart a trip, duplicate a reminder or resubmit a message.
- Keep the [minimum API decision](technology-stack.md) provisional until dependency and device checks. Target the Google Play requirement at submission. Review the merged manifest for accidental device exclusions, optional hardware, supported ABIs and native library page-size compatibility. Provide manual alternatives when a sensor or permission is unavailable.
- Check the Play device catalogue and exclusion reasons before release. Record tested configurations and limitations. No device coverage percentage is assumed.

## Acceptance checks before release

1. Test a narrow phone, a low-memory phone, a tall cutout phone, Fold outer and inner displays, Flip open and half-open, a tablet and resizable split-screen windows. Include the minimum supported Android release and current releases. Check widths around 600dp and 840dp and short landscape windows.
2. Start a trip on a cover screen where supported. Unfold, rotate, resize and fold back. Verify the same route and selected stop. Repeat while editing an expense with the keyboard open. Save once and verify a single entry.
3. Repeat with both themes, gesture and three-button navigation, large text, RTL, screen reader, reduced motion and offline mode. Verify SOS remains reachable without login or GPS. Check navigation and input at each fold position.
4. Compare screenshots and validate touch behavior on emulators and representative physical devices. Record device, OS, window bounds, posture, screenshots and results. Do not mark hardware support verified from screenshots alone.

## Android references

[Edge-to-edge](https://developer.android.com/develop/ui/views/layout/edge-to-edge) · [Window size classes](https://developer.android.com/develop/ui/compose/layouts/adaptive/use-window-size-classes) · [Fold posture and hinges](https://developer.android.com/develop/ui/compose/layouts/adaptive/foldables/make-your-app-fold-aware) · [Play target API](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en) · [16 KB page sizes](https://developer.android.com/guide/practices/page-sizes)

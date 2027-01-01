# Assets

Use original or licensed image/vector assets for logo, launcher/adaptive icons, splash artwork, onboarding, illustrations, empty states and custom icons; do not draw static artwork in application code. Native code is appropriate for layouts, dock geometry, moving ball, theme cord and animations. Separate branding, icons/navigation, icons/weather, icons/emergency, splash, onboarding, illustrations, empty-states and fonts folders. Optimize sizes; record provenance and licenses in assets/licenses.md. Verify Android adaptive icon and splash requirements before implementation. See the [asset record](../assets/licenses.md) for originals and checksums.

## Approved PortWise identity

| Launcher icon | Cinematic Port Arrival |
| --- | --- |
| <img src="../assets/branding/portwise-icon.png" width="174" alt="Ivory PortWise ship and wave monogram with orange star on navy"> | <img src="../assets/splash/portwise-splash.png" width="174" alt="PortWise logo over a container ship arriving at sunrise"> |

Use the approved PNGs as the source artwork. Keep the ivory P, ship, waves and orange star on deep navy. Preserve the splash composition, lettering, “Your Port. Your Shore. Your Way.” and “by NAVYRIX”. Keep launcher, store and screen-size exports separate from the originals. Check icon masks, legibility, safe areas and edge cropping on real devices.

## Launch behavior

1. Match the system launch screen to the navy icon. Prepare the next destination immediately. Do not wait for a network response or add a timer to exhibit the branding.
2. For the in-app cinematic scene, keep the camera movement subtle. The ship moves slowly toward the port, with a natural wake and sunrise reflections. Fade in the emblem, wordmark and tagline smoothly. Keep the text anchored and the credit visible.
3. The approved splash is a flat still. Prepare separate scene and branding layers or a rendered motion asset before animating individual elements. Do not stretch the still, overlay duplicate text or redraw the logo in code. Use the original still when motion is reduced or animation is unavailable.
4. On first launch follow [onboarding](features/onboarding.md) with Privacy Policy and Terms before welcome. Returning users with completed onboarding go to Home unless a new decision is required. Keep [emergency access](legal-release.md) available without acceptance. Do not replay on ordinary resume.

Phase 3 connects the approved icon and artwork to the Android and Flutter launch paths. The Flutter animation uses a clipped foreground ship, moving harbour viewport and wake highlights from the still. The app reads preferences immediately. On cold launch, the first decoded frame starts one 1.8-second scene. Reduced motion shows the still for the same interval. Tapping the artwork skips playback, while SOS remains independent. A failed image load exits the scene and a six-second watchdog bounds a stalled decoder. The destination still requires local onboarding state. Replay it from Settings → About PortWise → Cinematic Port Arrival. The system splash icon, motion, reduced-motion fallback and crop still need device verification.

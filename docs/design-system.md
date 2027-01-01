# Design system

Modern distinctive native maritime design; avoid generic gradients, excessive cards, template layouts and emoji icons. Define centralized typography, spacing, colors, icon style, motion and light/dark themes. Accessible contrast, touch targets, screen reader labels, RTL and reduced motion. Purposeful transitions and subtle haptics; loading, empty, offline and error states. Optimize for low-end Android. The [app icon and cinematic splash](assets.md) are approved. See [navigation](navigation.md) and [adaptive layouts](adaptive-layouts.md).

## Approved themes

Harbour Day, Ocean Night and System Default. System follows the device appearance. Preserve the explicit choice across restarts. The pull cord and its tap alternative use the same theme setting.

| Role | Harbour Day | Ocean Night |
| --- | --- | --- |
| Background | #F4F7FA | #071725 |
| Card | #FFFFFF | #102639 |
| Primary | #062E59 | #75BFFF |
| Accent | #FF9800 | #FFAB32 |
| Main text | #10243A | #EDF5FC |
| Secondary text | #536779 | #9BAFC2 |
| Border | #DFE7EE | #233D52 |
| Success | #16845B | #43C795 |
| Emergency | #D32F2F | #FF5454 |

Use the star orange for emphasis and the small bouncing dock indicator. Pair orange fills with dark ink (#10243A). Keep selected labels and icon shapes distinguishable without color. Use a dark outline where the orange indicator meets a light surface. Use normal text colors for success labels on the day background and reserve red for emergencies and critical warnings. Check actual composed surfaces including photos, disabled states, focus and system bars.

## Typography and spacing

Use Manrope for headings, app name and buttons, Inter for body, settings and descriptions, and IBM Plex Mono for times, currency and numbers. Verify font licences, script coverage and fallback before bundling. Respect user text scaling.

| Role | Default size |
| --- | --- |
| App name | 24sp |
| Screen title | 22sp |
| Section heading | 18sp |
| Card heading | 16sp |
| Body | 15sp |
| Secondary | 13sp |
| Navigation label | 12sp |

Use 16dp corners and base screen margins, 12dp section gaps, thin borders, subtle shadows and at least 48 × 48dp touch areas. Keep information compact and allow reflow. Use licensed port photography, original illustrations and consistent outline icons. Keep the approved curved dock, subtle haptics, selected icon lift and spring motion. Partial pulls return without changing the theme. Respect reduced motion and haptic preferences.

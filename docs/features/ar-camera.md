# AR Camera

Approved PortWise plan for Android first and iOS later. Basic camera overlays and on-device translation are first-release requirements. Advanced tracking is conditional. These are design decisions, not measured device capabilities.

## Enter from Explore

Keep the main dock unchanged. Show List, Map and AR Camera in Explore. Open the camera only when selected. Preserve the port, filters, selected place, saved status and My Trip across views. Keep SOS accessible. Offer a quick exit to Map or List.

Before opening the camera, remind users to observe photography restrictions. Let them cancel. Ask for camera access in context. Request foreground location only for nearby overlays or navigation. Translation works without location. Camera denial leaves manual search, map, list and typed translation available.

## Four modes

| Mode | Behavior |
| --- | --- |
| AR Explore | Project known places using current coordinates and device heading. Show names, approximate distances, direction and ratings when sourced. Let users open details, save or add a place to My Trip. |
| AR Navigation | Pin the next stop. Show a directional arrow when it leaves the frame. Use route distance and turn guidance only from an available route. Label straight-line distance separately. |
| AR Translate | Scan signs, menus and transport notices. Let users freeze a frame, review detected text, correct errors, choose languages and view translation. Offer read-aloud through the existing translator. |
| Return to Ship | Target a verified permitted access gate or pickup point. Display the gate name, source and verification time. Never point directly at a vessel or imply access through a fence. If access is unknown, show the last verified guidance with its age or an unavailable state. |

Use the shared [trip flow](trip-flow.md) for Start Trip, ordering by accessibility, route changes, skipping stops and return checks. Preserve completed stops and expenses. A camera bearing cannot establish a walkable route, safe crossing or permission to enter. Advise users to stop somewhere safe before viewing the screen and follow local signs and port instructions.

## Controls and reliability

- Reuse [Explore](explore.md) categories, including sights, food, shopping, transport, connectivity, cash, welfare, medical, police and gates. Filter at 500 m, 1 km, 5 km or 10 km. Keep emergency jurisdiction separate from the selected browsing port.
- Offer a compact radar, pin lock and an off-screen direction indicator. Group overlapping labels and prioritize the locked destination. Smart zoom reveals details within the device's zoom limits. Do not suggest that places are necessarily visible through the camera.
- Show location freshness, accuracy and compass confidence. Align heading to the camera orientation and geographic bearing. Suppress unreliable arrows, especially near metal structures. Offer calibration guidance and a map or list fallback. Never treat a manually selected port as a live position.
- Include a low-light interface, optional torch on supported devices, reduced motion and battery saver. Reduce sensor and recognition frequency when appropriate. Stop preview, torch, image processing and AR sensor subscriptions when hidden or backgrounded. Recheck permissions on resume.
- Keep camera controls and labels clear of cutouts, the fold and system controls. Recalculate projection after rotation, zoom or resize. Provide accessible list equivalents.
- Save a capture only after explicit user action and review. Exclude precise location metadata by default. No automatic uploads or background capture. Follow [privacy requirements](../legal-release.md).

## Translation and menu prices

Reuse the [translation service](translation.md) and [port downloads](../offline.md). Keep text recognition, language detection, translation and speech availability distinct. Offer manual input for unsupported scripts. Prioritize a stable result over translating every frame. Keep original text visible and label machine translations, especially for safety notices.

For menu prices, show the original amount and currency alongside an estimate in the preferred currency. Confirm ambiguous symbols and decimals. Use the shared exchange-rate source and timestamp. If no suitable rate exists, show only the original. Never record an expense automatically.

## Delivery and checks

1. **Basic** — Use Flutter camera preview, device location and orientation with downloaded or permitted cached places. No mandatory AR service, cloud frame processing or paid endpoint. Support an offline scan after the required models are ready.
2. **Advanced** — Evaluate ARCore as optional on Android and ARKit on iOS. Gate anchored indicators and spatial tracking on runtime support, alignment quality, battery, privacy and device tests. Do not exclude devices without ARCore from Play. Keep cloud geospatial features disabled pending separate approval.
3. **Fallback** — Preserve Map and List on unsupported devices. When location or heading is unavailable, keep translation independent. Do not require a login for basic browsing.

Separate the camera lifecycle, heading and projection, marker layout, navigation overlay, scan and menu-price presentation into focused files. Reuse existing place, trip, rate, translation, permission and download responsibilities. See [resource candidates](../development-resources.md#ar-camera-and-translation).

Before acceptance test permission denial and revocation, missing or inaccurate sensors, heading wraparound, overlapping labels, stale fixes, gate closure, stop skipping, airplane mode, missing models, mixed scripts, ambiguous prices, app backgrounding, Fold/Flip rotation and battery use. Verify on a low-end Android device without ARCore, a supported device and later an iPhone. Check camera-frame handling and network traffic with synthetic inputs. Record outcomes before claiming support.

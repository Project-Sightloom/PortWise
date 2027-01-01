# Modular architecture

Follow the [approved Flutter and Dart stack](technology-stack.md) in `app/lib/`. Use `.dart` files and mirror feature paths in `app/test/`. Separate feature folders for home, community, explore, plan_trip, saved, settings, help, emergency, weather and currency. Separate screens, reusable components, state, data access, business logic and tests where independently useful. Shared core for navigation, theme, security and database. Independent TopBar, NavigationDock, ThemePullCord and SOSButton components. Home assembles independent cards; shared weather, currency, location and planner logic is not duplicated. One source of truth per requirement/configuration; avoid needless tiny files. Place platform integrations behind shared Dart interfaces. Keep Android and iOS behavior differences in adapters. Development remains pending authorization.

## One responsibility per file

Give each independent screen, card, widget, controller, view model, service, repository, model and substantial calculation its own named file. Keep feature-specific work in its feature folder and reuse shared behavior from one owner. Keep startup in main.dart. Create files as their features are implemented.

- Home assembles the greeting, sync status, SOS button and trip summary from separate widgets. Phone-time greeting logic and selected-port time conversion stay independent.
- Explore AR separates camera lifecycle, heading, label placement, scan input and trip actions. Reuse the same trip planner and translator as Map and List.
- [Security](security.md) separates session handling, role checks, rate limits and audit logging. The backend owns enforcement. UI controls display results.
- Mirror feature paths in tests. Review the diff for unrelated edits. A greeting change should touch only its owner and focused tests.

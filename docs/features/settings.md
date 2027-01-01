# Settings

Searchable settings with back navigation and hidden dock. Guest/account profile, personalization, travel preferences, data/connectivity, account/safety and about sections. Light/dark/system appearance, animation and haptic controls, language/RTL, accessibility. Reuse theme controller with pull cord. Customize Home card visibility/order and reset; SOS and critical alerts cannot be hidden. Currency preference, automatic local currency, Celsius/Fahrenheit, km/miles, wind knots/km/h/m/s, 12/24h, default budget/transport and validated return buffer. Separate SettingsScreen, SettingsSearch, AccountSettings, AppearanceSettings, ThemeController, LanguageSettings, AccessibilitySettings, HomeCustomization, CurrencyPreferences, UnitPreferences, TripDefaults, NotificationSettings, AppInformation, SettingsRepository and tests. Reuse shared services.

## About section in Settings

Show three direct, searchable rows under the Legal heading in the existing About section. The heading is not a submenu.

1. **Privacy Policy** opens the same version shown at first launch, including developer contact and retention details.
2. **Terms & Conditions** opens the same terms and end-user licence shown during onboarding.
3. **Open Source Licences** opens the bundled software and asset notices, searchable by package or asset name.

Support both “licenses” and “licences” in Settings search. Each row opens its document in one tap for guests and signed-in users, including offline. Back returns to the same Settings position. Reading a document never changes consent or triggers a permission prompt. Follow the [legal content plan](../legal-release.md) for other notices.

## Notifications

Provide a searchable [Notifications](notifications.md) entry for trip reminders, alert preferences, history, lock-screen privacy and system notification status. Reuse the shared download preference.

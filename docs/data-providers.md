# Data providers and automatic failover

## Offline port directory

PortWise ships a snapshot of [NGA World Port Index, Publication 150](https://msi.nga.mil/Publications/WPI). It does not query a paid endpoint. The source is the supplied WPI.zip containing UpdatedPub150.csv, dated 5 November 2026 in the archive. This date is not an observation date for each port. See the [NGA field definitions](https://msi.nga.mil/api/publications/download?key=16920959%2FSFH00000%2FWPI_Explanation_of_Data_Fields.pdf&type=view). Review redistribution terms before a public release.

From the repository root, with Python 3.11 or newer, use the source archive and [GeoNames cities500.zip](https://download.geonames.org/export/dump/cities500.zip) saved outside the checkout.

```sh
cd app
python3 tool/import_wpi.py ../../WPI.zip ../../cities500.zip
flutter test test/features/ports test/features/emergency test/features/weather
```

- The imported CSV SHA-256 is embedded in `lib/features/ports/data/world_ports.g.dart`. This build used cities500.zip SHA-256 `fd75786aad4139afa7a20020039bf563381789f6d035760ee9b22df39754eb35`. GeoNames publishes new snapshots, so keep matching inputs for byte comparisons. No source ZIP is bundled.
- `tool/port_keys.csv` preserves earlier selection and place IDs. Review moves and new identifiers at each refresh. Keep the older Shanghai area separate from the distant WPI point. WPI 400 is one Icelandic site with two names. WPI 46135 and 48277 each identify two distinct terminals. Both pairs use separate storage keys.
- `tool/wpi_countries.csv` maps the country names to region codes. The importer rejects unknown mappings and omits missing or conflicting UN/LOCODEs. A port's region can suggest national help lines. SOS keeps independent sources and allows manual selection.
- The 12 facility columns in `FLAGS` follow the order of `PortService`. Confirm that order and review blank, unknown and conflicting values on refresh. Confirm current services with the terminal. Coordinates are reference points, never ship fixes, gates or navigation advice.
- Retain existing time zones when present. Other zones are estimates from GeoNames in the same country, using nearby cities for countries with multiple zones. Remote sites can have no estimate. Supported local currencies use GeoNames countryInfo and the app's existing currency list. Credits are in `app/assets/licenses/Directory.txt`.

### Emergency contacts for added WPI sites

WPI reports facilities. It does not supply dispatch numbers. Checked the following separately on 2 January 2027. Keep the three service fields separate even when they share one number. The in-app source is available in SOS.

- Pago Pago uses the [US Department of State directory](https://travel.state.gov/content/dam/students-abroad/pdfs/911_ABROAD.pdf). The [FCC report](https://docs.fcc.gov/public/attachments/DOC-300946A2.pdf) describes dispatch in American Samoa.
- Flying Fish Cove uses [Australia's emergency service](https://www.infrastructure.gov.au/media-communications/phone/triple-zero/how-call-triple-zero-000) with [Indian Ocean Territories confirmation](https://www.infrastructure.gov.au/territories-regions-cities/territories/indian_ocean/iot_bulletins/2020/iot-response-to-covid-19-coronavirus).
- Banjul uses the [Gambian government's emergency directory](https://gambia.gov.gm/emergency/). Syrian ports use [Australian government travel advice](https://www.smartraveller.gov.au/destinations/middle-east/syria).
- For Guinea, [AGUISER](https://aguiser.gov.gn/) lists accident contacts. [UK guidance](https://www.gov.uk/foreign-travel-advice/guinea/getting-help) warns against relying on emergency service availability. Keep the local assistance warning in all three languages.
- Avoid guessing numbers for regions without a verified general line. For example, see [Canadian government guidance for the DRC](https://travel.gc.ca/destinations/congo-kinshasa). A missing national line does not rule out local assistance.

## Other providers and planned integrations

Approved strategy: open data and licensed free allowances first; candidates NGA World Port Index, UN/LOCODE, OSM, MapLibre, Wikidata, Wikivoyage, Valhalla/OSRM/GraphHopper, PMTiles, Open-Meteo and Marine, MET Norway/OpenWeather, regional official marine feeds, Frankfurter/ExchangeRate-API, ML Kit, Android TTS/SpeechRecognizer, official emergency authorities. Candidates not approved for production until commercial terms, coverage, quotas, attribution, caching/redistribution and costs verified. OSM public tiles not for bulk offline downloads; Open-Meteo hosted free noncommercial terms require review. Local cache -> shared cache -> eligible primary -> eligible secondary -> eligible tertiary -> labeled stale cache or unavailable state. Automatic failover for quota exhaustion, timeouts and transient provider failures, bounded retries, backoff, circuit breaker, recovery probes, quota reset tracking, deduplicated requests, normalized data and provenance. Do not evade quotas via duplicate accounts/keys; no automatic paid upgrades. Only switch to equivalent licensed providers with compatible units, coverage and freshness; no guessed safety data. Proposed refresh: ports/places 24h, weather/marine 15–30m, currency 1h, alerts 5–15m, photos 7–30d, emergency official verification, offline packages on update; provider terms and safety override. Admin monitors provider health, active provider, quota, cache hits, errors, cost estimates; alerts at 70/90/100 percent where measurable. Modules PortDataProvider, MapProvider, PlacesProvider, RoutingProvider, WeatherProvider, MarineWeatherProvider, CurrencyProvider, EmergencyDataProvider, TranslationProvider, ProviderFallback, ApiQuotaManager, DataRefreshManager, SourceRegistry, LicenseRegistry, tests. Test quota exhaustion, timeouts, malformed data, concurrent requests, recovery, all providers unavailable, stale safety data and offline behavior. No live integrations or guaranteed zero operating cost.

# PortWise research

These are publisher claims and research leads. Coverage and prices can change. No third-party listings or images are bundled here.

## Comparable products

- [Port Guide & Distance](https://play.google.com/store/apps/details?id=com.ssdevelop.port_guide_and_distance) offers offline lookup, shared port tips and a limited number of free detailed views.
- [Cruise Planner & Port Guide](https://play.google.com/store/apps/details?id=com.cruiseportiq) covers terminal transport and attractions for cruise travellers.
- [Findaport](https://www.findaport.com/) provides port entry information.
- [Mission to Seafarers](https://www.missiontoseafarers.org/singapore/) lists local welfare services. Link to the provider until reuse rights are confirmed.

## Data and offline access

Start with text packs to reduce data use. [Wikidata](https://www.wikidata.org/wiki/Wikidata:Licensing) offers CC0 structured data. Check images separately. Track [OpenStreetMap attribution and ODbL obligations](https://www.openstreetmap.org/copyright) separately. Its [standard map tile service](https://operations.osmfoundation.org/policies/tiles/) forbids offline downloads. Generate packs from permitted data.

Review [SQLite](https://www.sqlite.org/copyright.html) for local storage and [PostgreSQL](https://www.postgresql.org/about/licence/) for the server. Check hosting costs independently.

## Pilot

Test two terminals per pilot port with independent crew. Compare reported gate access and transport with official guidance. Keep unverified reports separate. Validate demand with sailors before expanding. Reddit discussions were unavailable during research.

## Public APIs and Awesome Apps review

Use [Public APIs](https://github.com/public-apis/public-apis) to discover providers. The directory's licence applies to the catalogue. Each service has separate terms. Apply [provider selection and failover](docs/data-providers.md) before enabling any adapter.

| Need | Candidate and source | Pilot check |
| --- | --- | --- |
| Port and city search | [GeoNames extracts](https://www.geonames.org/export/) with credit | Index local names and alternate spellings in a small regional pack. Match against port IDs and country. Never infer terminal access or emergency jurisdiction from a name match. |
| Currency estimates | [Frankfurter](https://frankfurter.dev/) reference rates | Store currency pair, rate date and source. Show an estimate and check provider-specific terms. Test weekends, missing pairs and offline display. |
| Weather | [Open-Meteo terms](https://open-meteo.com/en/terms) and [MET Norway terms](https://api.met.no/doc/TermsOfService) | Hosted free Open-Meteo requires non-commercial eligibility. Evaluate MET Norway with an identified caching backend, attribution and cache headers. Compare timestamps, units and geographic coverage before switching. Keep official port alerts separate. |

### App references

The request did not specify an Awesome Apps owner. Review both [Awesome Android Apps](https://github.com/fiedri/awesome-android-apps/blob/main/content/ALL_APPS.md) and [Awesome Open Source Flutter Apps](https://github.com/fluttergems/awesome-open-source-flutter-apps). Use the catalogues to find interaction patterns and check each project's current licence independently.

- [Organic Maps](https://github.com/organicmaps/organicmaps) — compare how users find downloaded areas and return to a route. Test that skipping a stop keeps the rest of the PortWise trip intact.
- [Oinkoin](https://github.com/emavgl/oinkoin) — study quick offline expense entry. Test recording a local-currency expense offline and reopening the trip without losing the original amount.

These are research leads only. No provider is activated and no app code or artwork is imported.

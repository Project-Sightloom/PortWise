/// The map picture source. Changing provider starts here.
///
/// OpenStreetMap's tile rules (operations.osmfoundation.org/policies/tiles):
/// identify the app, show the credit, cache as the server says, and never
/// download areas in advance for offline use.
abstract final class MapTiles {
  static const url = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const appId = 'com.portwise.navyrix';
  static const attribution =
      '© OpenStreetMap contributors · openstreetmap.org/copyright';
  static const maxZoom = 19.0;
}

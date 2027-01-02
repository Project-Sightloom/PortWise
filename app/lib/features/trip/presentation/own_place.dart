import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../explore/domain/place.dart';
import 'own_place_dialog.dart';

/// Asks for a name and then a point on the map, so trips can be planned to
/// places PortWise does not know. Hours and price stay unknown.
Future<void> addOwnPlace(
  BuildContext context, {
  required LatLng? near,
  required ValueChanged<Place> onAdded,
}) async {
  final details = await showDialog<OwnPlaceDetails>(
    context: context,
    builder: (_) => const OwnPlaceDialog(),
  );
  if (details == null || !context.mounted) return;
  await Navigator.pushNamed(
    context,
    AppRouter.startMap,
    arguments: (
      (LatLng point) => onAdded(
        Place(
          id: 'own-${DateTime.now().microsecondsSinceEpoch}',
          name: details.name,
          category: PlaceCategory.attraction,
          latitude: point.latitude,
          longitude: point.longitude,
          visitMinutes: details.visitMinutes,
        ),
      ),
      near,
    ),
  );
}

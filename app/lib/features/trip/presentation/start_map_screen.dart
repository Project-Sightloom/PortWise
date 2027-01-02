import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/map_tiles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../explore/presentation/map_attribution.dart';

/// Lets the user mark where the ship or gate is, without GPS.
class StartMapScreen extends StatefulWidget {
  const StartMapScreen({super.key, required this.onPicked, this.near});

  final ValueChanged<LatLng> onPicked;

  /// Where to open the map, usually the chosen places.
  final LatLng? near;

  @override
  State<StartMapScreen> createState() => _StartMapScreenState();
}

class _StartMapScreenState extends State<StartMapScreen> {
  LatLng? _point;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(labels.tripPickOnMap),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: AppSpacing.small),
            child: SosButton(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.small),
              child: Text('${labels.tripPickHint} ${labels.mapNeedsInternet}'),
            ),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  FlutterMap(
                    options: MapOptions(
                      initialCenter: widget.near ?? const LatLng(20, 0),
                      initialZoom: widget.near == null ? 2 : 13,
                      maxZoom: MapTiles.maxZoom,
                      onTap: (_, point) => setState(() => _point = point),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: MapTiles.url,
                        userAgentPackageName: MapTiles.appId,
                      ),
                      if (_point case final point?)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: point,
                              child: Icon(
                                Icons.anchor,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const MapAttribution(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: FilledButton(
                onPressed: _point == null
                    ? null
                    : () {
                        widget.onPicked(_point!);
                        Navigator.pop(context);
                      },
                child: Text(labels.tripUsePoint),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

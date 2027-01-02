import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/camera_view.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../explore/domain/explore_picks.dart';
import '../../explore/domain/place.dart';
import '../data/heading_source.dart';
import '../data/position_source.dart';
import '../domain/nearby.dart';
import 'ar_overlay.dart';

/// Basic camera overlay from location and compass. No AR service is needed.
/// The list below the camera works without either.
class ArScreen extends StatefulWidget {
  const ArScreen({
    super.key,
    required this.places,
    required this.picks,
    this.headings = deviceHeadings,
    this.positions = devicePositions,
  });

  final List<Place> places;
  final ExplorePicks picks;
  final HeadingSource headings;
  final PositionSource positions;

  @override
  State<ArScreen> createState() => _ArScreenState();
}

class _ArScreenState extends State<ArScreen> {
  static const _radii = [500, 1000, 5000, 10000];

  /// Beyond this, directions to nearby places would mislead.
  static const _usableAccuracy = 100.0;

  late final AppLifecycleListener _lifecycle;
  StreamSubscription<double?>? _headingSubscription;
  StreamSubscription<Fix>? _positionSubscription;

  /// The user has read the photography warning.
  bool _agreed = false;
  double? _heading;
  Fix? _fix;
  bool _noLocation = false;
  int _radius = 1000;
  String? _pinned;

  @override
  void initState() {
    super.initState();
    // Sensors stop whenever the screen is not visible.
    _lifecycle = AppLifecycleListener(
      onHide: _stop,
      onShow: () {
        if (_agreed) _start();
      },
    );
  }

  void _start() {
    _stop();
    _noLocation = false;
    _headingSubscription = widget.headings().listen((heading) {
      // Redraws only for a visible change, to save battery.
      final old = _heading;
      if (heading == null
          ? old != null
          : old == null || turnTo(old, heading).abs() >= 1) {
        setState(() => _heading = heading);
      }
    });
    _positionSubscription = widget.positions().listen(
      (fix) => setState(() {
        _fix = fix;
        _noLocation = false;
      }),
      onError: (Object _) => setState(() {
        _fix = null;
        _noLocation = true;
      }),
    );
  }

  void _stop() {
    unawaited(_headingSubscription?.cancel());
    unawaited(_positionSubscription?.cancel());
    _headingSubscription = null;
    _positionSubscription = null;
  }

  @override
  void dispose() {
    _stop();
    _lifecycle.dispose();
    super.dispose();
  }

  void _open(Nearby item) => Navigator.pushNamed(
    context,
    AppRouter.place,
    arguments: (item.place, widget.picks),
  );

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(labels.arTitle),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: AppSpacing.small),
            child: SosButton(),
          ),
        ],
      ),
      body: SafeArea(child: _agreed ? _view(labels) : _warning(labels)),
    );
  }

  Widget _warning(AppLocalizations labels) => ListView(
    padding: const EdgeInsets.all(AppSpacing.screen),
    children: [
      Text(labels.photoRules),
      const SizedBox(height: AppSpacing.small),
      Text(labels.arSafety),
      const SizedBox(height: AppSpacing.small),
      Text(labels.arPrivacy),
      const SizedBox(height: AppSpacing.section),
      FilledButton(
        onPressed: () {
          setState(() => _agreed = true);
          _start();
        },
        child: Text(labels.arContinue),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
    ],
  );

  Widget _view(AppLocalizations labels) {
    final fix = _fix;
    final heading = _heading;
    final nearby = fix == null
        ? const <Nearby>[]
        : nearbyPlaces(widget.places, fix.point, _radius);
    final usable = fix != null && fix.accuracy <= _usableAccuracy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 3,
          child: CameraView(
            overlay: usable && heading != null
                ? ArOverlay(
                    nearby: nearby,
                    heading: heading,
                    pinned: _pinned,
                    onSelect: _open,
                  )
                : null,
          ),
        ),
        Expanded(
          flex: 2,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.screen),
            children: [
              if (widget.places.any((place) => place.sample))
                Text(labels.sampleNotice),
              Semantics(
                liveRegion: true,
                child: Text(
                  _noLocation
                      ? labels.tripNoLocationList
                      : fix == null
                      ? labels.arWaiting
                      : labels.arAccuracy('${fix.accuracy.round()}'),
                ),
              ),
              if (fix != null && !usable) Text(labels.arInaccurate),
              if (heading == null) Text(labels.arNoCompass),
              if (heading != null) Text(labels.arStraightLine),
              Wrap(
                spacing: AppSpacing.small,
                children: [
                  for (final radius in _radii)
                    ChoiceChip(
                      label: Text(
                        radius < 1000
                            ? labels.arMetres('$radius')
                            : labels.distanceKm('${radius ~/ 1000}'),
                      ),
                      selected: _radius == radius,
                      onSelected: (_) => setState(() => _radius = radius),
                    ),
                ],
              ),
              if (fix != null && nearby.isEmpty) Text(labels.arNothingNear),
              for (final item in nearby)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.place.name),
                  subtitle: Text(labels.arMetres('${item.metres.round()}')),
                  onTap: () => _open(item),
                  trailing: IconButton(
                    tooltip: labels.arPin,
                    isSelected: _pinned == item.place.id,
                    icon: const Icon(Icons.push_pin_outlined),
                    selectedIcon: const Icon(Icons.push_pin),
                    onPressed: () => setState(
                      () => _pinned = _pinned == item.place.id
                          ? null
                          : item.place.id,
                    ),
                  ),
                ),
              // No verified gate data is connected, so no return arrow.
              Text(labels.arNoGate),
            ],
          ),
        ),
      ],
    );
  }
}

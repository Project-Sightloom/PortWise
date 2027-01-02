import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../ar/data/position_source.dart';

/// Reads the position only when asked, with its accuracy and time, for
/// telling someone where you are.
class LocationSection extends StatefulWidget {
  const LocationSection({super.key, this.positions = devicePositions});

  final PositionSource positions;

  @override
  State<LocationSection> createState() => _LocationSectionState();
}

class _LocationSectionState extends State<LocationSection> {
  Fix? _fix;
  TimeOfDay? _at;
  bool _busy = false;
  bool _failed = false;
  bool _copied = false;

  Future<void> _find() async {
    setState(() {
      _busy = true;
      _failed = false;
      _copied = false;
    });
    try {
      final fix = await widget.positions().first.timeout(
        const Duration(seconds: 20),
      );
      if (!mounted) return;
      setState(() {
        _fix = fix;
        _at = TimeOfDay.now();
        _busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final fix = _fix;
    final coordinates = fix == null
        ? null
        : '${fix.point.latitude.toStringAsFixed(5)}, '
              '${fix.point.longitude.toStringAsFixed(5)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: _busy ? null : _find,
          icon: const Icon(Icons.my_location),
          label: Text(labels.sosLocate),
        ),
        if (_busy) const LinearProgressIndicator(),
        if (_failed) Text(labels.sosNoLocation),
        if (coordinates != null) ...[
          const SizedBox(height: AppSpacing.small),
          SelectableText(
            coordinates,
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(
            labels.sosFixDetail(
              '${fix!.accuracy.round()}',
              _at!.format(context),
            ),
          ),
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: coordinates));
              if (mounted) setState(() => _copied = true);
            },
            icon: const Icon(Icons.copy),
            label: Text(_copied ? labels.copied : labels.trCopy),
          ),
        ],
      ],
    );
  }
}

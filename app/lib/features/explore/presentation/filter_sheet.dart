import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/place.dart';
import '../domain/place_query.dart';
import 'number_choice.dart';
import 'place_labels.dart';

/// Every filter except category. Returns the new query when applied.
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.places, required this.query});

  final List<Place> places;
  final PlaceQuery query;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late int? _price = widget.query.maxPriceUsd;
  late int? _km = widget.query.maxKm?.round();
  late bool _openNow = widget.query.openNow;
  late int? _openAt = widget.query.openAt;
  late TravelMode? _mode = widget.query.mode;
  late int? _visit = widget.query.maxVisitMinutes;
  late bool _recommended = widget.query.recommendedOnly;
  late bool _recent = widget.query.recentOnly;
  late bool _offline = widget.query.offlineOnly;
  late bool _saved = widget.query.savedOnly;
  late PlaceSort _sort = widget.query.sort;

  /// Changes when reset, so the number boxes start again.
  int _resets = 0;

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _openAt = picked.hour * 60 + picked.minute;
      _openNow = false;
    });
  }

  void _reset() => setState(() {
    _price = _km = _openAt = _visit = null;
    _mode = null;
    _openNow = _recommended = _recent = _offline = _saved = false;
    _sort = PlaceSort.nearest;
    _resets++;
  });

  void _apply() => Navigator.pop(
    context,
    PlaceQuery(
      text: widget.query.text,
      category: widget.query.category,
      maxPriceUsd: _price,
      maxKm: _km?.toDouble(),
      openNow: _openNow,
      openAt: _openAt,
      mode: _mode,
      maxVisitMinutes: _visit,
      recommendedOnly: _recommended,
      recentOnly: _recent,
      offlineOnly: _offline,
      savedOnly: _saved,
      sort: _sort,
    ),
  );

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(
      top: AppSpacing.section,
      bottom: AppSpacing.small,
    ),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );

  Widget _switch(String text, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(text),
        value: value,
        onChanged: (next) => setState(() => onChanged(next)),
      );

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final places = widget.places;
    final price = places.any((p) => p.priceUsd != null);
    final popular = places.any((p) => p.popularity != null);
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: AppSpacing.screen,
        right: AppSpacing.screen,
        bottom: AppSpacing.screen + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (price || popular) ...[
            _heading(labels.sortBy),
            Wrap(
              spacing: AppSpacing.small,
              children: [
                for (final sort in [
                  PlaceSort.nearest,
                  if (price) PlaceSort.cheapest,
                  if (popular) PlaceSort.popular,
                ])
                  ChoiceChip(
                    label: Text(sortLabel(labels, sort)),
                    selected: _sort == sort,
                    onSelected: (_) => setState(() => _sort = sort),
                  ),
              ],
            ),
          ],
          if (price) ...[
            _heading(labels.budget),
            NumberChoice(
              key: ValueKey('price$_resets'),
              value: _price,
              presets: const [0, 5, 10, 20],
              anyLabel: labels.anyChoice,
              presetLabel: (usd) =>
                  usd == 0 ? labels.priceFree : labels.upToUsd('$usd'),
              customLabel: labels.customUsd,
              onChanged: (value) => setState(() => _price = value),
            ),
          ],
          _heading(labels.distanceHeading),
          NumberChoice(
            key: ValueKey('km$_resets'),
            value: _km,
            presets: const [5, 10, 25, 50],
            anyLabel: labels.anyChoice,
            presetLabel: (km) => labels.upToKm('$km'),
            customLabel: labels.customKm,
            onChanged: (value) => setState(() => _km = value),
          ),
          if (places.any((p) => p.opensAt != null && p.closesAt != null)) ...[
            _heading(labels.openingHours),
            _switch(labels.openNow, _openNow, (on) {
              _openNow = on;
              if (on) _openAt = null;
            }),
            OutlinedButton(
              onPressed: _pickTime,
              child: Text(
                _openAt == null
                    ? labels.openAtChoose
                    : labels.openAtTime(clockLabel(context, _openAt!)),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          if (places.any((p) => p.travelMinutes.isNotEmpty)) ...[
            _heading(labels.travelBy),
            Wrap(
              spacing: AppSpacing.small,
              children: [
                ChoiceChip(
                  label: Text(labels.anyChoice),
                  selected: _mode == null,
                  onSelected: (_) => setState(() => _mode = null),
                ),
                for (final mode in TravelMode.values)
                  ChoiceChip(
                    label: Text(travelLabel(labels, mode)),
                    selected: _mode == mode,
                    onSelected: (_) => setState(() => _mode = mode),
                  ),
              ],
            ),
          ],
          if (places.any((p) => p.visitMinutes != null)) ...[
            _heading(labels.visitTime),
            NumberChoice(
              key: ValueKey('visit$_resets'),
              value: _visit,
              presets: const [30, 60, 120],
              anyLabel: labels.anyChoice,
              presetLabel: (minutes) => labels.upToMinutes('$minutes'),
              customLabel: labels.customMinutes,
              onChanged: (value) => setState(() => _visit = value),
            ),
          ],
          if (places.any((p) => p.recommended))
            _switch(
              labels.sailorRecommended,
              _recommended,
              (on) => _recommended = on,
            ),
          if (places.any((p) => p.verifiedOn != null))
            _switch(labels.recentlyVerified, _recent, (on) => _recent = on),
          if (places.any((p) => !p.offline))
            _switch(labels.availableOffline, _offline, (on) => _offline = on),
          _switch(labels.savedOnly, _saved, (on) => _saved = on),
          const SizedBox(height: AppSpacing.section),
          FilledButton(onPressed: _apply, child: Text(labels.applyFilters)),
          TextButton(onPressed: _reset, child: Text(labels.resetFilters)),
        ],
      ),
    );
  }
}

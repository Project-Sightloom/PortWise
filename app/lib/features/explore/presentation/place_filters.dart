import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/place.dart';
import '../domain/place_query.dart';
import 'filter_sheet.dart';
import 'place_labels.dart';

/// Category chips and the button that opens the other filters.
class PlaceFilters extends StatelessWidget {
  const PlaceFilters({super.key, required this.query, required this.onChanged});

  final PlaceQuery query;
  final ValueChanged<PlaceQuery> onChanged;

  Future<void> _openSheet(BuildContext context) async {
    final chosen = await showModalBottomSheet<PlaceQuery>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FilterSheet(query: query),
    );
    if (chosen != null) onChanged(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.small,
          children: [
            ChoiceChip(
              label: Text(labels.catAll),
              selected: query.category == null,
              onSelected: (_) => onChanged(query.browse(category: null)),
            ),
            for (final value in PlaceCategory.values)
              ChoiceChip(
                label: Text(categoryLabel(labels, value)),
                selected: query.category == value,
                onSelected: (_) => onChanged(query.browse(category: value)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.small),
        OutlinedButton.icon(
          onPressed: () => _openSheet(context),
          icon: const Icon(Icons.tune),
          label: Text(labels.filtersCount(query.activeFilters)),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/place.dart';
import '../domain/place_query.dart';
import 'filter_sheet.dart';
import 'place_labels.dart';

/// Category chips and the button that opens the other filters.
class PlaceFilters extends StatelessWidget {
  const PlaceFilters({
    super.key,
    required this.places,
    required this.query,
    required this.categories,
    required this.onChanged,
  });

  final List<Place> places;
  final PlaceQuery query;
  final Set<PlaceCategory> categories;
  final ValueChanged<PlaceQuery> onChanged;

  Future<void> _openSheet(BuildContext context) async {
    final chosen = await showModalBottomSheet<PlaceQuery>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FilterSheet(query: query, places: places),
    );
    if (context.mounted && chosen != null) onChanged(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton.outlined(
          tooltip: labels.filtersCount(query.activeFilters),
          icon: Badge.count(
            count: query.activeFilters,
            isLabelVisible: query.activeFilters > 0,
            child: const Icon(Icons.tune),
          ),
          onPressed: () => _openSheet(context),
        ),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: AppSpacing.small,
              children: [
                ChoiceChip(
                  label: Text(labels.catAll),
                  selected: query.category == null,
                  onSelected: (_) => onChanged(query.browse(category: null)),
                ),
                for (final value in categories)
                  ChoiceChip(
                    avatar: Icon(categoryIcon(value), size: 18),
                    label: Text(categoryLabel(labels, value)),
                    selected: query.category == value,
                    onSelected: (_) => onChanged(query.browse(category: value)),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/place.dart';
import 'place_labels.dart';

class PlaceFilters extends StatelessWidget {
  const PlaceFilters({
    super.key,
    required this.category,
    required this.freeOnly,
    required this.onCategory,
    required this.onFreeOnly,
  });

  /// Null shows all categories.
  final PlaceCategory? category;
  final bool freeOnly;
  final ValueChanged<PlaceCategory?> onCategory;
  final ValueChanged<bool> onFreeOnly;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.small,
      children: [
        ChoiceChip(
          label: Text(labels.catAll),
          selected: category == null,
          onSelected: (_) => onCategory(null),
        ),
        for (final value in PlaceCategory.values)
          ChoiceChip(
            label: Text(categoryLabel(labels, value)),
            selected: category == value,
            onSelected: (_) => onCategory(value),
          ),
        FilterChip(
          label: Text(labels.freeOnly),
          selected: freeOnly,
          onSelected: onFreeOnly,
        ),
      ],
    );
  }
}

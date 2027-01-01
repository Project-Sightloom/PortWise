import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/place.dart';
import 'place_labels.dart';

class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.selected,
    required this.onOpen,
    required this.onToggle,
  });

  final Place place;
  final bool selected;
  final VoidCallback onOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        leading: Icon(categoryIcon(place.category)),
        title: Text(place.name),
        subtitle: Text(placeSummary(labels, place)),
        trailing: IconButton(
          tooltip: selected ? labels.removeFromTrip : labels.addToTrip,
          isSelected: selected,
          icon: const Icon(Icons.add_circle_outline),
          selectedIcon: const Icon(Icons.check_circle),
          onPressed: onToggle,
        ),
        onTap: onOpen,
      ),
    );
  }
}

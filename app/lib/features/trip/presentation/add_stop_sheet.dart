import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../explore/domain/place.dart';
import '../../explore/presentation/place_labels.dart';

/// Closes with the chosen place.
class AddStopSheet extends StatelessWidget {
  const AddStopSheet({super.key, required this.places});

  final List<Place> places;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          if (places.isEmpty)
            ListTile(title: Text(labels.noResults))
          else
            for (final place in places)
              ListTile(
                leading: Icon(categoryIcon(place.category)),
                title: Text(place.name),
                subtitle: Text(placeSummary(labels, place)),
                onTap: () => Navigator.pop(context, place),
              ),
        ],
      ),
    );
  }
}

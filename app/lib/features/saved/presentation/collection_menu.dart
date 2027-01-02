import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'collections_controller.dart';

/// Puts one saved item into, or takes it out of, the user's groups.
class CollectionMenu extends StatelessWidget {
  const CollectionMenu({super.key, required this.controller, required this.id});

  final CollectionsController controller;
  final String id;

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: AppLocalizations.of(context).collectionAdd,
    icon: const Icon(Icons.folder_outlined),
    enabled: controller.value.isNotEmpty,
    onSelected: (name) => controller.toggle(name, id),
    itemBuilder: (_) => [
      for (final MapEntry(key: name, value: ids) in controller.value.entries)
        CheckedPopupMenuItem(
          value: name,
          checked: ids.contains(id),
          child: Text(name),
        ),
    ],
  );
}

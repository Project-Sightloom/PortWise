import 'package:material_ui/material_ui.dart';

import '../../../core/storage/stored_value.dart';
import '../../../core/storage/text_store.dart';
import '../../../l10n/app_localizations.dart';
import '../data/port_directory.dart';
import '../domain/port.dart';
import 'port_choice.dart';
import 'port_picker_screen.dart';

/// Personal list in the order entered, separate from the current port.
class UpcomingPorts extends StoredValue<List<Port>> {
  UpcomingPorts(TextStore store) : super(store, const []);
  static const key = 'home.upcoming';

  @override
  List<Port> decode(Object? json) {
    final ports = {for (final p in portDirectory) p.code: p};
    return [
      for (final code in (json as List).cast<String>().toSet()) ?ports[code],
    ];
  }

  @override
  Object? encode(List<Port> value) => [for (final port in value) port.code];

  void add(Port port) {
    if (!value.contains(port)) update([...value, port]);
  }

  void remove(Port port) => update([
    for (final item in value)
      if (item != port) item,
  ]);
}

class UpcomingPortCard extends StatelessWidget {
  const UpcomingPortCard({
    super.key,
    required this.choice,
    required this.ports,
  });

  final PortChoice choice;
  final UpcomingPorts ports;

  Future<void> _add(BuildContext context) async {
    final port = await Navigator.push<Port>(
      context,
      MaterialPageRoute(
        builder: (_) => PortPickerScreen(choice: choice, addingTo: ports.value),
      ),
    );
    if (context.mounted && port != null) ports.add(port);
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: ports,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    labels.upcomingPorts,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
              if (ports.value.isNotEmpty)
                IconButton(
                  onPressed: () => _add(context),
                  tooltip: labels.addPort,
                  icon: const Icon(Icons.add_circle_outline),
                ),
            ],
          ),
          if (ports.failed)
            TextButton(onPressed: ports.load, child: Text(labels.retry))
          else if (ports.value.isEmpty)
            Card(
              child: ListTile(
                enabled: !ports.loading,
                leading: const Icon(Icons.directions_boat_outlined),
                title: Text(labels.addPort),
                trailing: const Icon(Icons.add),
                onTap: () => _add(context),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceEvenly,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final (i, port) in ports.value.indexed) ...[
                      if (i > 0)
                        const Icon(Icons.directions_boat_outlined, size: 20),
                      InputChip(
                        label: Text(port.name),
                        tooltip: '${labels.portChange} · ${port.code}',
                        selected: choice.value == port,
                        onPressed: () => choice.choose(port),
                        onDeleted: () => ports.remove(port),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

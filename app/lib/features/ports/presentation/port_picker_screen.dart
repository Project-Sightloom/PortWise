import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../data/port_directory.dart';
import 'port_choice.dart';

/// Chooses a port without GPS, internet or an account.
class PortPickerScreen extends StatefulWidget {
  const PortPickerScreen({super.key, required this.choice});

  final PortChoice choice;

  @override
  State<PortPickerScreen> createState() => _PortPickerScreenState();
}

class _PortPickerScreenState extends State<PortPickerScreen> {
  String _text = '';

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final chosen = widget.choice.value;
    final found = [
      for (final port in portDirectory)
        if (port.matches(_text)) port,
    ];
    return Scaffold(
      body: ReadingBody(
        title: labels.portChoose,
        actions: const [SosButton()],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: labels.portSearch,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _text = value.trim()),
            ),
            if (found.isEmpty) Text(labels.portNotListed),
            for (final port in found)
              ListTile(
                contentPadding: EdgeInsets.zero,
                selected: port == chosen,
                title: Text(port.name),
                subtitle: Text('${port.country} · ${port.code}'),
                trailing: port == chosen ? const Icon(Icons.check) : null,
                onTap: () {
                  widget.choice.choose(port);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}

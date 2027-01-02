import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/sos_button.dart';
import '../data/port_directory.dart';
import '../domain/port.dart';
import 'port_choice.dart';

/// Chooses a port without GPS, internet or an account.
class PortPickerScreen extends StatelessWidget {
  const PortPickerScreen({super.key, required this.choice, this.addingTo});
  final List<Port>? addingTo;

  final PortChoice choice;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        addingTo == null
            ? AppLocalizations.of(context).portChoose
            : AppLocalizations.of(context).addPort,
      ),
      actions: const [SosButton(), SizedBox(width: 10)],
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: PortList(choice: choice, addingTo: addingTo),
      ),
    ),
  );
}

class PortList extends StatefulWidget {
  const PortList({super.key, required this.choice, this.limit, this.addingTo});
  final List<Port>? addingTo;
  final PortChoice choice;
  final int? limit;
  @override
  State<PortList> createState() => _PortListState();
}

class _PortListState extends State<PortList> {
  String _text = '';

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final chosen = widget.choice.value;
    final found = searchPorts(_text)
        .where((port) => widget.addingTo?.contains(port) != true)
        .toList();
    final limit = widget.limit;
    Widget tile(Port port) => ListTile(
      contentPadding: EdgeInsets.zero,
      selected: port == chosen,
      title: Text(port.name),
      subtitle: Text(port.reference),
      trailing: port == chosen ? const Icon(Icons.check) : null,
      onTap: () {
        if (widget.addingTo != null) {
          Navigator.pop(context, port);
          return;
        }
        widget.choice.choose(port);
        if (limit == null) Navigator.pop(context);
      },
    );
    return Column(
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
        if (limit == null)
          Expanded(
            child: ListView.builder(
              key: ValueKey(_text),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: found.length,
              itemBuilder: (_, index) => tile(found[index]),
            ),
          )
        else ...[
          for (final port in found.take(limit)) tile(port),
          if (found.length > limit)
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => PortPickerScreen(choice: widget.choice),
                ),
              ),
              child: Text(labels.portChoose),
            ),
        ],
      ],
    );
  }
}

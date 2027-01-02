import 'package:material_ui/material_ui.dart';

import '../../../core/storage/secure_text_store.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/stored_failure.dart';
import '../data/dialer.dart';
import '../domain/personal_contact.dart';
import 'contacts_controller.dart';

class ContactsSection extends StatefulWidget {
  const ContactsSection({super.key, this.controller, this.dial = openDialer});

  final ContactsController? controller;
  final Dialer dial;

  @override
  State<ContactsSection> createState() => _ContactsSectionState();
}

class _ContactsSectionState extends State<ContactsSection> {
  late final _contacts =
      widget.controller ??
      ContactsController(SecureTextStore(ContactsController.key));
  final _name = TextEditingController();
  final _number = TextEditingController();
  bool _invalid = false;
  bool _noDialer = false;

  @override
  void dispose() {
    if (widget.controller == null) _contacts.dispose();
    _name.dispose();
    _number.dispose();
    super.dispose();
  }

  void _add() {
    final name = _name.text.trim();
    final number = PersonalContact.clean(_number.text);
    setState(() => _invalid = name.isEmpty || number == null);
    if (name.isEmpty || number == null) return;
    _contacts.add(PersonalContact(name: name, number: number));
    _name.clear();
    _number.clear();
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _contacts,
      builder: (context, _) => Column(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              labels.sosContacts,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (_contacts.failed) StoredFailure(onRetry: _contacts.load),
          for (final contact in _contacts.value)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(contact.name),
              subtitle: Text(contact.number, textDirection: TextDirection.ltr),
              leading: IconButton.filled(
                tooltip: labels.sosCall(contact.name),
                icon: const Icon(Icons.call),
                onPressed: () async {
                  final opened = await widget.dial(contact.number);
                  if (mounted) setState(() => _noDialer = !opened);
                },
              ),
              trailing: IconButton(
                tooltip: labels.sosRemoveContact,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _contacts.remove(contact),
              ),
            ),
          if (_noDialer) Text(labels.sosNoDialer),
          if (!_contacts.failed) ...[
            TextField(
              controller: _name,
              maxLength: 40,
              decoration: InputDecoration(labelText: labels.sosContactName),
            ),
            TextField(
              controller: _number,
              maxLength: 20,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: labels.sosContactNumber,
                errorText: _invalid ? labels.sosContactInvalid : null,
              ),
            ),
            OutlinedButton(
              onPressed: _contacts.loading ? null : _add,
              child: Text(labels.sosAddContact),
            ),
          ],
        ],
      ),
    );
  }
}

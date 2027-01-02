import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/second_factor.dart';

class SecondFactorForm extends StatefulWidget {
  const SecondFactorForm({
    super.key,
    required this.factor,
    required this.onPassed,
  });

  final SecondFactor factor;
  final VoidCallback onPassed;

  @override
  State<SecondFactorForm> createState() => _SecondFactorFormState();
}

class _SecondFactorFormState extends State<SecondFactorForm> {
  late final _prepared = widget.factor.prepare();
  final _code = TextEditingController();
  bool _wrong = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify(String factor) async {
    try {
      await widget.factor.verify(factor, _code.text.trim());
      widget.onPassed();
    } catch (_) {
      if (mounted) setState(() => _wrong = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return FutureBuilder(
      future: _prepared,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text(labels.serverUnavailable);
        final prepared = snapshot.data;
        if (prepared == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(labels.adminCodeNeeded),
            if (prepared.setupKey case final key?) ...[
              Text(labels.adminSetupKey),
              SelectableText(key, textDirection: TextDirection.ltr),
            ],
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: labels.adminCode,
                errorText: _wrong ? labels.adminCodeWrong : null,
              ),
            ),
            FilledButton(
              onPressed: () => _verify(prepared.factor),
              child: Text(labels.adminUnlock),
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/services.dart';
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
  late var _prepared = widget.factor.prepare();
  final _code = TextEditingController();
  bool _wrong = false;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify(String factor) async {
    if (_busy) return;
    if (_code.text.trim().length != 6) {
      setState(() => _wrong = true);
      return;
    }
    setState(() {
      _busy = true;
      _wrong = false;
    });
    try {
      await widget.factor.verify(factor, _code.text.trim());
      if (mounted) widget.onPassed();
    } catch (_) {
      if (mounted) setState(() => _wrong = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return FutureBuilder(
      future: _prepared,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Column(
            children: [
              Text(labels.serverUnavailable),
              OutlinedButton(
                onPressed: () =>
                    setState(() => _prepared = widget.factor.prepare()),
                child: Text(labels.retry),
              ),
            ],
          );
        }
        final prepared = snapshot.data;
        if (prepared == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(labels.adminCodeNeeded),
            if (prepared.setupKey case final key?) ...[
              Text(labels.adminSetupKey),
              SelectableText(key, textDirection: TextDirection.ltr),
            ],
            TextField(
              controller: _code,
              enabled: !_busy,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textDirection: TextDirection.ltr,
              onSubmitted: (_) => _verify(prepared.factor),
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: labels.adminCode,
                errorText: _wrong ? labels.adminCodeWrong : null,
              ),
            ),
            FilledButton(
              onPressed: _busy ? null : () => _verify(prepared.factor),
              child: Text(labels.adminUnlock),
            ),
          ],
        );
      },
    );
  }
}

import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../account_controller.dart';
import '../data/account_repository.dart';

class EmailForm extends StatefulWidget {
  const EmailForm({super.key, required this.account});

  final AccountController account;

  @override
  State<EmailForm> createState() => _EmailFormState();
}

class _EmailFormState extends State<EmailForm> {
  final _form = GlobalKey<FormState>();
  final _emailField = GlobalKey<FormFieldState<String>>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _code.dispose();
    _email.dispose();
    super.dispose();
  }

  void _choose(EmailAction next) {
    _password.clear();
    _code.clear();
    widget.account.choose(next);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final pending = widget.account.email(_email.text, _password.text, _code.text);
    _password.clear();
    _code.clear();
    await pending;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final account = widget.account;
    final action = account.action;
    final busy = account.busy;
    final creating = action == EmailAction.register;
    final signingIn = action == EmailAction.signIn;
    final resetting = action == EmailAction.reset;
    final confirming = action == EmailAction.confirm;
    final title = switch (action) {
      EmailAction.signIn => l.signIn,
      EmailAction.register => l.register,
      EmailAction.confirm => l.confirmEmail,
      EmailAction.recover => l.sendRecovery,
      EmailAction.reset => l.resetPassword,
    };
    const gap = SizedBox(height: AppSpacing.section);
    return Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (signingIn || creating) ...[
              OutlinedButton(
                onPressed: busy ? null : account.google,
                child: Text(l.googleLogin),
              ),
              gap,
            ],
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            gap,
            TextFormField(
              key: _emailField,
              controller: _email,
              enabled: !busy,
              autofillHints: const [AutofillHints.email],
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              autocorrect: false,
              decoration: InputDecoration(labelText: l.email),
              validator: (input) {
                final address = input?.trim() ?? '';
                return address.length <= 254 &&
                        RegExp(r'^[^\s@]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
                            .hasMatch(address)
                    ? null
                    : l.invalidEmail;
              },
            ),
            if (confirming || resetting) ...[
              gap,
              TextFormField(
                key: const ValueKey('verification-code'),
                controller: _code,
                enabled: !busy,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: const [AutofillHints.oneTimeCode],
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: l.emailCode),
                validator: (v) => RegExp(r'^[0-9]{6,10}$').hasMatch(v?.trim() ?? '')
                    ? null
                    : l.invalidCode,
              ),
            ],
            if (creating || signingIn || resetting) ...[
              gap,
              TextFormField(
                key: ValueKey(action),
                controller: _password,
                enabled: !busy,
                autofillHints: [
                  signingIn ? AutofillHints.password : AutofillHints.newPassword,
                ],
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: resetting ? l.newPassword : l.password,
                  helperText: signingIn ? null : l.passwordRule,
                  helperMaxLines: 5,
                  errorMaxLines: 5,
                ),
                validator: (v) {
                  final value = v ?? '';
                  if (value.isEmpty) return l.requiredField;
                  if (!signingIn && (value.runes.length < 12 ||
                      utf8.encode(value).length > 72)) {
                    return l.passwordRule;
                  }
                  return null;
                },
              ),
            ],
            gap,
            FilledButton(onPressed: busy ? null : _submit, child: Text(title)),
            if (signingIn) ...[
              TextButton(
                onPressed: busy ? null : () => _choose(EmailAction.register),
                child: Text(l.register),
              ),
              TextButton(
                onPressed: busy ? null : () => _choose(EmailAction.recover),
                child: Text(l.forgot),
              ),
              TextButton(
                onPressed: busy ? null : () => _choose(EmailAction.confirm),
                child: Text(l.confirmEmail),
              ),
            ] else ...[
              if (confirming)
                TextButton(
                  onPressed: busy ? null : () {
                    if (_emailField.currentState!.validate()) {
                      account.resend(_email.text);
                    }
                  },
                  child: Text(l.resend),
                ),
              TextButton(
                onPressed: busy ? null : () => _choose(EmailAction.signIn),
                child: Text(l.signIn),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

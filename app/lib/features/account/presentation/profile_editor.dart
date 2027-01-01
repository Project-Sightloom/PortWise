import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../account_controller.dart';
import '../domain/member_profile.dart';

String rankLabel(AppLocalizations l, Rank rank) => switch (rank) {
  Rank.deck => l.deck,
  Rank.engine => l.engine,
  Rank.electrical => l.electrical,
  Rank.catering => l.catering,
  Rank.other => l.otherRank,
};

class ProfileEditor extends StatefulWidget {
  const ProfileEditor({
    super.key,
    required this.account,
    required this.profile,
    required this.close,
  });

  final AccountController account;
  final MemberProfile profile;
  final VoidCallback close;

  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.profile.complete
        ? widget.profile.name
        : widget.account.suggestedName ?? '',
  );
  late bool _sailor = widget.profile.seafarer;
  late Rank? _rank = widget.profile.rank;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await widget.account.save(_name.text, _sailor, _rank);
    if (mounted && widget.account.issue == null) widget.close();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final busy = widget.account.busy;
    const gap = SizedBox(height: AppSpacing.section);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.profileDetails, style: Theme.of(context).textTheme.titleMedium),
          gap,
          TextFormField(
            controller: _name,
            enabled: !busy,
            autocorrect: false,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l.fullName, errorMaxLines: 4),
            validator: (name) => MemberProfile.validName(name ?? '') ? null : l.invalidName,
          ),
          gap,
          DropdownButtonFormField<bool>(
            initialValue: _sailor,
            isExpanded: true,
            itemHeight: null,
            decoration: InputDecoration(labelText: l.role),
            items: [
              DropdownMenuItem(value: false, child: Text(l.visitor)),
              DropdownMenuItem(value: true, child: Text(l.seafarer)),
            ],
            onChanged: busy ? null : (value) => setState(() {
              _sailor = value == true;
              if (!_sailor) _rank = null;
            }),
          ),
          if (_sailor) ...[
            gap,
            DropdownButtonFormField<String>(
              initialValue: _rank?.name ?? '',
              isExpanded: true,
              itemHeight: null,
              decoration: InputDecoration(labelText: l.rank),
              items: [
                DropdownMenuItem(value: '', child: Text(l.noChoice)),
                for (final rank in Rank.values)
                  DropdownMenuItem(value: rank.name, child: Text(rankLabel(l, rank))),
              ],
              onChanged: busy ? null : (value) {
                _rank = value == null || value.isEmpty ? null : Rank.values.byName(value);
              },
            ),
            gap,
            Text(l.roleNote),
          ],
          if (widget.profile.review != Review.none) ...[gap, Text(l.reviewReset)],
          gap,
          FilledButton(onPressed: busy ? null : _save, child: Text(l.saveProfile)),
          if (widget.profile.complete)
            TextButton(
              onPressed: busy ? null : widget.close,
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
        ],
      ),
    );
  }
}

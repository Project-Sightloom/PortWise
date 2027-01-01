import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../legal/presentation/developer_contact.dart';
import '../onboarding_controller.dart';
import 'language_selection.dart';
import 'port_arrival.dart';

class PrivacyReview extends StatefulWidget {
  const PrivacyReview({super.key, required this.flow});

  final OnboardingController flow;

  @override
  State<PrivacyReview> createState() => _PrivacyReviewState();
}

class _PrivacyReviewState extends State<PrivacyReview> {
  bool _notice = false;
  bool _terms = false;
  bool _left = false;

  void _leave() {
    setState(() {
      _notice = false;
      _terms = false;
      _left = true;
    });
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const gap = SizedBox(height: AppSpacing.section);
    return Scaffold(
      body: ReadingBody(
        title: l.privacy,
        actions: const [SosButton()],
        intro: _left
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (MediaQuery.sizeOf(context).width >= AppSpacing.medium)
                    const SizedBox(
                      height: 310,
                      child: Center(child: PortArrival(still: true)),
                    ),
                  LanguageSelection(
                    value: widget.flow.language,
                    onChanged: widget.flow.setLanguage,
                  ),
                  gap,
                  Text(l.summary, style: theme.textTheme.titleMedium),
                  gap,
                  Text(l.privacyShort),
                  gap,
                  const DeveloperContact(),
                ],
              ),
        child: _left
            ? Column(
                children: [
                  Text(l.left),
                  gap,
                  TextButton(
                    onPressed: () => setState(() => _left = false),
                    child: Text(l.review),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final link in [
                    (l.privacy, AppRouter.privacy),
                    (l.terms, AppRouter.terms),
                  ])
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(link.$1),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed(context, link.$2),
                    ),
                  const Divider(),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(l.acknowledge),
                    value: _notice,
                    onChanged: (value) => setState(() => _notice = value == true),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(l.agree),
                    value: _terms,
                    onChanged: (value) => setState(() => _terms = value == true),
                  ),
                  gap,
                  FilledButton(
                    onPressed: _notice && _terms ? widget.flow.acknowledge : null,
                    child: Text(l.nextStep),
                  ),
                  TextButton(onPressed: _leave, child: Text(l.leave)),
                ],
              ),
      ),
    );
  }
}

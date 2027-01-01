import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

class DeveloperContact extends StatelessWidget {
  const DeveloperContact({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(AppLocalizations.of(context).support),
      const SelectableText('MSDDIRTBAGS', textDirection: TextDirection.ltr),
      const SelectableText(
        'R.NAVYRIX@GMAIL.COM',
        textDirection: TextDirection.ltr,
      ),
    ],
  );
}

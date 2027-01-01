import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';

class SosButton extends StatelessWidget {
  const SosButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
    onPressed: () => Navigator.of(context).pushNamed<void>(AppRouter.emergency),
    child: const Text('SOS', semanticsLabel: 'SOS emergency help'),
  );
}

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';

/// Fills the screen with a translation, to hold up to a driver or shopkeeper.
class LargeTextView extends StatelessWidget {
  const LargeTextView({super.key, required this.text, required this.direction});

  final String text;
  final TextDirection direction;

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: AlignmentDirectional.centerEnd,
            child: CloseButton(),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  textDirection: direction,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

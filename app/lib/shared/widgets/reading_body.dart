import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

class ReadingBody extends StatelessWidget {
  const ReadingBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.readingWidth),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    ),
  );
}

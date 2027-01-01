import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../l10n/app_localizations.dart';
import 'arrival_video.dart';

class PortArrival extends StatelessWidget {
  const PortArrival({super.key, this.onFinished, this.still = false});

  static const asset = 'assets/splash/portwise-splash.png';

  final VoidCallback? onFinished;
  final bool still;

  Widget _placeholder() =>
      Center(child: Image.asset('assets/branding/portwise.png', width: 108));

  Widget _picture() => Image.asset(
    asset,
    fit: BoxFit.contain,
    gaplessPlayback: true,
    errorBuilder: (context, error, stack) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) onFinished?.call();
      });
      return _placeholder();
    },
  );

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: AppLocalizations.of(context).arrivalDescription,
    child: ExcludeSemantics(
      child: still
          ? AspectRatio(aspectRatio: 852 / 1846, child: _picture())
          : ArrivalVideo(
              poster: _picture(),
              reduced: AppMotion.reduced(context),
              onFinished: onFinished,
            ),
    ),
  );
}

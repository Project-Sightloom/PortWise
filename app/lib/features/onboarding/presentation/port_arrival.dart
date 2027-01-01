import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../l10n/app_localizations.dart';
import 'arrival_scene.dart';

class PortArrival extends StatelessWidget {
  const PortArrival({super.key, this.onFinished, this.still = false});

  static const asset = 'assets/splash/portwise-splash.png';

  final VoidCallback? onFinished;
  final bool still;

  Widget _placeholder() => Center(
    child: Image.asset('assets/branding/portwise.png', width: 108),
  );

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    return Semantics(
      image: true,
      label: AppLocalizations.of(context).arrivalDescription,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: 852 / 1846,
          child: Image.asset(
            asset,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stack) {
              if (onFinished != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted) onFinished?.call();
                });
              }
              return _placeholder();
            },
            frameBuilder: (context, image, frame, synchronous) {
              if (frame == null) return _placeholder();
              if (still || (reduced && onFinished == null)) return image;
              return ArrivalScene(
                image: image,
                reduced: reduced,
                onFinished: onFinished,
              );
            },
          ),
        ),
      ),
    );
  }
}

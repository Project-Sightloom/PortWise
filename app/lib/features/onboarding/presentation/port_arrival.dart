import 'dart:ui' show Shader;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../l10n/app_localizations.dart';
import 'vessel_clip.dart';
import 'water_glints.dart';

/// All viewports share a single decoded image. Only the harbour moves.
/// The top 42% contains the lockup and the bottom 9% includes the credit.
class PortArrival extends StatelessWidget {
  const PortArrival({super.key});

  static const _art = 'assets/splash/portwise-splash.png';

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Semantics(
      image: true,
      label: labels.arrivalDescription,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: 852 / 1846,
          child: Image.asset(
            _art,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stack) => Center(
              child: Image.asset('assets/branding/portwise.png', width: 108),
            ),
            frameBuilder: (context, image, frame, synchronous) {
              if (frame == null) {
                return Center(
                  child: Image.asset('assets/branding/portwise.png', width: 108),
                );
              }
              if (AppMotion.reduced(context)) return image;
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 1800),
                curve: Curves.easeOutCubic,
                builder: (context, t, child) => t == 1 ? image : Stack(
                  fit: StackFit.expand,
                  children: [
                    Opacity(opacity: 0.35 + 0.65 * t, child: image),
                    ClipRect(
                      child: ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: _sceneMask,
                        child: Transform.scale(
                          alignment: const Alignment(0.65, 0.23),
                          scale: 1.032 - 0.032 * t,
                          child: CustomPaint(
                            foregroundPainter: WaterGlints(t),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                image,
                                Transform.scale(
                                  alignment: const Alignment(-0.31, 0.37),
                                  scale: 1.042 - 0.042 * t,
                                  child: ClipPath(
                                    clipper: const VesselClip(),
                                    child: image,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  static Shader _sceneMask(Rect bounds) => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Colors.white, Colors.white, Colors.transparent],
    stops: [0.42, 0.46, 0.87, 0.91],
  ).createShader(bounds);
}

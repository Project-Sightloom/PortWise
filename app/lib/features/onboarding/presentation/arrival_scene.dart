import 'dart:ui' show Shader;

import 'package:material_ui/material_ui.dart';

import 'vessel_clip.dart';
import 'water_glints.dart';

/// Mounted only once a decoded frame is available. The title and credit
/// remain anchored while the harbour moves within the middle band.
class ArrivalScene extends StatefulWidget {
  const ArrivalScene({
    super.key,
    required this.image,
    required this.reduced,
    this.onFinished,
  });

  final Widget image;
  final bool reduced;
  final VoidCallback? onFinished;

  @override
  State<ArrivalScene> createState() => _ArrivalSceneState();
}

class _ArrivalSceneState extends State<ArrivalScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _playback;

  @override
  void initState() {
    super.initState();
    _playback = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
      // Keep the same reading time for the still without animating its pixels.
      animationBehavior: AnimationBehavior.preserve,
    );
    _playback.forward().then((_) {
      if (mounted) widget.onFinished?.call();
    });
  }

  @override
  void dispose() {
    _playback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.reduced) return widget.image;
    return AnimatedBuilder(
      animation: _playback,
      builder: (context, child) {
        if (_playback.isCompleted) return widget.image;
        return _scene(
          widget.image,
          Curves.easeOutCubic.transform(_playback.value),
        );
      },
    );
  }

  Widget _scene(Widget image, double t) {
    return Stack(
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
    );
  }

  static Shader _sceneMask(Rect bounds) => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Colors.white, Colors.white, Colors.transparent],
    stops: [0.42, 0.46, 0.87, 0.91],
  ).createShader(bounds);
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import 'helm_spinner.dart';

/// The full-screen arrival clip over its first frame, with the ship's wheel
/// under the credit. Shows the still picture if motion is reduced or the clip
/// cannot play.
class ArrivalVideo extends StatefulWidget {
  const ArrivalVideo({
    super.key,
    required this.poster,
    required this.reduced,
    this.onFinished,
  });

  static const asset = 'assets/splash/portwise-splash.mp4';

  final Widget poster;
  final bool reduced;
  final VoidCallback? onFinished;

  @override
  State<ArrivalVideo> createState() => _ArrivalVideoState();
}

class _ArrivalVideoState extends State<ArrivalVideo> {
  /// Size of the artwork; the video has the same shape.
  static const _art = Size(852, 1846);

  /// Wheel diameter and centre height, as parts of the artwork.
  static const _wheel = 0.075;
  static const _wheelCentre = 0.964;

  VideoPlayerController? _video;
  Timer? _hold;
  bool _playing = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    // Keeps the system buttons from covering the wheel.
    unawaited(
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky),
    );
    if (widget.reduced) {
      _finishAfterHold();
    } else {
      unawaited(_start());
    }
  }

  Future<void> _start() async {
    final video = VideoPlayerController.asset(
      ArrivalVideo.asset,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _video = video;
    try {
      await video.initialize();
      if (!mounted) return;
      await video.setVolume(0);
      video.addListener(_watch);
      await video.play();
      if (mounted) setState(() => _playing = true);
    } catch (_) {
      // Unsupported decoder or platform: the still picture stays.
      if (mounted) _finishAfterHold();
    }
  }

  void _watch() {
    final value = _video!.value;
    if (value.hasError) {
      _finishAfterHold();
    } else if (value.isCompleted) {
      _finish();
    }
  }

  /// Gives the still picture time to be seen.
  void _finishAfterHold() {
    _hold ??= Timer(const Duration(milliseconds: 1800), _finish);
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    widget.onFinished?.call();
  }

  @override
  void dispose() {
    _hold?.cancel();
    _video?.dispose();
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      // Phones fill the screen, trimming the sky or sides, never the credit.
      // Wide windows show the whole picture.
      final wide = bounds.maxWidth / bounds.maxHeight > 0.62;
      final diameter = _art.width * _wheel;
      return ClipRect(
        child: FittedBox(
          fit: wide ? BoxFit.contain : BoxFit.cover,
          alignment: Alignment.bottomCenter,
          child: SizedBox.fromSize(
            size: _art,
            child: Stack(
              fit: StackFit.expand,
              children: [
                widget.poster,
                if (_playing) VideoPlayer(_video!),
                Positioned(
                  left: (_art.width - diameter) / 2,
                  top: _art.height * _wheelCentre - diameter / 2,
                  width: diameter,
                  height: diameter,
                  child: HelmSpinner(reduced: widget.reduced),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

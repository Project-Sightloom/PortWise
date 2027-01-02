import 'dart:async';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The back camera, released whenever the app is not on screen. Without a
/// camera or permission it says so, and the screen's other controls still work.
class CameraView extends StatefulWidget {
  const CameraView({super.key, this.onReady, this.overlay});

  /// Called with the camera, and with null when it is released.
  final ValueChanged<CameraController?>? onReady;
  final Widget? overlay;

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> with WidgetsBindingObserver {
  CameraController? _camera;
  bool _failed = false;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_open());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Permission may have been granted in Settings meanwhile.
      if (_camera == null) unawaited(_open());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _close();
    }
  }

  Future<void> _open() async {
    if (_opening) return;
    _opening = true;
    CameraController? camera;
    try {
      final cameras = await availableCameras();
      final back = cameras.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      camera = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await camera.initialize();
      if (!mounted) {
        await camera.dispose();
      } else {
        setState(() {
          _camera = camera;
          _failed = false;
        });
        widget.onReady?.call(camera);
      }
    } catch (_) {
      await camera?.dispose();
      if (mounted) setState(() => _failed = true);
    }
    _opening = false;
  }

  void _close() {
    final camera = _camera;
    if (camera == null) return;
    widget.onReady?.call(null);
    setState(() => _camera = null);
    unawaited(camera.dispose());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_camera?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (camera != null)
          Center(child: CameraPreview(camera))
        else if (_failed)
          Center(child: Text(AppLocalizations.of(context).cameraUnavailable))
        else
          const Center(child: CircularProgressIndicator()),
        ?widget.overlay,
      ],
    );
  }
}

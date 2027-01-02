import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/camera_view.dart';
import '../../../shared/widgets/sos_button.dart';
import '../data/captured_photo.dart';
import '../data/text_scanner.dart';

/// Takes one photo of a sign or menu and hands back its text. The photo is
/// deleted as soon as it has been read.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, required this.onText, this.scanner = scanText});

  final ValueChanged<String> onText;
  final TextScanner scanner;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  CameraController? _camera;
  ScanScript _script = ScanScript.latin;
  bool _busy = false;
  String? _message;

  Future<void> _capture() async {
    final camera = _camera;
    if (camera == null) return;
    final labels = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _message = null;
    });
    String text = '';
    var failed = false;
    try {
      final photo = await camera.takePicture();
      try {
        text = (await widget.scanner(photo.path, _script)).trim();
      } finally {
        await deletePhoto(photo.path);
      }
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    if (failed || text.isEmpty) {
      setState(() {
        _busy = false;
        _message = labels.scanNothing;
      });
      return;
    }
    widget.onText(text);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(labels.trScan),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: AppSpacing.small),
            child: SosButton(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.small),
              child: Text(labels.photoRules),
            ),
            Expanded(
              child: CameraView(
                onReady: (camera) {
                  if (mounted) setState(() => _camera = camera);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: AppSpacing.small,
                    children: [
                      for (final (script, name) in const [
                        (ScanScript.latin, 'English / Latin'),
                        (ScanScript.devanagari, 'हिन्दी / मराठी'),
                      ])
                        ChoiceChip(
                          label: Text(name),
                          selected: _script == script,
                          onSelected: (_) => setState(() => _script = script),
                        ),
                    ],
                  ),
                  if (_message case final message?) Text(message),
                  FilledButton.icon(
                    onPressed: _camera == null || _busy ? null : _capture,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: Text(labels.scanCapture),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

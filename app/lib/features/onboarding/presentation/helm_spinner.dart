import 'package:material_ui/material_ui.dart';

/// A ship's wheel that turns while the app opens. Still when motion is reduced.
class HelmSpinner extends StatefulWidget {
  const HelmSpinner({super.key, required this.reduced});

  static const asset = 'assets/splash/ship-wheel.png';

  final bool reduced;

  @override
  State<HelmSpinner> createState() => _HelmSpinnerState();
}

class _HelmSpinnerState extends State<HelmSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reduced) _turn.repeat();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _turn,
    child: Image.asset(HelmSpinner.asset, filterQuality: FilterQuality.medium),
  );
}

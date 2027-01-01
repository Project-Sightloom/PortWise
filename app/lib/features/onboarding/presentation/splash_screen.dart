import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/sos_button.dart';
import 'port_arrival.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.preview = false, this.onFinished});

  final bool preview;
  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: AppColors.launchNavy,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (preview)
            const PortArrival()
          else
            Semantics(
              button: true,
              hint: AppLocalizations.of(context).nextStep,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onFinished,
                child: PortArrival(onFinished: onFinished),
              ),
            ),
          // The picture runs to every edge; only the controls stay inset.
          SafeArea(
            child: Align(
              alignment: AlignmentDirectional.topEnd,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.small),
                child: Row(
                  children: [
                    if (preview) const BackButton(color: AppColors.daySurface),
                    const Spacer(),
                    const SosButton(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

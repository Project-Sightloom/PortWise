import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../account/account_controller.dart';
import '../../home/presentation/home_screen.dart';
import '../onboarding_controller.dart';
import 'permission_education.dart';
import 'privacy_review.dart';
import 'splash_screen.dart';
import 'welcome_screen.dart';

class LaunchGate extends StatelessWidget {
  const LaunchGate({super.key, required this.flow, this.account});

  final OnboardingController flow;
  final AccountController? account;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: flow,
    builder: (context, child) {
      final page = switch (flow.step) {
        LaunchStep.loading => const SplashScreen(),
        LaunchStep.review => PrivacyReview(flow: flow),
        LaunchStep.permissions => PermissionEducation(flow: flow),
        LaunchStep.welcome => WelcomeScreen(flow: flow),
        LaunchStep.home => HomeScreen(
          showSettings: true,
          account: account,
          sessionOnly: flow.sessionOnly,
        ),
      };
      final opening = flow.step == LaunchStep.review ||
          flow.step == LaunchStep.home;
      final duration = opening && !AppMotion.reduced(context)
          ? const Duration(milliseconds: 520)
          : AppMotion.duration(context);
      return AnimatedSwitcher(
        duration: duration,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: AnimatedBuilder(
            animation: animation,
            child: child,
            builder: (context, child) {
              final leaving = animation.status == AnimationStatus.reverse;
              return ExcludeFocus(
                excluding: leaving,
                child: IgnorePointer(ignoring: leaving, child: child),
              );
            },
          ),
        ),
        child: page,
      );
    },
  );
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../account/account_controller.dart';
import '../../home/presentation/home_screen.dart';
import '../../shell/presentation/main_shell.dart';
import '../onboarding_controller.dart';
import 'permission_education.dart';
import 'privacy_review.dart';
import 'splash_screen.dart';
import 'welcome_screen.dart';

class LaunchGate extends StatefulWidget {
  const LaunchGate({super.key, required this.flow, this.account});

  final OnboardingController flow;
  final AccountController? account;

  @override
  State<LaunchGate> createState() => _LaunchGateState();
}

class _LaunchGateState extends State<LaunchGate> {
  bool _arrivalFinished = false;
  late final Timer _watchdog;

  @override
  void initState() {
    super.initState();
    // Only a safety bound for a stalled decoder. Normal launch follows the
    // scene's completion callback, or an explicit tap to skip.
    _watchdog = Timer(const Duration(seconds: 8), _finishArrival);
  }

  void _finishArrival() {
    if (!mounted || _arrivalFinished) return;
    _watchdog.cancel();
    setState(() => _arrivalFinished = true);
  }

  @override
  void dispose() {
    _watchdog.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.flow,
    builder: (context, child) {
      final flow = widget.flow;
      final step = _arrivalFinished ? flow.step : LaunchStep.loading;
      final page = switch (step) {
        LaunchStep.loading => SplashScreen(onFinished: _finishArrival),
        LaunchStep.review => PrivacyReview(flow: flow),
        LaunchStep.permissions => PermissionEducation(flow: flow),
        LaunchStep.welcome => WelcomeScreen(flow: flow),
        LaunchStep.home => MainShell(
          home: HomeScreen(
            showSettings: true,
            account: widget.account,
            sessionOnly: flow.sessionOnly,
            homeCurrency: flow.preferences.currency,
          ),
        ),
      };
      final opening = step == LaunchStep.review || step == LaunchStep.home;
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

import 'package:flutter/material.dart';

import '../../features/emergency/presentation/emergency_screen.dart';

class SosButton extends StatelessWidget {
  const SosButton({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const EmergencyScreen()),
    ),
    child: const Text('SOS'),
  );
}

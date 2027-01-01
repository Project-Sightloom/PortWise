import 'package:flutter/material.dart';

import '../../../shared/widgets/sos_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('PortWise'), actions: const [SosButton()]),
    body: const SafeArea(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Port information is unavailable. No verified port data is loaded.'),
      ),
    ),
  );
}

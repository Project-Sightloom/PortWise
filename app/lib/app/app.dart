import 'package:flutter/material.dart';

import '../features/home/presentation/home_screen.dart';

class PortWiseApp extends StatelessWidget {
  const PortWiseApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    title: 'PortWise',
    debugShowCheckedModeBanner: false,
    home: HomeScreen(),
  );
}

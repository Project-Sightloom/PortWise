import 'package:material_ui/material_ui.dart';

import 'router.dart';

class PortWiseApp extends StatelessWidget {
  const PortWiseApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PortWise',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.light(),
    darkTheme: ThemeData.dark(),
    onGenerateRoute: AppRouter.generate,
  );
}

import 'package:material_ui/material_ui.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Emergency help')),
    body: const SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Text(
          'Verified local emergency contacts are unavailable. '
          'This app cannot contact emergency services yet. '
          'If you are aboard, alert the ship crew. '
          'If ashore, seek help from local emergency services or nearby port staff.',
        ),
      ),
    ),
  );
}

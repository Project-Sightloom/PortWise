import 'package:material_ui/material_ui.dart';

import '../../../core/data/local_read_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../../shared/widgets/theme_selector.dart';
import '../data/empty_port_local_store.dart';
import '../data/port_repository.dart';
import '../domain/port_summary.dart';
import 'harbour_heading.dart';
import 'port_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.repository = const PortRepository(EmptyPortLocalStore()),
  });

  final PortRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<LocalReadResult<PortSummary>> _port;

  @override
  void initState() {
    super.initState();
    _port = widget.repository.readSelectedPort();
  }

  void _retry() {
    setState(() {
      _port = widget.repository.readSelectedPort();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ReadingBody(
      title: AppLocalizations.of(context).appName,
      actions: const [ThemeSelector(), SosButton()],
      intro: const HarbourHeading(),
      child: FutureBuilder<LocalReadResult<PortSummary>>(
        future: _port,
        builder: (context, snapshot) => PortPanel(
          result: snapshot.connectionState != ConnectionState.done
              ? null
              : snapshot.data ?? const LocalReadFailure<PortSummary>(),
          onRetry: _retry,
        ),
      ),
    ),
  );
}

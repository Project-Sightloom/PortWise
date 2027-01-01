import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/data/local_read_result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../../shared/widgets/theme_selector.dart';
import '../../account/account_controller.dart';
import '../../account/presentation/account_entry.dart';
import '../data/empty_port_local_store.dart';
import '../data/port_repository.dart';
import '../domain/port_summary.dart';
import 'harbour_heading.dart';
import 'port_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.showSettings = false,
    this.account,
    this.sessionOnly = false,
    this.repository = const PortRepository(EmptyPortLocalStore()),
  });

  final PortRepository repository;
  final bool showSettings;
  final AccountController? account;
  final bool sessionOnly;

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
      actions: [
        if (widget.showSettings)
          IconButton(
            tooltip: AppLocalizations.of(context).settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, AppRouter.settingsPage),
          ),
        const ThemeSelector(),
        const SosButton(),
      ],
      intro: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HarbourHeading(),
          if (widget.account case final account?)
            AccountEntry(account: account, onlyIncomplete: true),
          if (widget.sessionOnly)
            Text(AppLocalizations.of(context).sessionOnly),
        ],
      ),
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

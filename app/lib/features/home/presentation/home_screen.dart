import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/data/local_read_result.dart';
import '../../../core/storage/text_store.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../../../shared/widgets/theme_cord.dart';
import '../../../shared/widgets/theme_selector.dart';
import '../../account/account_controller.dart';
import '../../account/presentation/account_entry.dart';
import '../../ports/presentation/port_choice.dart';
import '../../trip/presentation/active_trip_card.dart';
import '../data/empty_port_local_store.dart';
import '../data/port_repository.dart';
import '../data/sample_port_local_store.dart';
import '../domain/port_summary.dart';
import 'chosen_port_panel.dart';
import 'harbour_heading.dart';
import 'home_greeting.dart';
import 'port_clock.dart';
import 'port_panel.dart';
import 'sync_status.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.showSettings = false,
    this.account,
    this.sessionOnly = false,
    this.homeCurrency,
    this.repository = const PortRepository(EmptyPortLocalStore()),
    this.clock = DateTime.now,
    this.allowSample = kDebugMode,
  });

  final PortRepository repository;
  final bool showSettings;
  final AccountController? account;
  final bool sessionOnly;

  /// The user's own currency. US dollars when not chosen.
  final String? homeCurrency;
  final DateTime Function() clock;

  /// Whether the labelled test port can be previewed. Off in release builds.
  final bool allowSample;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late PortRepository _repository = widget.repository;
  late Future<LocalReadResult<PortSummary>> _port;
  late DateTime _checkedAt;
  final _choice = PortChoice(PreferencesTextStore(PortChoice.key));

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void dispose() {
    _choice.dispose();
    super.dispose();
  }

  void _choosePort() =>
      Navigator.pushNamed(context, AppRouter.port, arguments: _choice);

  void _read() {
    _port = _repository.readSelectedPort();
    _checkedAt = widget.clock();
  }

  void _retry() {
    if (_choice.failed) _choice.load();
    setState(_read);
  }

  void _showSample() => setState(() {
    _repository = const PortRepository(SamplePortLocalStore());
    _read();
  });

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Scaffold(
      body: ReadingBody(
        title: labels.appName,
        leading: ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.small),
            child: Image.asset('assets/branding/portwise.png', width: 32),
          ),
        ),
        actions: [
          const SosButton(),
          IconButton(
            tooltip: labels.helpSupport,
            icon: const Icon(Icons.help_outline),
            onPressed: () => Navigator.pushNamed(context, AppRouter.help),
          ),
          const ThemeCord(child: ThemeSelector()),
          if (widget.showSettings)
            IconButton(
              tooltip: labels.settings,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () =>
                  Navigator.pushNamed(context, AppRouter.settingsPage),
            ),
        ],
        intro: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeGreeting(clock: widget.clock),
            SyncStatus(checkedAt: _checkedAt, onRefresh: _retry),
            const HarbourHeading(),
            if (widget.account case final account?)
              AccountEntry(account: account, onlyIncomplete: true),
            if (widget.sessionOnly) Text(labels.sessionOnly),
          ],
        ),
        child: ListenableBuilder(
          listenable: _choice,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ActiveTripCard(clock: widget.clock),
              _portSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _portSection() => FutureBuilder<LocalReadResult<PortSummary>>(
    future: _port,
    builder: (context, snapshot) {
      final result = snapshot.connectionState != ConnectionState.done
          ? null
          : snapshot.data ?? const LocalReadFailure<PortSummary>();
      final offset = result is LocalData<PortSummary>
          ? result.value.utcOffset
          : null;
      if (result is LocalUnavailable<PortSummary>) {
        if (_choice.value case final port?) {
          return ChosenPortPanel(
            port: port,
            clock: widget.clock,
            homeCurrency: widget.homeCurrency ?? 'USD',
            onChange: _choosePort,
          );
        }
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (offset != null) ...[
            PortClock(clock: widget.clock, offsetAt: (_) => offset),
            const SizedBox(height: AppSpacing.section),
          ],
          PortPanel(
            result: result,
            onRetry: _retry,
            onSample: widget.allowSample ? _showSample : null,
            onChoose: _choice.loading || _choice.failed ? null : _choosePort,
          ),
        ],
      );
    },
  );
}

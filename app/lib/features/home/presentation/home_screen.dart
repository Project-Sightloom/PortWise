import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/data/local_read_result.dart';
import '../../../core/storage/text_store.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../account/account_controller.dart';
import '../../account/presentation/account_entry.dart';
import '../../ports/presentation/port_choice.dart';
import '../../ports/presentation/upcoming_ports.dart';
import '../../trip/presentation/active_trip_card.dart';
import '../data/empty_port_local_store.dart';
import '../data/port_repository.dart';
import '../data/sample_port_local_store.dart';
import '../domain/port_summary.dart';
import '../../ports/presentation/port_scope.dart';
import '../../ports/presentation/port_facts.dart';
import 'chosen_port_panel.dart';
import 'harbour_heading.dart';
import 'home_greeting.dart';
import 'port_clock.dart';
import 'port_panel.dart';
import 'sync_status.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.account,
    this.sessionOnly = false,
    this.homeCurrency,
    this.repository = const PortRepository(EmptyPortLocalStore()),
    this.clock = DateTime.now,
    this.allowSample = false,
  });

  final PortRepository repository;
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
  final _upcoming = UpcomingPorts(PreferencesTextStore(UpcomingPorts.key));
  PortChoice? _standalone;
  late PortChoice _choice;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _choice =
        PortScope.of(context) ??
        (_standalone ??= PortChoice(PreferencesTextStore(PortChoice.key)));
  }

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void dispose() {
    _standalone?.dispose();
    _upcoming.dispose();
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
        deck: true,
        deckStatus: SyncStatus(checkedAt: _checkedAt, onRefresh: _retry),
        intro: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListenableBuilder(
              listenable: Listenable.merge([_choice, widget.account]),
              builder: (context, _) => HarbourHeading(
                greeting: HomeGreeting(
                  port: _choice.value,
                  clock: widget.clock,
                  name: widget.account?.profile?.name,
                ),
                clock: widget.clock,
                port: _choice.value,
                choose: _choice.loading || _choice.failed ? null : _choosePort,
              ),
            ),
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
              _portSection(),
              ActiveTripCard(clock: widget.clock),
              if (_choice.value case final port?) PortFacts(port: port),
              if (_choice.value != null)
                UpcomingPortCard(choice: _choice, ports: _upcoming),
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

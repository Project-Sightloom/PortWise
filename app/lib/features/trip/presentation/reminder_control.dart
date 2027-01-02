import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/reminder_scheduler.dart';
import '../domain/return_reminders.dart';

/// The switch for return reminders, which keeps them matched to the departure
/// time as the trip changes.
class ReminderControl extends StatefulWidget {
  const ReminderControl({
    super.key,
    required this.on,
    required this.departure,
    required this.scheduler,
    required this.onChanged,
    this.clock = DateTime.now,
  });

  final bool on;
  final DateTime departure;
  final ReminderScheduler scheduler;
  final ValueChanged<bool> onChanged;
  final DateTime Function() clock;

  @override
  State<ReminderControl> createState() => _ReminderControlState();
}

class _ReminderControlState extends State<ReminderControl> {
  DateTime? _scheduled;
  bool _refused = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ReminderControl old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (!widget.on) {
      if (_scheduled != null) unawaited(widget.scheduler.cancel());
      _scheduled = null;
      return;
    }
    if (_scheduled == widget.departure) return;
    _scheduled = widget.departure;
    unawaited(_schedule(AppLocalizations.of(context)));
  }

  Future<void> _schedule(AppLocalizations labels) async {
    final ok = await widget.scheduler.replace(
      returnReminders(widget.departure, widget.clock().toUtc()),
      channel: labels.remindChannel,
      title: labels.remindTitle,
      body: (minutes) =>
          minutes == 0 ? labels.remindNow : labels.remindSoon('$minutes'),
    );
    if (mounted) setState(() => _refused = !ok);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.scheduler.supported) return const SizedBox.shrink();
    final labels = AppLocalizations.of(context);
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(labels.remindToggle),
      subtitle: Text(
        widget.on && _refused ? labels.remindRefused : labels.remindApprox,
      ),
      value: widget.on,
      onChanged: widget.onChanged,
    );
  }
}

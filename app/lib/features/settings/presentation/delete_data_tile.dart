import 'package:material_ui/material_ui.dart';

import '../../../core/storage/device_data.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/account_controller.dart';
import '../../onboarding/onboarding_controller.dart';
import '../../trip/data/reminder_scheduler.dart';
import '../../trip/presentation/trip_labels.dart';

/// Removes everything the app keeps on this device and starts again.
class DeleteDataTile extends StatefulWidget {
  const DeleteDataTile({
    super.key,
    required this.flow,
    this.account,
    this.clear = clearDeviceData,
  });

  final OnboardingController flow;
  final AccountController? account;
  final Future<void> Function() clear;

  @override
  State<DeleteDataTile> createState() => _DeleteDataTileState();
}

class _DeleteDataTileState extends State<DeleteDataTile> {
  bool _busy = false;

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _delete() async {
    final labels = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      question: labels.dataDeleteAsk,
      action: labels.dataDelete,
    );
    if (!confirmed || !mounted) return;
    final account = widget.account;
    if (account != null && (account.busy || account.signedIn)) {
      _say(labels.signOutFirst);
      return;
    }
    setState(() => _busy = true);
    var done = false;
    try {
      await PhoneReminderScheduler().cancel();
      await widget.clear();
      // Goes back to the privacy notice, which closes the screens that still
      // hold the old data.
      done = await widget.flow.clearGuest();
    } catch (_) {
      // Reported below.
    }
    if (!mounted) return;
    if (done) {
      Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      setState(() => _busy = false);
      _say(labels.dataDeleteFailed);
    }
  }

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: _busy ? null : _delete,
    child: Text(AppLocalizations.of(context).dataDelete),
  );
}

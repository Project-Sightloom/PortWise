import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/minute_ticker.dart';
import '../domain/leave_by.dart';
import '../../../core/money/money.dart';
import '../domain/route_planner.dart';
import '../domain/trip.dart';
import '../domain/trip_budget.dart';
import 'active_trip_scope.dart';
import 'trip_labels.dart';

/// The trip in progress and its spending, for Home. Empty without a trip.
class ActiveTripCard extends StatelessWidget {
  const ActiveTripCard({super.key, this.clock = DateTime.now});

  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final scope = ActiveTripScope.maybeOf(context);
    final trip = scope?.notifier?.active;
    if (scope == null || scope.notifier!.loading || scope.notifier!.failed) {
      return const SizedBox.shrink();
    }
    if (trip == null) {
      final l = AppLocalizations.of(context);
      return Card(
        child: ListTile(
          leading: const Icon(Icons.route_outlined),
          title: Text(
            l.tripNew,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Text(l.tripNoneMessage),
          trailing: const Icon(Icons.chevron_right),
          onTap: scope.onOpen,
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.section),
      child: MinuteTicker(
        clock: clock,
        builder: (context, now) => _card(context, scope, trip, now),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    ActiveTripScope scope,
    Trip trip,
    DateTime now,
  ) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final plan = planRoute(trip, now: now);
    final late = plan.spareMinutes < 0;
    final next = plan.legs.firstOrNull;
    final spent = spentBy(me, trip.expenses);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.circle,
                  size: 12,
                  color: late
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    labels.activeTrip,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: labels.tripOpen,
                  onPressed: scope.onOpen,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
            Text(
              late
                  ? labels.tripLateWarning
                  : next == null
                  ? labels.tripLeaveNow
                  : labels.tripNextStop(next.stop.name),
              style: theme.textTheme.titleMedium?.copyWith(
                color: late ? theme.colorScheme.error : null,
              ),
            ),
            Text(
              labels.tripLeaveBy(
                portTime(context, leaveBy(trip, plan), trip.portOffset),
              ),
            ),
            Text(
              '${labels.tripAllAboard}: '
              '${portDate(context, trip.allAboard, trip.portOffset)} '
              '${portTime(context, trip.allAboard, trip.portOffset)}',
            ),
            if (spent.isNotEmpty) ...[
              const Divider(),
              Row(
                children: [
                  const Icon(Icons.account_balance_wallet_outlined),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      labels.tripMySpending(
                        [
                          for (final MapEntry(:key, :value) in spent.entries)
                            formatAmount(value, key),
                        ].join(', '),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

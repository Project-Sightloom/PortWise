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
    if (scope == null || trip == null) return const SizedBox.shrink();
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
            if (spent.isNotEmpty)
              Text(
                labels.tripMySpending(
                  [
                    for (final MapEntry(:key, :value) in spent.entries)
                      formatAmount(value, key),
                  ].join(', '),
                ),
              ),
            TextButton(onPressed: scope.onOpen, child: Text(labels.tripOpen)),
          ],
        ),
      ),
    );
  }
}

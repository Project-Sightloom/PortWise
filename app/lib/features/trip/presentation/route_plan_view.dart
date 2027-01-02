import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/route_planner.dart';

import 'trip_labels.dart';

/// The ordered route with its times, warnings and return check.
class RoutePlanView extends StatelessWidget {
  const RoutePlanView({
    super.key,
    required this.plan,
    required this.portOffset,
    required this.portOffsetKnown,
    this.actions,
  });

  final RoutePlan plan;
  final Duration portOffset;
  final bool portOffsetKnown;

  /// Buttons shown under one stop.
  final Widget Function(RouteLeg leg)? actions;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final late = plan.spareMinutes < 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(labels.tripEstimateNote, style: theme.textTheme.bodySmall),
        if (!portOffsetKnown)
          Text(labels.tripZoneUnknown, style: theme.textTheme.bodySmall),
        const SizedBox(height: AppSpacing.small),
        for (final (index, leg) in plan.legs.indexed)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    '${index + 1}. ${leg.stop.name}',
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    [
                      labels.tripLegTravel('${leg.travelMinutes}'),
                      labels.tripArrive(
                        portTime(context, leg.arrival, portOffset),
                      ),
                      if (leg.waitMinutes > 0)
                        labels.tripLegWait('${leg.waitMinutes}'),
                    ].join(' · '),
                  ),
                  if (leg.closed)
                    Text(
                      labels.tripClosed,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  if (!leg.hoursKnown) Text(labels.tripHoursUnknown),
                  if (leg.visitAssumed) Text(labels.tripVisitAssumed),
                  if (leg.stop.pickup case final pickup?)
                    Text('${labels.pickupPoint}: $pickup'),
                  ?actions?.call(leg),
                ],
              ),
            ),
          ),
        for (final stop in plan.unplaced)
          Text(labels.tripNoPosition(stop.name)),
        const SizedBox(height: AppSpacing.small),
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(labels.tripReturnLeg('${plan.returnMinutes}')),
              Text(
                labels.tripBackAt(portTime(context, plan.backAt, portOffset)),
                style: theme.textTheme.titleMedium,
              ),
              Text(
                labels.tripLatestBack(
                  portTime(context, plan.latestBack, portOffset),
                ),
              ),
              Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      late ? Icons.warning_amber : Icons.check_circle_outline,
                      color: late ? theme.colorScheme.error : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: Text(
                      late
                          ? labels.tripOver('${-plan.spareMinutes}')
                          : labels.tripSpare('${plan.spareMinutes}'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/net/website.dart';
import '../../../l10n/app_localizations.dart';
import '../data/port_directory.dart';
import '../domain/port.dart';

/// Reported shore services from the bundled edition. Absence is not "no".
class PortFacts extends StatelessWidget {
  const PortFacts({super.key, required this.port, this.expanded = false});
  final Port port;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (port.wpiNumber == null) return const SizedBox.shrink();
    final services = {
      PortService.medical: labels.wpiMedical,
      PortService.water: labels.wpiWater,
      PortService.provisions: labels.wpiProvisions,
      PortService.airport: labels.wpiAirport,
      PortService.rail: labels.wpiRail,
      PortService.radio: labels.wpiRadio,
      PortService.garbage: labels.wpiGarbage,
      PortService.electricity: labels.wpiPower,
      PortService.fuel: labels.wpiFuel,
      PortService.diesel: labels.wpiDiesel,
      PortService.pilot: labels.wpiPilot,
      PortService.tugs: labels.wpiTugs,
    };
    final harbour = [
      port.harbourType,
      port.harbourSize,
    ].where((s) => s.isNotEmpty && s != 'Unknown').join(' · ');
    return Card(
      child: ExpansionTile(
        key: ValueKey(port.code),
        initiallyExpanded: expanded,
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        leading: const Icon(Icons.anchor_outlined),
        title: Text(labels.wpiDetails, style: theme.textTheme.titleSmall),
        subtitle: Text(port.reference),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        children: [
          Text(
            port.sourceName.isEmpty ? port.name : port.sourceName,
            style: theme.textTheme.titleMedium,
          ),
          if (port.aliases.isNotEmpty) Text(port.aliases),
          if (port.waterBody.isNotEmpty) Text(port.waterBody),
          if (harbour.isNotEmpty) Text(harbour),
          SelectableText(
            '${port.latitude.toStringAsFixed(5)}, ${port.longitude.toStringAsFixed(5)}',
            textDirection: TextDirection.ltr,
          ),
          Text(port.zone ?? labels.wpiNoZone, style: theme.textTheme.bodySmall),
          const Divider(),
          for (final item in services.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: Text(item.value)),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: Text(
                      switch (port.offers(item.key)) {
                        true => labels.wpiYes,
                        false => labels.wpiNo,
                        null => labels.notKnown,
                      },
                      textAlign: TextAlign.end,
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
          const Divider(),
          Text(labels.wpiCaution, style: theme.textTheme.bodySmall),
          TextButton.icon(
            onPressed: () =>
                openWebsite(Uri.https('msi.nga.mil', '/Publications/WPI')),
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(
              'NGA · World Port Index · Pub. 150\n${labels.wpiSnapshot} $wpiArchiveDate',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

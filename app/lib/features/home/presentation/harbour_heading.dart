import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/minute_ticker.dart';
import '../../ports/domain/port.dart';
import '../domain/port_time.dart';
import 'clock_text.dart';

/// Reuses the owner's harbour artwork, cropping the launch lettering.
class HarbourHeading extends StatelessWidget {
  const HarbourHeading({
    super.key,
    required this.greeting,
    required this.clock,
    required this.port,
    required this.choose,
  });
  final Widget greeting;
  final DateTime Function() clock;
  final Port? port;
  final VoidCallback? choose;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selected = port;
    final type = theme.textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/splash/portwise-splash.png',
              excludeFromSemantics: true,
              fit: BoxFit.cover,
              alignment: const Alignment(0, .48),
            ),
          ),
          Positioned.fill(
            child: ColoredBox(color: Colors.black.withValues(alpha: .18)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: const Color(0xA6001A32),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  child: greeting,
                ),
              ),
              const SizedBox(height: 84),
              Material(
                color: const Color(0xDE031D33),
                child: InkWell(
                  onTap: choose,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    selected?.name ?? l.localGuide,
                                    style: type.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (choose != null)
                                  const Icon(
                                    Icons.keyboard_arrow_down,
                                    color: Colors.white,
                                  ),
                              ],
                            ),
                            if (selected != null)
                              Text(
                                '${selected.country} · ${selected.identifier}',
                                style: type.bodyMedium?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        ),
                        if (selected != null)
                          MinuteTicker(
                            clock: clock,
                            builder: (context, now) {
                              final offset = selected.offsetAt(now);
                              if (offset == null) {
                                return const SizedBox.shrink();
                              }
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    clockText(portLocalTime(now, offset)),
                                    textDirection: TextDirection.ltr,
                                    style: type.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    formatUtcOffset(offset),
                                    textDirection: TextDirection.ltr,
                                    style: type.bodySmall?.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

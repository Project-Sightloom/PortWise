import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../l10n/app_localizations.dart';
import 'sos_button.dart';
import 'theme_selector.dart';
import 'theme_cord.dart';

class DeckHeader extends StatelessWidget {
  const DeckHeader({super.key, this.status});
  final Widget? status;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).height < 450;
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: Column(
            verticalDirection: VerticalDirection.up,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: 10,
                    end: 3,
                    top: 3,
                    bottom: 3,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child:
                            status ??
                            Row(
                              children: [
                                const Icon(Icons.cloud_done_outlined),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    l.localGuide,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelLarge,
                                  ),
                                ),
                              ],
                            ),
                      ),
                      const FocusTraversalOrder(
                        order: NumericFocusOrder(0),
                        child: SosButton(),
                      ),
                    ],
                  ),
                ),
              ),
              if (!compact)
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.asset(
                        'assets/branding/portwise.png',
                        width: 36,
                        height: 36,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            l.appName,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l.helpSupport,
                      icon: const Icon(Icons.help_outline),
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRouter.help),
                    ),
                    const ThemeCord(child: ThemeSelector()),
                    IconButton(
                      tooltip: l.settings,
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRouter.settingsPage),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

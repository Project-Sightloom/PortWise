import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../explore/domain/trip_selection.dart';
import '../../explore/presentation/explore_screen.dart';
import 'coming_soon_screen.dart';
import 'curved_dock.dart';
import 'dock_item.dart';

/// The five main sections. Home stays alive while another tab is shown.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.home});

  final Widget home;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _home = 2;
  static const _explore = 3;
  int _selected = _home;

  /// Held here so picks survive switching tabs.
  final _trip = TripSelection();

  @override
  void dispose() {
    _trip.dispose();
    super.dispose();
  }

  void _select(int index) => setState(() => _selected = index);

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final items = [
      DockItem(labels.navPlan, Icons.event_note_outlined),
      DockItem(labels.navCommunity, Icons.forum_outlined),
      DockItem(labels.navHome, Icons.home_outlined),
      DockItem(labels.navExplore, Icons.explore_outlined),
      DockItem(labels.navSaved, Icons.bookmark_border),
    ];
    final current = items[_selected];
    // Back returns to Home before it leaves the app.
    return PopScope(
      canPop: _selected == _home,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _select(_home);
      },
      child: Scaffold(
        // Home and Explore stay alive; the rest are placeholders.
        body: IndexedStack(
          index: switch (_selected) {
            _home => 0,
            _explore => 1,
            _ => 2,
          },
          children: [
            widget.home,
            ExploreScreen(trip: _trip),
            if (_selected == _home || _selected == _explore)
              const SizedBox.shrink()
            else
              ComingSoonScreen(title: current.label, icon: current.icon),
          ],
        ),
        bottomNavigationBar: CurvedDock(
          items: items,
          selected: _selected,
          onSelected: _select,
        ),
      ),
    );
  }
}

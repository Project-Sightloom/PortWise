import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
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
  int _selected = _home;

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
        body: IndexedStack(
          index: _selected == _home ? 0 : 1,
          children: [
            widget.home,
            if (_selected == _home)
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

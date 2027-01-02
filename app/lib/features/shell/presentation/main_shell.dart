import 'package:material_ui/material_ui.dart';

import '../../../core/storage/text_store.dart';
import '../../../l10n/app_localizations.dart';
import '../../community/data/community_server.dart';
import '../../community/presentation/community_screen.dart';
import '../../community/presentation/draft_controller.dart';
import '../../explore/data/place_id_preferences.dart';
import '../../explore/domain/explore_picks.dart';
import '../../explore/domain/place_list.dart';
import '../../explore/presentation/explore_screen.dart';
import '../../saved/presentation/collections_controller.dart';
import '../../saved/presentation/saved_screen.dart';
import '../../trip/data/trip_store.dart';
import '../../trip/presentation/active_trip_scope.dart';
import '../../trip/presentation/plan_screen.dart';
import '../../trip/presentation/trip_controller.dart';
import '../../ports/presentation/port_choice.dart';
import '../../ports/presentation/port_scope.dart';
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
  static const _plan = 0;
  static const _community = 1;
  static const _home = 2;
  static const _explore = 3;
  int _selected = _home;

  /// Held here so picks survive switching tabs, and saved on the device.
  final _picks = ExplorePicks(
    trip: PlaceList(PlaceIdPreferences(PlaceIdPreferences.trip)),
    saved: PlaceList(PlaceIdPreferences(PlaceIdPreferences.saved)),
  );

  final _port = PortChoice(PreferencesTextStore(PortChoice.key));
  final _trips = TripController(TripPreferences());
  final _savedPosts = PlaceList(PlaceIdPreferences('community.saved'));
  final _drafts = DraftController(PreferencesTextStore(DraftController.key));
  final _collections = CollectionsController(
    PreferencesTextStore(CollectionsController.key),
  );

  @override
  void dispose() {
    _port.dispose();
    _trips.dispose();
    _savedPosts.dispose();
    _drafts.dispose();
    _collections.dispose();
    _picks.dispose();
    super.dispose();
  }

  void _select(int index) => setState(() => _selected = index);

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final items = [
      DockItem(labels.navPlan, Icons.route_outlined),
      DockItem(labels.navCommunity, Icons.groups_outlined),
      DockItem(labels.navHome, Icons.home_outlined),
      DockItem(labels.navExplore, Icons.explore_outlined),
      DockItem(labels.navSaved, Icons.bookmark_border),
    ];
    // Back returns to Home before it leaves the app.
    return PopScope(
      canPop: _selected == _home,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _select(_home);
      },
      child: Scaffold(
        // Home and Explore stay alive. The others are rebuilt on each visit;
        // what they keep lives in the controllers above.
        body: PortScope(
          choice: _port,
          child: IndexedStack(
            index: switch (_selected) {
              _home => 0,
              _explore => 1,
              _ => 2,
            },
            children: [
              ActiveTripScope(
                controller: _trips,
                onOpen: () => _select(_plan),
                child: widget.home,
              ),
              ExploreScreen(
                visible: _selected == _explore,
                picks: _picks,
                onPlan: () => _select(_plan),
              ),
              switch (_selected) {
                _plan => PlanScreen(controller: _trips, picks: _picks),
                _community => CommunityScreen(
                  savedPosts: _savedPosts,
                  drafts: _drafts,
                ),
                _home || _explore => const SizedBox.shrink(),
                _ => SavedScreen(
                  picks: _picks,
                  savedPosts: _savedPosts,
                  collections: _collections,
                  trips: _trips,
                  loadPosts: const CommunityServer().feed,
                ),
              },
            ],
          ),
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

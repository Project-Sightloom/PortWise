import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/stored_failure.dart';
import '../../community/data/post_loader.dart';
import '../../community/data/sample_posts.dart';
import '../../community/domain/post.dart';
import '../../community/presentation/post_card.dart';
import '../../explore/data/place_loader.dart';
import '../../explore/data/sample_places.dart';
import '../../explore/domain/explore_picks.dart';
import '../../explore/domain/place.dart';
import '../../explore/domain/place_list.dart';
import '../../explore/presentation/place_labels.dart';
import '../../trip/presentation/past_trip_tile.dart';
import '../../trip/presentation/trip_controller.dart';
import 'collection_menu.dart';
import 'collections_controller.dart';

/// The user's own library: saved places and posts, groups and past trips. It
/// reads only what is on the device and what is already loaded.
class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    required this.picks,
    required this.savedPosts,
    required this.collections,
    required this.trips,
    this.loadPlaces = loadPlacesDirectory,
    this.loadPosts = noCommunityPosts,
    this.allowSample = false,
  });

  final ExplorePicks picks;
  final PlaceList savedPosts;
  final CollectionsController collections;
  final TripController trips;
  final PlaceLoader loadPlaces;
  final PostLoader loadPosts;
  final bool allowSample;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final _name = TextEditingController();
  List<Place> _places = const [];
  List<Post> _posts = const [];
  String _text = '';
  bool _loadingPlaces = true;
  bool _loadingPosts = true;
  bool _failed = false;

  /// The group being shown, or null for everything.
  String? _collection;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_loadingPlaces && !_loadingPosts) {
      setState(() {
        _loadingPlaces = _loadingPosts = true;
        _failed = false;
      });
    }
    await Future.wait([_loadPlaces(), _loadPosts()]);
  }

  Future<void> _loadPlaces() async {
    try {
      final data = await widget.loadPlaces();
      if (mounted) _places = [...data, if (widget.allowSample) ...samplePlaces];
    } catch (_) {
      _failed = true;
    } finally {
      if (mounted) setState(() => _loadingPlaces = false);
    }
  }

  Future<void> _loadPosts() async {
    try {
      final data = await widget.loadPosts();
      if (mounted) _posts = [...data, if (widget.allowSample) ...samplePosts];
    } catch (_) {
      _failed = true;
    } finally {
      if (mounted) setState(() => _loadingPosts = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Scaffold(
      body: ListenableBuilder(
        listenable: Listenable.merge([
          widget.picks.saved,
          widget.savedPosts,
          widget.collections,
          widget.trips,
        ]),
        builder: (context, _) => ReadingBody(
          title: labels.navSaved,
          titleAction: IconButton(
            tooltip: labels.refreshData,
            icon: const Icon(Icons.refresh),
            onPressed: _loadingPlaces || _loadingPosts ? null : _load,
          ),
          deck: true,
          child: _library(labels),
        ),
      ),
    );
  }

  Widget _library(AppLocalizations labels) {
    final theme = Theme.of(context);
    final collections = widget.collections.value;
    final group = collections[_collection];
    final words = _text.toLowerCase().trim();
    final savedPlaces = widget.picks.saved.ids;
    final savedPosts = widget.savedPosts.ids;
    bool shown(String id, String name) =>
        (group == null || group.contains(id)) &&
        name.toLowerCase().contains(words);
    final places = [
      for (final place in _places)
        if (savedPlaces.contains(place.id) && shown(place.id, place.name))
          place,
    ];
    final posts = [
      for (final post in _posts)
        if (savedPosts.contains(post.id) && shown(post.id, post.title)) post,
    ];
    // Saved ids whose details are not loaded.
    final unavailable =
        savedPlaces.difference({for (final place in _places) place.id}).length +
        savedPosts.difference({for (final post in _posts) post.id}).length;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleMedium),
      ),
    );

    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: InputDecoration(
            labelText: labels.savedSearch,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (value) => setState(() => _text = value),
        ),
        heading(labels.collections),
        if (widget.collections.failed)
          StoredFailure(onRetry: widget.collections.load)
        else ...[
          Wrap(
            spacing: AppSpacing.small,
            children: [
              for (final name in collections.keys)
                InputChip(
                  label: Text(name),
                  selected: _collection == name,
                  onSelected: (on) =>
                      setState(() => _collection = on ? name : null),
                  deleteButtonTooltipMessage: labels.collectionDelete,
                  onDeleted: () => widget.collections.delete(name),
                ),
            ],
          ),
          TextField(
            controller: _name,
            maxLength: 40,
            decoration: InputDecoration(
              labelText: labels.collectionNew,
              suffixIcon: IconButton(
                tooltip: labels.collectionCreate,
                icon: const Icon(Icons.add),
                onPressed: () {
                  widget.collections.create(_name.text);
                  _name.clear();
                },
              ),
            ),
          ),
        ],
        if (places.any((place) => place.sample) ||
            posts.any((post) => post.sample))
          Text(labels.sampleNotice),
        heading(labels.savedPlaces),
        if (_loadingPlaces)
          Text(labels.dataLoading)
        else if (places.isEmpty)
          Text(labels.savedNone),
        for (final place in places)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(categoryIcon(place.category)),
            title: Text(place.name),
            subtitle: Text(placeSummary(labels, place)),
            onTap: () => Navigator.pushNamed(
              context,
              AppRouter.place,
              arguments: (place, widget.picks),
            ),
            trailing: CollectionMenu(
              controller: widget.collections,
              id: place.id,
            ),
          ),
        heading(labels.savedPosts),
        if (_loadingPosts)
          Text(labels.dataLoading)
        else if (posts.isEmpty)
          Text(labels.savedNone),
        for (final post in posts)
          PostCard(
            key: ValueKey(post.id),
            post: post,
            saved: true,
            onSave: () => widget.savedPosts.toggle(post.id),
            trailing: CollectionMenu(
              controller: widget.collections,
              id: post.id,
            ),
          ),
        if (!_loadingPlaces && !_loadingPosts) ...[
          if (unavailable > 0) Text(labels.savedUnavailable('$unavailable')),
          if (_failed)
            OutlinedButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.cloud_off_outlined),
              label: Text(labels.tryAgain),
            ),
        ],
        if (widget.trips.history.isNotEmpty) ...[
          heading(labels.tripHistory),
          for (final trip in widget.trips.history)
            PastTripTile(key: ValueKey(trip.id), trip: trip),
        ],
      ],
    );
  }
}

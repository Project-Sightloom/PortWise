import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/section_card.dart';

import '../../../app/router.dart';
import '../../../core/server/server_labels.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/status_panel.dart';
import '../../../shared/widgets/stored_failure.dart';
import '../../explore/domain/place_list.dart';
import '../data/community_server.dart';
import '../data/post_loader.dart';
import '../data/sample_posts.dart';
import '../domain/post.dart';
import '../domain/post_draft.dart';
import '../../trip/presentation/trip_labels.dart';
import 'draft_controller.dart';
import 'post_card.dart';
import 'post_labels.dart';

/// Reading and drafting. Posting, replies, votes and reports need the server,
/// which must enforce who may do them.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({
    super.key,
    required this.savedPosts,
    required this.drafts,
    this.server = const CommunityServer(),
    this.load,
    this.allowSample = false,
  });

  final PlaceList savedPosts;
  final DraftController drafts;
  final CommunityServer server;

  /// Replaces the server feed in tests.
  final PostLoader? load;
  final bool allowSample;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  List<Post> _posts = const [];
  bool _loading = true;
  bool _failed = false;
  String _text = '';
  PostCategory? _category;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final posts = await (widget.load ?? widget.server.feed)();
      if (!mounted) return;
      setState(() => _posts = posts);
    } catch (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    }
    setState(() => _loading = false);
  }

  Future<void> _edit([PostDraft? draft]) async {
    await Navigator.pushNamed(
      context,
      AppRouter.draft,
      arguments: (widget.drafts, draft, widget.server),
    );
    if (mounted) await _load();
  }

  Future<void> _unblock() async {
    final labels = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      question: labels.postUnblockAsk,
      action: labels.postUnblock,
    );
    if (!confirmed || !mounted) return;
    try {
      await widget.server.unblockAll();
    } catch (issue) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(serverIssueLabel(labels, issue))));
      return;
    }
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Scaffold(
      body: ListenableBuilder(
        listenable: Listenable.merge([widget.savedPosts, widget.drafts]),
        builder: (context, _) => ReadingBody(
          title: labels.navCommunity,
          deck: true,
          titleAction: IconButton(
            tooltip: labels.refreshData,
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionCard(children: [..._drafts(labels)]),
              ..._feed(labels),
              if (widget.server.signedIn)
                TextButton(
                  onPressed: _loading ? null : _unblock,
                  child: Text(labels.postUnblock),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _drafts(AppLocalizations labels) => [
    if (!widget.server.signedIn) ...[
      Text(labels.draftNotPosted),
      if (widget.server.connected)
        OutlinedButton.icon(
          icon: const Icon(Icons.account_circle_outlined),
          onPressed: () async {
            await Navigator.pushNamed(context, AppRouter.accountPage);
            if (mounted) await _load();
          },
          label: Text(labels.accountEntry),
        ),
    ],
    if (widget.drafts.failed)
      StoredFailure(onRetry: widget.drafts.load)
    else
      FilledButton.icon(
        onPressed: widget.drafts.loading ? null : _edit,
        icon: const Icon(Icons.edit_note),
        label: Text(labels.draftNew),
      ),
    for (final draft in widget.drafts.value)
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(draft.title),
        subtitle: Text(postCategoryLabel(labels, draft.category)),
        onTap: () => _edit(draft),
        trailing: IconButton(
          tooltip: labels.draftDelete,
          icon: const Icon(Icons.delete_outline),
          onPressed: () => widget.drafts.remove(draft.id),
        ),
      ),
  ];

  List<Widget> _feed(AppLocalizations labels) {
    if (_loading) return const [Center(child: CircularProgressIndicator())];
    if (_failed) {
      return [
        StatusPanel(
          icon: const Icon(Icons.error_outline),
          title: labels.postsFailed,
          liveRegion: true,
          action: TextButton(onPressed: _load, child: Text(labels.retry)),
        ),
      ];
    }
    if (_posts.isEmpty) {
      return [
        StatusPanel(
          icon: const Icon(Icons.forum_outlined),
          title: labels.noPosts,
          action: widget.allowSample
              ? TextButton(
                  onPressed: () => setState(() => _posts = samplePosts),
                  child: Text(labels.samplePosts, textAlign: TextAlign.center),
                )
              : null,
        ),
      ];
    }
    final found = searchPosts(_posts, text: _text, category: _category);
    return [
      if (_posts.any((post) => post.sample)) Text(labels.sampleNotice),
      TextField(
        decoration: InputDecoration(
          labelText: labels.postSearch,
          prefixIcon: const Icon(Icons.search),
        ),
        onChanged: (value) => setState(() => _text = value),
      ),
      const SizedBox(height: 8),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: AppSpacing.small,
          children: [
            for (final category in PostCategory.values)
              FilterChip(
                label: Text(postCategoryLabel(labels, category)),
                selected: _category == category,
                onSelected: (on) =>
                    setState(() => _category = on ? category : null),
              ),
          ],
        ),
      ),
      if (found.isEmpty) Text(labels.noResults),
      for (final post in found)
        PostCard(
          key: ValueKey(post.id),
          post: post,
          saved: widget.savedPosts.contains(post.id),
          onSave: () => widget.savedPosts.toggle(post.id),
          trailing: post.sample
              ? null
              : TextButton(
                  onPressed: () async {
                    await Navigator.pushNamed(
                      context,
                      AppRouter.post,
                      arguments: (post, widget.server),
                    );
                    if (mounted) await _load();
                  },
                  child: Text(labels.postOpen),
                ),
        ),
    ];
  }
}

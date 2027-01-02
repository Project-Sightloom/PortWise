import 'package:material_ui/material_ui.dart';

import '../../../core/server/server_labels.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../data/community_server.dart';
import '../domain/post.dart';
import '../domain/reply.dart';
import 'edit_post_dialog.dart';

/// One post with its replies and the member's actions on it.
class PostScreen extends StatefulWidget {
  const PostScreen({super.key, required this.post, required this.server});

  final Post post;
  final CommunityServer server;

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  final _text = TextEditingController();
  List<Reply> _replies = const [];
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _run(_load);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final replies = await widget.server.replies(widget.post.id);
    if (mounted) setState(() => _replies = replies);
  }

  Future<void> _edit() async {
    final change = await showDialog<(String, String)>(
      context: context,
      builder: (_) => EditPostDialog(post: widget.post),
    );
    if (change == null || !mounted) return;
    await _run(() async {
      await widget.server.edit(widget.post.id, change.$1, change.$2);
      // The list loads the changed post again.
      if (mounted) Navigator.pop(context);
    });
  }

  Future<void> _run(Future<void> Function() work, {String? done}) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await work();
      if (mounted) setState(() => _message = done);
    } catch (issue) {
      if (mounted) {
        setState(
          () =>
              _message = serverIssueLabel(AppLocalizations.of(context), issue),
        );
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final post = widget.post;
    final server = widget.server;
    return Scaffold(
      body: ReadingBody(
        title: post.title,
        actions: const [SosButton()],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(post.body, style: theme.textTheme.bodyLarge),
            Text(post.author ?? labels.postAnonymous),
            Text(labels.postHelpfulCount('${post.helpful}')),
            if (!server.signedIn) Text(labels.postSignIn),
            if (server.signedIn)
              Wrap(
                spacing: AppSpacing.small,
                children: [
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => _run(
                            () => server.toggleHelpful(post.id),
                            done: labels.postThanks,
                          ),
                    child: Text(labels.postHelpful),
                  ),
                  if (post.mine) ...[
                    TextButton(
                      onPressed: _busy ? null : _edit,
                      child: Text(labels.postEdit),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => _run(() async {
                              await server.delete(post.id);
                              if (context.mounted) Navigator.pop(context);
                            }),
                      child: Text(labels.postDelete),
                    ),
                  ] else ...[
                    TextButton(
                      onPressed: _busy || _text.text.trim().isEmpty
                          ? null
                          : () => _run(() async {
                              await server.report(post.id, _text.text.trim());
                              _text.clear();
                            }, done: labels.postReported),
                      child: Text(labels.postReport),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => _run(() async {
                              await server.block(post.id);
                              if (context.mounted) Navigator.pop(context);
                            }),
                      child: Text(labels.postBlock),
                    ),
                  ],
                ],
              ),
            const Divider(),
            for (final reply in _replies)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(reply.body),
                subtitle: Text(reply.author),
              ),
            if (_message case final message?)
              Semantics(liveRegion: true, child: Text(message)),
            if (_busy) const LinearProgressIndicator(),
            if (server.signedIn) ...[
              TextField(
                controller: _text,
                maxLength: 300,
                maxLines: 3,
                minLines: 1,
                decoration: InputDecoration(labelText: labels.postReplyHint),
                onChanged: (_) => setState(() {}),
              ),
              FilledButton(
                onPressed: _busy || _text.text.trim().isEmpty
                    ? null
                    : () => _run(() async {
                        await server.reply(post.id, _text.text.trim());
                        _text.clear();
                        await _load();
                      }),
                child: Text(labels.postReply),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

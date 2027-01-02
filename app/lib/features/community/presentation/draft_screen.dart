import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/server/server_labels.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/reading_body.dart';
import '../../../shared/widgets/sos_button.dart';
import '../data/community_server.dart';
import '../domain/post.dart';
import '../domain/post_draft.dart';
import 'draft_controller.dart';
import 'post_labels.dart';

class DraftScreen extends StatefulWidget {
  const DraftScreen({
    super.key,
    required this.controller,
    this.draft,
    this.server = const CommunityServer(),
    this.clock = DateTime.now,
  });

  final DraftController controller;

  /// Null for a new draft.
  final PostDraft? draft;
  final CommunityServer server;
  final DateTime Function() clock;

  @override
  State<DraftScreen> createState() => _DraftScreenState();
}

class _DraftScreenState extends State<DraftScreen> {
  late PostCategory _category = widget.draft?.category ?? PostCategory.tip;
  late final _title = TextEditingController(text: widget.draft?.title);
  late final _body = TextEditingController(text: widget.draft?.body);
  late final _port = TextEditingController(text: widget.draft?.port);
  late final _id =
      widget.draft?.id ?? '${widget.clock().microsecondsSinceEpoch}';
  bool _copied = false;
  bool _anonymous = false;
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _port.dispose();
    super.dispose();
  }

  bool get _complete =>
      _title.text.trim().isNotEmpty && _body.text.trim().isNotEmpty;

  PostDraft get _draft => PostDraft(
    id: _id,
    category: _category,
    title: _title.text.trim(),
    body: _body.text.trim(),
    port: _port.text.trim(),
  );

  void _save() {
    widget.controller.save(_draft);
    Navigator.pop(context);
  }

  Future<void> _publish() async {
    final labels = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await widget.server.publish(_draft, anonymous: _anonymous);
      widget.controller.remove(_id);
      if (mounted) Navigator.pop(context);
    } catch (issue) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = serverIssueLabel(labels, issue);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Scaffold(
      body: ReadingBody(
        title: labels.draftTitle,
        actions: const [SosButton()],
        child: Column(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.server.signedIn) Text(labels.draftNotPosted),
            DropdownButtonFormField<PostCategory>(
              itemHeight: null,
              initialValue: _category,
              isExpanded: true,
              decoration: InputDecoration(labelText: labels.draftCategory),
              items: [
                for (final category in PostCategory.values)
                  DropdownMenuItem(
                    value: category,
                    child: Text(postCategoryLabel(labels, category)),
                  ),
              ],
              onChanged: (value) => _category = value ?? _category,
            ),
            TextField(
              controller: _title,
              maxLength: 100,
              decoration: InputDecoration(labelText: labels.draftHeadline),
              onChanged: (_) => setState(() => _copied = false),
            ),
            TextField(
              controller: _port,
              maxLength: 80,
              decoration: InputDecoration(labelText: labels.postPort),
            ),
            TextField(
              controller: _body,
              minLines: 4,
              maxLines: 12,
              maxLength: 2000,
              decoration: InputDecoration(labelText: labels.draftBody),
              onChanged: (_) => setState(() => _copied = false),
            ),
            const SizedBox(height: AppSpacing.section),
            if (widget.server.signedIn) ...[
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(labels.postHideName),
                value: _anonymous,
                onChanged: (value) => setState(() => _anonymous = value),
              ),
              FilledButton(
                onPressed: _complete && !_busy ? _publish : null,
                child: Text(labels.postPublish),
              ),
              if (_message case final message?) Text(message),
            ],
            OutlinedButton(
              onPressed: _complete ? _save : null,
              child: Text(labels.draftSave),
            ),
            TextButton.icon(
              onPressed: _complete
                  ? () async {
                      await Clipboard.setData(
                        ClipboardData(text: '${_title.text}\n\n${_body.text}'),
                      );
                      if (mounted) setState(() => _copied = true);
                    }
                  : null,
              icon: const Icon(Icons.copy),
              label: Text(_copied ? labels.copied : labels.copyDetails),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/post.dart';

/// Closes with the new title and text.
class EditPostDialog extends StatefulWidget {
  const EditPostDialog({super.key, required this.post});

  final Post post;

  @override
  State<EditPostDialog> createState() => _EditPostDialogState();
}

class _EditPostDialogState extends State<EditPostDialog> {
  late final _title = TextEditingController(text: widget.post.title);
  late final _body = TextEditingController(text: widget.post.body);

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final title = _title.text.trim();
    final body = _body.text.trim();
    return AlertDialog(
      title: Text(labels.postEdit),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              maxLength: 100,
              decoration: InputDecoration(labelText: labels.draftHeadline),
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              controller: _body,
              minLines: 3,
              maxLines: 10,
              maxLength: 2000,
              decoration: InputDecoration(labelText: labels.draftBody),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        TextButton(
          onPressed: title.isEmpty || body.isEmpty
              ? null
              : () => Navigator.pop(context, (title, body)),
          child: Text(labels.postEditSave),
        ),
      ],
    );
  }
}

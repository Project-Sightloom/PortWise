import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/post.dart';
import 'post_labels.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.saved,
    required this.onSave,
    this.trailing,
  });

  final Post post;
  final bool saved;
  final VoidCallback onSave;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: ExpansionTile(
        shape: const Border(),
        childrenPadding: const EdgeInsets.all(AppSpacing.screen),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text(post.title),
        subtitle: Text(
          [
            postCategoryLabel(labels, post.category),
            postStatusLabel(labels, post.status),
            if (post.port.isNotEmpty) post.port,
            MaterialLocalizations.of(context).formatShortDate(post.postedOn),
          ].join(' · '),
        ),
        children: [
          Text(post.body, style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.small),
          Text(post.author ?? labels.postAnonymous),
          Wrap(
            children: [
              TextButton.icon(
                onPressed: onSave,
                icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                label: Text(saved ? labels.unsavePlace : labels.savePlace),
              ),
              ?trailing,
            ],
          ),
        ],
      ),
    );
  }
}

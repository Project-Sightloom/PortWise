import '../../../l10n/app_localizations.dart';
import '../domain/post.dart';

String postCategoryLabel(AppLocalizations labels, PostCategory category) =>
    switch (category) {
      PostCategory.portUpdate => labels.postPortUpdate,
      PostCategory.tip => labels.postTip,
      PostCategory.question => labels.postQuestion,
      PostCategory.sharedTrip => labels.postSharedTrip,
      PostCategory.review => labels.postReview,
      PostCategory.price => labels.postPrice,
      PostCategory.photo => labels.photos,
      PostCategory.correction => labels.postCorrection,
    };

String postStatusLabel(AppLocalizations labels, PostStatus status) =>
    switch (status) {
      PostStatus.pending => labels.statusPending,
      PostStatus.verified => labels.statusVerified,
      PostStatus.recentlyConfirmed => labels.statusConfirmed,
      PostStatus.outdated => labels.statusOutdated,
      PostStatus.disputed => labels.statusDisputed,
    };

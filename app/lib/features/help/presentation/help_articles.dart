import '../../../l10n/app_localizations.dart';
import '../domain/help_article.dart';

/// Bundled with the app, so help works offline. Describe only what exists.
List<HelpArticle> helpArticles(AppLocalizations labels) => [
  HelpArticle(labels.helpStartTitle, labels.helpStartBody),
  HelpArticle(labels.helpSosTitle, labels.helpSosBody),
  HelpArticle(labels.helpOfflineTitle, labels.helpOfflineBody),
  HelpArticle(labels.helpThemeTitle, labels.helpThemeBody),
  HelpArticle(labels.helpAccountTitle, labels.helpAccountBody),
];

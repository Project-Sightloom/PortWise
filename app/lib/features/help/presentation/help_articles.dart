import '../../../l10n/app_localizations.dart';
import '../domain/help_article.dart';

/// Bundled with the app, so help works offline. Describe only what exists.
List<HelpArticle> helpArticles(AppLocalizations labels) => [
  HelpArticle(labels.helpStartTitle, labels.helpStartBody),
  HelpArticle(labels.helpSosTitle, labels.helpSosBody),
  HelpArticle(labels.helpOfflineTitle, labels.helpOfflineBody),
  HelpArticle(labels.helpLiveTitle, labels.helpLiveBody),
  HelpArticle(labels.helpPlanTitle, labels.helpPlanBody),
  HelpArticle(labels.helpMoneyTitle, labels.helpMoneyBody),
  HelpArticle(labels.helpTranslateTitle, labels.helpTranslateBody),
  HelpArticle(labels.helpCommunityTitle, labels.helpCommunityBody),
  HelpArticle(labels.helpThemeTitle, labels.helpThemeBody),
  HelpArticle(labels.helpAccountTitle, labels.helpAccountBody),
  HelpArticle(labels.helpDataTitle, labels.helpDataBody),
];

import '../../l10n/app_localizations.dart';
import 'server_call.dart';

String serverIssueLabel(AppLocalizations labels, Object issue) =>
    switch (issue) {
      ServerIssue.denied => labels.serverDenied,
      ServerIssue.retryLater => labels.serverWait,
      _ => labels.serverUnavailable,
    };

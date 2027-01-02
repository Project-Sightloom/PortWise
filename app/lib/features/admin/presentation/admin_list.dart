import 'package:material_ui/material_ui.dart';

import '../../../core/server/server_labels.dart';
import '../../../l10n/app_localizations.dart';
import '../data/admin_server.dart';

typedef AdminAct = Future<void> Function(
  String operation,
  Map<String, Object?> fields,
);

/// One admin queue: loads it, shows each row and reloads after an action.
class AdminList extends StatefulWidget {
  const AdminList({
    super.key,
    required this.server,
    required this.title,
    required this.operation,
    required this.row,
    this.header,
  });

  final AdminServer server;
  final String title;

  /// The operation that lists the rows.
  final String operation;
  final Widget Function(AdminRow row, AdminAct act) row;
  final Widget Function(AdminAct act)? header;

  @override
  State<AdminList> createState() => _AdminListState();
}

class _AdminListState extends State<AdminList> {
  List<AdminRow> _rows = const [];
  bool _busy = true;
  Object? _issue;

  @override
  void initState() {
    super.initState();
    _run(null, const {});
  }

  Future<void> _run(String? operation, Map<String, Object?> fields) async {
    if (_busy && operation != null) return;
    setState(() {
      _busy = true;
      _issue = null;
    });
    try {
      if (operation != null) await widget.server.run(operation, fields);
      final rows = await widget.server.run(widget.operation);
      if (mounted) setState(() => _rows = rows);
    } catch (issue) {
      if (mounted) setState(() => _issue = issue);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            widget.title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 12),
        if (widget.header != null)
          AbsorbPointer(absorbing: _busy, child: widget.header!(_run)),
        if (_busy) const LinearProgressIndicator(),
        if (_issue case final issue?) ...[
          Text(serverIssueLabel(labels, issue)),
          OutlinedButton(
            onPressed: () => _run(null, const {}),
            child: Text(labels.retry),
          ),
        ],
        if (!_busy && _issue == null && _rows.isEmpty) Text(labels.savedNone),
        // Actions are off while one is running, so none is sent twice.
        AbsorbPointer(
          absorbing: _busy,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final row in _rows) widget.row(row, _run)],
          ),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/data/live_data.dart';
import '../../core/data/reading.dart';

/// What [LiveBuilder] knows so far.
class LiveState<T> {
  const LiveState({
    this.reading,
    this.busy = false,
    this.failed = false,
    this.stale = false,
  });

  final Reading<T>? reading;
  final bool busy;

  /// Nothing is saved and no source answered.
  final bool failed;

  /// [reading] is old and could not be replaced.
  final bool stale;
}

/// Shows the saved answer at once, then a newer one. Asks again only when the
/// user does or when the app comes back to the screen.
class LiveBuilder<Q, T> extends StatefulWidget {
  const LiveBuilder({
    super.key,
    required this.data,
    required this.query,
    required this.builder,
  });

  final LiveData<Q, T> data;

  /// Compared with `==`, so a new equal value does not ask again.
  final Q query;
  final Widget Function(
    BuildContext context,
    LiveState<T> state,
    VoidCallback refresh,
  )
  builder;

  @override
  State<LiveBuilder<Q, T>> createState() => _LiveBuilderState<Q, T>();
}

class _LiveBuilderState<Q, T> extends State<LiveBuilder<Q, T>> {
  late final AppLifecycleListener _lifecycle;
  LiveState<T> _state = const LiveState(busy: true);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    unawaited(_load());
  }

  @override
  void didUpdateWidget(LiveBuilder<Q, T> old) {
    super.didUpdateWidget(old);
    if (old.query == widget.query) return;
    _state = const LiveState(busy: true);
    unawaited(_load());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _refresh() {
    if (_state.busy) return;
    setState(() => _state = LiveState(reading: _state.reading, busy: true));
    unawaited(_load());
  }

  Future<void> _load() async {
    final query = widget.query;
    void show(LiveState<T> state) {
      if (mounted && query == widget.query) setState(() => _state = state);
    }

    final saved = await widget.data.saved(query);
    if (saved != null) show(LiveState(reading: saved, busy: true));
    try {
      final reading = await widget.data.read(query);
      show(LiveState(reading: reading, stale: widget.data.isStale(reading)));
    } catch (_) {
      show(const LiveState(failed: true));
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _state, _refresh);
}

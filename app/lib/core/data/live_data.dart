import 'dart:convert';
import 'dart:math' as math;

import '../net/fetch_json.dart';
import '../storage/text_store.dart';
import 'reading.dart';

class DataSource<Q, T> {
  const DataSource({
    required this.name,
    required this.link,
    required this.fetch,
  });

  final String name;
  final String link;
  final Future<T> Function(Q query) fetch;
}

/// Every source failed and nothing is saved.
class DataUnavailable implements Exception {
  const DataUnavailable();
}

/// Answers from the device while the saved value is fresh, then from the first
/// source that works, then from the old saved value.
class LiveData<Q, T> {
  LiveData({
    required this._store,
    required this._sources,
    required this.maxAge,
    required this._keyOf,
    required this._encode,
    required this._decode,
    this._clock = DateTime.now,
  });

  final TextStore _store;
  final List<DataSource<Q, T>> _sources;

  /// Also the shortest time between two requests for the same thing.
  final Duration maxAge;
  final String Function(Q query) _keyOf;
  final Object? Function(T value) _encode;
  final T Function(Object? json) _decode;
  final DateTime Function() _clock;

  /// How many answers are kept on the device.
  static const _keep = 4;

  final _running = <String, Future<Reading<T>>>{};
  final _pausedUntil = <String, DateTime>{};
  final _failures = <String, int>{};
  Future<void> _writing = Future.value();

  bool isStale(Reading<T> reading) {
    final age = _clock().difference(reading.fetchedAt);
    // A negative age means the phone's clock was changed.
    return age.isNegative || age > maxAge;
  }

  /// The saved answer, however old.
  Future<Reading<T>?> saved(Q query) async {
    try {
      final entry = (await _entries())[_keyOf(query)];
      if (entry is! Map) return null;
      return Reading(
        _decode(entry['value']),
        source: entry['source'] as String,
        link: entry['link'] as String,
        fetchedAt: DateTime.parse(entry['at'] as String),
      );
    } catch (_) {
      // Unreadable copies are replaced by the next answer.
      return null;
    }
  }

  /// Callers asking for the same thing at once share one request.
  Future<Reading<T>> read(Q query) {
    final key = _keyOf(query);
    return _running[key] ??= _read(query).whenComplete(() {
      _running.remove(key);
    });
  }

  Future<Reading<T>> _read(Q query) async {
    final old = await saved(query);
    if (old != null && !isStale(old)) return old;
    for (final source in _sources) {
      if (_pausedUntil[source.name]?.isAfter(_clock()) ?? false) continue;
      try {
        final reading = Reading(
          await source.fetch(query),
          source: source.name,
          link: source.link,
          fetchedAt: _clock(),
        );
        _failures.remove(source.name);
        await _save(_keyOf(query), reading);
        return reading;
      } catch (issue) {
        _pause(source.name, issue);
      }
    }
    return old ?? (throw const DataUnavailable());
  }

  /// Rests a source that answered badly. A lost connection is not its fault.
  void _pause(String source, Object issue) {
    if (issue is! FetchFailure && issue is! FormatException) return;
    final count = (_failures[source] ?? 0) + 1;
    _failures[source] = count;
    _pausedUntil[source] = _clock().add(
      issue is FetchFailure && issue.refused
          ? const Duration(hours: 1)
          : Duration(minutes: math.min(30, 1 << math.min(count - 1, 5))),
    );
  }

  Future<Map<String, Object?>> _entries() async {
    final text = await _store.read();
    return text == null ? {} : (jsonDecode(text) as Map).cast();
  }

  /// Writes one after another, as each one reads the others' entries first.
  Future<void> _save(String key, Reading<T> reading) =>
      _writing = _writing.then((_) async {
        try {
          var entries = <String, Object?>{};
          try {
            entries = await _entries();
          } catch (_) {
            // Starts again over an unreadable copy.
          }
          entries
            ..remove(key)
            ..[key] = {
              'value': _encode(reading.value),
              'source': reading.source,
              'link': reading.link,
              'at': reading.fetchedAt.toUtc().toIso8601String(),
            };
          // The oldest answers come first.
          while (entries.length > _keep) {
            entries.remove(entries.keys.first);
          }
          await _store.write(jsonEncode(entries));
        } catch (_) {
          // The answer still shows; it is only missing offline.
        }
      });
}

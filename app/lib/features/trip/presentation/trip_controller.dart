import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../../explore/domain/place.dart';
import '../data/trip_store.dart';
import '../domain/expense.dart';
import '../domain/trip.dart';
import '../domain/trip_stop.dart';

/// The active trip and past trips.
class TripController extends ChangeNotifier {
  TripController(this._store) {
    unawaited(load());
  }

  final TripStore _store;
  static const _historyLimit = 20;

  Trip? _active;
  List<Trip> _history = [];
  bool _loading = true;
  bool _failed = false;
  bool _saveFailed = false;
  bool _disposed = false;

  Trip? get active => _active;
  List<Trip> get history => List.unmodifiable(_history);
  bool get loading => _loading;

  /// Saved trips could not be read. Nothing is written over them.
  bool get failed => _failed;

  /// The last change is on screen but not on the device.
  bool get saveFailed => _saveFailed;

  Future<void> load() async {
    _loading = true;
    _failed = false;
    _notify();
    try {
      final saved = await _store.read();
      _active = saved.active;
      _history = List.of(saved.history);
    } catch (_) {
      _failed = true;
    }
    _loading = false;
    _notify();
  }

  void start(Trip trip) {
    _active = trip;
    _commit();
  }

  void visit(String id) => _change(
    (trip) => trip.copyWith(visited: [...trip.visited, id], clearFrom: true),
  );

  void skip(String id) =>
      _change((trip) => trip.copyWith(skipped: {...trip.skipped, id}));

  /// Brings a skipped stop back.
  void restore(String id) =>
      _change((trip) => trip.copyWith(skipped: {...trip.skipped}..remove(id)));

  void add(Place place) => _change(
    (trip) => trip.copyWith(
      stops: [...trip.stops, TripStop.fromPlace(place)],
      returning: false,
    ),
  );

  void setMode(TravelMode mode) => _change((trip) => trip.copyWith(mode: mode));

  void confirmPosition(LatLng point) =>
      _change((trip) => trip.copyWith(from: point));

  void setPaused(bool paused) =>
      _change((trip) => trip.copyWith(paused: paused));

  void setReturning(bool returning) =>
      _change((trip) => trip.copyWith(returning: returning));

  void setRemind(bool remind) =>
      _change((trip) => trip.copyWith(remind: remind));

  void addExpense(Expense expense) =>
      _change((trip) => trip.copyWith(expenses: [...trip.expenses, expense]));

  void removeExpense(String id) => _change(
    (trip) => trip.copyWith(
      expenses: [
        for (final expense in trip.expenses)
          if (expense.id != id) expense,
      ],
    ),
  );

  void end(DateTime now) {
    final trip = _active;
    if (trip == null) return;
    _history = [
      trip.copyWith(endedAt: now),
      ..._history,
    ].take(_historyLimit).toList();
    _active = null;
    _commit();
  }

  void _change(Trip Function(Trip) change) {
    final trip = _active;
    if (trip == null) return;
    _active = change(trip);
    _commit();
  }

  void _commit() {
    _notify();
    unawaited(_persist());
  }

  Future<void> _persist() async {
    if (_failed) return;
    var ok = true;
    try {
      await _store.write((active: _active, history: _history));
    } catch (_) {
      ok = false;
    }
    if (_saveFailed == ok) {
      _saveFailed = !ok;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

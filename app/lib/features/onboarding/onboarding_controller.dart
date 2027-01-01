import 'package:flutter/foundation.dart';

import 'data/onboarding_repository.dart';
import 'domain/onboarding_state.dart';

enum LaunchStep { loading, review, permissions, welcome, home }

class OnboardingController extends ChangeNotifier {
  OnboardingController(this._repository);

  final OnboardingRepository _repository;
  static const _timeout = Duration(seconds: 2);
  LaunchStep _step = LaunchStep.loading;
  LaunchStep get step => _step;
  OnboardingState _preferences = const OnboardingState();
  OnboardingState get preferences => _preferences;
  String? _language;
  String? get language => _language;
  bool _saving = false;
  bool get saving => _saving;
  bool _sessionOnly = false;
  bool get sessionOnly => _sessionOnly;

  Future<void> restore({Future<void>? firstFrame}) async {
    if (_step != LaunchStep.loading) return;
    try {
      final raw = await _repository.read().timeout(_timeout);
      _preferences = OnboardingState.decode(raw);
    } catch (_) {
      // Corrupt values, missing platform storage and timeouts fail closed.
      _preferences = const OnboardingState();
    }
    // Read in parallel with the first frame. Never wait for a branding timer.
    if (firstFrame != null) await firstFrame;
    _language = _preferences.language;
    _step = _preferences.current ? LaunchStep.home : LaunchStep.review;
    notifyListeners();
  }

  void setLanguage(String? code) {
    if (_saving || (code != null && !OnboardingState.languages.contains(code))) {
      return;
    }
    _language = code;
    notifyListeners();
  }

  void acknowledge() {
    if (_step != LaunchStep.review) return;
    _step = LaunchStep.permissions;
    notifyListeners();
  }

  void welcome() {
    if (_step != LaunchStep.permissions) return;
    _step = LaunchStep.welcome;
    notifyListeners();
  }

  Future<bool> clearGuest() async {
    if (_step != LaunchStep.home || _saving) return false;
    _saving = true;
    notifyListeners();
    try {
      await _repository.clear().timeout(_timeout);
      _preferences = const OnboardingState();
      _language = null;
      _sessionOnly = false;
      _step = LaunchStep.review;
      return true;
    } catch (_) {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<void> finish({String? currency, String? role}) async {
    if (_saving || (_step != LaunchStep.welcome && _step != LaunchStep.home)) {
      return;
    }
    if (currency != null && !OnboardingState.currencies.contains(currency)) return;
    if (role != null && !OnboardingState.roles.contains(role)) return;
    _saving = true;
    notifyListeners();
    final next = OnboardingState(
      notice: OnboardingState.noticeVersion,
      terms: OnboardingState.termsVersion,
      language: _language,
      currency: currency,
      role: role,
    );
    try {
      await _repository.save(next.encode()).timeout(_timeout);
      _sessionOnly = false;
    } catch (_) {
      // Guest access still works without durable storage.
      _sessionOnly = true;
    }
    _preferences = next;
    _step = LaunchStep.home;
    _saving = false;
    notifyListeners();
  }
}

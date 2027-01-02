import 'dart:async';

import 'package:flutter/foundation.dart';

import 'data/account_repository.dart';
import 'data/supabase_account_repository.dart';
import 'domain/member_profile.dart';

enum AccountNotice { codeSent, passwordChanged, saved, browser }

class AccountController extends ChangeNotifier {
  AccountController({this._repository, this.allowSample = false});

  AccountRepository? _repository;
  StreamSubscription<String?>? _events;
  MemberProfile? _profile;
  bool _busy = false;
  bool _sample = false;
  bool _closed = false;
  AccountIssue? _issue;
  AccountNotice? _notice;
  EmailAction _action = EmailAction.signIn;

  MemberProfile? get profile => _profile;
  bool get busy => _busy;
  bool get sample => _sample;
  final bool allowSample;
  bool get canSample => allowSample && kDebugMode && !configured;
  bool get configured =>
      _repository != null || SupabaseAccountRepository.configured;
  bool get connected => _repository != null;
  bool get signedIn => _sample || _repository?.userId != null;
  String? get suggestedName => _repository?.suggestedName;
  AccountIssue? get issue => _issue;
  AccountNotice? get notice => _notice;
  EmailAction get action => _action;

  void _emit() {
    if (!_closed) notifyListeners();
  }

  Future<void> _run(Future<void> Function() work) async {
    if (_closed || _busy) return;
    _busy = true;
    _issue = null;
    _notice = null;
    _emit();
    try {
      await work();
    } on AccountIssue catch (error) {
      _issue = error;
      if (error == AccountIssue.denied && !_sample) _profile = null;
      if (error == AccountIssue.unconfirmed) _action = EmailAction.confirm;
    } catch (_) {
      // Never surface SDK errors, credentials or raw provider responses.
      _issue = AccountIssue.unavailable;
    } finally {
      if (!_sample && _profile?.id != _repository?.userId) _profile = null;
      _busy = false;
      _emit();
    }
  }

  Future<void> connect() async {
    if (!configured || _events != null) return;
    await _run(() async {
      final api = _repository ??= await SupabaseAccountRepository.open();
      if (_closed) return;
      _events = api.sessions.listen(
        (id) {
          if (id != api.userId) return;
          if (_profile?.id != id) _profile = null;
          if (!_busy && id != null) {
            unawaited(refresh());
          } else {
            _emit();
          }
        },
        onError: (Object error) {
          _profile = null;
          _issue = AccountIssue.unavailable;
          _emit();
        },
      );
      if (api.userId != null) _profile = await api.read();
    });
  }

  void choose(EmailAction next) {
    if (_busy || signedIn) return;
    _action = next;
    _issue = null;
    _notice = null;
    _emit();
  }

  Future<void> google() => _run(() async {
    final api = _repository!;
    await api.google();
    if (api.userId == null) {
      _notice = AccountNotice.browser;
    } else {
      _profile = await api.read();
    }
  });

  Future<void> email(String address, String password, String code) =>
      _run(() async {
        final api = _repository!;
        await api.email(
          _action,
          address: address.trim(),
          password: password,
          code: code.trim(),
        );
        switch (_action) {
          case EmailAction.signIn:
          case EmailAction.confirm:
            _action = EmailAction.signIn;
            _profile = await api.read();
          case EmailAction.register:
            _action = EmailAction.confirm;
            _notice = AccountNotice.codeSent;
          case EmailAction.recover:
            _action = EmailAction.reset;
            _notice = AccountNotice.codeSent;
          case EmailAction.reset:
            _action = EmailAction.signIn;
            _notice = AccountNotice.passwordChanged;
        }
      });

  Future<void> resend(String address) => _run(() async {
    if (_action != EmailAction.confirm || signedIn) return;
    await _repository!.resend(address.trim());
    _notice = AccountNotice.codeSent;
  });

  void startSample() {
    if (!canSample || _busy || signedIn) return;
    _sample = true;
    _profile = const MemberProfile(id: 'offline-sample');
    _emit();
  }

  Future<void> refresh() => _run(() async {
    if (_sample) return;
    try {
      _profile = await _repository!.read();
    } catch (_) {
      _profile = null;
      rethrow;
    }
  });

  Future<void> save(String name, bool seafarer, Rank? rank) => _run(() async {
    final before = _profile;
    if (before == null || !MemberProfile.validName(name)) {
      throw AccountIssue.denied;
    }
    final value = name.trim();
    final job = seafarer ? rank : null;
    if (_sample) {
      _profile = MemberProfile(
        id: before.id,
        name: value,
        seafarer: seafarer,
        rank: job,
        review: before.name == value && before.seafarer == seafarer
            ? before.review
            : Review.none,
      );
    } else {
      _profile = await _repository!.save(value, seafarer, job);
    }
    _notice = AccountNotice.saved;
  });

  Future<void> verification({required bool withdraw}) => _run(() async {
    final current = _profile;
    if (current == null ||
        !current.complete ||
        !current.seafarer ||
        current.review != (withdraw ? Review.pending : Review.none)) {
      throw AccountIssue.denied;
    }
    if (_sample) {
      _profile = MemberProfile(
        id: current.id,
        name: current.name,
        seafarer: true,
        rank: current.rank,
        review: withdraw ? Review.none : Review.pending,
      );
    } else {
      final api = _repository!;
      _profile = await (withdraw ? api.withdraw() : api.request());
    }
  });

  Future<void> signOut() => _run(() async {
    _profile = null;
    _sample = false;
    _action = EmailAction.signIn;
    if (_repository != null) await _repository!.signOut();
  });

  @override
  void dispose() {
    _closed = true;
    _events?.cancel();
    super.dispose();
  }
}

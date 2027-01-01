import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/features/account/account_controller.dart';
import 'package:navyrix/features/account/data/account_repository.dart';
import 'package:navyrix/features/account/domain/member_profile.dart';

/// Controlled identities only. No passwords, codes or network are needed.
class _FakeAuth implements AccountRepository {
  final changes = StreamController<String?>.broadcast(sync: true);
  bool failSignIn = false;
  Completer<MemberProfile>? delayed;

  @override
  String? userId;
  @override
  String? get suggestedName => null;
  @override
  Stream<String?> get sessions => changes.stream;

  @override
  Future<void> email(
    EmailAction action, {
    required String address,
    required String password,
    required String code,
  }) async {
    if (failSignIn) throw AccountIssue.incorrect;
    if (action == EmailAction.signIn || action == EmailAction.confirm) {
      userId = 'first';
      changes.add(userId);
    }
  }

  @override
  Future<void> google() async {
    userId = 'second';
    changes.add(userId);
  }

  @override
  Future<MemberProfile> read() async =>
      delayed == null ? MemberProfile(id: userId!) : await delayed!.future;

  @override
  Future<void> signOut() async {
    userId = null;
    changes.add(null);
  }

  @override
  Future<void> resend(String address) async {}
  @override
  Future<MemberProfile> save(String name, bool seafarer, Rank? rank) async =>
      MemberProfile(id: userId!, name: name, seafarer: seafarer, rank: rank);
  @override
  Future<MemberProfile> request() => throw UnsupportedError('unexpected review');
  @override
  Future<MemberProfile> withdraw() => throw UnsupportedError('unexpected review');
}

void main() {
  late _FakeAuth api;
  late AccountController account;
  const email = 'member@example.invalid';

  setUp(() async {
    api = _FakeAuth();
    account = AccountController(repository: api);
    await account.connect();
  });

  tearDown(() async {
    account.dispose();
    await api.changes.close();
  });

  test('Sign-up remains unsigned until confirmation', () async {
    account.choose(EmailAction.register);
    await account.email(email, '', '');
    expect(account.action, EmailAction.confirm);
    expect(account.signedIn, isFalse);
    await account.email(email, '', '');
    expect(account.profile!.id, 'first');
    expect(account.profile!.complete, isFalse);
    await account.save('Test Name', true, Rank.engine);
    expect(account.profile!.rank, Rank.engine);
    await account.signOut();
    await account.google();
    expect(account.profile!.id, 'second');
    expect(account.profile!.name, isEmpty);
  });

  test('Failed sign-in and recovery never display a profile', () async {
    api.failSignIn = true;
    await account.email(email, '', '');
    expect(account.issue, AccountIssue.incorrect);
    expect(account.signedIn, isFalse);
    api.failSignIn = false;
    account.choose(EmailAction.recover);
    await account.email(email, '', '');
    expect(account.action, EmailAction.reset);
    await account.email(email, '', '');
    expect(account.action, EmailAction.signIn);
    expect(account.profile, isNull);
  });

  test('Logout while loading discards the old response', () async {
    await account.google();
    api.delayed = Completer<MemberProfile>();
    final pending = account.refresh();
    await api.signOut();
    api.delayed!.complete(const MemberProfile(id: 'second', name: 'Old'));
    await pending;
    expect(account.profile, isNull);
    expect(account.busy, isFalse);
  });
}

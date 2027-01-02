import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/member_profile.dart';
import 'account_repository.dart';
import 'session_storage.dart';

class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository._(this._client);

  static const _url = String.fromEnvironment('PORTWISE_SUPABASE_URL');
  static const _key = String.fromEnvironment('PORTWISE_PUBLISHABLE_KEY');
  static const _callback = 'com.portwise.navyrix://auth/callback';
  final SupabaseClient _client;

  static bool get configured => _url.isNotEmpty || _key.isNotEmpty;

  static SupabaseClient? _opened;
  static final _storage = kIsWeb ? null : SessionStorage(Uri.parse(_url).host);

  /// The connected client, shared by the other server features. Null until
  /// the account connection has been opened.
  static SupabaseClient? get client => _opened;

  static Uri get _redirect => kIsWeb
      ? Uri.parse(Uri.base.origin).resolve(Uri.base.path)
      : Uri.parse(_callback);

  static bool _acceptCallback(Uri uri) {
    final target = _redirect;
    return uri.scheme == target.scheme &&
        uri.authority == target.authority &&
        uri.path == target.path &&
        uri.fragment.isEmpty &&
        uri.queryParametersAll['code']?.length == 1 &&
        (uri.queryParameters['code']?.isNotEmpty ?? false);
  }

  static Future<AccountRepository> open() async {
    if (!RegExp(r'^https://[a-z0-9]+\.supabase\.co$').hasMatch(_url) ||
        !_key.startsWith('sb_publishable_') ||
        (kIsWeb &&
            Uri.base.scheme != 'https' &&
            Uri.base.host != 'localhost')) {
      throw AccountIssue.unavailable;
    }
    final sdk = await Supabase.initialize(
      url: _url,
      publishableKey: _key,
      debug: false,
      authOptions: FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        persistSession: !kIsWeb,
        localStorage: _storage,
        detectSessionInUriPredicate: _acceptCallback,
      ),
    );
    _opened = sdk.client;
    return SupabaseAccountRepository._(sdk.client);
  }

  @override
  String? get userId => _client.auth.currentSession?.user.id;

  @override
  String? get suggestedName {
    final user = _client.auth.currentUser;
    if (user == null || user.emailConfirmedAt == null) return null;
    for (final identity in user.identities ?? const <UserIdentity>[]) {
      if (identity.provider != 'google') continue;
      final data = identity.identityData;
      final name = data?['full_name'] ?? data?['name'];
      if (data?['email_verified'] == true &&
          name is String &&
          MemberProfile.validName(name)) {
        return name.trim();
      }
    }
    return null;
  }

  @override
  Stream<String?> get sessions => _client.auth.onAuthStateChange
      .where(
        (event) =>
            event.event == AuthChangeEvent.signedIn ||
            event.event == AuthChangeEvent.signedOut,
      )
      .map((event) => event.session?.user.id);

  Future<T> _guard<T>(Future<T> Function() work) async {
    try {
      return await work();
    } on AuthException catch (error) {
      if (error.statusCode == '429') throw AccountIssue.retryLater;
      if (error.code == 'email_not_confirmed') throw AccountIssue.unconfirmed;
      if (error.code == 'invalid_credentials' || error.code == 'otp_expired') {
        throw AccountIssue.incorrect;
      }
      throw AccountIssue.unavailable;
    } on PostgrestException catch (error) {
      if (error.code == '42501') throw AccountIssue.denied;
      if (error.code == 'PT429') throw AccountIssue.retryLater;
      throw AccountIssue.unavailable;
    }
  }

  @override
  Future<void> google() => _guard(() async {
    final launched = await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: _redirect.toString(),
    );
    if (!launched) throw AccountIssue.unavailable;
  });

  @override
  Future<void> email(
    EmailAction action, {
    required String address,
    required String password,
    required String code,
  }) => _guard(() async {
    final auth = _client.auth;
    switch (action) {
      case EmailAction.signIn:
        await auth.signInWithPassword(email: address, password: password);
      case EmailAction.register:
        final result = await auth.signUp(email: address, password: password);
        // A project with email confirmation disabled is misconfigured.
        if (result.session != null) {
          await auth.signOut();
          throw AccountIssue.denied;
        }
      case EmailAction.confirm:
        await auth.verifyOTP(email: address, token: code, type: OtpType.signup);
      case EmailAction.recover:
        await auth.resetPasswordForEmail(address);
      case EmailAction.reset:
        try {
          final proof = await auth.verifyOTP(
            email: address,
            token: code,
            type: OtpType.recovery,
          );
          if (proof.session == null) throw AccountIssue.denied;
          await auth.updateUser(UserAttributes(password: password));
        } finally {
          if (auth.currentSession != null) await auth.signOut();
        }
    }
  });

  @override
  Future<void> resend(String address) => _guard(() async {
    await _client.auth.resend(email: address, type: OtpType.signup);
  });

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut(scope: SignOutScope.local);
    } finally {
      await _storage?.removePersistedSession();
    }
  }

  Future<MemberProfile> _call(
    String operation, [
    Map<String, dynamic>? fields,
  ]) => _guard(() async {
    final id = userId;
    if (id == null) throw AccountIssue.denied;
    final row = await _client
        .rpc<Map<String, dynamic>>(
          'portwise_account',
          params: {'operation': operation, ...?fields},
        )
        .timeout(const Duration(seconds: 12));
    if (id != userId) throw AccountIssue.denied;
    return MemberProfile.fromServer(row, id);
  });

  @override
  Future<MemberProfile> read() => _call('read');

  @override
  Future<MemberProfile> save(String name, bool seafarer, Rank? rank) =>
      _call('save', {
        'display_name': name.trim(),
        'member_kind': seafarer ? 'seafarer' : 'visitor',
        'designation': seafarer ? rank?.name : null,
      });

  @override
  Future<MemberProfile> request() => _call('request');

  @override
  Future<MemberProfile> withdraw() => _call('withdraw');
}

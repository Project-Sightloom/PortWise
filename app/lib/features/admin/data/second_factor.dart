import 'package:supabase_flutter/supabase_flutter.dart';

import '../../account/data/supabase_account_repository.dart';

/// Authenticator-app codes, required before any admin action.
class SecondFactor {
  const SecondFactor();

  GoTrueClient get _auth => SupabaseAccountRepository.client!.auth;

  bool get passed =>
      _auth.mfa.getAuthenticatorAssuranceLevel().currentLevel ==
      AuthenticatorAssuranceLevels.aal2;

  /// The factor to verify, and its setup key when it is new.
  Future<({String factor, String? setupKey})> prepare() async {
    final factors = await _auth.mfa.listFactors();
    final existing = factors.totp.firstOrNull;
    if (existing != null) return (factor: existing.id, setupKey: null);
    // A setup that was started and never finished blocks a new one.
    for (final factor in factors.all) {
      if (factor.status == FactorStatus.unverified) {
        await _auth.mfa.unenroll(factor.id);
      }
    }
    final added = await _auth.mfa.enroll(factorType: FactorType.totp);
    return (factor: added.id, setupKey: added.totp!.secret);
  }

  Future<void> verify(String factor, String code) async {
    await _auth.mfa.challengeAndVerify(factorId: factor, code: code);
  }
}

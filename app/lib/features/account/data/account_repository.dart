import '../domain/member_profile.dart';

enum EmailAction { signIn, register, confirm, recover, reset }

enum AccountIssue implements Exception { unavailable, denied, retryLater, incorrect, unconfirmed }

abstract interface class AccountRepository {
  String? get userId;
  String? get suggestedName;
  Stream<String?> get sessions;

  Future<void> google();
  Future<void> email(
    EmailAction action, {
    required String address,
    required String password,
    required String code,
  });
  Future<void> resend(String address);
  Future<void> signOut();
  Future<MemberProfile> read();
  Future<MemberProfile> save(String name, bool seafarer, Rank? rank);
  Future<MemberProfile> request();
  Future<MemberProfile> withdraw();
}

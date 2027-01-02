import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/account/data/supabase_account_repository.dart';

enum ServerIssue implements Exception { unavailable, denied, retryLater }

/// Runs one database function. Only the three outcomes above leave it, so no
/// server message reaches the screen.
Future<Object?> serverCall(
  String function, [
  Map<String, Object?>? params,
]) async {
  final client = SupabaseAccountRepository.client;
  if (client == null) throw ServerIssue.unavailable;
  try {
    return await client
        .rpc<Object?>(function, params: params)
        .timeout(const Duration(seconds: 12));
  } on PostgrestException catch (error) {
    if (error.code == '42501') throw ServerIssue.denied;
    if (error.code == 'PT429') throw ServerIssue.retryLater;
    throw ServerIssue.unavailable;
  } catch (_) {
    throw ServerIssue.unavailable;
  }
}

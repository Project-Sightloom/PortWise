import '../../../core/server/server_call.dart';

typedef AdminRow = Map<String, Object?>;

/// Privileged actions. The server checks the role and second factor on each.
class AdminServer {
  const AdminServer();

  Future<List<String>> roles() async =>
      (await serverCall('portwise_roles') as List<Object?>).cast<String>();

  Future<List<AdminRow>> run(
    String operation, [
    Map<String, Object?> fields = const {},
  ]) async {
    final rows = await serverCall('portwise_admin', {
      'operation': operation,
      'fields': fields,
    }) as List<Object?>;
    return [for (final row in rows) (row! as Map).cast<String, Object?>()];
  }
}

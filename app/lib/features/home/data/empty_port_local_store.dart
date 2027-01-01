import '../../../core/data/local_read_result.dart';
import '../domain/port_summary.dart';
import 'port_local_store.dart';

/// No verified port package has been bundled in Phase 1.
final class EmptyPortLocalStore implements PortLocalStore {
  const EmptyPortLocalStore();

  @override
  Future<LocalReadResult<PortSummary>> readSelectedPort() async =>
      const LocalUnavailable<PortSummary>();
}

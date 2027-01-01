import '../../../core/data/local_read_result.dart';
import '../domain/port_summary.dart';

/// Implementations must read locally and never require authentication.
abstract interface class PortLocalStore {
  Future<LocalReadResult<PortSummary>> readSelectedPort();
}

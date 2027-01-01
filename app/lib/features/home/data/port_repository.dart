import '../../../core/data/local_read_result.dart';
import '../domain/port_summary.dart';
import 'port_local_store.dart';

class PortRepository {
  const PortRepository(this._store);

  final PortLocalStore _store;

  Future<LocalReadResult<PortSummary>> readSelectedPort() async {
    try {
      return await _store.readSelectedPort();
    } on Exception {
      return const LocalUnavailable<PortSummary>();
    }
  }
}

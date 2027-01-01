import '../../../core/data/local_read_result.dart';
import '../domain/port_summary.dart';
import 'port_local_store.dart';

/// Test data for trying Home. India has no daylight saving time, so a fixed
/// offset is correct here. Real ports will need time-zone data.
class SamplePortLocalStore implements PortLocalStore {
  const SamplePortLocalStore();

  @override
  Future<LocalReadResult<PortSummary>> readSelectedPort() async => LocalData(
    const PortSummary(
      name: 'Kochi (sample)',
      utcOffset: Duration(hours: 5, minutes: 30),
      sample: true,
    ),
    source: 'PortWise test data',
    verifiedAt: DateTime.utc(2027),
  );
}

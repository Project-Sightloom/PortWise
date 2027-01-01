import 'package:flutter_test/flutter_test.dart';
import 'package:navyrix/core/data/local_read_result.dart';
import 'package:navyrix/features/home/data/empty_port_local_store.dart';
import 'package:navyrix/features/home/data/port_local_store.dart';
import 'package:navyrix/features/home/data/port_repository.dart';
import 'package:navyrix/features/home/domain/port_summary.dart';

class FailingStore implements PortLocalStore {
  @override
  Future<LocalReadResult<PortSummary>> readSelectedPort() async =>
      throw Exception('Local read failed');
}

void main() {
  test('Missing local package is unavailable', () async {
    const repository = PortRepository(EmptyPortLocalStore());
    expect(
      await repository.readSelectedPort(),
      isA<LocalUnavailable<PortSummary>>(),
    );
  });

  test('Local read failure is distinct from a missing package', () async {
    final repository = PortRepository(FailingStore());
    expect(
      await repository.readSelectedPort(),
      isA<LocalReadFailure<PortSummary>>(),
    );
  });
}

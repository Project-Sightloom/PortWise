import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:navyrix/features/account/data/session_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Session survives reopening and sign-out wins over a pending write',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      final storage = SessionStorage('test');
      expect(await storage.hasAccessToken(), isFalse);
      await storage.persistSession('fixture');
      expect(await SessionStorage('test').accessToken(), 'fixture');
      expect(await SessionStorage('other').accessToken(), isNull);
      await Future.wait([
        storage.persistSession('updated'),
        storage.removePersistedSession(),
      ]);
      expect(await SessionStorage('test').accessToken(), isNull);
    },
  );
}

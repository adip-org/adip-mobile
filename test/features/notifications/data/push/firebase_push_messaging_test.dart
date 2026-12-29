import 'package:adip_mobile/core/config/app_config.dart';
import 'package:adip_mobile/features/notifications/data/push/firebase_push_messaging.dart';
import 'package:flutter_test/flutter_test.dart';

AppConfig config({bool mocks = false, bool firebase = true}) => AppConfig(
  appEnv: 'test',
  useMocks: mocks,
  authBaseUrl: 'a',
  cropBaseUrl: 'c',
  reviewBaseUrl: 'r',
  notificationBaseUrl: 'n',
  reportBaseUrl: 'p',
  firebaseApiKey: firebase ? 'key' : '',
  firebaseAppId: firebase ? '1:2:android:3' : '',
  firebaseProjectId: firebase ? 'farmwise-test' : '',
  firebaseSenderId: firebase ? '2' : '',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('push stays off under USE_MOCKS', () async {
    expect(await initializeFirebasePush(config(mocks: true)), isFalse);
  });

  test('push stays off without Firebase settings', () async {
    expect(config(firebase: false).pushConfigured, isFalse);
    expect(await initializeFirebasePush(config(firebase: false)), isFalse);
  });

  test('a Firebase start failure turns push off instead of crashing', () async {
    // No native Firebase in unit tests: initializeApp throws, caught inside.
    expect(config().pushConfigured, isTrue);
    expect(await initializeFirebasePush(config()), isFalse);
  });
}

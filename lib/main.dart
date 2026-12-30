import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';
import 'features/notifications/data/push/firebase_push_messaging.dart';
import 'features/notifications/presentation/providers/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  // OS push (CR-004) only when Firebase settings are present and mocks are
  // off; otherwise the app runs with push turned off.
  final pushAvailable = await initializeFirebasePush(config);
  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        pushAvailableProvider.overrideWithValue(pushAvailable),
      ],
      child: const FarmWiseApp(),
    ),
  );
}

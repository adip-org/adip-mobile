import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../core/l10n/locale_provider.dart';
import '../core/widgets/fw_mock_banner.dart';
import '../features/notifications/presentation/providers/push_notification_service.dart';
import '../features/notifications/presentation/providers/unread_badge_provider.dart';
import '../l10n/app_localizations.dart';
import '../l10n/om_fallback_localizations.dart';
import 'router.dart';
import 'theme/fw_theme.dart';

class FarmWiseApp extends ConsumerStatefulWidget {
  const FarmWiseApp({super.key});

  @override
  ConsumerState<FarmWiseApp> createState() => _FarmWiseAppState();
}

class _FarmWiseAppState extends ConsumerState<FarmWiseApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // OS push: a no-op unless Firebase started in main().
    ref.read(pushNotificationServiceProvider).start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(unreadBadgeProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final useMocks = ref.watch(appConfigProvider).useMocks;
    ref.watch(unreadBadgeProvider);
    return MaterialApp.router(
      locale: ref.watch(localeProvider),
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: FwTheme.light(),
      routerConfig: ref.watch(routerProvider),
      localizationsDelegates: fwLocalizationsDelegates,
      supportedLocales: fwSupportedLocales,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => FwMockBanner(
        enabled: useMocks,
        label: AppLocalizations.of(context).mockModeLabel,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

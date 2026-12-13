import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../core/widgets/fw_mock_banner.dart';
import '../l10n/app_localizations.dart';
import 'router.dart';
import 'theme/fw_theme.dart';

class FarmWiseApp extends ConsumerWidget {
  const FarmWiseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useMocks = ref.watch(appConfigProvider).useMocks;
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: FwTheme.light(),
      routerConfig: ref.watch(routerProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => FwMockBanner(
        enabled: useMocks,
        label: AppLocalizations.of(context).mockModeLabel,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

import 'package:adip_mobile/core/storage/token_storage.dart';
import 'package:adip_mobile/core/widgets/fw_field_video_background.dart';
import 'package:adip_mobile/core/widgets/fw_logo_mark.dart';
import 'package:adip_mobile/features/auth/presentation/screens/startup_screen.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_auth.dart';

void main() {
  testWidgets('A00 splash shows the brand over the field video', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: authOverrides(
          ScriptedAuthRepository(),
          MemoryTokenStorage(),
        ),
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StartupScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(FwFieldVideoBackground), findsOneWidget);
    expect(find.byType(FwLogoMark), findsOneWidget);
    expect(find.text('FarmWise'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/features/account/data/models/account_profile.dart';
import 'package:adip_mobile/features/account/presentation/widgets/woreda_path_sheet.dart';
import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_auth.dart';

void main() {
  late WoredaRef? picked;

  Future<void> pump(WidgetTester tester) async {
    picked = null;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(ScriptedAuthRepository()),
        ],
        child: MaterialApp(
          theme: FwTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async =>
                    picked = await showModalBottomSheet<WoredaRef>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const WoredaPathSheet(),
                    ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('steps region › zone › woreda and returns it with its parents', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Choose region'), findsOneWidget);
    await tester.tap(find.text('Amhara'));
    await tester.pumpAndSettle();
    expect(find.text('Choose zone'), findsOneWidget);
    await tester.tap(find.text('South Wello'));
    await tester.pumpAndSettle();
    expect(find.text('Choose woreda'), findsOneWidget);
    await tester.tap(find.text('Tenta'));
    await tester.pumpAndSettle();

    expect(picked?.name, 'Tenta');
    expect(picked?.zone, 'South Wello');
    expect(picked?.region, 'Amhara');
  });

  testWidgets('back steps up one level before closing', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Oromia'));
    await tester.pumpAndSettle();
    expect(find.text('Choose zone'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Choose region'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Choose region'), findsNothing);
    expect(picked, isNull);
  });
}

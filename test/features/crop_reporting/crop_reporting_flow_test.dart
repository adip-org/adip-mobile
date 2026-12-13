import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/crop_reporting/data/repositories/fake_crop_repository.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:adip_mobile/features/case_history/presentation/screens/my_cases_screen.dart';
import 'package:adip_mobile/features/farmer_dashboard/presentation/screens/farmer_home_screen.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';

Widget _wrap(Widget child, {FakeCropRepository? repo}) {
  return ProviderScope(
    overrides: [
      cropRepositoryProvider.overrideWithValue(
        repo ?? FakeCropRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: FwTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  test('PhotoSelection.detectMime detects JPEG and PNG magic bytes', () {
    expect(
      PhotoSelection.detectMime(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0])),
      'image/jpeg',
    );
    expect(
      PhotoSelection.detectMime(
        Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
      ),
      'image/png',
    );
    expect(
      PhotoSelection.detectMime(Uint8List.fromList([0x00, 0x01, 0x02])),
      isNull,
    );
  });

  testWidgets('F01 FarmerHomeScreen renders recent cases and hero card', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const FarmerHomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('From photo to expert in one tap'), findsOneWidget);
    expect(find.text('New crop report'), findsOneWidget);
    expect(find.text('Maize'), findsOneWidget);
  });

  testWidgets('F01 FarmerHomeScreen renders empty state when no cases', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const FarmerHomeScreen(),
        repo: FakeCropRepository(latency: Duration.zero, startEmpty: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No crop reports yet'), findsOneWidget);
  });

  testWidgets('F03 MyCasesScreen filters All, Waiting, and Answered', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const MyCasesScreen()));
    await tester.pumpAndSettle();

    expect(find.text('All (3)'), findsOneWidget);
    expect(find.text('Maize'), findsOneWidget);
    expect(find.text('Tomato'), findsOneWidget);

    await tester.tap(find.text('Waiting'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
    expect(find.text('Maize'), findsNothing);

    await tester.tap(find.text('Answered'));
    await tester.pumpAndSettle();
    expect(find.text('Maize'), findsOneWidget);
    expect(find.text('Tomato'), findsNothing);
  });
}

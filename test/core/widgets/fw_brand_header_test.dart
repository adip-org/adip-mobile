import 'package:adip_mobile/core/widgets/fw_brand_header.dart';
import 'package:adip_mobile/core/widgets/fw_field_video_background.dart';
import 'package:adip_mobile/core/widgets/fw_logo_mark.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows logo, title and tagline over the field video', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FwBrandHeader(
            title: 'FarmWise',
            tagline: 'Healthy crops',
            photoLabel: 'Green field at sunrise',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('FarmWise'), findsOneWidget);
    expect(find.text('Healthy crops'), findsOneWidget);
    expect(find.byType(FwFieldVideoBackground), findsOneWidget);
    expect(find.byType(FwLogoMark), findsOneWidget);
    expect(find.bySemanticsLabel('Green field at sunrise'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

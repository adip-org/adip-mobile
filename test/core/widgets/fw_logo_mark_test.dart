import 'package:adip_mobile/app/theme/fw_colors.dart';
import 'package:adip_mobile/core/widgets/fw_logo_mark.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Image _image(WidgetTester tester) => tester.widget<Image>(find.byType(Image));

void main() {
  testWidgets('draws the flat mark in Sprout at the given size', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: FwLogoMark(size: 96))),
    );

    final image = _image(tester);
    expect((image.image as AssetImage).assetName, FwLogoMark.asset);
    expect(image.color, FwColors.sprout);
    expect(tester.getSize(find.byType(FwLogoMark)), const Size(96, 96));
  });

  testWidgets('can be drawn in another token colour', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: FwLogoMark(size: 44, color: FwColors.field)),
      ),
    );

    expect(_image(tester).color, FwColors.field);
  });

  testWidgets('is decorative: hidden from screen readers', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: FwLogoMark(size: 72))),
    );

    expect(_image(tester).excludeFromSemantics, isTrue);
  });

  testWidgets('is optically centred on the shape, not its bounding box', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: FwLogoMark(size: 233))),
    );

    // Area centroid of the design path is (133, 136) in its 216 x 233 frame;
    // drawn 233 tall it must land on the centre of the 233 box.
    final box = tester.getRect(find.byType(FwLogoMark));
    final image = tester.getRect(find.byType(Image));
    final imageLeft = image.left + (image.width - 216) / 2;
    final centroid = Offset(imageLeft + 133, image.top + 136);
    expect((centroid - box.center).distance, lessThan(1));
    expect(box.size, const Size(233, 233));
  });
}

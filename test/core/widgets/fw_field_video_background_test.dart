import 'package:adip_mobile/core/widgets/fw_field_video_background.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

Widget _host({bool reduceMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: const Scaffold(
      body: FwFieldVideoBackground(semanticLabel: 'Green field at sunrise'),
    ),
  ),
);

final _poster = find.byWidgetPredicate(
  (w) =>
      w is Image &&
      w.image is AssetImage &&
      (w.image as AssetImage).assetName == FwFieldVideoBackground.posterAsset,
);

void main() {
  testWidgets('shows the labelled poster frame under a scrim', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump();

    expect(_poster, findsOneWidget);
    expect(find.bySemanticsLabel('Green field at sunrise'), findsOneWidget);
  });

  testWidgets('keeps the still poster when reduce motion is on', (
    tester,
  ) async {
    await tester.pumpWidget(_host(reduceMotion: true));
    await tester.pump();

    expect(_poster, findsOneWidget);
    expect(find.byType(VideoPlayer), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('falls back to the poster when the video cannot play', (
    tester,
  ) async {
    // No video platform exists in widget tests, so initialise fails.
    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    expect(_poster, findsOneWidget);
    expect(find.byType(VideoPlayer), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disposes cleanly when removed', (tester) async {
    await tester.pumpWidget(_host());
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

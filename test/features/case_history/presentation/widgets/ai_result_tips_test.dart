import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/features/case_history/presentation/widgets/ai_result_tips.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('aiTipKindForLabel', () {
    test('matches known labels case-insensitively', () {
      expect(aiTipKindForLabel('Early blight (example)'), AiTipKind.blight);
      expect(aiTipKindForLabel('Leaf rust'), AiTipKind.rust);
      expect(aiTipKindForLabel('Bacterial wilt'), AiTipKind.wilt);
      expect(aiTipKindForLabel('Leaf discoloration'), AiTipKind.leafSpot);
      expect(aiTipKindForLabel('Aphid infestation'), AiTipKind.pest);
      expect(aiTipKindForLabel('Nitrogen deficiency'), AiTipKind.nutrient);
      expect(aiTipKindForLabel('Healthy'), AiTipKind.healthy);
    });

    test('unknown or missing labels fall back to generic', () {
      expect(aiTipKindForLabel('Sample AI result'), AiTipKind.generic);
      expect(aiTipKindForLabel(null), AiTipKind.generic);
      expect(aiTipKindForLabel(''), AiTipKind.generic);
    });
  });

  testWidgets('tips card is labelled preliminary and shows the label tip', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FwTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: AiResultTips(label: 'Early blight (example)'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AiResultTips.cardKey), findsOneWidget);
    expect(find.text('Preliminary tips'), findsOneWidget);
    expect(
      find.textContaining('Remove badly affected leaves'),
      findsOneWidget,
    );
    expect(find.textContaining('not expert advice'), findsOneWidget);
  });
}

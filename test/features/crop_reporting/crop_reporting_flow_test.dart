import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/features/case_history/presentation/screens/case_detail_screen.dart';
import 'package:adip_mobile/features/case_history/presentation/screens/my_cases_screen.dart';
import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/crop_reporting/data/repositories/crop_repository.dart';
import 'package:adip_mobile/features/crop_reporting/data/repositories/http_crop_repository.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:adip_mobile/features/farmer_dashboard/presentation/screens/farmer_home_screen.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';

class _TestCropRepository implements CropRepository {
  _TestCropRepository({this.cases = const []});

  final List<CropCase> cases;

  static final Uint8List _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  );

  @override
  Future<Uint8List> fetchPhotoBytes(String caseId, String photoId) async => _png;

  @override
  Future<CropCase> getCase(String caseId) async =>
      cases.firstWhere((c) => c.id == caseId);

  @override
  Future<LookupPage> listAdminAreas({String? cursor, int limit = 20}) async =>
      const LookupPage(items: []);

  @override
  Future<CasePage> listCases({String? cursor, int limit = 20}) async =>
      CasePage(items: cases);

  @override
  Future<LookupPage> listCrops({String? cursor, int limit = 20}) async =>
      const LookupPage(items: []);

  @override
  Future<CropCase> referCase(String caseId, String idempotencyKey) async =>
      cases.firstWhere((c) => c.id == caseId);

  @override
  Future<CropCase> saveCase(String caseId, CaseInput input) async => cases.first;

  @override
  Future<CropCase> uploadPhoto(
    String caseId,
    PhotoSelection photo,
    String idempotencyKey,
  ) async => cases.first;
}

Widget _wrap(Widget child, {required CropRepository repo}) {
  return ProviderScope(
    overrides: [cropRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(
      theme: FwTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  final sampleCases = [
    CropCase(
      id: '00000000-0000-4000-8000-000000000021',
      cropName: 'Maize',
      symptoms: 'Yellow-brown spots on the leaves.',
      status: CaseStatus.answered,
      photoId: '00000000-0000-4000-8000-000000000201',
      referralPending: false,
      assessment: const AssessmentSnapshot(
        outcome: AssessmentOutcome.uncertain,
        reason: 'uncertain',
      ),
      workerReply: WorkerReplySnapshot(
        id: '00000000-0000-4000-8000-000000000061',
        action: ReplyAction.advise,
        message: 'Arrange field inspection.',
        createdAt: DateTime.utc(2026, 12, 9, 10, 5),
        caseId: '00000000-0000-4000-8000-000000000021',
      ),
      createdAt: DateTime.utc(2026, 12, 9, 9, 0),
      woredaName: 'Demo woreda A',
      displayReference: 'FW-001',
    ),
    CropCase(
      id: '00000000-0000-4000-8000-000000000022',
      cropName: 'Tomato',
      symptoms: 'Brown spots on leaves.',
      status: CaseStatus.assessed,
      photoId: '00000000-0000-4000-8000-000000000202',
      referralPending: false,
      assessment: const AssessmentSnapshot(
        outcome: AssessmentOutcome.successful,
        label: 'Early blight',
        confidence: 0.78,
      ),
      createdAt: DateTime.utc(2026, 12, 9, 8, 30),
      woredaName: 'Demo woreda A',
      displayReference: 'FW-002',
    ),
  ];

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

  test('HttpCropRepository calls real endpoints and parses DTOs', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3002/v1'));
    final adapter = DioAdapter(dio: dio);
    final repo = HttpCropRepository(dio);

    adapter.onGet(
      '/crops',
      (server) => server.reply(200, {
        'items': [
          {'id': '00000000-0000-4000-8000-000000000101', 'name': 'Maize'},
        ],
        'nextCursor': null,
      }),
      queryParameters: {'limit': 20},
    );

    final crops = await repo.listCrops();
    expect(crops.items.single.name, 'Maize');
  });

  testWidgets('F01 FarmerHomeScreen renders recent cases and hero card', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const FarmerHomeScreen(),
        repo: _TestCropRepository(cases: sampleCases),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('From photo to expert in one tap'), findsOneWidget);
    expect(find.text('New crop report'), findsOneWidget);
    expect(find.text('Maize'), findsOneWidget);
  });

  testWidgets('F01 FarmerHomeScreen renders empty state when no cases', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const FarmerHomeScreen(), repo: _TestCropRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('No crop reports yet'), findsOneWidget);
  });

  testWidgets('F03 MyCasesScreen filters All, Waiting, and Answered', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const MyCasesScreen(),
        repo: _TestCropRepository(cases: sampleCases),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All (2)'), findsOneWidget);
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

  testWidgets('F04 CaseDetailScreen shows AI feedback tab with confidence', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const CaseDetailScreen(caseId: '00000000-0000-4000-8000-000000000022'),
        repo: _TestCropRepository(cases: sampleCases),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('AI feedback'));
    await tester.pumpAndSettle();

    expect(find.text('Possible issue'), findsOneWidget);
    expect(find.text('Early blight'), findsOneWidget);
    expect(find.text('Fairly sure'), findsOneWidget);
  });
}

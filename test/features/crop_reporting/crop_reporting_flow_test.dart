import 'package:adip_mobile/features/auth/presentation/providers/session_provider.dart';
import '../../helpers/fake_auth.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:adip_mobile/app/theme/fw_theme.dart';
import 'package:adip_mobile/core/network/app_failure.dart';
import 'package:adip_mobile/features/case_history/presentation/screens/case_detail_screen.dart';
import 'package:adip_mobile/features/case_history/presentation/screens/my_cases_screen.dart';
import 'package:adip_mobile/features/crop_reporting/data/models/crop_models.dart';
import 'package:adip_mobile/features/crop_reporting/data/repositories/crop_repository.dart';
import 'package:adip_mobile/features/crop_reporting/data/repositories/http_crop_repository.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/providers/crop_providers.dart';
import 'package:adip_mobile/features/crop_reporting/presentation/screens/new_report_screen.dart';
import 'package:adip_mobile/features/farmer_dashboard/presentation/screens/farmer_home_screen.dart';
import 'package:adip_mobile/l10n/app_localizations.dart';

class _TestCropRepository implements CropRepository {
  _TestCropRepository({
    this.cases = const [],
    this.assignedLocations = const [],
    this.crops = const [],
    this.onCreateCase,
    this.onGetCase,
  });

  final List<CropCase> cases;
  final List<AssignedLocation> assignedLocations;
  final List<LookupItem> crops;
  final Future<CropCase> Function(CaseInput input)? onCreateCase;
  final Future<CropCase> Function(String caseId)? onGetCase;

  static final Uint8List _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  );

  @override
  Future<Uint8List> fetchPhotoBytes(String caseId, String photoId) async =>
      _png;

  @override
  Future<CropCase> getCase(String caseId) async => onGetCase != null
      ? onGetCase!(caseId)
      : cases.firstWhere((c) => c.id == caseId);

  @override
  Future<LookupPage> listAdminAreas({String? cursor, int limit = 20}) async =>
      const LookupPage(items: []);

  @override
  Future<List<AssignedLocation>> listAssignedLocations() async =>
      assignedLocations;

  @override
  Future<CasePage> listCases({String? cursor, int limit = 20}) async =>
      CasePage(items: cases);

  @override
  Future<LookupPage> listCrops({String? cursor, int limit = 20}) async =>
      LookupPage(items: crops);

  @override
  Future<CropCase> referCase(String caseId, String idempotencyKey) async =>
      cases.firstWhere((c) => c.id == caseId);

  @override
  Future<CropCase> createCase(
    CaseInput input, {
    String? idempotencyKey,
  }) async => onCreateCase != null ? onCreateCase!(input) : cases.first;

  @override
  Future<CropCase> updateCase(String caseId, CaseInput input) async =>
      cases.first;

  @override
  Future<CropCase> updateSymptoms(String caseId, String symptoms) =>
      throw UnimplementedError();

  @override
  Future<void> deleteCase(String caseId) => throw UnimplementedError();

  @override
  Future<CropCase> uploadPhoto(
    String caseId,
    PhotoSelection photo,
    String idempotencyKey,
  ) async => cases.first;
}

Widget _wrap(Widget child, {required CropRepository repo}) {
  return ProviderScope(
    overrides: [
      activeUserProvider.overrideWithValue(farmerA),
      cropRepositoryProvider.overrideWithValue(repo),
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
      '/admin-areas/assigned',
      (server) => server.reply(200, {
        'items': [
          {
            'regionId': '00000000-0000-4000-8000-000000000091',
            'regionName': 'Oromia',
            'zoneId': '00000000-0000-4000-8000-000000000092',
            'zoneName': 'East Shewa',
            'woredaId': '00000000-0000-4000-8000-000000000012',
            'woredaName': 'Dugda',
          },
        ],
      }),
    );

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

    adapter.onPost(
      '/cases',
      (server) => server.reply(201, {
        'id': '00000000-0000-4000-8000-000000000021',
        'cropName': 'Maize',
        'symptoms': '',
        'status': 'submitted',
        'photoId': null,
        'referralPending': false,
        'assessment': null,
        'workerReply': null,
        'createdAt': '2026-12-09T09:00:00.000Z',
        'referredAt': null,
      }),
      data: {
        'cropId': '00000000-0000-4000-8000-000000000101',
        'symptoms': '',
        'woredaId': '00000000-0000-4000-8000-000000000011',
      },
    );

    final assigned = await repo.listAssignedLocations();
    expect(assigned.single.regionName, 'Oromia');
    expect(assigned.single.zoneName, 'East Shewa');
    expect(assigned.single.woredaName, 'Dugda');

    final crops = await repo.listCrops();
    expect(crops.items.single.name, 'Maize');

    final created = await repo.createCase(
      const CaseInput(
        cropId: '00000000-0000-4000-8000-000000000101',
        symptoms: '',
        woredaId: '00000000-0000-4000-8000-000000000011',
      ),
    );
    expect(created.id, '00000000-0000-4000-8000-000000000021');
    expect(created.status, CaseStatus.submitted);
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

  testWidgets(
    'F02 NewReportScreen auto-populates read-only region, zone, and woreda and submits registered woredaId',
    (tester) async {
      CaseInput? submittedInput;
      const dugdaId = '00000000-0000-4000-8000-000000000012';
      const maizeId = '00000000-0000-4000-8000-000000000101';

      final repo = _TestCropRepository(
        cases: sampleCases,
        assignedLocations: const [
          AssignedLocation(
            regionId: '00000000-0000-4000-8000-000000000091',
            regionName: 'Oromia',
            zoneId: '00000000-0000-4000-8000-000000000092',
            zoneName: 'East Shewa',
            woredaId: dugdaId,
            woredaName: 'Dugda',
          ),
        ],
        crops: const [LookupItem(id: maizeId, name: 'Maize')],
        onCreateCase: (input) async {
          submittedInput = input;
          return sampleCases.first;
        },
      );

      await tester.pumpWidget(_wrap(const NewReportScreen(), repo: repo));
      await tester.pumpAndSettle();

      // Region, Zone, and Woreda appear as read-only fields (not editable dropdowns)
      expect(find.byKey(const Key('f02-region-readonly')), findsOneWidget);
      expect(find.byKey(const Key('f02-zone-readonly')), findsOneWidget);
      expect(find.byKey(const Key('f02-woreda-readonly')), findsOneWidget);
      expect(find.text('Oromia'), findsOneWidget);
      expect(find.text('East Shewa'), findsOneWidget);
      expect(find.text('Dugda'), findsOneWidget);

      // Select crop and attach a photo via controller, then submit
      final container = ProviderScope.containerOf(
        tester.element(find.byType(NewReportScreen)),
      );
      container.read(newReportProvider.notifier).setCrop(maizeId);
      container
          .read(newReportProvider.notifier)
          .setPhoto(
            PhotoSelection(
              bytes: _TestCropRepository._png,
              fileName: 'leaf.png',
              mimeType: 'image/png',
            ),
          );
      await tester.pump();

      final saved = await container.read(newReportProvider.notifier).submit();
      expect(saved, isNotNull);
      expect(submittedInput?.woredaId, dugdaId);
      expect(submittedInput?.cropId, maizeId);
    },
  );

  testWidgets('F02 NewReportScreen crop select opens searchable bottom sheet', (
    tester,
  ) async {
    const crops = [
      LookupItem(id: 'c1', name: 'Barley'),
      LookupItem(id: 'c2', name: 'Chickpea'),
      LookupItem(id: 'c3', name: 'Coffee'),
      LookupItem(id: 'c4', name: 'Enset'),
      LookupItem(id: 'c5', name: 'Faba bean'),
      LookupItem(id: 'c6', name: 'Maize'),
      LookupItem(id: 'c7', name: 'Sorghum'),
      LookupItem(id: 'c8', name: 'Teff'),
      LookupItem(id: 'c9', name: 'Tomato'),
      LookupItem(id: 'c10', name: 'Wheat'),
    ];
    final repo = _TestCropRepository(
      cases: sampleCases,
      assignedLocations: const [
        AssignedLocation(
          regionId: 'r1',
          regionName: 'Oromia',
          zoneId: 'z1',
          zoneName: 'East Shewa',
          woredaId: 'w1',
          woredaName: 'Dugda',
        ),
      ],
      crops: crops,
    );

    await tester.pumpWidget(_wrap(const NewReportScreen(), repo: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('f02-crop-select')));
    await tester.pumpAndSettle();

    // More than 8 crops enables search inside the bottom sheet
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Search'), 'tef');
    await tester.pumpAndSettle();

    expect(find.text('Teff'), findsOneWidget);
    expect(find.text('Maize'), findsNothing);

    await tester.tap(find.text('Teff'));
    await tester.pumpAndSettle();

    expect(find.text('Teff'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(NewReportScreen)),
    );
    expect(container.read(newReportProvider).cropId, 'c8');
  });

  testWidgets(
    'F04 CaseDetailScreen auto-polls submitted case until AI assessment completes',
    (tester) async {
      const targetId = '00000000-0000-4000-8000-000000000023';
      var calls = 0;
      final repo = _TestCropRepository(
        onGetCase: (id) async {
          calls++;
          if (calls == 1) {
            return CropCase(
              id: targetId,
              cropName: 'Tomato',
              symptoms: 'Dark brown blotches',
              status: CaseStatus.submitted,
              photoId: '00000000-0000-4000-8000-000000000203',
              referralPending: false,
              createdAt: DateTime.utc(2026, 12, 25, 10, 26),
              woredaName: 'Ayehu Guwagusa',
            );
          }
          return CropCase(
            id: targetId,
            cropName: 'Tomato',
            symptoms: 'Dark brown blotches',
            status: CaseStatus.assessed,
            photoId: '00000000-0000-4000-8000-000000000203',
            referralPending: false,
            assessment: const AssessmentSnapshot(
              outcome: AssessmentOutcome.successful,
              label: 'Tomato late blight',
              confidence: 0.95,
              reason: 'Lesions indicate late blight infection.',
            ),
            createdAt: DateTime.utc(2026, 12, 25, 10, 26),
            woredaName: 'Ayehu Guwagusa',
          );
        },
      );

      await tester.pumpWidget(
        _wrap(const CaseDetailScreen(caseId: targetId), repo: repo),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Checking your photo'), findsWidgets);
      expect(calls, 1);

      // Advance past the 3-second auto-poll interval
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(calls, 2);
      expect(find.text('Early answer ready'), findsWidgets);
      expect(find.text('Tomato late blight'), findsOneWidget);
    },
  );

  testWidgets(
    'F03 MyCasesScreen empty state shows centered New crop report primary CTA',
    (tester) async {
      await tester.pumpWidget(
        _wrap(const MyCasesScreen(), repo: _TestCropRepository()),
      );
      await tester.pumpAndSettle();

      expect(find.text('No crop reports yet'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'New crop report'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'F04 CaseDetailScreen Overview card switches to AI tab and AI tab exposes Request expert review',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          const CaseDetailScreen(
            caseId: '00000000-0000-4000-8000-000000000022',
          ),
          repo: _TestCropRepository(cases: sampleCases),
        ),
      );
      await tester.pumpAndSettle();

      // Overview shows the tappable Preliminary AI feedback summary card
      await tester.tap(find.text('Early blight'));
      await tester.pumpAndSettle();

      // Now on AI feedback tab, with Request expert review CTA
      expect(find.text('What you can do now'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Request expert review'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'F04 CaseDetailScreen unavailable state shows centered Back to cases action',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          const CaseDetailScreen(
            caseId: '00000000-0000-4000-8000-000000000099',
          ),
          repo: _TestCropRepository(
            onGetCase: (_) async =>
                throw const AppFailure(FailureKind.notFound),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('This case is unavailable'), findsOneWidget);
      expect(
        find.widgetWithText(OutlinedButton, 'Back to cases'),
        findsOneWidget,
      );
    },
  );
}

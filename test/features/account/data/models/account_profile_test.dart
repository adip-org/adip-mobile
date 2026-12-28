import 'package:adip_mobile/features/account/data/models/account_profile.dart';
import 'package:adip_mobile/features/auth/data/models/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Backend docs/contracts/fixtures/v0.3/profile-worker.json
  const workerJson = {
    'id': '00000000-0000-4000-8000-000000000003',
    'role': 'extension_worker',
    'fullName': 'Demo Expert A',
    'phone': '+251900000003',
    'staffId': 'EW-DEMO-0003',
    'woredas': [
      {
        'id': '00000000-0000-4000-8000-000000000011',
        'name': "Ada'a",
        'zone': 'East Shewa',
        'region': 'Oromia',
      },
    ],
  };

  test('parses every Profile field', () {
    final p = AccountProfile.fromJson(workerJson);
    expect(p.id, '00000000-0000-4000-8000-000000000003');
    expect(p.role, UserRole.extensionWorker);
    expect(p.fullName, 'Demo Expert A');
    expect(p.phone, '+251900000003');
    expect(p.staffId, 'EW-DEMO-0003');
    expect(p.woredas, const [
      WoredaRef(
        id: '00000000-0000-4000-8000-000000000011',
        name: "Ada'a",
        zone: 'East Shewa',
        region: 'Oromia',
      ),
    ]);
  });

  test('region and zone names are listed once each', () {
    final p = AccountProfile.fromJson({
      ...workerJson,
      'woredas': [
        ...workerJson['woredas']! as List,
        {
          'id': '00000000-0000-4000-8000-000000000012',
          'name': 'Dugda',
          'zone': 'East Shewa',
          'region': 'Oromia',
        },
        {'id': '00000000-0000-4000-8000-000000000013', 'name': 'X'},
      ],
    });
    expect(p.regionNames, 'Oromia');
    expect(p.zoneNames, 'East Shewa');
    expect(p.woredas.last.zone, isNull);
  });

  test('keeps a null staff ID null and allows no woredas', () {
    final p = AccountProfile.fromJson({
      ...workerJson,
      'role': 'farmer',
      'staffId': null,
      'woredas': <Object>[],
    });
    expect(p.staffId, isNull);
    expect(p.woredas, isEmpty);
    expect(p.role, UserRole.farmer);
  });

  test('derives avatar initials and the national phone digits', () {
    final p = AccountProfile.fromJson(workerJson);
    expect(p.initials, 'DA');
    expect(p.nationalNumber, '900000003');
    expect(p.copyWith(fullName: 'abebe').initials, 'A');
    expect(p.copyWith(fullName: '  Abebe   Kebede Tola ').initials, 'AT');
  });

  test('ProfileUpdate sends only the fields that changed', () {
    expect(const ProfileUpdate().isEmpty, isTrue);
    expect(const ProfileUpdate(fullName: '  Almaz ').toJson(), {
      'fullName': 'Almaz',
    });
    expect(
      const ProfileUpdate(phone: '+251911223344', woredaId: 'w').toJson(),
      {'phone': '+251911223344', 'woredaId': 'w'},
    );
  });
}

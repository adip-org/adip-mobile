import 'package:adip_mobile/features/auth/data/models/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const farmerA = '00000000-0000-4000-8000-000000000001';
  const woredaA = '00000000-0000-4000-8000-000000000011';

  test('AuthSession parses the contract Session DTO', () {
    final session = AuthSession.fromJson({
      'accessToken': 'jwt',
      'expiresIn': 3600,
      'user': {
        'id': farmerA,
        'role': 'farmer',
        'woredaIds': [woredaA],
      },
    });

    expect(session.accessToken, 'jwt');
    expect(session.expiresIn, 3600);
    expect(
      session.user,
      const AuthUser(id: farmerA, role: UserRole.farmer, woredaIds: [woredaA]),
    );
  });

  test('role extension_worker maps to UserRole.extensionWorker', () {
    expect(UserRole.fromWire('extension_worker'), UserRole.extensionWorker);
  });

  test('an unexpected role becomes UserRole.unknown instead of crashing', () {
    final user = AuthUser.fromJson({
      'id': farmerA,
      'role': 'admin',
      'woredaIds': <String>[],
    });
    expect(user.role, UserRole.unknown);
  });
}

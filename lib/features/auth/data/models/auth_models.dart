/// Role strings from the contract. `unknown` keeps the app safe if the server
/// ever sends a value this build does not know.
enum UserRole {
  farmer('farmer'),
  extensionWorker('extension_worker'),
  unknown('unknown');

  const UserRole(this.wire);
  final String wire;

  static UserRole fromWire(Object? value) => UserRole.values.firstWhere(
    (r) => r.wire == value,
    orElse: () => UserRole.unknown,
  );
}

/// OpenAPI `User`: `{id, role, woredaIds}`.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.role,
    required this.woredaIds,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String,
    role: UserRole.fromWire(json['role']),
    woredaIds: [for (final id in json['woredaIds'] as List) id as String],
  );

  final String id;
  final UserRole role;
  final List<String> woredaIds;

  @override
  bool operator ==(Object other) =>
      other is AuthUser &&
      other.id == id &&
      other.role == role &&
      other.woredaIds.join(',') == woredaIds.join(',');

  @override
  int get hashCode => Object.hash(id, role, woredaIds.join(','));
}

/// OpenAPI `Session`: `{accessToken, expiresIn, user}`.
class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.expiresIn,
    required this.user,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
    accessToken: json['accessToken'] as String,
    expiresIn: json['expiresIn'] as int,
    user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
  );

  final String accessToken;

  /// Seconds until the token expires (3600 in the current contract).
  final int expiresIn;
  final AuthUser user;
}

/// Ethiopian administrative levels: region › zone › woreda.
enum AreaLevel {
  region,
  zone,
  woreda;

  static AreaLevel fromWire(Object? value) => AreaLevel.values.firstWhere(
    (l) => l.name == value,
    orElse: () => AreaLevel.woreda,
  );
}

/// One entry from GET /auth/areas.
class AdminArea {
  const AdminArea({required this.id, required this.name, required this.level});

  factory AdminArea.fromJson(Map<String, dynamic> json) => AdminArea(
    id: json['id'] as String,
    name: json['name'] as String,
    level: AreaLevel.fromWire(json['level']),
  );

  final String id;
  final String name;
  final AreaLevel level;

  @override
  bool operator ==(Object other) =>
      other is AdminArea &&
      other.id == id &&
      other.name == name &&
      other.level == level;

  @override
  int get hashCode => Object.hash(id, name, level);
}

/// A03 / A03-worker form. [inviteCode] is required for extension workers only.
class SignUpInput {
  const SignUpInput({
    required this.fullName,
    required this.phone,
    required this.woredaId,
    required this.password,
    this.inviteCode,
  });

  final String fullName;
  final String phone;
  final String woredaId;
  final String password;

  /// Single-use code from the office (extension workers only).
  final String? inviteCode;

  Map<String, dynamic> toJson() => {
    'fullName': fullName.trim(),
    'phone': phone.trim(),
    'woredaId': woredaId,
    'password': password,
    if (inviteCode != null) 'inviteCode': inviteCode!.trim(),
  };
}

import '../../../auth/data/models/auth_models.dart';

/// One woreda with its name and parents (OpenAPI `WoredaRef`).
class WoredaRef {
  const WoredaRef({
    required this.id,
    required this.name,
    this.zone,
    this.region,
  });

  factory WoredaRef.fromJson(Map<String, dynamic> json) => WoredaRef(
    id: json['id'] as String,
    name: json['name'] as String,
    zone: json['zone'] as String?,
    region: json['region'] as String?,
  );

  final String id;
  final String name;

  /// Parent zone name (null if the server has none).
  final String? zone;

  /// Region name (null if the server has none).
  final String? region;

  @override
  bool operator ==(Object other) =>
      other is WoredaRef &&
      other.id == id &&
      other.name == name &&
      other.zone == zone &&
      other.region == region;

  @override
  int get hashCode => Object.hash(id, name, zone, region);
}

/// OpenAPI `Profile` (GET/PATCH /me/profile): the signed-in user's own account.
class AccountProfile {
  const AccountProfile({
    required this.id,
    required this.role,
    required this.fullName,
    required this.phone,
    required this.staffId,
    required this.woredas,
  });

  factory AccountProfile.fromJson(Map<String, dynamic> json) => AccountProfile(
    id: json['id'] as String,
    role: UserRole.fromWire(json['role']),
    fullName: json['fullName'] as String,
    phone: json['phone'] as String,
    staffId: json['staffId'] as String?,
    woredas: [
      for (final w in json['woredas'] as List)
        WoredaRef.fromJson(w as Map<String, dynamic>),
    ],
  );

  final String id;
  final UserRole role;
  final String fullName;

  /// E.164, e.g. `+251911223344`.
  final String phone;

  /// Extension workers: set by the office (null until it is). Farmers: null.
  final String? staffId;

  /// Farmer: their woreda. Extension worker: assigned woredas.
  final List<WoredaRef> woredas;

  /// Distinct region names of [woredas], comma-separated ('' if none).
  String get regionNames => _distinct(woredas.map((w) => w.region));

  /// Distinct zone names of [woredas], comma-separated ('' if none).
  String get zoneNames => _distinct(woredas.map((w) => w.zone));

  static String _distinct(Iterable<String?> names) =>
      names.whereType<String>().toSet().join(', ');

  /// The 9 digits after +251, for the phone field ("911223344").
  String get nationalNumber =>
      phone.startsWith('+251') ? phone.substring(4) : phone;

  /// Up to two initials for the avatar, e.g. "Abebe Kebede" → "AK".
  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    String head(String word) => String.fromCharCode(word.runes.first);
    final last = parts.length > 1 ? head(parts.last) : '';
    return (head(parts.first) + last).toUpperCase();
  }

  AccountProfile copyWith({
    String? fullName,
    String? phone,
    List<WoredaRef>? woredas,
  }) => AccountProfile(
    id: id,
    role: role,
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    staffId: staffId,
    woredas: woredas ?? this.woredas,
  );
}

/// OpenAPI `ProfileUpdate`. Null fields are not sent (the server keeps them).
class ProfileUpdate {
  const ProfileUpdate({this.fullName, this.phone, this.woredaId});

  final String? fullName;

  /// E.164 or any common Ethiopian format.
  final String? phone;

  /// Farmers only.
  final String? woredaId;

  bool get isEmpty => fullName == null && phone == null && woredaId == null;

  Map<String, dynamic> toJson() => {
    if (fullName != null) 'fullName': fullName!.trim(),
    'phone': ?phone,
    'woredaId': ?woredaId,
  };
}

/// Passenger profile model aligned with `GET /api/v1/me` and `models.Passenger`.
///
/// Security: Never stores raw passwords or password hashes.
/// Note: `dateOfBirth` is optional/nullable (absent in confirmed `GET /api/v1/me`)
/// and is intentionally omitted from [toUpdateJson] until backend confirms its
/// exact string format (`YYYY-MM-DD` vs ISO-8601).
class PassengerProfile {
  final int passengerId;
  final String? userType;
  final String? role;
  final String firstName;
  final String lastName;
  final String? gender; // 'MALE' | 'FEMALE' | 'OTHER'
  final String? nationality;
  final DateTime? dateOfBirth;
  final String email;
  final String? phoneNumber;
  final String authProvider; // 'local' | 'google'
  final String? profileImage;
  final String status; // 'active' | 'inactive' | 'suspended'
  final DateTime? createdAt;
  final DateTime? lastLoginAt;

  const PassengerProfile({
    required this.passengerId,
    this.userType,
    this.role,
    required this.firstName,
    required this.lastName,
    this.gender,
    this.nationality,
    this.dateOfBirth,
    required this.email,
    this.phoneNumber,
    this.authProvider = 'local',
    this.profileImage,
    this.status = 'active',
    this.createdAt,
    this.lastLoginAt,
  });

  String get fullName => '$firstName $lastName'.trim();

  bool get isLocalAccount => authProvider == 'local';

  PassengerProfile copyWith({
    int? passengerId,
    String? userType,
    String? role,
    String? firstName,
    String? lastName,
    String? gender,
    String? nationality,
    DateTime? dateOfBirth,
    String? email,
    String? phoneNumber,
    String? authProvider,
    String? profileImage,
    String? status,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return PassengerProfile(
      passengerId: passengerId ?? this.passengerId,
      userType: userType ?? this.userType,
      role: role ?? this.role,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      gender: gender ?? this.gender,
      nationality: nationality ?? this.nationality,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      authProvider: authProvider ?? this.authProvider,
      profileImage: profileImage ?? this.profileImage,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  factory PassengerProfile.fromJson(Map<String, dynamic> json) {
    final dobRaw = json['date_of_birth'] as String?;
    final createdAtRaw = json['created_at'] as String?;
    final lastLoginRaw = json['last_login_at'] as String?;
    return PassengerProfile(
      passengerId: (json['passenger_id'] as int?) ?? 0,
      userType: json['user_type'] as String?,
      role: json['role'] as String?,
      firstName: (json['first_name'] as String?) ?? '',
      lastName: (json['last_name'] as String?) ?? '',
      gender: json['gender'] as String?,
      nationality: json['nationality'] as String?,
      dateOfBirth: dobRaw != null ? DateTime.tryParse(dobRaw) : null,
      email: (json['email'] as String?) ?? '',
      phoneNumber: json['phone_number'] as String?,
      authProvider: (json['auth_provider'] as String?) ?? 'local',
      profileImage: json['profile_image'] as String?,
      status: (json['status'] as String?) ?? 'active',
      createdAt: createdAtRaw != null ? DateTime.tryParse(createdAtRaw) : null,
      lastLoginAt:
          lastLoginRaw != null ? DateTime.tryParse(lastLoginRaw) : null,
    );
  }

  /// Request payload for `PUT /api/v1/me` (`handlers.authUpdateProfileReq`).
  ///
  /// Intentionally omits `date_of_birth` until backend confirms exact format,
  /// and omits `email` since `authUpdateProfileReq` does not accept `email`.
  Map<String, dynamic> toUpdateJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'gender': ?gender,
      'nationality': ?nationality,
      'phone_number': ?phoneNumber,
      'profile_image': ?profileImage,
    };
  }
}

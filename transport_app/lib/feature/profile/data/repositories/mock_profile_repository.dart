import '../models/passenger_profile.dart';
import '../models/support_info.dart';
import '../services/profile_api_client.dart';
import '../services/profile_token_storage.dart';
import 'profile_repository.dart';

/// In-memory mock repository used while backend APIs are under development.
class MockProfileRepository implements ProfileRepository {
  final ProfileTokenStorage tokenStorage;
  PassengerProfile _currentProfile;
  String _mockPassword;

  MockProfileRepository({
    required this.tokenStorage,
    PassengerProfile? initialProfile,
    String initialPassword = 'Password123',
  })  : _mockPassword = initialPassword,
        _currentProfile = initialProfile ??
            PassengerProfile(
              passengerId: 1,
              firstName: 'Horng',
              lastName: 'Lim',
              gender: 'MALE',
              nationality: 'Cambodian',
              dateOfBirth: DateTime(1992, 8, 15),
              email: 'limhorng@example.com',
              phoneNumber: '+855 012 345 678',
              authProvider: 'local',
              profileImage: null,
              status: 'active',
              lastLoginAt: DateTime(2026, 12, 11, 20, 0),
            );

  @override
  Future<PassengerProfile> fetchProfile() async {
    return _currentProfile;
  }

  @override
  Future<PassengerProfile> updateProfile(PassengerProfile updated) async {
    _currentProfile = updated.copyWith(
      email: _currentProfile.isLocalAccount
          ? updated.email
          : _currentProfile.email,
    );
    return _currentProfile;
  }

  @override
  Future<String> uploadAvatar(String localFilePath) async {
    return localFilePath;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!_currentProfile.isLocalAccount) {
      throw const ProfileApiException(
        'Password change is only available for local accounts',
        statusCode: 400,
      );
    }
    if (currentPassword != _mockPassword) {
      throw const ProfileApiException(
        'Current password is incorrect',
        statusCode: 400,
      );
    }
    _mockPassword = newPassword;
  }

  @override
  Future<void> logout() async {
    await tokenStorage.clearTokens();
  }

  @override
  Future<void> deleteAccount({required String confirmation}) async {
    if (confirmation.trim().toLowerCase() != 'delete') {
      throw const ProfileApiException(
        'Confirmation text must be "delete"',
        statusCode: 400,
      );
    }
    await tokenStorage.clearTokens();
  }

  @override
  Future<SupportInfo> fetchSupportInfo() async {
    return SupportInfo.placeholder();
  }
}

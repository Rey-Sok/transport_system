import '../models/passenger_profile.dart';
import '../models/support_info.dart';

/// Contract for passenger profile, security, and support operations.
abstract class ProfileRepository {
  Future<PassengerProfile> fetchProfile();

  Future<PassengerProfile> updateProfile(PassengerProfile updated);

  Future<String> uploadAvatar(String localFilePath);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> logout();

  Future<void> deleteAccount({required String confirmation});

  Future<SupportInfo> fetchSupportInfo();
}

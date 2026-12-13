import '../models/passenger_profile.dart';
import '../models/support_info.dart';
import '../services/profile_api_client.dart';
import '../services/profile_token_storage.dart';
import 'profile_repository.dart';

/// REST-backed repository aligned with `doc/doc.json`.
class ApiProfileRepository implements ProfileRepository {
  final ProfileApiClient apiClient;
  final ProfileTokenStorage tokenStorage;

  const ApiProfileRepository({
    required this.apiClient,
    required this.tokenStorage,
  });

  @override
  Future<PassengerProfile> fetchProfile() async {
    final json = await apiClient.get('/api/v1/me');
    return PassengerProfile.fromJson(_extractProfileMap(json));
  }

  @override
  Future<PassengerProfile> updateProfile(PassengerProfile updated) async {
    final json = await apiClient.put(
      '/api/v1/me',
      body: updated.toUpdateJson(),
    );
    return PassengerProfile.fromJson(_extractProfileMap(json));
  }

  @override
  Future<String> uploadAvatar(String localFilePath) async {
    throw const ProfileApiException(
      'Server-side avatar upload is not available yet.',
      statusCode: 501,
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await apiClient.patch(
      '/api/v1/change-password',
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
  }

  @override
  Future<void> logout() async {
    final refreshToken = await tokenStorage.getRefreshToken();
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await apiClient.post(
          '/api/v1/logout',
          body: {'refresh_token': refreshToken},
        );
      }
    } finally {
      await tokenStorage.clearTokens();
    }
  }

  @override
  Future<void> deleteAccount({required String confirmation}) async {
    throw const ProfileApiException(
      'Self-service account deletion is not supported by the backend API yet.',
      statusCode: 501,
    );
  }

  @override
  Future<SupportInfo> fetchSupportInfo() async {
    return SupportInfo.placeholder();
  }

  /// Confirmed `GET /api/v1/me` response places the passenger object directly
  /// inside `data`.
  ///
  /// TODO(backend): Confirm `PUT /api/v1/me` response structure (currently
  /// assumed to return the updated passenger object in `data` as well).
  Map<String, dynamic> _extractProfileMap(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is Map<String, dynamic>) {
      return data;
    }
    return json;
  }
}

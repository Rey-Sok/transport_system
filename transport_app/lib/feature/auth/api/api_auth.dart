import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/token.dart';

class AuthApi {
  // Reuse the shared Dio instance.
  final Dio _dio = ApiClient.dio;

  Future<void> _saveTokensFromResponse(dynamic result) async {
    if (result is! Map<String, dynamic>) return;
    final data = result['data'];
    if (data is! Map<String, dynamic>) return;

    final tokenMap = data['tokens'] is Map<String, dynamic>
        ? data['tokens'] as Map<String, dynamic>
        : data;

    final accessToken = tokenMap['access_token'] as String?;
    final refreshToken = tokenMap['refresh_token'] as String?;

    if (accessToken != null &&
        accessToken.isNotEmpty &&
        refreshToken != null &&
        refreshToken.isNotEmpty) {
      await TokenStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    }
  }

  // 1. Login
  Future<dynamic> login(Map<String, dynamic> data) async {
    final response = await _dio.post('/login', data: data);
    final result = response.data;
    await _saveTokensFromResponse(result);
    return result;
  }

  // 2. Register Passenger
  Future<dynamic> register(Map<String, dynamic> data) async {
    final response = await _dio.post('/register', data: data);
    final result = response.data;
    await _saveTokensFromResponse(result);
    return result;
  }

  // 3. Refresh Token
  Future<dynamic> refreshToken() async {
    final refreshToken = await TokenStorage.getRefreshToken();

    if (refreshToken == null) {
      throw Exception('Refresh token not found. Please login again.');
    }

    final response = await _dio.post(
      '/refresh',
      data: {'refresh_token': refreshToken},
    );

    final result = response.data;
    final data = result is Map<String, dynamic> ? result['data'] : null;
    final tokenMap = data is Map<String, dynamic>
        ? (data['tokens'] is Map<String, dynamic>
              ? data['tokens'] as Map<String, dynamic>
              : data)
        : null;

    final accessToken = tokenMap?['access_token'] as String?;
    final newRefreshToken = tokenMap?['refresh_token'] as String?;

    if (accessToken == null || newRefreshToken == null) {
      throw Exception('Invalid refresh token response');
    }

    await TokenStorage.saveTokens(
      accessToken: accessToken,
      refreshToken: newRefreshToken,
    );

    return result;
  }

  // 4. Logout
  Future<dynamic> logout() async {
    // Call backend logout API.
    final response = await _dio.post('/logout');

    // Clear local tokens after successful logout.
    await TokenStorage.clearTokens();

    return response.data;
  }

  // 5. Get Current User Profile
  Future<dynamic> getProfile() async {
    final response = await _dio.get('/me');
    return response.data;
  }

  // 6. Update Current User Profile
  Future<dynamic> updateProfile(Map<String, dynamic> data) async {
    final response = await _dio.put('/me', data: data);
    return response.data;
  }

  // 7. Change Password
  Future<dynamic> changePassword(Map<String, dynamic> data) async {
    final response = await _dio.patch('/change-password', data: data);

    return response.data;
  }

  // 8. Forgot Password
  Future<dynamic> forgotPassword(Map<String, dynamic> data) async {
    final response = await _dio.post('/forgot-password', data: data);

    return response.data;
  }

  // 9. Verify Reset Password OTP
  Future<dynamic> verifyResetOtp(Map<String, dynamic> data) async {
    final response = await _dio.post('/verify-reset-otp', data: data);

    return response.data;
  }

  // 10. Reset Password
  Future<dynamic> resetPassword(Map<String, dynamic> data) async {
    final response = await _dio.post('/reset-password', data: data);

    return response.data;
  }
}

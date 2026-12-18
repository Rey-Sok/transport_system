import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/token.dart';

class AuthApi {
  // Reuse the shared Dio instance.
  final Dio _dio = ApiClient.dio;

  // 1. Login
  Future<dynamic> login(Map<String, dynamic> data) async {
    // Send login request.
    final response = await _dio.post('/login', data: data);

    // Get response data.
    final result = response.data;

    // Login returns tokens under data.tokens (see doc/doc.json).
    final responseData = result['data'];
    final tokenData = responseData is Map<String, dynamic>
        ? responseData['tokens']
        : null;
    final tokens = tokenData is Map<String, dynamic>
        ? tokenData
        : responseData is Map<String, dynamic>
        ? responseData
        : <String, dynamic>{};
    final accessToken = tokens['access_token'];
    final refreshToken = tokens['refresh_token'];

    // Save tokens securely.
    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty) {
      throw const FormatException(
        'Login response did not contain valid access and refresh tokens',
      );
    }

    await TokenStorage.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    return result;
  }

  // 2. Register Passenger
  Future<dynamic> register(Map<String, dynamic> data) async {
    final response = await _dio.post('/register', data: data);
    return response.data;
  }

  // 3. Refresh Token
  Future<dynamic> refreshToken() async {
    // 1. Get saved refresh token.
    final refreshToken = await TokenStorage.getRefreshToken();

    if (refreshToken == null) {
      throw Exception('Refresh token not found. Please login again.');
    }

    // 2. Send refresh token to backend.
    final response = await _dio.post(
      '/refresh',
      data: {'refresh_token': refreshToken},
    );

    // 3. Get response data.
    final result = response.data;

    // 4. Extract new tokens.
    final accessToken = result['data']['access_token'];
    final newRefreshToken = result['data']['refresh_token'];

    // 5. Save new tokens.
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


import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../api/api_auth.dart';
import '../models/data_structure.dart';
import '../../../core/storage/token.dart';
import '../../../core/widgets/app_alert.dart';
import '../../../core/widgets/app_loading.dart';

class AuthProvider extends ChangeNotifier {
  // Reuse AuthApi to communicate with backend.
  final AuthApi _authApi = AuthApi();

  // Store login status.
  bool isLoggedIn = false;

  // Store current user profile.
  dynamic user;

  // Store API error message.
  String? errorMessage;

  // Handle API requests and global loading.
  Future<T?> _handleRequest<T>(
      Future<T> Function() request,
      ) async {
    try {
      errorMessage = null;

      // Show global loading.
      AppLoading.show();

      // Execute API request.
      return await request();
    } catch (e) {
      errorMessage = _getErrorMessage(e);
      return null;
    } finally {
      // Hide global loading after request finishes.
      AppLoading.hide();
    }
  }

  // 1. Login
  Future<bool> login(LoginRequest request) async {
    final result = await _handleRequest(
          () => _authApi.login(request.toJson()),
    );

    if (result == null) {
      isLoggedIn = false;
      AppAlert.error(errorMessage ?? 'Unable to log in. Please try again.');
      notifyListeners();
      return false;
    }

    // Login API saves access and refresh tokens.
    isLoggedIn = true;
    AppAlert.success('You are now logged in.');
    notifyListeners();

    return true;
  }

  String _getErrorMessage(Object error) {
    if (error is DioException) {
      final responseData = error.response?.data;
      if (responseData is Map<String, dynamic>) {
        final message = responseData['message'];
        if (message is String && message.isNotEmpty) {
          return message;
        }
      }

      if (error.message != null && error.message!.isNotEmpty) {
        return error.message!;
      }

      return 'Unable to connect. Please try again.';
    }

    return error.toString().replaceFirst('Exception: ', '');
  }

  // 2. Register Passenger
  Future<bool> register(RegisterRequest request) async {
    final result = await _handleRequest(
          () => _authApi.register(request.toJson()),
    );

    if (result == null) {
      AppAlert.error(errorMessage ?? 'Unable to register. Please try again.');
      notifyListeners();
      return false;
    }

    AppAlert.success('Account created successfully!');
    notifyListeners();

    return true;
  }

  // 3. Refresh Token
  Future<bool> refreshToken() async {
    final result = await _handleRequest(
          () => _authApi.refreshToken(),
    );

    return result != null;
  }

  // 4. Logout
  Future<void> logout() async {
    try {
      await _handleRequest(
            () => _authApi.logout(),
      );
    } finally {
      // Clear local tokens even if API request fails.
      await TokenStorage.clearTokens();

      isLoggedIn = false;
      user = null;

      notifyListeners();
    }
  }

  // 5. Get Current User Profile
  Future<dynamic> getProfile() async {
    final result = await _handleRequest(
          () => _authApi.getProfile(),
    );

    if (result != null) {
      user = result['data'];
      notifyListeners();
    }

    return result;
  }

  // 6. Update Current User Profile
  Future<dynamic> updateProfile(
      Map<String, dynamic> data,
      ) async {
    final result = await _handleRequest(
          () => _authApi.updateProfile(data),
    );

    if (result != null) {
      user = result['data'];
      notifyListeners();
    }

    return result;
  }

  // 7. Change Password
  Future<dynamic> changePassword(
      Map<String, dynamic> data,
      ) async {
    return await _handleRequest(
          () => _authApi.changePassword(data),
    );
  }

  // 8. Forgot Password
  Future<dynamic> forgotPassword(
      Map<String, dynamic> data,
      ) async {
    return await _handleRequest(
          () => _authApi.forgotPassword(data),
    );
  }

  // 9. Verify Reset Password OTP
  Future<dynamic> verifyResetOtp(
      Map<String, dynamic> data,
      ) async {
    return await _handleRequest(
          () => _authApi.verifyResetOtp(data),
    );
  }

  // 10. Reset Password
  Future<dynamic> resetPassword(
      Map<String, dynamic> data,
      ) async {
    return await _handleRequest(
          () => _authApi.resetPassword(data),
    );
  }

  // 11. Check login status when app starts.
  Future<void> checkAuthStatus() async {
    final token = await TokenStorage.getAccessToken();

    isLoggedIn = token != null && token.isNotEmpty;

    notifyListeners();
  }
}

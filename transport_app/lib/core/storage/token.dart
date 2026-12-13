import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  // Shared secure storage instance.
  static const FlutterSecureStorage _storage =
  FlutterSecureStorage();

  // Save access token.
  static Future<void> saveAccessToken(String token) async {
    await _storage.write(
      key: 'access_token',
      value: token,
    );
  }

  // Save refresh token.
  static Future<void> saveRefreshToken(String token) async {
    await _storage.write(
      key: 'refresh_token',
      value: token,
    );
  }

  // Read access token.
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: 'access_token');
  }

  // Read refresh token.
  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: 'refresh_token');
  }

  // Save both tokens.
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await saveAccessToken(accessToken);
    await saveRefreshToken(refreshToken);
  }

  // Clear both tokens.
  static Future<void> clearTokens() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }
}
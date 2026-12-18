
import 'package:cam_ride/core/storage/token.dart';

/// Abstraction for storing authentication tokens securely.
abstract class ProfileTokenStorage {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  });
  Future<void> clearTokens();
}

/// Production token storage backed by [FlutterSecureStorage]
/// (Android Keystore / iOS Keychain / Windows Credential Manager).
class SecureProfileTokenStorage implements ProfileTokenStorage {
  const SecureProfileTokenStorage();

  @override
  Future<String?> getAccessToken() => TokenStorage.getAccessToken();

  @override
  Future<String?> getRefreshToken() => TokenStorage.getRefreshToken();

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) => TokenStorage.saveTokens(
    accessToken: accessToken,
    refreshToken: refreshToken,
  );

  @override
  Future<void> clearTokens() => TokenStorage.clearTokens();
}

/// In-memory token store used ONLY for unit/widget tests and mock repositories.
class InMemoryProfileTokenStorage implements ProfileTokenStorage {
  String? _accessToken;
  String? _refreshToken;

  InMemoryProfileTokenStorage({
    String? initialAccessToken,
    String? initialRefreshToken,
  }) : _accessToken = initialAccessToken,
       _refreshToken = initialRefreshToken;

  @override
  Future<String?> getAccessToken() async => _accessToken;

  @override
  Future<String?> getRefreshToken() async => _refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  @override
  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
  }
}

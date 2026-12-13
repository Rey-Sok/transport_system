import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
  static const String _accessTokenKey = 'camride_access_token';
  static const String _refreshTokenKey = 'camride_refresh_token';

  final FlutterSecureStorage _storage;

  const SecureProfileTokenStorage({
    FlutterSecureStorage? storage,
  }) : _storage = storage ?? const FlutterSecureStorage();

  @override
  Future<String?> getAccessToken() => _storage.read(key: _accessTokenKey);

  @override
  Future<String?> getRefreshToken() => _storage.read(key: _refreshTokenKey);

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(key: _accessTokenKey, value: accessToken),
      _storage.write(key: _refreshTokenKey, value: refreshToken),
    ]);
  }

  @override
  Future<void> clearTokens() async {
    await Future.wait([
      _storage.delete(key: _accessTokenKey),
      _storage.delete(key: _refreshTokenKey),
    ]);
  }
}

/// In-memory token store used ONLY for unit/widget tests and mock repositories.
class InMemoryProfileTokenStorage implements ProfileTokenStorage {
  String? _accessToken;
  String? _refreshToken;

  InMemoryProfileTokenStorage({
    String? initialAccessToken,
    String? initialRefreshToken,
  })  : _accessToken = initialAccessToken,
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

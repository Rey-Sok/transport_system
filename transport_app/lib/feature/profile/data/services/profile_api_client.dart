import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'profile_token_storage.dart';

class ProfileApiException implements Exception {
  final int? statusCode;
  final String message;

  const ProfileApiException(this.message, {this.statusCode});

  @override
  String toString() =>
      'ProfileApiException(statusCode: $statusCode, message: $message)';
}

/// Shared API client for Profile REST requests (base URL, Bearer token injection,
/// SwaggerErrorResponse parsing, and single-retry 401 token refresh).
class ProfileApiClient {
  static const String defaultBaseUrl = 'https://transport-api-rnn3.onrender.com';
  static const String refreshPath = '/api/v1/refresh';

  final String baseUrl;
  final ProfileTokenStorage tokenStorage;
  final HttpClient? _httpClient;

  Future<bool>? _inFlightRefresh;

  ProfileApiClient({
    this.baseUrl = defaultBaseUrl,
    required this.tokenStorage,
    this._httpClient,
  });

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('POST', path, body: body);

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('PUT', path, body: body);

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _send('DELETE', path, body: body);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool isRetry = false,
  }) async {
    final client = _httpClient ?? HttpClient();
    final uri = Uri.parse('$baseUrl$path');

    try {
      final request = await client.openUrl(method, uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');

      if (path != refreshPath) {
        final token = await tokenStorage.getAccessToken();
        if (token != null && token.isNotEmpty) {
          request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
        }
      }

      if (body != null) {
        request.write(jsonEncode(body));
      }

      final response = await request.close();
      final raw = await response.transform(utf8.decoder).join();
      final decoded = _decodeJson(raw);

      if (response.statusCode == HttpStatus.unauthorized &&
          !isRetry &&
          path != refreshPath) {
        final refreshed = await _refreshTokensSingleFlight();
        if (refreshed) {
          return _send(method, path, body: body, isRetry: true);
        }
        throw ProfileApiException(
          _extractErrorMessage(decoded, response.statusCode),
          statusCode: response.statusCode,
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ProfileApiException(
          _extractErrorMessage(decoded, response.statusCode),
          statusCode: response.statusCode,
        );
      }

      return decoded;
    } on ProfileApiException {
      rethrow;
    } on SocketException catch (e) {
      throw ProfileApiException('Network error: ${e.message}');
    } on FormatException {
      throw const ProfileApiException('Invalid response format from server');
    } finally {
      if (_httpClient == null) {
        client.close();
      }
    }
  }

  /// Ensures concurrent 401 responses trigger only one `/api/v1/refresh` call.
  Future<bool> _refreshTokensSingleFlight() {
    final existing = _inFlightRefresh;
    if (existing != null) return existing;

    final future = _performTokenRefresh().whenComplete(() {
      _inFlightRefresh = null;
    });
    _inFlightRefresh = future;
    return future;
  }

  Future<bool> _performTokenRefresh() async {
    final refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await tokenStorage.clearTokens();
      return false;
    }

    final client = _httpClient ?? HttpClient();
    final uri = Uri.parse('$baseUrl$refreshPath');

    try {
      final request = await client.openUrl('POST', uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.write(jsonEncode({'refresh_token': refreshToken}));

      final response = await request.close();
      final raw = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        await tokenStorage.clearTokens();
        return false;
      }

      final decoded = _decodeJson(raw);
      final data = (decoded['data'] as Map<String, dynamic>?) ?? decoded;
      final newAccess = data['access_token'] as String?;
      final newRefresh = data['refresh_token'] as String?;

      if (newAccess == null ||
          newAccess.isEmpty ||
          newRefresh == null ||
          newRefresh.isEmpty) {
        await tokenStorage.clearTokens();
        return false;
      }

      await tokenStorage.saveTokens(
        accessToken: newAccess,
        refreshToken: newRefresh,
      );
      return true;
    } catch (_) {
      await tokenStorage.clearTokens();
      return false;
    } finally {
      if (_httpClient == null) {
        client.close();
      }
    }
  }

  Map<String, dynamic> _decodeJson(String raw) {
    if (raw.isEmpty) return <String, dynamic>{};
    final parsed = jsonDecode(raw);
    if (parsed is Map<String, dynamic>) return parsed;
    return <String, dynamic>{};
  }

  String _extractErrorMessage(Map<String, dynamic> decoded, int statusCode) {
    final errorField = decoded['error'];
    if (errorField is Map<String, dynamic>) {
      final nestedMessage = errorField['message'] as String?;
      if (nestedMessage != null && nestedMessage.isNotEmpty) {
        return nestedMessage;
      }
      final nestedCode = errorField['code'] as String?;
      if (nestedCode != null && nestedCode.isNotEmpty) {
        return nestedCode;
      }
    } else if (errorField is String && errorField.isNotEmpty) {
      return errorField;
    }

    final message = decoded['message'] as String?;
    if (message != null && message.isNotEmpty) {
      return message;
    }

    return 'Request failed with status $statusCode';
  }
}

import 'package:dio/dio.dart';

import 'profile_token_storage.dart';

class ProfileApiException implements Exception {
  final int? statusCode;
  final String message;

  const ProfileApiException(this.message, {this.statusCode});

  @override
  String toString() =>
      'ProfileApiException(statusCode: $statusCode, message: $message)';
}

/// REST client that works on Flutter Web and native Flutter targets.
class ProfileApiClient {
  static const String defaultBaseUrl =
      'https://transport-api-rnn3.onrender.com';
  static const String refreshPath = '/api/v1/refresh';

  final String baseUrl;
  final ProfileTokenStorage tokenStorage;
  late final Dio _dio;
  Future<bool>? _inFlightRefresh;

  ProfileApiClient({
    this.baseUrl = defaultBaseUrl,
    required this.tokenStorage,
  }) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) => _send('POST', path, body: body);

  Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? body}) =>
      _send('PUT', path, body: body);

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) => _send('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? body,
  }) => _send('DELETE', path, body: body);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool isRetry = false,
  }) async {
    try {
      final headers = <String, dynamic>{};
      if (path != refreshPath) {
        final token = await tokenStorage.getAccessToken();
        if (token != null && token.isNotEmpty) {
          headers['Authorization'] = 'Bearer $token';
        }
      }

      final response = await _dio.request<dynamic>(
        path,
        data: body,
        options: Options(method: method, headers: headers),
      );
      return _decodeData(response.data);
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final decoded = _decodeData(e.response?.data);

      if (statusCode == 401 && !isRetry && path != refreshPath) {
        final refreshed = await _refreshTokensSingleFlight();
        if (refreshed) {
          return _send(method, path, body: body, isRetry: true);
        }
      }

      final message = statusCode == null
          ? 'Network error (${e.type.name}): ${e.message ?? 'Unable to reach server'}'
          : _extractErrorMessage(decoded, statusCode);
      throw ProfileApiException(message, statusCode: statusCode);
    } catch (e) {
      throw ProfileApiException('Network error: $e');
    }
  }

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

    try {
      final response = await _dio.post<dynamic>(
        refreshPath,
        data: {'refresh_token': refreshToken},
      );
      final responseData = _decodeData(response.data);
      final nestedData = responseData['data'];
      final tokenData = nestedData is Map<String, dynamic>
          ? nestedData
          : responseData;
      final newAccess = tokenData['access_token'] as String?;
      final newRefresh = tokenData['refresh_token'] as String?;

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
    }
  }

  Map<String, dynamic> _decodeData(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }

  String _extractErrorMessage(Map<String, dynamic> decoded, int? statusCode) {
    final errorField = decoded['error'];
    if (errorField is Map<String, dynamic>) {
      final nestedMessage = errorField['message'] as String?;
      if (nestedMessage != null && nestedMessage.isNotEmpty) {
        return nestedMessage;
      }
      final nestedCode = errorField['code'] as String?;
      if (nestedCode != null && nestedCode.isNotEmpty) return nestedCode;
    } else if (errorField is String && errorField.isNotEmpty) {
      return errorField;
    }

    final message = decoded['message'] as String?;
    if (message != null && message.isNotEmpty) return message;
    if (statusCode != null) return 'Request failed with status $statusCode';
    return 'Network error. Please check your connection.';
  }
}

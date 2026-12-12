import 'package:dio/dio.dart';

import '../storage/token.dart';

class ApiClient {
  ApiClient._();

  // Create one shared Dio instance for the entire application.
  static final Dio dio = _createDio();

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://transport-api-rnn3.onrender.com/api/v1',
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenStorage.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );

    return dio;
  }

  /// Extracts a human-readable error message from Dio / backend ApiResponse.
  static String extractErrorMessage(Object error) {
    if (error is DioException) {
      final responseData = error.response?.data;
      if (responseData is Map<String, dynamic>) {
        final nestedError = responseData['error'];
        if (nestedError is Map<String, dynamic>) {
          final msg = nestedError['message'];
          if (msg is String && msg.isNotEmpty) return msg;
        }
        final message = responseData['message'];
        if (message is String && message.isNotEmpty) return message;
      }
      if (error.message != null && error.message!.isNotEmpty) {
        return error.message!;
      }
      return 'Unable to connect. Please try again.';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}

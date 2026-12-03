import 'package:dio/dio.dart';

class ApiClient {
  // Create one shared Dio instance for the entire application.
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://transport-api-rnn3.onrender.com/api/v1',

      // Maximum time to establish a connection.
      connectTimeout: const Duration(seconds: 30),
      // Maximum time to receive a response.
      receiveTimeout: const Duration(seconds: 30),

      // Default headers sent with requests.
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );
}

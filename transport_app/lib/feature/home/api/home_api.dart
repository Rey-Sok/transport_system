import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

class HomeApiException implements Exception {
  final String message;
  final int? statusCode;

  const HomeApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class HomeApi {
  final Dio _dio;

  HomeApi({Dio? dio}) : _dio = dio ?? ApiClient.dio;

  Future<List<Map<String, dynamic>>> getLocations() async {
    final payload = await _get('/locations');
    return _readDataList(payload, 'locations');
  }

  Future<List<Map<String, dynamic>>> searchTrips({
    required int originId,
    required int destinationId,
    required String date,
    int passengers = 1,
  }) async {
    final payload = await _get(
      '/trips/search',
      queryParameters: <String, dynamic>{
        'origin_id': originId,
        'destination_id': destinationId,
        'date': date,
        'passengers': passengers,
      },
    );
    return _readDataList(payload, 'trips');
  }

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return _decodePayload(response.data);
    } on DioException catch (error) {
      throw HomeApiException(
        _extractErrorMessage(error),
        statusCode: error.response?.statusCode,
      );
    } on HomeApiException {
      rethrow;
    } on FormatException catch (error) {
      throw HomeApiException(error.message);
    } catch (_) {
      throw const HomeApiException('Unable to connect. Please try again.');
    }
  }

  Map<String, dynamic> _decodePayload(Object? rawData) {
    if (rawData is Map<String, dynamic>) return rawData;
    if (rawData is Map) {
      return Map<String, dynamic>.from(rawData);
    }
    throw const HomeApiException('Invalid server response.');
  }

  List<Map<String, dynamic>> _readDataList(
    Map<String, dynamic> payload,
    String resourceName,
  ) {
    if (payload['success'] != true) {
      throw HomeApiException(_readEnvelopeError(payload));
    }

    final rawData = payload['data'];
    if (rawData is! List) {
      throw HomeApiException('Invalid $resourceName response.');
    }

    return rawData.map((item) {
      if (item is Map<String, dynamic>) return item;
      if (item is Map) return Map<String, dynamic>.from(item);
      throw HomeApiException('Invalid $resourceName item.');
    }).toList(growable: false);
  }

  String _extractErrorMessage(DioException error) {
    final responseData = error.response?.data;
    if (responseData is Map) {
      final payload = Map<String, dynamic>.from(responseData);
      final envelopeMessage = _readEnvelopeError(payload);
      if (envelopeMessage.isNotEmpty) return envelopeMessage;
    }

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return 'Unable to connect. Please check your connection.';
    }

    return 'Unable to load data. Please try again.';
  }

  String _readEnvelopeError(Map<String, dynamic> payload) {
    final error = payload['error'];
    if (error is Map) {
      final errorMap = Map<String, dynamic>.from(error);
      final message = errorMap['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
      final code = errorMap['code'];
      if (code is String && code.trim().isNotEmpty) {
        return code.trim();
      }
    }

    final message = payload['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message.trim();
    }

    final details = payload['details'];
    if (details is String && details.trim().isNotEmpty) {
      return details.trim();
    }

    return 'The server returned an error.';
  }
}

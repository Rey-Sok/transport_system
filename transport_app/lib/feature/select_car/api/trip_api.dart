import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/trip_model.dart';

class TripApi {
  final Dio _dio = ApiClient.dio;

  Future<List<LocationModel>> getLocations() async {
    final response = await _dio.get('/locations');
    final data = response.data['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => LocationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<TripSummaryModel>> searchTrips({
    int? originId,
    int? destinationId,
    String? date,
    String? vehicleClass,
  }) async {
    final queryParams = <String, dynamic>{
      if (originId != null) 'originId': originId,
      if (destinationId != null) 'destinationId': destinationId,
      if (date != null && date.isNotEmpty) 'date': date,
      if (vehicleClass != null && vehicleClass.isNotEmpty)
        'vehicleClass': vehicleClass,
    };

    final response = await _dio.get('/trips', queryParameters: queryParams);
    final data = response.data['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => TripSummaryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TripDetailModel> getTripDetail(int tripId) async {
    final response = await _dio.get('/trips/$tripId');
    final data = response.data['data'] as Map<String, dynamic>;
    return TripDetailModel.fromJson(data);
  }
}

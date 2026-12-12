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
    int passengers = 1,
  }) async {
    if (originId != null && destinationId != null && date != null && date.isNotEmpty) {
      final response = await _dio.get(
        '/trips/search',
        queryParameters: {
          'origin_id': originId,
          'destination_id': destinationId,
          'date': date,
          'passengers': passengers,
        },
      );
      final data = response.data['data'] as List<dynamic>? ?? [];
      return data
          .map((e) => TripSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final response = await _dio.get('/trips');
    final data = response.data['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => TripSummaryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TripDetailModel> getTripDetail(
    int tripId, {
    TripSummaryModel? fallbackSummary,
  }) async {
    final detailFuture = _dio.get('/trips/$tripId');
    final seatsFuture = _dio.get('/trips/$tripId/seats');

    final detailRes = await detailFuture;
    final seatsRes = await seatsFuture;

    final detailData = detailRes.data['data'] as Map<String, dynamic>;
    final tripJson = (detailData['trip'] as Map<String, dynamic>?) ?? detailData;
    final vehicleJson = detailData['vehicle'] as Map<String, dynamic>?;
    final stationsJson = detailData['stations'] as List<dynamic>? ?? [];
    final seatsJson = seatsRes.data['data'] as List<dynamic>? ?? [];

    final parsedSeats = seatsJson
        .map((e) => TripSeatModel.fromJson(e as Map<String, dynamic>))
        .toList();
    final parsedStops = stationsJson
        .map((e) => RouteStopModel.fromJson(e as Map<String, dynamic>))
        .toList();

    var summary = TripSummaryModel.fromJson(tripJson);
    if (fallbackSummary != null) {
      summary = summary.copyWith(
        originName: fallbackSummary.originName,
        originNameKm: fallbackSummary.originNameKm,
        destinationName: fallbackSummary.destinationName,
        destinationNameKm: fallbackSummary.destinationNameKm,
      );
    }
    if (vehicleJson != null) {
      summary = summary.copyWith(
        licensePlate: vehicleJson['license_plate'] as String?,
        image: vehicleJson['image'] as String?,
        facilities: (vehicleJson['facilities'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        totalSeats: (vehicleJson['seat_capacity'] as num?)?.toInt() ?? parsedSeats.length,
      );
    }

    return TripDetailModel(
      trip: summary,
      seats: parsedSeats,
      stops: parsedStops,
    );
  }
}

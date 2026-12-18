import 'package:cam_ride/feature/home/api/home_api.dart';
import 'package:cam_ride/feature/home/repositories/home_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeRepository', () {
    test('maps locations from valid response data', () async {
      final repository = HomeRepository(
        api: HomeApi(
          dio: _dioWithResponse({
            'success': true,
            'data': [
              {
                'location_id': 1,
                'name': 'Phnom Penh',
                'name_km': 'ភ្នំពេញ',
              },
            ],
          }),
        ),
      );

      final locations = await repository.fetchLocations();

      expect(locations, hasLength(1));
      expect(locations.single.locationId, 1);
      expect(locations.single.displayName, 'ភ្នំពេញ');
    });

    test('maps trip fields from valid response data', () async {
      final repository = HomeRepository(
        api: HomeApi(
          dio: _dioWithResponse({
            'success': true,
            'data': [_tripJson()],
          }),
        ),
      );

      final trips = await repository.searchTrips(
        originId: 1,
        destinationId: 2,
        date: '2026-12-16',
      );

      expect(trips, hasLength(1));
      expect(trips.single.tripId, 10);
      expect(trips.single.finalPrice, 15.5);
      expect(trips.single.vehicleClass, 'vip');
    });

    test('wraps malformed location data in a repository error', () async {
      final repository = HomeRepository(
        api: HomeApi(
          dio: _dioWithResponse({
            'success': true,
            'data': [
              {'name': 'Missing id'},
            ],
          }),
        ),
      );

      expect(
        repository.fetchLocations,
        throwsA(isA<HomeRepositoryException>()),
      );
    });
  });
}

Dio _dioWithResponse(Map<String, dynamic> data) {
  final dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) => handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          data: data,
          statusCode: 200,
        ),
      ),
    ),
  );
  return dio;
}

Map<String, dynamic> _tripJson() {
  return {
    'trip_id': 10,
    'route_id': 3,
    'origin_id': 1,
    'destination_id': 2,
    'departure_datetime': '2026-12-16T08:00:00Z',
    'arrival_datetime': '2026-12-16T12:00:00Z',
    'available_seats': 12,
    'vehicle_class': 'vip',
    'final_price': 15.5,
  };
}

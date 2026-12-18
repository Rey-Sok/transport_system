import 'package:cam_ride/feature/home/api/home_api.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeApi', () {
    test('requests locations from the public endpoint', () async {
      final dio = _createDio((options) {
        expect(options.path, '/locations');
        return _response(options, {
          'success': true,
          'data': [
            {
              'location_id': 1,
              'name': 'Phnom Penh',
              'name_km': 'ភ្នំពេញ',
              'address': 'Phnom Penh',
              'latitude': 11.55,
              'longitude': 104.92,
            },
          ],
        });
      });

      final locations = await HomeApi(dio: dio).getLocations();

      expect(locations, hasLength(1));
      expect(locations.single['location_id'], 1);
    });

    test('sends required trip search parameters only', () async {
      late RequestOptions capturedOptions;
      final dio = _createDio((options) {
        capturedOptions = options;
        return _response(options, {
          'success': true,
          'data': [_tripJson()],
        });
      });

      final trips = await HomeApi(dio: dio).searchTrips(
        originId: 1,
        destinationId: 2,
        date: '2026-12-16',
      );

      expect(capturedOptions.path, '/trips/search');
      expect(capturedOptions.queryParameters, {
        'origin_id': 1,
        'destination_id': 2,
        'date': '2026-12-16',
        'passengers': 1,
      });
      expect(
        capturedOptions.queryParameters.containsKey('return_date'),
        isFalse,
      );
      expect(trips, hasLength(1));
      expect(trips.single['trip_id'], 10);
    });

    test('throws when success is false', () async {
      final dio = _createDio((options) {
        return _response(options, {
          'success': false,
          'message': 'Search unavailable',
          'data': [],
        });
      });

      expect(
        () => HomeApi(dio: dio).getLocations(),
        throwsA(
          isA<HomeApiException>().having(
            (error) => error.message,
            'message',
            'Search unavailable',
          ),
        ),
      );
    });

    test('throws when success data is not a list', () async {
      final dio = _createDio((options) {
        return _response(options, {
          'success': true,
          'data': <String, dynamic>{'items': []},
        });
      });

      expect(
        () => HomeApi(dio: dio).getLocations(),
        throwsA(isA<HomeApiException>()),
      );
    });
  });
}

Dio _createDio(Response<dynamic> Function(RequestOptions options) onRequest) {
  final dio = Dio();
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) => handler.resolve(onRequest(options)),
    ),
  );
  return dio;
}

Response<dynamic> _response(
  RequestOptions options,
  Map<String, dynamic> data,
) {
  return Response<dynamic>(
    requestOptions: options,
    data: data,
    statusCode: 200,
  );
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

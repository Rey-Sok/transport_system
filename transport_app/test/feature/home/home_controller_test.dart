import 'dart:async';

import 'package:cam_ride/feature/home/controllers/home_controller.dart';
import 'package:cam_ride/feature/home/controllers/home_search_validator.dart';
import 'package:cam_ride/feature/home/models/home_location.dart';
import 'package:cam_ride/feature/home/models/home_trip.dart';
import 'package:cam_ride/feature/home/repositories/home_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeController', () {
    test('loads locations into success state', () async {
      final repository = _FakeHomeRepository(
        locations: [_location(id: 1, name: 'Phnom Penh')],
      );
      final controller = HomeController(repository: repository);

      await controller.loadLocations();

      expect(controller.state.locationsStatus, HomeLoadStatus.success);
      expect(controller.state.locations.single.name, 'Phnom Penh');
      controller.dispose();
    });

    test('shows empty state when locations are empty', () async {
      final controller = HomeController(
        repository: _FakeHomeRepository(locations: const []),
      );

      await controller.loadLocations();

      expect(controller.state.locationsStatus, HomeLoadStatus.empty);
      controller.dispose();
    });

    test('shows error state when location loading fails', () async {
      final controller = HomeController(
        repository: _FakeHomeRepository(
          locationsError: const HomeRepositoryException('Network unavailable'),
        ),
      );

      await controller.loadLocations();

      expect(controller.state.locationsStatus, HomeLoadStatus.error);
      expect(controller.state.locationsError, 'Network unavailable');
      controller.dispose();
    });

    test('deduplicates location requests', () async {
      final completer = Completer<List<HomeLocation>>();
      final repository = _FakeHomeRepository(
        locationsFuture: completer.future,
      );
      final controller = HomeController(repository: repository);

      final first = controller.loadLocations();
      final second = controller.loadLocations();
      completer.complete([_location(id: 1, name: 'Phnom Penh')]);
      await Future.wait([first, second]);

      expect(repository.locationCalls, 1);
      controller.dispose();
    });

    test('blocks invalid search without calling repository', () async {
      final repository = _FakeHomeRepository();
      final controller = HomeController(repository: repository);

      final success = await controller.searchTrips(
        originId: 1,
        destinationId: 1,
        departureDate: DateTime(2026, 12, 16),
      );

      expect(success, isFalse);
      expect(repository.searchCalls, 0);
      expect(
        controller.state.searchValidationError,
        HomeSearchValidationError.sameLocation,
      );
      controller.dispose();
    });

    test('returns search success with formatted date and passenger count',
        () async {
      final repository = _FakeHomeRepository(trips: [_trip()]);
      final controller = HomeController(repository: repository);

      final success = await controller.searchTrips(
        originId: 1,
        destinationId: 2,
        departureDate: DateTime(2026, 12, 16),
      );

      expect(success, isTrue);
      expect(controller.state.searchStatus, HomeLoadStatus.success);
      expect(repository.lastDate, '2026-12-16');
      expect(repository.lastPassengers, 1);
      expect(controller.state.trips, hasLength(1));
      controller.dispose();
    });

    test('returns empty search state', () async {
      final controller = HomeController(
        repository: _FakeHomeRepository(trips: const []),
      );

      final success = await controller.searchTrips(
        originId: 1,
        destinationId: 2,
        departureDate: DateTime(2026, 12, 16),
      );

      expect(success, isTrue);
      expect(controller.state.searchStatus, HomeLoadStatus.empty);
      controller.dispose();
    });

    test('returns error state for search failure', () async {
      final controller = HomeController(
        repository: _FakeHomeRepository(
          searchError: const HomeRepositoryException('Search failed'),
        ),
      );

      final success = await controller.searchTrips(
        originId: 1,
        destinationId: 2,
        departureDate: DateTime(2026, 12, 16),
      );

      expect(success, isFalse);
      expect(controller.state.searchStatus, HomeLoadStatus.error);
      expect(controller.state.searchError, 'Search failed');
      controller.dispose();
    });

    test('ignores stale search responses', () async {
      final firstSearch = Completer<List<HomeTrip>>();
      final secondSearch = Completer<List<HomeTrip>>();
      final repository = _FakeHomeRepository(
        searchFutures: [firstSearch.future, secondSearch.future],
      );
      final controller = HomeController(repository: repository);

      final first = controller.searchTrips(
        originId: 1,
        destinationId: 2,
        departureDate: DateTime(2026, 12, 16),
      );
      final second = controller.searchTrips(
        originId: 3,
        destinationId: 4,
        departureDate: DateTime(2026, 12, 17),
      );

      secondSearch.complete([_trip(id: 2, originId: 3, destinationId: 4)]);
      firstSearch.complete([_trip(id: 1)]);

      expect(await second, isTrue);
      expect(await first, isFalse);
      expect(controller.state.trips.single.tripId, 2);
      controller.dispose();
    });
  });
}

class _FakeHomeRepository extends HomeRepository {
  final List<HomeLocation> locations;
  final List<HomeTrip> trips;
  final HomeRepositoryException? locationsError;
  final HomeRepositoryException? searchError;
  final Future<List<HomeLocation>>? locationsFuture;
  final List<Future<List<HomeTrip>>>? searchFutures;

  int locationCalls = 0;
  int searchCalls = 0;
  String? lastDate;
  int? lastPassengers;

  _FakeHomeRepository({
    this.locations = const <HomeLocation>[],
    this.trips = const <HomeTrip>[],
    this.locationsError,
    this.searchError,
    this.locationsFuture,
    this.searchFutures,
  });

  @override
  Future<List<HomeLocation>> fetchLocations() {
    locationCalls++;
    if (locationsFuture != null) return locationsFuture!;
    if (locationsError != null) {
      return Future<List<HomeLocation>>.error(locationsError!);
    }
    return Future<List<HomeLocation>>.value(locations);
  }

  @override
  Future<List<HomeTrip>> searchTrips({
    required int originId,
    required int destinationId,
    required String date,
    int passengers = 1,
  }) {
    lastDate = date;
    lastPassengers = passengers;
    final searchIndex = searchCalls;
    searchCalls++;
    if (searchFutures != null) return searchFutures![searchIndex];
    if (searchError != null) {
      return Future<List<HomeTrip>>.error(searchError!);
    }
    return Future<List<HomeTrip>>.value(trips);
  }
}

HomeLocation _location({required int id, required String name}) {
  return HomeLocation(locationId: id, name: name);
}

HomeTrip _trip({int id = 1, int originId = 1, int destinationId = 2}) {
  return HomeTrip(
    tripId: id,
    routeId: 3,
    originId: originId,
    destinationId: destinationId,
    departureDateTime: DateTime.parse('2026-12-16T08:00:00Z'),
    arrivalDateTime: DateTime.parse('2026-12-16T12:00:00Z'),
    availableSeats: 12,
    vehicleClass: 'vip',
    finalPrice: 15.5,
  );
}

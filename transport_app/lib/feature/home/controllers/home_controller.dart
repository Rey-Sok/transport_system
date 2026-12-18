import 'package:flutter/foundation.dart';

import '../models/home_location.dart';
import '../models/home_search_criteria.dart';
import '../models/home_trip.dart';
import '../repositories/home_repository.dart';
import 'home_search_validator.dart';

enum HomeLoadStatus { initial, loading, success, empty, error }

@immutable
class HomeState {
  final HomeLoadStatus locationsStatus;
  final List<HomeLocation> locations;
  final String? locationsError;
  final HomeLoadStatus searchStatus;
  final List<HomeTrip> trips;
  final String? searchError;
  final HomeSearchValidationError? searchValidationError;

  const HomeState({
    this.locationsStatus = HomeLoadStatus.initial,
    this.locations = const <HomeLocation>[],
    this.locationsError,
    this.searchStatus = HomeLoadStatus.initial,
    this.trips = const <HomeTrip>[],
    this.searchError,
    this.searchValidationError,
  });

  HomeState copyWith({
    HomeLoadStatus? locationsStatus,
    List<HomeLocation>? locations,
    String? locationsError,
    bool clearLocationsError = false,
    HomeLoadStatus? searchStatus,
    List<HomeTrip>? trips,
    String? searchError,
    bool clearSearchError = false,
    HomeSearchValidationError? searchValidationError,
    bool clearSearchValidationError = false,
  }) {
    return HomeState(
      locationsStatus: locationsStatus ?? this.locationsStatus,
      locations: locations ?? this.locations,
      locationsError: clearLocationsError
          ? null
          : (locationsError ?? this.locationsError),
      searchStatus: searchStatus ?? this.searchStatus,
      trips: trips ?? this.trips,
      searchError: clearSearchError ? null : (searchError ?? this.searchError),
      searchValidationError: clearSearchValidationError
          ? null
          : (searchValidationError ?? this.searchValidationError),
    );
  }
}

class HomeController extends ChangeNotifier {
  final HomeRepository _repository;

  HomeState _state = const HomeState();
  Future<void>? _locationsRequest;
  int _latestLocationsRequestId = 0;
  int _latestSearchId = 0;
  bool _disposed = false;

  HomeController({HomeRepository? repository})
      : _repository = repository ?? HomeRepository();

  HomeState get state => _state;

  Future<void> loadLocations({bool force = false}) {
    final existingRequest = _locationsRequest;
    if (!force && existingRequest != null) return existingRequest;
    if (!force &&
        _state.locationsStatus == HomeLoadStatus.success &&
        _state.locations.isNotEmpty) {
      return Future<void>.value();
    }

    final requestId = ++_latestLocationsRequestId;
    late final Future<void> request;
    request = _performLoadLocations(requestId).whenComplete(() {
      if (identical(_locationsRequest, request)) {
        _locationsRequest = null;
      }
    });
    _locationsRequest = request;
    return request;
  }

  Future<void> retryLocations() => loadLocations(force: true);

  Future<void> _performLoadLocations(int requestId) async {
    _updateState(
      _state.copyWith(
        locationsStatus: HomeLoadStatus.loading,
        clearLocationsError: true,
      ),
    );

    try {
      final locations = await _repository.fetchLocations();
      if (_disposed || requestId != _latestLocationsRequestId) return;
      _updateState(
        _state.copyWith(
          locationsStatus: locations.isEmpty
              ? HomeLoadStatus.empty
              : HomeLoadStatus.success,
          locations: locations,
          clearLocationsError: true,
        ),
      );
    } on HomeRepositoryException catch (error) {
      if (_disposed || requestId != _latestLocationsRequestId) return;
      _updateState(
        _state.copyWith(
          locationsStatus: HomeLoadStatus.error,
          locationsError: error.message,
        ),
      );
    } catch (_) {
      if (_disposed || requestId != _latestLocationsRequestId) return;
      _updateState(
        _state.copyWith(
          locationsStatus: HomeLoadStatus.error,
          locationsError: 'Unable to load locations. Please try again.',
        ),
      );
    }
  }

  Future<bool> searchTrips({
    required int? originId,
    required int? destinationId,
    required DateTime? departureDate,
    int passengers = 1,
  }) async {
    final validationError = HomeSearchValidator.validate(
      originId: originId,
      destinationId: destinationId,
      departureDate: departureDate,
    );
    if (validationError != null) {
      _updateState(
        _state.copyWith(
          searchStatus: HomeLoadStatus.error,
          searchValidationError: validationError,
          trips: const <HomeTrip>[],
          clearSearchError: true,
        ),
      );
      return false;
    }

    final requestId = ++_latestSearchId;
    final criteria = HomeSearchCriteria(
      originId: originId!,
      destinationId: destinationId!,
      departureDate: departureDate!,
      passengers: passengers,
    );

    _updateState(
      _state.copyWith(
        searchStatus: HomeLoadStatus.loading,
        trips: const <HomeTrip>[],
        clearSearchError: true,
        clearSearchValidationError: true,
      ),
    );

    try {
      final trips = await _repository.searchTrips(
        originId: criteria.originId,
        destinationId: criteria.destinationId,
        date: criteria.formattedDate,
        passengers: criteria.passengers,
      );
      if (_disposed || requestId != _latestSearchId) return false;

      _updateState(
        _state.copyWith(
          searchStatus: trips.isEmpty
              ? HomeLoadStatus.empty
              : HomeLoadStatus.success,
          trips: trips,
          clearSearchError: true,
        ),
      );
      return true;
    } on HomeRepositoryException catch (error) {
      if (_disposed || requestId != _latestSearchId) return false;
      _updateState(
        _state.copyWith(
          searchStatus: HomeLoadStatus.error,
          searchError: error.message,
        ),
      );
      return false;
    } catch (_) {
      if (_disposed || requestId != _latestSearchId) return false;
      _updateState(
        _state.copyWith(
          searchStatus: HomeLoadStatus.error,
          searchError: 'Unable to search trips. Please try again.',
        ),
      );
      return false;
    }
  }

  void clearSearch() {
    _latestSearchId++;
    _updateState(
      _state.copyWith(
        searchStatus: HomeLoadStatus.initial,
        trips: const <HomeTrip>[],
        clearSearchError: true,
        clearSearchValidationError: true,
      ),
    );
  }

  void _updateState(HomeState nextState) {
    if (_disposed) return;
    _state = nextState;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

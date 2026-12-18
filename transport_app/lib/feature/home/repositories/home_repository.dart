import '../api/home_api.dart';
import '../models/home_location.dart';
import '../models/home_trip.dart';

class HomeRepositoryException implements Exception {
  final String message;

  const HomeRepositoryException(this.message);

  @override
  String toString() => message;
}

class HomeRepository {
  final HomeApi _api;

  HomeRepository({HomeApi? api}) : _api = api ?? HomeApi();

  Future<List<HomeLocation>> fetchLocations() async {
    try {
      final rows = await _api.getLocations();
      return List<HomeLocation>.unmodifiable(
        rows.map(HomeLocation.fromJson),
      );
    } on HomeApiException catch (error) {
      throw HomeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw HomeRepositoryException(
        'Unable to read locations: ${error.message}',
      );
    } catch (_) {
      throw const HomeRepositoryException(
        'Unable to load locations. Please try again.',
      );
    }
  }

  Future<List<HomeTrip>> searchTrips({
    required int originId,
    required int destinationId,
    required String date,
    int passengers = 1,
  }) async {
    try {
      final rows = await _api.searchTrips(
        originId: originId,
        destinationId: destinationId,
        date: date,
        passengers: passengers,
      );
      return List<HomeTrip>.unmodifiable(rows.map(HomeTrip.fromJson));
    } on HomeApiException catch (error) {
      throw HomeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw HomeRepositoryException(
        'Unable to read trips: ${error.message}',
      );
    } catch (_) {
      throw const HomeRepositoryException(
        'Unable to search trips. Please try again.',
      );
    }
  }
}

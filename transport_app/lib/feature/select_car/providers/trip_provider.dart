import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_alert.dart';
import '../api/trip_api.dart';
import '../models/trip_model.dart';

class TripProvider extends ChangeNotifier {
  final TripApi _tripApi = TripApi();

  List<LocationModel> locations = [];
  List<TripSummaryModel> trips = [];
  TripDetailModel? selectedTripDetail;
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadLocations() async {
    try {
      errorMessage = null;
      locations = await _tripApi.getLocations();
      notifyListeners();
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
      notifyListeners();
    }
  }

  Future<void> searchTrips({
    int? originId,
    int? destinationId,
    String? date,
    String? vehicleClass,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      trips = await _tripApi.searchTrips(
        originId: originId,
        destinationId: destinationId,
        date: date,
        vehicleClass: vehicleClass,
      );
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
      AppAlert.error(errorMessage ?? 'Unable to load trips.');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<TripDetailModel?> loadTripDetail(int tripId) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      selectedTripDetail = await _tripApi.getTripDetail(tripId);
      return selectedTripDetail;
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
      AppAlert.error(errorMessage ?? 'Unable to load trip seats.');
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}

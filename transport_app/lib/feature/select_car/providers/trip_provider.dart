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
    int passengers = 1,
    String? originLabel,
    String? destinationLabel,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      if (locations.isEmpty) {
        try {
          locations = await _tripApi.getLocations();
        } catch (_) {}
      }

      final rawTrips = await _tripApi.searchTrips(
        originId: originId,
        destinationId: destinationId,
        date: date,
        passengers: passengers,
      );

      final locMap = {for (final l in locations) l.locationId: l};
      trips = rawTrips.map((t) {
        final orig = t.originId != null ? locMap[t.originId] : null;
        final dest = t.destinationId != null ? locMap[t.destinationId] : null;
        return t.copyWith(
          originName: t.originName.isNotEmpty
              ? t.originName
              : (orig?.name ?? originLabel ?? ''),
          originNameKm: t.originNameKm ?? orig?.nameKm,
          destinationName: t.destinationName.isNotEmpty
              ? t.destinationName
              : (dest?.name ?? destinationLabel ?? ''),
          destinationNameKm: t.destinationNameKm ?? dest?.nameKm,
        );
      }).toList();
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
      AppAlert.error(errorMessage ?? 'Unable to load trips.');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<TripDetailModel?> loadTripDetail(
    int tripId, {
    TripSummaryModel? fallbackSummary,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      selectedTripDetail = await _tripApi.getTripDetail(
        tripId,
        fallbackSummary: fallbackSummary,
      );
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

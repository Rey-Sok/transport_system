import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_alert.dart';
import '../../../core/widgets/app_loading.dart';
import '../api/booking_api.dart';
import '../models/booking_model.dart';

class BookingProvider extends ChangeNotifier {
  final BookingApi _bookingApi = BookingApi();

  BookingModel? currentBooking;
  List<BookingModel> bookings = [];
  String? errorMessage;

  Future<BookingModel?> createBooking(CreateBookingRequest request) async {
    try {
      errorMessage = null;
      AppLoading.show();
      currentBooking = await _bookingApi.createBooking(request);
      notifyListeners();
      return currentBooking;
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
      AppAlert.error(errorMessage ?? 'Unable to create booking.');
      notifyListeners();
      return null;
    } finally {
      AppLoading.hide();
    }
  }

  Future<void> loadMyBookings() async {
    try {
      errorMessage = null;
      AppLoading.show();
      bookings = await _bookingApi.getMyBookings();
      notifyListeners();
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
      AppAlert.error(errorMessage ?? 'Unable to load bookings.');
      notifyListeners();
    } finally {
      AppLoading.hide();
    }
  }

  Future<bool> cancelBooking(int bookingId, {String? reason}) async {
    try {
      errorMessage = null;
      AppLoading.show();
      currentBooking = await _bookingApi.cancelBooking(bookingId, reason: reason);
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
      AppAlert.error(errorMessage ?? 'Unable to cancel booking.');
      notifyListeners();
      return false;
    } finally {
      AppLoading.hide();
    }
  }
}

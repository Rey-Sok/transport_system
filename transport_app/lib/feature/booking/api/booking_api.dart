import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/booking_model.dart';

class BookingApi {
  final Dio _dio = ApiClient.dio;

  Future<void> holdSeats(int tripId, List<int> seatIds) async {
    await _dio.post(
      '/trips/$tripId/seats/hold',
      data: {'seat_ids': seatIds},
    );
  }

  Future<BookingModel> createBooking(CreateBookingRequest request) async {
    final response = await _dio.post('/bookings', data: request.toJson());
    final data = response.data['data'] as Map<String, dynamic>;
    return BookingModel.fromJson(data);
  }

  Future<List<BookingModel>> getMyBookings() async {
    final response = await _dio.get('/bookings/my');
    final data = response.data['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<BookingModel> getBookingDetail(int bookingId) async {
    final response = await _dio.get('/bookings/$bookingId');
    final data = response.data['data'] as Map<String, dynamic>;
    return BookingModel.fromJson(data);
  }

  Future<BookingModel> cancelBooking(int bookingId, {String? reason}) async {
    final response = await _dio.post(
      '/bookings/$bookingId/cancel',
      data: {if (reason != null && reason.isNotEmpty) 'reason': reason},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    return BookingModel.fromJson(data);
  }
}

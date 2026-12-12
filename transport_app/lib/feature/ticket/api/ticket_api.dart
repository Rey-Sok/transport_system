import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/ticket_model.dart';

class TicketApi {
  final Dio _dio = ApiClient.dio;

  Future<List<TicketModel>> getMyTickets() async {
    final response = await _dio.get('/bookings/my');
    final data = response.data['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => TicketModel.fromJson(e as Map<String, dynamic>))
        .where((t) => t.status != 'cancelled')
        .toList();
  }

  Future<TicketModel> getTicketDetail(int bookingId) async {
    final response = await _dio.get('/bookings/$bookingId');
    final data = response.data['data'] as Map<String, dynamic>;
    return TicketModel.fromJson(data);
  }
}

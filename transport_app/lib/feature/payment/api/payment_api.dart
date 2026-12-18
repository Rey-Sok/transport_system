import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/payment_model.dart';

class PaymentApi {
  final Dio _dio = ApiClient.dio;

  Future<List<PaymentMethodModel>> getPaymentMethods() async {
    final response = await _dio.get('/payment-methods');
    final data = response.data['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => PaymentMethodModel.fromJson(e as Map<String, dynamic>))
        .where((m) => m.isActive)
        .toList();
  }


  Future<PaymentQrModel> generateQr(int bookingId) async {
    final response = await _dio.post(
      '/payments/gen_qr',
      data: {'booking_id': bookingId},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    return PaymentQrModel.fromJson(data);
  }

  Future<PaymentResultModel> verifyPayment(String transactionRef) async {
    final response = await _dio.post('/payments/$transactionRef/verify');
    final data = response.data['data'] as Map<String, dynamic>;
    return PaymentResultModel.fromJson(data);
  }

  Future<PaymentResultModel> getPaymentStatus(String transactionRef) async {
    final response = await _dio.get('/payments/$transactionRef');
    final data = response.data['data'] as Map<String, dynamic>;
    return PaymentResultModel.fromJson(data);
  }
}

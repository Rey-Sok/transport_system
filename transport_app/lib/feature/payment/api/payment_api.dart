import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../models/payment_model.dart';

class PaymentApi {
  final Dio _dio = ApiClient.dio;

  Future<List<PaymentMethodModel>> getPaymentMethods() async {
    final response = await _dio.get('/payments/methods');
    final data = response.data['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => PaymentMethodModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<PaymentModel> processPayment(CreatePaymentRequest request) async {
    final response = await _dio.post('/payments', data: request.toJson());
    final data = response.data['data'] as Map<String, dynamic>;
    return PaymentModel.fromJson(data);
  }
}

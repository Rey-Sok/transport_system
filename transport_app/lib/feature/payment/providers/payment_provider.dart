import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_alert.dart';
import '../../../core/widgets/app_loading.dart';
import '../api/payment_api.dart';
import '../models/payment_model.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentApi _paymentApi = PaymentApi();

  List<PaymentMethodModel> methods = [];
  PaymentModel? lastPayment;
  bool isLoadingMethods = false;
  String? errorMessage;

  Future<void> loadPaymentMethods() async {
    try {
      isLoadingMethods = true;
      errorMessage = null;
      notifyListeners();

      methods = await _paymentApi.getPaymentMethods();
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
    } finally {
      isLoadingMethods = false;
      notifyListeners();
    }
  }

  Future<PaymentModel?> processPayment({
    required int bookingId,
    required String paymentMethodCode,
  }) async {
    try {
      errorMessage = null;
      AppLoading.show();
      lastPayment = await _paymentApi.processPayment(
        CreatePaymentRequest(
          bookingId: bookingId,
          paymentMethodCode: paymentMethodCode,
        ),
      );
      AppAlert.success('Payment completed!');
      notifyListeners();
      return lastPayment;
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
      AppAlert.error(errorMessage ?? 'Payment failed. Please try again.');
      notifyListeners();
      return null;
    } finally {
      AppLoading.hide();
    }
  }
}

import 'package:flutter/material.dart';

import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_alert.dart';
import '../../../core/widgets/app_loading.dart';
import '../api/payment_api.dart';
import '../models/payment_model.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentApi _paymentApi = PaymentApi();

  List<PaymentMethodModel> methods = [];
  PaymentQrModel? currentQr;
  PaymentResultModel? lastPayment;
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

  Future<PaymentQrModel?> generateQr(int bookingId) async {
    try {
      errorMessage = null;
      AppLoading.show();
      currentQr = await _paymentApi.generateQr(bookingId);
      notifyListeners();
      return currentQr;
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
      AppAlert.error(errorMessage ?? 'Unable to generate KHQR.');
      notifyListeners();
      return null;
    } finally {
      AppLoading.hide();
    }
  }

  Future<PaymentResultModel?> verifyPayment(String transactionRef) async {
    try {
      errorMessage = null;
      AppLoading.show();
      lastPayment = await _paymentApi.verifyPayment(transactionRef);
      if (lastPayment!.paymentStatus.toLowerCase() == 'completed' ||
          lastPayment!.paymentStatus.toLowerCase() == 'paid') {
        AppAlert.success('Payment verified!');
      } else {
        AppAlert.warning('Payment status: ${lastPayment!.paymentStatus}');
      }
      notifyListeners();
      return lastPayment;
    } catch (e) {
      errorMessage = ApiClient.extractErrorMessage(e);
      AppAlert.error(errorMessage ?? 'Payment verification failed.');
      notifyListeners();
      return null;
    } finally {
      AppLoading.hide();
    }
  }
}

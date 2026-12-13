class PaymentMethodModel {
  final int paymentMethodId;
  final String code;
  final String name;
  final bool isActive;

  PaymentMethodModel({
    required this.paymentMethodId,
    required this.code,
    required this.name,
    this.isActive = true,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      paymentMethodId: ((json['payment_method_id'] ?? json['paymentMethodId']) as num).toInt(),
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      isActive: (json['is_active'] ?? json['isActive']) as bool? ?? true,
    );
  }
}

class PaymentResultModel {
  final String amount;
  final String currency;
  final DateTime? paidAt;
  final String paymentStatus;
  final String transactionRef;

  PaymentResultModel({
    required this.amount,
    required this.currency,
    this.paidAt,
    required this.paymentStatus,
    required this.transactionRef,
  });

  factory PaymentResultModel.fromJson(Map<String, dynamic> json) {
    final paidAtStr = (json['paid_at'] ?? json['paidAt']) as String?;
    return PaymentResultModel(
      amount: json['amount']?.toString() ?? '0',
      currency: json['currency'] as String? ?? 'USD',
      paidAt: paidAtStr != null && paidAtStr.isNotEmpty
          ? DateTime.tryParse(paidAtStr)
          : null,
      paymentStatus: (json['payment_status'] ?? json['paymentStatus']) as String? ?? '',
      transactionRef: (json['transaction_ref'] ?? json['transactionRef']) as String? ?? '',
    );
  }
}

class PaymentQrModel {
  final String? qrImage;
  final String? qrString;
  final String? abapayDeeplink;
  final PaymentResultModel payment;

  PaymentQrModel({
    this.qrImage,
    this.qrString,
    this.abapayDeeplink,
    required this.payment,
  });

  factory PaymentQrModel.fromJson(Map<String, dynamic> json) {
    return PaymentQrModel(
      qrImage: json['qr_image'] as String?,
      qrString: json['qr_string'] as String?,
      abapayDeeplink: json['abapay_deeplink'] as String?,
      payment: PaymentResultModel.fromJson(
        (json['payment'] as Map<String, dynamic>?) ?? json,
      ),
    );
  }
}

class PaymentMethodModel {
  final int paymentMethodId;
  final String code;
  final String name;

  PaymentMethodModel({
    required this.paymentMethodId,
    required this.code,
    required this.name,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      paymentMethodId: (json['paymentMethodId'] as num).toInt(),
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }
}

class CreatePaymentRequest {
  final int bookingId;
  final String paymentMethodCode;

  CreatePaymentRequest({
    required this.bookingId,
    required this.paymentMethodCode,
  });

  Map<String, dynamic> toJson() => {
        'bookingId': bookingId,
        'paymentMethodCode': paymentMethodCode,
      };
}

class PaymentModel {
  final int paymentId;
  final int bookingId;
  final String bookingCode;
  final String paymentMethodCode;
  final String paymentMethodName;
  final double amount;
  final String currency;
  final String paymentStatus;
  final String? transactionRef;
  final DateTime? paidAt;

  PaymentModel({
    required this.paymentId,
    required this.bookingId,
    required this.bookingCode,
    required this.paymentMethodCode,
    required this.paymentMethodName,
    required this.amount,
    required this.currency,
    required this.paymentStatus,
    this.transactionRef,
    this.paidAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      paymentId: (json['paymentId'] as num).toInt(),
      bookingId: (json['bookingId'] as num).toInt(),
      bookingCode: json['bookingCode'] as String? ?? '',
      paymentMethodCode: json['paymentMethodCode'] as String? ?? '',
      paymentMethodName: json['paymentMethodName'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'USD',
      paymentStatus: json['paymentStatus'] as String? ?? '',
      transactionRef: json['transactionRef'] as String?,
      paidAt: json['paidAt'] != null
          ? DateTime.parse(json['paidAt'] as String)
          : null,
    );
  }
}

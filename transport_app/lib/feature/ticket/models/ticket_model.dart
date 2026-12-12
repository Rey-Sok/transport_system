class TicketModel {
  final int bookingId;
  final String bookingCode;
  final String? qrCode;
  final String status;
  final String originName;
  final String? originNameKm;
  final String destinationName;
  final String? destinationNameKm;
  final String vehicleType;
  final String vehicleClass;
  final DateTime departureDatetime;
  final DateTime arrivalDatetime;
  final int durationMinutes;
  final List<String> seatNumbers;
  final double totalAmount;
  final String? passengerName;
  final String? passengerPhone;
  final String? departureAddress;
  final String? arrivalAddress;
  final DateTime bookingDate;

  TicketModel({
    required this.bookingId,
    required this.bookingCode,
    this.qrCode,
    required this.status,
    required this.originName,
    this.originNameKm,
    required this.destinationName,
    this.destinationNameKm,
    required this.vehicleType,
    required this.vehicleClass,
    required this.departureDatetime,
    required this.arrivalDatetime,
    required this.durationMinutes,
    required this.seatNumbers,
    required this.totalAmount,
    this.passengerName,
    this.passengerPhone,
    this.departureAddress,
    this.arrivalAddress,
    required this.bookingDate,
  });

  String get originDisplay =>
      (originNameKm != null && originNameKm!.isNotEmpty) ? originNameKm! : originName;

  String get destinationDisplay =>
      (destinationNameKm != null && destinationNameKm!.isNotEmpty)
          ? destinationNameKm!
          : destinationName;

  String get routeDisplay => '$originDisplay ➔ $destinationDisplay';

  String get durationFormatted {
    final h = durationMinutes ~/ 60;
    final m = durationMinutes % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  bool get isPaid => status == 'confirmed' || status == 'paid';

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      bookingId: (json['bookingId'] as num).toInt(),
      bookingCode: json['bookingCode'] as String? ?? '',
      qrCode: json['qrCode'] as String?,
      status: json['status'] as String? ?? 'pending',
      originName: json['originName'] as String? ?? '',
      originNameKm: json['originNameKm'] as String?,
      destinationName: json['destinationName'] as String? ?? '',
      destinationNameKm: json['destinationNameKm'] as String?,
      vehicleType: json['vehicleType'] as String? ?? '',
      vehicleClass: json['vehicleClass'] as String? ?? '',
      departureDatetime: DateTime.parse(json['departureDatetime'] as String),
      arrivalDatetime: DateTime.parse(json['arrivalDatetime'] as String),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      seatNumbers: (json['seatNumbers'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      passengerName: json['passengerName'] as String?,
      passengerPhone: json['passengerPhone'] as String?,
      departureAddress: json['departureAddress'] as String?,
      arrivalAddress: json['arrivalAddress'] as String?,
      bookingDate: DateTime.parse(json['bookingDate'] as String),
    );
  }

  /// Compatibility map for TicketDetailPage.
  Map<String, String> toDetailMap() {
    final d = departureDatetime.toLocal();
    final a = arrivalDatetime.toLocal();
    String fmtTime(DateTime dt) {
      final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      return '${hour12.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $ampm';
    }

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final dateStr = '${months[d.month - 1]} ${d.day}, ${d.year}';

    return {
      'route': routeDisplay,
      'bus': vehicleType,
      'date': dateStr,
      'time': fmtTime(d),
      'departure_time': fmtTime(d),
      'arrival_time': fmtTime(a),
      'duration': durationFormatted,
      'seats': seatNumbers.join(', '),
      'price': '\$${totalAmount.toStringAsFixed(2)}',
      'total': '\$${totalAmount.toStringAsFixed(2)}',
      'ticket_number': bookingCode,
      'qr_code': qrCode ?? 'TICKET:$bookingCode',
      'phone': passengerPhone ?? '',
      'status': isPaid ? 'paid' : 'pending',
      'departure_station': originDisplay,
      'departure_address': departureAddress ?? originDisplay,
      'arrival_station': destinationDisplay,
      'arrival_address': arrivalAddress ?? destinationDisplay,
    };
  }
}

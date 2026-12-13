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
  final DateTime? departureDatetime;
  final DateTime? arrivalDatetime;
  final int durationMinutes;
  final List<String> seatNumbers;
  final double totalAmount;
  final String? passengerName;
  final String? passengerPhone;
  final String? departureAddress;
  final String? arrivalAddress;
  final DateTime? bookingDate;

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
    this.departureDatetime,
    this.arrivalDatetime,
    required this.durationMinutes,
    required this.seatNumbers,
    required this.totalAmount,
    this.passengerName,
    this.passengerPhone,
    this.departureAddress,
    this.arrivalAddress,
    this.bookingDate,
  });

  String get originDisplay =>
      (originNameKm != null && originNameKm!.isNotEmpty) ? originNameKm! : originName;

  String get destinationDisplay =>
      (destinationNameKm != null && destinationNameKm!.isNotEmpty)
          ? destinationNameKm!
          : destinationName;

  String get routeDisplay =>
      (originDisplay.isNotEmpty || destinationDisplay.isNotEmpty)
          ? '$originDisplay ➔ $destinationDisplay'
          : 'Ticket #$bookingCode';

  String get durationFormatted {
    final h = durationMinutes ~/ 60;
    final m = durationMinutes % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  bool get isPaid => status == 'confirmed' || status == 'paid';

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    final bookingMap = (json['booking'] as Map<String, dynamic>?) ?? json;
    final seatsRaw = (json['seats'] as List<dynamic>?) ??
        (bookingMap['seatNumbers'] as List<dynamic>?) ??
        [];

    final seatNumbers = seatsRaw.map((e) {
      if (e is Map<String, dynamic>) {
        return (e['seat_number'] ?? e['seatNumber'] ?? '').toString();
      }
      return e.toString();
    }).where((s) => s.isNotEmpty).toList();

    DateTime? parseOptDate(dynamic val) {
      if (val is String && val.isNotEmpty) return DateTime.tryParse(val);
      return null;
    }

    final dep = parseOptDate(bookingMap['departure_datetime'] ?? bookingMap['departureDatetime']);
    final arr = parseOptDate(bookingMap['arrival_datetime'] ?? bookingMap['arrivalDatetime']);
    final mins = (bookingMap['durationMinutes'] as num?)?.toInt() ??
        (dep != null && arr != null ? arr.difference(dep).inMinutes : 0);

    return TicketModel(
      bookingId: ((bookingMap['booking_id'] ?? bookingMap['bookingId']) as num).toInt(),
      bookingCode: (bookingMap['booking_code'] ?? bookingMap['bookingCode']) as String? ?? '',
      qrCode: (bookingMap['qr_code'] ?? bookingMap['qrCode']) as String?,
      status: (bookingMap['booking_status'] ?? bookingMap['status']) as String? ?? 'pending',
      originName: (bookingMap['origin_name'] ?? bookingMap['originName']) as String? ?? '',
      originNameKm: (bookingMap['origin_name_km'] ?? bookingMap['originNameKm']) as String?,
      destinationName: (bookingMap['destination_name'] ?? bookingMap['destinationName']) as String? ?? '',
      destinationNameKm: (bookingMap['destination_name_km'] ?? bookingMap['destinationNameKm']) as String?,
      vehicleType: (bookingMap['vehicle_type'] ?? bookingMap['vehicleType']) as String? ?? 'CamRide Bus',
      vehicleClass: (bookingMap['vehicle_class'] ?? bookingMap['vehicleClass']) as String? ?? '',
      departureDatetime: dep,
      arrivalDatetime: arr,
      durationMinutes: mins < 0 ? 0 : mins,
      seatNumbers: seatNumbers,
      totalAmount: ((bookingMap['total_amount'] ?? bookingMap['totalAmount']) as num?)?.toDouble() ?? 0.0,
      passengerName: (bookingMap['passenger_name'] ?? bookingMap['passengerName']) as String?,
      passengerPhone: (bookingMap['passenger_phone'] ?? bookingMap['passengerPhone']) as String?,
      departureAddress: (bookingMap['departure_address'] ?? bookingMap['departureAddress']) as String?,
      arrivalAddress: (bookingMap['arrival_address'] ?? bookingMap['arrivalAddress']) as String?,
      bookingDate: parseOptDate(bookingMap['booking_date'] ?? bookingMap['bookingDate']),
    );
  }

  Map<String, String> toDetailMap() {
    final d = (departureDatetime ?? bookingDate ?? DateTime.now()).toLocal();
    final a = (arrivalDatetime ?? d).toLocal();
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
      'seats': seatNumbers.isNotEmpty ? seatNumbers.join(', ') : bookingCode,
      'price': '\$${totalAmount.toStringAsFixed(2)}',
      'total': '\$${totalAmount.toStringAsFixed(2)}',
      'ticket_number': bookingCode,
      'qr_code': qrCode ?? 'TICKET:$bookingCode',
      'phone': passengerPhone ?? '',
      'status': isPaid ? 'paid' : 'pending',
      'departure_station': originDisplay.isNotEmpty ? originDisplay : 'CamRide',
      'departure_address': departureAddress ?? originDisplay,
      'arrival_station': destinationDisplay.isNotEmpty ? destinationDisplay : 'Destination',
      'arrival_address': arrivalAddress ?? destinationDisplay,
    };
  }
}

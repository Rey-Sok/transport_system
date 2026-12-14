class CreateBookingRequest {
  final int tripId;
  final List<int> seatIds;
  final int? boardingStopId;
  final int? dropoffStopId;

  CreateBookingRequest({
    required this.tripId,
    required this.seatIds,
    this.boardingStopId,
    this.dropoffStopId,
  });

  Map<String, dynamic> toJson() => {
    'trip_id': tripId,
    'seat_ids': seatIds,
    if (boardingStopId != null) 'boarding_stop_id': boardingStopId,
    if (dropoffStopId != null) 'dropoff_stop_id': dropoffStopId,
  };
}

class BookingSeatModel {
  final int seatId;
  final int tripSeatId;
  final String seatNumber;
  final double price;

  BookingSeatModel({
    required this.seatId,
    required this.tripSeatId,
    required this.seatNumber,
    required this.price,
  });

  factory BookingSeatModel.fromJson(Map<String, dynamic> json) {
    return BookingSeatModel(
      seatId: ((json['seat_id'] ?? json['seatId'] ?? 0) as num).toInt(),
      tripSeatId: ((json['trip_seat_id'] ?? json['tripSeatId'] ?? 0) as num)
          .toInt(),
      seatNumber: (json['seat_number'] ?? json['seatNumber']) as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class BookingModel {
  final int bookingId;
  final String bookingCode;
  final String? qrCode;
  final int tripId;
  final String originName;
  final String? originNameKm;
  final String destinationName;
  final String? destinationNameKm;
  final String vehicleType;
  final String vehicleClass;
  final DateTime? departureDatetime;
  final DateTime? arrivalDatetime;
  final String? passengerName;
  final String? passengerPhone;
  final double totalAmount;
  final String bookingStatus;
  final DateTime? bookingDate;
  final DateTime? expiresAt;
  final List<BookingSeatModel> seats;

  BookingModel({
    required this.bookingId,
    required this.bookingCode,
    this.qrCode,
    required this.tripId,
    required this.originName,
    this.originNameKm,
    required this.destinationName,
    this.destinationNameKm,
    required this.vehicleType,
    required this.vehicleClass,
    this.departureDatetime,
    this.arrivalDatetime,
    this.passengerName,
    this.passengerPhone,
    required this.totalAmount,
    required this.bookingStatus,
    this.bookingDate,
    this.expiresAt,
    required this.seats,
  });

  String get originDisplay => (originNameKm != null && originNameKm!.isNotEmpty)
      ? originNameKm!
      : originName;

  String get destinationDisplay =>
      (destinationNameKm != null && destinationNameKm!.isNotEmpty)
      ? destinationNameKm!
      : destinationName;

  BookingModel copyWithTripInfo({
    String? originName,
    String? originNameKm,
    String? destinationName,
    String? destinationNameKm,
    String? vehicleType,
    String? vehicleClass,
    DateTime? departureDatetime,
    DateTime? arrivalDatetime,
  }) {
    return BookingModel(
      bookingId: bookingId,
      bookingCode: bookingCode,
      qrCode: qrCode,
      tripId: tripId,
      originName: originName ?? this.originName,
      originNameKm: originNameKm ?? this.originNameKm,
      destinationName: destinationName ?? this.destinationName,
      destinationNameKm: destinationNameKm ?? this.destinationNameKm,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleClass: vehicleClass ?? this.vehicleClass,
      departureDatetime: departureDatetime ?? this.departureDatetime,
      arrivalDatetime: arrivalDatetime ?? this.arrivalDatetime,
      passengerName: passengerName,
      passengerPhone: passengerPhone,
      totalAmount: totalAmount,
      bookingStatus: bookingStatus,
      bookingDate: bookingDate,
      expiresAt: expiresAt,
      seats: seats,
    );
  }

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final bookingMap = (json['booking'] as Map<String, dynamic>?) ?? json;
    final seatsList =
        (json['seats'] as List<dynamic>?) ??
        (bookingMap['seats'] as List<dynamic>?) ??
        [];

    DateTime? parseOptDate(dynamic val) {
      if (val is String && val.isNotEmpty) {
        return DateTime.tryParse(val);
      }
      return null;
    }

    return BookingModel(
      bookingId: ((bookingMap['booking_id'] ?? bookingMap['bookingId']) as num)
          .toInt(),
      bookingCode:
          (bookingMap['booking_code'] ?? bookingMap['bookingCode'])
              as String? ??
          '',
      qrCode: (bookingMap['qr_code'] ?? bookingMap['qrCode']) as String?,
      tripId:
          ((bookingMap['trip_id'] ?? bookingMap['tripId']) as num?)?.toInt() ??
          0,
      originName:
          (bookingMap['origin_name'] ?? bookingMap['originName']) as String? ??
          '',
      originNameKm:
          (bookingMap['origin_name_km'] ?? bookingMap['originNameKm'])
              as String?,
      destinationName:
          (bookingMap['destination_name'] ?? bookingMap['destinationName'])
              as String? ??
          '',
      destinationNameKm:
          (bookingMap['destination_name_km'] ?? bookingMap['destinationNameKm'])
              as String?,
      vehicleType:
          (bookingMap['vehicle_type'] ?? bookingMap['vehicleType'])
              as String? ??
          '',
      vehicleClass:
          (bookingMap['vehicle_class'] ?? bookingMap['vehicleClass'])
              as String? ??
          '',
      departureDatetime: parseOptDate(
        bookingMap['departure_datetime'] ?? bookingMap['departureDatetime'],
      ),
      arrivalDatetime: parseOptDate(
        bookingMap['arrival_datetime'] ?? bookingMap['arrivalDatetime'],
      ),
      passengerName:
          (bookingMap['passenger_name'] ?? bookingMap['passengerName'])
              as String?,
      passengerPhone:
          (bookingMap['passenger_phone'] ?? bookingMap['passengerPhone'])
              as String?,
      totalAmount:
          ((bookingMap['total_amount'] ?? bookingMap['totalAmount']) as num?)
              ?.toDouble() ??
          0.0,
      bookingStatus:
          (bookingMap['booking_status'] ?? bookingMap['bookingStatus'])
              as String? ??
          'pending',
      bookingDate: parseOptDate(
        bookingMap['booking_date'] ?? bookingMap['bookingDate'],
      ),
      expiresAt: parseOptDate(
        bookingMap['expires_at'] ?? bookingMap['expiresAt'],
      ),
      seats: seatsList
          .map((e) => BookingSeatModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

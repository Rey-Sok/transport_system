class CreateBookingRequest {
  final int tripId;
  final List<int> tripSeatIds;
  final int? boardingStopId;
  final int? dropoffStopId;
  final String? passengerName;
  final String? passengerPhone;

  CreateBookingRequest({
    required this.tripId,
    required this.tripSeatIds,
    this.boardingStopId,
    this.dropoffStopId,
    this.passengerName,
    this.passengerPhone,
  });

  Map<String, dynamic> toJson() => {
        'tripId': tripId,
        'tripSeatIds': tripSeatIds,
        if (boardingStopId != null) 'boardingStopId': boardingStopId,
        if (dropoffStopId != null) 'dropoffStopId': dropoffStopId,
        if (passengerName != null && passengerName!.isNotEmpty)
          'passengerName': passengerName,
        if (passengerPhone != null && passengerPhone!.isNotEmpty)
          'passengerPhone': passengerPhone,
      };
}

class BookingSeatModel {
  final int bookingSeatId;
  final int tripSeatId;
  final String seatNumber;
  final double price;

  BookingSeatModel({
    required this.bookingSeatId,
    required this.tripSeatId,
    required this.seatNumber,
    required this.price,
  });

  factory BookingSeatModel.fromJson(Map<String, dynamic> json) {
    return BookingSeatModel(
      bookingSeatId: (json['bookingSeatId'] as num).toInt(),
      tripSeatId: (json['tripSeatId'] as num).toInt(),
      seatNumber: json['seatNumber'] as String? ?? '',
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
  final DateTime departureDatetime;
  final DateTime arrivalDatetime;
  final String? passengerName;
  final String? passengerPhone;
  final double totalAmount;
  final String bookingStatus;
  final DateTime bookingDate;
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
    required this.departureDatetime,
    required this.arrivalDatetime,
    this.passengerName,
    this.passengerPhone,
    required this.totalAmount,
    required this.bookingStatus,
    required this.bookingDate,
    this.expiresAt,
    required this.seats,
  });

  String get originDisplay =>
      (originNameKm != null && originNameKm!.isNotEmpty) ? originNameKm! : originName;

  String get destinationDisplay =>
      (destinationNameKm != null && destinationNameKm!.isNotEmpty)
          ? destinationNameKm!
          : destinationName;

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      bookingId: (json['bookingId'] as num).toInt(),
      bookingCode: json['bookingCode'] as String? ?? '',
      qrCode: json['qrCode'] as String?,
      tripId: (json['tripId'] as num).toInt(),
      originName: json['originName'] as String? ?? '',
      originNameKm: json['originNameKm'] as String?,
      destinationName: json['destinationName'] as String? ?? '',
      destinationNameKm: json['destinationNameKm'] as String?,
      vehicleType: json['vehicleType'] as String? ?? '',
      vehicleClass: json['vehicleClass'] as String? ?? '',
      departureDatetime: DateTime.parse(json['departureDatetime'] as String),
      arrivalDatetime: DateTime.parse(json['arrivalDatetime'] as String),
      passengerName: json['passengerName'] as String?,
      passengerPhone: json['passengerPhone'] as String?,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      bookingStatus: json['bookingStatus'] as String? ?? 'pending',
      bookingDate: DateTime.parse(json['bookingDate'] as String),
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : null,
      seats: (json['seats'] as List<dynamic>? ?? [])
          .map((e) => BookingSeatModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class LocationModel {
  final int locationId;
  final String name;
  final String? nameKm;

  LocationModel({
    required this.locationId,
    required this.name,
    this.nameKm,
  });

  String get displayName => (nameKm != null && nameKm!.isNotEmpty) ? nameKm! : name;

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      locationId: (json['locationId'] as num).toInt(),
      name: json['name'] as String? ?? '',
      nameKm: json['nameKm'] as String?,
    );
  }
}

class RouteStopModel {
  final int stopId;
  final String stopName;
  final int stopOrder;
  final int arrivalOffsetMinutes;
  final String? address;

  RouteStopModel({
    required this.stopId,
    required this.stopName,
    required this.stopOrder,
    required this.arrivalOffsetMinutes,
    this.address,
  });

  factory RouteStopModel.fromJson(Map<String, dynamic> json) {
    return RouteStopModel(
      stopId: (json['stopId'] as num).toInt(),
      stopName: json['stopName'] as String? ?? '',
      stopOrder: (json['stopOrder'] as num?)?.toInt() ?? 0,
      arrivalOffsetMinutes: (json['arrivalOffsetMinutes'] as num?)?.toInt() ?? 0,
      address: json['address'] as String?,
    );
  }
}

class TripSummaryModel {
  final int tripId;
  final int routeId;
  final String originName;
  final String? originNameKm;
  final String destinationName;
  final String? destinationNameKm;
  final String vehicleType;
  final String vehicleClass;
  final String licensePlate;
  final List<String> facilities;
  final String? image;
  final DateTime departureDatetime;
  final DateTime arrivalDatetime;
  final int durationMinutes;
  final double ticketPrice;
  final double discountPercent;
  final double finalPrice;
  final int availableSeats;
  final int totalSeats;
  final String status;

  TripSummaryModel({
    required this.tripId,
    required this.routeId,
    required this.originName,
    this.originNameKm,
    required this.destinationName,
    this.destinationNameKm,
    required this.vehicleType,
    required this.vehicleClass,
    required this.licensePlate,
    required this.facilities,
    this.image,
    required this.departureDatetime,
    required this.arrivalDatetime,
    required this.durationMinutes,
    required this.ticketPrice,
    required this.discountPercent,
    required this.finalPrice,
    required this.availableSeats,
    required this.totalSeats,
    required this.status,
  });

  String get originDisplay =>
      (originNameKm != null && originNameKm!.isNotEmpty) ? originNameKm! : originName;

  String get destinationDisplay =>
      (destinationNameKm != null && destinationNameKm!.isNotEmpty)
          ? destinationNameKm!
          : destinationName;

  bool get isVip => vehicleClass.toUpperCase() == 'VIP';

  bool get isAvailable => availableSeats > 0 && status == 'scheduled';

  String get durationFormatted {
    final h = durationMinutes ~/ 60;
    final m = durationMinutes % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  String get priceKhrFormatted {
    final khr = (finalPrice * 4100).round();
    final str = khr.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
    return '$str ៛';
  }

  factory TripSummaryModel.fromJson(Map<String, dynamic> json) {
    return TripSummaryModel(
      tripId: (json['tripId'] as num).toInt(),
      routeId: (json['routeId'] as num).toInt(),
      originName: json['originName'] as String? ?? '',
      originNameKm: json['originNameKm'] as String?,
      destinationName: json['destinationName'] as String? ?? '',
      destinationNameKm: json['destinationNameKm'] as String?,
      vehicleType: json['vehicleType'] as String? ?? '',
      vehicleClass: json['vehicleClass'] as String? ?? 'normal',
      licensePlate: json['licensePlate'] as String? ?? '',
      facilities: (json['facilities'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      image: json['image'] as String?,
      departureDatetime: DateTime.parse(json['departureDatetime'] as String),
      arrivalDatetime: DateTime.parse(json['arrivalDatetime'] as String),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      ticketPrice: (json['ticketPrice'] as num?)?.toDouble() ?? 0.0,
      discountPercent: (json['discountPercent'] as num?)?.toDouble() ?? 0.0,
      finalPrice: (json['finalPrice'] as num?)?.toDouble() ?? 0.0,
      availableSeats: (json['availableSeats'] as num?)?.toInt() ?? 0,
      totalSeats: (json['totalSeats'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'scheduled',
    );
  }
}

class TripSeatModel {
  final int tripSeatId;
  final int seatId;
  final String seatNumber;
  final int seatRow;
  final int seatColumn;
  final String status;

  TripSeatModel({
    required this.tripSeatId,
    required this.seatId,
    required this.seatNumber,
    required this.seatRow,
    required this.seatColumn,
    required this.status,
  });

  bool get isAvailable => status == 'available';

  factory TripSeatModel.fromJson(Map<String, dynamic> json) {
    return TripSeatModel(
      tripSeatId: (json['tripSeatId'] as num).toInt(),
      seatId: (json['seatId'] as num).toInt(),
      seatNumber: json['seatNumber'] as String? ?? '',
      seatRow: (json['seatRow'] as num?)?.toInt() ?? 0,
      seatColumn: (json['seatColumn'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'available',
    );
  }
}

class TripDetailModel {
  final TripSummaryModel trip;
  final List<TripSeatModel> seats;
  final List<RouteStopModel> stops;

  TripDetailModel({
    required this.trip,
    required this.seats,
    required this.stops,
  });

  factory TripDetailModel.fromJson(Map<String, dynamic> json) {
    return TripDetailModel(
      trip: TripSummaryModel.fromJson(json['trip'] as Map<String, dynamic>),
      seats: (json['seats'] as List<dynamic>? ?? [])
          .map((e) => TripSeatModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      stops: (json['stops'] as List<dynamic>? ?? [])
          .map((e) => RouteStopModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

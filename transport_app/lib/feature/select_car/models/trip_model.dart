class LocationModel {
  final int locationId;
  final String name;
  final String? nameKm;
  final String? address;

  LocationModel({
    required this.locationId,
    required this.name,
    this.nameKm,
    this.address,
  });

  String get displayName => (nameKm != null && nameKm!.isNotEmpty) ? nameKm! : name;

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      locationId: ((json['location_id'] ?? json['locationId']) as num).toInt(),
      name: json['name'] as String? ?? '',
      nameKm: (json['name_km'] ?? json['nameKm']) as String?,
      address: json['address'] as String?,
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
      stopId: ((json['station_id'] ?? json['stopId'] ?? json['stop_id']) as num?)?.toInt() ?? 0,
      stopName: (json['stop_name'] ?? json['stopName']) as String? ?? '',
      stopOrder: ((json['stop_order'] ?? json['stopOrder']) as num?)?.toInt() ?? 0,
      arrivalOffsetMinutes: ((json['arrival_offset_minutes'] ?? json['arrivalOffsetMinutes']) as num?)?.toInt() ?? 0,
      address: json['address'] as String?,
    );
  }
}

class TripSummaryModel {
  final int tripId;
  final int routeId;
  final int? originId;
  final int? destinationId;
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
    this.originId,
    this.destinationId,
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

  TripSummaryModel copyWith({
    String? originName,
    String? originNameKm,
    String? destinationName,
    String? destinationNameKm,
    String? vehicleType,
    String? licensePlate,
    List<String>? facilities,
    String? image,
    int? totalSeats,
  }) {
    return TripSummaryModel(
      tripId: tripId,
      routeId: routeId,
      originId: originId,
      destinationId: destinationId,
      originName: originName ?? this.originName,
      originNameKm: originNameKm ?? this.originNameKm,
      destinationName: destinationName ?? this.destinationName,
      destinationNameKm: destinationNameKm ?? this.destinationNameKm,
      vehicleType: vehicleType ?? this.vehicleType,
      vehicleClass: vehicleClass,
      licensePlate: licensePlate ?? this.licensePlate,
      facilities: facilities ?? this.facilities,
      image: image ?? this.image,
      departureDatetime: departureDatetime,
      arrivalDatetime: arrivalDatetime,
      durationMinutes: durationMinutes,
      ticketPrice: ticketPrice,
      discountPercent: discountPercent,
      finalPrice: finalPrice,
      availableSeats: availableSeats,
      totalSeats: totalSeats ?? this.totalSeats,
      status: status,
    );
  }

  factory TripSummaryModel.fromJson(Map<String, dynamic> json) {
    final dep = DateTime.parse((json['departure_datetime'] ?? json['departureDatetime']) as String);
    final arr = DateTime.parse((json['arrival_datetime'] ?? json['arrivalDatetime']) as String);
    final mins = (json['durationMinutes'] as num?)?.toInt() ?? arr.difference(dep).inMinutes;
    final vClass = (json['vehicle_class'] ?? json['vehicleClass']) as String? ?? 'normal';

    return TripSummaryModel(
      tripId: ((json['trip_id'] ?? json['tripId']) as num).toInt(),
      routeId: ((json['route_id'] ?? json['routeId']) as num?)?.toInt() ?? 0,
      originId: (json['origin_id'] as num?)?.toInt(),
      destinationId: (json['destination_id'] as num?)?.toInt(),
      originName: (json['originName'] ?? json['origin_name']) as String? ?? '',
      originNameKm: (json['originNameKm'] ?? json['origin_name_km']) as String?,
      destinationName: (json['destinationName'] ?? json['destination_name']) as String? ?? '',
      destinationNameKm: (json['destinationNameKm'] ?? json['destination_name_km']) as String?,
      vehicleType: (json['vehicleType'] ?? json['vehicle_type']) as String? ??
          (vClass.toUpperCase() == 'VIP' ? 'VIP Bus' : 'Standard Bus'),
      vehicleClass: vClass,
      licensePlate: (json['licensePlate'] ?? json['license_plate']) as String? ?? '',
      facilities: (json['facilities'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      image: json['image'] as String?,
      departureDatetime: dep,
      arrivalDatetime: arr,
      durationMinutes: mins < 0 ? 0 : mins,
      ticketPrice: ((json['ticket_price'] ?? json['ticketPrice'] ?? json['final_price'] ?? json['finalPrice']) as num?)?.toDouble() ?? 0.0,
      discountPercent: ((json['discount_percent'] ?? json['discountPercent']) as num?)?.toDouble() ?? 0.0,
      finalPrice: ((json['final_price'] ?? json['finalPrice']) as num?)?.toDouble() ?? 0.0,
      availableSeats: ((json['available_seats'] ?? json['availableSeats']) as num?)?.toInt() ?? 0,
      totalSeats: ((json['totalSeats'] ?? json['seat_capacity'] ?? json['available_seats']) as num?)?.toInt() ?? 0,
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
      tripSeatId: ((json['trip_seat_id'] ?? json['tripSeatId']) as num).toInt(),
      seatId: ((json['seat_id'] ?? json['seatId']) as num).toInt(),
      seatNumber: (json['seat_number'] ?? json['seatNumber']) as String? ?? '',
      seatRow: ((json['seat_row'] ?? json['seatRow']) as num?)?.toInt() ?? 0,
      seatColumn: ((json['seat_column'] ?? json['seatColumn']) as num?)?.toInt() ?? 0,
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
}

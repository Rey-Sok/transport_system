import 'package:flutter/foundation.dart';

@immutable
class HomeTrip {
  final int tripId;
  final int routeId;
  final int originId;
  final int destinationId;
  final DateTime departureDateTime;
  final DateTime arrivalDateTime;
  final int availableSeats;
  final String vehicleClass;
  final double finalPrice;

  // Optional display fields (populated when backend provides vehicle/route details)
  final String? vehicleName;
  final String? vehicleImage;
  final int? seatCapacity;
  final double? rating;
  final int? reviewCount;
  final List<String> facilities;
  final String? stopNote;
  final int? priceKhr;

  const HomeTrip({
    required this.tripId,
    required this.routeId,
    required this.originId,
    required this.destinationId,
    required this.departureDateTime,
    required this.arrivalDateTime,
    required this.availableSeats,
    required this.vehicleClass,
    required this.finalPrice,
    this.vehicleName,
    this.vehicleImage,
    this.seatCapacity,
    this.rating,
    this.reviewCount,
    this.facilities = const [],
    this.stopNote,
    this.priceKhr,
  });

  bool get isVip => vehicleClass.toLowerCase() == 'vip';

  bool get hasAvailableSeats => availableSeats > 0;

  String get displayVehicleName {
    final name = vehicleName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return isVip ? 'VIP Bus' : 'Standard Van';
  }

  String get displayClassLabel => isVip ? 'VIP' : vehicleClass.toLowerCase();

  Duration get duration {
    final diff = arrivalDateTime.difference(departureDateTime);
    return diff.isNegative ? Duration.zero : diff;
  }

  String get formattedDuration {
    final totalMinutes = duration.inMinutes;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }

  int get displayPriceKhr => priceKhr ?? (finalPrice * 4100).round();

  factory HomeTrip.fromJson(Map<String, dynamic> json) {
    return HomeTrip(
      tripId: _readRequiredInt(json, 'trip_id'),
      routeId: _readRequiredInt(json, 'route_id'),
      originId: _readRequiredInt(json, 'origin_id'),
      destinationId: _readRequiredInt(json, 'destination_id'),
      departureDateTime: _readRequiredDateTime(json, 'departure_datetime'),
      arrivalDateTime: _readRequiredDateTime(json, 'arrival_datetime'),
      availableSeats: _readRequiredInt(json, 'available_seats'),
      vehicleClass: _readRequiredString(json, 'vehicle_class'),
      finalPrice: _readRequiredDouble(json, 'final_price'),
      vehicleName: json['vehicle_name'] as String?,
      vehicleImage:
          (json['vehicle_image'] as String?) ?? (json['image'] as String?),
      seatCapacity: _readOptionalInt(json['seat_capacity']) ??
          _readOptionalInt(json['total_seats']),
      rating: _readOptionalDouble(json['rating']),
      reviewCount: _readOptionalInt(json['review_count']),
      facilities: _readStringList(json['facilities']),
      stopNote: json['stop_note'] as String?,
      priceKhr: _readOptionalInt(json['price_khr']),
    );
  }
}

int _readRequiredInt(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('Invalid or missing $field');
}

int? _readOptionalInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

double _readRequiredDouble(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is num) return value.toDouble();
  if (value is String) {
    final parsed = double.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw FormatException('Invalid or missing $field');
}

double? _readOptionalDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

String _readRequiredString(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is String) return value;
  throw FormatException('Invalid or missing $field');
}

DateTime _readRequiredDateTime(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is! String || value.isEmpty) {
    throw FormatException('Invalid or missing $field');
  }

  final parsed = DateTime.tryParse(value);
  if (parsed == null) {
    throw FormatException('Invalid $field');
  }
  return parsed;
}

List<String> _readStringList(dynamic value) {
  if (value is List) {
    return value.whereType<String>().toList();
  }
  return const [];
}

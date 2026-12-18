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
  });

  bool get isVip => vehicleClass.toLowerCase() == 'vip';

  bool get hasAvailableSeats => availableSeats > 0;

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
    );
  }
}

int _readRequiredInt(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('Invalid or missing $field');
}

double _readRequiredDouble(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is num) return value.toDouble();
  throw FormatException('Invalid or missing $field');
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

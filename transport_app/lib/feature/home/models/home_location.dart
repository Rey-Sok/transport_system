import 'package:flutter/foundation.dart';

@immutable
class HomeLocation {
  final int locationId;
  final String name;
  final String? nameKm;
  final String? address;
  final double? latitude;
  final double? longitude;

  const HomeLocation({
    required this.locationId,
    required this.name,
    this.nameKm,
    this.address,
    this.latitude,
    this.longitude,
  });

  String get displayName {
    final khmerName = nameKm?.trim();
    if (khmerName != null && khmerName.isNotEmpty) return khmerName;
    return name;
  }

  factory HomeLocation.fromJson(Map<String, dynamic> json) {
    final id = _readInt(
      json['location_id'] ?? json['locationId'],
      'location_id',
    );
    final name = _readString(json['name'], 'name');

    return HomeLocation(
      locationId: id,
      name: name,
      nameKm: _readOptionalString(json['name_km'] ?? json['nameKm'], 'name_km'),
      address: _readOptionalString(json['address'], 'address'),
      latitude: _readOptionalDouble(json['latitude'], 'latitude'),
      longitude: _readOptionalDouble(json['longitude'], 'longitude'),
    );
  }
}

int _readInt(Object? value, String field) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('Invalid or missing $field');
}

String _readString(Object? value, String field) {
  if (value is String) return value;
  throw FormatException('Invalid or missing $field');
}

String? _readOptionalString(Object? value, String field) {
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('Invalid $field');
}

double? _readOptionalDouble(Object? value, String field) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  throw FormatException('Invalid $field');
}

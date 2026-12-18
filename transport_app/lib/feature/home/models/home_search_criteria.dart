import 'package:flutter/foundation.dart';

@immutable
class HomeSearchCriteria {
  final int originId;
  final int destinationId;
  final DateTime departureDate;
  final int passengers;

  const HomeSearchCriteria({
    required this.originId,
    required this.destinationId,
    required this.departureDate,
    this.passengers = 1,
  });

  String get formattedDate {
    final date = departureDate;
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Map<String, dynamic> toQueryParameters() {
    return <String, dynamic>{
      'origin_id': originId,
      'destination_id': destinationId,
      'date': formattedDate,
      'passengers': passengers,
    };
  }
}

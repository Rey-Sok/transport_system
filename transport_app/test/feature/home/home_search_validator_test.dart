import 'package:cam_ride/feature/home/controllers/home_search_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final date = DateTime(2026, 12, 16);

  test('requires origin', () {
    expect(
      HomeSearchValidator.validate(
        originId: null,
        destinationId: 2,
        departureDate: date,
      ),
      HomeSearchValidationError.originRequired,
    );
  });

  test('requires destination', () {
    expect(
      HomeSearchValidator.validate(
        originId: 1,
        destinationId: null,
        departureDate: date,
      ),
      HomeSearchValidationError.destinationRequired,
    );
  });

  test('rejects matching origin and destination', () {
    expect(
      HomeSearchValidator.validate(
        originId: 1,
        destinationId: 1,
        departureDate: date,
      ),
      HomeSearchValidationError.sameLocation,
    );
  });

  test('requires departure date', () {
    expect(
      HomeSearchValidator.validate(
        originId: 1,
        destinationId: 2,
        departureDate: null,
      ),
      HomeSearchValidationError.departureDateRequired,
    );
  });

  test('accepts complete valid input', () {
    expect(
      HomeSearchValidator.validate(
        originId: 1,
        destinationId: 2,
        departureDate: date,
      ),
      isNull,
    );
  });
}

enum HomeSearchValidationError {
  originRequired,
  destinationRequired,
  sameLocation,
  departureDateRequired,
}

class HomeSearchValidator {
  const HomeSearchValidator._();

  static HomeSearchValidationError? validate({
    required int? originId,
    required int? destinationId,
    required DateTime? departureDate,
  }) {
    if (originId == null) {
      return HomeSearchValidationError.originRequired;
    }
    if (destinationId == null) {
      return HomeSearchValidationError.destinationRequired;
    }
    if (originId == destinationId) {
      return HomeSearchValidationError.sameLocation;
    }
    if (departureDate == null) {
      return HomeSearchValidationError.departureDateRequired;
    }
    return null;
  }
}

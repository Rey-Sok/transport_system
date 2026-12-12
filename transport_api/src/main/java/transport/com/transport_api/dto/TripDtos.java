package transport.com.transport_api.dto;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;

public class TripDtos {

    public record LocationDto(
            Integer locationId,
            String name,
            String nameKm
    ) {}

    public record RouteStopDto(
            Integer stopId,
            String stopName,
            Integer stopOrder,
            long arrivalOffsetMinutes,
            String address
    ) {}

    public record TripSummaryDto(
            Integer tripId,
            Integer routeId,
            String originName,
            String originNameKm,
            String destinationName,
            String destinationNameKm,
            String vehicleType,
            String vehicleClass,
            String licensePlate,
            List<String> facilities,
            String image,
            OffsetDateTime departureDatetime,
            OffsetDateTime arrivalDatetime,
            long durationMinutes,
            BigDecimal ticketPrice,
            BigDecimal discountPercent,
            BigDecimal finalPrice,
            int availableSeats,
            int totalSeats,
            String status
    ) {}

    public record TripSeatDto(
            Integer tripSeatId,
            Integer seatId,
            String seatNumber,
            Integer seatRow,
            Integer seatColumn,
            String status
    ) {}

    public record TripDetailDto(
            TripSummaryDto trip,
            List<TripSeatDto> seats,
            List<RouteStopDto> stops
    ) {}
}

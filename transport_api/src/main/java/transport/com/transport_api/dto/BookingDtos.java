package transport.com.transport_api.dto;

import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;

public class BookingDtos {

    public record CreateBookingRequest(
            @NotNull(message = "Trip ID is required")
            Integer tripId,

            @NotEmpty(message = "At least one seat must be selected")
            List<Integer> tripSeatIds,

            Integer boardingStopId,
            Integer dropoffStopId,

            @Size(max = 100, message = "Passenger name must not exceed 100 characters")
            String passengerName,

            @Size(max = 20, message = "Passenger phone must not exceed 20 characters")
            String passengerPhone
    ) {}

    public record CancelBookingRequest(
            @Size(max = 255, message = "Reason must not exceed 255 characters")
            String reason
    ) {}

    public record BookingSeatDto(
            Integer bookingSeatId,
            Integer tripSeatId,
            String seatNumber,
            BigDecimal price
    ) {}

    public record BookingResponse(
            Integer bookingId,
            String bookingCode,
            String qrCode,
            Integer tripId,
            String originName,
            String originNameKm,
            String destinationName,
            String destinationNameKm,
            String vehicleType,
            String vehicleClass,
            OffsetDateTime departureDatetime,
            OffsetDateTime arrivalDatetime,
            String passengerName,
            String passengerPhone,
            BigDecimal totalAmount,
            String bookingStatus,
            OffsetDateTime bookingDate,
            OffsetDateTime expiresAt,
            List<BookingSeatDto> seats
    ) {}
}

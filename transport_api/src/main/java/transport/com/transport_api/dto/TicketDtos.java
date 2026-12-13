package transport.com.transport_api.dto;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.List;

public class TicketDtos {

    public record TicketResponse(
            Integer bookingId,
            String bookingCode,
            String qrCode,
            String status,
            String originName,
            String originNameKm,
            String destinationName,
            String destinationNameKm,
            String vehicleType,
            String vehicleClass,
            OffsetDateTime departureDatetime,
            OffsetDateTime arrivalDatetime,
            long durationMinutes,
            List<String> seatNumbers,
            BigDecimal totalAmount,
            String passengerName,
            String passengerPhone,
            String departureAddress,
            String arrivalAddress,
            OffsetDateTime bookingDate
    ) {}
}

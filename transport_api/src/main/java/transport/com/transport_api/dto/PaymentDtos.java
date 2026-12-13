package transport.com.transport_api.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.math.BigDecimal;
import java.time.OffsetDateTime;

public class PaymentDtos {

    public record PaymentMethodDto(
            Integer paymentMethodId,
            String code,
            String name
    ) {}

    public record CreatePaymentRequest(
            @NotNull(message = "Booking ID is required")
            Integer bookingId,

            @NotBlank(message = "Payment method code is required")
            String paymentMethodCode
    ) {}

    public record PaymentResponse(
            Integer paymentId,
            Integer bookingId,
            String bookingCode,
            String paymentMethodCode,
            String paymentMethodName,
            BigDecimal amount,
            String currency,
            String paymentStatus,
            String transactionRef,
            OffsetDateTime paidAt
    ) {}
}

package transport.com.transport_api.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import transport.com.transport_api.dto.PaymentDtos.CreatePaymentRequest;
import transport.com.transport_api.dto.PaymentDtos.PaymentMethodDto;
import transport.com.transport_api.dto.PaymentDtos.PaymentResponse;
import transport.com.transport_api.response.ApiResponse;
import transport.com.transport_api.service.PaymentService;

import java.util.List;

@RestController
@RequestMapping("/api/v1/payments")
@RequiredArgsConstructor
@Tag(name = "Payments", description = "Payment methods and booking payment processing")
public class PaymentController {

    private final PaymentService paymentService;

    @GetMapping("/methods")
    @Operation(summary = "List active payment methods")
    public ApiResponse<List<PaymentMethodDto>> getPaymentMethods() {
        return ApiResponse.success(paymentService.getActivePaymentMethods());
    }

    @PostMapping
    @Operation(summary = "Pay for a pending booking", security = @SecurityRequirement(name = "bearerAuth"))
    public ResponseEntity<ApiResponse<PaymentResponse>> processPayment(
            Authentication auth,
            @Valid @RequestBody CreatePaymentRequest request) {
        Integer passengerId = BookingController.requirePassengerId(auth);
        PaymentResponse response = paymentService.processPayment(passengerId, request);
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.success(response));
    }
}

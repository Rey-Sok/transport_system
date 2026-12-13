package transport.com.transport_api.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import transport.com.transport_api.dto.BookingDtos.BookingResponse;
import transport.com.transport_api.dto.BookingDtos.CancelBookingRequest;
import transport.com.transport_api.dto.BookingDtos.CreateBookingRequest;
import transport.com.transport_api.response.ApiResponse;
import transport.com.transport_api.service.BookingService;

import java.util.List;

@RestController
@RequestMapping("/api/v1/bookings")
@RequiredArgsConstructor
@Tag(name = "Bookings", description = "Create and manage passenger bookings")
@SecurityRequirement(name = "bearerAuth")
public class BookingController {

    private final BookingService bookingService;

    @PostMapping
    @Operation(summary = "Create a booking and hold selected seats")
    public ResponseEntity<ApiResponse<BookingResponse>> createBooking(
            Authentication auth,
            @Valid @RequestBody CreateBookingRequest request) {
        Integer passengerId = requirePassengerId(auth);
        BookingResponse response = bookingService.createBooking(passengerId, request);
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.success(response));
    }

    @GetMapping
    @Operation(summary = "List authenticated passenger's bookings")
    public ApiResponse<List<BookingResponse>> getMyBookings(Authentication auth) {
        return ApiResponse.success(bookingService.getMyBookings(requirePassengerId(auth)));
    }

    @GetMapping("/{bookingId}")
    @Operation(summary = "Get a booking by ID")
    public ApiResponse<BookingResponse> getMyBookingDetail(
            Authentication auth,
            @PathVariable Integer bookingId) {
        return ApiResponse.success(bookingService.getMyBookingDetail(requirePassengerId(auth), bookingId));
    }

    @PostMapping("/{bookingId}/cancel")
    @Operation(summary = "Cancel a pending booking")
    public ApiResponse<BookingResponse> cancelBooking(
            Authentication auth,
            @PathVariable Integer bookingId,
            @RequestBody(required = false) @Valid CancelBookingRequest request) {
        String reason = request != null ? request.reason() : null;
        return ApiResponse.success(bookingService.cancelBooking(requirePassengerId(auth), bookingId, reason));
    }

    public static Integer requirePassengerId(Authentication auth) {
        if (auth == null || auth.getName() == null || !auth.getName().startsWith("PASSENGER:")
                || !(auth.getDetails() instanceof Integer passengerId)) {
            throw new AccessDeniedException("Passenger account required");
        }
        return passengerId;
    }
}

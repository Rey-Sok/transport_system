package transport.com.transport_api.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import transport.com.transport_api.dto.TicketDtos.TicketResponse;
import transport.com.transport_api.response.ApiResponse;
import transport.com.transport_api.service.TicketService;

import java.util.List;

@RestController
@RequestMapping("/api/v1/tickets")
@RequiredArgsConstructor
@Tag(name = "Tickets", description = "View passenger e-tickets")
@SecurityRequirement(name = "bearerAuth")
public class TicketController {

    private final TicketService ticketService;

    @GetMapping
    @Operation(summary = "List authenticated passenger's tickets")
    public ApiResponse<List<TicketResponse>> getMyTickets(Authentication auth) {
        return ApiResponse.success(ticketService.getMyTickets(BookingController.requirePassengerId(auth)));
    }

    @GetMapping("/{bookingId}")
    @Operation(summary = "Get e-ticket detail by booking ID")
    public ApiResponse<TicketResponse> getMyTicketDetail(
            Authentication auth,
            @PathVariable Integer bookingId) {
        return ApiResponse.success(
                ticketService.getMyTicketDetail(BookingController.requirePassengerId(auth), bookingId));
    }
}

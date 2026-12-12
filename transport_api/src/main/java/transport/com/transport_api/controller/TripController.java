package transport.com.transport_api.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;
import transport.com.transport_api.dto.TripDtos.LocationDto;
import transport.com.transport_api.dto.TripDtos.TripDetailDto;
import transport.com.transport_api.dto.TripDtos.TripSummaryDto;
import transport.com.transport_api.response.ApiResponse;
import transport.com.transport_api.service.TripService;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
@Tag(name = "Trips & Locations", description = "Browse locations, search trips, and view seat layouts")
public class TripController {

    private final TripService tripService;

    @GetMapping("/locations")
    @Operation(summary = "List all locations")
    public ApiResponse<List<LocationDto>> getLocations() {
        return ApiResponse.success(tripService.getLocations());
    }

    @GetMapping("/trips")
    @Operation(summary = "Search scheduled trips")
    public ApiResponse<List<TripSummaryDto>> searchTrips(
            @RequestParam(required = false) Integer originId,
            @RequestParam(required = false) Integer destinationId,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date,
            @RequestParam(required = false) String vehicleClass) {
        return ApiResponse.success(tripService.searchTrips(originId, destinationId, date, vehicleClass));
    }

    @GetMapping("/trips/{tripId}")
    @Operation(summary = "Get trip detail with seat layout and route stops")
    public ApiResponse<TripDetailDto> getTripDetail(@PathVariable Integer tripId) {
        return ApiResponse.success(tripService.getTripDetail(tripId));
    }
}

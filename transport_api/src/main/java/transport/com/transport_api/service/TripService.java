package transport.com.transport_api.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import transport.com.transport_api.dto.TripDtos.LocationDto;
import transport.com.transport_api.dto.TripDtos.RouteStopDto;
import transport.com.transport_api.dto.TripDtos.TripDetailDto;
import transport.com.transport_api.dto.TripDtos.TripSeatDto;
import transport.com.transport_api.dto.TripDtos.TripSummaryDto;
import transport.com.transport_api.entity.Route;
import transport.com.transport_api.entity.Trip;
import transport.com.transport_api.exception.ResourceNotFoundException;
import transport.com.transport_api.repository.LocationRepository;
import transport.com.transport_api.repository.RouteStopRepository;
import transport.com.transport_api.repository.TripRepository;
import transport.com.transport_api.repository.TripSeatRepository;

import java.math.BigDecimal;
import java.time.Duration;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;

@Service
@RequiredArgsConstructor
public class TripService {

    private final LocationRepository locationRepository;
    private final TripRepository tripRepository;
    private final TripSeatRepository tripSeatRepository;
    private final RouteStopRepository routeStopRepository;

    @Transactional(readOnly = true)
    public List<LocationDto> getLocations() {
        return locationRepository.findAllByOrderByNameAsc().stream()
                .map(loc -> new LocationDto(loc.getLocationId(), loc.getName(), loc.getNameKm()))
                .toList();
    }

    @Transactional(readOnly = true)
    public List<TripSummaryDto> searchTrips(
            Integer originId,
            Integer destinationId,
            LocalDate date,
            String vehicleClass) {
        OffsetDateTime startOfDay = date != null ? date.atStartOfDay().atOffset(ZoneOffset.UTC) : null;
        OffsetDateTime endOfDay = date != null ? date.plusDays(1).atStartOfDay().atOffset(ZoneOffset.UTC) : null;
        String normalizedClass = (vehicleClass == null || vehicleClass.isBlank()) ? null : vehicleClass.trim();

        OffsetDateTime now = OffsetDateTime.now();
        return tripRepository.searchScheduledTrips(originId, destinationId, startOfDay, endOfDay, normalizedClass)
                .stream()
                .map(trip -> {
                    List<Trip.TripSeat> seats = tripSeatRepository.findByTripIdWithSeat(trip.getTripId());
                    int available = (int) seats.stream()
                            .filter(s -> "available".equals(effectiveSeatStatus(s, now)))
                            .count();
                    return toSummaryDto(trip, available, seats.size());
                })
                .toList();
    }

    @Transactional(readOnly = true)
    public TripDetailDto getTripDetail(Integer tripId) {
        Trip trip = tripRepository.findDetailById(tripId)
                .orElseThrow(() -> new ResourceNotFoundException("Trip not found"));

        OffsetDateTime now = OffsetDateTime.now();
        List<Trip.TripSeat> tripSeats = tripSeatRepository.findByTripIdWithSeat(tripId);
        List<TripSeatDto> seatDtos = tripSeats.stream()
                .map(ts -> new TripSeatDto(
                        ts.getTripSeatId(),
                        ts.getSeat().getSeatId(),
                        ts.getSeat().getSeatNumber(),
                        ts.getSeat().getSeatRow(),
                        ts.getSeat().getSeatColumn(),
                        effectiveSeatStatus(ts, now)))
                .toList();

        int available = (int) seatDtos.stream()
                .filter(s -> "available".equals(s.status()))
                .count();

        List<RouteStopDto> stopDtos = routeStopRepository
                .findByRoute_RouteIdOrderByStopOrderAsc(trip.getRoute().getRouteId())
                .stream()
                .map(stop -> new RouteStopDto(
                        stop.getStopId(),
                        stop.getStopName(),
                        stop.getStopOrder(),
                        stop.getArrivalOffset() != null ? stop.getArrivalOffset().toMinutes() : 0L,
                        stop.getAddress()))
                .toList();

        return new TripDetailDto(
                toSummaryDto(trip, available, seatDtos.size()),
                seatDtos,
                stopDtos);
    }

    public static String effectiveSeatStatus(Trip.TripSeat ts, OffsetDateTime now) {
        if ("held".equals(ts.getStatus())
                && ts.getHoldExpiresAt() != null
                && ts.getHoldExpiresAt().isBefore(now)) {
            return "available";
        }
        return ts.getStatus();
    }

    private static TripSummaryDto toSummaryDto(Trip trip, int availableSeats, int totalSeats) {
        Route route = trip.getRoute();
        long durationMinutes = Duration.between(trip.getDepartureDatetime(), trip.getArrivalDatetime()).toMinutes();
        BigDecimal finalPrice = trip.getFinalPrice() != null ? trip.getFinalPrice() : trip.getTicketPrice();

        return new TripSummaryDto(
                trip.getTripId(),
                route.getRouteId(),
                route.getOrigin().getName(),
                route.getOrigin().getNameKm(),
                route.getDestination().getName(),
                route.getDestination().getNameKm(),
                trip.getVehicle().getVehicleType().getTypeName(),
                trip.getVehicle().getVehicleClass(),
                trip.getVehicle().getLicensePlate(),
                trip.getVehicle().getFacilities(),
                trip.getVehicle().getImage(),
                trip.getDepartureDatetime(),
                trip.getArrivalDatetime(),
                Math.max(durationMinutes, 0L),
                trip.getTicketPrice(),
                trip.getDiscountPercent(),
                finalPrice,
                availableSeats,
                totalSeats,
                trip.getStatus());
    }
}

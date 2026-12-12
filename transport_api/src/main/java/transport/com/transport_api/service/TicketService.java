package transport.com.transport_api.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import transport.com.transport_api.dto.TicketDtos.TicketResponse;
import transport.com.transport_api.entity.Booking;
import transport.com.transport_api.entity.Route;
import transport.com.transport_api.entity.Trip;
import transport.com.transport_api.exception.ResourceNotFoundException;
import transport.com.transport_api.repository.BookingRepository;
import transport.com.transport_api.repository.BookingSeatRepository;

import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class TicketService {

    private final BookingRepository bookingRepository;
    private final BookingSeatRepository bookingSeatRepository;

    @Transactional(readOnly = true)
    public List<TicketResponse> getMyTickets(Integer passengerId) {
        List<Booking> bookings = bookingRepository.findByPassengerIdWithDetails(passengerId)
                .stream()
                .filter(b -> !"cancelled".equals(b.getBookingStatus()))
                .toList();

        if (bookings.isEmpty()) {
            return List.of();
        }

        List<Integer> ids = bookings.stream().map(Booking::getBookingId).toList();
        Map<Integer, List<Booking.BookingSeat>> seatsByBooking = bookingSeatRepository
                .findActiveByBookingIds(ids)
                .stream()
                .collect(Collectors.groupingBy(bs -> bs.getBooking().getBookingId()));

        return bookings.stream()
                .map(b -> toTicketResponse(b, seatsByBooking.getOrDefault(b.getBookingId(), List.of())))
                .toList();
    }

    @Transactional(readOnly = true)
    public TicketResponse getMyTicketDetail(Integer passengerId, Integer bookingId) {
        Booking booking = bookingRepository.findByIdAndPassengerIdWithDetails(bookingId, passengerId)
                .orElseThrow(() -> new ResourceNotFoundException("Ticket not found"));
        List<Booking.BookingSeat> seats = bookingSeatRepository.findActiveByBookingId(bookingId);
        return toTicketResponse(booking, seats);
    }

    private static TicketResponse toTicketResponse(Booking b, List<Booking.BookingSeat> seats) {
        Trip trip = b.getTrip();
        Route route = trip.getRoute();
        long durationMinutes = Duration.between(trip.getDepartureDatetime(), trip.getArrivalDatetime()).toMinutes();

        List<String> seatNumbers = seats.stream()
                .map(bs -> bs.getTripSeat().getSeat().getSeatNumber())
                .toList();

        String departureAddress = b.getBoardingStop() != null ? b.getBoardingStop().getAddress() : null;
        String arrivalAddress = b.getDropoffStop() != null ? b.getDropoffStop().getAddress() : null;

        return new TicketResponse(
                b.getBookingId(),
                b.getBookingCode(),
                b.getQrCode(),
                b.getBookingStatus(),
                route.getOrigin().getName(),
                route.getOrigin().getNameKm(),
                route.getDestination().getName(),
                route.getDestination().getNameKm(),
                trip.getVehicle().getVehicleType().getTypeName(),
                trip.getVehicle().getVehicleClass(),
                trip.getDepartureDatetime(),
                trip.getArrivalDatetime(),
                Math.max(durationMinutes, 0L),
                seatNumbers,
                b.getTotalAmount(),
                b.getPassengerName(),
                b.getPassengerPhone(),
                departureAddress,
                arrivalAddress,
                b.getBookingDate());
    }
}

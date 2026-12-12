package transport.com.transport_api.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import transport.com.transport_api.dto.BookingDtos.BookingResponse;
import transport.com.transport_api.dto.BookingDtos.BookingSeatDto;
import transport.com.transport_api.dto.BookingDtos.CreateBookingRequest;
import transport.com.transport_api.entity.Booking;
import transport.com.transport_api.entity.Passenger;
import transport.com.transport_api.entity.Route;
import transport.com.transport_api.entity.Trip;
import transport.com.transport_api.exception.ResourceNotFoundException;
import transport.com.transport_api.repository.BookingRepository;
import transport.com.transport_api.repository.BookingSeatRepository;
import transport.com.transport_api.repository.PassengerRepository;
import transport.com.transport_api.repository.RouteStopRepository;
import transport.com.transport_api.repository.TripRepository;
import transport.com.transport_api.repository.TripSeatRepository;

import java.math.BigDecimal;
import java.security.SecureRandom;
import java.time.OffsetDateTime;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class BookingService {

    private static final int HOLD_MINUTES = 15;
    private static final String CODE_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

    private final BookingRepository bookingRepository;
    private final BookingSeatRepository bookingSeatRepository;
    private final PassengerRepository passengerRepository;
    private final TripRepository tripRepository;
    private final TripSeatRepository tripSeatRepository;
    private final RouteStopRepository routeStopRepository;
    private final SecureRandom random = new SecureRandom();

    @Transactional
    public BookingResponse createBooking(Integer passengerId, CreateBookingRequest request) {
        Passenger passenger = passengerRepository.findById(passengerId)
                .orElseThrow(() -> new ResourceNotFoundException("Passenger not found"));

        Trip trip = tripRepository.findDetailById(request.tripId())
                .orElseThrow(() -> new ResourceNotFoundException("Trip not found"));

        if (!"scheduled".equals(trip.getStatus())) {
            throw new IllegalArgumentException("Trip is not available for booking");
        }

        Set<Integer> uniqueSeatIds = new HashSet<>(request.tripSeatIds());
        if (uniqueSeatIds.size() != request.tripSeatIds().size()) {
            throw new IllegalArgumentException("Duplicate seat IDs in request");
        }

        List<Trip.TripSeat> selectedSeats = tripSeatRepository.findByTripIdAndSeatIds(
                trip.getTripId(), request.tripSeatIds());
        if (selectedSeats.size() != uniqueSeatIds.size()) {
            throw new IllegalArgumentException("One or more selected seats do not belong to this trip");
        }

        OffsetDateTime now = OffsetDateTime.now();
        for (Trip.TripSeat ts : selectedSeats) {
            String effectiveStatus = TripService.effectiveSeatStatus(ts, now);
            boolean heldBySelf = "held".equals(effectiveStatus)
                    && ts.getHeldByPassenger() != null
                    && passengerId.equals(ts.getHeldByPassenger().getPassengerId());
            if (!"available".equals(effectiveStatus) && !heldBySelf) {
                throw new IllegalArgumentException(
                        "Seat " + ts.getSeat().getSeatNumber() + " is no longer available");
            }
        }

        Route.RouteStop boardingStop = request.boardingStopId() != null
                ? routeStopRepository.findById(request.boardingStopId())
                        .orElseThrow(() -> new ResourceNotFoundException("Boarding stop not found"))
                : null;
        Route.RouteStop dropoffStop = request.dropoffStopId() != null
                ? routeStopRepository.findById(request.dropoffStopId())
                        .orElseThrow(() -> new ResourceNotFoundException("Dropoff stop not found"))
                : null;

        BigDecimal seatPrice = trip.getFinalPrice() != null ? trip.getFinalPrice() : trip.getTicketPrice();
        BigDecimal totalAmount = seatPrice.multiply(BigDecimal.valueOf(selectedSeats.size()));
        String bookingCode = generateUniqueBookingCode();
        OffsetDateTime expiresAt = now.plusMinutes(HOLD_MINUTES);

        Booking booking = new Booking();
        booking.setPassenger(passenger);
        booking.setTrip(trip);
        booking.setBoardingStop(boardingStop);
        booking.setDropoffStop(dropoffStop);
        booking.setPassengerName(firstNonBlank(
                request.passengerName(),
                (passenger.getFirstName() + " " + passenger.getLastName()).trim()));
        booking.setPassengerPhone(firstNonBlank(request.passengerPhone(), passenger.getPhoneNumber()));
        booking.setBookingCode(bookingCode);
        booking.setQrCode("TICKET:" + bookingCode + "|TRIP:" + trip.getTripId());
        booking.setTotalAmount(totalAmount);
        booking.setBookingStatus("pending");
        booking.setExpiresAt(expiresAt);
        booking = bookingRepository.save(booking);

        Booking savedBooking = booking;
        List<Booking.BookingSeat> bookingSeats = selectedSeats.stream()
                .map(ts -> {
                    ts.setStatus("held");
                    ts.setHeldByPassenger(passenger);
                    ts.setHoldExpiresAt(expiresAt);

                    Booking.BookingSeat bs = new Booking.BookingSeat();
                    bs.setBooking(savedBooking);
                    bs.setTripSeat(ts);
                    bs.setPrice(seatPrice);
                    bs.setIsActive(true);
                    return bs;
                })
                .toList();

        tripSeatRepository.saveAll(selectedSeats);
        bookingSeats = bookingSeatRepository.saveAll(bookingSeats);

        return toResponse(savedBooking, bookingSeats);
    }

    @Transactional(readOnly = true)
    public List<BookingResponse> getMyBookings(Integer passengerId) {
        List<Booking> bookings = bookingRepository.findByPassengerIdWithDetails(passengerId);
        if (bookings.isEmpty()) {
            return List.of();
        }
        List<Integer> ids = bookings.stream().map(Booking::getBookingId).toList();
        Map<Integer, List<Booking.BookingSeat>> seatsByBooking = bookingSeatRepository
                .findActiveByBookingIds(ids)
                .stream()
                .collect(Collectors.groupingBy(bs -> bs.getBooking().getBookingId()));

        return bookings.stream()
                .map(b -> toResponse(b, seatsByBooking.getOrDefault(b.getBookingId(), List.of())))
                .toList();
    }

    @Transactional(readOnly = true)
    public BookingResponse getMyBookingDetail(Integer passengerId, Integer bookingId) {
        Booking booking = bookingRepository.findByIdAndPassengerIdWithDetails(bookingId, passengerId)
                .orElseThrow(() -> new ResourceNotFoundException("Booking not found"));
        List<Booking.BookingSeat> seats = bookingSeatRepository.findActiveByBookingId(bookingId);
        return toResponse(booking, seats);
    }

    @Transactional
    public BookingResponse cancelBooking(Integer passengerId, Integer bookingId, String reason) {
        Booking booking = bookingRepository.findByIdAndPassengerIdWithDetails(bookingId, passengerId)
                .orElseThrow(() -> new ResourceNotFoundException("Booking not found"));

        if ("cancelled".equals(booking.getBookingStatus())) {
            throw new IllegalArgumentException("Booking is already cancelled");
        }
        if ("confirmed".equals(booking.getBookingStatus())) {
            throw new IllegalArgumentException("Confirmed bookings cannot be cancelled directly");
        }

        booking.setBookingStatus("cancelled");
        booking.setCancelledAt(OffsetDateTime.now());
        booking.setCancelReason(reason);

        List<Booking.BookingSeat> seats = bookingSeatRepository.findActiveByBookingId(bookingId);
        for (Booking.BookingSeat bs : seats) {
            bs.setIsActive(false);
            Trip.TripSeat ts = bs.getTripSeat();
            ts.setStatus("available");
            ts.setHeldByPassenger(null);
            ts.setHoldExpiresAt(null);
        }

        bookingRepository.save(booking);
        return toResponse(booking, seats);
    }

    private String generateUniqueBookingCode() {
        for (int attempt = 0; attempt < 10; attempt++) {
            StringBuilder sb = new StringBuilder("CR");
            for (int i = 0; i < 8; i++) {
                sb.append(CODE_CHARS.charAt(random.nextInt(CODE_CHARS.length())));
            }
            String code = sb.toString();
            if (!bookingRepository.existsByBookingCode(code)) {
                return code;
            }
        }
        throw new IllegalStateException("Unable to generate unique booking code");
    }

    private static String firstNonBlank(String preferred, String fallback) {
        if (preferred != null && !preferred.isBlank()) {
            return preferred.trim();
        }
        return fallback;
    }

    public static BookingResponse toResponse(Booking b, List<Booking.BookingSeat> seats) {
        Trip trip = b.getTrip();
        Route route = trip.getRoute();
        List<BookingSeatDto> seatDtos = seats.stream()
                .map(bs -> new BookingSeatDto(
                        bs.getBookingSeatId(),
                        bs.getTripSeat().getTripSeatId(),
                        bs.getTripSeat().getSeat().getSeatNumber(),
                        bs.getPrice()))
                .toList();

        return new BookingResponse(
                b.getBookingId(),
                b.getBookingCode(),
                b.getQrCode(),
                trip.getTripId(),
                route.getOrigin().getName(),
                route.getOrigin().getNameKm(),
                route.getDestination().getName(),
                route.getDestination().getNameKm(),
                trip.getVehicle().getVehicleType().getTypeName(),
                trip.getVehicle().getVehicleClass(),
                trip.getDepartureDatetime(),
                trip.getArrivalDatetime(),
                b.getPassengerName(),
                b.getPassengerPhone(),
                b.getTotalAmount(),
                b.getBookingStatus(),
                b.getBookingDate(),
                b.getExpiresAt(),
                seatDtos);
    }
}

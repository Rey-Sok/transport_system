package transport.com.transport_api.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import transport.com.transport_api.dto.PaymentDtos.CreatePaymentRequest;
import transport.com.transport_api.dto.PaymentDtos.PaymentMethodDto;
import transport.com.transport_api.dto.PaymentDtos.PaymentResponse;
import transport.com.transport_api.entity.Booking;
import transport.com.transport_api.entity.Payment;
import transport.com.transport_api.entity.Trip;
import transport.com.transport_api.exception.ResourceNotFoundException;
import transport.com.transport_api.repository.BookingRepository;
import transport.com.transport_api.repository.BookingSeatRepository;
import transport.com.transport_api.repository.PaymentMethodRepository;
import transport.com.transport_api.repository.PaymentRepository;
import transport.com.transport_api.repository.TripSeatRepository;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class PaymentService {

    private final PaymentRepository paymentRepository;
    private final PaymentMethodRepository paymentMethodRepository;
    private final BookingRepository bookingRepository;
    private final BookingSeatRepository bookingSeatRepository;
    private final TripSeatRepository tripSeatRepository;

    @Transactional(readOnly = true)
    public List<PaymentMethodDto> getActivePaymentMethods() {
        return paymentMethodRepository.findByIsActiveTrueOrderByPaymentMethodIdAsc()
                .stream()
                .map(pm -> new PaymentMethodDto(pm.getPaymentMethodId(), pm.getCode(), pm.getName()))
                .toList();
    }

    @Transactional
    public PaymentResponse processPayment(Integer passengerId, CreatePaymentRequest request) {
        Booking booking = bookingRepository.findByIdAndPassengerIdWithDetails(request.bookingId(), passengerId)
                .orElseThrow(() -> new ResourceNotFoundException("Booking not found"));

        if (!"pending".equals(booking.getBookingStatus())) {
            throw new IllegalArgumentException(
                    "Booking cannot be paid because status is " + booking.getBookingStatus());
        }

        OffsetDateTime now = OffsetDateTime.now();
        if (booking.getExpiresAt() != null && booking.getExpiresAt().isBefore(now)) {
            throw new IllegalArgumentException("Booking hold has expired");
        }

        Payment.PaymentMethod method = paymentMethodRepository
                .findByCodeIgnoreCaseAndIsActiveTrue(request.paymentMethodCode().trim())
                .orElseThrow(() -> new ResourceNotFoundException("Payment method not found or inactive"));

        Payment payment = new Payment();
        payment.setBooking(booking);
        payment.setPaymentMethod(method);
        payment.setAmount(booking.getTotalAmount());
        payment.setCurrency("USD");
        payment.setPaymentStatus("completed");
        payment.setTransactionRef("TXN-" + UUID.randomUUID().toString().substring(0, 12).toUpperCase());
        payment.setPaidAt(now);
        payment = paymentRepository.save(payment);

        booking.setBookingStatus("confirmed");
        bookingRepository.save(booking);

        List<Booking.BookingSeat> bookingSeats = bookingSeatRepository.findActiveByBookingId(booking.getBookingId());
        List<Trip.TripSeat> tripSeats = bookingSeats.stream()
                .map(bs -> {
                    Trip.TripSeat ts = bs.getTripSeat();
                    ts.setStatus("booked");
                    ts.setHoldExpiresAt(null);
                    return ts;
                })
                .toList();
        tripSeatRepository.saveAll(tripSeats);

        return new PaymentResponse(
                payment.getPaymentId(),
                booking.getBookingId(),
                booking.getBookingCode(),
                method.getCode(),
                method.getName(),
                payment.getAmount(),
                payment.getCurrency(),
                payment.getPaymentStatus(),
                payment.getTransactionRef(),
                payment.getPaidAt());
    }
}

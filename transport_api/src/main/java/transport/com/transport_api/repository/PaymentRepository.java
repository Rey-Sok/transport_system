package transport.com.transport_api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import transport.com.transport_api.entity.Payment;

import java.util.List;
import java.util.Optional;

public interface PaymentRepository extends JpaRepository<Payment, Integer> {
    List<Payment> findByBooking_BookingIdOrderByCreatedAtDesc(Integer bookingId);
    Optional<Payment> findByTransactionRef(String transactionRef);
}

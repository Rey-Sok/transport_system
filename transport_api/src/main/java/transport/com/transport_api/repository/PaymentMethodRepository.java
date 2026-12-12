package transport.com.transport_api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import transport.com.transport_api.entity.Payment;

import java.util.List;
import java.util.Optional;

public interface PaymentMethodRepository extends JpaRepository<Payment.PaymentMethod, Integer> {
    List<Payment.PaymentMethod> findByIsActiveTrueOrderByPaymentMethodIdAsc();
    Optional<Payment.PaymentMethod> findByCodeIgnoreCaseAndIsActiveTrue(String code);
}

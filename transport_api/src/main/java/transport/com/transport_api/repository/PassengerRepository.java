package transport.com.transport_api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import transport.com.transport_api.entity.Passenger;

import java.util.Optional;

@Repository
public interface PassengerRepository extends JpaRepository<Passenger, Integer> {

    boolean existsByEmail(String email);
    boolean existsByEmailAndPassengerIdNot(String email, Integer passengerId);

    Optional<Passenger> findByEmail(String email);

    Optional<Passenger> findByAuthProviderAndAuthProviderId(String authProvider, String authProviderId);

}

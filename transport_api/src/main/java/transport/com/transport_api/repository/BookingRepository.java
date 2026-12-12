package transport.com.transport_api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import transport.com.transport_api.entity.Booking;

import java.util.List;
import java.util.Optional;

public interface BookingRepository extends JpaRepository<Booking, Integer> {

    @Query("""
            SELECT b FROM Booking b
            JOIN FETCH b.trip t
            JOIN FETCH t.route r
            JOIN FETCH r.origin
            JOIN FETCH r.destination
            JOIN FETCH t.vehicle v
            JOIN FETCH v.vehicleType
            WHERE b.passenger.passengerId = :passengerId
            ORDER BY b.bookingDate DESC
            """)
    List<Booking> findByPassengerIdWithDetails(@Param("passengerId") Integer passengerId);

    @Query("""
            SELECT b FROM Booking b
            JOIN FETCH b.trip t
            JOIN FETCH t.route r
            JOIN FETCH r.origin
            JOIN FETCH r.destination
            JOIN FETCH t.vehicle v
            JOIN FETCH v.vehicleType
            WHERE b.bookingId = :bookingId
              AND b.passenger.passengerId = :passengerId
            """)
    Optional<Booking> findByIdAndPassengerIdWithDetails(
            @Param("bookingId") Integer bookingId,
            @Param("passengerId") Integer passengerId);

    boolean existsByBookingCode(String bookingCode);
}

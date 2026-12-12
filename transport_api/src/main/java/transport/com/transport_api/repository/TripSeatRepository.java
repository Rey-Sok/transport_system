package transport.com.transport_api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import transport.com.transport_api.entity.Trip;

import java.util.List;

public interface TripSeatRepository extends JpaRepository<Trip.TripSeat, Integer> {

    @Query("""
            SELECT ts FROM TripSeat ts
            JOIN FETCH ts.seat s
            WHERE ts.trip.tripId = :tripId
            ORDER BY s.seatRow ASC, s.seatColumn ASC
            """)
    List<Trip.TripSeat> findByTripIdWithSeat(@Param("tripId") Integer tripId);

    @Query("""
            SELECT ts FROM TripSeat ts
            JOIN FETCH ts.seat s
            WHERE ts.trip.tripId = :tripId
              AND ts.tripSeatId IN :tripSeatIds
            """)
    List<Trip.TripSeat> findByTripIdAndSeatIds(
            @Param("tripId") Integer tripId,
            @Param("tripSeatIds") List<Integer> tripSeatIds);
}

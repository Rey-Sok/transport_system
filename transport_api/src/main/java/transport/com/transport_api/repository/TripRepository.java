package transport.com.transport_api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import transport.com.transport_api.entity.Trip;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.Optional;

public interface TripRepository extends JpaRepository<Trip, Integer> {

    @Query("""
            SELECT t FROM Trip t
            JOIN FETCH t.route r
            JOIN FETCH r.origin
            JOIN FETCH r.destination
            JOIN FETCH t.vehicle v
            JOIN FETCH v.vehicleType
            WHERE t.status = 'scheduled'
              AND (:originId IS NULL OR r.origin.locationId = :originId)
              AND (:destinationId IS NULL OR r.destination.locationId = :destinationId)
              AND (:startOfDay IS NULL OR t.departureDatetime >= :startOfDay)
              AND (:endOfDay IS NULL OR t.departureDatetime < :endOfDay)
              AND (:vehicleClass IS NULL OR LOWER(v.vehicleClass) = LOWER(:vehicleClass))
            ORDER BY t.departureDatetime ASC
            """)
    List<Trip> searchScheduledTrips(
            @Param("originId") Integer originId,
            @Param("destinationId") Integer destinationId,
            @Param("startOfDay") OffsetDateTime startOfDay,
            @Param("endOfDay") OffsetDateTime endOfDay,
            @Param("vehicleClass") String vehicleClass);

    @Query("""
            SELECT t FROM Trip t
            JOIN FETCH t.route r
            JOIN FETCH r.origin
            JOIN FETCH r.destination
            JOIN FETCH t.vehicle v
            JOIN FETCH v.vehicleType
            WHERE t.tripId = :tripId
            """)
    Optional<Trip> findDetailById(@Param("tripId") Integer tripId);
}

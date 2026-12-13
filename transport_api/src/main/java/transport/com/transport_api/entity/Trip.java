package transport.com.transport_api.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.annotations.Generated;
import org.hibernate.generator.EventType;
import org.hibernate.type.SqlTypes;
import java.io.Serializable;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;

@Entity
@Table(name = "trip", indexes = {
        @Index(name = "idx_trip_search", columnList = "route_id, departure_datetime"),
        @Index(name = "idx_trip_driver", columnList = "driver_id"),
        @Index(name = "idx_trip_vehicle", columnList = "vehicle_id")
})
@Getter @Setter @NoArgsConstructor
public class Trip {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "trip_id")
    private Integer tripId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "route_id", nullable = false)
    private Route route;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "vehicle_id", nullable = false)
    private Vehicle vehicle;

    // Driver's primary key is staff_id
    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "driver_id", nullable = false)
    private Staff.Driver driver;

    @Column(name = "departure_datetime", nullable = false)
    private OffsetDateTime departureDatetime;

    @Column(name = "arrival_datetime", nullable = false)
    private OffsetDateTime arrivalDatetime;

    @Column(name = "ticket_price", nullable = false, precision = 10, scale = 2)
    private BigDecimal ticketPrice;

    @Column(name = "discount_percent", nullable = false, precision = 5, scale = 2)
    private BigDecimal discountPercent = BigDecimal.ZERO;

    // Generated column in the database: read-only for JPA
    @Generated(event = {EventType.INSERT, EventType.UPDATE})
    @Column(name = "final_price", insertable = false, updatable = false, precision = 10, scale = 2)
    private BigDecimal finalPrice;

    @Column(nullable = false, length = 15)
    private String status = "scheduled";

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private OffsetDateTime createdAt;

    // ======================= TripSeat =======================
    @Entity(name = "TripSeat")
    @Table(name = "trip_seat",
           uniqueConstraints = @UniqueConstraint(columnNames = {"trip_id", "seat_id"}),
           indexes = @Index(name = "idx_trip_seat_status", columnList = "trip_id, status"))
    @Getter @Setter @NoArgsConstructor
    public static class TripSeat {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "trip_seat_id")
        private Integer tripSeatId;

        @ManyToOne(fetch = FetchType.LAZY, optional = false)
        @JoinColumn(name = "trip_id", nullable = false)
        private Trip trip;

        @ManyToOne(fetch = FetchType.LAZY, optional = false)
        @JoinColumn(name = "seat_id", nullable = false)
        private Vehicle.Seat seat;

        @Column(nullable = false, length = 10)
        private String status = "available";

        @ManyToOne(fetch = FetchType.LAZY)
        @JoinColumn(name = "held_by_passenger_id")
        private Passenger heldByPassenger;

        @Column(name = "hold_expires_at")
        private OffsetDateTime holdExpiresAt;
    }
}

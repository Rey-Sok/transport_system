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
@Table(name = "booking", indexes = {
        @Index(name = "idx_booking_passenger", columnList = "passenger_id"),
        @Index(name = "idx_booking_trip", columnList = "trip_id"),
        @Index(name = "idx_booking_status", columnList = "booking_status")
})
@Getter @Setter @NoArgsConstructor
public class Booking {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "booking_id")
    private Integer bookingId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "passenger_id")
    private Passenger passenger;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "staff_id")
    private Staff staff;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "trip_id", nullable = false)
    private Trip trip;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "boarding_stop_id")
    private Route.RouteStop boardingStop;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "dropoff_stop_id")
    private Route.RouteStop dropoffStop;

    @Column(name = "passenger_name", length = 100)
    private String passengerName;

    @Column(name = "passenger_phone", length = 20)
    private String passengerPhone;

    @Column(name = "booking_code", nullable = false, unique = true, length = 20)
    private String bookingCode;

    @Column(name = "qr_code")
    private String qrCode;

    @Column(name = "total_amount", nullable = false, precision = 10, scale = 2)
    private BigDecimal totalAmount;

    @Column(name = "booking_status", nullable = false, length = 15)
    private String bookingStatus = "pending";

    @CreationTimestamp
    @Column(name = "booking_date", nullable = false, updatable = false)
    private OffsetDateTime bookingDate;

    @Column(name = "expires_at")
    private OffsetDateTime expiresAt;

    @Column(name = "cancelled_at")
    private OffsetDateTime cancelledAt;

    @Column(name = "cancel_reason")
    private String cancelReason;

    // ======================= BookingSeat =======================
    @Entity(name = "BookingSeat")
    @Table(name = "booking_seat",
           indexes = @Index(name = "idx_booking_seat_booking", columnList = "booking_id"))
    @Getter @Setter @NoArgsConstructor
    public static class BookingSeat {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "booking_seat_id")
        private Integer bookingSeatId;

        @ManyToOne(fetch = FetchType.LAZY, optional = false)
        @JoinColumn(name = "booking_id", nullable = false)
        private Booking booking;

        @ManyToOne(fetch = FetchType.LAZY, optional = false)
        @JoinColumn(name = "trip_seat_id", nullable = false)
        private Trip.TripSeat tripSeat;

        @Column(nullable = false, precision = 10, scale = 2)
        private BigDecimal price;

        @Column(name = "is_active", nullable = false)
        private Boolean isActive = true;
    }

    // ======================= Rating =======================
    @Entity(name = "Rating")
    @Table(name = "rating")
    @Getter @Setter @NoArgsConstructor
    public static class Rating {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "rating_id")
        private Integer ratingId;

        @OneToOne(fetch = FetchType.LAZY, optional = false)
        @JoinColumn(name = "booking_id", nullable = false, unique = true)
        private Booking booking;

        @ManyToOne(fetch = FetchType.LAZY, optional = false)
        @JoinColumn(name = "passenger_id", nullable = false)
        private Passenger passenger;

        @Column(name = "vehicle_rating", nullable = false)
        private Short vehicleRating;

        @Column(name = "driver_rating", nullable = false)
        private Short driverRating;

        @Column(name = "service_rating", nullable = false)
        private Short serviceRating;

        @Column(columnDefinition = "text")
        private String comment;

        @CreationTimestamp
        @Column(name = "created_at", nullable = false, updatable = false)
        private OffsetDateTime createdAt;
    }
}

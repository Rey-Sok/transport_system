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
@Table(name = "route",
       uniqueConstraints = @UniqueConstraint(columnNames = {"origin_id", "destination_id"}))
@Getter @Setter @NoArgsConstructor
public class Route {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "route_id")
    private Integer routeId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "origin_id", nullable = false)
    private Location origin;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "destination_id", nullable = false)
    private Location destination;

    @Column(name = "distance_km", nullable = false, precision = 7, scale = 2)
    private BigDecimal distanceKm;

    // PostgreSQL "interval" <-> java.time.Duration
    @JdbcTypeCode(SqlTypes.INTERVAL_SECOND)
    @Column(name = "estimated_duration", nullable = false, columnDefinition = "interval")
    private Duration estimatedDuration;

    @Column(nullable = false, length = 10)
    private String status = "active";

    // ======================= Location =======================
    @Entity(name = "Location")
    @Table(name = "location")
    @Getter @Setter @NoArgsConstructor
    public static class Location {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "location_id")
        private Integer locationId;

        @Column(nullable = false, unique = true, length = 100)
        private String name;

        @Column(name = "name_km", length = 100)
        private String nameKm;

        @Column(precision = 10, scale = 7)
        private BigDecimal latitude;

        @Column(precision = 10, scale = 7)
        private BigDecimal longitude;
    }

    // ======================= RouteStop =======================
    @Entity(name = "RouteStop")
    @Table(name = "route_stop",
           uniqueConstraints = @UniqueConstraint(columnNames = {"route_id", "stop_order"}))
    @Getter @Setter @NoArgsConstructor
    public static class RouteStop {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "stop_id")
        private Integer stopId;

        @ManyToOne(fetch = FetchType.LAZY, optional = false)
        @JoinColumn(name = "route_id", nullable = false)
        private Route route;

        @Column(name = "stop_name", nullable = false, length = 100)
        private String stopName;

        @Column(name = "stop_order", nullable = false)
        private Integer stopOrder;

        @JdbcTypeCode(SqlTypes.INTERVAL_SECOND)
        @Column(name = "arrival_offset", nullable = false, columnDefinition = "interval")
        private Duration arrivalOffset = Duration.ZERO;

        private String address;

        @Column(precision = 10, scale = 7)
        private BigDecimal latitude;

        @Column(precision = 10, scale = 7)
        private BigDecimal longitude;

        @Column(name = "google_place_id", length = 150)
        private String googlePlaceId;
    }
}

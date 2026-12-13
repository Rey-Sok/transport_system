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
@Table(name = "vehicle", indexes = @Index(name = "idx_vehicle_type", columnList = "vehicle_type_id"))
@Getter @Setter @NoArgsConstructor
public class Vehicle {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "vehicle_id")
    private Integer vehicleId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "vehicle_type_id", nullable = false)
    private VehicleType vehicleType;

    @Column(name = "license_plate", nullable = false, unique = true, length = 20)
    private String licensePlate;

    @Column(name = "vehicle_class", nullable = false, length = 10)
    private String vehicleClass = "normal";

    @Column(name = "seat_capacity", nullable = false)
    private Integer seatCapacity;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(nullable = false, columnDefinition = "jsonb")
    private List<String> facilities = new ArrayList<>();

    private String image;

    @Column(nullable = false, length = 15)
    private String status = "available";

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private OffsetDateTime createdAt;

    // ======================= VehicleType =======================
    @Entity(name = "VehicleType")
    @Table(name = "vehicle_type")
    @Getter @Setter @NoArgsConstructor
    public static class VehicleType {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "vehicle_type_id")
        private Integer vehicleTypeId;

        @Column(name = "type_name", nullable = false, unique = true, length = 50)
        private String typeName;

        private String description;
    }

    // ======================= Seat =======================
    @Entity(name = "Seat")
    @Table(name = "seat", uniqueConstraints = {
            @UniqueConstraint(columnNames = {"vehicle_id", "seat_number"}),
            @UniqueConstraint(columnNames = {"vehicle_id", "seat_row", "seat_column"})
    })
    @Getter @Setter @NoArgsConstructor
    public static class Seat {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "seat_id")
        private Integer seatId;

        @ManyToOne(fetch = FetchType.LAZY, optional = false)
        @JoinColumn(name = "vehicle_id", nullable = false)
        private Vehicle vehicle;

        @Column(name = "seat_number", nullable = false, length = 10)
        private String seatNumber;

        @Column(name = "seat_row", nullable = false)
        private Integer seatRow;

        @Column(name = "seat_column", nullable = false)
        private Integer seatColumn;
    }
}

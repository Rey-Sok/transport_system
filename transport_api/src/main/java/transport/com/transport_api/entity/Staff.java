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
@Table(name = "staff", indexes = @Index(name = "idx_staff_role", columnList = "role_id"))
@Getter @Setter @NoArgsConstructor
public class Staff {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "staff_id")
    private Integer staffId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "role_id", nullable = false)
    private Role role;

    @Column(name = "first_name", nullable = false, length = 50)
    private String firstName;

    @Column(name = "last_name", nullable = false, length = 50)
    private String lastName;

    @Column(nullable = false, unique = true, columnDefinition = "citext")
    private String email;

    @Column(name = "password_hash", nullable = false)
    private String passwordHash;

    @Column(name = "phone_number", length = 20)
    private String phoneNumber;

    @Column(nullable = false, length = 10)
    private String status = "active";

    @Column(name = "last_login_at")
    private OffsetDateTime lastLoginAt;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private OffsetDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private OffsetDateTime updatedAt;

    // ======================= Driver (shares PK with Staff) =======================
    @Entity(name = "Driver")
    @Table(name = "driver")
    @Getter @Setter @NoArgsConstructor
    public static class Driver {

        @Id
        @Column(name = "staff_id")
        private Integer staffId;

        @OneToOne(fetch = FetchType.LAZY, optional = false)
        @MapsId
        @JoinColumn(name = "staff_id")
        private Staff staff;

        @Column(name = "license_number", nullable = false, unique = true, length = 50)
        private String licenseNumber;

        @Column(name = "license_expiry", nullable = false)
        private LocalDate licenseExpiry;

        @Column(nullable = false, length = 15)
        private String status = "available";

        @Column(name = "rating_avg", precision = 3, scale = 2)
        private BigDecimal ratingAvg;
    }

    // ======================= AuditLog =======================
    @Entity(name = "AuditLog")
    @Table(name = "audit_log",
           indexes = @Index(name = "idx_audit_entity", columnList = "entity, entity_id"))
    @Getter @Setter @NoArgsConstructor
    public static class AuditLog {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "audit_id")
        private Long auditId;

        @ManyToOne(fetch = FetchType.LAZY)
        @JoinColumn(name = "staff_id")
        private Staff staff;

        @Column(nullable = false, length = 50)
        private String action;

        @Column(nullable = false, length = 50)
        private String entity;

        @Column(name = "entity_id", length = 50)
        private String entityId;

        @JdbcTypeCode(SqlTypes.JSON)
        @Column(columnDefinition = "jsonb")
        private Map<String, Object> details;

        @CreationTimestamp
        @Column(name = "created_at", nullable = false, updatable = false)
        private OffsetDateTime createdAt;
    }
}

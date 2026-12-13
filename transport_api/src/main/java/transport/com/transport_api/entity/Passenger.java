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
@Table(name = "passenger",
       uniqueConstraints = @UniqueConstraint(columnNames = {"auth_provider", "auth_provider_id"}))
@Getter @Setter @NoArgsConstructor
public class Passenger {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "passenger_id")
    private Integer passengerId;

    @Column(name = "first_name", nullable = false, length = 50)
    private String firstName;

    @Column(name = "last_name", nullable = false, length = 50)
    private String lastName;

    @Column(length = 10)
    private String gender;

    @Column(length = 50)
    private String nationality;

    @Column(nullable = false, unique = true, columnDefinition = "citext")
    private String email;

    @Column(name = "password_hash")
    private String passwordHash;

    @Column(name = "phone_number", length = 20)
    private String phoneNumber;

    @Column(name = "auth_provider", nullable = false, length = 20)
    private String authProvider = "local";

    @Column(name = "auth_provider_id", length = 100)
    private String authProviderId;

    @Column(name = "profile_image")
    private String profileImage;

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

    // ======================= DeviceToken =======================
    @Entity(name = "DeviceToken")
    @Table(name = "device_token")
    @Getter @Setter @NoArgsConstructor
    public static class DeviceToken {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "device_token_id")
        private Integer deviceTokenId;

        @ManyToOne(fetch = FetchType.LAZY, optional = false)
        @JoinColumn(name = "passenger_id", nullable = false)
        private Passenger passenger;

        @Column(nullable = false, unique = true)
        private String token;

        @Column(nullable = false, length = 10)
        private String platform;

        @CreationTimestamp
        @Column(name = "created_at", nullable = false, updatable = false)
        private OffsetDateTime createdAt;
    }
}

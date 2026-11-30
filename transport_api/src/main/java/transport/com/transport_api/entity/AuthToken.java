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

/** Holder class: groups the token entities. Use as AuthToken.RefreshToken, etc. */
public final class AuthToken {

    private AuthToken() {}

    // ======================= PasswordResetToken =======================
    @Entity(name = "PasswordResetToken")
    @Table(name = "password_reset_token")
    @Getter @Setter @NoArgsConstructor
    public static class PasswordResetToken {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "token_id")
        private Long tokenId;

        @ManyToOne(fetch = FetchType.LAZY)
        @JoinColumn(name = "passenger_id")
        private Passenger passenger;

        @ManyToOne(fetch = FetchType.LAZY)
        @JoinColumn(name = "staff_id")
        private Staff staff;

        @Column(name = "token_hash", nullable = false, unique = true)
        private String tokenHash;

        @Column(name = "expires_at", nullable = false)
        private OffsetDateTime expiresAt;

        @Column(name = "used_at")
        private OffsetDateTime usedAt;

        @CreationTimestamp
        @Column(name = "created_at", nullable = false, updatable = false)
        private OffsetDateTime createdAt;
    }

    // ======================= RefreshToken =======================
    @Entity(name = "RefreshToken")
    @Table(name = "refresh_token")
    @Getter @Setter @NoArgsConstructor
    public static class RefreshToken {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "token_id")
        private Long tokenId;

        @ManyToOne(fetch = FetchType.LAZY)
        @JoinColumn(name = "passenger_id")
        private Passenger passenger;

        @ManyToOne(fetch = FetchType.LAZY)
        @JoinColumn(name = "staff_id")
        private Staff staff;

        @Column(name = "token_hash", nullable = false, unique = true)
        private String tokenHash;

        @Column(name = "expires_at", nullable = false)
        private OffsetDateTime expiresAt;

        @Column(name = "revoked_at")
        private OffsetDateTime revokedAt;

        @CreationTimestamp
        @Column(name = "created_at", nullable = false, updatable = false)
        private OffsetDateTime createdAt;
    }
}

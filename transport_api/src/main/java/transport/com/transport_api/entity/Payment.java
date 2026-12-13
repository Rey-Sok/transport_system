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
@Table(name = "payment", indexes = {
        @Index(name = "idx_payment_booking", columnList = "booking_id"),
        @Index(name = "idx_payment_status", columnList = "payment_status")
})
@Getter @Setter @NoArgsConstructor
public class Payment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "payment_id")
    private Integer paymentId;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "booking_id", nullable = false)
    private Booking booking;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "payment_method_id", nullable = false)
    private PaymentMethod paymentMethod;

    @Column(nullable = false, precision = 10, scale = 2)
    private BigDecimal amount;

    @Column(nullable = false, length = 3, columnDefinition = "char(3)")
    private String currency = "USD";

    @Column(name = "payment_status", nullable = false, length = 20)
    private String paymentStatus = "pending";

    @Column(name = "transaction_ref", unique = true, length = 100)
    private String transactionRef;

    @Column(name = "paid_at")
    private OffsetDateTime paidAt;

    @Column(name = "refund_amount", nullable = false, precision = 10, scale = 2)
    private BigDecimal refundAmount = BigDecimal.ZERO;

    @Column(name = "refunded_at")
    private OffsetDateTime refundedAt;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private OffsetDateTime createdAt;

    // ======================= PaymentMethod =======================
    @Entity(name = "PaymentMethod")
    @Table(name = "payment_method")
    @Getter @Setter @NoArgsConstructor
    public static class PaymentMethod {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "payment_method_id")
        private Integer paymentMethodId;

        @Column(nullable = false, unique = true, length = 30)
        private String code;

        @Column(nullable = false, length = 50)
        private String name;

        @Column(name = "is_active", nullable = false)
        private Boolean isActive = true;
    }

    // ======================= Invoice =======================
    @Entity(name = "Invoice")
    @Table(name = "invoice")
    @Getter @Setter @NoArgsConstructor
    public static class Invoice {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "invoice_id")
        private Integer invoiceId;

        @OneToOne(fetch = FetchType.LAZY, optional = false)
        @JoinColumn(name = "payment_id", nullable = false, unique = true)
        private Payment payment;

        @Column(name = "invoice_number", nullable = false, unique = true, length = 30)
        private String invoiceNumber;

        @CreationTimestamp
        @Column(name = "issued_date", nullable = false, updatable = false)
        private OffsetDateTime issuedDate;

        @Column(name = "invoice_file")
        private String invoiceFile;
    }
}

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
@Table(name = "notification", indexes = {
        @Index(name = "idx_notification_passenger", columnList = "passenger_id, is_read"),
        @Index(name = "idx_notification_staff", columnList = "staff_id, is_read")
})
@Getter @Setter @NoArgsConstructor
public class Notification {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "notification_id")
    private Integer notificationId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "template_id")
    private NotificationTemplate template;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "passenger_id")
    private Passenger passenger;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "staff_id")
    private Staff staff;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "booking_id")
    private Booking booking;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "trip_id")
    private Trip trip;

    @Column(nullable = false, length = 150)
    private String title;

    @Column(nullable = false, columnDefinition = "text")
    private String message;

    @Column(name = "is_read", nullable = false)
    private Boolean isRead = false;

    @CreationTimestamp
    @Column(name = "sent_at", nullable = false, updatable = false)
    private OffsetDateTime sentAt;

    // ======================= NotificationTemplate =======================
    @Entity(name = "NotificationTemplate")
    @Table(name = "notification_template")
    @Getter @Setter @NoArgsConstructor
    public static class NotificationTemplate {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "template_id")
        private Integer templateId;

        @Column(nullable = false, length = 100)
        private String name;

        @Column(nullable = false, unique = true, length = 30)
        private String type;

        @Column(name = "content_template", nullable = false, columnDefinition = "text")
        private String contentTemplate;
    }
}

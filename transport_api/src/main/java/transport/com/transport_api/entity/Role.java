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
@Table(name = "role")
@Getter @Setter @NoArgsConstructor
public class Role {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "role_id")
    private Integer roleId;

    @Column(name = "role_name", nullable = false, unique = true, length = 50)
    private String roleName;

    private String description;

    // ======================= Permission =======================
    @Entity(name = "Permission")
    @Table(name = "permission",
           uniqueConstraints = @UniqueConstraint(columnNames = {"module", "action"}))
    @Getter @Setter @NoArgsConstructor
    public static class Permission {

        @Id
        @GeneratedValue(strategy = GenerationType.IDENTITY)
        @Column(name = "permission_id")
        private Integer permissionId;

        @Column(name = "permission_name", nullable = false, unique = true, length = 100)
        private String permissionName;

        @Column(nullable = false, length = 50)
        private String module;

        @Column(nullable = false, length = 20)
        private String action;
    }

    // ======================= RolePermission (composite key) =======================
    @Embeddable
    @Getter @Setter @NoArgsConstructor @AllArgsConstructor @EqualsAndHashCode
    public static class RolePermissionId implements Serializable {

        @Column(name = "role_id")
        private Integer roleId;

        @Column(name = "permission_id")
        private Integer permissionId;
    }

    @Entity(name = "RolePermission")
    @Table(name = "role_permission")
    @Getter @Setter @NoArgsConstructor
    public static class RolePermission {

        @EmbeddedId
        private RolePermissionId id = new RolePermissionId();

        @MapsId("roleId")
        @ManyToOne(fetch = FetchType.LAZY, optional = false)
        @JoinColumn(name = "role_id")
        private Role role;

        @MapsId("permissionId")
        @ManyToOne(fetch = FetchType.LAZY, optional = false)
        @JoinColumn(name = "permission_id")
        private Permission permission;
    }
}

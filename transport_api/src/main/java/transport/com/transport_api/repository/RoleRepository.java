package transport.com.transport_api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import transport.com.transport_api.entity.Role;

import java.util.Optional;

public interface RoleRepository extends JpaRepository<Role, Integer> {

    Optional<Role> findByRoleName(String roleName);
}

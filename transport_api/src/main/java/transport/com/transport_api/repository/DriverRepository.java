package transport.com.transport_api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import transport.com.transport_api.entity.Staff;

public interface DriverRepository extends JpaRepository<Staff.Driver, Integer> {
}

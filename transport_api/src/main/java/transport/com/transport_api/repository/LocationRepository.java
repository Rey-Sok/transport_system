package transport.com.transport_api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import transport.com.transport_api.entity.Route;

import java.util.List;

public interface LocationRepository extends JpaRepository<Route.Location, Integer> {
    List<Route.Location> findAllByOrderByNameAsc();
}

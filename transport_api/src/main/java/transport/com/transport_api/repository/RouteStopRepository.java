package transport.com.transport_api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import transport.com.transport_api.entity.Route;

import java.util.List;

public interface RouteStopRepository extends JpaRepository<Route.RouteStop, Integer> {
    List<Route.RouteStop> findByRoute_RouteIdOrderByStopOrderAsc(Integer routeId);
}

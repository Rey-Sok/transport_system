package transport.com.transport_api.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import transport.com.transport_api.entity.AuthToken;

import java.util.Optional;

public interface RefreshTokenRepository extends JpaRepository<AuthToken.RefreshToken, Long> {

    Optional<AuthToken.RefreshToken> findByTokenHash(String tokenHash);
}

package transport.com.transport_api.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;

@Service
public class JwtService {

    @Value("${jwt.secret}")
    private String secret;

    @Value("${jwt.expiration}")
    private long expiration;

    public long getExpirationMs() {
        return expiration;
    }

    private SecretKey key() {
        return Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
    }

    // បង្កើត token ដែលមាន type, id, role
    public String generateToken(String email, String type, Integer id, String role) {
        Date now = new Date();
        return Jwts.builder()
                .subject(email)                                  // sub
                .claim("type", type)                             // PASSENGER ឬ STAFF
                .claim("id", id)                                 // passengerId ឬ staffId
                .claim("role", role)                             // PASSENGER, ADMIN, DRIVER
                .issuedAt(now)                                   // iat
                .expiration(new Date(now.getTime() + expiration)) // exp
                .signWith(key())                                 // ចុះហត្ថលេខា
                .compact();
    }

    // អាន claims ពី token (ក៏ពិនិត្យ signature និង exp ដែរ)
    public Claims parse(String token) {
        return Jwts.parser()
                .verifyWith(key())
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public String extractEmail(String token) {
        return parse(token).getSubject();
    }

    public boolean isValid(String token) {
        try {
            parse(token);
            return true;
        } catch (JwtException | IllegalArgumentException e) {
            return false;
        }
    }
}
package transport.com.transport_api.security;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import jakarta.servlet.FilterChain;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.test.util.ReflectionTestUtils;

import java.nio.charset.StandardCharsets;
import java.util.Date;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;

class JwtAuthFilterTests {

    private static final String TEST_SECRET = "test-signing-key-that-is-at-least-32-bytes-long";

    private JwtService jwtService;
    private JwtAuthFilter filter;

    @BeforeEach
    void setUp() {
        jwtService = new JwtService();
        ReflectionTestUtils.setField(jwtService, "secret", TEST_SECRET);
        ReflectionTestUtils.setField(jwtService, "expiration", 60000L);
        filter = new JwtAuthFilter(jwtService);
    }

    @AfterEach
    void clearContext() {
        SecurityContextHolder.clearContext();
    }

    @Test
    void authenticatesTokenGeneratedByJwtService() throws Exception {
        String token = jwtService.generateToken("admin@example.test", "STAFF", 1, "ADMIN");

        filterRequest(token);

        var authentication = SecurityContextHolder.getContext().getAuthentication();
        assertNotNull(authentication);
        assertEquals("STAFF:admin@example.test", authentication.getName());
        assertEquals(1, authentication.getDetails());
        assertEquals("ROLE_ADMIN", authentication.getAuthorities().iterator().next().getAuthority());
    }

    @Test
    void rejectsNonIntegerAndOutOfRangeIds() throws Exception {
        for (Object id : new Object[] { "1", 1.5, 2147483648L }) {
            String token = Jwts.builder()
                    .subject("admin@example.test")
                    .claim("type", "STAFF")
                    .claim("role", "ADMIN")
                    .claim("id", id)
                    .expiration(new Date(System.currentTimeMillis() + 60000))
                    .signWith(Keys.hmacShaKeyFor(TEST_SECRET.getBytes(StandardCharsets.UTF_8)))
                    .compact();

            filterRequest(token);
            assertNull(SecurityContextHolder.getContext().getAuthentication());
        }
    }

    @Test
    void rejectsInvalidToken() throws Exception {
        filterRequest("invalid-token");

        assertNull(SecurityContextHolder.getContext().getAuthentication());
    }

    private void filterRequest(String token) throws Exception {
        var request = new MockHttpServletRequest();
        request.addHeader("Authorization", "Bearer " + token);
        var response = new MockHttpServletResponse();
        FilterChain chain = mock(FilterChain.class);

        filter.doFilter(request, response, chain);

        verify(chain).doFilter(request, response);
    }
}

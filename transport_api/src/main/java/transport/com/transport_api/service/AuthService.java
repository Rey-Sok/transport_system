package transport.com.transport_api.service;

import com.google.api.client.googleapis.auth.oauth2.GoogleIdToken;
import com.google.api.client.googleapis.auth.oauth2.GoogleIdTokenVerifier;
import com.google.api.client.http.javanet.NetHttpTransport;
import com.google.api.client.json.gson.GsonFactory;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import transport.com.transport_api.dto.AuthTokens;
import transport.com.transport_api.entity.AuthToken;
import transport.com.transport_api.entity.Passenger;
import transport.com.transport_api.entity.Role;
import transport.com.transport_api.entity.Staff;
import transport.com.transport_api.exception.DuplicateResourceException;
import transport.com.transport_api.repository.DriverRepository;
import transport.com.transport_api.repository.PassengerRepository;
import transport.com.transport_api.repository.RefreshTokenRepository;
import transport.com.transport_api.repository.RoleRepository;
import transport.com.transport_api.repository.StaffRepository;
import transport.com.transport_api.security.JwtService;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.Duration;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.Base64;
import java.util.List;
import java.util.Locale;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class AuthService {

    private static final Set<String> STAFF_ROLES = Set.of("ADMIN", "STAFF", "DRIVER");
    private static final String PASSENGER = "PASSENGER";

    private final PassengerRepository passengerRepository;
    private final StaffRepository staffRepository;
    private final RoleRepository roleRepository;
    private final DriverRepository driverRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    @Value("${jwt.refresh-expiration}")
    private long refreshExpirationMs;

    @Value("${google.client-id:}")
    private String googleClientId;

    private final SecureRandom secureRandom = new SecureRandom();

    @Transactional
    public AuthTokens registerPassenger(String firstName, String lastName,
                                        String email, String rawPassword) {
        if (passengerRepository.existsByEmail(email)) {
            throw new DuplicateResourceException("Email already exists");
        }

        Passenger passenger = new Passenger();
        passenger.setFirstName(firstName);
        passenger.setLastName(lastName);
        passenger.setEmail(email);
        passenger.setPasswordHash(passwordEncoder.encode(rawPassword));
        passenger.setAuthProvider("local");
        passenger.setLastLoginAt(OffsetDateTime.now());
        passenger = passengerRepository.save(passenger);

        return issuePassengerTokens(passenger);
    }

    @Transactional
    public AuthTokens loginPassenger(String email, String rawPassword) {
        Passenger passenger = passengerRepository.findByEmail(email)
                .orElseThrow(() -> new BadCredentialsException("Invalid email or password"));

        if (passenger.getPasswordHash() == null
                || !passwordEncoder.matches(rawPassword, passenger.getPasswordHash())) {
            throw new BadCredentialsException("Invalid email or password");
        }
        if (!"active".equals(passenger.getStatus())) {
            throw new BadCredentialsException("Account is not active");
        }

        passenger.setLastLoginAt(OffsetDateTime.now());
        return issuePassengerTokens(passenger);
    }

    @Transactional
    public AuthTokens loginWithGoogle(String idToken) {
        GoogleIdToken.Payload profile = verifyGoogleIdToken(idToken);
        String subject = profile.getSubject();
        String email = profile.getEmail();
        if (subject == null || subject.isBlank() || email == null || email.isBlank()) {
            throw new BadCredentialsException("Invalid Google token");
        }
        if (!Boolean.TRUE.equals(profile.getEmailVerified())) {
            throw new BadCredentialsException("Google email is not verified");
        }

        Passenger passenger = passengerRepository
                .findByAuthProviderAndAuthProviderId("google", subject)
                .orElseGet(() -> passengerRepository.findByEmail(email).orElse(null));

        if (passenger == null) {
            passenger = new Passenger();
            passenger.setEmail(email);
            passenger.setFirstName(clip(firstNonBlank(claim(profile, "given_name"), claim(profile, "name")), "Google"));
            passenger.setLastName(clip(claim(profile, "family_name"), "User"));
            passenger.setAuthProvider("google");
            passenger.setAuthProviderId(subject);
            passenger.setProfileImage(claim(profile, "picture"));
        } else if ("google".equals(passenger.getAuthProvider())) {
            passenger.setAuthProviderId(subject);
            if (passenger.getProfileImage() == null) {
                passenger.setProfileImage(claim(profile, "picture"));
            }
        } else {
            throw new DuplicateResourceException("Email is already registered with a password");
        }

        if (!"active".equals(passenger.getStatus())) {
            throw new BadCredentialsException("Account is not active");
        }

        passenger.setLastLoginAt(OffsetDateTime.now());
        passenger = passengerRepository.save(passenger);
        return issuePassengerTokens(passenger);
    }

    @Transactional
    public AuthTokens loginStaff(String email, String rawPassword) {
        Staff staff = staffRepository.findByEmail(email)
                .orElseThrow(() -> new BadCredentialsException("Invalid email or password"));

        if (!passwordEncoder.matches(rawPassword, staff.getPasswordHash())) {
            throw new BadCredentialsException("Invalid email or password");
        }
        if (!"active".equals(staff.getStatus())) {
            throw new BadCredentialsException("Account is not active");
        }

        staff.setLastLoginAt(OffsetDateTime.now());
        return issueStaffTokens(staff);
    }

    @Transactional
    public Staff registerStaff(String firstName, String lastName, String email, String rawPassword,
                               String roleName, String phoneNumber,
                               String licenseNumber, LocalDate licenseExpiry) {
        String role = roleName == null ? "" : roleName.trim().toUpperCase(Locale.ROOT);
        if (!STAFF_ROLES.contains(role)) {
            throw new IllegalArgumentException("Role must be ADMIN, STAFF, or DRIVER");
        }
        if ("DRIVER".equals(role) && (licenseNumber == null || licenseNumber.isBlank() || licenseExpiry == null)) {
            throw new IllegalArgumentException("Driver license number and expiry are required");
        }
        if (staffRepository.existsByEmail(email)) {
            throw new DuplicateResourceException("Email already exists");
        }

        Role staffRole = roleRepository.findByRoleName(role)
                .orElseThrow(() -> new IllegalArgumentException("Role " + role + " is not configured"));

        Staff staff = new Staff();
        staff.setRole(staffRole);
        staff.setFirstName(firstName);
        staff.setLastName(lastName);
        staff.setEmail(email);
        staff.setPasswordHash(passwordEncoder.encode(rawPassword));
        staff.setPhoneNumber(phoneNumber);
        staff = staffRepository.save(staff);

        if ("DRIVER".equals(role)) {
            Staff.Driver driver = new Staff.Driver();
            driver.setStaff(staff);
            driver.setLicenseNumber(licenseNumber);
            driver.setLicenseExpiry(licenseExpiry);
            driverRepository.save(driver);
        }
        return staff;
    }

    @Transactional
    public AuthTokens refresh(String rawRefreshToken) {
        AuthToken.RefreshToken stored = activeToken(rawRefreshToken);
        stored.setRevokedAt(OffsetDateTime.now());

        if (stored.getPassenger() != null) {
            return issuePassengerTokens(stored.getPassenger());
        }
        if (stored.getStaff() != null) {
            return issueStaffTokens(stored.getStaff());
        }
        throw new BadCredentialsException("Invalid refresh token");
    }

    @Transactional
    public void logout(String rawRefreshToken) {
        refreshTokenRepository.findByTokenHash(hash(rawRefreshToken)).ifPresent(token -> {
            if (token.getRevokedAt() == null) {
                token.setRevokedAt(OffsetDateTime.now());
            }
        });
    }

    private AuthTokens issuePassengerTokens(Passenger passenger) {
        String accessToken = jwtService.generateToken(
                passenger.getEmail(), PASSENGER, passenger.getPassengerId(), PASSENGER);
        String refreshToken = storeRefreshToken(passenger, null);
        return new AuthTokens(accessToken, refreshToken, "Bearer", jwtService.getExpirationMs() / 1000);
    }

    private AuthTokens issueStaffTokens(Staff staff) {
        String role = staff.getRole().getRoleName();
        String accessToken = jwtService.generateToken(
                staff.getEmail(), "STAFF", staff.getStaffId(), role);
        String refreshToken = storeRefreshToken(null, staff);
        return new AuthTokens(accessToken, refreshToken, "Bearer", jwtService.getExpirationMs() / 1000);
    }

    private String storeRefreshToken(Passenger passenger, Staff staff) {
        String raw = newRefreshToken();
        AuthToken.RefreshToken token = new AuthToken.RefreshToken();
        token.setPassenger(passenger);
        token.setStaff(staff);
        token.setTokenHash(hash(raw));
        token.setExpiresAt(OffsetDateTime.now().plus(Duration.ofMillis(refreshExpirationMs)));
        refreshTokenRepository.save(token);
        return raw;
    }

    private AuthToken.RefreshToken activeToken(String rawRefreshToken) {
        AuthToken.RefreshToken stored = refreshTokenRepository.findByTokenHash(hash(rawRefreshToken))
                .orElseThrow(() -> new BadCredentialsException("Invalid refresh token"));
        if (stored.getRevokedAt() != null || stored.getExpiresAt().isBefore(OffsetDateTime.now())) {
            throw new BadCredentialsException("Invalid refresh token");
        }
        return stored;
    }

    private GoogleIdToken.Payload verifyGoogleIdToken(String idToken) {
        GoogleIdTokenVerifier.Builder builder = new GoogleIdTokenVerifier.Builder(
                new NetHttpTransport(), GsonFactory.getDefaultInstance());
        if (googleClientId != null && !googleClientId.isBlank()) {
            builder.setAudience(List.of(googleClientId));
        }
        try {
            GoogleIdToken token = builder.build().verify(idToken);
            if (token == null) {
                throw new BadCredentialsException("Invalid Google token");
            }
            return token.getPayload();
        } catch (BadCredentialsException ex) {
            throw ex;
        } catch (Exception ex) {
            throw new BadCredentialsException("Invalid Google token");
        }
    }

    private static String claim(GoogleIdToken.Payload payload, String name) {
        Object value = payload.get(name);
        if (value == null) {
            return null;
        }
        String text = value.toString();
        return text.isBlank() ? null : text;
    }

    private static String firstNonBlank(String... values) {
        for (String value : values) {
            if (value != null && !value.isBlank()) {
                return value;
            }
        }
        return null;
    }

    private static String clip(String value, String fallback) {
        if (value == null || value.isBlank()) {
            return fallback;
        }
        return value.length() > 50 ? value.substring(0, 50) : value;
    }

    private String newRefreshToken() {
        byte[] bytes = new byte[32];
        secureRandom.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    private static String hash(String raw) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256")
                    .digest(raw.getBytes(StandardCharsets.UTF_8));
            return Base64.getUrlEncoder().withoutPadding().encodeToString(digest);
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException("SHA-256 is not available", ex);
        }
    }
}

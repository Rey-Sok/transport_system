package transport.com.transport_api.controller;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.web.bind.annotation.*;
import transport.com.transport_api.dto.AuthTokens;
import transport.com.transport_api.response.ApiResponse;
import transport.com.transport_api.service.AuthService;

import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
@Tag(name = "Authentication", description = "Passenger and staff authentication and token management")
public class AuthController {

    private final AuthService authService;

    public record RegisterRequest(
            @NotBlank(message = "First name is required")
            @Size(max = 50, message = "First name must not exceed 50 characters")
            String firstName,

            @NotBlank(message = "Last name is required")
            @Size(max = 50, message = "Last name must not exceed 50 characters")
            String lastName,

            @NotBlank(message = "Email is required")
            @Email(message = "Invalid email format")
            @Size(max = 254, message = "Email must not exceed 254 characters")
            String email,

            @NotBlank(message = "Password is required")
            @Size(min = 8, max = 100, message = "Password must be between 8 and 100 characters")
            String password) {}

    public record LoginRequest(
            @NotBlank(message = "Email is required")
            @Email(message = "Invalid email format")
            String email,

            @NotBlank(message = "Password is required")
            String password) {}

    public record GoogleLoginRequest(
            @NotBlank(message = "Google ID token is required")
            String idToken) {}

    public record RefreshRequest(
            @NotBlank(message = "Refresh token is required")
            String refreshToken) {}

    @PostMapping("/passenger/register")
    @Operation(summary = "Register a passenger")
    public ResponseEntity<ApiResponse<AuthTokens>> registerPassenger(
            @Valid @RequestBody RegisterRequest request) {
        AuthTokens tokens = authService.registerPassenger(
                request.firstName(), request.lastName(), request.email(), request.password());
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.success(tokens));
    }

    @PostMapping("/passenger/login")
    @Operation(summary = "Log in a passenger",
            description = "Copy data.accessToken from the response into Swagger's Authorize dialog to call protected endpoints.")
    public ApiResponse<AuthTokens> loginPassenger(@Valid @RequestBody LoginRequest request) {
        return ApiResponse.success(authService.loginPassenger(request.email(), request.password()));
    }

    @PostMapping("/passenger/google")
    @Operation(summary = "Log in a passenger with Google")
    public ApiResponse<AuthTokens> loginWithGoogle(@Valid @RequestBody GoogleLoginRequest request) {
        return ApiResponse.success(authService.loginWithGoogle(request.idToken()));
    }

    @PostMapping("/staff/login")
    @Operation(summary = "Log in a staff member",
            description = "Copy data.accessToken from the response into Swagger's Authorize dialog to call protected endpoints.")
    public ApiResponse<AuthTokens> loginStaff(@Valid @RequestBody LoginRequest request) {
        return ApiResponse.success(authService.loginStaff(request.email(), request.password()));
    }

    @PostMapping("/refresh")
    @Operation(summary = "Refresh authentication tokens")
    public ApiResponse<AuthTokens> refresh(@Valid @RequestBody RefreshRequest request) {
        return ApiResponse.success(authService.refresh(request.refreshToken()));
    }

    @PostMapping("/logout")
    @Operation(summary = "Log out and revoke a refresh token")
    public ApiResponse<Void> logout(@Valid @RequestBody RefreshRequest request) {
        authService.logout(request.refreshToken());
        return ApiResponse.success(null);
    }

    @GetMapping("/me")
    @Operation(summary = "Get the authenticated user's profile",
            security = @SecurityRequirement(name = "bearerAuth"))
    public ApiResponse<Map<String, Object>> me(Authentication auth) {
        String principal = auth.getName();
        int separator = principal.indexOf(':');
        String type = separator > 0 ? principal.substring(0, separator) : null;
        String email = separator > 0 ? principal.substring(separator + 1) : principal;

        String role = auth.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .map(value -> value.startsWith("ROLE_") ? value.substring(5) : value)
                .findFirst()
                .orElse(null);

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("id", auth.getDetails());
        data.put("email", email);
        data.put("type", type);
        data.put("role", role);
        return ApiResponse.success(data);
    }
}

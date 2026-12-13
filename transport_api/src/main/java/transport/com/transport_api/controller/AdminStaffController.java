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
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import transport.com.transport_api.entity.Staff;
import transport.com.transport_api.response.ApiResponse;
import transport.com.transport_api.service.AuthService;

import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/admin/staff")
@RequiredArgsConstructor
@Tag(name = "Admin - Staff", description = "Admin-only staff management")
@SecurityRequirement(name = "bearerAuth")
public class AdminStaffController {

    private final AuthService authService;

    public record RegisterStaffRequest(
            @NotBlank(message = "First name is required")
            @Size(max = 50) String firstName,

            @NotBlank(message = "Last name is required")
            @Size(max = 50) String lastName,

            @NotBlank(message = "Email is required")
            @Email(message = "Invalid email format")
            @Size(max = 254) String email,

            @NotBlank(message = "Password is required")
            @Size(min = 8, max = 100) String password,

            @NotBlank(message = "Role is required")
            String role,

            @Size(max = 20) String phoneNumber,

            @Size(max = 50) String licenseNumber,

            LocalDate licenseExpiry
    ) {}

    @PostMapping("/register")
    @Operation(summary = "Register a staff member")
    public ResponseEntity<ApiResponse<Map<String, Object>>> register(
            @Valid @RequestBody RegisterStaffRequest request) {
        Staff staff = authService.registerStaff(
                request.firstName(),
                request.lastName(),
                request.email(),
                request.password(),
                request.role(),
                request.phoneNumber(),
                request.licenseNumber(),
                request.licenseExpiry());

        Map<String, Object> data = new LinkedHashMap<>();
        data.put("staffId", staff.getStaffId());
        data.put("email", staff.getEmail());
        data.put("role", staff.getRole().getRoleName());
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.success(data));
    }
}

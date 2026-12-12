
package transport.com.transport_api.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.OffsetDateTime;

public class PassengerRequestResponse {

    // ==========================================
    // CREATE PASSENGER REQUEST
    // ==========================================
    public record CreateRequest(

            @NotBlank(message = "First name is required")
            @Size(max = 50, message = "First name must not exceed 50 characters")
            String firstName,

            @NotBlank(message = "Last name is required")
            @Size(max = 50, message = "Last name must not exceed 50 characters")
            String lastName,

            Gender gender,

            @Size(max = 50, message = "Nationality must not exceed 50 characters")
            String nationality,

            @NotBlank(message = "Email is required")
            @Email(message = "Invalid email format")
            @Size(max = 254, message = "Email must not exceed 254 characters")
            String email,

            @Size(min = 8, max = 100, message = "Password must be between 8 and 100 characters")
            String password,

            @Size(max = 20, message = "Phone number must not exceed 20 characters")
            String phoneNumber

    ) {}

    // ==========================================
    // UPDATE PASSENGER REQUEST
    // ==========================================
    public record UpdateRequest(

            @NotBlank(message = "First name is required")
            @Size(max = 50, message = "First name must not exceed 50 characters")
            String firstName,

            @NotBlank(message = "Last name is required")
            @Size(max = 50, message = "Last name must not exceed 50 characters")
            String lastName,

            Gender gender,

            @Size(max = 50, message = "Nationality must not exceed 50 characters")
            String nationality,

            @NotBlank(message = "Email is required")
            @Email(message = "Invalid email format")
            @Size(max = 254, message = "Email must not exceed 254 characters")
            String email,

            @Size(max = 20, message = "Phone number must not exceed 20 characters")
            String phoneNumber,

            @Size(max = 255, message = "Profile image URL must not exceed 255 characters")
            String profileImage

    ) {}

    // ==========================================
    // PASSENGER RESPONSE
    // ==========================================
    public record PassengerResponse(

            Integer passengerId,

            String firstName,

            String lastName,

            Gender gender,

            String nationality,

            String email,

            String phoneNumber,

            String authProvider,

            String profileImage,

            String status,

            OffsetDateTime lastLoginAt,

            OffsetDateTime createdAt,

            OffsetDateTime updatedAt

    ) {}

    // ==========================================
    // GENDER ENUM
    // ==========================================
    public enum Gender {
        MALE,
        FEMALE,
        OTHER
    }
}

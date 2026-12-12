package transport.com.transport_api.controller;

import jakarta.validation.Valid;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import transport.com.transport_api.service.PassengerService;
import transport.com.transport_api.response.ApiResponse;
import transport.com.transport_api.dto.PassengerRequestResponse.CreateRequest;
import transport.com.transport_api.dto.PassengerRequestResponse.PassengerResponse;
import transport.com.transport_api.dto.PassengerRequestResponse.UpdateRequest;

import java.util.List;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
@Tag(name = "Passengers", description = "Manage passenger records")
@SecurityRequirement(name = "bearerAuth")
public class PassengerController {

    private final PassengerService passengerService;

    // getAll
    @GetMapping("/passengers")
    @Operation(summary = "List passengers")
    public ApiResponse<List<PassengerResponse>> getAll(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(name = "per_page", defaultValue = "10") int perPage
    ) {

        // Validate pagination
        if (page < 1 || perPage < 1) {
            throw new IllegalArgumentException(
                    "Page and per_page must be greater than 0"
            );
        }

        // Spring pagination starts from 0
        Pageable pageable = PageRequest.of(
                page - 1,
                perPage,
                Sort.by(Sort.Direction.DESC, "passengerId")
        );

        // Get passengers from service
        Page<PassengerResponse> result = passengerService.getAll(pageable);

        // Pagination metadata
        ApiResponse.Meta meta = new ApiResponse.Meta(
                page,
                perPage,
                result.getTotalElements(),
                result.getTotalPages()
        );

        return ApiResponse.success(
                result.getContent(),
                meta
        );
    }

    // delete 
    @DeleteMapping("/passengers/{id}")
    @Operation(summary = "Delete a passenger")
    public ResponseEntity<Void> delete(@PathVariable("id") Integer passengerId) {
        passengerService.delete(passengerId);
        return ResponseEntity.noContent().build();
    }

    // create
    @PostMapping("/passengers")
    @Operation(summary = "Create a passenger")
    public ResponseEntity<PassengerResponse> create(@Valid @RequestBody CreateRequest request) {
        PassengerResponse response = passengerService.create(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    // update
    @PutMapping("/passengers/{id}")
    @Operation(summary = "Update a passenger")
    public ResponseEntity<PassengerResponse> update(
            @PathVariable("id") Integer id,
            @Valid @RequestBody UpdateRequest request
    ) {
        PassengerResponse response = passengerService.update(id, request);

        return ResponseEntity.ok(response);
    }

}

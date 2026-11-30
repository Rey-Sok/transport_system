
package transport.com.transport_api.service;

import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import transport.com.transport_api.entity.Passenger;
import transport.com.transport_api.exception.DuplicateResourceException;
import transport.com.transport_api.exception.ResourceNotFoundException;
import transport.com.transport_api.repository.PassengerRepository;
import transport.com.transport_api.dto.PassengerRequestResponse;
import transport.com.transport_api.dto.PassengerRequestResponse.CreateRequest;
import transport.com.transport_api.dto.PassengerRequestResponse.PassengerResponse;
import transport.com.transport_api.dto.PassengerRequestResponse.UpdateRequest;

@Service
@RequiredArgsConstructor
public class PassengerService {

    private final PassengerRepository passengerRepository;

    // getAll
    public Page<PassengerResponse> getAll(Pageable pageable) {

        return passengerRepository.findAll(pageable)
                .map(passenger -> new PassengerResponse(
                        passenger.getPassengerId(),
                        passenger.getFirstName(),
                        passenger.getLastName(),
                        passenger.getGender() == null
                                ? null : PassengerRequestResponse.Gender.valueOf(passenger.getGender()),
                        passenger.getNationality(),
                        passenger.getEmail(),
                        passenger.getPhoneNumber(),
                        passenger.getAuthProvider(),
                        passenger.getProfileImage(),
                        passenger.getStatus(),
                        passenger.getLastLoginAt(),
                        passenger.getCreatedAt(),
                        passenger.getUpdatedAt()
                ));
    }

    // delete
    public void delete(Integer passengerId) {
        if (!passengerRepository.existsById(passengerId)) {
            throw new RuntimeException("Passenger not found");
        }
        passengerRepository.deleteById(passengerId);
    }

    // create 

    // create
    public PassengerResponse create(CreateRequest request) {

        // 1. Check email already exists
        if (passengerRepository.existsByEmail(request.email())) {
            throw new RuntimeException("Email already exists");
        }

        // 2. Create Passenger entity
        Passenger passenger = new Passenger();

        passenger.setFirstName(request.firstName());
        passenger.setLastName(request.lastName());

        passenger.setGender(
                request.gender() == null
                        ? null
                        : request.gender().name()
        );

        passenger.setNationality(request.nationality());
        passenger.setEmail(request.email());
        passenger.setPhoneNumber(request.phoneNumber());

        // 3. Save to database
        Passenger savedPassenger = passengerRepository.save(passenger);

        // 4. Return PassengerResponse
        return new PassengerResponse(
                savedPassenger.getPassengerId(),
                savedPassenger.getFirstName(),
                savedPassenger.getLastName(),
                savedPassenger.getGender() == null
                        ? null
                        : PassengerRequestResponse.Gender.valueOf(savedPassenger.getGender()),
                savedPassenger.getNationality(),
                savedPassenger.getEmail(),
                savedPassenger.getPhoneNumber(),
                savedPassenger.getAuthProvider(),
                savedPassenger.getProfileImage(),
                savedPassenger.getStatus(),
                savedPassenger.getLastLoginAt(),
                savedPassenger.getCreatedAt(),
                savedPassenger.getUpdatedAt()
        );
    }

// update
    public PassengerResponse update(Integer passengerId, UpdateRequest request) {

        // 1. Find passenger
        Passenger passenger = passengerRepository.findById(passengerId)
                .orElseThrow(() ->
                        new ResourceNotFoundException("Passenger not found")
                );

        // 2. Check duplicate email (only if email is provided)
        if (request.email() != null
                && !request.email().isBlank()
                && !request.email().equalsIgnoreCase(passenger.getEmail())
                && passengerRepository.existsByEmail(request.email())) {

            throw new DuplicateResourceException("Email already exists");
        }

        // 3. Update only provided fields

        if (request.firstName() != null && !request.firstName().isBlank()) {
            passenger.setFirstName(request.firstName());
        }

        if (request.lastName() != null && !request.lastName().isBlank()) {
            passenger.setLastName(request.lastName());
        }

        if (request.gender() != null) {
            passenger.setGender(request.gender().name());
        }

        if (request.nationality() != null) {
            passenger.setNationality(request.nationality());
        }

        if (request.email() != null && !request.email().isBlank()) {
            passenger.setEmail(request.email());
        }

        if (request.phoneNumber() != null) {
            passenger.setPhoneNumber(request.phoneNumber());
        }

        if (request.profileImage() != null) {
            passenger.setProfileImage(request.profileImage());
        }

        // 4. Save
        Passenger updatedPassenger = passengerRepository.save(passenger);

        // 5. Return response
        return new PassengerResponse(
                updatedPassenger.getPassengerId(),
                updatedPassenger.getFirstName(),
                updatedPassenger.getLastName(),
                updatedPassenger.getGender() == null
                        ? null
                        : PassengerRequestResponse.Gender.valueOf(updatedPassenger.getGender()),
                updatedPassenger.getNationality(),
                updatedPassenger.getEmail(),
                updatedPassenger.getPhoneNumber(),
                updatedPassenger.getAuthProvider(),
                updatedPassenger.getProfileImage(),
                updatedPassenger.getStatus(),
                updatedPassenger.getLastLoginAt(),
                updatedPassenger.getCreatedAt(),
                updatedPassenger.getUpdatedAt()
        );
    }
}

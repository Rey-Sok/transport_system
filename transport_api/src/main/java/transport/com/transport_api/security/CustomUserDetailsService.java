package transport.com.transport_api.security;

import lombok.RequiredArgsConstructor;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;
import transport.com.transport_api.repository.PassengerRepository;
import transport.com.transport_api.repository.StaffRepository;

@Service
@RequiredArgsConstructor
public class CustomUserDetailsService implements UserDetailsService {

    private final PassengerRepository passengerRepository;
    private final StaffRepository staffRepository;

    @Override
    public UserDetails loadUserByUsername(String email) {
        var passenger = passengerRepository.findByEmail(email);
        if (passenger.isPresent()) {
            var account = passenger.get();
            return User.withUsername(account.getEmail())
                    .password(account.getPasswordHash() == null ? "" : account.getPasswordHash())
                    .roles("PASSENGER")
                    .build();
        }

        var staff = staffRepository.findByEmail(email)
                .orElseThrow(() -> new UsernameNotFoundException("User not found"));
        return User.withUsername(staff.getEmail())
                .password(staff.getPasswordHash())
                .roles(staff.getRole().getRoleName())
                .build();
    }
}

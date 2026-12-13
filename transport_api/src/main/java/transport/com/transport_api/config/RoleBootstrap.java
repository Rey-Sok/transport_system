package transport.com.transport_api.config;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;
import transport.com.transport_api.entity.Role;
import transport.com.transport_api.repository.RoleRepository;
import transport.com.transport_api.repository.StaffRepository;
import transport.com.transport_api.service.AuthService;

import java.util.List;

@Component
@RequiredArgsConstructor
public class RoleBootstrap implements ApplicationRunner {

    private final RoleRepository roleRepository;
    private final StaffRepository staffRepository;
    private final AuthService authService;

    @Value("${app.bootstrap-admin.email:}")
    private String adminEmail;

    @Value("${app.bootstrap-admin.password:}")
    private String adminPassword;

    @Override
    public void run(ApplicationArguments args) {
        for (String roleName : List.of("ADMIN", "STAFF", "DRIVER")) {
            if (roleRepository.findByRoleName(roleName).isEmpty()) {
                Role role = new Role();
                role.setRoleName(roleName);
                roleRepository.save(role);
            }
        }

        if (adminEmail != null && !adminEmail.isBlank()
                && adminPassword != null && !adminPassword.isBlank()
                && !staffRepository.existsByRole_RoleName("ADMIN")) {
            authService.registerStaff(
                    "System", "Admin", adminEmail, adminPassword,
                    "ADMIN", null, null, null);
        }
    }
}

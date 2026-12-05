package com.mednet.auth.api;

import org.springframework.security.core.Authentication;
import org.springframework.security.authentication.AnonymousAuthenticationToken;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.http.HttpStatus;
import org.springframework.security.oauth2.client.registration.ClientRegistrationRepository;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import com.mednet.admin.data.PlatformAccountEntity;
import com.mednet.admin.data.PlatformAccountRepository;

@RestController
@RequestMapping("/api/v1/auth")
public class AdminAuthController {

    private final ObjectProvider<ClientRegistrationRepository> registrations;
    private final ObjectProvider<PlatformAccountRepository> accounts;

    public AdminAuthController(
            ObjectProvider<ClientRegistrationRepository> registrations,
            ObjectProvider<PlatformAccountRepository> accounts) {
        this.registrations = registrations;
        this.accounts = accounts;
    }

    @GetMapping("/csrf")
    public CsrfResponse csrf(CsrfToken csrfToken) {
        return new CsrfResponse(csrfToken.getHeaderName(), csrfToken.getToken());
    }

    @GetMapping("/admin/session")
    public AdminSession session(Authentication authentication) {
        return new AdminSession(email(authentication), role(authentication));
    }

    @GetMapping("/session")
    public UserSession userSession(Authentication authentication) {
        if (authentication == null || !authentication.isAuthenticated()
                || authentication instanceof AnonymousAuthenticationToken) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Sign-in required");
        }
        PlatformAccountRepository repository = accounts.getIfAvailable();
        String accountType = repository == null
                ? null
                : repository.findFirstByEmailIgnoreCase(email(authentication))
                        .map(PlatformAccountEntity::getAccountType)
                        .orElse(null);
        return new UserSession(email(authentication), role(authentication), accountType);
    }

    @GetMapping("/google/status")
    public GoogleStatus googleStatus() {
        return new GoogleStatus(registrations.getIfAvailable() != null);
    }

    private static String email(Authentication authentication) {
        if (authentication.getPrincipal() instanceof OAuth2User user) {
            String email = user.getAttribute("email");
            if (email != null)
                return email;
        }
        return authentication.getName();
    }

    private static String role(Authentication authentication) {
        return authentication.getAuthorities().stream()
                .map(authority -> authority.getAuthority())
                .filter(authority -> authority.startsWith("ROLE_"))
                .map(authority -> authority.substring("ROLE_".length()))
                .filter(authority -> !authority.equals("USER"))
                .findFirst()
                .orElse("USER");
    }

    public record CsrfResponse(String headerName, String token) {
    }

    public record AdminSession(String email, String role) {
    }

    public record UserSession(String email, String role, String accountType) {
    }

    public record GoogleStatus(boolean enabled) {
    }
}
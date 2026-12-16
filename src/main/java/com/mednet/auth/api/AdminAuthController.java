package com.mednet.auth.api;

import java.util.List;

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
import com.mednet.auth.security.AccountWorkspaceRoles;
import com.mednet.provider.data.ProviderApplicationRepository;

@RestController
@RequestMapping("/api/v1/auth")
public class AdminAuthController {

    private final ObjectProvider<ClientRegistrationRepository> registrations;
    private final ObjectProvider<PlatformAccountRepository> accounts;
    private final ObjectProvider<ProviderApplicationRepository> providers;

    public AdminAuthController(
            ObjectProvider<ClientRegistrationRepository> registrations,
            ObjectProvider<PlatformAccountRepository> accounts,
            ObjectProvider<ProviderApplicationRepository> providers) {
        this.registrations = registrations;
        this.accounts = accounts;
        this.providers = providers;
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
        String email = email(authentication);
        PlatformAccountEntity account = repository == null
                ? null
                : repository.findFirstByEmailIgnoreCase(email).orElse(null);
        String accountType = account == null ? null : account.getAccountType();
        ProviderApplicationRepository providerRepository = providers.getIfAvailable();
        boolean approvedProvider = account != null
                && providerRepository != null
                && providerRepository.findFirstByEmailIgnoreCaseAndStatusOrderByReviewedAtDesc(email, "APPROVED").isPresent();
        List<String> availableRoles = account == null
                ? List.of(role(authentication))
                : AccountWorkspaceRoles.available(accountType, approvedProvider);
        return new UserSession(email, role(authentication), accountType, availableRoles);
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

    public record UserSession(String email, String role, String accountType, List<String> availableRoles) {
    }

    public record GoogleStatus(boolean enabled) {
    }
}
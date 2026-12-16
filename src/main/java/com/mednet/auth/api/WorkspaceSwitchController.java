package com.mednet.auth.api;

import java.util.List;
import java.util.Locale;

import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.context.SecurityContextRepository;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import com.mednet.admin.data.PlatformAccountEntity;
import com.mednet.admin.data.PlatformAccountRepository;
import com.mednet.auth.security.AccountWorkspaceRoles;
import com.mednet.provider.data.ProviderApplicationRepository;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

@RestController
@RequestMapping("/api/v1/auth")
@ConditionalOnProperty(prefix = "spring.datasource", name = "url")
public class WorkspaceSwitchController {

    private final PlatformAccountRepository accounts;
    private final ProviderApplicationRepository providers;
    private final SecurityContextRepository securityContexts;

    public WorkspaceSwitchController(
            PlatformAccountRepository accounts,
            ProviderApplicationRepository providers,
            SecurityContextRepository securityContexts) {
        this.accounts = accounts;
        this.providers = providers;
        this.securityContexts = securityContexts;
    }

    @PostMapping("/workspace")
    public ResponseEntity<Void> switchWorkspace(
            @Valid @RequestBody WorkspaceRequest request,
            Authentication authentication,
            HttpServletRequest httpRequest,
            HttpServletResponse httpResponse) {
        String email = email(authentication).trim().toLowerCase(Locale.ROOT);
        PlatformAccountEntity account = accounts.findFirstByEmailIgnoreCase(email)
                .filter(value -> "ACTIVE".equals(value.getStatus()) && value.isEmailVerified())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.FORBIDDEN, "Workspace access is not available for this account"));
        boolean approvedProvider = providers
                .findFirstByEmailIgnoreCaseAndStatusOrderByReviewedAtDesc(email, "APPROVED")
                .isPresent();
        List<String> available = AccountWorkspaceRoles.available(account.getAccountType(), approvedProvider);
        if (!available.contains(request.role())) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN, "This account does not have access to that workspace");
        }

        SecurityContext context = SecurityContextHolder.createEmptyContext();
        context.setAuthentication(new UsernamePasswordAuthenticationToken(
                authentication.getPrincipal(),
                null,
                List.of(new SimpleGrantedAuthority("ROLE_" + request.role()))));
        SecurityContextHolder.setContext(context);
        securityContexts.saveContext(context, httpRequest, httpResponse);
        return ResponseEntity.noContent().build();
    }

    public record WorkspaceRequest(@NotBlank @Pattern(regexp = "PATIENT|PROVIDER") String role) {
    }

    private static String email(Authentication authentication) {
        if (authentication.getPrincipal() instanceof OAuth2User user) {
            String email = user.getAttribute("email");
            if (email != null) {
                return email;
            }
        }
        return authentication.getName();
    }
}

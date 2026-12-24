package com.mednet.admin.app;

import java.util.List;
import com.mednet.provider.data.ProviderAvailabilitySlotRepository;
import java.util.stream.Collectors;
import java.util.Map;
import java.time.Instant;
import java.time.Duration;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;
import java.nio.charset.StandardCharsets;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.mednet.api.Pagination;
import com.mednet.admin.data.AdminAuditEventEntity;
import com.mednet.admin.data.AdminAuditEventRepository;
import com.mednet.admin.data.AdminWorkflowModels.AdminAuditEvent;
import com.mednet.admin.data.AdminWorkflowModels.AdminCounts;
import com.mednet.admin.data.AdminWorkflowModels.PlatformAccount;
import com.mednet.admin.data.AdminWorkflowModels.ProviderApplication;
import com.mednet.admin.data.AdminWorkflowModels.ServiceRequest;
import com.mednet.admin.data.PlatformAccountEntity;
import com.mednet.admin.data.PlatformAccountRepository;
import com.mednet.admin.data.ServiceRequestEntity;
import com.mednet.admin.data.ServiceRequestRepository;
import com.mednet.appointment.data.AppointmentRepository;
import com.mednet.auth.security.AccountSessions;
import com.mednet.message.data.ConversationRepository;
import com.mednet.medication.data.MedicationScheduleRepository;
import com.mednet.patient.data.PatientProfileRepository;
import com.mednet.notification.app.NotificationService;
import com.mednet.provider.data.ProviderApplicationEntity;
import com.mednet.provider.data.ProviderApplicationRepository;
import com.mednet.record.data.ClinicalRecordRepository;
import com.mednet.record.data.PatientProviderRecordConsentRepository;
import com.mednet.service.data.PatientServiceRequestRepository;
import com.mednet.vital.data.PatientVitalRepository;

@Service
@ConditionalOnProperty(prefix = "spring.datasource", name = "url")
public class AdminWorkflowService {

    private static final Set<String> PROVIDER_STATUSES = Set.of("PENDING", "APPROVED", "REJECTED", "SUSPENDED");
    private static final Set<String> ACCOUNT_TYPES =
            Set.of("PATIENT", "PROVIDER", "ADMIN", "SUPER_ADMIN", "LABORATORY", "HOME_CARE");
    private static final Set<String> CREATABLE_ACCOUNT_TYPES =
            Set.of("PATIENT", "PROVIDER", "LABORATORY", "HOME_CARE");
    private static final Set<String> ACCOUNT_STATUSES = Set.of("ACTIVE", "SUSPENDED");
    private static final Set<String> PRIVILEGED_ACCOUNT_TYPES = Set.of("ADMIN", "SUPER_ADMIN");
    private static final Set<String> REQUEST_TYPES = Set.of("APPOINTMENT", "HOME_CARE", "LABORATORY");
    private static final Set<String> REQUEST_STATUSES = Set.of("OPEN", "IN_PROGRESS", "RESOLVED", "CANCELLED");

    private final ProviderAvailabilitySlotRepository slots;
    private final ProviderApplicationRepository providers;
    private final PlatformAccountRepository accounts;
    private final ServiceRequestRepository requests;
    private final AdminAuditEventRepository auditEvents;
    private final ClinicalRecordRepository clinicalRecords;
    private final PatientProviderRecordConsentRepository recordConsents;
    private final PatientProfileRepository patientProfiles;
    private final AppointmentRepository appointments;
    private final ConversationRepository conversations;
    private final MedicationScheduleRepository medicationSchedules;
    private final PatientVitalRepository patientVitals;
    private final PatientServiceRequestRepository patientServiceRequests;
    private final NotificationService notifications;
    private final PasswordEncoder passwordEncoder;
    private final AccountSessions sessions;
    private final String configuredAdminEmail;

    public AdminWorkflowService(
            ProviderApplicationRepository providers,
            ProviderAvailabilitySlotRepository slots,
            PlatformAccountRepository accounts,
            ServiceRequestRepository requests,
            AdminAuditEventRepository auditEvents,
            ClinicalRecordRepository clinicalRecords,
            PatientProviderRecordConsentRepository recordConsents,
            PatientProfileRepository patientProfiles,
            AppointmentRepository appointments,
            ConversationRepository conversations,
            MedicationScheduleRepository medicationSchedules,
            PatientVitalRepository patientVitals,
            PatientServiceRequestRepository patientServiceRequests,
            NotificationService notifications,
            PasswordEncoder passwordEncoder,
            AccountSessions sessions,
            @Value("${mednet.admin.email:}") String configuredAdminEmail) {
        this.providers = providers;
        this.slots = slots;
        this.accounts = accounts;
        this.requests = requests;
        this.auditEvents = auditEvents;
        this.clinicalRecords = clinicalRecords;
        this.recordConsents = recordConsents;
        this.patientProfiles = patientProfiles;
        this.appointments = appointments;
        this.conversations = conversations;
        this.medicationSchedules = medicationSchedules;
        this.patientVitals = patientVitals;
        this.patientServiceRequests = patientServiceRequests;
        this.notifications = notifications;
        this.passwordEncoder = passwordEncoder;
        this.sessions = sessions;
        this.configuredAdminEmail = normalizeEmail(configuredAdminEmail);
    }

    @Transactional(readOnly = true)
    public List<ProviderApplication> providers(String status) {
        String filter = optionalStatus(status, PROVIDER_STATUSES);
        List<ProviderApplicationEntity> rows = filter == null
                ? providers.findTop100ByOrderByCreatedAtDesc()
                : providers.findTop100ByStatusOrderByCreatedAtDesc(filter);
        return rows.stream().map(AdminWorkflowService::toModel).toList();
    }

    /** Paged version of {@link #providers}: newest first, complete (Phase 5D). */
    @Transactional(readOnly = true)
    public Page<ProviderApplication> providersPage(String status, String search, int page, int size) {
        String filter = optionalStatus(status, PROVIDER_STATUSES);
        String term = search == null ? "" : search.trim().toLowerCase(Locale.ROOT);
        if (term.length() > 120) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Search may not exceed 120 characters");
        }
        return providers.searchApplications(filter == null ? "" : filter, term.isEmpty() ? "" : "%" + term + "%", pageRequest(page, size))
                .map(AdminWorkflowService::toModel);
    }

    /**
     * Approved providers with their times from the last 90 days onward, closed times left out. A reserved
     * time names the patient holding it; no reason, note or record is included. Recorded in the audit trail.
     */
    @Transactional
    public Page<ProviderSchedule> providerSchedules(String actor, String search, int page, int size) {
        Page<ProviderApplication> approved = providersPage("APPROVED", search, page, size);
        var found = slots.findByProviderApplicationIdInAndStatusNotAndStartsAtAfterOrderByStartsAtAsc(
                approved.getContent().stream().map(ProviderApplication::id).toList(),
                "CLOSED",
                Instant.now().minus(Duration.ofDays(90)));
        Map<String, String> holders = appointments
                .findByAvailabilitySlotIdIn(found.stream().map(slot -> slot.getId()).toList())
                .stream()
                .filter(appointment -> !Set.of("CANCELLED", "DECLINED").contains(appointment.getStatus()))
                .collect(Collectors.toMap(
                        appointment -> appointment.getAvailabilitySlotId(),
                        appointment -> patientProfiles.findFirstByAccountId(appointment.getPatientAccountId())
                                .map(profile -> profile.getFullName()).orElse(""),
                        (first, second) -> first));
        Map<String, List<ScheduleSlot>> byProvider = found.stream()
                .collect(Collectors.groupingBy(
                        slot -> slot.getProviderApplicationId(),
                        Collectors.mapping(
                                slot -> new ScheduleSlot(slot.getId(), slot.getStartsAt(), slot.getEndsAt(),
                                        slot.getConsultationMode(), slot.getStatus(),
                                        "OPEN".equals(slot.getStatus()) ? null : holders.get(slot.getId())),
                                Collectors.toList())));
        audit(actor, "appointment.admin_list_accessed", "appointment", "admin_list");
        return approved.map(provider -> new ProviderSchedule(
                provider.id(), provider.displayName(), provider.specialty(),
                byProvider.getOrDefault(provider.id(), List.of())));
    }

    public record ProviderSchedule(String id, String displayName, String specialty, List<ScheduleSlot> slots) {
    }

    public record ScheduleSlot(
            String id, Instant startsAt, Instant endsAt, String consultationMode, String status, String patientName) {
    }

    @Transactional
    public ProviderApplication createProvider(
            String displayName, String email, String specialty, String credentialReference, String actor) {
        ProviderApplicationEntity entity = providers.save(new ProviderApplicationEntity(
                UUID.randomUUID().toString(),
                displayName.trim(),
                normalizeEmail(email),
                specialty.trim(),
                credentialReference.trim()));
        audit(actor, "provider.created", "provider", entity.getId());
        return toModel(entity);
    }

    @Transactional
    public ProviderApplication reviewProvider(String id, String status, String actor) {
        ProviderApplicationEntity entity = providers.findByIdForUpdate(id)
                .orElseThrow(() -> notFound("Provider application"));
        String nextStatus = requireStatus(status, PROVIDER_STATUSES);
        String previousStatus = entity.getStatus();
        entity.review(nextStatus, actor);
        audit(actor, "provider." + nextStatus.toLowerCase(Locale.ROOT), "provider", id);
        if (!nextStatus.equals(previousStatus)) {
            // The PROVIDER role is resolved at sign-in from the application status, so a review decision
            // ends the applicant's sessions and the new access applies from their next sign-in.
            sessions.endAll(entity.getEmail());
        }
        if ("APPROVED".equals(nextStatus) || "REJECTED".equals(nextStatus)) {
            accounts.findFirstByEmailIgnoreCase(entity.getEmail())
                    .filter(account -> "ACTIVE".equals(account.getStatus()))
                    .ifPresent(account -> notifications.create(
                            account.getId(),
                            "provider-review:" + id + ":" + entity.getReviewedAt(),
                            "PROVIDER_APPLICATION",
                            "APPROVED".equals(nextStatus)
                                    ? "Your provider application was approved"
                                    : "Your provider application was not approved",
                            "provider",
                            id));
        }
        return toModel(entity);
    }

    @Transactional(readOnly = true)
    public Page<PlatformAccount> accounts(
            int page, int size, String search, String status, String accountType, Boolean emailVerified) {
        var pageable = Pagination.pageRequest(
                page,
                size,
                Sort.by(Sort.Order.desc("createdAt"), Sort.Order.asc("id")));
        String normalizedSearch = search == null ? "" : search.trim();
        String normalizedStatus = status == null || status.isBlank() ? null : requireStatus(status, ACCOUNT_STATUSES);
        String normalizedType =
                accountType == null || accountType.isBlank() ? null : requireStatus(accountType, ACCOUNT_TYPES);
        Page<PlatformAccountEntity> rows = accounts.searchAccounts(
                normalizedSearch, normalizedStatus, normalizedType, emailVerified, pageable);
        return rows.map(AdminWorkflowService::toModel);
    }

    @Transactional
    public PlatformAccount createAccount(
            String displayName, String email, String accountType, String password, String actor) {
        String type = requireStatus(accountType, CREATABLE_ACCOUNT_TYPES);
        String initialPassword = requirePassword(password);
        try {
            PlatformAccountEntity entity = new PlatformAccountEntity(
                    UUID.randomUUID().toString(), normalizeEmail(email), type);
            entity.updateProfile(requireDisplayName(displayName), normalizeEmail(email), type);
            entity.setPasswordHash(passwordEncoder.encode(initialPassword));
            entity = accounts.saveAndFlush(entity);
            audit(actor, "account.created", "account", entity.getId());
            return toModel(entity);
        } catch (DataIntegrityViolationException exception) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "An account with this email already exists");
        }
    }

    @Transactional
    public PlatformAccount updateAccount(
            String id, String displayName, String email, String accountType, String password, String actor) {
        PlatformAccountEntity entity = accounts.findById(id).orElseThrow(() -> notFound("Platform account"));
        requireNotConfiguredAdmin(entity);
        String normalizedEmail = normalizeEmail(email);
        String nextType = requireStatus(accountType, ACCOUNT_TYPES);
        String nextName = displayName == null || displayName.isBlank() ? null : requireDisplayName(displayName);
        String nextPassword = password == null || password.isBlank() ? null : requirePassword(password);
        String previousEmail = entity.getEmail();
        boolean emailChanged = !entity.getEmail().equalsIgnoreCase(normalizedEmail);
        boolean roleChanged = !entity.getAccountType().equals(nextType);
        if (roleChanged && hasProtectedAccountData(entity)) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "This account is linked to existing records, so its account type cannot be changed. Other account details can still be updated.");
        }
        try {
            entity.updateProfile(nextName, normalizedEmail, nextType);
            if (nextPassword != null) {
                entity.setPasswordHash(passwordEncoder.encode(nextPassword));
            }
            audit(actor, "account.updated", "account", id);
            accounts.flush();
            if (emailChanged || roleChanged || nextPassword != null) {
                // Sessions carry the old email, role and credentials; the account signs in again.
                sessions.endAll(previousEmail);
            }
            return toModel(entity);
        } catch (DataIntegrityViolationException exception) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "An account with this email already exists");
        }
    }

    @Transactional
    public PlatformAccount changeAccountStatus(String id, String status, String actor, boolean actorIsSuperAdmin) {
        PlatformAccountEntity entity = accounts.findById(id).orElseThrow(() -> notFound("Platform account"));
        requireNotConfiguredAdmin(entity);
        if (!actorIsSuperAdmin && PRIVILEGED_ACCOUNT_TYPES.contains(entity.getAccountType())) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "Only a super administrator can suspend or reactivate administrator accounts");
        }
        String nextStatus = requireStatus(status, ACCOUNT_STATUSES);
        entity.changeStatus(nextStatus);
        audit(actor, "account." + nextStatus.toLowerCase(Locale.ROOT), "account", id);
        if ("SUSPENDED".equals(nextStatus)) {
            sessions.endAll(entity.getEmail());
        }
        return toModel(entity);
    }

    @Transactional
    public PlatformAccount changeAccountType(String id, String accountType, String actor) {
        PlatformAccountEntity entity = accounts.findById(id).orElseThrow(() -> notFound("Platform account"));
        requireNotConfiguredAdmin(entity);
        String nextType = requireStatus(accountType, ACCOUNT_TYPES);
        if (hasProtectedAccountData(entity)) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "Accounts linked to profiles, care workflows, provider applications, or clinical records cannot change account type");
        }
        entity.changeAccountType(nextType);
        audit(actor, "account.role_changed", "account", id);
        sessions.endAll(entity.getEmail());
        return toModel(entity);
    }

    @Transactional
    public PlatformAccount changeAccountVerification(String id, boolean emailVerified, String actor) {
        PlatformAccountEntity entity = accounts.findById(id).orElseThrow(() -> notFound("Platform account"));
        requireNotConfiguredAdmin(entity);
        entity.setEmailVerified(emailVerified);
        audit(actor, emailVerified ? "account.verified" : "account.verification_pending", "account", id);
        if (!emailVerified) {
            sessions.endAll(entity.getEmail());
        }
        return toModel(entity);
    }

    @Transactional
    public void deleteAccount(String id, String actor) {
        PlatformAccountEntity entity = accounts.findById(id).orElseThrow(() -> notFound("Platform account"));
        requireNotConfiguredAdmin(entity);
        if (hasProtectedAccountData(entity)) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "Accounts linked to profiles, care workflows, provider applications, or clinical records cannot be deleted");
        }
        accounts.delete(entity);
        audit(actor, "account.deleted", "account", id);
        sessions.endAll(entity.getEmail());
    }

    private void requireNotConfiguredAdmin(PlatformAccountEntity account) {
        if (!configuredAdminEmail.isBlank() && configuredAdminEmail.equalsIgnoreCase(account.getEmail())) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "The configured administrator account is managed through MEDNET_ADMIN_EMAIL and MEDNET_ADMIN_PASSWORD environment settings.");
        }
    }

    private boolean hasProtectedAccountData(PlatformAccountEntity account) {
        if (providers.findFirstByEmailIgnoreCaseOrderByCreatedAtDesc(account.getEmail()).isPresent()) {
            return true;
        }
        if (clinicalRecords.existsByPatientAccountIdOrAuthorAccountId(account.getId(), account.getId())
                || recordConsents.existsByPatientAccountId(account.getId())
                || patientProfiles.existsByAccountId(account.getId())
                || appointments.existsByPatientAccountId(account.getId())
                || conversations.existsByPatientAccountId(account.getId())
                || medicationSchedules.existsByPatientAccountId(account.getId())
                || patientVitals.existsByPatientAccountId(account.getId())
                || patientServiceRequests.existsByPatientAccountId(account.getId())
                || patientServiceRequests.existsByAssignedStaffAccountId(account.getId())) {
            return true;
        }
        return false;
    }

    @Transactional(readOnly = true)
    public List<ServiceRequest> requests(String status) {
        String filter = optionalStatus(status, REQUEST_STATUSES);
        List<ServiceRequestEntity> rows = filter == null
                ? requests.findTop100ByOrderByCreatedAtDesc()
                : requests.findTop100ByStatusOrderByCreatedAtDesc(filter);
        return rows.stream().map(AdminWorkflowService::toModel).toList();
    }

    /** Paged version of {@link #requests}: newest first, complete (Phase 5D). */
    @Transactional(readOnly = true)
    public Page<ServiceRequest> requestsPage(String status, int page, int size) {
        String filter = optionalStatus(status, REQUEST_STATUSES);
        PageRequest pageable = pageRequest(page, size);
        Page<ServiceRequestEntity> rows = filter == null
                ? requests.findAllByOrderByCreatedAtDesc(pageable)
                : requests.findByStatusOrderByCreatedAtDesc(filter, pageable);
        return rows.map(AdminWorkflowService::toModel);
    }

    @Transactional
    public ServiceRequest createRequest(String referenceId, String requestType, String requesterEmail, String actor) {
        String type = requireStatus(requestType, REQUEST_TYPES);
        try {
            ServiceRequestEntity entity = requests.save(new ServiceRequestEntity(
                    UUID.randomUUID().toString(), referenceId.trim(), type, normalizeEmail(requesterEmail)));
            audit(actor, "request.created", "service_request", entity.getId());
            return toModel(entity);
        } catch (DataIntegrityViolationException exception) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "This request reference already exists");
        }
    }

    @Transactional
    public ServiceRequest changeRequestStatus(String id, String status, String actor) {
        ServiceRequestEntity entity = requests.findById(id).orElseThrow(() -> notFound("Service request"));
        String nextStatus = requireStatus(status, REQUEST_STATUSES);
        entity.changeStatus(nextStatus);
        audit(actor, "request." + nextStatus.toLowerCase(Locale.ROOT), "service_request", id);
        return toModel(entity);
    }

    @Transactional(readOnly = true)
    public List<AdminAuditEvent> audit() {
        return auditEvents.findTop100ByOrderByCreatedAtDesc().stream().map(AdminWorkflowService::toModel).toList();
    }

    /** Paged version of {@link #audit}: newest first, complete (Phase 5D). */
    @Transactional(readOnly = true)
    public Page<AdminAuditEvent> auditPage(int page, int size, String search, String resourceType, List<String> labelActions) {
        String term = search == null ? "" : search.trim().toLowerCase(Locale.ROOT);
        if (term.length() > 120) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Search may not exceed 120 characters");
        }
        String pattern = term.isEmpty() ? "" : "%" + term + "%";
        List<String> actions = labelActions == null || labelActions.isEmpty() || term.isEmpty()
                ? List.of("")
                : labelActions.stream().limit(50).toList();
        return auditEvents.search(resourceType == null ? "" : resourceType.trim(), pattern, actions, pageRequest(page, size))
                .map(AdminWorkflowService::toModel);
    }

    /** Record types present in the audit trail, for the filter. */
    @Transactional(readOnly = true)
    public List<String> auditResourceTypes() {
        return auditEvents.findResourceTypes();
    }

    private static PageRequest pageRequest(int page, int size) {
        if (page < 0 || size < 1 || size > 100) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Page must be 0 or more and size 1 to 100");
        }
        return PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "id"));
    }

    @Transactional(readOnly = true)
    public AdminCounts counts() {
        List<String> openStatuses = List.of("OPEN", "IN_PROGRESS");
        long openHomeCare = patientServiceRequests.countByRequestTypeAndStatusIn("HOME_CARE", openStatuses);
        long openLaboratory = patientServiceRequests.countByRequestTypeAndStatusIn("LABORATORY", openStatuses);
        return new AdminCounts(
                providers.countByStatus("PENDING"),
                accounts.countByStatus("ACTIVE"),
                requests.countByStatusIn(openStatuses) + openHomeCare + openLaboratory,
                openHomeCare,
                openLaboratory);
    }

    private void audit(String actor, String action, String resourceType, String resourceId) {
        auditEvents.save(new AdminAuditEventEntity(
                UUID.randomUUID().toString(), actor, action, resourceType, resourceId));
    }

    private static String optionalStatus(String value, Set<String> allowed) {
        return value == null || value.isBlank() ? null : requireStatus(value, allowed);
    }

    private static String requireStatus(String value, Set<String> allowed) {
        String normalized = value == null ? "" : value.trim().toUpperCase(Locale.ROOT);
        if (!allowed.contains(normalized)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Unsupported status or type");
        }
        return normalized;
    }

    private static String normalizeEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }

    private static String requireDisplayName(String displayName) {
        String normalized = displayName == null ? "" : displayName.trim();
        if (normalized.isBlank() || normalized.length() > 160) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Name must contain 1 to 160 characters");
        }
        return normalized;
    }

    private static String requirePassword(String password) {
        if (password == null || password.length() < 12 || password.length() > 72
                || password.getBytes(StandardCharsets.UTF_8).length > 72) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST, "Password must be 12 to 72 characters and at most 72 UTF-8 bytes");
        }
        return password;
    }

    private static ResponseStatusException notFound(String resource) {
        return new ResponseStatusException(HttpStatus.NOT_FOUND, resource + " not found");
    }

    private static ProviderApplication toModel(ProviderApplicationEntity entity) {
        return new ProviderApplication(
                entity.getId(), entity.getDisplayName(), entity.getEmail(), entity.getSpecialty(),
                entity.getCredentialReference(), entity.getStatus(), entity.getCreatedAt(),
                entity.getReviewedAt(), entity.getReviewedBy());
    }

    private static PlatformAccount toModel(PlatformAccountEntity entity) {
        return new PlatformAccount(
                entity.getId(), entity.getPublicId(), entity.getDisplayName(), entity.getEmail(),
                entity.getAccountType(), entity.getStatus(), entity.isEmailVerified(),
                entity.getCreatedAt(), entity.getUpdatedAt());
    }

    private static ServiceRequest toModel(ServiceRequestEntity entity) {
        return new ServiceRequest(
                entity.getId(), entity.getReferenceId(), entity.getRequestType(), entity.getRequesterEmail(),
                entity.getStatus(), entity.getCreatedAt(), entity.getUpdatedAt());
    }

    private static AdminAuditEvent toModel(AdminAuditEventEntity entity) {
        return new AdminAuditEvent(
                entity.getId(), entity.getActorEmail(), entity.getAction(), entity.getResourceType(),
                entity.getResourceId(), entity.getCreatedAt());
    }
}
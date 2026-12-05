package com.mednet.admin.app;

import java.sql.Statement;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.dao.CannotAcquireLockException;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.ConnectionCallback;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.mednet.admin.data.AdminAuditEventEntity;
import com.mednet.admin.data.AdminAuditEventRepository;

@Service
@ConditionalOnProperty(prefix = "spring.datasource", name = "url")
public class SystemDataResetService {

    public static final String CONFIRMATION_PHRASE = "RESET MEDNET DATA";

    private static final Pattern POSTGRES_URL =
            Pattern.compile("^jdbc:postgresql://(\\[[^]]+\\]|[^/:?#]+)(?::\\d+)?/([^?]+)(?:\\?.*)?$", Pattern.CASE_INSENSITIVE);
    private static final List<String> LOCAL_DATABASE_NAMES = List.of("mednet", "mednet_dev");
    private static final List<ResetTable> DATA_TABLES = List.of(
            new ResetTable("Email notification queue", "notification_email_outbox"),
            new ResetTable("Consultation messages", "consultation_messages"),
            new ResetTable("Laboratory results", "laboratory_results"),
            new ResetTable("Patient messages", "patient_messages"),
            new ResetTable("Record-sharing permissions", "patient_provider_record_consents"),
            new ResetTable("Medication dose logs", "medication_dose_logs"),
            new ResetTable("Patient vitals", "patient_vitals"),
            new ResetTable("Consultations", "consultations"),
            new ResetTable("Appointments", "appointments"),
            new ResetTable("Clinical records", "clinical_records"),
            new ResetTable("Patient conversations", "patient_conversations"),
            new ResetTable("Medication schedules", "medication_schedules"),
            new ResetTable("Notifications", "user_notifications"),
            new ResetTable("Patient service requests", "patient_service_requests"),
            new ResetTable("Patient profiles", "patient_profiles"),
            new ResetTable("Operational requests", "service_requests"),
            new ResetTable("Provider availability", "provider_availability_slots"),
            new ResetTable("Provider applications", "provider_applications"));

    private static final String POSTGRES_RESET_LOCK =
            "LOCK TABLE admin_audit_events, appointments, auth_rate_limit_windows, clinical_records, "
                    + "consultation_messages, consultations, laboratory_results, medication_dose_logs, "
                    + "medication_schedules, notification_email_outbox, patient_conversations, patient_messages, "
                    + "patient_profiles, patient_provider_record_consents, patient_service_requests, patient_vitals, "
                    + "platform_accounts, provider_applications, provider_availability_slots, service_requests, "
                    + "spring_session, spring_session_attributes, user_notifications "
                    + "IN ACCESS EXCLUSIVE MODE NOWAIT";

    private final JdbcTemplate jdbc;
    private final AdminAuditEventRepository auditEvents;
    private final org.springframework.core.env.Environment environment;
    private final boolean resetEnabled;
    private final String configuredAdminEmail;
    private final String datasourceUrl;

    public SystemDataResetService(
            JdbcTemplate jdbc,
            AdminAuditEventRepository auditEvents,
            org.springframework.core.env.Environment environment,
            @Value("${mednet.admin.data-reset-enabled:false}") boolean resetEnabled,
            @Value("${mednet.admin.email:}") String configuredAdminEmail,
            @Value("${spring.datasource.url:}") String datasourceUrl) {
        this.jdbc = jdbc;
        this.auditEvents = auditEvents;
        this.environment = environment;
        this.resetEnabled = resetEnabled;
        this.configuredAdminEmail = normalizeEmail(configuredAdminEmail);
        this.datasourceUrl = datasourceUrl;
    }

    @Transactional(readOnly = true)
    public ResetPreview preview(String actorEmail, String currentSessionId) {
        requireSuperAdmin(actorEmail);
        String unavailableReason = unavailableReason();
        if (unavailableReason != null) {
            return new ResetPreview(false, unavailableReason, List.of(), 0);
        }
        String sessionPrimaryId = findCurrentSessionPrimaryId(currentSessionId);
        if (sessionPrimaryId == null) {
            return new ResetPreview(
                    false,
                    "This signed-in session cannot be preserved. Sign in again and reopen the reset preview.",
                    List.of(),
                    0);
        }
        return new ResetPreview(
                true,
                null,
                affectedData(sessionPrimaryId),
                preservedAdminCount());
    }

    @Transactional
    public ResetResult reset(String actorEmail, String currentSessionId, String confirmation) {
        requireSuperAdmin(actorEmail);
        String unavailableReason = unavailableReason();
        if (unavailableReason != null) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, unavailableReason);
        }
        if (!CONFIRMATION_PHRASE.equals(confirmation)) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST, "Type the exact confirmation phrase to reset system data.");
        }

        acquireResetLocks();
        String sessionPrimaryId = findCurrentSessionPrimaryId(currentSessionId);
        if (sessionPrimaryId == null) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "This signed-in session cannot be preserved. Sign in again and retry the reset.");
        }

        List<ResetCount> deletedData = affectedData(sessionPrimaryId);
        long preservedSuperAdmins = preservedAdminCount();

        jdbc.update("DELETE FROM spring_session_attributes WHERE session_primary_id <> ?", sessionPrimaryId);
        jdbc.update("DELETE FROM spring_session WHERE primary_id <> ?", sessionPrimaryId);

        for (ResetTable table : DATA_TABLES) {
            if ("clinical_records".equals(table.name())) {
                jdbc.update("UPDATE clinical_records SET amends_record_id = NULL");
            }
            jdbc.update("DELETE FROM " + table.name());
        }

        jdbc.update(
                "DELETE FROM platform_accounts WHERE account_type <> 'SUPER_ADMIN' AND LOWER(email) <> ?",
                configuredAdminEmail);
        jdbc.update("DELETE FROM auth_rate_limit_windows");
        jdbc.update("DELETE FROM admin_audit_events");

        String auditId = UUID.randomUUID().toString();
        auditEvents.saveAndFlush(new AdminAuditEventEntity(
                auditId, normalizeEmail(actorEmail), "system.data_reset", "system", auditId));

        return new ResetResult(deletedData, preservedSuperAdmins, Instant.now());
    }

    static boolean hasAllowedProfile(String[] activeProfiles) {
        boolean developmentOrTest = Arrays.stream(activeProfiles)
                .map(profile -> profile.toLowerCase(Locale.ROOT))
                .anyMatch(profile -> profile.equals("dev") || profile.equals("test"));
        boolean production = Arrays.stream(activeProfiles)
                .map(profile -> profile.toLowerCase(Locale.ROOT))
                .anyMatch(profile -> profile.equals("prod") || profile.equals("production"));
        return developmentOrTest && !production;
    }

    static boolean hasSafeDatabaseTarget(String jdbcUrl) {
        if (jdbcUrl == null || jdbcUrl.isBlank()) {
            return false;
        }
        String normalized = jdbcUrl.trim().toLowerCase(Locale.ROOT);
        if (normalized.startsWith("jdbc:h2:mem:")) {
            return true;
        }
        Matcher postgres = POSTGRES_URL.matcher(normalized);
        if (!postgres.matches()) {
            return false;
        }
        String host = postgres.group(1).replace("[", "").replace("]", "");
        String database = postgres.group(2);
        boolean localHost = host.equals("localhost") || host.equals("127.0.0.1") || host.equals("::1");
        return database.endsWith("_test") || (localHost && LOCAL_DATABASE_NAMES.contains(database));
    }

    private String unavailableReason() {
        if (!resetEnabled) {
            return "System reset is disabled. Set MEDNET_ADMIN_DATA_RESET_ENABLED=true to opt in.";
        }
        if (!hasAllowedProfile(environment.getActiveProfiles())) {
            return "System reset is available only with the dev or test profile; production is blocked.";
        }
        if (!hasSafeDatabaseTarget(datasourceUrl)) {
            return "System reset requires a local mednet/mednet_dev database or a database whose name ends in _test.";
        }
        return null;
    }

    private void requireSuperAdmin(String actorEmail) {
        String normalized = normalizeEmail(actorEmail);
        if (normalized.isBlank()) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "A super administrator session is required.");
        }
        if (normalized.equals(configuredAdminEmail)) {
            return;
        }
        if (count(
                        "SELECT COUNT(*) FROM platform_accounts "
                                + "WHERE LOWER(email) = ? AND account_type = 'SUPER_ADMIN' AND status = 'ACTIVE'",
                        normalized)
                == 0) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "A super administrator account is required.");
        }
    }

    private void acquireResetLocks() {
        try {
            jdbc.execute((ConnectionCallback<Void>) connection -> {
                if ("PostgreSQL".equalsIgnoreCase(connection.getMetaData().getDatabaseProductName())) {
                    try (Statement statement = connection.createStatement()) {
                        statement.execute(POSTGRES_RESET_LOCK);
                    }
                }
                return null;
            });
        } catch (CannotAcquireLockException exception) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "System data is being changed right now. Wait briefly, refresh the preview, and retry.",
                    exception);
        }
    }

    private List<ResetCount> affectedData(String sessionPrimaryId) {
        List<ResetCount> counts = new ArrayList<>();
        for (ResetTable table : DATA_TABLES) {
            counts.add(new ResetCount(table.label(), count("SELECT COUNT(*) FROM " + table.name())));
        }
        counts.add(new ResetCount(
                "Non-superadmin accounts",
                count(
                        "SELECT COUNT(*) FROM platform_accounts "
                                + "WHERE account_type <> 'SUPER_ADMIN' AND LOWER(email) <> ?",
                        configuredAdminEmail)));
        counts.add(new ResetCount(
                "Old audit entries", count("SELECT COUNT(*) FROM admin_audit_events")));
        counts.add(new ResetCount(
                "Other signed-in sessions",
                count("SELECT COUNT(*) FROM spring_session WHERE primary_id <> ?", sessionPrimaryId)));
        counts.add(new ResetCount(
                "Other session attributes",
                count("SELECT COUNT(*) FROM spring_session_attributes WHERE session_primary_id <> ?", sessionPrimaryId)));
        counts.add(new ResetCount(
                "Authentication rate-limit windows", count("SELECT COUNT(*) FROM auth_rate_limit_windows")));
        return List.copyOf(counts);
    }

    private String findCurrentSessionPrimaryId(String sessionId) {
        if (sessionId == null || sessionId.isBlank()) {
            return null;
        }
        List<String> ids = jdbc.queryForList(
                "SELECT primary_id FROM spring_session WHERE session_id = ?", String.class, sessionId);
        return ids.size() == 1 ? ids.getFirst() : null;
    }

    private long count(String sql, Object... arguments) {
        Long result = jdbc.queryForObject(sql, Long.class, arguments);
        return result == null ? 0 : result;
    }

    private long preservedAdminCount() {
        return count(
                "SELECT COUNT(*) FROM platform_accounts WHERE account_type = 'SUPER_ADMIN' OR LOWER(email) = ?",
                configuredAdminEmail);
    }

    private static String normalizeEmail(String value) {
        return value == null ? "" : value.trim().toLowerCase(Locale.ROOT);
    }

    private record ResetTable(String label, String name) {}

    public record ResetCount(String label, long records) {}

    public record ResetPreview(
            boolean available, String unavailableReason, List<ResetCount> affectedData, long preservedSuperAdminAccounts) {}

    public record ResetResult(
            List<ResetCount> deletedData, long preservedSuperAdminAccounts, Instant completedAt) {}
}

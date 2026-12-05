package com.mednet.admin.api;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import com.mednet.auth.email.EkdSendEmailService;

import jakarta.servlet.http.Cookie;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

@SpringBootTest(
        webEnvironment = SpringBootTest.WebEnvironment.MOCK,
        properties = {
            "spring.profiles.active=test",
            "spring.datasource.url=jdbc:h2:mem:mednet-reset;MODE=PostgreSQL;DB_CLOSE_DELAY=-1",
            "spring.datasource.username=sa",
            "spring.datasource.password=",
            "server.servlet.session.cookie.secure=false",
            "mednet.admin.email=reset-admin@mednet.test",
            "mednet.admin.password=Reset-Test-Admin-Password-2026",
            "mednet.admin.data-reset-enabled=true",
            "mednet.notifications.email.initial-delay=PT1H",
            "mednet.notifications.email.dispatch-interval=PT1H"
        })
@AutoConfigureMockMvc
class AdminDataResetTests {

    private static final String ADMIN_EMAIL = "reset-admin@mednet.test";
    private static final List<String> RESET_TABLES = List.of(
            "notification_email_outbox",
            "consultation_messages",
            "laboratory_results",
            "patient_messages",
            "patient_provider_record_consents",
            "medication_dose_logs",
            "patient_vitals",
            "consultations",
            "appointments",
            "clinical_records",
            "patient_conversations",
            "medication_schedules",
            "user_notifications",
            "patient_service_requests",
            "patient_profiles",
            "service_requests",
            "provider_availability_slots",
            "provider_applications",
            "auth_rate_limit_windows");

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private JdbcTemplate jdbc;

    @Autowired
    private ObjectMapper objectMapper;

    @MockitoBean
    private EkdSendEmailService emailService;

    @Test
    void previewAndResetClearApplicationDataButKeepEverySuperAdminAndTheActiveSession() throws Exception {
        MvcResult login = mockMvc.perform(post("/api/v1/auth/login")
                        .with(csrf())
                        .param("email", ADMIN_EMAIL)
                        .param("password", "Reset-Test-Admin-Password-2026"))
                .andExpect(status().isNoContent())
                .andReturn();
        Cookie sessionCookie = login.getResponse().getCookie("SESSION");
        assertThat(sessionCookie).isNotNull();

        Fixture fixture = seedApplicationData();
        MvcResult previewResult = mockMvc.perform(get("/api/v1/admin/system-reset").cookie(sessionCookie))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.available").value(true))
                .andExpect(jsonPath("$.preservedSuperAdminAccounts").value(2))
                .andReturn();
        JsonNode preview = objectMapper.readTree(previewResult.getResponse().getContentAsString());
        assertThat(recordCount(preview.path("affectedData"), "Patient profiles")).isEqualTo(1);
        assertThat(recordCount(preview.path("affectedData"), "Clinical records")).isEqualTo(2);
        assertThat(recordCount(preview.path("affectedData"), "Other signed-in sessions")).isEqualTo(1);

        mockMvc.perform(get("/api/v1/admin/system-reset").with(user("staff@mednet.test").roles("ADMIN")))
                .andExpect(status().isForbidden());

        JsonNode csrf = objectMapper.readTree(mockMvc.perform(get("/api/v1/auth/csrf").cookie(sessionCookie))
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString());
        String csrfHeader = csrf.path("headerName").asText();
        String csrfToken = csrf.path("token").asText();
        assertThat(csrfHeader).isNotBlank();
        assertThat(csrfToken).isNotBlank();

        mockMvc.perform(post("/api/v1/admin/system-reset")
                        .cookie(sessionCookie)
                        .header(csrfHeader, csrfToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"confirmation\":\"RESET\"}"))
                .andExpect(status().isBadRequest());
        assertThat(count("patient_profiles")).isEqualTo(1);

        String confirmation = objectMapper.writeValueAsString(
                new ResetRequest("RESET MEDNET DATA"));
        MvcResult resetResult = mockMvc.perform(post("/api/v1/admin/system-reset")
                        .cookie(sessionCookie)
                        .header(csrfHeader, csrfToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(confirmation))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.preservedSuperAdminAccounts").value(2))
                .andReturn();
        JsonNode result = objectMapper.readTree(resetResult.getResponse().getContentAsString());
        assertThat(recordCount(result.path("deletedData"), "Old audit entries")).isEqualTo(1);

        for (String table : RESET_TABLES) {
            assertThat(count(table)).as(table).isZero();
        }
        String currentSessionId =
                new String(Base64.getUrlDecoder().decode(sessionCookie.getValue()), StandardCharsets.UTF_8);
        assertThat(count("platform_accounts WHERE account_type <> 'SUPER_ADMIN'")).isZero();
        assertThat(count("platform_accounts WHERE account_type = 'SUPER_ADMIN'")).isEqualTo(2);
        assertThat(count("spring_session")).isEqualTo(1);
        assertThat(jdbc.queryForObject(
                        "SELECT COUNT(*) FROM spring_session WHERE session_id = ?",
                        Long.class,
                        currentSessionId))
                .isEqualTo(1);
        assertThat(jdbc.queryForObject(
                        "SELECT COUNT(*) FROM spring_session_attributes WHERE session_primary_id = ?",
                        Long.class,
                        fixture.otherSessionPrimaryId()))
                .isZero();
        String currentPrimaryId = jdbc.queryForObject(
                "SELECT primary_id FROM spring_session WHERE session_id = ?", String.class, currentSessionId);
        assertThat(jdbc.queryForObject(
                        "SELECT COUNT(*) FROM spring_session_attributes WHERE session_primary_id = ?",
                        Long.class,
                        currentPrimaryId))
                .isGreaterThan(0);
        assertThat(count("admin_audit_events")).isEqualTo(1);
        assertThat(jdbc.queryForObject("SELECT action FROM admin_audit_events", String.class))
                .isEqualTo("system.data_reset");

        mockMvc.perform(get("/api/v1/auth/admin/session").cookie(sessionCookie))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.role").value("SUPER_ADMIN"));
    }

    private Fixture seedApplicationData() {
        String patientId = account("PATIENT", "patient@reset.test", "Test Patient");
        account("SUPER_ADMIN", "second-admin@reset.test", "Second Admin");
        String providerId = id();
        String slotId = id();
        String appointmentId = id();
        String consultationId = id();
        String patientServiceRequestId = id();
        String providerAccount = account("PROVIDER", "provider@reset.test", "Test Provider");
        String profileId = id();
        String recordId = id();
        String amendedRecordId = id();
        String conversationId = id();
        String medicationScheduleId = id();
        String notificationId = id();
        String otherSessionPrimaryId = id();
        String otherSessionId = id();
        long now = System.currentTimeMillis();

        jdbc.update(
                "INSERT INTO provider_applications (id, display_name, email, specialty, credential_reference) "
                        + "VALUES (?, ?, ?, ?, ?)",
                providerId, "Test Provider", "provider-app@reset.test", "Family medicine", "RESET-001");
        jdbc.update(
                "INSERT INTO provider_availability_slots "
                        + "(id, provider_application_id, starts_at, ends_at, status, consultation_mode) "
                        + "VALUES (?, ?, TIMESTAMP WITH TIME ZONE '2025-01-01 10:00:00+00', "
                        + "TIMESTAMP WITH TIME ZONE '2025-01-01 11:00:00+00', 'OPEN', 'TEXT')",
                slotId, providerId);
        jdbc.update(
                "INSERT INTO appointments "
                        + "(id, patient_account_id, provider_application_id, availability_slot_id, status) "
                        + "VALUES (?, ?, ?, ?, 'PENDING')",
                appointmentId, patientId, providerId, slotId);
        jdbc.update(
                "INSERT INTO consultations (id, appointment_id, status) VALUES (?, ?, 'OPEN')",
                consultationId, appointmentId);

        jdbc.update(
                "INSERT INTO patient_profiles (id, account_id, full_name, date_of_birth, phone_number, address) "
                        + "VALUES (?, ?, ?, DATE '1990-01-01', ?, ?)",
                profileId, patientId, "Test Patient", "+263712345678", "Test Address");
        jdbc.update(
                "INSERT INTO patient_provider_record_consents "
                        + "(id, patient_account_id, provider_application_id, status, granted_at) "
                        + "VALUES (?, ?, ?, 'GRANTED', CURRENT_TIMESTAMP)",
                id(), patientId, providerId);
        jdbc.update(
                "INSERT INTO clinical_records "
                        + "(id, patient_account_id, author_account_id, provider_application_id, category, title, summary, effective_at) "
                        + "VALUES (?, ?, ?, ?, 'DIAGNOSIS', ?, ?, CURRENT_TIMESTAMP)",
                recordId, patientId, providerAccount, providerId, "Test record", "Test summary");
        jdbc.update(
                "INSERT INTO clinical_records "
                        + "(id, patient_account_id, author_account_id, provider_application_id, category, title, summary, effective_at, amends_record_id) "
                        + "VALUES (?, ?, ?, ?, 'DIAGNOSIS', ?, ?, CURRENT_TIMESTAMP, ?)",
                amendedRecordId, patientId, providerAccount, providerId, "Amended record", "Updated summary", recordId);
        jdbc.update(
                "UPDATE consultations SET outcome_record_id = ? WHERE id = ?",
                amendedRecordId, consultationId);
        jdbc.update(
                "INSERT INTO patient_vitals "
                        + "(id, patient_account_id, author_account_id, metric, reading_value, unit, recorded_at, clinical_record_id) "
                        + "VALUES (?, ?, ?, 'blood_pressure', 120, 'mmHg', CURRENT_TIMESTAMP, ?)",
                id(), patientId, patientId, amendedRecordId);

        jdbc.update(
                "INSERT INTO patient_service_requests "
                        + "(id, patient_account_id, request_type, requested_service) VALUES (?, ?, 'LABORATORY', ?)",
                patientServiceRequestId, patientId, "Test panel");
        jdbc.update(
                "INSERT INTO laboratory_results "
                        + "(id, request_id, patient_account_id, author_account_id, summary) VALUES (?, ?, ?, ?, ?)",
                id(), patientServiceRequestId, patientId, providerAccount, "Test result");
        jdbc.update(
                "INSERT INTO patient_conversations (id, patient_account_id, provider_application_id) VALUES (?, ?, ?)",
                conversationId, patientId, providerId);
        jdbc.update(
                "INSERT INTO patient_messages (id, conversation_id, sender_account_id, body) VALUES (?, ?, ?, ?)",
                id(), conversationId, patientId, "Test message");
        jdbc.update(
                "INSERT INTO medication_schedules "
                        + "(id, patient_account_id, medication_name, dose, reminder_time, time_zone, start_date, next_reminder_at) "
                        + "VALUES (?, ?, ?, ?, TIME '09:00:00', 'Africa/Harare', DATE '2025-01-01', CURRENT_TIMESTAMP)",
                medicationScheduleId, patientId, "Test medicine", "1 tablet");
        jdbc.update(
                "INSERT INTO medication_dose_logs (id, schedule_id, dose_date, taken_at) "
                        + "VALUES (?, ?, DATE '2025-01-01', CURRENT_TIMESTAMP)",
                id(), medicationScheduleId);
        jdbc.update(
                "INSERT INTO user_notifications "
                        + "(id, recipient_account_id, event_key, event_type, title, resource_type, resource_id) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?)",
                notificationId, patientId, "reset-test-event", "TEST", "Test notice", "system", id());
        jdbc.update(
                "INSERT INTO notification_email_outbox (id, notification_id, recipient_account_id) VALUES (?, ?, ?)",
                id(), notificationId, patientId);
        jdbc.update(
                "INSERT INTO service_requests (id, reference_id, request_type, requester_email) "
                        + "VALUES (?, ?, 'APPOINTMENT', ?)",
                id(), "RESET-OPS-1", "patient@reset.test");
        jdbc.update(
                "INSERT INTO admin_audit_events (id, actor_email, action, resource_type, resource_id) "
                        + "VALUES (?, ?, ?, ?, ?)",
                id(), ADMIN_EMAIL, "account.created", "account", patientId);
        jdbc.update(
                "INSERT INTO auth_rate_limit_windows "
                        + "(bucket, scope, counter_key, window_started_at, window_seconds, request_count, expires_at) "
                        + "VALUES ('login', 'account', ?, CURRENT_TIMESTAMP, 300, 1, CURRENT_TIMESTAMP)",
                "a".repeat(64));
        jdbc.update(
                "INSERT INTO spring_session "
                        + "(primary_id, session_id, creation_time, last_access_time, max_inactive_interval, expiry_time, principal_name) "
                        + "VALUES (?, ?, ?, ?, 1800, ?, ?)",
                otherSessionPrimaryId, otherSessionId, now, now, now + 1_800_000L, "other@reset.test");
        jdbc.update(
                "INSERT INTO spring_session_attributes (session_primary_id, attribute_name, attribute_bytes) "
                        + "VALUES (?, ?, ?)",
                otherSessionPrimaryId, "other", new byte[] {1});

        return new Fixture(otherSessionPrimaryId);
    }

    private String account(String type, String email, String name) {
        String id = id();
        String prefix = switch (type) {
            case "PATIENT" -> "PT-";
            case "PROVIDER" -> "PR-";
            case "SUPER_ADMIN" -> "SA-";
            default -> throw new IllegalArgumentException("Unexpected account type");
        };
        String publicId = prefix + id.replace("-", "").substring(0, 12).toUpperCase();
        jdbc.update(
                "INSERT INTO platform_accounts "
                        + "(id, public_id, email, display_name, email_verified, email_notifications_enabled, "
                        + "password_reset_verified, password_reset_attempts, account_type, status, created_at, updated_at) "
                        + "VALUES (?, ?, ?, ?, TRUE, TRUE, FALSE, 0, ?, 'ACTIVE', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)",
                id, publicId, email, name, type);
        return id;
    }

    private long recordCount(JsonNode rows, String label) {
        List<Long> matches = new ArrayList<>();
        rows.forEach(row -> {
            if (label.equals(row.path("label").asText())) {
                matches.add(row.path("records").asLong());
            }
        });
        assertThat(matches).as(label).hasSize(1);
        return matches.getFirst();
    }

    private long count(String tableOrCondition) {
        return jdbc.queryForObject("SELECT COUNT(*) FROM " + tableOrCondition, Long.class);
    }

    private static String id() {
        return UUID.randomUUID().toString();
    }

    private record Fixture(String otherSessionPrimaryId) {}

    private record ResetRequest(String confirmation) {}
}

#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${SPRING_DATASOURCE_URL:-}" || -z "${SPRING_DATASOURCE_USERNAME:-}" || -z "${SPRING_DATASOURCE_PASSWORD:-}" ]]; then
    echo "Load the local MedNet database settings first (SPRING_DATASOURCE_URL, SPRING_DATASOURCE_USERNAME, SPRING_DATASOURCE_PASSWORD)." >&2
    echo "Example: set -a; . ./.env; set +a; ./scripts/seed-demo-data.sh" >&2
    exit 1
fi

local_url_re='^jdbc:postgresql://(localhost|127\.0\.0\.1|\[::1\])(:[0-9]+)?/(mednet|mednet_dev)(\?.*)?$'
test_db_url_re='^jdbc:postgresql://.+(:[0-9]+)?/(mednet|mednet_dev)(\?.*)?$'
if [[ ! "$SPRING_DATASOURCE_URL" =~ $local_url_re ]] &&
   [[ "${MEDNET_ALLOW_NONLOCAL_DEMO_SEED:-}" != "YES" || ! "$SPRING_DATASOURCE_URL" =~ $test_db_url_re ]]; then
    echo "Refusing to seed: use localhost with mednet/mednet_dev, or explicitly opt in for a non-local mednet/mednet_dev test database." >&2
    exit 1
fi

if ! command -v psql >/dev/null 2>&1; then
    echo "psql is required. Install the PostgreSQL client and try again." >&2
    exit 1
fi

PGPASSWORD="$SPRING_DATASOURCE_PASSWORD" psql \
    --no-password \
    --set=ON_ERROR_STOP=1 \
    --dbname="${SPRING_DATASOURCE_URL#jdbc:}" \
    --username="$SPRING_DATASOURCE_USERNAME" <<'SQL'
BEGIN;

DO $$
BEGIN
    IF current_database() NOT IN ('mednet', 'mednet_dev') THEN
        RAISE EXCEPTION 'Demo seed is only allowed in mednet or mednet_dev databases';
    END IF;

    IF to_regclass('public.flyway_schema_history') IS NULL THEN
        RAISE EXCEPTION 'MedNet migrations through V22 must be applied before seeding';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM public.flyway_schema_history
        WHERE version = '22' AND success
    ) THEN
        RAISE EXCEPTION 'MedNet migrations through V22 must be applied before seeding';
    END IF;
END;
$$;

-- This BCrypt hash is for the intentionally shared local-only test password.
INSERT INTO platform_accounts (
    id, public_id, email, display_name, password_hash, email_verified,
    account_type, status, created_at, updated_at, email_notifications_enabled
) VALUES
    ('10000000-0000-4000-8000-000000000001', 'AD-DEMO-000001', 'admin@demo.mednet.invalid', 'Demo Operations Admin',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'ADMIN', 'ACTIVE', now(), now(), FALSE),
    ('10000000-0000-4000-8000-000000000002', 'SA-DEMO-000001', 'superadmin@demo.mednet.invalid', 'Demo Super Admin',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'SUPER_ADMIN', 'ACTIVE', now(), now(), FALSE),
    ('20000000-0000-4000-8000-000000000001', 'PT-DEMO-000001', 'amina.patient@demo.mednet.invalid', 'Amina Njoroge',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'PATIENT', 'ACTIVE', now(), now(), FALSE),
    ('20000000-0000-4000-8000-000000000002', 'PT-DEMO-000002', 'brian.patient@demo.mednet.invalid', 'Brian Otieno',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'PATIENT', 'ACTIVE', now(), now(), FALSE),
    ('20000000-0000-4000-8000-000000000003', 'PT-DEMO-000003', 'chao.patient@demo.mednet.invalid', 'Chao Wanjiku',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'PATIENT', 'ACTIVE', now(), now(), FALSE),
    ('30000000-0000-4000-8000-000000000001', 'PR-DEMO-000001', 'grace.provider@demo.mednet.invalid', 'Dr Grace Kamau',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'PROVIDER', 'ACTIVE', now(), now(), FALSE),
    ('30000000-0000-4000-8000-000000000002', 'PR-DEMO-000002', 'daniel.provider@demo.mednet.invalid', 'Dr Daniel Mwangi',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'PROVIDER', 'ACTIVE', now(), now(), FALSE),
    ('30000000-0000-4000-8000-000000000003', 'PR-DEMO-000003', 'fatima.provider@demo.mednet.invalid', 'Dr Fatima Hassan',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'PROVIDER', 'ACTIVE', now(), now(), FALSE),
    ('30000000-0000-4000-8000-000000000004', 'PR-DEMO-000004', 'pending.provider@demo.mednet.invalid', 'Dr Peter Maina',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'PROVIDER', 'ACTIVE', now(), now(), FALSE),
    ('30000000-0000-4000-8000-000000000005', 'PR-DEMO-000005', 'suspended.provider@demo.mednet.invalid', 'Dr Neema Barasa',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'PROVIDER', 'ACTIVE', now(), now(), FALSE),
    ('40000000-0000-4000-8000-000000000001', 'LB-DEMO-000001', 'lab.staff@demo.mednet.invalid', 'Lilian Wekesa',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'LABORATORY', 'ACTIVE', now(), now(), FALSE),
    ('50000000-0000-4000-8000-000000000001', 'HC-DEMO-000001', 'care.staff@demo.mednet.invalid', 'Samuel Kiptoo',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'HOME_CARE', 'ACTIVE', now(), now(), FALSE),
    ('40000000-0000-4000-8000-000000000002', 'LB-DEMO-000002', 'suspended.lab@demo.mednet.invalid', 'Demo Suspended Lab Staff',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', TRUE, 'LABORATORY', 'SUSPENDED', now(), now(), FALSE),
    ('20000000-0000-4000-8000-000000000004', 'PT-DEMO-000004', 'verify.patient@demo.mednet.invalid', 'Demo Unverified Patient',
     '$2y$10$hGDpqf7ohEJ6KvwTcFYO/uHQw4PHrLDUXoC6ZvKqBMIN5v4/fHQ/.', FALSE, 'PATIENT', 'ACTIVE', now(), now(), FALSE)
ON CONFLICT (id) DO UPDATE SET
    public_id = EXCLUDED.public_id,
    email = EXCLUDED.email,
    display_name = EXCLUDED.display_name,
    password_hash = EXCLUDED.password_hash,
    email_verified = EXCLUDED.email_verified,
    account_type = EXCLUDED.account_type,
    status = EXCLUDED.status,
    updated_at = now(),
    email_notifications_enabled = FALSE;

INSERT INTO patient_profiles (id, account_id, full_name, date_of_birth, phone_number, address)
VALUES
    ('21000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', 'Amina Njoroge', '1992-04-17', '+254700000001', 'Demo District, Nairobi, Kenya'),
    ('21000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000002', 'Brian Otieno', '1985-09-03', '+254700000002', 'Demo District, Kisumu, Kenya'),
    ('21000000-0000-4000-8000-000000000003', '20000000-0000-4000-8000-000000000003', 'Chao Wanjiku', '2000-12-11', '+254700000003', 'Demo District, Nakuru, Kenya')
ON CONFLICT (id) DO UPDATE SET
    account_id = EXCLUDED.account_id,
    full_name = EXCLUDED.full_name,
    date_of_birth = EXCLUDED.date_of_birth,
    phone_number = EXCLUDED.phone_number,
    address = EXCLUDED.address,
    updated_at = now();

INSERT INTO provider_applications (
    id, display_name, email, specialty, credential_reference, status, created_at, reviewed_at, reviewed_by
) VALUES
    ('60000000-0000-4000-8000-000000000001', 'Dr Grace Kamau', 'grace.provider@demo.mednet.invalid', 'General Practice', 'DEMO-KE-MD-0001', 'APPROVED', now() - interval '30 days', now() - interval '29 days', 'superadmin@demo.mednet.invalid'),
    ('60000000-0000-4000-8000-000000000002', 'Dr Daniel Mwangi', 'daniel.provider@demo.mednet.invalid', 'Cardiology', 'DEMO-KE-MD-0002', 'APPROVED', now() - interval '25 days', now() - interval '24 days', 'superadmin@demo.mednet.invalid'),
    ('60000000-0000-4000-8000-000000000003', 'Dr Fatima Hassan', 'fatima.provider@demo.mednet.invalid', 'Dermatology', 'DEMO-KE-MD-0003', 'APPROVED', now() - interval '20 days', now() - interval '19 days', 'superadmin@demo.mednet.invalid'),
    ('60000000-0000-4000-8000-000000000004', 'Dr Peter Maina', 'pending.provider@demo.mednet.invalid', 'Family Medicine', 'DEMO-KE-MD-0004', 'PENDING', now() - interval '2 days', NULL, NULL),
    ('60000000-0000-4000-8000-000000000005', 'Dr Asha Barasa', 'rejected.provider@demo.mednet.invalid', 'Paediatrics', 'DEMO-KE-MD-0005', 'REJECTED', now() - interval '15 days', now() - interval '14 days', 'superadmin@demo.mednet.invalid'),
    ('60000000-0000-4000-8000-000000000006', 'Dr Neema Barasa', 'suspended.provider@demo.mednet.invalid', 'Psychiatry', 'DEMO-KE-MD-0006', 'SUSPENDED', now() - interval '35 days', now() - interval '1 day', 'superadmin@demo.mednet.invalid')
ON CONFLICT (id) DO UPDATE SET
    display_name = EXCLUDED.display_name,
    email = EXCLUDED.email,
    specialty = EXCLUDED.specialty,
    credential_reference = EXCLUDED.credential_reference,
    status = EXCLUDED.status,
    created_at = EXCLUDED.created_at,
    reviewed_at = EXCLUDED.reviewed_at,
    reviewed_by = EXCLUDED.reviewed_by;

INSERT INTO admin_audit_events (id, actor_email, action, resource_type, resource_id, created_at)
VALUES
    ('61000000-0000-4000-8000-000000000001', 'superadmin@demo.mednet.invalid', 'provider.application_approved', 'provider', '60000000-0000-4000-8000-000000000001', now() - interval '29 days'),
    ('61000000-0000-4000-8000-000000000002', 'superadmin@demo.mednet.invalid', 'provider.application_rejected', 'provider', '60000000-0000-4000-8000-000000000005', now() - interval '14 days'),
    ('61000000-0000-4000-8000-000000000003', 'superadmin@demo.mednet.invalid', 'provider.application_suspended', 'provider', '60000000-0000-4000-8000-000000000006', now() - interval '1 day')
ON CONFLICT (id) DO UPDATE SET
    actor_email = EXCLUDED.actor_email,
    action = EXCLUDED.action,
    resource_type = EXCLUDED.resource_type,
    resource_id = EXCLUDED.resource_id,
    created_at = EXCLUDED.created_at;

INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, consultation_mode, status, created_at)
VALUES
    ('70000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001', date_trunc('hour', now() + interval '3 days'), date_trunc('hour', now() + interval '3 days') + interval '30 minutes', 'TEXT', 'RESERVED', now()),
    ('70000000-0000-4000-8000-000000000002', '60000000-0000-4000-8000-000000000001', date_trunc('hour', now() + interval '5 days'), date_trunc('hour', now() + interval '5 days') + interval '30 minutes', 'IN_PERSON', 'RESERVED', now()),
    ('70000000-0000-4000-8000-000000000003', '60000000-0000-4000-8000-000000000001', date_trunc('hour', now() + interval '12 days'), date_trunc('hour', now() + interval '12 days') + interval '30 minutes', 'TEXT', 'RESERVED', now()),
    ('70000000-0000-4000-8000-000000000004', '60000000-0000-4000-8000-000000000001', date_trunc('hour', now() + interval '7 days'), date_trunc('hour', now() + interval '7 days') + interval '30 minutes', 'TEXT', 'RESERVED', now()),
    ('70000000-0000-4000-8000-000000000005', '60000000-0000-4000-8000-000000000001', date_trunc('hour', now() + interval '9 days'), date_trunc('hour', now() + interval '9 days') + interval '30 minutes', 'IN_PERSON', 'OPEN', now()),
    ('70000000-0000-4000-8000-000000000006', '60000000-0000-4000-8000-000000000002', date_trunc('hour', now() - interval '20 days'), date_trunc('hour', now() - interval '20 days') + interval '30 minutes', 'TEXT', 'RESERVED', now() - interval '21 days'),
    ('70000000-0000-4000-8000-000000000007', '60000000-0000-4000-8000-000000000002', date_trunc('hour', now() + interval '4 days'), date_trunc('hour', now() + interval '4 days') + interval '30 minutes', 'TEXT', 'OPEN', now()),
    ('70000000-0000-4000-8000-000000000008', '60000000-0000-4000-8000-000000000002', date_trunc('hour', now() + interval '8 days'), date_trunc('hour', now() + interval '8 days') + interval '30 minutes', 'IN_PERSON', 'OPEN', now()),
    ('70000000-0000-4000-8000-000000000009', '60000000-0000-4000-8000-000000000003', date_trunc('hour', now() + interval '6 days'), date_trunc('hour', now() + interval '6 days') + interval '30 minutes', 'TEXT', 'OPEN', now()),
    ('70000000-0000-4000-8000-000000000010', '60000000-0000-4000-8000-000000000003', date_trunc('hour', now() + interval '10 days'), date_trunc('hour', now() + interval '10 days') + interval '30 minutes', 'IN_PERSON', 'OPEN', now()),
    ('70000000-0000-4000-8000-000000000011', '60000000-0000-4000-8000-000000000001', date_trunc('hour', now() + interval '15 days'), date_trunc('hour', now() + interval '15 days') + interval '30 minutes', 'TEXT', 'CLOSED', now()),
    ('70000000-0000-4000-8000-000000000012', '60000000-0000-4000-8000-000000000002', date_trunc('hour', now() + interval '11 days'), date_trunc('hour', now() + interval '11 days') + interval '30 minutes', 'TEXT', 'OPEN', now()),
    ('70000000-0000-4000-8000-000000000013', '60000000-0000-4000-8000-000000000003', date_trunc('hour', now() + interval '13 days'), date_trunc('hour', now() + interval '13 days') + interval '30 minutes', 'IN_PERSON', 'OPEN', now())
ON CONFLICT (id) DO UPDATE SET
    provider_application_id = EXCLUDED.provider_application_id,
    starts_at = EXCLUDED.starts_at,
    ends_at = EXCLUDED.ends_at,
    consultation_mode = EXCLUDED.consultation_mode,
    status = EXCLUDED.status;

INSERT INTO appointments (
    id, patient_account_id, provider_application_id, availability_slot_id,
    requested_availability_slot_id, reschedule_requested_by_email, status, created_at, updated_at
) VALUES
    ('80000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001', '70000000-0000-4000-8000-000000000001', NULL, NULL, 'CONFIRMED', now() - interval '1 day', now() - interval '1 day'),
    ('80000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000002', '60000000-0000-4000-8000-000000000001', '70000000-0000-4000-8000-000000000004', NULL, NULL, 'PENDING', now() - interval '2 hours', now() - interval '2 hours'),
    ('80000000-0000-4000-8000-000000000003', '20000000-0000-4000-8000-000000000003', '60000000-0000-4000-8000-000000000002', '70000000-0000-4000-8000-000000000006', NULL, NULL, 'COMPLETED', now() - interval '21 days', now() - interval '20 days'),
    ('80000000-0000-4000-8000-000000000004', '20000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001', '70000000-0000-4000-8000-000000000002', '70000000-0000-4000-8000-000000000003', 'amina.patient@demo.mednet.invalid', 'RESCHEDULE_REQUESTED', now() - interval '3 days', now() - interval '1 hour'),
    ('80000000-0000-4000-8000-000000000005', '20000000-0000-4000-8000-000000000002', '60000000-0000-4000-8000-000000000002', '70000000-0000-4000-8000-000000000012', NULL, NULL, 'DECLINED', now() - interval '4 days', now() - interval '3 days'),
    ('80000000-0000-4000-8000-000000000006', '20000000-0000-4000-8000-000000000003', '60000000-0000-4000-8000-000000000003', '70000000-0000-4000-8000-000000000013', NULL, NULL, 'CANCELLED', now() - interval '5 days', now() - interval '4 days')
ON CONFLICT (id) DO UPDATE SET
    patient_account_id = EXCLUDED.patient_account_id,
    provider_application_id = EXCLUDED.provider_application_id,
    availability_slot_id = EXCLUDED.availability_slot_id,
    requested_availability_slot_id = EXCLUDED.requested_availability_slot_id,
    reschedule_requested_by_email = EXCLUDED.reschedule_requested_by_email,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

INSERT INTO patient_provider_record_consents (
    id, patient_account_id, provider_application_id, status, granted_at, revoked_at, created_at, updated_at
) VALUES
    ('90000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001', 'GRANTED', now() - interval '10 days', NULL, now() - interval '10 days', now()),
    ('90000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000003', '60000000-0000-4000-8000-000000000002', 'REVOKED', now() - interval '25 days', now() - interval '2 days', now() - interval '25 days', now())
ON CONFLICT (id) DO UPDATE SET
    patient_account_id = EXCLUDED.patient_account_id,
    provider_application_id = EXCLUDED.provider_application_id,
    status = EXCLUDED.status,
    granted_at = EXCLUDED.granted_at,
    revoked_at = EXCLUDED.revoked_at,
    updated_at = now();

INSERT INTO clinical_records (
    id, patient_account_id, author_account_id, provider_application_id, category,
    title, clinical_code, summary, effective_at, created_at
) VALUES
    ('a0000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001',
     'ENCOUNTER_SUMMARY', 'Demo consultation summary', 'DEMO-ENCOUNTER-001', 'Synthetic demo record: routine consultation example. No real patient information.', now() - interval '1 day', now() - interval '1 day'),
    ('a0000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', NULL,
     'VITAL', 'Demo blood pressure reading', 'DEMO-VITAL-001', 'Synthetic demo measurement recorded for testing only.', now() - interval '2 days', now() - interval '2 days'),
    ('a0000000-0000-4000-8000-000000000003', '20000000-0000-4000-8000-000000000003', '30000000-0000-4000-8000-000000000002', '60000000-0000-4000-8000-000000000002',
     'ENCOUNTER_SUMMARY', 'Completed demo consultation', 'DEMO-ENCOUNTER-002', 'Synthetic demo record: completed consultation example. No real patient information.', now() - interval '20 days', now() - interval '20 days'),
    ('a0000000-0000-4000-8000-000000000004', '20000000-0000-4000-8000-000000000003', '30000000-0000-4000-8000-000000000002', '60000000-0000-4000-8000-000000000002',
     'LAB_RESULT', 'Released demo laboratory result', 'DEMO-LAB-001', 'Synthetic demo result released for workflow testing only.', now() - interval '5 days', now() - interval '5 days'),
    ('a0000000-0000-4000-8000-000000000005', '20000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001',
     'DIAGNOSIS', 'Demo diagnosis entry', 'DEMO-DX-001', 'Synthetic placeholder for diagnosis display and search testing only.', now() - interval '3 days', now() - interval '3 days'),
    ('a0000000-0000-4000-8000-000000000006', '20000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001',
     'PRESCRIPTION', 'Demo prescription entry', 'DEMO-RX-001', 'Synthetic placeholder for prescription display testing only; not a real prescription.', now() - interval '3 days', now() - interval '3 days'),
    ('a0000000-0000-4000-8000-000000000007', '20000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001',
     'ALLERGY', 'Demo allergy entry', 'DEMO-ALLERGY-001', 'Synthetic placeholder for allergy history display testing only.', now() - interval '6 days', now() - interval '6 days'),
    ('a0000000-0000-4000-8000-000000000008', '20000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001',
     'MEDICAL_HISTORY', 'Demo medical history entry', 'DEMO-HISTORY-001', 'Synthetic placeholder for medical history display testing only.', now() - interval '8 days', now() - interval '8 days'),
    ('a0000000-0000-4000-8000-000000000009', '20000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001',
     'DOCUMENT', 'Demo document reference', 'DEMO-DOC-001', 'Text-only synthetic document reference; no file is attached.', now() - interval '8 days', now() - interval '8 days'),
    ('a0000000-0000-4000-8000-000000000010', '20000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001',
     'MEDICATION', 'Demo medication record', 'DEMO-MED-001', 'Synthetic medication timeline placeholder for display testing only.', now() - interval '3 days', now() - interval '3 days')
ON CONFLICT (id) DO UPDATE SET
    patient_account_id = EXCLUDED.patient_account_id,
    author_account_id = EXCLUDED.author_account_id,
    provider_application_id = EXCLUDED.provider_application_id,
    category = EXCLUDED.category,
    title = EXCLUDED.title,
    clinical_code = EXCLUDED.clinical_code,
    summary = EXCLUDED.summary,
    effective_at = EXCLUDED.effective_at;

INSERT INTO patient_vitals (
    id, patient_account_id, author_account_id, metric, reading_value, unit, recorded_at, source, clinical_record_id, created_at
) VALUES
    ('a1000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001',
     'Blood pressure systolic', 118, 'mmHg', now() - interval '2 days', 'PATIENT_REPORTED', 'a0000000-0000-4000-8000-000000000002', now() - interval '2 days'),
    ('a1000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001',
     'Blood pressure diastolic', 76, 'mmHg', now() - interval '2 days', 'PATIENT_REPORTED', 'a0000000-0000-4000-8000-000000000002', now() - interval '2 days')
ON CONFLICT (id) DO UPDATE SET
    patient_account_id = EXCLUDED.patient_account_id,
    author_account_id = EXCLUDED.author_account_id,
    metric = EXCLUDED.metric,
    reading_value = EXCLUDED.reading_value,
    unit = EXCLUDED.unit,
    recorded_at = EXCLUDED.recorded_at,
    clinical_record_id = EXCLUDED.clinical_record_id;

INSERT INTO patient_conversations (id, patient_account_id, provider_application_id, created_at, updated_at)
VALUES
    ('b0000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', '60000000-0000-4000-8000-000000000001', now() - interval '10 days', now())
ON CONFLICT (id) DO UPDATE SET
    patient_account_id = EXCLUDED.patient_account_id,
    provider_application_id = EXCLUDED.provider_application_id,
    updated_at = now();

INSERT INTO patient_messages (id, conversation_id, sender_account_id, body, created_at)
VALUES
    ('b1000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', 'Demo message: I would like to confirm my upcoming appointment.', now() - interval '2 hours'),
    ('b1000000-0000-4000-8000-000000000002', 'b0000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', 'Demo reply: your appointment is confirmed.', now() - interval '1 hour')
ON CONFLICT (id) DO UPDATE SET
    conversation_id = EXCLUDED.conversation_id,
    sender_account_id = EXCLUDED.sender_account_id,
    body = EXCLUDED.body,
    created_at = EXCLUDED.created_at;

INSERT INTO consultations (id, appointment_id, status, opened_at, ended_at, outcome_record_id)
VALUES
    ('c0000000-0000-4000-8000-000000000001', '80000000-0000-4000-8000-000000000001', 'OPEN', now() - interval '30 minutes', NULL, NULL),
    ('c0000000-0000-4000-8000-000000000002', '80000000-0000-4000-8000-000000000003', 'ENDED', now() - interval '20 days', now() - interval '20 days' + interval '30 minutes', 'a0000000-0000-4000-8000-000000000003')
ON CONFLICT (id) DO UPDATE SET
    appointment_id = EXCLUDED.appointment_id,
    status = EXCLUDED.status,
    opened_at = EXCLUDED.opened_at,
    ended_at = EXCLUDED.ended_at,
    outcome_record_id = EXCLUDED.outcome_record_id;

INSERT INTO consultation_messages (id, consultation_id, sender_account_id, body, created_at)
VALUES
    ('c1000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', 'Demo consultation: hello, I am ready for my appointment.', now() - interval '20 minutes'),
    ('c1000000-0000-4000-8000-000000000002', 'c0000000-0000-4000-8000-000000000001', '30000000-0000-4000-8000-000000000001', 'Demo consultation: thank you, we can begin.', now() - interval '15 minutes')
ON CONFLICT (id) DO UPDATE SET
    consultation_id = EXCLUDED.consultation_id,
    sender_account_id = EXCLUDED.sender_account_id,
    body = EXCLUDED.body;

INSERT INTO medication_schedules (
    id, patient_account_id, medication_name, dose, reminder_time, time_zone, start_date, end_date, next_reminder_at, status, created_at, updated_at
)
VALUES
    ('d0000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', 'Demo medication A', '1 tablet (synthetic test data)', '09:00', 'Africa/Nairobi', current_date - 10, current_date + 20, now() + interval '1 day', 'ACTIVE', now() - interval '10 days', now()),
    ('d0000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000001', 'Demo medication B', 'Stopped demo schedule', '18:00', 'Africa/Nairobi', current_date - 45, current_date - 15, now() - interval '15 days', 'STOPPED', now() - interval '45 days', now())
ON CONFLICT (id) DO UPDATE SET
    patient_account_id = EXCLUDED.patient_account_id,
    medication_name = EXCLUDED.medication_name,
    dose = EXCLUDED.dose,
    reminder_time = EXCLUDED.reminder_time,
    time_zone = EXCLUDED.time_zone,
    start_date = EXCLUDED.start_date,
    end_date = EXCLUDED.end_date,
    next_reminder_at = EXCLUDED.next_reminder_at,
    status = EXCLUDED.status,
    updated_at = now();

INSERT INTO medication_dose_logs (id, schedule_id, dose_date, taken_at)
VALUES
    ('d1000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-000000000001', current_date - 1, now() - interval '1 day')
ON CONFLICT (id) DO UPDATE SET
    schedule_id = EXCLUDED.schedule_id,
    dose_date = EXCLUDED.dose_date,
    taken_at = EXCLUDED.taken_at;

INSERT INTO patient_service_requests (
    id, patient_account_id, request_type, requested_service, location_description,
    assigned_staff_account_id, scheduled_at, status, created_at, updated_at
) VALUES
    ('e0000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', 'LABORATORY', 'Demo blood panel', 'Demo District, Nairobi',
     '40000000-0000-4000-8000-000000000001', NULL, 'IN_PROGRESS', now() - interval '2 days', now()),
    ('e0000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000003', 'LABORATORY', 'Demo wellness panel', 'Demo District, Nakuru',
     '40000000-0000-4000-8000-000000000001', NULL, 'RESOLVED', now() - interval '8 days', now() - interval '4 days'),
    ('e0000000-0000-4000-8000-000000000003', '20000000-0000-4000-8000-000000000002', 'HOME_CARE', 'Demo home visit', 'Demo District, Kisumu',
     '50000000-0000-4000-8000-000000000001', date_trunc('hour', now() + interval '2 days'), 'IN_PROGRESS', now() - interval '3 days', now()),
    ('e0000000-0000-4000-8000-000000000004', '20000000-0000-4000-8000-000000000001', 'HOME_CARE', 'Demo home-care assessment', 'Demo District, Nairobi',
     NULL, NULL, 'OPEN', now() - interval '1 day', now()),
    ('e0000000-0000-4000-8000-000000000005', '20000000-0000-4000-8000-000000000002', 'LABORATORY', 'Demo repeat wellness panel', 'Demo District, Kisumu',
     '40000000-0000-4000-8000-000000000001', NULL, 'IN_PROGRESS', now() - interval '3 days', now()),
    ('e0000000-0000-4000-8000-000000000006', '20000000-0000-4000-8000-000000000003', 'HOME_CARE', 'Cancelled demo home visit', 'Demo District, Nakuru',
     '50000000-0000-4000-8000-000000000001', NULL, 'CANCELLED', now() - interval '9 days', now() - interval '8 days'),
    ('e0000000-0000-4000-8000-000000000007', '20000000-0000-4000-8000-000000000001', 'HOME_CARE', 'Completed demo home visit', 'Demo District, Nairobi',
     '50000000-0000-4000-8000-000000000001', date_trunc('hour', now() - interval '6 days'), 'RESOLVED', now() - interval '10 days', now() - interval '6 days')
ON CONFLICT (id) DO UPDATE SET
    patient_account_id = EXCLUDED.patient_account_id,
    request_type = EXCLUDED.request_type,
    requested_service = EXCLUDED.requested_service,
    location_description = EXCLUDED.location_description,
    assigned_staff_account_id = EXCLUDED.assigned_staff_account_id,
    scheduled_at = EXCLUDED.scheduled_at,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

INSERT INTO laboratory_results (
    id, request_id, patient_account_id, author_account_id, summary, status,
    reviewer_account_id, reviewed_at, created_at
) VALUES
    ('e1000000-0000-4000-8000-000000000001', 'e0000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001',
     '40000000-0000-4000-8000-000000000001', 'Synthetic demo result awaiting provider review.', 'PENDING_REVIEW', NULL, NULL, now() - interval '1 day'),
    ('e1000000-0000-4000-8000-000000000002', 'e0000000-0000-4000-8000-000000000002', '20000000-0000-4000-8000-000000000003',
     '40000000-0000-4000-8000-000000000001', 'Synthetic demo result released for workflow testing only.', 'RELEASED',
     '30000000-0000-4000-8000-000000000002', now() - interval '4 days', now() - interval '5 days'),
    ('e1000000-0000-4000-8000-000000000003', 'e0000000-0000-4000-8000-000000000005', '20000000-0000-4000-8000-000000000002',
     '40000000-0000-4000-8000-000000000001', 'Synthetic demo result returned for additional laboratory review.', 'RETURNED',
     '30000000-0000-4000-8000-000000000001', now() - interval '1 day', now() - interval '2 days')
ON CONFLICT (id) DO UPDATE SET
    request_id = EXCLUDED.request_id,
    patient_account_id = EXCLUDED.patient_account_id,
    author_account_id = EXCLUDED.author_account_id,
    summary = EXCLUDED.summary,
    status = EXCLUDED.status,
    reviewer_account_id = EXCLUDED.reviewer_account_id,
    reviewed_at = EXCLUDED.reviewed_at,
    created_at = EXCLUDED.created_at;

INSERT INTO service_requests (id, reference_id, request_type, requester_email, status, created_at, updated_at)
VALUES
    ('f0000000-0000-4000-8000-000000000001', 'DEMO-APPT-001', 'APPOINTMENT', 'amina.patient@demo.mednet.invalid', 'IN_PROGRESS', now() - interval '1 day', now()),
    ('f0000000-0000-4000-8000-000000000002', 'DEMO-LAB-001', 'LABORATORY', 'amina.patient@demo.mednet.invalid', 'IN_PROGRESS', now() - interval '2 days', now()),
    ('f0000000-0000-4000-8000-000000000003', 'DEMO-HOME-001', 'HOME_CARE', 'brian.patient@demo.mednet.invalid', 'OPEN', now() - interval '3 days', now()),
    ('f0000000-0000-4000-8000-000000000004', 'DEMO-LAB-002', 'LABORATORY', 'chao.patient@demo.mednet.invalid', 'RESOLVED', now() - interval '8 days', now() - interval '4 days'),
    ('f0000000-0000-4000-8000-000000000005', 'DEMO-HOME-002', 'HOME_CARE', 'chao.patient@demo.mednet.invalid', 'CANCELLED', now() - interval '9 days', now() - interval '8 days')
ON CONFLICT (id) DO UPDATE SET
    reference_id = EXCLUDED.reference_id,
    request_type = EXCLUDED.request_type,
    requester_email = EXCLUDED.requester_email,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

INSERT INTO user_notifications (id, recipient_account_id, event_key, event_type, title, resource_type, resource_id, created_at, read_at)
VALUES
    ('f1000000-0000-4000-8000-000000000001', '20000000-0000-4000-8000-000000000001', 'demo:appointment:confirmed', 'APPOINTMENT_CONFIRMED', 'Demo appointment confirmed', 'appointment', '80000000-0000-4000-8000-000000000001', now() - interval '1 day', NULL),
    ('f1000000-0000-4000-8000-000000000002', '40000000-0000-4000-8000-000000000001', 'demo:lab:assigned', 'SERVICE_REQUEST_ASSIGNED', 'Demo laboratory request assigned', 'service_request', 'e0000000-0000-4000-8000-000000000001', now() - interval '2 days', NULL),
    ('f1000000-0000-4000-8000-000000000003', '20000000-0000-4000-8000-000000000001', 'demo:message:read', 'MESSAGE_RECEIVED', 'Demo message already read', 'conversation', 'b0000000-0000-4000-8000-000000000001', now() - interval '3 days', now() - interval '2 days')
ON CONFLICT (id) DO UPDATE SET
    recipient_account_id = EXCLUDED.recipient_account_id,
    event_key = EXCLUDED.event_key,
    event_type = EXCLUDED.event_type,
    title = EXCLUDED.title,
    resource_type = EXCLUDED.resource_type,
    resource_id = EXCLUDED.resource_id,
    created_at = EXCLUDED.created_at,
    read_at = EXCLUDED.read_at;

COMMIT;

SELECT 'Demo data seeded. All demo accounts use password 000000000000.' AS result;
SQL

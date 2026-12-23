-- Demonstration open times for two test provider accounts (confirmed as test accounts by the owner).
-- Matched by record ID, so this does nothing on any other database, and it skips overlapping times.
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000001', p.id, TIMESTAMP WITH TIME ZONE '2026-12-28 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2026-12-28 11:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2026-12-28 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2026-12-28 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000002', p.id, TIMESTAMP WITH TIME ZONE '2026-12-29 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2026-12-29 15:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2026-12-29 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2026-12-29 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000003', p.id, TIMESTAMP WITH TIME ZONE '2026-12-31 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2026-12-31 11:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2026-12-31 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2026-12-31 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000004', p.id, TIMESTAMP WITH TIME ZONE '2027-01-01 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-01 15:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-01 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-01 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000005', p.id, TIMESTAMP WITH TIME ZONE '2027-01-04 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-04 11:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-04 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-04 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000006', p.id, TIMESTAMP WITH TIME ZONE '2027-01-05 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-05 15:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-05 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-05 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000007', p.id, TIMESTAMP WITH TIME ZONE '2027-01-07 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-07 11:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-07 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-07 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000008', p.id, TIMESTAMP WITH TIME ZONE '2027-01-08 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-08 15:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-08 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-08 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000009', p.id, TIMESTAMP WITH TIME ZONE '2027-01-11 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-11 11:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-11 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-11 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000010', p.id, TIMESTAMP WITH TIME ZONE '2027-01-12 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-12 15:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-12 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-12 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000011', p.id, TIMESTAMP WITH TIME ZONE '2027-01-14 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-14 11:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-14 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-14 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000012', p.id, TIMESTAMP WITH TIME ZONE '2027-01-15 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-15 15:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-15 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-15 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000013', p.id, TIMESTAMP WITH TIME ZONE '2027-01-18 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-18 11:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-18 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-18 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000014', p.id, TIMESTAMP WITH TIME ZONE '2027-01-19 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-19 15:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-19 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-19 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000015', p.id, TIMESTAMP WITH TIME ZONE '2027-01-21 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-21 11:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-21 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-21 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000016', p.id, TIMESTAMP WITH TIME ZONE '2027-01-22 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-22 15:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-22 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-22 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000017', p.id, TIMESTAMP WITH TIME ZONE '2027-01-25 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-25 11:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-25 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-25 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000018', p.id, TIMESTAMP WITH TIME ZONE '2027-01-26 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-26 15:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-26 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-26 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000019', p.id, TIMESTAMP WITH TIME ZONE '2027-01-28 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-28 11:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-28 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-28 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000020', p.id, TIMESTAMP WITH TIME ZONE '2027-01-29 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-29 15:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-29 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-29 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000021', p.id, TIMESTAMP WITH TIME ZONE '2027-02-01 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-01 11:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-01 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-01 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000022', p.id, TIMESTAMP WITH TIME ZONE '2027-02-02 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-02 15:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-02 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-02 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000023', p.id, TIMESTAMP WITH TIME ZONE '2027-02-04 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-04 11:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-04 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-04 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000024', p.id, TIMESTAMP WITH TIME ZONE '2027-02-05 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-05 15:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-05 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-05 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000025', p.id, TIMESTAMP WITH TIME ZONE '2027-02-08 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-08 11:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-08 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-08 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000026', p.id, TIMESTAMP WITH TIME ZONE '2027-02-09 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-09 15:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-09 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-09 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000027', p.id, TIMESTAMP WITH TIME ZONE '2027-02-11 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-11 11:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-11 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-11 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000028', p.id, TIMESTAMP WITH TIME ZONE '2027-02-12 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-12 15:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-12 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-12 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000029', p.id, TIMESTAMP WITH TIME ZONE '2027-02-15 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-15 11:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-15 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-15 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000030', p.id, TIMESTAMP WITH TIME ZONE '2027-02-16 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-16 15:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-16 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-16 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000031', p.id, TIMESTAMP WITH TIME ZONE '2027-02-18 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-18 11:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-18 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-18 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000032', p.id, TIMESTAMP WITH TIME ZONE '2027-02-19 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-19 15:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-19 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-19 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000033', p.id, TIMESTAMP WITH TIME ZONE '2027-02-22 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-22 11:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-22 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-22 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000034', p.id, TIMESTAMP WITH TIME ZONE '2027-02-23 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-23 15:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-23 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-23 15:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000035', p.id, TIMESTAMP WITH TIME ZONE '2027-02-25 11:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-25 11:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '0f67ba40-ae68-48ec-8f5e-454983c3dfbf' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-25 11:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-25 11:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '72000000-0000-4000-8000-000000000036', p.id, TIMESTAMP WITH TIME ZONE '2027-02-26 15:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-26 15:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '9b5a80a5-42ba-4db2-ab78-e8d42030b91a' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-26 15:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-26 15:00:00+00:00');

-- Demonstration open times for the three seeded demo doctors, because the seeded ones have passed.
-- Each row is inserted only where that demo account exists and has no time overlapping it, so this does
-- nothing on a database without the demo data and never offers times for a real provider.
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000001', p.id, TIMESTAMP WITH TIME ZONE '2026-12-28 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2026-12-28 09:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2026-12-28 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2026-12-28 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000002', p.id, TIMESTAMP WITH TIME ZONE '2026-12-29 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2026-12-29 10:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2026-12-29 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2026-12-29 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000003', p.id, TIMESTAMP WITH TIME ZONE '2026-12-30 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2026-12-30 09:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2026-12-30 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2026-12-30 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000004', p.id, TIMESTAMP WITH TIME ZONE '2026-12-30 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2026-12-30 14:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2026-12-30 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2026-12-30 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000005', p.id, TIMESTAMP WITH TIME ZONE '2026-12-31 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2026-12-31 10:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2026-12-31 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2026-12-31 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000006', p.id, TIMESTAMP WITH TIME ZONE '2027-01-01 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-01 14:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-01 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-01 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000007', p.id, TIMESTAMP WITH TIME ZONE '2027-01-04 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-04 09:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-04 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-04 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000008', p.id, TIMESTAMP WITH TIME ZONE '2027-01-05 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-05 10:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-05 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-05 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000009', p.id, TIMESTAMP WITH TIME ZONE '2027-01-06 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-06 09:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-06 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-06 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000010', p.id, TIMESTAMP WITH TIME ZONE '2027-01-06 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-06 14:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-06 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-06 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000011', p.id, TIMESTAMP WITH TIME ZONE '2027-01-07 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-07 10:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-07 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-07 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000012', p.id, TIMESTAMP WITH TIME ZONE '2027-01-08 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-08 14:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-08 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-08 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000013', p.id, TIMESTAMP WITH TIME ZONE '2027-01-11 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-11 09:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-11 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-11 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000014', p.id, TIMESTAMP WITH TIME ZONE '2027-01-12 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-12 10:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-12 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-12 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000015', p.id, TIMESTAMP WITH TIME ZONE '2027-01-13 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-13 09:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-13 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-13 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000016', p.id, TIMESTAMP WITH TIME ZONE '2027-01-13 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-13 14:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-13 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-13 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000017', p.id, TIMESTAMP WITH TIME ZONE '2027-01-14 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-14 10:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-14 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-14 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000018', p.id, TIMESTAMP WITH TIME ZONE '2027-01-15 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-15 14:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-15 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-15 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000019', p.id, TIMESTAMP WITH TIME ZONE '2027-01-18 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-18 09:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-18 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-18 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000020', p.id, TIMESTAMP WITH TIME ZONE '2027-01-19 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-19 10:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-19 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-19 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000021', p.id, TIMESTAMP WITH TIME ZONE '2027-01-20 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-20 09:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-20 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-20 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000022', p.id, TIMESTAMP WITH TIME ZONE '2027-01-20 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-20 14:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-20 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-20 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000023', p.id, TIMESTAMP WITH TIME ZONE '2027-01-21 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-21 10:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-21 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-21 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000024', p.id, TIMESTAMP WITH TIME ZONE '2027-01-22 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-22 14:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-22 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-22 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000025', p.id, TIMESTAMP WITH TIME ZONE '2027-01-25 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-25 09:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-25 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-25 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000026', p.id, TIMESTAMP WITH TIME ZONE '2027-01-26 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-26 10:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-26 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-26 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000027', p.id, TIMESTAMP WITH TIME ZONE '2027-01-27 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-27 09:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-27 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-27 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000028', p.id, TIMESTAMP WITH TIME ZONE '2027-01-27 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-27 14:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-27 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-27 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000029', p.id, TIMESTAMP WITH TIME ZONE '2027-01-28 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-28 10:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-28 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-28 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000030', p.id, TIMESTAMP WITH TIME ZONE '2027-01-29 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-01-29 14:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-01-29 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-01-29 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000031', p.id, TIMESTAMP WITH TIME ZONE '2027-02-01 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-01 09:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-01 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-01 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000032', p.id, TIMESTAMP WITH TIME ZONE '2027-02-02 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-02 10:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-02 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-02 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000033', p.id, TIMESTAMP WITH TIME ZONE '2027-02-03 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-03 09:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-03 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-03 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000034', p.id, TIMESTAMP WITH TIME ZONE '2027-02-03 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-03 14:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-03 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-03 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000035', p.id, TIMESTAMP WITH TIME ZONE '2027-02-04 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-04 10:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-04 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-04 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000036', p.id, TIMESTAMP WITH TIME ZONE '2027-02-05 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-05 14:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-05 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-05 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000037', p.id, TIMESTAMP WITH TIME ZONE '2027-02-08 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-08 09:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-08 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-08 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000038', p.id, TIMESTAMP WITH TIME ZONE '2027-02-09 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-09 10:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-09 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-09 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000039', p.id, TIMESTAMP WITH TIME ZONE '2027-02-10 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-10 09:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-10 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-10 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000040', p.id, TIMESTAMP WITH TIME ZONE '2027-02-10 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-10 14:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-10 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-10 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000041', p.id, TIMESTAMP WITH TIME ZONE '2027-02-11 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-11 10:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-11 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-11 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000042', p.id, TIMESTAMP WITH TIME ZONE '2027-02-12 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-12 14:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-12 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-12 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000043', p.id, TIMESTAMP WITH TIME ZONE '2027-02-15 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-15 09:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-15 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-15 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000044', p.id, TIMESTAMP WITH TIME ZONE '2027-02-16 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-16 10:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-16 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-16 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000045', p.id, TIMESTAMP WITH TIME ZONE '2027-02-17 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-17 09:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-17 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-17 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000046', p.id, TIMESTAMP WITH TIME ZONE '2027-02-17 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-17 14:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-17 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-17 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000047', p.id, TIMESTAMP WITH TIME ZONE '2027-02-18 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-18 10:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-18 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-18 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000048', p.id, TIMESTAMP WITH TIME ZONE '2027-02-19 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-19 14:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-19 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-19 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000049', p.id, TIMESTAMP WITH TIME ZONE '2027-02-22 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-22 09:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-22 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-22 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000050', p.id, TIMESTAMP WITH TIME ZONE '2027-02-23 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-23 10:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-23 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-23 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000051', p.id, TIMESTAMP WITH TIME ZONE '2027-02-24 09:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-24 09:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000001' AND p.email = 'grace.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-24 09:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-24 09:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000052', p.id, TIMESTAMP WITH TIME ZONE '2027-02-24 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-24 14:30:00+00:00', 'OPEN', 'TEXT'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-24 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-24 14:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000053', p.id, TIMESTAMP WITH TIME ZONE '2027-02-25 10:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-25 10:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000002' AND p.email = 'daniel.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-25 10:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-25 10:00:00+00:00');
INSERT INTO provider_availability_slots (id, provider_application_id, starts_at, ends_at, status, consultation_mode)
SELECT '71000000-0000-4000-8000-000000000054', p.id, TIMESTAMP WITH TIME ZONE '2027-02-26 14:00:00+00:00', TIMESTAMP WITH TIME ZONE '2027-02-26 14:30:00+00:00', 'OPEN', 'IN_PERSON'
FROM provider_applications p
WHERE p.id = '60000000-0000-4000-8000-000000000003' AND p.email = 'fatima.provider@demo.mednet.invalid' AND p.status = 'APPROVED'
  AND NOT EXISTS (SELECT 1 FROM provider_availability_slots s WHERE s.provider_application_id = p.id
      AND s.status <> 'CLOSED' AND s.starts_at < TIMESTAMP WITH TIME ZONE '2027-02-26 14:30:00+00:00' AND s.ends_at > TIMESTAMP WITH TIME ZONE '2027-02-26 14:00:00+00:00');

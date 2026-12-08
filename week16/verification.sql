-- INFOMAN1 Week 16 — Database Integration Verification, Report Check & EXPLAIN
-- Prerequisites: create fresh disposable DB (e.g., infoman1_week16_f4) and run:
--   1) week13/schema.sql
--   2) week13/seed.sql
--   3) week13/views.sql

-- Add a zero-appointment veterinarian fixture to verify LEFT JOIN cardinality
INSERT INTO clinic_veterinarians (vet_id, first_name, last_name, specialization, appointment_count, version)
VALUES (4, 'Nora', 'Tan', 'Cardiology', 0, 0);

-- 1. Report verification: zero-related-row and multiple-related-row fixtures
--    COUNT(a.appointment_id) returns 0 for Nora Tan (not 1 from COUNT(*)).
SELECT '--- 1A. LEFT JOIN Report (COUNT(child.id) vs COUNT(*)) ---' AS check_name;
SELECT
    v.vet_id,
    CONCAT(v.first_name, ' ', v.last_name) AS veterinarian_name,
    COUNT(a.appointment_id) AS actual_appointments,
    COUNT(*) AS raw_join_rows
FROM clinic_veterinarians v
LEFT JOIN clinic_appointments a ON a.vet_id = v.vet_id
GROUP BY v.vet_id, v.first_name, v.last_name
ORDER BY v.vet_id;

--    Filter in ON preserves unmatched parent (Nora Tan stays with count 0);
--    putting the filter in WHERE would drop Nora Tan.
SELECT '--- 1B. Filter in ON vs WHERE (Preserves zero-match parent) ---' AS check_name;
SELECT
    v.vet_id,
    CONCAT(v.first_name, ' ', v.last_name) AS veterinarian_name,
    COUNT(a.appointment_id) AS dec10_to_14_appointments
FROM clinic_veterinarians v
LEFT JOIN clinic_appointments a
    ON a.vet_id = v.vet_id
    AND a.appointment_date BETWEEN '2026-12-10' AND '2026-12-14'
GROUP BY v.vet_id, v.first_name, v.last_name
ORDER BY v.vet_id;

-- 2. Constraint rejection checks (run with --force to record errors and continue)
SELECT '--- 2A. Duplicate UNIQUE pet name (expected ERROR 1062) ---' AS check_name;
INSERT INTO clinic_pets (name, species, age, owner_id) VALUES ('Mochi', 'Dog', 2, 1);

SELECT '--- 2B. Invalid FOREIGN KEY owner_id=999 (expected ERROR 1452) ---' AS check_name;
INSERT INTO clinic_pets (name, species, age, owner_id) VALUES ('InvalidFkPet', 'Cat', 1, 999);

SELECT '--- 2C. Negative CHECK age=-1 (expected ERROR 3819) ---' AS check_name;
INSERT INTO clinic_pets (name, species, age, owner_id) VALUES ('NegativePet', 'Dog', -1, 1);

-- 3. EXPLAIN query plan on joined/filtered pet-owner lookup
SELECT '--- 3. EXPLAIN Join + Species Filter ---' AS check_name;
EXPLAIN
SELECT p.pet_id, p.name, p.species, p.age, o.first_name, o.last_name
FROM clinic_pets p
JOIN clinic_owners o ON o.owner_id = p.owner_id
WHERE p.species = 'Dog'
ORDER BY p.pet_id;

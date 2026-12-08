-- INFOMAN1 Week 14 — Reliable Transactions, Savepoint, and Post-Write Failure Rollback
-- Prerequisites: create a fresh disposable database (e.g., infoman1_week14_f2) and run:
--   1) week13/schema.sql
--   2) week13/seed.sql
--   3) week13/views.sql
-- Seeded baseline expected before running:
--   clinic_appointments: 4 rows (vet_id=1 has 2, vet_id=2 has 1, vet_id=3 has 1)
--   clinic_veterinarians: vet_id=1 appointment_count=2, vet_id=2 appointment_count=1

-- ============================================================================
-- SCENARIO A: Successful Multi-Record Atomic Commit
-- ============================================================================
SELECT '--- SCENARIO A: BEFORE COMMIT ---' AS step;
SELECT COUNT(*) AS appt_count FROM clinic_appointments;
SELECT vet_id, appointment_count FROM clinic_veterinarians WHERE vet_id = 1;

START TRANSACTION;
SELECT vet_id, appointment_count FROM clinic_veterinarians WHERE vet_id = 1 FOR UPDATE;
INSERT INTO clinic_appointments (appointment_date, reason_for_visit, pet_id, vet_id)
VALUES ('2026-12-20', 'Week 14 SQL commit demo', 1, 1);
UPDATE clinic_veterinarians SET appointment_count = appointment_count + 1 WHERE vet_id = 1;
SELECT ROW_COUNT() AS vet_rows_updated;
COMMIT;

SELECT '--- SCENARIO A: AFTER COMMIT ---' AS step;
SELECT COUNT(*) AS appt_count FROM clinic_appointments;
SELECT vet_id, appointment_count FROM clinic_veterinarians WHERE vet_id = 1;

-- ============================================================================
-- SCENARIO B: Savepoint Partial Rollback vs. Full Rollback
-- ============================================================================
SELECT '--- SCENARIO B: BEFORE SAVEPOINT TEST ---' AS step;
SELECT COUNT(*) AS appt_count FROM clinic_appointments;
SELECT vet_id, appointment_count FROM clinic_veterinarians WHERE vet_id = 2;

START TRANSACTION;
SELECT vet_id, appointment_count FROM clinic_veterinarians WHERE vet_id = 2 FOR UPDATE;
INSERT INTO clinic_appointments (appointment_date, reason_for_visit, pet_id, vet_id)
VALUES ('2026-12-21', 'Before savepoint', 2, 2);
SAVEPOINT after_first_insert;

UPDATE clinic_veterinarians SET appointment_count = appointment_count + 1 WHERE vet_id = 2;
SELECT '--- SCENARIO B: BOTH MUTATIONS VISIBLE BEFORE ROLLBACK TO SAVEPOINT ---' AS step;
SELECT COUNT(*) AS appt_count_in_tx FROM clinic_appointments;
SELECT vet_id, appointment_count AS vet2_count_in_tx FROM clinic_veterinarians WHERE vet_id = 2;

ROLLBACK TO SAVEPOINT after_first_insert;
SELECT '--- SCENARIO B: AFTER ROLLBACK TO SAVEPOINT (2nd mutation undone, 1st remains) ---' AS step;
SELECT COUNT(*) AS appt_count_after_sp FROM clinic_appointments;
SELECT vet_id, appointment_count AS vet2_count_after_sp FROM clinic_veterinarians WHERE vet_id = 2;

ROLLBACK;
SELECT '--- SCENARIO B: AFTER FULL ROLLBACK (both reverted to before-state) ---' AS step;
SELECT COUNT(*) AS appt_count_after_full_rb FROM clinic_appointments;
SELECT vet_id, appointment_count AS vet2_count_after_full_rb FROM clinic_veterinarians WHERE vet_id = 2;

-- ============================================================================
-- SCENARIO C: Controlled Post-Write Failure & Full Rollback
-- ============================================================================
SELECT '--- SCENARIO C: BEFORE CONTROLLED FAILURE ---' AS step;
SELECT COUNT(*) AS appt_count_before_fail FROM clinic_appointments;
SELECT vet_id, appointment_count AS vet2_count_before_fail FROM clinic_veterinarians WHERE vet_id = 2;

DROP TRIGGER IF EXISTS trg_week14_force_vet_failure;
DELIMITER $$
CREATE TRIGGER trg_week14_force_vet_failure
BEFORE UPDATE ON clinic_veterinarians
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Intentional Week 14 second-write failure';
END$$
DELIMITER ;

START TRANSACTION;
INSERT INTO clinic_appointments (appointment_date, reason_for_visit, pet_id, vet_id)
VALUES ('2026-12-22', 'Should roll back on 2nd write failure', 2, 2);
-- Next UPDATE triggers SQLSTATE 45000 (run with mysql --force to continue to ROLLBACK):
UPDATE clinic_veterinarians SET appointment_count = appointment_count + 1 WHERE vet_id = 2;
ROLLBACK;

DROP TRIGGER IF EXISTS trg_week14_force_vet_failure;

SELECT '--- SCENARIO C: AFTER ROLLBACK (both tables match before-state) ---' AS step;
SELECT COUNT(*) AS appt_count_after_fail FROM clinic_appointments;
SELECT vet_id, appointment_count AS vet2_count_after_fail FROM clinic_veterinarians WHERE vet_id = 2;

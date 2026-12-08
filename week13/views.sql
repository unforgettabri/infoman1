-- INFOMAN1 Week 13 — Reusable Join Views
-- Run after schema.sql and seed.sql.

CREATE OR REPLACE VIEW v_clinic_schedule_summary AS
SELECT
    a.appointment_id,
    a.appointment_date,
    a.reason_for_visit,
    p.pet_id,
    p.name AS pet_name,
    p.species,
    CONCAT(o.first_name, ' ', o.last_name) AS owner_name,
    CONCAT(v.first_name, ' ', v.last_name) AS veterinarian_name,
    v.specialization,
    v.appointment_count AS vet_appointment_count
FROM clinic_appointments a
JOIN clinic_pets p ON p.pet_id = a.pet_id
JOIN clinic_owners o ON o.owner_id = p.owner_id
JOIN clinic_veterinarians v ON v.vet_id = a.vet_id;

CREATE OR REPLACE VIEW v_vet_workload_summary AS
SELECT
    v.vet_id,
    CONCAT(v.first_name, ' ', v.last_name) AS veterinarian_name,
    v.specialization,
    COUNT(a.appointment_id) AS scheduled_appointments
FROM clinic_veterinarians v
LEFT JOIN clinic_appointments a ON a.vet_id = v.vet_id
GROUP BY v.vet_id, v.first_name, v.last_name, v.specialization;

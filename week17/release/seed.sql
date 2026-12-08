-- INFOMAN1 Week 13 — Deterministic Fictional Seed Data
-- Run after schema.sql inside the dedicated Week 13 database.

INSERT INTO clinic_owners (owner_id, first_name, last_name, phone_number) VALUES
    (1, 'Alex', 'Santos', '555-0101'),
    (2, 'Elena', 'Cruz', '555-0102'),
    (3, 'Marco', 'Vega', '555-0103');

INSERT INTO clinic_pets (pet_id, name, species, age, owner_id) VALUES
    (1, 'Mochi', 'Dog', 3, 1),
    (2, 'Biscuit', 'Cat', 2, 2),
    (3, 'Pippin', 'Rabbit', 1, 3),
    (4, 'Kiko', 'Dog', 5, 1);

INSERT INTO clinic_veterinarians (vet_id, first_name, last_name, specialization, appointment_count, version) VALUES
    (1, 'Jamie', 'Reyes', 'General Practice', 2, 0),
    (2, 'Carla', 'Mendoza', 'Surgery', 1, 0),
    (3, 'Devon', 'Lim', 'Dermatology', 1, 0);

INSERT INTO clinic_appointments (appointment_id, appointment_date, reason_for_visit, pet_id, vet_id) VALUES
    (1, '2026-12-10', 'Annual checkup', 1, 1),
    (2, '2026-12-12', 'Dental cleaning', 2, 1),
    (3, '2026-12-14', 'Post-op review', 3, 2),
    (4, '2026-12-16', 'Skin allergy check', 4, 3);

INSERT INTO clinic_vaccination_records (pet_id, vaccination_date, vaccine_name) VALUES
    (1, '2026-10-01', 'Rabies'),
    (2, '2026-10-15', 'FVRCP'),
    (3, '2026-11-01', 'RHDV2');

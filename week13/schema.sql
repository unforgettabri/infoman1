-- INFOMAN1 Week 13 — Clinic Desk Schema (MySQL 8.0.16+)
-- Prerequisite: create and select a dedicated database before running, e.g.:
--   CREATE DATABASE IF NOT EXISTS infoman1_week13_f1;
--   USE infoman1_week13_f1;
-- Parent-before-child table creation order; InnoDB + enforced CHECK constraints.

CREATE TABLE IF NOT EXISTS clinic_owners (
    owner_id BIGINT NOT NULL AUTO_INCREMENT,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80) NOT NULL,
    phone_number VARCHAR(30) DEFAULT NULL,
    PRIMARY KEY (owner_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS clinic_pets (
    pet_id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    species VARCHAR(50) NOT NULL,
    age INT NOT NULL,
    owner_id BIGINT NOT NULL,
    PRIMARY KEY (pet_id),
    CONSTRAINT uk_clinic_pet_name UNIQUE (name),
    CONSTRAINT chk_clinic_pet_age CHECK (age >= 0),
    CONSTRAINT fk_clinic_pet_owner FOREIGN KEY (owner_id) REFERENCES clinic_owners (owner_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS clinic_veterinarians (
    vet_id BIGINT NOT NULL AUTO_INCREMENT,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80) NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    appointment_count INT NOT NULL DEFAULT 0,
    version BIGINT NOT NULL DEFAULT 0,
    PRIMARY KEY (vet_id),
    CONSTRAINT chk_vet_appointment_count CHECK (appointment_count >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS clinic_appointments (
    appointment_id BIGINT NOT NULL AUTO_INCREMENT,
    appointment_date DATE NOT NULL,
    reason_for_visit VARCHAR(255) DEFAULT NULL,
    pet_id BIGINT NOT NULL,
    vet_id BIGINT NOT NULL,
    PRIMARY KEY (appointment_id),
    CONSTRAINT fk_appt_pet FOREIGN KEY (pet_id) REFERENCES clinic_pets (pet_id),
    CONSTRAINT fk_appt_vet FOREIGN KEY (vet_id) REFERENCES clinic_veterinarians (vet_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS clinic_vaccination_records (
    pet_id BIGINT NOT NULL,
    vaccination_date DATE NOT NULL,
    vaccine_name VARCHAR(120) NOT NULL,
    PRIMARY KEY (pet_id, vaccination_date, vaccine_name),
    CONSTRAINT fk_vacc_pet FOREIGN KEY (pet_id) REFERENCES clinic_pets (pet_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

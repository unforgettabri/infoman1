# INFOMAN1 Week 13 — F1: Connected Database Foundation and Views

**Project:** Clinic Desk (Dual-Course: INFOMAN1 + WEBDEV2)  
**Companion App:** `https://github.com/unforgettabri/webdev2/tree/week13` (root `/`)  
**Database Engine:** MySQL `8.0.46` (InnoDB)

---

## 1. Six Checkable Requirements
1. **REQ-01 (Owner & Pet Directory):** A clinic staff member can list all registered owners and pets with their owner association.
2. **REQ-02 (Unique Pet Names & Valid Age):** The database rejects duplicate pet names (`UNIQUE`) and negative pet ages (`CHECK (age >= 0)`).
3. **REQ-03 (Referential Integrity):** Every pet must reference an existing owner (`FOREIGN KEY`), and every appointment must reference an existing pet and veterinarian.
4. **REQ-04 (Joined Schedule View):** Staff can query `v_clinic_schedule_summary` to view appointments joined with pet, owner, and veterinarian names without duplicating data.
5. **REQ-05 (Veterinarian Workload Report):** Staff can query `v_vet_workload_summary` to count scheduled appointments per veterinarian using `GROUP BY`.
6. **REQ-06 (Live Application Read):** The Spring Boot + vanilla JS application reads persisted MySQL pet, owner, and appointment rows over JDBC/JPA without exposing database credentials to the browser.

---

## 2. Baseline Audit
| Component | Status | Location / Reference | Notes / Repair Plan |
|---|---|---|---|
| Domain entities (`Owner`, `ClinicPet`, `Veterinarian`, `Appointment`, `VaccinationRecord`) | **Working** | `webdev2` (`week13`): `src/main/java/.../week9/capstone/` | JPA relationships mapped (`1:N` Owner→Pet, Pet→Appointment, Vet→Appointment). |
| Reproducible standalone DDL (`schema.sql`, `seed.sql`, `views.sql`) | **Missing → Added** | `infoman1/week13/schema.sql`, `seed.sql`, `views.sql` | Exported/reviewed parent-before-child DDL with `CHECK` and `UNIQUE` constraints plus 3+ seeded rows per table. |
| Joined SQL views (`v_clinic_schedule_summary`, `v_vet_workload_summary`) | **Missing → Added** | `infoman1/week13/views.sql` | Added reusable join and aggregate views and verified live base-table reflection. |
| MySQL connection config (`application.properties`) | **Working (with placeholder fix)** | `webdev2`: `src/main/resources/application.properties` | Uses env vars (`DB_URL`, `DB_USERNAME`, `DB_PASSWORD`); secrets kept out of Git. |

---

## 3. Relational Design, ERD & Normalization
### Entity-Relationship Diagram
```mermaid
erDiagram
    clinic_owners ||--o{ clinic_pets : "owns (1:N)"
    clinic_pets ||--o{ clinic_appointments : "has (1:N)"
    clinic_veterinarians ||--o{ clinic_appointments : "handles (1:N)"
    clinic_pets ||--o{ clinic_vaccination_records : "receives (1:N)"

    clinic_owners {
        BIGINT owner_id PK "NOT NULL, AUTO_INCREMENT"
        VARCHAR(80) first_name "NOT NULL"
        VARCHAR(80) last_name "NOT NULL"
        VARCHAR(30) phone_number "NULL"
    }
    clinic_pets {
        BIGINT pet_id PK "NOT NULL, AUTO_INCREMENT"
        VARCHAR(100) name "NOT NULL, UNIQUE"
        VARCHAR(50) species "NOT NULL"
        INT age "NOT NULL, CHECK (age >= 0)"
        BIGINT owner_id FK "NOT NULL -> clinic_owners"
    }
    clinic_veterinarians {
        BIGINT vet_id PK "NOT NULL, AUTO_INCREMENT"
        VARCHAR(80) first_name "NOT NULL"
        VARCHAR(80) last_name "NOT NULL"
        VARCHAR(100) specialization "NOT NULL"
        INT appointment_count "NOT NULL, DEFAULT 0, CHECK (>= 0)"
        BIGINT version "NOT NULL, DEFAULT 0"
    }
    clinic_appointments {
        BIGINT appointment_id PK "NOT NULL, AUTO_INCREMENT"
        DATE appointment_date "NOT NULL"
        VARCHAR(255) reason_for_visit "NULL"
        BIGINT pet_id FK "NOT NULL -> clinic_pets"
        BIGINT vet_id FK "NOT NULL -> clinic_veterinarians"
    }
    clinic_vaccination_records {
        BIGINT pet_id PK,FK "NOT NULL -> clinic_pets"
        DATE vaccination_date PK "NOT NULL"
        VARCHAR(120) vaccine_name PK "NOT NULL"
    }
```

### Functional Dependency & Anomaly Prevention
- **Functional Dependency:** In `clinic_owners`, `owner_id → first_name, last_name, phone_number`. In `clinic_pets`, `pet_id → name, species, age, owner_id`.
- **Prevented Anomaly:** Separating `clinic_owners` from `clinic_pets` prevents **update anomalies** (changing an owner's phone number requires updating one row in `clinic_owners` rather than every pet row) and **deletion anomalies** (removing an appointment does not delete the pet or owner). Foreign-key repetition of `owner_id` in `clinic_pets` is normal 3NF design, not a normalization violation.

---

## 4. Views vs. Base Tables
- **Live query behavior:** `v_clinic_schedule_summary` stores a `SELECT` definition, not a copied table. When `clinic_pets.name` was updated from `'Mochi'` to `'Mochi Updated'` (`evidence/view-before-after.txt`), querying `v_clinic_schedule_summary` immediately reflected `'Mochi Updated'` without recreating the view.
- **Join & update limitations:** Multi-table join views are used for reporting reads; `INSERT`/`UPDATE`/`DELETE` operations must target base tables (`clinic_pets`, `clinic_owners`, `clinic_appointments`).
- **Aggregates (`GROUP BY` vs `WHERE` vs `HAVING`):** `v_vet_workload_summary` uses `LEFT JOIN` and `GROUP BY v.vet_id, v.first_name, v.last_name, v.specialization` to count appointments per veterinarian. `WHERE` filters individual rows *before* grouping, whereas `HAVING scheduled_appointments >= 1` filters grouped aggregate results *after* `COUNT(...)` is computed.

---

## 5. Application Read Trace & Credential Security
- **Read Trace (`GET /api/pets`):**
  1. Browser (`app.js`) requests `/api/pets?page=0&size=10` over same-origin HTTP.
  2. `ClinicPetApiController` delegates to `ClinicPetApiService.getAll(...)` (`@Transactional(readOnly = true)`).
  3. `ClinicPetRepository.findAll(pageable)` runs via Spring Data JPA / Hibernate over **JDBC** (`mysql-connector-j`) using bound parameters against `clinic_pets`.
  4. Rows map to `PetResponseDTO` and return JSON matching `evidence/app-read-vs-sql.txt` and `evidence/app-read-matching-sql.png`.
- **Secret Handling & Diagnostics:** Database host, username, and password are supplied via environment variables (`DB_URL`, `DB_USERNAME`, `DB_PASSWORD`) excluded from Git; browser JS never receives DB credentials. Connection failures are diagnosed in order: MySQL service running → port `3306` reachable → target database exists → user/host privileges accepted → tables exist → JPA column mapping matches.

# INFOMAN1 Week 13 — F1 Checkpoint

**Course Track:** Dual-Course (INFOMAN1 + WEBDEV2)  
**WEBDEV2 Companion Branch:** `week13` (`https://github.com/unforgettabri/webdev2/tree/week13`, application root `/`)  
**MySQL Server Version:** `8.0.46` (InnoDB)  
**Disposable Verification Database:** `infoman1_week13_f1`

---

## 1. Execution Order & Setup
1. Create a dedicated disposable database:
   ```sql
   CREATE DATABASE IF NOT EXISTS infoman1_week13_f1;
   ```
2. Run SQL scripts in order:
   ```bash
   mysql -u root -p infoman1_week13_f1 < week13/schema.sql
   mysql -u root -p infoman1_week13_f1 < week13/seed.sql
   mysql -u root -p infoman1_week13_f1 < week13/views.sql
   ```
3. Configure environment variables for the companion `webdev2` Spring Boot app (never commit real secrets):
   - `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `APP_READER_USERNAME`, `APP_READER_PASSWORD`, `APP_MANAGER_USERNAME`, `APP_MANAGER_PASSWORD`

---

## 2. Requirement → Feature/File → Evidence Map
| Req | Feature / Artifact | Test / Verification | Actual Result | Evidence |
|---|---|---|---|---|
| REQ-01 | `clinic_owners`, `clinic_pets` | `schema.sql` + `seed.sql` | 3 owners, 4 pets created and linked | `evidence/schema-verification.txt` |
| REQ-02 | `uk_clinic_pet_name`, `chk_clinic_pet_age` | Duplicate `'Mochi'` & `age = -1` inserts | Rejected (`ERROR 1062`, `ERROR 3819`) | `evidence/rejected-constraints.txt` |
| REQ-03 | `fk_clinic_pet_owner`, `fk_appt_pet`, `fk_appt_vet` | Insert with `owner_id = 999` | Rejected (`ERROR 1452`) | `evidence/rejected-constraints.txt` |
| REQ-04 | `v_clinic_schedule_summary` | Query before/after `UPDATE clinic_pets` | View reflected `'Mochi Updated'` live | `evidence/view-before-after.txt` |
| REQ-05 | `v_vet_workload_summary` | `GROUP BY` + `HAVING scheduled_appointments >= 1` | Returned 3 vets (`2`, `1`, `1`) | `evidence/view-before-after.txt` |
| REQ-06 | `webdev2` (`ClinicPetApiController` + `app.js`) | Authenticated `GET /api/pets` & browser load | 4 seeded pets match SQL `SELECT` | `evidence/app-read-vs-sql.txt`, `evidence/app-read-matching-sql.png` |

---

## 3. Known Issues & Change Log
- **Known Issue:** In early development, `webdev2` `application.properties` used `spring.jpa.hibernate.ddl-auto=update`. For reproducible reconstruction, `infoman1/week13/schema.sql` defines explicit `CHECK` and `UNIQUE` constraints owned by SQL scripts.
- **Change Log (`week13/`):**
  - Added `schema.sql`, `seed.sql`, `views.sql`
  - Captured live MySQL 8.0.46 verification outputs (`schema-verification.txt`, `rejected-constraints.txt`, `view-before-after.txt`, `app-read-vs-sql.txt`, `app-read-matching-sql.png`)
  - Documented architecture, ERD/normalization, views, and checkpoint map in `lecture.md` and `checkpoint.md`.

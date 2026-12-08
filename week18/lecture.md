# INFOMAN1 Week 18 — Final Technical Defense & Rationale

**Project:** Clinic Desk (`unforgettabri/infoman1/week18` + `unforgettabri/webdev2` branch `finals`)

---

## 1. Relational Design & Normalization Defense (`week13/schema.sql`, `week13/lecture.md`)
- **Domain Model:** Five related InnoDB tables (`clinic_owners`, `clinic_pets`, `clinic_veterinarians`, `clinic_appointments`, `clinic_vaccination_records`) enforce `NOT NULL`, `UNIQUE (uk_clinic_pet_name)`, `CHECK (age >= 0, appointment_count >= 0)`, and `FOREIGN KEY` constraints.
- **Functional Dependency & Anomaly Prevention:** In `clinic_owners`, `owner_id → first_name, last_name, phone_number`. Storing owner attributes once in `clinic_owners` rather than repeating them on every pet or appointment prevents **update anomalies** (editing a phone number updates one row) and **deletion anomalies** (deleting an appointment never deletes the pet or owner).
- **Delete Policy:** `OwnerApiService.delete` and `ClinicPetApiService.delete` reject deleting referenced parents (`409 Conflict`) rather than disabling FKs or cascading away clinical history.

---

## 2. SQL View & Report Interpretation (`week13/views.sql`, `week16/verification.sql`)
- **Live Query Reflection:** `v_clinic_schedule_summary` joins `clinic_appointments`, `clinic_pets`, `clinic_owners`, and `clinic_veterinarians`. Updating `clinic_pets.name` immediately updated the view output without recreating the view (`week13/evidence/view-before-after.txt`).
- **Join Cardinality & Outer Join Filtering:** In `v_vet_workload_summary` and `week16/verification.sql` (with zero-appointment fixture `Nora Tan`), `COUNT(a.appointment_id)` returns `0` for `Nora Tan` while `COUNT(*)` returns `1`. Filtering appointment dates inside `LEFT JOIN ... ON` preserves unmatched veterinarians (`0`), whereas putting that filter in `WHERE` would turn the outer join into an inner join.
- **`EXPLAIN` Plan:** Joining `clinic_owners` uses `eq_ref` on `PRIMARY` (`rows=1`), while `WHERE p.species = 'Dog'` scans `clinic_pets` `PRIMARY` (`type=index`, `rows=5`). Adding an index on `species` is a clean future optimization if pet volume grows, traded off against `INSERT`/`UPDATE` index maintenance.

---

## 3. Transactions, Savepoints & Concurrency (`week14/transactions.sql`, `AppointmentApiService.java`)
- **Application Boundary & ACID:** `AppointmentApiService.book` runs inside a Spring-proxied `@Transactional` method. It validates the pet (`404` if missing), locks the veterinarian with `findByIdForUpdate` (`SELECT ... FOR UPDATE`), inserts and flushes the appointment, then increments and flushes `appointment_count`. An uncaught runtime exception (proven via `MySqlAppointmentTransactionIT`'s `BEFORE UPDATE` trigger raising `SQLSTATE '45000'`) rolls back both writes atomically.
- **Concurrency:** `SELECT ... FOR UPDATE` + `@Version` prevents lost updates when concurrent requests book the same veterinarian, while keeping transactions short (acquired only on submit).
- **Savepoint vs. Full Rollback:** `week14/transactions.sql` (`Scenario B`) proves `ROLLBACK TO SAVEPOINT after_first_insert` undoes only the second statement (`appointment_count` reverts `2 → 1`) while keeping the first insert (`6`) inside the open transaction, until a final `ROLLBACK` reverts both tables (`5` and `1`).

---

## 4. Privilege Separation, Integration & Recovery (`week15/access_control.sql`, `week17/restore_report.md`)
- **Identity Separation:** End users (`clinic-reader`, `clinic-manager`) authenticate via Spring Security (`BCryptPasswordEncoder` + `JSESSIONID` + `X-CSRF-TOKEN`). The Spring Boot backend connects to MySQL as restricted `clinic_release@localhost` (`SELECT, INSERT, UPDATE, DELETE` only; `ddl-auto=validate`). `clinic_report_f3@localhost` holds `SELECT` only on `SQL SECURITY DEFINER` views (`ERROR 1142` on base tables), and `REVOKE` / restore was verified across separate sessions.
- **Backup & Restore:** `mysqldump --single-transaction --no-tablespaces` exported `webdev2_week17_release` into fresh `infoman1_week17_restore_check`; restored counts, `v_clinic_schedule_summary`, FK/DDL denials, and live `webdev2` `/api/health` (`200 UP`) + `/api/appointments` (`Count = 2`) were verified.

---

## 5. Individual Contribution & Root-Cause Diagnoses
- **Own Contribution:** Full-stack implementation, SQL schema/views/transactions/access-control scripts, automated tests, and packaged-JAR rehearsal.
- **Diagnosed Issues:**
  1. **DEF-01:** `READER` login returned `401` when `APP_READER_*` env vars were missing; resolved via `.env` provisioning and verified with `200` login + `403` CSRF write denial.
  2. **DEF-02:** Local MySQL 8.0 binary logging blocked non-`SUPER` `CREATE TRIGGER` (`Error 1419`); resolved via DBA `SET GLOBAL log_bin_trust_function_creators = 1;`.
  3. **Schema FK Import (`week17`):** `mysqldump --compact` alphabetical table order caused `ERROR 1824` on fresh import; fixed with `SET FOREIGN_KEY_CHECKS=0/1` in `schema.sql`.

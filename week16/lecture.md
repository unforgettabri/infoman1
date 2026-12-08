# INFOMAN1 Week 16 — F4: Verified Database Integration

**Project:** Clinic Desk (Dual-Course: INFOMAN1 + WEBDEV2)  
**Companion App:** `https://github.com/unforgettabri/webdev2/tree/week16` (root `/`)  
**Database Engine:** MySQL `8.0.46` (`infoman1_week16_f4` & `webdev2_week16_it_local`)

---

## 1. Three Meaningful Test Choices & Rationale
1. **Service-layer Mockito tests vs. Real MySQL Integration (`MySqlAppointmentTransactionIT`):**
   - `ClinicPetApiServiceTest` isolates trimming, duplicate-name checks, and history delete guards quickly, but mocked repositories cannot prove real foreign-key enforcement or InnoDB rollback. Therefore `MySqlAppointmentTransactionIT` runs against real MySQL (`webdev2_week16_it_*`) without a test-level `@Transactional` wrapper and verifies state via post-transaction `JdbcTemplate` queries.
2. **Security Filter-Chain + Valid CSRF Tests (`ClinicApiSecurityTest`):**
   - `deniesReaderPetCreationEvenWithValidCsrf` loads the full Spring Security filter chain and supplies `csrf()` so the `403` proves `READER` role enforcement rather than a missing CSRF token.
3. **Direct MySQL Constraint & Privilege Rejection (`verification.sql` & Week 15 sessions):**
   - Application validation can be bypassed by direct SQL clients, so `verification.sql` tests `UNIQUE` (`ERROR 1062`), `FOREIGN KEY` (`ERROR 1452`), and `CHECK` (`ERROR 3819`) directly against InnoDB.

---

## 2. Report Cardinality & Expected Output Analysis
In `verification.sql` (`evidence/verification-output.txt`), we added a zero-appointment veterinarian (`vet_id = 4`, `Nora Tan`) alongside `Jamie Reyes` (2 appointments), `Carla Mendoza` (1), and `Devon Lim` (1):
- **`COUNT(a.appointment_id)` vs `COUNT(*)`:** `COUNT(a.appointment_id)` ignores `NULL`s from unmatched `LEFT JOIN` rows, returning `0` for `Nora Tan`, whereas `COUNT(*)` counts the preserved parent row and returns `1` (`raw_join_rows = 1`).
- **`ON` filter vs `WHERE` filter:** Placing `AND a.appointment_date BETWEEN '2026-12-10' AND '2026-12-14'` inside `ON` keeps all four veterinarians (`Devon Lim` and `Nora Tan` show `0`). Moving that predicate into `WHERE` would convert the outer join into an inner join and drop zero-match veterinarians.

---

## 3. Cross-Layer Root-Cause Diagnosis (`DEF-01` & `DEF-02`)
- **DEF-01 (Cross-layer auth config):** `POST /api/auth/login` for `clinic-reader` returned `401` when `APP_READER_USERNAME`/`APP_READER_PASSWORD` were unset; `SecurityAccountProvisioner` skipped provisioning and never overwrote existing hashes. Fixed by configuring valid 12+ char credentials in `.env` and verifying `200` login + `403` CSRF write denial.
- **DEF-02 (MySQL 8.0 trigger privilege during rollback IT):** Running `MySqlAppointmentTransactionIT` on local MySQL 8.0 with binary logging enabled failed with `ErrorCode 1419` (`You do not have the SUPER privilege and binary logging is enabled`) when `week16_test` executed `CREATE TRIGGER`. Resolved cleanly by enabling `SET GLOBAL log_bin_trust_function_creators = 1;` as DBA rather than granting `SUPER` to the test user.

---

## 4. `EXPLAIN` Plan & Index Tradeoff
From `verification.sql` (`evidence/verification-output.txt`):
```
table=p (clinic_pets),    type=index,  key=PRIMARY, rows=5, filtered=20.00, Extra=Using where
table=o (clinic_owners),  type=eq_ref, key=PRIMARY, ref=infoman1_week16_f4.p.owner_id, rows=1
```
- **Interpretation:** Joining `clinic_owners` uses `eq_ref` on `PRIMARY` (optimal 1-row lookup per pet). Filtering `clinic_pets` by `p.species = 'Dog'` scans the `PRIMARY` clustered index (`type=index`, `rows=5`), which is completely reasonable on a 5-row dataset.
- **Index candidate & tradeoff:** Adding `CREATE INDEX idx_clinic_pets_species ON clinic_pets(species)` would switch `p` to a `ref` lookup as the table grows, at the cost of extra disk storage and slightly slower `INSERT`/`UPDATE`/`DELETE` index maintenance. On a 5-row table, no extra index is forced prematurely.

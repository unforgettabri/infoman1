# INFOMAN1 Week 16 — F4 Database Integration Test Matrix

**Companion Branch:** `webdev2` `week16` (`https://github.com/unforgettabri/webdev2/tree/week16`)  
**Databases:** `infoman1_week16_f4` (MySQL 8.0.46), `webdev2_week16_it_local` (MySQL 8.0.46), `webdev2_lab7` (app UAT)

| ID | Requirement | Preconditions & Exact Input | Expected Result | Actual Result | Status | Evidence / Source |
|---|---|---|---|---|---|---|
| **DB-01** | Valid create | Seeded `clinic_owners`; `POST /api/owners` (`Elena Cruz`) + `POST /api/pets` (`Biscuit`, `Cat`, `2`, `ownerId=2`) | `201`; persisted in MySQL across reload | `201`; `Biscuit \| Cat \| 2 \| Elena Cruz` persisted | **PASS** | `webdev2/docs/week16/evidence/UAT-03-create.png` |
| **DB-02** | List/detail read | `GET /api/pets?page=0&size=10` as `MANAGER` | `200` page with owner association | `Mochi \| Dog \| 3 \| Alex Santos` | **PASS** | `webdev2/docs/week16/evidence/UAT-02-list-detail.png` |
| **DB-03** | Empty filter result | `GET /api/pets?species=Cat` when only `Dog` exists | `200` empty page + explicit UI message | `No pet records found.` / `No pets match this filter.` | **PASS** | `webdev2/docs/week16/test_matrix.md` (`UAT-02`) |
| **DB-04** | Valid update | `PUT /api/pets/2` (`Biscuit Jr`, `Tabby Cat`, `4`) + `PUT /api/owners/2` (`Cruz-Reyes`) | `200`; updated rows persist after reload | Persisted in MySQL after reload | **PASS** | `webdev2/docs/week16/evidence/UAT-04-update.png` |
| **DB-05** | Valid delete & protected delete | `DELETE /api/pets/2` (unreferenced); `DELETE /api/pets/1` (`Mochi`, has appointment) | Unreferenced `204`; referenced `409 Conflict` | `204` deleted `Biscuit Jr`; `409` kept `Mochi` | **PASS** | `webdev2/docs/week16/evidence/UAT-05-delete-policy.png` |
| **DB-06** | Rejected required/range input | `POST /api/pets` with blank name and `age = -1` + SQL `age = -1` | API `400`; MySQL `ERROR 3819` (`chk_clinic_pet_age`) | API `400` (`ClinicApiSecurityTest`); SQL `ERROR 3819` | **PASS** | `evidence/verification-output.txt`, `ClinicApiSecurityTest` |
| **DB-07** | Duplicate unique value | `POST /api/pets` with existing `"Mochi"`; SQL `INSERT` `'Mochi'` | API `409`; MySQL `ERROR 1062` (`uk_clinic_pet_name`) | API `409` (`Pet name already exists`); SQL `ERROR 1062` | **PASS** | `evidence/verification-output.txt`, `UAT-06-invalid-form.png` |
| **DB-08** | Invalid foreign key | SQL `INSERT INTO clinic_pets ... VALUES ('InvalidFkPet','Cat',1,999)` | Rejected with `ERROR 1452` | `ERROR 1452 (23000): Cannot add or update a child row` | **PASS** | `evidence/verification-output.txt` |
| **DB-09** | Missing resource | `GET /api/pets/987654321` as `MANAGER` | `404` JSON error | `404` (`returnsNotFoundForMissingPet`) | **PASS** | `ClinicApiSecurityTest.java` |
| **DB-10** | Joined view/report totals | `LEFT JOIN` on `clinic_veterinarians` (with 0-row `Nora Tan`) | `Jamie=2, Carla=1, Devon=1, Nora=0` (`COUNT(a.appointment_id)`) | Exact match (`2, 1, 1, 0`; `COUNT(*)` vs `COUNT(child.id)` proven) | **PASS** | `evidence/verification-output.txt` |
| **DB-11** | Successful atomic transaction | `AppointmentApiService.book` (`MySqlAppointmentTransactionIT`) | `clinic_appointments` +1 and `appointment_count` +1 | Both incremented together (`2/2` IT pass + `UAT-08`) | **PASS** | `MySqlAppointmentTransactionIT.java`, `UAT-08-transaction.png` |
| **DB-12** | Post-write rollback | Trigger `BEFORE UPDATE` `SQLSTATE '45000'` after first `saveAndFlush` | Exception thrown; both tables retain pre-call counts | Verified via post-tx `JdbcTemplate` reads | **PASS** | `MySqlAppointmentTransactionIT.java` |
| **DB-13** | Runtime privilege denial | `clinic_app_f3@localhost`: `CREATE TABLE unauthorized_runtime_ddl` | Denied (`ERROR 1142`) | `ERROR 1142 (42000): CREATE command denied` | **PASS** | `../week15/evidence/runtime-allowed-and-denied.txt` |
| **DB-14** | Report privilege denial | `clinic_report_f3@localhost`: `INSERT`/`SELECT` on `clinic_pets` | Denied (`ERROR 1142`); view `SELECT` allowed | `ERROR 1142 (42000)` on base table; 4 rows on view | **PASS** | `../week15/evidence/report-allowed-denied-revoke.txt` |

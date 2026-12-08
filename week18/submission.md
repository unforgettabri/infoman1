# INFOMAN1 Week 18 — Final Submission

## 1. Repository & Release Links
- **INFOMAN1 Repository:** `https://github.com/unforgettabri/infoman1`
- **INFOMAN1 Week 18 Folder:** `https://github.com/unforgettabri/infoman1/tree/main/week18`
- **Companion WEBDEV2 Final Branch:** `finals` (`https://github.com/unforgettabri/webdev2/tree/finals`, application root `/`)
- **Unlisted YouTube Walkthrough URL:** `[INSERT YOUTUBE UNLISTED URL AFTER RECORDING]`
- **Contributor Declaration:** Individual submission by `unforgettabri` (database design, SQL scripts/views/transactions/privileges, Spring Boot API/security, vanilla JS frontend, tests, and documentation).

## 2. Combined Walkthrough Timestamp Index
*(Update exact `MM:SS` timestamps after recording against `finals` + `infoman1/week18`.)*

| Timestamp | Section | Course Focus | What Is Demonstrated |
|---|---|---|---|
| `[00:00]` | 1. Identity & Release | Shared | Problem, `infoman1/week18` & `webdev2/finals` links, `.env.example` vars (no secrets), packaged JAR topology |
| `[00:45]` | 2. Data Design | INFOMAN1 | ERD (`clinic_owners`, `clinic_pets`, `clinic_veterinarians`, `clinic_appointments`, `clinic_vaccination_records`), PK/FKs, `owner_id -> ...` dependency, anomaly prevention, `409` delete policy |
| `[02:00]` | 3. Running App & CRUD | Shared | `MANAGER` login, 2-resource CRUD (`Owner`, `ClinicPet`), reload persistence, `400`/`409` validation & delete protection |
| `[03:15]` | 4. Views & Reports | INFOMAN1 | `v_clinic_schedule_summary` & `v_vet_workload_summary`, live base-row update reflection, `LEFT JOIN` `COUNT(child.id)` vs `COUNT(*)`, `EXPLAIN` |
| `[04:15]` | 5. Transactions & Savepoints | Shared | `AppointmentApiService.book` (`SELECT ... FOR UPDATE`), `MySqlAppointmentTransactionIT` commit & trigger rollback, `week14/transactions.sql` `SAVEPOINT` vs `ROLLBACK` |
| `[05:30]` | 6. Access Control & Security | Shared | `clinic_app_f3` / `clinic_release` DML allowed & `CREATE TABLE` denied (`ERROR 1142`), `clinic_report_f3` view-only + `REVOKE`/restore, `READER` `403` + `X-CSRF-TOKEN` |
| `[06:30]` | 7. Verification & Recovery | Shared | `clean verify` (13/13), `MySqlAppointmentTransactionIT` (2/2), `infoman1_week17_restore_check` restore + live `/api/health` (`200 UP`) |
| `[07:15]` | 8. Individual Defense | Shared | Architecture/transaction choices, `DEF-01` & `DEF-02` & `schema.sql` FK root-cause fixes, known limitations |

## 3. Known Limitations
- Local packaged-JAR rehearsal (`http://localhost:8080`, MySQL `8.0.46`) used in place of paid cloud hosting.
- `GET /` in `webdev2` redirects to legacy `/tasks` (`TaskController`); Clinic Desk is served at `/login.html` and `/index.html`.
- HTTP sessions are in-memory and invalidate upon server restart (MySQL records persist).

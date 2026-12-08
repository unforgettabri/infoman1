# INFOMAN1 Week 15 — F3 Checkpoint

**Course Track:** Dual-Course (INFOMAN1 + WEBDEV2)  
**WEBDEV2 Companion Branch:** `week15` (`https://github.com/unforgettabri/webdev2/tree/week15`, application root `/`)  
**Prerequisite Scripts (in execution order):**
1. `week13/schema.sql`
2. `week13/seed.sql`
3. `week13/views.sql`
4. `week15/access_control.sql` (substituting `<LOCAL_APP_PASSWORD>` and `<LOCAL_REPORT_PASSWORD>` locally)

---

## 1. Runtime Configuration & Ownership
- **Environment variable names (no secrets committed):** `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `APP_READER_USERNAME`, `APP_READER_PASSWORD`, `APP_MANAGER_USERNAME`, `APP_MANAGER_PASSWORD`, `SPRING_PROFILES_ACTIVE=release`.
- **Schema ownership:** Maintainer/DBA owns `CREATE`/`ALTER`/`DROP` via `week13/schema.sql` (and `docs/week17/schema.sql` in `webdev2`); runtime validates only (`spring.jpa.hibernate.ddl-auto=validate`).

---

## 2. Allowed & Denied Operations Evidence Table
| Identity (`CURRENT_USER()`) | Operation | Expected | Actual Result | Evidence |
|---|---|---|---|---|
| `clinic_app_f3@localhost` | `INSERT`, `SELECT`, `UPDATE`, `DELETE` on `clinic_pets` | Allowed | Succeeded (`F3ProbePet` inserted, updated `2→3`, deleted) | `evidence/runtime-allowed-and-denied.txt` |
| `clinic_app_f3@localhost` | `CREATE TABLE unauthorized_runtime_ddl` | Denied | `ERROR 1142 (42000): CREATE command denied` | `evidence/runtime-allowed-and-denied.txt` |
| `clinic_report_f3@localhost` | `SELECT * FROM v_clinic_schedule_summary` | Allowed | Returned 4 joined appointment rows | `evidence/report-allowed-denied-revoke.txt` |
| `clinic_report_f3@localhost` | `INSERT` & `SELECT` on `clinic_pets` | Denied | `ERROR 1142 (42000): INSERT/SELECT command denied` | `evidence/report-allowed-denied-revoke.txt` |
| `clinic_report_f3@localhost` (after `REVOKE`) | `SELECT * FROM v_clinic_schedule_summary` | Denied | `ERROR 1142 (42000): SELECT command denied` | `evidence/report-allowed-denied-revoke.txt` |
| `clinic_report_f3@localhost` (after restore `GRANT`) | `SELECT * FROM v_clinic_schedule_summary` | Allowed | Returned 4 rows again | `evidence/report-allowed-denied-revoke.txt` |

---

## 3. Change Log (`week15/`)
- Added sanitized `access_control.sql` template with host-restricted `clinic_app_f3@localhost` and `clinic_report_f3@localhost`.
- Executed all allowed, denied, `REVOKE`, and restore `GRANT` tests in separate MySQL sessions (`evidence/grants-and-identities.txt`, `runtime-allowed-and-denied.txt`, `report-allowed-denied-revoke.txt`).
- Documented permission matrix, view security (`SQL SECURITY DEFINER`), and least-privilege diagnosis in `lecture.md` and `checkpoint.md`.

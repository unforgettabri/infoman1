# INFOMAN1 Week 15 — F3: Database Accounts and Least Privilege

**Project:** Clinic Desk (Dual-Course: INFOMAN1 + WEBDEV2)  
**Companion App:** `https://github.com/unforgettabri/webdev2/tree/week15` (root `/`)  
**Database Engine:** MySQL `8.0.46` (`infoman1_week15_f3`)

---

## 1. Permission Matrix
| Identity | Host Scope | `clinic_owners`, `clinic_pets`, `clinic_veterinarians`, `clinic_appointments`, `clinic_vaccination_records` | `v_clinic_schedule_summary`, `v_vet_workload_summary` | DDL (`CREATE`, `ALTER`, `DROP`) / `GRANT` |
|---|---|---|---|---|
| **Maintainer (`root` / DBA)** | `localhost` | Full admin (schema setup only; never used in app runtime) | `CREATE OR REPLACE VIEW` | Yes (pre-runtime) |
| **Runtime (`clinic_app_f3`)** | `localhost` | `SELECT, INSERT, UPDATE, DELETE` | `SELECT` | **Denied** (`ERROR 1142`) |
| **Report (`clinic_report_f3`)** | `localhost` | **Denied** (`ERROR 1142` on `SELECT`/`INSERT`) | `SELECT` only | **Denied** |

---

## 2. Database Identity vs. Application End User
- **Application end users** (`clinic-reader` with `ROLE_READER`, `clinic-manager` with `ROLE_MANAGER`) authenticate against `app_users` via Spring Security (`BCryptPasswordEncoder`). Their roles control which REST endpoints (`/api/pets`, `/api/owners`, `/api/appointments`) they may call.
- **Database identity** (`'clinic_app_f3'@'localhost'`) is the single backend connection identity used by Spring Boot / HikariCP. End users never receive MySQL credentials or connect directly to port `3306`.
- Both layers are necessary: Spring Security blocks `READER` from mutating data (`403`), while MySQL privileges ensure that even if the backend process is compromised or misconfigured, it cannot `DROP` tables, `ALTER` schemas, or grant itself new privileges.

---

## 3. Least Privilege, Host Scope & Schema Ownership
- **Host restriction (`'localhost'` vs `'%'`):** MySQL treats `'clinic_app_f3'@'localhost'` and `'clinic_app_f3'@'%'` as distinct accounts. Restricting to `'localhost'` prevents remote network clients from authenticating as the runtime user even if port `3306` were reachable.
- **Runtime schema separation:** In development, `spring.jpa.hibernate.ddl-auto=update` attempts `ALTER`/`CREATE` statements at startup. Under least privilege (`clinic_app_f3`), `CREATE TABLE` is denied (`ERROR 1142`, `evidence/runtime-allowed-and-denied.txt`). Therefore, a maintainer installs `week13/schema.sql` before startup, and the release runtime uses `spring.jpa.hibernate.ddl-auto=validate` (`webdev2` `application-release.properties`).

---

## 4. View Security (`DEFINER` vs. `INVOKER`) & `REVOKE` Behavior
- **View security context:** `SHOW CREATE VIEW v_clinic_schedule_summary` (`evidence/grants-and-identities.txt`) uses `SQL SECURITY DEFINER` (created by the maintainer). Because privilege checks on base tables run against the definer, `'clinic_report_f3'@'localhost'` can `SELECT` from `v_clinic_schedule_summary` without having `SELECT` on `clinic_pets` or `clinic_owners` (`SELECT * FROM clinic_pets` returns `ERROR 1142`). With `SQL SECURITY INVOKER`, the report user would also need underlying base-table `SELECT` grants.
- **Effective `REVOKE` & restoration:** `REVOKE SELECT ON infoman1_week15_f3.v_clinic_schedule_summary FROM 'clinic_report_f3'@'localhost'` immediately removed the effective permission on reconnect (`ERROR 1142`), while `v_vet_workload_summary` remained readable in `SHOW GRANTS`. Re-issuing `GRANT SELECT` restored `v_clinic_schedule_summary` (`evidence/report-allowed-denied-revoke.txt`).

---

## 5. Diagnosis of a Real Privilege / Configuration Issue
- **Symptom:** Running the Spring Boot app with `ddl-auto=update` against a least-privilege MySQL user risks DDL failures (`ERROR 1142: CREATE/ALTER command denied`) when Hibernate tries to alter tables. Separately, in `webdev2` `week15`, `READER` login returned `401` (`DEF-01`) when `APP_READER_USERNAME`/`APP_READER_PASSWORD` were missing from the process environment.
- **Root cause:** Mixing schema ownership into runtime (`ddl-auto=update`) and omitting required environment variables.
- **Fix:** Maintainer runs `schema.sql` beforehand; runtime uses `ddl-auto=validate` (`clinic_release` / `clinic_app_f3` with `SELECT, INSERT, UPDATE, DELETE` only) and loads credentials from gitignored `.env` / secret store.

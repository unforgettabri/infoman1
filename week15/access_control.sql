-- INFOMAN1 Week 15 — Sanitized Access Control & Least-Privilege Template
-- IMPORTANT:
--   1) Do NOT commit real passwords. Replace <LOCAL_APP_PASSWORD> and <LOCAL_REPORT_PASSWORD>
--      locally in an ignored script or interactive admin session before executing.
--   2) Prerequisites: create infoman1_week15_f3 and run week13/schema.sql, week13/seed.sql, week13/views.sql
--      as the schema maintainer (administrator/root).
--   3) Existing accounts are preserved (CREATE USER IF NOT EXISTS).

-- 1. Restricted application runtime identity (DML only on project tables; no DDL)
CREATE USER IF NOT EXISTS 'clinic_app_f3'@'localhost' IDENTIFIED BY '<LOCAL_APP_PASSWORD>';
GRANT SELECT, INSERT, UPDATE, DELETE ON infoman1_week15_f3.* TO 'clinic_app_f3'@'localhost';

-- 2. Read-only reporting identity (SELECT only on approved views; no base-table access)
CREATE USER IF NOT EXISTS 'clinic_report_f3'@'localhost' IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';
GRANT SELECT ON infoman1_week15_f3.v_clinic_schedule_summary TO 'clinic_report_f3'@'localhost';
GRANT SELECT ON infoman1_week15_f3.v_vet_workload_summary TO 'clinic_report_f3'@'localhost';

-- 3. Inspect effective grants
SHOW GRANTS FOR 'clinic_app_f3'@'localhost';
SHOW GRANTS FOR 'clinic_report_f3'@'localhost';

-- 4. Revoke and restore rehearsal (executed as administrator between report-user sessions)
-- REVOKE SELECT ON infoman1_week15_f3.v_clinic_schedule_summary FROM 'clinic_report_f3'@'localhost';
-- GRANT SELECT ON infoman1_week15_f3.v_clinic_schedule_summary TO 'clinic_report_f3'@'localhost';

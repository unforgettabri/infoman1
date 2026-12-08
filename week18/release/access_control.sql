-- INFOMAN1 Week 17 — Sanitized Release Access Control Template
-- Replace <LOCAL_APP_PASSWORD> and <LOCAL_REPORT_PASSWORD> locally before executing.

CREATE USER IF NOT EXISTS 'clinic_release'@'localhost' IDENTIFIED BY '<LOCAL_APP_PASSWORD>';
GRANT SELECT, INSERT, UPDATE, DELETE ON webdev2_week17_release.* TO 'clinic_release'@'localhost';

CREATE USER IF NOT EXISTS 'clinic_report'@'localhost' IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';
GRANT SELECT ON webdev2_week17_release.v_clinic_schedule_summary TO 'clinic_report'@'localhost';
GRANT SELECT ON webdev2_week17_release.v_vet_workload_summary TO 'clinic_report'@'localhost';

SHOW GRANTS FOR 'clinic_release'@'localhost';
SHOW GRANTS FOR 'clinic_report'@'localhost';

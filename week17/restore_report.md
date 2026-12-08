# INFOMAN1 Week 17 — Backup & Restore Rehearsal Report

**Date:** 2026-12-09  
**Source Database:** `webdev2_week17_release` (synthetic rehearsal data)  
**Target Database:** `infoman1_week17_restore_check` (fresh empty database; source preserved untouched)  
**Tool Versions:** `mysqldump Ver 8.0.46`, MySQL Server `8.0.46`

## 1. Commands Executed (Secrets Omitted)
1. `mysqldump -u root -p --single-transaction --no-tablespaces --skip-comments webdev2_week17_release > backup.sql`
   *(Sanitized `week17/backup.sql` excludes `app_users` password hashes via `--ignore-table=webdev2_week17_release.app_users`.)*
2. `CREATE DATABASE infoman1_week17_restore_check;` + `GRANT SELECT, INSERT, UPDATE, DELETE ON infoman1_week17_restore_check.* TO 'clinic_release'@'localhost';`
3. `mysql -u root -p infoman1_week17_restore_check < backup.sql`
4. `mysql -u root -p infoman1_week17_restore_check < release/views.sql`

## 2. Verified Restore Results (`evidence/restore-verification.txt`)
- **Restored Table Counts:** `clinic_owners = 1`, `clinic_pets = 2` (includes `Mochi`), `clinic_veterinarians = 1`, `clinic_appointments = 2`, `clinic_vaccination_records = 1`.
- **Restored View Output (`v_clinic_schedule_summary`):** Returned both appointments (`2026-12-08` Annual checkup, `2026-12-22` Release rehearsal checkup) for `Mochi` / `Alex Santos` / `Jamie Reyes`.
- **Constraints & Least Privilege on Restore Target (`clinic_release@localhost`):**
  - Invalid FK insert (`owner_id = 999`) rejected (`ERROR 1216 (23000)`).
  - Unauthorized DDL (`CREATE TABLE unauthorized_restore_ddl`) denied (`ERROR 1142 (42000)`).
- **Application Runtime on Restore Target:** Started `java -jar target\tasktracker-0.0.1-SNAPSHOT.jar --spring.profiles.active=release` pointing at `infoman1_week17_restore_check` as `clinic_release` → `GET /api/health` returned `200 {"status":"UP","database":"UP"}` and `GET /api/appointments` returned both restored appointments (`Count = 2`).

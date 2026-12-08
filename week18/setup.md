# INFOMAN1 Week 18 — Final Installation, Run & Restore Guide

**Application Repository:** `https://github.com/unforgettabri/webdev2/tree/finals` (root `/`)  
**Database Release Bundle:** `week18/release/` (`schema.sql`, `seed.sql`, `views.sql`, `access_control.sql`, `backup.sql`, `.env.example`)  
**MySQL Version:** `8.0.46` (InnoDB) | **Java:** JDK 17

## 1. Fresh Database Setup (Maintainer)
1. Create a new database:
   ```sql
   CREATE DATABASE IF NOT EXISTS webdev2_week17_release;
   ```
2. Install schema, seed, and views in order (`schema.sql` includes `SET FOREIGN_KEY_CHECKS=0/1` for clean FK ordering):
   ```bash
   mysql -u root -p webdev2_week17_release < week18/release/schema.sql
   mysql -u root -p webdev2_week17_release < week18/release/seed.sql
   mysql -u root -p webdev2_week17_release < week18/release/views.sql
   ```
3. Substitute `<LOCAL_APP_PASSWORD>` and `<LOCAL_REPORT_PASSWORD>` locally in `week18/release/access_control.sql` and run as administrator to provision least-privilege `clinic_release@localhost` (`SELECT, INSERT, UPDATE, DELETE` only) and `clinic_report@localhost` (`SELECT` on views only).

## 2. Build, Configure & Start Application (`webdev2` `finals`)
1. Copy `week18/release/.env.example` to `.env` in `webdev2` and set local credentials (`DB_URL`, `DB_USERNAME=clinic_release`, `DB_PASSWORD`, `APP_READER_*`, `APP_MANAGER_*`, `SPRING_PROFILES_ACTIVE=release`).
2. Build & verify:
   ```powershell
   .\mvnw.cmd --batch-mode --no-transfer-progress clean verify
   ```
3. Start the packaged executable (`target/tasktracker-0.0.1-SNAPSHOT.jar`):
   ```powershell
   java -jar target\tasktracker-0.0.1-SNAPSHOT.jar --spring.profiles.active=release
   ```
4. Smoke check:
   - `GET http://localhost:8080/api/health` → `200 {"status":"UP","database":"UP"}`
   - `GET http://localhost:8080/api/pets` (anonymous) → `401`
   - Browser login at `http://localhost:8080/login.html`

## 3. Safe Backup & Separate-Target Restore
```bash
mysqldump -u root -p --single-transaction --no-tablespaces --skip-comments webdev2_week17_release > backup.sql
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS infoman1_week17_restore_check;"
mysql -u root -p infoman1_week17_restore_check < backup.sql
mysql -u root -p infoman1_week17_restore_check < week18/release/views.sql
```
Re-apply `GRANT SELECT, INSERT, UPDATE, DELETE ON infoman1_week17_restore_check.* TO 'clinic_release'@'localhost';` after restore. For local MySQL 8.0 trigger IT (`MySqlAppointmentTransactionIT`), a DBA enables `SET GLOBAL log_bin_trust_function_creators = 1;`.

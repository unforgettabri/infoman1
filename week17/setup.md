# INFOMAN1 Week 17 — Clean Database & Release Setup Guide

**Companion App:** `https://github.com/unforgettabri/webdev2/tree/week17` (`target/tasktracker-0.0.1-SNAPSHOT.jar`)  
**MySQL Version:** `8.0.46` (InnoDB)

## 1. Prerequisites & Environment Variables
- JDK 17, Maven Wrapper (`mvnw` / `mvnw.cmd`), MySQL 8.x server & `mysql`/`mysqldump` clients.
- Configure via `.env` or deployment secret store (never commit secrets):
  - `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`
  - `APP_READER_USERNAME`, `APP_READER_PASSWORD` (>= 12 chars)
  - `APP_MANAGER_USERNAME`, `APP_MANAGER_PASSWORD` (>= 12 chars)
  - `SPRING_PROFILES_ACTIVE=release` (`ddl-auto=validate`)
  - `SESSION_COOKIE_SECURE` (`false` local HTTP, `true` HTTPS), `FORWARD_HEADERS_STRATEGY=none`

## 2. Clean Database Installation Order (Maintainer)
```sql
CREATE DATABASE IF NOT EXISTS webdev2_week17_release;
```
```bash
mysql -u root -p webdev2_week17_release < release/schema.sql
mysql -u root -p webdev2_week17_release < release/seed.sql
mysql -u root -p webdev2_week17_release < release/views.sql
```
Substitute `<LOCAL_APP_PASSWORD>` and `<LOCAL_REPORT_PASSWORD>` locally in `release/access_control.sql` and execute as administrator.

## 3. Build, Startup & Smoke Test
```powershell
.\mvnw.cmd --batch-mode --no-transfer-progress clean verify
java -jar target\tasktracker-0.0.1-SNAPSHOT.jar --spring.profiles.active=release
```
Smoke checks:
- `GET http://localhost:8080/api/health` → `200 {"status":"UP","database":"UP"}`
- `GET http://localhost:8080/api/pets` (anonymous) → `401`

## 4. Backup & Safe New-Target Restore
```bash
mysqldump -u root -p --single-transaction --no-tablespaces --skip-comments webdev2_week17_release > backup.sql
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS infoman1_week17_restore_check;"
mysql -u root -p infoman1_week17_restore_check < backup.sql
mysql -u root -p infoman1_week17_restore_check < release/views.sql
```
Re-apply `GRANT SELECT, INSERT, UPDATE, DELETE ON infoman1_week17_restore_check.* TO 'clinic_release'@'localhost';` because ordinary database dumps do not recreate account grants.

## 5. Troubleshooting
- `ddl-auto=validate` fails: verify `release/schema.sql` was imported before starting the JAR.
- Trigger IT `Error 1419`: administrator runs `SET GLOBAL log_bin_trust_function_creators = 1;`.

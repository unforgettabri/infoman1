# INFOMAN1 Week 17 — F5: Reproducible Database Release & Handoff

## 1. Release Architecture & Schema Ownership
The release pairs the packaged Spring Boot JAR (`target/tasktracker-0.0.1-SNAPSHOT.jar`, serving vanilla JS + `/api/**` on the same origin) with a maintainer-installed MySQL `8.0.46` schema (`release/schema.sql`, `seed.sql`, `views.sql`). Runtime runs under `--spring.profiles.active=release` (`spring.jpa.hibernate.ddl-auto=validate`) as `clinic_release@localhost` with DML-only privileges (`SELECT, INSERT, UPDATE, DELETE`).

## 2. Backup Consistency & Restore Strategy
`mysqldump --single-transaction --no-tablespaces --skip-comments` captures a consistent InnoDB snapshot without locking reads during export, provided no concurrent DDL runs during the dump. Restoring into a separate empty target (`infoman1_week17_restore_check`) protects the source database from accidental overwrites. Because logical database dumps do not export `mysql.user` grants, `clinic_release` privileges must be re-applied from `release/access_control.sql` on the target before starting the application.

## 3. Portability & Security Decisions
- **View `DEFINER` portability:** `views.sql` is executed by the target's authorized maintainer (`root` / DBA) after restore so `SQL SECURITY DEFINER` resolves cleanly without embedding admin credentials in `backup.sql`.
- **Sanitized backup:** Committed `week17/backup.sql` omits `app_users` BCrypt hashes (`--ignore-table`), and `SecurityAccountProvisioner` recreates configured test users from environment variables on startup.

## 4. UAT Finding & Resolution
During clean-DB setup rehearsal, `schema.sql` initially failed on fresh import (`ERROR 1824`) because `mysqldump --compact` emitted `clinic_appointments` alphabetically before `clinic_veterinarians`. Wrapping `release/schema.sql` with `SET FOREIGN_KEY_CHECKS=0;` / `SET FOREIGN_KEY_CHECKS=1;` resolved the fresh import, after which `ddl-auto=validate`, restore verification, and all 5+ UAT scenarios passed.

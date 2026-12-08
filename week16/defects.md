# INFOMAN1 Week 16 — Defect Log & Tested Risks

## DEF-01 — READER Account Provisioning / Login Mismatch
- **Symptom:** `POST /api/auth/login` for `clinic-reader` returned `401` in Week 15 when `APP_READER_USERNAME`/`APP_READER_PASSWORD` were unset.
- **Reproduction:** Start `webdev2` without `APP_READER_*` env vars and attempt `READER` login.
- **Expected vs. Actual:** Expected `200` with `ROLE_READER`; actual returned `401`.
- **Root Cause:** `SecurityAccountProvisioner` returns early when both env vars are blank and does not overwrite existing BCrypt hashes.
- **Fix & Location:** Configured valid `APP_READER_USERNAME=clinic-reader` and 12+ char `APP_READER_PASSWORD` in `.env` (`webdev2/.env.example` documents required variables).
- **Retest:** Verified `POST /api/auth/login` (`200`), `clinic-reader · READER` UI (`UAT-07`), CSRF `POST /api/pets` (`403`), and `ClinicApiSecurityTest` (`5/5` pass).

## DEF-02 — MySQL 8.0 Binary Logging Blocked Non-SUPER Trigger Creation in Rollback IT
- **Symptom:** Running `MySqlAppointmentTransactionIT.rollsBackAppointmentWhenSecondWriteFailsAfterFirstFlush` locally on MySQL `8.0.46` failed with `SQLException (ErrorCode 1419): You do not have the SUPER privilege and binary logging is enabled`.
- **Reproduction:** Execute `.\mvnw.cmd -Dtest=MySqlAppointmentTransactionIT -Dweek16.mysql.it=true test` against local MySQL 8.0 with default `log_bin_trust_function_creators = 0` as non-`SUPER` user `week16_test`.
- **Expected vs. Actual:** Expected temporary `BEFORE UPDATE` trigger to be created and prove rollback; actual failed on `CREATE TRIGGER`.
- **Root Cause:** MySQL 8.0 enables binary logging by default and restricts trigger creation by non-`SUPER` accounts unless `log_bin_trust_function_creators = 1` is set by an administrator.
- **Fix & Location:** Enabled `SET GLOBAL log_bin_trust_function_creators = 1;` as DBA (documented in `webdev2/docs/week17/setup.md`) rather than granting `SUPER` to `week16_test`.
- **Retest:** Re-ran `MySqlAppointmentTransactionIT` — **2/2 passed** (`0` failures, `0` errors).

## Tested Risks (Honest Review)
- **Duplicate pet name concurrency:** Application pre-check (`existsByNameIgnoreCase`) is backed by DB `UNIQUE` constraint (`uk_clinic_pet_name`).
- **Delete policy:** Verified `409 Conflict` when deleting referenced owners/pets (`DB-05`), preserving clinical history.

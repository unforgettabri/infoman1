# INFOMAN1 Week 18 — Final Test & Verification Matrix

**Companion Branch:** `webdev2` `finals` (`https://github.com/unforgettabri/webdev2/tree/finals`)  
**MySQL Version:** `8.0.46` | **Java:** `17.0.21.1`

| Area | Verification / Suite | Executed | Passed | Evidence |
|---|---|---|---|---|
| Schema, seed & views | `week13/schema.sql`, `seed.sql`, `views.sql` on `infoman1_week13_f1` + `ERROR 1062/1452/3819` | 3 constraints + view update | All PASS | `../week13/evidence/` |
| SQL transactions & savepoint | `week14/transactions.sql` (commit, `SAVEPOINT`, trigger rollback) on `infoman1_week14_f2` | 3 scenarios | 3/3 PASS | `../week14/evidence/sql-transactions-output.txt` |
| Least privilege & REVOKE | `clinic_app_f3` DML/DDL denial; `clinic_report_f3` view/base denial/`REVOKE`/restore | 6 checks | 6/6 PASS | `../week15/evidence/` |
| DB integration matrix & EXPLAIN | `week16/verification.sql` (`LEFT JOIN` 0-row/multi-row, constraints, `EXPLAIN`) + 14-case matrix | 14 cases | 14/14 PASS | `../week16/test_matrix.md`, `verification-output.txt` |
| Automated unit/API/JPA (`finals`) | `.\mvnw.cmd --batch-mode --no-transfer-progress clean verify` | 13 tests | 13/13 PASS | `webdev2` (`finals`) `docs/week18/test_report.md` |
| MySQL commit/rollback IT (`finals`) | `.\mvnw.cmd -Dtest=MySqlAppointmentTransactionIT -Dweek16.mysql.it=true test` | 2 tests | 2/2 PASS | `webdev2` (`finals`) `docs/week18/test_report.md` |
| Packaged release & restore | `java -jar ... --spring.profiles.active=release` on `webdev2_week17_release` & `infoman1_week17_restore_check` | 6 UATs + restore | All PASS | `../week17/uat.md`, `../week17/evidence/restore-verification.txt` |

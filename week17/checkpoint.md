# INFOMAN1 Week 17 — F5 Checkpoint

**Course Track:** Dual-Course (INFOMAN1 + WEBDEV2)  
**WEBDEV2 Companion Branch:** `week17` (`https://github.com/unforgettabri/webdev2/tree/week17`, application root `/`)  
**Matching Database Release:** `infoman1/week17/release/` (`schema.sql`, `seed.sql`, `views.sql`, `access_control.sql`, `EXECUTION_ORDER.md`)

## Requirement Matrix
| Deliverable | Status | Location |
|---|---|---|
| Clean reproducible release SQL bundle | **Complete** | `release/schema.sql`, `seed.sql`, `views.sql`, `access_control.sql` |
| Setup & backup/restore guide | **Complete** | `setup.md` |
| Separate target restore rehearsal & app verification | **Complete** | `restore_report.md`, `backup.sql`, `evidence/restore-verification.txt` |
| Release UAT (5+ scenarios) | **Complete** | `uat.md`, `evidence/release-uat-*.png` |

## Draft Week 18 Walkthrough Outline
1. `[00:00]` Problem, `finals` / `week18` links, schema & least-privilege `clinic_release` setup
2. `[01:00]` ERD, normalization, and live SQL views (`v_clinic_schedule_summary`, `v_vet_workload_summary`)
3. `[02:15]` Two-resource CRUD, delete protection (`409`), and reload persistence
4. `[03:30]` Atomic appointment booking + `MySqlAppointmentTransactionIT` post-write rollback
5. `[04:45]` Least-privilege `GRANT`/`REVOKE` + backup/restore target verification & restart persistence

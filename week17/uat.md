# INFOMAN1 Week 17 — Release UAT Report

**Date:** 2026-12-09  
**Tested Artifact:** `webdev2` (`week17`) `target/tasktracker-0.0.1-SNAPSHOT.jar` (`--spring.profiles.active=release`)  
**Runtime DB Identity:** `clinic_release@localhost` (`SELECT, INSERT, UPDATE, DELETE` only)

| # | Scenario | Expected | Actual Result | Evidence |
|---|---|---|---|---|
| 1 | **Create & Read** | Create owner `Clara Dizon` + pet `Pippin`, reload | `201`; persisted in MySQL across reload (`#petTotal=2`, `#ownerTotal=2`) | `evidence/release-uat-crud-dashboard.png` |
| 2 | **Update** | Edit `Pippin` → `Pippin II`, age `2`, reload | `200`; updated values persisted after reload | `evidence/release-uat-crud-dashboard.png` |
| 3 | **Delete Policy** | Delete unreferenced `Pippin II` / `Clara Dizon`; protect `Mochi` | Unreferenced deleted (`204`); referenced `Mochi` blocked (`409`) | `webdev2/docs/week16/evidence/UAT-05-delete-policy.png` |
| 4 | **Joined Report / Filter** | Species filter `Cat` empty state + clear; `v_clinic_schedule_summary` | Empty state shown; clear restored `Mochi`; view returned 2 bookings | `evidence/restore-verification.txt` |
| 5 | **Atomic Workflow & Rollback** | Book appointment (`2026-12-22`, `Mochi`, `Jamie Reyes`) + `MySqlAppointmentTransactionIT` rollback | `appointmentCount` incremented `0 → 1` and persisted across JAR restart; rollback IT `2/2` pass | `evidence/release-uat-transaction.png`, `release-uat-restart-persistence.png` |

**Fixes & Limitations:** Fixed `schema.sql` FK import ordering (`SET FOREIGN_KEY_CHECKS=0/1`). Local packaged rehearsal used instead of remote hosting; `GET /` redirects to legacy `/tasks` while Clinic Desk is at `/login.html` / `/index.html`.

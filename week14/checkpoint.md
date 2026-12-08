# INFOMAN1 Week 14 — F2 Checkpoint

**Course Track:** Dual-Course (INFOMAN1 + WEBDEV2)  
**WEBDEV2 Companion Branch:** `week14` (`https://github.com/unforgettabri/webdev2/tree/week14`, application root `/`)  
**Prerequisite Scripts (in execution order):**
1. `week13/schema.sql`
2. `week13/seed.sql`
3. `week13/views.sql`
4. `week14/transactions.sql` (against disposable DB `infoman1_week14_f2`)

---

## 1. Two-Resource CRUD & Delete Policy Summary
| Resource | Endpoints (`webdev2`) | Validation / Error Rules | Delete Policy |
|---|---|---|---|
| **ClinicPet** | `GET/POST /api/pets`, `GET/PUT/PATCH/DELETE /api/pets/{id}` | Blank/negative fields → `400`; duplicate name → `409`; missing ID → `404` | Pet with appointments or vaccination records → `409 Conflict`; unreferenced pet → `204` |
| **Owner** | `GET/POST /api/owners`, `GET/PUT/DELETE /api/owners/{id}` | Blank first/last name → `400`; missing ID → `404` | Owner with registered pets → `409 Conflict`; unreferenced owner → `204` |

---

## 2. Requirement → Feature/File → Evidence Map
| Item | Artifact / Code Path | Test / Verification | Actual Result | Evidence |
|---|---|---|---|---|
| Two-resource CRUD | `ClinicPetApiService`, `OwnerApiService`, `app.js` | Browser create, update, reload, delete (`Biscuit` / `Elena`) | Persisted in MySQL across reload; protected deletes returned `409` | `evidence/crud-create.png`, `crud-update.png`, `crud-delete-policy.png`, `app-crud-and-tx-evidence.txt` |
| SQL Commit (`Scenario A`) | `week14/transactions.sql` | `START TRANSACTION` → `INSERT` + `UPDATE` (`ROW_COUNT()=1`) → `COMMIT` | `appt_count 4 → 5`, `vet_id=1 count 2 → 3` | `evidence/sql-transactions-output.txt` |
| SQL Savepoint vs Full Rollback (`Scenario B`) | `week14/transactions.sql` | `SAVEPOINT after_first_insert` → `UPDATE` → `ROLLBACK TO SAVEPOINT` → `ROLLBACK` | Savepoint kept 1st insert (`6`) & undid 2nd (`1`); full `ROLLBACK` restored `5` & `1` | `evidence/sql-transactions-output.txt` |
| SQL Post-Write Failure (`Scenario C`) | `week14/transactions.sql` | `INSERT` + trigger `ERROR 1644 (45000)` on `UPDATE` → `ROLLBACK` | Both tables matched before-state (`5` & `1`) | `evidence/sql-transactions-output.txt` |
| App Atomic Commit & Rollback | `AppointmentApiService.book`, `MySqlAppointmentTransactionIT` | Browser booking + `MySqlAppointmentTransactionIT` | Browser booking incremented `appointmentCount`; IT proved commit & trigger rollback | `evidence/app-transaction-commit.png`, `app-crud-and-tx-evidence.txt` |

---

## 3. Change Log (`week14/`)
- Added `transactions.sql` (commit, savepoint partial vs. full rollback, and trigger-forced post-write failure rollback).
- Executed `transactions.sql` against `infoman1_week14_f2` (MySQL `8.0.46`) and recorded `evidence/sql-transactions-output.txt`.
- Documented application CRUD/transaction code path and screenshots in `evidence/`, `lecture.md`, and `checkpoint.md`.

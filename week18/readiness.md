# INFOMAN1 Week 18 — Release-Readiness Audit (Ongoing Assessment 6)

**Repository:** `https://github.com/unforgettabri/infoman1` (`main`, `week18/`)  
**Companion App:** `https://github.com/unforgettabri/webdev2/tree/finals`  
**Audit Date:** 2026-12-09

## 1. File Manifest & Requirement-to-Timestamp Map
| Item | File / Location | Video Timestamp |
|---|---|---|
| Release identity & links | [`week18/submission.md`](./submission.md), [`week18/release/.env.example`](./release/.env.example) | `[00:00]` |
| Schema, ERD & normalization | [`week18/release/schema.sql`](./release/schema.sql), [`week13/lecture.md`](../week13/lecture.md) | `[00:45]` |
| Persisted 2-resource CRUD | [`week14/checkpoint.md`](../week14/checkpoint.md), [`week17/uat.md`](../week17/uat.md) | `[02:00]` |
| Views & `LEFT JOIN` / `EXPLAIN` | [`week18/release/views.sql`](./release/views.sql), [`week16/verification.sql`](../week16/verification.sql) | `[03:15]` |
| Transactions, rollback & savepoint | [`week14/transactions.sql`](../week14/transactions.sql), [`week18/lecture.md`](./lecture.md) | `[04:15]` |
| Least privilege & `REVOKE`/restore | [`week18/release/access_control.sql`](./release/access_control.sql), [`week15/evidence/`](../week15/evidence/report-allowed-denied-revoke.txt) | `[05:30]` |
| Tests, setup & restore target | [`week18/setup.md`](./setup.md), [`week18/test_matrix.md`](./test_matrix.md), [`week17/restore_report.md`](../week17/restore_report.md) | `[06:30]` |
| Individual defense & diagnoses | [`week18/lecture.md`](./lecture.md), [`week16/defects.md`](../week16/defects.md) | `[07:15]` |

## 2. Ownership & Known-Limitations Declaration
- **Individual Ownership:** `unforgettabri` is sole author of the schema, SQL verification/transaction/privilege scripts, Spring Boot API/security, vanilla JS frontend, tests, and documentation.
- **Known Limitations:** Local packaged-JAR rehearsal (`http://localhost:8080`, MySQL `8.0.46`) used instead of paid cloud hosting; `GET /` redirects to legacy `/tasks` while Clinic Desk runs at `/login.html` / `/index.html`; HTTP sessions invalidate on server restart while MySQL data persists.

## 3. Repository & Playback Audit Checklist
- [x] `infoman1/week13/` through `week18/` present; historical folders intact.
- [x] `webdev2` `finals` branch created from `week17` and referenced accurately.
- [x] Public repositories accessible; no `.env`, passwords, cookies, or tokens committed.
- [x] `week18/release/`, `setup.md`, `test_matrix.md`, `lecture.md`, `submission.md`, and `evidence/README.md` verified.
- [ ] **Unlisted YouTube walkthrough recorded, URL added to `week18/submission.md`, and signed-out playback/audio verified.**

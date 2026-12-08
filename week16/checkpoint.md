# INFOMAN1 Week 16 — F4 Checkpoint

**Course Track:** Dual-Course (INFOMAN1 + WEBDEV2)  
**WEBDEV2 Companion Branch:** `week16` (`https://github.com/unforgettabri/webdev2/tree/week16`, application root `/`)  
**MySQL Version & Accounts:** MySQL `8.0.46` (`infoman1_week16_f4`, `webdev2_week16_it_local` as `week16_test`, `webdev2_lab7` as `clinic_app`)

## Feature-Complete Checklist
- [x] Three+ related InnoDB domain tables (`clinic_owners`, `clinic_pets`, `clinic_veterinarians`, `clinic_appointments`, `clinic_vaccination_records`)
- [x] Persisted CRUD for two principal resources (`ClinicPet`, `Owner`)
- [x] 14 reproducible tests executed across positive, boundary, and negative cases (`test_matrix.md`)
- [x] Independent report verification (`LEFT JOIN` with zero-row & multi-row fixtures, `verification.sql`)
- [x] Real MySQL commit and post-write failure rollback verified (`MySqlAppointmentTransactionIT`: 2/2 PASS)
- [x] `EXPLAIN` plan analyzed (`evidence/verification-output.txt`)
- [x] Defects (`DEF-01`, `DEF-02`) diagnosed, fixed, and retested (`defects.md`)

## Remaining Limitations
- Paid cloud hosting is not used; verification ran locally on MySQL `8.0.46` and in GitHub Actions (MySQL `8.4`).
- `GET /` in `webdev2` redirects to legacy `/tasks`; Clinic Desk UI is at `/login.html` and `/index.html`.

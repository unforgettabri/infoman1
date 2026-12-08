# INFOMAN1 Week 14 — F2: CRUD and Reliable Transactions

**Project:** Clinic Desk (Dual-Course: INFOMAN1 + WEBDEV2)  
**Companion App:** `https://github.com/unforgettabri/webdev2/tree/week14` (root `/`)  
**Database Engine:** MySQL `8.0.46` (InnoDB)

---

## 1. Business Invariant & Transaction Boundary
- **Invariant:** Every appointment persisted in `clinic_appointments` must have a matching increment of `1` in `clinic_veterinarians.appointment_count` for the assigned veterinarian, and `appointment_count` must never become negative or diverge from committed bookings.
- **Transaction Boundary (`AppointmentApiService.book`):**
  - **Start:** When `AppointmentApiController` invokes the Spring-proxied public `@Transactional` method `AppointmentApiService.book(AppointmentBookingRequest)`.
  - **Writes inside boundary:**
    1. Validate pet exists (`pets.findById`) and acquire a pessimistic write lock on the veterinarian (`veterinarians.findByIdForUpdate`).
    2. Insert and flush the `Appointment` row (`appointments.saveAndFlush(appointment)`).
    3. Increment `vet.appointmentCount` and flush `Veterinarian` (`veterinarians.saveAndFlush(vet)`).
  - **Success commit:** Method returns `AppointmentResponseDTO` normally; Spring commits both writes atomically.
  - **Failure rollback:** Any uncaught `RuntimeException` (such as a `BEFORE UPDATE` SQL trigger error or constraint failure after the first flush) triggers Spring's transaction interceptor to roll back both the appointment insert and the veterinarian update.
  - **Avoiding `@Transactional` traps:** `book(...)` is called externally from `AppointmentApiController` through Spring's AOP proxy (never via self-invocation inside `AppointmentApiService`), and runtime exceptions are not caught and swallowed inside `book(...)`.

---

## 2. ACID Properties in Clinic Desk
- **Atomicity:** `appointments.saveAndFlush` and `veterinarians.saveAndFlush` share one InnoDB transaction. As shown in `evidence/sql-transactions-output.txt` (Scenario C) and `MySqlAppointmentTransactionIT`, when the `UPDATE` on `clinic_veterinarians` fails with `ERROR 1644 (45000)` after the `INSERT`, `ROLLBACK` removes the appointment so neither table changes.
- **Consistency:** `NOT NULL`, `UNIQUE` (`uk_clinic_pet_name`), `CHECK` (`age >= 0`, `appointment_count >= 0`), and `FOREIGN KEY` constraints plus service invariants remain satisfied before and after every transaction.
- **Isolation:** `findByIdForUpdate` acquires an InnoDB row lock (`SELECT ... FOR UPDATE`) on the target veterinarian row so concurrent bookings serialize cleanly rather than reading stale `appointment_count` values.
- **Durability:** Committed bookings (`Scenario A`: `appt_count 4 → 5`, `vet_id=1 appointment_count 2 → 3`) survive server restarts in InnoDB tablespaces.

---

## 3. Full Rollback vs. Savepoint Rollback
In `week14/transactions.sql` (Scenario B, `evidence/sql-transactions-output.txt`):
1. Starting from `appt_count = 5` and `vet_id=2` `appointment_count = 1`, the transaction inserted an appointment (`appt_count_in_tx = 6`) and created `SAVEPOINT after_first_insert`.
2. A second statement updated `clinic_veterinarians` (`vet2_count_in_tx = 2`).
3. `ROLLBACK TO SAVEPOINT after_first_insert` undid **only** the second mutation (`vet2_count_after_sp = 1`) while keeping the first insert visible inside the open transaction (`appt_count_after_sp = 6`) — and did **not** commit or end the transaction.
4. Executing `ROLLBACK` afterward undid the entire transaction, restoring both tables to their pre-transaction state (`appt_count_after_full_rb = 5`, `vet2_count_after_full_rb = 1`).

---

## 4. Concurrency Control & Safe CRUD Decisions
- **Race condition & control:** Without locking, two concurrent `book` requests for the same veterinarian could both read `appointment_count = 1` and both write `2` (lost update). `VeterinarianRepository.findByIdForUpdate` (`PESSIMISTIC_WRITE` / `SELECT ... FOR UPDATE`) combined with `@Version` (`version` column) prevents lost updates while keeping the transaction short (executed only on form submit, never held while the user types).
- **Safe CRUD & delete policy:** All queries use Spring Data JPA bound parameters (no string concatenation). Before `PUT`/`PATCH`/`DELETE`, `ClinicPetApiService` and `OwnerApiService` look up the record by primary key (`404` if missing). Deleting a pet with appointments/vaccinations or an owner with pets returns `409 Conflict` rather than disabling foreign keys or cascading away clinical history.

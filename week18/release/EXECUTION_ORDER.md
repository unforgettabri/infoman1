# Week 17 Release SQL Execution Order

1. Create a fresh target database as administrator (e.g. `CREATE DATABASE IF NOT EXISTS webdev2_week17_release;`).
2. `mysql -u root -p webdev2_week17_release < release/schema.sql`
3. `mysql -u root -p webdev2_week17_release < release/seed.sql` *(optional synthetic demo data)*
4. `mysql -u root -p webdev2_week17_release < release/views.sql`
5. Substitute placeholders in `release/access_control.sql` locally and execute as administrator.

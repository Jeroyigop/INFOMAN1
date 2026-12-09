# Week 15 screenshot checklist

Capture the following images before the Week 15 presentation:

1. `runtime-account-identity-and-grants.png`
   - Open a fresh MySQL session as `capstone_app`.
   - Select `week14_lab`.
   - Show `USER()`, `CURRENT_USER()`, `DATABASE()`, and `SHOW GRANTS`.

2. `runtime-ddl-denied.png`
   - In the same `capstone_app` session, run the CREATE TABLE probe.
   - Capture the `ERROR 1142` denial.

3. `report-account-identity-and-grants.png`
   - Open a fresh MySQL session as `capstone_report`.
   - Show `USER()`, `CURRENT_USER()`, `DATABASE()`, and `SHOW GRANTS`.

4. `report-view-read-allowed.png`
   - As `capstone_report`, select all columns from `pet_visit_report`.
   - Capture the returned rows.

5. `report-base-table-read-denied.png`
   - As `capstone_report`, run `SELECT * FROM pet`.
   - Capture the `ERROR 1142` denial.

6. `report-base-table-update-denied.png`
   - As `capstone_report`, run the base-table UPDATE probe.
   - Capture the `ERROR 1142` denial.

7. `report-view-revoked-denied.png`
   - As the maintainer, revoke view SELECT.
   - Open a fresh report session and select from `pet_visit_report`.
   - Capture the `ERROR 1142` denial.

8. `report-view-restored.png`
   - As the maintainer, restore only view SELECT.
   - Open a fresh report session and select from `pet_visit_report`.
   - Capture the returned rows.

9. Application CRUD persistence
   - Use a fresh browser session with the running Pet Registry.
   - Create and then update a distinctly named pet and owner.
   - Confirm the new values remain in the list after refresh.
   - Delete the test records if they are not needed.
   - Capture one before/after browser screenshot and verify the rows directly in MySQL.

Do not capture passwords, password hashes, or credential-bearing connection strings.

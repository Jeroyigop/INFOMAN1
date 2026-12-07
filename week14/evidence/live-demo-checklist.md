# Week 14 live demo evidence checklist

The automated integration results are in `application-transaction-tests.txt`. The following screenshots require the local MySQL server and the app to be running; do not use the Week 13 database for the transaction lab.

## Application CRUD

1. Run `transactions.sql` once to provision and seed the disposable `week14_lab` database. Start the app from `C:\Users\User\WEBDEV2` with the Week 13 MySQL connection variables set in that same PowerShell session, but set `MYSQL_DATABASE` to `week14_lab`:

   ```powershell
   $env:MYSQL_DATABASE = "week14_lab"
   .\mvnw.cmd spring-boot:run
   ```

2. Open `http://localhost:8080/week14.html`.
3. Use the Pet form to create a pet, confirm it appears in the list, reload the page, then use Edit and Delete. Use a pet with visit history to show the 409 in-use message.
4. Repeat for Owners. Confirm persisted list after reload, update an owner, and show that an owner with visit history cannot be deleted.
5. Capture the browser URL, form/result, and visible persisted list. Do not expose credentials.

## Application transaction

Use the Atomic new-patient intake form with a new microchip and new owner email. Capture the success message containing pet, owner, and visit IDs, then verify the records using MySQL queries in `mysql-verification.sql` (adjust the query to the committed intake marker if using values other than the SQL lab's fixed marker).

For the failure case, submit a new microchip with an owner email that already exists. The app should return 409. Query `pet`, `pet_owner`, and `vet_visit` afterward to show the new pet and visit are absent while the original owner remains. The automated test forces this same post-pet-insert constraint failure.

## SQL transaction and savepoint

Connect MySQL on port 3307 and run `week14/transactions.sql` only against its disposable `week14_lab` database. Capture:

- the success `COMMIT` and joined row output;
- the controlled duplicate-email failure result and zero failure-pet/visit counts;
- the state after `ROLLBACK TO SAVEPOINT` (pet name changed, owner phone restored);
- the final state after full `ROLLBACK` (both original values restored).

After the commit, run `mysql-verification.sql` from a separate connection to demonstrate durability and committed visibility. The transaction script is one-time per fresh lab schema; do not run it against production or `week13`.

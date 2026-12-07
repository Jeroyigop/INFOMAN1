# INFOMAN1 Week 15 checkpoint

## Continuity and locations

- F1 schema, seed, and original view are in [Week 13](../week13/schema.sql), [seed](../week13/seed.sql), and [views](../week13/views.sql).
- F2 transaction lab and application behavior are in [Week 14](../week14/transactions.sql) and the existing Pet Clinic app.
- The application repository is `C:\Users\User\WEBDEV2`, branch `week11`; the Spring Boot root is `pom.xml`. The app source is not copied into INFOMAN1. The Week 14 app changes remain in the WEBDEV2 worktree.
- INFOMAN1 deliverables are in `week15/` on `main`.
- Run the F2 setup once first to provision the disposable `week14_lab` database. Then run [report-view.sql](report-view.sql) as the authorized schema maintainer, followed by a locally substituted copy of [access_control.sql](access_control.sql).

## Runtime configuration and schema ownership

The runtime environment variables are `MYSQL_HOST`, `MYSQL_PORT`, `MYSQL_DATABASE`, `MYSQL_USER`, and `MYSQL_PASSWORD`. For the local test setup, use host `localhost`, port `3307`, database `week14_lab`, and user `capstone_app`. `MYSQL_USER` and `MYSQL_PASSWORD` are mandatory; the application no longer defaults the user to root. Supply the password only through the local process environment.

The schema maintainer owns all DDL and migrations. The runtime application uses `spring.jpa.hibernate.ddl-auto=validate`, so it must not need CREATE/ALTER/DROP privileges to start. Week 15's view definition is an explicit maintainer operation; account provisioning is separate and is not run by the application.

## Permission summary

| Identity | Effective scope intended | Evidence to capture |
|---|---|---|
| Existing local maintainer | Authorized schema/account management | `SHOW CREATE VIEW`, provisioned account grants |
| `capstone_app`@`localhost` | CRUD `pet` and `pet_owner`; SELECT/INSERT `vet_visit`; no DDL | Identity/grants, app CRUD success, test CREATE TABLE denied |
| `capstone_report`@`localhost` | SELECT only `week14_lab.pet_visit_report`; no base-table access or writes | Identity/grants, view SELECT success, base-table SELECT/UPDATE denied |

Application users are not MySQL accounts. The backend uses `capstone_app`; application authorization would be a separate layer and is not claimed to exist here. The view is `SQL SECURITY DEFINER` and exposes only approved report columns; the report grant does not include base tables.

## Evidence status

The sanitized grant template and verification queries are ready. Live checks were performed on local MySQL 8.0.46 against `week14_lab`. Actual results and evidence paths are recorded in [evidence/capture-record.md](evidence/capture-record.md); no passwords are recorded.

The Maven regression suite passed 11 tests using isolated H2 databases; see [application-tests.txt](evidence/application-tests.txt). This is not a substitute for the live restricted-account checks below.

| Operation | Expected | Actual evidence |
|---|---|---|
| Runtime app CRUD as `capstone_app` | Allowed; persisted records verify in MySQL | User reports the app is working; persisted CRUD evidence remains to be captured. |
| Runtime CREATE TABLE probe | Denied | Denied with MySQL error 1142; see [runtime DDL evidence](runtime-ddl-denied.png). |
| Report SELECT from approved view | Allowed | Returned 4 rows; see [report read evidence](report-view-read-allowed.png). |
| Report base-table read/write | Denied | SELECT and UPDATE denied with MySQL error 1142; see [read denial](report-base-table-read-denied.png) and [write denial](report-base-table-update-denied.png). |
| Revoke view SELECT, reconnect, read view | Denied | SELECT denied with MySQL error 1142; see [revoked-view evidence](report-view-revoked-denied.png). |
| Restore only view SELECT, reconnect, read view | Allowed | Returned 4 rows after the grant was restored; see [restored-view evidence](report-view-restored.png). |

`access_control.sql` contains no real credentials and does not drop existing accounts. Replace the placeholders only in a local copy outside Git. Do not commit the substituted file or include passwords in screenshots.

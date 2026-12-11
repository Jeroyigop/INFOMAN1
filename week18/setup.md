# INFOMAN1 Week 18 — Final Setup Guide (setup.md)

## Clean Installation from Scratch

### Prerequisites

- **JDK 17** (or compatible; rehearsal used JDK 21.0.8)
- **Maven** (wrapper included: `mvnw.cmd` / `mvnw`)
- **MySQL 8.x** (8.0.46 tested) for production; H2 file mode for local rehearsal
- **Git** to clone the repository
- **DBA access** to create database and accounts
- **Windows PowerShell** (commands shown for Windows; adapt for Linux/macOS)

### 1. Clone and Checkout Finals Branch

```powershell
git clone https://github.com/Jeroyigop/WEBDEV2.git
cd WEBDEV2
git switch finals
```

### 2. Build the Packaged JAR

```powershell
.\mvnw.cmd clean verify
```

Output: `target/webdev2-0.0.1-SNAPSHOT.jar` (executable JAR with embedded Tomcat).

### 3. Install Database (DBA Step)

On MySQL server, as DBA (root or equivalent):

```sql
-- Create database
CREATE DATABASE webdev2_finals
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- Run schema, seed, views, access_control in order
SOURCE C:/Users/User/INFOMAN1/week18/release/schema.sql;
SOURCE C:/Users/User/INFOMAN1/week18/release/seed.sql;
SOURCE C:/Users/User/INFOMAN1/week18/release/views.sql;
SOURCE C:/Users/User/INFOMAN1/week18/release/access_control.sql;
```

**Before running `access_control.sql`**: Edit the file and replace all `REPLACE_WITH_*` password placeholders with strong local secrets (12+ characters). Save locally only — do not commit.

### 4. Configure Runtime Environment Variables

Set in your shell (PowerShell example). **Never put secrets in command history or scripts.**

```powershell
# Database connection (runtime account from access_control.sql)
$env:MYSQL_DATABASE="webdev2_finals"
$env:MYSQL_USER="webdev2_finals_app"
$env:MYSQL_PASSWORD=(Read-Host "Runtime DB password" -AsSecureString |
  ForEach-Object { [System.Net.NetworkCredential]::new("", $_).Password })

# Bootstrap accounts (fictional; LocalAccountBootstrap creates/updates on startup)
$env:APP_READER_USERNAME="finals-reader"
$env:APP_READER_PASSWORD=(Read-Host "Reader password (12+ chars)" -AsSecureString |
  ForEach-Object { [System.Net.NetworkCredential]::new("", $_).Password })
$env:APP_MANAGER_USERNAME="finals-manager"
$env:APP_MANAGER_PASSWORD=(Read-Host "Manager password (12+ chars)" -AsSecureString |
  ForEach-Object { [System.Net.NetworkCredential]::new("", $_).Password })

# Session cookie: false for local HTTP, true for HTTPS behind proxy
$env:SESSION_COOKIE_SECURE="false"

# Forwarded headers: only 'framework' if trusted proxy terminates TLS
$env:SERVER_FORWARD_HEADERS_STRATEGY="none"

# CORS: empty for same-origin; or exactly one HTTPS origin for separate frontend
$env:APP_CORS_ALLOWED_ORIGIN=""
```

### 5. Start the Application

```powershell
java -jar .\target\webdev2-0.0.1-SNAPSHOT.jar
```

Application starts on `http://localhost:8080`.

### 6. Smoke Test

```powershell
# Frontend served
curl.exe -i http://localhost:8080/
# Expected: HTTP 200, HTML content

# Health check (public, proves DB connectivity)
curl.exe -i http://localhost:8080/api/health
# Expected: HTTP 200, JSON like {"status":"UP","database":"connected","petCount":4}

# CSRF token (proves session/cookie works)
curl.exe -i http://localhost:8080/api/csrf
# Expected: HTTP 200, JSON with csrfToken, sets JSESSIONID cookie (HttpOnly, SameSite=Strict)

# Protected read without auth
curl.exe -i http://localhost:8080/api/pets
# Expected: HTTP 401, JSON error
```

## Local Rehearsal with H2 (No MySQL Required)

For quick local verification without MySQL:

```powershell
# Use H2 file database (persists across restarts)
$env:SPRING_DATASOURCE_URL="jdbc:h2:file:C:/path/to/finals-h2-db;MODE=MySQL;DB_CLOSE_ON_EXIT=FALSE"
$env:SPRING_DATASOURCE_USERNAME="sa"
$env:SPRING_DATASOURCE_PASSWORD=""
$env:SPRING_DATASOURCE_DRIVER_CLASS_NAME="org.h2.Driver"
$env:SPRING_JPA_DATABASE_PLATFORM="org.hibernate.dialect.H2Dialect"
$env:SPRING_JPA_HIBERNATE_DDL_AUTO="update"

# Bootstrap accounts still needed
$env:APP_READER_USERNAME="finals-reader"
$env:APP_READER_PASSWORD="FinalsTestPass123!"
$env:APP_MANAGER_USERNAME="finals-manager"
$env:APP_MANAGER_PASSWORD="FinalsTestPass123!"

java -jar .\target\webdev2-0.0.1-SNAPSHOT.jar
```

**Note**: H2 rehearsal proves executable startup, authentication, CSRF, role auth, filtering, transaction behavior, and restart persistence. It does **not** replace MySQL constraint/privilege verification.

## Backup and Safe Restore Instructions

### Prerequisites for Restore Rehearsal

- Source database: `webdev2_finals` (populated by seed + runtime writes)
- Target database: `webdev2_finals_restore_check` (NEW empty database)
- Separate backup/restore accounts (created by `access_control.sql`)

### Backup (Run on Source)

```powershell
# Interactive password for backup account (no secrets in command)
mysqldump -u webdev2_finals_backup -p \
  --single-transaction \
  --no-tablespaces \
  --no-create-db \
  webdev2_finals > backup.sql
```

### Inspect Backup

```powershell
# Verify no CREATE DATABASE/USE statements
Select-String -Pattern "CREATE DATABASE|USE \`" backup.sql
# Should return nothing

# Note view DEFINER (will be source-specific)
Select-String -Pattern "DEFINER" backup.sql
```

### Restore Target Setup (DBA on Target Server)

```sql
-- 1. Create target database
CREATE DATABASE webdev2_finals_restore_check
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

-- 2. Create runtime account on target
CREATE USER 'webdev2_finals_app'@'localhost' IDENTIFIED BY 'local_restore_runtime_secret';
GRANT SELECT, INSERT, UPDATE, DELETE
  ON webdev2_finals_restore_check.*
  TO 'webdev2_finals_app'@'localhost';
```

### Restore (Run on Target)

```powershell
# Interactive password for restore account
mysql -u webdev2_finals_restore -p webdev2_finals_restore_check < backup.sql
```

### Post-Restore Fix (If View DEFINER Mismatch)

```sql
-- DBA recreates view on target so DEFINER matches target environment
SOURCE C:/Users/User/INFOMAN1/week18/release/views.sql;
```

### Verify Restore

```sql
-- Table counts
SELECT 'pet' AS t, COUNT(*) c FROM pet UNION ALL
SELECT 'pet_owner', COUNT(*) FROM pet_owner UNION ALL
SELECT 'vet_visit', COUNT(*) FROM vet_visit UNION ALL
SELECT 'app_user', COUNT(*) FROM app_user;

-- View results
SELECT COUNT(*) AS total_rows FROM pet_visit_report;
SELECT COUNT(DISTINCT pet_id) AS distinct_pets FROM pet_visit_report;
SELECT SUM(fee) AS total_fees FROM pet_visit_report;

-- Constraints
SHOW CREATE TABLE pet;
SHOW CREATE TABLE vet_visit;
```

### Point Application at Restore Target

Update environment variable and restart:

```powershell
$env:MYSQL_DATABASE="webdev2_finals_restore_check"
$env:MYSQL_PASSWORD=(Read-Host "Restore target runtime password" -AsSecureString | ...)
java -jar .\target\webdev2-0.0.1-SNAPSHOT.jar
```

Run smoke test again (step 6) against restore target.

## Deterministic Backup from Seed (For Assessment)

To generate a clean backup containing only the submitted fictional seed data:

```powershell
# 1. Create seed-only database
mysql -u root -p -e "CREATE DATABASE webdev2_finals_seed CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;"

# 2. Apply schema, seed, views, access_control
mysql -u root -p webdev2_finals_seed < C:/Users/User/INFOMAN1/week18/release/schema.sql
mysql -u root -p webdev2_finals_seed < C:/Users/User/INFOMAN1/week18/release/seed.sql
mysql -u root -p webdev2_finals_seed < C:/Users/User/INFOMAN1/week18/release/views.sql
mysql -u root -p webdev2_finals_seed < C:/Users/User/INFOMAN1/week18/release/access_control.sql

# 3. Generate backup
mysqldump -u webdev2_finals_backup -p \
  --single-transaction --no-tablespaces --no-create-db \
  webdev2_finals_seed > backup_from_seed.sql

# 4. Clean up
mysql -u root -p -e "DROP DATABASE webdev2_finals_seed;"
```

This `backup_from_seed.sql` is the assessment artifact — reproducible, no runtime data.

## Troubleshooting

| Symptom | Likely Cause | Fix |
|---------|--------------|-----|
| `401` on login | Wrong bootstrap username/password env vars | Check `APP_READER_USERNAME`, `APP_READER_PASSWORD`, `APP_MANAGER_*` |
| `403` on mutation | Reader role or missing/invalid CSRF | Login as manager; ensure `GET /api/csrf` called first |
| `Unable to determine Dialect` | Driver/dialect mismatch for DB | Set `SPRING_DATASOURCE_DRIVER_CLASS_NAME` and `SPRING_JPA_DATABASE_PLATFORM` |
| Hibernate schema mismatch | Runtime `ddl-auto=update` on MySQL | Stop app; run DBA-reviewed DDL; use `ddl-auto=validate` |
| Session lost on HTTPS | Proxy not forwarding headers / cookie secure | Set `SERVER_FORWARD_HEADERS_STRATEGY=framework`, `SESSION_COOKIE_SECURE=true` |
| CORS error | `APP_CORS_ALLOWED_ORIGIN` mismatch | Set to exactly one HTTPS origin; no wildcard |

## Security Reminders

- **No real passwords in Git**, `.env`, Docker, or JAR.
- **Runtime account**: `SELECT, INSERT, UPDATE, DELETE` only.
- **Backup/restore accounts**: Separate from runtime; minimal privileges.
- **Report account**: `SELECT` on view + base tables only.
- **HTTPS in production**: `SESSION_COOKIE_SECURE=true`, trusted proxy, `SERVER_FORWARD_HEADERS_STRATEGY=framework`.
- **MySQL not exposed publicly**: Application owns database communication.
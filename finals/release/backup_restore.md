# INFOMAN1 Week 18 — Backup Generation & Restore Procedure (release/backup_restore.md)

## Deterministic Backup Generation (from submitted seed)

Since the actual runtime database contains data written by the application, the **submitted backup** for assessment is generated from the **seed-only state** (schema + seed + views + access_control). This produces a clean, reproducible backup containing only fictional data.

### Generate Backup from Seed State

```powershell
# Prerequisites:
# 1. MySQL 8.0.46 running on localhost:3307
# 2. DBA credentials (root)
# 3. Backup account created by access_control.sql

# Step 1: Create a clean seed-only database
mysql -u root -p -e "
  CREATE DATABASE webdev2_finals_seed
    CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
"

# Step 2: Apply schema, seed, views, access_control IN ORDER
mysql -u root -p webdev2_finals_seed < C:/Users/User/INFOMAN1/week18/release/schema.sql
mysql -u root -p webdev2_finals_seed < C:/Users/User/INFOMAN1/week18/release/seed.sql
mysql -u root -p webdev2_finals_seed < C:/Users/User/INFOMAN1/week18/release/views.sql
mysql -u root -p webdev2_finals_seed < C:/Users/User/INFOMAN1/week18/release/access_control.sql

# Step 3: Generate backup using backup account (interactive password)
mysqldump -u webdev2_finals_backup -p \
  --single-transaction \
  --no-tablespaces \
  --no-create-db \
  webdev2_finals_seed > backup_from_seed.sql

# Step 4: Verify backup
# - No CREATE DATABASE / USE statements
Select-String -Pattern "CREATE DATABASE|USE \`" backup_from_seed.sql
# Should return nothing

# - View DEFINER noted (will be source-specific)
Select-String -Pattern "DEFINER" backup_from_seed.sql

# Step 5: Clean up seed database (optional)
mysql -u root -p -e "DROP DATABASE webdev2_finals_seed;"
```

### Restore Procedure (to a NEW empty target database)

```powershell
# Prerequisites:
# 1. MySQL 8.0.46 on target server
# 2. DBA credentials on target
# 3. Backup file: backup_from_seed.sql

# Step 1: DBA creates NEW empty target database (different name!)
mysql -u root -p -e "
  CREATE DATABASE webdev2_finals_restore_check
    CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
"

# Step 2: DBA creates runtime account on target
mysql -u root -p -e "
  CREATE USER 'webdev2_finals_app'@'localhost' IDENTIFIED BY 'local_restore_runtime_secret';
  GRANT SELECT, INSERT, UPDATE, DELETE
    ON webdev2_finals_restore_check.*
    TO 'webdev2_finals_app'@'localhost';
"

# Step 3: Restore using restore account (interactive password)
mysql -u webdev2_finals_restore -p webdev2_finals_restore_check < backup_from_seed.sql

# Step 4: Fix view DEFINER (recreate view on target)
mysql -u root -p webdev2_finals_restore_check < C:/Users/User/INFOMAN1/week18/release/views.sql

# Step 5: Verify restore
mysql -u root -p webdev2_finals_restore_check -e "
  SELECT 'pet' AS t, COUNT(*) c FROM pet UNION ALL
  SELECT 'pet_owner', COUNT(*) FROM pet_owner UNION ALL
  SELECT 'vet_visit', COUNT(*) FROM vet_visit UNION ALL
  SELECT 'app_user', COUNT(*) FROM app_user;
"
# Expected: pet=4, pet_owner=3, vet_visit=4, app_user=2

mysql -u root -p webdev2_finals_restore_check -e "
  SELECT COUNT(*) AS total_rows FROM pet_visit_report;
  SELECT COUNT(DISTINCT pet_id) AS distinct_pets FROM pet_visit_report;
  SELECT SUM(fee) AS total_fees FROM pet_visit_report;
"
# Expected: total_rows=5, distinct_pets=4, total_fees=2300.00

mysql -u root -p webdev2_finals_restore_check -e "
  SHOW GRANTS FOR 'webdev2_finals_app'@'localhost';
"
# Expected: Only SELECT, INSERT, UPDATE, DELETE

# Step 6: Point application at restore target and verify
# Update env vars:
# MYSQL_DATABASE=webdev2_finals_restore_check
# MYSQL_PASSWORD=local_restore_runtime_secret
# java -jar target/webdev2-0.0.1-SNAPSHOT.jar
# Run smoke tests (config_examples.md)
```

## Safety Rules

1. **Never restore to the source database** — target must be a different, newly created database
2. **Never use root/runtime account for backup/restore** — use dedicated backup/restore accounts
3. **Inspect backup before restore** — verify no `CREATE DATABASE`, no real data, DEFINER noted
4. **Recreate view after restore** — fixes DEFINER mismatch on target
5. **Reprovision grants from template** — grants are not in dump; apply from `access_control.sql`
6. **No secrets in backup, commands, or logs** — use interactive password prompts (`-p`)

## Backup Contents (from seed)

The generated `backup_from_seed.sql` contains only:
- 4 fictional pets (W18-CHIP-001 through W18-CHIP-004)
- 3 fictional owners (*.example.test emails)
- 4 fictional visits (with fees totaling 2300.00)
- 2 fictional app_user accounts (password hashes are placeholders)
- Table structures, constraints, indexes
- View definition (with source DEFINER)

No runtime-written data, no real credentials, no production information.
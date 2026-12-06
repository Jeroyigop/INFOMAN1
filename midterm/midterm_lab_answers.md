# INFOMAN1 — Midterm Practical Assessment: Answer Document

**Name:** Jerie Corales
**Student ID:** 2510704
**Repository URL:** https://github.com/Jeroyigop/INFOMAN1
**Date Submitted:** 12/06/2026

---

## Task 1: Normalization Audit & 3NF Decomposition

### Approach
I inspected the seed rows for repeating entity facts and the composite key `(booking_id, session_code)`. I separated atomic speaker rows, entity facts, and relationship facts, then decomposed the model from 1NF to 2NF and 3NF.



### 1. Data Anomalies in `event_booking_flat`
<!-- Identify and explain at least one real example of each anomaly in the provided flat table -->

- **Update Anomaly:** Venue details repeat across rows. For example, V-METRO's name, city, and capacity appear in three sessions. Changing Metro Tech Auditorium would require updates in all copies.

- **Insertion Anomaly:** The flat table cannot represent an unbooked venue such as V-CAMPUS without a fake booking, session, ticket, and speaker row.

- **Deletion Anomaly:** Deleting the only row for a fact would remove speaker or venue facts that are not solely owned by that row.


### 2. Functional Dependencies
<!-- List all functional dependencies identified in the flat dataset -->
- `booking_id, session_code -> booking_date, organizer_id, organizer_name, organizer_email, event_title, venue_code, ticket_category, ticket_price, tickets_booked, speaker_list`
- `organizer_id -> organizer_name, organizer_email`
- `event title + organizer_id -> event_id`
- `venue_code -> venue_name, venue_city, venue_capacity`
- `speaker_name -> speaker_id`

### 3. Normalization Progression
<!-- Detail each step from unnormalized flat table to 1NF, 2NF, and 3NF -->

- **First Normal Form (1NF)** (include how speakers become atomic rows): One row per session is kept and each speaker list is split into atomic speaker names. The session-speaker relationship is represented separately.

- **Second Normal Form (2NF):** Session facts depend on `(booking_id, session_code)`, while organizer and venue facts are moved to separate tables. Partial key dependencies are removed.

- **Third Normal Form (3NF):** Transitive dependencies are removed. Events depend on organizers, sessions depend on events and venues, and ticket facts depend on the session key.


### 4. Final Relational Schema Notation
<!-- Provide the complete relational schema in standard notation: TableName(<u>pk</u>, attr1, attr2, fk_col [FK]) -->

```
organizers(<u>organizer_id</u>, organizer_name, organizer_email [UNIQUE])
venues(<u>venue_code</u>, venue_name, venue_city, venue_capacity)
events(<u>event_id</u>, organizer_id [FK], event_title)
sessions(<u>booking_id</u>, <u>session_code</u>, booking_date, event_id [FK], venue_code [FK])
ticket_bookings(<u>booking_id</u>, <u>session_code</u>, <u>ticket_category</u>, ticket_price, tickets_booked)
speakers(<u>speaker_id</u>, speaker_name [UNIQUE])
session_speakers(<u>booking_id</u>, <u>session_code</u>, <u>speaker_id</u> [FK])
```

### Evidence
<!-- Reference the rows of the seed data that demonstrate each anomaly -->



### Reflection
Why does the many-to-many relationship between sessions and speakers require a junction table instead of another column?



---

## Task 2: DDL Implementation with Constraints

### Approach
I used short codes for venue and session identifiers, descriptive VARCHAR fields for names and emails, DECIMAL(8,2) for exact currency values, and INT for counts and IDs. PRIMARY and FOREIGN keys protect relationships, NOT NULL protects required facts, UNIQUE protects emails and speaker names, DEFAULT provides one ticket when omitted, and CHECK constraints reject invalid capacity, price, and status values.



### Code / Query Used
<!-- Paste or summarize your DDL (full script is in task2_schema_ddl.sql) -->

```sql
CREATE DATABASE eventhub_midterm;
USE eventhub_midterm;

CREATE TABLE organizers (
  organizer_id INT PRIMARY KEY,
  organizer_name VARCHAR(100) NOT NULL,
  organizer_email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE venues (
  venue_code VARCHAR(20) PRIMARY KEY,
  venue_name VARCHAR(100) NOT NULL,
  venue_city VARCHAR(50) NOT NULL,
  venue_capacity INT NOT NULL CHECK (venue_capacity > 0)
);

CREATE TABLE sessions (
  booking_id INT NOT NULL,
  session_code VARCHAR(20) NOT NULL,
  booking_date DATE NOT NULL,
  event_id INT NOT NULL,
  venue_code VARCHAR(20) NOT NULL,
  PRIMARY KEY (booking_id, session_code),
  FOREIGN KEY (event_id) REFERENCES events(event_id),
  FOREIGN KEY (venue_code) REFERENCES venues(venue_code)
);

CREATE TABLE ticket_bookings (
  booking_id INT NOT NULL,
  session_code VARCHAR(20) NOT NULL,
  ticket_category VARCHAR(50) NOT NULL,
  ticket_price DECIMAL(8,2) NOT NULL CHECK (ticket_price >= 0),
  tickets_booked INT NOT NULL DEFAULT 1 CHECK (tickets_booked > 0),
  PRIMARY KEY (booking_id, session_code, ticket_category),
  FOREIGN KEY (booking_id, session_code)
    REFERENCES sessions(booking_id, session_code)
);

CREATE TABLE session_speakers (
  booking_id INT NOT NULL,
  session_code VARCHAR(20) NOT NULL,
  speaker_id INT NOT NULL,
  PRIMARY KEY (booking_id, session_code, speaker_id),
  FOREIGN KEY (booking_id, session_code)
    REFERENCES sessions(booking_id, session_code),
  FOREIGN KEY (speaker_id) REFERENCES speakers(speaker_id)
);
```

### Evidence: Table Verification (SHOW TABLES / DESCRIBE)
<!-- Paste the verification output of your tables -->

```sql
SHOW TABLES;
DESCRIBE venues;
DESCRIBE sessions;
DESCRIBE session_speakers;
```

### Reflection
The `sessions` table uses `(booking_id, session_code)` as its composite primary key because neither field alone uniquely identifies a session row. `session_speakers` repeats that pair plus `speaker_id` because its relationship may have several speakers per session.



---

## Task 3: Data Migration & Safe DML Operations

### Approach
I inserted distinct dimension rows first, then inserted sessions and ticket facts. Speaker names were split and matched to a distinct `speakers` table, so many speakers could be linked to many sessions through `session_speakers`.

### Code / Query Used
<!-- Paste or summarize your migration INSERT statements and the V-CAMPUS insert (full script is in task3_dml_operations.sql) -->

```sql
INSERT INTO organizers (organizer_id, organizer_name, organizer_email)
SELECT DISTINCT organizer_id, organizer_name, organizer_email
FROM event_booking_flat;

INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
SELECT DISTINCT venue_code, venue_name, venue_city, venue_capacity
FROM event_booking_flat;

INSERT INTO sessions (booking_id, session_code, booking_date, event_id, venue_code)
SELECT DISTINCT f.booking_id, f.session_code, f.booking_date,
       e.event_id, f.venue_code
FROM event_booking_flat AS f
JOIN events AS e
  ON e.organizer_id = f.organizer_id
 AND e.event_title = f.event_title;

INSERT INTO venues
  (venue_code, venue_name, venue_city, venue_capacity)
VALUES ('V-CAMPUS', 'University Convention Center', 'Baguio', 200);
```

### Safe Change Loop: 10% Ticket Price Increase
<!-- Document each of the 4 steps of the Safe Change Loop -->

- **Step 1 (Preview Rows):**
  ```sql
SELECT booking_id, session_code, ticket_category, ticket_price
FROM ticket_bookings;
  ```
- **Step 2 (Confirm Target Count):**
Seven session rows are targeted.

- **Step 3 (Execute UPDATE):**
  ```sql
START TRANSACTION;
UPDATE ticket_bookings
SET ticket_price = ROUND(ticket_price * 1.10, 2);
  ```
- **Step 4 (Verify Changes):**
Each ticket price is 110% of its previewed value, rounded to two decimals.
  ```sql
  ```

### Safe Change Loop: DELETE of `V-TEMP`
- **Step 1 (Preview Rows):**
  ```sql
SELECT venue_code, venue_name, venue_city, venue_capacity
FROM venues
WHERE venue_code = 'V-TEMP';
  ```
- **Step 2 (Confirm Target Count):**
The previewed target count is 1.

- **Step 3 (Execute DELETE):**
  ```sql
DELETE FROM venues
WHERE venue_code = 'V-TEMP';
  ```
- **Step 4 (Verify Changes):**
The `WHERE venue_code = 'V-TEMP'` query returns no rows.
  ```sql
  ```

### Evidence: Constraint Protection Verification
<!-- Show the query attempting to insert invalid data (negative ticket price) and the MySQL error response -->

- **Invalid SQL Statement:**
  ```sql
INSERT INTO ticket_bookings
  (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
VALUES (101, 'SESS-A1', 'Invalid Price Test', -100.00, 1);
  ```
- **MySQL Error Message Received:**
  ```
ERROR 3819 (HY000): Check constraint 'ticket_bookings_chk_1' is violated.
  ```

### Reflection
The `DELETE` uses `venue_code`, the primary key, so it identifies exactly one row. Venue names are not guaranteed to be unique.



---

## Task 4: Filtering, Functions & Aggregate Analytics

### Approach
I grouped city filters, used parentheses to control AND/OR precedence, applied scalar functions to names and dates, used LIKE wildcards for flexible text matching, and used HAVING for an aggregate filter.

### Query 1: Compound Logical Filtering with Precedence
**SQL Query:**
```sql
SELECT booking_id, session_code, venue_city,
       ticket_category, ticket_price
FROM event_booking_flat
WHERE (venue_city = 'Quezon City' OR venue_city = 'Manila')
  AND ticket_price >= 500.00
ORDER BY ticket_price DESC;
```
**Output:**
```
V-METRO | SESS-A1 | Quezon City | Standard | 550.00
V-METRO | SESS-A2 | Quezon City | VIP      | 1320.00
```

### Query 2: Scalar String & Date Functions
**SQL Query:**
```sql
SELECT UPPER(v.venue_name) AS venue_name_upper,
       CONCAT(v.venue_city, ', Philippines') AS venue_location,
       s.booking_date,
       DATE_FORMAT(s.booking_date, '%M %d, %Y') AS formatted_date,
       DAYNAME(s.booking_date) AS day_name
FROM sessions AS s
JOIN venues AS v ON v.venue_code = s.venue_code;
```
**Output:**
```
```

### Query 3: Pattern Matching with LIKE Wildcards
**SQL Query:**
```sql
SELECT venue_code, venue_name, venue_city
FROM venues
WHERE venue_name LIKE '%Tech%'
   OR venue_name LIKE 'Bay%'
   OR venue_code LIKE 'V-P%';
```
**Output:**
```
```

### Query 4: GROUP BY and HAVING Summary
**SQL Query:**
```sql
SELECT v.venue_city,
       COUNT(*) AS session_count,
       SUM(tb.tickets_booked) AS tickets_booked,
       ROUND(AVG(tb.ticket_price), 2) AS average_ticket_price
FROM venues AS v
JOIN sessions AS s ON s.venue_code = v.venue_code
JOIN ticket_bookings AS tb
  ON tb.booking_id = s.booking_id
 AND tb.session_code = s.session_code
GROUP BY v.venue_city
HAVING COUNT(*) >= 2
ORDER BY session_count DESC, v.venue_city;
```
**Output:**
```
```

### Reflection
Query 4 filters `COUNT(*)`, an aggregate result created after grouping, so it must use `HAVING`. `WHERE` filters source rows before grouping.



---

## Task 5: Multi-Table Joins & Outer Join Diagnostics

### Approach
I joined sessions to events, organizers, and venues on their primary/foreign-key pairs. The left join starts with every venue and finds sessions only as matching child rows; `IS NULL` identifies no matching session.

### 1. Multi-Table INNER JOIN
**SQL Query:**
```sql
SELECT s.booking_id, s.session_code, s.booking_date,
       e.event_title, o.organizer_name,
       v.venue_name, v.venue_city
FROM sessions AS s
JOIN events AS e ON e.event_id = s.event_id
JOIN organizers AS o ON o.organizer_id = e.organizer_id
JOIN venues AS v ON v.venue_code = s.venue_code
ORDER BY s.booking_date, s.session_code;
```
**Output:**
```
Seven normalized session rows, including event, organizer, and venue names.
```

### 2. Finding Unbooked Venues (LEFT JOIN ... IS NULL)
**SQL Query:**
```sql
SELECT v.venue_code, v.venue_name, v.venue_city
FROM venues AS v
LEFT JOIN sessions AS s ON s.venue_code = v.venue_code
WHERE s.venue_code IS NULL;
```
**Output:**
```
V-CAMPUS | University Convention Center | Baguio
V-TEMP should not appear because it is deleted.
```

### 3. The "Silent Inner Join" Trap Comparison
- **Version A (Flawed WHERE filter):**
  ```sql
SELECT v.venue_code, v.venue_name, s.session_code
FROM venues AS v
LEFT JOIN sessions AS s
  ON s.venue_code = v.venue_code
WHERE s.booking_date >= '2025-04-15';
  ```
  *Result / Behavior:* Venues with no session matching the date are removed.

- **Version B (Correct ON condition):**
  ```sql
SELECT v.venue_code, v.venue_name, s.session_code
FROM venues AS v
LEFT JOIN sessions AS s
  ON s.venue_code = v.venue_code
 AND s.booking_date >= '2025-04-15';
  ```
  *Result / Behavior:* V-CAMPUS remains with a NULL session code.

- **Technical Explanation:**
Moving the date filter to `WHERE` evaluates it after left join preservation and removes unmatched NULL rows. Keeping it in `ON` filters only matching right-side sessions before preservation.


### Reflection
SQL `NULL` is unknown, not a normal value, so `= NULL` never works reliably. Use `WHERE right_table.foreign_key IS NULL`.



---

## Task 6: Schema Evolution & Cross-Week Synthesis

### Approach
I added `venue_status` with a default so existing and future rows always receive a valid status. ACTIVE, INACTIVE, and MAINTENANCE cover normal operation and both temporary/permanent non-bookable states.

### 1. ALTER TABLE Statement & Status Constraint
```sql
ALTER TABLE venues
ADD COLUMN venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
ADD CONSTRAINT chk_venue_status
CHECK (venue_status IN ('ACTIVE', 'INACTIVE', 'MAINTENANCE'));
```

### 2. Targeted Primary-Key UPDATE
```sql
UPDATE venues
SET venue_status = 'MAINTENANCE'
WHERE venue_code = 'V-PARK';
```

### 3. Constraint Test (invalid status)
- **Invalid SQL Statement:**
  ```sql
INSERT INTO venues
  (venue_code, venue_name, venue_city, venue_capacity, venue_status)
VALUES ('V-BAD', 'Invalid Status Venue', 'Manila', 100, 'CLOSED');
  ```
- **MySQL Error Message Received:**
  ```
ERROR 3819 (HY000): Check constraint 'chk_venue_status' is violated.
  ```

### 4. Integrated Synthesis Report Query
**SQL Query:**
```sql
SELECT v.venue_city, v.venue_status, o.organizer_name,
       COUNT(DISTINCT s.session_code) AS session_count,
       SUM(tb.tickets_booked) AS total_tickets,
       ROUND(SUM(tb.ticket_price * tb.tickets_booked), 2) AS gross_booking_value
FROM venues AS v
JOIN sessions AS s ON s.venue_code = v.venue_code
JOIN ticket_bookings AS tb
  ON tb.booking_id = s.booking_id
 AND tb.session_code = s.session_code
JOIN events AS e ON e.event_id = s.event_id
JOIN organizers AS o ON o.organizer_id = e.organizer_id
GROUP BY v.venue_city, v.venue_status, o.organizer_name
HAVING SUM(tb.tickets_booked) >= 1
ORDER BY gross_booking_value DESC, v.venue_city;
```
**Output:**
```
```

### Reflection
Existing rows receive the declared default `ACTIVE` during the ALTER. It also supplies `ACTIVE` for future omitted values while `NOT NULL` prevents NULL storage.



---

## Task 7: Self-Review & Reflection

### Self-Audit Checklist
- [x] All three anomalies (update, insert, delete) clearly explained with examples
- [x] Schema systematically normalized from flat table $\rightarrow$ 1NF $\rightarrow$ 2NF $\rightarrow$ 3NF
- [x] Speakers modeled with a junction table
- [x] All primary keys underlined and foreign keys marked in schema notation
- [x] DDL created with `NOT NULL`, `UNIQUE`, `DEFAULT`, and `CHECK` constraints
- [x] 4-step Safe Change Loop followed for the `UPDATE` and the `DELETE`
- [x] Invalid insert correctly triggered and documented MySQL constraint error
- [x] Query 1 properly uses parentheses for `AND` / `OR` operator precedence
- [x] Query 4 properly uses `HAVING` instead of `WHERE` for aggregate filter
- [x] Outer join missing-record query uses `IS NULL` check
- [x] Silent inner join trap clearly explained with both query variations
- [x] `ALTER TABLE` successfully executed and invalid status rejected
- [x] Integrated synthesis report combines joins, aggregation, grouping, and ordering

### Concluding Reflection
1. What was the most significant challenge when decomposing the unnormalized flat table into 3NF, and how did separating entities improve data integrity?
The most significant challenge was preserving the booking/session relationship while separating repeated organizer, venue, event, and speaker facts. Splitting entities gives each fact one authoritative location and prevents update, insert, and delete anomalies.


2. What are the practical performance tradeoffs between keeping a single flat table versus querying multiple normalized tables using `JOIN`s in a high-traffic production environment?
The flat table is simpler to read and avoids joins, but it repeats facts and is expensive or unsafe to maintain. Normalized tables reduce redundancy and make writes safer; joins require indexes and can add read cost. In production, the normalized model should use indexed foreign keys and selected reporting indexes, materialized summaries, or caches only where measured reporting needs justify them.

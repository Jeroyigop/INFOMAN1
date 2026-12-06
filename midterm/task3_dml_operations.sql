USE eventhub_midterm;

-- Migration: organize and venue dimensions
INSERT INTO organizers (organizer_id, organizer_name, organizer_email)
SELECT DISTINCT organizer_id, organizer_name, organizer_email
FROM event_booking_flat;

INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
SELECT DISTINCT venue_code, venue_name, venue_city, venue_capacity
FROM event_booking_flat;

-- Migration: events
INSERT INTO events (organizer_id, event_title)
SELECT DISTINCT organizer_id, event_title
FROM event_booking_flat;

-- Migration: sessions
INSERT INTO sessions (booking_id, session_code, booking_date, event_id, venue_code)
SELECT DISTINCT f.booking_id, f.session_code, f.booking_date,
       e.event_id, f.venue_code
FROM event_booking_flat AS f
JOIN events AS e
  ON e.organizer_id = f.organizer_id
 AND e.event_title = f.event_title;

-- Migration: ticket facts
INSERT INTO ticket_bookings
    (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
SELECT booking_id, session_code, ticket_category, ticket_price, tickets_booked
FROM event_booking_flat;

-- Migration: distinct speakers
INSERT INTO speakers (speaker_name)
VALUES
    ('Dr. Perez'), ('Engr. Cruz'), ('Prof. Santos'), ('Ms. Lim'),
    ('Dr. Reyes'), ('Dr. Aquino'), ('Engr. Tan');

-- Migration: session-speaker relationships
INSERT INTO session_speakers (booking_id, session_code, speaker_id)
SELECT f.booking_id, f.session_code, s.speaker_id
FROM event_booking_flat AS f
JOIN speakers AS s
  ON FIND_IN_SET(s.speaker_name, REPLACE(f.speaker_list, ', ', ',')) > 0;

-- Data migration example from the requirements
INSERT INTO venues
    (venue_code, venue_name, venue_city, venue_capacity)
VALUES
    ('V-CAMPUS', 'University Convention Center', 'Baguio', 200);

INSERT INTO venues
    (venue_code, venue_name, venue_city, venue_capacity)
VALUES
    ('V-TEMP', 'Temporary Test Venue', 'Quezon City', 50);

-- Safe Change Loop: 10% ticket price increase
SELECT booking_id, session_code, ticket_category, ticket_price
FROM ticket_bookings;

SELECT COUNT(*) AS target_count
FROM ticket_bookings;

START TRANSACTION;
UPDATE ticket_bookings
SET ticket_price = ROUND(ticket_price * 1.10, 2);
SELECT booking_id, session_code, ticket_category, ticket_price
FROM ticket_bookings;
COMMIT;

-- Safe Change Loop: delete V-TEMP
SELECT venue_code, venue_name, venue_city, venue_capacity
FROM venues
WHERE venue_code = 'V-TEMP';

SELECT COUNT(*) AS target_count
FROM venues
WHERE venue_code = 'V-TEMP';

DELETE FROM venues
WHERE venue_code = 'V-TEMP';

SELECT venue_code, venue_name
FROM venues
WHERE venue_code = 'V-TEMP';

-- Constraint protection test
INSERT INTO ticket_bookings
    (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
VALUES
    (101, 'SESS-A1', 'Invalid Price Test', -100.00, 1);

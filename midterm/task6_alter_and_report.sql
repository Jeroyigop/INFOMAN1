USE eventhub_midterm;

-- Schema evolution
ALTER TABLE venues
ADD COLUMN venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
ADD CONSTRAINT chk_venue_status
CHECK (venue_status IN ('ACTIVE', 'INACTIVE', 'MAINTENANCE'));

-- Targeted primary-key update
UPDATE venues
SET venue_status = 'MAINTENANCE'
WHERE venue_code = 'V-PARK';

-- Integrated synthesis: join 4+ tables, aggregate, group, and order
SELECT
    v.venue_city,
    v.venue_status,
    o.organizer_name,
    COUNT(DISTINCT s.booking_id, s.session_code) AS session_count,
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

-- Expected to fail; keep last so the report above runs in batch mode.
INSERT INTO venues
    (venue_code, venue_name, venue_city, venue_capacity, venue_status)
VALUES
    ('V-BAD', 'Invalid Status Venue', 'Manila', 100, 'CLOSED');

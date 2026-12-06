USE eventhub_midterm;

-- 1. Operator precedence: parentheses make the city OR explicit
SELECT f.booking_id, f.session_code, f.venue_city,
       f.ticket_category, f.ticket_price
FROM event_booking_flat AS f
WHERE (f.venue_city = 'Quezon City' OR f.venue_city = 'Manila')
  AND f.ticket_price >= 500.00
ORDER BY f.ticket_price DESC;

-- 2. Scalar string and date functions
SELECT
    UPPER(v.venue_name) AS venue_name_upper,
    CONCAT(v.venue_city, ', Philippines') AS venue_location,
    s.booking_date,
    DATE_FORMAT(s.booking_date, '%M %d, %Y') AS formatted_date,
    DAYNAME(s.booking_date) AS day_name
FROM sessions AS s
JOIN venues AS v ON v.venue_code = s.venue_code
ORDER BY s.booking_date;

-- 3. LIKE wildcard pattern matching
SELECT venue_code, venue_name, venue_city
FROM venues
WHERE venue_name LIKE '%Tech%'
   OR venue_name LIKE 'Bay%'
   OR venue_code LIKE 'V-P%'
ORDER BY venue_code;

-- 4. Aggregate summary with HAVING
SELECT
    v.venue_city,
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

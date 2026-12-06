USE eventhub_midterm;

-- 1. Four-table inner join
SELECT
    s.booking_id,
    s.session_code,
    s.booking_date,
    e.event_title,
    o.organizer_name,
    v.venue_name,
    v.venue_city
FROM sessions AS s
JOIN events AS e ON e.event_id = s.event_id
JOIN organizers AS o ON o.organizer_id = e.organizer_id
JOIN venues AS v ON v.venue_code = s.venue_code
ORDER BY s.booking_date, s.session_code;

-- 2. Preserve venues, then find those with no sessions
SELECT v.venue_code, v.venue_name, v.venue_city
FROM venues AS v
LEFT JOIN sessions AS s ON s.venue_code = v.venue_code
WHERE s.venue_code IS NULL
ORDER BY v.venue_code;

-- 3A: flawed WHERE filter removes preserved NULL venues
SELECT v.venue_code, v.venue_name, s.session_code
FROM venues AS v
LEFT JOIN sessions AS s
  ON s.venue_code = v.venue_code
WHERE s.booking_date >= '2025-04-15'
ORDER BY v.venue_code;

-- 3B: correct ON filter preserves venues with no matching session
SELECT v.venue_code, v.venue_name, s.session_code
FROM venues AS v
LEFT JOIN sessions AS s
  ON s.venue_code = v.venue_code
 AND s.booking_date >= '2025-04-15'
ORDER BY v.venue_code;

-- Run after eventhub_seed.sql; this preserves event_booking_flat for migration.
USE eventhub_midterm;

DROP TABLE IF EXISTS session_speakers;
DROP TABLE IF EXISTS ticket_bookings;
DROP TABLE IF EXISTS speakers;
DROP TABLE IF EXISTS sessions;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS venues;
DROP TABLE IF EXISTS organizers;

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

CREATE TABLE events (
    event_id INT AUTO_INCREMENT PRIMARY KEY,
    organizer_id INT NOT NULL,
    event_title VARCHAR(150) NOT NULL,
    UNIQUE (organizer_id, event_title),
    FOREIGN KEY (organizer_id) REFERENCES organizers(organizer_id)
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

CREATE TABLE speakers (
    speaker_id INT AUTO_INCREMENT PRIMARY KEY,
    speaker_name VARCHAR(100) NOT NULL UNIQUE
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

SHOW TABLES;
DESCRIBE organizers;
DESCRIBE venues;
DESCRIBE events;
DESCRIBE sessions;
DESCRIBE ticket_bookings;
DESCRIBE speakers;
DESCRIBE session_speakers;

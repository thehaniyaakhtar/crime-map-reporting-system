-- In this SQL file, write (and comment!) the schema of your database, including the CREATE TABLE, CREATE INDEX, CREATE VIEW, etc. statements that compose it
-- ============================================================
-- Crime Map Reporting System Database Schema
-- Author: Haniya Akhtar
-- Date: 24th October, 25
-- Description:
-- This schema defines a relational database for managing
-- crime reports, locations, officers, citizens, and evidence.
-- It supports public safety analysis and visualization
-- on a city crime map interface.
-- ============================================================

-- ========================
-- TABLE: locations
-- ========================
-- Stores geographic data (city zones, neighborhoods, coordinates)
-- for mapping and spatial analysis of crime incidents.
CREATE TABLE locations (
    location_id INTEGER PRIMARY KEY AUTOINCREMENT,
    area_name TEXT NOT NULL,
    city TEXT NOT NULL,
    latitude REAL NOT NULL,
    longitude REAL NOT NULL
);

-- ========================
-- TABLE: citizens
-- ========================
-- Contains registered citizens who can report crimes.
CREATE TABLE citizens (
    citizen_id INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    contact_number TEXT,
    email TEXT UNIQUE,
    address TEXT
);

-- ========================
-- TABLE: officers
-- ========================
-- Contains law enforcement officers responsible for handling reports.
CREATE TABLE officers (
    officer_id INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    badge_number TEXT UNIQUE NOT NULL,
    department TEXT NOT NULL,
    rank TEXT
);

-- ========================
-- TABLE: crimes
-- ========================
-- Central table storing each reported crime incident.
-- Links citizens (reporters), officers (assigned), and location.
CREATE TABLE crimes (
    crime_id INTEGER PRIMARY KEY AUTOINCREMENT,
    crime_type TEXT NOT NULL,               -- e.g. Theft, Assault, Arson
    description TEXT,
    date_reported DATE NOT NULL,
    status TEXT CHECK(status IN ('Open', 'Under Investigation', 'Closed')) DEFAULT 'Open',
    location_id INTEGER NOT NULL,
    citizen_id INTEGER,                     -- who reported
    officer_id INTEGER,                     -- assigned investigator
    FOREIGN KEY (location_id) REFERENCES locations(location_id),
    FOREIGN KEY (citizen_id) REFERENCES citizens(citizen_id),
    FOREIGN KEY (officer_id) REFERENCES officers(officer_id)
);

-- ========================
-- TABLE: evidence
-- ========================
-- Stores any photos, files, or notes tied to a specific crime.
CREATE TABLE evidence (
    evidence_id INTEGER PRIMARY KEY AUTOINCREMENT,
    crime_id INTEGER NOT NULL,
    evidence_type TEXT NOT NULL,            -- e.g. Photo, Document, Video
    file_path TEXT,
    description TEXT,
    date_collected DATE DEFAULT CURRENT_DATE,
    FOREIGN KEY (crime_id) REFERENCES crimes(crime_id)
);

-- ========================
-- TABLE: crime_updates
-- ========================
-- Logs the chronological updates in a case (status changes, officer notes).
CREATE TABLE crime_updates (
    update_id INTEGER PRIMARY KEY AUTOINCREMENT,
    crime_id INTEGER NOT NULL,
    update_text TEXT NOT NULL,
    update_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_by_officer INTEGER,
    FOREIGN KEY (crime_id) REFERENCES crimes(crime_id),
    FOREIGN KEY (updated_by_officer) REFERENCES officers(officer_id)
);

-- ========================
-- INDEXES
-- ========================
-- Improve performance for frequent queries.
CREATE INDEX idx_crime_type ON crimes (crime_type);
CREATE INDEX idx_location_city ON locations (city);
CREATE INDEX idx_crime_date ON crimes (date_reported);
CREATE INDEX idx_status ON crimes (status);

-- ========================
-- VIEWS
-- ========================
-- Create a convenient view for dashboard reporting
-- showing summarized data of open crimes by city and type.
CREATE VIEW city_crime_summary AS
SELECT
    l.city,
    c.crime_type,
    COUNT(*) AS total_reports,
    SUM(CASE WHEN c.status = 'Open' THEN 1 ELSE 0 END) AS open_cases
FROM crimes c
JOIN locations l ON c.location_id = l.location_id
GROUP BY l.city, c.crime_type;

-- ============================================================
-- Crime Map Reporting System - Sample Queries
-- Author: Haniya Akhtar
-- Date: 24th October, 2025
-- Description:
-- This file contains example SQL queries commonly run
-- on the Crime Map Reporting database.
-- Includes data insertion, updates, deletions, and analytics.
-- ============================================================


-- ============================================================
-- SECTION 1: INSERT STATEMENTS
-- ============================================================

-- Insert sample locations
INSERT INTO locations (area_name, city, latitude, longitude)
VALUES
('Downtown', 'Metropolis', 40.7128, -74.0060),
('Riverside', 'Metropolis', 40.7189, -74.0150),
('West End', 'Gotham', 34.0522, -118.2437);

-- Insert sample citizens
INSERT INTO citizens (first_name, last_name, contact_number, email, address)
VALUES
('John', 'Doe', '555-1234', 'john.doe@example.com', '12 Park Lane, Metropolis'),
('Aisha', 'Khan', '555-9876', 'aisha.khan@example.com', '45 River Street, Metropolis'),
('Carlos', 'Reyes', '555-2222', 'carlos.reyes@example.com', '78 Oak Avenue, Gotham');

-- Insert sample officers
INSERT INTO officers (first_name, last_name, badge_number, department, rank)
VALUES
('Sarah', 'Williams', 'MTP001', 'Metropolis PD', 'Sergeant'),
('David', 'Brown', 'GTH101', 'Gotham PD', 'Inspector');

-- Insert sample crimes
INSERT INTO crimes (crime_type, description, date_reported, status, location_id, citizen_id, officer_id)
VALUES
('Theft', 'Stolen bicycle near downtown park', '2025-10-10', 'Under Investigation', 1, 1, 1),
('Assault', 'Physical altercation near riverside market', '2025-10-15', 'Open', 2, 2, 1),
('Arson', 'Abandoned warehouse fire', '2025-09-28', 'Closed', 3, 3, 2);

-- Insert sample evidence
INSERT INTO evidence (crime_id, evidence_type, file_path, description)
VALUES
(1, 'Photo', 'photos/theft_bike.jpg', 'Photo of the stolen bicycle location'),
(3, 'Document', 'docs/arson_report.pdf', 'Fire department report');

-- Insert sample updates
INSERT INTO crime_updates (crime_id, update_text, updated_by_officer)
VALUES
(1, 'Suspect description added based on CCTV footage.', 1),
(3, 'Case closed after forensic confirmation.', 2);


-- ============================================================
-- SECTION 2: SELECT QUERIES
-- ============================================================

-- Retrieve all crimes with details including reporter, officer, and location
SELECT
    c.crime_id,
    c.crime_type,
    c.date_reported,
    c.status,
    ci.first_name || ' ' || ci.last_name AS reported_by,
    o.first_name || ' ' || o.last_name AS officer_in_charge,
    l.area_name,
    l.city
FROM crimes c
JOIN citizens ci ON c.citizen_id = ci.citizen_id
JOIN officers o ON c.officer_id = o.officer_id
JOIN locations l ON c.location_id = l.location_id
ORDER BY c.date_reported DESC;

-- Count total crimes reported in each city
SELECT
    l.city,
    COUNT(c.crime_id) AS total_crimes
FROM crimes c
JOIN locations l ON c.location_id = l.location_id
GROUP BY l.city
ORDER BY total_crimes DESC;

-- Top 5 most common crime types overall
SELECT
    crime_type,
    COUNT(*) AS total_reports
FROM crimes
GROUP BY crime_type
ORDER BY total_reports DESC
LIMIT 5;

-- Show all open or under-investigation crimes assigned to a specific officer
SELECT
    c.crime_id,
    c.crime_type,
    c.status,
    c.date_reported
FROM crimes c
JOIN officers o ON c.officer_id = o.officer_id
WHERE o.badge_number = 'MTP001'
  AND c.status IN ('Open', 'Under Investigation')
ORDER BY c.date_reported DESC;

--  Find crimes reported within a given date range
SELECT
    crime_id,
    crime_type,
    status,
    date_reported
FROM crimes
WHERE date_reported BETWEEN '2025-10-01' AND '2025-10-31';

-- Retrieve all updates made on a specific case
SELECT
    cu.update_date,
    cu.update_text,
    o.first_name || ' ' || o.last_name AS updated_by
FROM crime_updates cu
JOIN officers o ON cu.updated_by_officer = o.officer_id
WHERE cu.crime_id = 1
ORDER BY cu.update_date ASC;

-- Summary of total and open crimes by city and type
SELECT * FROM city_crime_summary;


-- ============================================================
-- SECTION 3: UPDATE & DELETE QUERIES
-- ============================================================

-- Update the status of a crime
UPDATE crimes
SET status = 'Closed'
WHERE crime_id = 2;

-- Add an additional note/update for a case
INSERT INTO crime_updates (crime_id, update_text, updated_by_officer)
VALUES (2, 'Victim statement recorded. Investigation ongoing.', 1);

-- Delete outdated or erroneous evidence record
DELETE FROM evidence
WHERE evidence_id = 2;


-- ============================================================
-- SECTION 4: ANALYTICAL / ADVANCED QUERIES
-- ============================================================

-- Find officers with the most assigned cases
SELECT
    o.first_name || ' ' || o.last_name AS officer_name,
    COUNT(c.crime_id) AS total_assigned_cases
FROM crimes c
JOIN officers o ON c.officer_id = o.officer_id
GROUP BY officer_name
ORDER BY total_assigned_cases DESC;

-- Identify crime hotspots
SELECT
    l.area_name,
    l.city,
    COUNT(c.crime_id) AS total_reports
FROM crimes c
JOIN locations l ON c.location_id = l.location_id
GROUP BY l.area_name, l.city
ORDER BY total_reports DESC;

-- Ratio of open to closed cases per city
SELECT
    l.city,
    SUM(CASE WHEN c.status = 'Open' THEN 1 ELSE 0 END) AS open_cases,
    SUM(CASE WHEN c.status = 'Closed' THEN 1 ELSE 0 END) AS closed_cases,
    ROUND(
        CAST(SUM(CASE WHEN c.status = 'Open' THEN 1 ELSE 0 END) AS FLOAT) /
        NULLIF(SUM(CASE WHEN c.status = 'Closed' THEN 1 ELSE 0 END), 0),
        2
    ) AS open_to_closed_ratio
FROM crimes c
JOIN locations l ON c.location_id = l.location_id
GROUP BY l.city;

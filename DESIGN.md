# Design Document

By Haniya Akhtar

Video overview: <URL HERE>

## Scope

In this section you should answer the following questions:

* What is the purpose of your database?
The Crime Map Reporting System is designed to store, manage, and analyze information related to criminal
incidents within a city or region. Its primary purpose is to support law enforcement, civic analysts, and public reporting by providing a structured database that connects citizens, officers, locations, crimes, and evidence.
The system allows crime data to be efficiently queried, mapped geographically, and monitored over time for investigative and statistical insights.

* Which people, places, things, etc. are you including in the scope of your database?
The database focuses on:
- Citizens reporting crimes.
- Law enforcement officers assigned to investigate those crimes.
- Crime incidents with details such as type, date, and status.
- Locations (neighborhoods, zones, or coordinates) where crimes occur.
- Evidence collected and updates logged during investigation.

* Which people, places, things, etc. are *outside* the scope of your database?
The database does not manage:
- Real-time GPS tracking of patrol units.
- Authentication systems or user logins.
- Advanced multimedia storage for images or videos beyond file paths.
- Predictive policing algorithms or machine learning.
- Legal proceedings.


## Functional Requirements

In this section you should answer the following questions:

* What should a user be able to do with your database?
Users of this database (officers, administrators, and analysts) should be able to:
- Record crime reports with associated location, reporter, and officer.
- Update a crime’s status (from “Open” to “Closed”).
- Attach evidence and investigation updates to a specific case.
- Retrieve summaries of crime distribution by city, area, or type.
- Generate statistics such as most frequent crime types or busiest officers.
- View reports for visualization on a crime map interface using city and coordinate data.

* What's beyond the scope of what a user should be able to do with your database?
Users will not be able to:
- Manage secure logins, permissions, or encryption.
- Perform live geographic visualizations (handled by external mapping tools).
- Store raw multimedia within the database.
- Integrate AI-based crime prediction or face recognition directly.
- Manage court/legal records linked to crimes.


## Representation

### Entities

#### 1. citizens
- Description: Individuals who report crimes.
- Key Attributes: `citizen_id`, `first_name`, `last_name`, `contact_number`, `email`, `address`
- Notes: `email` set to UNIQUE for contact consistency.

#### 2. officers
- Description: Law enforcement personnel assigned to cases.
- Key Attributes: `officer_id`, `first_name`, `last_name`, `badge_number`, `department`, `rank`
- Notes: `badge_number` set to UNIQUE for identification.

#### 3. locations
- Description: Areas or coordinates where crimes occur.
- Key Attributes: `location_id`, `area_name`, `city`, `latitude`, `longitude`
- Notes: Latitude and longitude stored as REAL to support GIS mapping.

#### 4. crimes
- Description: Central table linking citizens, officers, and locations.
- Key Attributes: `crime_id`, `crime_type`, `description`, `date_reported`, `status`, `location_id`, `citizen_id`, `officer_id`
- Notes: `status` constrained via `CHECK` to accepted values for consistency.

#### 5. evidence
- Description: Records of materials collected during investigation.
- Key Attributes: `evidence_id`, `crime_id`, `evidence_type`, `file_path`, `description`, `date_collected`
- Notes: Links to `crimes` via foreign key.

#### 6. crime_updates
- Description: Chronological logs of progress notes or case updates.
- Key Attributes: `update_id`, `crime_id`, `update_text`, `update_date`, `updated_by_officer`
- Notes: Supports case tracking and timeline reconstruction.


Type Choices:
- `INTEGER` for all IDs ensures easy auto-incrementing and indexing.
- `TEXT` chosen for descriptive or categorical data (`crime_type`, `description`).
- `REAL` used for coordinates to allow precise geolocation.
- `DATE` and `TIMESTAMP` types standardize time-based analysis.

Constraints Choices:
- `NOT NULL` ensures essential data integrity.
- `FOREIGN KEY` enforces relational consistency.
- `CHECK` on status enforces logical values (“Open”, “Under Investigation”, “Closed”).
- `UNIQUE` fields prevent duplicates (emails, badge numbers).

### Entities

In this section you should answer the following questions:

* Which entities will you choose to represent in your database?
* What attributes will those entities have?
* Why did you choose the types you did?
* Why did you choose the constraints you did?

### Relationships

erDiagram
    %% Entities
    CITIZENS ||--o{ CRIMES : "reports"
    OFFICERS ||--o{ CRIMES : "is assigned to"
    LOCATIONS ||--o{ CRIMES : "is location of"
    CRIMES ||--o{ EVIDENCE : "has"
    CRIMES ||--o{ CRIME_UPDATES : "generates"
    OFFICERS ||--o{ CRIME_UPDATES : "writes"

Relationship Summary

* One citizen can report many crimes → citizens (1-M) crimes
* One officer can handle many crimes → officers (1-M) crimes
* One location can host many crimes → locations (1-M) crimes
* Each crime can have multiple evidence records → crimes (1-M) evidence
* Each crime can have multiple updates logged by officers → crimes (1-M) crime_updates

## Optimizations

In this section you should answer the following questions:

* Which optimizations (e.g., indexes, views) did you create? Why?
### Indexes

Several indexes were created to improve query speed:

- idx_crime_type on crimes(crime_type) — optimizes filtering by crime category.
- idx_location_city on locations(city) — speeds up city-level aggregations.
- idx_crime_date on crimes(date_reported) — accelerates time-based queries.
- idx_status on crimes(status) — improves case status reporting.

These indexes are lightweight and strategically chosen for the most frequent analytical queries used in dashboards or reports.

### Views

A view called city_crime_summary provides pre-aggregated metrics:
CREATE VIEW city_crime_summary AS
SELECT
    l.city,
    c.crime_type,
    COUNT(*) AS total_reports,
    SUM(CASE WHEN c.status = 'Open' THEN 1 ELSE 0 END) AS open_cases
FROM crimes c
JOIN locations l ON c.location_id = l.location_id
GROUP BY l.city, c.crime_type;

## Limitations

In this section you should answer the following questions:

* What are the limitations of your design?
* What might your database not be able to represent very well?
1. No real-time data integration: The schema supports static reporting, not live streaming of incidents.
2. Limited geospatial intelligence: Coordinates are stored but not spatially indexed, so distance-based queries are slow.
3. No role-based access control: Users cannot have distinct permission levels within the schema.
4. Basic evidence tracking: Only file paths and descriptions are stored, not binary files or digital chain-of-custody information.
5. No predictive features: The schema records history but doesn’t infer trends or future probabilities.
6. Potential redundancy in text fields: If many reports share similar descriptions, storage may grow unnecessarily large without normalization for repetitive phrases.

# Class Web Schedule TO UPLOAD Enq
## Entity Relationship Diagram (Business View)

> **Module:** Class Web Schedule TO UPLOAD Enq (SWS580 -- no CLP staged)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMWSDL5, SGMCCU, SGMCCT, SGMFTM, TBLSTR, SFCSTR, INVCAL, OPTIONS, MENUPRF, SCHUALL1 (over SCHUAL), MENUCTL, TBLVAT (via GETGST)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Web Schedule | SGMWSDL5 | Inferred: remove date leading (the scan stops at the first record with remove date earlier than the search date; full key not staged) | Read-only source of every listed row: school id, school number, course, course unit, class number, start date/time, month, type, fee, publish date, remove date |
| Course Unit Master | SGMCCU | Course unit number | Read-only enrichment: class type and course number per schedule's course unit |
| Course Master | SGMCCT | Course number | Read-only enrichment: course short name and fee term code |
| Fee Term Master | SGMFTM | Fee term code | Read-only enrichment: number of months the fee covers (fee multiplier) |
| School Master | TBLSTR | School number | Read-only: school name resolution for the name column and for school-filter validation |
| Franchise/School Master | SFCSTR | Franchise id + fixed secondary value (100) | Not staged. Read-only: franchise validation and location code/name resolution for franchise-type schedules |
| Inventory Calendar | INVCAL | Century + date (year-month-day, 6 digits) | Read-only: day-of-week code for a schedule's start date |
| System Options | OPTIONS | Question number (7503 = GST code) | Read-only: resolves the GST code used for the fee calculation |
| User Profile | MENUPRF | User profile (signed-on name) | Read-only: resolves the signed-on user to a user number |
| School User Authority | SCHUALL1 (logical over SCHUAL) | School number + authority flag ('Y') + school reference | SCHUAL physical file not staged. Read-only: start-up prefill of the school filter from the user's authority record |
| Screen Header Control | MENUCTL | Fixed control record | Fills the standard screen header area once at start; not a business master |
| GST Rate Table | TBLVAT | GST code + century + date | Not staged (read by the shared GETGST utility). Read-only: GST rate valid at the system date |

This module updates no entity. All files are opened read-only; the only writes are to the display subfile.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    WEB_SCHEDULE {
        numeric school_id
        numeric school_number
        numeric course_unit
        numeric course_number
        numeric class_number
        numeric start_date
        numeric start_time
        numeric schedule_month
        string schedule_type
        numeric course_fee
        numeric publish_date
        numeric remove_date
    }
    COURSE_UNIT_MASTER {
        numeric course_unit_number
        numeric course_number
        string class_type
    }
    COURSE_MASTER {
        numeric course_number
        string course_short_name
        string fee_term_code
    }
    FEE_TERM_MASTER {
        string fee_term_code
        numeric months_charged
    }
    SCHOOL_MASTER {
        numeric school_number
        string school_short_name
        string school_name
    }
    FRANCHISE_SCHOOL_MASTER {
        numeric franchise_id
        string location_code
        string location_name
    }
    CALENDAR {
        numeric century
        numeric date_key
        numeric day_of_week
    }
    SYSTEM_OPTIONS {
        numeric question_number
        string alpha_value
    }
    USER_PROFILE {
        string user_profile
        numeric user_number
    }
    SCHOOL_USER_AUTHORITY {
        numeric school_number
        string authority_flag
        numeric school_reference
    }
    SCREEN_HEADER_CONTROL {
        string screen_header_fields
    }
    GST_RATE_TABLE {
        string gst_code
        numeric century
        numeric rate_date
        numeric gst_rate
    }
    WEB_SCHEDULE }o--|| COURSE_UNIT_MASTER : "course unit refers to master"
    COURSE_UNIT_MASTER }o--|| COURSE_MASTER : "course number refers to master"
    COURSE_MASTER }o--|| FEE_TERM_MASTER : "fee term code refers to master"
    WEB_SCHEDULE }o--|| SCHOOL_MASTER : "school-filtered rows use school master"
    WEB_SCHEDULE }o--|| FRANCHISE_SCHOOL_MASTER : "franchise rows use franchise master"
    WEB_SCHEDULE }o--|| CALENDAR : "start date yields day-of-week code"
    USER_PROFILE ||--o| SCHOOL_USER_AUTHORITY : "profile has authority record"
    SYSTEM_OPTIONS ||--o| GST_RATE_TABLE : "GST code selects rate row"
    SCREEN_HEADER_CONTROL ..> WEB_SCHEDULE : "screen header control chained at start"
```

## 3. Entity Definitions

### 3.1 Web Schedule (SGMWSDL5)

Read-only. Accessed by positioned read: positioned at the top of the file, then read sequentially in remove-date order; the scan stops at the first record whose remove date is earlier than the searched date. The file definition is NOT staged; the fields below are inferred from their use in the staged program. The "to upload" classification of the records cannot be determined from source code.

| Field | Type | Business meaning |
|---|---|---|
| school id | numeric (3,0 per display copy) | School/franchise identifier of the schedule; value 1 selects the school-name branch (school master) |
| school number | numeric (3,0 per display copy) | Store/school the schedule belongs to; matched against the school filter and checked with the school-authority utility |
| course | numeric (per display copy) | Course reference chained to the course-unit master |
| course unit | numeric (per display copy) | Course unit number shown in the Course Unit column |
| class number | numeric (per display copy) | Class number shown in the Class# column |
| start date | numeric (8,0) | Schedule start date (year-month-day); converted to day/month/year for display; source of the day-of-week code |
| start time | numeric (4,0) | Schedule start time; shown with a colon edit pattern |
| schedule month | numeric (6,0) | Month the schedule belongs to; passed to the detail program |
| schedule type | character (1) | Type code held in a hidden display field |
| course fee | numeric (7,2) | Base course fee; base of the GST/months calculation |
| publish date | numeric (8,0) | Date the schedule was published; shown as Publish Date |
| remove date | numeric (8,0) | Date the schedule is removed; the list only shows rows with remove date on or after the search date |
| unit type | character (1) | Class type stored on the schedule record (fallback display source) |
| fee term reference | numeric (2,0) | Fee term code used to reach the fee-term master |

### 3.2 Course Unit Master (SGMCCU)

Read-only. Chained by course unit number ("Course Unit Master", staged definition).

| Field | Type | Business meaning |
|---|---|---|
| course unit number | packed (6,0) | Key; the schedule's course unit is matched against it |
| course number | packed (6,0) | Course the unit belongs to; key for the course-master lookup |
| class type | character (1) | Class type shown in the row (and matched by the class-type filter) |
| short name | character (8) | Unit short name (not used by this module) |

### 3.3 Course Master (SGMCCT)

Read-only. Chained by course number ("Course Master File", staged definition).

| Field | Type | Business meaning |
|---|---|---|
| course number | packed (6,0) | Key |
| course short name | character (8) | Course short name used by the course filter and hidden on the row |
| fee term code | packed (2,0) | Fee term code used to reach the fee-term master |
| course description | character (40) | Description (not displayed by this module) |

### 3.4 Fee Term Master (SGMFTM)

Read-only. Chained by fee term code ("School Fee Term Table", staged definition).

| Field | Type | Business meaning |
|---|---|---|
| fee term code | packed (2,0) | Key |
| number of months charged | packed (2,0) | Multiplier applied to the GST-inclusive fee; also shown in the row's months column |

### 3.5 School Master (TBLSTR)

Read-only. Chained by school number (staged definition, "School Master strings").

| Field | Type | Business meaning |
|---|---|---|
| school number | per staged definition | Key; the entered school filter is matched against it |
| school name | character (per staged definition) | Shown beside the filters when the school filter resolves |
| school short name | character (per staged definition) | Shown in the row's school column for school-type schedules |

### 3.6 Franchise/School Master (SFCSTR)

NOT STAGED. Inferred use: chained by the franchise id together with a fixed secondary key value (100) for franchise validation, and by (school id, school number) for franchise-type row enrichment. Fields inferred from use:

| Field | Type | Business meaning |
|---|---|---|
| franchise id | numeric | Key (first part); matched against the entered franchise filter |
| location code | character (inferred) | Shown beside the filters when the franchise filter resolves |
| location name | character (inferred) | Shown in the row's school column for franchise-type schedules |

### 3.7 Inventory Calendar (INVCAL)

Read-only. Chained by century + date ("Inventory Calendar File", staged definition).

| Field | Type | Business meaning |
|---|---|---|
| current date century | packed (1,0) | Key (first part); 0 before year 2000, 1 from 2000 |
| current date ymd | packed (6,0) | Key (second part); date as year-month-day (6 digits) |
| day/week | packed (1,0) | Day-of-week code matched by the day filter |

### 3.8 System Options (OPTIONS)

Read-only. Chained by question number (staged definition).

| Field | Type | Business meaning |
|---|---|---|
| question number | packed (4,0) | Key; question 7503 holds the GST code |
| alpha value | character (10) | GST code (2 characters used) passed to the GST utility |

### 3.9 User Profile (MENUPRF)

Read-only. Chained by user profile (staged definition).

| Field | Type | Business meaning |
|---|---|---|
| user profile | character (10) | Key; the signed-on user name |
| user number | packed (5,0) | Resolved user number used by the school-authority utility |

### 3.10 School User Authority (SCHUALL1 over SCHUAL)

Logical file staged; physical file SCHUAL NOT STAGED. Chained by (user number, authority flag 'Y') at start-up only.

| Field | Type | Business meaning |
|---|---|---|
| school number | per logical key | First key part; matched against the user number |
| authority flag | per logical key (descending) | Second key part; 'Y' selects the authority record |
| school reference | per logical key | Third key part; its value prefills the school filter |

### 3.11 Screen Header Control (MENUCTL)

Read-only. Chained once at start by a constant; failure is not tested. Supplies the standard screen header fields referenced by the display file. Not a business master.

### 3.12 GST Rate Table (TBLVAT, via GETGST)

Physical file NOT staged; read by the shared GETGST utility. Looked up by GST code + century + system date; supplies the GST rate (percentage) valid at that date. When no row exists, the utility returns rate 0 and validity 'N', and the module adds no GST.

## 4. Relationship Descriptions

1. WEB_SCHEDULE to COURSE_UNIT_MASTER: each schedule's course reference is chained to the course-unit master; when the master record exists, the class type comes from it. The lookup is nested inside the course-unit chain, so a missing course-unit record also blocks the course and fee-term lookups for that row.
2. COURSE_UNIT_MASTER to COURSE_MASTER: the course number from the course-unit master is chained to the course master; when found, the course short name is taken from it.
3. COURSE_MASTER to FEE_TERM_MASTER: the fee term code from the course master is chained to the fee-term master; when found, the months-charged figure is used as the fee multiplier.
4. WEB_SCHEDULE to SCHOOL_MASTER: school-filtered rows are validated against the school master at search time (existence check) and enriched with the school short name when the schedule's school id is 1.
5. WEB_SCHEDULE to FRANCHISE_SCHOOL_MASTER: franchise-filtered searches validate the franchise id against this master; franchise-type rows take their location name from it. File not staged.
6. WEB_SCHEDULE to CALENDAR: the schedule start date is converted to a century + date key and chained to the inventory calendar to obtain the day-of-week code used by the day filter.
7. USER_PROFILE to SCHOOL_USER_AUTHORITY: the signed-on user's profile is resolved to a user number and chained (with flag 'Y') to the authority list; the found record prefills the school filter.
8. SYSTEM_OPTIONS to GST_RATE_TABLE: the GST code from options question 7503 selects the GST rate row valid at the system date.
9. SCREEN_HEADER_CONTROL to WEB_SCHEDULE: non-identifying dashed relationship -- the control record only supplies the screen header at start-up.

## 5. Key Design Notes

1. The schedule file (SGMWSDL5) is not staged; its key order (remove date leading) is inferred from the scan-stop logic, and its "to upload" classification cannot be determined from source code.
2. The nested master lookups mean a row's class type, course short name and months figure are only populated when the whole chain of masters resolves; otherwise the fields stay blank while the row is still listed.
3. The fee multiplier used in the fee total is taken from the raw fee-term field rather than the per-row display value; when the fee-term lookup fails, the multiplier can retain the previous row's value (stale-value risk).
4. The franchise master is addressed with a fixed secondary key value (100); its business meaning cannot be determined from source code.
5. All date conversions run through the shared date utilities (DATGET, DATCHG, DATE10, DAT507); display dates are day/month/year, stored dates are year/month/day numbers.
6. GST is computed per run (the rate lookup inputs are constant), then applied to every row; no GST is added when the rate is invalid.

## 6. Known Gaps and Migration Notes

1. SGMWSDL5, SFCSTR, SCHUAL and TBLVAT are not staged: their full definitions cannot be verified. Migrations must re-derive the schedule file key order and the "to upload" selection from the live system.
2. SWS552 (detail program) and SWS549 (print program) are external to this entity model; SWS549 reads a different schedule file (SGMWSD, also not staged) -- the relationship between SGMWSDL5 and SGMWSD cannot be determined from source code.
3. The school-authority entity (SCHUAL) is only consulted for the start-up prefill; per-row authority uses the SGM527 utility, whose file access is documented with that program.
4. No referential integrity is enforced by this module; missing master records simply leave display fields blank.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | To be rendered separately (mermaid source in section 2) |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SWS580 (S No 710), built from staged SWS580.RPG + SWS580FM.DSPF; no CLP staged |

---
*End of ERD -- Class Web Schedule TO UPLOAD Enq (SWS580, S No 710)*

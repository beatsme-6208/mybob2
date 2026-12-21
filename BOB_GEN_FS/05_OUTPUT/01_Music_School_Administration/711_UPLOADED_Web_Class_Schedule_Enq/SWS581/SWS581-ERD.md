# UPLOADED Web Class Schedule Enq
## Entity Relationship Diagram (Business View)

> **Module:** UPLOADED Web Class Schedule Enq (SWS581 -- no CLP staged)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SWSNSD, TBLSTR, MENUPRF, SCHUALL1 (over SCHUAL), MENUCTL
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
| Uploaded Web Schedule | SWSNSD | Not staged; read sequentially in file order from the top | Read-only source of every listed row: school number, school name, course code, type, class type, day code, day display, comm. date, start time, end time, fee |
| School Master | TBLSTR | School number | Read-only: school name resolution beside the filters and existence check of the entered school number |
| User Profile | MENUPRF | User profile (signed-on name) | Read-only: resolves the signed-on user to a user number |
| School User Authority | SCHUALL1 (logical over SCHUAL) | School number + authority flag ('Y') + school reference | SCHUAL physical file not staged. Read-only: start-up prefill of the school filter; also consulted inside the SGM527 authority utility |
| Screen Header Control | MENUCTL | Fixed control record | Fills the standard screen header area once at start; not a business master |

This module updates no entity. All files are opened read-only; the only writes are to the display subfile.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    UPLOADED_WEB_SCHEDULE {
        numeric school_number
        string school_name
        string course_code
        string schedule_type
        string class_type
        string day_code
        string day_display
        date comm_date
        numeric start_time
        numeric end_time
        numeric fee
    }
    SCHOOL_MASTER {
        numeric school_number
        string school_name
        string school_short_name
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
    UPLOADED_WEB_SCHEDULE }o--|| SCHOOL_MASTER : "school filter validated against school master"
    USER_PROFILE ||--o| SCHOOL_USER_AUTHORITY : "profile has authority record"
    SCREEN_HEADER_CONTROL ..> UPLOADED_WEB_SCHEDULE : "screen header control chained at start"
```

## 3. Entity Definitions

### 3.1 Uploaded Web Schedule (SWSNSD)

Read-only. Accessed by positioned read: positioned at the top of the file (set-low on low-values), then read sequentially. The file definition is NOT staged; the fields below are inferred from their use in the staged program and from the display-file record layout. The "uploaded" classification of the records cannot be determined from source code.

| Field | Type | Business meaning |
|---|---|---|
| school number | numeric (3,0 per hidden display copy) | Store/school the schedule belongs to; matched against the school filter and passed to the school-authority utility |
| school name | character (28 to 40 per display copies) | Shown in the School/Franchise column; the longer form is passed to the detail program |
| course code | character (8) | Matched by the course filter; shown in the Course column |
| schedule type | character (1) | In franchise mode (filter 100) only type '2' rows are listed; business meaning of '2' cannot be determined from source code |
| class type | character (1) | Matched by the class-type filter; shown in the Type column |
| day code | character (1) | Matched by the day filter; held hidden on the row and passed to the detail program |
| day display | character (3 per display copy) | Shown in the Day column |
| comm. date | date (display width 14; hidden 20-char form) | Shown in the Comm. Date column; the hidden form is passed to the detail program |
| start time | numeric (4,0) | Shown in the Start column with a colon edit pattern; passed to the detail program |
| end time | numeric (4,0) | Shown in the End column with a colon edit pattern |
| fee | numeric (5,2) | Shown in the Fee column with a three-decimal edit pattern; no GST or multiplier is applied |

### 3.2 School Master (TBLSTR)

Read-only. Chained by school number (staged definition, "MMS Store Table").

| Field | Type | Business meaning |
|---|---|---|
| school number | numeric (3,0) | Key; the entered school filter is matched against it |
| school name | character (30) | Shown beside the filters when the school filter resolves |

### 3.3 User Profile (MENUPRF)

Read-only. Chained by user profile (staged definition, unique key).

| Field | Type | Business meaning |
|---|---|---|
| user profile | character (10) | Key; the signed-on user name |
| user number | packed (5,0) | Resolved user number used by the school-authority utility; 0 when the profile has no entry |

### 3.4 School User Authority (SCHUALL1 over SCHUAL)

Logical file staged; physical file SCHUAL NOT STAGED. Chained by (user number, authority flag 'Y') at start-up only; also consulted inside the SGM527 authority utility.

| Field | Type | Business meaning |
|---|---|---|
| school number | per logical key | First key part; matched against the user number |
| authority flag | per logical key (descending) | Second key part; 'Y' selects the authority record |
| school reference | per logical key | Third key part; its value prefills the school filter |

### 3.5 Screen Header Control (MENUCTL)

Read-only. Chained once at start by a constant; failure is not tested. Supplies the standard screen header fields referenced by the display file. Not a business master.

## 4. Relationship Descriptions

1. UPLOADED_WEB_SCHEDULE to SCHOOL_MASTER: the entered school filter is validated against the school master at search time (existence check); the resolved school name is shown beside the filters. Listed rows are NOT enriched from the master -- the row's school name comes straight from the schedule record.
2. UPLOADED_WEB_SCHEDULE to SCHOOL_USER_AUTHORITY (indirect, via SGM527): when a school filter is used, every candidate row's school number is checked with the shared authority utility for the signed-on user; rows for unauthorised schools are hidden. The utility's own file accesses (SCHUAL, plus the school-loop and school-extra masters it consults) are documented with that program.
3. USER_PROFILE to SCHOOL_USER_AUTHORITY: the signed-on user's profile is resolved to a user number and chained (with flag 'Y') to the authority list; the found record prefills the school filter at start-up.
4. SCREEN_HEADER_CONTROL to UPLOADED_WEB_SCHEDULE: non-identifying dashed relationship -- the control record only supplies the screen header at start-up.

## 5. Key Design Notes

1. The schedule file (SWSNSD) is not staged; its key order is irrelevant to the program (the list is read sequentially in file order), but its "uploaded" classification and its field definitions cannot be determined from source code. Migrations must re-derive both from the live system.
2. This module performs no master enrichment and no fee arithmetic: unlike the sibling module SWS580, every displayed value is copied straight from the schedule record, so the entity model has no course, course-unit, fee-term, calendar or GST relationships.
3. The per-row authority check is a property of the search path only (school-filtered searches); it is not a persisted relationship.
4. The franchise convention is a fixed literal: franchise id 100 stands for the Yamaha License Centre, and in that mode only schedule type '2' rows are listed. Neither the franchise master nor the meaning of type '2' is visible from the staged source.
5. All date handling is minimal: the system date is fetched for the screen header only; the start-up conversion of that date is computed but never used (dead code).
6. The detail program (SWS582) is external to this entity model; the relationship between the uploaded schedule record and whatever record SWS582 displays cannot be determined from source code.

## 6. Known Gaps and Migration Notes

1. SWSNSD, SCHUAL are not staged: their full definitions cannot be verified. Migrations must re-derive the schedule file field list (inferred above from usage) and the authority file contents from the live system.
2. SWS582 (detail program) is not staged; its inputs are the row's course code, class type, school name, day code, start time and start date, but its entity usage cannot be determined from source code.
3. The school-authority entity (SCHUAL) is consulted for the start-up prefill and inside SGM527; the utility's additional file accesses (school-loop records, school-extra master) are documented with SGM527.
4. The start-up and validation chains use the standard house polarity (resolved values when the record is found, defaults when not found), identical to the sibling module SWS580; no entity-level anomaly exists. The key list KEYS1 and the start-up date conversion are dead definitions (catalogued in the BR wiki Known Gaps).
5. No referential integrity is enforced by this module; the schedule file may hold school numbers with no school-master record, and the program does not reconcile them.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | To be rendered separately (mermaid source in section 2) |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SWS581 (S No 711), built from staged SWS581.RPG + SWS581FM.DSPF; no CLP staged |

---
*End of ERD -- UPLOADED Web Class Schedule Enq (SWS581, S No 711)*
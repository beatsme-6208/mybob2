# Licensee/Satellite Course Unit Enquiry

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Course Unit Enquiry (SFC773CL / SFC773)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC (staged folder SFC773CL_LicenseeSatellite_Course_Unit_Enq)
> **Physical Files:** SFRCSU (list data), SFCMST, SGMCCU (via logical file SGMCCUL1), SCHUSR, MENUCTL (read); SFC773FM is a display file (not an entity)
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

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Licensee/Satellite Course Unit assignment | SFRCSU | Licensee ID + Course Unit (program key list) | The list data browsed by the module; one row per assignment of a course unit to a licensee/satellite |
| Course Unit master | SGMCCU (via SGMCCUL1) | Unit short name (SGUSNM) | Source of the course unit description shown on list rows and the detail screen |
| Licensee/Satellite master | SFCMST | Licensee ID (chain key) | Source of the franchise description on the detail screen |
| School User master | SCHUSR | User ID (chain key; staged copies show SCHNUM) | Resolves created-by / last-updated-by IDs to user names on the detail screen |
| Menu Control | MENUCTL | Unique key (chain) | Session controller text displayed in the screen header and legend; no field is read by code |

Called programs (not data entities in this diagram): SFC667 (F2 licensee
search), SGM551 (F3 course unit search), DAT507 and DAT508 (shared date
utilities, CTLSRC).

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

```mermaid
erDiagram
    LICENSEE_SATELLITE_MASTER ||--o{ LICENSEE_SATELLITE_COURSE_UNIT : "licensee id"
    COURSE_UNIT_MASTER ||--o{ LICENSEE_SATELLITE_COURSE_UNIT : "course unit"
    SCHOOL_USER_MASTER ||--o{ LICENSEE_SATELLITE_COURSE_UNIT : "created by and last updated by"
    MENU_CONTROL ||..o{ LICENSEE_SATELLITE_COURSE_UNIT : "session controller text, display only"

    LICENSEE_SATELLITE_COURSE_UNIT {
        numeric LICENSEE_ID "licensee/satellite id (SFULID)"
        string COURSE_UNIT "course unit code (SFUMCU)"
        string COURSE_UNIT_NAME "course unit name (SFUSCU)"
        string COURSE_CODE "course code (SFUSCS)"
        numeric COURSE_LEVEL "course level (SFUSLV)"
        string COURSE_TYPE "course type (SFUSTY)"
        date CREATED_DATE "created date, YMD stored (SFUCDT)"
        time CREATED_TIME "created time (SFUCTI)"
        numeric CREATED_BY "created by user id (SFUCID)"
        date UPDATED_DATE "last updated date, YMD stored (SFUUDT)"
        time UPDATED_TIME "last updated time (SFUUTI)"
        numeric UPDATED_BY "last updated by user id (SFUUID)"
    }
    COURSE_UNIT_MASTER {
        string UNIT_SHORT_NAME "unit short name (SGUSNM, key)"
        string UNIT_DESCRIPTION "unit description (SGUDSC)"
    }
    LICENSEE_SATELLITE_MASTER {
        numeric LICENSEE_ID "licensee id (chain key)"
        string FRANCHISE_DESCRIPTION "franchise description (SFFRDS)"
    }
    SCHOOL_USER_MASTER {
        numeric USER_ID "user id (staged key SCHNUM)"
        string USER_NAME "user name (SCHNAM)"
    }
    MENU_CONTROL {
        string CONTROLLER_CODE "controller text shown on screen (CTLCTR/CTLSCR references)"
    }
```

---

## 3. Entity Definitions

### 3.1 LICENSEE_SATELLITE_COURSE_UNIT (SFRCSU)

The assignment table for the module: one record per course unit assigned to a
licensee/satellite school. The program positions the file with a key list of
licensee ID plus course unit (SETLL) and reads forward in key order (the
14-row list pages). The record carries a snapshot of the course attributes
(unit name, code, level, type) in addition to the key pair, plus a full audit
pair (created by/date/time, last updated by/date/time).

Fields referenced by the staged source: SFULID (licensee ID), SFUMCU (course
unit), SFUSCU (course unit name), SFUSCS (course code), SFUSLV (course
level), SFUSTY (course type), SFUCDT/SFUCTI/SFUCID (created date/time/by),
SFUUDT/SFUUTI/SFUUID (updated date/time/by).

No staged DDS exists for SFRCSU; field attributes beyond their usage are
Unable to determine from source code.

### 3.2 COURSE_UNIT_MASTER (SGMCCU via SGMCCUL1)

The course unit master, accessed through the staged logical file SGMCCUL1,
which keys SGMCCU on the unit short name (SGUSNM). The module chains it with
the course unit of each list row (and of the selected row on the detail
screen) to obtain the unit description (SGUDSC). Not-found chains leave the
description blank.

Only SGUSNM and SGUDSC are observable in this module; the full SGMCCU layout
is documented by the Course Unit modules (e.g. SGM551) and is not restated
here.

### 3.3 LICENSEE_SATELLITE_MASTER (SFCMST)

The licensee/satellite master. The detail screen chains it with the selected
row's licensee ID to display the franchise description (SFFRDS); not-found
chains leave the field blank.

No staged DDS exists for SFCMST; the record layout and the exact key field
name are Unable to determine from source code.

### 3.4 SCHOOL_USER_MASTER (SCHUSR)

The user master. The detail screen chains it twice, with the created-by and
last-updated-by user IDs, to resolve the display names (SCHNAM). Staged
copies of SCHUSR (04_School_Fee_Term_Table, 05_Opening_Hours_Administration,
SGM534) key the file on SCHNUM (5 digits) and do not show an SFCUSR field;
the exact production layout used by this chain is Unable to determine from
source code. Not-found chains leave the name blank.

### 3.5 MENU_CONTROL (MENUCTL)

The menu control record for the session. The program opens, chains (unique)
and closes the file at startup; the display file references its controller
fields (CTLCTR on the list header, CTLSCR on the legend) for display. No
MENUCTL field is read or tested by the staged RPG code, so the content
semantics of the record for this module are display-only. The staged
MENUCTL.pf confirms the record exists; field-level detail beyond the two
displayed references is not needed by this module.

### 3.6 SCREEN (SFC773FM)

The display file: control record SCRN1 with subfile SCRN2 (14-row page),
overlay legend SCRN3, and the detail format SCRN4. Not a data entity;
described in the Functional Specification.

---

## 4. Relationship Descriptions

1. LICENSEE_SATELLITE_MASTER 1 --- n LICENSEE_SATELLITE_COURSE_UNIT
   Each licensee/satellite can have many course unit assignments; the
   assignment record's licensee ID references the master. The module verifies
   the reference by CHAIN at detail-display time only (a missing master
   record shows a blank description; the row is still listed).

2. COURSE_UNIT_MASTER 1 --- n LICENSEE_SATELLITE_COURSE_UNIT
   Each course unit can be assigned to many licensees/satellites. The
   reference is checked on every list page load (CHAIN by unit short name);
   a missing unit master record shows a blank description in the row.

3. SCHOOL_USER_MASTER 1 --- n LICENSEE_SATELLITE_COURSE_UNIT
   The audit fields (created by, last updated by) reference user records.
   The reference is verified only at detail-display time; a missing user
   record shows a blank name.

4. MENU_CONTROL (display-only context)
   The controller record is chained at startup and its text is shown on the
   screens; it is not a data relationship to the assignment table and no
   code reads its fields.

Referential integrity note: no relationship above is enforced by the module
or observable as enforced by the staged file definitions; all references are
tolerated (blank on not-found).

---

## 5. Key Design Notes

- SFRCSU denormalizes the course attributes (unit name, code, level, type)
  onto the assignment record; only the unit description is joined from the
  course unit master at display time. The snapshot can therefore diverge
  from the unit master if the master is updated later.
- The audit pair is embedded in the assignment record (created/updated
  by/date/time) rather than in a separate audit table.
- The module is read-only against all entities; the only "update" is the
  on-screen clearing of the subfile selection flag.
- MENUCTL acts as a session context record (controller text), consistent
  with its use across the SGM/SFC module family.

---

## 6. Known Gaps and Migration Notes

- No staged DDS for SFCMST or SFRCSU: full record layouts, field types and
  key field names are Unable to determine from source code.
- Staged SCHUSR copies do not show the production layout used by the audit
  name chains (no SFCUSR field in the staged copies).
- The staged SGMCCUL1 confirms the logical file and key (SGUSNM); the
  physical SGMCCU record fields beyond SGUDSC are documented in the Course
  Unit module set, not here.
- Migration: the assignment table maps cleanly to a normalized design
  (ASSIGNMENT table with FK to LICENSEE and COURSE_UNIT; audit columns
  retained); the denormalized course snapshot should be dropped in favour of
  the join to the unit master.

---

## 7. Diagram File Index

| Figure | Content | File |
|---|---|---|
| Figure 4 | Entity Relationship Diagram (business view) | Inline mermaid erDiagram in section 2 (no rendered image; md-only build) |

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial business-view release, reverse-engineered from staged source |

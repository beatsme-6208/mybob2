# Exam Schedule Batch Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Exam Schedule Batch Enquiry (SXM558CL / SXM558)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMSDH, SXMSDD, SGMEXM, TBLSTX, SFCSTR, TBLSTR, MENUPRF, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

Eight database files are accessed by the SXM558 module. The central entity is the
**Examination Schedule Batch Header** record set (SXMSDH), positioned with SETGT and read
backward for listing; its detail file (SXMSDD) supplies the per-batch candidate count.
The remaining files are read-only references.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Schedule Batch Header | SXMSDH | SCSRC | Batch number (8-digit) -- keyed logical | Central -- listed backward from the positioning point; source of the returned batch number on selection |
| Schedule Detail | SXMSDD | SCSRC | Batch number + detail key (inferred) | Candidate record count per listed batch |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam code resolution for each row |
| Centre Extension Table | TBLSTX | -- | Centre number | Centre branch decision (STBSCI indicator) |
| Sat/Lic School Table | SFCSTR | -- | Centre number | School name for Sat/Lic centres |
| Centre Table | TBLSTR | -- (staged in _SUBPROGRAMS) | Centre number | 'Licencee' literal fallback branch |
| Staff Profile | MENUPRF | -- (staged in _SUBPROGRAMS) | User id | Staff number resolution (authorisation removed 2016) |
| System Control | MENUCTL | CTLSRC | (chain on key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Batch Header, Detail Count, and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHEDULE_BATCH {
        numeric BatchNumber PK
        numeric CentreNumber FK
        numeric StudioNumber
        numeric ExamNumber FK
        numeric ScheduleDate
        numeric ScheduleStartTime
        numeric ScheduleEndTime
        string BatchStatus
    }
    SCHEDULE_DETAIL {
        numeric BatchNumber FK
        string DetailKey
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortCode
    }
    CENTRE_EXTENSION {
        numeric CentreNumber PK
        string BranchIndicator
    }
    SAT_LIC_SCHOOL {
        numeric CentreNumber PK
        string SchoolName
    }
    CENTRE {
        numeric CentreNumber PK
    }
    STAFF_PROFILE {
        string UserId PK
        numeric StaffNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SCHEDULE_DETAIL }o--|| SCHEDULE_BATCH : "counts for batch"
    SCHEDULE_BATCH }o--|| EXAM_MASTER : "for exam"
    SCHEDULE_BATCH }o--|| CENTRE_EXTENSION : "at centre"
    CENTRE_EXTENSION }o--o| SAT_LIC_SCHOOL : "sat lic name src"
    CENTRE_EXTENSION }o--o| CENTRE : "licencee fallback chk"
    STAFF_PROFILE ||--o{ SCHEDULE_BATCH : "viewer session"
    SYSTEM_CONTROL ||--o{ SCHEDULE_BATCH : "screen header for"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Schedule Batch Header (SXMSDH)

**Purpose:** One record per examination schedule batch. Read-only in this module;
positioned with SETGT (at the entered batch number, or *HIVAL when blank) and read
backward (READP) for listing. The module returns the selected row's batch number to the
caller.

> **Gap:** the SXMSDH file source is not staged. The fields below are those provable
> from SXM558.RPG usage and the display file only. Full record layout: Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | SXSBCH | Numeric 8 | PK (inferred) | SETGT key; returned to the caller on 'X' selection |
| Centre Number | SXSSTR | Numeric 3 (inferred) | FK | Chained against the centre tables |
| Studio Number | SXSSTD | Numeric 3 (inferred) | -- | Displayed in the Studio column |
| Exam Number | SXEXMN | Numeric (inferred) | FK | Chained against the Exam Master |
| Schedule Date | SXSDTE | Numeric 8 | -- | YMD; converted to DMY for display via DAT507 |
| Schedule Start Time | SXSSTI | Numeric 4 (inferred) | -- | HHMM; colon-edited display |
| Schedule End Time | SXSETI | Numeric 4 (inferred) | -- | HHMM |
| Batch Status | SXSSTS | Character 1 | -- | Filter field: 'S' Schedule, 'C' Completed, 'V' Void |

---

### 3.2 Schedule Detail (SXMSDD)

**Purpose:** Detail records belonging to a batch. Read-only; from each listed batch's
position the module reads forward (SETLL by batch number, then READE) counting records
until the next batch or end of file -- this count is the "Recs" (candidate records)
column.

> **Gap:** the SXMSDD file source is not staged. Full record layout: Unable to determine
> from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | (key part, inferred) | Numeric 8 | PK part | SETLL key = batch number |
| Detail Record | (remainder of key, inferred) | -- | PK part | Counted, not displayed |

---

### 3.3 Exam Master (SGMEXM)

**Purpose:** Register of exams. Read-only; chained by exam number (best effort) to
resolve the exam short code shown on each row.

> **Gap:** the SGMEXM file source is not staged. Fields below are provable from usage.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (chain key) | Numeric | PK (inferred) | Chain key |
| Exam Short Code | SXMSNM | Character 8 | -- | Displayed in the Code column; blank when the exam record is missing |

---

### 3.4 Centre Extension Table (TBLSTX)

**Purpose:** Centre extension table, chained by centre number. Carries the branch
indicator field STBSCI that decides whether the centre is a Sat/Lic school ('N') or a
standard centre. Added by the 10-Aug-2018 modification "Display Lic/Sat sch name".

> **Gap:** the TBLSTX file source is not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Centre Number | (chain key) | Numeric 3 (inferred) | PK (inferred) | Chain key |
| Branch Indicator | STBSCI | Character 1 | -- | 'N' routes to the Sat/Lic school table; otherwise the standard-centre branch |

---

### 3.5 Sat/Lic School Table (SFCSTR)

**Purpose:** Sat/Lic school register. Read-only; chained by centre number when the
branch indicator is 'N' to resolve the school name.

> **Gap:** the SFCSTR file source is not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Centre Number | (chain key) | Numeric 3 (inferred) | PK (inferred) | Chain key |
| School Name | SFLOSN | Character 8 | -- | Displayed in the Name column; blank when missing |

---

### 3.6 Centre Table (TBLSTR)

**Purpose:** Standard centre register. Read-only; chained by centre number in the
non-'N' branch -- when TBLSTR has no record the literal 'Licencee' is displayed. When
TBLSTR HAS the record, the staged source moves no name into the display field (it stays
blank) -- flagged as a technical observation. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Centre Number | (chain key) | Numeric 3 (inferred) | PK (inferred) | Chain key |
| (Short name) | STSHRT (name field, per SXM541 usage) | Character 8 | -- | NOT moved to the display field on the found path in this program's staged source |

---

### 3.7 Staff Profile (MENUPRF)

**Purpose:** Maps the running user id to a staff/user number. Read-only. The resolved
number fed the per-school authorisation check (SGM527) that was removed on 24/6/16; in
the staged source it is computed but gates nothing. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | (chain key) | Character 10 | PK (inferred) | = running user (QUSER) |
| Staff Number | MENUSR | Numeric 5 (inferred) | -- | Copied to the module's user-number field when found |

---

### 3.8 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the
screen. Accessed as a single control record (chain on key 1). Read-only. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN3 row 23 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Schedule Batch Header | Schedule Detail | SXMSDH -> SXMSDD | One-to-many, read-only count | Confirmed | For each listed batch, detail records are counted from the batch's position forward until the next batch or end of file. |
| R-002 | Examination Schedule Batch Header | Exam Master | SXMSDH -> SGMEXM | Many-to-one, read-only, best effort | Confirmed | Exam number resolves the exam code; a missing exam record leaves the code blank. |
| R-003 | Examination Schedule Batch Header | Centre Extension Table | SXMSDH -> TBLSTX | Many-to-one, read-only | Confirmed | Centre number chains TBLSTX; the STBSCI indicator selects the name branch. |
| R-004 | Centre Extension Table | Sat/Lic School Table | TBLSTX -> SFCSTR | Many-to-one, read-only, best effort | Confirmed | STBSCI = 'N': school name from SFCSTR (blank on miss). |
| R-005 | Centre Extension Table | Centre Table | TBLSTX -> TBLSTR | Many-to-one, read-only | Confirmed | STBSCI not 'N': 'Licencee' literal when TBLSTR misses; blank name on the found path (see Technical Observations). |
| R-006 | Staff Profile | Examination Schedule Batch Header | MENUPRF -> (session) | n/a (user context) | Confirmed | User id resolves the staff number for the removed school check; no data relationship. |
| R-007 | Examination Schedule Batch Header | System Control | SXMSDH -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read once at startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Dual-direction parameter | The single 8-digit parameter is the starting point on input and the selected batch number on output; the sentinel '99999999' means "start from the beginning". |
| SETGT + backward reads | Positioning uses SETGT (strictly-after) and pages load with READP -- the listing runs from the start point toward LOWER batch numbers; blank start = *HIVAL = highest batches first. |
| Status filter inside the load loop | Records whose status does not match the filter are skipped via the READER tag and do not consume page rows. |
| Per-row count | Each row triggers a positioned sequential count of SXMSDD detail records (SETLL + READE loop). |
| Three-way centre name | TBLSTX branch flag -> SFCSTR school name (STBSCI='N') or TBLSTR check with 'Licencee' fallback. |
| Row actions in-list | 'X' returns and ends; 'R' (SXM671) and 'S' (SXM542, option '2') act and redisplay without ending. |
| Removed authorisation | The SGM527 per-school check block remains in the source, commented out with the note "Remove check on 24/6/16". |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SXMSDH / SXMSDD file definitions not staged | The central entity and its detail file are absent from staging. Full layout, key definition, and record length cannot be confirmed. | Migration risk -- files must be recovered or rebuilt from the live system |
| SGMEXM / TBLSTX / SFCSTR not staged | Reference file layouts inferred from usage only. | Migration risk |
| TBLSTR-found branch moves no name | The staged source leaves the centre-name field blank when the centre exists in TBLSTX (STBSCI not 'N') and in TBLSTR. | Verify against live system before migration |
| Launched programs not staged | SXM671 (result view) and SXM542 (schedule view) are called but absent from staging. | Interface documented from call parameters only |
| No authentication | No check in controller or program; school check removed 2016. | Security review needed |
| Sentinel value coupling | '99999999' encodes "start from the beginning". | Interface contract must be carried over exactly for calling programs |
| No database-level referential integrity | R-001 to R-005 are application-enforced. | Data integrity risk |
| Shared date utilities | DATE10 and DAT507 are external shared programs required for date display and conversion. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Batch Header, Detail Count, and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM558 (module S491) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |
| 2.1 | December 2026 | copy+adapt of S452 set (S-No 452 -> 491) |

---

*End of SXM558 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: TBLSTR.pf, MENUPRF.pf, MENUCTL.pf; SXMSDH/SXMSDD/SGMEXM/TBLSTX/SFCSTR layouts partially inferred from SXM558.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*
*Provenance: copy+adapt of the S452 document set (S-No 452 -> 491) per rule 10.1, December 2026*

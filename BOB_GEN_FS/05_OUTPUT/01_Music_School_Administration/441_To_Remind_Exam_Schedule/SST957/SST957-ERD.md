# To Remind Exam Schedule
## Entity Relationship Diagram (Business View)

> **Module:** To Remind Exam Schedule (SST957CL / SST957)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMSDHL3, SXMSDD, SGMEXM, SGMEXML1, TBLSTR, MENUPRF, MENUCTL, WRKLBL, WRKLBLL1, WRKFIL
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

Seven database files plus three controller work files are accessed by the SST957 module.
The central entities are the **Exam Schedule Listing** (SXMSDHL3) and the **Exam Schedule
Detail** (SXMSDD). The other files are read-only reference masters used for validation and
name resolution; the work files are created and zeroed by the controller only.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Listing | SXMSDHL3 | SCSRC | Keyed; read positioned at the period start date | Central -- subfile rows are read from it (status 'S', date window, filters) |
| Exam Schedule Detail | SXMSDD | SCSRC | Batch number | Candidate counting per batch (detail rows with status 'S') |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam name / short code resolution for listed rows |
| Exam Code Lookup | SGMEXML1 | SCSRC | Exam code (8 chars) -- logical over the exam master family | Exam code filter validation; exam number, name, course base resolution |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number (STRNUM) | Exam centre validation, centre name, centre short name in the list |
| User Profile Preferences | MENUPRF | CTLSRC | User profile (MENPRF) | Resolves the signed-in profile to the internal user number |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |
| Work Label File | WRKLBL | -- | Multi-member (member per run) | Controller work file; member created and zeroed per session |
| Work Label Logical | WRKLBLL1 | -- | Multi-member logical over WRKLBL | Controller work file; member added via the logical-file member utility |
| Work File | WRKFIL | -- | Multi-member (member per run) | Controller work file; member created and zeroed per session |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Exam Schedule Listing and Reference Masters

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_LISTING {
        numeric ScheduleBatchNumber
        numeric ExamDate
        numeric ExamNumber
        numeric SchoolNumber
        string ScheduleStatus
        numeric StartTime
        numeric EndTime
    }
    EXAM_SCHEDULE_DETAIL {
        numeric ScheduleBatchNumber FK
        string DetailStatus
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortCode
        string ExamName
        numeric CourseBaseNumber
    }
    EXAM_CODE_LOOKUP {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
        numeric CourseBaseNumber
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
        string ShortName
    }
    USER_PROFILE_PREFS {
        string UserProfile PK
        numeric UserNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_SCHEDULE_LISTING ||--o{ EXAM_SCHEDULE_DETAIL : "batch has details"
    EXAM_SCHEDULE_LISTING }o--|| EXAM_MASTER : "references exam"
    EXAM_SCHEDULE_LISTING }o--|| SCHOOL_MASTER : "held at centre"
    EXAM_CODE_LOOKUP ||--|| EXAM_MASTER : "code view over exam master"
    USER_PROFILE_PREFS ||--o{ EXAM_SCHEDULE_LISTING : "authority filters rows for"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_LISTING : "screen header for"
```

> **Rendering note:** the EXAM_CODE_LOOKUP self/parallel relationship represents the
> SGMEXML1 logical file, a code-keyed view over the exam master family; it is not a second
> physical table. The USER_PROFILE_PREFS relationship is an application-level authority
> filter (SGM527), not a database relationship.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from this
module's source, data type where provable, and a note. Fields marked "Unable to determine
from source code" are not provable from the staged sources.

---

### 3.1 Exam Schedule Listing (SXMSDHL3)

**Purpose:** The primary read source for the subfile. SST957 positions the read at the
period start date and lists rows forward while the exam date is inside the window.

> **Gap:** the SXMSDHL3 file source is not staged. The fields below are those provable
> from SST957.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Schedule Batch Number | SXSBCH | Numeric 8,0 (inferred) | -- | Passed to the detail viewer and the candidate counter; returned to the controller on Accept |
| Exam Date | SXSDTE | Numeric 8,0 | -- | Year-month-day; converted to day/month/year for display via DAT507; read positioned from the period start (YYYYMM01) and filtered at the period end (+30 days) |
| Exam Number | SXEXMN | Numeric 6,0 (inferred) | -- | Used to chain the Exam Master for the exam name/short code |
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Exam centre; matched against the entered filter; per-row authority check via SGM527 |
| Schedule Status | SXSSTS | Character 1 | -- | Only 'S' rows are listed |
| Start Time | SXSSTI | Numeric 4,0 (inferred) | -- | Displayed as start time (edit code '  :  ') |
| End Time | SXSETI | Numeric 4,0 (inferred) | -- | Displayed as end time (edit code '  :  ') |

---

### 3.2 Exam Schedule Detail (SXMSDD)

**Purpose:** Detail rows per schedule batch; read by batch number to count candidates.

> **Gap:** the SXMSDD file source is not staged. Only the fields provable from SST957.RPG
> usage are listed. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Schedule Batch Number | SXSBCH (chain field, inferred) | Numeric 8,0 | Key (inferred) | SETLL/READE by the listing's batch number |
| Detail Status | SXDSTS | Character 1 | -- | Detail rows with status 'S' are counted as candidates |

---

### 3.3 Exam Master (SGMEXM) and Exam Code Lookup (SGMEXML1)

**Purpose:** Register of exams. Read-only. SGMEXM is chained by exam number to resolve the
exam short name and exam name for listed rows. SGMEXML1 is chained by the 8-character exam
code to validate the Exam Code filter and to resolve exam number, exam name, and course
base number.

> **Gap:** neither file source is staged. Fields below are provable from SST957.RPG usage
> only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | PK of SGMEXM (inferred) | Resolved from the exam code; stored for the filter |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed next to the exam code |
| Exam Short Code | SXMSNM | Character 8 (inferred) | -- | Read from SGMEXM for the subfile's exam-code column |
| Exam Code | (chain field on SGMEXML1) | Character 8 | PK of SGMEXML1 (inferred) | The entered Exam Code filter |
| Course Base Number | SGBNUM | Numeric 3,0 (inferred) | -- | Passed to the detail viewer (SXM542) |

---

### 3.4 School Master (TBLSTR)

**Purpose:** JDA Store Table -- register of schools/stores. Read-only. Used to validate the
Exam Centre filter (error 8), display the centre name on the search line, and show the
centre short name in the subfile's Centre column.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 (signed) | PK | The Exam Centre number on the screen |
| Store Name | STRNAM | Character 30 | -- | Displayed as the centre name on SCRN1 |
| Short Name | STSHRT | Character 8 | -- | Displayed in the subfile Centre column |

---

### 3.5 User Profile Preferences (MENUPRF)

**Purpose:** Maps a user profile to the internal user number used for authority checks,
plus personal menu defaults (not used here). Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | The signed-in IBM i user profile |
| User Number | MENUSR | Numeric 5,0 | -- | Internal user number for SGM527 checks |
| Default Menu | MENDEF | Character 6 | -- | Not used by SST957 |
| Default Job Description | MENJBD | Character 10 | -- | Not used by SST957 |
| Override Outq / Jobq | MENPRQ / MENUJQ | Character 10 | -- | Not used by SST957 |
| Default G/L Company | MENCMP | Numeric 3,0 | -- | Not used by SST957 |

---

### 3.6 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the screen.
Accessed as a single control record (chain on key 1). Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 20) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN3 row 22 |

---

### 3.7 Controller Work Files (WRKLBL, WRKLBLL1, WRKFIL)

**Purpose:** Multi-member work files prepared by the controller after a successful Accept.
A member name is obtained from the shared member utility (MBRGET); members are created in
WRKLBL, WRKLBLL1 (logical over WRKLBL, via the logical-member utility ADDLFMBR) and WRKFIL;
the files are overridden to the new member (SHARE(*YES)); after the SMS chain finishes the
members are zeroed (ZAPMBR) and the overrides removed.

> **Gap:** the work-file definitions and the member utilities (MBRGET, ADDMBR, ADDLFMBR,
> ZAPMBR) are not documented from staged source: Unable to determine from source code.
> ADDLFMBR is staged in _SUBPROGRAMS per the sub-program README; MBRGET, ADDMBR, ZAPMBR
> are Not found.

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Detail | Exam Schedule Listing | SXMSDD -> SXMSDHL3 | Many-to-one (by batch number) | Confirmed | Detail rows are counted per listing batch (status 'S' rows only). |
| R-002 | Exam Schedule Listing | Exam Master | SXMSDHL3 -> SGMEXM | Many-to-one, read-only | Confirmed | The listing's exam number chains the Exam Master for the exam short code and name; missing references leave the display fields blank (best effort, indicator not branched on). |
| R-003 | Exam Schedule Listing | School Master | SXMSDHL3 -> TBLSTR | Many-to-one, read-only | Confirmed | The listing's school number is matched against the entered Exam Centre filter and supplies the Centre short name; a per-row SGM527 authority check skips rows for schools the user may not access. |
| R-004 | Exam Code Lookup | Exam Master | SGMEXML1 -> SGMEXM | One-to-one (view) | Inferred | SGMEXML1 is a code-keyed view over the exam master family (file source not staged; inferred from usage). |
| R-005 | User Profile Preferences | Exam Schedule Listing | MENUPRF -> (authority filter) | Application-level filter | Confirmed | The resolved internal user number drives the SGM527 per-row authority filter. No stored relationship. |
| R-006 | Exam Schedule Listing | System Control | SXMSDHL3 -> MENUCTL | n/a (screen header) | Confirmed | The screen displays the centred system name and footer from System Control. Read at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Period-window read | The listing read is positioned (SETLL) at the period start (YYYYMM01) and filtered at the window end (start + 30 days), so only one month's schedules are ever read. |
| Status-gated rows | Only schedule rows with status 'S' are listed; only detail rows with status 'S' are counted as candidates. The business meaning of other status values is not documented in this module: Unable to determine from source code. |
| Per-row authority | SGM527 is called once per listed row; unauthorised rows are skipped without any message -- the user simply does not see them. |
| Best-effort name resolution | Exam name/short code and centre short name are resolved with no error branching; a missing master row leaves the field blank. |
| One-batch return | Only the first 'X'-marked subfile row's batch number is returned to the controller (status 'OK'); all other marks are ignored. |
| Work files are transient | The controller creates a member per session, overrides the three work files to it, and zeroes the members at the end; no permanent data is written by this module. |
| Dates converted at runtime | Stored dates are year-month-day numerics; DAT507 converts to day/month/year for display. Times use an edit code with colons. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Exam file definitions not staged | SXMSDHL3, SXMSDD, SGMEXM, SGMEXML1 sources are absent from staging. Full layouts and key definitions cannot be confirmed; fields above are inferred from usage. | Migration risk -- files must be recovered or rebuilt from the live system |
| SMS chain not staged | SST958, SST895, MBRGET, ADDMBR, ZAPMBR are not staged; the work-file definitions (WRKLBL, WRKLBLL1, WRKFIL) are not staged. | The SMS content and the work-file lifecycle cannot be re-implemented from staging alone |
| Search / detail programs not staged | SXM505 (exam code search) and SXM542 (schedule detail viewer) are actively called but their source is unavailable. | Their screens and logic cannot be documented or rebuilt |
| No database-level referential integrity | R-001 to R-003 are application-enforced. | Data integrity risk |
| Unassigned viewer parameters | Three parameters passed to SXM542 (report time, from date, to date) are never assigned in SST957. | The detail viewer may receive indeterminate values -- verify against live behaviour |
| Shared date utilities | DATE10, DAT507, SGM525, DAT506 are external shared programs required for date display, conversion, and validation. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Exam Schedule Listing, Detail, and reference masters (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SST957 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SST957 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: TBLSTR.pf, MENUPRF.pf, MENUCTL.pf*
*SXMSDHL3 / SXMSDD / SGMEXM / SGMEXML1 layouts partially inferred from SST957.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*
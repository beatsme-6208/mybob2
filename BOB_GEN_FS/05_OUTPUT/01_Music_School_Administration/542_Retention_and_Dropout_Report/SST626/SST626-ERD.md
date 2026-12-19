# Retention and Dropout Report
## Entity Relationship Diagram (Business View)

> **Module:** Retention and Dropout Report (SST626CL / SST626 / SST627JQ / SST627)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SST626FM, TBLSTR, SGMCCUL1, SGMCCUL2, SGMCCTL3, SGMBSE, SGMCCT, SGMCLS, SCHUCT, SCHCPD, SCHUAL (commented), WRKDLC, WRKDPT, WRKDBT, WRKSCN, WRKSCNL1, WRKSCNL2, MENUCTL, MENUPRF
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

The panel program (SST626) validates the school and course unit against the masters,
checks authorisation (SCHUCT/SCHCPD), and writes single selections to the working
lists. The batch job (SST627JQ) opens the class master through a date-windowed query
file, and the extractor (SST627) expands blank selections, loads matching class
records into the working class list, and prepares the working scan files for the
report programs.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| School Master | TBLSTR | SCSRC | School number (inferred) | School existence check; all-schools loop source |
| Course Unit Master | SGMCCUL1 | SCSRC | Course unit number (inferred) | Panel course unit existence check |
| Course Unit by Course | SGMCCUL2 | SCSRC | Course code (inferred) | Batch all-course-unit expansion |
| Course by Base | SGMCCTL3 | SCSRC | Base number (inferred) | Batch all-course-unit expansion |
| Base Master | SGMBSE | SCSRC | Base number (inferred) | Base loop in batch expansion (major base filter) |
| Course Control Table | SGMCCT | SCSRC | Course code (inferred) | Blocked-list check on selected course unit's course code (ERR18) |
| Class Master | SGMCLS | SCSRC | (query-file selection on commencement date) | Date-windowed source of extracted class records |
| School User Control | SCHUCT | SCSRC | User number (inferred) | Entry authorisation gate (SGM580) and subscription level A/S |
| Base Access | SCHCPD | SCSRC | User number + base number (inferred) | Per-base user access check (ERR16) |
| Working School List | WRKDLC | SCSRC (working) | School number | Carries selected schools from panel to batch job |
| Working Course Unit List | WRKDPT | SCSRC (working) | Course unit number | Carries selected course units from panel to batch job |
| Working Class List | WRKDBT | SCSRC (working) | (inferred) | Extracted class records for the reports |
| Working Scan Files | WRKSCN (+ LF WRKSCNL1/WRKSCNL2) | SCSRC (working) | (inferred) | Prepared by the batch job for the report programs |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen text; run-queue resolution (queue ref 9322) |
| Menu Preference | MENUPRF | SCSRC | User id (inferred) | User's menu user number |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Class, Masters, Authorisation, and Working Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolName
    }
    COURSE_UNIT_MASTER {
        string CourseUnitNumber PK
        string CourseCode
        string CourseUnitDescription
    }
    COURSE_UNIT_BY_COURSE {
        string CourseUnitNumber PK
        string CourseCode
    }
    COURSE_BY_BASE {
        string CourseCode PK
        numeric BaseNumber
    }
    BASE_MASTER {
        numeric BaseNumber PK
        numeric MajorBaseNumber
    }
    COURSE_CONTROL {
        string CourseCode PK
    }
    CLASS_MASTER {
        numeric ClassNumber
        numeric SchoolNumber
        string CourseUnitNumber
        numeric ClassCommencementDate
    }
    SCHOOL_USER_CONTROL {
        numeric UserNumber PK
        string SubscriptionLevel
    }
    BASE_ACCESS {
        numeric UserNumber
        numeric BaseNumber
    }
    WORKING_SCHOOL_LIST {
        numeric SchoolNumber
    }
    WORKING_COURSE_UNIT_LIST {
        string CourseUnitNumber
    }
    WORKING_CLASS_LIST {
        numeric SchoolNumber
        numeric ClassNumber
        numeric ClassCommencementDate
        string CourseUnitNumber
    }
    WORKING_SCAN_FILE {
        string ScanLines
    }
    CLASS_MASTER }o--|| SCHOOL_MASTER : "class belongs to school"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "class of course unit"
    COURSE_UNIT_MASTER }o--|| COURSE_CONTROL : "course code checked against"
    COURSE_BY_BASE }o--|| BASE_MASTER : "course under base"
    COURSE_UNIT_BY_COURSE }o--|| COURSE_BY_BASE : "unit of course"
    BASE_ACCESS }o--|| BASE_MASTER : "user base access"
    SCHOOL_USER_CONTROL ||--o{ BASE_ACCESS : "user holds base access"
    WORKING_SCHOOL_LIST }o--|| SCHOOL_MASTER : "selected school"
    WORKING_COURSE_UNIT_LIST }o--|| COURSE_UNIT_MASTER : "selected course unit"
    WORKING_CLASS_LIST }o--|| CLASS_MASTER : "extracted rows"
    WORKING_CLASS_LIST ||--o{ WORKING_SCAN_FILE : "feeds reports"
```

> **Rendering note:** relationships are application-level reads inside SST626 (panel)
> and SST627 (batch extractor); join keys are inferred from RPG chain/read usage
> because the file definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 School Master (TBLSTR)

**Purpose:** Register of schools. Used for the school existence check and for the
all-schools loop in the batch extractor.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field, inferred) | Numeric (inferred) | PK (inferred) | 3-digit school field on the panel; written to the working school list |
| School Name | (inferred) | Character (inferred) | -- | Displayed on the panel after a valid single-school entry |

### 3.2 Course Unit Master (SGMCCUL1)

**Purpose:** Register of course units. Used for the panel course-unit existence check
and to derive the course code and description.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | (course unit key, inferred) | Character 8 (inferred) | PK (inferred) | Panel course unit field; written to the working course-unit list |
| Course Code | (inferred) | Character (inferred) | -- | Derived from the selected course unit; checked against SGMCCT |
| Course Unit Description | (inferred) | Character 40 (inferred) | -- | Displayed on the panel |

### 3.3 Course Unit by Course (SGMCCUL2)

**Purpose:** Course units addressed by course code; used in the batch all-course-unit
expansion.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Code | (inferred) | Character (inferred) | Position key | SETLL position from the course-by-base loop |
| Course Unit Number | (inferred) | Character (inferred) | PK (inferred) | Written to the working course-unit list |

### 3.4 Course by Base (SGMCCTL3)

**Purpose:** Courses addressed by base number; used in the batch all-course-unit
expansion.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Base Number | (inferred) | Numeric (inferred) | Position key | SETLL position from the base loop |
| Course Code | (inferred) | Character (inferred) | -- | Positions the course-unit-by-course loop |

### 3.5 Base Master (SGMBSE)

**Purpose:** Register of bases; the batch expansion loops bases and keeps those whose
major base number is non-zero.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Base Number | (inferred) | Numeric (inferred) | PK (inferred) | Positions the course-by-base loop |
| Major Base Number | (inferred) | Numeric (inferred) | -- | Zero major bases are skipped in the expansion |

### 3.6 Course Control Table (SGMCCT)

**Purpose:** List of course codes; a selected course unit whose course code appears on
this list is rejected (ERR18). The business meaning of the list (blocked/retired
codes) is Unable to determine from source code.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Code | (inferred) | Character (inferred) | PK (inferred) | Chain key from the selected course unit's course code |

### 3.7 Class Master (SGMCLS)

**Purpose:** Class records; the report source. Opened by the batch job through a query
file that keeps only records whose class commencement date falls in the period window.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Commencement Date | (inferred, SCLASD on the query) | Numeric 8 (inferred) | Query filter | *GE first day of commencement month, *LE day 31 of As-At month |
| Course Unit Number | (inferred) | Character (inferred) | -- | Matched against the working course-unit list |
| School Number | (inferred) | Numeric (inferred) | -- | Matched against the working school list |
| Class Number | (inferred) | Numeric (inferred) | -- | Carried to the working class list |

### 3.8 School User Control (SCHUCT)

**Purpose:** List of users subject to the entry authorisation gate; carries the
subscription level (A or S) used by the base-access and batch-expansion rules.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | (inferred) | Numeric 5 (inferred) | PK (inferred) | Chained by the menu user number (MENUPRF) |
| Subscription Level | (inferred, SUSBSL) | Character 1 (inferred) | -- | A = skip base checks; S = base access required |

### 3.9 Base Access (SCHCPD)

**Purpose:** Per-user, per-base access records. Required for the course-unit base
check (ERR16) and to skip unheld bases during the all-course-unit expansion (for
subscription level S).

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | (inferred) | Numeric 5 (inferred) | Key part 1 | Menu user number |
| Base Number | (inferred) | Numeric (inferred) | Key part 2 | Base of the selected course unit / base loop |

### 3.10 Working Lists and Working Files (WRKDLC, WRKDPT, WRKDBT, WRKSCN)

**Purpose:** Per-request working-file members carrying the selection and extracted
data from the panel job to the batch job and the report programs.

> **Gap:** file sources not staged.

| Business Entity | Physical File | Provable usage |
|---|---|---|
| Working School List | WRKDLC | Panel writes the single selected school (multi selections written by SST632); batch extractor adds all-schools rows; extractor reads the list |
| Working Course Unit List | WRKDPT | Panel writes the single selected course unit (multi selections written by SST633); batch extractor adds all-course-unit rows; extractor reads the list |
| Working Class List | WRKDBT | Extractor writes one row per matching class (school, class number, commencement date, course unit) |
| Working Scan Files | WRKSCN (+ LF WRKSCNL1/WRKSCNL2) | Created/cleared by the batch job before report 1/2 and 3, and before report 4/5 extraction; contents written by the (not staged) report/extraction programs |

### 3.11 System Control (MENUCTL) and Menu Preference (MENUPRF)

**Purpose:** MENUCTL provides screen text and the run-queue reference (9322). MENUPRF
maps the user id to the menu user number used by the authorisation checks.

> **Gap:** MENUPRF source not staged.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | (control text, inferred) | Character 40 | Screen header |
| Run Queue Reference | (queue reference 9322) | -- | Batch job run queue resolved via MENU16 |
| Menu User Number | (inferred, MENUSR) | Numeric/char 50 (inferred) | Used as the authorisation key (SCHUCT/SCHCPD) |

### 3.12 Retention/Dropout Report Output

**Purpose:** Spooled output of the five selectable reports. The printer files are not
staged and the report programs are not staged; the report layouts are Unable to
determine from source code. Only the report titles are known (screen labels / CLP
comments).

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Class Master | School Master | SGMCLS -> TBLSTR | Many-to-one, read-only | Confirmed | Class records carry the school; the panel and extractor use the working school list derived from TBLSTR. |
| R-002 | Class Master | Course Unit Master | SGMCLS -> SGMCCUL1 | Many-to-one, read-only | Confirmed | Class records carry the course unit number matched against the working course-unit list. |
| R-003 | Course Unit Master | Course Control Table | SGMCCUL1 -> SGMCCT | Many-to-one, read-only | Confirmed | The selected course unit's course code is checked against SGMCCT (ERR18 when found). |
| R-004 | Course by Base | Base Master | SGMCCTL3 -> SGMBSE | Many-to-one, read-only | Confirmed | The all-course-unit expansion loops bases then courses under each base. |
| R-005 | Course Unit by Course | Course by Base | SGMCCUL2 -> SGMCCTL3 | Many-to-one, read-only | Confirmed | The expansion reads course units under each course. |
| R-006 | Base Access | Base Master | SCHCPD -> SGMBSE | Many-to-one, read-only | Confirmed | User base access restricts the course-unit selection (ERR16) and the expansion (subscription S). |
| R-007 | School User Control | Base Access | SCHUCT -> SCHCPD | One-to-many, read-only | Confirmed | A user's record (subscription level) drives whether base access is required. |
| R-008 | Working School List | School Master | WRKDLC -> TBLSTR | Many-to-one, control flow | Confirmed | Panel/extractor write selected/all schools; extractor iterates the list. |
| R-009 | Working Course Unit List | Course Unit Master | WRKDPT -> SGMCCUL1 | Many-to-one, control flow | Confirmed | Panel/extractor write selected/all course units; extractor iterates the list. |
| R-010 | Working Class List | Class Master | WRKDBT -> SGMCLS | Many-to-one, extraction | Confirmed | Date-windowed class rows matching the selection are copied to WRKDBT. |
| R-011 | Working Class List | Working Scan Files | WRKDBT -> WRKSCN | One-to-many, control flow | Confirmed | The (not staged) report/extraction programs consume the working files. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Blank means all | Blank school / course unit = all; the expansion is done by the batch extractor, not the panel. |
| Selection via working members | The selection travels as per-request members of WRKDLC/WRKDPT allocated by MBRGET/ADDMBR and released by ZAPMBR. |
| Date window via query file | The period is enforced as an OPNQRYF window on the class master's commencement date (first day of commencement month to day 31 of As-At month). |
| Authorisation-driven expansion | The all-course-unit expansion is built from the user's SCHUCT subscription level (A = all major bases; S = bases with a SCHCPD access record). |
| Fixed report dispatch order | Reports are produced in the fixed sequence of the job wrapper (1/2, then 3, then 4/5), each with its own extraction step. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Report programs not staged | SST634/635/636/637/629/630/631/748 are absent from staging. | Report content/layout/calculations cannot be documented or migrated |
| File definitions not staged | SGMCCUL1/2, SGMCCTL3, SGMBSE, SGMCCT, SGMCLS, SCHUCT, SCHCPD, WRKDBT, WRKSCN, WRKDLC, WRKDPT, MENUPRF layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| SCHUCT entry gate | Users on SCHUCT trigger SGM580 then the panel exits; intent unclear. | Security/UX risk |
| School authorisation gate | SGM527/SCHUAL call commented out while the OUTCDA gate is active and never set. | Security risk -- the ERR15 school restriction may be dead code |
| No database-level referential integrity | R-001..R-011 are application-enforced. | Data integrity risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: class, masters, authorisation, working files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SST626 (module S542) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SST626 ERD -- Business View v2.0, module S542.*

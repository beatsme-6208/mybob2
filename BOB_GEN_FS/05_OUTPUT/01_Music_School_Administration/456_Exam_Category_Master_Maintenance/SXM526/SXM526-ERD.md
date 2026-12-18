# Exam Category Master Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Category Master Maintenance (SXM526CL / SXM526)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMECA, SXMECAL1, SGMEXM, SCHUSR, MENUCTL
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

Five database files are accessed by the SXM526 module. The central entity is the
**Examination Category Record** (SXMECA -- the maintained rows, keyed by exam number +
category code). The **Examination Category Default View** (SXMECAL1) drives the
one-default-per-exam uniqueness scan; the **Examination Master** (SGMEXM) resolves the
exam code the user keys; **School User** (SCHUSR) supplies audit names; **System
Control** (MENUCTL) supplies screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Category Record | SXMECA | SCSRC | Exam number + Category code (2 chars) -- keyed | Central -- chain / update / write / delete; add duplicate check |
| Examination Category Default View | SXMECAL1 | SCSRC | Exam number + default flag (inferred) | SETLL/READE scan enforcing one default category per exam |
| Examination Master | SGMEXM | SCSRC | Exam short name (8 chars) -- keyed | Resolves numeric exam number and exam name from the keyed exam code |
| School User | SCHUSR | SCSRC | User number (5-digit) -- keyed | Creation-by / update-by names for the audit display |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Category Records, Exam Master, and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_CATEGORY {
        numeric ExamNumber PK
        string CategoryCode PK
        string CategoryDescription
        string DefaultFlag
        string RetakeFlag
        string AllSubjectsFlag
        string CategoryStatus
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_CATEGORY_DEFAULT_VIEW {
        numeric ExamNumber
        string DefaultFlag
    }
    EXAM_MASTER {
        string ExamShortName PK
        numeric ExamNumber
        string ExamName
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_CATEGORY }o--|| EXAM_MASTER : "category belongs to exam"
    EXAM_CATEGORY_DEFAULT_VIEW ||--o{ EXAM_CATEGORY : "default uniqueness scan over"
    SCHOOL_USER ||--o{ EXAM_CATEGORY : "audit stamp by"
    SYSTEM_CONTROL ||--o{ EXAM_CATEGORY : "screen header for"
```

> **Rendering note:** the EXAM_CATEGORY_DEFAULT_VIEW entity is a logical view over
> EXAM_CATEGORY rows (positioned by exam number + default flag); SCHOOL_USER and
> SYSTEM_CONTROL relationships are application-level lookups, not stored constraints.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Category Record (SXMECA)

**Purpose:** The central data store: one record per examination + category code.
Read/write/update/delete in this module. Keyed access on exam number + category code.

> **Gap:** the SXMECA file source is not staged. The fields below are those provable
> from SXM526.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXEXM# | Numeric | PK (part 1, inferred) | Chain/SETLL key part; resolved from the keyed exam code |
| Category Code | SXECAT | Character 2 | PK (part 2, inferred) | The maintained 2-character category code |
| Category Description | SXECDS | Character (inferred) | -- | 40-char screen field |
| Default Category Flag | SXEDFT | Character 1 (inferred) | -- | 'Y' = default for the exam; drives the uniqueness scan |
| Allowed To Re-take Flag | SXEREF | Character 1 (inferred) | -- | 'Y' / 'N' |
| Take All Subjects Flag | SXEASF | Character 1 (inferred) | -- | 'Y' / 'N' |
| Record Status | SXECST | Character 1 (inferred) | -- | 'A' = Active, 'I' = Inactive |
| Creation Date | SXCCDT | Numeric 8,0 (inferred) | -- | YMD; set on write |
| Creation Time | SXCCTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on write |
| Creation By | SXCCID | Numeric 5,0 (inferred) | -- | Internal user number; set on write |
| Update Date | SXCUDT | Numeric 8,0 (inferred) | -- | YMD; set on update and write |
| Update Time | SXCUTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on update and write |
| Update By | SXCUID | Numeric 5,0 (inferred) | -- | Internal user number; set on update and write |

---

### 3.2 Examination Category Default View (SXMECAL1)

**Purpose:** Logical file over the category records, used for the one-default-per-exam
scan: positioned (SETLL) at exam number + default flag 'Y' and read forward (READE) to
find any OTHER default category for the same exam.

> **Gap:** the SXMECAL1 file source is not staged; the key composition (exam number +
> default flag) is inferred from the RTRCAD key list in SXM526.RPG. Full layout: Unable
> to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (chain field EXMNUM) | Numeric | Key (inferred) | SETLL key part 1 |
| Default Flag | (chain field FLAG = 'Y') | Character 1 | Key (inferred) | SETLL key part 2; selects default-flagged records |
| Category Code | SXECAT | Character 2 | -- | Compared against the record being saved (skipped if equal) |

---

### 3.3 Examination Master (SGMEXM)

**Purpose:** Register of examinations. Read-only here; chained on the keyed exam short
name to resolve the numeric exam number and exam name.

> **Gap:** the SGMEXM file source is not staged. Fields provable from SXM526.RPG usage
> only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Short Name | SXMSNM | Character 8 | PK (inferred) | Chain key (the screen's Examination Code) |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Resolved into the category record's exam number |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as the exam description |

---

### 3.4 School User (SCHUSR)

**Purpose:** Supplies user names for the creation-by / update-by audit display.
Read-only; chained by user number.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained on the record's creation-by / update-by value |
| User Name | SCHNAM | Character 30 | -- | Displayed as Created-by / Updated-by name |

---

### 3.5 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on both
screens. Accessed as a single control record (chain on key 1). Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Category Record | Examination Master | SXMECA -> SGMEXM | Many-to-one (by exam number) | Confirmed | Each category record carries an exam number resolved from the keyed exam short name; the module chains SGMEXM on every save validation. |
| R-002 | Examination Category Default View | Examination Category Record | SXMECAL1 over SXMECA | Logical view | Confirmed | The uniqueness scan positions the logical view at (exam number, default flag 'Y') and reads forward, skipping the record being saved; any other record found rejects the save. |
| R-003 | School User | Examination Category Record | SCHUSR -> SXMECA | Application-level lookup | Confirmed | Creation-by / update-by user numbers are resolved to names for display; the numbers themselves are stamped from the calling user. |
| R-004 | Examination Category Record | System Control | SXMECA -> MENUCTL | n/a (screen header) | Confirmed | The screens display the centred system name and footer from System Control. Read at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Composite key | Category records are keyed by exam number + category code (2-char); both key lists (RTRCAT) in the program use this pair. |
| One default per exam | Enforced at save time only (application logic), via the logical-file scan; no database constraint. |
| Add vs update | A single code path branches on chain-found: found -> UPDAT (update stamp only); not found -> WRITE (creation + update stamps). |
| Audit model | Dates are YMD numerics converted from the screen date (DMY from DATE10) via DAT507; times from TIME; user ids from the controller parameter. |
| Field protection by mode | Indicator 14 (add mode) switches the category-code and status fields between protected (update mode) and input-capable (add mode). |
| Roll navigation | Roll-Up/Down step one record via SETLL+READ / SETGT+READP against the keyed physical file. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Category and exam file definitions not staged | SXMECA, SXMECAL1, and SGMEXM sources are absent from staging. Full layouts, key definitions, and field types cannot be confirmed. | Migration risk -- files must be recovered or rebuilt from the live system |
| Companion programs not staged | SXM527 (category search), SXM505 (exam code search), and SXM528 (listing print) are called but not staged. | Dependency risk |
| No database-level referential integrity | R-001 and R-002 are application-enforced. Deleting an exam does not cascade here; deleting a default category does not reassign. | Data integrity risk |
| Delete without checks | Cmd24 deletes with no dependent-data check and no confirmation. | Data loss risk |
| Shared utilities | DATE10, DAT507, SBMPGM, DEV500 are external shared programs (CTLSRC) required for screen date, date conversion, and print submission. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Category Records, Exam Master, and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM526 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM526 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: SCHUSR.pf, MENUCTL.pf*
*SXMECA / SXMECAL1 / SGMEXM layouts partially inferred from SXM526.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*
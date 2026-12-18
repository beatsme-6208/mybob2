# Exam Grade Duration Master Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Grade Duration Master Maintenance (SXM518CL / SXM518)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMDUR, SGMGRD, SGMGRDL1 (declared, unused), SGMEXM, SCHUSR, MENUCTL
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

Six database files are declared by the SXM518 module (one of them, SGMGRDL1, is declared
but never used). The central entity is the **Examination Duration Record** (SGMDUR -- the
maintained rows, keyed by grade number). The **Examination Grade Master** (SGMGRD)
resolves the grade code/number/description link; the **Examination Master** (SGMEXM)
resolves the exam number to exam code/name; **School User** (SCHUSR) supplies audit
names; **System Control** (MENUCTL) supplies screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Duration Record | SGMDUR | SCSRC | Grade number (keyed) -- UF | Central -- chain / update / write / delete; roll paging |
| Examination Grade Master | SGMGRD (renamed GRDTBL) | SCSRC | Grade code (8 chars) / grade number (chain) | Read-only -- resolve grade code <-> grade number/description; exam number for the exam link |
| Examination Duration Keyed Companion | SGMGRDL1 | SCSRC | (keyed) | Declared in the F-specs but NO operation references it -- dead declaration |
| Examination Master | SGMEXM | SCSRC | Exam number (chain) | Read-only -- resolve exam number to exam short name/name |
| School User | SCHUSR | SCSRC | User number (5-digit) -- keyed | Creation-by / update-by names for the audit display |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Duration Records, Grade Master, Exam Master, and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_DURATION {
        numeric GradeNumber PK
        numeric DurationMinutes
        string RecordStatus
        string DurationDescription
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_GRADE_MASTER {
        string GradeCode PK
        numeric GradeNumber
        string GradeDescription
        numeric ExamNumber
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortName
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
    EXAM_DURATION }o--|| EXAM_GRADE_MASTER : "duration defined for grade"
    EXAM_GRADE_MASTER }o--|| EXAM_MASTER : "grade belongs to exam"
    SCHOOL_USER ||--o{ EXAM_DURATION : "audit stamp by"
    SYSTEM_CONTROL ||--o{ EXAM_DURATION : "screen header for"
```

> **Rendering note:** the SCHOOL_USER and SYSTEM_CONTROL relationships are
> application-level lookups, not stored constraints. EXAM_DURATION and
> EXAM_GRADE_MASTER are linked by grade number (application-enforced only).

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Duration Record (SGMDUR)

**Purpose:** The central data store: examination duration records. Opened UF (update,
write, delete) and keyed. Fields provable from SXM518.RPG usage only.

> **Gap:** the SGMDUR file source is not staged. Full record layout and key definition:
> Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXDGNU | Numeric 6,0 (inferred) | PK (inferred) | Chain key; taken from the grade master's grade number |
| Duration Minutes | SXDDUR | Numeric 2,0 (inferred) | -- | Valid range 1-59 (screen validates) |
| Record Status | SXDSTS | Character 1 (inferred) | -- | 'A' = Active, 'I' = Inactive |
| Duration Description | SXDDTX | Character 40 (inferred) | -- | 40-char screen field |
| Creation Date | SXDCDT | Numeric 8,0 (inferred) | -- | YMD; set on write |
| Creation Time | SXDCTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on write |
| Creation By | SXDCID | Numeric 5,0 (inferred) | -- | Internal user number; set on write |
| Update Date | SXDUDT | Numeric 8,0 (inferred) | -- | YMD; set on update and write |
| Update Time | SXDUTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on update and write |
| Update By | SXDUID | Numeric 5,0 (inferred) | -- | Internal user number; set on update and write |

---

### 3.2 Examination Grade Master (SGMGRD, renamed GRDTBL)

**Purpose:** Register of examination grades; read-only here. Chained on the grade code
(header resolution and ASSVAL) and on the grade number (ASSVAL exam-number resolution).

> **Gap:** the SGMGRD file source is not staged. Fields provable from SXM518.RPG usage
> only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | SXMGNM | Character 8 | PK (inferred) | The screen's Exam Grade Code |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Stored into new duration records; chains SGMGRD in ASSVAL |
| Grade Description | SXMGDS | Character 40 (inferred) | -- | Displayed as GRDDSC on both screens |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Used to chain the Examination Master in ASSVAL |

---

### 3.3 Examination Duration Keyed Companion (SGMGRDL1)

**Purpose:** Declared in the F-specs (IF, keyed) but NO operation in the staged source
references it. Dead declaration -- retained here only for completeness of the dependency
inventory.

---

### 3.4 Examination Master (SGMEXM)

**Purpose:** Register of examinations; read-only. Chained on the exam number to resolve
the exam short name and name for the detail screen.

> **Gap:** the SGMEXM file source is not staged. Fields provable from SXM518.RPG usage
> only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric 6,0 | PK (inferred) | Chain field in ASSVAL |
| Exam Short Name | SXMSNM | Character 8 | -- | Displayed as EXMSHT (Examination Code) |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as EXAMNM |

---

### 3.5 School User (SCHUSR)

**Purpose:** Supplies user names for the creation-by / update-by audit display.
Read-only; chained by user number.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained on the record's creation-by / update-by value |
| User Name | SCHNAM | Character 30 | -- | Displayed as Created-by / Updated-by name |

---

### 3.6 System Control (MENUCTL)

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
| R-001 | Examination Duration Record | Examination Grade Master | SGMDUR -> SGMGRD | Many-to-one (by grade number / grade code) | Confirmed | Each duration record carries the grade number of its examination grade; the module chains both files to resolve grade code <-> grade number <-> description. |
| R-002 | Examination Grade Master | Examination Master | SGMGRD -> SGMEXM | Many-to-one (by exam number) | Confirmed | ASSVAL resolves the grade's exam number to the exam short name and name for display. |
| R-003 | School User | Examination Duration Record | SCHUSR -> SGMDUR | Application-level lookup | Confirmed | Creation-by / update-by user numbers are resolved to names for display; the numbers themselves are stamped from the calling user. |
| R-004 | Examination Duration Record | System Control | SGMDUR -> MENUCTL | n/a (screen header) | Confirmed | The screens display the centred system name and footer from System Control. Read at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Duration key | Duration records are keyed by grade number (SXDGNU); the grade code is resolved through the grade master, not stored on the duration record (per the fields provable here). |
| Duration range | Screen validation restricts the duration to 1-59 minutes (0 -> blank error; <=0 or >=60 -> invalid). |
| Status domain | Record status restricted to 'A' (Active) / 'I' (Inactive). |
| Add vs update | On save: chain-found -> UPDAT (update stamp only); not found -> WRIT (creation + update stamps). The create branch is reachable only via a search that lands on a grade without a duration record. |
| Audit model | Dates are YMD numerics converted from the screen date (DMY from DATE10) via DAT507; times from TIME; user ids from the controller parameter. |
| Delete | Cmd24 on the detail screen: chain-found -> DELE, immediate (no confirmation in source). |
| Roll navigation | Roll-Up/Down step one duration record via READ/SETLL+READ / READP+SETGT *HIVAL+READP against SGMDUR, resolving the grade code from SGMGRD. |
| Dead declarations | SGMGRDL1 (declared, unused); indicator 33 set/cleared but not referenced by the display file; ERR slots 7-15 unused. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Duration and master file definitions not staged | SGMDUR, SGMGRD, SGMEXM sources are absent from staging. Full layouts and key definitions cannot be confirmed. | Migration risk -- files must be recovered or rebuilt from the live system |
| Companion programs not staged | SXM520 (duration search), SXM508 (grade search), and SXM519 (listing print) are called but not staged. | Dependency risk |
| GETREC tag active | The GETREC tag (line 149) is an active tag (column 7 blank; stray leading byte is sequence-area residue); the DEV500 loop re-chains and re-prompts on a non-'1' answer. | Staging note -- no impact |
| No database-level referential integrity | R-001 and R-002 are application-enforced. Deleting a grade does not cascade to duration records. | Data integrity risk |
| Delete without confirmation | Cmd24 deletes immediately; accidental deletion is possible. | Operational risk |
| Shared utilities | DATE10, DAT507, SBMPGM, DEV500 (CTLSRC) are external shared programs required for screen date, date conversion, print submission, and prompting. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Duration Records, Grade Master, Exam Master, and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM518 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM518 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: SCHUSR.pf, MENUCTL.pf*
*SGMDUR / SGMGRD / SGMEXM layouts partially inferred from SXM518.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*
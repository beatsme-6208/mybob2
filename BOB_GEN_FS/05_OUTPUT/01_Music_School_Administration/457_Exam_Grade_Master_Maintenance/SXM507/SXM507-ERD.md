# Exam Grade Master Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Grade Master Maintenance (SXM507CL / SXM507)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SGMGRD, SGMGRDL1, SGMEXM, SGMEXML1, TBLFLD, SCHUSR, MENUCTL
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

Seven database files are accessed by the SXM507 module. The central entity is the
**Examination Grade Record** (SGMGRD physical / SGMGRDL1 keyed companion -- the
maintained rows, keyed by grade code). The **Examination Master** (SGMEXM / SGMEXML1)
resolves the examination link; **Table Field Values** (TBLFLD) supplies the applicant
type description; **School User** (SCHUSR) supplies audit names; **System Control**
(MENUCTL) supplies screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Grade Record | SGMGRD / SGMGRDL1 | SCSRC | Grade code (8 chars) -- keyed | Central -- chain / update / write; roll navigation; auto grade number |
| Examination Master | SGMEXM / SGMEXML1 | SCSRC | Exam number (keyed) / exam short name (chain) | Resolves exam short name <-> exam number/name |
| Table Field Values | TBLFLD | MMSRC | Table name + value | Applicant type ('SXMTYP') description lookup |
| School User | SCHUSR | SCSRC | User number (5-digit) -- keyed | Creation-by / update-by names for the audit display |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Grade Records, Exam Master, and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE {
        string GradeCode PK
        numeric GradeNumber
        string GradeDescription
        numeric ExamNumber
        string ApplicantType
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortName
        string ExamName
    }
    TABLE_FIELD_VALUE {
        string TableName PK
        string TableValue PK
        string TableDescription
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_GRADE }o--|| EXAM_MASTER : "grade defined for exam"
    TABLE_FIELD_VALUE ||--o{ EXAM_GRADE : "applicant type description for"
    SCHOOL_USER ||--o{ EXAM_GRADE : "audit stamp by"
    SYSTEM_CONTROL ||--o{ EXAM_GRADE : "screen header for"
```

> **Rendering note:** the TABLE_FIELD_VALUE, SCHOOL_USER and SYSTEM_CONTROL
> relationships are application-level lookups, not stored constraints.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Grade Record (SGMGRD / SGMGRDL1)

**Purpose:** The central data store: examination grade records. SGMGRD is opened
update-capable (write/update); SGMGRDL1 is the keyed companion used for chained reads,
roll navigation, and unlock.

> **Gap:** the SGMGRD / SGMGRDL1 file sources are not staged. The fields below are those
> provable from SXM507.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | SXMGNM | Character 8 | PK (inferred) | Chain key (the screen's Exam Grade Code / Grade Short Name) |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Auto-assigned on add (last + 1; 1000 when empty) |
| Grade Description | SXMGDS | Character (inferred) | -- | 40-char screen field |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Resolved from the examination short name; stored on write |
| Applicant Type | SXMTYP | Character 1 (inferred) | -- | Table 'SXMTYP' value |
| Creation Date | SXGCDT | Numeric 8,0 (inferred) | -- | YMD; set on write |
| Creation Time | SXGCTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on write |
| Creation By | SXGCID | Numeric 5,0 (inferred) | -- | Internal user number; set on write |
| Update Date | SXGUDT | Numeric 8,0 (inferred) | -- | YMD; set on update and write |
| Update Time | SXGUTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on update and write |
| Update By | SXGUID | Numeric 5,0 (inferred) | -- | Internal user number; set on update and write |

---

### 3.2 Examination Master (SGMEXM / SGMEXML1)

**Purpose:** Register of examinations. Read-only here; SGMEXML1 is chained on the exam
short name (resolution), SGMEXM on the exam number (reverse resolution in ASSVAL).

> **Gap:** the SGMEXM / SGMEXML1 file sources are not staged. Fields provable from
> SXM507.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric 6,0 | PK (inferred) | Chain field in ASSVAL; stored into the grade record |
| Exam Short Name | SXMSNM | Character 8 | -- (inferred key on SGMEXML1) | The screen's Examination Code |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as the exam name |

---

### 3.3 Table Field Values (TBLFLD)

**Purpose:** Shared table of valid field values and descriptions, keyed by table name +
value. Used for the applicant type description (table name 'SXMTYP'). Available (MMSRC)
per the sub-program README. Full physical layout: Unable to determine from source code
(the file source is not staged with this module).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | TBLNAM | Character 6 | PK (part 1) | 'SXMTYP' for the applicant type |
| Table Value | TBLVAL | Character 6 | PK (part 2) | The typed applicant type value |
| Table Description | TBLDSC | Character 35 | -- | Copied to the screen's applicant type description |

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
| R-001 | Examination Grade Record | Examination Master | SGMGRD -> SGMEXM/SGMEXML1 | Many-to-one (by exam number / short name) | Confirmed | Each grade record carries an exam number resolved from the examination short name; the module chains both files to resolve the link in either direction. |
| R-002 | Table Field Values | Examination Grade Record | TBLFLD -> SGMGRD | Application-level lookup | Confirmed | The applicant type value (table 'SXMTYP') is resolved to its description at load and before save; no stored relationship. |
| R-003 | School User | Examination Grade Record | SCHUSR -> SGMGRD | Application-level lookup | Confirmed | Creation-by / update-by user numbers are resolved to names for display; the numbers themselves are stamped from the calling user. |
| R-004 | Examination Grade Record | System Control | SGMGRD -> MENUCTL | n/a (screen header) | Confirmed | The screens display the centred system name and footer from System Control. Read at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Grade code key | Grade records are keyed by the 8-char grade code (SXMGNM); the numeric grade number (SXMGNU) is a separate auto-assigned value. |
| Auto grade number | On add: SETGT *HIVAL + READP on the grade file -> last number + 1; 1000 when no previous record exists (empty file). |
| Add vs update | A single code path branches on chain-found: found -> UPDAT (update stamp only); not found -> WRIT (creation + update stamps); add mode guards the duplicate check. |
| Audit model | Dates are YMD numerics converted from the screen date (DMY from DATE10) via DAT507; times from TIME; user ids from the controller parameter. |
| Field protection by mode | Indicator 33 (add mode) makes the grade short name input-capable; it is protected otherwise. |
| Applicant type list help | '?' in the field triggers TBLF03 for a valid 'SXMTYP' value; TBLF04 supplies the description. |
| Roll navigation | Roll-Up/Down step one record via READ/SETLL+READ / READP/SETGT+READP against the grade file. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Grade and exam file definitions not staged | SGMGRD, SGMGRDL1, SGMEXM, SGMEXML1 sources are absent from staging. Full layouts and key definitions cannot be confirmed. | Migration risk -- files must be recovered or rebuilt from the live system |
| Companion programs not staged | SXM508 (grade search), SXM505 (exam short name search), and SXM509 (listing print) are called but not staged. | Dependency risk |
| No database-level referential integrity | R-001 and R-002 are application-enforced. Deleting an exam does not cascade to grade records. | Data integrity risk |
| Delete removed | The delete function was removed on 30/07/2012; obsolete grade records can only be deactivated by other means (not visible in this module). | Lifecycle gap |
| Auto-assign concurrency | Grade number = last + 1 has no collision protection for concurrent adds. | Data integrity risk |
| Shared utilities | DATE10, DAT507, SBMPGM, DEV500 (CTLSRC) and TBLF03/TBLF04 (MMSRC) are external shared programs required for screen date, date conversion, print submission, prompting, and table lookups. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Grade Records, Exam Master, and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM507 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM507 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: SCHUSR.pf, MENUCTL.pf*
*SGMGRD / SGMGRDL1 / SGMEXM / SGMEXML1 / TBLFLD layouts partially inferred from SXM507.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*
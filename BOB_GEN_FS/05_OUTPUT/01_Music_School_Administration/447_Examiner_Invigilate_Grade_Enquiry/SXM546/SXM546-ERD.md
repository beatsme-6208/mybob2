# Examiner Invigilate Grade Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Examiner Invigilate Grade Enquiry (SXM546CL / SXM546)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMIVG, SXMENR, SGMGRD, STCMST, SXMTCH, SCHUSR, MENUCTL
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

Seven database files are accessed by the SXM546 module. The central entity is the
**Examiner Invigilate Grade Assignment** (SXMIVG). The other files are read-only
reference masters used for name resolution, validation, and audit display.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examiner Invigilate Grade Assignment | SXMIVG | Unable to determine from source code (not staged) | 3-part: Examiner Id + Grade Number + Effective Date | Central -- browsed sequentially from the starting Examiner Id; detail chained on the full key; read-only |
| Examiner Master | SXMENR | Not staged | Examiner Id | Entity Type ('1' = teacher) and related Teacher/Examiner Number |
| Exam Grade Master | SGMGRD | Not staged | Grade Number | Grade Name and Grade Description |
| Teacher Master | STCMST | SCSRC (staged copy in SST930 folder) | Teacher Number | Name source for entity type '1' |
| Non-Teacher / Examiner Master | SXMTCH | Not staged | Examiner Number | Name source for entity types other than '1' |
| School User Master | SCHUSR | Staged in _SUBPROGRAMS | School User Number | "Last Updated By" name on the detail screen |
| System Control | MENUCTL | CTLSRC (staged in _SUBPROGRAMS) | Key 1 | Screen header text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms.

---

### Figure 4 -- Core Structure: Invigilate Grade Assignments and Reference Masters

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER_ASSIGNMENT {
        numeric ExaminerId FK
        numeric GradeNumber FK
        numeric EffectiveDate
        numeric EndDate
        numeric LastUpdateDate
        numeric LastUpdateTime
        numeric LastUpdateUser
    }
    EXAMINER_MASTER {
        numeric ExaminerId PK
        string EntityType
        numeric RelatedNumber
    }
    EXAM_GRADE_MASTER {
        numeric GradeNumber PK
        string GradeName
        string GradeDescription
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
    }
    NON_TEACHER_MASTER {
        numeric ExaminerNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
    }
    SCHOOL_USER_MASTER {
        numeric SchoolUserNumber PK
        string SchoolUserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAMINER_ASSIGNMENT }o--|| EXAMINER_MASTER : "assigned to examiner"
    EXAMINER_ASSIGNMENT }o--|| EXAM_GRADE_MASTER : "for exam grade"
    EXAMINER_MASTER }o--o| TEACHER_MASTER : "type 1 names"
    EXAMINER_MASTER }o--o| NON_TEACHER_MASTER : "other types names"
    EXAMINER_ASSIGNMENT }o--o| SCHOOL_USER_MASTER : "last updated by"
    SYSTEM_CONTROL ||--o{ EXAMINER_ASSIGNMENT : "screen header for"
```

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources. Only fields actually used by SXM546 are listed.

---

### 3.1 Examiner Invigilate Grade Assignment (SXMIVG)

**Purpose:** The central data store. Each record assigns an examiner to an exam grade
with an effective date and an optional end date. Read-only in this module.

> **Gap:** the SXMIVG physical file source is not staged. The fields below are those
> provable from SXM546.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Id | SXIRNM | Numeric 8,0 (inferred from screen field width) | Key 1 (inferred from SETLL/CHAIN usage) | The "Start at Examiner Id" search value |
| Grade Number | SXIGNU | Numeric 6,0 | Key 2 (inferred from KEYS1 KLIST) | References Exam Grade Master |
| Effective Date | SXISDT | Numeric 8,0 | Key 3 (inferred from KEYS1 KLIST) | YYYYMMDD; displayed as DD/MM/YYYY |
| End Date | SXIEDT | Numeric 8,0 | -- | YYYYMMDD; 0 = open-ended; drives the active/inactive filter |
| Last Updated Date | SXIUDT | Numeric 8,0 | -- | Shown on the detail screen |
| Last Updated Time | SXIUTI | Numeric 6,0 | -- | Shown on the detail screen |
| Last Updated By | SXIUID | Numeric 5,0 | -- | School User Number; resolved to a name via SCHUSR |

**Key design facts:**
- Sequential browse positions the file by Examiner Id (SETLL on the search value); the
  detail view chains on Examiner Id + Grade Number + Effective Date.
- No deletes or writes are performed in this module.

---

### 3.2 Examiner Master (SXMENR)

**Purpose:** Register of examiners. Read-only. Chained by Examiner Id to obtain the
Entity Type and the related Teacher/Examiner Number.

> **Gap:** the SXMENR file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Id | Unable to determine from source code | Numeric | PK (inferred) | Chain key |
| Entity Type | SXETTY | Character 1 | -- | '1' = teacher; other values = non-teacher |
| Related Number | SXRTNU | Numeric 5,0 (inferred from screen field width) | -- | Teacher Number or Examiner Number depending on Entity Type |

---

### 3.3 Exam Grade Master (SGMGRD)

**Purpose:** Register of exam grades. Read-only. Chained by Grade Number to obtain the
grade name and description.

> **Gap:** the SGMGRD file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | Unable to determine from source code | Numeric 6,0 (inferred) | PK (inferred) | Chain key |
| Grade Name | SXMGNM | Character 8 | -- | Shown in the list and detail |
| Grade Description | SXMGDS | Character 25 (list) / 40 (detail) | -- | Shown in the list and detail |

---

### 3.4 Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only in this module; name source for entity
type '1'. Source: `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`
(staged copy). Fields used by SXM546:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK | Related Number when Entity Type = '1' |
| First Name (Surname) | STFNAM | Character 12 | -- | Name part 1 for ARR004 |
| Middle or Last Name | STLNAM | Character 16 | -- | Name part 2 |
| Last or Maiden Name | STONAM | Character 16 | -- | Name part 3 |

(The staged STCMST contains many further fields -- address, contacts, dates -- none of
which are used by SXM546.)

---

### 3.5 Non-Teacher / Examiner Master (SXMTCH)

**Purpose:** Name source for examiners whose Entity Type is not '1'. Read-only.

> **Gap:** the SXMTCH file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | Unable to determine from source code | Numeric | PK (inferred) | Chain key |
| First Name | SXFNAM | Character (40 after the 2011 address-field change, per source header) | -- | Name part 1 for ARR004 |
| Middle or Last Name | SXLNAM | Character | -- | Name part 2 |
| Other Name | SXONAM | Character | -- | Name part 3 |

---

### 3.6 School User Master (SCHUSR)

**Purpose:** Resolves the Last Updated By user number to a user name on the detail
screen. Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School User Number | Unable to determine from source code | Numeric 5,0 (inferred) | PK (inferred) | Chain key from Last Updated By |
| School User Name | SCHNAM | Character 30 | -- | Displayed as "Last Updated By" |

---

### 3.7 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | SCRN1/SCRN4 header |
| Screen Title | CTLSCR | Character 78 | SCRN3 footer line |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**. No database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examiner Invigilate Grade Assignment | Examiner Master | SXMIVG -> SXMENR | Many-to-one, read-only | Confirmed | Each assignment references an Examiner Id; the master supplies Entity Type and Related Number. |
| R-002 | Examiner Invigilate Grade Assignment | Exam Grade Master | SXMIVG -> SGMGRD | Many-to-one, read-only | Confirmed | Each assignment references a Grade Number; the master supplies name and description. |
| R-003 | Examiner Master | Teacher Master | SXMENR -> STCMST | Many-to-one (conditional), read-only | Confirmed | When Entity Type = '1', Related Number is a Teacher Number. |
| R-004 | Examiner Master | Non-Teacher Master | SXMENR -> SXMTCH | Many-to-one (conditional), read-only | Confirmed | When Entity Type is not '1', Related Number is an Examiner Number in SXMTCH. |
| R-005 | Examiner Invigilate Grade Assignment | School User Master | SXMIVG -> SCHUSR | Many-to-one (conditional), read-only | Confirmed | Last Updated By is resolved to a user name on the detail screen. |
| R-006 | Examiner Invigilate Grade Assignment | System Control | SXMIVG -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at program startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| 3-part composite key | An assignment is addressed by Examiner Id + Grade Number + Effective Date; the same examiner can hold the same grade for several effective dates. |
| Read-only module | SXM546 never writes; the 'X' selection only returns values in memory to a calling program. |
| Sequential browse | The list uses SETLL by Examiner Id then sequential READ -- efficient for the keyed start position, O(n) scanning within the filter loop. |
| End-Date-only filtering | The active/inactive filter compares only the End Date against the system date; the Effective Date plays no part in filtering. |
| Display dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DD/MM/YYYY for display. |
| Name assembly is best-effort | Missing teacher/non-teacher/grade references leave display fields blank with no error on the browse path. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Central file definition not staged | SXMIVG source is absent; full layout and key definition cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| Examiner/grade/non-teacher masters not staged | SXMENR, SGMGRD, SXMTCH definitions are absent. | Name-resolution logic can be inferred but full layouts cannot |
| Examiner search program not staged | SXM543CL (Cmd02) is absent from staging. | Search behaviour cannot be re-implemented from staging alone |
| No database-level referential integrity | R-001 to R-005 are application-enforced. | Data-integrity risk for direct database operations |
| Parameter mismatch | The controller passes 2 of the 3 declared parameters. | Interface contract must be fixed before re-hosting |
| Shared utility dependencies | DAT507, DAT508, ARR004, TBLF03, TBLF04 are external shared programs. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Invigilate grade assignments and reference masters (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SXM546 from staged source (Business View v2) |

---

*End of SXM546 ERD -- Business View v2.0*
*STCMST and MENUCTL/SCHUSR layouts confirmed from staged copies; SXMIVG/SXMENR/SGMGRD/SXMTCH partially inferred from SXM546.RPG usage (file sources not staged)*
*Document standard: Business View v2 | December 2026*
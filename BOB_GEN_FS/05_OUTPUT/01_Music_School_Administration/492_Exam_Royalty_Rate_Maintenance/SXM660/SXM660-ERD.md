# Exam Royalty Rate Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Royalty Rate Maintenance (SXM660CL / SXM660)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMRYT, SGMGRD, SGMGRDL1, SCHUSR, MENUCTL, MENUPRF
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

Six database files are accessed by the SXM660 module. The central entity is the
**Exam Royalty Payable** record (SXMRYT), which is read, added, changed, and deleted.
The other files are reference masters used for grade lookup, user resolution, and
screen headers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Royalty Payable | SXMRYT | Unable to determine from source code (not staged) | 2-part: Grade Number + Effective Date | Central -- loaded, added, changed, deleted on the full key; roll keys read adjacent records |
| Exam Grade Master | SGMGRD | Not staged | Grade Code (inferred from chained usage) | Grade validation; supplies Grade Number, Name, Description, Exam Number |
| Exam Grade Lookup View | SGMGRDL1 | Not staged | Unable to determine from source code | Declared input; no operation visible in the staged program body |
| School User Master | SCHUSR | Staged in _SUBPROGRAMS | School User Number | Create/Update By name resolution |
| Menu User Profile | MENUPRF | Staged in _SUBPROGRAMS | User Profile | Maps the signed-on profile to the internal User Number stamped on saves |
| System Control | MENUCTL | CTLSRC (staged in _SUBPROGRAMS) | Key 1 | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms.

---

### Figure 4 -- Core Structure: Royalty Rates, Grade Masters, and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_ROYALTY_PAYABLE {
        numeric GradeNumber FK
        numeric EffectiveDate
        numeric ExamNumber
        numeric EndDate
        numeric Amount
        numeric GradeLevel
        string ChargeType
        string Currency
        string Syllabus
        numeric CreateBy
        numeric CreateDate
        numeric CreateTime
        numeric UpdateBy
        numeric UpdateDate
        numeric UpdateTime
    }
    EXAM_GRADE_MASTER {
        string GradeCode PK
        numeric GradeNumber
        string GradeName
        string GradeDescription
        numeric ExamNumber
    }
    SCHOOL_USER_MASTER {
        numeric SchoolUserNumber PK
        string SchoolUserName
    }
    MENU_USER_PROFILE {
        string UserProfile PK
        numeric UserNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_ROYALTY_PAYABLE }o--|| EXAM_GRADE_MASTER : "priced per exam grade"
    EXAM_ROYALTY_PAYABLE }o--o| SCHOOL_USER_MASTER : "created and updated by"
    MENU_USER_PROFILE ||--o{ EXAM_ROYALTY_PAYABLE : "audit user number from"
    SYSTEM_CONTROL ||--o{ EXAM_ROYALTY_PAYABLE : "screen header for"
```

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources. Only fields actually used by SXM660 are listed.

---

### 3.1 Exam Royalty Payable (SXMRYT)

**Purpose:** The central data store. Each record holds one royalty rate for an exam
grade with a start (effective) date, optional end date (0 = open-ended), amount, charge
type, currency, optional syllabus, grade level (1-15), and full create/update audit
fields. Read, added, changed, and deleted by this module.

> **Gap:** the SXMRYT physical file source is not staged. Fields provable from SXM660.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXYGRN | Numeric 6,0 (inferred) | Key 1 | References Exam Grade Master |
| Effective Date | SXYEDT | Numeric 8,0 | Key 2 | YYYYMMDD; royalty start date; delete only when > today |
| Exam Number | SXYEMN | Numeric (inferred) | -- | Copied from the grade master's exam number on WRITE |
| End Date | SXYNDT | Numeric 8,0 | -- | 0 = open-ended; treated as 99999999 in clash checks; must be >= today when entered |
| Amount | SXYAMT | Numeric 7,2 (inferred) | -- | Royalty rate; must not be zero |
| Grade Level | SXYLVL | Numeric 2,0 (inferred) | -- | 1-15 |
| Charge Type | SXYTYP | Character 1 (inferred) | -- | Validated against business table SXYTYP |
| Currency | SXYCUR | Character 3 (inferred) | -- | Required; upper-case check on entry |
| Syllabus | SXYSYL | Character 2 (inferred) | -- | Optional; validated against business table SXYSYL |
| Created By | SXYCID | Numeric 5,0 (inferred) | -- | School User Number (INUSR#) |
| Created Date | SXYCDT | Numeric 8,0 (inferred) | -- | System date at add time |
| Created Time | SXYCTI | Numeric 6,0 (inferred) | -- | System time at add time |
| Updated By | SXYUID | Numeric 5,0 (inferred) | -- | School User Number (INUSR#) |
| Updated Date | SXYUDT | Numeric 8,0 (inferred) | -- | ADD: system date; UPDATE: work date field (see FS 23.4) |
| Updated Time | SXYUTI | Numeric 6,0 (inferred) | -- | System time at save time |

**Key design facts:**
- Addressed by Grade Number + Effective Date; one grade can hold several royalty records
  over time.
- Add path: WRITE when the key is not found; change path: UPDATR when found.
- Delete path: only when the stored Effective Date is greater than the system date.
- Roll up/down: sequential READ/READP over SXMRYT wrapping at file boundaries.

---

### 3.2 Exam Grade Master (SGMGRD)

**Purpose:** Register of exam grades. Read-only. Chained by the on-screen Exam Grade
Code; supplies grade number, name, description, and exam number.

> **Gap:** the SGMGRD file source is not staged. Chain key inferred to start with the
> grade code. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | Unable to determine from source code | Character 8 (inferred) | Key part (inferred) | On-screen "Exam Grade Code" value; chain key |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Resolved numeric number (WXYGRN) |
| Grade Name | SXMGNM | Character 8 | -- | Shown on both screens |
| Grade Description | SXMGDS | Character 40 (inferred) | -- | Shown on both screens |
| Exam Number | SXMNUM | Numeric (inferred) | -- | Copied to the royalty record's Exam Number on WRITE |

---

### 3.3 Exam Grade Lookup View (SGMGRDL1)

**Purpose:** Declared as an input file; no operation on it is visible in the staged
program body. Unable to determine from source code.

---

### 3.4 School User Master (SCHUSR)

**Purpose:** Resolves Created By / Updated By user numbers to user names on the detail
screen. Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School User Number | Unable to determine from source code | Numeric 5,0 (inferred) | PK (inferred) | Chain key from audit fields |
| School User Name | SCHNAM | Character 25-30 | -- | Displayed as Create By / Update By |

---

### 3.5 Menu User Profile (MENUPRF)

**Purpose:** Maps the signed-on IBM i user profile to the internal user number stamped
on every save. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | Chained from the job's user profile |
| User Number | MENUSR | Numeric 5,0 | -- | Stamped as Created By / Updated By; 0 when profile not found |

---

### 3.6 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header |
| Screen Title | CTLSCR | Character 78 | Screen footer line |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**. No database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Royalty Payable | Exam Grade Master | SXMRYT -> SGMGRD | Many-to-one, read-only | Confirmed | Each royalty record references a Grade Number; the master supplies name, description, and exam number. |
| R-002 | Exam Royalty Payable | School User Master | SXMRYT -> SCHUSR | Many-to-one (conditional), read-only | Confirmed | Created/Updated By resolved to user names on the detail screen. |
| R-003 | Menu User Profile | Exam Royalty Payable | MENUPRF -> SXMRYT | One-to-many (audit source) | Confirmed | The signed-on profile's User Number is stamped into the audit fields on save. |
| R-004 | Exam Royalty Payable | System Control | SXMRYT -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at program startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| 2-part composite key | A royalty record is addressed by Grade Number + Effective Date. |
| Add vs change on one screen | Cmd07 on SCRN1 requires an existing record; Cmd09 opens a blank Add form; save chains the key to decide UPDATE vs WRITE. |
| Clash protection is Add-mode only | The overlap/open-ended scan runs only when adding, and (uniquely in this program) runs BEFORE the end-date validations. |
| End-date policy differs from sibling | SXM660 enforces "end date >= current date" (the sibling SXM659 removed this check in 2016). |
| Open-ended dates stored as zero | End Date 0 means open-ended; clash check substitutes 99999999. |
| Delete guard | Cmd24 deletes only records whose stored Effective Date is after the system date. |
| Audit stamping | Created/Updated By = MENUPRF user number (0 when unknown); ADD stamps system date on both audit dates; UPDATE stamps the work date field for Updated Date. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Central file definition not staged | SXMRYT source is absent; full layout and key definition cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| Grade master not staged | SGMGRD definition is absent; the chain key layout is inferred. | Layouts cannot be fully confirmed |
| SGMGRDL1 declared but unused | No operation on the declared file is visible in the staged body. | Likely dead declaration; verify on the live system |
| No database-level referential integrity | R-001 to R-003 are application-enforced. | Data-integrity risk for direct database operations |
| Shared utility dependencies | DAT507, DAT508, SGM525, TBLF03, TBLF04, SGM580, SXM658, SXM508 are external programs. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Royalty rates, grade masters, and reference files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SXM660 from staged source (Business View v2) |
| 2.0 | December 2026 | copy+adapt of S467 set (S-No 467 -> 492 metadata update) |

---

*End of SXM660 ERD -- Business View v2.0*
*SCHUSR, MENUPRF, and MENUCTL layouts confirmed from staged copies; SXMRYT/SGMGRD partially inferred from SXM660.RPG usage (file sources not staged)*
*Document standard: Business View v2 | December 2026*
*Provenance: copy+adapt of the S467 doc set (SXM660); S-No metadata updated 467 -> 492.*

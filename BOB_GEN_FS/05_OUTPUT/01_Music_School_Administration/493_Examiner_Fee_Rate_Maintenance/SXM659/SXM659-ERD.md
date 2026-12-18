# Examiner Fee Rate Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Examiner Fee Rate Maintenance (SXM659CL / SXM659)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMERF, SGMGRD, SGMGRDL1, SCHUSR, MENUCTL, MENUPRF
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

Six database files are accessed by the SXM659 module. The central entity is the
**Examiner Fee Rate** (SXMERF), which is read, added, changed, and deleted. The other
files are reference masters used for grade lookup, user-name and user-number
resolution, and screen headers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examiner Fee Rate | SXMERF | Unable to determine from source code (not staged) | 2-part: Grade Number + Effective Date | Central -- loaded, added, changed, deleted on the full key; roll keys read adjacent records |
| Exam Grade Master | SGMGRD | Not staged | Grade Code (inferred from chained usage) | Grade validation; supplies Grade Number, Grade Name, Grade Description |
| Exam Grade Lookup View | SGMGRDL1 | Not staged | Unable to determine from source code | Declared input; no operation visible in the staged program body |
| School User Master | SCHUSR | Staged in _SUBPROGRAMS | School User Number | Create/Update By name resolution on the detail screen |
| Menu User Profile | MENUPRF | Staged in _SUBPROGRAMS | User Profile | Maps the signed-on IBM i profile to the internal User Number stamped on saves |
| System Control | MENUCTL | CTLSRC (staged in _SUBPROGRAMS) | Key 1 | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms.

---

### Figure 4 -- Core Structure: Fee Rates, Grade Masters, and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER_FEE_RATE {
        numeric GradeNumber FK
        numeric EffectiveDate
        numeric EndDate
        numeric FeeAmount
        string FeeType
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
    EXAMINER_FEE_RATE }o--|| EXAM_GRADE_MASTER : "priced per exam grade"
    EXAMINER_FEE_RATE }o--o| SCHOOL_USER_MASTER : "created and updated by"
    MENU_USER_PROFILE ||--o{ EXAMINER_FEE_RATE : "audit user number from"
    SYSTEM_CONTROL ||--o{ EXAMINER_FEE_RATE : "screen header for"
```

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources. Only fields actually used by SXM659 are listed.

---

### 3.1 Examiner Fee Rate (SXMERF)

**Purpose:** The central data store. Each record holds one examiner fee rate for an
exam grade with a start (effective) date, an optional end date (0 = open-ended), a fee
amount, a fee type, and full create/update audit fields. Read, added, changed, and
deleted by this module.

> **Gap:** the SXMERF physical file source is not staged. The fields below are those
> provable from SXM659.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXFGRN | Numeric 6,0 (inferred) | Key 1 | References Exam Grade Master; roll keys position on it |
| Effective Date | SXFEDT | Numeric 8,0 | Key 2 | YYYYMMDD; the fee rate's start date; delete only when > today |
| End Date | SXFNDT | Numeric 8,0 | -- | 0 = open-ended; treated as 99999999 in clash checks |
| Fee Amount | SXFEEA | Numeric 7,2 (inferred) | -- | Must not be zero on save; edit field on SCRN2 |
| Fee Type | SXFTYP | Character 1 (inferred) | -- | Validated against business table SXFTYP |
| Created By | SXFCID | Numeric 5,0 (inferred) | -- | School User Number (INUSR#); resolved to a name |
| Created Date | SXFCDT | Numeric 8,0 (inferred) | -- | System date at add time |
| Created Time | SXFCTI | Numeric 6,0 (inferred) | -- | System time at add time |
| Updated By | SXFUID | Numeric 5,0 (inferred) | -- | School User Number (INUSR#); resolved to a name |
| Updated Date | SXFUDT | Numeric 8,0 (inferred) | -- | System date at save time (28 Jul 2016 change) |
| Updated Time | SXFUTI | Numeric 6,0 (inferred) | -- | System time at save time |

**Key design facts:**
- The record is addressed by Grade Number + Effective Date; one grade can hold several
  fee-rate records over time and multiple rate types.
- Add path: WRITE when the key is not found; change path: UPDATR when found.
- Delete path: only when the stored Effective Date is greater than the system date.
- Roll up/down: sequential READ/READP over SXMERF wrapping at file boundaries.

---

### 3.2 Exam Grade Master (SGMGRD)

**Purpose:** Register of exam grades. Read-only. Chained by the on-screen Exam Grade
Code to validate the grade and fill grade number, name, and description.

> **Gap:** the SGMGRD file source is not staged. The chain key is inferred to start
> with the grade code (the program chains the 8-character code, not the numeric number).
> Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | Unable to determine from source code | Character 8 (inferred) | Key part (inferred) | On-screen "Exam Grade Code" value; chain key |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Resolved numeric number (WXFGRN) |
| Grade Name | SXMGNM | Character 8 | -- | Shown on both screens |
| Grade Description | SXMGDS | Character 40 (inferred) | -- | Shown on both screens |
| Exam Number | SXMNUM | Numeric (inferred) | -- | Moved to a work field on the roll-key path; purpose beyond staging not provable |

---

### 3.3 Exam Grade Lookup View (SGMGRDL1)

**Purpose:** Declared as an input file in the staged source. No read or chain operation
on it is visible in the staged program body; its role is likely a leftover from an
earlier version. Unable to determine from source code.

---

### 3.4 School User Master (SCHUSR)

**Purpose:** Resolves Created By and Updated By user numbers to user names on the
detail screen. Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School User Number | Unable to determine from source code | Numeric 5,0 (inferred) | PK (inferred) | Chain key from audit fields |
| School User Name | SCHNAM | Character 25-30 | -- | Displayed as Create By / Update By |

---

### 3.5 Menu User Profile (MENUPRF)

**Purpose:** Maps the signed-on IBM i user profile to the internal user number stamped
on every save. Read-only, keyed by user profile. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | Chained from the job's user profile (QUSER) |
| User Number | MENUSR | Numeric 5,0 | -- | Stamped as Created By / Updated By; 0 when profile not found |
| Default Menu | MENDEF | Character 6 | -- | Not used by this module |

---

### 3.6 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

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
| R-001 | Examiner Fee Rate | Exam Grade Master | SXMERF -> SGMGRD | Many-to-one, read-only | Confirmed | Each fee rate references a Grade Number; the master supplies name and description and validates the grade code. |
| R-002 | Examiner Fee Rate | School User Master | SXMERF -> SCHUSR | Many-to-one (conditional), read-only | Confirmed | Created By and Updated By are resolved to user names on the detail screen. |
| R-003 | Menu User Profile | Examiner Fee Rate | MENUPRF -> SXMERF | One-to-many (audit source) | Confirmed | The signed-on profile's User Number is stamped into the audit fields on save. |
| R-004 | Examiner Fee Rate | System Control | SXMERF -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at program startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| 2-part composite key | A fee rate is addressed by Grade Number + Effective Date; one grade can hold several rate records over time. |
| Add vs change on one screen | Enter on SCRN1 requires an existing record (change); Cmd09 opens a blank Add form; save chains the key to decide UPDATE vs WRITE. |
| Clash protection is Add-mode only | The overlap/open-ended scan runs only when adding; editing dates does not re-run it. |
| Open-ended dates stored as zero | End Date 0 means open-ended; the clash check substitutes 99999999 so the record blocks overlaps indefinitely. |
| Delete guard | Cmd24 deletes only records whose stored Effective Date is after the system date. |
| Display dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DD/MM/YYYY for display; SGM525 validates typed dates. |
| Audit stamping | Created and Updated By = MENUPRF user number (0 when unknown); dates = system date (YYYYMMDD); times = system time. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Central file definition not staged | SXMERF source is absent; full layout and key definition cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| Grade master not staged | SGMGRD definition is absent; the chain key layout is inferred. | Name-resolution logic can be inferred but full layouts cannot |
| SGMGRDL1 declared but unused | No operation on the declared file is visible in the staged body. | Likely dead declaration; verify on the live system |
| No database-level referential integrity | R-001 to R-003 are application-enforced. | Data-integrity risk for direct database operations |
| Shared utility dependencies | DAT507, DAT508, SGM525, TBLF03, TBLF04, SGM580, SXM657, SXM508 are external programs. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Fee rates, grade masters, and reference files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SXM659 from staged source (Business View v2) |
| 2.0 | December 2026 | copy+adapt of S466 set (S-No 466 -> 493 metadata update) |

---

*End of SXM659 ERD -- Business View v2.0*
*SCHUSR, MENUPRF, and MENUCTL layouts confirmed from staged copies; SXMERF/SGMGRD partially inferred from SXM659.RPG usage (file sources not staged)*
*Document standard: Business View v2 | December 2026*
*Provenance: copy+adapt of the S466 doc set (SXM659); S-No metadata updated 466 -> 493.*

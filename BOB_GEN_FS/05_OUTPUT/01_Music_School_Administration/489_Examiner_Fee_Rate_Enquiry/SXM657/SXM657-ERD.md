# Examiner Fee Rate Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Examiner Fee Rate Enquiry (SXM657CL / SXM657)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMERF, SGMGRD, SGMGRDL1, SCHUSR, MENUCTL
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

Five database files are accessed by the SXM657 module. The central entity is the
**Examiner Fee Rate** (SXMERF). The other files are read-only reference masters used
for grade lookup, user-name resolution, and screen headers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examiner Fee Rate | SXMERF | Unable to determine from source code (not staged) | 2-part: Grade Number + Effective Date | Central -- browsed per grade via inner read; detail chained on the full key; read-only |
| Exam Grade Master | SGMGRD | Not staged | Grade Number | Grade Name and Grade Description; detail view chain target |
| Exam Grade Lookup View | SGMGRDL1 | Not staged | Grade Code (inferred) | Logical view over SGMGRD used for code-based lookup and positioned browsing |
| School User Master | SCHUSR | Staged in _SUBPROGRAMS | School User Number | Create/Update By name resolution on the detail screen |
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
        numeric GradeNumber PK
        string GradeName
        string GradeDescription
    }
    EXAM_GRADE_LOOKUP_VIEW {
        string GradeCode
        numeric GradeNumber
    }
    SCHOOL_USER_MASTER {
        numeric SchoolUserNumber PK
        string SchoolUserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_GRADE_LOOKUP_VIEW ||--|| EXAM_GRADE_MASTER : "view over grade master"
    EXAMINER_FEE_RATE }o--|| EXAM_GRADE_MASTER : "priced per exam grade"
    EXAMINER_FEE_RATE }o--o| SCHOOL_USER_MASTER : "created and updated by"
    SYSTEM_CONTROL ||--o{ EXAMINER_FEE_RATE : "screen header for"
```

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources. Only fields actually used by SXM657 are listed.

---

### 3.1 Examiner Fee Rate (SXMERF)

**Purpose:** The central data store. Each record holds one examiner fee rate for an
exam grade with a start (effective) date, an optional end date (0 = open-ended), a fee
amount, a fee type, and full create/update audit fields. Read-only in this module.

> **Gap:** the SXMERF physical file source is not staged. The fields below are those
> provable from SXM657.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXFGRN | Numeric 6,0 (inferred) | Key 1 (inferred from inner READE usage) | References Exam Grade Master |
| Effective Date | SXFEDT | Numeric 8,0 | Key 2 (inferred) | YYYYMMDD; the fee rate's start date |
| End Date | SXFNDT | Numeric 8,0 | -- | 0 = open-ended; treated as 99999999 when filtering |
| Fee Amount | SXFEEA | Numeric 7,2 (inferred) | -- | Displayed as $ amount (detail 7Y2, list 5Y2) |
| Fee Type | SXFTYP | Character (inferred) | -- | Validated against business table SXFTYP |
| Created By | SXFCID | Numeric (inferred) | -- | School User Number; resolved to a name |
| Created Date | SXFCDT | Numeric 8,0 (inferred) | -- | Shown on the detail screen |
| Created Time | SXFCTI | Numeric 6,0 (inferred) | -- | Shown on the detail screen |
| Updated By | SXFUID | Numeric (inferred) | -- | School User Number; resolved to a name |
| Updated Date | SXFUDT | Numeric 8,0 (inferred) | -- | Shown on the detail screen |
| Updated Time | SXFUTI | Numeric 6,0 (inferred) | -- | Shown on the detail screen |

**Key design facts:**
- Inner browse positions SXMERF by Grade Number (SETLL/READE per grade in the outer
  loop); the detail view chains on Grade Number + Effective Date.
- A grade can carry many fee-rate records (different effective dates); the same grade
  can carry multiple rate types.
- No deletes or writes are performed in this module.

---

### 3.2 Exam Grade Master (SGMGRD)

**Purpose:** Register of exam grades. Read-only. Chained by Grade Number in the detail
view to obtain the grade name and description.

> **Gap:** the SGMGRD file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | Unable to determine from source code | Numeric 6,0 (inferred) | PK (inferred) | Chain key; also the outer-list key |
| Grade Name | SXMGNM | Character 8 | -- | Shown in the list and detail |
| Grade Description | SXMGDS | Character (inferred) | -- | Shown in the list and detail |

---

### 3.3 Exam Grade Lookup View (SGMGRDL1)

**Purpose:** Logical file over SGMGRD. Used for two jobs: (1) CHAIN by the on-screen
Exam Grade code to resolve the numeric grade number for display and positioning; (2)
sequential READ as the outer loop of the list load (grade-number order).

> **Gap:** the SGMGRDL1 definition is not staged. Its lookup key (grade code) is
> inferred from the CHAIN-by-code usage; full layout: Unable to determine from source
> code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | Unable to determine from source code | Character | Key (inferred) | On-screen "Start from Exam Grade" value |
| Grade Number | Unable to determine from source code | Numeric 6,0 (inferred) | -- | Resolved numeric number (INCDE) |

---

### 3.4 School User Master (SCHUSR)

**Purpose:** Resolves Create By and Update By user numbers to user names on the detail
screen. Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School User Number | Unable to determine from source code | Numeric 5,0 (inferred) | PK (inferred) | Chain key from audit fields |
| School User Name | SCHNAM | Character 30 | -- | Displayed as Create By / Update By |

---

### 3.5 System Control (MENUCTL)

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
| R-001 | Examiner Fee Rate | Exam Grade Master | SXMERF -> SGMGRD | Many-to-one, read-only | Confirmed | Each fee rate references a Grade Number; the master supplies name and description. |
| R-002 | Exam Grade Lookup View | Exam Grade Master | SGMGRDL1 -> SGMGRD | One-to-one (logical view) | Confirmed (from usage) | SGMGRDL1 is used as a code-based lookup and positioned browse over the same grade data. |
| R-003 | Examiner Fee Rate | School User Master | SXMERF -> SCHUSR | Many-to-one (conditional), read-only | Confirmed | Create By and Update By are resolved to user names on the detail screen. |
| R-004 | Examiner Fee Rate | System Control | SXMERF -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at program startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| 2-part composite key | A fee rate is addressed by Grade Number + Effective Date; one grade can hold several rate records over time. |
| Read-only module | SXM657 never writes; the 'X' selection only returns values in memory to a calling program. |
| Nested browse | Outer loop reads grades sequentially (from the positioned start); inner SETLL/READE reads that grade's fee rates. |
| Open-ended dates stored as zero | End Date 0 means open-ended; the filter substitutes 99999999 so the record counts as effective indefinitely. |
| Display dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DD/MM/YYYY for display (change of 15/08/2019 per source header). |
| Grade-code lookup is best-effort | An unknown grade code resolves to number 0 and starts the list from the beginning without an error. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Central file definition not staged | SXMERF source is absent; full layout and key definition cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| Grade masters not staged | SGMGRD and SGMGRDL1 definitions are absent. | Name-resolution logic can be inferred but full layouts cannot |
| Maintenance-mode caller unknown | The 'M' selection-return mode has no identifiable caller in staging. | Integration path must be traced on the live system |
| No database-level referential integrity | R-001 to R-003 are application-enforced. | Data-integrity risk for direct database operations |
| Shared utility dependencies | DAT507, DAT508, TBLF04, and SGM580 are external shared programs. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Fee rates, grade masters, and reference files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SXM657 from staged source (Business View v2) |
| 2.1 | December 2026 | Copy+adapt of the S448 set; S-No metadata updated 448 -> 489 |

---

*End of SXM657 ERD -- Business View v2.0*
*SCHUSR and MENUCTL layouts confirmed from staged copies; SXMERF/SGMGRD/SGMGRDL1 partially inferred from SXM657.RPG usage (file sources not staged)*
*Document standard: Business View v2 | December 2026*

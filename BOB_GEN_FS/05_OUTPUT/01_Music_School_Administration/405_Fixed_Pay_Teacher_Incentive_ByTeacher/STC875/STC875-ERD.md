# Fixed Pay Teacher Incentive-ByTchr
## Entity Relationship Diagram (Business View)

> **Module:** Fixed Pay Teacher Incentive-ByTchr (STC875CL / STC875)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCFID (via logical STCFIDL2), STCMST, TBLSTR, SFCSTR, STCPRD, MENUCTL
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

Six database files are accessed by the STC875 module, all READ-ONLY. The central entity is
the **Fixed Pay Teacher Incentive Detail** record (STCFID, read forward from the teacher
number via the enquiry logical STCFIDL2). Each row joins the **Teacher Master** (header
name), one of two school sources (**School Table** or **School Cross-Reference**,
depending on the row's school id), and the **Payment Detail** (manual adjustments summed
into Payable-Paid).

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Incentive Detail Record | STCFID (logical STCFIDL2) | SCSRC | Teacher Number + Payment Month (+ Batch# / Seq#) | Central -- READE forward per teacher/month; never written |
| Teacher Master | STCMST | SCSRC | Teacher Number (STCNUM) | Header name resolution (via SST508 split) |
| School Table | TBLSTR | SCSRC | School Number (STFSTR) | Short name when the row's school id = 0 |
| School Cross-Reference | SFCSTR | SCSRC | School Id + School Number | Short name when the row carries a school id |
| Payment Detail | STCPRD | SCSRC | Batch# + Seq# | Manual ('M') adjustment amounts summed into Payable-Paid |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Incentive Detail with Teacher, School and Payment Detail Joins

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INCENTIVE_DETAIL_RECORD {
        numeric TeacherNumber PK
        numeric PaymentMonth PK
        numeric IncentiveMonth
        numeric SchoolId
        numeric SchoolNumber
        numeric BatchNumber
        numeric BatchSequence
        numeric SchoolPay
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleOrLastName
        string LastOrMaidenName
    }
    SCHOOL_TABLE {
        numeric SchoolNumber PK
        string SchoolShortName
    }
    SCHOOL_CROSS_REFERENCE {
        numeric SchoolId PK
        numeric SchoolNumber PK
        string SchoolShortName
    }
    PAYMENT_DETAIL {
        numeric BatchNumber PK
        numeric BatchSequence PK
        string PaymentCode
        numeric Amount
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    INCENTIVE_DETAIL_RECORD }o--|| TEACHER_MASTER : "belongs to"
    INCENTIVE_DETAIL_RECORD }o--o| SCHOOL_TABLE : "school id zero resolves via"
    INCENTIVE_DETAIL_RECORD }o--o| SCHOOL_CROSS_REFERENCE : "named school resolves via"
    INCENTIVE_DETAIL_RECORD }o--o{ PAYMENT_DETAIL : "sums manual lines"
    SYSTEM_CONTROL ||--o{ INCENTIVE_DETAIL_RECORD : "screen header for"
```

---

## 3. Entity Definitions

**IMPORTANT:** the STCFID, STCFIDL2, TBLSTR, SFCSTR and STCPRD physical file definitions
are NOT staged anywhere in 01_SOURCE_FILE. The field lists below are INFERRED from RPG
field names and usage in STC875.RPG. Migration must recover the authoritative layouts from
the live system. STCMST is confirmed from the staged layout at
01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf.

---

### 3.1 Incentive Detail Record (STCFID, via STCFIDL2)

**Purpose:** One row per teacher per incentive batch. Read-only: SETLL on (Teacher Number,
Payment Month) then READE forward while the teacher matches. Source: layout inferred from
STC875.RPG usage.

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Teacher Number | WTCNUM key part | Numeric 5,0 | Key 1 (inferred) | The browse filter |
| Payment Month | STFPYM | Numeric 6,0 (YYYYMM) | Key 2 (inferred) | The month being listed |
| Incentive Month | STFIYM | Numeric 6,0 (YYYYMM) | -- | Displayed |
| School Id | STFLID | Numeric 3,0 | -- | 0 -> school-table path; else cross-reference path |
| School Number | STFSTR | Numeric 3,0 | -- | School lookup key |
| Batch Number (birth-date ref) | STFBTH | Numeric | -- | Keys the payment detail chain |
| Batch Sequence (birth-date ref) | STFBSQ | Numeric | -- | Keys the payment detail chain |
| Fixed School Pay | STFSFP | Numeric (6,2 area) | -- | Displayed as School Pay |
| (Second pay figure) | STFSPA | Numeric (6,2 area) | -- | Displayed (Paid column area) |

**Key design facts:**
- The logical STCFIDL2 supports READE (read-equal) on the leading key parts -- the browse
  stops when the teacher number changes.
- School Pay is stored on the row; Payable-Paid is NOT -- it is computed from STCPRD.

---

### 3.2 Teacher Master (STCMST)

**Purpose:** Internal teacher register. Chained for the given teacher number to supply
the header display name (name parts passed to SST508).
Source: `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf` (only staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK | The typed/passed teacher number |
| First Name (Surname) | STFNAM | Character 12 | -- | Passed to SST508 |
| Middle or Last Name | STLNAM | Character 16 | -- | Passed to SST508 |
| Last or Maiden Name | STONAM | Character 16 | -- | Passed to SST508 |
| (Address, contact and audit fields) | STCAD1... | mixed | -- | Not used by STC875 |

---

### 3.3 School Table (TBLSTR)

**Purpose:** School register; supplies the short name when the incentive row's School Id
is 0. Chained on the row's School Number.
Source: layout inferred from STC875.RPG usage (not staged).

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| School Number | STFSTR | Numeric | PK | From the incentive row |
| School Short Name | STSHRT | Character | -- | Displayed in the School column |

---

### 3.4 School Cross-Reference (SFCSTR)

**Purpose:** School cross-reference; supplies the short name when the incentive row
carries a non-zero School Id. Chained on (School Id, School Number).
Source: layout inferred from STC875.RPG usage (not staged).

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| School Id | (key part 1) | Numeric 3,0 | Key 1 (inferred) | From the incentive row (STFLID) |
| School Number | (key part 2) | Numeric | Key 2 (inferred) | From the incentive row (STFSTR) |
| School Short Name | SFLOSN | Character | -- | Displayed in the School column |

---

### 3.5 Payment Detail (STCPRD)

**Purpose:** Payment adjustment detail lines. Chained on (Batch#, Seq#) for each incentive
row; lines with Payment Code 'M' are summed into Payable-Paid.
Source: layout inferred from STC875.RPG usage (not staged).

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Batch Number | STFBTH | Numeric | Key 1 (inferred) | From the incentive row |
| Batch Sequence | STFBSQ | Numeric | Key 2 (inferred) | From the incentive row |
| Payment Code | STPPCF | Character 1 | -- | 'M' = manual adjustment (only code summed) |
| Amount | STPAMT | Numeric (6,2 area) | -- | Added to the accumulator per 'M' line |

---

### 3.6 System Control (MENUCTL)

**Purpose:** Screen header and footer text.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Header row |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**. There are no database-level foreign
key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Incentive Detail Record | Teacher Master | STCFID -> STCMST | Many-to-one, read-only | Confirmed | The given teacher number chains the master for the header name (SST508 split). |
| R-002 | Incentive Detail Record | School Table | STCFID -> TBLSTR | Many-to-one, conditional | Confirmed | Used ONLY when the row's School Id = 0; chain on School Number. |
| R-003 | Incentive Detail Record | School Cross-Reference | STCFID -> SFCSTR | Many-to-one, conditional | Confirmed | Used ONLY when the row's School Id is not 0; chain on (School Id, School Number). |
| R-004 | Incentive Detail Record | Payment Detail | STCFID -> STCPRD | Many-to-one per row, read-only | Confirmed | Batch#/Seq# chains STCPRD; only 'M' lines summed into Payable-Paid. |
| R-005 | Incentive Detail Record | Incentive Detail Record | STCFID -> STCFID | Sequence window | Confirmed | The listing READEs forward while the teacher number matches (whole month in browse-all mode). |
| R-006 | Incentive Detail Record | System Control | STCFID -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | Every database file opened IF; no writes. |
| Dual school lookup | School Id = 0 -> TBLSTR; otherwise SFCSTR. Missing records degrade to a blank name. |
| Computed column | Payable-Paid is the live sum of 'M' payment detail lines per row. |
| Teacher sentinel | 99999 (and blank/zero) = "all teachers"; indicator 61 protects the teacher field when a specific teacher was passed. |
| Forward-only browse | STCFIDL2 is read with READE from the (teacher, month) position -- there is no random access within the month. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Five physical layouts not staged | STCFID/STCFIDL2, TBLSTR, SFCSTR, STCPRD -- all field names, types and keys inferred from RPG usage. | High migration risk -- recover the authoritative DDL from the live system. |
| Staged source truncated | STC875.RPG ends after error-table entry 03; later statements are not visible. | Documentation gap -- re-trace against the live member. |
| SST508 placeholder | The name-split program is a 3-line stub in staging (real source: BIBASSRC/SCSRC/SST508.RPG). | Header name behaviour not fully documented. |
| No database referential integrity | R-001 through R-004 are application-enforced. | Data integrity risk on direct database operations. |
| Shared utilities | DAT506, DAT507, DAT508, SGM525, SST508 are shared programs required at runtime. | Deployment dependency. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: incentive detail with teacher, dual school and payment-detail joins (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for STC875 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of STC875 ERD -- Business View v2.0*
*Physical field names for STCFID/STCFIDL2, TBLSTR, SFCSTR and STCPRD are INFERRED from STC875.RPG usage (no .pf staged); STCMST and MENUCTL confirmed from staged sources*
*Document standard: Business View v2 | December 2026*
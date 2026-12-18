# Fixed Pay Teacher Incentive Enq
## Entity Relationship Diagram (Business View)

> **Module:** Fixed Pay Teacher Incentive Enq (STC873CL / STC873)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCFID (via logical STCFIDL2), STCMST, STCPRD, MENUCTL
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

Four database files are accessed by the STC873 module, all READ-ONLY. The central entity
is the **Fixed Pay Teacher Incentive Detail** record (STCFID, accessed through the
enquiry logical STCFIDL2) -- one row per teacher per incentive batch. The module joins
each row to the **Teacher Master** for the display name and to the **Payment Detail** for
the manual adjustments summed into Payable-Paid.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Incentive Detail Record | STCFID (logical STCFIDL2) | SCSRC | Teacher Number + Payment Month (+ Incentive Month / Batch# / Seq#) | Central -- read sequentially per month; never written |
| Teacher Master | STCMST | SCSRC | Teacher Number (STCNUM) | Name resolution per row (via ARR004) |
| Payment Detail | STCPRD | SCSRC | Batch# + Seq# (STFBTH + STFBSQ) | Manual ('M') adjustment amounts summed into Payable-Paid |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Incentive Detail with Teacher and Payment Detail Joins

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INCENTIVE_DETAIL_RECORD {
        numeric TeacherNumber PK
        numeric PaymentMonth PK
        numeric IncentiveMonth
        numeric BatchNumber
        numeric BatchSequence
        numeric LAHoursFrom
        numeric LAHoursTo
        numeric FixedPay
        numeric CommissionPay
        numeric ComputedPay
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleOrLastName
        string LastOrMaidenName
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
    INCENTIVE_DETAIL_RECORD }o--o{ PAYMENT_DETAIL : "sums manual lines"
    SYSTEM_CONTROL ||--o{ INCENTIVE_DETAIL_RECORD : "screen header for"
```

---

## 3. Entity Definitions

**IMPORTANT:** the STCFID, STCFIDL2 and STCPRD physical file definitions are NOT staged
anywhere in 01_SOURCE_FILE. The field lists below are INFERRED from RPG field names and
usage in STC873.RPG. Migration must recover the authoritative layouts from the live system.
STCMST is confirmed from the staged layout at
01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf.

---

### 3.1 Incentive Detail Record (STCFID, via STCFIDL2)

**Purpose:** One row per teacher per incentive batch. Read-only: sequential read (via
STCFIDL2) for the month's listing; keyed chain on Batch# + Seq# for the payment detail
lookup. Source: layout inferred from STC873.RPG usage.

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STFTCH | Numeric 5,0 | Key 1 (inferred) | Chains STCMST |
| Payment Month | STFPYM | Numeric 6,0 (YYYYMM) | Key 2 (inferred) | The month this listing filters on |
| Incentive Month | STFIYM | Numeric 6,0 (YYYYMM) | -- | Displayed; passed to STC874/STC875 |
| Batch Number | STFBTH | Numeric | -- | With Seq# keys the payment detail chain |
| Batch Sequence | STFBSQ | Numeric | -- | With Batch# keys the payment detail chain |
| LA Hours From | STFLAH | Numeric (4,0 area) | -- | Band lower bound |
| LA Hrs To | STFTHR | Numeric (4,2 area) | -- | Band upper bound |
| Fixed Pay | STFFPA | Numeric (6,2 area) | -- | Fixed component |
| Commission Pay | STFCMA | Numeric (6,2 area) | -- | Commission component |
| Computed Pay | STFTPA | Numeric (6,2 area) | -- | Computed component |

**Key design facts:**
- The listing keys/positions on (Teacher Number, Payment Month) -- STCFIDL2 is positioned
  with SETLL on WTCNUM + WTFPYM.
- There is no stored "payable-paid" field; the column is computed from STCPRD.

---

### 3.2 Teacher Master (STCMST)

**Purpose:** Internal teacher register. Chained per listing row on Teacher Number to build
the display name (name parts passed to ARR004).
Source: `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf` (only staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK | Matches the Incentive Detail's teacher number |
| First Name (Surname) | STFNAM | Character 12 | -- | Passed to ARR004 |
| Middle or Last Name | STLNAM | Character 16 | -- | Passed to ARR004 |
| Last or Maiden Name | STONAM | Character 16 | -- | Passed to ARR004 |
| (Address, contact and audit fields) | STCAD1... | mixed | -- | Not used by STC873 |

---

### 3.3 Payment Detail (STCPRD)

**Purpose:** Payment adjustment detail lines. Chained on (Batch#, Batch#Seq) for each
incentive row; lines with Payment Code 'M' are summed into the row's Payable-Paid.
Source: layout inferred from STC873.RPG usage.

| Business Field Name | Physical Field | Type (inferred) | Key | Notes |
|---|---|---|---|---|
| Batch Number | STFBTH | Numeric | Key 1 (inferred) | From the incentive row |
| Batch Sequence | STFBSQ | Numeric | Key 2 (inferred) | From the incentive row |
| Payment Code | STPPCF | Character 1 | -- | 'M' = manual adjustment (the only code summed here) |
| Amount | STPAMT | Numeric (area per display edit 6,2) | -- | Added to the accumulator per 'M' line |

---

### 3.4 System Control (MENUCTL)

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
| R-001 | Incentive Detail Record | Teacher Master | STCFID -> STCMST | Many-to-one, read-only | Confirmed | Each row's Teacher Number chains the master; missing teacher leaves the name blank. |
| R-002 | Incentive Detail Record | Payment Detail | STCFID -> STCPRD | Many-to-one per row, read-only | Confirmed | The row's Batch#/Seq# chains STCPRD; only 'M' code lines are summed into Payable-Paid. |
| R-003 | Incentive Detail Record | Incentive Detail Record | STCFID -> STCFID | Sequence window | Confirmed | The listing reads every record for one payment month (repositioned by roll keys). |
| R-004 | Incentive Detail Record | System Control | STCFID -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text; read at startup. |
| R-005 | Incentive Detail Record | By-Teacher Enquiry (STC875) | row -> program parameters | n/a (hand-off) | Confirmed | Cmd02 passes 99999 + the current months; Sel 'I' passes teacher + months to STC874 (Not found). |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | Every database file is opened IF; this module never writes. |
| Computed column | Payable-Paid is not stored; it is the live sum of 'M' payment detail lines per row. |
| Month sentinel | 999999 (payment month) means "not supplied" -- the program then defaults to the highest month present in the file. |
| Hand-off sentinels | Cmd02 passes 99999 as "no teacher" to STC875 (browse-all mode). |
| Name assembly | Display names come from ARR004 (shared), not stored per row. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCFID / STCFIDL2 / STCPRD layouts not staged | No .pf source exists in 01_SOURCE_FILE. All field names, types and keys are inferred from RPG usage. | High migration risk -- recover the authoritative DDL from the live system. |
| Staged source truncated | STC873.RPG ends after the first error-table entry (and within the load logic); later statements are not visible. | Documentation gap -- re-trace against the live member. |
| STC874 not staged | The Sel 'I' hand-off target has no source; its relationships to STCFID-family files are undocumented. | Specification gap. |
| No database referential integrity | R-001/R-002 are application-enforced. | Data integrity risk on direct database operations. |
| Shared utilities | DAT506, DAT507, DAT508, SGM525, ARR004 are shared programs required at runtime. | Deployment dependency. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: incentive detail with teacher and payment-detail joins (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for STC873 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of STC873 ERD -- Business View v2.0*
*Physical field names for STCFID/STCPRD are INFERRED from STC873.RPG usage (no .pf staged); STCMST and MENUCTL confirmed from staged sources*
*Document standard: Business View v2 | December 2026*
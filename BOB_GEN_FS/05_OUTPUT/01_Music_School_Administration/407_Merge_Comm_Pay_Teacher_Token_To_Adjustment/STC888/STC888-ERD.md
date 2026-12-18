# Merge Comm Pay Tchr Token To Adj
## Entity Relationship Diagram (Business View)

> **Module:** Merge Comm Pay Tchr Token To Adj (STC888CL / STC888)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCPRH, STCPRD, STCTPH, STCTPD, MENUPRF, SGMTRD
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

The STC888 module merges token payment records into an adjustment batch. The central
entities are the **Adjustment Batch Header** (STCPRH) being merged into and the **Token
Payment Header/Detail** pair (STCTPH/STCTPD) being merged from. MENUPRF and SGMTRD are
read-only startup references.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Adjustment Batch Header | STCPRH | SCSRC | Batch Number + Store Number | The NEW batch receiving the merged token payments; validated for status, period, type, school access |
| Adjustment Detail | STCPRD | SCSRC | Batch + sequence (inferred) | Adjustment detail lines (used by search/view flows; merge writes happen in STC889) |
| Token Payment Header | STCTPH | SCSRC | School/Year/Month (inferred) | Proves a token payment run exists for the process month |
| Token Payment Detail | STCTPD | SCSRC | Batch/School/Sequence (inferred) | Scanned for the unprocessed summary line (school 0, sequence 0, non-zero amount) that identifies the merge target |
| Menu User Profile | MENUPRF | SCSRC | User (inferred) | Provides the internal user number (INUSR# = MENUSR) |
| Payroll Processing Day | SGMTRD | SCSRC | School/period key (inferred) | Provides PDAY for the process-month rollover |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Adjustment Batch and Token Payment Sources

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER {
        numeric BatchNumber PK
        numeric StoreNumber PK
        numeric PayrollMonth
        numeric BatchAmount
        string TransactionType
        string TransactionStatus
    }
    ADJUSTMENT_DETAIL {
        numeric BatchNumber FK
        numeric StoreNumber FK
        numeric Sequence
        numeric Amount
    }
    TOKEN_PAYMENT_HEADER {
        numeric SchoolNumber
        numeric Year
        numeric Month
    }
    TOKEN_PAYMENT_DETAIL {
        numeric SchoolNumber
        numeric Sequence
        numeric Amount
        numeric PayMonth
    }
    MENU_USER_PROFILE {
        numeric InternalUserNumber
        string MenuUser
    }
    PAYROLL_PROCESSING_DAY {
        numeric ProcessingDay
    }
    ADJUSTMENT_DETAIL }o--|| ADJUSTMENT_BATCH_HEADER : "detail lines of batch"
    TOKEN_PAYMENT_DETAIL }o--|| TOKEN_PAYMENT_HEADER : "detail lines of run"
    ADJUSTMENT_BATCH_HEADER ||--o{ TOKEN_PAYMENT_DETAIL : "merge target identified by"
    MENU_USER_PROFILE ||--o{ ADJUSTMENT_BATCH_HEADER : "user checks access to"
```

---

## 3. Entity Definitions

---

### 3.1 Adjustment Batch Header (STCPRH)

**Purpose:** Teacher Payroll Transaction Header -- one record per payroll/adjustment batch.
Chained on the entered Payroll Batch Number. Read-only in STC888 (the merge writes are
performed by STC889).
Source: `01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric 8,0 | PK part 1 | Unique batch identifier; matched against the screen batch number |
| Store Number | STRNUM | Numeric 3,0 | PK part 2 | School/store the batch belongs to |
| Payroll Month | STPMTH | Numeric 6,0 | -- | YYYYMM; must equal the derived process month |
| Batch Amount | STPBAM | Numeric 9,2 | -- | Not modified by this module |
| Transaction Type | STPTYP | Character 1 | -- | Must be '5' (Token Pay) for this merge |
| Transaction Status | STPSTS | Character 1 | -- | Must be 'N' (NEW) |
| Created Date/Time/By | STPCDT / STPCTI / STPCID | Mixed | -- | Audit fields, not read for validation |
| Approved Date/Time/By | STPADT / STPATI / STPAID | Mixed | -- | Audit fields |
| Processed Date/Time/By | STPPDT / STPPTI / STPPID | Mixed | -- | Audit fields |

---

### 3.2 Adjustment Detail (STCPRD)

**Purpose:** Detail lines of the adjustment batch. Used by the batch search/view flows; the
merge writes performed by STC889 target this file. File definition staged. Full layout: see
`01_SOURCE_FILE\_SUBPROGRAMS\STCPRD.pf`.

---

### 3.3 Token Payment Header (STCTPH)

**Purpose:** Header of a token payment run for a school/year/month. Chained to verify the
run exists for the Token Process Month.

> **Gap:** the STCTPH file definition is not staged. Fields below are provable from
> STC888.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School / Year / Month | (chain key) | Numeric | Key (inferred) | Identifies the token payment run for the process month |

---

### 3.4 Token Payment Detail (STCTPD)

**Purpose:** Detail lines of the token payment run. Scanned for the summary line: school
number zero (STDBTH), sequence zero (STDBSQ) and non-zero amount (STDETA). The found line's
school/year/month become the merge target (SYM/EYM).

> **Gap:** the STCTPD file definition is not staged. Fields below are provable from
> STC888.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| School Number | STDBTH | Numeric | Summary line has value zero |
| Sequence | STDBSQ | Numeric | Summary line has value zero |
| Amount | STDETA | Numeric | Must be non-zero on the summary line |
| School / Year / Month | (record fields) | Numeric | Read into SYM/EYM as the merge target |

---

### 3.5 Menu User Profile (MENUPRF)

**Purpose:** Provides the internal user number for access checks. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged copy). Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Menu User | MENUSR | Character | Chained for the current user; copied to INUSR# |

---

### 3.6 Payroll Processing Day (SGMTRD)

**Purpose:** Teacher Payroll Processing Day reference. Provides PDAY (day of month) for the
process-month rollover. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf` (staged copy).
Read-only. Missing record -> ERR,9.

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**. There are no database-level foreign key
constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Adjustment Detail | Adjustment Batch Header | STCPRD -> STCPRH | Many-to-one | Inferred | Detail lines belong to a header batch (key Batch Number + Store Number). |
| R-002 | Token Payment Detail | Token Payment Header | STCTPD -> STCTPH | Many-to-one | Inferred | Detail lines belong to the run header for the school/year/month. |
| R-003 | Adjustment Batch Header | Token Payment Detail | STCPRH -> STCTPD | n/a (merge target) | Confirmed | The batch's period and the token summary line's school/year/month identify what is merged; the merge itself is executed by STC889. |
| R-004 | Menu User Profile | Adjustment Batch Header | MENUPRF -> STCPRH (via SGM527) | n/a (access check) | Confirmed | The resolved user number is checked against the batch's school via SGM527. |
| R-005 | Payroll Processing Day | Process Month Decision | SGMTRD -> PYYMM | n/a (startup decision) | Confirmed | PDAY drives the current/next month decision shown on SCRN1. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Process-month rollover | PYYMM = current month; when today's day >= PDAY, the next month is used (+88 normalisation trick). |
| Status guard | Only 'N' (NEW) batches can be merged; approved/processed batches are blocked with ERR,2. |
| Period guard | The batch month must equal PYYMM exactly; historical merges are not possible from this screen. |
| Summary-line detection | The merge target is identified by the token detail summary line (school 0, sequence 0, non-zero amount). |
| Parameters | WGRP='YMS' and WPYT='C' are passed through to STC889; the shared RPG branches validation on these values. |
| Read-only in STC888 | STC888 performs no file writes; all writes happen inside STC889 (not staged). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCTPH / STCTPD definitions not staged | Full layouts, key definitions and field names for the token payment files cannot be confirmed. | Migration risk -- recover from live system |
| STC889 not staged | The merge semantics (what is written to STCPRD/STCPRH) are undocumented. | Re-implementation risk |
| No database-level referential integrity | R-001 to R-003 are application-enforced. | Data integrity risk on direct database operations |
| Menu profile dependency | User identity comes from MENUPRF; migration must keep menu profile data in step with user accounts. | Access-check correctness |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Adjustment batch and token payment sources (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for STC888 (S407) from staged source |

---

*End of STC888 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: STCPRH.pf, STCPRD.pf, MENUPRF.pf, SGMTRD.pf*
*STCTPH/STCTPD layouts inferred from STC888.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*
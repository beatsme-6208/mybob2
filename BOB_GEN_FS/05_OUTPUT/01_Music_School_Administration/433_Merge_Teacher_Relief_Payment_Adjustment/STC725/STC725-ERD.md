# Merge Teacher Relief Payment Adjustment
## Entity Relationship Diagram (Business View)

> **Module:** Merge Teacher Relief Payment Adjustment (STC725CL / STC725)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCPRH, SGMTRD, SCHUAL, MENUCTL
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

The central entity is the **Payroll Transaction Header** (STCPRH) -- the teacher
payroll adjustment batch that receives the merge. The processing-dates file determines
the target period; the user access file gates authority. All access is read-only in
this module; the merge writes are performed by STC726 (not staged).

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Payroll Transaction Header | STCPRH | SCSRC | Batch Number (STPNUM) | Validate existence, status 'N', period, type '1' |
| Payroll Processing Dates | SGMTRD | SCSRC | Processing Yr/Mth (SGMYMN) | Processing day -> target period computation |
| User Access Level | SCHUAL | SCSRC | User Number + Store Number | Authority check (ERR 08) |
| System Control | MENUCTL | CTLSRC | (chained at start-up) | Screen header/footer text |
| Payroll Adjustment Detail | (via STC726) | -- | Batch Number | Not staged -- merge target context only |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Batch Validation for Merge

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PAYROLL_TRANSACTION_HEADER {
        numeric BatchNumber PK
        numeric StoreNumber
        numeric PayrollMonth
        decimal BatchAmount
        string TransactionType
        string TransactionStatus
        numeric CreatedDate
        numeric ApprovedDate
        numeric ProcessedDate
    }
    PAYROLL_PROCESSING_DATES {
        numeric ProcessingYearMonth PK
        numeric PayrollProcessingDay
        numeric RoyaltyProcessingDay
    }
    USER_ACCESS_LEVEL {
        numeric UserNumber PK
        numeric StoreNumber PK
        numeric AccessLevel
        string DefaultFlag
    }
    SYSTEM_CONTROL {
        string ScreenTitle
        string ControlText
    }
    RELIEF_PAYMENT_MERGE {
        numeric BatchNumber FK
        numeric UserNumber
        numeric PayrollPeriod
    }
    PAYROLL_TRANSACTION_HEADER ||--o{ RELIEF_PAYMENT_MERGE : "receives merge into"
    PAYROLL_PROCESSING_DATES ||--o{ PAYROLL_TRANSACTION_HEADER : "period defined by"
    USER_ACCESS_LEVEL ||--o{ PAYROLL_TRANSACTION_HEADER : "authorises access to"
    SYSTEM_CONTROL ||--o{ PAYROLL_TRANSACTION_HEADER : "screen control text for"
```

> **Rendering note:** RELIEF_PAYMENT_MERGE is a logical context entity for the merge
> performed by STC726 (not staged); its attributes are the values STC725 passes
> (batch number, user number, target period).

---

## 3. Entity Definitions

---

### 3.1 Payroll Transaction Header (STCPRH)

**Purpose:** Teacher payroll transaction/batch header. The merge targets a batch header
with status 'N' (NEW adjustment), type '1' (class relief -- inferred from error 10
wording), and payroll month equal to the target period. Definition staged in
01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf.

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| Batch Number | STPNUM | Numeric 8,0 | Key; the Payroll Batch Number entered/searched/created |
| Store Number | STRNUM | Numeric 3,0 | School the batch belongs to |
| Payroll Month | STPMTH | Numeric 6,0 | YYYYMM of the payroll period |
| Batch Amount | STPBAM | Decimal 9,2 | Teacher payroll batch amount |
| Transaction Type | STPTYP | Character 1 | '1' required for merge (class relief -- inferred) |
| Transaction Status | STPSTS | Character 1 | 'N' = NEW adjustment batch required |
| Created Date/Time/By | STPCDT / STPCTI / STPCID | -- | Creation audit |
| Approved Date/Time/By | STPADT / STPATI / STPAID | -- | Approval audit |
| Processed Date/Time/By | STPPDT / STPPTI / STPPID | -- | Processing audit |

---

### 3.2 Payroll Processing Dates (SGMTRD)

**Purpose:** Per-month payroll/royalty processing day definitions. Definition staged in
01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf.

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| Processing Yr/Mth | SGMYMN | Numeric 6,0 | Key; YYYYMM |
| Payroll Processing Day | SGMPRD | Numeric 2,0 | Day of month payroll is processed |
| Royalty Processing Day | SGMRYD | Numeric 2,0 | Day of month royalty is processed |
| Description | SGMDSC | Character 60 | Period description |
| Creation/Update audit | SGMCDT... / SGMUDT... | -- | Audit fields |

---

### 3.3 User Access Level (SCHUAL)

**Purpose:** Per user + store access level control. Definition staged in
01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf.

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | Key part 1 |
| Store Number | STRNUM | Numeric 3,0 | Key part 2 |
| User Access Level | SCHALN | Numeric 1,0 | Access level |
| Default Flag | SCHDFS | Character 1 | Default access flag |

---

### 3.4 System Control (MENUCTL)

| Field | Physical Field | Business meaning |
|---|---|---|
| Control (header) | CTLCTR | Screen header/control line |
| Control (footer) | CTLSCR | Screen footer line |

Complete layout: Unable to determine from source code.

---

## 4. Relationship Descriptions

| # | Relationship | Files | Cardinality | Evidence |
|---|---|---|---|---|
| R-001 | Processing period -> Batch | SGMTRD -> STCPRH | One-to-many | Batch month must equal the computed target period |
| R-002 | User access -> Batch | SCHUAL -> STCPRH | Filter | Chain by user + school before merge |
| R-003 | Batch -> relief payment merge | STCPRH -> (STC726 files, not staged) | One-to-many (future state) | STC725 passes batch number, user, period to STC726 |
| R-004 | System control -> screen | MENUCTL -> STC725FM | Reference | CHAIN MENUCTL; REFFLD on display file |

---

## 5. Key Design Notes

- The target period is derived, not entered: current YYYYMM, rolled to the next month
  once today reaches the processing day (month 13 handled by adding 88 to the YYYYMM
  numeric, which rolls the year).
- STC725 is a validator + dispatcher: five read chains (SGMTRD, STCPRH, SCHUAL,
  MENUCTL) and two delegated programs (STC543 create, STC726 merge).
- Batch eligibility is a conjunction of four stored attributes: status 'N', month =
  target, type '1', and a SCHUAL record for the user.

---

## 6. Known Gaps and Migration Notes

- STC726 (merge) is not staged; the detail entities it reads/writes are unknown.
- STC543/STC544 are staged in _SUBPROGRAMS; their batch creation/search behaviour is
  documented in their own module folders (STC543/STC544 are teacher adjustment
  maintenance/search programs).
- STCPRH, SGMTRD, SCHUAL definitions are staged in _SUBPROGRAMS and migratable.

---

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | To be rendered separately (mermaid source in BR Wiki section 5) |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | To be rendered separately (mermaid source in FS section 20) |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | To be rendered separately (mermaid source in FS section 19) |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | To be rendered separately (mermaid source above and in FS section 12) |

---

## Version History

| Version | Date | Author | Change |
|---|---|---|---|
| 2.0 | December 2026 | Reverse-engineering batch S401-S450 | Initial Business View v2 ERD from staged sources (STC725.RPG, STC725CL.CLP, STC725FM.DSPF) |
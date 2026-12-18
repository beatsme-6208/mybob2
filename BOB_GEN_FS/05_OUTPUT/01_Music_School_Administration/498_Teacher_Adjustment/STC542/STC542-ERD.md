# Teacher Adjustment
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Adjustment (STC542CL / STC542)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCPRH, STCPRD, MENUCTL, SCHUSR, SCHUALL1 (over SCHUAL), SCHPAL, TBLSTR, TBLFLD, SGMTRD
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

The STC542 module maintains Teacher Adjustment batches. The central entities are the
**Adjustment Batch Header** (STCPRH) and its **Adjustment Detail** lines (STCPRD). The
remaining files are read-only reference data: school master, user master, access authority,
program access level, field descriptions, screen text, and the payroll processing day.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Adjustment Batch Header | STCPRH | SCSRC | Batch Number + Store Number | The batch being searched, viewed, amended, approved |
| Adjustment Detail | STCPRD | SCSRC | Batch + sequence (inferred) | Detail lines; totalled for the header display; amended via STC545/STC861 |
| School Master | TBLSTR | SCSRC | Store Number | School name for the batch's store |
| School User | SCHUSR | SCSRC | User Number | Names for created/approved/processed user IDs |
| User School Access | SCHUALL1 (logical over SCHUAL) | SCSRC | User Number + Access Flag | User access level for the access checks |
| Program Access Level | SCHPAL | SCSRC | Program Name | Ordinary (SCHPCL) and special (SCHPSL) levels for 'STC542' |
| Field Description | TBLFLD | MMSRC | Field/table key | Status descriptions (STPSTS, ASTS) |
| System Control | MENUCTL | CTLSRC | (key 1) | Screen header/footer text |
| Payroll Processing Day | SGMTRD | SCSRC | School/period key (inferred) | PDAY for the payment-month rollover |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Adjustment Batch and Reference Data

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
        numeric CreatedBy
        numeric ApprovedBy
        numeric ProcessedBy
    }
    ADJUSTMENT_DETAIL {
        numeric BatchNumber FK
        numeric StoreNumber FK
        numeric Sequence
        numeric Amount
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string SchoolName
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        string AccessFlag PK
        numeric AccessLevel
    }
    PROGRAM_ACCESS_LEVEL {
        string ProgramName PK
        numeric OrdinaryLevel
        numeric SpecialLevel
    }
    FIELD_DESCRIPTION {
        string FieldName PK
        string StatusValue PK
        string StatusDescription
    }
    PAYROLL_PROCESSING_DAY {
        numeric ProcessingDay
    }
    ADJUSTMENT_DETAIL }o--|| ADJUSTMENT_BATCH_HEADER : "detail lines of batch"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_MASTER : "batch belongs to school"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_USER : "created by user"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_USER : "approved by user"
    USER_SCHOOL_ACCESS ||--o{ ADJUSTMENT_BATCH_HEADER : "user access level gates"
    PROGRAM_ACCESS_LEVEL ||--o{ ADJUSTMENT_BATCH_HEADER : "approve authority gates"
    FIELD_DESCRIPTION ||--o{ ADJUSTMENT_BATCH_HEADER : "status description for"
```

---

## 3. Entity Definitions

---

### 3.1 Adjustment Batch Header (STCPRH)

**Purpose:** Teacher Payroll Transaction Header -- one record per payroll/adjustment batch.
Chained on the entered Adjustment Batch#; read for display and for the access/approval
decisions. Read-only in STC542 (amend/approve writes happen in STC545/STC861 and the
approve flow).
Source: `01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric 8,0 | PK part 1 | Matched against the screen batch number |
| Store Number | STRNUM | Numeric 3,0 | PK part 2 | School of the batch; 150 routes ADDREC to STC861 |
| Payroll Month | STPMTH | Numeric 6,0 | -- | Compared with PYYMM/WYYMM for maintain and approve guards |
| Batch Amount | STPBAM | Numeric 9,2 | -- | Header amount |
| Transaction Type | STPTYP | Character 1 | -- | '1'-'7'; resolved to a description (BR-011); types 1/3/4/5/6/7 block amend |
| Transaction Status | STPSTS | Character 1 | -- | Status resolved via TBLFLD |
| Created Date/Time/By | STPCDT / STPCTI / STPCID | Mixed | -- | STPCID resolved to a name via SCHUSR |
| Approved Date/Time/By | STPADT / STPATI / STPAID | Mixed | -- | STPAID resolved via SCHUSR |
| Processed Date/Time/By | STPPDT / STPPTI / STPPID | Mixed | -- | STPPID resolved via SCHUSR; STPPDT conversion anomaly flagged |

---

### 3.2 Adjustment Detail (STCPRD)

**Purpose:** Detail lines of the batch. STC542 scans the detail for the header total
(sum of STPAMT; last sequence TOTNUM) and passes the batch to STC545/STC861 for amendment.
Definition staged (`01_SOURCE_FILE\_SUBPROGRAMS\STCPRD.pf`). Fields used by STC542:

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Amount | STPAMT | Numeric | Accumulated into WRKAMT in the detail total loop |
| Sequence | STPSEQ | Numeric | Last value kept as TOTNUM |

Full record layout: see the staged STCPRD.pf.

---

### 3.3 School Master (TBLSTR)

**Purpose:** School name for the batch's store number. Definition staged
(`01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`). Chained by store number; full layout in the
staged definition.

---

### 3.4 School User (SCHUSR)

**Purpose:** Resolves the created/approved/processed user numbers (STPCID/STPAID/STPPID) to
user names for the SCRN2 display. Definition staged
(`01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`). Chained by user number.

---

### 3.5 User School Access (SCHUALL1 over SCHUAL)

**Purpose:** The user's access level for the access checks. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf` (staged copy): UNIQUE logical, PFILE (SCHUAL),
keys SCHNUM (User Number), SCHDFS (Access Flag, DESCEND), STRNUM (Store Number). Chained
with (user number, flag 'Y'); the access level (SCHALN) defaults to zero when no record.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | Key 1 | Chained with INNUMB |
| Access Flag | SCHDFS | Character 1 | Key 2 (DESCEND) | Chained with 'Y' |
| Access Level | SCHALN | Numeric | -- | Compared with SCHPCL / SCHPSL |

---

### 3.6 Program Access Level (SCHPAL)

**Purpose:** Program Access Level Control for 'STC542'. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SCHPAL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Program Name | SCHPGM | Character 8 | PK | Chained with 'STC542' |
| Program Access Level | SCHPCL | Numeric 1,0 | -- | Ordinary level; below it -> ERR,8 |
| Special Access Level | SCHPSL | Numeric 1,0 | -- | At/above it -> APPFLG='A' (approve authority) |

---

### 3.7 Field Description (TBLFLD)

**Purpose:** Generic field/status description table. Used to resolve the batch status
description (lookup fields STPSTS and ASTS). Source:
`01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf` (staged copy).

---

### 3.8 System Control (MENUCTL)

**Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Definition staged
(`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`). Read-only.

---

### 3.9 Payroll Processing Day (SGMTRD)

**Purpose:** Teacher Payroll Processing Day (PDAY) for the payment-month/approval-window
rollover. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf` (staged copy). Missing record ->
ERR,10 at startup.

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**. There are no database-level foreign key
constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Adjustment Detail | Adjustment Batch Header | STCPRD -> STCPRH | Many-to-one | Inferred | Detail lines belong to a header batch (Batch Number + Store Number) |
| R-002 | Adjustment Batch Header | School Master | STCPRH -> TBLSTR | Many-to-one | Confirmed | The batch's store number is resolved to a school name |
| R-003 | Adjustment Batch Header | School User | STCPRH -> SCHUSR | Many-to-one (x3) | Confirmed | Created/Approved/Processed user IDs resolved to names |
| R-004 | User School Access | Adjustment Batch Header | SCHUALL1 -> (CHKACC) | n/a (access gate) | Confirmed | The user's access level gates batch access (ERR,8) and sets approve authority (APPFLG='A') |
| R-005 | Program Access Level | Adjustment Batch Header | SCHPAL -> (CHKACC) | n/a (access gate) | Confirmed | SCHPCL/SCHPSL for 'STC542' drive ERR,8/ERR,9 and APPFLG |
| R-006 | Field Description | Adjustment Batch Header | TBLFLD -> (display) | n/a (description) | Confirmed | Status descriptions for STPSTS/ASTS |
| R-007 | Payroll Processing Day | Month Decisions | SGMTRD -> PYYMM/WYYMM | n/a (startup decision) | Confirmed | PDAY drives the current/next month decisions |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Two screens, one batch | SCRN1 is the batch entry (search/add/print); SCRN2 is the loaded batch (maintain/approve/view). |
| CHKACC on every lookup | Existence, SGM527 school access, and SCHPAL level checks run after every batch acquisition. |
| Type-driven amend rules | ALLOWA='N' for types 1/3/4/5/6/7; only type 2 (Adjustment) allows amendment. |
| Store 150 special case | ADDREC routes store 150 (EDU) to STC861; all other stores to STC545; same 11 parameters. |
| Approval window | Approve/maintain are period-bound via PYYMM/WYYMM (processing-day rollover). |
| Read-only header access | STC542 never writes STCPRH/STCPRD directly; writes happen in STC545/STC861 and the approve flow. |
| Commented control flow | ERR,14 (view guard) and the ERR,15 GOTO (approval period guard) are commented out; the old KI block and an F*PTIONS declaration are also commented. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Commented-out guards | The ERR,15 approval-period GOTO and ERR,14 view-type guard are commented in the staged source; effective behaviour falls through. | Approval/view behaviour needs production verification |
| STPPDT conversion anomaly | The DAT507 call for STPPDT passes DMY/YMD reversed relative to other conversions. | Processed-date display may be wrong |
| Full STCPRD layout | The staged definition is authoritative but its full field list is not reproduced here; see the staged PF. | Reference the staged file |
| No database-level referential integrity | R-001 to R-003 are application-enforced. | Data integrity risk on direct database operations |
| SCHUAL underlying layout | SCHUALL1 is a logical; the physical SCHUAL layout is not staged here. | Recover from live system if needed |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Adjustment batch and reference data (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for STC542 (S410) from staged source |
| 2.1 | December 2026 | S498 set: copy+adapt of S410 set; S-No metadata updated to S498 (Teacher Adjustment) |

---

*End of STC542 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: STCPRH.pf, SCHPAL.pf, SCHUALL1.lf, MENUCTL.pf, SGMTRD.pf; STC542.rpg usage for STCPRD/TBLSTR/SCHUSR/TBLFLD*
*Document standard: Business View v2 | December 2026*
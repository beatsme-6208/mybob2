# Teacher Adjustment
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Adjustment (STC542CL / STC542)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCPRH, STCPRD, SGMTRD, SCHUSR, SCHUALL1, SCHPAL, TBLSTR, TBLFLD, MENUCTL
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

Nine database files are accessed by the STC542 module. The central entities are the
**Teacher Payroll Transaction Header** (STCPRH) and its **Teacher Payroll Transaction
Detail** (STCPRD). The remaining files are read-only reference data used for the payroll
date window, authority checks, and name/code resolution.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Adjustment Batch Header | STCPRH | SCSRC | Batch Number (STPNUM) | Central -- read by chain for the header screen, existence and authority checks; writes delegated to STC545/STC861 |
| Adjustment Batch Detail | STCPRD | SCSRC | Batch Number + Sequence (STPNUM, STPSEQ) | Read sequentially to total the batch amount and count |
| Payroll Processing Dates | SGMTRD | SCSRC | Year/Month (SGMYMN) | Supplies the payroll processing day that drives the approval-month rollover |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves created / approved / processed user numbers to names |
| User-School Access | SCHUALL1 (logical over SCHUAL) | SCSRC | User Number + Access Flag + Store Number | Supplies the user's access level for the batch's school |
| Program Access Level Control | SCHPAL | SCSRC | Program Name (SCHPGM) | Record 'STC542': required program access level and special (approval) access level |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store Number (STRNUM) | School short name on the header screen |
| Table Fields | TBLFLD | MMSRC | Field Name + Field Value (TBLNAM, TBLVAL) | Status code description ('STPSTS' + status -> description) |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Adjustment Batch and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER {
        numeric BatchNumber PK
        numeric StoreNumber FK
        numeric PaymentYearMonth
        numeric BatchAmount
        string TransactionType
        string TransactionStatus
        numeric CreatedBy
        numeric CreatedDate
        numeric ApprovedBy
        numeric ApprovedDate
        numeric ProcessedBy
        numeric ProcessedDate
    }
    ADJUSTMENT_BATCH_DETAIL {
        numeric BatchNumber FK
        numeric SequenceNumber PK
        numeric TeacherNumber FK
        numeric AdjustmentCode
        numeric TransactionAmount
        string RecordStatus
        string ProcessFlag
    }
    PAYROLL_PROCESSING_DATES {
        numeric YearMonth PK
        numeric PayrollProcessingDay
        numeric RoyaltyProcessingDay
    }
    SCHOOL_USER_MASTER {
        numeric UserNumber PK
        string UserName
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        string AccessFlag
        numeric StoreNumber PK
        numeric AccessLevel
    }
    PROGRAM_ACCESS_LEVEL {
        string ProgramName PK
        numeric ProgramAccessLevel
        numeric SpecialAccessLevel
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
        string ShortName
    }
    TABLE_FIELDS {
        string FieldName PK
        string FieldValue PK
        string Description
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    ADJUSTMENT_BATCH_HEADER ||--o{ ADJUSTMENT_BATCH_DETAIL : "groups"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_MASTER : "paid at school"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_USER_MASTER : "created by"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_USER_MASTER : "approved by"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_USER_MASTER : "processed by"
    ADJUSTMENT_BATCH_DETAIL }o--|| SCHOOL_USER_MASTER : "line teacher reference"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_USER_MASTER : "granted to user"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_MASTER : "for school"
    PROGRAM_ACCESS_LEVEL ||--o{ USER_SCHOOL_ACCESS : "level threshold checked against"
    PAYROLL_PROCESSING_DATES ||--o{ ADJUSTMENT_BATCH_HEADER : "month window for"
    TABLE_FIELDS ||--o{ ADJUSTMENT_BATCH_HEADER : "status description for"
    SYSTEM_CONTROL ||--o{ ADJUSTMENT_BATCH_HEADER : "screen header for"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name, data type, key
designation, and a note. All layouts below are confirmed from the staged physical file
sources.

---

### 3.1 Adjustment Batch Header (STCPRH)

**Purpose:** One record per teacher payroll transaction batch. Read by STC542; all writes
happen inside STC543/STC545/STC861.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric 8,0 | PK | The Adjustment Batch# on the screens |
| Store Number | STRNUM | Numeric 3,0 | -- | The batch's school; checked against user access |
| Payment Year/Month | STPMTH | Numeric 6,0 | -- | YYYYMM; drives the past-period and rollover checks |
| Batch Amount | STPBAM | Numeric 9,2 | -- | Stored batch amount (screen total is recomputed from detail) |
| Payroll Transaction Type | STPTYP | Character 1 | -- | 1=Class Relief, 2=Adjustment, 3=Examiner Fee, 4=Teacher Incentive, 5=Token Payment, 6=Student Leave Relief, 7=Teacher Exam Grade Incentive |
| Transaction Status | STPSTS | Character 1 | -- | 'N' = open for maintenance in this module; any other value sets the "approval given" condition |
| Created Date | STPCDT | Numeric 8,0 | -- | YYYYMMDD; displayed as DD/MM/YYYY |
| Created Time | STPCTI | Numeric 6,0 | -- | HHMMSS |
| Created By | STPCID | Numeric 5,0 | -- | School User number; name resolved from SCHUSR |
| Approved Date | STPADT | Numeric 8,0 | -- | YYYYMMDD |
| Approved Time | STPATI | Numeric 6,0 | -- | HHMMSS |
| Approved By | STPAID | Numeric 5,0 | -- | School User number |
| Processed Date | STPPDT | Numeric 8,0 | -- | Date the batch was processed into payroll |
| Processed Time | STPPTI | Numeric 6,0 | -- | HHMMSS |
| Processed By | STPPID | Numeric 5,0 | -- | School User number |

**Key design facts:**
- Single-part key on Batch Number (file defined UNIQUE, K STPNUM).
- The screen's batch total and count are NOT read from this header; they are recomputed
  from the detail file on every header display.

---

### 3.2 Adjustment Batch Detail (STCPRD)

**Purpose:** Detail lines of a batch, one per teacher adjustment. Read sequentially by
this module for totals.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\STCPRD.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric 8,0 | Key 1 | References the batch header |
| Sequence Number | STPSEQ | Numeric 3,0 | Key 2 | Last sequence read becomes the displayed "Total No Of Adjustment" |
| Teacher Number | STCNUM | Numeric 5,0 | -- | Links the line to the Teacher Master (not read by STC542) |
| Teacher Adjustment Base | STPBSE | Numeric 3,0 | -- | Not used by STC542 |
| Adjustment Code | STPAJC | Character 2 | -- | Not used by STC542 |
| Transaction Amount | STPAMT | Numeric 9,2 | -- | Accumulated into the batch total |
| Record Status | STPAPP | Character 1 | -- | Not used by STC542 |
| Process Flag | STPPCF | Character 1 | -- | Not used by STC542 (used by sibling enquiry modules) |

---

### 3.3 Payroll Processing Dates (SGMTRD)

**Purpose:** Per year/month, the payroll and royalty processing days. Read at startup for
the current month.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Processing Year/Month | SGMYMN | Numeric 6,0 | PK | Chained on the current system YYYYMM |
| Payroll Processing Day | SGMPRD | Numeric 2,0 | -- | Day of month from which the approval month rolls over |
| Royalty Processing Day | SGMRYD | Numeric 2,0 | -- | Not used by STC542 |
| Description | SGMDSC | Character 60 | -- | Not used by STC542 |
| Creation / Update audit fields | SGMCDT, SGMCTI, SGMCID, SGMUDT, SGMUTI, SGMUID | mixed | -- | Not used by STC542 |

---

### 3.4 School User Master (SCHUSR)

**Purpose:** Internal user register. Read three times per header display (created /
approved / processed user numbers).
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Matches the audit "By" fields |
| User Name | SCHNAM | Character 30 | -- | Shown as Created By / Approved By / Processed By names |
| (Password and audit fields) | SCHPAS, SCHCDT... | mixed | -- | Not used by STC542 |

---

### 3.5 User-School Access (SCHUALL1)

**Purpose:** Logical file over SCHUAL giving per-user, per-school access. Chained with the
access flag set to 'Y' to obtain the user's access level for the batch's school.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | Key 1 | The signed-on user |
| Access Flag | SCHDFS | Character (descend key) | Key 2 | STC542 chains with 'Y' |
| Store Number | STRNUM | Numeric 3,0 | Key 3 | The batch's school |
| Access Level | (field on SCHUAL) | Numeric | -- | Compared with SCHPAL levels; SCHUAL base file source not staged |

---

### 3.6 Program Access Level Control (SCHPAL)

**Purpose:** Per-program authority thresholds. STC542 chains the record for program name
'STC542'.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHPAL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Program Name | SCHPGM | Character 8 | PK | 'STC542' |
| Program Access Level | SCHPCL | Numeric 1,0 | -- | User level must be >= this to access the school's adjustment records |
| Special Access Level | SCHPSL | Numeric 1,0 | -- | User level must be >= this to hold the approval flag |
| Audit fields | SCPCDT, SCPCTI, SCPCID, SCPUDT, SCPUTI, SCPUID | mixed | -- | Not used by STC542 |

---

### 3.7 School Master (TBLSTR)

**Purpose:** JDA Store Table -- register of schools/stores. Read to show the school short
name on the header screen.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK | The batch's school |
| Store Name | STRNAM | Character 30 | -- | Not displayed by STC542 |
| Short Name | STSHRT | Character 8 | -- | Displayed next to the school number on SCRN2 |

---

### 3.8 Table Fields (TBLFLD)

**Purpose:** Generic code-value description table. STC542 chains field name 'STPSTS' with
the batch status value to obtain the status description.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Field Name | TBLNAM | Character 6 | Key 1 | 'STPSTS' for status descriptions |
| Field Value | TBLVAL | Character 6 | Key 2 | The status code |
| Description | TBLDSC | Character 35 | -- | Shown as "Adjustment Status" description |
| Default Flag | TBLDEF | Character 1 | -- | Not used by STC542 |

---

### 3.9 System Control (MENUCTL)

**Purpose:** Screen header and footer text. Read once at startup.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Displayed in the SCRN1/SCRN2 header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21/22 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Adjustment Batch Detail | Adjustment Batch Header | STCPRD -> STCPRH | Many-to-one | Confirmed | Detail lines belong to a batch; STC542 reads them by batch (SETLL/READ) to total amount and count. |
| R-002 | Adjustment Batch Header | School Master | STCPRH -> TBLSTR | Many-to-one, read-only | Confirmed | The batch's store number is looked up for the short name; also used by the school-access check. |
| R-003 | Adjustment Batch Header | School User Master | STCPRH -> SCHUSR | Many-to-one (x3), read-only | Confirmed | Created / approved / processed user numbers resolve to names; missing users leave the name blank. |
| R-004 | User-School Access | School User Master / School Master | SCHUALL1 -> SCHUSR / TBLSTR | Many-to-one, read-only | Confirmed | The access check chains SCHUALL1 by user + flag 'Y' + batch school. |
| R-005 | User-School Access | Program Access Level Control | SCHUALL1 -> SCHPAL | Threshold comparison | Confirmed | User access level is compared with SCHPAL('STC542') program level (access) and special level (approval). |
| R-006 | Payroll Processing Dates | Adjustment Batch Header | SGMTRD -> STCPRH | n/a (window) | Confirmed | The processing day for the current month determines when the approval payment month rolls to the next month. |
| R-007 | Table Fields | Adjustment Batch Header | TBLFLD -> STCPRH | Code lookup | Confirmed | Status code -> description via field name 'STPSTS'. |
| R-008 | Adjustment Batch Header | System Control | STCPRH -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text; read at startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Header/detail split | The module only reads headers and totals details. All batch writes (add, maintain, approve) are delegated to STC543/STC545/STC861. |
| Approval-month rollover | The "current payment month" used by the past-period checks is not the calendar month after the payroll processing day -- it becomes the NEXT month. This encodes "approve only the month that is still open". |
| Two-level authority | Access (SCHPCL) and approval (SCHPSL) are separate thresholds in one control record; both come from SCHPAL keyed 'STC542'. |
| School 150 special case | School 150 (Education) batches are actioned by STC861 (project-code aware) instead of STC545. Hard-coded in the source. |
| Totals recomputed | Batch total amount and count are recomputed from STCPRD on every header display, not read from the header's stored amount. |
| Status semantics | Only status 'N' batches are maintainable here; any other status is treated as "not open" (the module's internal approval-given condition). The full status meaning lives in the TBLFLD table and the delegated programs. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SCHUAL base file not staged | SCHUALL1 is a logical over SCHUAL; the SCHUAL physical source is not in staging. The access-level field name is inferred from usage. | Migration risk -- recover SCHUAL layout from the live system |
| Delegated write programs | STC543, STC545, STC861, STC739 own all writes; their staged sources document their own behaviour, not this module's. | Cross-module dependency for migration testing |
| Type-code display typo | Type 4 shows as "Inctive" in the source. Cosmetic. | None (display) |
| Processed-date conversion direction | Created/Approved dates convert YMD->DMY; the processed date converts DMY->YMD (opposite). Possible display inconsistency. | Data display risk |
| No database referential integrity | R-001..R-004 are application-enforced. | Data integrity risk on direct database operations |
| Shared utilities | DAT507, DAT508, SGM527, SGM580 are shared programs required at runtime. | Deployment dependency |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: adjustment batch, detail, and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for STC542 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of STC542 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: STCPRH.pf, STCPRD.pf, SGMTRD.pf, SCHUSR.pf, SCHUALL1.lf, SCHPAL.pf, TBLSTR.pf, TBLFLD.pf, MENUCTL.pf*
*Document standard: Business View v2 | December 2026**Provenance: copy+adapt of the S401 Teacher Adjustment (401_Teacher_Adjustment\STC542) document set for module S495 (495_Teacher_Adjustment\STC542); S-No metadata updated; spot-checked against staged STC542 sources December 2026.*

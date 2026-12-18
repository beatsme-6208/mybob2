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
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

Four database files are accessed by the STC725 module itself, all read-only. The central
entity is the **Teacher Payroll Transaction Header** (STCPRH) -- the adjustment batch
being validated (and, via the called programs, created and merged).

| Entity (Business Name) | Physical File | Key (as far as determined) | Role in this module |
|---|---|---|---|
| Teacher Payroll Transaction Header | STCPRH | Payroll Batch Number (UNIQUE) | The batch being validated for merge; created by STC543; merged by STC726 |
| Payroll Processing Date | SGMTRD | Processing Yr/Mth (unique) | Supplies the payroll processing day used to compute the payable month |
| User Access Level Control | SCHUAL | User Number + Store Number | Merge authority check (existence of an access record for user + batch school) |
| System Control | MENUCTL | Positional (chain on 1; no key field defined) | Screen header (centred system name) and footer title text |

> **Scope note:** The relief records and leave applications that the adjustment batch
> ultimately pays for (class relief records, teacher leave applications) are worked on by
> other modules in this family (STC721/STC722/STC774/STC724) and are not accessed by
> STC725 itself. The merge target (the payroll payment batch) is handled inside STC726
> (source not staged) and is outside the entity boundary of this document.

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names only. The
> physical file names appear in the Entity Overview table and the Entity Definitions
> headings, not in the diagram.

---

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PAYROLL_PROCESSING_DATE ||--o{ TEACHER_PAYROLL_TXN_HEADER : "the processing day of the month decides which month the batch is payable in"
    USER_ACCESS_LEVEL ||--o{ TEACHER_PAYROLL_TXN_HEADER : "the user must have an access record for the batch school to merge"
    TEACHER_PAYROLL_TXN_HEADER {
        numeric PayrollBatchNumber PK
        numeric StoreNumber FK
        numeric PayrollMonth
        string TransactionType
        string TransactionStatus
        numeric BatchAmount
        numeric CreatedDate
        numeric ApprovedDate
        numeric ProcessedDate
    }
    PAYROLL_PROCESSING_DATE {
        numeric ProcessingYrMth PK
        numeric PayrollProcessingDay
        numeric RoyaltyProcessingDay
    }
    USER_ACCESS_LEVEL {
        numeric UserNumber PK
        numeric StoreNumber PK
        numeric UserAccessLevel
        string DefaultFlag
    }
```

**Figure 4:** The adjustment batch (teacher payroll transaction header) is the entity
validated for merge; the payroll processing date drives which month is payable, and the
user access level record gates who may merge a batch for a given school.

> **Rendering note:** System Control (MENUCTL) is a start-up/header lookup with no
> meaningful business relationship to the entities above; it is documented in the Entity
> Overview and Definitions but is not drawn.

---

## 3. Entity Definitions

Field tables below are based on staged physical file sources and the fields actually
referenced by STC725 (RPG and DSPF).

---

### 3.1 Teacher Payroll Transaction Header (STCPRH)

**Purpose:** One record per teacher payroll adjustment/payment batch. Read-only in this
module; batch creation happens in STC543 and the merge in STC726.
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf` (record text
"Teacher Payroll Transaction Header").

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Payroll Batch Number | STPNUM | Numeric 8,0 | PK (UNIQUE) | The batch being merged; next number = max + 1 at creation |
| Store Number | STRNUM | Numeric 3,0 | -- | The batch's school; the user needs an access record for it |
| Payroll Month | STPMTH | Numeric 6,0 | -- | Batch's YYYYMM; must equal the computed current payroll period |
| Batch Amount | STPBAM | Numeric 9,2 | -- | Cumulative amount (zero at creation) |
| Transaction Type | STPTYP | Character 1 | -- | 1 = Class Relief (the only type mergeable here); 2-7 = other adjustment types |
| Transaction Status | STPSTS | Character 1 | -- | N = NEW Adjustment Batch (the mergeable state); other states Unknown in this module |
| Created Date / Time / By | STPCDT / STPCTI / STPCID | 8,0 / 6,0 / 5,0 | -- | Creation audit (written by STC543) |
| Approved Date / Time / By | STPADT / STPATI / STPAID | 8,0 / 6,0 / 5,0 | -- | Approval audit (zero at creation) |
| Processed Date / Time / By | STPPDT / STPPTI / STPPID | 8,0 / 6,0 / 5,0 | -- | Processing audit (zero at creation) |

---

### 3.2 Payroll Processing Date (SGMTRD)

**Purpose:** One record per processing year/month holding the processing days. This
module reads the current month's record for the payroll processing day.
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf` (record text
"Teacher Payroll/Royalty Processing Dates File").

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Processing Yr/Mth | SGMYMN | Numeric 6,0 | PK (unique) | Chained with the current YYYYMM (at start-up and every screen refresh) |
| Payroll Processing Day | SGMPRD | Numeric 2,0 | -- | The roll-forward threshold: today >= this day means the payroll month is next month |
| Royalty Processing Day | SGMRYD | Numeric 2,0 | -- | Not used by this module |
| Description | SGMDSC | Character 60 | -- | Not used by this module |
| Created / Updated audit | SGMCDT...SGMUID | -- | -- | Not used by this module |

---

### 3.3 User Access Level Control (SCHUAL)

**Purpose:** Registers which user numbers may work with which schools, at which level.
Chained in this module with user number + batch school for the merge authority check
(existence only -- the level value is not compared here).
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf` (record text "User
Access Level Control").

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK (1st) | The running user |
| Store Number | STRNUM | Numeric 3,0 | PK (2nd) | The batch's school |
| User Access Level | SCHALN | Numeric 1,0 | -- | Not compared by STC725 (used by other programs in this family) |
| Default Flag | SCHDFS | Character 1 | -- | Used by STC543 to pick the default school at batch creation |

---

### 3.4 System Control (MENUCTL)

**Purpose:** Provides the centred system name and footer title text shown on the screen.
Read-only; accessed positionally (chain on 1 -- no key field defined).
Source: staged physical file `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\MENUCTL.pf`.

| Business Field Name | Description |
|---|---|
| System Name (Centred) | Centred system name shown at row 1 of the screen |
| Screen Title (Footer) | Footer title line shown at row 21 of the screen |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher Payroll Transaction Header | Payroll Processing Date | STCPRH -> SGMTRD | Many-to-one (runtime) | Confirmed from usage | The batch's payroll month is matched at merge time against the computed current payroll period, which is derived from the current month's processing record. The link is computed at runtime; the batch stores its own month. |
| R-002 | User Access Level Control | Teacher Payroll Transaction Header | SCHUAL -> STCPRH | Many-to-one | Confirmed from usage | The merge gate chains the access record with the running user number and the batch's school; without a matching record the merge is refused. |
| R-003 | Teacher Payroll Transaction Header | (downstream merge) | STCPRH -> (STC726 working set) | Handover, not a stored link | Confirmed from usage | The validated batch is passed to the merge program STC726, which combines the batch's adjustment records into payroll. The merge target entities are outside this module's file access (STC726 source not staged). |
| R-004 | System Control | (screen) | MENUCTL -> (screen) | Many-to-one, read-only | Confirmed from usage | The screen displays the centred system name and footer title. No writes are performed. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | STC725 opens every file it touches without update capability. The business write boundaries are the STC543 call (batch creation) and the STC726 call (merge). |
| Period computed, not stored | The "payable month" is derived at start-up from the system date and the payroll processing day; it is displayed but not stored anywhere by this module. |
| Status/type gates | The mergeable state is status N plus type 1 (Class Relief); both are single-character codes with the rest of the catalogue outside this module. |
| Authority by existence | The merge authority check is a chain (existence) of the user + school access record; the access level value is not evaluated here. |
| Dates are plain numerics | All dates are 8-digit numeric values; the screen date uses the shared date utilities. |
| No record locking | Because no record is updated by this module, no locking behaviour arises from it. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STC726 (merge program) not found | The merge program was not found in the staged BIBASSRC sources; the entities it works against (the payroll payment batch and the adjustment records being merged) are not documented in this batch. | Data-flow across the merge boundary is undocumented |
| Batch status catalogue unknown | Only status 'N' (NEW Adjustment Batch) is evidenced in this module's source; the other statuses and transitions are not documented here. | State model cannot be fully specified without further sources |
| Batch type catalogue partial | Type 1 (Class Relief) is used by this module; types 2-7 exist in the wider system (per the staged STC543/STC544 sources) but are outside this module. | Full type catalogue documented only from the staged callees |
| No database-level integrity | The period, school-authority, and type gates are application-enforced only. | Direct database operations can bypass the gates |
| MENUCTL structure minimal | The staged MENUCTL definition carries no key field; access is positional (chain on 1). | Confirm structure during migration |

---

## Diagram File Index

The following diagram file is referenced in Section 2. It is to be rendered separately and
saved in the `diagrams\` folder alongside this document.

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 4 | Entity relationship diagram (business-term entity names) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD in Business View v2 -- Mermaid entity names are UPPER_SNAKE business terms only; physical file names appear in metadata, Entity Overview, and Entity Definitions headings only |

---

*End of STC725 ERD -- Business View v2.0*
*Field usage confirmed from local reads of:*
*01_SOURCE_FILE\STC725_Merge_Teacher_Relief_Payment_Adjustment\STC725.RPG and STC725FM.DSPF*
*Staged physical files: _SUBPROGRAMS\STCPRH.pf, _SUBPROGRAMS\SGMTRD.pf, _SUBPROGRAMS\SCHUAL.pf, SGM534...\\MENUCTL.pf*

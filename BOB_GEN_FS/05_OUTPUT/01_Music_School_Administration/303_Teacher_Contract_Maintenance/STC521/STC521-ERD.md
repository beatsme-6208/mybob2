# Teacher Contract Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Contract Maintenance (STC521CL / STC521)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** STCCNT, STCPYH, STCMST, TBLFLD, SCHUSR, MENUCTL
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

Six database files are accessed by the STC521 module. The central entity is the
**Teacher Contract** record (STCCNT), which this module reads and writes directly. A
second writable entity, **Teacher Fixed Pay** (STCPYH), is updated as a side effect
when a contract end date is set. The remaining files are read-only reference stores
used for validation, name resolution, and audit display.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Teacher Contract | STCCNT | SCSRC | 3-part key used by this module: Teacher Number, Contract Type, Start Date (YMD); secondary scan by Teacher Number + Contract Type | Central -- browsed (roll keys), existence-checked, written (add and update) |
| Teacher Fixed Pay | STCPYH | SCSRC | Teacher Number (staged layout not available; key inferred from SETLL by teacher) | Updated when a contract end date is set: covering pay periods are closed at that date |
| Teacher Master | STCMST | SCSRC | Teacher Number (STCNUM) | Validation of teacher number; source of the three name parts |
| Reference Table | TBLFLD | SCSRC (shared) | Table Name + Table Value (TBLNAM, TBLVAL) | Contract types stored under table 'STNCNT'; type validation, description, '?' pick-list |
| School User | SCHUSR | SCSRC | Internal User Number | Resolves the creating/updating user names shown on the maintenance screen |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Teacher Contract and Reference Masters

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_CONTRACT {
        numeric TeacherNumber FK
        string ContractType FK
        numeric ContractStartDate
        numeric ContractEndDate
        numeric CreatedBy FK
        numeric CreatedDate
        numeric CreatedTime
        numeric UpdatedBy FK
        numeric UpdatedDate
        numeric UpdatedTime
    }
    TEACHER_FIXED_PAY {
        numeric TeacherNumber FK
        numeric PayStartDate
        numeric PayEndDate
        numeric PayUpdatedBy FK
        numeric PayUpdatedDate
        numeric PayUpdateTime
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
    }
    REFERENCE_TABLE {
        string TableName PK
        string TableValue PK
        string TableDescription
        string TableDefault
    }
    SCHOOL_USER {
        numeric InternalNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TEACHER_CONTRACT }o--|| TEACHER_MASTER : "held by teacher"
    TEACHER_FIXED_PAY }o--|| TEACHER_MASTER : "paid to teacher"
    TEACHER_CONTRACT ||--o{ TEACHER_FIXED_PAY : "closes covering pay periods when ended"
    TEACHER_CONTRACT }o--|| REFERENCE_TABLE : "contract type defined in table STNCNT"
    TEACHER_CONTRACT }o--o| SCHOOL_USER : "created by"
    TEACHER_CONTRACT }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ TEACHER_CONTRACT : "screen header for"
```

> **Rendering note:** the two "created by / updated by" lines both point to the School
> User store; the record stores internal user numbers, and the names are resolved at
> display time (blank if the user no longer exists).

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, data
type, key designation, and a note. Fields marked "Unable to determine from source
code" are not provable from the staged sources.

---

### 3.1 Teacher Contract (STCCNT)

**Purpose:** The central data store. Each record registers that a teacher holds a
contract of a given type from a start date to an (optional) end date, with full
creation and update audit details. STC521 reads and writes this file directly.

> **Gap:** the STCCNT physical file source is not staged. The fields below are those
> provable from STC521.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | Part 1 (from CHAIN/SETLL usage) | References Teacher Master (STCMST) |
| Contract Type | STNCNT | Char 1 | Part 2 (from CHAIN/SETLL usage) | References Reference Table 'STNCNT' |
| Contract Start Date | STNSDT | Numeric 8,0 (YYYYMMDD) | Part 3 (from CHAIN usage) | Displayed DD/MM/YYYY via DAT507 |
| Contract End Date | STNEDT | Numeric 8,0 (YYYYMMDD) | -- | Blank = active/open-ended |
| Created By | STNCID | Numeric 5,0 | -- | Internal user number; name via School User |
| Created Date | STNCDT | Numeric 8,0 (YYYYMMDD) | -- | Displayed DD/MM/YYYY |
| Created Time | STNCTI | Numeric 6,0 (HHMMSS) | -- | -- |
| Updated By | STNUID | Numeric 5,0 | -- | Internal user number; name via School User |
| Updated Date | STNUDT | Numeric 8,0 (YYYYMMDD) | -- | Displayed DD/MM/YYYY |
| Updated Time | STNUTI | Numeric 6,0 (HHMMSS) | -- | -- |

Key note: the program chains by (Teacher Number, Contract Type, Start Date) and
positions for the duplicate scan by (Teacher Number, Contract Type). The physical key
definition is inferred from these usages; the file definition itself is not staged.

---

### 3.2 Teacher Fixed Pay (STCPYH)

**Purpose:** Teacher fixed-pay records. STC521 updates this file when a contract end
date is set: every pay record of the teacher whose pay period covers the new end date
is closed at that date, with fresh update audit fields.

> **Gap:** the STCPYH physical file source is not staged. The fields below are those
> provable from STC521.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | (SETLL by teacher) | References Teacher Master (STCMST) |
| Pay Start Date | STYSDT | Numeric 8,0 (YYYYMMDD) | -- | Coverage test lower bound |
| Pay End Date | STYEDT | Numeric 8,0 (YYYYMMDD) | -- | Blank treated as open-ended (99999999) for the coverage test; set to the contract end date when covered |
| Pay Updated By | STYUID | Numeric 5,0 | -- | Stamped when the record is closed |
| Pay Updated Date | STYUDT | Numeric 8,0 (YYYYMMDD) | -- | Stamped when the record is closed |
| Pay Updated Time | STYUTI | Numeric 6,0 (HHMMSS) | -- | Stamped when the record is closed |

---

### 3.3 Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only in this module; used to validate the
teacher number and resolve the display name (three name parts assembled by SST508).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK | Chained for validation |
| First Name | STFNAM | Char 12 | -- | Name part 1 for SST508 |
| Middle / Last Name | STLNAM | Char 16 | -- | Name part 2 for SST508 |
| Other Name | STONAM | Char 16 | -- | Name part 3 for SST508 |

(Staged layout: 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf)

---

### 3.4 Reference Table (TBLFLD)

**Purpose:** General reference values shared across the system. Contract types are
stored under the table name 'STNCNT'. Read-only in this module.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | TBLNAM | Char 6 | PK part 1 | 'STNCNT' for contract types |
| Table Value | TBLVAL | Char 6 | PK part 2 | The contract type character |
| Table Description | TBLDSC | Char 35 | -- | Shown next to the type on screen |
| Table Default | TBLDEF | Char 1 | -- | -- |

(Staged layout: 01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf)

---

### 3.5 School User (SCHUSR)

**Purpose:** Register of school user accounts. Read-only in this module; used to
resolve the creating/updating user names displayed on the maintenance screen (blank
if the user no longer exists).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Internal User Number | (chained key) | Numeric 5,0 | PK | Matches STNCID / STNUID |
| User Name | SCHNAM | Char 40 | -- | Displayed on SCRN2 |

(Staged layout: 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf)

---

### 3.6 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen title shown on both screens.
Read at program startup; no writes.

(Staged layout: 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf)

---

## 4. Relationship Descriptions

| ID | Source Entity | Target Entity | Physical Path | Cardinality | Status | Evidence |
|---|---|---|---|---|---|---|
| R-001 | Teacher Contract | Teacher Master | STCCNT -> STCMST | Many-to-one, read-only | Confirmed | STC521 chains the Teacher Master by Teacher Number on both screens and during browse; name assembled by SST508. |
| R-002 | Teacher Contract | Teacher Fixed Pay | STCCNT -> STCPYH | One-to-many, write (close-out) | Confirmed | On a contract end-date change, STC521 sets all covering fixed-pay end dates to the contract end date (same program, no commit boundary between the two writes). |
| R-003 | Teacher Contract | Reference Table | STCCNT -> TBLFLD ('STNCNT') | Many-to-one, read-only | Confirmed | Contract Type validated against TBLFLD; description resolved; the '?' pick-list (TBLF03) and description popup (TBLF04) are fed from the same table. |
| R-004 | Teacher Contract | School User | STCCNT (STNCID, STNUID) -> SCHUSR | Many-to-one, read-only | Confirmed | Creating and updating user names resolved by chaining SCHUSR on SCRN2 display; blank when the user no longer exists. |
| R-005 | System Control | (screen header) | MENUCTL | n/a (screen header) | Confirmed | Both screens display the centred system name and screen title from System Control. Read at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| 3-part composite lookup key | The contract is addressed by Teacher Number + Contract Type + Start Date (YMD). The same teacher/type can therefore carry several contracts distinguished by start date, and the non-overlap rule (application-enforced) keeps them a clean timeline. |
| Writes in this module | STC521 writes both STCCNT and STCPYH directly (the only module in this batch that does its own writes). There is no commit control (COMMIT) in the staged source, so the contract update and the fixed-pay close-out run as one unit of work. |
| Application-enforced invariants | The no-active-duplicate and no-overlap rules are enforced in code (SETLL/READ scan), not by database uniqueness constraints (the file definition is not staged, so database keys cannot be confirmed). |
| Open-ended dates by blank | Both the contract end date and the pay end date use "blank = no end". The fixed-pay coverage test substitutes 99999999 for a blank pay end date. |
| Sequential browse | Roll keys use SETOF/READ and SETOF/READP (sequential access) with manual repositioning at the ends -- fine for small files, O(n) per reposition for large ones. |
| Dates converted at runtime | All stored dates are 8-digit YYYYMMDD numerics; DAT507 converts to/from the DD/MM/YYYY screen format. The system date comes from DAT508 (converted once at start-up). |
| Audit by internal number | The record stores internal user numbers, not user IDs; names are looked up at display time, so the display degrades gracefully if a user account is removed. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCCNT file definition not staged | The physical file source for the central entity is absent from staging. Full layout, all key definitions, and record length cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| STCPYH file definition not staged | The fixed-pay file layout is not staged; only the fields used by the close-out logic are provable. | Migration risk for the payroll side effect |
| No commit control visible | The staged source has no COMMIT statements; the contract write and the fixed-pay close-out are one unit of work by default, but the transaction boundary cannot be fully confirmed without the build definition. | Needs confirmation before migration |
| No database-level referential integrity | R-001 to R-004 are application-enforced. Direct database operations can create contracts with invalid teacher/type references. | Data integrity risk |
| Non-overlap scan is O(n) per save | The duplicate/overlap check scans all contracts of the same teacher and type on every save. | Performance risk if contract history grows very large |
| Shared date and lookup utilities | DAT507, DAT508, SGM525, SST508, TBLF03, TBLF04 are external shared programs required for date handling and contract-type lookup. | Deployment dependency on utility libraries |
| Expired-date calendar check defective | The expired date is checked with the start date's value by mistake; calendar-impossible end dates can be stored. | Data quality risk; see Business Rules Wiki BR-008 |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Teacher Contract, Fixed Pay, and reference masters (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder
> once the image has been rendered from the Mermaid source above.

---

*Document standard: Business View v2 | Source session: December 2026*
*Field names and types traced to staged source: STC521.RPG plus staged reference layouts (STCMST.pf, TBLFLD.pf, SCHUSR.pf, MENUCTL.pf)*

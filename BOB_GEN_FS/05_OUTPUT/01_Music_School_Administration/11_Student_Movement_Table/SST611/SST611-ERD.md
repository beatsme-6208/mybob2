# Student Movement Table Maintenance
## Entity Relationship Document (ERD)

**Module:** Student Movement Table Maintenance
**Primary Program:** SST611CL / SST611
**CSV S No:** 11
**Standard:** Business View v2
**Date:** December 2026

---

## 1. Overview

This document describes the data entities involved in the Student Movement Table Maintenance module. The central entity is the Movement Transaction Code Table (physical file: SSTMOV), which defines configurable rules for each student movement type. It is referenced read-only by the Student Movement Transaction History (physical file: SSTMTM) during delete protection checks. System behaviour is also shaped by the System Options (OPTIONS), School User Access (SCHUSR), and Screen Header Control (MENUCTL).

---

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    MovementTransactionCode {
        int TransactionCode PK
        string Description
        string ShortName
        int BackwardMonthLimit
        int ForwardMonthLimit
        int MonthGap
        string MoveToOtherSchool
        string ExitReasonRequired
        string TargetClassFlag
        string DisplayFlag
        date CreatedDate
        date UpdatedDate
    }

    StudentMovementHistory {
        int StudentNumber PK
        int CurrentClassNumber PK
        date CurrentStartDate PK
        int EntryTransactionCode FK
        int ExitTransactionCode FK
        int ExitReasonCode
        date LastPaidMonth
    }

    SystemOptions {
        int OptionCode PK
        string Description
        string StringValue
        int NumericValue
    }

    SchoolUserAccess {
        int UserNumber PK
        string UserName
        int AccessLevel
        string SchoolGroup
    }

    TargetClassReference {
        string ReferenceTableName PK
        string Code PK
        string Description
    }

    ScreenHeaderControl {
        int ControlKey PK
        string SchoolName
        string ScreenFooter
    }

    MovementTransactionCode ||--o{ StudentMovementHistory : "ExitTransactionCode references"
    MovementTransactionCode }o--|| TargetClassReference : "TargetClassFlag validated against"
    SystemOptions ||--o{ MovementTransactionCode : "BackwardMonthLimit from option 8258"
    SchoolUserAccess ||--o{ MovementTransactionCode : "user must have level 1 access"
    ScreenHeaderControl ||--o{ MovementTransactionCode : "supplies school name for header"
```

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: Entity relationship diagram -- Movement Transaction Code Table with all referenced entities.*

---

## 3. Entity Descriptions

### 3.1 Movement Transaction Code Table (physical file: SSTMOV)

**Business Purpose:** The master configuration record for each student movement type. Defines all rules governing how movements of this type may be applied.

| Business Name | Type | Notes |
|---|---|---|
| Transaction Code | 2-digit number | Primary key; uniquely identifies the movement type |
| Description | 40 characters | Full description of the movement type |
| Short Name | 3 characters | Unique abbreviation; used in search screens |
| Backward Month Limit | Number | Maximum months a movement may be backdated |
| Forward Month Limit | Number | Maximum months a movement may be future-dated |
| Month Gap | Number | Minimum months between consecutive movements of this type |
| Move to Other School | Y/N | Whether this movement permits inter-school transfers |
| Exit Reason Required | Y/N | Whether an exit reason code must be provided |
| Target Class Flag | Code | Behaviour code for student's target class after movement |
| Display Flag | Y/N | Whether to show this code in student movement search screens |
| Audit fields | Date/Time/User | Created and last-updated date, time, and user number |

**Key:** Transaction Code (unique)

---

### 3.2 Student Movement Transaction History (physical file: SSTMTM)

**Business Purpose:** Records each student class movement event. Referenced read-only by this module during delete protection checks.

| Business Name | Type | Notes |
|---|---|---|
| Student Number | 8-digit number | Part of composite primary key |
| Current Class Number | 8-digit number | Part of composite primary key |
| Current Start Date | 8-digit date | Part of composite primary key |
| Exit Transaction Code | 2-digit number | Foreign key to Movement Transaction Code Table |

**Relationship:** A movement transaction code CANNOT be deleted if any Student Movement Transaction History record references it as the Exit Transaction Code.

---

### 3.3 System Options (physical file: OPTIONS)

**Business Purpose:** Stores configurable system parameters. Option code 8258 provides the per-school backward month limit for student movements.

| Business Name | Type | Notes |
|---|---|---|
| Option Code | 4-digit number | Primary key |
| Numeric Value | Decimal | For option 8258: maximum backward months for EDU users |

---

### 3.4 Target Class Reference Table (physical file: TBLFILE, partition SMVTGT)

**Business Purpose:** Provides valid codes and descriptions for the Target Class Flag field.

**Relationship:** The Target Class Flag on each Movement Transaction Code must match a code in this reference table.

---

### 3.5 School User Access (physical file: SCHUSR)

**Business Purpose:** Stores school user numbers and names. Used to resolve the user number to a name for the audit trail display.

---

### 3.6 Screen Header Control (physical file: MENUCTL)

**Business Purpose:** Provides the school name and screen footer text that appear in the screen header on both Screen 1 and Screen 2.

---

## 4. Relationships Summary

| Relationship | Type | Description |
|---|---|---|
| MovementTransactionCode to StudentMovementHistory | One-to-many | A code may appear in zero or many history records as the exit code |
| MovementTransactionCode to TargetClassReference | Many-to-one | Each code's target class flag must match one reference code |
| SystemOptions to MovementTransactionCode | One-to-many | Option 8258 provides the backward month limit applied during validation |

---

## 5. Database Design Findings

| # | Finding |
|---|---|
| F-001 | The SSTMOV physical file has a UNIQUE key constraint on SMVTXN, enforced at the database level. |
| F-002 | Short name uniqueness is enforced application-level only via SSTMOVL1 (a logical file keyed on SMVSNM). There is no UNIQUE keyword on SSTMOVL1. |
| F-003 | The SGLNUM field ('provision for future reference') is defined in SSTMOV but is never read or written by any logic found in SST611. It is a dormant field. |
| F-004 | The delete protection scan reads SSTMTM sequentially from the beginning of the file each time -- there is no keyed access on SMTXTX. For large files, this is a full-table scan. |
| F-005 | The tentative-write pattern creates a window where an orphaned record may persist if the job ends abnormally between Screen 1 accept and Screen 2 save. No recovery job was identified in this source. |

# STC725 -- Merge Teacher Relief Payment Adjustment
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Status | Mermaid source in this doc |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | To be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | To be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | To be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | To be rendered separately | Sections 9A and 12.5 |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

STC725 ("Branch Head Approval of Teacher Class Relief Payment by Payroll Yr/Mth",
created 14 Mar 2013) merges a teacher's class-relief payment adjustment into a teacher
payroll adjustment batch. The module computes the target payroll period from the
current date and the monthly processing day, lets the user pick an existing batch
(Cmd03, via STC544) or create a new one (Cmd09, via STC543, adjustment type '1'),
validates the batch (exists, status 'N', period match, user school access, type '1'),
and calls STC726 to perform the merge. The screen warns that void/change of payment
adjustment is not allowed after merge.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC725CL.CLP | CL controller -- authentication and launch | 01_SOURCE_FILE\STC725_Merge_Teacher_Relief_Payment_Adjustment\ |
| STC725.RPG | Main program -- period logic, validation, dispatch | 01_SOURCE_FILE\STC725_Merge_Teacher_Relief_Payment_Adjustment\ |
| STC725FM.DSPF | Display file -- SCRN1, SCRN2 | 01_SOURCE_FILE\STC725_Merge_Teacher_Relief_Payment_Adjustment\ |

### 1.2 Scope

In scope: authentication, period computation, batch search/create dispatch, the CHKACC
validation subroutine, the merge handoff to STC726. Out of scope (not staged): STC726
merge internals -- "Unable to determine from source code."

---

## 2. Program Overview

### 2.1 STC725CL -- CL Controller

Standard family pattern: &PRGNM = 'STC725', &MINLVL = 1; RTVUSRPRF; CALL SGM580
('SCH', user, min level, teacher/user number out, user level, 'STC725', cancel code,
school number out, special level); silent exit if not 'OK'; CALL STC725 PARM(user/
teacher number).

### 2.2 STC725 -- Merge Teacher Relief Payment Adjustment RPG

Fixed-format RPG, one display loop plus a window format. Files: STC725FM (WORKSTN),
MENUCTL, SGMTRD, STCPRH, SCHUAL (all keyed disk). One subroutine: CHKACC (batch
existence/status/period/access/type validation). Error routine 1 declared. The program:

1. Chains MENUCTL; builds the display date (DAT508/DAT507); derives current YYYYMM.
2. Chains SGMTRD on current YYYYMM (ERR 11 if missing); computes the target period
   PYYMM (roll to next month when today >= processing day; month 13 -> January next
   year via ADD 88).
3. Loops on EXFMT SCRN1: Cmd01 exit; re-check SGMTRD each pass (2025 change); Cmd03
   search via STC544; Cmd09 create via STC543 with confirmation window SCRN2; Cmd07 /
   enter handling.
4. On the merge path: EXSR CHKACC, then CALL STC726 (user, period, batch), redisplay.

### 2.3 STC725FM -- Display File

- **SCRN1:** title 'Merge Teacher Relief Payment Adjustment'; read-only Teacher Payroll
  Yr/Mth (PYYMM, YYYYMM, pink); Payroll Batch Number input (PBTH#); red ERROR field;
  warning block lines 14-17 including blinking pink "VOID/CHANGE OF PAYMENT ADJUSTMENT -
  IS NOT ALLOW AFTER MERGE"; hints Cmd01/03/07/09.
- **SCRN2:** window (4 2 10 40) with border: "You have created Teacher Adjustment",
  "Batch# : [new number]", "Cmd 07 = to Continue". Added 29 Apr 2014 (TEECH) to show
  the newly created batch number and avoid dummy batch creation.

---

## 3. Functional Specification

### 3.1 STC725CL -- Authentication

SGM580 gate; passes teacher/user number to the RPG.

### 3.2 STC725 -- Start-Up and Period Computation

Chain MENUCTL; display date via DAT508/DAT507; CURDTE -> CURYM (YYYYMM). Chain SGMTRD
by CURYM: missing -> ERR 11. PDAY = SGMPRD (processing day). If today's day >= PDAY,
PYYMM = CURYM + 1 with month-13 rollover (ADD 88). WYYMM = PYYMM (expected batch
month).

### 3.3 STC725 -- SCRN1 Command Routing

- Cmd01: end.
- Every pass re-chains SGMTRD by current month; missing -> ERR 11 (2025 addition).
- Cmd03: STC544 search (batch field, current YYYYMM, user number); non-zero ->
  EXSR CHKACC -> redisplay; zero -> falls into the blank-batch check (ERR 03).
- Cmd09: reset batch field; NEWFLG 'A'; ADJTYP '1'; CALL STC543 (user, school, batch
  field, period, status, new flag, command key, type). CMDKEY 'KG' (user confirmed) ->
  SCRN2 window loop until Cmd07 -> merge path; otherwise back to SCRN1.
- Cmd07 on a typed batch: blank check (ERR 03), then merge path.
- Enter alone: blank check then redisplay.

### 3.4 STC725 -- CHKACC Validation Subroutine

Batch 0 -> ERR 03; chain STCPRH -> missing ERR 06; STPSTS != 'N' -> ERR 07; STPMTH !=
WYYMM -> ERR 09; chain SCHUAL (user + school) -> missing ERR 08; STPTYP != '1' ->
ERR 10.

### 3.5 STC725 -- Merge Handoff (NEXTS)

EXSR CHKACC then CALL STC726 PARM user number, PARM period (PYYMM), PARM batch number
(PBTH#); redisplay SCRN1.

---

## 4. Logical Application Structure

| Component | Responsibility |
|---|---|
| STC725CL | Authentication gate; user/school number capture |
| STC725 | Period computation; batch selection UI; validation; dispatch |
| STC544 | Batch search (staged, own module) |
| STC543 | Adjustment batch creation (staged, own module) |
| STC726 | Merge execution (not staged) |
| DAT507 / DAT508 | Date utilities |
| SGM580 | Authority check |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

After the SGM580 gate, the module derives the target payroll period and shows it read-
only. The user searches an existing batch or creates a new one (both delegated). On
Cmd07 the batch passes six eligibility checks; the merge is then handed to STC726 with
the user, period, and batch number.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start-up chain processing dates for current month] --> B{Processing date record found}
    B -->|no| C[Error: Payroll payment date for current month not found]
    C --> Z[Stay on screen loop]
    B -->|yes| D[Compute target payroll period rolling after processing day]
    D --> E[Open SCRN1 batch selection]
    E --> F{Cmd01 Return}
    F -->|yes| Y[End program]
    F -->|no| G{Cmd03 Search Batch}
    G -->|yes| H[Call STC544 batch search for current period and user]
    H --> I{Batch returned}
    I -->|zero| J[Error: Payroll Batch number must not be BLANK]
    I -->|returned| K[Validate batch chain]
    G -->|no| L{Cmd09 Crt New Batch}
    L -->|yes| M[Call STC543 create batch for target period type 1]
    M --> N{User confirmed}
    N -->|yes| O[Window shows new Batch number Cmd07 continues]
    N -->|no| E
    O --> K
    L -->|Cmd07 on typed batch| K
    L -->|Enter only| E
    K --> L2{Batch exists status NEW period matches user access type class relief}
    L2 -->|any fail| J2[Red error message]
    J2 --> E
    L2 -->|all pass| P[Call STC726 merge with user period batch number]
    P --> E
```

---

## 6. Decision Logic

### 6.1 Period Roll

today >= processing day -> next month; month 13 -> January next year (numeric ADD 88
on the YYYYMM value). Otherwise current month.

### 6.2 Batch Source

Cmd03 (search, STC544), Cmd09 (create, STC543 + confirmation window), or typed number
+ Cmd07. All converge on CHKACC.

### 6.3 Eligibility Conjunction

exists AND status 'N' AND month = target AND SCHUAL record AND type '1'.

---

## 7. State Transitions

STC725 changes no records. The batch's status 'N' (NEW adjustment) is the precondition
observed; the post-merge status changes happen inside STC726 -- Unable to determine
from source code.

---

## 8. Business Rules

### BR-001: School User Authentication Required

SGM580 ('SCH', min level 1, 'STC725') in the CLP; silent exit on failure; user number
and school number passed to the RPG.
Source: STC725CL.CLP lines 20-29.

### BR-002: Current-Month Payroll Processing Date Must Exist

SGMTRD chained on current YYYYMM; missing -> ERR 11; re-checked every screen pass
(2025 change).
Source: STC725.RPG lines 54-60, 84-89; message line 221.

### BR-003: Payroll Period Rolls After the Processing Day

Target period = current month, or next month when today >= SGMPRD; month 13 rolls to
January next year.
Source: STC725.RPG lines 62-72.

### BR-004: Payroll Batch Number Cannot Be Blank on Accept

Blank on accept or empty search result -> ERR 03.
Source: STC725.RPG lines 139-143, 165-169; message line 213.

### BR-005: Batch Search (Cmd03) Delegates to STC544

Search with batch field, current YYYYMM, user number; non-zero result validated.
Source: STC725.RPG lines 94-105.

### BR-006: New Batch Creation (Cmd09) Delegates to STC543

Create with user, school, period, new flag 'A', type '1'; confirmation window shows the
new batch number; Cmd07 continues.
Source: STC725.RPG lines 109-137; STC725FM.DSPF lines 72-87.

### BR-007: Batch Must Exist in the Payroll Transaction Header

Chain STCPRH; missing -> ERR 06.
Source: STC725.RPG lines 170-175; message line 216.

### BR-008: Batch Must Be a NEW Adjustment Batch

STPSTS != 'N' -> ERR 07.
Source: STC725.RPG lines 177-181; message line 217.

### BR-009: Batch Must Belong to the Current Payroll Period

STPMTH != target -> ERR 09.
Source: STC725.RPG lines 183-187; message line 219.

### BR-010: User Must Have School Access Authority

SCHUAL (user + school) missing -> ERR 08.
Source: STC725.RPG lines 189-198; message line 218.

### BR-011: Batch Must Be of Class Relief Type

STPTYP != '1' -> ERR 10.
Source: STC725.RPG lines 200-204; message line 220.

### BR-012: Merge Is Delegated to STC726 and Is Irreversible

CALL STC726 (user, period, batch) after validation; screen warns no void/change after
merge; STC726 internals not staged.
Source: STC725.RPG lines 147-155; STC725FM.DSPF lines 62-71.

### BR-013: Dates Stored as YYYYMMDD Numeric, Displayed as DD/MM/YYYY

DAT508/DAT507 display date; CURYM = leading six digits of stored date.
Source: STC725.RPG lines 39-52.

---

## 9. User Stories

### US-001 | Secure Access to Merge Teacher Relief Payment Adjustment

**As a** school administration user **I want to** open the module only with a valid
School User account and school access **So that** payroll merges are restricted.

Acceptance criteria: SGM580 gate (silent exit); SCHUAL check before merge (ERR 08).
Source: STC725CL.CLP lines 20-29; STC725.RPG lines 189-198.

### US-002 | See the Correct Payroll Period for the Merge

**As a** school administration user **I want to** see the target payroll year/month
**So that** I know which payroll cycle the relief payments join.

Acceptance criteria: SGMTRD record for current month required (ERR 11); period rolls
after the processing day; displayed read-only; re-checked each refresh.
Source: STC725.RPG lines 54-72, 84-89.

### US-003 | Find an Existing Payroll Batch

**As a** school administration user **I want to** search batches with Cmd03 **So that**
I can merge into an existing NEW adjustment batch.

Acceptance criteria: STC544 search (batch, current YYYYMM, user); picked batch
validated; empty result -> ERR 03.
Source: STC725.RPG lines 94-105, 162-206.

### US-004 | Create a New Payroll Batch

**As a** school administration user **I want to** create a batch with Cmd09 **So that**
relief payments can be merged when no batch exists.

Acceptance criteria: STC543 create (user, school, period, new flag 'A', type '1');
confirmation window shows the new batch number; Cmd07 continues; cancel returns.
Source: STC725.RPG lines 109-137; STC725FM.DSPF lines 72-87.

### US-005 | Merge the Relief Payment Adjustment into a Batch

**As a** school administration user **I want to** accept (Cmd07) to merge **So that**
the relief payment is paid through the payroll cycle.

Acceptance criteria: six-check validation (ERR 03/06/07/09/08/10); then CALL STC726
(user, period, batch); warning that void/change is not allowed after merge; STC726
internals Unable to determine from source code.
Source: STC725.RPG lines 139-155, 162-206.

---

## 9A. Embedded ERD (Business View)

> **Module:** Merge Teacher Relief Payment Adjustment (STC725CL / STC725)
> **Physical Files:** STCPRH, SGMTRD, SCHUAL, MENUCTL
> Full standalone copy: STC725-ERD.md

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Payroll Transaction Header | STCPRH | SCSRC | Batch Number (STPNUM) | Validate existence, status 'N', period, type '1' |
| Payroll Processing Dates | SGMTRD | SCSRC | Processing Yr/Mth (SGMYMN) | Processing day -> target period |
| User Access Level | SCHUAL | SCSRC | User Number + Store Number | Authority check (ERR 08) |
| System Control | MENUCTL | CTLSRC | (chained) | Screen control text |
| Payroll Adjustment Detail | (via STC726) | -- | Batch Number | Not staged -- context only |

### 9A.2 Figure 4 -- Core Structure: Batch Validation for Merge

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

### 9A.3 Entity Definitions

#### 9A.3.1 Payroll Transaction Header (STCPRH)

Teacher payroll transaction/batch header. Definition staged in
01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf.

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| Batch Number | STPNUM | Numeric 8,0 | Key; the Payroll Batch Number |
| Store Number | STRNUM | Numeric 3,0 | School |
| Payroll Month | STPMTH | Numeric 6,0 | YYYYMM |
| Batch Amount | STPBAM | Decimal 9,2 | Batch amount |
| Transaction Type | STPTYP | Character 1 | '1' required (class relief -- inferred) |
| Transaction Status | STPSTS | Character 1 | 'N' = NEW adjustment required |
| Created / Approved / Processed audit | STPCDT... / STPADT... / STPPDT... | -- | Audit stamps |

#### 9A.3.2 Payroll Processing Dates (SGMTRD)

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| Processing Yr/Mth | SGMYMN | Numeric 6,0 | Key YYYYMM |
| Payroll Processing Day | SGMPRD | Numeric 2,0 | Monthly processing day |
| Royalty Processing Day | SGMRYD | Numeric 2,0 | Royalty day |
| Description | SGMDSC | Character 60 | Period description |

Definition staged: 01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf.

#### 9A.3.3 User Access Level (SCHUAL)

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | Key part 1 |
| Store Number | STRNUM | Numeric 3,0 | Key part 2 |
| User Access Level | SCHALN | Numeric 1,0 | Access level |
| Default Flag | SCHDFS | Character 1 | Default flag |

Definition staged: 01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf.

#### 9A.3.4 System Control (MENUCTL)

| Field | Physical Field | Business meaning |
|---|---|---|
| Control (header) | CTLCTR | Screen header/control line |
| Control (footer) | CTLSCR | Screen footer line |

### 9A.4 Relationship Descriptions

| # | Relationship | Files | Cardinality | Evidence |
|---|---|---|---|---|
| R-001 | Processing period -> Batch | SGMTRD -> STCPRH | One-to-many | Batch month must equal target period |
| R-002 | User access -> Batch | SCHUAL -> STCPRH | Filter | Chain by user + school |
| R-003 | Batch -> relief payment merge | STCPRH -> (STC726 files) | One-to-many (future) | Parameters passed to STC726 |
| R-004 | System control -> screen | MENUCTL -> STC725FM | Reference | CHAIN + REFFLD |

### 9A.5 Key Design Notes

- Target period is derived (processing-day roll), not entered.
- Validator + dispatcher design: four read chains, two delegated programs.
- Eligibility = status 'N' AND month = target AND type '1' AND SCHUAL record.

### 9A.6 Known Gaps and Migration Notes

- STC726 not staged; STC543/STC544 staged with their own module folders.
- STCPRH/SGMTRD/SCHUAL definitions staged in _SUBPROGRAMS.

---

## 10. Validation Rules

| # | Condition | On Failure |
|---|---|---|
| V-001 | SGMTRD record for current month | ERR 11 |
| V-002 | Batch number not blank | ERR 03 |
| V-003 | STCPRH record exists | ERR 06 |
| V-004 | STPSTS = 'N' | ERR 07 |
| V-005 | STPMTH = target period | ERR 09 |
| V-006 | SCHUAL record (user + school) | ERR 08 |
| V-007 | STPTYP = '1' | ERR 10 |

---

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Teacher Payroll Yr/Mth (PYYMM) | Derived display | Target merge period |
| Payroll Batch Number (PBTH#) | Screen field | Merge target batch |
| User number (INNUMB) | Program parameter | Merge actor |
| School number (STRNUM) | From SGM580 | Access check key |
| New flag / adjustment type | Call parameters to STC543 | 'A' / '1' |

---

## 12. Database Analysis

### 12.1 STCPRH -- Payroll Transaction Header

Chain by batch number; validates status 'N', month, type. Read-only. Definition staged.

### 12.2 SGMTRD -- Payroll Processing Dates

Chain by current YYYYMM; supplies the processing day. Read-only. Definition staged.

### 12.3 SCHUAL -- User Access Level

Chain by user + school; authority gate. Read-only. Definition staged.

### 12.4 MENUCTL -- System Control

Chain at start-up for screen text.

### 12.5 ERD Diagram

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

---

## 13. Data Flow

System date -> SGMTRD processing day -> target period (PYYMM). User + school numbers
from SGM580. Batch number from screen/search/create. Validation reads STCPRH + SCHUAL.
Merge parameters (user, period, batch) -> STC726. No writes by this module.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Batch Selection (STC725FM, record format: SCRN1)

| Area | Field | Business description |
|---|---|---|
| Line 1-2 | Titles | 'STC725' / 'Merge Teacher Relief Payment Adjustment' |
| Line 1, col 71 | SCDATE | System date |
| Line 8 | PYYMM | Teacher Payroll Yr/Mth (read-only, YYYYMM, pink) |
| Line 10 | PBTH# | Payroll Batch Number input |
| Line 14-17 | Warnings | "Please Check your leave application and relief payment details before you merge relief payment into payment batch"; blinking "VOID/CHANGE OF PAYMENT ADJUSTMENT - IS NOT ALLOW AFTER MERGE" |
| Line 20 | ERROR | Red error area |
| Line 22-23 | Hints | Cmd01 Return, Cmd03 Search Batch#, Cmd07 Accept, Cmd09 Crt New Batch# |

### 14.2 SCRN2 -- New Batch Window (record format: SCRN2)

Window (rows 4-10, cols 2-40) with asterisk border: "You have created Teacher
Adjustment", "Batch# : [PBTH# read-only]", "Cmd 07 = to Continue".

---

## 15. Reports

No reports are produced by this module.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose |
|---|---|---|---|
| STC725CL | SGM580 | 'SCH', user, 1, user no., user level, 'STC725', cancel code, school no., special level | Authority check |
| STC725CL | STC725 | user number | Launch |
| STC725 | DAT508 | date field | Century-inclusive date |
| STC725 | DAT507 | date fields, formats | Date conversion |
| STC725 | STC544 | batch no., current YYYYMM, user no. | Batch search |
| STC725 | STC543 | user no., school no., batch no., period, status, new flag 'A', command key, type '1' | Batch creation |
| STC725 | STC726 | user no., period, batch no. | Merge |

### 16.2 Display Files

STC725FM -- record formats SCRN1 (main), SCRN2 (window).

---

## 17. Error Handling

Error routine 1 (positions 15-60). Messages moved from the ERR table into the red ERROR
field with SETON 21; redisplay. Messages 01, 02, 04, 05 defined but never referenced.

---

## 18. Security

SGM580 gate (silent exit) + SCHUAL user/school authority + batch type/status/period
constraints. The merge is limited to NEW class-relief batches of the current period for
users with school access.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Calling menu] --> CLP[STC725CL]
    CLP --> AUTH[SGM580 authority check]
    CLP --> RPG[STC725]
    RPG --> D508[DAT508 date]
    RPG --> D507[DAT507 date convert]
    RPG --> S544[STC544 batch search]
    RPG --> S543[STC543 batch creation]
    RPG --> S726[STC726 merge - not staged]
```

| Level | Program | Role |
|---|---|---|
| 0 | STC725CL | Controller |
| 1 | STC725 | Selection + validation + dispatch |
| 2 | STC544, STC543, STC726, DAT507, DAT508 | Search, create, merge, dates |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[STC725CL] --> RPG[STC725]
    RPG --> DSPF[STC725FM screens]
    RPG --> PRH[STCPRH batch header]
    RPG --> TRD[SGMTRD processing dates]
    RPG --> UAL[SCHUAL user access]
    RPG --> MC[MENUCTL system control]
    RPG --> P544[STC544]
    RPG --> P543[STC543]
    RPG --> P726[STC726]
    CLP --> S580[SGM580]
```

---

## 21. Logical Architecture

CL gate -> period computation -> selection UI (search/create/typed) -> eligibility
validation -> delegated merge. Read-only module; single external write path (STC726).

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Low-moderate: ~221 lines; one loop, one validation subroutine with six sequential
checks, two delegated create/search programs.

### 23.2 Notable Patterns

- Period-roll arithmetic: ADD 1 for month increment, ADD 88 to roll month 13 into
  January of the next year on the YYYYMM numeric.
- Defensive re-check of SGMTRD on every key press (2025 change marker 25011C).
- Confirmation window (SCRN2) pattern for newly created batch numbers (2014 change).
- Command key round-trip with STC543 via the CMDKEY parameter ('KG' = confirmed).

### 23.3 Missing Documentation

- STC726 source not staged.
- STC543/STC544 behaviour documented in their own module folders (staged).
- Menu option number not confirmed from source code.

### 23.4 Commented-out / Removed Code

- Lines 38/54-56 contain `***`/`C***` separator comments only; no removed code blocks.
- Header modification history: 29 Apr 2014 (new batch# display), 110121 (warning
  message), 250121 (current-month payroll payment record check).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Availability |
|---|---|---|
| STCPRH | PF | Available (staged in _SUBPROGRAMS) |
| SGMTRD | PF | Available (staged in _SUBPROGRAMS) |
| SCHUAL | PF | Available (staged in _SUBPROGRAMS) |
| MENUCTL | PF | Available (CTLSRC) |

### A.2 Programs

| Program | Availability |
|---|---|
| STC725 / STC725CL | Available (staged) |
| SGM580 | Available (SCSRC) |
| STC543 | Available (staged in _SUBPROGRAMS) |
| STC544 | Available (staged in _SUBPROGRAMS) |
| STC726 | Not found |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC725FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

4 physical files read, 1 display file (2 record formats), 6 external programs called,
1 not found (STC726).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Role | Staged Path |
|---|---|---|
| STC725CL.CLP | Controller | 01_SOURCE_FILE\STC725_Merge_Teacher_Relief_Payment_Adjustment\STC725CL.CLP |
| STC725.RPG | Main program | 01_SOURCE_FILE\STC725_Merge_Teacher_Relief_Payment_Adjustment\STC725.RPG |
| STC725FM.DSPF | Display file | 01_SOURCE_FILE\STC725_Merge_Teacher_Relief_Payment_Adjustment\STC725FM.DSPF |

Full text in the staged source folder above; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 standard, S401-S450 batch instructions, section 9A embedded ERD added |

---

## Appendix D: Program Call Matrix

### D.1 STC725CL (1 called program)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Authority check | BIBASSRC/SCSRC (Available) |
| STC725 | Launch | Staged in this folder |

### D.2 STC725 (5 distinct callees)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Century-inclusive date | _SUBPROGRAMS |
| DAT507 | Date conversion | CTLSRC |
| STC544 | Batch search | _SUBPROGRAMS |
| STC543 | Batch creation | _SUBPROGRAMS |
| STC726 | Merge | Not found |

### D.3 Summary Statistics

8 program objects referenced (2 own + 6 distinct callees); 1 callee not found.
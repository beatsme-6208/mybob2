# Functional Specification — STC871 Merge Fixed Pay Incentive To Adj

**Document Type:** Functional Specification  
**Module:** STC871  
**Menu Title:** Merge Fixed Pay Incentive To Adj  
**Menu Number:** S400  
**System:** Music School Administration  
**AS/400 Files Downloaded:** None  
**Last Updated:** 2026-12-17  
**Status:** Final  

---

## Table of Contents
1. [Purpose and Scope](#1-purpose-and-scope)
2. [System Context](#2-system-context)
3. [Screen Specifications](#3-screen-specifications)
4. [Processing Logic](#4-processing-logic)
5. [Integration and Dependencies](#5-integration-and-dependencies)
6. [Data Files](#6-data-files)
7. [Error Handling](#7-error-handling)
8. [Business Rules](#8-business-rules)
9. [Diagrams](#9-diagrams)
10. [Appendix A — Function Key Summary](#appendix-a--function-key-summary)
11. [Appendix E — User Stories](#appendix-e--user-stories)

---

## 1. Purpose and Scope

STC871 is an interactive programme that merges **fixed-pay teacher incentive records** into a payroll adjustment batch. The user specifies an Adjustment Batch Number and an Incentive Item Month; the system validates the batch against the current payroll period and the user's school authority, then calls STC872 to execute the merge. All processing is interactive — no background job is submitted.

**In Scope:**
- Interactive merge prompt with Adjustment Batch Number and Incentive Item Month entry
- Automatic determination of current payroll period from SGMTRD
- Batch validation (existence, status, type, period match, school authority)
- F3 batch search (STC544) and F9 batch creation (STC543)
- Merge execution via STC872

**Out of Scope:**
- Actual incentive calculation (handled by upstream processes)
- Payroll batch creation for types other than `4`

---

## 2. System Context

### 2.1 Module Information

| Attribute | Value |
|-----------|-------|
| Program Name | STC871 (RPG), STC871CL (CL) |
| Display File | STC871FM |
| Calling Menu | S400 |
| Authority Check | SGM580 (SCH, level 1) |
| Payroll Period Source | SGMTRD PDAY |
| Merge Processor | STC872 |

### 2.2 User Roles

| Role | Access |
|------|--------|
| Payroll Administrator | Full access — perform incentive-to-adjustment merge |
| Unauthorised User | Denied entry at SGM580 check |

---

## 3. Screen Specifications

### 3.1 SCRN1 — Merge Teacher Incentive To Pay Adjustment

**Screen Title:** `Merge Tchr Incentive To Pay Adjustment`

#### Input Fields

| Field | Label | Length | Type | Description |
|-------|-------|--------|------|-------------|
| PBTH# | Adjustment Batch # | Variable | Character | Target adjustment batch number |
| ITMYM | Incentive Item Month | 6 | Numeric | Incentive month in YYYYMM format |

#### Display-Only Information
- The current active payroll period (PYYMM) is derived from SGMTRD on entry and displayed for reference.

#### Function Keys

| Key | Label | Action |
|-----|-------|--------|
| F1 | Return | Exit to calling menu |
| F3 | Search Batch | Open STC544 batch search |
| F7 | Accept | Validate all fields and execute merge |
| F9 | Create Batch | Call STC543 to create a new type `4` adjustment batch |

---

### 3.2 SCRN2 — New Batch Created Pop-up

Displayed after a new batch is created via F9. Shows the newly created batch number. The user acknowledges this screen to return to SCRN1 with the batch number pre-populated.

---

## 4. Processing Logic

### 4.1 Entry and Authorisation

1. STC871CL calls SGM580 with application `SCH`, level `1`.
2. If authority check fails, the user is returned to the menu.
3. STC871CL calls date utilities (DAT507, DAT508, SGM525, DAT506) for session parameters.
4. STC871CL calls STC871 (RPG interactive program) passing INNBR.

### 4.2 Screen Initialisation

1. On first display, STC871 reads MENUCTL for session context.
2. STC871 reads SGMTRD to retrieve PDAY and derives the current PYYMM.
3. If SGMTRD is not found, Error 05 is raised immediately and processing cannot continue.

### 4.3 F3 Batch Search

Pressing F3 suspends SCRN1 and calls STC544 (batch search). The selected batch number is returned and populated in the PBTH# field.

### 4.4 F9 Create New Batch

1. Pressing F9 calls STC543 to create a new adjustment batch of type `4` for the current PYYMM.
2. After creation, SCRN2 (pop-up) is displayed showing the new batch number.
3. The user acknowledges SCRN2 and returns to SCRN1 with the new batch number populated.

### 4.5 F7 Accept — Validation Sequence (CHKACC subroutine)

Validation is performed in the following order:

| Step | Validation | Error on Fail |
|------|-----------|---------------|
| 1 | PBTH# not blank | Error 01 |
| 2 | PBTH# exists in STCPRH | Error 08 |
| 3 | Batch status = `N` (New) | Error 02 |
| 4 | SGM527 school authority | Error 03 |
| 5 | Batch PYYMM matches current period | Error 04 |
| 6 | Batch type = `4` (Incentive Adjustment) | Error 05 |
| 7 | ITMYM not blank | Error 06 |
| 8 | ITMYM valid YYYYMM format | Error 07 |

If any validation fails, the error is displayed on SCRN1 and the user must correct the input.

### 4.6 Merge Execution

1. If all validations pass, STC871 calls **STC872** with:
   - `INNUMB` — Installation Number
   - `PYYMM` — Current active payroll period (from SGMTRD)
   - `ITMYM` — Incentive Item Month
   - `PBTH#` — Adjustment Batch Number
2. STC872 performs the actual merge of incentive records into the adjustment batch.
3. After STC872 returns, the user is returned to the calling menu.

### 4.7 F1 Return

Pressing F1 exits without executing the merge and returns the user to the calling menu.

---

## 5. Integration and Dependencies

| Program / File | Type | Purpose |
|----------------|------|---------|
| SGM580 | Program | Application-level authority check |
| MENUCTL | Logical File | Session context (menu identity) |
| SGMTRD | Physical File | System master — provides PDAY for PYYMM derivation |
| STCPRH | Physical File | Payroll header — batch validation |
| SGM527 | Program | School-level authority check |
| STC544 | Program | F3 batch search |
| STC543 | Program | F9 create new type `4` adjustment batch |
| STC872 | Program | Executes the incentive-to-adjustment merge |
| DAT507 | Program | Date utility |
| DAT508 | Program | Date utility |
| SGM525 | Program | Session parameter passing |
| DAT506 | Program | Date utility |

---

## 6. Data Files

| File | Access | Key | Usage |
|------|--------|-----|-------|
| MENUCTL | Read | Session key | Menu context on initialisation |
| SGMTRD | Read | Master key | Retrieve PDAY to derive current PYYMM |
| STCPRH | Read | Batch Number | Validate batch existence, status, type, PYYMM, school |

---

## 7. Error Handling

| Code | Field / Context | Message Text | Action |
|------|----------------|-------------|--------|
| 01 | PBTH# | Batch number cannot be blank | Return to SCRN1 |
| 02 | PBTH# | Batch is not a New adjustment batch | Return to SCRN1 |
| 03 | PBTH# | Not authorised for this school | Return to SCRN1 |
| 04 | PBTH# | Batch does not belong to the current payroll period | Return to SCRN1 |
| 05 | PBTH# / Startup | Not an incentive batch type / SGMTRD not found | Return to SCRN1 |
| 06 | ITMYM | Incentive Item Month cannot be blank | Return to SCRN1 |
| 07 | ITMYM | Incentive Item Month is not a valid YYYYMM | Return to SCRN1 |
| 08 | PBTH# | Batch number does not exist | Return to SCRN1 |

---

## 8. Business Rules

| Rule ID | Description |
|---------|-------------|
| BR-STC871-001 | Payroll period (PYYMM) determined automatically from SGMTRD PDAY; not entered by user |
| BR-STC871-002 | Adjustment Batch Number must not be blank |
| BR-STC871-003 | Batch must exist in STCPRH |
| BR-STC871-004 | Batch must have status `N` (New) |
| BR-STC871-005 | Batch must be of type `4` (Incentive Adjustment) |
| BR-STC871-006 | Batch PYYMM must match the current active payroll period |
| BR-STC871-007 | User must hold school authority for the batch's school (SGM527) |
| BR-STC871-008 | Incentive Item Month (ITMYM) must not be blank |
| BR-STC871-009 | Incentive Item Month must be a valid YYYYMM |
| BR-STC871-010 | F3 opens STC544 for batch search; F9 opens STC543 to create a type `4` batch |
| BR-STC871-011 | Merge is executed interactively via STC872; no background job is submitted |

---

## 9. Diagrams

### 9.1 Process Flow

```mermaid
flowchart TD
    A([Start: User Opens STC871]) --> B[SGM580 Authority Check]
    B -->|Fail| Z1([Denied: Return to Menu])
    B -->|Pass| C[Read SGMTRD — Get PDAY / PYYMM]
    C -->|Not Found| E05[Error 05 — Cannot Proceed]
    C -->|Found| D[Display SCRN1]
    D --> E{User Action}
    E -->|F1 Return| Z2([Exit to Menu])
    E -->|F3 Search| F[STC544 Batch Search]
    F --> D
    E -->|F9 Create Batch| G[STC543 Create Adj Batch Type 4]
    G --> H[SCRN2 Show New Batch Number]
    H --> D
    E -->|F7 Accept| I[Validate PBTH# not blank]
    I -->|Blank| Err01[Error 01 — Return to SCRN1]
    Err01 --> D
    I -->|Not Blank| J[Check STCPRH — Batch Exists]
    J -->|Not Found| Err08[Error 08 — Batch not exist]
    Err08 --> D
    J -->|Found| K[Check Status = N]
    K -->|Not N| Err02[Error 02 — Not New batch]
    Err02 --> D
    K -->|N| L[SGM527 School Authority Check]
    L -->|Not Auth| Err03[Error 03 — Not Authorised]
    Err03 --> D
    L -->|Auth| M[Check Batch PYYMM matches current]
    M -->|Mismatch| Err04[Error 04 — Wrong period]
    Err04 --> D
    M -->|Match| N2[Check Batch Type = 4]
    N2 -->|Not 4| Err05b[Error 05 — Not incentive type]
    Err05b --> D
    N2 -->|Type 4| O[Validate ITMYM not blank]
    O -->|Blank| Err06[Error 06 — ITMYM blank]
    Err06 --> D
    O -->|Not Blank| P[Validate ITMYM format]
    P -->|Invalid| Err07[Error 07 — Invalid format]
    Err07 --> D
    P -->|Valid| Q[Call STC872 INNUMB PYYMM ITMYM PBTH#]
    Q --> Z3([Return to Menu])
```

### 9.2 Entity Relationship Diagram

```mermaid
erDiagram
    SystemMaster_SGMTRD {
        string RECORD_KEY PK
        date PDAY "Active payroll day"
        string PAYROLL_YM "Derived PYYMM"
    }

    PayrollHeader_STCPRH {
        string BATCH_NBR PK
        string SCHOOL_CODE
        string STATUS "N=New"
        string BATCH_TYPE "4=Incentive Adj"
        string PAYROLL_YM
    }

    IncentiveSource_ITMRECORDS {
        string INSTALL_NBR PK
        string INCENTIVE_YM PK
        string TEACHER_ID
        decimal INCENTIVE_AMT
    }

    MergeTarget_STC872 {
        string INSTALL_NBR
        string PAYROLL_YM
        string INCENTIVE_YM
        string BATCH_NBR
    }

    SystemMaster_SGMTRD ||--|| PayrollHeader_STCPRH : "PYYMM must match"
    PayrollHeader_STCPRH ||--o{ IncentiveSource_ITMRECORDS : "batch receives merged incentives"
    PayrollHeader_STCPRH ||--|| MergeTarget_STC872 : "passed to STC872 for merge"
    IncentiveSource_ITMRECORDS ||--o{ MergeTarget_STC872 : "merged by ITMYM"
```

### 9.3 Call Hierarchy

```mermaid
flowchart LR
    STC871CL --> SGM580
    STC871CL --> STC871
    STC871 --> MENUCTL[(MENUCTL)]
    STC871 --> SGMTRD[(SGMTRD)]
    STC871 --> STCPRH[(STCPRH)]
    STC871 --> SGM527
    STC871 --> STC544
    STC871 --> STC543
    STC871 --> STC872
    STC871CL --> DAT507
    STC871CL --> DAT508
    STC871CL --> SGM525
    STC871CL --> DAT506
```

### 9.4 Component Graph

```mermaid
graph TD
    UI1[SCRN1 Merge Prompt\nSTC871FM]
    UI2[SCRN2 New Batch Pop-up\nSTC871FM]
    CL[CL Controller\nSTC871CL]
    RPG[RPG Interactive\nSTC871]
    AUTH[Authority Check\nSGM580]
    SYSM[(System Master\nSGMTRD)]
    PRHHDR[(Payroll Header\nSTCPRH)]
    MENUC[(Menu Control\nMENUCTL)]
    SCHAUTH[School Authority\nSGM527]
    SRCH[Batch Search\nSTC544]
    CREATE[Create Batch\nSTC543]
    MERGE[Merge Processor\nSTC872]
    DATEUTIL[Date Utilities\nDAT507/DAT508/DAT506]
    SESSION[Session Params\nSGM525]

    CL --> AUTH
    CL --> RPG
    CL --> DATEUTIL
    CL --> SESSION
    RPG --> UI1
    RPG --> UI2
    RPG --> SYSM
    RPG --> MENUC
    RPG --> PRHHDR
    RPG --> SCHAUTH
    RPG --> SRCH
    RPG --> CREATE
    RPG --> MERGE
```

---

## Appendix A — Function Key Summary

| Key | Screen | Action |
|-----|--------|--------|
| F1 | SCRN1 | Return to menu |
| F3 | SCRN1 | Open batch search (STC544) |
| F7 | SCRN1 | Accept — validate and execute merge |
| F9 | SCRN1 | Create new type `4` adjustment batch (STC543) |

---

## Appendix E — User Stories

### US-STC871-001 — Access the Merge Screen

**As a** Payroll Administrator,  
**I want to** open the Merge Teacher Incentive To Pay Adjustment screen,  
**So that** I can initiate the incentive merge for the current payroll period.

**Acceptance Criteria:**
- AC1: The system verifies the user holds application-level authority before displaying the screen.
- AC2: Users without authority are redirected to the menu without accessing the screen.
- AC3: The system automatically retrieves the current active payroll period from SGMTRD using PDAY.
- AC4: If SGMTRD is not found, an error is displayed and the screen cannot be used.

---

### US-STC871-002 — Enter Adjustment Batch Number

**As a** Payroll Administrator,  
**I want to** enter an Adjustment Batch Number,  
**So that** incentive records are merged into the correct batch.

**Acceptance Criteria:**
- AC1: Blank batch number displays Error 01.
- AC2: Non-existent batch number displays Error 08.
- AC3: Batch with status not `N` displays Error 02.
- AC4: Batch with type not `4` displays Error 05.
- AC5: Batch with wrong PYYMM displays Error 04.
- AC6: Unauthorised school displays Error 03.

---

### US-STC871-003 — Search for an Existing Batch

**As a** Payroll Administrator,  
**I want to** use F3 to search for a batch,  
**So that** I can find the correct batch without typing the number.

**Acceptance Criteria:**
- AC1: F3 opens STC544 batch search.
- AC2: Selecting a batch populates PBTH# on SCRN1.

---

### US-STC871-004 — Create a New Adjustment Batch

**As a** Payroll Administrator,  
**I want to** use F9 to create a new incentive adjustment batch,  
**So that** I have a target batch ready when none exists.

**Acceptance Criteria:**
- AC1: F9 opens STC543 to create a type `4` batch.
- AC2: SCRN2 displays the new batch number.
- AC3: New batch number is auto-populated in PBTH# on SCRN1.

---

### US-STC871-005 — Enter Incentive Item Month

**As a** Payroll Administrator,  
**I want to** enter the Incentive Item Month,  
**So that** only the correct month's incentives are merged.

**Acceptance Criteria:**
- AC1: Blank ITMYM displays Error 06.
- AC2: Invalid format displays Error 07.

---

### US-STC871-006 — Execute Merge

**As a** Payroll Administrator,  
**I want to** press F7 to execute the merge,  
**So that** teacher incentive records are incorporated into the adjustment batch.

**Acceptance Criteria:**
- AC1: F7 triggers all validations in sequence.
- AC2: On pass, STC872 is called with INNUMB, PYYMM, ITMYM, PBTH#.
- AC3: After merge, system returns to menu.

---

### US-STC871-007 — Return to Menu

**As a** Payroll Administrator,  
**I want to** press F1 to cancel,  
**So that** I can exit without performing a merge.

**Acceptance Criteria:**
- AC1: F1 exits to menu without executing the merge.

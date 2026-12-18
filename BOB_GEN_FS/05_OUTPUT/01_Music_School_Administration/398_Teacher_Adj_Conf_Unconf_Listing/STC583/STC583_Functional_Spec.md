# Functional Specification — STC583 Teacher Adjustment Confirm/Unconfirm Listing

**Document Type:** Functional Specification  
**Module:** STC583  
**Menu Title:** Teacher Adj Conf/Unconf Listing  
**Menu Number:** S398  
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

STC583 provides a minimal interactive print prompt for the **Teacher Adjustment Confirm/Unconfirm Listing**. The module allows Payroll Administrators to specify a Payroll Year/Month and a status filter (Confirm or Unconfirm), and submits a background print job (STC584 as job STC540) to produce the listing.

**In Scope:**
- Print prompt with Payroll Year/Month and Status entry
- Application-level authority check
- Background job submission (STC584 as STC540)
- Job-queue notification

**Out of Scope:**
- Actual report generation (handled by STC584)
- Payroll calculation or adjustment creation

---

## 2. System Context

### 2.1 Module Information

| Attribute | Value |
|-----------|-------|
| Program Name | STC583 (RPG), STC583CL (CL) |
| Display File | STC583FM |
| Calling Menu | S398 |
| Authority Check | SGM580 (SCH, level 1) |
| Menu Key | MENU16 — 8228 |
| Batch Program | STC584 submitted as job STC540 |

### 2.2 User Roles

| Role | Access |
|------|--------|
| Payroll Administrator | Full access — enter prompt and submit job |
| Unauthorised User | Denied entry at SGM580 check |

---

## 3. Screen Specifications

### 3.1 SCRN1 — Teacher Adjustment Confirm/Unconfirm Listing

**Screen Title:** `Teacher Adjustment Confirm/Unconfirm Rp`

#### Input Fields

| Field | Label | Length | Type | Description |
|-------|-------|--------|------|-------------|
| PYYMM | Payroll Year/Month | 6 | Numeric | Target payroll period in YYYYMM format |
| STS | Printing For | 1 | Character | Status filter: `C` = Confirm, `U` = Unconfirm |

#### Display Behaviour
- Both fields are blank on entry.
- Error messages are shown inline adjacent to the offending field.
- After a successful submission, the user is returned to the menu.

#### Function Keys

| Key | Label | Action |
|-----|-------|--------|
| F1 | Return | Exit to calling menu without submitting |
| F7 | Accept | Validate all fields and submit print job |

---

## 4. Processing Logic

### 4.1 Entry and Authorisation

1. STC583CL calls SGM580 with application `SCH`, level `1`.
2. If authority check fails, the user is returned to the menu.
3. If authority check passes, MENU16 validates menu option key `8228`.
4. Date utilities (DAT507, DAT508, SGM525, DAT506) are called by the CL for session date parameters.
5. STC583CL calls STC583 (RPG interactive program) passing PYYMM, STS, KEY1.

### 4.2 F7 Accept — Validation Sequence

Validation is performed in the following order:

| Step | Validation | Error on Fail |
|------|-----------|---------------|
| 1 | PYYMM not a future month | Error 01 |
| 2 | PYYMM valid YYYYMM format | Error 02 |
| 3 | PYYMM not blank | Error 03 |
| 4 | STS not blank | Error 04 |
| 5 | STS must be `C` or `U` | Error 05 |

If any validation fails, the error is displayed on screen and the user is returned to SCRN1 for correction.

### 4.3 Job Submission

1. If all validations pass, STC583CL submits STC584 as batch job **STC540** with parameters:
   - `PYYMMC` — Payroll Year/Month (character form)
   - `STS` — Status filter (C or U)
2. MSGJOBQ is called to send a job-queue notification message referencing `STC584`.
3. The user is returned to the calling menu.

### 4.4 F1 Return

Pressing F1 exits without submitting a job and returns the user to the calling menu.

---

## 5. Integration and Dependencies

| Program / File | Type | Purpose |
|----------------|------|---------|
| SGM580 | Program | Application-level authority check |
| MENU16 | Program | Menu option key validation (8228) |
| DAT507 | Program | Date utility — CL session date processing |
| DAT508 | Program | Date utility — CL session date processing |
| SGM525 | Program | Session parameter passing |
| DAT506 | Program | Date utility — CL session date processing |
| STC584 | Program | Print program (batch, submitted as STC540) |
| MSGJOBQ | Program | Job-queue submission notification |

---

## 6. Data Files

No physical or logical database files are directly accessed by STC583 or STC583CL during the interactive prompt session. All data access is handled by STC584 during batch execution.

---

## 7. Error Handling

| Code | Field | Message Text | Action |
|------|-------|-------------|--------|
| 01 | PYYMM | Future payroll month — cannot print | Return to SCRN1 |
| 02 | PYYMM | Invalid YYYYMM format | Return to SCRN1 |
| 03 | PYYMM | Payroll Year/Month cannot be blank | Return to SCRN1 |
| 04 | STS | Printing For cannot be blank | Return to SCRN1 |
| 05 | STS | Must be C (Confirm) or U (Unconfirm) | Return to SCRN1 |

---

## 8. Business Rules

| Rule ID | Description |
|---------|-------------|
| BR-STC583-001 | Payroll Year/Month must not be a future month |
| BR-STC583-002 | Payroll Year/Month must not be blank |
| BR-STC583-003 | Payroll Year/Month must be a valid YYYYMM format |
| BR-STC583-004 | Printing Status (STS) must not be blank |
| BR-STC583-005 | Printing Status must be `C` (Confirm) or `U` (Unconfirm) only |
| BR-STC583-006 | Print job STC584 submitted as background job STC540; user notified via MSGJOBQ |

---

## 9. Diagrams

### 9.1 Process Flow

```mermaid
flowchart TD
    A([Start: User Opens STC583]) --> B[SGM580 Authority Check]
    B -->|Fail| Z1([Denied: Return to Menu])
    B -->|Pass| C[Display SCRN1]
    C --> D{User Action}
    D -->|F1 Return| Z2([Exit to Menu])
    D -->|F7 Accept| E[Validate PYYMM — not future]
    E -->|Future| F[Error 01 — Return to SCRN1]
    F --> C
    E -->|Valid| G[Validate PYYMM — not blank]
    G -->|Blank| H[Error 03 — Return to SCRN1]
    H --> C
    G -->|Not Blank| I[Validate PYYMM format]
    I -->|Invalid| J[Error 02 — Return to SCRN1]
    J --> C
    I -->|Valid| K[Validate STS not blank]
    K -->|Blank| L[Error 04 — Return to SCRN1]
    L --> C
    K -->|Not Blank| M[Validate STS is C or U]
    M -->|Invalid| N[Error 05 — Return to SCRN1]
    N --> C
    M -->|Valid| O[Submit STC584 as STC540]
    O --> P[MSGJOBQ Notify User]
    P --> Z3([Return to Menu])
```

### 9.2 Entity Relationship Diagram

```mermaid
erDiagram
    PrintPrompt_STC583 {
        string PAYROLL_YM
        string STATUS
    }

    PrintJob_STC540 {
        string JOB_NAME
        string PAYROLL_YM
        string STATUS
    }

    PrintPrompt_STC583 ||--o| PrintJob_STC540 : "submits on valid input"
```

### 9.3 Call Hierarchy

```mermaid
flowchart LR
    STC583CL --> SGM580
    STC583CL --> STC583
    STC583CL --> MENU16
    STC583CL --> DAT507
    STC583CL --> DAT508
    STC583CL --> SGM525
    STC583CL --> DAT506
    STC583CL --> SBMJOB_STC540[SBMJOB STC584 as STC540]
    STC583CL --> MSGJOBQ
```

### 9.4 Component Graph

```mermaid
graph TD
    UI[SCRN1 Print Prompt\nSTC583FM]
    CL[CL Controller\nSTC583CL]
    RPG[RPG Interactive\nSTC583]
    AUTH[Authority Check\nSGM580]
    MENUV[Menu Validation\nMENU16]
    DATEUTIL[Date Utilities\nDAT507 / DAT508 / DAT506]
    SESSION[Session Params\nSGM525]
    BATCH[Print Job STC584\nas Job STC540]
    NOTIFY[Job Notification\nMSGJOBQ]

    CL --> AUTH
    CL --> RPG
    CL --> MENUV
    CL --> DATEUTIL
    CL --> SESSION
    RPG --> UI
    CL --> BATCH
    CL --> NOTIFY
```

---

## Appendix A — Function Key Summary

| Key | Screen | Action |
|-----|--------|--------|
| F1 | SCRN1 | Return to menu |
| F7 | SCRN1 | Accept — validate and submit print job |

---

## Appendix E — User Stories

### US-STC583-001 — Access the Print Prompt

**As a** Payroll Administrator,  
**I want to** open the Teacher Adjustment Confirm/Unconfirm Listing screen,  
**So that** I can initiate the listing for a specific payroll period.

**Acceptance Criteria:**
- AC1: The system verifies the user holds application-level authority before displaying the screen.
- AC2: Users without authority are redirected to the menu without accessing the screen.
- AC3: Both fields are blank on entry.

---

### US-STC583-002 — Enter Payroll Year/Month

**As a** Payroll Administrator,  
**I want to** enter a Payroll Year/Month,  
**So that** I can specify the payroll period for the listing.

**Acceptance Criteria:**
- AC1: The field accepts a six-digit year-month value (YYYYMM format).
- AC2: If blank, the system displays an error and does not proceed.
- AC3: If invalid format, the system displays an error and does not proceed.
- AC4: If a future month, the system displays an error and does not proceed.

---

### US-STC583-003 — Select Printing Status

**As a** Payroll Administrator,  
**I want to** specify whether I want the Confirmed or Unconfirmed listing,  
**So that** only the relevant adjustment records are included.

**Acceptance Criteria:**
- AC1: Entering `C` selects the Confirmed listing.
- AC2: Entering `U` selects the Unconfirmed listing.
- AC3: Blank STS displays an error.
- AC4: Any value other than C or U displays an error.

---

### US-STC583-004 — Submit Print Job

**As a** Payroll Administrator,  
**I want to** press F7 to submit the print job,  
**So that** the listing is generated in the background.

**Acceptance Criteria:**
- AC1: F7 triggers all validations.
- AC2: On pass, STC584 is submitted as job STC540.
- AC3: User receives job-queue notification.
- AC4: System returns to menu after submission.

---

### US-STC583-005 — Return to Menu

**As a** Payroll Administrator,  
**I want to** press F1 to cancel,  
**So that** I can exit without submitting.

**Acceptance Criteria:**
- AC1: F1 exits to menu without submitting.

# SRM536 — Studio Booking Extract By Period: Complete Functional Specification

**Document Version:** 1.0  
**Standard:** v2 Business View  
**Module:** Studio Booking Extract By Period  
**Primary Program:** SRM536  
**Generated:** 2026-12-16

---

## Section 1: Executive Summary

The Studio Booking Extract By Period module allows school staff to extract studio booking data for a specified date range. The user enters a date from and date to (in DD/MM/YYYY format). Both dates are validated before the batch job is submitted. The report is submitted to the standard scheduling batch queue (MENU16 option 8228 — a different queue from the typical 9322 used by other studio modules). No multi-select helper screens are used — this module uses a single simple parameter screen.

| Source File | Type | Purpose |
|---|---|---|
| SRM536CL.clp | CL | Entry controller — calls RPG |
| SRM536.rpg | RPG | Parameter entry and batch submission |
| SRM536FM.dspf | DDS | Display file — date range entry screen |

---

## Section 2: Program Overview

| Attribute | SRM536CL | SRM536 |
|---|---|---|
| Program Type | CL | RPG (OPM) |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | 30/05/2025 | 30/05/2025 |
| Author | Janice Tay | Janice Tay |
| Purpose | Entry controller; call SRM536 | Parameter screen; date validation; submit SRM535JQ |
| Entry Parameters | None | None |
| Files Accessed | — | SRM536FM, MENUCTL, MENUPRF |
| External Calls | SRM536 | DAT507, SGM525, DAT506, MENU16, SBMJOB, MSGJOBQ |

---

## Section 3: Functional Specification

### 3.1 CL Entry (SRM536CL)

| Field | Description |
|---|---|
| Function Name | Entry Controller |
| Trigger | Menu selection |
| Processing | Calls SRM536 directly. No work file allocation, no authentication — this CL is a minimal entry wrapper. |
| Programs Called | SRM536 |

### 3.2 Parameter Entry and Date Validation (SRM536)

| Field | Description |
|---|---|
| Function Name | Date Range Entry and Validation |
| Trigger | Program entry |
| Processing | 1. Displays the date range entry screen. 2. User enters Date From and Date To in DD/MM/YYYY format. Both are mandatory. 3. Date From is validated: DAT507 converts DMY to YMD; SGM525 checks date format validity; DAT506 checks year range. 4. Same three validations are applied to Date To. 5. If any validation fails, an error message is shown and the user is prompted to re-enter. 6. On successful validation of both dates, converts each to 8-character YYYYMMDD strings. 7. Retrieves the target job queue from MENU16 option 8228. 8. Submits SRM535JQ to the batch job queue using SBMJOB, passing the from and to date strings. 9. Calls MSGJOBQ with message 'SRM535JQ' to notify the user. |
| Files Used | MENUCTL (read), MENUPRF (read) |
| Programs Called | DAT507, SGM525, DAT506, MENU16, SBMJOB, MSGJOBQ |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Entry Controller | Launch parameter screen | — | — | SRM536 |
| Parameter Screen | Collect and validate date range; submit job | Date From, Date To (DDMMYYYY) | Batch job submitted | DAT507, SGM525, DAT506, MENU16, SBMJOB, MSGJOBQ |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[User launches SRM536 from menu] --> B[SRM536CL calls SRM536]
    B --> C[Display date range entry screen]
    C --> D[User enters Date From DDMMYYYY]
    D --> E[Validate Date From via DAT507 SGM525 DAT506]
    E --> F{Date From valid}
    F -- No --> G[Show error - re-enter]
    G --> D
    F -- Yes --> H[User enters Date To DDMMYYYY]
    H --> I[Validate Date To via DAT507 SGM525 DAT506]
    I --> J{Date To valid}
    J -- No --> K[Show error - re-enter]
    K --> H
    J -- Yes --> L[Convert dates to YYYYMMDD strings]
    L --> M[Get job queue from MENU16 option 8228]
    M --> N[SBMJOB: submit SRM535JQ with date range]
    N --> O[MSGJOBQ: notify SRM535JQ]
    O --> Z[Exit to menu]
    N -.->|Batch| P[SRM535JQ - extract studio bookings]
```

### Numbered Workflow

1. User launches SRM536 from the menu.
2. SRM536CL calls SRM536 — no authentication or work file setup.
3. The date range entry screen is displayed.
4. User enters Date From in DD/MM/YYYY format.
5. DAT507 converts the date from DMY to YMD. SGM525 validates date format. DAT506 validates year range.
6. If any validation fails, an error is shown and the user must re-enter.
7. Same three validations are applied to Date To.
8. Both validated dates are converted to 8-character YYYYMMDD strings for the batch job.
9. MENU16 option 8228 provides the target job queue (note: 8228, not the 9322 used by other studio modules).
10. SBMJOB submits SRM535JQ to the job queue with the from/to date strings.
11. MSGJOBQ sends notification 'SRM535JQ'.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| Date From invalid (DAT507 / SGM525 / DAT506) | Error displayed; user must re-enter Date From |
| Date To invalid (same validations) | Error displayed; user must re-enter Date To |
| Both dates valid | Convert to YYYYMMDD; proceed to submit |
| User presses F3 or F12 | Exit without submitting |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Date From | Blank / invalid | Entry | Error shown; re-entry required |
| Date From | Valid YYYYMMDD | Validation passes | Proceed to Date To |
| Date To | Blank / invalid | Entry | Error shown; re-entry required |
| Date To | Valid YYYYMMDD | Validation passes | Proceed to submit |

---

## Section 8: Business Rules

| ID | Rule | Source Location |
|---|---|---|
| BR-001 | Both Date From and Date To are mandatory — the extraction cannot proceed without both. | SRM536 — parameter screen validation |
| BR-002 | Dates are entered in DD/MM/YYYY format and must pass three validations: format check (DAT507), date validity (SGM525), and year range check (DAT506). | SRM536 — validation chain |
| BR-003 | This module uses job queue option 8228 from MENU16 (the standard SCSRC batch queue), unlike other studio download modules which use option 9322. | SRM536 — MENU16 option 8228 |
| BR-004 | No program-level authentication is applied — access is controlled at menu level only. | SRM536CL — no SGM580 call |
| BR-005 | The batch job notification message is 'SRM535JQ' — referencing the submitted job wrapper CL name. | SRM536 — MSGJOBQ call |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| Date From — format | DAT507 conversion fails | Error displayed; re-entry required |
| Date From — date validity | SGM525 returns invalid | Error displayed; re-entry required |
| Date From — year range | DAT506 returns out-of-range | Error displayed; re-entry required |
| Date To — same three checks | Same as Date From | Same error/re-entry pattern |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files |
|---|---|---|---|
| Studio Booking | Individual studio booking record within the extract period | Booking date, student, room, charge, booking mode | Batch source files (not in this interactive module) |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| MENUCTL | PF | Yes | No | No | No | Menu navigation |
| MENUPRF | PF | Yes | No | No | No | User identity |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu | SRM536CL | Program launch |
| 2 | SRM536CL | SRM536 | None (no parameters) |
| 3 | User input | SRM536 | Date From (DDMMYYYY), Date To (DDMMYYYY) |
| 4 | DAT507 | SRM536 | DMY to YMD conversion result |
| 5 | SGM525 | SRM536 | Date format validity flag |
| 6 | DAT506 | SRM536 | Year range validity flag |
| 7 | MENU16 | SRM536 | Job queue name (option 8228) |
| 8 | SRM536 | SBMJOB | SRM535JQ, Date From YYYYMMDD, Date To YYYYMMDD |
| 9 | SBMJOB | Job queue | Batch extraction job submitted |

---

## Section 13: User Interface Analysis

### Parameter Screen (SRM536FM — green-screen title: 'STUDIO BOOKING EXTRACT BY PERIOD')

**Key Fields:**
| Field | Type | I/O | Description |
|---|---|---|---|
| Date From | Alphanumeric (DDMMYYYY) | Input | Extract start date — mandatory |
| Date To | Alphanumeric (DDMMYYYY) | Input | Extract end date — mandatory |

**Function Keys:**
| Key | Function |
|---|---|
| F3 | Exit without submitting |
| F12 | Return to previous screen |
| Enter | Validate and submit |

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Studio Booking Extract | Batch job SRM535JQ | SRM535JQ / SRM535 | Studio booking records within the specified date range |

---

## Section 15: External Interfaces

**Program Calls:**
| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SRM536 | SRM536CL | Parameter screen and job submission | None |
| DAT507 | SRM536 | Convert DMY date to YMD | Date value |
| SGM525 | SRM536 | Validate date format | Date value |
| DAT506 | SRM536 | Check year range validity | Date value |
| MENU16 | SRM536 | Get job queue for option 8228 | Returns job queue name |
| SBMJOB | SRM536 | Submit batch extraction | SRM535JQ, date from, date to |
| MSGJOBQ | SRM536 | Notify user | 'SRM535JQ' |

**Display Files:**
| Display File | Used By | Purpose |
|---|---|---|
| SRM536FM | SRM536 | Date range parameter screen |

---

## Section 16: Error Handling

Date validation errors are caught and displayed inline on the parameter screen. The user must correct the date before the program proceeds to submission.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| Menu-level access | Menu profile | No program-level SGM580 authentication |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Calling menu | — | SRM536CL |
| 1 | SRM536CL | Menu | SRM536 |
| 2 | SRM536 | SRM536CL | DAT507, SGM525, DAT506, MENU16, SBMJOB, MSGJOBQ |
| 3 | SRM535JQ | SBMJOB (batch) | SRM535 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU[Calling Menu] --> SRM536CL
    SRM536CL --> SRM536[SRM536 Param Screen]
    SRM536 --> DAT507[DAT507 DMY to YMD]
    SRM536 --> SGM525[SGM525 Date Format Check]
    SRM536 --> DAT506[DAT506 Year Range Check]
    SRM536 --> MENU16[MENU16 Job Queue 8228]
    SRM536 --> SBMJOB[SBMJOB Submit]
    SRM536 --> MSGJOBQ[MSGJOBQ Notify]
    SBMJOB -.->|batch| SRM535JQ[SRM535JQ Batch CL]
    SRM535JQ --> SRM535[SRM535 Extract]
```

**Component Dependency Table:**
| Component | Depends On |
|---|---|
| SRM536CL | SRM536 |
| SRM536 | DAT507, SGM525, DAT506, MENU16, SBMJOB, MSGJOBQ, MENUCTL, MENUPRF |
| SRM535 | Studio booking data files |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SRM536FM | Date range entry screen |
| Business Logic | SRM536 | Date validation chain; job submission |
| Validation | DAT507, SGM525, DAT506 | Three-stage date format and range validation |
| Data Access | MENUCTL, MENUPRF | Reference file access |
| Batch Execution | SRM535JQ, SRM535 | Background extraction job |
| Database | BIBASSRC/SCSRC | IBM i physical and logical files |

---

## Section 21: Mermaid Diagrams

| Figure | Description |
|---|---|
| Fig 1 | Process flow — Section 5 |
| Fig 2 | Component dependency graph — Section 19 |
| Fig 3 | Entity relationship diagram — SRM536-ERD.md |

---

## Section 22: Technical Observations

**Hard-coded Values:**
- Job queue retrieved from MENU16 option 8228 (unusual — most studio modules use 9322)
- MSGJOBQ message 'SRM535JQ' references the batch CL name directly
- DD/MM/YYYY input format is fixed by the display file

**Obsolete Techniques:**
- OPM RPG fixed-format source
- Indicator-driven date validation

---

## Appendix A: Dependency Inventory

### A.1 Database Files
| Object | Type | Available | Notes |
|---|---|---|---|
| MENUCTL | PF | Available (CTLSRC) | Menu navigation |
| MENUPRF | PF | Available (CTLSRC) | Menu user profile |

### A.2 Programs
| Object | Type | Available | Notes |
|---|---|---|---|
| DAT507 | RPG | Available (CTLSRC) | Date conversion — DMY to YMD |
| SGM525 | RPG | Available (SCSRC) | Date format validation |
| DAT506 | RPG | Available (CTLSRC) | Year range check |
| MENU16 | CL/RPG | Available (CTLSRC) | Job queue retrieval |
| MSGJOBQ | RPG | Available (CTLSRC) | Job notification |
| SRM535 | RPG | Available | Batch extraction program |

### A.3 Display Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SRM536FM | DSPF | Available | Date range parameter screen |

### A.6 Summary
| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 2 | 2 | 0 |
| Programs | 6 | 6 | 0 |
| Display Files | 1 | 1 | 0 |
| Printer Files | 0 | 0 | 0 |

# FOC/Discount Student Registration
## Business Rules Wiki

**Module:** FOC/Discount Student Registration
**Primary Program:** SST617CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## Section 1: System Overview

This module handles the registration of students for free-of-charge (FOC) or discounted courses. It is a two-phase process: the user completes a registration form on Screen 1, then the controller submits a background batch job (SEN501JQ) to process the registration. Work files are used to pass data between the interactive and batch phases.

| Program | Type | Purpose |
|---|---|---|
| SST617CL | CL Controller | Authenticates; manages work file lifecycle; calls SST617 and submits SEN501JQ |
| SST617 | RPG OPM | Main registration screen (2067 lines) |
| SEN501JQ | CL | Background job queue program for FOC/discount registration processing |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | 6 | SST617CL |

Authentication: SGM580 (SCH, min level 1, program ref 'SST617'). Terminates if CANCOD != 'OK'.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and Access Registration Screen | P0 |
| US-002 | Register a Student for a FOC or Discounted Course | P0 |
| US-003 | Submit Registration for Background Processing | P0 |
| US-004 | Cancel Registration and Clear Work File | P1 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
SGM580 authentication required. If CANCOD != 'OK', program terminates.

### BR-002: Work File Isolation via MBRGET/ADDMBR Pattern
Each registration session uses a unique member name (MBRGET) for WRKSST work file. This prevents conflicts between concurrent users.

### BR-003: Interactive Registration Screen Collects Registration Data
SST617 is called with the authenticated user number (INNBR), store number (STRNUM), and a command key return variable (KEY1). The user fills in registration details on screen.

### BR-004: Cmd 01 (Cancel) Clears the Work File
When the user presses Cmd 01, the controller deletes the WRKSST override and calls ZAPMBR to clear the work file member before terminating.

### BR-005: Cmd 07 (Accept) Triggers Background Processing
When the user presses Cmd 07 (KEY1 = 'KG'), the controller:
1. Retrieves the job queue name from system options (option code 9325 via MENU16).
2. Submits SEN501JQ to that job queue with the work file member name as a parameter.
3. Loops back to the START label to allow another registration.

### BR-006: Processing Date Follows Teacher Payroll Schedule
The batch process (SEN501JQ) uses the teacher payroll schedule to determine which processing month applies. This is consistent with other student registration modules.

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[SST617CL called] --> B[SGM580 auth SCH min level 1]
    B --> C{Auth OK}
    C -- No --> D[Terminate]
    C -- Yes --> E[MBRGET - get unique work member]
    E --> F[ADDMBR WRKSST - create work file member]
    F --> G[OVRDBF WRKSST to member]
    G --> H[Call SST617 with INNBR STRNUM KEY1]
    H --> I{KEY1 value}
    I -- KA=Cancel --> J[DLTOVR WRKSST]
    J --> K[ZAPMBR WRKSST - clear work file]
    K --> L[Terminate]
    I -- KG=Accept --> M[MENU16 - get job queue option 9325]
    M --> N[SBMJOB SEN501JQ to job queue]
    N --> O[Loop back to START - new registration]
```

**Diagram Placeholder:**
![Process Flow](diagrams/fig1_process_flow.jpg)

---

## Section 6: Validation Rules

Validation rules are enforced within SST617.rpg (2067 lines). Key validations include student number, course eligibility, discount code linkage, and class availability. Full enumeration requires complete source analysis.

---

## Section 7: Data Entities

| Entity | File | Access | Notes |
|---|---|---|---|
| Registration Work File | WRKSST | Read/Write | Multi-member; isolated per session via MBRGET |
| Student Master | SSTMST | Read | Student details |
| Screen Header Control | MENUCTL | Read | School name and footer |
| System Options | OPTIONS | Read | Option 9325 = job queue name |

---

## Section 8: External Interfaces

| Program / File | Availability |
|---|---|
| SGM580 | Not found in BIBASSRC |
| SEN501JQ | Available -- BIBASSRC/SCSRC |
| MENU16 | Available -- BIBASSRC/CTLSRC |
| MBRGET / ADDMBR / ZAPMBR | Not confirmed in BIBASSRC |
| DATE10 / DAT507 | Not found in BIBASSRC |

---

## Section 9: Known Gaps

| Gap | Risk |
|---|---|
| SGM580 not in BIBASSRC | Auth logic unverifiable |
| SEN501JQ not fully analysed | Batch processing logic unverifiable from staged source |
| MBRGET/ADDMBR/ZAPMBR pattern | Work file management utilities location unconfirmed |
| SST617 is 2067 lines | Full source analysis required for complete rule enumeration |

# Complete Functional Specification: Print New Course Fee Request List

**Module:** Print New Course Fee Request List
**Primary Program:** SGM703 (direct call — no CL wrapper)
**Display File:** SGM703FM (uses SCRN5 format from SGM698FM)
**Menu Option S No:** 55
**Document Version:** 1.0
**Date:** 2026-12-16

---

## Section 1: Executive Summary

The Print New Course Fee Request List module provides a simple interactive print parameter screen. The user specifies a school store number (999 for all stores) and an optional fee start date filter, then presses Cmd 07 to submit the print job. The module uses the same SCRN5 display format as SGM698.

SGM703 is called directly with no CL wrapper — no SGM580 authentication call is present. Access is controlled at the menu level. The module contains only a single screen interaction.

| Source File | Type | Description |
|---|---|---|
| SGM703 | RPG | Interactive print parameter program |
| SGM703FM | DDS | Display file (SCRN5 print parameter screen, shared format with SGM698FM) |

---

## Section 2: Program Overview

| Attribute | SGM703 |
|---|---|
| Program Type | OPM RPG |
| Library | BIBASSRC/SCSRC |
| Last Modified | 16/04/2021 |
| Author | TAYLH |
| Purpose | Accept print parameters and submit New Course Fee Request listing |
| Entry Parameters | None |
| Files Accessed | TBLSTR, SGMCFF |
| External Calls | DATE10 |

---

## Section 3: Functional Specification

### 3.1 Print Parameter Entry

| Field | Value |
|---|---|
| Function Name | Print Parameter Entry |
| Description | Displays the print parameter screen, accepts store number and optional start date, submits print on Cmd 07 |
| Trigger | Program start |
| Inputs | Store number (3 digits; 999 = all), fee start date (optional) |
| Processing | 1. Display SCRN5. 2. User enters store number (mandatory). 3. Look up store name from TBLSTR; display for verification. 4. User enters optional fee start date. 5. Cmd 07 submits print. Cmd 01 exits without printing. |
| Outputs | Print spool file |
| Files Used | TBLSTR (store validation and name lookup), SGMCFF (source data for report) |
| Programs Called | DATE10 |

### 3.2 Store Validation

| Field | Value |
|---|---|
| Function Name | Store Number Validation |
| Description | Validates that the entered store number exists in TBLSTR |
| Trigger | Store number entered |
| Processing | Chain TBLSTR by store number. If not found, display error message. If store 999 entered, include all stores. |
| Files Used | TBLSTR |

### 3.3 Print Submission (Cmd 07)

| Field | Value |
|---|---|
| Function Name | Submit Print |
| Description | On Cmd 07, reads SGMCFF records filtered by store (and optionally by start date) and produces the printed report |
| Trigger | Cmd 07 pressed with valid store number |
| Processing | Read SGMCFF filtered by store number and start date. Format report using DATE10 for date fields. Submit to print spool. |
| Files Used | SGMCFF (read), TBLSTR (store name on report) |
| Programs Called | DATE10 |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Parameter Entry | Accept and validate store number and date filter | Store no, date | Validated parameters | TBLSTR |
| Print | Produce fee request listing | Validated params | Print spool | SGMCFF, DATE10 |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Menu Selection] --> B[SGM703: Display SCRN5 print params]
    B --> C{User Action}
    C -- Enter store number --> D[Validate store in TBLSTR]
    D --> E{Store found}
    E -- No --> F[Display error]
    F --> B
    E -- Yes --> G[Display store name]
    G --> B
    C -- Cmd 07 --> H{Store validated}
    H -- Yes --> I[Read SGMCFF with filter]
    I --> J[Format and print report via DATE10]
    J --> B
    H -- No --> F
    C -- Cmd 01 --> K[Return to menu]
```

### Process Flow Narrative

1. SGM703 is invoked directly (no authentication CL). Access is controlled at menu level.
2. The print parameter screen (SCRN5) is displayed.
3. The user enters a 3-digit store number. If 999 is entered, the report will cover all stores.
4. The system looks up the store in TBLSTR and displays the store name for verification.
5. If the store number is not found, an error is displayed and the user must correct the entry.
6. The user optionally enters a fee start date to restrict the report.
7. Cmd 07 triggers the print job: SGMCFF records are read (filtered by store and optional date), formatted using DATE10, and submitted to the print spool.
8. Cmd 01 exits without printing.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| Store number 999 entered | Report includes all stores |
| Store number other than 999 | Report filtered to that specific store |
| Store number not in TBLSTR | Error displayed; print cannot proceed |
| Fee start date blank | Report includes all fee requests regardless of start date |
| Fee start date entered | Report restricted to records with that start date |
| Cmd 07 pressed with valid store | Print job submitted |
| Cmd 01 pressed | Exit without printing |

---

## Section 7: State Transitions

| State | Trigger | Next State |
|---|---|---|
| Idle (SCRN5 displayed) | Store number entered | Store name displayed |
| SCRN5 displayed | Cmd 07 | Print submitted; return to SCRN5 |
| SCRN5 displayed | Cmd 01 | Return to menu |

---

## Section 8: Business Rules

| ID | Rule | Source |
|---|---|---|
| BR-SGM703-001 | Store number 999 means all stores | SGM703 source |
| BR-SGM703-002 | Store number must exist in TBLSTR; error if not found | SGM703 source |
| BR-SGM703-003 | Fee start date is optional; blank includes all start dates | SGM703 source |
| BR-SGM703-004 | Cmd 07 submits the print job | SGM703 source |

---

## Section 9: User Stories

### US-SGM703-001: Print Fee Request List for a Specific Store

**As a** user,
**I want to** enter a school store number and submit a print job for the New Course Fee Request listing,
**So that** I have a printed record of the fee structures for that store.

**Acceptance Criteria:**
- Entering a valid store number shows the store name for verification.
- Pressing Cmd 07 submits the print job for that store.

---

### US-SGM703-002: Print Fee Request List for All Stores

**As a** user,
**I want to** enter 999 as the store number to include all stores in the report,
**So that** I can produce a comprehensive listing across the entire school network.

**Acceptance Criteria:**
- Entering 999 includes records for all stores in the report.
- The print job is submitted on Cmd 07 for all stores.

---

### US-SGM703-003: Filter by Fee Start Date

**As a** user,
**I want to** optionally enter a fee start date to restrict the listing,
**So that** I can focus the report on a specific effective date.

**Acceptance Criteria:**
- Entering a fee start date restricts the report to records with that effective date.
- Leaving the field blank includes all fee requests regardless of start date.

---

### US-SGM703-004: Exit Without Printing

**As a** user,
**I want to** press Cmd 01 to exit the print parameter screen without submitting a job,
**So that** I can cancel if I change my mind.

**Acceptance Criteria:**
- Pressing Cmd 01 exits without submitting a print job.

---

### Validation Rules

| Validation | Condition | Action |
|---|---|---|
| Store number existence | Store not found in TBLSTR | Error displayed; print blocked |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related File |
|---|---|---|---|
| New Course Fee Request | Source records for the printed report | All fee components | SGMCFF |
| School Store | Validates store number; provides store name | Store number, store name | TBLSTR |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| TBLSTR | PF | Yes | No | No | No | Store validation and name lookup |
| SGMCFF | PF | Yes | No | No | No | Fee request records for the report |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu | SGM703 | Program invocation |
| 2 | User input | SGM703 | Store number and optional fee start date |
| 3 | TBLSTR | SGM703 | Store name for display |
| 4 | SGMCFF | SGM703 | Fee request records (filtered by store/date) |
| 5 | SGM703 | DATE10 | Date fields for formatting |
| 6 | SGM703 | Print spool | Formatted report |

---

## Section 13: User Interface Analysis

**SCRN5 — Print New Course Fee Request (green-screen title: 'Print New Course Fee Request')**

| Field | Type | I/O | Description |
|---|---|---|---|
| Store Number | Numeric (3) | Input | 999 = all stores |
| Store Name | Alphanumeric (40) | Output | Retrieved from TBLSTR |
| Fee Start Date | Date | Input | Optional filter — blank = all |

Guidance text:
- `( 999 = All Stores )` displayed next to store number field
- `( Blank For All Start Date )` displayed next to date field

**Function Keys:**

| Key | Function | Condition |
|---|---|---|
| Cmd 01 | Return to menu | Always |
| Cmd 07 | Accept — submit print job | Always |

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| New Course Fee Request List | Cmd 07 | SGM703 | Fee requests filtered by store and optional start date, all fee components |

---

## Section 15: External Interfaces

**Program Calls:**

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| DATE10 | SGM703 | Date formatting for report | Date fields |

**Display Files:**

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SGM703FM | SGM703 | SCRN5 (print parameter) | Parameter entry before print |

---

## Section 16: Error Handling

| Error | Condition | Action |
|---|---|---|
| Store not found | Store number not in TBLSTR | Error displayed; user must correct |

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| Menu-level access | No CL/SGM580 wrapper | Access controlled at menu level only |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu | (user) | SGM703 |
| 1 | SGM703 | Menu | DATE10 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU --> SGM703
    SGM703 --> SGM703FM
    SGM703 --> TBLSTR
    SGM703 --> SGMCFF
    SGM703 --> DATE10
```

**Dependency Map:**

| Component | Depends On |
|---|---|
| SGM703 | SGM703FM, TBLSTR, SGMCFF, DATE10 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SGM703FM (SCRN5) | Single print parameter screen |
| Business Logic | SGM703 (RPG) | Store validation, date filtering, print submission |
| Access Control | Menu level only | No SGM580 authentication |
| Data Access | TBLSTR (read), SGMCFF (read) | Read-only access |
| External Services | DATE10 | Date formatting utility |

---

## Section 21: ERD

```mermaid
erDiagram
    NEW_COURSE_FEE_REQUEST {
        int Fee_Request_Number PK
        int Store_Number FK
        date Fee_Start_Date
        decimal Monthly_Fee
        string Status
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }

    NEW_COURSE_FEE_REQUEST }o--|| SCHOOL_STORE : "at store"
```

---

## Section 22: Technical Observations

**Code Complexity:**

| Metric | Value | Assessment |
|---|---|---|
| Program type | OPM RPG (fixed-format) | Legacy; simple single-screen design |
| Screens | 1 (SCRN5) | Minimal UI |
| Authentication | None (menu-level only) | Simple access model |
| File access | 2 (TBLSTR, SGMCFF) | Low complexity |

**Hard-coded Values:**
- Store 999 = all stores (documented on-screen as guidance text)
- Blank date = all start dates (documented on-screen)

**Notable Relationships:**
- SGM703 and SGM698 share the SCRN5 format; SGM703FM contains the same SCRN5 layout as SGM698FM. Users see identical screens regardless of which program invoked the print flow.

**Obsolete Techniques:**
- OPM RPG; fixed-format; no ILE service programs

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Notes |
|---|---|---|---|
| TBLSTR | PF | Yes | Store Table — available in SCSRC |
| SGMCFF | PF | Yes | New Course Fee Request — staged |

### A.2 Programs

| Object | Type | Available | Notes |
|---|---|---|---|
| DATE10 | RPG | Available (CTLSRC) | Date formatting |

### A.3 Display Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM703FM | DDS | Yes | Staged; SCRN5 layout shared with SGM698FM |

### A.6 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 2 | 2 | 0 |
| Programs | 1 | 1 | 0 |
| Display Files | 1 | 1 | 0 |

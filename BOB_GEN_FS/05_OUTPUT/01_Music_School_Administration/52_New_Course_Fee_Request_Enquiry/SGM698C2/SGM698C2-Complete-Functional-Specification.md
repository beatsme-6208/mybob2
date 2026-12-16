# Complete Functional Specification: New Course Fee Request Enquiry

**Module:** New Course Fee Request Enquiry
**Primary Program:** SGM698 (invoked via SGM698C2 in enquiry mode)
**CL Controller:** SGM698C2
**Display File:** SGM698FM
**Menu Option S No:** 52
**Document Version:** 1.0
**Date:** 2026-12-16

---

## Section 1: Executive Summary

The New Course Fee Request Enquiry module allows authorised School (SCH) users to view New Course Unit Fee Request records in read-only mode. The same RPG program (SGM698) is shared with the maintenance module (S53); the CL SGM698C2 passes flag='I' to activate enquiry mode, suppressing the add/create command key.

Users can position the subfile by course unit code, view full fee details for any record, and print the listing. No creation or modification of fee request records is permitted in this mode.

| Source File | Type | Description |
|---|---|---|
| SGM698C2 | CL | Enquiry mode controller — passes flag='I' to SGM698 |
| SGM698 | RPG | Interactive display program (shared with maintenance) |
| SGM698FM | DDS | Display file (SCRN1, SCRN2 subfile, SCRN4 detail, SCRN5 print) |

---

## Section 2: Program Overview

| Attribute | SGM698C2 | SGM698 |
|---|---|---|
| Program Type | CL | OPM RPG |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Last Modified | 08/04/2021 | 08/04/2021 |
| Author | TAYLH | TAYLH |
| Purpose | Authenticate and launch SGM698 in enquiry mode | Display and navigate Course Fee Request subfile |
| Entry Parameters | None | User group, access level, school number, flag (I/M) |
| Files Accessed | SCHUSR | SGMCFF, SGMCCUL1, SGMCCT, TBLSTR, OPTIONS, SCHUSR |
| External Calls | SGM580, SGM698 | SGM551 |

---

## Section 3: Functional Specification

### 3.1 CL Controller (SGM698C2)

| Field | Value |
|---|---|
| Function Name | Enquiry Mode Launch |
| Description | Calls SGM580 for authentication; on success, calls SGM698 with FLG='I' |
| Trigger | Menu selection |
| Processing | 1. Call SGM580 with USRGRP=SCH, MINLVL=1. 2. If authenticated, call SGM698 with FLG='I'. |
| Programs Called | SGM580, SGM698 |

### 3.2 Course Unit Positioning (SGM698)

| Field | Value |
|---|---|
| Function Name | Subfile Positioning |
| Description | The user enters a course unit code to position the subfile at matching fee request records |
| Trigger | User enters position value and presses Enter |
| Inputs | Course unit code (8 characters) |
| Processing | 1. Use entered code to position within SGMCCUL1. 2. Retrieve unit number and course description from SGMCCT. 3. Load SGMCFF records into subfile. 4. Apply GST from OPTIONS to compute fee-with-GST display value. |
| Files Used | SGMCFF, SGMCCUL1, SGMCCT, OPTIONS, TBLSTR |

### 3.3 View Fee Detail (Option I)

| Field | Value |
|---|---|
| Function Name | View Full Fee Request Detail |
| Description | Opens SCRN4 to display all fee components and audit information for a selected record |
| Trigger | User enters 'I' next to a subfile row |
| Inputs | Selected fee request key |
| Processing | Chain SGMCFF for the selected record. Display all fee components on SCRN4. |
| Files Used | SGMCFF, SCHUSR |

### 3.4 Course Unit Search (Cmd 03)

| Field | Value |
|---|---|
| Function Name | Course Unit Search |
| Description | Calls SGM551 to find a course unit by name or code |
| Trigger | Cmd 03 pressed |
| Programs Called | SGM551 |

### 3.5 Print Parameter (Cmd 05)

| Field | Value |
|---|---|
| Function Name | Print Parameter Entry |
| Description | Opens SCRN5 to accept store number and optional start date filter for the print job |
| Trigger | Cmd 05 pressed |
| Processing | Display SCRN5. Accept store number (999 = all) and optional fee start date. Cmd 07 on SCRN5 submits print. |
| Files Used | TBLSTR (store validation) |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication | Verify SCH access level 1 | User profile | Allow/deny | SGM580 |
| Subfile Positioning | Filter and position fee request list by course unit | Course unit code | Positioned subfile | SGMCCUL1, SGMCCT |
| Fee Display | Show fee amounts including GST-computed value | Fee record, GST rate | Formatted fee columns | SGMCFF, OPTIONS |
| Detail View | Display all fee components for a selected record | Fee request key | SCRN4 display | SGMCFF, SCHUSR |
| Course Unit Search | Find course unit interactively | Current code | Selected unit code | SGM551 |
| Print | Print fee request listing with store/date filter | Store, date | Spool file | TBLSTR |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Menu Selection] --> B[SGM698C2: Call SGM580]
    B --> C{Authenticated}
    C -- No --> Z[Session Ends]
    C -- Yes --> D[SGM698C2: Call SGM698 FLG=I]
    D --> E[Display SCRN1 subfile]
    E --> F{User Action}
    F -- Enter course unit --> G[Position subfile via SGMCCUL1]
    G --> H[Compute GST from OPTIONS]
    H --> E
    F -- Option I --> I[Display SCRN4 fee detail]
    I --> E
    F -- Cmd 03 --> J[Call SGM551 course unit search]
    J --> G
    F -- Cmd 05 --> K[Display SCRN5 print params]
    K --> L{Cmd 07}
    L -- Yes --> M[Submit print job]
    M --> E
    L -- Cmd 01 --> E
    F -- Cmd 09 --> N[Cmd 09 hidden in enquiry mode]
    F -- Cmd 01 --> O[Return to menu]
```

### Process Flow Narrative

1. SGM698C2 calls SGM580 for authentication (SCH group, min level 1). Failure ends the session.
2. SGM698C2 calls SGM698 with FLG='I' (enquiry mode).
3. SGM698 displays SCRN1 with the course fee request subfile.
4. The user may enter a course unit code to position the list. The system retrieves the unit number from SGMCCT and loads matching SGMCFF records.
5. For each row, the GST rate is read from OPTIONS and applied to compute the fee-with-GST display value.
6. The user may enter 'I' next to any row to view the full detail on SCRN4.
7. Cmd 03 opens SGM551 (Course Unit Enquiry). Selecting a unit refreshes the subfile.
8. Cmd 05 opens SCRN5 for print parameter entry. Cmd 07 on SCRN5 submits the print job.
9. Cmd 09 is hidden (enquiry mode — FLG='I').
10. Cmd 01 returns to the menu.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| FLG = 'I' | Cmd 09 (Add New Record) is hidden |
| FLG = 'M' | Cmd 09 is visible (maintenance module only) |
| Course unit code entered | Subfile positioned to that code |
| Course unit not found | Subfile shows records from start |
| Option 'I' entered next to row | SCRN4 detail view opened |
| Store 999 entered on print screen | Report includes all stores |
| Store entered on print screen | Report filtered to that store |
| Fee start date blank on print screen | Report includes all start dates |

---

## Section 7: State Transitions

| State | Trigger | Next State |
|---|---|---|
| Idle (empty subfile) | Course unit code entered | Subfile positioned and populated |
| Subfile displayed | Option I selected | SCRN4 detail view |
| SCRN4 detail | Cmd 01 | Return to subfile |
| Subfile displayed | Cmd 05 | SCRN5 print parameter entry |
| SCRN5 print params | Cmd 07 | Print submitted; return to subfile |
| Subfile displayed | Cmd 03 | SGM551 course unit search |
| SGM551 | Unit selected | Return to positioned subfile |

---

## Section 8: Business Rules

| ID | Rule | Source |
|---|---|---|
| BR-SGM698E-001 | Enquiry mode: Cmd 09 hidden when FLG='I' | SGM698 source |
| BR-SGM698E-002 | Subfile positioned by entered course unit code via SGMCCUL1 | SGM698 source |
| BR-SGM698E-003 | Cmd 03 calls SGM551 for course unit search | SGM698 source |
| BR-SGM698E-004 | GST rate read from OPTIONS at display time; not stored in SGMCFF | SGM698 source |
| BR-SGM698E-005 | Option I opens SCRN4 showing all fee components and audit fields | SGM698 source |
| BR-SGM698E-006 | Cmd 05 opens SCRN5 print parameter screen; Cmd 07 on SCRN5 submits | SGM698 source |

---

## Section 9: User Stories

### US-SGM698E-001: Browse New Course Fee Requests

**As a** School user,
**I want to** view a list of New Course Unit Fee Request records for a course unit,
**So that** I can review the current and historical fee structures without making changes.

**Acceptance Criteria:**
- A scrollable list of fee request records is displayed showing course unit, store, peak hour indicator, effective date, fee, fee with GST, and status.
- The user can scroll through pages using Roll keys.
- No add or edit functionality is available in this mode.

---

### US-SGM698E-002: Position List by Course Unit

**As a** School user,
**I want to** enter a course unit code to position the displayed list,
**So that** I can quickly navigate to fee records for a specific course unit.

**Acceptance Criteria:**
- Entering a course unit code positions the subfile at matching or nearest records.
- The 6-digit unit number and course description are displayed for context.

---

### US-SGM698E-003: Search for a Course Unit

**As a** School user,
**I want to** press Cmd 03 to open the Course Unit search screen,
**So that** I can find the correct course unit without knowing its code.

**Acceptance Criteria:**
- Pressing Cmd 03 opens SGM551 (Course Unit Enquiry).
- Selecting a course unit populates the code and number fields and refreshes the subfile.

---

### US-SGM698E-004: View Full Fee Request Details

**As a** School user,
**I want to** enter I next to a fee record to view its full details,
**So that** I can see all fee components, dates, and audit information.

**Acceptance Criteria:**
- Entering I on a subfile row opens the detail view.
- The detail view shows tuition, miscellaneous, facility, other fees, monthly total, total with GST, and created/updated audit information.

---

### US-SGM698E-005: Print Fee Request Listing

**As a** School user,
**I want to** press Cmd 05 to access the print parameter screen,
**So that** I can produce a printed listing filtered by store and fee start date.

**Acceptance Criteria:**
- Pressing Cmd 05 opens the print parameter screen.
- The user can enter a store number (999 = all stores) and an optional fee start date.
- Pressing Cmd 07 on the print screen submits the print request.

---

### US-SGM698E-006: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can access this module,
**So that** fee request data is protected from unauthorised viewing.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.

---

### Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User group and level | Not SCH or below level 1 | SGM580 denies; session ends |
| Store number on print screen | Store not found in TBLSTR | Error displayed; print cannot proceed |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related File |
|---|---|---|---|
| New Course Fee Request | Fee request records displayed in subfile | Course unit, store, peak hour, start date, fees, status | SGMCFF |
| Course Unit Master | Course unit name and number | Unit code, unit number, description | SGMCCUL1, SGMCCT |
| School Store | Store name for display | Store number, store name | TBLSTR |
| System Options | GST rate for fee calculation | GST percentage | OPTIONS |
| School User | Audit information | Created by, updated by, dates | SCHUSR |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGMCFF | PF | Yes | No | No | No | New Course Fee Request records |
| SGMCCUL1 | LF | Yes | No | No | No | Course unit logical for subfile positioning |
| SGMCCT | PF | Yes | No | No | No | Course unit description lookup |
| TBLSTR | PF | Yes | No | No | No | Store name lookup |
| OPTIONS | PF | Yes | No | No | No | GST rate retrieval |
| SCHUSR | PF | Yes | No | No | No | User audit information |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu | SGM698C2 | Program invocation |
| 2 | SGM698C2 | SGM580 | Authentication request |
| 3 | SGM698C2 | SGM698 | FLG='I' (enquiry mode) |
| 4 | User input | SGM698 | Course unit position code |
| 5 | SGMCCUL1 | SGM698 | Positioned fee request records |
| 6 | SGMCCT | SGM698 | Course unit description |
| 7 | OPTIONS | SGM698 | GST rate |
| 8 | TBLSTR | SGM698 | Store name for each row |
| 9 | SGM698 | SCRN2 | Populated subfile rows |
| 10 | SGMCFF | SGM698 | Full fee detail on option I |
| 11 | SCHUSR | SGM698 | Audit information for SCRN4 |

---

## Section 13: User Interface Analysis

**SCRN1 — Search New Course Unit Fee Request (green-screen title: 'Search New Course Unit Fee Request')**

| Field | Type | I/O | Description |
|---|---|---|---|
| Start at New Course Fee | Alphanumeric (8) | Input | Course unit code for subfile positioning |
| Course Unit Number | Numeric (6) | Output | Unit number for entered code |
| Course Description | Alphanumeric (35) | Output | Course description |

**SCRN2 — Subfile columns:**

| Column | Description |
|---|---|
| Selection | Option field (I = view detail) |
| Course Unit | 8-character short name |
| Course Description | 20-character description |
| School/Store | 3-digit store number, 8-character store name |
| Peak Hour | 1-character indicator |
| Fee Start Date | Effective date of the fee |
| Fee | Monthly fee before GST |
| Fee + GST | Total monthly fee including GST |
| Status | 1-character status |

**SCRN4 — View New Fee Request Details (green-screen title: 'View New Fee Request Details')**
Displays: Course Unit, Course, Unit Description, Store Number, Peak Hour, Fee Start/End Date, Royalty Payable %, Tuition Fee, Miscellaneous Fee, Facility Fee, Other Fee, Monthly Fee, Total Fee with GST, Created By / Date / Time, Updated By / Date / Time.

**SCRN5 — Print New Course Fee Request (green-screen title: 'Print New Course Fee Request')**

| Field | Type | Description |
|---|---|---|
| Store Number | Numeric (3) | 999 = all stores |
| Fee Start Date | Date | Optional filter — blank = all dates |

**Function Keys:**

| Key | Function | Condition |
|---|---|---|
| Cmd 01 | Return to menu | Always |
| Cmd 03 | Search Course Unit (SGM551) | Always |
| Cmd 05 | Open print parameter screen | Always |
| Cmd 07 | Submit print (on SCRN5) | On SCRN5 only |
| Cmd 09 | Add New Record | Hidden in enquiry mode |
| Roll Up/Down | Page subfile | Always |

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| New Course Fee Request List | Cmd 05 then Cmd 07 | SGM698 | Fee requests filtered by store and optional start date |

---

## Section 15: External Interfaces

**Program Calls:**

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SGM698C2 | Authentication | USRGRP=SCH, MINLVL=1 |
| SGM698 | SGM698C2 | Interactive program | FLG='I' |
| SGM551 | SGM698 | Course Unit Search | Current unit code |

**Display Files:**

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SGM698FM | SGM698 | SCRN1, SCRN2, SCRN4, SCRN5 | All screens for this module |

---

## Section 16: Error Handling

| Error | Condition | Action |
|---|---|---|
| Store not found | Store number not in TBLSTR | Error displayed on SCRN5; print blocked |

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| User group verification | SGM580 | Only SCH group users permitted |
| Access level | SGM580 | Minimum level 1 required |
| Enquiry mode enforcement | FLG='I' | Cmd 09 hidden; no creation permitted |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu | (user) | SGM698C2 |
| 1 | SGM698C2 | Menu | SGM580, SGM698 |
| 2 | SGM698 | SGM698C2 | SGM551 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU --> SGM698C2
    SGM698C2 --> SGM580
    SGM698C2 --> SGM698
    SGM698 --> SGM698FM
    SGM698 --> SGMCFF
    SGM698 --> SGMCCUL1
    SGM698 --> SGMCCT
    SGM698 --> TBLSTR
    SGM698 --> OPTIONS
    SGM698 --> SCHUSR
    SGM698 --> SGM551
```

**Dependency Map:**

| Component | Depends On |
|---|---|
| SGM698C2 | SGM580, SGM698 |
| SGM698 | SGM698FM, SGMCFF, SGMCCUL1, SGMCCT, TBLSTR, OPTIONS, SCHUSR, SGM551 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SGM698FM (SCRN1, SCRN2, SCRN4, SCRN5) | Search, subfile, detail, and print screens |
| Business Logic | SGM698 (RPG) | Subfile positioning, GST calculation, detail display |
| Access Control | SGM580 (via SGM698C2) | SCH group, min level 1 |
| Data Access | SGMCFF, SGMCCUL1, SGMCCT, TBLSTR, OPTIONS, SCHUSR | Read-only access |
| External Services | SGM551 | Course unit search |

---

## Section 21: ERD

```mermaid
erDiagram
    NEW_COURSE_FEE_REQUEST {
        int Fee_Request_Number PK
        string Course_Unit_Code FK
        int Store_Number FK
        string Peak_Hour_Indicator
        date Fee_Start_Date
        date Fee_End_Date
        decimal Tuition_Fee
        decimal Miscellaneous_Fee
        decimal Facility_Fee
        decimal Other_Fee
        decimal Monthly_Fee
        string Status
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        int Unit_Number
        string Description
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }
    SYSTEM_OPTIONS {
        string Option_Key PK
        decimal GST_Rate
    }
    SCHOOL_USER {
        string User_ID PK
        string User_Name
    }

    NEW_COURSE_FEE_REQUEST }o--|| COURSE_UNIT_MASTER : "for unit"
    NEW_COURSE_FEE_REQUEST }o--|| SCHOOL_STORE : "at store"
    NEW_COURSE_FEE_REQUEST }o--|| SCHOOL_USER : "created by"
    SYSTEM_OPTIONS ||--o{ NEW_COURSE_FEE_REQUEST : "GST rate applied to"
```

---

## Section 22: Technical Observations

**Code Complexity:**

| Metric | Value | Assessment |
|---|---|---|
| Program type | OPM RPG (fixed-format) | Legacy shared with maintenance module |
| Shared program | SGM698 used by S52 (enquiry) and S53 (maintenance) | Mode switching via FLG parameter |
| Screen formats | 4 (SCRN1, SCRN2, SCRN4, SCRN5) | Multi-screen design |

**Hard-coded Values:**
- FLG='I' in SGM698C2 to force enquiry mode
- Store 999 = all stores (documented on-screen)
- GST computed at display time — not stored in the fee record

**Obsolete Techniques:**
- OPM RPG; indicator-driven mode switching (indicator 63 controls Cmd 09)

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGMCFF | PF | Yes | New Course Fee Request — staged |
| SGMCCUL1 | LF | Yes | Course Unit logical — staged |
| SGMCCT | PF | Yes | Course Master — available in SCSRC |
| TBLSTR | PF | Yes | Store Table — available in SCSRC |
| OPTIONS | PF | Yes | System Options — available in SCSRC |
| SCHUSR | PF | Yes | School User — available in SCSRC |

### A.2 Programs

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM580 | RPG | Available (SCSRC) | Authentication |
| SGM551 | RPG | Available (SCSRC) | Course Unit Enquiry |

### A.3 Display Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM698FM | DDS | Yes | Staged; shared with SGM698 (S53) |

### A.6 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 6 | 6 | 0 |
| Programs | 2 | 2 | 0 |
| Display Files | 1 | 1 | 0 |

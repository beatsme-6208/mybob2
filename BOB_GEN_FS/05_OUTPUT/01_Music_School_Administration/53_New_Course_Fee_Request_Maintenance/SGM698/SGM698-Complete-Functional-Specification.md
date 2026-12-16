# Complete Functional Specification: New Course Fee Request Maintenance

**Module:** New Course Fee Request Maintenance
**Primary Program:** SGM698 (invoked via SGM698CL in maintenance mode)
**CL Controller:** SGM698CL
**Display File:** SGM698FM
**Menu Option S No:** 53
**Document Version:** 1.0
**Date:** 2026-12-16

---

## Section 1: Executive Summary

The New Course Fee Request Maintenance module allows authorised School (SCH) users to create, search, view, and manage New Course Unit Fee Request records. It uses the same RPG program (SGM698) as the enquiry module (S52), but is launched by CL SGM698CL which passes flag='M' (Maintenance). This activates the Add New Record command key (Cmd 09) and the record selection option X.

Users can position the subfile by course unit, create new fee requests (via SGM697), view full fee details, select records, and print the listing.

| Source File | Type | Description |
|---|---|---|
| SGM698CL | CL | Maintenance mode controller — passes flag='M' to SGM698 |
| SGM698 | RPG | Interactive display program (shared with enquiry module) |
| SGM698FM | DDS | Display file (SCRN1, SCRN2 subfile, SCRN4 detail, SCRN5 print) |

---

## Section 2: Program Overview

| Attribute | SGM698CL | SGM698 |
|---|---|---|
| Program Type | CL | OPM RPG |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Last Modified | 08/04/2021 | 08/04/2021 |
| Author | TAYLH | TAYLH |
| Purpose | Authenticate and launch SGM698 in maintenance mode | Search, view, and create Course Fee Request records |
| Entry Parameters | None | User group, access level, school number, flag (I/M) |
| Files Accessed | SCHUSR | SGMCFF, SGMCCUL1, SGMCCT, TBLSTR, OPTIONS, SCHUSR |
| External Calls | SGM580, SGM698 | SGM697, SGM551 |

---

## Section 3: Functional Specification

### 3.1 CL Controller (SGM698CL)

| Field | Value |
|---|---|
| Function Name | Maintenance Mode Launch |
| Description | Calls SGM580 for authentication; on success, calls SGM698 with FLG='M' |
| Trigger | Menu selection |
| Processing | 1. Call SGM580 with USRGRP=SCH, MINLVL=1. 2. If authenticated, call SGM698 with FLG='M'. |
| Programs Called | SGM580, SGM698 |

### 3.2 Subfile Positioning (SGM698 — maintenance mode)

| Field | Value |
|---|---|
| Function Name | Course Unit Subfile Positioning |
| Description | Positions the subfile at fee request records matching the entered course unit code |
| Trigger | User enters course unit code |
| Inputs | Course unit code (8 characters) |
| Processing | 1. Position SGMCCUL1 at entered code. 2. Retrieve unit number and description from SGMCCT. 3. Load SGMCFF records. 4. Compute fee-with-GST from OPTIONS. |
| Files Used | SGMCFF, SGMCCUL1, SGMCCT, OPTIONS, TBLSTR |

### 3.3 Add New Fee Request (Cmd 09)

| Field | Value |
|---|---|
| Function Name | Create New Fee Request |
| Description | Calls SGM697 to open the new fee request entry screen |
| Trigger | Cmd 09 pressed (visible in maintenance mode only) |
| Inputs | Blank fee request number, school number, unit number |
| Processing | Call SGM697 with empty fee request context. On return, refresh subfile. |
| Programs Called | SGM697 |

### 3.4 View Fee Detail (Option I)

| Field | Value |
|---|---|
| Function Name | View Full Fee Request Detail |
| Description | Opens SCRN4 showing all fee components and audit information for the selected record |
| Trigger | User enters 'I' next to a subfile row |
| Files Used | SGMCFF, SCHUSR |

### 3.5 Select Record (Option X)

| Field | Value |
|---|---|
| Function Name | Record Selection for Downstream Action |
| Description | Marks a fee request record as selected; passes the selected record key to a calling program |
| Trigger | User enters 'X' next to a subfile row (maintenance mode only) |
| Processing | Mark selected record key in return parameters when SGM698 is called as a sub-program |

### 3.6 Course Unit Search (Cmd 03)

| Field | Value |
|---|---|
| Function Name | Course Unit Search |
| Description | Calls SGM551 for interactive course unit selection |
| Trigger | Cmd 03 pressed |
| Programs Called | SGM551 |

### 3.7 Print Parameter (Cmd 05)

| Field | Value |
|---|---|
| Function Name | Print Parameter Entry |
| Description | Opens SCRN5 for store number and date filter entry before printing |
| Trigger | Cmd 05 pressed |
| Processing | Display SCRN5. Accept store number (999 = all) and optional start date. Cmd 07 submits print. |
| Files Used | TBLSTR (store validation) |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication | Verify SCH access level 1 | User profile | Allow/deny | SGM580 |
| Subfile Positioning | Filter and position fee request list | Course unit code | Positioned subfile | SGMCCUL1, SGMCCT |
| Fee Display | Compute GST-inclusive fee for display | Fee record, GST rate | Formatted columns | SGMCFF, OPTIONS |
| New Fee Request | Create new fee request via sub-program | (none — blank record) | New record via SGM697 | SGM697 |
| Detail View | Display all fee components for a record | Fee request key | SCRN4 | SGMCFF, SCHUSR |
| Record Selection | Mark record for downstream use | Selected row | Return key to caller | SGMCFF |
| Course Unit Search | Find course unit interactively | Current code | Selected unit | SGM551 |
| Print | Print fee request listing | Store, date | Spool file | TBLSTR |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Menu Selection] --> B[SGM698CL: Call SGM580]
    B --> C{Authenticated}
    C -- No --> Z[Session Ends]
    C -- Yes --> D[SGM698CL: Call SGM698 FLG=M]
    D --> E[Display SCRN1 subfile with Cmd 09 visible]
    E --> F{User Action}
    F -- Enter course unit --> G[Position subfile SGMCCUL1]
    G --> H[Compute GST from OPTIONS]
    H --> E
    F -- Option I --> I[Display SCRN4 detail]
    I --> E
    F -- Option X --> J[Mark record as selected]
    J --> K[Return selected key to caller]
    F -- Cmd 09 --> L[Call SGM697 new fee request]
    L --> E
    F -- Cmd 03 --> M[Call SGM551 course unit search]
    M --> G
    F -- Cmd 05 --> N[Display SCRN5 print params]
    N --> O{Cmd 07}
    O -- Yes --> P[Submit print job]
    P --> E
    O -- Cmd 01 --> E
    F -- Cmd 01 --> Q[Return to menu]
```

### Process Flow Narrative

1. SGM698CL authenticates the user via SGM580 (SCH, min level 1). Failure ends the session.
2. SGM698CL calls SGM698 with FLG='M' (maintenance mode).
3. SGM698 displays SCRN1 with the fee request subfile. Cmd 09 is visible.
4. User may enter a course unit code to position the subfile. SGMCCUL1 and SGMCCT are read for unit context. SGMCFF records are loaded. OPTIONS provides the GST rate.
5. Option I opens SCRN4 for a read-only full fee detail view.
6. Option X marks the record for selection (used when SGM698 is called as a sub-program).
7. Cmd 09 calls SGM697 to open a blank new fee request entry screen. On return, the subfile refreshes.
8. Cmd 03 opens SGM551 (Course Unit Enquiry). The selected unit refreshes the subfile.
9. Cmd 05 opens SCRN5. Cmd 07 on SCRN5 submits the print job.
10. Cmd 01 returns to the menu.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| FLG = 'M' | Cmd 09 and Option X visible and enabled |
| FLG = 'I' | Cmd 09 and Option X hidden (enquiry mode — different module) |
| Course unit code entered | Subfile positioned to that code |
| Option 'I' entered | SCRN4 detail view opened |
| Option 'X' entered | Record marked as selected; returned to caller |
| Cmd 09 pressed | SGM697 called with blank fee request context |
| Store 999 on SCRN5 | Print covers all stores |
| Fee start date blank on SCRN5 | Print covers all start dates |

---

## Section 7: State Transitions

| State | Trigger | Next State |
|---|---|---|
| Idle (empty subfile) | Course unit entered | Subfile positioned and populated |
| Subfile displayed | Cmd 09 | SGM697 (new fee request entry) |
| SGM697 | Return | Subfile refreshed |
| Subfile displayed | Option I | SCRN4 detail view |
| SCRN4 | Cmd 01 | Return to subfile |
| Subfile displayed | Cmd 05 | SCRN5 print params |
| SCRN5 | Cmd 07 | Print submitted; return to subfile |
| Subfile displayed | Option X | Selected key returned to caller |

---

## Section 8: Business Rules

| ID | Rule | Source |
|---|---|---|
| BR-SGM698M-001 | Maintenance mode: Cmd 09 and Option X active when FLG='M' | SGM698 source |
| BR-SGM698M-002 | Cmd 09 calls SGM697 with blank fee request context to create new record | SGM698 source |
| BR-SGM698M-003 | Subfile positioned by entered course unit code via SGMCCUL1 | SGM698 source |
| BR-SGM698M-004 | Cmd 03 calls SGM551 for course unit search | SGM698 source |
| BR-SGM698M-005 | GST rate read from OPTIONS at display time; not stored in SGMCFF | SGM698 source |
| BR-SGM698M-006 | Option I opens SCRN4 showing all fee components and audit fields | SGM698 source |
| BR-SGM698M-007 | Option X marks record as selected for downstream caller | SGM698 source |
| BR-SGM698M-008 | Cmd 05 opens SCRN5; Cmd 07 on SCRN5 submits print | SGM698 source |

---

## Section 9: User Stories

### US-SGM698M-001: Create a New Course Fee Request

**As a** School user,
**I want to** press Cmd 09 to open the new fee request entry screen,
**So that** I can propose a new fee structure for a course unit.

**Acceptance Criteria:**
- Pressing Cmd 09 opens SGM697 with an empty fee request.
- After saving the new record, the user is returned to the search list which shows the new entry.

---

### US-SGM698M-002: Browse and Position Fee Request List

**As a** School user,
**I want to** enter a course unit code to position the fee request list,
**So that** I can quickly navigate to records for a specific course unit.

**Acceptance Criteria:**
- Entering a course unit code positions the subfile at matching or nearest records.
- The 6-digit unit number and course description are displayed.

---

### US-SGM698M-003: Search for a Course Unit

**As a** School user,
**I want to** press Cmd 03 to open the Course Unit search screen,
**So that** I can find the correct course unit without knowing its code.

**Acceptance Criteria:**
- Pressing Cmd 03 opens SGM551 (Course Unit Enquiry).
- Selecting a unit populates the code and number fields and refreshes the subfile.

---

### US-SGM698M-004: View Full Fee Request Details

**As a** School user,
**I want to** enter I next to a fee record to view its full details,
**So that** I can review all fee components and audit information before taking action.

**Acceptance Criteria:**
- Entering I opens the detail view showing all fee components and created/updated audit data.

---

### US-SGM698M-005: Select a Fee Request Record

**As a** School user,
**I want to** enter X next to a fee record to select it,
**So that** the selected record can be passed to a downstream processing step.

**Acceptance Criteria:**
- Entering X marks the record as selected.
- The selection is returned when SGM698 is called in a chained context.

---

### US-SGM698M-006: Print Fee Request Listing

**As a** School user,
**I want to** press Cmd 05 to print a fee request listing filtered by store and date,
**So that** I have a physical record of the current fee structures.

**Acceptance Criteria:**
- Pressing Cmd 05 opens the print parameter screen.
- The user can enter a store number (999 = all stores) and an optional fee start date.
- Pressing Cmd 07 submits the print request.

---

### US-SGM698M-007: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can access this module,
**So that** fee request creation is restricted to authorised staff.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.

---

### Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User group and level | Not SCH or below level 1 | SGM580 denies; session ends |
| Store number on print screen | Store not found in TBLSTR | Error displayed; print blocked |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related File |
|---|---|---|---|
| New Course Fee Request | Fee request records displayed and created | Course unit, store, peak hour, start date, fees, status | SGMCFF |
| Course Unit Master | Course unit name and number | Unit code, unit number, description | SGMCCUL1, SGMCCT |
| School Store | Store name for display | Store number, store name | TBLSTR |
| System Options | GST rate for fee calculation | GST percentage | OPTIONS |
| School User | Audit information | Created by, updated by, dates | SCHUSR |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGMCFF | PF | Yes | No | No | No | Course fee request records (read in this program; creation via SGM697) |
| SGMCCUL1 | LF | Yes | No | No | No | Course unit logical for subfile positioning |
| SGMCCT | PF | Yes | No | No | No | Course description lookup |
| TBLSTR | PF | Yes | No | No | No | Store name lookup |
| OPTIONS | PF | Yes | No | No | No | GST rate retrieval |
| SCHUSR | PF | Yes | No | No | No | Audit information |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu | SGM698CL | Program invocation |
| 2 | SGM698CL | SGM580 | Authentication request |
| 3 | SGM698CL | SGM698 | FLG='M' (maintenance mode) |
| 4 | User input | SGM698 | Course unit position code |
| 5 | SGMCCUL1 | SGM698 | Positioned fee request records |
| 6 | SGMCCT | SGM698 | Course description |
| 7 | OPTIONS | SGM698 | GST rate |
| 8 | TBLSTR | SGM698 | Store name for each row |
| 9 | SGM698 | SCRN2 | Populated subfile rows |
| 10 | SGM698 | SGM697 | Blank fee request on Cmd 09 |
| 11 | SGMCFF | SGM698 | Full fee detail on option I |

---

## Section 13: User Interface Analysis

**SCRN1 — Search New Course Unit Fee Request (green-screen title: 'Search New Course Unit Fee Request')**

| Field | Type | I/O | Description |
|---|---|---|---|
| Start at New Course Fee | Alphanumeric (8) | Input | Course unit code for subfile positioning |
| Course Unit Number | Numeric (6) | Output | Unit number |
| Course Description | Alphanumeric (35) | Output | Course description |

**SCRN2 — Subfile columns:**

| Column | Description |
|---|---|
| Selection | Option field (I = view detail, X = select record) |
| Course Unit | 8-character short name |
| Course Description | 20-character description |
| School/Store | 3-digit store number, 8-character store name |
| Peak Hour | 1-character indicator |
| Fee Start Date | Effective date |
| Fee | Monthly fee before GST |
| Fee + GST | Total monthly fee |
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
| Cmd 01 | Return | Always |
| Cmd 03 | Search Course Unit (SGM551) | Always |
| Cmd 05 | Open print parameter screen | Always |
| Cmd 07 | Submit print (on SCRN5) | On SCRN5 only |
| Cmd 09 | Add New Record (calls SGM697) | Visible in maintenance mode only |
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
| SGM580 | SGM698CL | Authentication | USRGRP=SCH, MINLVL=1 |
| SGM698 | SGM698CL | Interactive program | FLG='M' |
| SGM697 | SGM698 | New fee request entry | Blank fee request no., school no., unit no. |
| SGM551 | SGM698 | Course Unit Search | Current unit code |

**Display Files:**

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SGM698FM | SGM698 | SCRN1, SCRN2, SCRN4, SCRN5 | All module screens |

---

## Section 16: Error Handling

| Error | Condition | Action |
|---|---|---|
| Store not found | Store number not in TBLSTR | Error on SCRN5; print blocked |

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| User group | SGM580 | Only SCH group users permitted |
| Access level | SGM580 | Minimum level 1 required |
| Maintenance mode | FLG='M' in SGM698CL | Cmd 09 and Option X enabled |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu | (user) | SGM698CL |
| 1 | SGM698CL | Menu | SGM580, SGM698 |
| 2 | SGM698 | SGM698CL | SGM697, SGM551 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU --> SGM698CL
    SGM698CL --> SGM580
    SGM698CL --> SGM698
    SGM698 --> SGM698FM
    SGM698 --> SGMCFF
    SGM698 --> SGMCCUL1
    SGM698 --> SGMCCT
    SGM698 --> TBLSTR
    SGM698 --> OPTIONS
    SGM698 --> SCHUSR
    SGM698 --> SGM697
    SGM698 --> SGM551
```

**Dependency Map:**

| Component | Depends On |
|---|---|
| SGM698CL | SGM580, SGM698 |
| SGM698 | SGM698FM, SGMCFF, SGMCCUL1, SGMCCT, TBLSTR, OPTIONS, SCHUSR, SGM697, SGM551 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SGM698FM (SCRN1, SCRN2, SCRN4, SCRN5) | Search, subfile, detail, and print screens |
| Business Logic | SGM698 (RPG) | Mode switching, subfile positioning, record selection |
| Access Control | SGM580 (via SGM698CL) | SCH group, min level 1 |
| Data Access | SGMCFF, SGMCCUL1, SGMCCT, TBLSTR, OPTIONS, SCHUSR | Read access; writes routed via SGM697 |
| External Services | SGM697 (new record), SGM551 (search) | Downstream programs for creation and lookup |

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
| Program type | OPM RPG (fixed-format) | Legacy shared with enquiry module |
| Shared program | SGM698 used by S52 (enquiry) and S53 (maintenance) | Mode toggled via FLG |
| External calls | 2 (SGM697, SGM551) | Moderate coupling |

**Hard-coded Values:**
- FLG='M' in SGM698CL to force maintenance mode
- GST computed at display time — not stored in the fee record

**Obsolete Techniques:**
- OPM RPG; indicator 63 controls Cmd 09 visibility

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
| SGM697 | RPG | Available (SCSRC) | New fee request entry |
| SGM551 | RPG | Available (SCSRC) | Course Unit Enquiry |

### A.3 Display Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM698FM | DDS | Yes | Staged; shared with SGM698C2 (S52) |

### A.6 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 6 | 6 | 0 |
| Programs | 3 | 3 | 0 |
| Display Files | 1 | 1 | 0 |

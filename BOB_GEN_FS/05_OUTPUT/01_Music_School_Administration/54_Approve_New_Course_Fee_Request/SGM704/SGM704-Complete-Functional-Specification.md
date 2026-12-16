# Complete Functional Specification: Approve New Course Fee Request

**Module:** Approve New Course Fee Request
**Primary Program:** SGM704 (direct call — no CL wrapper)
**Display File:** SGM704FM
**Menu Option S No:** 54
**Document Version:** 1.0
**Date:** 2026-12-16

---

## Section 1: Executive Summary

The Approve New Course Fee Request module allows authorised users to review and approve pending New Course Unit Fee Request records. The module uses a two-screen design: an entry filter screen (SCRN0) where the user enters a course code and optional fee start date, and an approval subfile (SCRN1) showing matching fee requests. Users select records for approval (Option A) or view details (Option I), then confirm approval with Cmd 08.

SGM704 is called directly with no CL wrapper — no SGM580 authentication call is present. Access is controlled at the menu level.

| Source File | Type | Description |
|---|---|---|
| SGM704 | RPG | Interactive approval program |
| SGM704FM | DDS | Display file (SCRN0 entry, SCRN1 approval subfile, SCRN4 detail) |

---

## Section 2: Program Overview

| Attribute | SGM704 |
|---|---|
| Program Type | OPM RPG |
| Library | BIBASSRC/SCSRC |
| Last Modified | 21/04/2021 |
| Author | TAYLH |
| Purpose | Interactive approval of New Course Unit Fee Request records |
| Entry Parameters | None |
| Files Accessed | SGMCFF, SGMCCUL1, SGMCCT, SGMCCTJ1, TBLSTR, OPTIONS, SCHUSR |
| External Calls | DAT508, DAT507 |

---

## Section 3: Functional Specification

### 3.1 Entry Filter (SCRN0)

| Field | Value |
|---|---|
| Function Name | Entry Filter |
| Description | Accepts a course code and optional fee start date to filter the approval subfile |
| Trigger | Program start |
| Inputs | Course code (8 characters), fee start date (optional) |
| Processing | 1. Display SCRN0. 2. User enters course code (mandatory). 3. Optionally enter fee start date. 4. Cmd 03 opens course code search. 5. Cmd 07 (Accept) proceeds to SCRN1 with filter applied. |
| Files Used | SGMCCT (course code lookup) |

### 3.2 Approval Subfile Load (SCRN1)

| Field | Value |
|---|---|
| Function Name | Load Approval Subfile |
| Description | Reads SGMCFF records matching the course code and date filter; enriches each row |
| Trigger | Cmd 07 on SCRN0 |
| Inputs | Course code, optional fee start date |
| Processing | 1. Read SGMCFF via SGMCCUL1 keyed by course code. 2. Apply date filter if provided. 3. For each row: read TBLSTR for store name; read OPTIONS for GST; compute fee-with-GST. 4. Display rows in subfile. 5. Already-processed rows shown in blue (protected from selection). |
| Files Used | SGMCFF, SGMCCUL1, SGMCCTJ1, TBLSTR, OPTIONS |

### 3.3 Select for Approval (Option A)

| Field | Value |
|---|---|
| Function Name | Mark Record for Approval |
| Description | Marks the selected fee request row for batch approval |
| Trigger | User enters 'A' next to a subfile row |
| Inputs | Selected fee request key |
| Processing | Set selection flag for the row in subfile. Row is included in approval batch on Cmd 08. |

### 3.4 View Details (Option I)

| Field | Value |
|---|---|
| Function Name | View Fee Request Detail |
| Description | Opens SCRN4 to show full fee components and audit fields for the selected row |
| Trigger | User enters 'I' next to a subfile row |
| Files Used | SGMCFF, SCHUSR |

### 3.5 Confirm Approve (Cmd 08)

| Field | Value |
|---|---|
| Function Name | Confirm Approval |
| Description | Updates all A-marked fee requests to Approved status |
| Trigger | Cmd 08 pressed (visible only when subfile has records — indicator 51) |
| Inputs | All rows marked with 'A' |
| Processing | 1. Loop through all rows where selection = 'A'. 2. Update SGMCFF status to Approved for each. 3. Set Updated By and Updated Date. |
| Files Used | SGMCFF (update) |
| Error Codes | None identified from source |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Entry Filter | Accept course code and date filter | Course code, date | Filter criteria | SGMCCT |
| Subfile Load | Load matching fee requests | Filter criteria | Approval subfile | SGMCFF, SGMCCUL1, SGMCCTJ1, TBLSTR, OPTIONS |
| Selection | Mark records for approval | Option A | Selected rows | SGMCFF |
| Detail View | Display all fee components | Fee request key | SCRN4 | SGMCFF, SCHUSR |
| Approval | Update selected records to Approved | Selected rows | Updated SGMCFF status | SGMCFF |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Menu Selection] --> B[SGM704: Display SCRN0 entry filter]
    B --> C{User Action on SCRN0}
    C -- Cmd 03 --> D[Course code search]
    D --> B
    C -- Cmd 07 --> E[Load SCRN1 approval subfile]
    C -- Cmd 01 --> Z[Return to menu]
    E --> F{User Action on SCRN1}
    F -- Option A --> G[Mark row for approval]
    G --> F
    F -- Option I --> H[Display SCRN4 detail]
    H --> F
    F -- Cmd 08 --> I{Subfile has records}
    I -- Yes --> J[Update all A-marked records to Approved in SGMCFF]
    J --> E
    I -- No --> F
    F -- Roll --> K[Page subfile]
    K --> F
    F -- Cmd 01 --> B
```

### Process Flow Narrative

1. SGM704 is invoked directly (no authentication CL). Access is controlled at menu level.
2. SCRN0 (entry filter) is displayed. The user enters a course code (mandatory) and optional fee start date.
3. Cmd 03 on SCRN0 opens a course code search.
4. Cmd 07 on SCRN0 proceeds to SCRN1 with the filter applied.
5. The approval subfile is loaded with SGMCFF records matching the course code and date.
6. Each row is enriched with store name (TBLSTR) and GST-inclusive fee (OPTIONS).
7. Rows that have already been processed are displayed in blue and cannot be selected.
8. The user enters 'A' to select rows for approval, 'I' to view full detail on SCRN4.
9. Cmd 08 is visible only when the subfile has records (indicator 51). Pressing it updates all A-marked records to Approved in SGMCFF.
10. Cmd 01 on SCRN1 returns to SCRN0.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| Course code is mandatory | Entered on SCRN0 before proceeding |
| Fee start date blank | Subfile shows all fee requests for the course |
| Indicator 51 set | Subfile has records; Cmd 08 visible |
| Indicator 51 not set | Subfile empty; Cmd 08 hidden |
| Indicator 12 set for a row | Row is already processed; displayed in blue; protected from 'A' selection |
| Option 'A' entered | Row marked for approval batch |
| Option 'I' entered | SCRN4 detail view opened |
| Cmd 08 pressed | All 'A'-marked rows updated to Approved in SGMCFF |

---

## Section 7: State Transitions

| State | Trigger | Next State |
|---|---|---|
| Idle (SCRN0) | Cmd 07 with valid course code | Subfile loaded (SCRN1) |
| Subfile (SCRN1) | Option A on row | Row marked for approval |
| Subfile (SCRN1) | Cmd 08 | Marked rows updated to Approved |
| Subfile (SCRN1) | Option I | SCRN4 detail view |
| SCRN4 | Cmd 01 | Return to SCRN1 |
| SCRN1 | Cmd 01 | Return to SCRN0 |
| SCRN0 | Cmd 01 | Return to menu |

---

## Section 8: Business Rules

| ID | Rule | Source |
|---|---|---|
| BR-SGM704-001 | Course code is entered on SCRN0 as mandatory filter before subfile is shown | SGM704 source |
| BR-SGM704-002 | Cmd 03 on SCRN0 opens course code search | SGM704 source |
| BR-SGM704-003 | Option A marks fee request for approval | SGM704 source |
| BR-SGM704-004 | Option I opens SCRN4 showing all fee components and audit fields | SGM704 source |
| BR-SGM704-005 | Cmd 08 approves all A-marked fee requests; only visible when subfile has records (indicator 51) | SGM704 source |
| BR-SGM704-006 | Each subfile row shows Pay indicator and O/S indicator as informational fields | SGM704 source |
| BR-SGM704-007 | Already-processed rows shown in blue (indicator 12) and protected from selection | SGM704 source |

---

## Section 9: User Stories

### US-SGM704-001: Filter Fee Requests by Course and Date

**As an** authorised user,
**I want to** enter a course code and optional fee start date on the filter screen,
**So that** I can focus the approval list on the specific course fees I need to review.

**Acceptance Criteria:**
- The filter screen accepts a course code and optional start date.
- Pressing Cmd 07 loads the approval subfile filtered to matching records.

---

### US-SGM704-002: Search for a Course Code

**As an** authorised user,
**I want to** press Cmd 03 on the filter screen to search for a course code,
**So that** I can find the correct course without knowing its code.

**Acceptance Criteria:**
- Pressing Cmd 03 opens a course code search screen.
- Selecting a course populates the course code field.

---

### US-SGM704-003: Mark Fee Requests for Approval

**As an** authorised user,
**I want to** enter A next to fee request rows in the approval list,
**So that** I can select the specific records I want to approve.

**Acceptance Criteria:**
- Entering A marks a row for approval.
- Multiple rows can be marked in a single pass.
- Already-processed rows are displayed in blue and cannot be selected.

---

### US-SGM704-004: View Fee Request Details Before Approving

**As an** authorised user,
**I want to** enter I next to a fee request to view its full details,
**So that** I can verify all fee components before approving.

**Acceptance Criteria:**
- Entering I opens the detail view showing all fee components and audit information.
- After viewing, the user is returned to the approval list.

---

### US-SGM704-005: Confirm Approval

**As an** authorised user,
**I want to** press Cmd 08 to approve all A-marked fee requests at once,
**So that** the approved fees become effective and the records are marked accordingly.

**Acceptance Criteria:**
- Pressing Cmd 08 updates all A-marked fee request records to Approved status.
- Cmd 08 is only visible and active when the subfile contains records.

---

### Validation Rules

| Validation | Condition | Action |
|---|---|---|
| Course code entry | Required on SCRN0 | Cannot proceed to SCRN1 without course code |
| Row protection | Indicator 12 set for already-processed rows | Selection field protected; 'A' cannot be entered |
| Cmd 08 availability | Indicator 51 must be set | Cmd 08 only shown when subfile has records |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related File |
|---|---|---|---|
| New Course Fee Request | Fee requests being reviewed and approved | Course unit, store, peak hour, start date, fees, pay indicator, OS indicator, status | SGMCFF |
| Course Master | Course filtered by course code | Course code, description | SGMCCT, SGMCCTJ1 |
| Course Unit Master | Course unit name for each row | Unit code, short name | SGMCCUL1 |
| School Store | Store name for display | Store number, store name | TBLSTR |
| System Options | GST rate for fee display | GST percentage | OPTIONS |
| School User | Audit information in detail view | User ID, name | SCHUSR |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGMCFF | PF | Yes | No | Yes | No | Fee request records; updated to Approved on Cmd 08 |
| SGMCCUL1 | LF | Yes | No | No | No | Course unit logical for subfile access |
| SGMCCT | PF | Yes | No | No | No | Course description lookup on SCRN0 |
| SGMCCTJ1 | LF | Yes | No | No | No | Course logical for keyed read |
| TBLSTR | PF | Yes | No | No | No | Store name for each subfile row |
| OPTIONS | PF | Yes | No | No | No | GST rate for fee display |
| SCHUSR | PF | Yes | No | No | No | Audit fields in SCRN4 |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu | SGM704 | Program invocation |
| 2 | User input | SGM704 | Course code and optional date filter |
| 3 | SGMCCT | SGM704 | Course description for SCRN0 |
| 4 | SGMCFF via SGMCCUL1 | SGM704 | Fee request records for subfile |
| 5 | TBLSTR | SGM704 | Store name for each row |
| 6 | OPTIONS | SGM704 | GST rate |
| 7 | SGM704 | SCRN1 | Populated approval subfile |
| 8 | SGMCFF | SGM704 | Full fee detail for SCRN4 |
| 9 | SCHUSR | SGM704 | Audit information for SCRN4 |
| 10 | SGM704 | SGMCFF | Approved status update on Cmd 08 |

---

## Section 13: User Interface Analysis

**SCRN0 — Approve New Fee Request (green-screen title: 'Approve New Fee Request')**

| Field | Type | I/O | Description |
|---|---|---|---|
| Course Code | Alphanumeric (8) | Input | Mandatory course code filter |
| Fee Start Date | Date | Input | Optional start date filter |

**SCRN1 — Approve New Course Fee Request (green-screen title: 'Approve New Course Fee Request')**

| Column | Description |
|---|---|
| Selection | Option field (A = approve, I = view detail) |
| Course Unit | 8-character short name |
| Description | 20-character course description |
| School/Store | Store number and name |
| Peak Hour | 1-character indicator |
| Fee Start Date | Effective date |
| Fee | Monthly fee before GST |
| Fee + GST | Total monthly fee |
| Pay | Payment indicator |
| O/S | Outstanding balance indicator |

**SCRN4 — View New Fee Request Details**
Displays: all fee components, audit information (same as SGM698 SCRN4).

**Function Keys:**

| Key | Function | Condition |
|---|---|---|
| Cmd 01 | Return | Always |
| Cmd 03 | Search course code (SCRN0) | On SCRN0 |
| Cmd 07 | Accept — proceed to SCRN1 | On SCRN0 |
| Cmd 08 | Confirm Approve | Visible when indicator 51 is set (subfile has records) |
| Roll Up/Down | Page subfile | Always on SCRN1 |

**Color Coding:**

| Color | Usage |
|---|---|
| Blue | Already-processed rows (indicator 12) — protected from selection |

---

## Section 14: Reports

No reports generated by this module.

---

## Section 15: External Interfaces

**Program Calls:**

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| DAT508 | SGM704 | Date formatting | Date fields |
| DAT507 | SGM704 | Date conversion | Date fields |

**Display Files:**

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SGM704FM | SGM704 | SCRN0, SCRN1, SCRN4 | Entry filter, approval subfile, detail view |

---

## Section 16: Error Handling

No explicit error monitor blocks identified from source. Field protection prevents invalid selections on processed rows.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| Menu-level access | No CL/SGM580 wrapper | Access controlled at menu level only |
| Row protection | Indicator 12 | Processed rows cannot be selected |
| Cmd 08 visibility | Indicator 51 | Approval only possible when subfile is populated |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu | (user) | SGM704 |
| 1 | SGM704 | Menu | DAT508, DAT507 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU --> SGM704
    SGM704 --> SGM704FM
    SGM704 --> SGMCFF
    SGM704 --> SGMCCUL1
    SGM704 --> SGMCCT
    SGM704 --> SGMCCTJ1
    SGM704 --> TBLSTR
    SGM704 --> OPTIONS
    SGM704 --> SCHUSR
    SGM704 --> DAT508
    SGM704 --> DAT507
```

**Dependency Map:**

| Component | Depends On |
|---|---|
| SGM704 | SGM704FM, SGMCFF, SGMCCUL1, SGMCCT, SGMCCTJ1, TBLSTR, OPTIONS, SCHUSR, DAT508, DAT507 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SGM704FM (SCRN0, SCRN1, SCRN4) | Entry filter, approval subfile, detail view |
| Business Logic | SGM704 (RPG) | Subfile load, row protection, batch approval |
| Access Control | Menu level only | No SGM580 authentication |
| Data Access | SGMCFF (read + update), SGMCCUL1, SGMCCT, SGMCCTJ1, TBLSTR, OPTIONS, SCHUSR | Mixed read/update |
| External Services | DAT508, DAT507 | Date utilities |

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
        decimal Monthly_Fee
        string Pay_Indicator
        string OS_Indicator
        string Status
    }
    COURSE_MASTER {
        string Course_Code PK
        string Description
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        string Course_Code FK
        string Short_Name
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

    COURSE_UNIT_MASTER }o--|| COURSE_MASTER : "belongs to"
    NEW_COURSE_FEE_REQUEST }o--|| COURSE_UNIT_MASTER : "for unit"
    NEW_COURSE_FEE_REQUEST }o--|| SCHOOL_STORE : "at store"
    NEW_COURSE_FEE_REQUEST }o--|| SCHOOL_USER : "approved by"
    SYSTEM_OPTIONS ||--o{ NEW_COURSE_FEE_REQUEST : "GST rate applied to"
```

---

## Section 22: Technical Observations

**Code Complexity:**

| Metric | Value | Assessment |
|---|---|---|
| Program type | OPM RPG (fixed-format) | Legacy; no ILE |
| Authentication | None (menu-level only) | Lower security boundary than other modules |
| Screens | 3 (SCRN0, SCRN1, SCRN4) | Multi-step approval flow |
| Write operations | SGMCFF update on Cmd 08 | Single file update |

**Hard-coded Values:**
- Indicator 51 controls Cmd 08 visibility (subfile populated)
- Indicator 12 marks already-processed rows (blue protection)
- Indicator 63 — Unable to determine usage from source

**Obsolete Techniques:**
- OPM RPG; indicator-driven screen conditioning

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGMCFF | PF | Yes | New Course Fee Request — staged |
| SGMCCUL1 | LF | Yes | Course Unit logical — staged |
| SGMCCT | PF | Yes | Course Master — available in SCSRC |
| SGMCCTJ1 | LF | Yes | Course logical — staged |
| TBLSTR | PF | Yes | Store Table — available in SCSRC |
| OPTIONS | PF | Yes | System Options — available in SCSRC |
| SCHUSR | PF | Yes | School User — available in SCSRC |

### A.2 Programs

| Object | Type | Available | Notes |
|---|---|---|---|
| DAT508 | RPG | Available (CTLSRC) | Date formatting |
| DAT507 | RPG | Available (CTLSRC) | Date conversion |

### A.3 Display Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM704FM | DDS | Yes | Staged in 01_SOURCE_FILE |

### A.6 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 7 | 7 | 0 |
| Programs | 2 | 2 | 0 |
| Display Files | 1 | 1 | 0 |

# Complete Functional Specification: Studio Booking Charge Header Maintenance

**Module:** Studio Booking Charge Header Maintenance
**Primary Program:** SRM508
**CL Controller:** SRM508CL
**Display File:** SRM508FM
**Menu Option S No:** 58
**Document Version:** 1.0
**Date:** 2026-12-16

---

## Section 1: Executive Summary

The Studio Booking Charge Header Maintenance module allows authorised School (SCH) users to create and maintain Studio Booking Charge Header records. A Charge Header defines a named charge type with an associated GL Interface number and status. The header is the parent record; detail-level charge criteria are maintained via SRM520 (S59).

A key design feature is dual-role maintenance: AFD (Administration Finance Division) users own the GL Interface No. and status fields; EDU users maintain all other header fields. This split was introduced in October 2008.

Authentication is enforced by SGM580 requiring SCH group membership at minimum access level 1.

| Source File | Type | Description |
|---|---|---|
| SRM508CL | CL | Controller program — authentication, parameter passing |
| SRM508 | RPG | Interactive display program |
| SRM508FM | DDS | Display file (SCRN1 search, SCRN2 detail) |

---

## Section 2: Program Overview

| Attribute | SRM508CL | SRM508 |
|---|---|---|
| Program Type | CL | OPM RPG |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | 20/10/2000 | 20/10/2000 |
| Last Modified | 02/10/2008 | 02/10/2008 |
| Author | TAYLH / TEECH | TAYLH / TEECH |
| Purpose | Authenticate and launch SRM508 | Studio booking charge header create, view, update |
| Entry Parameters | None | User group, access level |
| Files Accessed | SCHUSR | SGMSRH, SGMSRD, SCHGLRL1, OPTIONS, SCHUSR, MENUCTL |
| External Calls | SGM580, SRM508 | SRM520, DAT508 |

---

## Section 3: Functional Specification

### 3.1 CL Controller (SRM508CL)

| Field | Value |
|---|---|
| Function Name | Authentication and Launch |
| Description | Calls SGM580 for user authentication; on success, calls SRM508 |
| Trigger | Menu selection |
| Processing | 1. Call SGM580 with USRGRP=SCH, MINLVL=1. 2. If authenticated, call SRM508. |
| Programs Called | SGM580, SRM508 |

### 3.2 Charge Number Entry (SCRN1)

| Field | Value |
|---|---|
| Function Name | Charge Number Entry |
| Description | Accepts a 6-digit charge number; retrieves the charge header for display |
| Trigger | Program start |
| Inputs | Charge number (6 digits) |
| Processing | 1. Display SCRN1. 2. User enters charge number. 3. Chain SGMSRH by charge number. 4. Display charge description alongside. |
| Files Used | SGMSRH |

### 3.3 Search Charge Number (Cmd 03 on SCRN1)

| Field | Value |
|---|---|
| Function Name | Charge Number Search |
| Description | Opens a search to find an existing charge number |
| Trigger | Cmd 03 pressed on SCRN1 |
| Processing | Open charge number lookup. Selected number populates SCRN1. |

### 3.4 Proceed to Detail (Cmd 07 on SCRN1)

| Field | Value |
|---|---|
| Function Name | Navigate to Detail |
| Description | Moves to SCRN2 for create or edit of the charge header |
| Trigger | Cmd 07 pressed on SCRN1 |
| Processing | If charge exists: load attributes into SCRN2 for editing. If not: blank SCRN2 for new entry. |
| Files Used | SGMSRH (read) |

### 3.5 Create / Update Charge Header (Cmd 07 on SCRN2)

| Field | Value |
|---|---|
| Function Name | Create or Update Charge Header |
| Description | Saves the charge header record |
| Trigger | Cmd 07 pressed on SCRN2 |
| Inputs | Description, GL Interface No., charge status |
| Processing | Validate GL Interface No. via SCHGLRL1. Validate status change rules (no Inactive if active details). Write or update SGMSRH. Record audit fields. |
| Files Used | SGMSRH (write/update), SCHGLRL1 (GL validation), OPTIONS (status reference), SCHUSR (audit) |
| Programs Called | DAT508 |

### 3.6 GL Interface Number Search (Cmd 02 on SCRN2)

| Field | Value |
|---|---|
| Function Name | GL Number Search |
| Description | Opens GL Interface number search to find a valid GL number |
| Trigger | Cmd 02 pressed on SCRN2 |
| Files Used | SCHGLRL1 |

### 3.7 View Detail Records (Cmd 03 on SCRN2)

| Field | Value |
|---|---|
| Function Name | Navigate to Detail Records |
| Description | Opens SRM520 to maintain charge detail records for this header |
| Trigger | Cmd 03 pressed on SCRN2 |
| Programs Called | SRM520 |

### 3.8 Status Change Validation

| Field | Value |
|---|---|
| Function Name | Status to Inactive Blocked |
| Description | Prevents status change to Inactive if active detail records exist |
| Trigger | Cmd 07 on SCRN2 when status = 'I' |
| Processing | Read SGMSRD for active details linked to this charge header. If found and status is 'I': display error; block save. |
| Files Used | SGMSRD (read) |

### 3.9 Delete Blocked if Details Exist

| Field | Value |
|---|---|
| Function Name | Delete Guard |
| Description | Prevents deletion of charge header when detail records exist |
| Trigger | Delete attempt on the charge header |
| Processing | Check SGMSRD for any detail records for this charge number. If found: block deletion with error. |
| Files Used | SGMSRD (read) |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication | Verify SCH access level 1 | User profile | Allow/deny | SGM580 |
| Charge Lookup | Retrieve charge header by number | Charge number | Header attributes | SGMSRH |
| Charge Create | Create new charge header | Header fields | New SGMSRH record | SGMSRH, SCHUSR |
| Charge Update | Update charge header fields | Modified fields | Updated SGMSRH | SGMSRH, SCHGLRL1, SGMSRD |
| Status Validation | Block Inactive status if active details | Charge no, status | Allow/block | SGMSRD |
| Delete Guard | Block header delete if details exist | Charge number | Allow/block | SGMSRD |
| Detail Navigation | Navigate to SRM520 for detail maintenance | Charge number | (call SRM520) | SRM520 |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Menu Selection] --> B[SRM508CL: Call SGM580]
    B --> C{Authenticated}
    C -- No --> Z[Session Ends]
    C -- Yes --> D[SRM508: Display SCRN1]
    D --> E{User Action on SCRN1}
    E -- Enter charge number --> F[Lookup SGMSRH]
    F --> D
    E -- Cmd 03 --> G[Charge number search]
    G --> D
    E -- Cmd 07 --> H{Charge exists in SGMSRH}
    H -- Yes --> I[Load SCRN2 with existing data]
    H -- No --> J[Display blank SCRN2 for new entry]
    I --> K{User Action on SCRN2}
    J --> K
    K -- Cmd 07 --> L{Status changing to Inactive}
    L -- Yes --> M{Active SGMSRD details exist}
    M -- Yes --> N[Block save - display error]
    N --> K
    M -- No --> O[Save SGMSRH]
    O --> D
    L -- No --> O
    K -- Cmd 02 --> P[GL number search SCHGLRL1]
    P --> K
    K -- Cmd 03 --> Q[Navigate to SRM520 detail maint]
    Q --> D
    K -- Cmd 01 --> D
    E -- Cmd 01 --> R[Return to menu]
```

### Process Flow Narrative

1. SRM508CL calls SGM580 (SCH, min level 1). Failure ends the session.
2. SRM508 displays SCRN1 (charge number entry screen).
3. The user enters a 6-digit charge number. The system retrieves the charge header from SGMSRH.
4. Cmd 03 on SCRN1 opens a charge number search.
5. Cmd 07 on SCRN1 navigates to SCRN2. If the charge exists, attributes are loaded for editing. If not, a blank form is shown.
6. On SCRN2, the user may edit description, GL Interface No. (Cmd 02 opens GL search), and status.
7. If the user attempts to change status to Inactive (I) and active SGMSRD detail records exist, the save is blocked.
8. Cmd 07 on SCRN2 saves the charge header (create or update), recording audit information.
9. Cmd 03 on SCRN2 navigates to SRM520 for charge detail maintenance.
10. Cmd 01 returns to the previous screen.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| Charge found in SGMSRH | SCRN2 loaded with existing data |
| Charge not found | Blank SCRN2 for new record |
| Status = 'I' on save | Check SGMSRD for active details |
| Active SGMSRD details found with status = 'I' | Block save; display error (Jan 2008 rule) |
| Delete attempted with SGMSRD details | Block deletion (Nov 2007 rule) |
| GL Interface No. entered | Validate against SCHGLRL1 |
| Status prompt (?) | Valid status codes displayed |

---

## Section 7: State Transitions

| State | Trigger | Next State |
|---|---|---|
| Search screen (SCRN1) | Cmd 07 | Detail screen (SCRN2) |
| SCRN2 | Cmd 07 (valid) | Record saved; return to SCRN1 |
| SCRN2 | Cmd 07 (Inactive blocked) | Error shown; remain on SCRN2 |
| SCRN2 | Cmd 03 | SRM520 detail maintenance |
| SRM520 | Return | SCRN1 |
| SCRN1 | Cmd 01 | Return to menu |

---

## Section 8: Business Rules

| ID | Rule | Source |
|---|---|---|
| BR-SRM508-001 | Charge header retrieved by 6-digit charge number from SGMSRH | SRM508 source |
| BR-SRM508-002 | Cmd 03 on SCRN1 opens charge number search | SRM508 source |
| BR-SRM508-003 | New charge: blank SCRN2; Cmd 07 creates record in SGMSRH | SRM508 source |
| BR-SRM508-004 | Existing charge: SCRN2 loaded; Cmd 07 updates SGMSRH | SRM508 source |
| BR-SRM508-005 | Cmd 02 on SCRN2 opens GL Interface number search via SCHGLRL1 | SRM508 source |
| BR-SRM508-006 | Status field has prompt (?); description shown with valid code | SRM508 source |
| BR-SRM508-007 | Status cannot change to Inactive if active SGMSRD detail records exist (Jan 2008) | SRM508 source |
| BR-SRM508-008 | Cmd 03 on SCRN2 navigates to SRM520 for charge detail maintenance | SRM508 source |
| BR-SRM508-009 | Deletion blocked if SGMSRD detail records exist (Nov 2007) | SRM508 source |
| BR-SRM508-010 | AFD maintains GL Interface No. and status; EDU maintains other fields (Oct 2008 split) | SRM508 source |

---

## Section 9: User Stories

### US-SRM508-001: Create a New Studio Booking Charge Header

**As an** AFD or EDU user,
**I want to** enter a new charge number and fill in the charge header details,
**So that** a new studio booking charge type is registered in the system.

**Acceptance Criteria:**
- Entering a charge number that does not exist presents blank fields on SCRN2.
- The user enters description, GL Interface number, and status.
- Pressing Cmd 07 saves the new charge header.

---

### US-SRM508-002: Update an Existing Charge Header

**As an** EDU user,
**I want to** retrieve an existing charge header and update its description and other attributes,
**So that** the charge definition remains accurate.

**Acceptance Criteria:**
- Entering an existing charge number loads the header on SCRN2.
- Modified fields are saved on Cmd 07.
- Last Updated By and Last Updated Date are automatically recorded.

---

### US-SRM508-003: Search for a GL Interface Number

**As a** user maintaining a charge header,
**I want to** press Cmd 02 on SCRN2 to search for a GL Interface number,
**So that** I can correctly link the charge to the right general ledger account.

**Acceptance Criteria:**
- Pressing Cmd 02 opens the GL number search.
- Selecting a GL number populates the field and displays the GL description.

---

### US-SRM508-004: Navigate to Charge Detail Maintenance

**As an** EDU user,
**I want to** press Cmd 03 on SCRN2 to navigate to SRM520,
**So that** I can maintain the detail-level criteria for this charge.

**Acceptance Criteria:**
- Pressing Cmd 03 on SCRN2 opens SRM520 for the current charge number.
- After maintaining details, the user is returned to the charge header screen.

---

### US-SRM508-005: Status Cannot Be Set to Inactive With Active Details

**As a** system rule,
**I want to** prevent a charge header from being set to Inactive if it has active detail records,
**So that** active studio bookings are not broken by an inadvertent status change.

**Acceptance Criteria:**
- Attempting to set Status to Inactive when active detail records exist shows an error.
- The status change is not saved.

---

### US-SRM508-006: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can maintain charge headers,
**So that** charge header data is protected from unauthorised changes.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.

---

### Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User group and level | Not SCH or below level 1 | SGM580 denies; session ends |
| GL Interface No. | Number not found in SCHGLRL1 | Error displayed; save blocked |
| Status to Inactive | Active SGMSRD details exist | Error displayed; save blocked |
| Delete | SGMSRD details exist | Deletion blocked |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related File |
|---|---|---|---|
| Studio Booking Charge Header | Charge type records being created or maintained | Charge no, description, GL no, status, audit fields | SGMSRH |
| Studio Booking Charge Detail | Detail records used for delete and status validation | Charge no, detail status | SGMSRD |
| GL Interface Number Table | Validates and provides GL interface numbers | GL no, description | SCHGLRL1 |
| System Options | Reference data for status values | Status codes | OPTIONS |
| School User | Audit information | User ID, name | SCHUSR |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGMSRH | PF | Yes | Yes | Yes | No | Studio Booking Charge Header records |
| SGMSRD | PF | Yes | No | No | No | Detail records — used for validation only |
| SCHGLRL1 | LF | Yes | No | No | No | GL Interface logical for validation and search |
| OPTIONS | PF | Yes | No | No | No | Status code reference |
| SCHUSR | PF | Yes | No | No | No | Audit information |
| MENUCTL | PF | Yes | No | No | No | Menu control reference |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu | SRM508CL | Program invocation |
| 2 | SRM508CL | SGM580 | Authentication request |
| 3 | SRM508CL | SRM508 | User context |
| 4 | User input | SRM508 | Charge number |
| 5 | SGMSRH | SRM508 | Charge header attributes |
| 6 | SCHGLRL1 | SRM508 | GL Interface description |
| 7 | SGMSRD | SRM508 | Active detail check (status and delete guard) |
| 8 | SCHUSR | SRM508 | User identity for audit |
| 9 | DAT508 | SRM508 | Formatted date/time |
| 10 | SRM508 | SGMSRH | Written/updated charge header |
| 11 | SRM508 | SRM520 | Detail maintenance navigation |

---

## Section 13: User Interface Analysis

**SCRN1 — Studio Booking Charge Header (green-screen title: 'Studio Booking Charge Header')**

| Field | Type | I/O | Description |
|---|---|---|---|
| Charge Number | Numeric (6) | Input | Charge header to retrieve |

**SCRN2 — Studio Booking Charge Header Detail**

| Field | Type | I/O | Description |
|---|---|---|---|
| Charge Number | Numeric (6) | Output | Display only |
| Description | Alphanumeric (40) | Input | Charge description |
| GL Interface No. | Numeric (6) | Input | GL number (Cmd 02 search available) |
| Charge Status | Alphanumeric (1) | Input | Status code (? = prompt) |
| Record Created By | Alphanumeric | Output | User ID and name |
| Created Date | Date | Output | Date and time of creation |
| Last Updated By | Alphanumeric | Output | User ID and name |
| Last Updated Date | Date | Output | Date and time of last update |

**Function Keys:**

| Key | Function | Condition |
|---|---|---|
| Cmd 01 | Return | Always |
| Cmd 02 | Search GL No. | On SCRN2 |
| Cmd 03 | Search Charge No. / View Details | SCRN1 / SCRN2 |
| Cmd 05 | Print File | On SCRN1 |
| Cmd 07 | Accept (save) | Always |
| Roll Up/Down | Page through headers | On SCRN1 |

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Charge Header File Print | Cmd 05 on SCRN1 | SRM508 (internal) | List of charge header records |

---

## Section 15: External Interfaces

**Program Calls:**

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SRM508CL | Authentication | USRGRP=SCH, MINLVL=1 |
| SRM520 | SRM508 | Charge detail maintenance (Cmd 03 on SCRN2) | Charge number |
| DAT508 | SRM508 | Date formatting | Date fields |

**Display Files:**

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SRM508FM | SRM508 | SCRN1, SCRN2 | Charge entry and detail |

---

## Section 16: Error Handling

| Error | Condition | Action |
|---|---|---|
| Status to Inactive blocked | Active SGMSRD details exist | Error displayed; save prevented |
| Delete blocked | SGMSRD details exist | Delete prevented |
| GL number not found | GL number not in SCHGLRL1 | Error displayed |

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| User group verification | SGM580 | Only SCH group users permitted |
| Access level | SGM580 | Minimum level 1 required |
| Field-level role split | Application logic | AFD edits GL/status; EDU edits other fields (Oct 2008) |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu | (user) | SRM508CL |
| 1 | SRM508CL | Menu | SGM580, SRM508 |
| 2 | SRM508 | SRM508CL | SRM520, DAT508 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU --> SRM508CL
    SRM508CL --> SGM580
    SRM508CL --> SRM508
    SRM508 --> SRM508FM
    SRM508 --> SGMSRH
    SRM508 --> SGMSRD
    SRM508 --> SCHGLRL1
    SRM508 --> OPTIONS
    SRM508 --> SCHUSR
    SRM508 --> MENUCTL
    SRM508 --> SRM520
    SRM508 --> DAT508
```

**Dependency Map:**

| Component | Depends On |
|---|---|
| SRM508CL | SGM580, SRM508 |
| SRM508 | SRM508FM, SGMSRH, SGMSRD, SCHGLRL1, OPTIONS, SCHUSR, MENUCTL, SRM520, DAT508 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SRM508FM (SCRN1, SCRN2) | Charge entry and detail |
| Business Logic | SRM508 (RPG) | Create, update with status and delete guards |
| Access Control | SGM580 (via SRM508CL) | SCH group, min level 1; field-level role split (AFD/EDU) |
| Data Access | SGMSRH (read/write/update), SGMSRD (read), SCHGLRL1, OPTIONS, SCHUSR, MENUCTL | Mixed operations |
| External Services | SRM520 (detail), DAT508 (dates) | Downstream detail maintenance and date formatting |

---

## Section 21: ERD

```mermaid
erDiagram
    STUDIO_BOOKING_CHARGE_HEADER {
        int Charge_Number PK
        string Description
        int GL_Interface_No FK
        string Status
        string Created_By
        date Created_Date
        string Last_Updated_By
        date Last_Updated_Date
    }
    STUDIO_BOOKING_CHARGE_DETAIL {
        int Charge_Number FK
        int Detail_Key PK
        string Student_Type
        string Group_Individual
        string Booking_Purpose
        int Instrument_Dept
        string Model_Code
        decimal Min_Booking_Hours
    }
    GL_INTERFACE_NUMBER {
        int GL_Number PK
        string GL_Description
    }
    SCHOOL_USER {
        string User_ID PK
        string User_Name
    }

    STUDIO_BOOKING_CHARGE_HEADER ||--o{ STUDIO_BOOKING_CHARGE_DETAIL : "has details"
    STUDIO_BOOKING_CHARGE_HEADER }o--|| GL_INTERFACE_NUMBER : "linked to"
    STUDIO_BOOKING_CHARGE_HEADER }o--|| SCHOOL_USER : "created/updated by"
```

---

## Section 22: Technical Observations

**Code Complexity:**

| Metric | Value | Assessment |
|---|---|---|
| Program type | OPM RPG (fixed-format) | Legacy; Oct 2000 original |
| Modification history | 4 entries (Oct 2000 to Oct 2008) | Active maintenance history |
| Dual-role field protection | AFD/EDU split (Oct 2008) | Application-level role enforcement |
| Referential integrity | At application level (Nov 2007, Jan 2008 rules) | No DB-level constraints |

**Hard-coded Values:**
- Status = 'I' triggers active-detail validation (Jan 2008 rule)

**Obsolete Techniques:**
- OPM RPG (fixed-format); indicator-driven screen conditioning

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGMSRH | PF | Yes | Studio Booking Charge Header — staged |
| SGMSRD | PF | Yes | Studio Booking Charge Detail — staged |
| SCHGLRL1 | LF | Yes | GL Interface logical — staged |
| OPTIONS | PF | Yes | System Options — available in SCSRC |
| SCHUSR | PF | Yes | School User — available in SCSRC |
| MENUCTL | PF | Yes | Menu Control — available in CTLSRC |

### A.2 Programs

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM580 | RPG | Available (SCSRC) | Authentication |
| SRM520 | RPG | Available (SCSRC) | Charge Detail Maintenance |
| DAT508 | RPG | Available (CTLSRC) | Date formatting |

### A.3 Display Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SRM508FM | DDS | Yes | Staged in 01_SOURCE_FILE |

### A.6 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 6 | 6 | 0 |
| Programs | 3 | 3 | 0 |
| Display Files | 1 | 1 | 0 |

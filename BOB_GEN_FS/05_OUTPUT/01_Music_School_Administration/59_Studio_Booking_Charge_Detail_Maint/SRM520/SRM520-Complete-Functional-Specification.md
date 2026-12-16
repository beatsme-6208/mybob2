# Complete Functional Specification: Studio Booking Charge Detail Maintenance

**Module:** Studio Booking Charge Detail Maintenance
**Primary Program:** SRM520
**CL Controller:** SRM520CL
**Display File:** SRM520FM
**Menu Option S No:** 59
**Document Version:** 1.0
**Date:** 2026-12-16

---

## Section 1: Executive Summary

The Studio Booking Charge Detail Maintenance module allows authorised School (SCH) users to maintain Studio Booking Charge Detail records for a given Charge Header. A Charge Detail defines the specific criteria under which a studio booking charge applies — including student type, group/individual booking, booking purpose, instrument department, model code, and minimum booking hours.

This module was created in October 2008 as part of a maintenance split from SRM508: AFD users maintain the charge header (GL Interface No. and status), while EDU users maintain the detail criteria through this module.

Authentication is enforced by SGM580 requiring SCH group membership at minimum access level 1.

| Source File | Type | Description |
|---|---|---|
| SRM520CL | CL | Controller program — authentication, parameter passing |
| SRM520 | RPG | Interactive display program |
| SRM520FM | DDS | Display file (SCRN1 search, SCRN2 detail) |

---

## Section 2: Program Overview

| Attribute | SRM520CL | SRM520 |
|---|---|---|
| Program Type | CL | OPM RPG |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | 06/10/2008 | 06/10/2008 |
| Author | TEECH | TEECH |
| Purpose | Authenticate and launch SRM520 | Studio booking charge detail create, view, update, delete |
| Entry Parameters | None | User group, access level |
| Files Accessed | SCHUSR | SGMSRH, SGMSRD, INVDPT, SCHGLRL1, OPTIONS, SCHUSR, MENUCTL |
| External Calls | SGM580, SRM520 | DAT508 |

---

## Section 3: Functional Specification

### 3.1 CL Controller (SRM520CL)

| Field | Value |
|---|---|
| Function Name | Authentication and Launch |
| Description | Calls SGM580 for user authentication; on success, calls SRM520 |
| Trigger | Menu selection or Cmd 03 from SRM508 |
| Processing | 1. Call SGM580 with USRGRP=SCH, MINLVL=1. 2. If authenticated, call SRM520. |
| Programs Called | SGM580, SRM520 |

### 3.2 Charge Number Entry (SCRN1)

| Field | Value |
|---|---|
| Function Name | Charge Number Entry |
| Description | Accepts a 6-digit charge number; retrieves the charge header for context |
| Trigger | Program start |
| Inputs | Charge number (6 digits) |
| Processing | 1. Display SCRN1. 2. User enters charge number. 3. Chain SGMSRH by charge number. 4. Display charge description. |
| Files Used | SGMSRH |

### 3.3 Proceed to Detail (Cmd 04 on SCRN1)

| Field | Value |
|---|---|
| Function Name | Navigate to Detail |
| Description | Navigates to SCRN2 for charge detail maintenance |
| Trigger | Cmd 04 pressed on SCRN1 |
| Processing | If detail record found: load into SCRN2. If not: blank SCRN2 for new entry. |
| Files Used | SGMSRD |

### 3.4 Student Type, Group/Individual, Booking Purpose Entry (SCRN2)

| Field | Value |
|---|---|
| Function Name | Charge Criteria Entry |
| Description | Accepts the three 1-character criteria fields with prompt support |
| Trigger | SCRN2 displayed |
| Inputs | Student Type (1 char, ? prompt), Group/Individual (1 char, ? prompt), Booking Purpose (1 char, ? prompt) |
| Processing | Accept input. On ? entry, display valid values. Display description alongside valid code. |

### 3.5 Instrument Department Search (Cmd 04 on SCRN2)

| Field | Value |
|---|---|
| Function Name | Instrument Department Lookup |
| Description | Opens instrument department search to find a valid department code |
| Trigger | Cmd 04 pressed on SCRN2 |
| Files Used | INVDPT |

### 3.6 Save Detail Record (Cmd 07 on SCRN2)

| Field | Value |
|---|---|
| Function Name | Create or Update Detail Record |
| Description | Saves the charge detail record |
| Trigger | Cmd 07 pressed on SCRN2 |
| Inputs | Student type, group/individual, booking purpose, instrument dept, model code, min booking hours |
| Processing | If new combination: write record to SGMSRD. If existing: update record. Record Last Updated By and date/time. |
| Files Used | SGMSRD (write/update), SCHUSR (audit) |
| Programs Called | DAT508 |

### 3.7 Delete Detail Record (Cmd 24 on SCRN2)

| Field | Value |
|---|---|
| Function Name | Delete Detail Record |
| Description | Deletes the current charge detail record |
| Trigger | Cmd 24 pressed on SCRN2 (only enabled when record exists — indicator 53) |
| Processing | Delete the current SGMSRD record. Return to SCRN1. |
| Files Used | SGMSRD (delete) |

### 3.8 Wave Batch Number

| Field | Value |
|---|---|
| Function Name | Wave Batch Number Assignment |
| Description | The RPG program uses a fixed Wave Batch Number of 03 for studio booking GL entries |
| Notes | Hardcoded in SRM520; not editable by the user |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication | Verify SCH access level 1 | User profile | Allow/deny | SGM580 |
| Charge Context | Retrieve charge header for display context | Charge number | Header description, GL no, status | SGMSRH |
| Detail Lookup | Find existing detail for the charge | Charge number | Detail attributes | SGMSRD |
| Detail Create | Create new detail record | Detail criteria | New SGMSRD record | SGMSRD, SCHUSR |
| Detail Update | Update existing detail record | Modified criteria | Updated SGMSRD | SGMSRD, SCHUSR |
| Detail Delete | Delete detail record (indicator 53 controlled) | Detail key | Deleted SGMSRD record | SGMSRD |
| Dept Search | Find instrument department code | (none) | Dept code | INVDPT |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Menu or SRM508 Cmd 03] --> B[SRM520CL: Call SGM580]
    B --> C{Authenticated}
    C -- No --> Z[Session Ends]
    C -- Yes --> D[SRM520: Display SCRN1]
    D --> E{User Action on SCRN1}
    E -- Enter charge number --> F[Lookup SGMSRH for context]
    F --> D
    E -- Cmd 03 --> G[Charge number search]
    G --> D
    E -- Cmd 04 --> H{SGMSRD record found}
    H -- Yes --> I[Load SCRN2 with existing detail]
    H -- No --> J[Display blank SCRN2 for new entry]
    I --> K{User Action on SCRN2}
    J --> K
    K -- Cmd 07 --> L[Save SGMSRD - create or update]
    L --> D
    K -- Cmd 24 --> M{Indicator 53 set}
    M -- Yes --> N[Delete SGMSRD record]
    N --> D
    M -- No --> K
    K -- Cmd 04 --> O[Instrument dept search INVDPT]
    O --> K
    K -- Cmd 01 --> D
    E -- Cmd 01 --> P[Return to menu]
```

### Process Flow Narrative

1. SRM520 may be invoked from the menu (via SRM520CL) or directly from SRM508 (Cmd 03 on SCRN2).
2. SRM520CL calls SGM580 (SCH, min level 1). Failure ends the session.
3. SRM520 displays SCRN1. The user enters a 6-digit charge number.
4. The system retrieves the charge header from SGMSRH and displays the charge description for context.
5. Cmd 03 on SCRN1 opens a charge number search.
6. Cmd 04 on SCRN1 navigates to SCRN2. If a matching SGMSRD record exists, it is loaded for editing. If not, a blank form is shown.
7. On SCRN2, the user enters Student Type, Group/Individual, Booking Purpose (each with ? prompts), Instrument Dept (Cmd 04 opens department search), Model Code, and Minimum Booking Hours.
8. The GL Interface No. and Charge Status are displayed read-only, inherited from the header.
9. Cmd 07 on SCRN2 saves the record (create or update), recording Last Updated By and date.
10. Cmd 24 is only available when a matching detail record was found (indicator 53). It deletes the SGMSRD record.
11. Cmd 01 returns to the previous screen.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| Charge number found in SGMSRH | Charge description shown as context |
| SGMSRD record found for charge | SCRN2 loaded with existing detail for editing |
| SGMSRD record not found | Blank SCRN2 for new detail entry |
| Cmd 07 for new combination | Write new SGMSRD record |
| Cmd 07 for existing record | Update existing SGMSRD record |
| Indicator 53 set | Cmd 24 visible and enabled |
| Indicator 53 not set | Cmd 24 hidden; delete not possible |
| '?' entered in criteria fields | Valid values displayed for selection |
| Cmd 04 on SCRN2 | INVDPT search opened |

---

## Section 7: State Transitions

| State | Trigger | Next State |
|---|---|---|
| Search screen (SCRN1) | Cmd 04 | Detail screen (SCRN2) |
| SCRN2 | Cmd 07 | Record saved; return to SCRN1 |
| SCRN2 | Cmd 24 (indicator 53) | Record deleted; return to SCRN1 |
| SCRN2 | Cmd 04 | Instrument dept search |
| SCRN1 | Cmd 01 | Return to menu |

---

## Section 8: Business Rules

| ID | Rule | Source |
|---|---|---|
| BR-SRM520-001 | Charge header retrieved from SGMSRH for context display | SRM520 source |
| BR-SRM520-002 | Wave Batch Number hardcoded to 03 for studio booking GL entries | SRM520 source |
| BR-SRM520-003 | Student Type, Group/Individual, and Booking Purpose each accept 1-char code with ? prompt | SRM520 source |
| BR-SRM520-004 | Cmd 04 on SCRN2 opens INVDPT instrument department search | SRM520 source |
| BR-SRM520-005 | Model Code field accepts ? prompt for valid model values | SRM520 source |
| BR-SRM520-006 | Minimum Booking Hours accepts decimal value | SRM520 source |
| BR-SRM520-007 | Cmd 07 creates new SGMSRD record or updates existing based on record existence | SRM520 source |
| BR-SRM520-008 | Cmd 24 only enabled when SGMSRD record found (indicator 53) | SRM520 source |

---

## Section 9: User Stories

### US-SRM520-001: Create a Charge Detail Record

**As an** EDU user,
**I want to** enter a charge number and fill in the detail criteria (student type, booking purpose, instrument, minimum hours),
**So that** the system can apply the correct charge for studio bookings matching those criteria.

**Acceptance Criteria:**
- The charge header must exist before a detail record can be created.
- The user enters student type, group/individual, booking purpose, instrument department, model code, and minimum booking hours.
- Pressing Cmd 07 saves the new detail record.

---

### US-SRM520-002: Update an Existing Charge Detail Record

**As an** EDU user,
**I want to** retrieve an existing charge detail record and update its criteria,
**So that** the charge criteria remain accurate.

**Acceptance Criteria:**
- Entering an existing charge number loads the detail record into SCRN2.
- Modified fields are saved on Cmd 07.
- Last Updated By and Last Updated Date are automatically recorded.

---

### US-SRM520-003: Look Up Valid Values for Coded Fields

**As a** user maintaining charge details,
**I want to** use the ? prompt on the Student Type, Group/Individual, and Booking Purpose fields to view valid codes,
**So that** I enter only valid values.

**Acceptance Criteria:**
- Entering ? on a coded field displays valid values.
- Selecting a value populates the field and displays the description.

---

### US-SRM520-004: Search for Instrument Department

**As a** user maintaining charge details,
**I want to** press Cmd 04 to search for an instrument department,
**So that** I can correctly specify which instrument type the charge applies to.

**Acceptance Criteria:**
- Pressing Cmd 04 opens the instrument department lookup.
- Selecting a department populates the Instrument Dept field and displays the description.

---

### US-SRM520-005: Delete a Charge Detail Record

**As an** EDU user,
**I want to** press Cmd 24 to delete a charge detail record that is no longer applicable,
**So that** outdated criteria are removed.

**Acceptance Criteria:**
- Cmd 24 is only available when a matching detail record exists.
- Pressing Cmd 24 deletes the detail record.

---

### US-SRM520-006: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can maintain charge details,
**So that** charge criteria are protected from unauthorised changes.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.

---

### Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User group and level | Not SCH or below level 1 | SGM580 denies; session ends |
| Delete availability | Indicator 53 must be set | Cmd 24 only visible/active when record found |
| Criteria field prompt | '?' entered | Valid values displayed |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related File |
|---|---|---|---|
| Studio Booking Charge Header | Parent record providing context | Charge no, description, GL no, status | SGMSRH |
| Studio Booking Charge Detail | Detail records being maintained | Charge no, student type, group/individual, booking purpose, dept, model, min hours | SGMSRD |
| Instrument Department | Department code and description | Dept code, description | INVDPT |
| GL Interface Number | GL reference from header (read-only) | GL no | SCHGLRL1 |
| School User | Audit information | User ID, name | SCHUSR |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGMSRH | PF | Yes | No | No | No | Charge header context (read only) |
| SGMSRD | PF | Yes | Yes | Yes | Yes | Charge detail records |
| INVDPT | PF | Yes | No | No | No | Instrument department lookup |
| SCHGLRL1 | LF | Yes | No | No | No | GL Interface reference |
| OPTIONS | PF | Yes | No | No | No | Reference data |
| SCHUSR | PF | Yes | No | No | No | Audit information |
| MENUCTL | PF | Yes | No | No | No | Menu control reference |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu or SRM508 | SRM520CL | Program invocation |
| 2 | SRM520CL | SGM580 | Authentication request |
| 3 | SRM520CL | SRM520 | User context |
| 4 | User input | SRM520 | Charge number |
| 5 | SGMSRH | SRM520 | Charge header description for context |
| 6 | SGMSRD | SRM520 | Existing detail record (if found) |
| 7 | INVDPT | SRM520 | Instrument dept code and description |
| 8 | SCHUSR | SRM520 | User identity for audit |
| 9 | DAT508 | SRM520 | Formatted date/time |
| 10 | SRM520 | SGMSRD | Written/updated/deleted detail record |

---

## Section 13: User Interface Analysis

**SCRN1 — Studio Booking Charge Header (green-screen title: 'Studio Booking Charge Header')**

| Field | Type | I/O | Description |
|---|---|---|---|
| Charge Number | Numeric (6) | Input | Charge header reference |

**SCRN2 — Studio Booking Charge Detail**

| Field | Type | I/O | Description |
|---|---|---|---|
| Charge Number | Numeric (6) | Output | Display only (from SCRN1) |
| Description | Alphanumeric (40) | Output | Charge header description (read-only) |
| Student Type | Alphanumeric (1) | Input | ? prompt for valid values |
| Group/Individual | Alphanumeric (1) | Input | ? prompt for valid values |
| Booking Purpose | Alphanumeric (1) | Input | ? prompt for valid values |
| Instrument Dept | Numeric (3) | Input | Cmd 04 opens dept search |
| Model Code | Alphanumeric (3) | Input | ? prompt for valid models |
| Minimum Booking Hr | Decimal | Input | Min hours for charge to apply |
| GL Interface No. | Numeric (6) | Output | Read-only; inherited from header |
| Charge Status | Alphanumeric (1) | Output | Read-only; inherited from header |
| Last Updated By | Alphanumeric | Output | User ID and name |
| Last Updated Date | Date | Output | Date and time |

**Function Keys:**

| Key | Function | Condition |
|---|---|---|
| Cmd 01 | Return | Always |
| Cmd 02 | Search GL No. | On SCRN2 |
| Cmd 03 | Search Charge No. / View Details | SCRN1 / SCRN2 |
| Cmd 04 | Maintain Detail / Search Dept | SCRN1 / SCRN2 |
| Cmd 05 | Print File | On SCRN1 |
| Cmd 07 | Accept (save) | Always |
| Cmd 24 | Delete detail record | On SCRN2 when indicator 53 set |
| Roll Up/Down | Page through headers | On SCRN1 |

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Charge Detail File Print | Cmd 05 on SCRN1 | SRM520 (internal) | Charge detail records |

---

## Section 15: External Interfaces

**Program Calls:**

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SRM520CL | Authentication | USRGRP=SCH, MINLVL=1 |
| DAT508 | SRM520 | Date formatting | Date fields |

**Display Files:**

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SRM520FM | SRM520 | SCRN1, SCRN2 | Charge entry and detail |

---

## Section 16: Error Handling

No explicit error monitor blocks identified. Field ? prompts handle invalid code entry. Cmd 24 is restricted by indicator 53 to prevent delete when no record is loaded.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| User group verification | SGM580 | Only SCH group users permitted |
| Access level | SGM580 | Minimum level 1 required |
| Delete guard | Indicator 53 | Cmd 24 only active when detail record found |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu or SRM508 | (user / SRM508) | SRM520CL |
| 1 | SRM520CL | Menu / SRM508 | SGM580, SRM520 |
| 2 | SRM520 | SRM520CL | DAT508 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU --> SRM520CL
    SRM508 --> SRM520CL
    SRM520CL --> SGM580
    SRM520CL --> SRM520
    SRM520 --> SRM520FM
    SRM520 --> SGMSRH
    SRM520 --> SGMSRD
    SRM520 --> INVDPT
    SRM520 --> SCHGLRL1
    SRM520 --> OPTIONS
    SRM520 --> SCHUSR
    SRM520 --> MENUCTL
    SRM520 --> DAT508
```

**Dependency Map:**

| Component | Depends On |
|---|---|
| SRM520CL | SGM580, SRM520 |
| SRM520 | SRM520FM, SGMSRH, SGMSRD, INVDPT, SCHGLRL1, OPTIONS, SCHUSR, MENUCTL, DAT508 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SRM520FM (SCRN1, SCRN2) | Charge entry and detail screens |
| Business Logic | SRM520 (RPG) | Detail create, update, delete; Wave Batch hardcode |
| Access Control | SGM580 (via SRM520CL) | SCH group, min level 1 |
| Data Access | SGMSRH (read), SGMSRD (read/write/update/delete), INVDPT, SCHGLRL1, OPTIONS, SCHUSR, MENUCTL | Mixed access |
| External Services | DAT508 | Date formatting |

---

## Section 21: ERD

```mermaid
erDiagram
    STUDIO_BOOKING_CHARGE_HEADER {
        int Charge_Number PK
        string Description
        int GL_Interface_No
        string Status
    }
    STUDIO_BOOKING_CHARGE_DETAIL {
        int Charge_Number FK
        int Detail_Key PK
        string Student_Type
        string Group_Individual
        string Booking_Purpose
        int Instrument_Dept FK
        string Model_Code
        decimal Min_Booking_Hours
        string Last_Updated_By
        date Last_Updated_Date
    }
    INSTRUMENT_DEPARTMENT {
        int Dept_Code PK
        string Dept_Description
    }
    SCHOOL_USER {
        string User_ID PK
        string User_Name
    }

    STUDIO_BOOKING_CHARGE_HEADER ||--o{ STUDIO_BOOKING_CHARGE_DETAIL : "has details"
    STUDIO_BOOKING_CHARGE_DETAIL }o--|| INSTRUMENT_DEPARTMENT : "for department"
    STUDIO_BOOKING_CHARGE_DETAIL }o--|| SCHOOL_USER : "last updated by"
```

---

## Section 22: Technical Observations

**Code Complexity:**

| Metric | Value | Assessment |
|---|---|---|
| Program type | OPM RPG (fixed-format) | Legacy; Oct 2008 creation |
| Wave Batch hardcode | Hardcoded to 03 | Inflexible; would need code change to adjust |
| Delete control | Indicator 53 | Record-existence-driven delete availability |
| File count | 7 | Moderate for a single-entity maintenance screen |

**Hard-coded Values:**
- Wave Batch Number = 03 (studio booking GL entries)

**Obsolete Techniques:**
- OPM RPG (fixed-format); indicator-driven screen conditioning (indicator 53 for Cmd 24)

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGMSRH | PF | Yes | Studio Booking Charge Header — staged |
| SGMSRD | PF | Yes | Studio Booking Charge Detail — staged |
| INVDPT | PF | Yes | Instrument Dept — available in SCSRC |
| SCHGLRL1 | LF | Yes | GL Interface logical — staged |
| OPTIONS | PF | Yes | System Options — available in SCSRC |
| SCHUSR | PF | Yes | School User — available in SCSRC |
| MENUCTL | PF | Yes | Menu Control — available in CTLSRC |

### A.2 Programs

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM580 | RPG | Available (SCSRC) | Authentication |
| DAT508 | RPG | Available (CTLSRC) | Date formatting |

### A.3 Display Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SRM520FM | DDS | Yes | Staged in 01_SOURCE_FILE |

### A.6 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 7 | 7 | 0 |
| Programs | 2 | 2 | 0 |
| Display Files | 1 | 1 | 0 |

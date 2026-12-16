# Complete Functional Specification: Organization Studio Booking Charge

**Module:** Organization Studio Booking Charge
**Primary Program:** SRM525
**CL Controller:** SRM525CL
**Display File:** SRM525FM
**Menu Option S No:** 60
**Document Version:** 1.0
**Date:** 2026-12-16

---

## Section 1: Executive Summary

The Organization Studio Booking Charge module allows authorised School (SCH) users to maintain the studio booking charge record for an organisation. The user enters or searches for a Studio Booking Charge Number; the system looks up the charge description from the Studio Booking Charge Header file and displays it for verification. Pressing Cmd 07 saves the association. This is a simple single-screen maintenance program that links an organisation to a studio booking charge record.

Authentication is enforced by SGM580 requiring SCH group membership at minimum access level 1.

| Source File | Type | Description |
|---|---|---|
| SRM525CL | CL | Controller program — authentication, parameter passing |
| SRM525 | RPG | Interactive single-screen maintenance program |
| SRM525FM | DDS | Display file (SCRN1) |

---

## Section 2: Program Overview

| Attribute | SRM525CL | SRM525 |
|---|---|---|
| Program Type | CL | OPM RPG |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | 28/04/2011 | 28/04/2011 |
| Author | TEECH | TEECH |
| Purpose | Authenticate and launch SRM525 | Organisation studio booking charge maintenance |
| Entry Parameters | None | User group, access level |
| Files Accessed | SCHUSR | SGMSRH, MENUCTL |
| External Calls | SGM580, SRM525 | SRM529 |

---

## Section 3: Functional Specification

### 3.1 CL Controller (SRM525CL)

| Field | Value |
|---|---|
| Function Name | Authentication and Launch |
| Description | Calls SGM580 for user authentication; on success, calls SRM525 |
| Trigger | Menu selection |
| Processing | 1. Call SGM580 with USRGRP=SCH, MINLVL=1. 2. If authenticated, call SRM525. |
| Programs Called | SGM580, SRM525 |

### 3.2 Charge Number Entry (SCRN1)

| Field | Value |
|---|---|
| Function Name | Charge Number Entry and Lookup |
| Description | Accepts a 6-digit charge number; retrieves the charge description from SGMSRH for display |
| Trigger | Program start |
| Inputs | Charge number (6 digits) |
| Processing | 1. Display SCRN1. 2. User enters charge number. 3. Chain SGMSRH by charge number. 4. Display charge description alongside for verification. 5. If not found: display error. |
| Files Used | SGMSRH |

### 3.3 Search Charge Record (Cmd 03)

| Field | Value |
|---|---|
| Function Name | Charge Record Search |
| Description | Calls SRM529 to find an available charge record by name or number |
| Trigger | Cmd 03 pressed |
| Inputs | (none — blank search) |
| Processing | Call SRM529. Selected charge number returned to populate SCRN1. SGMSRH is then read for the description. |
| Programs Called | SRM529 |

### 3.4 Accept (Cmd 07)

| Field | Value |
|---|---|
| Function Name | Save Organisation Charge Association |
| Description | Saves the entered charge number as the organisation's studio booking charge |
| Trigger | Cmd 07 pressed with valid charge number |
| Processing | Validate charge number exists in SGMSRH. Write/update the organisation studio booking charge record. |
| Files Used | SGMSRH (read validation), MENUCTL (reference) |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication | Verify SCH access level 1 | User profile | Allow/deny | SGM580 |
| Charge Lookup | Retrieve charge header by number | Charge number | Charge description | SGMSRH |
| Charge Search | Find charge record interactively | (none) | Selected charge number | SRM529 |
| Save Association | Persist the organisation-to-charge link | Charge number | Saved association | SGMSRH (validation) |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Menu Selection] --> B[SRM525CL: Call SGM580]
    B --> C{Authenticated}
    C -- No --> Z[Session Ends]
    C -- Yes --> D[SRM525: Display SCRN1]
    D --> E{User Action}
    E -- Enter charge number --> F[Lookup SGMSRH]
    F --> G{Charge found}
    G -- Yes --> H[Display charge description]
    H --> D
    G -- No --> I[Display error - charge not found]
    I --> D
    E -- Cmd 03 --> J[Call SRM529 charge search]
    J --> F
    E -- Cmd 07 --> K{Charge number valid}
    K -- Yes --> L[Save organisation charge association]
    L --> D
    K -- No --> I
    E -- Cmd 01 --> M[Return to menu]
    E -- Roll --> N[Page through records]
    N --> D
```

### Process Flow Narrative

1. SRM525CL calls SGM580 (SCH, min level 1). Failure ends the session.
2. SRM525 displays SCRN1 — the single maintenance screen.
3. The user enters a 6-digit Studio Booking Charge Number.
4. The system chains SGMSRH by charge number. If found, the charge description is displayed for verification. If not found, an error is shown.
5. Cmd 03 opens SRM529 (Studio Booking Charge Search). The selected charge number populates the field and the description is re-looked up.
6. Cmd 07 validates the charge number and saves the organisation studio booking charge association.
7. Roll keys allow paging through records.
8. Cmd 01 returns to the menu.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| Charge number found in SGMSRH | Charge description displayed for verification |
| Charge number not found | Error displayed; save cannot proceed |
| Cmd 03 pressed | SRM529 search opened |
| Charge selected from SRM529 | Charge number populated; description looked up |
| Cmd 07 with valid charge | Organisation charge association saved |
| Cmd 07 with invalid charge | Error shown; save blocked |
| Cmd 01 pressed | Return to menu |

---

## Section 7: State Transitions

| State | Trigger | Next State |
|---|---|---|
| Idle (blank entry) | Charge number entered | Charge description displayed |
| Charge displayed | Cmd 07 | Association saved; remain on SCRN1 |
| Blank entry | Cmd 03 | SRM529 search |
| SRM529 | Charge selected | Return to SCRN1 with charge populated |
| SCRN1 | Cmd 01 | Return to menu |

---

## Section 8: Business Rules

| ID | Rule | Source |
|---|---|---|
| BR-SRM525-001 | User enters a 6-digit Studio Booking Charge Number; SGMSRH is read for the description | SRM525 source |
| BR-SRM525-002 | If charge number not in SGMSRH, error is shown and save is blocked | SRM525 source |
| BR-SRM525-003 | Cmd 03 calls SRM529 (Studio Booking Charge Search) for interactive charge lookup | SRM525 source |
| BR-SRM525-004 | Cmd 07 saves the organisation studio booking charge association | SRM525 source |

---

## Section 9: User Stories

### US-SRM525-001: Assign a Studio Booking Charge to an Organisation

**As a** School user,
**I want to** enter a Studio Booking Charge number and save it,
**So that** the organisation is associated with the correct charge type for studio bookings.

**Acceptance Criteria:**
- Entering a valid charge number displays the charge description for verification.
- Pressing Cmd 07 saves the association.

---

### US-SRM525-002: Search for a Studio Booking Charge Record

**As a** School user,
**I want to** press Cmd 03 to open the Studio Booking Charge search,
**So that** I can find the correct charge number without having to know it.

**Acceptance Criteria:**
- Pressing Cmd 03 opens SRM529 (Studio Booking Charge Search).
- Selecting a charge record populates the Charge Number field and displays the description.

---

### US-SRM525-003: Validate Charge Number

**As a** system rule,
**I want to** ensure the entered charge number exists in the Studio Booking Charge Header file,
**So that** the organisation is not linked to a non-existent charge.

**Acceptance Criteria:**
- If the charge number does not exist, an error message is displayed.
- The record cannot be saved with an invalid charge number.

---

### US-SRM525-004: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can maintain organisation studio booking charge records,
**So that** charge assignments are restricted to authorised staff.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.

---

### Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User group and level | Not SCH or below level 1 | SGM580 denies; session ends |
| Charge number existence | Charge number not in SGMSRH | Error displayed; save blocked |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related File |
|---|---|---|---|
| Studio Booking Charge Header | Provides charge description for verification | Charge number, description | SGMSRH |
| Organisation Studio Booking Charge | The record being created or updated | Organisation ID, charge number | (maintained by SRM525; physical file not staged) |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGMSRH | PF | Yes | No | No | No | Charge header — validation and description lookup |
| MENUCTL | PF | Yes | No | No | No | Menu control reference |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu | SRM525CL | Program invocation |
| 2 | SRM525CL | SGM580 | Authentication request |
| 3 | SRM525CL | SRM525 | User context |
| 4 | User input | SRM525 | Charge number |
| 5 | SGMSRH | SRM525 | Charge description for display |
| 6 | SRM529 (optional) | SRM525 | Selected charge number |
| 7 | SRM525 | Organisation record | Saved charge association |

---

## Section 13: User Interface Analysis

**SCRN1 — Maintain OrganizationStudioBookingCharge (green-screen title: 'Maintain OrganizationStudioBookingCharge')**

| Field | Type | I/O | Description |
|---|---|---|---|
| Charge Number | Numeric (6) | Input | 6-digit studio booking charge number |
| Description | Alphanumeric (40) | Output | Charge description from SGMSRH |

**Function Keys:**

| Key | Function | Condition |
|---|---|---|
| Cmd 01 | Return to menu | Always |
| Cmd 03 | Search Charge Record (SRM529) | Always |
| Cmd 07 | Accept (save) | Always |
| Roll Up/Down | Page through records | Always |

---

## Section 14: Reports

No reports generated by this module.

---

## Section 15: External Interfaces

**Program Calls:**

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SRM525CL | Authentication | USRGRP=SCH, MINLVL=1 |
| SRM529 | SRM525 | Charge number search (Cmd 03) | (none) |

**Display Files:**

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SRM525FM | SRM525 | SCRN1 | Single maintenance screen |

---

## Section 16: Error Handling

| Error | Condition | Action |
|---|---|---|
| Charge not found | Charge number not in SGMSRH | Error displayed; save blocked |

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| User group verification | SGM580 | Only SCH group users permitted |
| Access level | SGM580 | Minimum level 1 required |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu | (user) | SRM525CL |
| 1 | SRM525CL | Menu | SGM580, SRM525 |
| 2 | SRM525 | SRM525CL | SRM529 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU --> SRM525CL
    SRM525CL --> SGM580
    SRM525CL --> SRM525
    SRM525 --> SRM525FM
    SRM525 --> SGMSRH
    SRM525 --> MENUCTL
    SRM525 --> SRM529
```

**Dependency Map:**

| Component | Depends On |
|---|---|
| SRM525CL | SGM580, SRM525 |
| SRM525 | SRM525FM, SGMSRH, MENUCTL, SRM529 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SRM525FM (SCRN1) | Single charge entry and confirmation screen |
| Business Logic | SRM525 (RPG) | Charge validation, association save |
| Access Control | SGM580 (via SRM525CL) | SCH group, min level 1 |
| Data Access | SGMSRH (read), MENUCTL (read) | Minimal read-only access |
| External Services | SRM529 | Charge number search |

---

## Section 21: ERD

```mermaid
erDiagram
    STUDIO_BOOKING_CHARGE_HEADER {
        int Charge_Number PK
        string Description
        string Status
    }
    ORGANISATION_STUDIO_BOOKING_CHARGE {
        int Organisation_ID PK
        int Charge_Number FK
    }

    ORGANISATION_STUDIO_BOOKING_CHARGE }o--|| STUDIO_BOOKING_CHARGE_HEADER : "linked to"
```

---

## Section 22: Technical Observations

**Code Complexity:**

| Metric | Value | Assessment |
|---|---|---|
| Program type | OPM RPG (fixed-format) | Legacy; Apr 2011 creation |
| Screens | 1 (SCRN1) | Minimal; simplest module in SRM family |
| File count | 2 (SGMSRH, MENUCTL) | Very low complexity |
| External calls | 1 (SRM529 — search only) | Minimal coupling |

**Hard-coded Values:**
- None identified beyond standard screen layout

**Missing Documentation:**
- SRM529 (Studio Booking Charge Search) source not staged; assumed available at runtime
- The physical file holding the organisation-to-charge association is not identified in the staged source; documented as "unable to determine from staged source"

**Obsolete Techniques:**
- OPM RPG (fixed-format); single-screen design

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGMSRH | PF | Yes | Studio Booking Charge Header — staged |
| MENUCTL | PF | Yes | Menu Control — available in CTLSRC |

### A.2 Programs

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM580 | RPG | Available (SCSRC) | Authentication |
| SRM529 | RPG | Not staged (assumed available) | Studio Booking Charge Search |

### A.3 Display Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SRM525FM | DDS | Yes | Staged in 01_SOURCE_FILE |

### A.6 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 2 | 2 | 0 |
| Programs | 2 | 1 confirmed | 1 not staged |
| Display Files | 1 | 1 | 0 |

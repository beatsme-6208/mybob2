# Complete Functional Specification: Studio Master/Instrument Maintenance

**Module:** Studio Master/Instrument Maintenance
**Primary Program:** SRM500
**CL Controller:** SRM500CL
**Display File:** SRM500FM
**Menu Option S No:** 57
**Document Version:** 1.0
**Date:** 2026-12-16

---

## Section 1: Executive Summary

The Studio Master/Instrument Maintenance module allows authorised School (SCH) users to create and maintain Studio Master records. A studio is a physical practice or teaching room associated with a school store. The user locates a studio by entering a school number and studio number on the search screen (SCRN1), then views or edits the studio details on the detail screen (SCRN2). The module also supports assignment of instruments to a studio (Cmd 04) and blocks deletion of studios that have an occupancy schedule.

Authentication is enforced by SGM580 requiring SCH group membership at minimum access level 1.

| Source File | Type | Description |
|---|---|---|
| SRM500CL | CL | Controller program — authentication, parameter passing |
| SRM500 | RPG | Interactive display program |
| SRM500FM | DDS | Display file (SCRN1 search, SCRN2 detail) |

---

## Section 2: Program Overview

| Attribute | SRM500CL | SRM500 |
|---|---|---|
| Program Type | CL | OPM RPG |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | 18/09/2000 | 18/09/2000 |
| Last Modified | 22/08/2001 | 22/08/2001 |
| Author | TAYLH | TAYLH |
| Purpose | Authenticate and launch SRM500 | Studio master create, view, update, delete |
| Entry Parameters | None | User group, access level, school number |
| Files Accessed | SCHUSR | SGMSTI, SGMSTD, SGMSTC, SGMBSE, TBLSTR, SCHUSR, MENUCTL |
| External Calls | SGM580, SRM500 | DATE10 |

---

## Section 3: Functional Specification

### 3.1 CL Controller (SRM500CL)

| Field | Value |
|---|---|
| Function Name | Authentication and Launch |
| Description | Calls SGM580 for user authentication; on success, calls SRM500 |
| Trigger | Menu selection |
| Processing | 1. Call SGM580 with USRGRP=SCH, MINLVL=1. 2. If authenticated, call SRM500 passing user context. |
| Programs Called | SGM580, SRM500 |

### 3.2 Studio Search (SCRN1)

| Field | Value |
|---|---|
| Function Name | Studio Search/Entry |
| Description | Accepts school number and studio number; retrieves school name and studio description |
| Trigger | Program start |
| Inputs | School number (3 digits), studio number (3 digits) |
| Processing | 1. Display SCRN1. 2. User enters school number and studio number. 3. Look up school name from TBLSTR. 4. Look up studio description from SGMSTI. 5. Display both for verification. |
| Files Used | TBLSTR, SGMSTI |

### 3.3 Search School (Cmd 02 on SCRN1)

| Field | Value |
|---|---|
| Function Name | School Search |
| Description | Opens school search to find a school number |
| Trigger | Cmd 02 pressed on SCRN1 |
| Processing | Open school search. Selected school number populates SCRN1. |

### 3.4 Accept to Detail (Cmd 07 on SCRN1)

| Field | Value |
|---|---|
| Function Name | Proceed to Detail |
| Description | Navigates from search screen to the studio detail screen (SCRN2) |
| Trigger | Cmd 07 pressed on SCRN1 |
| Processing | If studio exists: load existing attributes into SCRN2 for edit. If not found: present blank SCRN2 for new record creation. |
| Files Used | SGMSTI (read) |

### 3.5 Create / Update Studio (Cmd 07 on SCRN2)

| Field | Value |
|---|---|
| Function Name | Create or Update Studio Record |
| Description | Saves the studio attributes entered or modified on SCRN2 |
| Trigger | Cmd 07 pressed on SCRN2 |
| Inputs | Description, seating capacity, studio type, studio status |
| Processing | If new: write record to SGMSTI. If existing: update record. Record Last Updated By and date/time. |
| Files Used | SGMSTI (write/update), SCHUSR (user audit), SGMBSE (school base lookup) |
| Programs Called | DATE10 |

### 3.6 Maintain Studio Instrument (Cmd 04)

| Field | Value |
|---|---|
| Function Name | Studio Instrument Assignment |
| Description | Navigates to the instrument assignment screen for the current studio |
| Trigger | Cmd 04 pressed on SCRN1 |
| Files Used | SGMSTD (maintained via sub-screen) |

### 3.7 Delete Studio (Cmd 24 on SCRN2)

| Field | Value |
|---|---|
| Function Name | Delete Studio |
| Description | Deletes the current studio record after checking for occupancy schedule |
| Trigger | Cmd 24 pressed on SCRN2 |
| Processing | 1. Check SGMSTC for any occupancy schedule records for this studio. 2. If found: block deletion and display error. 3. If not found: delete record from SGMSTI. |
| Files Used | SGMSTC (read), SGMSTI (delete) |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication | Verify SCH access level 1 | User profile | Allow/deny | SGM580 |
| Studio Search | Find studio by school and number | School no, studio no | Studio name and description | TBLSTR, SGMSTI |
| Studio Create | Create new studio record | Detail fields | New SGMSTI record | SGMSTI, SCHUSR, SGMBSE |
| Studio Update | Update existing studio attributes | Modified fields | Updated SGMSTI record | SGMSTI, SCHUSR |
| Instrument Assign | Associate instruments with studio | Studio key | SGMSTD updates | SGMSTD |
| Delete Validation | Block delete if occupancy exists | Studio key | Allow/block | SGMSTC |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Menu Selection] --> B[SRM500CL: Call SGM580]
    B --> C{Authenticated}
    C -- No --> Z[Session Ends]
    C -- Yes --> D[SRM500: Display SCRN1]
    D --> E{User Action on SCRN1}
    E -- Enter school and studio --> F[Lookup TBLSTR and SGMSTI]
    F --> D
    E -- Cmd 02 --> G[School search]
    G --> D
    E -- Cmd 04 --> H[Studio instrument maintenance via SGMSTD]
    H --> D
    E -- Cmd 07 --> I{Studio exists in SGMSTI}
    I -- Yes --> J[Load SCRN2 with existing data]
    I -- No --> K[Display blank SCRN2 for new entry]
    J --> L{User Action on SCRN2}
    K --> L
    L -- Cmd 07 --> M[Save to SGMSTI - create or update]
    M --> D
    L -- Cmd 24 --> N{SGMSTC has records for studio}
    N -- Yes --> O[Block deletion - display error]
    O --> L
    N -- No --> P[Delete SGMSTI record]
    P --> D
    L -- Cmd 04 --> Q[Search studio type]
    Q --> L
    L -- Cmd 01 --> D
    E -- Cmd 01 --> R[Return to menu]
```

### Process Flow Narrative

1. SRM500CL calls SGM580 (SCH, min level 1). Failure ends the session.
2. SRM500 displays SCRN1 (studio search screen).
3. The user enters a school number and studio number. The school name (TBLSTR) and studio description (SGMSTI) are displayed.
4. Cmd 02 on SCRN1 opens a school search.
5. Cmd 04 on SCRN1 navigates to studio instrument assignment (SGMSTD).
6. Cmd 07 on SCRN1 navigates to SCRN2. If the studio exists, its attributes are loaded for editing. If not, a blank form is shown.
7. On SCRN2, the user edits description, seating capacity, studio type, and status.
8. Cmd 04 on SCRN2 opens studio type search.
9. Cmd 07 on SCRN2 saves the record (create or update), recording Last Updated By and date.
10. Cmd 24 on SCRN2 checks SGMSTC for occupancy records. If found, deletion is blocked with an error. If not, the SGMSTI record is deleted.
11. Cmd 01 returns to the previous screen.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| Studio found in SGMSTI | SCRN2 loaded with existing data for editing |
| Studio not found in SGMSTI | Blank SCRN2 displayed for new record entry |
| Cmd 07 on SCRN2 for new studio | Write new record to SGMSTI |
| Cmd 07 on SCRN2 for existing studio | Update existing SGMSTI record |
| Cmd 24 pressed with occupancy records in SGMSTC | Deletion blocked; error displayed |
| Cmd 24 pressed with no SGMSTC records | Studio deleted from SGMSTI |
| Studio Status field prompt (?) | Valid status codes displayed |

---

## Section 7: State Transitions

| State | Trigger | Next State |
|---|---|---|
| Search screen (SCRN1) | Cmd 07 with school/studio | Detail screen (SCRN2) |
| SCRN2 (edit mode) | Cmd 07 | Record saved; return to SCRN1 |
| SCRN2 (edit mode) | Cmd 24 (no SGMSTC) | Record deleted; return to SCRN1 |
| SCRN2 (edit mode) | Cmd 24 (SGMSTC exists) | Error shown; remain on SCRN2 |
| SCRN1 | Cmd 04 | Studio instrument maintenance |
| SCRN1 | Cmd 02 | School search |
| SCRN1 | Cmd 01 | Return to menu |

---

## Section 8: Business Rules

| ID | Rule | Source |
|---|---|---|
| BR-SRM500-001 | Studio looked up by school number and studio number | SRM500 source |
| BR-SRM500-002 | Cmd 02 opens school search | SRM500 source |
| BR-SRM500-003 | Cmd 07 on SCRN1 navigates to SCRN2 for create or edit | SRM500 source |
| BR-SRM500-004 | New studio: blank SCRN2 presented; Cmd 07 creates record in SGMSTI | SRM500 source |
| BR-SRM500-005 | Existing studio: SCRN2 loaded with current attributes; Cmd 07 updates SGMSTI | SRM500 source |
| BR-SRM500-006 | Studio Status field has prompt (?); description displayed with valid code | SRM500 source |
| BR-SRM500-007 | Cmd 04 on SCRN1 navigates to studio instrument assignment | SRM500 source |
| BR-SRM500-008 | Cmd 24 blocks deletion if SGMSTC has occupancy records for the studio (Aug 2001) | SRM500 source |
| BR-SRM500-009 | Last Updated By, date, and time recorded on each save | SRM500 source |

---

## Section 9: User Stories

### US-SRM500-001: Create a New Studio Record

**As a** School user,
**I want to** enter a school number and new studio number, then fill in the studio details and save,
**So that** the new studio is registered in the system and can be associated with bookings.

**Acceptance Criteria:**
- Entering a school and studio number combination that does not exist presents blank fields on the detail screen.
- The user enters description, seating capacity, studio type, and status.
- Pressing Cmd 07 creates the new studio record.

---

### US-SRM500-002: Update an Existing Studio Record

**As a** School user,
**I want to** retrieve an existing studio by school and studio number and update its attributes,
**So that** the studio information remains accurate.

**Acceptance Criteria:**
- Entering an existing school and studio number loads the studio details on SCRN2.
- Modified fields are saved when the user presses Cmd 07.
- Last Updated By and Last Updated Date are automatically recorded.

---

### US-SRM500-003: Search for a School

**As a** School user,
**I want to** press Cmd 02 to search for a school number,
**So that** I can find the correct school without having to know its number.

**Acceptance Criteria:**
- Pressing Cmd 02 opens a school search screen.
- Selecting a school populates the school number field.

---

### US-SRM500-004: Delete a Studio Record

**As a** School user,
**I want to** press Cmd 24 on the detail screen to delete a studio record,
**So that** studios that are no longer in use can be removed from the system.

**Acceptance Criteria:**
- Pressing Cmd 24 deletes the studio record.
- Deletion is blocked if the studio has an occupancy schedule. An error is shown.

---

### US-SRM500-005: Maintain Studio Instruments

**As a** School user,
**I want to** press Cmd 04 to open the Studio Instrument assignment screen,
**So that** I can associate instruments with the studio.

**Acceptance Criteria:**
- Pressing Cmd 04 navigates to the Studio Instrument maintenance screen.
- After completing instrument assignments, the user is returned to the studio search screen.

---

### US-SRM500-006: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can maintain studio records,
**So that** studio data is protected from unauthorised changes.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.

---

### Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User group and level | Not SCH or below level 1 | SGM580 denies; session ends |
| Delete blocked | SGMSTC has records for the studio | Deletion blocked; error shown |
| Studio status prompt | '?' entered in status field | Valid status codes displayed |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related File |
|---|---|---|---|
| Studio Master | Studio records being created or maintained | School no, studio no, description, seating capacity, type, status, last updated | SGMSTI |
| School Store | Validates school number; provides school name | Store number, store name | TBLSTR |
| Studio Instrument Assignment | Instrument assignments for each studio | Studio key, instrument details | SGMSTD |
| Studio Occupancy Schedule | Checked before deletion | Studio key | SGMSTC |
| School User | Provides audit information | User ID, name | SCHUSR |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGMSTI | PF | Yes | Yes | Yes | Yes | Studio Master records |
| SGMSTD | PF | Yes | Yes | Yes | No | Studio instrument assignments |
| SGMSTC | PF | Yes | No | No | No | Occupancy schedule — delete check only |
| TBLSTR | PF | Yes | No | No | No | School store name lookup |
| SGMBSE | PF | Yes | No | No | No | School base information |
| SCHUSR | PF | Yes | No | No | No | User audit information |
| MENUCTL | PF | Yes | No | No | No | Menu control reference |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu | SRM500CL | Program invocation |
| 2 | SRM500CL | SGM580 | Authentication request |
| 3 | SRM500CL | SRM500 | User context |
| 4 | User input | SRM500 | School no, studio no |
| 5 | TBLSTR | SRM500 | School name |
| 6 | SGMSTI | SRM500 | Studio description (SCRN1) or full attributes (SCRN2) |
| 7 | User input (SCRN2) | SRM500 | Edited studio attributes |
| 8 | SCHUSR | SRM500 | Logged-in user identity for audit |
| 9 | DATE10 | SRM500 | Formatted date/time for last updated |
| 10 | SRM500 | SGMSTI | Written/updated/deleted studio record |
| 11 | SGMSTC | SRM500 | Occupancy check on delete |

---

## Section 13: User Interface Analysis

**SCRN1 — Studio Master Maintenance (green-screen title: 'Studio Master Maintenance')**

| Field | Type | I/O | Description |
|---|---|---|---|
| School Number | Numeric (3) | Input | School store number |
| Studio Number | Numeric (3) | Input | Studio number within school |
| School Name | Alphanumeric (30) | Output | Retrieved from TBLSTR |
| Studio Description | Alphanumeric (40) | Output | Retrieved from SGMSTI |

**SCRN2 — Studio Master Maintenance Detail (green-screen title: 'Studio Master Maintenance')**

| Field | Type | I/O | Description |
|---|---|---|---|
| School Number | Numeric (3) | Output | Display only |
| Studio Number | Numeric (3) | Output | Display only |
| Description | Alphanumeric (40) | Input | Studio description |
| Seating Capacity | Numeric (6) | Input | Maximum seating |
| Studio Type | Numeric (3) | Input | Studio type code (Cmd 04 opens search) |
| Studio Status | Alphanumeric (1) | Input | Status code (? = prompt) |
| Last Updated By | Alphanumeric | Output | User ID and name |
| Last Updated Date | Date | Output | Date and time of last update |

**Function Keys:**

| Key | Function | Condition |
|---|---|---|
| Cmd 01 | Return | Always |
| Cmd 02 | Search School | On SCRN1 |
| Cmd 03 | Search School/Studio | On SCRN1 |
| Cmd 04 | Maintain Studio Instruments / Search Studio Type | SCRN1 / SCRN2 |
| Cmd 05 | Print File | On SCRN1 |
| Cmd 07 | Accept (save) | Always |
| Cmd 24 | Delete studio | On SCRN2 |
| Roll Up/Down | Page through studios | On SCRN1 |

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Studio Master File Print | Cmd 05 on SCRN1 | SRM500 (internal) | List of studios |

---

## Section 15: External Interfaces

**Program Calls:**

| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SRM500CL | Authentication | USRGRP=SCH, MINLVL=1 |
| DATE10 | SRM500 | Date formatting | Date/time fields |

**Display Files:**

| Display File | Used By | Screens | Purpose |
|---|---|---|---|
| SRM500FM | SRM500 | SCRN1, SCRN2 | Search and detail screens |

---

## Section 16: Error Handling

| Error | Condition | Action |
|---|---|---|
| Delete blocked | SGMSTC has occupancy records for the studio | Error displayed; deletion prevented |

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
| 0 | Menu | (user) | SRM500CL |
| 1 | SRM500CL | Menu | SGM580, SRM500 |
| 2 | SRM500 | SRM500CL | DATE10 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU --> SRM500CL
    SRM500CL --> SGM580
    SRM500CL --> SRM500
    SRM500 --> SRM500FM
    SRM500 --> SGMSTI
    SRM500 --> SGMSTD
    SRM500 --> SGMSTC
    SRM500 --> TBLSTR
    SRM500 --> SGMBSE
    SRM500 --> SCHUSR
    SRM500 --> MENUCTL
    SRM500 --> DATE10
```

**Dependency Map:**

| Component | Depends On |
|---|---|
| SRM500CL | SGM580, SRM500 |
| SRM500 | SRM500FM, SGMSTI, SGMSTD, SGMSTC, TBLSTR, SGMBSE, SCHUSR, MENUCTL, DATE10 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SRM500FM (SCRN1, SCRN2) | Search and detail screens |
| Business Logic | SRM500 (RPG) | Create, update, delete with occupancy guard |
| Access Control | SGM580 (via SRM500CL) | SCH group, min level 1 |
| Data Access | SGMSTI (read/write/update/delete), SGMSTD, SGMSTC, TBLSTR, SGMBSE, SCHUSR, MENUCTL | Mixed operations |
| External Services | DATE10 | Date formatting |

---

## Section 21: ERD

```mermaid
erDiagram
    STUDIO_MASTER {
        int School_Number FK
        int Studio_Number PK
        string Description
        int Seating_Capacity
        int Studio_Type
        string Status
        string Last_Updated_By
        date Last_Updated_Date
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }
    STUDIO_INSTRUMENT_ASSIGNMENT {
        int Studio_Number FK
        int Instrument_Code PK
        string Instrument_Description
    }
    STUDIO_OCCUPANCY_SCHEDULE {
        int Studio_Number FK
        date Schedule_Date PK
        string Booking_Details
    }
    SCHOOL_USER {
        string User_ID PK
        string User_Name
    }

    STUDIO_MASTER }o--|| SCHOOL_STORE : "belongs to"
    STUDIO_MASTER ||--o{ STUDIO_INSTRUMENT_ASSIGNMENT : "has instruments"
    STUDIO_MASTER ||--o{ STUDIO_OCCUPANCY_SCHEDULE : "has bookings"
    STUDIO_MASTER }o--|| SCHOOL_USER : "last updated by"
```

---

## Section 22: Technical Observations

**Code Complexity:**

| Metric | Value | Assessment |
|---|---|---|
| Program type | OPM RPG (fixed-format) | Legacy; created Sep 2000 |
| Modification history | 2 entries (Sep 2000, Aug 2001) | Mature, stable code |
| File count | 7 | Moderate complexity |
| Delete guard | SGMSTC check added Aug 2001 | Referential integrity enforced at application level |

**Hard-coded Values:**
- Delete guard added 22/08/2001 — SGMSTC check for occupancy records

**Obsolete Techniques:**
- OPM RPG (fixed-format); indicator-driven screen conditioning

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SGMSTI | PF | Yes | Studio Master — staged |
| SGMSTD | PF | Yes | Studio Instrument — staged |
| SGMSTC | PF | Yes | Studio Occupancy Schedule — staged |
| TBLSTR | PF | Yes | Store Table — available in SCSRC |
| SGMBSE | PF | Yes | School base — available in SCSRC |
| SCHUSR | PF | Yes | School User — available in SCSRC |
| MENUCTL | PF | Yes | Menu Control — available in CTLSRC |

### A.2 Programs

| Object | Type | Available | Notes |
|---|---|---|---|
| SGM580 | RPG | Available (SCSRC) | Authentication |
| DATE10 | RPG | Available (CTLSRC) | Date formatting |

### A.3 Display Files

| Object | Type | Available | Notes |
|---|---|---|---|
| SRM500FM | DDS | Yes | Staged in 01_SOURCE_FILE |

### A.6 Summary

| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 7 | 7 | 0 |
| Programs | 2 | 2 | 0 |
| Display Files | 1 | 1 | 0 |

# SRM509 — Studio Occupancy Enquiry: Complete Functional Specification

**Document Version:** 1.0  
**Standard:** v2 Business View  
**Module:** Studio Occupancy Enquiry  
**Primary Program:** SRM509  
**Generated:** 2026-12-16

---

## Section 1: Executive Summary

The Studio Occupancy Enquiry module allows authorised school staff to search and browse active studio booking charge records for individual students. Users can filter results by fee status and optionally drill down into full charge details via a linked detail screen. A selected charge number can be returned to a calling program for further processing.

| Source File | Type | Purpose |
|---|---|---|
| SRM509CL.clp | CL | Entry controller — authenticates user, calls RPG |
| SRM509.rpg | RPG | Main enquiry screen — subfile display, filtering, navigation |
| SRM509FM.dspf | DDS | Display file — enquiry subfile screen |
| SRM510.rpg | RPG | Charge detail display screen |
| SRM510FM.dspf | DDS | Display file — charge detail screen |

---

## Section 2: Program Overview

| Attribute | SRM509CL | SRM509 | SRM510 |
|---|---|---|---|
| Program Type | CL | RPG (OPM) | RPG (OPM) |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | 30/10/2000 | 30/10/2000 | 30/10/2000 |
| Last Modified | 24/04/2011 | 24/04/2011 | — |
| Author | Janice Tay | Janice Tay | — |
| Purpose | Authenticate user (SGM580, SCH min level 1); call SRM509 | Display studio booking charge subfile; filter by status; link to SRM510 | Display full charge detail for a selected record |
| Entry Parameters | STD# (student number), KEY1 (return key) | STD#, KEY1 | Charge number |
| Files Accessed | — | SGMSRH, SGMSRD, SGMSTC, INVDPT, TBLF04, MENUPRF | SGMSRH, SGMSTC, SGMSTD, SGMSRD, TBLF04 |
| External Calls | SGM580, SRM509 | SRM510 | — |

---

## Section 3: Functional Specification

### 3.1 CL Entry and Authentication (SRM509CL)

| Field | Description |
|---|---|
| Function Name | Entry Controller |
| Trigger | Menu selection or program call with STD# and KEY1 parameters |
| Processing | 1. Receives STD# and KEY1 from caller. 2. Calls SGM580 to authenticate user (application SCH, minimum level 1, program name SRM509). 3. If authentication passes, calls SRM509 passing STD# and KEY1. |
| Outputs | Returns KEY1 to caller after SRM509 completes |
| Programs Called | SGM580 (authentication), SRM509 (enquiry screen) |

### 3.2 Subfile Initialisation and Loading (SRM509)

| Field | Description |
|---|---|
| Function Name | Load Studio Charge Subfile |
| Trigger | Program entry or status filter change |
| Processing | 1. Reads SGMSRH (Studio Booking Charge Header) keyed by student number. 2. Skips records where the studio organisation field (SRHSTU) is blank — these are organisation-only records. 3. For each eligible charge header, checks SGMSRD (booking detail) to verify the charge has an active date range matching the selected status ('A' active / 'I' inactive). 4. End date value of zero is treated as 99999999 (no expiry). 5. Looks up instrument department short name from INVDPT and booking mode type description from TBLF04. 6. Loads matching records into the subfile for display. |
| Outputs | Subfile populated with matching studio charge records |
| Files Used | SGMSRH (read), SGMSRD (read), INVDPT (read), TBLF04 (read) |

### 3.3 Enquiry Screen Interaction

| Field | Description |
|---|---|
| Function Name | Screen Navigation and Option Processing |
| Trigger | User input on the enquiry screen |
| Processing | 1. Default status filter is 'A' (active). User may change to 'I' or blank for all. 2. Option X next to a record: returns the selected charge number in KEY1 to the calling program and exits. 3. Option I next to a record: calls SRM510 to display full charge detail for that record. 4. F3/F12: exits the screen and returns to caller. |
| Outputs | KEY1 set to selected charge number (Option X); or detail screen displayed (Option I) |
| Programs Called | SRM510 (charge detail display) |

### 3.4 Charge Detail Display (SRM510)

| Field | Description |
|---|---|
| Function Name | Display Charge Detail |
| Trigger | User selects Option I on the SRM509 enquiry screen |
| Processing | Receives charge number; reads SGMSRH for header data, SGMSTC for charge amounts, SGMSTD for studio room detail, SGMSRD for schedule detail, TBLF04 for booking mode description. Displays all charge attributes on a full-screen detail panel. |
| Files Used | SGMSRH (read), SGMSTC (read), SGMSTD (read), SGMSRD (read), TBLF04 (read) |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Entry Controller | Authenticate user and launch enquiry | STD#, KEY1 | KEY1 (return) | SGM580 |
| Enquiry Screen | Filter and display studio charge records | Student number, status filter | Subfile rows; selected charge number | SGMSRH, SGMSRD, INVDPT, TBLF04, SRM510 |
| Detail Display | Show full attributes of a selected charge | Charge number | Display-only panel | SGMSRH, SGMSTC, SGMSTD, SGMSRD, TBLF04 |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Caller passes STD# and KEY1] --> B[SRM509CL: Authenticate via SGM580]
    B --> C{Authorised}
    C -- No --> Z[Exit to caller]
    C -- Yes --> D[SRM509: Load subfile from SGMSRH]
    D --> E[Filter by status and date range via SGMSRD]
    E --> F[Display enquiry screen]
    F --> G{User action}
    G -- Change status filter --> D
    G -- Option X: select charge --> H[Set KEY1 = charge number]
    H --> Z
    G -- Option I: view detail --> I[Call SRM510 with charge number]
    I --> J[Display charge detail screen]
    J --> F
    G -- F3 or F12 --> Z
```

### Numbered Workflow

1. Caller (menu or program) passes student number and KEY1 to SRM509CL.
2. SRM509CL authenticates the user via SGM580 (application: SCH, minimum level 1).
3. If authentication fails, the program exits immediately.
4. SRM509 is called; it reads SGMSRH for all studio booking charge headers matching the student number.
5. Organisation-only records (blank studio organisation field) are skipped.
6. For each eligible header, SGMSRD is read to verify an active date range matches the status filter ('A' by default).
7. Date values of zero are treated as 99999999 (no expiry).
8. Instrument department name (INVDPT) and booking mode description (TBLF04) are resolved for display.
9. Matching records are loaded into the subfile and the enquiry screen is shown.
10. If the user changes the status filter, the subfile is reloaded.
11. Option X: the selected charge number is placed into KEY1 and the program returns to the caller.
12. Option I: SRM510 is called to display full charge details; control returns to the enquiry screen after.
13. F3 or F12 exits without returning a charge number.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| SGMSRH record has blank studio organisation field | Skip record — not shown in subfile |
| Status filter = 'A' (active) | Show only records whose SGMSRD date range is current (end date >= today or zero) |
| Status filter = 'I' (inactive) | Show only records whose SGMSRD date range has expired (end date < today) |
| Status filter = blank | Show all records regardless of date range |
| End date in SGMSRD = 0 | Treat as 99999999 (perpetual / no expiry) |
| User enters Option X | Capture charge number into KEY1 and exit to caller |
| User enters Option I | Call SRM510 to display full charge detail |
| User presses F3 or F12 | Exit without returning a charge number |
| Authentication level < 1 | SGM580 rejects access; program exits |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Status filter | 'A' (default) | Program entry | Active records displayed |
| Status filter | Changed by user | User modifies filter field | Subfile reloaded with new filter |
| KEY1 | Blank | Program entry | Awaiting selection |
| KEY1 | Charge number | User presses Option X | Returned to caller; program exits |

---

## Section 8: Business Rules

| ID | Rule | Source Location |
|---|---|---|
| BR-001 | Only users authenticated to application SCH at minimum level 1 may access this enquiry. | SRM509CL — SGM580 call |
| BR-002 | Studio booking charge records belonging exclusively to an organisation (blank student field) are excluded from this student-facing enquiry. | SRM509 — SRHSTU blank check |
| BR-003 | An end date of zero in the booking detail record is interpreted as an indefinite (never-expiring) charge, treated as 99999999 for all date comparisons. | SRM509 — date comparison logic |
| BR-004 | The default view on entry shows only active ('A') charges; the user may switch to inactive ('I') or all records. | SRM509 — status filter default |
| BR-005 | Option X returns the selected charge number to the calling program, enabling downstream processing without navigating away from the enquiry flow. | SRM509 — KEY1 return |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User authorisation | SGM580 returns rejection | Program exits without loading enquiry screen |
| Status filter value | Must be 'A', 'I', or blank | Invalid values cause subfile not to load (confirmed from source) |
| Record eligibility | SRHSTU (studio organisation) must not be blank | Record skipped — not added to subfile |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files |
|---|---|---|---|
| Studio Booking Charge Header | Master record for a studio occupancy charge attached to a student | Charge number, student number, studio organisation, booking mode, store | SGMSRH |
| Studio Booking Detail | Date range and schedule detail for a charge | Start date, end date, schedule status | SGMSRD |
| Studio Charge Amount | Financial charge record for a studio booking | Charge amount, fee category | SGMSTC |
| Studio Room | Physical studio room definition | Room code, room name | SGMSTD |
| Instrument Department | Department responsible for the instrument/course | Department code, short name | INVDPT |
| Booking Mode Type | Lookup table for studio booking mode descriptions | Mode code, description | TBLF04 |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGMSRH | PF/LF | Yes | No | No | No | Studio booking charge header — primary data source for subfile |
| SGMSRD | PF/LF | Yes | No | No | No | Booking detail — provides active date range for status filtering |
| SGMSTC | PF | Yes | No | No | No | Studio charge amounts — displayed in detail screen (SRM510) |
| SGMSTD | PF | Yes | No | No | No | Studio room definitions — displayed in detail screen (SRM510) |
| INVDPT | PF | Yes | No | No | No | Instrument department — provides short name for subfile display |
| TBLF04 | PF | Yes | No | No | No | Booking mode type lookup — provides description text |
| MENUPRF | PF | Yes | No | No | No | Menu profile — provides user identity |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Caller | SRM509CL | Student number (STD#), return key (KEY1) |
| 2 | SRM509CL | SGM580 | Application code (SCH), minimum level, program name (SRM509) |
| 3 | SGM580 | SRM509CL | Authorisation result |
| 4 | SRM509CL | SRM509 | Student number, KEY1 |
| 5 | SGMSRH | SRM509 | Charge header records for student |
| 6 | SGMSRD | SRM509 | Date range records for each charge |
| 7 | INVDPT | SRM509 | Department short name |
| 8 | TBLF04 | SRM509 | Booking mode description |
| 9 | SRM509 | Display screen | Subfile rows |
| 10 | User input | SRM509 | Option selection (X or I), status filter change |
| 11 | SRM509 | Caller | KEY1 = selected charge number (Option X) |
| 12 | SRM509 | SRM510 | Charge number (Option I) |
| 13 | SGMSRH/SGMSTC/SGMSTD/SGMSRD/TBLF04 | SRM510 | Full charge detail attributes |
| 14 | SRM510 | Display screen | Full charge detail panel |

---

## Section 13: User Interface Analysis

### Enquiry Screen (SRM509FM — green-screen title: 'STUDIO OCCUPANCY ENQUIRY')

**Key Fields:**
| Field | Type | I/O | Description |
|---|---|---|---|
| Student Number | Alphanumeric | Input (protected) | Passed from caller — identifies whose charges are displayed |
| Status Filter | Alphanumeric 1 | Input | 'A' active (default), 'I' inactive, blank = all |
| Subfile — Option | Alphanumeric 1 | Input | X = select charge, I = view detail |
| Subfile — Charge Number | Alphanumeric | Output | Studio charge reference |
| Subfile — Booking Mode | Alphanumeric | Output | Booking mode description from TBLF04 |
| Subfile — Department | Alphanumeric | Output | Instrument department short name from INVDPT |
| Subfile — Dates | Date | Output | Start and end dates from SGMSRD |

**Function Keys:**
| Key | Function |
|---|---|
| F3 | Exit without selection |
| F12 | Return to previous screen |
| Enter | Process selected options or reload on filter change |

### Detail Screen (SRM510FM — green-screen title: 'STUDIO CHARGE DETAIL')

Displays all attributes of the selected studio booking charge: room, booking mode, charge amounts, schedule dates, and organisation details. All fields are display-only.

---

## Section 14: Reports

No printer files or printed reports are produced by this module. This is an enquiry-only screen.

---

## Section 15: External Interfaces

**Program Calls:**
| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SRM509CL | User authentication | Application (SCH), minimum level (1), program name (SRM509) |
| SRM509 | SRM509CL | Main enquiry screen | STD#, KEY1 |
| SRM510 | SRM509 | Charge detail display | Charge number |

**Display Files:**
| Display File | Used By | Purpose |
|---|---|---|
| SRM509FM | SRM509 | Enquiry subfile screen |
| SRM510FM | SRM510 | Charge detail screen |

---

## Section 16: Error Handling

No explicit MONITOR blocks or error codes identified in the supplied source. Authentication failure is handled by SGM580 — if rejected, the CL exits without calling SRM509.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| User authentication | SGM580 | Validates user is authorised for application SCH at minimum level 1 before granting access to enquiry screen |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Calling menu / program | — | SRM509CL |
| 1 | SRM509CL | Menu | SGM580, SRM509 |
| 2 | SRM509 | SRM509CL | SRM510 |
| 3 | SRM510 | SRM509 | — |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU[Calling Menu] --> SRM509CL
    SRM509CL --> SGM580[SGM580 Auth]
    SRM509CL --> SRM509[SRM509 Enquiry]
    SRM509 --> SGMSRH[(SGMSRH Header)]
    SRM509 --> SGMSRD[(SGMSRD Detail)]
    SRM509 --> INVDPT[(INVDPT Dept)]
    SRM509 --> TBLF04[(TBLF04 Mode)]
    SRM509 --> SRM510[SRM510 Detail]
    SRM510 --> SGMSTC[(SGMSTC Charges)]
    SRM510 --> SGMSTD[(SGMSTD Room)]
```

**Component Dependency Table:**
| Component | Depends On |
|---|---|
| SRM509CL | SGM580, SRM509 |
| SRM509 | SGMSRH, SGMSRD, INVDPT, TBLF04, SRM510, MENUPRF |
| SRM510 | SGMSRH, SGMSTC, SGMSTD, SGMSRD, TBLF04 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SRM509FM, SRM510FM | Green-screen subfile enquiry and detail display |
| Business Logic | SRM509, SRM510 | Filter logic, date range evaluation, option routing |
| Validation | SGM580 | User authentication and access control |
| Data Access | SGMSRH, SGMSRD, SGMSTC, SGMSTD, INVDPT, TBLF04, MENUPRF | Read-only access to studio booking and reference data |
| Database | BIBASSRC/SCSRC | IBM i physical and logical files |

---

## Section 21: Mermaid Diagrams

| Figure | Description |
|---|---|
| Fig 1 | Process flow — Section 5 |
| Fig 2 | Component dependency graph — Section 19 |
| Fig 3 | Entity relationship diagram — SRM509-ERD.md |

---

## Section 22: Technical Observations

**Code Complexity:**
| Metric | Value | Assessment |
|---|---|---|
| Programs in module | 4 (CL + 2 RPG + 2 DDS) | Moderate — standard CL-controller pattern |
| External calls | 3 (SGM580, SRM509, SRM510) | Low coupling |
| Database files | 7 | Standard for enquiry |

**Hard-coded Values:**
- Status default 'A' (active) is hard-coded as the entry default
- End date zero treated as 99999999 — a fixed sentinel value for indefinite charges
- Authentication application code 'SCH' and minimum level '1' are hard-coded in the CL

**Obsolete Techniques:**
- OPM RPG (non-ILE) fixed-format source
- Indicator-driven screen logic (*INxx)

**Missing Documentation:**
- SGM580 authentication program — external dependency; source not in this module
- INVDPT file definition — external; not supplied in this module's source

---

## Appendix A: Dependency Inventory

### A.1 Database Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SGMSRH | PF | Available | Studio booking charge header |
| SGMSRD | PF | Available | Studio booking detail / date range |
| SGMSTC | PF | Available | Studio charge amounts |
| SGMSTD | PF | Available | Studio room definitions |
| SGMSTCL4 | LF | Available | Logical view of SGMSTC |
| SGMSTCL5 | LF | Available | Logical view of SGMSTC |
| SGMSTCL6 | LF | Available | Logical view of SGMSTC |
| SGMSRDL1 | LF | Available | Logical view of SGMSRD |
| INVDPT | PF | Available (external) | Instrument department |
| TBLF04 | PF | Available (MMSRC) | Booking mode type lookup |
| MENUPRF | PF | Available (CTLSRC) | Menu user profile |

### A.2 Programs
| Object | Type | Available | Notes |
|---|---|---|---|
| SGM580 | CL/RPG | Available (CTLSRC) | User authentication |
| SRM509 | RPG | Available | Main enquiry screen |
| SRM510 | RPG | Available | Charge detail display |

### A.3 Display Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SRM509FM | DSPF | Available | Enquiry subfile screen |
| SRM510FM | DSPF | Available | Charge detail screen |

### A.6 Summary
| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 11 | 11 | 0 |
| Programs | 3 | 3 | 0 |
| Display Files | 2 | 2 | 0 |
| Printer Files | 0 | 0 | 0 |

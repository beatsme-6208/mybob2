# SRM524 — Studio Charges Enquiry: Complete Functional Specification

**Document Version:** 1.0  
**Standard:** v2 Business View  
**Module:** Studio Charges Enquiry  
**Primary Program:** SRM524  
**Generated:** 2026-12-16

---

## Section 1: Executive Summary

The Studio Charges Enquiry module provides a multi-view screen for browsing studio occupancy charge records. Three toggle views — Summary, Charge Detail, and Schedule Detail — allow staff to examine studio booking data from different perspectives. Users can drill into individual charge records via a linked detail screen (SRM510). The module requires no CL controller and applies no login-level authentication; access is controlled at the menu level.

| Source File | Type | Purpose |
|---|---|---|
| SRM524.rpg | RPG | Main multi-view enquiry screen |
| SRM524FM.dspf | DDS | Display file — enquiry subfile with 3 format panels |

---

## Section 2: Program Overview

| Attribute | SRM524 |
|---|---|
| Program Type | RPG (OPM) |
| Library | BIBASSRC/SCSRC |
| Created | — (confirmed from source) |
| Last Modified | — |
| Author | — |
| Purpose | Display studio charge records in three toggle views; allow drill-down to charge detail via SRM510 |
| Entry Parameters | None explicitly declared (menu-driven launch) |
| Files Accessed | SGMSTCL4, SGMSTCL5, SGMSTCL6, SGMCLS, SGMCCU, SGMSTD, SPMPYH, SPMPYD, SCHUALL1, TBLSTR, MENUPRF |
| External Calls | DAT508 (system date), DAT507 (date conversion), TBLF04 (criteria decode), SRM510 (charge detail), MENUCTL |

---

## Section 3: Functional Specification

### 3.1 Subfile Loading and View Toggle

| Field | Description |
|---|---|
| Function Name | Load Subfile with Selected View |
| Trigger | Program entry or user presses Cmd 1, 2, or 3 |
| Processing | 1. Calls DAT508 to obtain the current system date. 2. Reads from the appropriate logical view of the Studio Occupancy file — SGMSTCL4 (view 1: summary), SGMSTCL5 (view 2: charge detail), or SGMSTCL6 (view 3: schedule detail) — driven by the TOGGLE subroutine. 3. For each record loaded into the subfile, decodes criteria values using TBLF04. 4. Displays 8 rows per subfile page. |
| Outputs | Subfile populated; active view panel shown |
| Files Used | SGMSTCL4 / SGMSTCL5 / SGMSTCL6 (read), TBLF04 (read) |

### 3.2 TOGGLE Subroutine

| Field | Description |
|---|---|
| Function Name | TOGGLE — Switch Display View |
| Trigger | User presses Cmd 1 (view 1), Cmd 2 (view 2), or Cmd 3 (view 3) |
| Processing | Sets the active logical view indicator. Reloads the subfile using the corresponding logical file (SGMSTCL4, SGMSTCL5, or SGMSTCL6). |
| Outputs | Subfile reloaded with new column layout |

### 3.3 Charge Detail Drill-Down

| Field | Description |
|---|---|
| Function Name | Option I — View Charge Detail |
| Trigger | User enters Option I next to a subfile row |
| Processing | Passes the charge number from the selected row to SRM510. SRM510 displays the full charge detail panel. Control returns to SRM524 after the user exits SRM510. |
| Programs Called | SRM510 |

### 3.4 Date Services

| Field | Description |
|---|---|
| Function Name | Date Retrieval and Conversion |
| Trigger | Program entry (DAT508); date display for each row (DAT507) |
| Processing | DAT508 returns the current system date in YYYYMMDD format. DAT507 converts stored YMD dates to DMY display format for screen presentation. |
| Programs Called | DAT508, DAT507 |

### 3.5 User Identity

| Field | Description |
|---|---|
| Function Name | Identify Current User |
| Trigger | Program entry |
| Processing | Reads MENUPRF to obtain the current user's identity for display and audit context. |
| Files Used | MENUPRF (read) |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Subfile Controller | Load and reload the subfile across three views | Active view toggle, logical file selection | Subfile rows | SGMSTCL4/5/6, TBLF04 |
| View Toggle | Switch between summary, charge detail, and schedule detail layouts | Cmd 1/2/3 key press | Active view changed; subfile reloaded | — |
| Detail Drill-Down | Open full charge detail for selected row | Charge number | SRM510 launched | SRM510 |
| Date Services | Provide current date and format dates for display | — | Current date; formatted display dates | DAT508, DAT507 |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[User launches SRM524 from menu] --> B[Get system date via DAT508]
    B --> C[Read user identity from MENUPRF]
    C --> D[Load subfile using SGMSTCL4 - View 1 Summary]
    D --> E[Display enquiry screen - 8 rows per page]
    E --> F{User action}
    F -- Cmd 1 --> G[TOGGLE: reload with SGMSTCL4 Summary]
    G --> E
    F -- Cmd 2 --> H[TOGGLE: reload with SGMSTCL5 Charge Detail]
    H --> E
    F -- Cmd 3 --> I[TOGGLE: reload with SGMSTCL6 Schedule Detail]
    I --> E
    F -- Option I on a row --> J[Call SRM510 with charge number]
    J --> K[Display charge detail screen]
    K --> E
    F -- F3 or F12 --> Z[Exit to menu]
```

### Numbered Workflow

1. User launches SRM524 from the menu — no CL controller; no login-level authentication.
2. DAT508 is called to obtain the current system date.
3. MENUPRF is read to identify the current user.
4. The subfile is loaded from SGMSTCL4 (View 1: Summary). TBLF04 is read for each row to decode criteria descriptions. 8 rows are displayed per page.
5. The user may press Cmd 1 to remain on View 1, Cmd 2 to switch to Charge Detail view (SGMSTCL5), or Cmd 3 to switch to Schedule Detail view (SGMSTCL6). Each toggle reloads the subfile.
6. Option I next to a row calls SRM510 to display full charge detail. Control returns to SRM524 afterwards.
7. F3 or F12 exits to the menu.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| User presses Cmd 1 | Load subfile from SGMSTCL4 (Summary view) |
| User presses Cmd 2 | Load subfile from SGMSTCL5 (Charge Detail view) |
| User presses Cmd 3 | Load subfile from SGMSTCL6 (Schedule Detail view) |
| User enters Option I | Call SRM510 with selected charge number |
| User presses F3 or F12 | Exit to calling menu |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Active View | 1 (Summary) | Program entry | View 1 subfile loaded |
| Active View | 2 (Charge Detail) | Cmd 2 key press | View 2 subfile loaded |
| Active View | 3 (Schedule Detail) | Cmd 3 key press | View 3 subfile loaded |

---

## Section 8: Business Rules

| ID | Rule | Source Location |
|---|---|---|
| BR-001 | Access to this screen is controlled at menu level only — no program-level authentication is applied. | SRM524 — no SGM580 call |
| BR-002 | The screen supports exactly three mutually exclusive views: Summary (Cmd 1), Charge Detail (Cmd 2), and Schedule Detail (Cmd 3). | SRM524 — TOGGLE subroutine |
| BR-003 | Each view page shows exactly 8 rows. | SRM524 — subfile page size |
| BR-004 | Criteria values stored in occupancy records are decoded via TBLF04 to display human-readable descriptions. | SRM524 — TBLF04 lookup |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| View selection | Only Cmd 1, 2, or 3 trigger a view change | Other command keys handled by standard F3/F12 exit or ignored |
| Option input | Only 'I' is a valid option on a subfile row | Confirmed from source — other values do not trigger a call |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files |
|---|---|---|---|
| Studio Occupancy Schedule | Full occupancy record linking student, class, charge, and room | Student number, class code, charge amount, room, booking mode | SGMSTCL4/5/6 |
| Studio Room | Physical studio room definition | Room code, room name | SGMSTD |
| Student | Student enrolled in a class with studio booking | Student number, name | SGMCLS/SGMCCU |
| Payment Header | Payment transaction header record | Payment reference, amount | SPMPYH |
| Payment Detail | Individual payment line | Line amount, charge reference | SPMPYD |
| Store | School location hosting the studio | Store code, store name | TBLSTR |
| Booking Mode Type | Lookup for studio booking mode descriptions | Mode code, description | TBLF04 |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SGMSTCL4 | LF | Yes | No | No | No | Studio occupancy — Summary view |
| SGMSTCL5 | LF | Yes | No | No | No | Studio occupancy — Charge Detail view |
| SGMSTCL6 | LF | Yes | No | No | No | Studio occupancy — Schedule Detail view |
| SGMCLS | PF/LF | Yes | No | No | No | Class enrolment — supporting data |
| SGMCCU | PF/LF | Yes | No | No | No | Course/curriculum records |
| SGMSTD | PF | Yes | No | No | No | Studio room definitions |
| SPMPYH | PF | Yes | No | No | No | Payment header |
| SPMPYD | PF | Yes | No | No | No | Payment detail |
| SCHUALL1 | LF | Yes | No | No | No | School schedule / all bookings logical view |
| TBLSTR | PF | Yes | No | No | No | Store table (school locations) |
| MENUPRF | PF | Yes | No | No | No | Menu profile — current user identity |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Menu | SRM524 | Program launch (no entry parameters) |
| 2 | DAT508 | SRM524 | Current system date (YYYYMMDD) |
| 3 | MENUPRF | SRM524 | Current user identity |
| 4 | SGMSTCL4/5/6 | SRM524 | Studio occupancy records for subfile |
| 5 | TBLF04 | SRM524 | Criteria / booking mode descriptions |
| 6 | DAT507 | SRM524 | Date formatted in DMY for display |
| 7 | SRM524 | Display screen | Subfile rows (8 per page) |
| 8 | User input | SRM524 | Cmd key (view toggle), Option I |
| 9 | SRM524 | SRM510 | Charge number (Option I drill-down) |
| 10 | SGMSRH/SGMSTC/SGMSTD/SGMSRD/TBLF04 | SRM510 | Full charge detail attributes |

---

## Section 13: User Interface Analysis

### Enquiry Screen (SRM524FM — green-screen title: 'STUDIO CHARGES ENQUIRY')

**Key Fields:**
| Field | Type | I/O | Description |
|---|---|---|---|
| Subfile — Option | Alphanumeric 1 | Input | I = view charge detail |
| Subfile — View 1 columns | Alphanumeric | Output | Summary: student, class, booking mode, dates |
| Subfile — View 2 columns | Alphanumeric | Output | Charge Detail: charge amount, payment status |
| Subfile — View 3 columns | Alphanumeric | Output | Schedule Detail: room, time slot, schedule date |

**Function Keys:**
| Key | Function |
|---|---|
| Cmd 1 | Switch to View 1 — Summary |
| Cmd 2 | Switch to View 2 — Charge Detail |
| Cmd 3 | Switch to View 3 — Schedule Detail |
| F3 | Exit to menu |
| F12 | Return to previous screen |
| Enter | Process selected options |

---

## Section 14: Reports

No printer files or printed reports are produced by this module. This is an enquiry-only screen.

---

## Section 15: External Interfaces

**Program Calls:**
| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| DAT508 | SRM524 | Retrieve current system date | — / returns date YYYYMMDD |
| DAT507 | SRM524 | Convert YMD date to DMY display format | Date value |
| TBLF04 | SRM524 | Decode criteria/booking mode descriptions | Criteria code |
| SRM510 | SRM524 | Display full charge detail | Charge number |
| MENUCTL | SRM524 | Menu control utility | Confirmed from source; purpose: navigation control |

**Display Files:**
| Display File | Used By | Purpose |
|---|---|---|
| SRM524FM | SRM524 | Multi-view subfile enquiry screen |

---

## Section 16: Error Handling

No explicit MONITOR blocks identified in the supplied source. Date conversion errors from DAT507/DAT508 are handled within those utility programs (external dependency).

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| Menu-level access control | Menu profile | Access is restricted at the menu level only; no program-level authentication (SGM580 not called) |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Calling menu | — | SRM524 |
| 1 | SRM524 | Menu | DAT508, DAT507, TBLF04, MENUCTL, SRM510 |
| 2 | SRM510 | SRM524 | — |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU[Calling Menu] --> SRM524[SRM524 Enquiry]
    SRM524 --> DAT508[DAT508 System Date]
    SRM524 --> DAT507[DAT507 Date Format]
    SRM524 --> TBLF04[TBLF04 Criteria Decode]
    SRM524 --> MENUCTL[MENUCTL Navigation]
    SRM524 --> SGMSTCL4[(SGMSTCL4 Summary)]
    SRM524 --> SGMSTCL5[(SGMSTCL5 Charge)]
    SRM524 --> SGMSTCL6[(SGMSTCL6 Schedule)]
    SRM524 --> SRM510[SRM510 Detail]
    SRM524 --> MENUPRF[(MENUPRF User)]
```

**Component Dependency Table:**
| Component | Depends On |
|---|---|
| SRM524 | SGMSTCL4, SGMSTCL5, SGMSTCL6, SGMCLS, SGMCCU, SGMSTD, SPMPYH, SPMPYD, SCHUALL1, TBLSTR, MENUPRF, DAT508, DAT507, TBLF04, MENUCTL, SRM510 |
| SRM510 | SGMSRH, SGMSTC, SGMSTD, SGMSRD, TBLF04 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SRM524FM | Three-view green-screen subfile with 8-row pages |
| Business Logic | SRM524, TOGGLE subroutine | View switching, record loading, option routing |
| Validation | None (menu-level only) | No program-level security or input validation beyond option codes |
| Data Access | SGMSTCL4/5/6, SGMCLS, SGMCCU, SGMSTD, SPMPYH, SPMPYD, SCHUALL1, TBLSTR, MENUPRF, TBLF04 | Read-only access to studio, payment, and reference data |
| Database | BIBASSRC/SCSRC | IBM i physical and logical files |

---

## Section 21: Mermaid Diagrams

| Figure | Description |
|---|---|
| Fig 1 | Process flow — Section 5 |
| Fig 2 | Component dependency graph — Section 19 |
| Fig 3 | Entity relationship diagram — SRM524-ERD.md |

---

## Section 22: Technical Observations

**Code Complexity:**
| Metric | Value | Assessment |
|---|---|---|
| Programs in module | 2 (RPG + DDS) | Low — no CL controller |
| External calls | 5 (DAT508, DAT507, TBLF04, MENUCTL, SRM510) | Moderate |
| Database files | 11 | High for an enquiry — reflects multi-view data aggregation |

**Hard-coded Values:**
- Page size of 8 rows is hard-coded in the subfile definition
- View keys Cmd 1, 2, 3 are fixed in the display file

**Obsolete Techniques:**
- OPM RPG (non-ILE) fixed-format source
- Indicator-driven screen and subfile control

**Missing Documentation:**
- No CL controller — menu-level access control relies on the menu definition
- DAT507, DAT508, MENUCTL — external utility programs; source not in this module

---

## Appendix A: Dependency Inventory

### A.1 Database Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SGMSTCL4 | LF | Available | Studio occupancy logical — Summary view |
| SGMSTCL5 | LF | Available | Studio occupancy logical — Charge Detail view |
| SGMSTCL6 | LF | Available | Studio occupancy logical — Schedule Detail view |
| SGMCLS | PF/LF | Available | Class enrolment |
| SGMCCU | PF/LF | Available | Course/curriculum |
| SGMSTD | PF | Available | Studio room definitions |
| SPMPYH | PF | Available | Payment header |
| SPMPYD | PF | Available | Payment detail |
| SCHUALL1 | LF | Available | School schedule logical view |
| TBLSTR | PF | Available | Store table |
| MENUPRF | PF | Available (CTLSRC) | Menu user profile |

### A.2 Programs
| Object | Type | Available | Notes |
|---|---|---|---|
| DAT508 | RPG | Available (CTLSRC) | System date utility |
| DAT507 | RPG | Available (CTLSRC) | Date format conversion |
| TBLF04 | RPG | Available (MMSRC) | Criteria/mode decode |
| MENUCTL | CL/RPG | Available (CTLSRC) | Menu navigation control |
| SRM510 | RPG | Available | Charge detail display |

### A.3 Display Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SRM524FM | DSPF | Available | Multi-view subfile screen |

### A.6 Summary
| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 11 | 11 | 0 |
| Programs | 5 | 5 | 0 |
| Display Files | 1 | 1 | 0 |
| Printer Files | 0 | 0 | 0 |

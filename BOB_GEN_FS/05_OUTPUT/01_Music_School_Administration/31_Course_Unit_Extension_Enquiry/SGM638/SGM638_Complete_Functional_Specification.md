# Complete Functional Specification: Course Unit Extension Enquiry

**Module:** SGM638 - Course Unit Extension Enquiry
**Menu Description:** Course Unit Extension Enquiry
**Primary Controller:** SGM638CL
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Author (original):** Janice Tay, 13 July 2004
**Last Modified:** 07 January 2011 (TeeCH - added Enrolment Report flag field)
**Specification Date:** December 2026 (Session 28)
**Duration (this document):** ~20 min

---

## Table of Contents

1. Executive Summary
2. System Context
3. Source Files Inventory
4. How to Access
5. Programme Architecture
6. Screen Flow
7. Screen Descriptions
8. Business Rules (Business View)
9. User Stories
10. Validation Rules
11. Database Files
12. Called Sub-Programs and External Dependencies
13. Error Handling
14. Security and Access Control
15. Modification History
16. Known Gaps and Business Risks
17. Considerations for Modernisation
18. Diagram Index
19. Process Flow Diagram
20. Component Graph Diagram
21. Call Hierarchy Diagram
22. Entity Relationship Diagram
23. Appendix A: Dependency Availability Matrix

---

## 1. Executive Summary

Course Unit Extension Enquiry (SGM638) is a scrollable search screen that displays all Course Unit Extension records. Each row links a Course Unit to a Booking Code, a Month Number, and an Enrolment Report flag. The screen operates in two modes:

- **Enquiry mode** (default from SGM638CL): read-only browsing. No row selection is possible.
- **Maintenance mode** (called from SGM637): X selection is active; selecting a row returns the Course Unit Short Name to the calling programme.

This programme is a utility lookup screen. No data is created or modified.

---

## 2. System Context

| Item | Value |
|---|---|
| Programme ID | SGM638 |
| Controller CLP | SGM638CL |
| Menu Entry | Course Unit Extension Enquiry (option 31) |
| Screen Title | "Search For Course Unit Extension" |
| Author | Janice Tay |
| Created | 13 July 2004 |
| Last Modified | 07 January 2011 |
| Source Library | BIBASSRC/SCSRC |
| Lines of Source | ~219 |
| Display File | SGM638FM |

---

## 3. Source Files Inventory

| File | Type | Lines | Description |
|---|---|---|---|
| SGM638CL | CLP | 11 | Controller - no auth, sets Enquiry mode flag, calls SGM638 |
| SGM638 | RPG (OPM) | ~219 | Course Unit Extension search and selection screen |
| SGM638FM | DDS DSPF | ~95 | SCRN1 (control) + SCRN2 (subfile rows) + SCRN3 (command bar) |

---

## 4. How to Access

This programme is accessed as option 31 on the School Course Administration menu. It is also called internally by SGM637 (Course Unit Extension Maintenance) when the user searches for an existing extension record using Cmd 02.

| Menu | Option | Called Program |
|---|---|---|
| School Course Administration | 31 | SGM638CL |
| SGM637 Course Unit Extension Maintenance (internal) | Cmd 02 | SGM638 direct |

---

## 5. Programme Architecture

SGM638CL initialises two parameters: a blank Course Unit Code and the mode flag defaulting to 'I' (Enquiry). It calls SGM638 without any authentication check - no SGM580 call is made.

SGM638 receives the mode flag and sets its behaviour accordingly. In Enquiry mode (I), the selection field in the subfile is display-only (DDS attribute PR). In Maintenance mode (M - passed by SGM637), the selection field is active input.

The programme reads SGMCCUL1 sequentially by unit short name. For each unit found, it reads all matching SGMCUX extension records. Each extension row is written to the subfile (SCRN2). The booking code description is decoded via TBLF04 (SGUBKC table) on each row write. If a unit code was pre-supplied, the list positions there; otherwise it starts from the beginning of the file.

---

## 6. Screen Flow

```
SGM638CL (no auth - Enquiry mode default)
  |
  +-- SGM638 (Main Programme)
        |
        +-- SCRN1 + SCRN2: Extension Search Screen
              |
              +-- Cmd 01: Return / End (exit)
              +-- New Unit Code entered: reposition and reload list
              +-- Roll Up: load next page of extension records
              +-- X on row (Maintenance mode only): return Unit Code to caller
```

---

## 7. Screen Descriptions

### SCRN1 - Search Control Screen (Subfile Control)

Green-screen title: **'Search For Course Unit Extension'**

| Area | Content |
|---|---|
| Line 1 | Programme ID (SGM638), company name, date |
| Line 2 | "Search For Course Unit Extension", time |
| Line 4 | "Start at Course Unit:" - input field (8-char unit code, turquoise, underlined); unit description (read-only, pink) |
| Line 5 | Unit number (read-only, blue) |
| Lines 6-7 | Column headings |
| Lines 8+ | Subfile rows (up to 14 per page) |

### SCRN2 - Subfile Row

Each row displays:

| Column | Content | Notes |
|---|---|---|
| Selection | 1-char input or display field | Active only in Maintenance mode |
| Unit Code | 8-char unit short name | |
| Unit Description | 30-char description | Red |
| Month | 2-digit month number | |
| Booking Code | 3-char code | Blue |
| Booking Description | 25-char description | Pink - decoded via TBLF04 |
| Enrolment Report Flag | 1-char flag | Yellow - added Jan 2011 |

### SCRN3 - Command Bar

| Key | Label | Condition |
|---|---|---|
| Cmd 01 | End | Always visible |
| Select with an X | Select instruction | Maintenance mode only |
| Roll Keys to Page | Paging | Always visible |

---

## 8. Business Rules

> *This section presents business rules in plain English. No RPG field names, indicators, or opcodes are used.*

---

### BR-001: Dual Operating Mode

**Rule:** The programme operates in one of two modes determined when it is called:
- **Enquiry Mode** (default from SGM638CL): The results list is read-only. No selection with X is possible. The command bar does not show "Select with an X".
- **Maintenance Mode** (called from SGM637 with a mode flag): The selection field is active. Selecting a row returns the Course Unit Short Name to the calling programme.

**Business impact:** The mode is set at programme startup and cannot be changed by the user during a session.

---

### BR-002: Position-at Search by Unit Code

**Rule:** The user may enter a Course Unit Short Name (Course Unit Code) in the "Start at Course Unit" field. The results list repositions to begin at the first extension record whose unit code is equal to or after the entered value.

**Rule:** If the calling programme supplies a Unit Code on entry, it is pre-filled in the search field and the matching Unit Description is auto-populated in the header.

---

### BR-003: Results List Loads Extension Records Grouped by Unit

**Rule:** The results list is populated by reading Course Unit records in short-name order and, for each unit, reading all its Extension records in turn. Each Extension record is one row in the list.

**Rule:** A course unit that has no extension records does not appear in the list.

---

### BR-004: Booking Code Description Decoded per Row

**Rule:** Each Extension record stores a three-character Booking Code. The programme looks up the full description for this code from the shared Booking Code table and displays it alongside the code.

**Rule:** If no description is found for the Booking Code, the description column is left blank for that row.

---

### BR-005: Enrolment Report Flag Displayed

**Rule:** Each extension row shows the Enrolment Report flag - a single character indicating whether the booking is included in enrolment reporting. This field was added in January 2011.

---

### BR-006: X Selection Only Available in Maintenance Mode

**Rule:** In Enquiry mode, the selection field is display-only. In Maintenance mode, the user may type X in the selection field for one row. Submitting with X returns the Course Unit Short Name of that row to the calling programme and closes the screen.

**Rule:** Any entry other than X in the selection field is cleared on the next screen refresh.

---

### BR-007: One Selection per Session

**Rule:** Only one extension row may be selected per invocation. The first valid X entry triggers an immediate return to the calling programme.

---

### BR-008: Exit Without Selecting

**Rule:** Pressing Cmd 01 exits without returning any selection. All output parameters are returned as blank or unchanged.

---

### BR-009: Paging

**Rule:** The list displays up to 14 rows per page. The Roll Up key loads the next page. When no further records exist, Roll Up has no effect.

---

## 9. User Stories

> *This section summarises the user stories. Full detail is in [`SGM638-User-Stories.md`](SGM638-User-Stories.md).*

### Story Map Overview

| Epic | Story ID | Title | Priority |
|---|---|---|---|
| Access and Security | US-001 | Open the Course Unit Extension Enquiry Screen | P0 |
| Finding and Browsing | US-002 | Search by Course Unit Code | P1 |
| Finding and Browsing | US-003 | Understand Booking Code Descriptions in the List | P1 |
| Finding and Browsing | US-004 | View Enrolment Report Flag per Row | P1 |
| Finding and Browsing | US-004b | Page Through Results | P1 |
| Selecting (Maintenance) | US-005 | Select an Extension Record to Return to Caller | P0 |
| Exit and Navigation | US-006 | Exit Without Selecting | P0 |

### US-001: Open the Course Unit Extension Enquiry Screen
**As a** school administrator, **I want to** open the Course Unit Extension Enquiry from the menu, **so that** I can browse booking codes and month schedules assigned to course units. *(Full story in User Stories document.)*

### US-002: Search by Course Unit Code
**As a** school administrator, **I want to** type a Course Unit Code to jump to that unit's extension records, **so that** I do not have to scroll through all units. *(Full story in User Stories document.)*

### US-003: Understand Booking Code Descriptions
**As a** school administrator, **I want to** see the full description of each Booking Code alongside the code, **so that** I can understand the booking arrangement without memorising codes. *(Full story in User Stories document.)*

### US-004: View Enrolment Report Flag
**As a** school administrator, **I want to** see the Enrolment Report flag for each extension row, **so that** I can confirm which bookings are included in enrolment reporting. *(Full story in User Stories document.)*

### US-005: Select an Extension Record (Maintenance Mode)
**As a** user of Course Unit Extension Maintenance, **I want to** select an extension record from the search screen, **so that** the maintenance programme receives the correct Course Unit Short Name. *(Full story in User Stories document.)*

### US-006: Exit Without Selecting
**As a** user, **I want to** close the screen without returning a selection, **so that** the calling programme is unaffected. *(Full story in User Stories document.)*

---

## 10. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Selection only in Maintenance mode | X entered in Enquiry mode | Input blocked; field is display-only |
| Valid selection entry | Only X is accepted as a selection character | Any other entry is cleared on next refresh |

---

## 11. Database Files

| File | Type | Access | Description |
|---|---|---|---|
| MENUCTL | Physical | Read-once | System control record (company name, screen header) |
| SGMCUX | Physical | Keyed sequential read | Course Unit Extension Table (all extension rows) |
| SGMCCU | Physical | Keyed chain | Course Unit Master (get unit description per unit) |
| SGMCCUL1 | Logical | Keyed sequential read | Course Unit indexed by Short Name (search/position) |
| SGM638FM | Display | Workstn | Screen definitions |

---

## 12. Called Sub-Programs and External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| DAT507 | Converts date from DMY to YMD format for internal use | Available (BIBASSRC/CTLSRC) |
| DAT508 | Retrieves current system date in DDMMYYYY format | Available (BIBASSRC/CTLSRC) |
| TBLF04 | Decodes Booking Code (SGUBKC) to full description | Available (BIBASSRC/MMSRC) |

---

## 13. Error Handling

No explicit error messages are defined in this programme. Invalid selections are silently cleared. If the TBLF04 lookup for a Booking Code returns no match, the Booking Description column is blank for that row.

---

## 14. Security and Access Control

| Action | Required Access | Notes |
|---|---|---|
| Open in Enquiry mode | IBM i menu authority for option 31 | No SGM580 authentication is called by SGM638CL |
| Open in Maintenance mode | Called from SGM637 (which enforces its own access) | Mode determined by calling programme |

> **Risk:** SGM638CL does not call SGM580. Any user with menu authority for option 31 can browse all extension records. Recommend adding authentication if extension data is commercially sensitive.

---

## 15. Modification History

| Date | Author | Description |
|---|---|---|
| 13 July 2004 | Janice Tay | Programme created |
| 07 January 2011 | TeeCH | Added Enrolment Report flag (SGURPT field from SGMCUX); updated DDS column heading |

---

## 16. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| No access control | SGM638CL does not authenticate. Any menu user can open in Enquiry mode. | US-001 |
| Booking code with no description | Blank description shown if code not in table; user cannot identify the arrangement. | US-003 |
| Dual-mode behaviour | Same screen is read-only in Enquiry mode and selectable in Maintenance mode. Users may not understand why the selection field appears or disappears. | US-005 |

---

## 17. Considerations for Modernisation

1. Separate Enquiry and Maintenance paths into distinct endpoints with explicit access controls.
2. Add SGM580 (or equivalent) authentication to SGM638CL.
3. Replace the runtime TBLF04 Booking Code lookup with a database join.
4. Add filter capabilities by Booking Code or Enrolment Report flag.
5. Display the parent Course Code alongside each unit to give users more context.

---

## 18. Diagram Index

| Diagram | File | Description |
|---|---|---|
| Fig 1 | `diagrams/fig1_process_flow.jpg` | End-to-end process flow from menu open to exit |
| Fig 2 | `diagrams/fig2_component_graph.jpg` | Programme and file component relationships |
| Fig 3 | `diagrams/fig3_call_hierarchy.jpg` | Call hierarchy from CLP to sub-programmes |
| Fig 4 | `diagrams/fig4_erd.jpg` | Entity relationship diagram |

---

## 19. Process Flow Diagram

> **Diagram placeholder** — see `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User opens Course Unit Extension Enquiry from menu option 31] --> B[SGM638CL initialises - Enquiry mode]
    B --> C[SGM638 starts - read MENUCTL and get current date]
    C --> D{Caller supplied a Unit Code}
    D -->|yes| E[Pre-fill Unit Code and load Unit Description]
    D -->|no| F[Start from first extension record]
    E --> F
    F --> G[Load first page of Extension Records grouped by unit]
    G --> H[Display search screen]
    H --> I{User action}
    I -->|Cmd 01 End| Z[Exit - no value returned]
    I -->|New Unit Code entered| J[Reposition list to new code]
    J --> G
    I -->|Roll Up| K[Load next page]
    K --> H
    I -->|X on row - Maintenance mode only| L[Return selected Unit Code to calling programme]
    L --> Z
```

---

## 20. Component Graph Diagram

> **Diagram placeholder** — see `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    MENU[IBM i Menu option 31] --> SGM638CL[SGM638CL CLP]
    SGM637[SGM637 Extension Maintenance] --> SGM638[SGM638 RPG]
    SGM638CL --> SGM638
    SGM638 --> SGM638FM[SGM638FM Display File]
    SGM638 --> MENUCTL[MENUCTL System Control]
    SGM638 --> SGMCUX[SGMCUX Extension Table]
    SGM638 --> SGMCCU[SGMCCU Course Unit Master]
    SGM638 --> SGMCCUL1[SGMCCUL1 Unit by Short Name]
    SGM638 --> DAT507[DAT507 Date Converter]
    SGM638 --> DAT508[DAT508 Date Utility]
    SGM638 --> TBLF04[TBLF04 Booking Code Lookup]
    SGM638 -.->|Unit Code returned| SGM637
```

---

## 21. Call Hierarchy Diagram

> **Diagram placeholder** — see `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CLP[SGM638CL CLP] --> RPG[SGM638 RPG]
    RPG --> DAT508[DAT508]
    RPG --> DAT507[DAT507]
    RPG --> TBLF04[TBLF04 Booking Code]
    RPG --> MENUCTL_R[Read MENUCTL]
    RPG --> SGMCCUL1_R[Read SGMCCUL1 Unit by Code]
    RPG --> SGMCUX_R[Read SGMCUX Extensions]
    RPG --> SGMCCU_C[Chain SGMCCU Unit Master]
    RPG --> SCRN1[Display SCRN1 Search Control]
    RPG --> SCRN2[Write SCRN2 Subfile Rows]
    RPG --> SCRN3[Write SCRN3 Command Bar]
```

---

## 22. Entity Relationship Diagram

> **Diagram placeholder** — see `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_CONTROL {
        string CompanyName
    }
    COURSE_UNIT {
        int UnitNumber PK
        string UnitCode
        string UnitDescription
    }
    EXTENSION_RECORD {
        int UnitNumber PK
        int MonthNumber PK
        string BookingCode FK
        string EnrolmentReportFlag
    }
    BOOKING_CODE_TABLE {
        string BookingCode PK
        string BookingDescription
    }
    CALLING_PROGRAMME {
        string ReturnedUnitCode
    }
    SYSTEM_CONTROL ||--o{ COURSE_UNIT : "provides header"
    COURSE_UNIT ||--o{ EXTENSION_RECORD : "has extensions"
    EXTENSION_RECORD }o--|| BOOKING_CODE_TABLE : "booking code decoded via"
    EXTENSION_RECORD ||--o| CALLING_PROGRAMME : "selected code returned to"
```

---

## 23. Appendix A: Dependency Availability Matrix

| Dependency | Type | Availability |
|---|---|---|
| SGMCUX | Physical file | Available (BIBASSRC/SCSRC) |
| SGMCCU | Physical file | Available (BIBASSRC/SCSRC) |
| SGMCCUL1 | Logical file | Available (BIBASSRC/SCSRC) |
| MENUCTL | Physical file | Available |
| DAT507 | Utility programme | Available (BIBASSRC/CTLSRC) |
| DAT508 | Utility programme | Available (BIBASSRC/CTLSRC) |
| TBLF04 | Utility programme | Available (BIBASSRC/MMSRC) |

---

*Specification generated from source analysis of SGM638, SGM638CL, SGM638FM (OPM RPG, IBM i).*
*AS400 downloads this session: None — all source was already staged locally in `01_SOURCE_FILE\SGM638_Course_Unit_Extension_Search\`.*
*Document duration: ~20 min*

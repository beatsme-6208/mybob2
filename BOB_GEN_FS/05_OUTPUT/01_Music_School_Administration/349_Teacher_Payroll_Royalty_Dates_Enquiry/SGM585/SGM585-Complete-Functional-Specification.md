# SGM585 -- Payroll/Royalty Dates Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 of this document |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 of this document |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 of this document |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.5 of this document (also SGM585-ERD.md) |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

Payroll/Royalty Dates Enquiry (SGM585) lists the payroll and royalty processing
schedule, one row per processing month. The controller computes the current
year-month from the system date and passes it to the enquiry program, which
positions the list at that month and reads forward. Each row shows the
year-month, the payroll processing day, the royalty processing day, the month's
description, the last-updated date (displayed DD/MM/YY) and the name of the user
who last updated the record. The user can change the start month and page
forward with the roll keys (15 rows per page). The module is read-only and
defines no error messages. The screen prompts "Select with an X" and the program
ends when a row is marked X, but the select column is not enterable in the
current screen definition, so the path cannot be triggered by keying (Section
23.4, Known Gaps in the wiki).

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged path |
|---|---|---|---|
| SGM585.RPG | RPG/400 (OPM) | 147 | 01_SOURCE_FILE/SGM585_Teacher_Payroll_Royalty_Dates_Enquiry/ |
| SGM585CL.CLP | CL | 43 | same folder |
| SGM585FM.DSPF | DDS display file | 86 | same folder |

### 1.2 Scope

In scope: the CLP, the RPG program and its screen, all called programs and files
documented for interface and availability. Out of scope: the internal logic of
the date utilities and the authority check beyond their call interfaces, and the
menu definition (not staged).

## 2. Program Overview

### 2.1 SGM585CL -- CL Controller

- Retrieves the signed-on user profile (RTVUSRPRF).
- Calls SGM580 with type 'SCH', minimum level 1, program name 'SGM585'; receives
  the user number, user level, school number and special level.
- If the cancel code is not 'OK', ends the program (label END).
- Computes the current year-month with a four-step date chain: GETDAT (current
  date, 6-digit day-month-year), DATCHG (split into date part and century),
  DAT505 (assemble an 8-digit date with century), DAT507 (convert to an 8-digit
  year-month-day number), then integer division by 100 to obtain the year-month
  (YYYYMM).
- Declares payroll/royalty date output variables (both zero) and calls SGM585
  with: start year-month, payroll date out, royalty date out. The two output
  variables are never used by the CLP after the call (Section 23.2).

### 2.2 SGM585 -- Enquiry RPG

Entry parameters: start year-month (6 digits), payroll date (2 digits), royalty
date (2 digits).

Responsibilities:

- Copy the start year-month into the positioning field; set the screen page size
  to 15.
- Read MENUCTL (control record) once at start-up and close the file.
- Obtain the current date with century (DATE10) for the screen "Date:" display.
- Run the screen cycle: display the control panel (SCRN3) and the subfile screen
  (SCRN1/SCRN2), reposition on a changed start month (NEWOPT), load the next
  page on the roll key (LDSFLE), and end on Cmd 01 or on an X selection.

Subroutines: NEWOPT (position the file at the entered year-month, clear and
reload the subfile), LDSFLE (load up to one page of month rows with description,
converted update date and resolved update-user name).

### 2.3 SGM585FM -- Display File

- SCRN2: subfile (SFLSIZ 16 / SFLPAG 15) with columns: select mark (bypass, edit
  checked), year-month, payroll day, royalty day, description, updated date
  (EDTWRD DD/MM/YY), updated-by name; plus a hidden counter field left over from
  the program's earlier life (Section 23.3).
- SCRN1: subfile control panel -- title "Search Payroll/Royalty Processing -
  Dates", program id "SGM585", Date/Time display, "Start at Yr/Mth..:" input
  field, column headings, roll-key and change-on-screen triggers (roll-up on the
  end-of-file indicator), subfile clear/display indicators.
- SCRN3: bottom command-key panel -- "Cmd 01 = Return", "Select with an 'X'",
  "Roll Keys to Page", plus the control-screen text from MENUCTL.

## 3. Functional Specification

### 3.1 SGM585CL -- Authentication, Current Month, Launch

The controller authenticates the school user (BR-001), converts the system date
to a year-month number (BR-002), and calls the enquiry program with that
year-month plus two zeroed output variables.

### 3.2 SGM585 -- Initialisation

1. The entry year-month is copied to the positioning field (the former "start at
   beginning of file" zeroing line remains in the source as a comment -- BR-002).
2. Screen page size is set to 15.
3. MENUCTL is opened, the control record chained and the file closed.
4. The current date with century (DATE10) is obtained for the screen date
   display (BR-006).
5. NEWOPT positions the month file at the start year-month (SETLL), clears the
   subfile and loads the first page (LDSFLE).

### 3.3 SGM585 -- Screen Cycle

- **Cmd 01 (Return):** ends the module.
- **Change on screen (start month changed and Enter):** NEWOPT re-positions the
  file at the entered year-month and reloads the first page (BR-003).
- **Roll key (only while the end-of-file indicator is off):** LDSFLE loads the
  next page from the saved position (BR-005).
- **Enter with no change and no roll:** the program scans the loaded subfile for
  an X selection; otherwise it redisplays.
- **X on a row:** the module ends immediately with no values returned (BR-007).
  The select field is defined Bypass with an edit check, so the mark cannot be
  keyed in the current screen definition.

### 3.4 SGM585 -- Subfile Loading (LDSFLE)

For each record read forward from the saved position, up to 15 rows per call:

1. Read the processing-month record; on end of file the page load stops.
2. The month's description is copied to the row description field.
3. The record's updated date (YMD) is converted to DD/MM/YY display form
   (DAT507) and shown as the row's updated date.
4. The record's updating user number is chained to the school user file; when
   found, the user name is shown; when not found the name is left blank (BR-004).
5. The row is written to the subfile with a blank select mark.

### 3.5 SGM585 -- Selection Processing

After each screen cycle the subfile records are re-read. If any row carries X,
the module ends (no detail screen, no returned values -- BR-007). Because the
select column is Bypass with an edit check, no row can be marked by keying; the
path is unreachable in normal use.

## 4. Logical Application Structure

- Controller (CLP): authentication, current-month computation, parameter
  hand-off only; no business logic.
- Enquiry program (RPG): a single screen cycle over a forward-only, month-keyed
  file; two subroutines isolate repositioning and page loading.
- The module is read-only; all files are opened for read (IF).
- The only state between cycles is the in-memory start year-month and the
  subfile read position.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller authenticates the user, computes the current year-month from the
system date and launches the enquiry. The enquiry positions the processing-month
file at that year-month, loads the first page and displays the screen with the
current date. The user pages forward with the roll keys, or changes the start
year-month and presses Enter to reposition the list at that month. A row marked
X ends the module; Cmd 01 returns to the menu at any time. No field is
validated and no error message exists in the module.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[CLP: authenticate school user via SGM580] --> B[CLP: compute current year-month from system date]
    B --> C[Position list at current year-month and load first page]
    C --> D[Display month, payroll day, royalty day, description, updated date and by]
    D --> E{User action}
    E -->|Cmd 01 Return| Z[End module]
    E -->|Change Start at Yr/Mth| F[Reposition list at entered year-month] --> D
    E -->|Roll keys| G[Load next page] --> D
    E -->|Row marked with X| H[End module] --> Z
```

## 6. Decision Logic

### 6.1 Start-Month Source

| Situation | Position of the list |
|---|---|
| Initial display | Current year-month computed by the CLP from the system date |
| Start field changed + Enter | The entered year-month (no validation; an empty result is shown when no month exists at or after it) |
| Roll key | Continues from the saved read position (no re-prompt) |

### 6.2 Row Content per Month Record

| Row field | Source |
|---|---|
| Year-month, payroll day, royalty day | The processing-month record (loaded directly by record name) |
| Description | The record's description field |
| Updated date | Record update date converted YMD to DD/MM/YY |
| Updated by | School user file name of the record's updating user number; blank when the number does not resolve |

### 6.3 Selection Outcome

| Select value | Effect |
|---|---|
| X | End the module (no values returned) |
| blank | Row remains on the list |

### 6.4 Paging

| Condition | Behaviour |
|---|---|
| Fewer than 15 matching rows remain | All remaining rows load; end-of-file indicator set |
| End-of-file indicator off | Roll key loads the next 15 rows |
| End-of-file indicator on | Roll key is not sent (the roll-up trigger is off) |

## 7. State Transitions

The module holds no persisted state. Its runtime state is the start year-month
and the subfile read position:

- Initial state: positioned at the current year-month, first page loaded.
- After a start-month change: repositioned at the entered month, first page loaded.
- After a roll: one further page loaded from the saved position.
- After X or Cmd 01: terminal -- the module ends.

## 8. Business Rules

(Embedded from SGM585-Business-Rules-Wiki.md, section 4.)

- **BR-001: Access requires school-user authorisation at minimum level 1.** The
  controller retrieves the signed-on user ID and passes it, with minimum level 1
  and program name SGM585, to the school authority check (SGM580). If the check
  does not return an OK cancel code, the module ends without displaying any
  screen.
- **BR-002: The list starts at the current month.** The controller obtains the
  current date, converts it to year-month-day form and derives the current
  year-month (integer division of the 8-digit date by 100). That year-month is
  passed to the enquiry program, which positions the list at it and reads
  forward. The former start-at-beginning-of-file line remains in the source as a
  comment.
- **BR-003: The starting month is user-adjustable.** Changing the "Start at
  Yr/Mth" field and pressing Enter repositions the list at the entered month and
  loads the first page again.
- **BR-004: Each row shows the month's processing schedule and audit.** Each row
  shows the year-month, the payroll processing day, the royalty processing day,
  the description, the last-updated date (DD/MM/YY display) and the updating
  user's name; the name is blank when the user number does not resolve.
- **BR-005: The list pages forward in blocks of 15.** The subfile displays 15
  rows per page with a 16-row buffer; the roll keys load subsequent pages
  without re-prompting for the start month.
- **BR-006: The screen date is shown for reference.** The current system date is
  obtained with century and displayed next to the "Date:" prompt.
- **BR-007: Marking a month with X ends the module.** If a row carries an X
  select mark, the module ends immediately with no detail screen and no returned
  values; the select field is not enterable in the current screen definition, so
  the path cannot be triggered by keying.

## 9. User Stories

(Embedded from SGM585-User-Stories.md.)

**US-001 -- Access the enquiry as an authorised school user.** As a school
administration user I want to open the enquiry only after my user authority is
checked, so that only authorised users can see the payroll and royalty processing
schedule. Acceptance: an authorised user (school level 1+ for SGM585) sees the
screen "Search Payroll/Royalty Processing - Dates" with the current date shown;
an unauthorised user's job ends before any screen.

**US-002 -- View payroll and royalty processing dates from the current month.**
As a payroll/HR user I want the list to start at the current month, so that I
immediately see the upcoming processing days. Acceptance: the first page starts at
the controller-computed current year-month; rows show year-month, payroll day,
royalty day, description, updated date and updated-by name; an unresolvable
updated-by number shows blank.

**US-003 -- Change the starting month.** As a payroll/HR user I want to change
the start month, so that I can review past or future months. Acceptance: entering
a year-month and pressing Enter repositions the list; a month with no records at
or after it yields an empty list; no validation error is raised.

**US-004 -- Page forward through the processing months.** As a payroll/HR user I
want to page forward with the roll keys, so that I can review more months than
fit on one screen. Acceptance: at most 15 rows per page; the roll key loads the
next page without re-prompting; the prompt "Roll Keys to Page" is shown.

**US-005 -- End the enquiry.** As a school administration user I want to leave
with the Return command key, so that I can return to the menu. Acceptance: Cmd
01 ends the module; the prompt "Cmd 01 = Return" is shown.

## 10. Validation Rules

None. The module defines no error messages: the start year-month is accepted as
entered (an invalid or future month simply yields an empty list, since the file
is positioned by that key), and all other fields are display-only.

## 11. Business Objects

- **Processing-month schedule row** -- the display form of one monthly record:
  year-month, payroll day, royalty day, description, updated date, updated-by
  name.
- **Start position** -- the year-month at which the list is positioned (current
  month by default, user-adjustable).

## 12. Database Analysis

### 12.1 SGMTRD -- Payroll/Royalty Processing Month File

Opened for read. Keyed by year-month; positioned with SETLL at the start
year-month and read forward. Fields used: year-month, payroll day, royalty day,
description, updated date, updating user number. No writes.

### 12.2 SCHUSR -- School User File

Opened for read. Chained by user number to resolve the updated-by name (blank
when not found). No writes.

### 12.3 MENUCTL -- Menu Control File

Opened, the control record chained once at start-up and closed. Fields used:
screen control values referenced by the display file. No writes.

### 12.4 Field-Level Note

The row fields year-month, payroll day and royalty day carry the same names in
the RPG parameter list and on the display record; the month file record is
therefore read directly into the display fields without explicit moves (see
Section 23.2).

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PROCESSING_MONTH }o--o| SCHOOL_USER : "last updated by"
    MENU_CONTROL ||--|| PROCESSING_MONTH : "initialises enquiry for"

    PROCESSING_MONTH {
        string YearMonth PK
        integer PayrollDay
        integer RoyaltyDay
        string Description
        date UpdatedDate
        string UpdatedBy
    }
    SCHOOL_USER {
        string UserNumber PK
        string UserName
    }
    MENU_CONTROL {
        string ControlNumber PK
    }
```

## 13. Data Flow

1. CLP: signed-on user profile in; authority result out of SGM580; system date
   through GETDAT/DATCHG/DAT505/DAT507 to a year-month number; year-month,
   payroll-date out and royalty-date out into SGM585.
2. SGM585: system date for the screen display (DATE10); positioning field from
   the entry parameter.
3. LDSFLE: month record forward; description copy; update date YMD to DMY
   (DAT507); updated-by name resolution (SCHUSR chain, blank default) into the
   subfile row.
4. End: no data returned of use -- the CLP ignores the payroll/royalty output
   variables.

## 14. User Interface Analysis

### 14.1 Main Screen (SCRN1 control + SCRN2 subfile + SCRN3 panel)

- Header: program id "SGM585", title "Search Payroll/Royalty Processing -
  Dates", Date and Time display.
- Input: "Start at Yr/Mth..:" year-month field (6 digits, edit-checked).
- Column headings: "X  Yr/mth  Payroll Day  Royalty Day  Description  Date
  Updated  By" area labels.
- Subfile: 15 rows; select mark (bypass, edit checked), year-month, payroll day,
  royalty day, description (28 chars), updated date (EDTWRD DD/MM/YY),
  updated-by name (20 chars).
- Bottom panel (SCRN3): "Cmd 01 = Return", "Select with an 'X'", "Roll Keys to
  Page", plus the control-screen text from MENUCTL.

### 14.2 Error Line

The display reserves a message location (MSGLOC 24) but the module never writes
an error message.

## 15. Reports

This module produces no printed or spooled reports (the display file carries the
PRINT attribute but no printer file is used by the RPG).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SGM580 | SGM585CL | School-user authority check | Available (CTLSRC) |
| GETDAT | SGM585CL | Current date (6-digit) for the month computation | Available |
| DATCHG | SGM585CL | Date split with century | Available (CTLSRC, staged as placeholder) |
| DAT505 | SGM585CL | Century/date assembly to 8 digits | Available |
| DAT507 | SGM585CL, SGM585 | Date format conversion (CLP: DMY to YMD; RPG: YMD to DMY) | Available (CTLSRC) |
| DATE10 | SGM585 | Current date with century (screen display) | Available (CTLSRC) |

### 16.2 Display Files

| File | Formats | Use |
|---|---|---|
| SGM585FM | SCRN2 (subfile), SCRN1 (control), SCRN3 (panel) | Enquiry screens |

## 17. Error Handling

The module defines no error messages and performs no field validation. A failed
authentication in the CLP ends the program silently (no user message from this
module). No file-error handling beyond the normal RPG indicator use is present;
an end-of-file on the month file simply stops the page load.

## 18. Security

- Authentication: SGM580 school-user check, type 'SCH', minimum level 1, program
  SGM585, performed by the CLP before the RPG runs.
- No per-record security check; all processing months are visible to an
  authorised user.
- The module is read-only; no data creation, update or deletion.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SGM585CL]
    CLP --> SGM580[SGM580 authority check]
    CLP --> GETDAT[GETDAT current date]
    CLP --> DATCHG[DATCHG date split]
    CLP --> DAT505[DAT505 date assemble]
    CLP --> DAT507A[DAT507 date convert]
    CLP --> RPG[SGM585]
    RPG --> DATE10[DATE10 current date]
    RPG --> DAT507B[DAT507 date convert]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu | Launch |
| 1 | SGM585CL | Authenticate, compute current month, launch SGM585 |
| 2 | SGM585 | Enquiry logic |
| 3 | SGM580, GETDAT, DATCHG, DAT505, DAT507, DATE10 | Utilities and authority check |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    subgraph Module
        CLP[SGM585CL]
        RPG[SGM585]
        FM[SGM585FM]
    end
    CLP --> RPG
    RPG --- FM
    subgraph Utilities
        SGM580[SGM580]
        GETDAT[GETDAT]
        DATCHG[DATCHG]
        DAT505[DAT505]
        DAT507[DAT507]
        DATE10[DATE10]
    end
    subgraph Files
        SGMTRD[SGMTRD]
        SCHUSR[SCHUSR]
        MENUCTL[MENUCTL]
    end
    CLP --> SGM580
    CLP --> GETDAT
    CLP --> DATCHG
    CLP --> DAT505
    CLP --> DAT507
    RPG --> DATE10
    RPG --> DAT507
    RPG --> SGMTRD
    RPG --> SCHUSR
    RPG --> MENUCTL
```

## 21. Logical Architecture

Classic OPM three-tier screen application: a CL controller for authentication,
parameter marshalling and the current-month computation, an RPG program bound to
a DDS display file for the interactive cycle, and shared utility programs for
dates and the authority check. All data access is direct keyed reads against
disk files. There is no intermediate cache layer; the in-memory start
year-month and subfile cursor are the only transient state. The module fits the
standard Yamaha enquiry pattern (auth CLP + subfile enquiry + roll paging) and is
among the simplest in the family.

## 22. Diagram Index

| Figure | Title | Sections | File |
|---|---|---|---|
| 1 | Process Flow | 5.2 (also BR wiki section 5) | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 12.5 (also SGM585-ERD.md) | diagrams/fig4_erd.jpg |

All figures are supplied as mermaid blocks in this document; the .jpg renderings
are to be created separately.

## 23. Technical Observations

### 23.1 Code Complexity

- Very small program (147 RPG lines): one subfile, one input field, two
  subroutines.
- LDSFLE loads a bounded page (DO 1 TO 15) with an explicit saved position, so
  roll paging works correctly.

### 23.2 Notable Patterns

- Controller-computed start position: the current month is derived in the CLP
  with a four-program date chain (GETDAT, DATCHG, DAT505, DAT507) and integer
  division, not in the RPG.
- Parameter/record name coincidence: the RPG entry parameters named SGMPRD and
  SGMRYD (payroll/royalty day) carry the same names as the display-record fields
  loaded from the month file. When a page is loaded, the record values overwrite
  the parameter fields; at program end the CLP's payroll/royalty output
  variables therefore receive the last-loaded row's days. The CLP ignores them,
  so the net effect is unchanged, but the coincidence is fragile.
- The month-record fields are read directly into the display fields (no explicit
  moves) for the same-name fields; only description, update date and updated-by
  name need explicit handling.

### 23.3 Missing Documentation / Source Hygiene

- The source header note says "Search E-Commerce Course Unit Records" (2005);
  the actual behaviour is the payroll/royalty processing month list. The header
  is outdated.
- The hidden counter field ECUCNB on SCRN2 is a leftover from the program's
  earlier use; it is not referenced by the RPG.
- The change-history entry "12/06/12" and the code marker "12062" both refer to
  the 2012 change that made the CLP pass the current year-month; the superseded
  zero-start line remains as a comment.
- The menu definition that launches the module is not staged; access is
  documented from the CLP authentication only.

### 23.4 Staged Source Marker Interpretation

- In the staged RPG file the specification letter sits in column 6 and a `*`
  immediately after it marks a comment line; `-`/`|`/digit characters in
  columns 1-5 are sequence-area markers on executable lines. All command,
  roll and selection code in this module is executable; only the
  start-at-beginning-of-file zeroing line (marker 12062, `C***`) is commented
  out.

### 23.5 Unreachable Selection Path

- The select field on SCRN2 is defined Bypass with CHECK(ER). Combined with the
  RPG's "X ends the program" branch, the screen shows a select column that can
  never be marked by keying. Whether this is intentional is Unable to determine
  from source code.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SGMTRD | Processing months (searched/listed) | Available |
| SCHUSR | School user (updated-by name) | Available |
| MENUCTL | Menu control | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check | Available (CTLSRC) |
| GETDAT | Current date (6-digit) | Available |
| DATCHG | Date split with century | Available (CTLSRC, staged as placeholder) |
| DAT505 | Century/date assembly | Available |
| DAT507 | Date conversion | Available (CTLSRC) |
| DATE10 | Current date with century | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SGM585FM | Available (staged with this module) |

### A.4 Printer Files

None.

### A.5 Summary

All programs and files required by the CLP and the RPG are available in staging.
No missing dependencies block this module.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SGM585.RPG | 147 | 01_SOURCE_FILE/SGM585_Teacher_Payroll_Royalty_Dates_Enquiry/SGM585.RPG |
| SGM585CL.CLP | 43 | 01_SOURCE_FILE/SGM585_Teacher_Payroll_Royalty_Dates_Enquiry/SGM585CL.CLP |
| SGM585FM.DSPF | 86 | 01_SOURCE_FILE/SGM585_Teacher_Payroll_Royalty_Dates_Enquiry/SGM585FM.DSPF |

Full text is in the staged source folder; no source text is reproduced in this
document.

## Appendix C: Prompt Version History

| Version | Date | Prompt standard |
|---|---|---|
| 1.0 | Earlier batch | Business View v1 (physical file names in ERD) |
| 2.0 | December 2026 | Business View v2 -- menu-name titles, UPPER_SNAKE business-term ERD entities, ASCII only |

## Appendix D: Program Call Matrix

### D.1 SGM585CL (6 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Authority check (SCH, level 1, SGM585) | _SUBPROGRAMS (CTLSRC) |
| GETDAT | Current date for the month computation | staged (GETDAT folder) |
| DATCHG | Date split with century | _SUBPROGRAMS (CTLSRC, placeholder) |
| DAT505 | Date assembly with century | _SUBPROGRAMS |
| DAT507 | DMY to YMD conversion | _SUBPROGRAMS (CTLSRC) |
| SGM585 | Launch the enquiry | this module folder |

### D.2 SGM585 (2 external calls)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century (screen display) | _SUBPROGRAMS (CTLSRC) |
| DAT507 | YMD to DMY conversion (row updated date) | _SUBPROGRAMS (CTLSRC) |

### D.3 Summary Statistics

- Total external program calls from the CLP: 6.
- Total external program calls from the RPG: 2.
- Files opened: 4 (SGM585FM display, MENUCTL, SGMTRD, SCHUSR).
- Writes to any file: 0.
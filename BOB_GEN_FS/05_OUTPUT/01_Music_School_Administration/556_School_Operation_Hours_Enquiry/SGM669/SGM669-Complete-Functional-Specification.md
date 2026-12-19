# SGM669 -- School Operation Hours Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.1 and Section 9A |

---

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
9A. Embedded ERD (Business View)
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

---

## 1. Executive Summary

The School Operation Hours Enquiry module (S556) lists the operation hours schedules
maintained per school. The program (SGM669) has NO controller CLP -- the menu calls it
directly and there is no module-level authentication check of its own; access is
enforced by the calling menu and IBM i object authority. The user optionally enters a
starting school number; the program positions the school operation hours master
(SGMOPN) at that school and pages forward, skipping schedules whose end date has
passed. Each row shows school number, school name, opening code, closing code,
effective date, and end date (day-month-year). Selecting a row with 'O' opens the
opening hours details popup (SGM548); selecting with 'C' opens the closing hours
details popup (SGM550, RPG not staged). The module is strictly read-only.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SGM669.RPG | 01_SOURCE_FILE\SGM669_School_Operation_Hours_Enquiry\ | Main program (183 lines) |
| SGM669FM.DSPF | same folder | Display file (SCRN1, SCRN2, SCRN3) |

### 1.2 Scope

In scope: startup, school-number search, subfile result loading, the SGM548 / SGM550
drill-down handoffs, and exit. Out of scope: the internals of SGM548 (documented under
Opening Hours Administration) and SGM550 (not staged).

---

## 2. Program Overview

### 2.1 No Controller

There is no SGM669CL. The menu calls SGM669 directly. The program has no *ENTRY PLIST
and performs no SGM580/GETUSR check. No authentication program call exists in the
staged entry point; access is enforced by the calling menu and IBM i object authority.

### 2.2 SGM669 (RPG)

Program header: "School Operation Hours Enquiry", created 09/09/2011 by Janice Tay, no
later modifications recorded in the header. OPM RPG with workstation file SGM669FM and
subroutines NEWOPT (reposition + first page) and LDSFLE (page loader). Opens MENUCTL,
TBLSTR, and SGMOPN -- all input (read-only). The display size control SCRNSZ is set to
14.

### 2.3 SGM669FM (Display File)

Three record formats: SCRN1 (search screen + subfile control, SFLSIZ 15 / SFLPAG 14,
CF01, CHANGE(02)), SCRN2 (subfile row), and SCRN3 (overlay footer with command hints
"Sel: O- Open Hours Details" and "C- Closing Hours Details"). See Section 14.

---

## 3. Functional Specification

### 3.1 Startup

The program chains MENUCTL for the header, calls DATE10 for the screen date, converts
it to YMD form (WSYSD) via DAT507 for end-date comparison, then runs NEWOPT with the
school search left at zero (whole file) and displays SCRN1.

### 3.2 Search Screen

SCRN1 shows "Start at School:" (school number, 3-digit), the company-name line (pink),
and the subfile of schedules. The footer (SCRN3) shows the date, time, "Cmd 01 = End",
"Sel: O- Open Hours Details", "C- Closing Hours Details", and "Roll Keys to Page".

### 3.3 Search (Subroutine NEWOPT)

On a new search (change key / 02), NEWOPT blanks the company name; if a school number
was entered it chains TBLSTR and shows the company name; then it SETLLs SGMOPN at the
entered school number, resets the row counter, clears indicators 50/51/55, writes the
subfile control, and calls LDSFLE.

### 3.4 Result Loading (Subroutine LDSFLE)

LDSFLE resumes from the saved file position and reads SGMOPN forward. For each record:
if the end date (STRNDT) is non-zero and earlier than the system date, the record is
skipped (already ended). Otherwise it marks "detail records found" (indicator 51
clears), resolves the school name via a TBLSTR chain (blank if not found), converts the
effective date and, when present, the end date from YMD to D-M-Y display form (DAT507),
blanks the selection flag, and writes the subfile row. It writes successive records
with no page-size loop, so the subfile retains at most its declared 15 rows.

### 3.5 Row Selection

With the subfile displayed and at least one row present, the program reads the
subfile for selections:

- SEL = 'O': the selection is cleared, the row's opening code is passed to SGM548
  (opening code, blank day, zero start time, 'I' flag); after return the subfile is
  updated and the loop continues.
- SEL = 'C': the selection is cleared, the row's closing code is passed to SGM550
  (closing code, zero sequence, zero start value, 'I' flag); same return handling.
- Any other non-blank SEL: cleared without a call.

No records in the subfile (indicator 51): selection processing is skipped.

### 3.6 Exit

Cmd01 (End) sets the return indicator and ends the program. No writes occur anywhere.

---

## 4. Logical Application Structure

```
Menu -> SGM669                 (no CLP; direct call; no module auth check)
        startup   : MENUCTL (header), DATE10 (screen date), DAT507 (YMD system date)
        SCRN1 loop: Cmd01 end ; change key (02) -> NEWOPT
        NEWOPT    : TBLSTR chain (company name) ; SETLL SGMOPN at school number ;
                    LDSFLE
        LDSFLE    : READ SGMOPN forward ; skip ended schedules (end date < system
                    date) ; TBLSTR name per row ; DAT507 date conversions ; write rows
        SCRN2     : 15-row subfile ; SEL 'O' -> CALL SGM548 (opening details) ;
                    SEL 'C' -> CALL SGM550 (closing details, RPG not staged)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SGM669 directly (no controller, no module-level auth check).
2. Startup seeds the screen date and the YMD system date and loads the first page of
   the operation hours master.
3. The user optionally enters a starting school number; the change key repositions the
   list.
4. The page loader walks the file forward, skipping ended schedules, resolving school
   names, and converting dates to day-month-year.
5. Selecting a row with 'O' or 'C' opens the opening / closing hours details popup;
   Cmd01 exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: School Operation Hours Enquiry] --> B[SGM669 starts directly, no CLP and no module auth check]
    B --> C[Startup: screen date, YMD system date, first page of SGMOPN]
    C --> D[Search screen SCRN1 with Start at School field]
    D --> E{User action}
    E -- Cmd01 End --> F[Exit module]
    E -- new school number --> G[NEWOPT: company name lookup, SETLL SGMOPN at school, load page]
    G --> D
    E -- view list --> H[Read SGMOPN forward from position]
    H --> I{End date set and before system date?}
    I -- yes --> H
    I -- no --> J[Resolve school name, convert dates to D-M-Y, write subfile row]
    J --> D
    D --> K{Row selected?}
    K -- O --> L[Call SGM548 opening hours details with opening code] --> D
    K -- C --> M[Call SGM550 closing hours details with closing code, popup not staged] --> D
    K -- none --> D
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Company name lookup | School number entered, chain TBLSTR found | Show company name; else blank |
| Skip record | End date non-zero AND end date < system date | Record not listed |
| End date display | End date non-zero | Convert to D-M-Y; else blank |
| Row selection | SEL = 'O' | Call SGM548 with opening code |
| Row selection | SEL = 'C' | Call SGM550 with closing code |
| Row selection | SEL other non-blank | Clear flag only |
| Selection processing | Subfile empty (indicator 51) | Skipped |
| Exit | Cmd01 | Return to menu |

---

## 7. State Transitions

The module is a single-screen pager with no persisted state. Logical states:

| State | Entered by | Left by |
|---|---|---|
| Search screen idle | Startup / after selection popup / after reload | Cmd01, change key, row selection |
| Listing subfile | NEWOPT + LDSFLE | Same |

No record status fields are modified.

---

## 8. Business Rules

### BR-001: Module Starts Without a Controller or Authentication Gate

**Rule:** There is no CLP for this module. The menu calls SGM669 directly. The program
has no *ENTRY PLIST and performs no SGM580/GETUSR check of its own; access control is
menu-level plus IBM i object authority.

Source: SGM669.RPG (no CLP staged; no CALL to an auth program anywhere in the source).

### BR-002: Startup Seeds the Date and the First Page

**Rule:** On startup the program: (1) chains MENUCTL for the screen header; (2) calls
DATE10 to get the screen system date; (3) converts it to year-month-day form via DAT507
(WSYSD) so it can be compared with schedule end dates; (4) loads the first page of the
operation hours master with the search school left at zero (whole file).

Source: SGM669.RPG startup section (OPEN/CHAIN MENUCTL, CALL DATE10, CALL DAT507,
EXSR NEWOPT).

### BR-003: Search by Starting School Number

**Rule:** The user may enter a starting school number ("Start at School:"); zero means
start at the beginning of the file. The program positions the operation hours master
(SGMOPN) at that school number and pages forward only. The company name for the entered
school is looked up in the school master (TBLSTR) and shown in pink above the list; each
result row's school name is looked up the same way (chain TBLSTR on the row's school
number, blank if not found).

Source: SGM669.RPG NEWOPT subroutine (CHAIN TBLSTR, SETLL SGMOPN WTRNUM); SGM669FM.DSPF
SCRN1/SCRN2 field definitions.

### BR-004: Ended Schedules Are Hidden

**Rule:** A schedule record that has a non-zero end date earlier than the system date
is skipped from the listing. Only schedules that are still open-ended or still active
appear.

Source: SGM669.RPG LDSFLE subroutine ("If operation hours master already ended" block:
STRNDT IFNE 0 ANDLT WSYSD -> skip).

### BR-005: Dates Are Stored as YMD, Displayed as D-M-Y

**Rule:** The effective date and end date are stored as numeric year-month-day values;
the program converts each to day-month-year display form via DAT507 before writing the
subfile row. A zero end date displays as blank (not converted).

Source: SGM669.RPG LDSFLE (CALL DAT507 STREDT/STRNDT YMD->DMY into VTREDT/VTRNDT).

### BR-006: Row Selection 'O' Opens Opening Hours Details (SGM548)

**Rule:** When a row is selected with 'O', the program calls the opening hours details
subfile program SGM548 with the row's opening code, a blank day, a zero start time, and
an 'I' flag. After the popup returns, the selection flag is cleared and the subfile is
updated. SGM548 is staged (SGM534 folder); its screens are documented under the
Opening Hours Administration module.

Source: SGM669.RPG selection handling (SEL IFEQ 'O' -> CALL SGM548);
01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGM548.rpg.

### BR-007: Row Selection 'C' Opens Closing Hours Details (SGM550)

**Rule:** When a row is selected with 'C', the program calls the closing hours details
subfile program SGM550 with the row's closing code, a zero sequence, a zero start
value, and an 'I' flag. The selection flag is cleared on return. SGM550's RPG is NOT
staged (only its display file exists in _SUBPROGRAMS); the popup's behaviour is
Unable to determine from source code.

Source: SGM669.RPG selection handling (SEL IFEQ 'C' -> CALL SGM550);
01_SOURCE_FILE\_SUBPROGRAMS\SGM550FM.dspf (RPG absent).

### BR-008: The Module Is Read-Only

**Rule:** No database write operations occur. All file accesses are chain/SETLL/READ.
The only subfile UPDATE is the clear of the on-screen selection flag.

Source: SGM669.RPG (no WRITE/UPDATE/DELE to any input file).

### BR-009: Subfile Size, Paging, and Exit

**Rule:** The subfile is declared for 15 rows (14 per page). The page loader (LDSFLE)
has no page-size loop: it writes every remaining record after the search position
sequentially, so for a long list only the first 15 rows are retained in the subfile.
The footer shows a "Roll Keys to Page" hint, but the staged display file defines no
ROLLUP keyword and the RPG has no corresponding key handler; loading a second page is
therefore not supported as coded. A new school number entry (or the change key)
repositions and reloads the list. Cmd01 (End) exits the module.

Source: SGM669FM.DSPF (SFLSIZ 0015 / SFLPAG 0014; SCRN3 hint text); SGM669.RPG (LDSFLE
has no DO SCRNSZ loop; no 03 handler; KA -> END).

---

## 9. User Stories

### US-001 | List Operation Hours Schedules by School

**As a** school administration user,
**I want to** list the operation hours schedules, optionally starting at a given
school,
**so that** I can see which opening and closing hour codes each school is running on
and from when.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen ("School Operation Hours Enquiry"): the "Start at School:" number
  field (default zero), the company-name line, and the schedule list are visible,
  with the date and time in the header.
- Given I enter a school number and press Enter (or the change key): the list is
  repositioned at that school and shows that school's company name above the list.
- Given no school number: the list starts at the first school in the file.
- Given a school number with no schedule: the list is empty (no detail records).
- Given each row: the school number, school name, opening code (yellow), closing
  code (blue), effective date, and end date (day-month-year) are shown.

### US-002 | Ignore Schedules That Have Already Ended

**As a** school administration user,
**I want** ended schedules to be hidden automatically,
**so that** the list reflects the schedules that are still in force.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a schedule with an end date that is set and earlier than the system date: it
  is not listed.
- Given a schedule with a blank (zero) end date, or an end date on/after the system
  date: it is listed.
- Given a listed schedule with a blank end date: the end-date column is empty.

### US-003 | Drill Down to Opening Hours Details

**As a** school administration user,
**I want** to open the opening hours details for a schedule,
**so that** I can see the actual opening times behind the opening code.

**Priority:** P0 -- Must Have | **Confidence:** High for the handoff; the popup
screens are documented under the Opening Hours Administration module (SGM548)

#### Acceptance Criteria

- Given a row with 'O' in the selection column and Enter pressed: the opening hours
  details program (SGM548) opens with that row's opening code.
- Given SGM548 returns: the selection mark is cleared and the list is redisplayed.

### US-004 | Drill Down to Closing Hours Details

**As a** school administration user,
**I want** to open the closing hours details for a schedule,
**so that** I can see the actual closing times behind the closing code.

**Priority:** P0 -- Must Have | **Confidence:** Low (SGM550 RPG not staged; popup
behaviour Unable to determine from source code)

#### Acceptance Criteria

- Given a row with 'C' in the selection column and Enter pressed: the closing hours
  details program (SGM550) is called with that row's closing code.
- Given SGM550 returns: the selection mark is cleared and the list is redisplayed.
- Given SGM550's screens and behaviour: Unable to determine from source code (RPG not
  staged; display file only).

### US-005 | Leave the Enquiry Without Changing Anything

**As a** school administration user,
**I want** to leave the enquiry at any time without side effects,
**so that** the enquiry is safe to use repeatedly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given Cmd01 (End): the module exits.
- Given the whole module: no database writes occur; it is read-only (the only update
  is clearing the on-screen selection mark).

---

## 9A. Embedded ERD (Business View)

> **Module:** School Operation Hours Enquiry (SGM669, no CLP)
> **Physical Files:** SGMOPN, TBLSTR, MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Operation Hours Schedule | SGMOPN | School Number | Main list driver; one schedule per school |
| School Master | TBLSTR | School Number | Name lookup for the search field and each row |
| Menu Control | MENUCTL | Key 1 | Screen header text |

All access is read-only (chain / SETLL / READ).

Opening codes and closing codes referenced by a schedule resolve to the opening hours
and closing hours detail masters maintained by the Opening Hours Administration and
Closing Hours Administration modules (SGM548 / SGM550 popups). Those physical files are
not referenced by SGM669 itself and are not staged in this module: Unable to determine
from source code.

### 9A.2 Entity Definitions

#### 9A.2.1 School Operation Hours Schedule (SGMOPN)

Not staged (file layout). Fields used by SGM669:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3 | PK (SETLL key) | Search position; company name looked up here |
| Opening Code | SOPCOD | Char 3 | -- | Yellow column; drill-down key to SGM548 |
| Closing Code | SCLCOD | Char 3 | -- | Blue column; drill-down key to SGM550 |
| Effective Date | STREDT | Numeric 8 (YMD) | -- | Displayed D-M-Y via DAT507 |
| End Date | STRNDT | Numeric 8 (YMD) | -- | Zero = open-ended; earlier than system date -> hidden |

#### 9A.2.2 School Master (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | Numeric 3 | PK | Chain key |
| Company Name | STRNAM | Char 40 | -- | Displayed for the search school and per row |

#### 9A.2.3 Menu Control (MENUCTL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Control Text | CTLCTR | Char | PK | Screen header |

### 9A.3 Relationship Descriptions

All relationships are application-enforced; no database-level constraints are provable
from the staged sources.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | School | Operation Hours Schedule | TBLSTR -> SGMOPN | One-to-many | Confirmed | One schedule per school; name lookup by school number |
| R-002 | Operation Hours Schedule | Opening Hours Code | SGMOPN -> SGM548 (file not staged) | Many-to-one (inferred) | Not determinable | Opening code resolves via the SGM548 popup |
| R-003 | Operation Hours Schedule | Closing Hours Code | SGMOPN -> SGM550 (file not staged) | Many-to-one (inferred) | Not determinable | Closing code resolves via the SGM550 popup |

### 9A.4 Key Design Notes

- The module is a pure forward pager over one keyed file (SGMOPN by school number);
  there is no backward navigation and no ROLLUP key in the staged source.
- Schedule validity is derived at display time (end date vs system date); the file
  itself carries no active/void flag visible to SGM669.
- Opening and closing times live in separate code masters reached by popup; SGM669
  shows only the codes.
- Read-only module: no writes anywhere.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL {
        numeric SchoolNumber
        string CompanyName
    }
    SCHOOL_OPERATION_HOURS_SCHEDULE {
        numeric SchoolNumber
        string OpeningCode
        string ClosingCode
        date EffectiveDate
        date EndDate
    }
    OPENING_HOURS_CODE {
        string OpeningCode
    }
    CLOSING_HOURS_CODE {
        string ClosingCode
    }
    SCHOOL ||--o| SCHOOL_OPERATION_HOURS_SCHEDULE : "runs"
    SCHOOL_OPERATION_HOURS_SCHEDULE }o--|| OPENING_HOURS_CODE : "opens with"
    SCHOOL_OPERATION_HOURS_SCHEDULE }o--|| CLOSING_HOURS_CODE : "closes with"
```

Note: OPENING_HOURS_CODE and CLOSING_HOURS_CODE physical files are not staged in this
module (reached via the SGM548 / SGM550 popups); their layouts are Unable to determine
from source code.

---

## 10. Validation Rules

| # | Rule | Message / Effect |
|---|---|---|
| 1 | School name lookup is optional | Blank name if the school is not in TBLSTR |
| 2 | No explicit input validation | A non-existent school number simply yields an empty list |
| 3 | Ended schedules suppressed | End date < system date -> row not shown |

No error message table exists in this module; no user error line is defined in the
staged display file.

---

## 11. Business Objects

| Object | Meaning |
|---|---|
| Operation hours schedule | Per-school record linking an opening code and a closing code to an effective date and (optional) end date |
| Opening hours code | Code whose detail times are shown by the SGM548 popup |
| Closing hours code | Code whose detail times are shown by the SGM550 popup |
| Search position | School number used to position SGMOPN; zero = start of file |

---

## 12. Database Analysis

### 12.1 SGMOPN (School Operation Hours Master)

Read-only, SETLL/READ by school number (STRNUM). Fields used: STRNUM, SOPCOD, SCLCOD,
STREDT, STRNDT. Full layout not staged: additional fields Unable to determine from
source code.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(See Section 9A.5 for the full ERD diagram.)

### 12.2 TBLSTR (School Master)

Read-only chain by school number; company name (STRNAM) returned. Staged in
_SUBPROGRAMS.

### 12.3 MENUCTL (Menu Control)

Read-only chain on key 1 for the screen header. Staged in _SUBPROGRAMS.

---

## 13. Data Flow

```
TBLSTR (name) --+--> subfile row (school name, company name line)
DATE10 --+--> DAT507 --> WSYSD (end-date comparison)
SGMOPN --> LDSFLE --> SCRN2 subfile (code + dates D-M-Y)
SGRN2 SEL 'O' --> SGM548 (opening code)
SGRN2 SEL 'C' --> SGM550 (closing code)
```

No data leaves the system except via the drill-down popups, and no file is written.

---

## 14. User Interface Analysis

### SCRN1 -- Search Screen (subfile control for SCRN2)

- "Start at School:" -- school number (3-digit numeric, default 0).
- Company name line (pink) for the entered school.
- Date / time header (screen date from DATE10).
- Subfile (15 rows / 14 per page): row fields below.
- Commands: CF01 (Cmd01 End), CHANGE(02) to re-run the search.

### SCRN2 -- Subfile Row

| Field | Meaning |
|---|---|
| SEL | Selection column ('O' opening, 'C' closing) |
| STRNUM | School number |
| XTRNAM | School name (resolved per row) |
| SOPCOD | Opening code (yellow) |
| SCLCOD | Closing code (blue) |
| VTREDT | Effective date (D-M-Y) |
| VTRNDT | End date (D-M-Y, blank if open-ended) |

### SCRN3 -- Overlay Footer

"Cmd 01 = End", "Sel: O- Open Hours Details", "C- Closing Hours Details", "Roll Keys
to Page" (vestigial -- no ROLLUP key defined).

---

## 15. Reports

No print function or printer file in the staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| DATE10 | Screen system date | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| SGM548 | Opening hours details popup (SEL 'O') | Available (staged in SGM534_Opening_Hours_Administration) |
| SGM550 | Closing hours details popup (SEL 'C') | Not found (RPG not staged; DSPF only in _SUBPROGRAMS) |

### 16.2 Display Files

SGM669FM (SCRN1, SCRN2, SCRN3) -- staged.

---

## 17. Error Handling

No error message array, no MONMSG, no user error line. IBM i system messages surface
directly. A failed TBLSTR chain simply yields a blank name; a failed search yields an
empty subfile.

---

## 18. Security

No controller CLP and no module-level SGM580/GETUSR check -- no authentication program
call exists in the staged entry point; access control is enforced by the calling menu
and IBM i object authority. The module is read-only. This reliance on menu-level
control is a documented observation, not a source defect claim.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> RPG[SGM669 direct call, no CLP]
    RPG --> DATEUTIL[DATE10 / DAT507 - dates]
    RPG --> OPENPOP[SGM548 - opening hours details, staged]
    RPG --> CLOSEPOP[SGM550 - closing hours details, RPG not staged]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SGM669 | Main program; called directly by the menu (no CLP) |
| 1 | DATE10, DAT507 | Date utilities |
| 1 | SGM548 | Opening hours details popup |
| 1 | SGM550 | Closing hours details popup (not staged) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    RPG[SGM669] --> DSPF[SGM669FM display]
    RPG --> CTL[(MENUCTL)]
    RPG --> DATA[(SGMOPN)]
    RPG --> NAME[(TBLSTR)]
    RPG --> UTIL[DATE10 / DAT507]
    RPG --> POPUPS[SGM548 / SGM550]
```

---

## 21. Logical Architecture

Presentation: SGM669FM (SCRN1 search + SCRN2 subfile, SCRN3 overlay footer). Control:
SGM669 (single-key forward pager over SGMOPN with per-row name resolution and date
conversion). Data: read-only access to the operation hours master, school master, and
menu control. Handoffs: SGM548 / SGM550 detail popups. No persistence layer beyond the
IBM i files; no writes.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process Flow | Section 5.2 |
| fig2 | Component Dependency | Section 20 |
| fig3 | Call Hierarchy | Section 19 |
| fig4 | ERD | Section 12.1 / 9A.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Low: one search key, one forward pager, per-row name lookup and two date conversions,
and two drill-down calls. 183 lines of RPG. All read-only.

### 23.2 Notable Patterns

- No-CLP module: menu-level access control only.
- End-date validity computed at display time (comparison against the YMD system date).
- Selection letters 'O' / 'C' drive the drill-down (unusual vs the 'X' / 'I' pattern
  of sibling modules).
- The 3rd and 4th SGM548 call parameters are both commented "Start Time" in source;
  the 4th carries the 'I' flag value.

### 23.3 Missing Documentation

- SGM550 RPG is not staged (DSPF only): its popup screens and behaviour are Unable to
  determine from source code.
- SGMOPN file layout not staged: fields beyond STRNUM / SOPCOD / SCLCOD / STREDT /
  STRNDT are Unable to determine from source code.

### 23.4 Commented-out / removed code

- No column-7 '-' commented-out code in SGM669.RPG.
- The "Roll Keys to Page" footer hint has no matching ROLLUP keyword in the staged
  DSPF or 03 handler in the RPG (vestigial text).
- The page loader has no DO SCRNSZ bound, unlike sibling pagers; rows beyond the 15-row
  subfile are not retained.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| MENUCTL | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |
| TBLSTR | Physical | Read (chain) | Available (staged in _SUBPROGRAMS) |
| SGMOPN | Physical | Read (SETLL/READ) | Not found (not staged) |

### A.2 Programs

| Program | Availability |
|---|---|
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| SGM548 | Available (staged in SGM534_Opening_Hours_Administration) |
| SGM550 | Not found (RPG not staged; DSPF only) |

### A.3 Display Files

| File | Availability |
|---|---|
| SGM669FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

1 RPG + 1 DSPF staged; no CLP. 4 callee programs referenced (3 Available, 1 Not
found). 3 database files referenced (2 Available, 1 Not found).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM669.RPG | 183 | 01_SOURCE_FILE\SGM669_School_Operation_Hours_Enquiry\ |
| SGM669FM.DSPF | 86 | 01_SOURCE_FILE\SGM669_School_Operation_Hours_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S501_S600_DOC_BUILD_INSTRUCTIONS.md (shared standard S401_S450 sections 1-8) |

---

## Appendix D: Program Call Matrix

### SGM669.RPG (no CLP exists for this module)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Screen system date | BIBASSRC/CTLSRC (Available) |
| DAT507 | Date conversion (YMD/DMY) | BIBASSRC/CTLSRC (Available) |
| SGM548 | Opening hours details (SEL 'O') | 01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGM548.rpg |
| SGM550 | Closing hours details (SEL 'C') | Not staged (SGM550FM.dspf only in _SUBPROGRAMS) |

---

*End of SGM669 Functional Specification -- Business View v2.0*
*Built from staged sources: SGM669.RPG, SGM669FM.DSPF. No CLP exists for this module.
All SGM550-dependent behaviour is marked "Unable to determine from source code."*

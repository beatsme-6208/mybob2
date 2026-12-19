# SGM588 -- Course Unit Conversion Enquiry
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

The Course Unit Conversion Enquiry module (S573) lists the course unit conversion
records: one line per conversion, showing the original course unit and the unit it
converts to, with short names and descriptions for both sides. The controller SGM588CL
applies the standard SGM580 school-user authority gate (caller 'SCH', minimum level 1,
program name 'SGM588') before calling SGM588 in enquiry mode (flag 'I'), passing zero
unit numbers. In enquiry mode the user marks one line with X and the program returns
both unit numbers to the caller.

Notable finding: the Change (re-search) and Roll (page) handlers are commented out in
the current source, so the list is a single un-paged pass (subfile limited to 15
lines) from the start position. A second, read-only mode exists for a maintenance
caller whose identity is Unable to determine from source code.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SGM588CL.CLP | 01_SOURCE_FILE\SGM588CL_Course_Unit_Conversion_Enquiry\ | Controller (33 lines, SGM580 auth) |
| SGM588.RPG | 01_SOURCE_FILE\SGM588CL_Course_Unit_Conversion_Enquiry\ | OPM RPG main program (238 lines) |
| SGM588FM.DSPF | 01_SOURCE_FILE\SGM588CL_Course_Unit_Conversion_Enquiry\ | Workstation display file (96 lines) |
| SGM580 | _SUBPROGRAMS (staged) | School-user authority check |
| DATE10, DAT507 | CTLSRC (shared utilities) | Date services |

### 1.2 Scope

In scope: the controller's authority gate and call, the full SGM588 session (both
modes), all file access, and the display file layout. Out of scope: file definitions
(SGMCCU, SGMCCUL1, SGMCCV, MENUCTL -- none staged) and the identity of the read-only
mode's caller.

---

## 2. Program Overview

### 2.1 SGM588CL (Controller, CLP)

- Declares &FLAG ('I'), &MINLVL (1), &INNBR (0), &ASUSR, &PRGNM ('SGM588'), &USRLVL,
  &CANCOD, &STRNUM, &SPELVL, &OGUNUM (0), &NGUNUM (0).
- Execution: RTVUSRPRF (current profile) -> CALL SGM580 PARM('SCH' &ASUSR &MINLVL
  &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL) -> if &CANCOD <> 'OK' GOTO END ->
  CALL SGM588 PARM(&OGUNUM &NGUNUM &FLAG).
- The program name passed to SGM588 is 'SGM588', matching the called program (no
  PRGNM quirk).

### 2.2 SGM588 (RPG)

- OPM fixed-format, created 12/12/2000 (Janice Tay); modified 02/01/2001; 05/06/21
  TAYLH "Add CL for enquiry" (the change history marks 05061/05062 re-work of the
  positioning logic).
- PLIST: OUTNM1 (6,0) original unit number (input/output); OUTNM2 (6,0) converted unit
  number (output); OUTCD3 (1) mode flag.
- Subroutines: NEWOPT (header lookup + position + load), LDSFLE (load conversion
  lines), INITDT (blank the line fields), WRTDTL (write one line, resolving both units
  via SGMCCU chains).
- Files: SGM588FM (workstation, KINFDS), MENUCTL (UC), SGMCCU (K), SGMCCUL1 (K, plus a
  renamed copy of the SGMCCU record), SGMCCV (K).

### 2.3 SGM588FM (Display File)

- SCRN1 (SFLCTL of SCRN2, SFLSIZ 15, SFLPAG 14, KEEP, CF01, Change 02, Rollup 03):
  header with menu title, "Search For Course Unit Conversion", start-at unit short
  name and description (the description field carries the DDS text "COMPANY NAME"),
  and the subfile area.
- SCRN2 (SFL, KEEP): select flag (active only in enquiry mode), original unit number,
  original short name, original description, converted short name, converted unit
  number, converted description.
- SCRN3 (KEEP): command line "Cmd 01 = End", "Select with an X" (hidden in read-only
  mode), "Roll Keys to Page".

---

## 3. Functional Specification

### 3.1 Authority And Launch

1. SGM588CL retrieves the current user profile.
2. SGM580 is called with caller type 'SCH', the profile, minimum level 1, program name
   'SGM588'; it returns a cancel code and the user level.
3. Any cancel code other than 'OK' ends the controller; otherwise SGM588 is called with
   unit numbers 0/0 and flag 'I' (enquiry mode).

### 3.2 Start-Up (SGM588)

1. The passed unit number is zeroed into the screen's start-at number field; both
   output parameters are zeroed.
2. If the passed unit number is not zero: CHAIN SGMCCU to fetch the unit's short name
   and description, shown in the header.
3. MENUCTL is opened/chained/closed for the menu title; DATE10 supplies the header
   date; DAT507 converts that date to a numeric year-month-day value that is not
   displayed.
4. Mode: flag 'I' clears the read-only indicator (enquiry, selection enabled); any
   other value sets it (read-only display).
5. NEWOPT: the header chain result (or blanks) is used; SETLL positions the unit
   short-name view on the start-at short name; LDSFLE loads the conversion lines.

### 3.3 List Build (LDSFLE + WRTDTL)

- Scan SGMCCUL1 sequentially from the position.
- For each unit, SETLL SGMCCV on the unit number; READE each conversion record.
- Per conversion record (WRTDTL): blank the line, set the original unit number and the
  converted unit number, CHAIN SGMCCU for the original unit's short name/description
  (miss blanks), CHAIN SGMCCU again for the converted unit's short name/description
  (miss blanks), then write the subfile line.
- The scan has no page-size limit in code; the subfile physically holds 15 lines.

### 3.4 Selection (enquiry mode)

- On Enter with a non-empty subfile, the subfile is re-read; a line marked X copies
  its original and converted unit numbers into OUTNM1/OUTNM2 and ends the program.
- Any other mark is cleared and the line updated.
- In read-only mode the select column is not editable, so no selection is possible.
- Cmd 01 ends with no return values set (they remain zero).

---

## 4. Logical Application Structure

```
Menu
  -> SGM588CL (controller)
       -> RTVUSRPRF
       -> SGM580              (school-user authority gate)
       -> SGM588              (flag I, unit 0/0)
            -> MENUCTL         (menu title)
            -> DATE10, DAT507  (screen date; converted value unused)
            -> SGMCCU          (CHAIN: header, both sides of each line)
            -> SGMCCUL1        (SETLL + READ: drives the list)
            -> SGMCCV          (SETLL + READE per unit: the conversion records)
            -> SGM588FM        (SCRN1 controller, SCRN2 subfile, SCRN3 commands)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu runs SGM588CL; the SGM580 authority gate runs first (reject ends the module).
2. SGM588 starts in enquiry mode; menu title and date are fetched.
3. NEWOPT positions the unit short-name view at the start position (first unit from
   the menu) and LDSFLE loads one line per conversion record found.
4. Screen displays; Cmd 01 ends; Enter with an X-marked line returns both unit numbers
   and ends; other marks are cleared.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Course Unit Conversion Enquiry] --> B[SGM588CL runs SGM580 school-user check with program name SGM588]
    B --> C{Cancel code OK}
    C -->|no| D[Controller ends - enquiry never runs]
    C -->|yes| E[SGM588 starts in enquiry mode, flag I]
    E --> F[If a unit number was passed in, show it in the header and position the list there]
    F --> G[Scan course units from that position]
    G --> H{Unit has conversion records}
    H -->|yes| I[Write one line per conversion: original unit plus converted unit details]
    H -->|no| J[No line for this unit]
    I --> G
    J --> G
    G --> K[Display the conversion list]
    K --> L{User action}
    L -->|Cmd 01| M[End - nothing returned]
    L -->|Enter with X on one line| N[Return the original unit number and the converted unit number to the caller]
    N --> O[Program ends]
    L -->|Other marks| P[Mark cleared, list redisplayed]
```

---

## 6. Decision Logic

| Decision | Condition (business terms) | Outcome |
|---|---|---|
| Authority gate | SGM580 cancel code not 'OK' | Controller ends, program never runs |
| Mode | Flag parameter 'I' | Enquiry mode (select column active) |
| Mode | Flag parameter any other value | Read-only display (select column disabled) |
| Header lookup | Passed unit number not zero and found | Header shows the unit short name and description |
| Line generation | Conversion record exists for the scanned unit | One subfile line per record |
| Side lookup | SGMCCU chain miss (either side) | Short name/description blank for that side |
| Selection | Line marked X (enquiry mode) | Return both unit numbers, end |
| Selection | Other mark | Mark cleared |
| End | Cmd 01 | End, return values remain zero |

---

## 7. State Transitions

No business state transitions occur. The module is read-only; the only state is the
list position (fixed for the session) and transient select flags.

---

## 8. Business Rules

### BR-001: Standard School-User Authority Gate In The Controller

**Rule:** The controller first retrieves the current user profile (RTVUSRPRF), then
calls the shared authority program SGM580 with the caller type 'SCH', the user profile,
minimum level 1, the program name 'SGM588', and receives a cancel code. If the cancel
code is anything other than 'OK', the controller ends immediately and the enquiry never
runs.

Source: SGM588CL.CLP lines 22-25 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL=1
&INNBR=0 &USRLVL 'SGM588' &CANCOD &STRNUM &SPELVL); GOTO END when &CANCOD not 'OK').

### BR-002: Two Modes Are Selected By A Call-Parameter Flag

**Rule:** The one-character mode flag selects the behaviour: 'I' (the menu path) gives
enquiry mode with an active select column; any other value gives a read-only display
(select column dimmed/disabled, "Select with an X" hint hidden). No staged caller other
than SGM588CL exists; the read-only mode's live caller is Unable to determine from
source code.

Source: SGM588.RPG lines 70-74; SGM588FM.DSPF SCRN2 lines 15-18 and SCRN3 line 93;
SGM588CL.CLP line 3 (FLAG 'I').

### BR-003: The List Is Pre-Positioned By A Passed-In Unit

**Rule:** If the caller passes a non-zero unit number, the program chains the course
unit file to show the unit's short name and description in the header and positions the
list at that unit (via the unit short-name view). The menu controller passes 0, so the
list starts at the first unit.

Source: SGM588.RPG lines 34-38; NEWOPT lines 139-150 (header chain; SETLL SGMCCUL1 on
the unit short name; the pre-05061 key shown in the change history at lines 148-150).

### BR-004: The List Shows Conversion Records Only

**Rule:** The list is built by scanning the course unit file from the start position;
for each unit, the conversion file is positioned on that unit and one subfile line is
written per conversion record found. Units without conversions contribute no line.
Each line resolves both the original and the converted unit's short name and
description from the course unit file.

Source: SGM588.RPG LDSFLE lines 167-182; WRTDTL lines 217-237.

### BR-005: Selecting A Line Returns Both Unit Numbers To The Caller

**Rule:** In enquiry mode, marking a line with X and pressing Enter returns the
original unit number and the converted unit number to the caller's output parameters
and ends the program. Any other mark is cleared. In read-only mode no selection is
possible.

Source: SGM588.RPG lines 107-119; SGM588CL.CLP line 31 (CALL SGM588 PARM(&OGUNUM
&NGUNUM &FLAG)).

### BR-006: No Re-Search And No Paging In The Current Source

**Rule:** The subfile holds 15 lines and the load routine copies all matching
conversion records in one pass; the Change (key 02) and Roll-up (key 03) handlers are
commented out, so the current behaviour shows a single list with no way to continue it
on screen.

Source: SGM588FM.DSPF lines 30-31 (SFLSIZ 15, SFLPAG 14); SGM588.RPG lines 47-49;
commented blocks at lines 90-93 and 96-99.

### BR-007: Screen Date Via DATE10, Plus A Converted Date That Is Not Displayed

**Rule:** The header date is the system date from DATE10 (DDMMYYYY per the source
comment). A DAT507 conversion of that date to a numeric year-month-day value is
performed but the result is never written to any screen field.

Source: SGM588.RPG lines 58-67; SGM588FM.DSPF line 49.

### BR-008: The Menu Title Is Read From The Menu Control File

**Rule:** At start-up MENUCTL is opened, chained, and closed; the stored menu title is
displayed in the top line.

Source: SGM588.RPG lines 53-55; SGM588FM.DSPF line 44.

---

## 9. User Stories

### US-001 | Launch The Enquiry And Pass The Authority Check

**As a** Music School Administration user,
**I want to** open the Course Unit Conversion Enquiry from the menu,
**so that** I can look up course unit conversion records, with access restricted to
authorised school users.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am at the Music School Administration menu, when I select Course Unit
  Conversion Enquiry, then the controller SGM588CL retrieves my user profile and calls
  SGM580 with caller type 'SCH', minimum level 1, and program name 'SGM588'.
- Given SGM580 returns a cancel code other than 'OK', then the controller ends and the
  enquiry screen never appears.
- Given SGM580 returns 'OK', then SGM588 starts in enquiry mode (flag 'I') and the
  conversion list is displayed.
- Given the module opens, then the menu title is read from the shared menu control file
  and the screen date comes from the DATE10 utility.

### US-002 | View The Course Unit Conversion List

**As a** Music School Administration user,
**I want to** see the conversion records -- which units have been converted to which
other units --
**so that** I can check the conversion mapping used for course unit administration.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens from the menu, then the list starts at the first course unit
  (the controller passes unit number 0).
- Given the list is displayed, then one line is shown per conversion record, with the
  original unit (number, short name, description) and the conversion target (number,
  short name, description).
- Given a course unit with no conversion records, then it contributes no line to the
  list.
- Given the conversion list is longer than 15 lines, then only the first 15 lines fit
  the subfile and there is no on-screen way to page further (Change and Roll handlers
  are disabled in the current source).
- Given I press the Return command (Cmd 01), then the module ends and nothing is
  returned.

### US-003 | Select A Conversion Line And Have Both Unit Numbers Returned

**As a** Music School Administration user,
**I want to** mark one conversion line with X and confirm,
**so that** the pair of units (original and converted) is passed back to the program
that launched the enquiry.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark exactly one list line with X and press Enter, then the program returns
  that line's original unit number and conversion target unit number into the caller's
  two output variables and ends.
- Given I press Enter with a mark other than X on a line, then the mark is cleared and
  the list re-displays with nothing returned.
- Given the caller is the plain controller SGM588CL, then the returned values are
  placed into the controller's &OGUNUM / &NGUNUM variables, which the controller does
  not use further.
- Given a read-only mode caller (non-'I' flag): the select column is disabled and no
  selection is possible; such a caller is Unable to determine from source code.

---

## 9A. Embedded ERD (Business View)

> **Module:** Course Unit Conversion Enquiry (SGM588CL / SGM588)
> **Physical Files:** SGMCCU, SGMCCV (definitions not staged); view SGMCCUL1 (definition
> not staged); MENUCTL (definition not staged)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Course Unit Master | SGMCCU | Unit number (as chained in SGM588) | Both sides of each conversion line; drives the list scan |
| Course Unit Short-Name View | SGMCCUL1 (logical over SGMCCU) | Unit short name (as used by SETLL in SGM588) | Positions and scans the list |
| Course Unit Conversion | SGMCCV | Original unit number (as used by SETLL in SGM588) | One subfile line per record -- the core data |
| Menu Control | MENUCTL | Menu control key (as used by CHAIN in SGM588) | Menu title shown in the screen header |

### 9A.2 Entity Definitions

#### 9A.2.1 Course Unit Master (SGMCCU)

**Purpose:** Master record per course unit. SGM588 scans it (through its short-name
view) and chains it twice per conversion line (original side, target side) plus once
for the header when a unit is passed in.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Unit number | SGUNUM | Numeric (6,0) | Identity of the course unit |
| Unit short name | SGUSNM | Character (8) | Used to position the list; shown on each line |
| Unit description | SGUDSC | Character | Shown for both sides of each line and in the header |

#### 9A.2.2 Course Unit Short-Name View (SGMCCUL1)

**Purpose:** Logical view of SGMCCU keyed by unit short name; SGM588 declares a renamed
copy of the SGMCCU record over it and uses it for positioning and the scan.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| (view fields) | Same as SGMCCU | -- | See Course Unit Master above |

#### 9A.2.3 Course Unit Conversion (SGMCCV)

**Purpose:** Core data of the module. Each record links an original unit to the unit it
converts to; the scan SETLLs this file per unit and writes one line per record.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Original unit number | SGUNUM | Numeric (6,0) | Key -- the unit being converted |
| Converted unit number | SGUNCX | Numeric (6,0) | The unit the original converts to |

#### 9A.2.4 Menu Control (MENUCTL)

**Purpose:** Shared menu/session control record; the menu title only is used.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Menu title | CTLCTR | Character | Printed in the top header line |
| Screen control line | CTLSCR | Character | Printed in the bottom command line |

### 9A.3 Relationship Descriptions

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Course Unit Master (original) | Course Unit Conversion | SGMCCU <- SGMCCV | One unit to many conversions | Confirmed | The scan SETLLs SGMCCV on each unit number; a unit with no conversions contributes no line. |
| R-002 | Course Unit Master (target) | Course Unit Conversion | SGMCCU <- SGMCCV | One unit to many conversions (as a target) | Confirmed as an application join | Each line chains SGMCCU on the converted unit number to show the target's short name/description. |
| R-003 | Menu Control | (none) | MENUCTL | Independent | Confirmed | Read once at start-up for the header title. |

### 9A.4 Key Design Notes

- SGMCCV is a pure link between two course unit records; both ends resolved at
  list-build time.
- One-pass load into the 15-line subfile; no paging in the current source.
- Positioning uses the unit short-name view; a passed-in unit number is converted to
  its short name first.
- Read-only module; no write/update/delete.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_UNIT_MASTER {
        numeric UnitNumber "identity of the course unit"
        string UnitShortName "used to position the list"
        string UnitDescription "shown for both sides of a line"
    }
    COURSE_UNIT_CONVERSION {
        numeric OriginalUnitNumber "the unit being converted"
        numeric ConvertedUnitNumber "the unit it converts to"
    }
    MENU_CONTROL {
        string MenuTitle "menu name printed in the screen header"
    }
    COURSE_UNIT_MASTER ||--o{ COURSE_UNIT_CONVERSION : "is the original unit in"
    COURSE_UNIT_MASTER ||--o{ COURSE_UNIT_CONVERSION : "is the conversion target of"
```

---

## 10. Validation Rules

None in the staged source. The start-at header fields are display-only in the current
behaviour (Change handler commented out). The select column accepts X in enquiry mode;
other marks are cleared by the program.

---

## 11. Business Objects

| Object | Type | Notes |
|---|---|---|
| Conversion line | Runtime (subfile record) | One per SGMCCV record; both unit sides resolved at write time |
| Mode flag | Call parameter | 'I' = enquiry (selectable); other = read-only display |
| Returned unit pair | PLIST output | Original + converted unit numbers (6,0 each) |

---

## 12. Database Analysis

### 12.1 SGMCCU / SGMCCUL1 / SGMCCV / MENUCTL

Field-level analysis is in Section 9A.2. No file definition is staged; the
descriptions derive from SGM588's file specs, SETLL/READ/CHAIN usage, and the display
fields it feeds. SGMCCV may carry additional fields (dates, reasons, status): Unable to
determine from source code.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_UNIT_MASTER {
        numeric UnitNumber "identity of the course unit"
        string UnitShortName "used to position the list"
    }
    COURSE_UNIT_CONVERSION {
        numeric OriginalUnitNumber "the unit being converted"
        numeric ConvertedUnitNumber "the unit it converts to"
    }
    COURSE_UNIT_MASTER ||--o{ COURSE_UNIT_CONVERSION : "is the original unit in"
```

---

## 13. Data Flow

1. Caller parameters (original unit number, mode flag) flow in; the unit number drives
   the header chain and list position (zero from the menu).
2. SGMCCUL1 scan position flows into the per-unit SETLL on SGMCCV.
3. Each SGMCCV record flows into a subfile line; two SGMCCU chains per line resolve
   the display names.
4. On selection, the line's two unit numbers flow into OUTNM1/OUTNM2, then into the
   controller's &OGUNUM/&NGUNUM.
5. MENUCTL title and DATE10 date flow into the header only; the DAT507 result is
   unused.

---

## 14. User Interface Analysis

### 14.1 Screen 1 -- Conversion List (SCRN1 + SCRN2)

- Header: menu title, "Search For Course Unit Conversion", date, start-at unit short
  name and description (DDS text "COMPANY NAME" on the description field).
- Subfile columns: select flag X (enquiry mode only), original unit short name,
  original unit number, original description, converted short name, converted unit
  number, converted description.
- Commands: Cmd 01 = End; select with X (enquiry mode); "Roll Keys to Page" text (the
  roll handler is disabled in the current source).

### 14.2 Command Line (SCRN3)

- "Cmd 01 = End", "Select with an X" (hidden in read-only mode), "Roll Keys to Page".

---

## 15. Reports

None. No printer file or print processing exists in the staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | SGM588CL | School-user authority check ('SCH', level 1, 'SGM588') | Available (staged in _SUBPROGRAMS; CTLSRC family) |
| SGM588 | SGM588CL | The enquiry itself (outputs: original + converted unit numbers) | Available (staged, this module) |
| DATE10 | SGM588 | Screen date with century | Available (CTLSRC) |
| DAT507 | SGM588 | Convert screen date to numeric year-month-day (result unused) | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Used By | Formats |
|---|---|---|
| SGM588FM | SGM588 | SCRN1 (subfile controller), SCRN2 (subfile), SCRN3 (command line) |

---

## 17. Error Handling

No user-defined messages in SGM588. The authority rejection path ends the controller
before the program runs (user-facing rejection, if any, is produced by SGM580 itself).
CHAIN/SETLL misses are handled by blanks (header) or no line (unit without
conversions) or blanked side names. IBM i system messages surface directly to the
user.

---

## 18. Security

Standard SGM580 school-user gate in the controller: caller type 'SCH', current user
profile, minimum level 1, program name 'SGM588'; cancel code other than 'OK' aborts
before the program runs. No further checks inside SGM588. The module is read-only, so
residual risk is information visibility only. IBM i object authority on SGM588CL/SGM588
remains in force.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SGM588CL]
    CLP --> AUTH[SGM580 - school-user authority]
    CLP --> PGM[SGM588]
    PGM --> DATE10[DATE10 - screen date]
    PGM --> DAT507[DAT507 - date conversion, result unused]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SGM588CL | Controller with authority gate |
| 1 | SGM580, SGM588 | Authority utility; main enquiry |
| 2 | DATE10, DAT507 | Date utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SGM588CL] --> AUTH[SGM580]
    CLP --> PGM[SGM588]
    PGM --> FM[(SGM588FM)]
    PGM --> MENUCTL[(MENUCTL)]
    PGM --> CCU[(SGMCCU)]
    PGM --> CCUL1[(SGMCCUL1)]
    PGM --> CCV[(SGMCCV)]
    PGM --> D10[DATE10]
    PGM --> D7[DAT507]
```

---

## 21. Logical Architecture

Presentation: SGM588FM (subfile controller + subfile + command line). Control:
SGM588CL (authority + call) and a GOTO-based session loop in SGM588 with three
subroutines. Data: SGMCCU (identity of both conversion sides), SGMCCV (the conversion
links), MENUCTL (title). No shared business layer is visible.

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

Low-moderate: 238 lines of OPM RPG with three subroutines (NEWOPT, LDSFLE, WRTDTL,
plus INITDT). The main loop is a classic subfile flag-scan pattern.

### 23.2 Notable Patterns

- Dual-mode parameter (flag 'I' enquiry vs read-only display) -- a pattern shared with
  sibling search programs that double as pickers for maintenance programs.
- Link-entity listing: scan the master file and, per master record, read its link
  records (SGMCCV) to build the display.
- KRENAME over SGMCCUL1 so the SGMCCU record variable serves the view.
- Standard SGM580 authority gate with PRGNM matching the called program.

### 23.3 Missing Documentation

- SGMCCU, SGMCCUL1, SGMCCV, MENUCTL definitions not staged; the full SGMCCV layout
  (beyond the two unit numbers) is Unable to determine from source code.
- The read-only mode's caller is not documented in or discoverable from the staged
  source.
- The DDS text "COMPANY NAME" on the start-at description field is an apparent label
  leftover with no source documentation.

### 23.4 Commented-out / removed code

- Lines 90-93: Change key 02 (new search) handler -- disabled.
- Lines 96-99: Roll-up key 03 (next page) handler -- disabled.
- Lines 148-150: 05061 change history -- the original positioning key (ZGUNUM) and the
  unit-number key (line 149) replaced by the short-name SETLL (line 150).
- Lines 168-182 (partial): 05061 re-work of the LDSFLE mode branching; the old
  "*IN60" (enquiry-only) guard (line 168) is disabled, so the scan now runs for both
  modes.
- Lines 186-194: the former read-only mode's own list routine (SETLL/READE on SGMCCV
  directly) -- entirely disabled; read-only mode now shares the same load routine as
  enquiry mode.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| SGMCCU | Physical (course unit master) | CHAIN, READ via view | Not found (definition not staged; usage confirmed) |
| SGMCCUL1 | Logical (unit short name key) | SETLL, READ | Not found (definition not staged; usage confirmed) |
| SGMCCV | Physical (course unit conversion) | SETLL, READE | Not found (definition not staged; usage confirmed) |
| MENUCTL | Physical (menu control) | OPEN, CHAIN, CLOSE | Not found (definition not staged; shared utility file) |
| SGM588FM | Display file | WORKSTN | Available (staged, this module) |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM588 | Available (staged, this module) |
| SGM588CL | Available (staged, this module) |
| SGM580 | Available (staged in _SUBPROGRAMS; CTLSRC family) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SGM588FM | Available (staged, this module) |

### A.4 Printer Files

None.

### A.5 Summary

3 module files staged (CLP, RPG, DSPF). 3 external programs referenced (all
Available). 4 database files referenced (all definitions Not found in staging).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM588CL.CLP | 33 | 01_SOURCE_FILE\SGM588CL_Course_Unit_Conversion_Enquiry\ |
| SGM588.RPG | 238 | 01_SOURCE_FILE\SGM588CL_Course_Unit_Conversion_Enquiry\ |
| SGM588FM.DSPF | 96 | 01_SOURCE_FILE\SGM588CL_Course_Unit_Conversion_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S501_S600_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### SGM588CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School-user authority check ('SCH', min level 1, program 'SGM588') | 01_SOURCE_FILE\_SUBPROGRAMS\SGM580.rpg |
| SGM588 | Run the conversion enquiry (unit 0/0, flag 'I') | 01_SOURCE_FILE\SGM588CL_Course_Unit_Conversion_Enquiry\SGM588.RPG |

### SGM588.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Screen date (DDMMYYYY) | CTLSRC (shared utility; confirmed available per batch rules) |
| DAT507 | Convert screen date DMY to numeric YMD (result unused) | CTLSRC (shared utility; confirmed available per batch rules) |

---

*End of SGM588 Functional Specification -- Business View v2.0*
*Built from staged source: SGM588CL.CLP, SGM588.RPG, SGM588FM.DSPF.*

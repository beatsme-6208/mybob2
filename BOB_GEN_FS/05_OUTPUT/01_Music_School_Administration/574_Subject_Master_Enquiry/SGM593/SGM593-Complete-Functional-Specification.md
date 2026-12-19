# SGM593 -- Subject Master Enquiry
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

The Subject Master Enquiry module (S574) is a subject master lookup. The controller
SGM593CL calls SGM593 with a subject number (0), a blank short name, and the mode flag
'I' (enquiry). The program was designed with two search keys -- subject short name and
subject number -- a key-picker screen, and a select-and-return contract for
maintenance-program callers; a 2013 change added the mode flag so the menu path runs as
a plain enquiry.

**Critical finding:** in the current staged source, the interactive parts of the program
are disabled (marked with the disabled-code marker of this source family). Most
significantly, the loop inside the TOGGLE subroutine that switches on the active
search-key indicator is disabled, and both search-key indicators are otherwise
initialised to off. As a result, neither subject file is ever positioned and the page
load never runs, so the subfile is never populated. In the current staged behaviour the
screen displays the header only (an empty list area) and can be left only via Cmd 01.
The disabled logic is fully documented in this specification (Sections 3, 8, 23.4) so it
can be restored or deliberately dropped during migration. Whether the live compiled
program matches the staged source is Unable to determine from source code.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SGM593CL.CLP | 01_SOURCE_FILE\SGM593CL_Subject_Master_Enquiry\ | Controller (20 lines, no auth) |
| SGM593.RPG | 01_SOURCE_FILE\SGM593CL_Subject_Master_Enquiry\ | OPM RPG main program (273 lines) |
| SGM593FM.DSPF | 01_SOURCE_FILE\SGM593CL_Subject_Master_Enquiry\ | Workstation display file (148 lines) |
| DATE10 | CTLSRC (shared utility) | Screen date with century |

### 1.2 Scope

In scope: the controller call, the full SGM593 design (active and commented-out logic),
all file access, and the display file layouts. Out of scope: the contents of the
referenced physical/logical file definitions (none staged).

---

## 2. Program Overview

### 2.1 SGM593CL (Controller, CLP)

- 20 lines total. Header: "Subject master enquiry CLP", 25/10/2013, Janice Tay.
- Declares &XFLAG (CHAR 1, value 'I'), &XGSSNM (CHAR 8, blank), &XGSNUM (DEC 6 0,
  zero).
- Single statement: CALL PGM(SGM593) PARM(&XGSNUM &XGSSNM &XFLAG).
- No authorisation (no SGM580, no RTVUSRPRF), no message handling.

### 2.2 SGM593 (RPG)

- OPM fixed-format, written 15/12/2000 (Janice Tay). Change history: 25/10/13 TAYLH
  "To allow user do enquiry only" (the mode flag and the enquiry-only return path).
- PLIST: input parameter INNUMA (6,0) subject number; output parameter OUTCDB (8)
  subject short name; input parameter INFLAG (1) mode (Mtd / Enquiry).
- Search-key design: internal toggle counter TOG mapped to indicators:
  0 -> *IN41 (subject short name), 1 -> *IN42 (subject number).
- Subroutines: NEWOPT (re-position and reload), LDSFLE (load one page), TOGGLE (next
  search key), SETSRC (set key description, blank inactive field), KEYS (key-picker
  screen).
- Files: SGM593FM (workstation, KINFDS, subfile keyed on SCRN2), SGMSUB (K, UC),
  SGMSUBL1 (K, UC, plus a renamed copy of the SGMSUB record via KRENAME SSUBL1),
  MENUCTL (UC).

### 2.3 SGM593FM (Display File)

- SCRN2 (SFL, KEEP): select flag (protected in enquiry mode), subject number, subject
  short name, subject description, total duration hours, duration per subject session.
- SCRN1 (SFLCTL of SCRN2, SFLSIZ 11, SFLPAG 10, KEEP, CF01/CF04/CF05, Change 02,
  Rollup 03, BLINK, OVERLAY): header with menu title, "Subject Master Search", "Now
  Searching on.." key description, the two "Start at" search fields (subject short
  name, subject number -- only the active one is unprotected), and the subfile area.
- SCRN3 (KEEP): command line "Cmd 01 = Return", "Cmd 04 = Search Key Fields", "Cmd 05
  = Toggle Search", "'X' = Select" (hidden in enquiry mode), "Roll Key To Page".
- SCRN4 (CF01, KEEP, BLINK, OVERLAY): the "Display Available Searches" key-picker with
  two rows (SL01/KEY01, SL02/KEY02) and "'X' to Select".

---

## 3. Functional Specification

### 3.1 Start-up (active code)

1. MENUCTL is opened, chained (error 99 not acted on), and closed; the menu title is
   shown in the header. DATE10 is called for the header date.
2. Page size is set to 10; the toggle counter TOG is zeroed; indicators 10-17 are
   cleared.
3. If the subject number parameter is not zero (program callers only), it is copied
   into the "Subject Number" start-at field and TOG is preset to 1 so that, after the
   initial toggle, the subject number key is active.
4. The mode is set: indicator 81 is off by default and set ON when the mode flag is
   'I' (enquiry). In enquiry mode the select column is protected and the "'X' = Select"
   hint is hidden.
5. The search-key indicators (*IN41, *IN42) are cleared and TOGGLE runs once. In the
   current staged source TOGGLE increments TOG and clears the key indicators, but the
   loop that would set the active key's indicator is disabled, so both indicators stay
   off (see 3.3 and Section 8, BR-006).
6. NEWOPT runs: the subfile is cleared, the (indicator-gated) SETLL statements are
   skipped, and LDSFLE is called -- which, in the current staged source, loads no lines
   because the page-load loop is gated on the (off) key indicators.

### 3.2 Screen loop (active code)

- Display SCRN3 command line + SCRN1. Cmd 01 (KA) ends the program.
- The subfile-record position is synced from SFLLOC.
- If no subfile record is present (*IN51 off -- always true in the current staged
  source because no lines are loaded), control returns to the top and the screen
  re-displays.
- All other designed commands are disabled in the current source (Section 23.4): 02
  (new search), 03 (roll-up), Cmd 04 (key picker), Cmd 05 (toggle), and the X-select
  scan. The screen therefore re-displays unchanged for every other input, and the only
  exit is Cmd 01.

### 3.3 Designed search-key behaviour (present in source, commented out)

- 02 Change: re-run NEWOPT (re-position on the currently active key's field value).
- 03 Roll-up: LDSFLE loads the next page.
- Cmd 05 (TOGGLE): cycle the key short name -> number -> short name (with a range guard
  that wraps the counter back); reopen the relevant file; display the key description;
  blank the inactive start-at field; reload the list.
- Cmd 04 (KEYS subroutine): show SCRN4, the user marks one of the two key rows with X,
  that key becomes active (TOGGLE then NEWOPT), and control returns to the list.
- The TOGGLE indicator loop: for each of the two keys, set the key's indicator on when
  it matches the toggle counter and off otherwise. (Disabled -- see BR-006.)

### 3.4 Designed selection behaviour (present in source, commented out)

- On Enter with a non-empty subfile, the subfile is re-read from the current cursor.
- A line marked X (and, per the active orphan line, only in maintenance mode 'M')
  copies the line's subject number into INNUMA and its short name into OUTCDB, then
  ends (GOTO END).
- In enquiry mode the select column is protected, so no X can be entered from the menu
  path.
- The 25/10/13 enquiry-only change: in enquiry mode, after the (disabled) selection
  scan, control returns to the top and the session ends via the normal return path
  rather than attempting a selection.

---

## 4. Logical Application Structure

```
Menu
  -> SGM593CL (controller, flag I)
       -> SGM593
            -> DATE10                 (screen date)
            -> MENUCTL                (menu title)
            -> SGMSUB                 (subject master, number key: SETLL/READ, design)
            -> SGMSUBL1               (subject short-name view: SETLL/READ, design)
            -> SGM593FM               (SCRN1/2 list, SCRN3 commands, SCRN4 key picker)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu runs SGM593CL; SGM593 starts in enquiry mode (flag 'I').
2. Menu title (MENUCTL) and date (DATE10) are fetched.
3. The initial toggle runs; in the current staged source the key indicators stay off,
   so the list is not positioned and no lines are loaded.
4. The screen displays. Cmd 01 ends the session. All other designed commands are
   disabled in the current source, so the screen re-displays unchanged.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Subject Master Enquiry] --> B[SGM593CL calls SGM593 with subject number 0, blank short name, flag I]
    B --> C[Enquiry mode - select column protected, X hint hidden]
    C --> D[Read menu control file, fetch screen date via DATE10]
    D --> E[Initial toggle runs; key indicators remain off in the current staged source]
    E --> F[Position subject file on start-at value and load a page of 10 lines - disabled in current source]
    F --> G[Display the subject screen, list area empty in current source]
    G --> H{User action}
    H -->|Cmd 01| I[End - nothing returned]
    H -->|Keys 02/03/04/05 and X marks| J[Handlers disabled in the current source - no effect]
    J --> G
```

---

## 6. Decision Logic

| Decision | Condition (business terms) | Outcome |
|---|---|---|
| Mode | Flag parameter 'I' | Enquiry mode (select column protected, X hint hidden) |
| Mode | Flag parameter any other value (Mtd) | Maintenance mode (selection design active) |
| Pre-fill | Subject number parameter not zero | Prefill the Subject Number start-at field and preset the number key |
| Key active (design) | Toggle counter 0 / 1 | SETLL/READ on SGMSUBL1 / SGMSUB respectively |
| List load | Key indicator 41 or 42 on | Page-load loop runs and writes up to 10 lines; in the current source both are off, so no lines load |
| Selection (design) | Line marked X and maintenance mode | Return subject number + short name, end |
| No selection | *IN51 off (no lines) | Return to top, re-display |
| End | Cmd 01 | End, return parameters not set |

---

## 7. State Transitions

No business state transitions occur. Session state only: the active search key
(currently fixed because the indicator loop is disabled), the list position, and
transient select flags. The module is read-only.

---

## 8. Business Rules

### BR-001: No Controller-Level Authorisation Check

**Rule:** The controller SGM593CL declares a mode flag (value 'I'), an 8-character
short name (blank), and a 6-position subject number (zero), and calls SGM593 passing
all three. It contains no SGM580 School User check, no user-profile retrieval, and no
access-level logic. Access control therefore relies entirely on the calling menu and on
IBM i object authority.

Source: SGM593CL.CLP lines 9-17 (DCL &XFLAG 'I', &XGSSNM, &XGSNUM; CALL PGM(SGM593)
PARM(&XGSNUM &XGSSNM &XFLAG)).

### BR-002: Two Modes Are Selected By A One-Character Flag

**Rule:** The mode flag selects the behaviour: 'I' (the menu path, per the 25/10/13
change) gives enquiry mode, where the select column is protected and the "'X' = Select"
hint is hidden; any other value (the maintenance-caller mode) runs the interactive
selection design. No staged caller other than SGM593CL exists, so the maintenance
mode's live caller is Unable to determine from source code.

Source: SGM593.RPG lines 70-73 (indicator 81 set when flag 'I'); SGM593FM.DSPF lines
12-15 (select field protected in enquiry mode) and line 100 (hint shown only when
indicator 81 is off); SGM593CL.CLP line 9 (flag 'I').

### BR-003: Two Search Keys Are Defined (Subject Short Name, Subject Number)

**Rule:** The design toggles between two search keys: (1) subject short name, which
positions the list on the short-name view SGMSUBL1; (2) subject number, which positions
the list on the subject master SGMSUB. The active key drives which "Start at" field is
editable (the other is protected and blanked) and which file the list reads. The user
actions that change the key (Cmd 04 key picker, Cmd 05 toggle, 02 new search field) are
disabled in the current source.

Source: SGM593.RPG header lines 10-14 (key mapping), NEWOPT lines 161-162 (SETLL per
key), SETSRC lines 236-241 (description and inactive-field blanking), commented blocks
at lines 94-111 (Cmd 04, Cmd 05, Change key 02 disabled).

### BR-004: A Passed-In Subject Number Prefills The Number Key

**Rule:** If the caller passes a non-zero subject number, the value is copied into the
"Subject Number" start-at field and the toggle counter is preset so that, after the
initial toggle, the subject number key is active. The menu controller passes zero, so
the short-name key remains the default.

Source: SGM593.RPG lines 65-68 (if subject number parameter not zero: copy into the
start-at field, preset TOG to 1); line 76 (initial TOGGLE).

### BR-005: The List Page Holds 10 Subject Lines

**Rule:** Every page load writes up to 10 subject records to the subfile; the display
subfile physically accommodates 11 lines with a page size of 10. Each line carries the
subject number, short name, description, total duration hours, and duration per subject
session.

Source: SGM593.RPG line 55 (page size = 10), LDSFLE lines 171-196; SGM593FM.DSPF
lines 27-28 (SFLSIZ 11, SFLPAG 10).

### BR-006: In The Current Staged Source The Subject List Is Never Loaded

**Rule:** The search-key indicators (*IN41 short name, *IN42 number) are the only
switches that position a subject file and run the page-load loop. Both are cleared at
start-up and before each toggle, and their only setter -- the loop inside TOGGLE that
turns the active key's indicator on -- is disabled in the current source. Consequently
neither SETLL runs, the page-load loop's condition (key 41 or key 42) is never true,
and no subfile lines are written. The screen therefore shows the header with an empty
list area, and the only exit is Cmd 01. The live compiled behaviour is Unable to
determine from source code.

Source: SGM593.RPG line 75 and line 212 (clear the key indicators -- active), lines
213-220 (the TOGGLE indicator loop -- disabled), NEWOPT lines 161-162 (SETLL gated on
the indicators), LDSFLE lines 176-177 (page-load loop gated on key 41 or key 42).

### BR-007: An Orphan Active Line Remains Inside The Disabled Selection Block

**Rule:** One active line -- a test that combines the mode flag with the value 'M'
(maintenance mode), carrying the 25/10/13 change tag -- sits inside the otherwise
disabled selection block, as the continuation condition of the disabled X-selection
test. With the surrounding logic disabled it has no observable effect in the current
behaviour; it is documented so that migration preserves or deliberately deletes it
together with the block.

Source: SGM593.RPG line 130 (active line with the 25103C change tag, positioned between
disabled lines of the selection block at lines 126-136).

### BR-008: The Session Ends With Cmd 01; Return Parameters Are Not Set

**Rule:** Cmd 01 (the Return command) ends the program at any time. The end sequence
conditionally closes the subject files (each close guarded by the corresponding,
never-set search-key indicator) and returns. The return parameters (subject number,
subject short name) are copied only by the disabled selection lines, so in the current
behaviour they always hold their initial values (zero and blank).

Source: SGM593.RPG line 89 (Cmd 01 to end), lines 142-146 (end tag: guarded closes,
return); lines 131-132 (the parameter copies -- disabled).

### BR-009: Screen Date Comes From The Shared DATE10 Utility

**Rule:** The date shown in the screen header is the system date with century, fetched
from the shared utility program DATE10 at start-up.

Source: SGM593.RPG lines 52-53 (CALL DATE10, parameter SCDATE); SGM593FM.DSPF line 72
(SCDATE output field).

### BR-010: The Menu Title Is Read From The Menu Control File

**Rule:** At start-up MENUCTL is opened, chained (error 99 not acted on), and closed;
the stored menu title is displayed in the top line and the shared screen control line
is shown at the bottom.

Source: SGM593.RPG lines 47-49; SGM593FM.DSPF lines 43 and 92 (CTLCTR / CTLSCR REFFLD
from MENUCTL).

---

## 9. User Stories

### US-001 | Launch the Subject Master Enquiry

**As a** Music School Administration user,
**I want to** open the Subject Master Enquiry from the menu,
**so that** I can look up subject master records.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am at the Music School Administration menu, when I select Subject Master
  Enquiry, then the controller SGM593CL runs and calls SGM593 with subject number 0,
  a blank short name, and the enquiry flag 'I'.
- Given SGM593 starts from the controller, then the module runs in enquiry mode: the
  select column on list lines is protected and the "'X' = Select" hint is hidden.
- Given SGM593 starts, then the menu title is read from the shared menu control file
  and shown in the header, and the screen date is the system date with century from
  the DATE10 utility.
- Given the controller and program themselves: no School User (SGM580) or access-level
  check is performed; access depends on the menu and IBM i object authority only.
- Given I press the Return command (Cmd 01) at any point, then the module ends and
  returns to the menu with nothing selected.

### US-002 | Browse Subject Master Records

**As a** Music School Administration user,
**I want to** see subject records -- number, short name, description, total duration
and per-session duration --
**so that** I can review subject master data.

**Priority:** P0 -- Must Have | **Confidence:** Medium (staged-source caveat)

#### Acceptance Criteria

- Given the module is designed to list subjects, then each list line carries the
  subject number, the subject short name, the description, the total duration in hours
  (2 decimal places), and the duration per subject session (2 decimal places), with up
  to 10 lines per page.
- Given the design offers two search keys -- subject short name and subject number --
  then the active key's "Start at" field is the editable one, the other start-at field
  is protected and blanked, and the "Now Searching on.." header shows the active key's
  description.
- Given a caller passes a non-zero subject number, then the enquiry opens pre-focused
  on the subject number key with that value in the start-at field.
- Given the staged source, then the interactive handlers (Change, Roll, Cmd 04, Cmd 05)
  and the key-indicator loop are disabled; under a strict reading the list is never
  positioned and the subfile area is not displayed, so the screen shows the header
  only and ends only via Cmd 01. Whether the live compiled program includes or
  excludes those lines is Unable to determine from source code.

### US-003 | Be Launched By A Maintenance Program To Select A Subject

**As a** developer of a maintenance program that needs a subject,
**I want to** call SGM593 with a maintenance flag (and optionally a subject number to
pre-focus the list),
**so that** the user can mark a subject with X and I receive the subject number and
short name back.

**Priority:** P2 -- Could Have | **Confidence:** Medium

#### Acceptance Criteria

- Given a calling program uses a non-enquiry flag, when SGM593 runs, then the select
  column is editable, the "'X' = Select" hint is shown, and the session keeps
  redisplaying after each Enter (maintenance mode).
- Given the user marks one list line with X and presses Enter in maintenance mode,
  then the design copies that line's subject number and short name into the program's
  two return parameters and ends.
- Given the staged source, then the copies into the return parameters sit in the
  disabled selection block, so under a strict reading a caller cannot receive a subject
  back. Whether the live compiled program honours the selection is Unable to determine
  from source code.
- Given a subject number was passed, then the start-at field reflects it at start-up;
  no short-name input parameter exists (the short name is output-only).

---

## 9A. Embedded ERD (Business View)

> **Module:** Subject Master Enquiry (SGM593CL / SGM593)
> **Physical Files:** SGMSUB (definition not staged); view SGMSUBL1 (definition not
> staged); MENUCTL (definition not staged)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Subject Master | SGMSUB | Subject number (as used by SETLL in SGM593) | The listed data: one line per subject record |
| Subject Short-Name View | SGMSUBL1 (logical over SGMSUB) | Subject short name (as used by SETLL in SGM593) | List positioning for the short-name search key |
| Menu Control | MENUCTL | Menu control key (as used by CHAIN in SGM593) | Menu title and screen control line |

### 9A.2 Entity Definitions

#### 9A.2.1 Subject Master (SGMSUB)

**Purpose:** The master record for each subject. SGM593 positions this file on the
subject number (search key 2) and reads it sequentially to build the list lines.
Declared with update authority (UC) although no update exists in the staged source.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Subject number | SGSNUM | Numeric (6,0) | Identity; returned to a maintenance caller in the design; zero-filled on the list |
| Subject short name | SGSSNM | Character (8) | Shown on the list; returned to a maintenance caller in the design |
| Subject description | SGSDSC | Character (35) | Shown on the list line (copied into the screen field WGSDSC) |
| Total duration (hours) | SGSTOT | Numeric (7,2) | Shown on the list line |
| Duration per subject session | SGSSES | Numeric (5,2) | Shown on the list line |

#### 9A.2.2 Subject Short-Name View (SGMSUBL1)

**Purpose:** Logical view of SGMSUB keyed by the subject short name (search key 1).
SGM593 declares a renamed copy of the subject record over this view (KRENAME SSUBL1) so
the same record variable serves both access paths.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| (view fields) | Same as SGMSUB | -- | See Subject Master above |

#### 9A.2.3 Menu Control (MENUCTL)

**Purpose:** Shared menu/session control record; the menu title and the screen control
line are used.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Menu title | CTLCTR | Character | Printed in the top header line (SCRN1 and SCRN4) |
| Screen control line | CTLSCR | Character | Printed on the command line (SCRN3 and SCRN4) |

### 9A.3 Relationship Descriptions

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Subject Short-Name View | Subject Master | SGMSUBL1 over SGMSUB | One-to-one (same records, different key) | Confirmed as a logical file | The view re-keys the subject master on the short name so the list can be positioned on either search key; a KRENAME copy of the record is declared over it. |
| R-002 | Menu Control | (none) | MENUCTL | Independent | Confirmed | Read once at start-up for the header title and command-line text. |

### 9A.4 Key Design Notes

- View-per-search-key pattern: two access paths (master keyed on subject number,
  logical view keyed on short name) with a KRENAME alias so one record variable serves
  both.
- Key indicators gate all file access: both SETLL statements and the entire page-load
  loop are guarded by the search-key indicators, which are initialised off and whose
  only setter is disabled in the staged source.
- Update authority without updates: both subject files are declared UC although the
  program never updates.
- Read-only module; no write/update/delete.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SUBJECT_MASTER {
        numeric SubjectNumber "identity of the subject, search key 2"
        string SubjectShortName "search key 1 via the short-name view"
        string SubjectDescription "free text description on the list line"
        numeric TotalDurationHrs "total duration in hours, 2 decimals"
        numeric DurationPerSession "duration per subject session, 2 decimals"
    }
    MENU_CONTROL {
        string MenuTitle "menu name printed in the screen header"
        string ScreenControlLine "bottom command line text"
    }
```

> **Rendering note:** the short-name view (SGMSUBL1) is a logical file over the subject
> master -- the same data re-keyed on the short name -- so it is not drawn as a
> separate entity; it is listed in the overview and definition sections. The Menu
> Control entity has no relationship to the subject data.

---

## 10. Validation Rules

No validation logic is active in the staged source. The design gives each start-at
field protection and field-error handling tied to the active key (only the active
key's field is editable; the other is protected and blanked), and the select column
accepts X only. Numeric start-at and line fields carry zero-filled or 3-format editing
in the display definition.

---

## 11. Business Objects

| Object | Type | Notes |
|---|---|---|
| Search key counter (TOG) | Session state | 0-1, maps to the two search keys; fixed in current behaviour because the indicator loop is disabled |
| Subject list line | Runtime (subfile record) | KEEP subfile, 10 lines per page |
| Returned subject | PLIST output | Subject number (6,0) + short name (8); design-only (selection disabled) |

---

## 12. Database Analysis

### 12.1 SGMSUB / SGMSUBL1 / MENUCTL

Field-level analysis is in Section 9A.2. No file definition is staged; the
descriptions derive from SGM593's file specs, SETLL/READ usage, and the display fields
it feeds.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SUBJECT_MASTER {
        numeric SubjectNumber "identity of the subject, search key 2"
        string SubjectShortName "search key 1 via the short-name view"
    }
```

---

## 13. Data Flow

1. Caller parameters (subject number, mode flag) flow in; a non-zero subject number may
   pre-fill the start-at field and preset the number key.
2. Design-only: the active key's field value would flow into SETLL on the matching
   file; records would flow into subfile lines (identity + description + duration
   fields).
3. Design-only: an X-marked line (maintenance mode) would flow the subject number +
   short name into the PLIST outputs.
4. MENUCTL title and DATE10 date flow into the header only.

---

## 14. User Interface Analysis

### 14.1 Screen 1 -- Subject List (SCRN1 + SCRN2)

- Header: menu title, "Subject Master Search", date, "Now Searching on.." key
  description.
- "Start at" search fields (only the active key's field is unprotected): Subject Short
  Name, Subject Number.
- Subfile columns: select flag X, subject number, subject short name, description,
  total duration hours, duration per subject session.
- Designed commands (currently disabled except Cmd 01): Change key (new search), Roll
  key (page), Cmd 04 (key picker), Cmd 05 (toggle), X (select).

### 14.2 Screen 4 -- Key Picker (SCRN4, design, unreachable)

- Two rows, each with an X mark and a 30-character key description (the KEY01/KEY02
  array holds the two search key descriptions: "Subject Short Name", "Subject Number").

---

## 15. Reports

None. No printer file or print processing exists in the staged source (the display
file carries a PRINT keyword but no print file is referenced by the program).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Called By | Purpose | Availability |
|---|---|---|---|
| SGM593 | SGM593CL | The enquiry itself (outputs: subject number, short name -- design only) | Available (staged, this module) |
| DATE10 | SGM593 | Screen date with century | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Used By | Formats |
|---|---|---|
| SGM593FM | SGM593 | SCRN1 (controller), SCRN2 (subfile), SCRN3 (commands), SCRN4 (key picker) |

---

## 17. Error Handling

No user-defined messages. Indicator 99 from the MENUCTL chain is not acted on. SETLL
misses reposition to file start (silent; no error indicator specified). IBM i system
messages surface directly to the user.

---

## 18. Security

No authorisation: SGM593CL has no SGM580 call or RTVUSRPRF; SGM593 performs no user
check. The module is read-only, so the residual risk is information visibility only.
Access is enforced by the calling menu and IBM i object authority.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SGM593CL]
    CLP --> PGM[SGM593]
    PGM --> DATE10[DATE10 - screen date]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SGM593CL | Controller |
| 1 | SGM593 | Main enquiry |
| 2 | DATE10 | Shared date utility |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SGM593CL] --> PGM[SGM593]
    PGM --> FM[(SGM593FM)]
    PGM --> MENUCTL[(MENUCTL)]
    PGM --> SSUB[(SGMSUB)]
    PGM --> SSUBL1[(SGMSUBL1)]
    PGM --> D10[DATE10]
```

---

## 21. Logical Architecture

Presentation: SGM593FM (list controller + subfile + command line + key picker).
Control: GOTO-based screen loop with a toggle-key search design inside SGM593. Data:
two subject access paths for listing, MENUCTL for the title. No shared business layer
is visible; the module is a self-contained subfile lookup.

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

Moderate: 273 lines of OPM RPG with five subroutines (NEWOPT, LDSFLE, TOGGLE, SETSRC,
KEYS), two search keys, four screen formats, and a large volume of commented-out code.
A substantial share of the calculation spec is disabled.

### 23.2 Notable Patterns

- Toggle-key search design: one counter, two indicators (41-42), per-key SETLL/READ
  branches, and a key-description display via a 30-character KEY array.
- KRENAME over SGMSUBL1 so the SGMSUB record variable serves both physical access
  paths.
- Mode-parameter caller detection (flag 'I' = enquiry, other = maintenance) per the
  25/10/13 change.
- Update authority (UC) declared on both subject files although no update exists.

### 23.3 Missing Documentation

- No file definitions staged (SGMSUB, SGMSUBL1, MENUCTL); key composition beyond
  usage is Unable to determine from source code.
- The screen help text (SCRN3) advertises search-key commands and the X-select that
  are disabled in the current source (see 23.4).
- The program header documents the keys with the course-unit field names
  (SGUSNM/SGUNUM) rather than the subject fields actually used (SGSSNM/SGSNUM) -- a
  copy from an earlier program.

### 23.4 Commented-out / removed code

Substantial -- documented per project rules (disabled-code marker: a `-` or `|`
character in the sequence-number area of the line):

- Lines 94-97: Cmd 04 (key picker) handler -- disabled.
- Lines 100-104: Cmd 05 (toggle) handler -- disabled.
- Lines 108-111: Change key 02 (new search field) handler -- disabled.
- Lines 114-117: Roll-up key 03 (next page) handler -- disabled.
- Lines 126-136: the entire selection scan (DOWEQ loop, X test, the parameter copies,
  the end branch, the line re-read) -- disabled. The single active line 130 (the 'M'
  flag test, 25103C change tag) is an orphan inside this disabled block (see BR-007).
- Lines 208-210: TOGGLE range guard (wrap the counter back) -- disabled.
- Lines 213-220: the TOGGLE indicator loop (turn the active key's indicator on) --
  disabled. This is the only setter of the search-key indicators, so in the current
  staged source the list is never loaded (see BR-006).
- Lines 256-264: the KEYS subroutine selection loop (pick a key from the picker) --
  disabled.

None of the disabled blocks are recoverable from anything but this staged source; they
must be either re-enabled or deleted at migration, together with a decision on the
SCRN3 help text and the orphan line 130.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| SGMSUB | Physical (subject master) | SETLL, READ (design; gated by disabled key indicators) | Not found (definition not staged; usage confirmed) |
| SGMSUBL1 | Logical (subject short name key) | SETLL, READ (design; gated by disabled key indicators) | Not found (definition not staged; usage confirmed) |
| MENUCTL | Physical (menu control) | OPEN, CHAIN, CLOSE | Not found (definition not staged; shared utility file) |
| SGM593FM | Display file | WORKSTN | Available (staged, this module) |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM593 | Available (staged, this module) |
| SGM593CL | Available (staged, this module) |
| DATE10 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SGM593FM | Available (staged, this module) |

### A.4 Printer Files

None.

### A.5 Summary

3 module files staged (CLP, RPG, DSPF). 1 external program referenced (DATE10,
Available). 3 database files referenced (all definitions Not found in staging).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM593CL.CLP | 20 | 01_SOURCE_FILE\SGM593CL_Subject_Master_Enquiry\ |
| SGM593.RPG | 273 | 01_SOURCE_FILE\SGM593CL_Subject_Master_Enquiry\ |
| SGM593FM.DSPF | 148 | 01_SOURCE_FILE\SGM593CL_Subject_Master_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S501_S600_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### SGM593CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM593 | Run the subject master enquiry (subject number 0, blank short name, flag 'I') | 01_SOURCE_FILE\SGM593CL_Subject_Master_Enquiry\SGM593.RPG |

### SGM593.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Screen date with century | CTLSRC (shared utility; confirmed available per batch rules) |

---

*End of SGM593 Functional Specification -- Business View v2.0*
*Built from staged source: SGM593CL.CLP, SGM593.RPG, SGM593FM.DSPF.*

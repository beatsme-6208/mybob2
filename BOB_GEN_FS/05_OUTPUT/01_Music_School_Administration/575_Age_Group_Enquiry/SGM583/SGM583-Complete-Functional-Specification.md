# SGM583 -- Age Group Enquiry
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

The Age Group Enquiry module (S575) is an age group master lookup. The controller
SGM583CL calls SGM583 with a single 3-position numeric parameter fixed at 999 (a
sentinel added by the 12/06/12 change "Add call by CLP, only enquiry"). The program
positions the age group master (SGMAGE) on the passed value, pages 15 lines at a time
onto a subfile, and -- in the design for maintenance-program callers -- returns the
code of the line the user marks with X.

**Critical finding:** the 12/06/12 change is only partially present in the staged
source. The "if the parameter is 999" test and the indicator switch it drives are
marked disabled (the disabled-code marker of this source family: a `-` or `|`
character in the sequence-number area of the line), while the rest of the change
(the copy of the passed value into the start-code field, the selection condition, and
the line re-write) remains active. Two practical consequences follow under a strict
reading of the staged source:

1. The sentinel 999 always becomes the list start code. Since no age group code
   reaches 999, the SETLL misses silently (it carries no error indicator, and a
   failed SETLL positions the file at the end of the file per documented IBM i
   behaviour), so the initial page is empty and the subfile area is not displayed.
   The user must type a real age group code and press Change to load the list.
2. The selection condition still checks the (never-set) menu-call indicator, so it is
   always satisfied: an X mark returns a code even from the menu path, contrary to
   the documented "only enquiry" intent.

Unlike the sibling enquiry modules in this batch, the re-search (Change) and paging
(Roll) handlers are ACTIVE in this module, so browsing works as designed once a list
has been loaded. Whether the live compiled program matches the staged source is
Unable to determine from source code. The disabled logic is fully documented in this
specification (Sections 3, 8, 23.4) so it can be restored or deliberately dropped
during migration.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SGM583CL.CLP | 01_SOURCE_FILE\SGM583CL_Age_Group_Enquiry\ | Controller (9 lines, no auth, no header comment) |
| SGM583.RPG | 01_SOURCE_FILE\SGM583CL_Age_Group_Enquiry\ | OPM RPG main program (144 lines) |
| SGM583FM.DSPF | 01_SOURCE_FILE\SGM583CL_Age_Group_Enquiry\ | Workstation display file (81 lines) |
| DATE10 | CTLSRC (shared utility) | Screen date with century |

### 1.2 Scope

In scope: the controller call, the full SGM583 design (active and disabled logic),
all file access, and the display file layouts. Out of scope: the contents of the
referenced physical file definitions (none staged).

---

## 2. Program Overview

### 2.1 SGM583CL (Controller, CLP)

- 9 lines total, and it carries no program-name or description header comment at all
  (unlike the other controllers in this batch).
- Declares a single numeric variable &INCDE (DEC(3)) with a fixed value of 999.
- Single statement: CALL PGM(SGM583) PARM(&INCDE).
- No authorisation (no SGM580, no RTVUSRPRF), no message handling.

### 2.2 SGM583 (RPG)

- OPM fixed-format, created 24/10/2000 (Tee Chong Hong) as "AGE GROUP TABLE". Change
  history: 12/06/12 TAYLH "Add call by CLP, only enquiry".
- PLIST: single parameter INCDEX (3,0) -- in the design, the list start code from a
  maintenance-program caller, or the 999 sentinel from the menu controller.
- Subroutines: NEWOPT (clear the subfile, re-position the file, load one page) and
  LDSFLE (load one page of up to 15 lines).
- Files: SGM583FM (workstation, KINFDS INFDS, the subfile SCRN2 keyed on a relative
  record number RRN), MENUCTL (UC), SGMAGE (K).
- Indicator usage: 11 = menu-call selection block (12/06/12 change; only ever
  cleared in the staged source), 50/51/55 = subfile clear / line-loaded /
  end-of-file, 99 = subfile re-read error, KA = Cmd 01, 02 = Change, 03 = Roll.

### 2.3 SGM583FM (Display File)

- SCRN2 (SFL, KEEP): select flag (CHECK(ER) field error), age group code (zero-
  filled), description (40), short name (8), minimum age (3-format, 2 decimals),
  maximum age (3-format, 2 decimals).
- SCRN1 (SFLCTL of SCRN2, SFLSIZ 16, SFLPAG 15, KEEP, BLINK, OVERLAY, CF01, Change
  02, Rollup 03 gated on the end-of-file indicator): header with menu title, "Search
  Age Group Code -", date (SCDATE) and time, "Start at Age Group Code.:" input field
  (INCDE), the subfile column headings, and the subfile area (SFLDSP gated on the
  line-loaded indicator, SFLDSPCTL on the subfile-clear indicator, SFLCLR on the
  subfile-clear indicator, SFLRCDNBR restored from SFSTRT).
- SCRN3 (KEEP): command line with the shared control line text, "Cmd 01 = End",
  "Select with an X", "Roll Keys to Page".

---

## 3. Functional Specification

### 3.1 Start-up (active code)

1. The selection-block indicator 11 is cleared (line 27, 12/06/12 change tag).
2. In the design, a test "if the parameter is 999" would switch indicator 11 on and
   skip the copy that follows; in the staged source both lines of that branch are
   marked disabled, so the ELSE branch always runs: the passed value (for the menu
   path, the sentinel 999) is copied into the "Start at Age Group Code" field
   (line 31).
3. The parameter is blanked, and the page size is set to 15.
4. MENUCTL is opened, chained (error 99 not acted on), and closed; the menu title is
   shown in the header. DATE10 is called for the header date.
5. NEWOPT runs (Section 3.2 step 1).
6. Control falls into the START screen loop (Section 3.2).

### 3.2 Screen loop (active code)

1. NEWOPT: the age group file is positioned with SETLL on the start-code field (no
   error indicator in the staged source). A subfile-clear sequence runs (indicator 50
   is switched on, the controller is written so the display file's SFLCLR executes,
   then indicators 50/51/55 are cleared). LDSFLE is invoked.
2. LDSFLE: for up to 15 iterations the file is read sequentially; each successful
   read writes one subfile line (the select flag is blanked, the record counters are
   advanced, and the line-loaded indicator 51 is set on the first line). On a read
   failure the end-of-file indicator 55 is set and no line is written; the remaining
   iterations then do nothing. After the loop, the subfile start record number and
   the saved position for the next page are stored.
3. The command line (SCRN3) is written and SCRN1 is displayed. Cmd 01 (KA) ends the
   program (END tag: SETON LR, RETRN; the return parameter holds whatever was last
   copied -- its initial value if nothing was selected).
4. The subfile record position is captured from SFLLOC.
5. Change (02): NEWOPT re-runs (re-position on the typed start code, reload the
   first page) and the loop restarts.
6. Roll (03): LDSFLE loads the next page and the loop restarts. The display file
   deactivates the Roll key when the end-of-file indicator 55 is on.
7. If the subfile is empty (indicator 51 off), Enter returns to the top and the
   screen re-displays.
8. Otherwise the subfile is re-read from the current cursor (Section 3.3), and if no
   selection was made control returns to the top.

### 3.3 Selection processing (active code, with one disabled line)

- The subfile is re-read from the current cursor; each line's select flag is tested.
- A line marked X (and, per the 12/06/12 condition, only when indicator 11 is off --
  which in the staged source is always true, see BR-002) copies the line's age group
  code into the return parameter INCDEX and ends immediately (GOTO END), so the
  caller receives the selected code.
- Any other mark: in the design the mark is cleared and the line is re-written; in
  the staged source the clear (line 87) is marked disabled while the re-write (line
  88) remains active, so the mark would persist on the line across re-reads (see
  BR-006).

### 3.4 The 12/06/12 "only enquiry" change (partially disabled)

The change added the menu controller call and was intended to make menu calls
browse-only. Its staged state:

- Disabled: the "if the parameter is 999" test and the indicator 11 switch it drives
  (lines 28-29).
- Active: the else-copy of the passed value into the start-code field (line 31), the
  selection condition that requires indicator 11 to be off (line 83), the line
  re-write (line 88), and the change tags on those lines.
- Consequence (strict reading): indicator 11 is only ever cleared, so the selection
  condition is always satisfied, and the sentinel 999 always becomes the start code.
  See BR-002 and BR-003.

---

## 4. Logical Application Structure

```
Menu
  -> SGM583CL (controller, sentinel 999)
       -> SGM583
            -> DATE10                 (screen date)
            -> MENUCTL                (menu title)
            -> SGMAGE                 (age group master: SETLL/READ)
            -> SGM583FM               (SCRN1/2 list, SCRN3 commands)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu runs SGM583CL; SGM583 starts with the sentinel 999.
2. Menu title (MENUCTL) and date (DATE10) are fetched; the sentinel is copied into
   the start-code field (the "if 999" branch is disabled in the staged source).
3. The age group file is positioned on the sentinel; the positioning misses silently
   (failed SETLL = file at end of file per documented IBM i behaviour), so no lines
   are loaded and the subfile area is not displayed.
4. The screen displays with the start-code field holding 999. The user types a real
   age group code and presses Change to load the list from that code.
5. The user pages with the Roll key (deactivated at end of file), re-searches with
   Change, marks a line with X to return its code (in the staged source, from any
   call path), and ends with Cmd 01.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Age Group Enquiry] --> B[SGM583CL calls SGM583 with sentinel code 999]
    B --> C[Read menu control file, fetch screen date via DATE10]
    C --> D[Copy the passed value into the start code field - the if-999 branch is disabled in the staged source]
    D --> E[Position the age group file on the start code - sentinel 999 misses, file left at end, initial page empty]
    E --> F[Load a page of up to 15 age group lines - none loaded on the menu path - and display the screen]
    F --> G{User action}
    G -->|Cmd 01| H[End - nothing returned]
    G -->|Type a start code and press Change| I[Re-position on the typed code, clear the subfile, reload the first page]
    I --> F
    G -->|Roll key, before end of file| J[Load the next 15 lines and redisplay]
    J --> F
    G -->|Enter with X on one line| K[Return that line's age group code to the caller and end]
    G -->|Enter with no lines or other marks| F
```

---

## 6. Decision Logic

| Decision | Condition (business terms) | Outcome |
|---|---|---|
| Caller mode (design) | Parameter is the 999 sentinel | Selection blocked, sentinel not used as start code -- DISABLED in the staged source |
| Caller mode (staged) | Any value, including the sentinel | Value copied into the start-code field; selection condition always satisfied |
| List position | Start-code value | SETLL positions at the first age group code at or above it; a miss (including the sentinel) leaves the file at the end and the page comes up empty |
| Subfile display | Line-loaded indicator on | Subfile area shown; with no lines loaded the subfile area is not displayed |
| Re-search | Change key (02) | Subfile cleared, file re-positioned on the typed code, first page reloaded |
| Paging | Roll key (03), end-of-file indicator off | Next page loaded; the Roll key is deactivated by the display file at end of file |
| Selection | Line marked X (and, per the 12/06/12 condition, the menu-call indicator off -- always true in the staged source) | Line's code copied to the return parameter, program ends |
| Invalid mark | Line marked with anything other than X | Design: mark cleared and line re-written; staged source: the clear is disabled, the re-write is active, so the mark persists |
| Empty subfile | Line-loaded indicator off | Enter re-displays the screen (no selection processing) |
| End | Cmd 01 | SETON LR, RETRN; the return parameter holds its last value |

---

## 7. State Transitions

No business state transitions occur. Session state only: the list position (start
code, current page, subfile record number), and transient select flags. The module
is read-only.

---

## 8. Business Rules

### BR-001: No Controller-Level Authorisation Check

**Rule:** The controller SGM583CL declares a single numeric variable (3 positions,
fixed value 999) and immediately calls SGM583 passing it. It contains no SGM580 School
User check, no user-profile retrieval, and no access-level logic. The controller also
carries no program-name header comment at all. Access control therefore relies
entirely on the calling menu and on IBM i object authority.

Source: SGM583CL.CLP lines 1-9 (entire program: PGM, DCL &INCDE DEC(3) VALUE(999),
CALL PGM(SGM583) PARM(&INCDE), ENDPGM).

### BR-002: Two Call Modes By A Code Sentinel; The Selection Block Is Inactive In The Staged Source

**Rule:** The single parameter selects the caller: the sentinel 999 (always what the
menu controller passes) marks the menu enquiry call, and any other value is an age
group start code passed by a maintenance-program caller. The 12/06/12 design blocks
selection for the menu call: a test "if the parameter is 999" switches on an internal
selection-block indicator, and the selection acceptance condition then requires that
indicator to be off. In the staged source, however, the "if 999" test and the
indicator switch it drives are marked disabled, while the selection condition (which
still checks the indicator) remains active. Since the indicator is only ever cleared,
a strict reading of the staged source means the selection condition is always
satisfied and an X mark returns a code even from the menu path -- contrary to the
documented "only enquiry" intent. Whether the live compiled program enforces the
enquiry-only restriction is Unable to determine from source code.

Source: SGM583.RPG lines 27-32 (clear the indicator -- active; the "if 999" test and
the indicator switch -- disabled; the else-copy and end-if -- active); line 83 (the
selection condition still requires the indicator to be off); SGM583CL.CLP line 4
(sentinel 999).

### BR-003: The Passed Value Always Becomes The List Start Code

**Rule:** The value passed by the caller is copied into the "Start at Age Group Code"
field and the age group file is positioned on it. Because the "if 999" branch is
disabled in the staged source, this copy runs for every caller, including the menu:
the sentinel 999 is used as a start code, and -- since no age group code reaches 999
-- the positioning misses silently (the SETLL carries no error indicator, and a
failed SETLL positions the file at the end of the file per documented IBM i
behaviour), so the initial page comes up empty and the subfile area is not displayed.
The user can then type a real age group code and press Change to load the list from
there. In the designed (pre-disabled) behaviour the sentinel branch would have left
the start code at its initial value (zero), so the menu list would start at the
first age group.

Source: SGM583.RPG line 31 (the copy -- active, in the else branch), line 109
(SETLL on the start code, no error indicator), NEWOPT lines 105-117; SGM583FM.DSPF
line 68 (the start-code input field) and line 34 (subfile display gated on the
line-loaded indicator).

### BR-004: The List Page Holds 15 Age Group Lines

**Rule:** Each page load writes up to 15 age group records to the subfile; the display
subfile physically accommodates 16 lines with a page size of 15. Each line shows the
age group code (3 positions, zero-filled), the description (40 characters), the short
name (8 characters), the minimum age (2 decimal places) and the maximum age (2 decimal
places). The select column carries the display file's field-error check
(CHECK(ER)); the program logic acts only on the X mark.

Source: SGM583.RPG line 35 (page size = 15), LDSFLE lines 121-143; SGM583FM.DSPF
lines 14-21 (the line fields, CHECK(ER) on the select column) and lines 26-27
(SFLSIZ 16, SFLPAG 15).

### BR-005: Re-Search (Change) And Paging (Roll) Are Active

**Rule:** Unlike the sibling course/subject enquiry modules in this batch, this module
keeps its interactive handlers enabled: pressing Change (02) after typing a start code
re-positions the age group file on the typed code and reloads the first page; pressing
the Roll key (03) loads the next 15 lines in sequence. The Roll key is deactivated by
the display file when the end of the age group file has been reached. The subfile area
itself is displayed only when at least one line has been loaded (the display file
gates the subfile display on the line-loaded indicator), so an empty list shows no
subfile area at all. When the subfile is empty, Enter simply re-displays the screen.

Source: SGM583.RPG lines 57-60 (Change handler -- active), lines 65-68 (Roll handler
-- active), line 73 (empty subfile re-display), line 132 (the line-loaded indicator
is set on the first line written); SGM583FM.DSPF line 29 (Roll key gated on the
end-of-file indicator) and line 34 (subfile display gated on the line-loaded
indicator).

### BR-006: Selecting A Line Returns The Age Group Code To The Caller

**Rule:** In the design, a maintenance-program caller lists from a given code, the
user marks one line with X and presses Enter, and the program copies that line's age
group code into the return parameter and ends immediately, so the caller receives the
selected code. Any other character on a line is (in the design) cleared and the line
re-written. In the staged source the clear of the non-X mark is marked disabled while
the line re-write remains active, so a non-X mark would persist on the line across
re-reads (a quirk to note at migration). Per BR-002, whether a menu (sentinel) call
can actually trigger the selection is Unable to determine from source code.

Source: SGM583.RPG lines 82-89 (X test and indicator condition -- active; copy the
code and end -- active; clear the mark -- disabled; update the line -- active),
line 25 (the return parameter).

### BR-007: Screen Date Comes From The Shared DATE10 Utility

**Rule:** The date shown in the screen header is the system date with century, fetched
from the shared utility program DATE10 at start-up.

Source: SGM583.RPG lines 42-43 (CALL DATE10, parameter SCDATE); SGM583FM.DSPF line 61
(SCDATE output field).

### BR-008: The Menu Title Is Read From The Menu Control File

**Rule:** At start-up the program opens, chains (error 99 not acted on), and closes
the shared menu control file MENUCTL; the stored menu title is displayed in the top
line and the shared screen control line is shown on the command line.

Source: SGM583.RPG lines 37-39; SGM583FM.DSPF lines 40 and 74 (CTLCTR / CTLSCR
REFFLD from MENUCTL).

---

## 9. User Stories

### US-001 | Launch the Age Group Enquiry

**As a** Music School Administration user,
**I want to** open the Age Group Enquiry from the menu,
**so that** I can look up age group master records.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am at the Music School Administration menu, when I select Age Group
  Enquiry, then the controller SGM583CL runs and calls SGM583 with the sentinel code
  999.
- Given SGM583 starts, then the menu title is read from the shared menu control file
  and shown in the header, and the screen date is the system date with century from
  the DATE10 utility.
- Given the controller and program themselves, no School User (SGM580) or access-level
  check is performed; access depends on the menu and IBM i object authority only.
- Given the sentinel 999 is always used as the list start code in the staged source,
  then the age group file is positioned past the last age group code (the positioning
  misses silently) and the first screen shows no list lines; I must type a real age
  group code and press Change to load the list from that code.
- Given I press the Return command (Cmd 01) at any point, then the module ends and
  returns to the menu with nothing selected.

### US-002 | Browse, Page And Re-Search Age Group Records

**As a** Music School Administration user,
**I want to** see age group records -- code, description, short name, minimum and
maximum age -- and move through them in pages,
**so that** I can review age group master data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an age group code in the "Start at Age Group Code" field and press
  Change, then the list loads from that code with up to 15 lines per page; each line
  carries the age group code (zero-filled), the description (40 characters), the short
  name (8 characters), the minimum age (2 decimal places) and the maximum age (2
  decimal places).
- Given the list has loaded, then the subfile area is displayed (the display file
  shows the subfile only when at least one line has been loaded); when no lines are
  loaded, the subfile area is not shown.
- Given the list has loaded and more age groups remain, when I press the Roll key,
  then the next 15 lines are loaded and the screen re-displays; the Roll key is
  deactivated by the display file once the end of the age group file has been reached.
- Given the list is empty, when I press Enter, then the screen simply re-displays
  (no selection processing runs).
- Given the staged source, then unlike the sibling enquiry modules in this batch the
  re-search (Change) and paging (Roll) handlers are active, so browsing works as
  described above.

### US-003 | Select An Age Group And Have Its Code Returned

**As a** developer of a maintenance program that needs an age group,
**I want to** call SGM583 with a start code so the user can list age groups from
there,
**so that** the user can mark one with X and I receive the age group code back.

**Priority:** P2 -- Could Have | **Confidence:** Medium (the 2012 menu-call change is
only partially present in the staged source)

#### Acceptance Criteria

- Given a calling program passes an age group start code (any value other than the
  999 sentinel), when SGM583 runs, then the list opens at that code and the command
  line invites the user to select with an X.
- Given the user marks one list line with X and presses Enter, then the program
  copies that line's age group code into the return parameter and ends immediately,
  so the caller receives the selected code.
- Given the user types any other character on a line and presses Enter, then the
  design clears the mark and re-writes the line; in the staged source the clear is
  marked disabled while the re-write remains active, so the mark would persist on the
  line across re-reads (a quirk to note at migration).
- Given the staged source, then the 2012 "only enquiry" guard for menu calls (the
  "if 999" test and its indicator switch) is marked disabled while the selection
  condition still checks that (never-set) indicator; under a strict reading a menu
  call can also return a selected code, contrary to the documented intent. Whether
  the live compiled program enforces the enquiry-only restriction is Unable to
  determine from source code.

---

## 9A. Embedded ERD (Business View)

> **Module:** Age Group Enquiry (SGM583CL / SGM583)
> **Physical Files:** SGMAGE (definition not staged); MENUCTL (definition not staged)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Age Group Master | SGMAGE | Age group code (as used by SETLL in SGM583) | The listed data: one line per age group record |
| Menu Control | MENUCTL | Menu control key (as used by CHAIN in SGM583) | Menu title and screen control line |

### 9A.2 Entity Definitions

#### 9A.2.1 Age Group Master (SGMAGE)

**Purpose:** The master record for each age group. SGM583 positions this file on the
age group code (the "Start at Age Group Code" value) and reads it sequentially in
pages of 15 to build the list lines. The selected line's code is copied into the
program's return parameter when the user marks the line with X.

> **Gap:** the SGMAGE DDS is not staged. The fields below are the ones the program
> reads; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Age group code | SMAGCD | Numeric (3,0) | Identity; list start key; returned to the caller when a line is selected; zero-filled on the list |
| Age group description | SMADSC | Character (40) | Shown on the list line |
| Age group short name | SMASNM | Character (8) | Shown on the list line |
| Minimum age | SMAMIN | Numeric (5,2) | Lower age limit; shown on the list line |
| Maximum age | SMAMAX | Numeric (5,2) | Upper age limit; shown on the list line |

#### 9A.2.2 Menu Control (MENUCTL)

**Purpose:** Shared menu/session control record; the menu title and the screen control
line are used.

> **Gap:** the MENUCTL DDS is not staged; only the title and control-line field usage
> is confirmable.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Menu title | CTLCTR | Character | Printed in the top header line (SCRN1) |
| Screen control line | CTLSCR | Character | Printed on the command line (SCRN3) |

### 9A.3 Relationship Descriptions

All relationships are application-enforced only; no database-level constraints are
provable from the staged sources.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Age Group Master | (none) | SGMAGE | Independent | Confirmed | Single-file module: the age group master is the only data the list reads. |
| R-002 | Menu Control | (none) | MENUCTL | Independent | Confirmed | Read once at start-up for the header title and command-line text. |

### 9A.4 Key Design Notes

- Single access path: unlike the sibling search modules (which pair a master with a
  per-key logical view), SGM583 has one access path: SETLL on the age group code plus
  sequential READ.
- Caller-driven start position: the single parameter is the list start code; the menu
  controller passes the 999 sentinel, which (in the staged source) always becomes the
  start code and positions past the last age group code, so the initial page is empty.
- Subfile position bookkeeping: the program keeps relative-record-number counters
  (RRN, SAVRRN, SFSTRT) to restore the subfile record number across page loads; one
  pair of counter-reset lines (110-111) is associated with indicator 50, and the
  staged SETLL carries no error indicator, so whether those resets run is Unable to
  determine from source code.
- Read-only module; no write/update/delete.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    AGE_GROUP_MASTER {
        numeric AgeGroupCode "identity of the age group, list start key"
        string AgeGroupDescription "free text description on the list line"
        string AgeGroupShortName "short name shown on the list line"
        numeric MinimumAge "lower age limit, 2 decimals"
        numeric MaximumAge "upper age limit, 2 decimals"
    }
    MENU_CONTROL {
        string MenuTitle "menu name printed in the screen header"
        string ScreenControlLine "bottom command line text"
    }
```

> **Rendering note:** the Menu Control entity has no relationship to the age group
> data; it is shown for completeness of the module's file usage.

---

## 10. Validation Rules

No field validation logic exists in the staged source. The start-code field is a
3-position numeric input (the value is used as-is for positioning; a non-existent
code misses silently and leaves the file at the end, per documented IBM i SETLL
behaviour). The select column carries the display file's field-error check
(CHECK(ER)); the program logic acts only on the X mark. The age code and min/max age
columns carry zero-filled or 3-format editing.

---

## 11. Business Objects

| Object | Type | Notes |
|---|---|---|
| Start code (INCDE) | Screen field / SETLL key | 3,0; holds the sentinel 999 on the menu path until the user types a real code |
| Age group list line | Runtime (subfile record) | KEEP subfile, 15 lines per page, SFLRCDNBR restored from SFSTRT |
| Record counters (RRN, SAVRRN, SFSTRT) | Session state | Subfile position bookkeeping across page loads |
| Returned age group code | PLIST output | 3,0; copied only by the X-selection lines |

---

## 12. Database Analysis

### 12.1 SGMAGE / MENUCTL

Field-level analysis is in Section 9A.2. No file definition is staged; the
descriptions derive from SGM583's file specs, SETLL/READ usage, and the display fields
it feeds.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    AGE_GROUP_MASTER {
        numeric AgeGroupCode "identity of the age group, list start key"
        string AgeGroupDescription "free text description on the list line"
    }
```

---

## 13. Data Flow

1. The caller parameter (the 999 sentinel from the menu, or a start code from a
   maintenance program) flows into the start-code field at start-up.
2. The start-code field flows into SETLL on SGMAGE; records flow into subfile lines
   (code, description, short name, min age, max age) with the select flag blanked.
3. On X-selection, the line's age group code flows into the PLIST output and the
   program ends.
4. MENUCTL title and DATE10 date flow into the header only; SFLLOC flows into SFSTRT
   for subfile record-number restoration.

---

## 14. User Interface Analysis

### 14.1 Screen 1 -- Age Group List (SCRN1 + SCRN2)

- Header: menu title (shared control file), "Search Age Group Code -", date (with
  century, from DATE10) and time.
- "Start at Age Group Code.:" input field (3 positions), holding the sentinel 999
  until the user types a real code.
- Subfile column headings: X (select), Code, Description, Name, Limit (lower/upper).
- Subfile columns: select flag (X), age group code (zero-filled), description, short
  name, minimum age, maximum age. The subfile area is displayed only when at least
  one line has been loaded.
- Commands: Change (02) -- re-search from the typed start code; Roll (03) -- next
  page, deactivated at end of file; Cmd 01 -- End; "Select with an X" hint.

### 14.2 Screen 3 -- Command Line (SCRN3)

- Shared control-line text from the menu control file, "Cmd 01 = End", "Select with
  an X", "Roll Keys to Page". The "Select with an X" hint is always shown (no
  indicator gate in the display file).

---

## 15. Reports

None. No printer file or print processing exists in the staged source (the display
file carries a PRINT keyword but no print file is referenced by the program).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Called By | Purpose | Availability |
|---|---|---|---|
| SGM583 | SGM583CL | The enquiry itself (output: age group code of the selected line) | Available (staged, this module) |
| DATE10 | SGM583 | Screen date with century | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Used By | Formats |
|---|---|---|
| SGM583FM | SGM583 | SCRN1 (controller), SCRN2 (subfile), SCRN3 (commands) |

---

## 17. Error Handling

No user-defined messages. Indicator 99 from the MENUCTL chain is not acted on (the
title may be blank). The SETLL on the start code has no error indicator: a
non-existent code (including the 999 sentinel) misses silently and leaves the file at
the end of the file (documented IBM i SETLL behaviour), so the page comes up empty.
The subfile re-read's error indicator 99 is not acted on (the re-read simply does not
proceed). The display file defines a field-error check (CHECK(ER)) on the select
column. IBM i system messages surface directly to the user.

---

## 18. Security

No authorisation: SGM583CL has no SGM580 call or RTVUSRPRF; SGM583 performs no user
check. The module is read-only, so the residual risk is information visibility only.
Access is enforced by the calling menu and IBM i object authority.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SGM583CL]
    CLP --> PGM[SGM583]
    PGM --> DATE10[DATE10 - screen date]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SGM583CL | Controller |
| 1 | SGM583 | Main enquiry |
| 2 | DATE10 | Shared date utility |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SGM583CL] --> PGM[SGM583]
    PGM --> FM[(SGM583FM)]
    PGM --> MENUCTL[(MENUCTL)]
    PGM --> SAGE[(SGMAGE)]
    PGM --> D10[DATE10]
```

---

## 21. Logical Architecture

Presentation: SGM583FM (list controller + subfile + command line). Control:
GOTO-based screen loop with two subroutines (NEWOPT, LDSFLE) inside SGM583. Data: a
single master access path (SETLL + sequential READ) for listing, MENUCTL for the
title. No shared business layer is visible; the module is a self-contained subfile
lookup.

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

Low: 144 lines of OPM RPG with two subroutines (NEWOPT, LDSFLE), one search key, and
three screen formats. A small but behaviour-significant volume of code is disabled
(the 12/06/12 change is only partially present).

### 23.2 Notable Patterns

- Sentinel-value caller detection: the 999 sentinel distinguishes the menu call from
  maintenance-program calls (per the 12/06/12 change).
- Subfile-clear indicator idiom: NEWOPT switches on indicator 50, writes the
  controller (so the display file's SFLCLR executes), then clears indicators 50/51/55
  before loading the page.
- Subfile position bookkeeping via relative record numbers (RRN, SAVRRN, SFSTRT) and
  SFLRCDNBR restoration, with the subfile display itself gated on the line-loaded
  indicator (an empty list shows no subfile area at all).
- Roll-key deactivation at end of file via the display file (N55 ROLLUP(03)).

### 23.3 Missing Documentation

- No file definitions staged (SGMAGE, MENUCTL); key composition beyond usage is
  Unable to determine from source code.
- SGM583CL carries no program-name/description header comment at all, unlike the
  other controllers in this batch.
- The display file carries a PRINT keyword although no printer file is used.

### 23.4 Commented-out / removed code

Documented per project rules (disabled-code marker: a `-` or `|` character in the
sequence-number area of the line):

- Lines 28-29: the "if the parameter is 999" test and the indicator 11 switch it
  drives -- disabled (12/06/12 change). This is why the selection condition (line 83)
  is always satisfied and the sentinel always becomes the start code (BR-002, BR-003).
- Line 87: the clear of a non-X select mark (MOVEL *BLANK SEL) -- disabled (12/06/12
  change) while the line re-write (line 88) remains active, so non-X marks persist on
  the line across re-reads (BR-006).
- None of the disabled lines are recoverable from anything but this staged source;
  they must be either re-enabled or deleted at migration, together with a decision on
  the selection condition (line 83) and the "Select with an X" command-line hint.

Additional active-code observations (not disabled, but notable):

- Line 127: a label definition ("READER" via the TAG operation) that no branch in the
  program ever uses -- almost certainly a typing slip for a read operation inside the
  page-load loop; harmless at run time, to be corrected or removed at migration.
- Lines 110-112 (NEWOPT): the two counter-reset lines (RRN, SAVRRN) carry a '50'
  field in the trailing position, and the staged SETLL (line 109) carries no error
  indicator, so if that field is a low-level indicator guard the resets are dead code
  in the staged source; if it is a formatting remnant in the length position they run
  on every NEWOPT. Whether the counters are reset on each re-positioning is Unable to
  determine from source code. The subsequent SETON 50 (line 112) is unconditional and
  serves the subfile-clear idiom described in Section 23.2.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| SGMAGE | Physical (age group master) | SETLL, READ | Not found (definition not staged; usage confirmed) |
| MENUCTL | Physical (menu control) | OPEN, CHAIN, CLOSE | Not found (definition not staged; shared utility file) |
| SGM583FM | Display file | WORKSTN | Available (staged, this module) |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM583 | Available (staged, this module) |
| SGM583CL | Available (staged, this module) |
| DATE10 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SGM583FM | Available (staged, this module) |

### A.4 Printer Files

None.

### A.5 Summary

3 module files staged (CLP, RPG, DSPF). 1 external program referenced (DATE10,
Available). 2 database files referenced (both definitions Not found in staging).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM583CL.CLP | 9 | 01_SOURCE_FILE\SGM583CL_Age_Group_Enquiry\ |
| SGM583.RPG | 144 | 01_SOURCE_FILE\SGM583CL_Age_Group_Enquiry\ |
| SGM583FM.DSPF | 81 | 01_SOURCE_FILE\SGM583CL_Age_Group_Enquiry\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S501_S600_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### SGM583CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM583 | Run the age group enquiry (sentinel code 999) | 01_SOURCE_FILE\SGM583CL_Age_Group_Enquiry\SGM583.RPG |

### SGM583.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Screen date with century | CTLSRC (shared utility; confirmed available per batch rules) |

---

*End of SGM583 Functional Specification -- Business View v2.0*
*Built from staged source: SGM583CL.CLP, SGM583.RPG, SGM583FM.DSPF.*

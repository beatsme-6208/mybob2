# SGM557 -- School Default Printers Setup
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A |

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

## 1. Executive Summary

**School Default Printers Setup** (menu S625) allows an authorised school user to
maintain the records that associate a terminal (default printer) identifier with a
program name. The module is a single-record maintenance screen: the user searches a
Terminal ID (Cmd 02), starts a new record (Cmd 09), jumps to the first or last
record (roll keys), or submits the setup listing for batch printing (Cmd 05).
Entering the screen with an existing record validates that the record exists; a
plain entry never saves.

All record saving is delegated to the companion entry program SGM558 (not staged),
the Terminal ID search to SGM559 (not staged), and the listing to the fixed program
SGM563 submitted through the shared batch print driver SBMPGM (not staged). The
module itself is read-only against the master file SCHTEM and the menu control file
MENUCTL.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SGM557CL.CLP | 31 | Controller: auth (SGM580) and call of the main program |
| SGM557.RPG | 138 | Main program: single record screen loop, validation, paging, print, SGM558 hand-off |
| SGM557FM.DSPF | 67 | Display file: SCRN1 (record screen) |

### 1.2 Scope

In scope: the controller call chain, the record screen and all of its commands,
the validation rules, the first/last record paging, the print submission, and the
hand-off to SGM558/SGM559/SGM563/SBMPGM/DATE10.
Out of scope / not traceable: the internal behaviour of SGM558 (record
entry/save), SGM559 (terminal ID search) and SGM563 (listing report) -- "Unable to
determine from source code." -- and the full layout of the SCHTEM file (DDS not
staged).

## 2. Program Overview

### 2.1 SGM557CL (CLP, controller)

1. Declares its variables (cancel code, internal user number, minimum level 1,
   program name 'SGM557', user profile, plus unused flag/counter/name/command
   variables).
2. Retrieves the signed-in user profile (RTVUSRPRF).
3. Calls SGM580 with the parameter list: user group 'SCH', user profile, minimum
   level 1 (initialised to 1), internal user number (returned), user level
   (returned), program name 'SGM557', cancel code (returned), school number
   (returned), special level (returned).
4. If the returned cancel code is not 'OK', jumps to its end label (END) and ends.
5. Calls SGM557 passing the internal user number as its only parameter.
6. Ends (END: ENDPGM). There is no post-processing, no work-file setup, and no
   cleanup.

### 2.2 SGM557 (RPG, main program)

A fixed-format OPM display program with one screen loop (tag START) and no
subroutines. It:

- receives one parameter (the internal user number from the controller; the PARM
  specification carries a length field of 50 in the source, but only the 5-digit
  internal number is passed and no further parameters are used);
- chains the menu control file MENUCTL on record key 1 (a miss sets an indicator
  that is not checked);
- calls DATE10 to obtain the system date with century (60-second call timeout);
- runs the record screen loop:
  - Cmd 01 (Return): end;
  - Cmd 05 (Print Rpt): call SBMPGM with the fixed program name 'SGM563', re-display;
  - Cmd 02 (Terminal ID search): call SGM559 passing Terminal ID and Program Name;
    if a Terminal ID is returned, check the master (chain) -- found: re-display;
    not found: go to the SGM558 hand-off;
  - Cmd 09 (Add Record): set the add flag to 'A', blank both fields, go to the
    SGM558 hand-off;
  - Cmd 88 (roll up): load the first record; Cmd 89 (roll down): load the last
    record; re-display;
  - plain entry (Enter / Cmd 07): validate Terminal ID not blank (error 01),
    Program Name not blank (error 03), and record existence (error 02); on success
    re-display without saving.
- SGM558 hand-off: call SGM558 with Terminal ID, Program Name, the internal user
  number, and the add flag, then re-display.

### 2.3 SGM557FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | The single record screen: control ID and title, control text, date/time banner, Terminal ID and Program Name input fields, error line, command-key help. Attributes: KEEP (contents preserved on re-display), PRINT keyword (no print output used), ROLLUP(88), ROLLDOWN(89), CF01, CF02, CF05, CF07, CF09. Display size 24 x 80. |

## 3. Functional Specification

### 3.1 Record Screen (SCRN1)

The screen (title "School Default Printers Setup") shows:

- the control ID (from the menu control file) at the top left;
- the control screen text at line 21;
- the system date and the current time at the top right;
- the input fields **Terminal ID** (10 characters) and **Program Name** (8
  characters);
- a red error line (line 19);
- command-key help: Cmd 01 Return, Cmd 02 Terminal ID Srch, Cmd 05 Print Rpt,
  Cmd 07 Accept, Cmd 09 Add Record, and "Roll keys To Page".

Sequence per screen display:

1. The add flag is reset to blank.
2. The screen is displayed (previous contents kept).
3. Any error highlight from the previous round is cleared after the user submits.
4. The entered command (if any) is processed as in sections 3.2 to 3.6.

### 3.2 Terminal ID Search (Cmd 02)

The program calls SGM559, passing the Terminal ID and Program Name fields (filled
by SGM559 on return -- the search itself is "Unable to determine from source
code.").

- If SGM559 leaves the Terminal ID blank, the screen re-displays with no error.
- If a Terminal ID is returned, the program checks the master (SCHTEM) for the
  pair:
  - found: the screen re-displays with the found values for review;
  - not found: the program goes directly to the SGM558 hand-off (create path) with
    the found values and the add flag left blank.

### 3.3 Add Record (Cmd 09)

The program sets the add flag to 'A', blanks the Terminal ID and Program Name
fields, and goes directly to the SGM558 hand-off (bypassing the existence check).
The user completes the new record inside SGM558. When SGM558 returns, the record
screen re-displays.

### 3.4 Record Paging (roll keys)

- Cmd 88 (roll up key): the master is positioned at its start and the first record
  (lowest Terminal ID / Program Name combination) is read into the screen fields.
  A secondary branch handles an empty master by blanking the fields and attempting
  a set-and-read on the blank key; after a failed read the display fields are not
  cleared, so on an empty master previous values may remain on screen.
- Cmd 89 (roll down key): the master is positioned at its end (via a backward read;
  with a fallback of setting the key to high values and reading backwards) and the
  last record (highest combination) is read into the screen fields. The same
  empty-master caveat applies.
- After either command the screen re-displays.

### 3.5 Print Listing (Cmd 05)

The program calls the shared batch print driver SBMPGM with the fixed listing
program name 'SGM563' (the Program Name entered on screen is not used for the
print) and returns to the record screen. The report layout is "Unable to determine
from source code." (SGM563 not staged).

### 3.6 Plain Entry Validation (Enter / Cmd 07)

When the screen is submitted without a command key (Enter, which carries command
07):

1. If the Terminal ID is blank: error 01 is shown (copied to the error line, and
   the Terminal ID field is highlighted) and the screen re-displays.
2. If the Program Name is blank: error 03 is shown (Program Name field
   highlighted) and the screen re-displays.
3. The master is checked for the entered pair. If not found: error 02 is shown
   (Terminal ID field highlighted) and the screen re-displays.
4. If found: the screen re-displays. No record is saved on this path.

## 4. Logical Application Structure

```
Menu S625
  +-- SGM557CL (controller)
      +-- SGM580 ............ school user authority gate
      +-- SGM557 ............ main program
            +-- DATE10 ...... system date (with century)
            +-- SGM559 ...... terminal ID search (Cmd 02)
            +-- SGM558 ...... record entry/save (add path, search-miss path)
            +-- SBMPGM ...... batch print driver (Cmd 05, program 'SGM563')
            +-- MENUCTL ..... control values (chain)
            +-- SCHTEM ...... terminal program master (chain / setll / setgt /
                              read / readp; writes only via SGM558)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority
check (SGM580, group 'SCH', minimum level 1, program 'SGM557'). Only an authorised
user reaches the main program, which loads the control values and the system
date/time and displays the single record screen. From the screen the user can:
return (end, no change); print (fixed listing SGM563 via SBMPGM); search a Terminal
ID (SGM559 fills the pair, which is then displayed if it exists or handed to SGM558
for creation if it does not); add (fields cleared, add flag 'A', SGM558); page to
the first or last record; or submit a plain entry, which validates that both fields
are filled and that the pair exists in the master. All saves are delegated to
SGM558 with the user's internal number; the program itself never writes.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S625 School Default Printers Setup] --> B[Controller SGM557CL]
    B --> C[SGM580 auth, group SCH, min level 1, program SGM557]
    C --> D{Auth cancel code OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Call SGM557 with internal user number]
    E --> F[Chain MENUCTL control values, get system date and time via DATE10]
    F --> G[Show record screen with Terminal ID and Program Name]
    G --> H{Command key}
    H -- Cmd 01 Return --> Z2[End, no changes]
    H -- Cmd 05 Print Rpt --> I[SBMPGM submits fixed listing program SGM563] --> G
    H -- Cmd 02 Terminal ID search --> J[SGM559 returns Terminal ID and Program Name]
    J --> K{Terminal ID returned}
    K -- no --> G
    K -- yes --> L{Pair exists in SCHTEM}
    L -- yes --> G
    L -- no --> M[Call SGM558 to create the record, add flag blank] --> G
    H -- Cmd 09 Add Record --> N[Blank fields, set add flag A] --> M
    H -- roll up key Cmd 88 --> O1[Load first record] --> G
    H -- roll down key Cmd 89 --> O2[Load last record] --> G
    H -- Enter / Cmd 07 --> P{Terminal ID not blank}
    P -- no --> G1[Error 01, Terminal ID highlighted] --> G
    P -- yes --> Q{Program Name not blank}
    Q -- no --> G3[Error 03, Program Name highlighted] --> G
    Q -- yes --> R{Pair exists in SCHTEM}
    R -- no --> G2[Error 02, record not exist] --> G
    R -- yes --> G
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth cancel code is 'OK' | SGM580 return | controller ends (END) |
| D2 | Cmd 01 (Return) | command key | (end) |
| D3 | Cmd 05 (Print Rpt) | command key | SBMPGM 'SGM563', re-display |
| D4 | Cmd 02 search returned a Terminal ID | SGM559 result | re-display, no error |
| D5 | Searched pair exists in SCHTEM | chain | go to SGM558 hand-off (create) |
| D6 | Cmd 09 (Add Record) | command key | add flag 'A', blank fields, SGM558 |
| D7 | Cmd 88 / Cmd 89 (roll keys) | command key | first / last record loaded |
| D8 | Terminal ID not blank on entry | screen input | error 01 |
| D9 | Program Name not blank on entry | screen input | error 03 |
| D10 | Entered pair exists in SCHTEM | chain | error 02 |
| D11 | MENUCTL control record present | chain (indicator only) | indicator set, not checked, continue |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 cancel code not 'OK' | Ended (module not run) |
| Authorising | SGM580 cancel code 'OK' | Record screen |
| Record screen | Cmd 01 Return | Ended (no changes) |
| Record screen | Cmd 05 Print Rpt | Record screen (listing submitted) |
| Record screen | Cmd 02 search, no Terminal ID | Record screen |
| Record screen | Cmd 02 search, pair exists | Record screen (record shown) |
| Record screen | Cmd 02 search, pair missing | SGM558 hand-off, then Record screen |
| Record screen | Cmd 09 Add Record | SGM558 hand-off, then Record screen |
| Record screen | Cmd 88 / Cmd 89 | Record screen (first / last record loaded) |
| Record screen | plain entry, validation failure | Record screen (error shown, data kept) |
| Record screen | plain entry, pair found | Record screen (no save) |

## 8. Business Rules

(Embedded in full from `SGM557-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Is Required Before Anything Runs
The controller retrieves the signed-in user profile (RTVUSRPRF) and calls SGM580
with the user group 'SCH', the user profile, the minimum access level 1, and the
program name 'SGM557'. SGM580 returns the internal user number, the user level, a
cancel code, the school (string) number and a special level. If the cancel code is
not 'OK', the controller jumps to its end label and terminates; no screen is ever
shown.
Source: SGM557CL.CLP lines 20-23.

### BR-002: Only The Internal User Number Is Passed To The Main Program
The controller passes exactly one parameter to SGM557: the internal user number
returned by SGM580. The other values returned by SGM580 (user level, school number,
special level) are held by the controller but are not passed on. The internal user
number is forwarded to the record entry program SGM558 on every save call, so the
record entry is attributable to the signed-in user.
Source: SGM557CL.CLP line 29; SGM557.RPG lines 20-21 and 120-123.

### BR-003: The Record Key Is Terminal ID Plus Program Name
Every operation on the master (existence check, first/last paging) uses the
combined key of Terminal ID and Program Name. Both parts are mandatory: a blank
Terminal ID raises error 01 and a blank Program Name raises error 03.
Source: SGM557.RPG lines 25-27, 99-109; SGM557FM.DSPF (field lengths 10 and 8).

### BR-004: A Plain Screen Entry Requires The Record To Already Exist
When the user enters the screen without a command key (Enter / Cmd 07) with both
fields filled, the program checks the master for the entered key. If the record is
not found, error 02 "Record not exist, please check !" is shown and the screen is
re-displayed. A plain entry never saves anything; it only validates and re-displays.
Source: SGM557.RPG lines 111-116 and 118.

### BR-005: Terminal ID Search Delegates To The Search Program And Then Checks Existence
Cmd 02 (Terminal ID search) calls program SGM559, passing both the Terminal ID and
the Program Name; SGM559 fills them. If SGM559 returns no Terminal ID, the screen
simply re-displays. If a Terminal ID is returned, the program checks the master:
- record found: the screen re-displays with the found values for review;
- record not found: the program goes directly to the record entry program SGM558
  (create path) with the found values and the add flag left blank.
Source: SGM557.RPG lines 51-65; SGM557FM.DSPF line 33 ("Cmd 02 = Terminal ID Srch").

### BR-006: Add (Cmd 09) Clears The Fields And Marks The Record As An Add
Cmd 09 (Add Record) sets the add flag to 'A', blanks both the Terminal ID and the
Program Name, and goes directly to the record entry program SGM558 (bypassing the
existence check). The user then completes the new record inside SGM558.
Source: SGM557.RPG lines 67-73; SGM557FM.DSPF line 55 ("Cmd 09 = Add Record").

### BR-007: All Record Saving Is Delegated To SGM558
Every persistence path ends in a call to SGM558 with four parameters: Terminal ID,
Program Name, the internal user number, and the add flag ('A' on the explicit add
path, blank on the search-not-found path). The internal behaviour of SGM558, and how
it interprets the add flag, is "Unable to determine from source code." (SGM558 is not
staged). Within SGM557 there is no path that updates an existing record: after a
successful existence check the program only re-displays the screen.
Source: SGM557.RPG lines 119-125.

### BR-008: The Listing Report Is A Fixed Program Submitted Through The Batch Print Driver
Cmd 05 (Print Rpt) calls the shared batch print driver SBMPGM with the fixed
listing program name 'SGM563' and returns to the screen. The listing program is
hardcoded; it does not depend on the Program Name entered on screen. The report
layout itself is "Unable to determine from source code." (SGM563 is not staged).
Source: SGM557.RPG lines 44-49; SGM557FM.DSPF line 66 ("Cmd 05 = Print Rpt").

### BR-009: The Roll Keys Load The First Or The Last Record
Cmd 88 (roll up key) positions the master at its start and reads the first record
(lowest Terminal ID / Program Name combination), copying it to the screen. Cmd 89
(roll down key) positions the master at its end and reads backwards, loading the
last record (highest combination). The display file labels the pair "Roll keys To
Page". The code branches that handle an empty master do not clear the display
fields after a failed read, so on an empty master the previous values may remain on
screen.
Source: SGM557.RPG lines 75-97; SGM557FM.DSPF lines 9-10 (ROLLUP(88) ROLLDOWN(89)),
line 35 ("Roll keys To Page").

### BR-010: Menu Control Values Are Loaded At Start-Up
The program chains the menu control file MENUCTL on record key 1 and displays the
control ID (screen line 1) and the control screen text (screen line 21). If the
control record is absent, an indicator is set but never checked; the program
continues normally.
Source: SGM557.RPG line 29; SGM557FM.DSPF lines 23-30.

### BR-011: The System Date And Time Are Shown On Every Screen
At start-up the program calls DATE10 to obtain the system date (with century) for
display, using a 60-second call timeout. The current time is shown beside it.
Source: SGM557.RPG lines 31-34; SGM557FM.DSPF lines 37-44.

### BR-012: Returning Ends The Run Without Any Change
Cmd 01 (Return) exits the program immediately. No record is written and no report is
submitted.
Source: SGM557.RPG lines 42, 131-132.

### BR-013: No Cross-School Authorisation Check Is Performed
The staged source contains no cross-school authority check (no call to SGM527) and
no use of the school number returned by SGM580. Record scope is controlled purely by
what is entered or searched.
Source: SGM557CL.CLP and SGM557.RPG (absence of any SGM527 call).

### BR-014: The Screen Keeps Its Contents On Re-display And Highlights The Failing Field
The display file uses the KEEP attribute, so entered data is not lost when the
screen is re-displayed after an error. When an error is raised, the display
attributes of the offending field are changed (highlighted); the highlight is reset
before every new screen display.
Source: SGM557FM.DSPF lines 5, 57-59, 62-65; SGM557.RPG lines 37-40, 99-109,
111-116.

## 9. User Stories

(Embedded in full from `SGM557-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can maintain the default
printer setup records.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls SGM580 with group
  'SCH', the user profile, minimum level 1, and program name 'SGM557'.
- SGM580 returns the internal user number, user level, cancel code, school number
  and special level.
- If the cancel code is not 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number is passed to the main program (and is later
  forwarded with every record save).

### US-002 | See the screen control values and the current date and time
As a **school administration user**, I want the standard screen header (control ID,
control text, date and time) on the record screen, so that I know where I am and
when the data was viewed.
Acceptance criteria:
- The menu control file is chained at start-up and the control ID and control
  screen text are displayed on the screen.
- The system date (with century) and the current time are displayed on every screen
  display.
- The screen title reads "School Default Printers Setup".

### US-003 | Find a record by searching the Terminal ID
As a **school administration user**, I want to search by Terminal ID so that I can
locate the setup record for a specific terminal (default printer).
Acceptance criteria:
- Cmd 02 opens the terminal ID search (program SGM559) and returns a Terminal ID
  and Program Name pair into the screen fields.
- If the search returns no Terminal ID, the screen re-displays with no error.
- If the returned pair exists in the master, the record is displayed for review.
- If the returned pair does not exist in the master, the system hands the pair to
  the record entry program (SGM558) to create it.
- The internal behaviour of SGM559 and SGM558 is "Unable to determine from source
  code." (not staged).

### US-004 | Add a new terminal/program record
As a **school administration user**, I want to add a new terminal/program
association, so that a terminal can be assigned to a program for the functions that
read this master.
Acceptance criteria:
- Cmd 09 (Add Record) blanks the Terminal ID and Program Name fields and marks the
  action as an add.
- The screen hands over to the record entry program SGM558 with the (initially
  blank) Terminal ID, Program Name, my internal user number, and the add flag 'A'.
- The completion and validation of the new record happen inside SGM558 ("Unable to
  determine from source code.").
- After the SGM558 call returns, control comes back to the record screen.

### US-005 | Be told immediately when my entry is incomplete or unknown
As a **school administration user**, I want clear on-screen errors when I enter an
incomplete or unknown record, so that I do not proceed with invalid data.
Acceptance criteria:
- If the Terminal ID is blank on screen entry, error 01 "Terminal ID must not bt
  blanks !" is shown on the error line and the Terminal ID field is highlighted.
- If the Program Name is blank on screen entry, error 03 "Program Name must not be
  blank !" is shown and the Program Name field is highlighted.
- If both fields are filled but the pair is not found in the master, error 02
  "Record not exist, please check !" is shown and the Terminal ID field is
  highlighted.
- On any error the previously entered data is kept (screen KEEP attribute) and the
  screen is re-displayed for correction.
- A plain screen entry never saves a record; it only validates and re-displays.

### US-006 | Jump to the first or the last record of the master
As a **school administration user**, I want to jump quickly to the first or the
last setup record, so that I can inspect the boundaries of the master data.
Acceptance criteria:
- The roll up key (Cmd 88) loads the first record (lowest Terminal ID / Program
  Name combination) into the screen fields and re-displays.
- The roll down key (Cmd 89) loads the last record (highest combination) into the
  screen fields and re-displays.
- If the master holds no records, the read fails without a specific message; the
  display fields may retain their previous values.

### US-007 | Print the setup listing
As a **school administration user**, I want a printed listing of the default
printer setup, so that I can review the whole master on paper.
Acceptance criteria:
- Cmd 05 (Print Rpt) submits the fixed listing program SGM563 through the shared
  batch print driver SBMPGM.
- The print command always submits SGM563; the Program Name entered on screen does
  not change what is printed.
- After submission the screen re-displays.
- The report layout is "Unable to determine from source code." (SGM563 not staged).

### US-008 | Leave the module without changing anything
As a **school administration user**, I want to return to the menu at any time
without side effects, so that a mistaken entry cannot be persisted.
Acceptance criteria:
- Cmd 01 (Return) ends the program immediately.
- No record is written and no report is submitted when returning.

## 9A. Embedded ERD (Business View)

(Full content of `SGM557-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Terminal Program Setup | SCHTEM | Terminal ID + Program Name | The records maintained by this module (read here, written via SGM558) |
| Menu Control | MENUCTL | Control key 1 | Screen control ID and control text (read-only) |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    MENU_CONTROL ||--o{ TERMINAL_PROGRAM_SETUP : "provides screen control values to"

    MENU_CONTROL {
        string ControlID
        string ControlScreenText
    }
    TERMINAL_PROGRAM_SETUP {
        string TerminalID
        string ProgramName
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Terminal Program Setup (SCHTEM)

The master maintained by this module. Each record associates a terminal (default
printer) identifier with a program name. Other staged modules read this file to
decide which functions are enabled for a given terminal and program.

| Field | Type | Business meaning |
|---|---|---|
| Terminal ID (SCHTID) | Char 10 | The terminal / default printer identifier (key part 1) |
| Program Name (SCHPPG) | Char 8 | The program associated with the terminal (key part 2) |
| (additional fields) | -- | The file carries further fields that other modules use (for example a secondary program reference and date/updated-by fields seen in SGM710 and SPM890), but this module does not reference them and the file DDS is not staged: "Unable to determine from source code." |

Access in this module: keyed (K) disk file. Operations used: CHAIN (existence
checks), SETLL/READ (first record), SETGT/READP (last record). All writes are
performed by program SGM558, never directly by SGM557.

#### 9A.3.2 Menu Control (MENUCTL)

Shared system control file (always available in CTLSRC). Record key 1 is chained at
start-up and supplies the on-screen control ID and control screen text.

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| Control ID (CTLCTR) | Char | Displayed at screen line 1 (identifies the menu/control set) |
| Control screen text (CTLSCR) | Char | Displayed at screen line 21 (standard control-line text) |

A missing control record sets an internal indicator that is not checked; the module
continues.

### 9A.4 Relationship Descriptions

- **MENU_CONTROL -- TERMINAL_PROGRAM_SETUP:** a display-level coupling only. The
  single menu control record supplies the screen header values shown while the user
  maintains terminal program setup records. There is no data dependency between the
  two files: control values do not affect which setup records exist or may be saved.
- **TERMINAL_PROGRAM_SETUP (intra-entity):** the key is the combination of Terminal
  ID and Program Name, so one terminal may carry several program associations, and
  the same program may appear under several terminals. The roll keys navigate the
  file in this key order (first record / last record).
- **Program-to-entity coupling (informational):** program SGM558 is the only
  writer of TERMINAL_PROGRAM_SETUP in this module; SGM559 and SGM563 read or list
  the master from outside SGM557 (their sources are not staged: "Unable to
  determine from source code.").

### 9A.5 Key Design Notes

- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- SGM557 itself is read-only against both files; all persistence is delegated to
  SGM558, so the write side of the TERMINAL_PROGRAM_SETUP entity is outside the
  staged source of this module.
- The module is a single-record maintenance screen (no subfile, no batch): the
  "list" of records exists only in the physical file, not in-session.
- Other staged modules (SOE520, SGM710, SST734, SST934, SPM890) consume SCHTEM,
  confirming that this module's records gate downstream behaviour; those consumers
  are out of scope of this ERD.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Terminal ID must not be blank on screen entry | 01 |
| V02 | Program Name must not be blank on screen entry | 03 |
| V03 | The entered Terminal ID / Program Name pair must exist in the master | 02 |
| -- | Menu control record present (indicator set on miss, not checked) | none |
| -- | Terminal ID search returned a value (on miss, screen re-displays, no error) | none |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Terminal program setup record | SCHTEM | Terminal ID plus Program Name association |
| Menu control values | MENUCTL | Screen control ID and control text |
| Search result pair | in-session | Terminal ID and Program Name returned by SGM559 |
| Save hand-off | in-session | Terminal ID, Program Name, internal user number, add flag passed to SGM558 |
| Setup listing | via SBMPGM/SGM563 | Batch-printed report of the master (layout not traceable) |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SGM557FM | Display (workstation) | read/write | SCRN1 record screen (KEEP, PRINT keyword, CF01/02/05/07/09, ROLLUP 88, ROLLDOWN 89, 24x80) |
| MENUCTL | Disk | read (chain key 1) | Control ID (line 1) and control screen text (line 21); miss unchecked |
| SCHTEM | Disk (keyed) | read (chain, setll/read, setgt/readp) | Existence checks, first/last record paging; all writes via SGM558 |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** the user enters Terminal ID and Program Name on SCRN1; Cmd 02
   (SGM559) fills both fields; the roll keys load records from SCHTEM.
2. **Derivation:** the existence of the entered/searched pair is resolved by a
   keyed chain of SCHTEM; the first/last records are resolved by set-and-read
   operations on SCHTEM.
3. **Validation:** blank-field checks (V01, V02) and the record-existence check
   (V03) with numbered on-screen errors.
4. **Output / hand-off:** the SGM558 call (Terminal ID, Program Name, internal user
   number, add flag) on the add and search-miss paths; the SBMPGM call (fixed
   program 'SGM563') on the print command. SGM557 performs no direct file writes.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Record screen

| Field (business) | Behaviour |
|---|---|
| Control ID (line 1, left) | Display only; from the menu control file |
| Title "School Default Printers Setup" (line 2) | Display only |
| Date (line 1, right) | System date with century via DATE10; display only |
| Time (line 2, right) | Current time; display only |
| Control screen text (line 21, left) | Display only; from the menu control file |
| Command-key help (lines 22-23) | Cmd 01 Return, Cmd 02 Terminal ID Srch, Cmd 05 Print Rpt, Cmd 07 Accept, Cmd 09 Add Record, Roll keys To Page |
| Terminal ID (line 9, 10 characters) | Editable; highlighted on errors 01 and 02; blanked on first display and on Add |
| Program Name (line 11, 8 characters) | Editable; highlighted on error 03; blanked on first display and on Add |
| Error line (line 19) | Numbered validation messages 01/02/03 in red |
| Keys | Cmd 01 Return, Cmd 02 Terminal ID search, Cmd 05 Print Rpt, Cmd 07/Enter Accept, Cmd 09 Add Record, roll up (88), roll down (89) |

Screen attributes: KEEP (entered data kept on re-display), 24-row x 80-column
display size, PRINT keyword present in the file specification (no print output is
generated by the staged program).

## 15. Reports

The staged program does not open a printer file and produces no direct print
output. The Cmd 05 (Print Rpt) command submits the fixed listing program SGM563
through the shared batch print driver SBMPGM; the report layout is "Unable to
determine from source code." (SGM563 and its printer file are not staged). The
display file carries the PRINT keyword, but no print routine is invoked in the
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SGM557CL | School user authority check ('SCH', level 1, PRGNM 'SGM557') | Available (CTLSRC) |
| 2 | SGM557 | SGM557CL | Main program (internal user number) | Available (staged) |
| 3 | DATE10 | SGM557 | System date with century (60-second call timeout) | Available (CTLSRC) |
| 4 | SGM559 | SGM557 | Terminal ID search (Cmd 02; fills Terminal ID and Program Name) | Not found |
| 5 | SGM558 | SGM557 | Record entry/save (Terminal ID, Program Name, internal user number, add flag) | Not found |
| 6 | SBMPGM | SGM557 | Batch print driver (Cmd 05, fixed program 'SGM563') | Available (CTLSRC) |
| 7 | SGM563 | (via SBMPGM) | Setup listing report program | Not found |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SGM557FM | SCRN1 | SGM557 |

## 17. Error Handling

- All three validation failures raise a numbered message (01-03, section 10 of the
  wiki) on the error line, highlight the offending field, and return the user to
  the screen (GOTO START); entered data is kept (KEEP attribute).
- The message level-1 output position is defined by the ERR specification at line
  15, column 60; the program additionally copies the message text into the on-screen
  error field.
- The Cmd 01 (Return) path ends the program cleanly; there is no further state to
  clean up (the controller performs no post-processing).
- There is no error handling around the SGM559, SGM558, SBMPGM or DATE10 calls in
  the staged source; their failure modes are "Unable to determine from source
  code." where the called program is not staged.
- The empty-master branches of the roll keys do not check the final read and do not
  clear the display fields; on an empty master the previous values may remain on
  screen.

## 18. Security

- Entry gate: SGM580 called by the controller with the exact parameter list
  ('SCH' user group, signed-in user profile, minimum level 1, internal user number
  [returned], user level [returned], program name 'SGM557', cancel code [returned],
  school number [returned], special level [returned]). The controller's program-name
  value matches the main program ('SGM557'); there is no program-name mismatch.
- Failure behaviour: any cancel code other than 'OK' ends the controller at its end
  label; SGM557 is never called and no screen is shown.
- User attribution: the signed-in user's internal number is threaded through SGM557
  into SGM558 on every save call.
- Cross-school scope: no SGM527 check and no use of the returned school number in
  this module (BR-013).
- Access is otherwise enforced by the calling menu (S625) and IBM i object
  authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S625 School Default Printers Setup] --> L2[Level 2: SGM557CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[SGM557 main program]
    L3b --> L4a[DATE10 system date]
    L3b --> L4b[SGM559 terminal ID search]
    L3b --> L4c[SGM558 record entry/save]
    L3b --> L4d[SBMPGM batch print driver]
    L4d --> L5a[SGM563 setup listing, submitted by SBMPGM]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S625 | 1 |
| 2 | SGM557CL | 1 |
| 3 | SGM580, SGM557 | 2 |
| 4 | DATE10, SGM559, SGM558, SBMPGM | 4 |
| 5 | SGM563 (via SBMPGM) | 1 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S625 School Default Printers Setup] --> CLP[SGM557CL controller]
    CLP --> A1[SGM580 auth gate]
    CLP --> P[SGM557 main program]
    P --> B1[DATE10 system date]
    P --> B2[SGM559 terminal ID search]
    P --> B3[SGM558 record entry/save]
    P --> B4[SBMPGM batch print driver, program SGM563]
    P --> F1[SGM557FM display file]
    P --> F2[MENUCTL control file]
    P --> F3[SCHTEM terminal program master, read only]
```

## 21. Logical Architecture

- **Presentation:** a single 5250 record screen (SCRN1, 24x80, KEEP) with command
  keys 01/02/05/07/09 and the two roll keys.
- **Business logic:** one short OPM RPG program (138 lines) with a single
  GOTO/TAG-based screen loop; no subroutines; no direct file writes.
- **Control/orchestration:** a minimal OPM CL controller (31 lines) owning only the
  authorisation gate and the call of the main program.
- **Data:** one keyed master file (SCHTEM) read for existence checks and paging,
  written exclusively by the companion entry program SGM558; one shared control
  file (MENUCTL) for screen values.
- **External:** record entry (SGM558), search (SGM559) and listing (SGM563 via
  SBMPGM) are all performed by companion programs that are not staged.

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 138-line fixed-format OPM RPG with a single main loop (tag START) and no
  subroutines; control flow is tag/GOTO based (START, ADDREC, END tags).
- The controller is minimal (auth plus one call); it declares four variables that
  are never used (&FLAG, &INCNTR, &NAME, &CMD).
- The PARM specification in the main program carries a length field of 50 for the
  single internal-user-number parameter; the controller passes a 5-digit decimal and
  no further parameters, so the declared excess length has no observable effect.

### 23.2 Notable Patterns

- Standard SGM580 auth gate with the 'SCH' group, minimum level 1, and the main
  program name as the program-name parameter (no mismatch).
- Delegated persistence: the screen program never writes; all saving is handed to
  SGM558 with an add flag ('A' add, blank otherwise).
- First/last record paging via SETOF/READ and SETGT-HIVAL/READP instead of
  previous/next paging; the empty-file branches contain dead code (the blank-key
  set-and-read is unreachable when the file has records, and the final failed read
  is unchecked).
- Indicator-driven field highlighting (indicators 21/22 switch the display
  attributes of the Terminal ID / Program Name fields) cleared after each screen
  submission.
- Hardcoded listing program ('SGM563') for the print command via the shared SBMPGM
  driver.

### 23.3 Missing Documentation

- SGM558, SGM559 and SGM563 are not staged: save semantics (including the meaning of
  the add flag values 'A' and blank), the search screen behaviour, and the report
  layout are "Unable to determine from source code."
- The SCHTEM file definition (DDS) is not staged; fields beyond Terminal ID and
  Program Name are evidenced only by other modules.
- The business meaning of each terminal/program association (which downstream
  functions it enables) is documented per consumer module, not centrally.

### 23.4 Modification History (commented-out code review)

Review of the three staged source files for commented-out code (column 7 = '-'):

| File | Commented-out code found |
|---|---|
| SGM557CL.CLP | None -- no commented-out commands |
| SGM557.RPG | None -- no commented-out statement lines (column 7 '-') |
| SGM557FM.DSPF | None -- no commented-out DDS control lines |

Header modification metadata (not commented-out code, recorded for provenance):

| File | Author / date metadata |
|---|---|
| SGM557.RPG | Written by TEECH; modified 11 Apr 2005; note "School Default Printers Setup" |
| SGM557FM.DSPF | Source history stamps: 91/05/15 VINCENT (R3), 13:19:47 QPGMR (R8), 20050418 TEECH (R5) |
| SGM557CL.CLP | No modification header present |

Cosmetic source observations (no functional effect): the screen title text carries
a trailing dash ("School Default Printers Setup-"), and error message 01 contains the
typo "bt" ("Terminal ID must not bt blanks !").

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SGM557FM | Display file (staged) | Available (staged) |
| MENUCTL | Menu control (control ID, control text) | Available (CTLSRC) |
| SCHTEM | Terminal program master (keyed) | Not found (DDS not staged; file is used by other staged modules: SOE520, SGM710, SST734/SST934/SST742, SPM890) |

(Physical file definitions are not staged in this folder; availability marks reflect
the program family and staged staging. File layouts documented only where fields are
referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (CTLSRC) |
| SGM557 | Available (staged) |
| SGM557CL | Available (staged) |
| SBMPGM | Available (CTLSRC) |
| DATE10 | Available (CTLSRC) |
| SGM559 | Not found |
| SGM558 | Not found |
| SGM563 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SGM557FM | Available (staged) |

### A.4 Printer Files

None used by the staged program. The listing program SGM563 (not staged) presumably
owns its own printer file; "Unable to determine from source code."

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 7 external program references: 4 Available (SGM580, SGM557 [staged], SBMPGM,
  DATE10) and 3 Not found (SGM558, SGM559, SGM563).
- 1 display file staged; 0 printer files staged.
- No MBRGET/ADDMBR/ZAPMBR/ADDLFMBR usage in this module.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SGM557CL.CLP | 31 | 01_SOURCE_FILE/SGM557CL_School_Default_Printers_Setup/SGM557CL.CLP |
| SGM557.RPG | 138 | 01_SOURCE_FILE/SGM557CL_School_Default_Printers_Setup/SGM557.RPG |
| SGM557FM.DSPF | 67 | 01_SOURCE_FILE/SGM557CL_School_Default_Printers_Setup/SGM557FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SGM557CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SGM557') | CTLSRC (confirmed available) |
| SGM557 | Main program (internal user number) | This module folder |

### D.2 SGM557 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century (60-second timeout) | CTLSRC (confirmed available) |
| SGM559 | Terminal ID search (Cmd 02) | Not found |
| SGM558 | Record entry/save (add flag, Terminal ID, Program Name, internal user number) | Not found |
| SBMPGM | Batch print driver (Cmd 05) | CTLSRC (confirmed available) |
| SGM563 | Setup listing program (submitted via SBMPGM) | Not found |

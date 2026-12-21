# SWS537 -- Web New Classes Schedule Entry

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source in this document |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency Diagram | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Program Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- ERD (Business View) | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.5 (full ERD embedded in Section 9A) |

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

Web New Classes Schedule Entry (menu S No 706, called program SWS537CL)
is the front door of the web class schedule entry process. A
school-administration user opens a single entry screen that shows the
current date and time, an "upload year/month" defaulted to the current
month, and a "school / store" defaulted to the user's default school.
From the screen the user can search a store (Cmd 02), view the active
schedule records (Cmd 03), or accept the month-plus-school combination
(Cmd 07). Accepting routes the user to the existing-schedule program
when a web schedule record already exists for that month and school,
or to the new-schedule program when it does not. The module validates
and routes; it updates no master data itself.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged path |
|---|---|---|---|
| SWS537CL.CLP | CL controller | 31 | 01_SOURCE_FILE\SWS537CL_Web_New_Classes_Schedule_Entry |
| SWS537.RPG | Interactive RPG (OPM, fixed format) | 298 (88 comment lines, column 7 '*'; 0 commented-out code lines, column 7 '-') | 01_SOURCE_FILE\SWS537CL_Web_New_Classes_Schedule_Entry |
| SWS537FM.DSPF | Display file (record format SCRN1) | 65 | 01_SOURCE_FILE\SWS537CL_Web_New_Classes_Schedule_Entry |
| SGM527.rpg | Referenced sub-program (school access authority) | 153 | 01_SOURCE_FILE\_SUBPROGRAMS (read for interface context only) |

AS/400 downloads for this module: 0. No live system access was used.

### 1.2 Scope

In scope: the controller access check, the entry screen, the four
command paths (Return, Search Store, View Active Records, Accept), all
validation logic in the staged program, and the routing decision.
Out of scope / not staged: the store search program SGM526 (staged
copy is a 3-line placeholder), the date-validity program SGM525, the
year-range utility DAT506, the view program SWS550, and the two
schedule entry programs SWS538 and SWS539; their screens and
behaviour are documented only as far as the call wiring proves, and
otherwise read "Unable to determine from source code."

## 2. Program Overview

### 2.1 SWS537CL (CL controller, 31 lines)

Declares working variables, retrieves the calling user's profile name
(RTVUSRPRF), calls the school user access check SGM580 with ('SCH',
profile, minimum level 1, internal-number return, user-level return,
program name 'SWS537', cancel-code return, store-number return,
special-level return). If the cancel code is not 'OK' the controller
ends. Otherwise it calls the screen program SWS537 with the returned
internal user number as its single parameter. No date override, no
batch job, no message to any job queue.

### 2.2 SWS537 (interactive RPG, 298 lines)

One entry screen (EXFMT loop) plus four subroutines: the default
school lookup, the year/month-and-school validation, the store check
(with the school access authority call), and the past-month
active-record guard. Calls ten external programs (date utilities,
store search, validity checks, access authority, view and schedule
entry) and accesses five files (the display file, the screen header
control, the store table, the user school access file and the web
schedule data file). No write/update/delete operation on any file.
See Section 23 for defects and anomalies found in the source.

### 2.3 SWS537FM (display file, 65 lines, record format SCRN1)

24x80 screen with input-defaults handling, message location at row 24,
and roll-up/roll-down keys (88/89). Carries the screen title
"Web New Classes Schedule Entry", the date and time display, the
upload year/month and school/store entry fields, the store name
display, the red error line, and the four command legends. The
program ID 'SWS537' is also printed at the top-left corner of the
screen (technical label). See Section 14.

### 2.4 SGM527 (referenced sub-program, 153 lines, staged)

School access authority check. Entry parameters: user internal number
(50), school number (30), result flag (1, 'Y' authorised / blank or
'N' not authorised). Grants 'Y' when the user-school pair is NOT
present in the school user restriction file (SCHUAL), or when the user
has chain ('C') authority in the sales team/staff file (MKTSLP) and
the school is flagged in the school transaction table (TBLSTX). Older
authority branches (region, district, store; a region check added
01/06/2018 and removed 18/09/2018) are commented out. This program is
not part of this module's own screens; it is documented here only to
define the interface the module relies on.

## 3. Functional Specification

### 3.1 Start-up and defaults (lines 40-68)

The program receives the user's internal number as its single
parameter. It then: clears the on-screen upload year/month and
school/store fields; chains the screen header control file with key 1;
fetches the system date with century into the on-screen date field
(DAT508) and the system time into the on-screen time field; converts
the date to year-month-day (DAT507) into a working field; derives the
current year/month (first six characters) and places it as the default
upload year/month; fixes the school-identifier working value to 1
(source comment: "Default to Main School"); and runs the default
school lookup (Section 3.9).

### 3.2 Entry screen loop (lines 70-73)

The main loop displays the screen (EXFMT on record format SCRN1).
Before each display it clears the year/month and school
error-highlight conditions (indicators 21 through 27 via a bulk move)
and blanks the error message area, so no stale error persists. Note:
the staged display file contains no condition codes that consume the
highlight indicators (Section 23.2, observation 9).

### 3.3 Cmd 01 -- Return (lines 75, 140-143)

Ends the program immediately (set of the end-program indicator). No
data of any kind is saved.

### 3.4 Cmd 02 -- Search Store (lines 81-93)

Clears the school number and the store name; calls the store search
program SGM526 with the user's internal number, which returns a
selected school/store number; adopts the number when it is non-zero;
clears the store name and then chains the store table to bring the
store name (as written, the name is copied only when the chain
misses -- Section 23.2, observation 3); returns to the screen.

### 3.5 Cmd 03 -- View Active Records (lines 97-105)

Runs the full validation (Section 3.7); when valid, calls the view
program SWS550 with the user's internal number, the fixed school
identifier (1) and the school/store number. The upload year/month
parameter line is commented out in the source, so the view receives
no month from this screen. Control then returns to the screen.

### 3.6 Cmd 07 -- Accept and route (lines 109-138)

Runs the full validation (Section 3.7); when the Accept command is
not pressed, returns to the screen. When pressed, builds the lookup
key from upload year/month + fixed school identifier (1) +
school/store number and chains the web schedule data file. When a
record is found, sets the schedule mode flag to 'A' (existing) and
calls the existing-schedule program SWS538 with the user number, the
year/month, the identifier, the school number and the mode flag. When
no record is found, sets the mode flag to 'B' (new) and calls the
new-schedule program SWS539 with the user number, the year/month, the
identifier and the school number (the mode flag is set locally but not
passed as a parameter). After the called program returns, control
comes back to the entry screen. A second, unreachable return-to-screen
operation follows (Section 23.2, observation 4).

### 3.7 Validation (subroutine VALIDV, lines 208-269)

In order: (a) upload year/month must not be zero, else error 01; (b)
the year/month is treated as day 01 of that month, converted to
day-month-year, and checked for calendar validity by SGM525, else
error 02; (c) the year/month is checked against the permitted year
range by DAT506, else the utility-supplied message is displayed; (d)
when the year/month is earlier than the current month, the past-month
guard (Section 3.10) must find an active record, else error 09; (e)
the school/store must not be zero, else error 06; (f) the store check
(Section 3.8) runs. Each failure writes its message to the error line,
sets the year/month or school highlight condition, and returns to the
screen.

### 3.8 Store check (subroutine CHKSTR, lines 148-179)

When the school/store number is non-zero, the store table is chained
on that number. As written: a chain HIT raises error 04 ("School/
Store not exist, please check !") and stops; a chain MISS continues,
blanks and reloads the store name, then calls the school access
authority program SGM527 with the user's internal number and a school
number (as written, the school number of the user's default-school
record left by the start-up lookup, not the entered number). A result
of 'Y' clears the school error state; any other result raises error
05 ("You are not authorised to access this school.") and stops. An
earlier draft of this subroutine (direct chain to the school user
restriction file with its own indicator test) is commented out at
lines 163-164; the restriction file is now consulted inside SGM527.

### 3.9 Default school lookup (subroutine DEFSCH, lines 185-204)

Positions the user school access file (SCHUALL1) at the user's
internal number and reads forward until a record with default flag
'Y' is found or the file ends; the first such record's school number
becomes the default school. The store table is then chained on that
number: as written, the store name is copied on a chain miss and
blanked on a hit.

### 3.10 Past-month active-record guard (subroutine CHKACT, lines 273-285)

Added per change marker 13123 ("Allow mtd if remove date > sys date").
Clears the active-record flag; positions the web schedule data file at
the entered year/month and reads forward to the end of the file; if
any record's schedule write date is later than today's system date,
the active-record flag is set. Note: the scan has no month boundary
inside the loop, so a future-dated record in any later month also
satisfies the guard (Section 23.2, observation 5).

## 4. Logical Application Structure

Menu (Music School Administration, S No 706) --> SWS537CL (controller:
access check via SGM580, then hand-off) --> SWS537 (screen program:
defaults, commands, validation, routing) --> leaf programs: DAT508,
DAT507, SGM526, SGM525, DAT506, SGM527, SWS550, SWS538, SWS539.
Database layer: SWS537FM (workstation), MENUCTL, TBLSTR, SCHUALL1,
SGMWSD. There is no batch layer: no job submission utility is called
anywhere in the staged source; all processing is interactive in the
user's job.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu calls the controller. The controller checks the user's
school access (group 'SCH', level 1, program 'SWS537'); on failure the
module ends. On success the screen program starts: it displays the
current date and time, defaults the upload year/month to the current
month, fixes the school identifier to 1, and defaults the school to
the user's default school. The screen is displayed. Cmd 01 ends the
module. Cmd 02 clears the school, runs the store search, adopts a
non-zero result, refreshes the store name and re-displays the screen.
Cmd 03 validates, calls the active-records view (user + identifier +
school; no month passed) and re-displays the screen. Cmd 07 validates
(month and school rules, including the past-month guard), looks the
combination up in the web schedule data, and calls either the
existing-schedule program (record found, mode 'A') or the
new-schedule program (record not found, mode 'B'); control then
returns to the screen. Every failed validation re-displays the screen
with the specific error message.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Web New Classes Schedule Entry] --> B[Controller: school user access check via SGM580 group SCH level 1 program SWS537]
    B --> C{Access granted}
    C -- not granted --> Z[End of program]
    C -- granted --> D[Start screen program: set defaults]
    D --> E[Upload year-month = current month]
    D --> F[School = user default school, fixed identifier = 1]
    E --> G[Show entry screen, clear previous errors]
    F --> G
    G --> H{Command entered}
    H -- Cmd 01 Return --> Z
    H -- Cmd 02 Search Store --> I[Store search popup, adopt returned school number, show store name]
    I --> G
    H -- Cmd 03 View Active Records --> J[Validate year-month and school]
    J -- validation failed --> G
    J -- validation passed --> K[Call view active records program]
    K --> G
    H -- Cmd 07 Accept --> L[Validate year-month and school]
    L -- validation failed --> G
    L -- validation passed --> M{Schedule record exists for month and school}
    M -- exists --> N[Call existing schedule program, mode A]
    M -- not exists --> O[Call new schedule program, mode B]
    N --> G
    O --> G
```

## 6. Decision Logic

| # | Decision | Where | True branch | False branch |
|---|---|---|---|---|
| 1 | Access check returned 'OK' | CLP line 23 | Call the screen program | End the controller |
| 2 | Cmd 01 (Return) pressed | RPG line 75 | End the program | Continue |
| 3 | Cmd 02 (Search Store) pressed | RPG line 81 | Run the store search path | Continue |
| 4 | Store search returned a non-zero number | RPG lines 86-88 | Adopt it as the school number | School stays at zero |
| 5 | Cmd 03 (View Active Records) pressed | RPG line 97 | Validate, then call the view program | Continue |
| 6 | Upload year/month is zero | RPG line 209 | Error 01, back to screen | Continue validating |
| 7 | Calendar-validity check passed | RPG line 232 | Continue | Error 02, back to screen |
| 8 | Year-range check passed | RPG line 243 | Continue | Utility message, back to screen |
| 9 | Year/month earlier than current month | RPG line 249 | Run the past-month guard; reject when no active record (error 09) | Continue |
| 10 | An active record (write date after today) was found in the guard scan | RPG lines 251, 279-281 | Accept the past month | Error 09, back to screen |
| 11 | School/store is zero | RPG line 260 | Error 06, back to screen | Run the store check |
| 12 | Store-table chain hit | RPG line 156 | Error 04, back to screen (as written -- inverted, see 23.2) | Continue to the access authority check |
| 13 | Access authority result is 'Y' | RPG line 170 | Clear the school error state | Error 05, back to screen |
| 14 | Cmd 07 (Accept) pressed | RPG line 111 | Proceed to the schedule lookup | Back to screen |
| 15 | Schedule record found for month + identifier + school | RPG line 118 | Call SWS538 with mode 'A' | Call SWS539 (mode 'B' set locally) |

## 7. State Transitions

The screen program has one screen and an end state.

| From | Event / Trigger | To |
|---|---|---|
| (start) | Access check passed, defaults computed | Entry screen (display 1) |
| Entry screen | Cmd 01 | End |
| Entry screen | Cmd 02, search completed | Entry screen (school/name refreshed) |
| Entry screen | Cmd 03, validation failed | Entry screen (error shown) |
| Entry screen | Cmd 03, validation passed | View program (SWS550) |
| View program | Returns | Entry screen |
| Entry screen | Cmd 07, validation failed | Entry screen (error shown) |
| Entry screen | Cmd 07, validation passed, record found | Existing-schedule program (SWS538) |
| Entry screen | Cmd 07, validation passed, no record | New-schedule program (SWS539) |
| Existing-schedule program | Returns | Entry screen |
| New-schedule program | Returns | Entry screen |

The module itself makes no state changes in any database file; any
state change happens inside the called programs (not staged).

## 8. Business Rules

# Web New Classes Schedule Entry

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Web New Classes Schedule Entry
module (menu S706: controller program SWS537CL, interactive program
SWS537, display file SWS537FM) in plain business language. It is one of
four module documents; the companion documents are the User Stories, the
ERD, and the Complete Functional Specification (which embeds this wiki
in full).

The module is the front door of the web class schedule entry process. An
authorized school user opens a single entry screen showing the current
date and time, an "upload year/month" field (defaulted to the current
month) and a "school / store" field (defaulted to the user's default
school). From this screen the user can:

- Cmd 02 -- search and pick a school/store with the store search popup;
- Cmd 03 -- view the active schedule records for the entered combination;
- Cmd 07 -- accept the combination; the program then checks whether a
  web schedule record already exists for the entered month and school
  and hands over to the existing-schedule screen or the new-schedule
  screen accordingly.

The module itself updates no master data: it validates and routes. The
actual schedule entry is performed by the two called schedule programs
(not staged, see Known Gaps).

This module belongs to the SWS5xx web-schedule family (siblings S705
SWS556 School Web Courses Entry and S708 SWS541 Licencee New Class
Schedule Entry are CLP-wrapped entry programs; S707 SWS564 and S710
SWS580 have no CLP). Only the behaviour of SWS537's own staged source is
documented here.

Source basis: staged members SWS537CL.CLP (31 lines), SWS537.RPG (298
lines), SWS537FM.DSPF (65 lines) in
01_SOURCE_FILE\SWS537CL_Web_New_Classes_Schedule_Entry. The staged
SGM527 sub-program (01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg, 153 lines,
full source) was read to document the school access check; the staged
SGM526 copy is a 3-line placeholder. No live system access was used;
wherever the staged source cannot prove a behaviour, the statement
reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence-number area (columns 1-6)
carries house change markers ('06032', '13123', a '|', and the original
header block). A line is a comment only when column 7 is '*' or '-'.
Ground truth verified for SWS537.RPG: 298 lines, 88 comment lines
(column 7 = '*'), 0 commented-out code lines (column 7 = '-'). The
school access check call (SGM527) at lines 165-170 carries '|' change
markers in columns 1-5 but column 7 is blank: it is ACTIVE code, not
comment.

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

The Web New Classes Schedule Entry menu option lets a school user key in
the combination (upload year/month + school/store) that drives the web
class schedule entry. The schedule data is destined for upload to the
school web site; the "upload year/month" is the month the schedule will
be published under.

On start-up the program:

- displays the current date and time on the screen;
- defaults the upload year/month to the current month (from the system
  date, century-inclusive);
- fixes a school-identifier working value to 1 (comment in source:
  "Default to Main School"); this value is part of the schedule lookup
  key and is passed to every called program;
- defaults the school/store to the user's default school: the first
  record with a "default" flag of 'Y' in the user's school access file
  (zero when the user has no such record).

The main screen then loops. Every screen display first clears the
previous error message and the two error-highlight conditions (year/
month and school).

| Program | Type | Purpose |
|---|---|---|
| SWS537CL | CL controller | school-user access check (SGM580); on success pass the user's internal number to the screen program and run it; end on access failure |
| SWS537 | Interactive RPG | the entry screen: defaults, store search, active-records view, validation, and routing of the accepted combination to the existing- or new-schedule program |
| SWS537FM | Display file | the entry screen (record format SCRN1); title "Web New Classes Schedule Entry"; legends Cmd 01 = Return, Cmd 02 = Srch Store, Cmd 03 = View Active Records, Cmd 07 = Accept |
| SGM526 | Store search (called on Cmd 02) | returns a selected school/store number into the screen. Staged copy is a 3-line placeholder: screen and checks are Unable to determine from source code |
| SWS550 | View active records (called on Cmd 03) | displays the active schedule records. Source not staged: Unable to determine from source code |
| SWS538 | Existing-schedule entry (called on Cmd 07 when a schedule record exists) | maintains the existing web schedule. Source not staged: Unable to determine from source code |
| SWS539 | New-schedule entry (called on Cmd 07 when no schedule record exists) | creates a new web schedule. Source not staged: Unable to determine from source code |

## 2. How to Access This Module

This module is offered as menu option "Web New Classes Schedule Entry"
(S No 706) in the Music School Administration menu. Entry is protected
by the standard school-user access check (user group 'SCH', minimum
access level 1, program name 'SWS537'); a user who fails the check
never sees the screen. All subsequent work -- the entry screen, the
store search, the active-records view and the schedule entry screens --
runs in the same interactive job: no batch job is submitted and no
job-queue announcement is made anywhere in the staged source.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 706) | (option number not confirmed from source) | SWS537CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SWS537-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Web New Classes Schedule Entry Screen | P0 | BR-001, BR-002, BR-003, BR-004, BR-014 |
| US-002 | Pick a School or Store by Search | P0 | BR-005 |
| US-003 | Key In the Upload Year/Month and School | P0 | BR-007, BR-008, BR-010, BR-011, BR-012 |
| US-004 | View the Active Schedule Records | P0 | BR-006 |
| US-005 | Accept and Proceed to the Schedule Entry Screen | P0 | BR-009, BR-013 |
| US-006 | Return Without Saving | P0 | BR-015 |

## 4. Business Rules

### BR-001: Only school users with level-1 access may enter the module

The controller performs the school-user access check with user group
'SCH', minimum access level 1 and program name 'SWS537'. If the check
does not return 'OK', the controller ends immediately and the screen
program is never started.

Source: SWS537CL.CLP lines 4-6, 20-23 (RTVUSRPRF + CALL PGM(SGM580)
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
with &MINLVL=1, &PRGNM='SWS537'; IF &CANCOD *NE 'OK' THEN GOTO END).

### BR-002: The upload year/month defaults to the current month

At start-up the system date (century-inclusive) is fetched and
converted; the first six characters (year and month) become the default
upload year/month on the screen. The on-screen date and time are also
displayed.

Source: SWS537.RPG lines 50-64 (CALL 'DAT508', TIME, CALL 'DAT507'
YMD, Z-ADD OTDATE, MOVEL CURDTE CURYM 60, Z-ADD CURYM SCHPYM).

### BR-003: The school/store defaults to the user's default school

The program scans the user's school access file from the user's
internal number forward and takes the first record whose default flag
is 'Y' as the default school/store number. When no such record exists,
the school field stays at zero and the store name is blanked.

Source: SWS537.RPG lines 185-204 (subroutine DEFSCH: SETLL/READ
SCHUALL1, default flag check, then chain TBLSTR to bring the store
name).

### BR-004: A fixed school identifier of 1 ("Main School") is always part of the lookup and hand-off

A working field for a school identifier is set to 1 at start-up (source
comment: "Default to Main School"). It is never shown on or editable
from the screen, it is part of the schedule lookup key, and it is
passed unchanged to the view, existing- and new-schedule programs.

Source: SWS537.RPG lines 66, 103, 115, 124, 133 (Z-ADD 1; KFLD in the
lookup key list; PARM in the three called-program invocations).

### BR-005: Cmd 02 opens the store search and adopts the result

On Cmd 02 the current school number and store name are cleared, the
store search program is called with the user's internal number, and a
non-zero returned number replaces the school field. The store name is
then brought from the store table.

Source: SWS537.RPG lines 81-93 (subroutine body under indicator KB:
Z-ADD *ZEROS SCHSTR, CALL 'SGM526' PARM user number / returned school
number, IFNE *ZEROS adoption, CHAIN TBLSTR name lookup).

### BR-006: Cmd 03 views the active records after full validation

On Cmd 03 the year/month and school are validated first (BR-007 to
BR-012). When valid, the view program is called with the user's
internal number, the fixed school identifier (1) and the school/store
number only: the upload year/month parameter line is commented out in
the source, so the view receives no month from this screen.

Source: SWS537.RPG lines 97-105 (indicator KC: EXSR VALIDV, CALL
'SWS550' PARM user number / identifier / school; the year/month PARM
line at source line 102 is a column-7 '*' comment).

### BR-007: The upload year/month must not be blank (zero)

A zero upload year/month is rejected with error 01 before any other
check runs. (The error text carried in source reads "Teacher Payment
YYYYMM must not be blank !"; the "Teacher Payment" wording is
copy/paste residue -- see Known Gaps.)

Source: SWS537.RPG lines 209-212 (IF *ZERO: ERR,1 message, highlight
the year/month area, return to screen) and O-section message 01.

### BR-008: The upload year/month must be a real year/month within the permitted year range

The entered year/month is treated as the first day of that month
(day forced to 01). A date-validity check (SGM525) rejects impossible
combinations with error 02; a second check (DAT506) rejects
year/months outside the permitted year range, displaying the range
message supplied by that utility.

Source: SWS537.RPG lines 214-246 (temporary date built as
year/month + day 01; CALL 'SGM525' with validity flag; CALL 'DAT506'
with validity flag and message area).

### BR-009: Past months are blocked unless a still-active schedule record exists

If the entered year/month is earlier than the current month, the
program scans the web schedule data from that month onward and looks
for any record whose schedule write date is later than today. Only when
such a record exists is the past month accepted; otherwise error 09
("Past Month Schedule not allowed to View/Input !") is raised. The scan
runs to the end of the file with no month boundary inside the loop
(see Known Gaps, defect 6).

Source: SWS537.RPG lines 249-256 (IF year/month < current year/month:
EXSR CHKACT; reject when the active-record flag is off) and lines
273-285 (subroutine CHKACT, added per change marker 13123 "Allow mtd if
remove date > sys date").

### BR-010: The school/store must not be blank (zero)

A zero school/store number is rejected with error 06.

Source: SWS537.RPG lines 260-264 (IF school = 0: ERR,6 message,
highlight the school area, return to screen).

### BR-011: The store existence check is driven by the store-table chain

When the school/store number is non-zero, the store table is chained
on that number. As written, a CHAIN HIT raises error 04 ("School/Store
not exist, please check !") and stops processing, while the
not-authorised check (BR-012) runs only when the chain MISSES. This
condition is inverted relative to the message it raises -- flagged as
an anomaly in Known Gaps (defect 2).

Source: SWS537.RPG lines 154-162 (subroutine CHKSTR: CHAIN TBLSTR,
if-chain-hit: ERR,4 message and stop; else: continue to the access
check).

### BR-012: School access authority is checked by SGM527

The school access authority program is called with the user's internal
number and a school number, returning 'Y' (authorised) or 'N'
(not authorised). Authorised clears the school error state; not
authorised raises error 05 ("You are not authorised to access this
school."). As written, the school number passed is the one left in the
user's default-school record by the start-up default lookup, not the
school number currently entered on the screen (see Known Gaps, defect
3). The staged SGM527 source grants 'Y' when the user-school pair is
NOT present in the school-user restriction file, or when the user has
chain ('C') authority in the sales team/staff file and the school is
flagged in the school transaction table.

Source: SWS537.RPG lines 165-175 (CALL 'SGM527' PARM user number /
school number / result; if 'Y' clear error state, else ERR,5 and
stop); SGM527.rpg lines 44-77 (entry parameters; restriction-file
chain; staff-file 'C' authority loop with school-transaction-table
chain).

### BR-013: Accept routes to the existing- or the new-schedule program

On Cmd 07 (Accept) the combination is validated (BR-007 to BR-012),
then the web schedule data file is chained on the key upload
year/month + fixed school identifier (1) + school/store number. When a
record is found, the existing-schedule program is called in "existing"
mode (a mode flag set to 'A' is passed to it). When no record is
found, the new-schedule program is called in "new" mode (the mode flag
is set to 'B' locally but is not passed as a parameter to that
program). After the called program returns, control comes back to the
entry screen.

Source: SWS537.RPG lines 109-136 (second EXSR VALIDV; if Accept not
pressed return to screen; key list of the three key fields; CHAIN
schedule file; found: flag 'A' + CALL 'SWS538' with flag; not found:
flag 'B' + CALL 'SWS539' without flag; GOTO START).

### BR-014: The error message and error highlights are cleared before every screen display

Before each display of the entry screen, the program clears the year/
month and school error-highlight conditions (indicators 21 through 27
via a bulk move) and blanks the error message area, so a stale error
is never shown twice.

Source: SWS537.RPG lines 71-73 (EXFMT SCRN1 followed by MOVEA of
'0000000' over indicators 21-27 and blanking of the error area). Note:
the staged display file contains no condition codes that consume these
highlights (see Known Gaps, defect 10).

### BR-015: The module performs no master-data update itself

The staged screen program contains no write, update, delete or clear
operation on any database file. All schedule data is created or
maintained by the called schedule programs (SWS538 / SWS539, not
staged). Cmd 01 (Return) ends the session immediately.

Source: SWS537.RPG -- no UPDATE/DELET/DELETED/CLEAR operations in the
active code; lines 75 and 140-143 (Cmd 01 / END tag: end program).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Web New Classes Schedule Entry] --> B[Controller: school user access check via SGM580 group SCH level 1 program SWS537]
    B --> C{Access granted}
    C -- not granted --> Z[End of program]
    C -- granted --> D[Start screen program: set defaults]
    D --> E[Upload year-month = current month]
    D --> F[School = user default school, fixed identifier = 1]
    E --> G[Show entry screen, clear previous errors]
    F --> G
    G --> H{Command entered}
    H -- Cmd 01 Return --> Z
    H -- Cmd 02 Search Store --> I[Store search popup, adopt returned school number, show store name]
    I --> G
    H -- Cmd 03 View Active Records --> J[Validate year-month and school]
    J -- validation failed --> G
    J -- validation passed --> K[Call view active records program]
    K --> G
    H -- Cmd 07 Accept --> L[Validate year-month and school]
    L -- validation failed --> G
    L -- validation passed --> M{Schedule record exists for month and school}
    M -- exists --> N[Call existing schedule program, mode A]
    M -- not exists --> O[Call new schedule program, mode B]
    N --> G
    O --> G
```

## 6. Validation Rules

| # | Field / Condition | Rule | Error raised | Message text (as in source) |
|---|---|---|---|---|
| 1 | Upload year/month | Must not be zero | 01 | Teacher Payment YYYYMM must not be blank ! (wording is copy/paste residue) |
| 2 | Upload year/month | Must be a valid calendar year/month (day forced to 01, checked by the date-validity program) | 02 | Year/Month must be in YYYYMM format. |
| 3 | Upload year/month | Must be within the permitted year range (checked by the year-range utility; message supplied by that utility) | (utility message) | Unable to determine from source code (DAT506 not staged) |
| 4 | Upload year/month vs current month | If earlier than the current month, a schedule record with a write date after today must exist from that month onward | 09 | Past Month Schedule not allowed to View/Input ! |
| 5 | School/store | Must not be zero | 06 | School must not be blanks ! |
| 6 | School/store vs store table | As written: a store-table chain HIT raises the not-exist error (inverted condition -- defect 2) | 04 | School/Store not exist, please check ! |
| 7 | User vs school access authority | SGM527 must return 'Y'; as written the check uses the default-school record's number, not the entered school (defect 3) | 05 | You are not authorised to access this school. |

Validation order (subroutine VALIDV, SWS537.RPG lines 208-269):
year/month non-zero -> calendar validity -> year range -> past-month
guard (only when earlier than current month) -> school non-zero ->
store check (existence chain + access authority). Each failure writes
its message to the red error line (row 20 of the screen), sets the
year/month or school highlight condition, and returns to the screen.

## 7. Data Entities

- Web class schedule data (SGMWSD) -- the web schedule records, looked
  up on upload year/month + school identifier + school number; also
  scanned for the past-month active-record guard.
- Store table (TBLSTR) -- store numbers and store names; used for the
  store name display and the existence chain.
- School user access default (SCHUALL1) -- per-user school access
  records with a default flag; used for the default school.
- Screen header control (MENUCTL) -- screen header control records,
  chained with key 1 at start-up (shared control file).
- School user restriction file (SCHUAL) and sales team/staff file
  (MKTSLP) plus school transaction table (TBLSTX) -- used inside the
  staged SGM527 access-authority program (see BR-012).

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user access check (called by the CL controller) | Available (CTLSRC) |
| DAT508 | System date with century (on-screen date) | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD at start-up; YMD to DMY in validation) | Available (CTLSRC) |
| SGM526 | Store search popup (Cmd 02); returns a school/store number | Available (_SUBPROGRAMS per README; staged copy is a 3-line placeholder, logic Unable to determine from source code) |
| SGM525 | Date validity check on the entered year/month (day forced to 01) | Not found |
| DAT506 | Permitted year-range check on the entered year/month; supplies its own error message | Not found |
| SGM527 | School access authority check (user number + school number -> Y/N) | Available (_SUBPROGRAMS, full staged source) |
| SWS550 | View active schedule records (Cmd 03) | Not found |
| SWS538 | Existing web schedule entry (Cmd 07, record found; receives a mode flag 'A') | Not found |
| SWS539 | New web schedule entry (Cmd 07, record not found) | Not found |

### Database Files Used

| File | Access | Role | Availability |
|---|---|---|---|
| SWS537FM | Workstation | The entry screen (record format SCRN1) | Available (staged in this module folder) |
| MENUCTL | Disk, keyed | Screen header control, chained with key 1 | Available (CTLSRC) |
| TBLSTR | Disk, keyed | Store table: store name display and existence chain | Available (MMSRC) |
| SCHUALL1 | Disk, keyed | User school access records with default flag; default school lookup | Not found (definition not staged) |
| SGMWSD | Disk, keyed | Web class schedule data: existence lookup, past-month active-record scan | Not found (definition not staged) |

## 9. Security and Authorization

Two levels of authorization are present in the staged source:

1. Entry access (CL controller). The controller retrieves the
   user's profile name, calls the school user access check with
   ('SCH', profile, minimum level 1, internal number returned, user
   level returned, 'SWS537', cancel code, store number returned,
   special level returned). If the cancel code is not 'OK' the
   controller ends; otherwise it calls the screen program with the
   returned internal user number as its single parameter. The program
   name passed to the check is its own name 'SWS537' (no cross-naming
   quirk).
2. School-level access (inside the screen program, on every
   validation). The school access authority program SGM527 is called
   with the user's internal number and a school number; a result other
   than 'Y' stops processing with the "not authorised" message.

There is no batch-job authorization path (no batch job is submitted).
IBM i object authority on the programs and files applies as a baseline.

## 10. Error Messages

The source carries a ten-entry error message table (O-section,
messages 01 to 10).

| No. | Message text (verbatim) | Used by active code |
|---|---|---|
| 01 | Teacher Payment YYYYMM must not be blank ! | Yes (blank year/month) -- wording is copy/paste residue |
| 02 | Year/Month must be in YYYYMM format. | Yes (calendar-invalid year/month) |
| 03 | School not exist, please check ! | No (dead; superseded by 04/06) |
| 04 | School/Store not exist, please check ! | Yes (store-table chain hit -- inverted condition, defect 2) |
| 05 | You are not authorised to access this school. | Yes (access authority 'N') |
| 06 | School must not be blanks ! | Yes (zero school) |
| 07 | Course Unit Code must not be blanks ! | No (dead; residue from another module variant) |
| 08 | Course Unit Code not exist, please check ! | No (dead; residue from another module variant) |
| 09 | Past Month Schedule not allowed to View/Input ! | Yes (past month without active record) |
| 10 | Only Past Upload Yr/Mth records allowed to COPY/VIEW ! | No (dead; residue from another module variant) |

In addition, the year-range utility (DAT506, not staged) writes its own
message text into the error area when the range check fails; that text
is Unable to determine from source code.

## 11. Known Gaps and Business Risks

Defects and anomalies found in the staged source (as found, not
corrected):

1. Copy/paste residue in error 01: the blank year/month message reads
   "Teacher Payment YYYYMM must not be blank !" although this module
   is the class schedule entry; the header description also carries
   the older label "WMT New Classes Schedule Entry".
2. Inverted store existence logic: in CHKSTR a store-table CHAIN HIT
   raises "School/Store not exist" (error 04) and stops, while the
   access-authority check runs only on a chain MISS. As written, a
   store that IS in the table is rejected as not existing, and a store
   that is NOT in the table proceeds to the authority check.
3. Wrong school in the authority check: SGM527 receives the school
   number of the user's default-school record (the value left by the
   start-up default lookup), not the school number entered on the
   screen. The authorization decision can therefore refer to a
   different school than the one being processed.
4. Store name population inverted: the store name is copied from the
   store table only when the chain MISSES (both in the default-school
   lookup and the Cmd 02 search); on a hit the name is blanked. The
   name field therefore tends to show blank or stale values.
5. Cmd 03 view receives no year/month: the parameter line passing the
   upload year/month to the view program is commented out, so the
   "View Active Records" screen is driven by user + identifier +
   school only.
6. Past-month guard scans without month boundary: the active-record
   scan starts at the entered month but reads to the end of the file;
   a future write date on ANY record at or after that month (including
   later months) opens the gate.
7. Dead GOTO START: the accept path contains two consecutive return-to-
   screen operations; the second is unreachable.
8. Wrong subroutine header: the active-record check subroutine carries
   the header comment of the store check ("validates if store number
   entered exist in TBLSTR") -- copy/paste residue.
9. Dead error messages 03, 07, 08 and 10 are defined but never raised
   by the active code.
10. The year/month and school error-highlight conditions are set and
    cleared by the program, but the staged display file contains no
    condition codes that consume them; the visible effect of the
    highlights is Unable to determine from source code. The display
    file's roll-up/roll-down keys are defined but not handled by the
    program.
11. Several working fields used by the active code (date-conversion
    temporaries, the search-program return fields, the year-range
    check message flag, the access result field, the schedule mode
    flag, the fixed school identifier) have no visible declaration in
    the staged I-specs; their definitions come from the unstaged file
    descriptions (SGMWSD, TBLSTR, SCHUALL1) or are not visible in the
    staged copy -- Unable to determine from source code.
12. Commented-out predecessor code: an earlier draft of the school
    check (direct chain to the school user restriction file with its
    own indicator test) is commented out at lines 163-164; the
    restriction file itself is no longer opened by this program (its
    file spec is commented out at line 17) and is now consulted inside
    SGM527. No column-7 '-' commented-out code exists in this file
    (ground truth: 0).

Missing sources (behaviour Unable to determine from source code):
SWS538, SWS539, SWS550 (the three downstream schedule programs), SGM525
(date validity), DAT506 (year range), SGMWSD and SCHUALL1 file
definitions; SGM526 staged copy is a 3-line placeholder.

## 12. Considerations for Modernisation

- Fixed-format OPM RPG with indicator-driven control flow and GOTOs;
  the screen loop and the four command branches would map naturally to
  a modernized menu-driven flow with a single validated transition.
- Four separate date utilities (DAT508, DAT507, SGM525, DAT506) could
  be replaced by native date data types and one calendar check.
- The inverted chain-hit conditions (defects 2 and 4) are a
  maintenance trap for any rewrite: they must be consciously
  re-implemented or corrected in consultation with business.
- The authority check referring to the default school rather than the
  entered school (defect 3) should be a named, tested rule in any
  modernization.
- The family of SWS5xx web-schedule entry screens shares the copy/
  paste residue seen here (error 01 wording, dead messages); a common
  validation service would remove the duplication.
- The 24x80 5250 display (single screen, command fields, protected
  entry fields) would be re-presented in a modern UI; the underlying
  rules BR-001 to BR-015 are the migration baseline.

## 9. User Stories

# Web New Classes Schedule Entry

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the Web New Classes
Schedule Entry module (menu S706: controller SWS537CL, interactive
program SWS537, display file SWS537FM). It is one of four module
documents; the companion documents are the Business Rules Wiki, the
ERD, and the Complete Functional Specification (which embeds these
stories in full). Stories are in plain business language; every
acceptance criterion is traceable to the staged source in
01_SOURCE_FILE\SWS537CL_Web_New_Classes_Schedule_Entry. Where the
staged source cannot prove a behaviour, the criterion reads exactly
"Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | Web New Classes Schedule Entry (S No 706) |
| Primary Program | SWS537 (interactive RPG, 298 lines staged) |
| Controller | SWS537CL (CL, 31 lines staged) |
| Menu | Music School Administration, option "Web New Classes Schedule Entry" |
| Access Level | School user group 'SCH', minimum access level 1 (SGM580 check in the controller) |
| Source Files | SWS537CL.CLP, SWS537.RPG, SWS537FM.DSPF (staged); SGM527.rpg (staged sub-program, read for the access check) |
| Batch jobs | None -- all processing is interactive |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entering the Module | US-001 |
| Epic 2: Selecting the School or Store | US-002, US-003 |
| Epic 3: Viewing and Routing the Schedule | US-004, US-005 |
| Epic 4: Leaving the Module | US-006 |

## How to Access This Module

The user selects menu option "Web New Classes Schedule Entry" (S No
706) in the Music School Administration menu. The controller performs
the school-user access check (group 'SCH', minimum level 1, program
name 'SWS537'); on success the entry screen is displayed with the
current date and time, the upload year/month defaulted to the current
month, and the school/store defaulted to the user's default school.
All work runs in the same interactive job; no batch job is submitted.

## Epic 1: Entering the Module

### US-001 | Open the Web New Classes Schedule Entry Screen

As a school administration user, I want to open the web schedule entry
screen with my current month and my default school already filled in,
so that I can start entering or checking a month's class schedule
without re-keying basics.

Acceptance criteria:

- Only a user who passes the school-user access check (group 'SCH',
  minimum level 1, program name 'SWS537') can reach the screen; a
  failed check ends the module before any screen is shown.
- The screen shows the title "Web New Classes Schedule Entry", the
  current date and the current time.
- The upload year/month field contains the current month (YYYYMM) by
  default and is a protected (non-overwrite) entry field.
- The school/store field contains the user's default school (the first
  'Y' default record in the user's school access file); when the user
  has no default school the field is zero and the store name line is
  blank.
- A fixed internal school identifier of 1 ("Main School") is held by
  the program and travels with every lookup and hand-off, though it is
  not displayed.
- Any error message left from the previous screen display is cleared
  before the screen is shown.

## Epic 2: Selecting the School or Store

### US-002 | Pick a School or Store by Search

As a school administration user, I want to search for a school or
store and have the result placed on the entry screen, so that I do not
have to remember the three-digit school numbers.

Acceptance criteria:

- Pressing Cmd 02 clears the current school number and store name and
  opens the store search program (called with the user's internal
  number).
- When the search returns a non-zero school number, that number is
  placed in the school/store field on the entry screen.
- When the search returns zero (no selection), the school field stays
  at zero.
- The store name is then looked up in the store table for display.
  (As written, the name is copied from the table only when the lookup
  misses and is blanked when it hits -- see Known Gaps.)
- Control returns to the entry screen after the search.
- The look-and-feel and selection rules of the search screen itself
  are Unable to determine from source code (the staged SGM526 copy is
  a placeholder).

### US-003 | Key In the Upload Year/Month and School

As a school administration user, I want to key in the upload
year/month and the school/store and get an immediate, specific error
when a value is wrong, so that I cannot hand an invalid combination to
the schedule entry screens.

Acceptance criteria:

- A blank (zero) upload year/month is rejected with the error "Teacher
  Payment YYYYMM must not be blank !" (source wording; the "Teacher
  Payment" wording is copy/paste residue) and the year/month area is
  highlighted.
- A year/month that is not a real calendar year/month is rejected with
  "Year/Month must be in YYYYMM format." (the day is internally forced
  to 01 for the check).
- A year/month outside the permitted year range is rejected with the
  message supplied by the year-range utility; that message text is
  Unable to determine from source code (utility not staged).
- A school/store of zero is rejected with "School must not be blanks
  !".
- As written, a store number that IS found in the store table is
  rejected with "School/Store not exist, please check !" (inverted
  condition -- see Known Gaps); the school access authority check runs
  on the other branch.
- If the access authority program returns not-authorised for the
  checked school, the error "You are not authorised to access this
  school." is shown and processing stops at the screen. (As written the
  check passes the default-school record's number, not the entered
  number -- see Known Gaps.)
- The store name line shows the store name brought from the store
  table where the (inverted) lookup logic permits it.

## Epic 3: Viewing and Routing the Schedule

### US-004 | View the Active Schedule Records

As a school administration user, I want to view the active schedule
records for the entered school before I accept the month, so that I
can confirm what is already live.

Acceptance criteria:

- Pressing Cmd 03 runs the full validation (year/month and school
  rules) first; on any validation failure the screen is re-displayed
  with the error and the view does not run.
- When valid, the view program is called with the user's internal
  number, the fixed school identifier (1) and the school/store number;
  the upload year/month is NOT passed (that parameter line is
  commented out in the source).
- After the view program returns, control comes back to the entry
  screen.
- The content and layout of the view screen are Unable to determine
  from source code (program not staged).

### US-005 | Accept and Proceed to the Schedule Entry Screen

As a school administration user, I want to accept the month and school
combination and be taken to the right schedule entry screen
(existing or new), so that the schedule for that month is created or
updated in the correct mode.

Acceptance criteria:

- Pressing Cmd 07 (Accept) runs the full validation; on any failure
  the screen is re-displayed with the error and no program is called.
- A past month (earlier than the current month) is accepted only when
  at least one web schedule record at or after that month has a
  schedule write date later than today; otherwise the error "Past
  Month Schedule not allowed to View/Input !" is shown.
- The web schedule data is looked up on the key upload year/month +
  fixed school identifier (1) + school/store number.
- When a record is found, the existing-schedule program is called in
  "existing" mode (mode flag 'A' is passed to it).
- When no record is found, the new-schedule program is called (a mode
  flag 'B' is set locally but not passed to that program).
- After the called program returns, control comes back to the entry
  screen so the user can process another month or return.
- The screens and processing of both called schedule programs are
  Unable to determine from source code (not staged).

## Epic 4: Leaving the Module

### US-006 | Return Without Saving

As a school administration user, I want to leave the module at any
time without side effects, so that I can abort a session safely.

Acceptance criteria:

- Pressing Cmd 01 (Return) ends the program immediately.
- The module performs no write, update or delete on any database file
  itself; nothing is saved when the user returns.

## Known Gaps and Business Risks

- The three downstream programs (view, existing schedule, new
  schedule) are not staged: their screens, validations and data
  effects are Unable to determine from source code.
- The store existence logic is inverted as found in source (a chain
  hit raises the "not exist" error), and the store name is populated
  only on a chain miss; both are flagged in the Business Rules Wiki
  (Known Gaps, defects 2 and 4) and are business risks if the screens
  are relied on for store feedback.
- The school access authority check receives the default-school
  record's number rather than the entered school number (defect 3);
  authorization may be decided for a different school.
- The Cmd 03 view receives no year/month (the parameter is commented
  out); the "active records" view is not month-scoped from this
  screen.
- The past-month guard scan has no month boundary: any future-dated
  record from the entered month onward (including later months) opens
  the gate.
- The staged SGM526 (store search) copy is a 3-line placeholder; its
  behaviour is Unable to determine from source code. SGM525 and DAT506
  are not staged at all.

## Considerations for Modernisation

- A modern flow would key the month and school once, validate with
  clear field-level messages (native date types replacing the four
  date utilities), and deep-link straight to the existing/new schedule
  screen with an explicit mode parameter in both directions.
- The inverted chain conditions and the authority-check school
  mismatch should be re-specified and regression-tested before any
  rewrite.
- The store search should return the store name together with the
  number, removing the second (currently inverted) lookup.
- The month parameter for the active-records view should be a named,
  tested part of the interface rather than a commented-out line.

## 9A. Embedded ERD (Business View)

# Web New Classes Schedule Entry

## Entity Relationship Diagram (Business View)

> **Module:** Web New Classes Schedule Entry (SWS537CL / SWS537)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SGMWSD, TBLSTR, SCHUALL1, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Web Class Schedule Data | SGMWSD | Upload year/month + school identifier + school number (inferred from the lookup key; definition not staged) | Chained for the existence lookup that routes Accept to the existing- or new-schedule program; scanned from the entered month for the past-month active-record guard (schedule write date vs today) |
| Store Table | TBLSTR | Store number (inferred; definition not staged locally) | Store name display after default lookup and store search; existence chain in the school validation |
| School User Access Default | SCHUALL1 | User internal number (inferred; definition not staged) | Start-up default school: first record with default flag 'Y' for the user |
| Screen Header Control | MENUCTL | Header control key (chained with key 1) | Screen header display control (shared control file, Available CTLSRC) |

Indirectly, the school access authority program SGM527 (staged
sub-program) also accesses the school user restriction file (SCHUAL),
the sales team/staff file (MKTSLP) and the school transaction table
(TBLSTX); those files are not accessed directly by this module and are
not part of the main diagram.

## 2. ERD Diagrams

### Figure 1 -- Module Entity Relationships

> **Figure 1 -- ERD (Business View)**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    WEB_SCHEDULE_DATA {
        numeric UPLOAD_YEAR_MONTH "YYYYMM of the schedule upload, key field 1"
        numeric SCHOOL_IDENTIFIER "fixed identifier 1, Main School, key field 2"
        numeric SCHOOL_NUMBER "school or store number, key field 3"
        date SCHEDULE_WRITE_DATE "date the schedule record was written"
    }
    STORE_TABLE {
        numeric STORE_NUMBER "store number, key"
        string STORE_NAME "store display name"
    }
    SCHOOL_USER_ACCESS {
        numeric USER_INTERNAL_NUMBER "internal user number, key"
        numeric SCHOOL_NUMBER "school number the record refers to"
        string DEFAULT_FLAG "Y when this is the users default school"
    }
    SCREEN_HEADER_CONTROL {
        numeric HEADER_KEY "control record key 1"
    }
    SCHOOL_USER_ACCESS ||--o| STORE_TABLE : "defaults to"
    SCHOOL_USER_ACCESS ||--o{ WEB_SCHEDULE_DATA : "enters schedules for"
    WEB_SCHEDULE_DATA }o--|| STORE_TABLE : "published for"
```

All relationships are inferred from the program's lookup and default
logic; no keyed file definition for SGMWSD or SCHUALL1 is staged, so
no relationship is proven by a physical key definition.

## 3. Entity Definitions

### 3.1 Web Class Schedule Data (SGMWSD)

The web class schedule records, i.e. the schedule data destined for
upload to the school web site. File definition not staged; fields
below are inferred from the program's usage (lookup key and the
past-month scan).

| Field | Type | Business meaning |
|---|---|---|
| UPLOAD_YEAR_MONTH | numeric, 6-digit YYYYMM (inferred) | The month the schedule is uploaded under; first key field |
| SCHOOL_IDENTIFIER | numeric (inferred) | Fixed school identifier; always 1 ("Main School") from this module; second key field |
| SCHOOL_NUMBER | numeric, 3-digit (inferred) | The school/store the schedule belongs to; third key field |
| SCHEDULE_WRITE_DATE | date, YYYYMMDD (inferred) | Date the record was written; compared with today in the past-month active-record guard |

Full record layout: Unable to determine from source code (SGMWSD
definition not staged).

### 3.2 Store Table (TBLSTR)

The shared store table holding store numbers and store names. Known
available in BIBASSRC/MMSRC; the local definition is not staged, so
fields are inferred from usage.

| Field | Type | Business meaning |
|---|---|---|
| STORE_NUMBER | numeric, 3-digit (inferred) | Store/school number; the chain key used by this module |
| STORE_NAME | character, up to 35 (inferred) | Store display name shown on the entry screen |

Other fields of the shared table: Unable to determine from source
code (definition not staged locally).

### 3.3 School User Access Default (SCHUALL1)

Per-user school access records used to find the user's default
school. File definition not staged; fields inferred from usage.

| Field | Type | Business meaning |
|---|---|---|
| USER_INTERNAL_NUMBER | numeric (inferred) | The user's internal number; the file is positioned by SETLL on this value |
| SCHOOL_NUMBER | numeric (inferred) | The school the access record refers to |
| DEFAULT_FLAG | 1 character (inferred) | 'Y' when this record is the user's default school |

Other fields: Unable to determine from source code (definition not
staged).

### 3.4 Screen Header Control (MENUCTL)

Shared screen header control file (known available in BIBASSRC/CTLSRC).
Chained at start-up with key 1 to drive the screen header display.
Field layout: standard screen header control record; Unable to
determine from source code (definition not staged locally).

## 4. Relationship Descriptions

- School User Access Default "defaults to" Store Table (one-to-zero-or-
  one, inferred): the default lookup takes the user's default school
  number and chains the store table to bring the store name; the store
  table is the master for the number.
- School User Access Default "enters schedules for" Web Class Schedule
  Data (one-to-many, inferred): a user's access to a school gates the
  schedule work (access authority check plus default school); many
  schedule records can exist for the schools a user may access.
- Web Class Schedule Data "published for" Store Table (many-to-one,
  inferred): each schedule record carries a school/store number that
  references the store table.

## 5. Key Design Notes

- SGMWSD is accessed two different ways by one program: an exact
  three-key chain (upload year/month + identifier + school) for the
  Accept routing, and a SETLL on the year/month alone followed by a
  forward read to end-of-file for the past-month active-record guard.
  The scan has no month boundary inside the loop, so records of later
  months can also satisfy the guard (documented defect).
- TBLSTR is chained three times by this module (default name, search
  name, existence check). In the two name lookups the name is copied
  only when the chain MISSES and blanked when it hits; in the
  existence check a chain HIT raises the "not exist" error. All three
  usages are inverted relative to their business intent (documented
  defects).
- SCHUALL1 is read sequentially (SETLL + READ) rather than chained;
  the first record with default flag 'Y' wins, and the school number
  of that record is what is later passed to the access authority
  program (documented defect: the entered school is not the one
  checked).
- The display file (SWS537FM) is presentation only and is not modelled
  as a persistent entity.
- SGM527's internal files (SCHUAL, MKTSLP, TBLSTX) form a separate
  authority-check structure owned by that sub-program.

## 6. Known Gaps and Migration Notes

- SGMWSD and SCHUALL1 definitions are not staged: every key and type
  above for these two files is inferred from program usage and is
  Unable to determine from source code at definition level.
- TBLSTR is known available (MMSRC) but its local definition is not
  staged; the two fields shown are inferred from usage.
- The mode flag ('A' existing / 'B' new) is a working value of this
  program that is passed to the existing-schedule program; whether a
  corresponding field exists on SGMWSD is Unable to determine from
  source code.
- For a migration, the schedule data needs a defined key (month,
  identifier, school) and a write-date index to make the active-record
  guard a bounded query instead of an open-ended forward scan.

## Diagram File Index

| Figure | File name | Status | Mermaid source |
|---|---|---|---|
| Figure 1 -- ERD (Business View) | diagrams/fig4_erd.jpg | to be rendered separately | Section 2 of this document |

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD built from staged source (S No 706, batch 11): SWS537CL.CLP, SWS537.RPG, SWS537FM.DSPF; SGM527.rpg staged sub-program read for the authority-check context |

## 10. Validation Rules

| # | Field / Condition | Rule | Error | Message (verbatim from source) |
|---|---|---|---|---|
| 1 | Upload year/month | Must not be zero | 01 | Teacher Payment YYYYMM must not be blank ! (copy/paste residue) |
| 2 | Upload year/month | Valid calendar year/month (day forced to 01; checked by SGM525) | 02 | Year/Month must be in YYYYMM format. |
| 3 | Upload year/month | Within the permitted year range (checked by DAT506) | (utility message) | Unable to determine from source code |
| 4 | Upload year/month vs current month | Earlier month requires an active record (schedule write date after today) from that month onward | 09 | Past Month Schedule not allowed to View/Input ! |
| 5 | School/store | Must not be zero | 06 | School must not be blanks ! |
| 6 | School/store vs store table | As written: chain hit raises the not-exist error (inverted -- 23.2 obs 2) | 04 | School/Store not exist, please check ! |
| 7 | User vs school access authority | SGM527 must return 'Y' (as written, checked against the default-school record's number -- 23.2 obs 3) | 05 | You are not authorised to access this school. |

Validation order is fixed: year/month non-zero, calendar validity,
year range, past-month guard (only when earlier than the current
month), school non-zero, store check. Every failure stops at the
screen with the message on the red error line and the corresponding
highlight condition set.

## 11. Business Objects

| Business Object | Carrier | Description |
|---|---|---|
| Upload year/month | Screen field (6-digit numeric YYYYMM) | The month the class schedule will be published under; defaulted to the current month |
| School / store | Screen field (3-digit numeric) | The school/store the schedule belongs to; defaulted to the user's default school |
| Store name | Screen field (output, up to 35 characters) | Display name of the store from the store table |
| Fixed school identifier | Program working value (numeric, always 1) | "Default to Main School"; part of the schedule lookup key and passed to all called programs |
| Schedule mode flag | Program working value ('A' existing / 'B' new) | Derived from the schedule-record existence lookup; 'A' is passed to the existing-schedule program |
| Error message | Screen field (output, 60 characters, red) | The raised error text for the current failed validation |
| System date / time | Screen fields (output) | Displayed at start-up; the date also drives the current month default and the past-month guard comparison |

## 12. Database Analysis

### 12.1 Web Class Schedule Data (SGMWSD)

Keyed file (definition not staged; key inferred from usage: upload
year/month + school identifier + school number). Two access patterns
in this module: exact chain for the Accept routing decision, and
SETLL-on-month plus forward read for the past-month guard. Read-only
in this module.

### 12.2 Store Table (TBLSTR)

Keyed on store number (inferred; known available in BIBASSRC/MMSRC,
local definition not staged). Chained three times: default school
name, search school name, and the existence check. Read-only.

### 12.3 School User Access Default (SCHUALL1)

Keyed on user internal number (inferred; definition not staged).
Accessed by SETLL + sequential READ to find the first record with
default flag 'Y'. Read-only.

### 12.4 Screen Header Control (MENUCTL)

Shared control file (known available in BIBASSRC/CTLSRC). Chained once
at start-up with key 1 for the screen header. Read-only.

### 12.5 ERD Diagram

> **Figure 4 -- ERD (Business View)**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    WEB_SCHEDULE_DATA {
        numeric UPLOAD_YEAR_MONTH "YYYYMM of the schedule upload, key field 1"
        numeric SCHOOL_IDENTIFIER "fixed identifier 1, Main School, key field 2"
        numeric SCHOOL_NUMBER "school or store number, key field 3"
        date SCHEDULE_WRITE_DATE "date the schedule record was written"
    }
    STORE_TABLE {
        numeric STORE_NUMBER "store number, key"
        string STORE_NAME "store display name"
    }
    SCHOOL_USER_ACCESS {
        numeric USER_INTERNAL_NUMBER "internal user number, key"
        numeric SCHOOL_NUMBER "school number the record refers to"
        string DEFAULT_FLAG "Y when this is the users default school"
    }
    SCREEN_HEADER_CONTROL {
        numeric HEADER_KEY "control record key 1"
    }
    SCHOOL_USER_ACCESS ||--o| STORE_TABLE : "defaults to"
    SCHOOL_USER_ACCESS ||--o{ WEB_SCHEDULE_DATA : "enters schedules for"
    WEB_SCHEDULE_DATA }o--|| STORE_TABLE : "published for"
```

The full ERD (entity overview, definitions, relationships, design
notes) is embedded in Section 9A.

## 13. Data Flow

1. User's internal number: menu -> CLP (returned by SGM580) -> screen
   program parameter; from there passed to the store search, the
   access authority check, the view program and both schedule entry
   programs.
2. Upload year/month: keyed or defaulted on the screen -> validation
   (calendar, range, past-month guard) -> schedule lookup key ->
   passed to the called schedule programs (NOT passed to the view
   program; that parameter is commented out).
3. School/store: defaulted (user's default school record) or searched
   (store search result) -> validation (store table, access authority)
   -> schedule lookup key -> passed to the called programs. Note the
   access authority check consumes the default-school record's number
   as written, not the entered number.
4. Fixed school identifier (1): set at start-up -> schedule lookup key
   -> passed to the view and both schedule entry programs.
5. Schedule write dates (SGMWSD): read during the past-month guard and
   compared with today's system date.
6. Store names (TBLSTR): read for display after the default lookup and
   after the store search (inverted condition as found).

## 14. User Interface Analysis

### 14.1 SCRN1 -- the entry screen (24 x 80)

| Area | Content | Type |
|---|---|---|
| Row 1, col 2 | 'SWS537' (program ID label, high intensity) | output |
| Row 1, col 18 | Screen header control line (from MENUCTL) | output |
| Row 2, col 18 | 'Web New Classes Schedule Entry' (title) | output |
| Row 1, col 65 / col 71 | 'Date:' label and the system date (yellow, high intensity, displayed as space-separated day/month/year groups) | output |
| Row 2, col 65 / col 71 | 'Time:' label and the system time | output |
| Row 7, col 13 / col 34 | 'Web Upload Yr/Mth..:' label and the upload year/month entry field (6 digits, zero decimals, protected/cyan, edit code zero-filled) | input |
| Row 7, col 41 | '( YYYYMM )' format hint | output |
| Row 9, col 13 / col 34 | 'School / Store ....:' label and the school/store entry field (3 digits, protected/cyan, zero-filled) | input |
| Row 9, col 38 | Store name (up to 35 characters, blue) | output |
| Row 20, col 12 | Error message (60 characters, red) | output |
| Row 21, col 2 | Screen header control line 2 (from MENUCTL) | output |
| Row 22, col 2 / col 28 / col 53 | 'Cmd 01 = Return', 'Cmd 02 = Srch Store', 'Cmd 03 = View Active Records' legends | output |
| Row 23, col 65 | 'Cmd 07 = Accept' legend (red) | output |
| Command fields | Cmd 01, Cmd 02, Cmd 03 and Cmd 07 command-entry fields; roll-up (88) and roll-down (89) keys are defined but not handled by the program | input |

The screen uses input-defaults handling (keyed input overrides file
data) and places system messages at row 24. The year/month and school
highlight conditions set by the program (indicators 21 and 22) are not
consumed by any condition code in the staged display file.

## 15. Reports

No report is produced by the staged source: there is no printer file
in the module folder and the program issues no print operation. The
display file carries the generic print capability keyword, but nothing
in the staged program triggers it. Whether the downstream (unstaged)
schedule or view programs produce any report is Unable to determine
from source code.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Parameters (in order) | Purpose | Staging |
|---|---|---|---|---|
| SGM580 | SWS537CL | 'SCH', profile, 1, internal number (ret), user level (ret), 'SWS537', cancel code (ret), store number (ret), special level (ret) | School user access check | Available (CTLSRC) |
| SWS537 | SWS537CL | internal user number | The screen program | Available (this module) |
| DAT508 | SWS537 | on-screen date field (ret) | System date with century | Available (CTLSRC) |
| DAT507 | SWS537 (2 call sites) | date in (80), format in (3), format out (3), date out (80) | Date format conversion (DMY to YMD at start-up; YMD to DMY in validation) | Available (CTLSRC) |
| SGM526 | SWS537 | user internal number, school number (ret) | Store search (Cmd 02) | _SUBPROGRAMS per README; staged copy is a 3-line placeholder |
| SGM525 | SWS537 | date (DMY, 80), validity flag (ret, 1) | Calendar validity of the entered year/month (day 01) | Not found |
| DAT506 | SWS537 | date (DMY, 80), validity flag (ret, 1), message area (ret) | Permitted year-range check | Not found |
| SGM527 | SWS537 | user internal number, school number, result (ret, 1) | School access authority ('Y'/not) | Available (_SUBPROGRAMS, full source) |
| SWS550 | SWS537 | user internal number, fixed identifier, school number (year/month parameter commented out) | View active records (Cmd 03) | Not found |
| SWS538 | SWS537 | user internal number, year/month, fixed identifier, school number, mode flag 'A' | Existing schedule entry (record found) | Not found |
| SWS539 | SWS537 | user internal number, year/month, fixed identifier, school number | New schedule entry (record not found) | Not found |

### 16.2 Display Files

| Display file | Used by | Note |
|---|---|---|
| SWS537FM | SWS537 | Staged in this module folder; single record format SCRN1 (65 lines) |
| SGM526FM | SGM526 (not this module's screen) | Listed as staged in _SUBPROGRAMS README; not analyzed for this module |

## 17. Error Handling

- The program carries a ten-entry error message table (messages 01 to
  10; see Section 10 of the embedded Business Rules Wiki for the full
  table with verbatim texts). Active code raises messages 01, 02, 04,
  05, 06 and 09; messages 03, 07, 08 and 10 are dead (defined but
  never raised).
- Every validation failure writes its message to the red error line,
  sets the year/month or school highlight condition, and returns to
  the screen; the message and highlights are cleared before the next
  display (BR-014).
- The year-range utility (DAT506) writes its own message into the
  error area when the range check fails; its text is Unable to
  determine from source code.
- Access failure at the controller level ends the program silently
  (no message to screen or job queue).
- No error is raised when the store search returns zero (the school
  simply stays at zero and will be caught by the non-zero rule on the
  next validation).

## 18. Security

- Entry: SGM580 school user access check in the controller with user
  group 'SCH', minimum access level 1, and the program's own name
  'SWS537' (no cross-naming quirk). Failure ends the module before the
  screen program starts.
- School level: SGM527 access authority check inside the validation,
  on every validated command path that reaches the store check. The
  staged SGM527 grants access when the user-school pair is absent from
  the school user restriction file, or when the user has chain ('C')
  authority in the sales team/staff file and the school is flagged in
  the school transaction table. As written, the school number checked
  is the default-school record's number, not the entered number
  (defect -- Section 23.2).
- No batch job is submitted, so there is no batch-job authorization
  path.
- IBM i object authority on the programs and files applies as a
  baseline.

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Music School Administration menu, S No 706] --> CLP[SWS537CL controller]
    CLP --> A1[SGM580 school user access check]
    CLP --> P[SWS537 screen program]
    P --> C1[DAT508 system date with century]
    P --> C2[DAT507 date conversion, 2 call sites]
    P --> C3[SGM526 store search, Cmd 02]
    P --> C4[SGM525 calendar validity check]
    P --> C5[DAT506 year range check]
    P --> C6[SGM527 school access authority]
    P --> C7[SWS550 view active records, Cmd 03]
    P --> C8[SWS538 existing schedule entry, record found]
    P --> C9[SWS539 new schedule entry, record not found]
```

| Level | Program | Calls |
|---|---|---|
| 0 | Music School Administration menu (S No 706) | SWS537CL |
| 1 | SWS537CL | SGM580, SWS537 |
| 2 | SWS537 | DAT508, DAT507, SGM526, SGM525, DAT506, SGM527, SWS550, SWS538, SWS539 |
| 3 | (unstaged callees) | Unable to determine from source code |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Diagram**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SWS537CL controller] --> AUTH[SGM580 school user access check]
    CLP --> MAIN[SWS537 screen program]
    MAIN --> FM[SWS537FM display file]
    MAIN --> MH[MENUCTL screen header control]
    MAIN --> D508[DAT508 system date with century]
    MAIN --> D507[DAT507 date conversion]
    MAIN --> S526[SGM526 store search]
    MAIN --> S525[SGM525 date validity check]
    MAIN --> D506[DAT506 year range check]
    MAIN --> S527[SGM527 school access authority]
    MAIN --> V550[SWS550 view active records]
    MAIN --> E538[SWS538 existing schedule entry]
    MAIN --> N539[SWS539 new schedule entry]
    MAIN --> F1[SGMWSD web schedule data]
    MAIN --> F2[TBLSTR store table]
    MAIN --> F3[SCHUALL1 user school access]
    S527 --> X1[SCHUAL school user restriction file]
    S527 --> X2[MKTSLP sales team staff file]
    S527 --> X3[TBLSTX school transaction table]
```

## 21. Logical Architecture

- Entry layer: the Music School Administration menu (S No 706) calls
  the CL controller.
- Authorization layer: SGM580 (entry, group 'SCH' level 1, own program
  name) and SGM527 (school-level access authority during validation).
- Presentation layer: SWS537FM record format SCRN1, 24x80, one screen
  with four command entries.
- Validation layer: the year/month and school validation subroutine
  plus the store check and the past-month guard, using the date
  utilities DAT507/DAT508, SGM525 and DAT506.
- Lookup/routing layer: the three-key chain on the web schedule data
  decides existing (SWS538, mode 'A') versus new (SWS539, mode 'B').
- Downstream layer (not staged): the store search, the active-records
  view and the two schedule entry programs.
- No batch layer exists in the staged source.

## 22. Diagram Index

| Figure | Title | Section | Rendered file |
|---|---|---|---|
| 1 | Process Flow | 5.2 (also in the embedded Business Rules Wiki, Section 5) | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency Diagram | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Program Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD (Business View) | 12.5 (full ERD in Section 9A) | diagrams/fig4_erd.jpg |

All four are mermaid source blocks in this document; rendered images
are to be created separately (no image rendering was performed for
this build).

## 23. Technical Observations

### 23.1 Code Complexity

298 lines of fixed-format OPM RPG: one *ENTRY PLIST, four subroutines
(DEFSCH, VALIDV, CHKSTR, CHKACT), nine external program call sites
(ten programs, DAT507 called twice), one EXFMT loop, and GOTO-driven
navigation between the screen and the command branches. Complexity is
moderate; the dominant maintenance risk is not size but the inverted
conditions and the copy/paste residue listed below.

### 23.2 Notable Patterns (and defects, as found in source)

1. CLP pattern: RTVUSRPRF + SGM580('SCH', profile, 1, ..., own program
   name 'SWS537', ...) + IF cancel code not 'OK' end. Standard family
   pattern; no quirk in this module.
2. Inverted store existence logic (CHKSTR): a store-table chain HIT
   raises "School/Store not exist" (error 04) and stops; the access
   authority check runs only on a chain MISS. As written, a store that
   is in the table is rejected and a store that is not in the table
   proceeds to the authority check.
3. Inverted store name population: in both the default-school lookup
   and the Cmd 02 search, the store name is copied from the table
   only when the chain MISSES and blanked when it hits.
4. Unreachable code: the accept path ends with two consecutive
   return-to-screen operations (the second, at source line 138, can
   never run).
5. Past-month guard without month boundary: the guard scan (CHKACT)
   starts at the entered month but reads to end of file; a future
   write date on any record at or after that month (including later
   months) opens the gate.
6. Authority check uses the wrong school: SGM527 receives the school
   number of the user's default-school record (left by the start-up
   lookup), not the school number entered on the screen.
7. View program receives no month: the upload year/month parameter to
   SWS550 is commented out; the active-records view is not month-scoped
   from this screen.
8. Copy/paste residue: error 01 wording "Teacher Payment YYYYMM must
   not be blank !"; dead error messages 03, 07, 08, 10; the CHKACT
   subroutine header still reads the CHKSTR description ("validates
   if store number entered exist in TBLSTR"); the program header
   description carries the older label "WMT New Classes Schedule
   Entry"; a residual factor comment 'WFRMTH<>0' on the year/month
   non-zero branch.
9. Highlight indicators 21/22 are set and cleared by the program but
   no condition code in the staged display file consumes them; the
   roll-up/roll-down keys (88/89) are defined in the display file but
   not handled by the program.
10. Working fields such as the date-conversion temporaries, the
    search-program return fields, the year-range message flag, the
    access result field, the mode flag and the fixed school identifier
    have no visible declaration in the staged I-specs (which declare
    only the temporary date fields and the end-message fields); their
    definitions come from the unstaged file descriptions (SGMWSD,
    TBLSTR, SCHUALL1) or are not visible in the staged copy.
11. Change markers in the sequence area: '06032' marks the SCHUALL1
    file spec and the SGM527 block, '13123' marks the past-month guard
    block, and '|' marks the SGM527 call lines 165-169 and the
    commented predecessor lines 163-164. All of these lines have
    column 7 blank except 163-164: the marked lines are ACTIVE code,
    not comments (col-7 ground truth: 298 lines, 88 '*', 0 '-').

### 23.3 Missing Documentation

- No .PF definition staged for SGMWSD or SCHUALL1: keys and field
  types in the ERD are inferred from program usage.
- SGM526 staged copy is a 3-line placeholder; SGM525 and DAT506 are
  not staged at all; SWS538, SWS539 and SWS550 are not staged.
- The TBLSTR and MENUCTL definitions are known available
  (MMSRC/CTLSRC) but not staged locally; fields are inferred from
  usage.

### 23.4 Commented-out / Removed Code

Ground truth for SWS537.RPG: 298 lines; column 7 '*' = 88 lines
(headers, separators and the items below); column 7 '-' = 0 lines
(no dash-commented code). Commented-out code items:

- Line 17: the F-spec for the school user restriction file (SCHUAL),
  replaced by the SGM527 sub-program call (change 060312 "Include
  check for sales team/staff file for user access stores").
- Lines 163-164: the direct chain to the restriction file with its
  own indicator test ('|'-marked comment), the predecessor of the
  SGM527 call at lines 165-170 (active, '|'-marked).
- Line 102: the parameter passing the upload year/month to SWS550
  (Cmd 03 view) -- the view therefore receives no month.
- Line 186 / line 189: the SCHUAL version of the default-school
  SETLL/READ, replaced by the active SCHUALL1 versions at lines 187
  and 190 (change marker 06032).
- Header change log (lines 8-12): 060312 TAYLH (sales team/staff file
  access check), 051223 TAYLH (recompile due to class number added in
  SGMWSD), 131223 TAYLH (allow month if write date greater than system
  date -- the CHKACT block).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| SWS537FM (display file) | Available (staged in this module folder) |
| MENUCTL | Available (CTLSRC) |
| TBLSTR | Available (MMSRC) |
| SCHUALL1 | Not found |
| SGMWSD | Not found |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (CTLSRC) |
| SGM526 | Available (_SUBPROGRAMS per README; staged copy is a 3-line placeholder -- behaviour Unable to determine from source code) |
| SGM527 | Available (_SUBPROGRAMS, full staged source) |
| SGM525 | Not found |
| DAT506 | Not found |
| SWS550 | Not found |
| SWS538 | Not found |
| SWS539 | Not found |

### A.3 Display Files

| Display file | Availability |
|---|---|
| SWS537FM | Available (staged in this module folder) |
| SGM526FM | Available (_SUBPROGRAMS per README; not analyzed for this module) |

### A.4 Printer Files

None.

### A.5 Summary

5 database files (3 available, 2 not found); 10 called programs (5
available, 5 not found); 2 display files (both available per staging
references, 1 analyzed); 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SWS537CL.CLP | 31 | 01_SOURCE_FILE\SWS537CL_Web_New_Classes_Schedule_Entry\SWS537CL.CLP |
| SWS537.RPG | 298 | 01_SOURCE_FILE\SWS537CL_Web_New_Classes_Schedule_Entry\SWS537.RPG |
| SWS537FM.DSPF | 65 | 01_SOURCE_FILE\SWS537CL_Web_New_Classes_Schedule_Entry\SWS537FM.DSPF |

The full text of each member is in the staged source folder; it is not
reproduced in this document. Reference reading: SGM527.rpg (153
lines) in 01_SOURCE_FILE\_SUBPROGRAMS.

## Appendix C: Prompt Version History

| Version | Prompt / Standard | Note |
|---|---|---|
| 2.0 | Business View v2 document standard (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) | Menu-name titles, business language, no RPG field names or indicator numbers in prose |
| 2.0 | S401_S450_DOC_BUILD_INSTRUCTIONS.md sections 1-8 | Shared standard: document structures, mermaid rules, auth rules, ASCII-only, ERD entity naming, build log |
| 2.0 | S601_S765_DOC_BUILD_INSTRUCTIONS.md | Batch spec for S601-S765; module S706 under Batch 11; rules 10.3/10.5 applied |

## Appendix D: Program Call Matrix

### D.1 SWS537CL (CL controller)

| Call | Target | Purpose | Where staged |
|---|---|---|---|
| 1 | SGM580 | School user access check ('SCH', level 1, 'SWS537') | Available (CTLSRC) |
| 2 | SWS537 | Run the screen program with the internal user number | Available (this module) |

### D.2 SWS537 (interactive RPG)

| Call | Target | Purpose | Where staged |
|---|---|---|---|
| 1 | DAT508 | System date with century into the on-screen date | Available (CTLSRC) |
| 2 | DAT507 | Date conversion DMY to YMD (start-up) | Available (CTLSRC) |
| 3 | SGM526 | Store search (Cmd 02); returns a school number | _SUBPROGRAMS per README (3-line placeholder copy) |
| 4 | SWS550 | View active records (Cmd 03); user + identifier + school | Not found |
| 5 | SGM525 | Calendar validity of the entered year/month (day 01) | Not found |
| 6 | DAT506 | Permitted year-range check; supplies its own message | Not found |
| 7 | SGM527 | School access authority (user + school number -> Y/N) | Available (_SUBPROGRAMS, full source) |
| 8 | SWS538 | Existing schedule entry (record found, mode 'A') | Not found |
| 9 | SWS539 | New schedule entry (record not found) | Not found |
| 10 | DAT507 | Date conversion YMD to DMY (validation) | Available (CTLSRC) |

File operations (not calls): CHAIN MENUCTL (key 1); CHAIN TBLSTR
(three sites); SETLL + READ SCHUALL1; CHAIN SGMWSD (Accept routing);
SETLL + READ SGMWSD (past-month guard).


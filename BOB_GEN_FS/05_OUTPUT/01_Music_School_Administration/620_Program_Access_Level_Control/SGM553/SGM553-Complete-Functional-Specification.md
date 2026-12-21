# SGM553 -- Program Access Level Control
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.1) |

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

**Program Access Level Control** (menu S620) is the maintenance screen for the
program access level table: the system-wide table that records, for each program,
the minimum school-user access level required to run that program (plus an optional
special access level and created/updated audit fields). The entry is guarded by the
standard school user authority check (SGM580), which itself reads this table for the
calling program name 'SGM553' -- the module therefore enforces the control it
maintains (self-protecting).

From the screen the user can: search a program name (Cmd 02, via program SGM555),
page through the whole table one record at a time with the roll keys, open an
existing program for change (Cmd 07), start a new program record (Cmd 09) -- both
delegated to the add/change sub-screen program SGM554 -- and print a listing (Cmd 05,
via the batch print utility submitting print program SGM556). The main program
itself opens the table read-only and performs no writes; the only parameter it
receives is the signed-in user's internal user number, which it passes on to the
add/change sub-screen as the audit identity.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SGM553CL.CLP | 31 | Controller: user profile retrieval, SGM580 auth gate, call to SGM553 |
| SGM553.RPG | 120 | Main program: maintenance screen, name validation, search/add/print delegation, table paging |
| SGM553FM.DSPF | 62 | Display file: single record format SCRN1 (maintenance screen) |

Supporting staged sources read for context (not part of the module folder):
SCHPAL.pf (table definition), SGM580.rpg/SGM580FM.dspf (authority check),
MENUCTL.pf, MENUPRF.pf, SCHUSR.pf, SCHUAL.pf (table definitions).

### 1.2 Scope

In scope: the controller call chain, the entry authorisation exactly as coded in the
staged SGM580, the maintenance screen and its command keys, all validations in the
staged main program, table paging, print submission, and the interface of the
delegated sub-programs (parameters and roles, from call sites).
Out of scope / not traceable: the internal behaviour of SGM554 (add/change
sub-screen), SGM555 (search) and SGM556 (listing print) -- "Unable to determine
from source code." (none of the three is staged).

## 2. Program Overview

### 2.1 SGM553CL (CLP, controller)

1. Declares variables: minimum level 1 (1 digit, value 1), program name 'SGM553',
   internal user number (5 digits, value 0), user level, cancel code, school number
   and special level (all returned by the authority check).
2. Retrieves the signed-in user profile (RTVUSRPRF).
3. Calls SGM580 with nine parameters: group 'SCH', the user profile, minimum level 1,
   internal user number (returned), user level (returned), program name 'SGM553',
   cancel code (returned), school number (returned) and special level (returned).
4. If the cancel code is not 'OK', the program jumps to END and ends -- the module
   never runs.
5. Calls SGM553 with one parameter: the internal user number.
6. Ends. There is no date override, no temporary-file setup and no post-processing.

### 2.2 SGM553 (RPG, main program)

A fixed-format OPM display program. Program header (staged listing): "Program Name :
SGM553 / Written By : TEECH / MODIFIED ON : 28 DEV 2000 (staging rendering;
consistent with 28 DEC 2000) / NOTE : School User Access Level Control
Maintenance".

It:

- receives the internal user number as its single entry parameter;
- opens the display file (workstation), the menu control table (disk, read) and the
  program access level table (disk, keyed, read);
- declares a small program data structure over the job area of the system data
  structure (program name, parameter count, job name, user name) -- the job/user
  names are not referenced by the staged logic;
- chains the menu control table for the header values (system name centered, screen
  name; no error handling if absent);
- obtains the system date with century (via DATE10) and the system time for the
  screen banner;
- runs the screen loop (section 3.1): Cmd 01 end, Cmd 05 print, Cmd 02 search,
  Cmd 09 add, roll keys paging, Cmd 07 accept with validation, and the add/change
  delegation tag;
- ends by setting the leave flag.

There are no subroutines in the staged program; all logic is in the main line
between the START and END tags.

### 2.3 SGM553FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | The single maintenance screen: program name field, error line, date/time banner, menu header. Command keys: CF01 (Return), CF02 (Program Name Srch), CF03 (End, standard), CF05 (Print), CF07 (Accept), CF09 (Add Record); ROLLUP/Rolldown file-level keys (indicators 88/89); file attributes KEEP and PRINT |

## 3. Functional Specification

### 3.1 Entry And Screen Display

On entry the program:

1. Chains the menu control table (key not specified; on not-found no visible error
   is raised) to load the centered system name and the screen name for the header.
2. Calls DATE10 to obtain the system date with century, shown as DD/MM/YYYY, and
   loads the system time, also shown.
3. Enters the screen loop. At the top of every pass it clears the add/change flag,
   displays the screen, re-arms the error display flag, and blanks the error text --
   so an error message is visible for exactly one screen pass.

### 3.2 Command Keys (per screen pass, in source order)

1. **Cmd 01 (Return):** end the program; no change of any kind.
2. **Cmd 05 (Print):** call the batch print utility (SBMPGM) with the print program
   name 'SGM556' and pass up to 10 characters starting at the program name field as
   the selection parameter (a blank field passes blanks, i.e. the whole table).
   Return to the screen immediately; the print runs as a separate batch job.
3. **Cmd 02 (Program Name Srch):** call program SGM555 with the program name field.
   If SGM555 returns a blank name, return to the screen; otherwise proceed directly
   to the add/change step for the found program.
4. **Cmd 09 (Add Record):** set the add/change flag to 'A' (add), blank the program
   name field, and proceed to the add/change step.
5. **Roll Up key:** position the table at the first record (set to first with a
   blank key, then read) and load that record's program name into the field.
6. **Roll Down key:** read the next record; at the end of the table set greater than
   the high key (which wraps to the first record) and read; load that record's
   program name into the field.
7. **Cmd 07 (Accept):**
   - If the program name is blank: show "Program Name cannot be blank !", highlight
     the field, return to the screen.
   - Otherwise chain the program access level table by the name. If not found: show
     "Program Name not exist, please check !", highlight the field, return to the
     screen.
   - If found: proceed to the add/change step for that program.
8. **Erase key (standard display key):** redisplay the screen without action.

### 3.3 Add/Change Delegation

Both the "found" path (Cmd 07 on an existing name, or Cmd 02 returning a name) and
the "new" path (Cmd 09) converge on the add/change tag, which calls program SGM554
with exactly three parameters:

1. the program name (blank for a new record),
2. the internal user number received at entry (the audit identity; width matches the
   table's Created By / Updated By fields),
3. the add/change flag ('A' for new, blank for change).

After SGM554 returns, the main program redisplay the screen. SGM554 is not staged;
its screen, field-level validation and write (including the created/updated audit
fields) are "Unable to determine from source code."

### 3.4 Printing

The listing is produced by print program SGM556, submitted through the batch print
utility (SBMPGM) so that it runs as a separate batch job; the selection parameter is
the current program name field content (up to 10 characters). SGM556 and its print
file are not staged; the report layout is "Unable to determine from source code."

### 3.5 Table Paging

The roll keys walk the program access level table sequentially in key (program name)
order. Roll Down advances one record and wraps from the last record to the first;
Roll Up always jumps to the first record. The loaded name replaces the field
content, so the user pages through all maintained program names and then opens the
highlighted one with Cmd 07.

## 4. Logical Application Structure

- **Controller layer (SGM553CL):** session bootstrap (user profile), security gate
  (SGM580), single call into the application layer. No state of its own.
- **Application layer (SGM553):** the only interactive component of the staged
  module -- one screen loop with inline validation and delegation.
- **Delegated components (not staged):** SGM554 (add/change sub-screen), SGM555
  (search), SGM556 (listing print via SBMPGM batch).
- **Security layer (SGM580, staged for context):** profile-to-user resolution
  (MENUPRF), user existence (SCHUSR), user level (SCHUAL), program level (SCHPAL),
  with a framed refusal screen (SGM580FM) on failure.
- **Data layer:** SCHPAL (the maintained entity; read by SGM553, written by the
  un-staged SGM554), MENUCTL (header), plus the security-context tables.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu invokes the controller. The controller retrieves the signed-in user
profile and calls the school user authority check with group 'SCH', minimum level 1
and program name 'SGM553'. The check resolves the signed-in user to an internal
school user (menu user profile), verifies the school user exists (school user
master), obtains the user's access level from the default-flagged row of the user
access level table, and compares it with the program access level recorded for
'SGM553' (or with minimum level 1 when no row exists). On any failure the user sees
the "You are not Authorized to access" screen with the reason and the controller
ends (cancel code 'NO'). On success the controller calls the main program with the
user's internal number.

The main program loads the menu control header values and the system date and time,
then enters the screen loop. Each pass: the error area is reset and the screen is
shown. Cmd 01 ends the program. Cmd 05 submits the SGM556 listing as a batch print
and redisplay. Cmd 02 delegates to the search program; a returned name goes straight
to the add/change step, a blank result redisplay. Cmd 09 blanks the name, marks add
mode and opens the add/change step. The roll keys page the table (down: next record
with wrap-around; up: first record) and load the found name. Cmd 07 validates the
name (not blank, must exist in the table -- errors 01/02 otherwise) and, when the
record is found, opens the add/change step for that program. The add/change step
(SGM554) receives the program name, the user number and the add/change flag,
performs the change, and returns; the main program redisplay.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S620 Program Access Level Control] --> B[Controller SGM553CL]
    B --> C[SGM580 school user auth: group SCH, min level 1, program SGM553]
    C --> D{Auth OK}
    D -- no, not authorised screen --> Z[Controller ends, module not run]
    D -- yes, user number returned --> E[Run SGM553 with user number]
    E --> F[Load menu control header, system date and time]
    F --> G[Screen: program name field plus command keys]
    G --> H{Cmd 01 Return}
    H -- yes --> K[End program, no changes]
    H -- no --> I{Cmd 05 Print}
    I -- yes --> J[SBMPGM submits SGM556 listing as batch print, return to screen]
    J --> G
    I -- no --> L{Cmd 02 Search}
    L -- yes --> M[SGM555 search returns program name]
    M --> N{Name returned}
    N -- blank --> G
    N -- found --> O[SGM554 add/change sub-screen]
    O --> G
    L -- no --> P{Cmd 09 Add Record}
    P -- yes --> Q[Set add flag, blank name, SGM554 add sub-screen]
    Q --> G
    P -- no --> R{Roll keys}
    R -- up --> S[Load first table record name]
    S --> G
    R -- down --> T[Load next record name, wrap at end]
    T --> G
    R -- no --> U{Cmd 07 Accept}
    U -- yes --> V{Name entered}
    V -- blank --> W[Error: Program Name cannot be blank]
    W --> G
    V -- entered --> X{Name in table}
    X -- no --> Y[Error: Program Name not exist]
    Y --> G
    X -- yes --> Z2[SGM554 change sub-screen with program name and user number]
    Z2 --> G
```

## 6. Decision Logic

| # | Decision | Yes | No |
|---|---|---|---|
| D1 | (CLP) Cancel code from SGM580 is 'OK' | Call SGM553 with the user number | End (module not run) |
| D2 | (SGM580) Menu user profile found for signed-in user | Continue auth | Refuse: profile lookup error screen |
| D3 | (SGM580) School user master record exists | Continue auth | Refuse: "School User not exist !" |
| D4 | (SGM580) A default-flagged user access level row exists | Take the level | Refuse: "User Access Level not being set !" |
| D5 | (SGM580) Program access level row exists for the program name | Compare user level with program level | Compare user level with minimum level 1 |
| D6 | (SGM580) User level meets the required level | Return 'OK' | Refuse: level error screen |
| D7 | (SGM553) Cmd 01 pressed | End program | Continue |
| D8 | (SGM553) Cmd 05 pressed | Submit SGM556 batch print, redisplay | Continue |
| D9 | (SGM553) Cmd 02 pressed and SGM555 returned a name | Add/change step for found program | Redisplay |
| D10 | (SGM553) Cmd 09 pressed | Add flag 'A', blank name, add/change step | Continue |
| D11 | (SGM553) Roll key pressed | Load next (down, wrap) or first (up) record name | Continue |
| D12 | (SGM553) Cmd 07 pressed, name blank | Error 01, redisplay | Validate existence |
| D13 | (SGM553) Name chains in the table | Add/change step for the record | Error 02, redisplay |

## 7. State Transitions

The module has no persisted state transitions of its own (the main program is
read-only against the table). The observable session states are:

| State | Entered by | Left by |
|---|---|---|
| Auth pending | Menu call | SGM580 returns (OK -> running; NO -> ended) |
| Screen idle (no error) | Every redisplay | Any command key |
| Screen error (message shown, field highlighted) | Error 01 or 02 raised | Next screen pass (error auto-clears) |
| Delegated: search (SGM555) | Cmd 02 | Return: blank (screen) or name (add/change step) |
| Delegated: add/change (SGM554) | Cmd 07 found, Cmd 02 found, Cmd 09 | Return: screen redisplay |
| Delegated: batch print (SGM556 via SBMPGM) | Cmd 05 | Runs independently; screen redisplay immediately |
| Ended | Cmd 01, or auth failure | -- |

For a record in the access level table, the lifecycle (new row via SGM554 add,
updated row via SGM554 change) is managed in the un-staged SGM554; the only
state facts traceable from staged source are the table's created and updated audit
field pairs.

## 8. Business Rules

### BR-001: School User Authentication Required Before The Module Runs
Before any module processing, the controller retrieves the signed-in user profile and
calls the school user authority check (SGM580) with group 'SCH', minimum access level
1, and program name 'SGM553'. If the check does not return 'OK', the controller ends
immediately and the maintenance screen is never shown.
Source: SGM553CL.CLP lines 20-23 (RTVUSRPRF; CALL SGM580 with 'SCH', MINLVL 1,
PRGNM 'SGM553'; IF CANCOD *NE 'OK' GOTO END).

### BR-002: The Signed-In User Is Resolved To A School User
The authority check first chains the menu user profile table by the signed-in AS/400
user ID to obtain the user's internal school user number. If the signed-in user has
no menu user profile, the check fails (the "not authorised" screen is shown).
Source: SGM580.rpg lines 62-64 (CHAIN MENUPRF; Z-ADD MENUSR USRSCH; 99 -> DSPERR).

### BR-003: The User Must Be A Registered School User
The authority check chains the school user master by the internal user number. If the
school user does not exist, the message "School User not exist !" is shown and the
user is refused.
Source: SGM580.rpg lines 66-77 (CHAIN SCHUSR; 99 -> MOVELERR,1; DSPERR).

### BR-004: The User Must Have A Default Access Level Set
The authority check scans the user's rows in the user access level control table and
requires at least one row with the default flag 'Y'; the user's access level is taken
from that row. If no default row exists, the message "User Access Level not being
set !" is shown and the user is refused.
Source: SGM580.rpg lines 82-100 (SETLL/READ SCHUAL loop on SCHDFS 'Y'; N10 ->
MOVELERR,3).

### BR-005: The Program Access Level Of The Calling Program Is Enforced
The authority check chains the program access level control table by the calling
program name. If a row exists, the user's access level must be greater than or equal
to the program access level; otherwise "Program Access Level is needed !" is shown
and the user is refused. If no row exists for the program, the user's level is
compared with the minimum level (1) declared by the controller instead.
Source: SGM580.rpg lines 104-130 (CHAIN SCHPAL by PRGNM; 99 -> USRLVL IFGE MINLVL
else ERR,2; found -> USRLVL IFGE PRGLVL else ERR,4).

### BR-006: A Refused User Sees A "Not Authorised" Screen And Nothing Else Runs
On any authority failure the check returns a 'NO' cancel code and displays a framed
screen stating "You are not Authorized to access" with "Press ENTER to Continue" and
the reason message. The controller then ends; the maintenance program is never
called.
Source: SGM580.rpg lines 136-138 (DSPERR: MOVEL 'NO' CANCOD; EXFMT SGM580FM);
SGM580FM.dspf lines 75-78; SGM553CL.CLP line 23 (exit on non-'OK').

### BR-007: The Module Enforces The Table It Maintains (Self-Protecting)
The controller declares the program name as 'SGM553', so the authority check looks up
'SGM553' itself in the program access level control table. If a row for 'SGM553'
exists with a program access level higher than the user's level, the user is refused
entry to this very maintenance screen. The table therefore protects its own
administrator.
Source: SGM553CL.CLP line 13 (&PRGNM VALUE('SGM553')) and line 21 (PRGNM passed to
SGM580); SGM580.rpg lines 106-111 (PRGNM CHAIN SCHPAL).

### BR-008: The Screen Shows System Date, Time And Menu Control Header
On entry the program chains the menu control table to load the system (center) name
and the screen name shown in the screen header, and obtains the current system date
(with century, shown as DD/MM/YYYY) and the current system time. If the menu control
record is not found, no visible error is raised -- the header values simply remain
blank.
Source: SGM553.RPG lines 25-30 (CHAIN MENUCTL 99; CALL DATE10 PARM SCDATE; TIME into
the time field); SGM553FM.DSPF lines 24-26, 31, 38-46.

### BR-009: A Program Name Is Required Before A Record Can Be Opened
When the user presses Accept (Cmd 07) with the program name field blank, the module
shows "Program Name cannot be blank !" and returns to the screen without opening
anything.
Source: SGM553.RPG lines 89-93 (PRGNAM IFEQ *BLANK -> MOVELERR,1; SETON error
display; GOTO START).

### BR-010: The Program Name Must Exist In The Access Level Table
When the user presses Accept (Cmd 07) with a program name, the program chains the
program access level control table by that name. If no record exists, the module
shows "Program Name not exist, please check !" and returns to the screen. (Adding a
brand-new program name is a separate action -- Cmd 09.)
Source: SGM553.RPG lines 95-100 (PRGNAM CHAIN SCHPAL; 99 -> MOVELERR,2; SETON error
display; GOTO START).

### BR-011: Searching A Program Name Is Delegated To The Search Program
Cmd 02 (Program Name Search) hands over to program SGM555, which returns a program
name into the screen field. If SGM555 returns a blank name, the user is simply
returned to the screen; otherwise the flow proceeds directly to the add/change step
for the found program. (SGM555 is not staged; its search mechanics are "Unable to
determine from source code.")
Source: SGM553.RPG lines 51-59 (KB DO: CALL SGM555 PARM PRGNAM; PRGNAM IFEQ *BLANK
GOTO START ELSE GOTO ADDREC).

### BR-012: Adding A New Record Is Explicit (Cmd 09)
Cmd 09 (Add Record) sets the add/change flag to 'A' (add), blanks the program name
field, and proceeds to the add/change step. The user then enters a new program name
at the sub-screen.
Source: SGM553.RPG lines 63-67 (KI DO: MOVEL 'A' ADDFLG; MOVEL*BLANK PRGNAM; GOTO
ADDREC).

### BR-013: The Add/Change Step Receives The Program Name, User Number And Mode
Both the found-program path (search or Accept) and the new-record path (Cmd 09) call
program SGM554 with exactly three parameters: the program name, the signed-in
user's internal user number (returned by the authority check and passed down from the
controller), and the add/change flag. The user number matches the width of the
table's "Created By / Updated By" audit fields, indicating it is the audit identity
for the change. (SGM554 is not staged; its screen and write logic are "Unable to
determine from source code.")
Source: SGM553.RPG lines 103-108 (ADDREC TAG: CALL SGM554 PARM PRGNAM / PARM INNUMB
/ PARM ADDFLG); SGM553CL.CLP line 29 (CALL SGM553 PARM(&INNBR)); SCHPAL.pf lines
8, 11 (SCPCID/SCPUID, 5 digits).

### BR-014: The Roll Keys Page Through The Whole Table With Wrap-Around
The Roll Up key jumps to the first record in the program access level control table
and loads its program name into the screen field. The Roll Down key moves to the next
record; at the end of the table it wraps around to the first record again. This lets
the user page through every maintained program name in sequence ("Roll keys To Page"
hint) and then open the highlighted one with Accept.
Source: SGM553.RPG lines 69-87 (88: SETLL blank key + READ; 89: READP, SETGT on
*HIVAL at end; MOVEL SCHPGM PRGNAM; GOTO START); SGM553FM.DSPF lines 9-10
(ROLLUP/ROLLDOWN), line 36 (hint).

### BR-015: Printing Submits The Listing As A Batch Job
Cmd 05 (Print) calls the batch print utility (SBMPGM) with the print program name
'SGM556' and passes the contents of the program name field (up to 10 characters, so a
blank field prints the whole table) as the selection parameter. The print therefore
runs as a separate batch job, and the user is returned to the maintenance screen
immediately. (SGM556 and its print file are not staged; the report layout is
"Unable to determine from source code.")
Source: SGM553.RPG lines 44-48 (KE DO: CALL SBMPGM PARM 'SGM556' PGNAM 10; GOTO
START); SGM553FM.DSPF line 53 (Cmd 05 = Print hint).

### BR-016: Returning Ends The Session Without Changes
Cmd 01 (Return) on the screen ends the program (leave). No record is created,
changed or printed by the main program itself -- it opens the access level table
read-only and delegates all writes to the add/change sub-screen program.
Source: SGM553.RPG lines 39-40 (KA -> GOTO END), lines 114-115 (END: SETON LR);
line 9 (SCHPAL opened IF E K DISK -- read, keyed).

### BR-017: Error Messages Are Shown For One Screen Pass Only
Every time the screen is redisplayed, the error area is cleared and the error
display flag is re-armed, so an error message appears only on the pass in which it
was raised and does not persist after the user acts. While an error is shown, the
program name field is highlighted (reversed and centred) to draw the eye to the
problem field.
Source: SGM553.RPG lines 33-36 (MOVEL*BLANK ADDFLG; EXFMT; MOVEA indicator reset;
MOVEL*BLANKS ERROR), lines 90-99 (SETON error display); SGM553FM.DSPF lines 55,
60-62 (ERROR field; indicator-21 DSPATR on PRGNAM).

### BR-018: The Maintenance Screen Is Read-Only Against The Table
The main program opens the program access level table keyed and for reading only; it
chains (Accept) and reads sequentially (roll keys) but never writes. All creation
and update of rows -- including the created/updated date, time and user audit
fields -- happens in the add/change sub-screen program SGM554.
Source: SGM553.RPG line 9 (F SCHPAL IF E K DISK); no write operations in the staged
main program.

## 9. User Stories

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify that I am a
registered school user with a set access level before anything runs, so that only
genuine school users can approach the access level table.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program 'SGM553').
- If the signed-in user does not map to a registered school user, I see "School
  User not exist !" and the module does not run.
- If I have no default access level set, I see "User Access Level not being set !"
  and the module does not run.
- On success, my internal user number is passed to the module.

### US-002 | Have the program access level for this module enforced
As a **school administration user**, I want this control screen itself to be
protected by the same access level table it administers, so that only users at the
required level can change access levels.
Acceptance criteria:
- The authority check looks up 'SGM553' in the program access level table.
- If a row exists and my access level is lower than the program access level, I see
  "Program Access Level is needed !" and the module does not run.
- If no row exists for 'SGM553', my access level only needs to meet the minimum
  level 1.
- On any refusal a framed "You are not Authorized to access / Press ENTER to
  Continue" screen with the reason is shown before the program ends.

### US-003 | See the system date, time and menu header on screen
As a **school administration user**, I want the screen to show the current date,
time, the system name and the screen name, so that I always know where I am and
what the current date is when I record changes.
Acceptance criteria:
- The header shows the system (centered) name and the screen name from the menu
  control record.
- The current system date is shown in DD/MM/YYYY form (with century) and the current
  system time is shown.
- If the menu control record is missing, the screen still works; the header values
  are simply blank.

### US-004 | Find a program by searching its name
As a **school administration user**, I want to search for a program by name, so that
I can quickly locate the row I need to change.
Acceptance criteria:
- Cmd 02 opens the program name search (SGM555).
- If the search returns a name, it fills the program name field and the add/change
  step opens immediately for that program.
- If the search returns nothing, I am returned to the screen with the name field
  blank and nothing is opened.

### US-005 | Page through the access level table with the roll keys
As a **school administration user**, I want to page through every maintained
program in sequence, so that I can review the whole table without knowing the names
in advance.
Acceptance criteria:
- The Roll Down key loads the next program name into the field.
- At the end of the table the Roll Down key wraps around to the first record.
- The Roll Up key loads the first record.
- The loaded name can then be opened with Cmd 07 (Accept).

### US-006 | Open an existing program for access level change
As a **school administration user**, I want to open a program's access level row for
change, so that I can raise or lower who may run that program.
Acceptance criteria:
- I enter or find a program name and press Cmd 07 (Accept).
- If the name is blank, I get "Program Name cannot be blank !" and nothing opens.
- If the name is not in the table, I get "Program Name not exist, please check !"
  and nothing opens.
- If the name is in the table, the add/change sub-screen (SGM554) opens for that
  program, receiving my user number so the change is auditable.

### US-007 | Start a new program access level record
As a **school administration user**, I want to add a brand-new program to the access
level table, so that I can bring a program under access level control.
Acceptance criteria:
- Cmd 09 (Add Record) blanks the program name field, sets the add mode, and opens
  the add/change sub-screen (SGM554) in add mode.
- The sub-screen receives my user number as the creating identity.

### US-008 | Be told when the program name is missing or unknown
As a **school administration user**, I want clear, in-line errors for a missing or
unknown program name, so that I can correct my entry without guessing.
Acceptance criteria:
- The error line shows the message in red at the top of the screen.
- The program name field is highlighted while the error is displayed.
- The message clears on the next screen pass once I act.

### US-009 | Print the program access level listing
As a **school administration user**, I want to print the access level table, so that
I can keep an off-line record of which programs are controlled and at what level.
Acceptance criteria:
- Cmd 05 (Print) submits the listing (print program SGM556) as a batch print job
  through the batch print utility.
- If a program name is in the field it is passed to the listing as the selection;
  if the field is blank, the whole table is the selection.
- The screen returns immediately while the print runs in the background.

### US-010 | Return to the menu without changing anything
As a **school administration user**, I want to leave the module at any point without
changing anything, so that a mistaken session cannot alter the table.
Acceptance criteria:
- Cmd 01 (Return) ends the program and returns control to the menu.
- The main screen performs no writes to the table itself; all changes happen only in
  the add/change sub-screen opened by an explicit action.

## 9A. Embedded ERD (Business View)

> **Module:** Program Access Level Control (SGM553CL / SGM553)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHPAL, MENUCTL, MENUPRF, SCHUSR, SCHUAL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Program Access Level | SCHPAL | Program name | The maintained table: one row per program with its required access level |
| User Access Level | SCHUAL | User number + school number | The user's access level, compared against the program level by the authority check |
| School User | SCHUSR | User number | Registered school users; existence check at entry |
| Menu User Profile | MENUPRF | User profile (AS/400 ID) | Maps the signed-in AS/400 user to the internal school user number |
| Menu Control | MENUCTL | Control key | System name (centered) and screen name shown in the screen header |

The first entity is owned by this module. The remaining four are context entities:
they are read by the entry authority check (SGM580, staged in `_SUBPROGRAMS`) that
guards the module, and their layout is documented here from the staged file
definitions so the authorisation logic is fully traceable.

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    MENU_USER_PROFILE ||--|| SCHOOL_USER : "maps signed-in user to"
    SCHOOL_USER ||--o{ USER_ACCESS_LEVEL : "holds level per school"
    USER_ACCESS_LEVEL ||--o{ PROGRAM_ACCESS_LEVEL : "checked against at entry"
    MENU_CONTROL ||--o| PROGRAM_ACCESS_LEVEL : "headers the maintenance screen"

    MENU_USER_PROFILE {
        string UserProfile "AS/400 user ID, key"
        int UserNumber "internal school user number"
        string DefaultMenu
        string DefaultJobDescription
        int DefaultGLCompany
    }
    SCHOOL_USER {
        int UserNumber "key"
        string UserName
        string UserPassword
        date CreatedDate
        time CreatedTime
        int CreatedBy
        date UpdatedDate
        time UpdatedTime
        int UpdatedBy
    }
    USER_ACCESS_LEVEL {
        int UserNumber "with school number, key"
        int SchoolNumber
        int UserAccessLevel
        string DefaultFlag "Y row supplies the level"
    }
    PROGRAM_ACCESS_LEVEL {
        string ProgramName "key"
        int ProgramAccessLevel
        int SpecialAccessLevel
        date CreatedDate
        time CreatedTime
        int CreatedBy
        date UpdatedDate
        time UpdatedTime
        int UpdatedBy
    }
    MENU_CONTROL {
        string SystemName
        string SystemNameCentered
        string ShortName
        string ScreenName
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Program Access Level (SCHPAL)

The table maintained by this module. Unique on program name.

| Field | Type | Business meaning |
|---|---|---|
| Program name (SCHPGM) | Char 8 | The controlled program (key) |
| Program Access Level (SCHPCL) | Numeric 1 0 | Minimum user access level required to run the program |
| Special Access Level (SCHPSL) | Numeric 1 0 | Special access level for the program (returned to the caller by the authority check; consumer not traceable in staged source) |
| Created Date (SCPCDT) | Numeric 8 0 | Date the row was created |
| Created Time (SCPCDI) | Numeric 6 0 | Time the row was created |
| Created By (SCPCID) | Numeric 5 0 | User number that created the row |
| Updated Date (SCPUDT) | Numeric 8 0 | Date the row was last updated |
| Updated Time (SCPCTI) | Numeric 6 0 | Time the row was last updated |
| Updated By (SCPUID) | Numeric 5 0 | User number that last updated the row |

#### 9A.3.2 User Access Level (SCHUAL)

Read by the entry authority check; not modified by this module.

| Field | Type | Business meaning |
|---|---|---|
| User number (SCHNUM) | Numeric 5 0 | School user (key part 1) |
| School number (STRNUM) | Numeric 3 0 | School the level applies to (key part 2) |
| User Access Level (SCHALN) | Numeric 1 0 | The user's access level for the school |
| Default Flag (SCHDFS) | Char 1 | 'Y' marks the row whose level is used by the authority check |

#### 9A.3.3 School User (SCHUSR)

Read by the entry authority check; not modified by this module.

| Field | Type | Business meaning |
|---|---|---|
| User number (SCHNUM) | Numeric 5 0 | Internal school user number (key) |
| User Name (SCHNAM) | Char 30 | Display name of the school user |
| User Password (SCHPAS) | Char 12 | Stored password (loaded by the authority check; no password pass is made from this module) |
| Created/Updated Date, Time, By (SCHCDT, SCHCTI, SCHCID, SCHUDT, SCHUTI, SCHUID) | various | Audit fields for the user master row |

#### 9A.3.4 Menu User Profile (MENUPRF)

Read by the entry authority check; not modified by this module.

| Field | Type | Business meaning |
|---|---|---|
| User profile (MENPRF) | Char 10 | Signed-in AS/400 user ID (key) |
| User Number (MENUSR) | Numeric 5 0 | Internal school user number the profile maps to |
| Default Menu (MENDEF) | Char 6 | Default menu for the user |
| Default Job Description (MENJBD) | Char 10 | Default job description |
| Override Outq (MENPRQ) | Char 10 | User's override output queue |
| Override JobQ (MENUJQ) | Char 10 | User's override job queue |
| Default GL Company (MENCMP) | Numeric 3S 0 | Default general ledger company |

#### 9A.3.5 Menu Control (MENUCTL)

Read by the main program for the screen header (and by the authority check).

| Field | Type | Business meaning |
|---|---|---|
| System Name (CTLNAM) | Char 40 | System name |
| System Name Centered (CTLCTR) | Char 40 | Centered header line shown at the top of the screen |
| Short Name (CTLSHT) | Char 10 | Short system name |
| Screen Name (CTLSCR) | Char 78 | Screen name shown in the header |
| FastPath Users 01-05 (CTLUS1..CTLUS5) | Char 10 each | Fastpath user assignments (not used by this module) |

### 9A.4 Relationship Descriptions

- **MENU_USER_PROFILE -- SCHOOL_USER:** the signed-in AS/400 user ID (profile key)
  maps one-to-one to an internal school user number; the authority check fails if
  either side is missing.
- **SCHOOL_USER -- USER_ACCESS_LEVEL:** a school user can hold one access level row
  per school; the row flagged 'Y' (default) supplies the user's access level used in
  every comparison.
- **USER_ACCESS_LEVEL -- PROGRAM_ACCESS_LEVEL:** at entry to any school program, the
  user's level is compared with the program's level for the calling program name.
  This is a many-to-many logical check (one user level against many program rows
  over time), not a physical key relationship.
- **MENU_CONTROL -- PROGRAM_ACCESS_LEVEL (display only):** the single menu control
  record supplies the system name (centered) and screen name shown on the
  maintenance screen; it has no data relationship to the table.

### 9A.5 Key Design Notes

- This module is the maintenance front end for a single entity, the program access
  level table. All other entities shown are part of the entry authorisation context
  (SGM580) and are read-only here.
- The program access level table is UNIQUE on program name: a program can be
  controlled by at most one row.
- The user number returned by the authority check (5 digits) matches the width of
  the created-by/updated-by fields of the program access level table and is passed
  to the add/change sub-screen (SGM554), indicating it is the audit identity for
  changes (the write itself is in SGM554, not staged).
- The table guards its own maintenance screen: the entry check looks up 'SGM553' in
  the table, so a row for 'SGM553' controls who can maintain the table.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.

### 9A.6 Known Gaps and Migration Notes

- SGM554 (add/change), SGM555 (search) and SGM556 (print) are not staged; any
  entities they use beyond SCHPAL are "Unable to determine from source code."
- The consumer of the special access level field (SGM580 returns it to the caller;
  this controller ignores it) is "Unable to determine from source code."
- No change-history entity exists for access level changes in the staged source;
  migration to a modern RBAC design should add an audit trail table.
- MENUCTL fields beyond those shown (control values used by other modules) are not
  documented here as they are not used by this module.

## 10. Validation Rules

| # | Rule | Error shown | Where |
|---|---|---|---|
| V01 | Signed-in user must resolve to a school user (menu profile + school user master) | "School User not exist !" (profile miss: generic refusal screen) | SGM580 (entry) |
| V02 | School user must have a default access level row | "User Access Level not being set !" | SGM580 (entry) |
| V03 | User access level must meet the minimum level (1) when no program row exists | "Access Level is lower than Min Access Level !" | SGM580 (entry) |
| V04 | User access level must meet the program access level when a program row exists | "Program Access Level is needed !" | SGM580 (entry) |
| V05 | Program name must not be blank when opening a record (Cmd 07) | 01 "Program Name cannot be blank !" | SGM553 |
| V06 | Program name must exist in the program access level table (Cmd 07) | 02 "Program Name not exist, please check !" | SGM553 |

No further field-level validation is visible in the staged main program (the level
fields themselves are validated, if at all, in the un-staged SGM554).

## 11. Business Objects

| Business object | Persistence | Used for |
|---|---|---|
| Program access level record | SCHPAL row | The unit of maintenance: one controlled program, its level, special level, audit |
| Signed-in school user | derived (RTVUSRPRF + MENUPRF + SCHUSR) | Identity for the session and the audit identity passed to SGM554 |
| User access level | SCHUAL default row | The user's effective level for the entry comparison |
| Program access level requirement | SCHPAL row for the calling program | The module's own entry requirement (self-protection) |
| Screen error message | in-session (one pass) | In-line validation feedback (errors 01/02) |
| Menu header values | MENUCTL record | System name / screen name banner |

## 12. Database Analysis

### 12.1 Program Access Level Table (SCHPAL)

Definition (staged SCHPAL.pf, 12 lines): unique physical file, record RSCHPAL
"Program Access Level Control". One row per program name. Fields as in section
9A.3.1. Access in the staged module: keyed read by SGM553 (chain on Accept; SETLL/
READ/SETGT/READP for roll-key paging). Written only by SGM554 (not staged). The
created/updated field pairs give a single last-change audit per row.

#### 12.1.1 ERD Diagram

See Figure 4 in section 9A.2 (same diagram; the table is its central entity).

### 12.2 Menu Control (MENUCTL)

Shared control file (Available, CTLSRC). The main program chains it once at entry to
load the centered system name and the screen name; the authority check also chains
it. Missing record is not treated as an error by the main program.

### 12.3 Menu User Profile (MENUPRF)

Keyed by the signed-in AS/400 user ID; supplies the internal school user number used
throughout the auth chain and passed down as the module's only entry parameter.

### 12.4 School User Master (SCHUSR)

Unique on user number; the registered school users. The authority check chains it to
verify existence; the name and password fields are loaded by SGM580 (the password is
not consumed by any pass made from this module's controller).

### 12.5 User Access Level Control (SCHUAL)

Unique on user number + school number. One row per user per school, each with an
access level and a default flag; the authority check uses the level from the row
flagged 'Y'. A user may therefore hold different levels per school, with exactly one
default governing the check.

## 13. Data Flow

1. Menu -> SGM553CL: no parameters (signed-in user comes from the job environment).
2. SGM553CL -> SGM580: user group 'SCH', signed-in user ID, minimum level 1, program
   name 'SGM553'.
3. SGM580 -> MENUPRF: chain by user ID -> internal user number.
4. SGM580 -> SCHUSR: chain by user number (existence).
5. SGM580 -> SCHUAL: setll/read by user number -> user access level (default row).
6. SGM580 -> SCHPAL: chain by program name -> program access level + special level.
7. SGM580 -> SGM553CL: cancel code (OK/NO), user number, user level, school number,
   special level.
8. SGM553CL -> SGM553: user number only.
9. SGM553 -> MENUCTL: chain -> header values.
10. SGM553 -> DATE10: system date (with century).
11. SGM553 -> SCHPAL: chain by entered program name (Accept); sequential read for
    roll keys.
12. SGM553 -> SGM555: program name (search) -> program name back.
13. SGM553 -> SGM554: program name, user number, add/change flag -> (writes to
    SCHPAL, not staged) -> return.
14. SGM553 -> SBMPGM -> (batch job) SGM556: print program name + selection (program
    name field content, up to 10 characters).

## 14. User Interface Analysis

### 14.1 SCRN1 -- Maintenance Screen (SGM553FM, 24 x 80)

| Position | Element | Business meaning |
|---|---|---|
| 1,18 | Centered system name (from menu control) | System banner |
| 2,1 | Screen name (from menu control) | Screen identifier |
| 2,2 / 2,18 | 'SGM553' / 'Maintain Program Access Level Control' | Fixed titles |
| 1,65 / 1,71 | Date: + system date (DD/MM/YYYY, with century) | Current date |
| 2,65 / 2,71 | Time: + system time | Current time |
| 9,19 / 9,41 | 'Program Name........:' + program name field (8 chars) | The program to maintain |
| 19,11 | Error line (60 chars, red) | In-line validation message |
| 22,2 | 'Cmd 01 = Return' | Exit hint |
| 22,29 | 'Cmd 02 = Program Name Srch' | Search hint |
| 22,63 | 'Cmd 05 = Print' | Print hint |
| 23,2 | 'Cmd 07 = Accept' | Open record hint |
| 23,29 | 'Cmd 09 = Add Record' | New record hint |
| 23,63 | 'Roll keys To Page' | Paging hint |

Behavioural attributes: the file has KEEP (field edits persist between passes) and
PRINT attributes; ROLLUP/Rolldown keys map to the paging logic; on an error the
program name field is reversed and centred.

### 14.2 SGM580FM -- Authority Refusal Screen (context)

Shown by the authority check on any failure: a framed box with "You are not
Authorized to access" (red) and "Press ENTER to Continue", the reason message, and
the system date/time header. After the user presses Enter, the check returns 'NO'
and the controller ends.

## 15. Reports

| Report | Producer | Trigger | Selection |
|---|---|---|---|
| Program Access Level Listing | SGM556 (via SBMPGM batch job) | Cmd 05 (Print) | Program name field content (up to 10 chars); blank = whole table |

SGM556 and its print file are not staged; the report layout, headers and sorting are
"Unable to determine from source code."

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose |
|---|---|---|---|
| SGM553CL | SGM580 | 'SCH', user profile, min level 1, user number (O), user level (O), 'SGM553', cancel code (IO), school number (IO), special level (IO) | School user authority gate |
| SGM553CL | SGM553 | user number | Run the module |
| SGM553 | DATE10 | date (O) | System date with century |
| SGM553 | SGM555 | program name (IO) | Program name search (Cmd 02) |
| SGM553 | SGM554 | program name, user number, add/change flag | Add/change sub-screen (Cmd 07/02/09) |
| SGM553 | SBMPGM | 'SGM556', program name field (10 chars) | Submit the listing as a batch print |
| SBMPGM | SGM556 | (batch job) | Produce the listing |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SGM553FM | SCRN1 | SGM553 (maintenance screen) |
| SGM580FM | SCRN1 | SGM580 (authority refusal screen) -- context |

## 17. Error Handling

- **Entry refusal (SGM580):** four distinct reason messages (school user not exist;
  access level below minimum; user access level not set; program access level
  needed) are displayed in the framed refusal screen with the cancel code 'NO'; the
  controller then ends silently -- no further message.
- **Screen errors (SGM553):** two numbered messages (01 blank name, 02 name not
  found) are shown in the red error line with the program name field highlighted;
  both return to the screen for correction (no abort).
- **Unfound menu control record:** silently ignored (blank header) -- no error.
- **No error handling is coded around the calls to SGM555, SGM554 or SBMPGM** in the
  staged main program; behaviour on failure of those programs is "Unable to
  determine from source code."
- There are no recovery/rollback paths in the staged module (no writes are made by
  it).

## 18. Security

- **Program-level gate (exact, as coded):** SGM553CL retrieves the signed-in user
  profile (RTVUSRPRF RTNUSRPRF) and calls SGM580 with:
  - PARM 1 user group: 'SCH'
  - PARM 2 user profile: the signed-in AS/400 user ID
  - PARM 3 minimum level: 1 (1 digit)
  - PARM 4 internal user number: returned (5 digits, passed to SGM553)
  - PARM 5 user access level: returned (1 digit, not further used)
  - PARM 6 program name: **'SGM553'** (matches the controller's own program; no
    mismatch)
  - PARM 7 cancel code: returned; anything other than 'OK' ends the controller
  - PARM 8 school number: returned (not further used)
  - PARM 9 special level: returned (not further used)
- **Check semantics (staged SGM580):** profile resolution (MENUPRF) -> school user
  existence (SCHUSR) -> user level (SCHUAL default-flag row) -> program level
  (SCHPAL row for the program name, else minimum level). Refusal shows the framed
  "not authorised" screen and returns 'NO'.
- **Self-protection:** because the declared program name is 'SGM553', the table
  maintained by this module controls access to this module (a row for 'SGM553' with
  a level above the user's blocks entry).
- **Audit identity:** the user number flows controller -> main program -> SGM554,
  matching the 5-digit Created By / Updated By fields of the table (the write itself
  is in SGM554, not staged).
- There is no menu-level, object-level or password re-prompt in the staged source;
  the stored school user password is loaded by SGM580 but not challenged from this
  entry path.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S620 Program Access Level Control] --> C[SGM553CL]
    C --> A[SGM580 school user authority check]
    C --> P[SGM553 main program]
    A --> M1[MENUPRF profile lookup]
    A --> M2[SCHUSR school user check]
    A --> M3[SCHUAL user access level]
    A --> M4[SCHPAL program access level for SGM553]
    A --> D1[DATE10 system date]
    A --> E1[SGM580FM refusal screen on failure]
    P --> F1[SGM553FM maintenance screen]
    P --> D2[DATE10 system date]
    P --> F2[MENUCTL header values]
    P --> F3[SCHPAL chain and paging]
    P --> S1[SGM555 program name search, Cmd 02]
    P --> S2[SGM554 add/change sub-screen, Cmd 07 / Cmd 02 / Cmd 09]
    P --> S3[SBMPGM batch print utility, Cmd 05]
    S3 --> S4[SGM556 listing print program, batch job]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu S620 | Entry |
| 1 | SGM553CL | Controller (auth + call) |
| 2 | SGM580 | Authority check (context, staged) |
| 2 | SGM553 | Main program (this module) |
| 3 | DATE10 | System date utility |
| 3 | SGM555 | Search (not staged) |
| 3 | SGM554 | Add/change (not staged) |
| 3 | SBMPGM | Batch print utility |
| 4 | SGM556 | Listing print (not staged, runs as batch job) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    C[SGM553CL controller] -->|auth gate, 9 params| A[SGM580]
    C -->|user number| P[SGM553 main]
    A -->|reads| F1[MENUPRF]
    A -->|reads| F2[SCHUSR]
    A -->|reads| F3[SCHUAL]
    A -->|reads| F4[SCHPAL]
    A -->|displays on refusal| F5[SGM580FM]
    A -->|calls| U1[DATE10]
    P -->|reads| F4
    P -->|reads| F6[MENUCTL]
    P -->|displays| F7[SGM553FM]
    P -->|calls| U1
    P -->|calls| S1[SGM555 search]
    P -->|calls| S2[SGM554 add/change, writes SCHPAL]
    P -->|calls| U2[SBMPGM]
    U2 -->|submits batch job| S3[SGM556 listing]
```

## 21. Logical Architecture

- **Presentation:** one 5250 screen (SCRN1) with a single keyed field and command
  keys; one contextual refusal screen (SGM580FM).
- **Control:** a minimal two-step controller (profile + auth gate, then single call);
  the main program is a single screen loop with tagged delegation points (search,
  add/change, print, paging).
- **Security:** the shared school user authority check (SGM580) enforces both the
  user's level and the per-program level from the maintained table; the module
  self-registers as the protected program 'SGM553'.
- **Data:** a single maintained entity (SCHPAL) plus shared control/context tables;
  writes are delegated to one un-staged sub-program, keeping the staged main program
  read-only.
- **Batch:** printing is decoupled via the batch print utility, so interactive
  response is not affected by report volume.

## 22. Diagram Index

| Figure | Subject | Mermaid source | Rendered file |
|---|---|---|---|
| Figure 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| Figure 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| Figure 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| Figure 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

Very low. The controller is a straight-line 31-line CLP; the main program is a
120-line single-loop screen program with no subroutines. All complexity (and all
writes) is delegated to the three un-staged sub-programs.

### 23.2 Notable Patterns

- Standard family idiom: `CHAIN MENUCTL` for the header, DATE10 for the century
  date, the system-time load for the banner, and the one-pass error re-arm before
  each EXFMT (identical to SGM534 and other staged SGM programs).
- The roll keys are used as a full-table pager (one record per press, wrap-around at
  both ends) rather than a subfile.
- Self-registration in the auth gate: the controller's declared program name equals
  the program being maintained, so the table guards its own screen.
- The single entry parameter (user number) is threaded to the delegated writer as
  the audit identity without any intermediate use.

### 23.3 Missing Documentation

- SGM554, SGM555 and SGM556 (and SGM556's print file) are not staged: sub-screen
  layout, field validation, write/audit logic and report layout are undocumented
  ("Unable to determine from source code.").
- The consumer of the special access level (returned by SGM580, ignored by this
  controller) is not traceable in the staged source.
- The program header date renders in staging as "28 DEV 2000" (garbled; consistent
  with 28 DEC 2000 given the display file timestamps).

### 23.4 Commented-out / removed code

- No commented-out code (column 7 '-') was found in SGM553CL.CLP, SGM553.RPG or
  SGM553FM.DSPF; the staged sources contain no removed/retired logic lines.
- Dead code (not commented out, but unreachable): SGM553.RPG lines 110-112 --
  "IF program name not blank, go to START" -- follows an unconditional "go to
  START" in the add/change block and can never execute.
- Unused declarations: the job-name and user-name overlays of the program data
  structure (SGM553.RPG lines 17-18) are declared but never referenced; the
  controller's returned school number, user level and special level are not used
  beyond the auth call.
- The display file carries two generations of change timestamps (91/05/15 original
  author VINCENT; 2000/12/28 rewrite by TEECH on REL-V4R4M0), indicating the screen
  was re-authored for the V4R4 release.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Use | Availability |
|---|---|---|
| SCHPAL | Program access level table (read by SGM553; written by SGM554) | Available (SCSRC; staged in SGM534/SGM537 module folders and `_SUBPROGRAMS`) |
| MENUCTL | Menu control (header values) | Available (CTLSRC) |
| MENUPRF | Menu user profile (auth context) | Available (SCSRC; staged in `_SUBPROGRAMS` and SGM534/SGM537 folders) |
| SCHUSR | School user master (auth context) | Available (SCSRC; staged in `_SUBPROGRAMS` and SGM534/SGM537 folders) |
| SCHUAL | User access level control (auth context) | Available (SCSRC; staged in `_SUBPROGRAMS`) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (auth gate) | Available (SCSRC; staged in `_SUBPROGRAMS`) |
| SGM553 | Main program (this module) | Available (staged) |
| DATE10 | System date with century | Available (CTLSRC) |
| SBMPGM | Batch print utility | Available (CTLSRC) |
| SGM554 | Add/change sub-screen | Not found |
| SGM555 | Program name search | Not found |
| SGM556 | Listing print program | Not found |

### A.3 Display Files

| File | Purpose | Availability |
|---|---|---|
| SGM553FM | Maintenance screen (SCRN1) | Available (staged) |
| SGM580FM | Authority refusal screen (context) | Available (staged in `_SUBPROGRAMS`) |

### A.4 Printer Files

| File | Purpose | Availability |
|---|---|---|
| (print file for SGM556) | Program access level listing | Not found |

### A.5 Summary

- Staged and available: SGM553CL, SGM553, SGM553FM, SCHPAL, MENUCTL, MENUPRF,
  SCHUSR, SCHUAL, SGM580 (+ SGM580FM context), DATE10 (CTLSRC), SBMPGM (CTLSRC).
- Not found: SGM554, SGM555, SGM556, and SGM556's print file. Their behaviour is
  documented from the call sites only; unprovable details are marked "Unable to
  determine from source code."

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SGM553CL.CLP | 31 | `01_SOURCE_FILE\SGM553CL_Program_Access_Level_Control\SGM553CL.CLP` |
| SGM553.RPG | 120 | `01_SOURCE_FILE\SGM553CL_Program_Access_Level_Control\SGM553.RPG` |
| SGM553FM.DSPF | 62 | `01_SOURCE_FILE\SGM553CL_Program_Access_Level_Control\SGM553FM.DSPF` |
| SCHPAL.pf (context) | 12 | `01_SOURCE_FILE\SGM537_Course_Base_Administration\SCHPAL.pf` (also SGM534 folder, `_SUBPROGRAMS`) |
| SGM580.rpg (context) | 149 | `01_SOURCE_FILE\_SUBPROGRAMS\SGM580.rpg` |
| SGM580FM.dspf (context) | 176 | `01_SOURCE_FILE\_SUBPROGRAMS\SGM580FM.dspf` |
| MENUCTL.pf (context) | 10 | `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` |
| MENUPRF.pf (context) | 11 | `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` |
| SCHUSR.pf (context) | 12 | `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` |
| SCHUAL.pf (context) | 9 | `01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf` |

Full text of every file is in the staged source folders above.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md), S601-S765 batch md-only rules; source of truth menu row S620 "Program Access Level Control" / SGM553CL |

## Appendix D: Program Call Matrix

### D.1 SGM553CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority check ('SCH', min level 1, PRGNM 'SGM553') | `_SUBPROGRAMS\SGM580.rpg` |
| SGM553 | Main program (this module) | module folder |

### D.2 SGM553 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century for the banner | Available (CTLSRC) |
| SGM555 | Program name search (Cmd 02) | Not found |
| SGM554 | Add/change sub-screen (Cmd 07 found, Cmd 02 found, Cmd 09 new) | Not found |
| SBMPGM | Submit listing print program SGM556 as batch job (Cmd 05) | Available (CTLSRC) |

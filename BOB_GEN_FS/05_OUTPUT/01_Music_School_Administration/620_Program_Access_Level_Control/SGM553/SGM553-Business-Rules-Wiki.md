# Program Access Level Control
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S620 | Primary Program: SGM553 | Controller: SGM553CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Program Access
Level Control** module (menu S620). The module lets an authorised school user maintain
the system table that records, for each program in the system, the minimum access
level (and an optional special access level) that a school user must have before that
program can be run. From this screen the user can search for a program, page through
the whole table, open an existing program for change, add a new program, or print a
listing of the table.

The content is derived strictly from the staged source:

- `SGM553CL.CLP` (controller, 31 lines)
- `SGM553.RPG` (main program, 120 lines)
- `SGM553FM.DSPF` (display file, 62 lines, one record format SCRN1)
- `SCHPAL.pf` (program access level table definition, staged in the SGM534/SGM537
  module folders and `_SUBPROGRAMS`)
- `SGM580.rpg` + `SGM580FM.dspf` (school user authority check, staged in
  `_SUBPROGRAMS`) -- read to document the entry authorisation exactly as coded
- `MENUCTL.pf`, `MENUPRF.pf`, `SCHUSR.pf`, `SCHUAL.pf` (table definitions, staged)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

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

**Program Access Level Control** is a system administration module of the Music
School Administration System. Every school user has a personal access level (1 to 9,
held in the user access level control table). Separately, each program in the system
can be given its own required access level in the **program access level control
table** (one row per program name, with a program access level and an optional special
access level, plus created/updated audit fields).

When any school-user program starts, the standard authority check (program SGM580)
looks up the calling program's name in this table:

- If the program has a row in the table, the user's access level must be greater
  than or equal to the program's access level; otherwise the user is refused with
  "Program Access Level is needed !".
- If the program has no row, the user's access level only needs to meet the minimum
  level declared by the calling controller (level 1 for this module).

This module (S620) is where those per-program access levels are created, changed and
reviewed. Note that the module protects itself: its own entry check (program name
'SGM553') is performed against the very table it maintains, so a sufficiently high
program access level can lock the maintenance screen itself.

The maintenance screen is an entry/lookup shell: it validates the program name, lets
the user browse the table, and hands the actual add or change over to a sub-screen
program (SGM554). Searching is delegated to program SGM555 and printing to program
SGM556 (submitted as a batch print job through the batch print utility).

## 2. How to Access This Module

- Menu S620 "Program Access Level Control" calls controller program **SGM553CL**.
- The controller retrieves the signed-in user profile, then calls the school user
  authority check (program SGM580) with group 'SCH', minimum access level 1, and
  program name **'SGM553'**. SGM580 resolves the signed-in AS/400 user to a school
  user, reads the user's access level, and applies the program access level recorded
  for 'SGM553' in the program access level control table (if any). If the check does
  not return 'OK' (a "not authorised" screen is shown), the controller ends and the
  module never runs.
- On success the controller calls program **SGM553**, passing only the user's
  internal user number. SGM553 opens the maintenance screen.
- There is no temporary-file setup, no post-processing and no cleanup in the
  controller -- it is a plain two-call chain (auth, then main program).

## 3. User Stories

Full stories with acceptance criteria are in `SGM553-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Have the program access level for this module enforced
- US-003 | See the system date, time and menu header on screen
- US-004 | Find a program by searching its name
- US-005 | Page through the access level table with the roll keys
- US-006 | Open an existing program for access level change
- US-007 | Start a new program access level record
- US-008 | Be told when the program name is missing or unknown
- US-009 | Print the program access level listing
- US-010 | Return to the menu without changing anything

## 4. Business Rules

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

## 5. Process Flow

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

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Signed-in user must resolve to a school user (menu profile + school user master) | SGM580: "School User not exist !" |
| V02 | School user must have a default access level row | SGM580: "User Access Level not being set !" |
| V03 | User access level must meet the minimum level (1) when no program row exists | SGM580: "Access Level is lower than Min Access Level !" |
| V04 | User access level must meet the program access level when a program row exists | SGM580: "Program Access Level is needed !" |
| V05 | Program name must not be blank when opening a record (Cmd 07) | 01 "Program Name cannot be blank !" |
| V06 | Program name must exist in the program access level table (Cmd 07) | 02 "Program Name not exist, please check !" |

## 7. Data Entities

Business names; physical file names in parentheses:

- Program Access Level Control (SCHPAL) -- one row per program: program name (key),
  program access level, special access level, created/updated date, time and user
- User Access Level Control (SCHUAL) -- user access level per user and school, with
  a default flag (read by the authority check)
- School User Master (SCHUSR) -- registered school users with name and password
  (read by the authority check)
- Menu User Profile (MENUPRF) -- maps the signed-in AS/400 user ID to the internal
  school user number (read by the authority check)
- Menu Control (MENUCTL) -- system name, centered system name and screen name shown
  in the screen header

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SGM553CL | School user authority check ('SCH', min level 1, PRGNM 'SGM553'); returns user number, user level, school number, special level | Available (staged in `_SUBPROGRAMS`) |
| SGM553 | SGM553CL | Main program (this module); receives the user number | Available (staged) |
| DATE10 | SGM553 | Get the system date with century for the screen banner | Available (CTLSRC) |
| SGM555 | SGM553 | Program name search (Cmd 02) | Not found |
| SGM554 | SGM553 | Add/change sub-screen (Cmd 07 found record, Cmd 02 found record, Cmd 09 new record); receives program name, user number, add/change flag | Not found |
| SBMPGM | SGM553 | Batch print utility; submits the listing print program as a batch job | Available (CTLSRC) |
| SGM556 | via SBMPGM | Program access level listing print program (Cmd 05) | Not found |

### Database Files Used

| File | Use in this module |
|---|---|
| SCHPAL | Read by SGM553 (chain by program name on Accept; sequential paging on roll keys); written only by SGM554 (not staged) |
| MENUCTL | Read by SGM553 (system name centered, screen name for the header) |
| MENUPRF | Read by SGM580 (signed-in user to internal user number) |
| SCHUSR | Read by SGM580 (school user existence) |
| SCHUAL | Read by SGM580 (user access level via default-flag row) |
| SGM553FM | Display file (SCRN1 maintenance screen) |
| SGM580FM | Display file (SGM580 "not authorised" screen, shown on auth failure) |

## 9. Security and Authorization

- Entry authorisation: controller SGM553CL retrieves the signed-in user profile
  (RTVUSRPRF) and calls SGM580 with group 'SCH', the user profile, minimum access
  level 1 (MINLVL variable initialised to 1), and program name **'SGM553'** -- the
  standard SGM580 pattern, with no mismatch between the controller name and the
  declared program name. The 9-parameter call returns the internal user number,
  user access level, school number and special access level; only the user number is
  passed on to SGM553.
- Authority logic (as coded in SGM580): the signed-in user must map to a school user
  (menu profile + school user master), must have a default access level set (user
  access level control table, default flag 'Y'), and the access level must meet
  either the program access level recorded for 'SGM553' (if a row exists) or the
  minimum level 1 (if no row exists). Any failure shows the "You are not Authorized
  to access" screen and ends the controller with cancel code 'NO'.
- The module is self-protecting: the access level that guards this maintenance
  screen is itself a row in the table maintained by this module (see BR-007).
- There is no additional menu-level, object-level or password re-prompt visible in
  the staged source (the password field of the school user master is loaded by
  SGM580 but no password-entry pass is made from this controller); access is
  enforced by the calling menu and the SGM580 check above.

## 10. Error Messages

Messages as defined in the staged source (number, text, typical trigger):

| # | Program | Text |
|---|---|---|
| 01 | SGM553 | Program Name cannot be blank ! |
| 02 | SGM553 | Program Name not exist, please check ! |
| 1 | SGM580 | School User not exist ! |
| 2 | SGM580 | Access Level is lower than Min Access Level ! |
| 3 | SGM580 | User Access Level not being set ! |
| 4 | SGM580 | Program Access Level is needed ! |

The SGM580 messages are shown inside a framed "You are not Authorized to access /
Press ENTER to Continue" screen (SGM580FM); the SGM553 messages are shown in the red
error line of the maintenance screen with the program name field highlighted.

## 11. Known Gaps and Business Risks

- **SGM554 (add/change sub-screen), SGM555 (search) and SGM556 (print program) are
  not staged.** Their screens, validations, write logic and report layout are
  "Unable to determine from source code."; their roles and parameters are documented
  from the call sites in SGM553.RPG.
- **The actual write to the program access level table is therefore not traceable.**
  The main program opens SCHPAL read-only; all created/updated audit handling
  (created/updated date, time, user) happens inside SGM554. The user number passed
  to SGM554 matches the width of the "Created By / Updated By" fields, which
  indicates -- but does not prove -- that it is used as the audit identity.
- **No duplicate-name check is visible at this level.** Cmd 09 (add) proceeds to
  SGM554 with a blank name; whether a second row for the same program name is
  prevented is "Unable to determine from source code." (the table is defined as
  UNIQUE, which would reject duplicates at the file level).
- **The special access level has no documented consumer at this level.** SGM580
  returns the program's special access level to the calling controller (and this
  controller does not use it); what the special level is for is "Unable to determine
  from source code."
- **The table is a system-wide control with no visible change log in the staged
  source.** Changes made through SGM554 leave only the single "updated by/date/time"
  pair per row; who changed a level and what it was before cannot be established
  from the staged source.
- **Self-locking risk (by design):** setting a program access level on 'SGM553'
  higher than a user's level removes that user's ability to change it again (BR-007).
  Recovery depends on a user with a higher level.

## 12. Considerations for Modernisation

- Replace the one-digit access levels with a named role/permission model so that
  "level 5 for program X" becomes "role Security Admin can maintain access levels".
- The search (SGM555), add/change (SGM554) and print (SGM556) programs are not
  available in the staged source; any modernisation should capture their behaviour
  from the live system first.
- Add a change history/audit log for access level changes (who changed which
  program's level from what to what, and when) instead of a single updated-by pair.
- Surface a full list/browse of the table (the current screen pages one record at a
  time through the roll keys) so administrators can review all controlled programs
  at a glance.
- The self-protecting behaviour (the table guards its own maintenance screen) is
  sound, but a documented break-glass procedure for a locked-out administrator would
  reduce operational risk.

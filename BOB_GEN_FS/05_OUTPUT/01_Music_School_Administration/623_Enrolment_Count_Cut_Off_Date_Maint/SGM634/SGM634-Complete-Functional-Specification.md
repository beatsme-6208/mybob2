# SGM634 -- Enrolment Count Cut-Off Date Maint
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.2) |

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

**Enrolment Count Cut-Off Date Maint** (menu S623) lets an authorised school user
maintain, for the enrolment count program (program key 'SEN500'), the cut-off date used
by each generation month. One record per generation month holds the cut-off day
(1-31) within that month plus a remark; the month (YYYYMM) and the day together form
the cut-off date for that generation month.

The user browses the existing records with the roll keys, finds a month by search
(Cmd 03), prints the table (Cmd 05, submitted print job), adds a new month (Cmd 09),
and -- from the record detail screen -- updates the day/remark (Cmd 07) or deletes the
record (Cmd 24). Every record carries a creation and last-update audit trail (date,
time, user), and the detail screen resolves the last-updated user number to a name.

The records live in a shared statement generation table (SGMPTB) keyed by program,
generation month and day; this module always works on the 'SEN500' rows only. Entry is
gated by the standard school-user authority check (SGM580, group 'SCH', minimum level
1, PRGNM 'SGM634').

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SGM634CL.CLP | 30 | Controller: user profile retrieval, SGM580 auth gate, call to main program |
| SGM634.RPG | 357 | Main program: list screen, detail screen, validation, add/update/delete, print submit |
| SGM634FM.DSPF | 130 | Display file: SCRN1 (list/entry), SCRN2 (detail) |

### 1.2 Scope

In scope: the controller auth flow, both screens, all validation, the browse/search/
add/update/delete operations, the audit stamping, and the print submission.
Out of scope / not traceable: the internal behaviour of SGM633 (listing program),
SBM001 (print driver) and SEN500 (the enrolment count program that consumes the
cut-off date) -- "Unable to determine from source code." (not staged).

## 2. Program Overview

### 2.1 SGM634CL (CLP, controller)

1. Retrieves the signed-in user profile (RTVUSRPRF).
2. Calls SGM580 with PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD
   &STRNUM &SPELVL): user group 'SCH', AS/400 user ID, minimum level 1 (MINLVL
   variable initialised to 1), returned internal user number (INNBR, 5 digits),
   returned user access level (USRLVL), program name 'SGM634', returned cancel code
   (CANCOD, 2 chars), returned school number (STRNUM, 3 digits), returned school
   level (SPELVL).
3. If the cancel code is not 'OK', the controller jumps to END and ends; the module
   never runs.
4. Calls SGM634 with one parameter: the internal user number (&INNBR).
5. Ends (ENDPGM).

### 2.2 SGM634 (RPG, main program)

A fixed-format OPM display program. It:

- receives the internal user number as its single entry parameter and stores it as the
  user ID used for all audit stamps;
- builds the record key with the fixed program key 'SEN500' plus the month and day
  fields;
- loads the menu control record (system banner), retrieves the screen system date with
  century (DAT508) and converts the system date DMY to YMD (DAT507) for the audit
  stamp, and reads the system time;
- runs the screen 1 loop (list/entry) with roll-key browse, Cmd 03 search (SGM632),
  Cmd 05 print (SBM001/SGM633), Cmd 09 add, and Cmd 07 open-existing-record;
- runs the screen 2 loop (detail) in add mode or update mode with Cmd 01 return,
  Cmd 24 delete (update mode only) and Cmd 07 accept (validate, then update or write);
- stamps creation/last-update audit fields from the system date, system time and the
  internal user number, and resolves the last-updated user number to a name via the
  school user master (SCHUSR).

Subroutines: PRINT (submit the listing job) and INITS2 (initialise the detail screen
fields for add mode).

### 2.3 SGM634FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | List/entry: banner (system name, date, time), generation month YYYYMM, cut-off day, error line, command control. Keys: Cmd01 Return, Cmd03 Search Generate YM, Cmd05 Print File, Cmd07 Accept, Cmd09 Add rec, Roll-up/Roll-down. PRINT keyword present. |
| SCRN2 | Detail: banner, generation month, generation day, remark, last updated date/time/by (update mode only), error line, command control. Keys: Cmd01 Return, Cmd07 Accept, Cmd24 Delete (update mode only). |

## 3. Functional Specification

### 3.1 Screen 1 -- List/Entry (SCRN1)

The screen shows the system banner (system name, date with century, time), the
generation month (YYYYMM) labelled "Enrolment Count Cut-off YM.", the cut-off day
labelled "Generate day.", an error line and the command control string.

Sequence per screen entry:

1. Cmd 01 (Return): end the program (no data is written).
2. Cmd 03 (Search Generate YM, loop): clear the search fields and call SGM632 with
   the program key 'SEN500'; if SGM632 returns a zero month (no selection), return to
   screen 1 unchanged; otherwise fill the month and day from the search result and
   open the record detail (GETREC path).
3. Cmd 05 (Print File): submit the print job (subroutine PRINT: SBM001 with program
   'SGM633' and parameter 'SEN500'), then return to screen 1.
4. Cmd 09 (Add rec): initialise the detail screen fields to blank (INITS2), enter add
   mode, and open screen 2.
5. Roll-up (next): read the next record after the current key for program key
   'SEN500'; if none (end of table), position at the first record and read it. Fill
   the month and day and return to screen 1. Roll-down (previous) is symmetric with
   wrap-around to the last record.
6. Validation (every entry): the month must not be zero (error 01); the month must be
   a valid calendar month -- the first day of that month is checked as a full date via
   SGM525 (error 02) -- and its year must be within the allowed range via DAT506
   (DAT506 message). Then the record must exist for that month/day (error 06); if it
   exists and Cmd 07 (Accept) was pressed, the record detail opens (GETREC).
7. GETREC (open detail): initialise the detail fields, then re-read the record; when
   found, load the remark, day, last updated date (converted to display format) and
   last updated time and user number, resolve the user number to a name via the school
   user master, and leave add mode (update mode) so the detail screen shows the audit
   area.

### 3.2 Screen 2 -- Detail (SCRN2)

Shows the generation month, generation day, remark, and (update mode only) the last
updated date, time and user (number and name).

- Cmd 01 (Return): back to screen 1.
- Cmd 24 (Delete, update mode only): re-verify the record exists (chain on the key);
  if found, delete it and return to screen 1.
- Cmd 07 (Accept) validation order:
  1. Add mode only: month must not be zero (error 01); month must be a valid calendar
     month via SGM525 (error 02); year within range via DAT506.
  2. Both modes: day must not be zero (error 03); the month + day combined as a full
     date must be a valid calendar date via SGM525 (error 04).
  3. Add mode only: the record must not already exist for the same month and day
     (error 05).
  4. If Cmd 07 was not pressed, the screen is simply redisplayed.
- On accept: copy the work fields to the record, stamp the last updated date (system
  date YMD), last updated time (system time) and last updated user (internal user
  number); in update mode update the record; in add mode set the program key
  'SEN500', stamp the creation date/time/user and write the new record. Return to
  screen 1.

### 3.3 Print (Cmd 05)

The print command submits a job through the print submission driver (SBM001), naming
the listing program SGM633 and passing 'SEN500' as its parameter. The content and
layout of the listing are "Unable to determine from source code." (SGM633 and SBM001
are not staged). The display file carries the PRINT keyword, but the staged program
submits the job rather than writing a printer file directly.

## 4. Logical Application Structure

```
Menu S623
  +-- SGM634CL (controller)
      +-- SGM580 ............ school user authority gate
      +-- SGM634 ............ main program
            +-- DAT508 .............. system date with century (banner)
            +-- DAT507 .............. date format conversion (audit stamp)
            +-- SGM632 .............. generation table search (Cmd 03)
            +-- SBM001/SGM633 ....... print job submission (Cmd 05)
            +-- SGM525 .............. calendar date validity check
            +-- DAT506 .............. year range check
            +-- MENUCTL ............. system banner record
            +-- SCHUSR ................ last updated user name resolution
            +-- SGMPTB ................ maintained table (program key SEN500)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check
(SGM580, 'SCH', level 1, 'SGM634'). Only an authorised user reaches the main program,
which loads the system banner, date and time and opens screen 1. On screen 1 the user
can roll through the existing 'SEN500' records (with wrap-around), search a
generation month (Cmd 03 via SGM632), print the table (Cmd 05 via SBM001/SGM633), add
a new record (Cmd 09, blank detail screen), or -- once a valid, existing month/day is
on screen -- open the record detail with Cmd 07. Screen 1 validates the month on every
entry and requires the record to exist before it can be opened. On screen 2 the user
can edit the day and remark; Cmd 07 accepts after validating the month (add mode),
the day, and (add mode) the absence of a duplicate, then updates or writes the record
with a full audit stamp; Cmd 24 deletes an existing record. Returning at any point
discards unaccepted changes; nothing is written until an Accept is validated.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S623 Enrolment Count Cut-Off Date Maint] --> B[Controller SGM634CL]
    B --> C[SGM580 school user auth, level 1, program SGM634]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Run SGM634 with the internal user number]
    E --> F[Load system banner, system date and time]
    F --> G[Screen 1: generation month YYYYMM and cut-off day]
    G --> H{Cmd 01 Return}
    H -- yes --> K[End session]
    H -- no --> I{Cmd 03 Search Generate YM}
    I -- yes --> J[SGM632 search returns month and day, record detail opens]
    I -- no --> M{Cmd 05 Print File}
    M -- yes --> N[SBM001 submits SGM633 listing job with SEN500, back to Screen 1]
    M -- no --> O{Cmd 09 Add rec}
    O -- yes --> P[Screen 2 in Add mode with blank fields]
    O -- no --> Q{Roll keys}
    Q -- yes --> R[Next or previous SEN500 record with wrap-around, back to Screen 1]
    Q -- no --> S{Month and day valid}
    S -- no --> G
    S -- yes --> T{Record exists}
    T -- no --> G
    T -- yes --> U{Cmd 07 Accept}
    U -- no --> G
    U -- yes --> V[Screen 2 in Update mode with record detail and audit info]
    J --> V
    V --> W{Cmd 24 Delete}
    W -- yes --> X[Record deleted, back to Screen 1]
    X --> G
    W -- no --> Y{Cmd 07 Accept on Screen 2}
    Y -- no --> V
    Y -- yes --> AA{Add and update validations pass}
    AA -- no --> V
    AA -- yes --> AB[Add mode: write new record with creation audit / Update mode: update record with update audit]
    AB --> G
    P --> Y
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends (ENDPGM) |
| D2 | Cmd 01 Return on screen 1 | command key | program ends (no write) |
| D3 | Search returned a month | SGM632 returned month not zero | back to screen 1 unchanged |
| D4 | Generation month not zero | month field | error 01, stay on screen |
| D5 | Month is a valid calendar month | SGM525 on first day of the month | error 02, stay on screen |
| D6 | Year within allowed range | DAT506 (option records 9911/9912) | DAT506 year-range message, stay on screen |
| D7 | Record exists (screen 1 path) | SGMPTB chain on program key + month + day | error 06, stay on screen 1 |
| D8 | Cmd 07 pressed on screen 1 with record found | command + chain result | screen 1 redisplayed |
| D9 | Roll-up / roll-down positioning | read-next / read-previous with set-first / set-past-first wrap | (always finds a record once any exist; if the table is empty the read fails and the fields are zeroed before revalidation) |
| D10 | Cmd 09 Add rec | command key | screen 2 add mode with blank fields |
| D11 | Screen 2 add-mode month rules | D4-D6 repeated in add mode | errors 01/02/year-range, stay on screen 2 |
| D12 | Cut-off day not zero | day field | error 03, stay on screen 2 |
| D13 | Month + day is a valid calendar date | SGM525 on the combined date | error 04, stay on screen 2 |
| D14 | No existing record for same month + day (add mode) | SGMPTB chain | error 05, stay on screen 2 |
| D15 | Cmd 24 Delete with record still present | chain on the key | record deleted and return to screen 1 |
| D16 | Cmd 07 Accept pressed on screen 2 | command key | screen 2 redisplayed |
| D17 | Add mode vs update mode on accept | add-mode indicator | add: write new record with creation audit; update: update record with last-update audit |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (module not run) |
| Authorising | SGM580 'OK' | Screen 1 (banner/date/time loaded) |
| Screen 1 | Cmd 01 Return | Ended (no write) |
| Screen 1 | validation failure | Screen 1 (error shown) |
| Screen 1 | roll-up / roll-down | Screen 1 (next/previous record, wrap) |
| Screen 1 | Cmd 03 with selection | Screen 2 (update mode, searched record) |
| Screen 1 | Cmd 03 without selection | Screen 1 (unchanged) |
| Screen 1 | Cmd 05 | Print job submitted, Screen 1 |
| Screen 1 | Cmd 09 | Screen 2 (add mode, blank fields) |
| Screen 1 | Cmd 07 with existing record | Screen 2 (update mode, record loaded + audit) |
| Screen 2 | Cmd 01 Return | Screen 1 |
| Screen 2 | Cmd 24 (update mode, record present) | Record deleted, Screen 1 |
| Screen 2 | accept validation failure | Screen 2 (error shown) |
| Screen 2 | Cmd 07 accept (add mode) | New record written, Screen 1 |
| Screen 2 | Cmd 07 accept (update mode) | Record updated with audit stamp, Screen 1 |

## 8. Business Rules

(Embedded in full from `SGM634-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Required
Before any module processing, the controller obtains the signed-in user profile and
checks it against the school user authority (program SGM580, group 'SCH', minimum
access level 1, program name 'SGM634'). If the check does not return 'OK', the
controller exits immediately and the module never runs. On success, the user's internal
user number, access level, default school number and school level are returned and the
internal user number is passed into the main program.
Source: SGM634CL.CLP lines 19-28; SGM580 staged source (parameter list and return
codes 'OK'/'NO'/'AP').

### BR-002: The Module Works Only For The Enrolment Count Program Key 'SEN500'
Every lookup, read, write and delete in this module is fixed to the program key
'SEN500' (the enrolment count program). The key is hardwired into the program (change
dated 14/12/2004, "Set prog as 'SEN500'") and the user has no way to target any other
program's records. Other programs in the system use the same shared table under their
own program keys.
Source: SGM634.RPG header line 8 and line 41; all key builds use the fixed program key.

### BR-003: One Cut-Off Date Per Generation Month
The cut-off date is maintained as a generation month (YYYYMM) plus a cut-off day
(number of the day within that month, 1 to 31). Together they form the cut-off date for
that generation month. Each record can carry a remark of up to 40 characters.
Source: SGM634FM.DSPF (month and day fields on both screens; remark field on screen 2);
SGM634.RPG key structure (program key + month + day).

### BR-004: The Generation Month Is Mandatory And Must Be A Valid YYYYMM Month
On both screens, the generation month must not be zero. It must represent a valid
month: the system builds the first day of that month and checks it as a full calendar
date (invalid months such as 00 or 13 fail), and the year part must fall within the
allowed year range configured in the system option table. Any failure returns the user
to the current screen with the matching error message.
Source: SGM634.RPG lines 122-160 (screen 1) and lines 217-256 (screen 2 add mode);
SGM525 (calendar validity) and DAT506 (year range from option records 9911/9912)
staged sources.

### BR-005: The Cut-Off Day Is Mandatory And Must Be A Valid Day Of That Month
The cut-off day must not be zero. The system combines the generation month and the day
into a full date and checks it as a calendar date, so a day that does not exist in the
entered month (for example 31 in February) is rejected.
Source: SGM634.RPG lines 259-289; SGM525 staged source.

### BR-006: A Duplicate Cut-Off Date Cannot Be Added
When adding a new record, if a record already exists for the same generation month and
day, the add is blocked with the duplicate error and the user stays on screen 2.
Source: SGM634.RPG lines 291-299 (error 05).

### BR-007: Screen 1 Accepts Only Records That Already Exist
On screen 1, after the month/day pass validation, the record must exist in the table;
otherwise the user is told the record does not exist and stays on screen 1. Accept
(Cmd 07) on screen 1 therefore opens the detail screen only for an existing record.
New records are created through the Add rec command (Cmd 09), not through screen 1.
Source: SGM634.RPG lines 162-170 (error 06) and lines 174-193 (open record detail).

### BR-008: Roll Keys Browse All Existing Records With Wrap-Around
The roll-up and roll-down keys move to the next or previous existing record for the
enrolment count program key. If the user is at the last (first) record, the browsing
wraps around to the first (last) record. After each move the screen re-validates
the month/day and record existence as normal.
Source: SGM634.RPG lines 95-118 (read-next / read-previous with set-to-first /
set-past-first wrap).

### BR-009: Search Delegates To The Generation Table Search Program
Cmd 03 (Search Generate YM) opens the shared generation table search program (SGM632)
with the enrolment count program key 'SEN500'. The search lets the user locate a
generation month; when a month is selected, its month and day fill screen 1 and the
record detail opens. If the user leaves the search without a selection (it returns a
zero month), control simply returns to screen 1.
Source: SGM634.RPG lines 67-78; SGM632 staged source (parameter list: program key,
month, day; 'SEN500' selects the enrolment count title).

### BR-010: Every Record Carries A Creation And Update Audit Trail
When a record is added, the system stamps the creation date (system date), creation
time and creating user (internal user number), together with the fixed program key.
When a record is updated, the system stamps the last updated date (system date), last
updated time and last updated user. The screen date/time used for the stamps comes from
the system date-with-century utility and the system clock.
Source: SGM634.RPG lines 303-318; lines 47-58 (system date and time retrieval).

### BR-011: The Last Updated User Is Resolved To A Name
On the detail screen, the "last updated by" internal user number is looked up in the
school user master and the user's name is displayed alongside it. If the user number
cannot be found, the name area is left blank.
Source: SGM634.RPG lines 190-193; SCHUSR staged file definition (key: user number,
name).

### BR-012: Delete Is Available Only From The Detail Screen
Deletion (Cmd 24, shown in red) is only offered on the detail screen for an existing
record (update mode). The system re-verifies the record still exists and then deletes
it; no separate confirmation step exists in the staged source. After deletion the user
returns to screen 1.
Source: SGM634.RPG lines 206-212; SGM634FM.DSPF (Cmd 24 defined only on screen 2 and
shown only in update mode).

### BR-013: Print Is A Submitted Job, Not An Immediate Screen Print
Cmd 05 (Print File) submits the listing job through the print submission driver
(SBM001), which runs the listing program SGM633 with the enrolment count program key
'SEN500' as its parameter. The listing content and layout are "Unable to determine
from source code." (SGM633 is not staged). After submitting, the user returns to
screen 1.
Source: SGM634.RPG lines 80-84 (Cmd 05) and lines 324-329 (print subroutine).

### BR-014: The System Banner Comes From The Menu Control Record
On start-up the program reads the menu control record to obtain the system name, the
centred system name and the screen control string that appear in the screen banner.
No other menu control values are used by the staged code. If the control record cannot
be read, the program continues (no error handling for that case in the staged source).
Source: SGM634.RPG lines 45 (menu control chain) and lines 51-56; MENUCTL staged file
definition (system name, centred name, screen control string fields); SGM634FM.DSPF
banner fields.

### BR-015: No Cross-School Authority Check
The only authorisation in the staged source is the school-user check at the controller
(SGM580). There is no per-school re-check of the user's authority anywhere in the
module; the record set is the global enrolment count table for program key 'SEN500',
not a per-school table.
Source: SGM634CL.CLP (single SGM580 call); SGM634.RPG (no further authority calls).

## 9. User Stories

(Embedded in full from `SGM634-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can change enrolment count
cut-off dates.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I start the module, when the controller runs, then it obtains my signed-in
  user profile and calls the school authority check (SGM580, group 'SCH', minimum
  level 1, program 'SGM634').
- Given the check does not return 'OK', when the controller continues, then it ends
  immediately and no screen is shown.
- Given the check returns 'OK', when the main program starts, then my internal user
  number, access level, default school number and school level are available, and my
  internal user number is used to stamp any record I create or update.
Business Rules Covered: BR-001, BR-015.

### US-002 | Browse the maintained cut-off dates with the roll keys
As a **school administration user**, I want to move through the existing cut-off dates
with the roll keys, so that I can quickly find the month I am after.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given I am on screen 1, when I use the roll-up key, then the system moves to the
  next existing record for the enrolment count program and fills in its generation
  month and cut-off day.
- Given I am on the last record, when I use the roll-up key, then the browsing wraps
  around to the first record (and roll-down wraps to the last record).
- Given the month and day are filled from an existing record, when I press Accept
  (Cmd 07), then the detail screen opens for that record.
Business Rules Covered: BR-002, BR-008.
User Interface: Screen 1 (green-screen title: 'Enrolment Count Cut-off Date Mtd',
internal label 'SGM634-1'); fields: Enrolment Count Cut-off YM (YYYYMM), Generate day;
keys: Cmd 01 Return, Cmd 03 Search Generate YM, Cmd 05 Print File, Cmd 07 Accept,
Cmd 09 Add rec, Roll keys.

### US-003 | Search for a generation month quickly
As a **school administration user**, I want to search the table by generation month,
so that I do not have to roll through months one by one.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given I press Cmd 03 (Search Generate YM) on screen 1, when the search opens, then
  it runs against the enrolment count program's records ('SEN500').
- Given I select a month in the search, when I return, then its generation month and
  cut-off day fill screen 1 and the record detail screen opens.
- Given I leave the search without selecting a month, when I return, then I am back on
  screen 1 with nothing changed.
Business Rules Covered: BR-009.

### US-004 | Add a new cut-off date for a generation month
As a **school administration user**, I want to add the cut-off date for a generation
month, so that the enrolment count program has a valid cut-off date for that month.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I press Cmd 09 (Add rec) on screen 1, when screen 2 opens, then it is in add
  mode with the month, day and remark fields blank and the audit fields hidden.
- Given I enter a valid month, a valid day within that month and an optional remark,
  when I press Cmd 07 (Accept), then a new record is written for the enrolment count
  program with my user number and the system date/time as the creation audit.
- Given a record already exists for the same month and day, when I press Accept, then
  the error "Generate rec with the same date exist.Pls check." is shown and nothing is
  written.
Business Rules Covered: BR-002, BR-003, BR-006, BR-010.
User Interface: Screen 2, add mode (green-screen title: 'Payment Statement Generation
Table' -- a leftover title from the shared statement generation family; internal label
'SGM631-2'); fields: Generation Month (YYYYMM), Generation Day, Remark; keys: Cmd 01
Return, Cmd 07 Accept (Cmd 24 Delete is not shown in add mode).

### US-005 | Update an existing cut-off date or its remark
As a **school administration user**, I want to change the cut-off day or the remark of
an existing month, so that the enrolment count uses the corrected date.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I open an existing record (via Accept on screen 1 or via search), when screen 2
  opens, then it shows the generation month, generation day, remark and the last
  updated date, time and user (number and name).
- Given I change the day or the remark, when I press Cmd 07 (Accept), then the record
  is updated and the last updated date, time and user are stamped with the system
  date, system time and my user number.
- Given I change nothing, when I press Cmd 07 (Accept), then the record is still
  re-stamped with the current audit values and saved (the source always re-stamps on
  accept in update mode).
Business Rules Covered: BR-007, BR-010.

### US-006 | Delete a cut-off date record
As a **school administration user**, I want to delete a cut-off date record for a
month, so that an incorrect month is not used by the enrolment count.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given I have an existing record open on screen 2, when I press Cmd 24 (Delete, shown
  in red), then the record is verified to still exist and is deleted, and I return to
  screen 1.
- Given the record was added in the same session (add mode), when I look at the
  available keys, then Cmd 24 is not offered; deletion is only possible for existing
  records.
- Given I press Cmd 24, when the delete happens, then no confirmation prompt appears
  in the staged source.
Business Rules Covered: BR-012.

### US-007 | Have every entry validated against the calendar rules
As a **school administration user**, I want impossible dates rejected with a clear
message, so that the enrolment count never runs on a meaningless cut-off date.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I leave the generation month blank/zero, when I proceed, then "Generate month
  must be entered." is shown.
- Given I enter a month that is not a real month (for example month 00 or 13), when I
  proceed, then "Generate month must be in YYYYMM format." is shown.
- Given I enter a month whose year is outside the allowed range, when I proceed, then
  the year-range message "Year MUST be within <from> and <to>." is shown.
- Given I leave the day blank/zero, when I accept on screen 2, then "Day number must
  be entered." is shown.
- Given I enter a day that does not exist in the month (for example 31 in February),
  when I accept on screen 2, then "Day number must within the generate month." is
  shown.
- Given I try to accept a month/day on screen 1 for which no record exists, when the
  check runs, then "Statement generate rec does not exist.Pls check." is shown and I
  stay on screen 1.
Business Rules Covered: BR-004, BR-005, BR-006, BR-007.

### US-008 | See who last changed a record and when
As a **school administration user**, I want to see the audit details on the detail
screen, so that I know who last changed a cut-off date and when.
Priority: P2 | Confidence: High
Acceptance criteria:
- Given I open an existing record, when screen 2 is displayed, then the last updated
  date, the last updated time and the last updated by (user number and user name) are
  shown.
- Given the last updated user number cannot be found in the school user master, when
  the screen is displayed, then the name area is left blank while the number is still
  shown.
Business Rules Covered: BR-010, BR-011.
User Interface: Screen 2, update mode (green-screen title: 'Payment Statement
Generation Table' -- leftover title; internal label 'SGM631-2'); display-only audit
area: Last Updated Date, Last Updated time, Last Updated By number and name.

### US-009 | Print the maintained cut-off date table
As a **school administration user**, I want to print the table of maintained cut-off
dates, so that I can keep a hard copy for the records.
Priority: P2 | Confidence: Medium
Acceptance criteria:
- Given I press Cmd 05 (Print File) on screen 1, when the command is processed, then a
  print job is submitted that runs the listing program with the enrolment count
  program key 'SEN500'.
- Given the job is submitted, when the screen returns, then I am back on screen 1
  (the listing itself is produced by the print job).
- The exact listing content and layout are "Unable to determine from source code."
  (the listing program is not staged).
Business Rules Covered: BR-013.

## 9A. Embedded ERD (Business View)

(Full content of `SGM634-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Statement Generation | SGMPTB | Program key + Generation month + Day | Primary table: the maintained enrolment count cut-off dates (program key 'SEN500') |
| School User | SCHUSR | Internal user number | Audit owner: created by / last updated by, name resolution |
| Menu Control | MENUCTL | Control key 1 | System banner values (system name, screen control string) |
| Enrolment Count Program | SEN500 (program, no staged file) | Program ID 'SEN500' | Conceptual consumer of the cut-off date |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STATEMENT_GENERATION }o--|| SCHOOL_USER : "created by"
    STATEMENT_GENERATION }o--|| SCHOOL_USER : "updated by"
    STATEMENT_GENERATION }o--|| ENROLMENT_COUNT_PROGRAM : "cut-off date for"

    STATEMENT_GENERATION {
        string ProgramKey
        string GenerationMonth
        number CutOffDay
        string Remark
        date CreatedDate
        time CreatedTime
        string CreatedBy
        date LastUpdatedDate
        time LastUpdatedTime
        string LastUpdatedBy
    }
    SCHOOL_USER {
        number InternalUserNumber
        string UserName
    }
    ENROLMENT_COUNT_PROGRAM {
        string ProgramId
        string Purpose
    }
    MENU_CONTROL {
        string SystemName
        string CenteredSystemName
        string ScreenControlString
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Statement Generation (SGMPTB)

Shared generation table; this module maintains the rows for program key 'SEN500'.
Physical file definition is not staged; fields documented from program usage.

| Field | Type | Business meaning |
|---|---|---|
| SPBPGM | Char 8 | Program key; fixed to 'SEN500' in this module (key part 1) |
| SPBIYM | Numeric 6 | Generation month YYYYMM (key part 2) |
| SPBDAY | Numeric 2 | Cut-off day within the generation month, 1 to 31 (key part 3) |
| SPBDSC | Char 40 | Remark maintained by the user |
| SPBCDT | Numeric 8 | Created date (YYYYMMDD), stamped on add |
| SPBCTI | Numeric 6 | Created time, stamped on add |
| SPBCID | Numeric 5 | Created by (internal user number), stamped on add |
| SPBUDT | Numeric 8 | Last updated date (YYYYMMDD), stamped on update |
| SPBUTI | Numeric 6 | Last updated time, stamped on update |
| SPBUID | Numeric 5 | Last updated by (internal user number), stamped on update |

#### 9A.3.2 School User (SCHUSR)

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | Numeric 5 | Internal user number (key) |
| SCHNAM | Char 30 | User name (resolved for the "last updated by" display) |

(Additional fields exist in the staged file definition -- password, created/updated
audit -- but are not used by this module.)

#### 9A.3.3 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| CTLNAM | Char 40 | System name |
| CTLCTR | Char 40 | Centred system name (shown in the screen banner) |
| CTLSCR | Char 78 | Screen control string (shown at the bottom of the screen) |

#### 9A.3.4 Enrolment Count Program (SEN500)

Conceptual entity: the enrolment count program that consumes the maintained cut-off
dates. It is referenced only by its program key 'SEN500'; no staged file or program
source exists for it in this module.

| Field | Type | Business meaning |
|---|---|---|
| Program ID | Char | 'SEN500' -- the enrolment count program key used as the row key |
| Purpose | Text | Consumes the per-month cut-off date (behaviour: Unable to determine from source code.) |

### 9A.4 Relationship Descriptions

- **STATEMENT_GENERATION -- SCHOOL_USER (created by):** each record's creation audit
  holds an internal user number; many records can be created by the same user.
- **STATEMENT_GENERATION -- SCHOOL_USER (updated by):** each record's last-updated
  audit holds an internal user number; the detail screen resolves it to the user's
  name in the school user master.
- **STATEMENT_GENERATION -- ENROLMENT_COUNT_PROGRAM:** every row maintained by this
  module belongs to the enrolment count program key 'SEN500'; one row per generation
  month + day defines that month's cut-off date for the enrolment count.
- **MENU_CONTROL** is a standalone system-wide record read once at start-up for the
  screen banner; it has no data-level relationship to the maintained records.

### 9A.5 Key Design Notes

- The module is a single-table maintenance screen: all reads, writes, updates and
  deletes target SGMPTB rows for the fixed program key 'SEN500'.
- The key is three-part (program key + month + day), so the same month can hold only
  one record per program; a duplicate month + day on add is rejected.
- Entity names in the diagram are business terms; physical file and field names appear
  in the overview table and definitions only, per the Business View v2 standard.
- The shared table is also used by other statement generation modules under their own
  program keys (for example the payment statement generation date module, program
  family SGM631/SGM632/SGM633); this module never touches those rows.
- The detail screen still carries the "Payment Statement Generation Table" title and
  the 'SGM631-2' label from that shared family; the screen 1 title
  ("Enrolment Count Cut-off Date Mtd") is the authoritative name of this module.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Generation month must be entered (screen 1 and screen 2 add mode) | 01 "Generate month must be entered." |
| V02 | Generation month must be a valid YYYYMM month (checked as first day of the month) | 02 "Generate month must be in YYYYMM format." |
| V03 | Year must be within the allowed range (option records 9911/9912) | DAT506 message "Year MUST be within <from> and <to>." |
| V04 | Cut-off day must be entered (screen 2) | 03 "Day number must be entered." |
| V05 | Cut-off day must be a valid day of the entered month (full-date check) | 04 "Day number must within the generate month." |
| V06 | No existing record for the same month and day (add mode only) | 05 "Generate rec with the same date exist.Pls check." |
| V07 | The record must exist before screen 1 can open it | 06 "Statement generate rec does not exist.Pls check." |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Cut-off date record | SGMPTB (program key 'SEN500') | Generation month + cut-off day + remark, with creation/update audit |
| Menu control record | MENUCTL | System banner (system name, screen control string) |
| School user | SCHUSR | Audit user identity (number + resolved name) |
| Search selection | SGM632 (in-session) | Locates a generation month and opens its record |
| Print job | SBM001 -> SGM633 | Submitted listing of the maintained table |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SGM634FM | Display | read/write | SCRN1 list/entry, SCRN2 detail |
| MENUCTL | Disk | read (chain at start-up) | System banner values (system name, centred name, screen control string) |
| SCHUSR | Disk | read (chain) | Last updated user name resolution |
| SGMPTB | Disk | update (chain/read/rewrite/update/delete) | The maintained table (program key 'SEN500') |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters the generation month (YYYYMM) on screen 1 and, on screen 2,
   the cut-off day and remark; Cmd 03 (SGM632) fills month/day from the search
   selection; roll keys fill month/day from the read record.
2. **Derivation:** system date with century (DAT508) for the banner; system date DMY to
   YMD (DAT507) for the audit stamp; system time (clock) for the audit stamp; internal
   user number (entry parameter) for the audit user; last updated user number to user
   name (SCHUSR chain).
3. **Validation:** month presence (error 01), month calendar validity (SGM525, error
   02), year range (DAT506), day presence (error 03), full-date validity (SGM525,
   error 04), duplicate check on add (error 05), existence check on screen 1 (error
   06).
4. **Output:** in add mode a new SGMPTB record (program key 'SEN500', month, day,
   remark, creation audit); in update mode the same record updated with the
   last-update audit; Cmd 24 deletes the record; Cmd 05 submits the SGM633 listing
   job via SBM001 (listing content: Unable to determine from source code.).

## 14. User Interface Analysis

### 14.1 SCRN1 -- List/entry screen
(green-screen title: 'Enrolment Count Cut-off Date Mtd', internal label 'SGM634-1')

| Field (business) | Behaviour |
|---|---|
| System name banner | From menu control record (display only) |
| Date banner | System date with century (display only) |
| Time | System time (display only) |
| Enrolment Count Cut-off YM | Editable, 6 digits (YYYYMM); highlights on error |
| Generate day | Editable, 2 digits (cut-off day of the month); highlights on error |
| (YYYYMM) hint | Static format hint next to the month field |
| Error line | Numbered validation messages (section 10) |
| Command control | Static key hints (Return / Search / Print / Accept / Add / Roll) |
| Keys | Cmd 01 Return, Cmd 03 Search Generate YM, Cmd 05 Print File, Cmd 07 Accept, Cmd 09 Add rec, Roll-up, Roll-down |

### 14.2 SCRN2 -- Detail screen
(green-screen title: 'Payment Statement Generation Table' -- leftover title from the
shared statement generation family; internal label 'SGM631-2')

| Field (business) | Behaviour |
|---|---|
| Generation Month | Editable (blank/protected in add mode per screen indicators), 6 digits (YYYYMM) |
| Generation Day | Editable, 2 digits; highlights on error |
| Remark | Editable, 40 characters |
| Last Updated Date / time | Display only, update mode only |
| Last Updated By (number and name) | Display only, update mode only; name resolved from school user master |
| Error line | Numbered validation messages (section 10) |
| Command control | Static key hints (Return / Accept / Delete) |
| Keys | Cmd 01 Return, Cmd 07 Accept, Cmd 24 Delete (update mode only, red) |

## 15. Reports

The module produces no direct printer-file output in the staged source. Cmd 05
(Print File) submits a job through the print submission driver (SBM001) that runs the
listing program SGM633 with parameter 'SEN500'. The display file carries the PRINT
keyword, but no print routine writes a printer file in the staged source. The listing
content and layout are "Unable to determine from source code." (SGM633 not staged).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SGM634CL | School user authority check ('SCH', level 1, PRGNM 'SGM634') | Available |
| 2 | SGM634 | SGM634CL | Main program (this module) | Available (staged) |
| 3 | DAT508 | SGM634 | System date with century (screen banner) | Available |
| 4 | DAT507 | SGM634 | Date format conversion (DMY to YMD) for the audit stamp | Available (CTLSRC) |
| 5 | SGM632 | SGM634 | Generation table search (Cmd 03), run with 'SEN500' | Available (staged) |
| 6 | SGM525 | SGM634 | Calendar date validity (month; month + day) | Available |
| 7 | DAT506 | SGM634 | Year range check (option records 9911/9912) | Available |
| 8 | SBM001 | SGM634 | Print job submission driver (Cmd 05) | Not found |
| 9 | SGM633 | SBM001 | Listing/print program, run with 'SEN500' | Not found |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SGM634FM | SCRN1, SCRN2 | SGM634 |

## 17. Error Handling

- All validation failures raise one of the six numbered messages (01-06, listed in
  section 10) or the DAT506 year-range message on the error line and return the user
  to the current screen; entered values are not lost on re-entry.
- The screen 1 existence check (error 06) also sets the highlight indicators for the
  month and day fields, so the invalid pair is visible when the screen is redisplayed.
- Cmd 01 (Return) on screen 1 ends the program; no data is written at that point.
- There is no error handling around the menu control chain at start-up (a failed
  chain continues); the audit-stamp utilities (DAT508/DAT507) and the school user
  chain are assumed to succeed.
- The delete path re-verifies the record before deleting; if it is no longer present
  the delete is simply skipped and the user returns to screen 1.

## 18. Security

- Entry gate: SGM580 (group 'SCH', minimum level 1, PRGNM 'SGM634' -- the controller's
  own program name; no program-name mismatch). The returned internal user number and
  access level are passed into the program; a non-'OK' cancel code ends the run at
  once.
- No cross-school check: there is no SGM527 (or equivalent) call anywhere in the
  staged source; the maintained table is global for the program key 'SEN500', not
  split by school.
- Audit: every create and update is stamped with the user's internal number, the
  system date and the system time, so changes are attributable even though there is no
  separate approval step.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S623 Enrolment Count Cut-Off Date Maint] --> L2[Level 2: SGM634CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[SGM634 main program]
    L3b --> L4a[DAT508 system date with century]
    L3b --> L4b[DAT507 date convert]
    L3b --> L4c[SGM632 generation table search]
    L3b --> L4d[SBM001 print job submission]
    L3b --> L4e[SGM525 calendar date validity]
    L3b --> L4f[DAT506 year range check]
    L4d --> L5a[SGM633 listing program]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S623 | 1 |
| 2 | SGM634CL | 1 |
| 3 | SGM580, SGM634 | 2 |
| 4 | DAT508, DAT507, SGM632, SBM001, SGM525, DAT506 | 6 |
| 5 | SGM633 | 1 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S623] --> CLP[SGM634CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> P[SGM634 main program]
    P --> B1[DAT508 system date]
    P --> B2[DAT507 date convert]
    P --> B3[SGM632 search]
    P --> B4[SGM525 date validity]
    P --> B5[DAT506 year range]
    P --> B6[SBM001 print submit]
    B6 --> B7[SGM633 listing program]
    P --> F1[SGM634FM display file]
    P --> F2[MENUCTL control record]
    P --> F3[SCHUSR school user master]
    P --> F4[SGMPTB statement generation table]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens (SCRN1 list/entry; SCRN2 detail with
  update-mode-only audit area and delete key).
- **Business logic:** single OPM RPG program (SGM634) implementing validation,
  browse/search, add/update/delete and audit stamping.
- **Control/orchestration:** OPM CL controller (SGM634CL) owning the user profile
  retrieval and the SGM580 authorisation gate.
- **Data:** one shared generation table (SGMPTB) restricted to the 'SEN500' rows,
  plus read-only lookups (menu control, school user master).
- **External:** print listing performed by SGM633 via the SBM001 driver (not staged;
  content "Unable to determine from source code.").

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 357-line fixed-format OPM RPG with two tag-based screen loops (SCR01/SCR02) and two
  subroutines (PRINT, INITS2); control flow is TAG/GOTO based.
- The month validation block on screen 1 and the add-mode validation block on screen 2
  are near-duplicates (same date-build + SGM525 + DAT506 sequence, separate error
  handling per screen).
- The roll-up/roll-down blocks are mirror images of each other (read-next/read-previous
  with set-first/set-past-first wrap).

### 23.2 Notable Patterns

- Fixed program key pattern: the program key 'SEN500' is hardwired into the key list
  and reused for the search call (SGM632) and the print parameter (SGM633), so one
  maintenance screen serves one consumer of the shared generation table.
- Audit stamping from the system date/time and the entry-parameter user number on both
  write and update paths; user name resolved at display time (SCHUSR).
- Menu control banner pattern: one chain of MENUCTL at start-up feeds the banner and
  command control fields by field name match.
- Indicator-driven field enablement: the month/day highlight (reverse/blink) is set on
  specific validation failures and cleared on each screen entry; the update-mode-only
  audit area and the delete key are gated by the same add-mode indicator.

### 23.3 Missing Documentation

- SGM633 (listing program), SBM001 (print driver) and SEN500 (enrolment count
  program) are not staged -- interfaces documented from call sites only.
- The SGMPTB physical file definition is not staged; field types are inferred from
  usage.
- The business meaning of the option records used by DAT506 (9911/9912, from/to year)
  is not documented in this module's source.

### 23.4 Modification History and Commented-out Code

No commented-out code (column 7 '-') was found in the staged listing of SGM634.RPG or
SGM634FM.DSPF. The header change history of SGM634.RPG records:

| Date | Name | Change |
|---|---|---|
| 30/09/2003 | TAY LAI HOON | Program created ("Enrolment Count Cut-off Date Mtd") |
| 14/12/2004 | TAYLH | Set prog as 'SEN500' (program key fixed to the enrolment count program) |

Other observations carried over from the shared statement generation template:

| Item | What was observed |
|---|---|
| SGM634FM.DSPF SCRN2 title | "Payment Statement Generation Table" -- leftover title from the SGM631 family this screen was copied from |
| SGM634FM.DSPF SCRN2 label | 'SGM631-2' -- leftover internal label |
| SGM634.RPG line 86 | Comment "Cmd 09 = Add rec" sits on the command line coded as "CMD 05" (copy-paste residue; the actual command is Cmd 09 per the screen control string) |
| SGM634FM.DSPF header | Reference to template TBLBYR and an earlier 91/05/17 creation stamp (shared template origin) |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SGM634FM | Display file (staged) | Available |
| SGMPTB | Statement generation table (primary; program key 'SEN500') | Not found (definition not staged; fields documented from usage) |
| MENUCTL | Menu control (system banner) | Available (CTLSRC) |
| SCHUSR | School user master (audit name resolution) | Available (staged) |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available |
| SGM634 | Available (staged) |
| DAT508 | Available |
| DAT507 | Available (CTLSRC) |
| SGM632 | Available (staged) |
| SGM525 | Available |
| DAT506 | Available |
| SBM001 | Not found |
| SGM633 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SGM634FM | Available (staged) |

### A.4 Printer Files

None used directly by the staged program (print via SBM001/SGM633; no PRTF staged).

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 9 external program calls: 7 Available (SGM580, SGM634, DAT508, DAT507, SGM632,
  SGM525, DAT506) and 2 Not found (SBM001, SGM633).
- 1 display file staged; 0 printer files; 1 data file definition not staged (SGMPTB).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SGM634CL.CLP | 30 | 01_SOURCE_FILE/SGM634CL_Enrolment_Count_CutOff_Date_Maint/SGM634CL.CLP |
| SGM634.RPG | 357 | 01_SOURCE_FILE/SGM634CL_Enrolment_Count_CutOff_Date_Maint/SGM634.RPG |
| SGM634FM.DSPF | 130 | 01_SOURCE_FILE/SGM634CL_Enrolment_Count_CutOff_Date_Maint/SGM634FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SGM634CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SGM634') | _SUBPROGRAMS (SGM580.rpg) |
| SGM634 | Main program (1 parameter: internal user number) | This module folder |

### D.2 SGM634 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date with century (banner) | _SUBPROGRAMS (DAT508.rpg) |
| DAT507 | DMY to YMD date conversion (audit stamp) | CTLSRC (confirmed available) |
| SGM632 | Generation table search (Cmd 03, run with 'SEN500') | 01_SOURCE_FILE/SGM632_Pymt_Statement_Generation_Date_Enq |
| SGM525 | Calendar date validity (month; month + day) | _SUBPROGRAMS (SGM525.rpg) |
| DAT506 | Year range check (option records 9911/9912) | _SUBPROGRAMS (DAT506.rpg) |
| SBM001 | Print job submission (Cmd 05) | Not found |
| SGM633 | Listing program (run by SBM001 with 'SEN500') | Not found |

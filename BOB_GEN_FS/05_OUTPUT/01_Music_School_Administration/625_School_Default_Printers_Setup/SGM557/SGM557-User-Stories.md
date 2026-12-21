# School Default Printers Setup
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **School Default Printers Setup**
module (menu S625, program SGM557 / controller SGM557CL). Every story is traceable
to the staged source (`SGM557CL.CLP`, `SGM557.RPG`, `SGM557FM.DSPF`). Acceptance
criteria are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S625 -- School Default Printers Setup |
| Primary Program | SGM557 |
| Controller | SGM557CL |
| Menu | S625 School Default Printers Setup |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH', program 'SGM557') |
| Source Files | SGM557CL.CLP (31L), SGM557.RPG (138L), SGM557FM.DSPF (67L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access, Authorization and Screen Setup | US-001, US-002 |
| Epic 2: Finding and Adding Records | US-003, US-004 |
| Epic 3: Data Quality Feedback | US-005 |
| Epic 4: Browsing the Master | US-006 |
| Epic 5: Reporting and Exit | US-007, US-008 |

## How to Access This Module

Menu S625 "School Default Printers Setup" runs controller SGM557CL. After the
school-user authorisation check (SGM580, group 'SCH', minimum level 1, program
'SGM557') succeeds, the controller calls program SGM557 with the user's internal
user number. The user then sees the single record screen showing the control
values, the date and time, and the Terminal ID and Program Name fields.

## Epic 1: Access, Authorization and Screen Setup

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

## Epic 2: Finding and Adding Records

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

## Epic 3: Data Quality Feedback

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

## Epic 4: Browsing the Master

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

## Epic 5: Reporting and Exit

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

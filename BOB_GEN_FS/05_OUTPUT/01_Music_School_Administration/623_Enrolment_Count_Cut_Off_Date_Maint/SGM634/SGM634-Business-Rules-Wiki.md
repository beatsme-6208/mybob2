# Enrolment Count Cut-Off Date Maint
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S623 | Primary Program: SGM634 | Controller: SGM634CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Enrolment Count
Cut-Off Date Maint** module (menu S623). The module lets an authorised school user
maintain the cut-off date used by the enrolment count program (program key 'SEN500')
for each generation month. For each generation month (YYYYMM) the user maintains one
record holding the cut-off day of that month plus a remark, and the system keeps a full
audit trail (created by/date/time, last updated by/date/time).

The content is derived strictly from the staged source:

- `SGM634CL.CLP` (controller, 30 lines)
- `SGM634.RPG` (main program, 357 lines)
- `SGM634FM.DSPF` (display file, 2 record formats: SCRN1, SCRN2)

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

**Enrolment Count Cut-Off Date Maint** is a maintenance module of the Music School
Administration System. The enrolment count program (program key 'SEN500') needs, for
each generation month, a cut-off date: the last day of that month up to which enrolment
counts are taken. This module is where that date is maintained.

A school administration user:

1. Browses the existing cut-off dates for the enrolment count program using the roll
   keys, or finds a specific one by searching the generation month.
2. Adds a new cut-off date for a generation month (month YYYYMM plus the cut-off day).
3. Updates the day or the remark of an existing month.
4. Deletes a record for a month.
5. Prints the maintained table.

Every record carries a remark (up to 40 characters) and a full audit trail: who created
it, when, and who last updated it and when. The "last updated by" number is resolved to
the user's name on screen.

The records live in a shared statement generation table that is keyed by program,
generation month and day. This module always works on the row for program key 'SEN500'
(the enrolment count program); the program key is fixed by the program and is not
something the user can change. The table is shared with other statement generation
modules (for example the payment statement generation date module), each using its own
program key.

## 2. How to Access This Module

- Menu S623 "Enrolment Count Cut-Off Date Maint" calls controller program **SGM634CL**.
- The controller first runs the standard school-user authorisation check (program
  SGM580, group 'SCH', minimum access level 1, program name 'SGM634'). If the check
  does not return 'OK', the controller ends without running the module.
- The controller then runs program **SGM634**, passing the user's internal user number.
- Screen 1 ("Enrolment Count Cut-off Date Mtd" on the green screen) shows the
  generation month (YYYYMM) and the cut-off day, with command keys for Return, Search
  Generate YM, Print File, Accept (open the selected record), Add rec, and the roll
  keys to browse.
- Screen 2 shows the record detail: generation month, generation day, remark, and the
  last updated date/time/by; here the user can Accept (save changes) or Delete the
  record.

## 3. User Stories

Full stories with acceptance criteria are in `SGM634-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Browse the maintained cut-off dates with the roll keys
- US-003 | Search for a generation month quickly
- US-004 | Add a new cut-off date for a generation month
- US-005 | Update an existing cut-off date or its remark
- US-006 | Delete a cut-off date record
- US-007 | Have every entry validated against the calendar rules
- US-008 | See who last changed a record and when
- US-009 | Print the maintained cut-off date table

## 4. Business Rules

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
enrolment count program key. If the user is at the last (or first) record, the browsing
wraps around to the first (or last) record. After each move the screen re-validates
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

## 5. Process Flow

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

## 6. Validation Rules

| # | Rule | Field or Condition | What Happens If It Fails |
|---|---|---|---|
| V01 | Generation month must be entered | Screen 1 and screen 2 (add mode) | Error "Generate month must be entered."; stay on current screen |
| V02 | Generation month must be a valid YYYYMM month | Month checked as the first day of that month | Error "Generate month must be in YYYYMM format."; stay on current screen |
| V03 | Year must be within the allowed range | Year part of the month (option records 9911/9912) | Year-range error from DAT506 ("Year MUST be within ... and ..."); stay on current screen |
| V04 | Cut-off day must be entered | Screen 2 | Error "Day number must be entered."; stay on screen 2 |
| V05 | Cut-off day must be a valid day of the entered month | Month + day checked as a full calendar date | Error "Day number must within the generate month."; stay on screen 2 |
| V06 | No existing record for the same month and day (add mode only) | Screen 2 | Error "Generate rec with the same date exist.Pls check."; stay on screen 2 |
| V07 | The record must exist before screen 1 can open it | Screen 1 Accept path | Error "Statement generate rec does not exist.Pls check."; stay on screen 1 |

## 7. Data Entities

Business names; physical file names in parentheses:

- Statement Generation (SGMPTB) -- shared generation table: program key, generation
  month (YYYYMM), generation day, remark, created by/date/time, last updated by/date/time
- School User (SCHUSR) -- internal user number, user name (resolves the "last updated
  by" name shown on screen)
- Menu Control (MENUCTL) -- system name, centred system name, screen control string
  (screen banner)
- Enrolment Count Program (SEN500) -- conceptual consumer of the cut-off date; no
  staged file (the program itself is not in the staged source for this module)

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SGM634CL | School user authority check ('SCH', level 1, PRGNM 'SGM634') | Available |
| SGM634 | SGM634CL | Main program (this module) | Available (staged) |
| DAT508 | SGM634 | Get system date with century (screen display) | Available |
| DAT507 | SGM634 | Date format conversion (DMY to YMD) for the audit stamp | Available (CTLSRC) |
| SGM632 | SGM634 | Generation table search (Cmd 03), run with 'SEN500' | Available (staged) |
| SGM525 | SGM634 | Calendar date validity check (month; month + day) | Available |
| DAT506 | SGM634 | Year range check (option records 9911/9912) | Available |
| SBM001 | SGM634 | Print job submission driver (Cmd 05) | Not found |
| SGM633 | SBM001 | Listing/print program, run with 'SEN500' | Not found |

### Database Files Used

| File | Use in this module |
|---|---|
| MENUCTL | Read (menu control banner values at start-up) |
| SCHUSR | Read (last updated user name resolution) |
| SGMPTB | Read / write / update / delete (the maintained table, program key 'SEN500') |
| SGM634FM | Display (SCRN1 list screen, SCRN2 detail screen) |

## 9. Security and Authorization

- Entry authorisation: controller SGM634CL calls SGM580 with group 'SCH', the
  signed-in user profile, minimum access level 1, and program name 'SGM634'. The
  internal user number, access level, default school number and school level are
  returned; a non-'OK' cancel code ends the controller at once and the module never
  runs.
- No further authorisation exists in the staged source: there is no per-school re-check
  (no SGM527 call) and no per-user restriction on which months can be added, changed or
  deleted.
- The authorisation is therefore a single front door: any user who passes the school
  user check at level 1 can add, update or delete any enrolment count cut-off record.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

Messages as defined in the program (number, text, typical trigger):

| # | Text | When Shown |
|---|---|---|
| 01 | Generate month must be entered. | Screen 1 or screen 2 (add mode) with a zero month |
| 02 | Generate month must be in YYYYMM format. | Month is not a valid calendar month |
| 03 | Day number must be entered. | Screen 2 with a zero day |
| 04 | Day number must within the generate month. | Month + day is not a real calendar date |
| 05 | Generate rec with the same date exist.Pls check. | Add mode with an existing month + day |
| 06 | Statement generate rec does not exist.Pls check. | Screen 1 where no record exists for the month + day |

Additionally, the year-range check (DAT506) returns its own message: "Year MUST be
within <from year> and <to year>." with the from/to years filled in from the option
records (9911/9912).

## 11. Known Gaps and Business Risks

- **The shared table (SGMPTB) definition is not staged.** Field layouts are documented
  from program usage only; "Unable to determine from source code." for fields beyond
  those referenced.
- **The print path (SBM001 and SGM633) is not staged.** What the Cmd 05 print produces
  (layout, selection, output destination) is "Unable to determine from source code."
- **The enrolment count program (SEN500) is not staged.** How the maintained cut-off
  date is actually consumed by the enrolment count generation (for example how counts
  are cut off on that day) is "Unable to determine from source code." from this module
  alone.
- **Delete has no confirmation step in the staged source.** Cmd 24 on the detail screen
  deletes the record as soon as it is pressed; the risk of an unintended deletion is
  mitigated only by the record having to be opened first.
- **A single front-door authorisation.** Level-1 school users can change the cut-off
  dates that drive enrolment counting, with no per-school split and no separate
  approval; the business intent of restricting this to a specific role is "Unable to
  determine from source code."
- **Stale screen titles on the detail screen.** The detail screen still carries the
  title "Payment Statement Generation Table" and an internal label from the older
  statement generation module family; the green-screen title of screen 1 is the
  correct "Enrolment Count Cut-off Date Mtd". Users should rely on screen 1's title.
- **Year range depends on option records 9911/9912.** If those option records are
  missing, the year-range check behaves per DAT506's staged source (both bounds read as
  zero, so the "date is zero" and comparison logic determines the outcome); the
  business intent is "Unable to determine from source code."
- **No commented-out code** was found in the staged listing; the header change history
  records creation on 30/09/2003 and the 14/12/2004 change "Set prog as 'SEN500'".

## 12. Considerations for Modernisation

- Replace the fixed program key 'SEN500' with a selectable scope (or a configuration
  entry per program that shares the generation table), so the same maintenance screen
  can serve the other statement generation programs without code changes.
- Add a confirmation dialog before deletion, and consider a soft delete (status flag)
  so that a month's cut-off date can be recovered.
- Standardise the detail screen title (currently a leftover from the payment statement
  generation family) and the screen labels across the family of modules that share
  this table.
- Add range validation for the day (1-31) with a friendlier message, and consider
  defaulting the month to the current system month on screen 1.
- Extend the audit trail with the user's name stored at write time (today the name is
  resolved only for display of the last updater).
- Document and test the print output (SGM633) as part of any modernisation, since its
  behaviour is outside the staged source.

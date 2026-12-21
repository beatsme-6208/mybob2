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

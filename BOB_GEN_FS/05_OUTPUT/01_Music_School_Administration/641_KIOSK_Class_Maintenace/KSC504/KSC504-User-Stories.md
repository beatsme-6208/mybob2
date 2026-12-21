# KIOSK Class Maintenance
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for module S641 "KIOSK Class Maintenace" (screen title "KIOSK Class
Maintenance", program KSC504, no CLP wrapper). Every story and acceptance
criterion is traceable to the staged source (KSC504.RPG, 961 lines; KSC504FM.DSPF,
249 lines). Where behaviour is not provable from the staged source, the text says
"Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | S641 -- KIOSK Class Maintenace |
| Primary Program | KSC504 (RPG OPM) |
| Controller | None (no CLP staged; menu calls KSC504 directly) |
| Menu | S641 "KIOSK Class Maintenace" (screen title "KIOSK Class Maintenance") |
| Access Level | Menu and IBM i object authority only; in-program school authority checks via SGM527 (cross-school) |
| Source Files | KSC504.RPG (961 lines), KSC504FM.DSPF (249 lines) |
| Source Folder | 01_SOURCE_FILE\KSC504_KIOSK_Class_Maintenace\ |
| Written (source) | 15/01/2019, Janice Tay; amendments by TAYLH 2019-2025 |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Module Access | US-001 |
| Epic 2: List Filters And Search | US-002, US-003, US-004 |
| Epic 3: Browsing The KIOSK Class List | US-005, US-006 |
| Epic 4: Maintain Schedule Details | US-007, US-008, US-009 |
| Epic 5: Update And Upload To The KIOSK | US-010, US-011, US-012 |

## How To Access This Module

The school administration user opens menu S641 "KIOSK Class Maintenace". The
program runs directly (no CLP, no program-level authority gate); the user must
hold school access authority (SGM527) for the school being searched and, when
browsing all schools, for each record's school. The list screen shows the
system date, the filter fields (school, course code, publish date from/to,
record status) and the subfile of matching KIOSK class list records.

## Epic 1: Module Access

### US-001 | Open the module from the menu
As a school administration user, I want to open "KIOSK Class Maintenance" from
the menu, so that I can review and maintain the classes published on the KIOSK
course schedule.

Acceptance criteria:
- The menu option S641 starts program KSC504 directly; there is no CLP wrapper
  and no program-level authentication step in the staged source.
- At start-up the screen header (from the menu control file) is displayed with
  the system date and time.
- The user's internal user number is resolved from the menu user preference file
  by signed-on user ID; if the user has no preference record, the internal user
  number is treated as zero.
- If the user's school authorisation list holds a record flagged as the user's
  default school, that school number is pre-filled in the School field with its
  name resolved from the school table; otherwise the field starts blank.
- The record status filter starts at 'A' (Active) with its text echo.
- The first list load runs automatically and, on that first load only, the
  publish date from/to fields are filled with the earliest class start date and
  the latest KIOSK remove date among the displayed records.

## Epic 2: List Filters And Search

### US-002 | Search by school and by course using the search commands
As a school administration user, I want to pick a school or a course code with
the search commands instead of typing, so that I only see classes I am allowed
to work with.

Acceptance criteria:
- Cmd 02 opens the authorised-school search; the schools offered are only those
  the user is authorised for (search program SGM526 keyed on the internal user
  number). Holding Cmd 02 cycles to the next school. Selecting a school fills
  the School field and triggers a re-search.
- Cmd 03 opens the course short-name search (SWS561, keyed on the internal user
  number and the current course code). Selecting a course fills the Course Code
  field with the short name and the course description echo and triggers a
  re-search. A returned short name that is not in the course control file
  clears the Course Code field.
- The list is re-loaded (subfile cleared and re-searched) after a school or
  course is selected.

### US-003 | Validate the school and course filters
As a school administration user, I want the system to reject an invalid or
unauthorised school or course, so that I cannot search classes I may not see.

Acceptance criteria:
- If the School field is blank, the message "Please enter valid school number."
  is shown and the School field is highlighted; the search does not run.
- If the entered school number does not exist in the school table, the same
  message is shown and the search does not run.
- If the cross-school authority check (SGM527) for user + school is not OK, the
  message "You are not authorised to access this school." is shown and the
  search does not run.
- A blank Course Code means all courses (screen text "Blank for all courses").
- If the entered course short name is not in the course control file, the
  message "Please enter valid course code." is shown and the Course Code field
  is highlighted.

### US-004 | Filter by publish date range or record status
As a school administration user, I want to narrow the list by the publish date
window or by record status, so that I find exactly the KIOSK entries I need.

Acceptance criteria:
- If publish date from, publish date to and the record status are all blank,
  the message "Please enter publish date from & date to or status." is shown.
- If a to-date is entered without a from-date: "Please enter publish date
  from."; if a from-date is entered without a to-date: "Please enter Publish
  date to".
- Each entered date must be a valid DDMMYYYY date ("Date must be in DDMMYYYY
  format.") and must pass the year-range check.
- The to-date must be on/after the from-date ("Publish date to must be >=
  Publish date from.").
- The status must be 'A' (Active), 'I' (Inactive) or blank (all); any other
  value shows "Please enter 'A'-Active, 'I'-Inactive or blank for all."
- If the status is 'I' (Inactive), both publish dates are cleared and the list
  is re-searched immediately (inactive search ignores dates).
- With both dates entered, a record is listed only when its KIOSK remove date
  is after the publish-from date and its class start date is on/before the
  publish-to date.
- With a blank school (all schools), records in schools the user is not
  authorised for are silently excluded from the list.
- With a course code entered, only records of that course are listed.

## Epic 3: Browsing The KIOSK Class List

### US-005 | See the KIOSK classes in a subfile
As a school administration user, I want the matching KIOSK class list records in
a subfile, so that I can scan the classes currently scheduled on the KIOSK.

Acceptance criteria:
- Each subfile row shows: selection code (blank), school, publish date, KIOSK
  remove date, class number, course unit, day of week, start time, peak flag,
  class date, and the allocated / registered / balance counts plus the record
  status.
- Dates on the row are shown in DDMMYYYY format.
- The subfile displays 10 lines per page and pages forward/back for larger
  result sets; an empty result leaves the subfile blank and the screen simply
  waits for further input.
- The list scan starts at the selected school and stops at the first record of
  another school when a specific school is chosen.

### US-006 | View class details from the list
As a school administration user, I want to view the class details for a listed
record without changing anything, so that I can check the class before deciding
to maintain it.

Acceptance criteria:
- Entering 'L' in the selection column of a row displays the class information
  popup (SGM601) for that row's class number; the selection code is then
  cleared.
- Entering 'M' in the selection column opens the Maintain Schedule Details
  screen for that row (see US-007).
- Any other selection code leaves the row unchanged.

## Epic 4: Maintain Schedule Details

### US-007 | Open the maintenance detail screen for a selected class
As a school administration user, I want to open the detail screen for a KIOSK
class, so that I can review and, where allowed, change its KIOSK remove date
and balance.

Acceptance criteria:
- The detail screen shows: school number and school name, course unit and unit
  description, course short name, day of week and day text, start/end time,
  payment period, class number, class type, KIOSK allocated and balance counts,
  class publish date, KIOSK remove date, birth-date from/to, class date, the
  record status text, the class size counts (max / active / reserved from
  SGM695), and the created-by and updated-by date/time/user with the user names
  resolved from the user master.
- The detail screen is editable (Remove Date and balance input, Cmd 07 shown)
  only when the KIOSK class list record is found by class number with status
  'A' AND its KIOSK remove date is after the system date AND its status is
  'A'. In every other case the screen is display-only.
- Cmd 01 returns to the list screen without any change.
- Cmd 03 shows the class information popup (SGM601) and returns to the detail
  screen.

### US-008 | Change the KIOSK remove date and balance with full validation
As a school administration user, I want to change the KIOSK remove date and/or
the KIOSK balance on the detail screen, so that the class stays on (or drops
off) the KIOSK at the right time with the right number of seats.

Acceptance criteria:
- A blank remove date is rejected: "Kiosk remove date to must not be blank."
- An invalid remove date is rejected: "Date must be in DDMMYYYY format." or the
  year-range message.
- A remove date before the class publish date is rejected: "Remove date must be
  >= Publish date."
- A remove date before the system date is rejected: "Remove date must be >=
  System date."
- If the balance is changed, it must not exceed the available seats, computed
  as class maximum size minus active count minus reserved count minus waiting
  count; otherwise: "New Kiosk balance > balance count in class master."
- If the new remove date equals the system date, the balance must be zero;
  otherwise: "Remove date is today, balance must be zero."

### US-009 | Return from the detail screen without saving
As a school administration user, I want to be able to abandon the detail screen
without writing anything, so that a review never causes an unintended update.

Acceptance criteria:
- Cmd 01 on the detail screen returns to the list screen; no file is updated and
  the subfile keeps its previous contents.

## Epic 5: Update And Upload To The KIOSK

### US-010 | Update and upload the class to the KIOSK with one command
As a school administration user, I want to confirm my changes with Cmd 07
"Update and Upload to KIOSK" and have the KIOSK kept in sync automatically, so
that the KIOSK schedule always reflects the maintained remove date and balance.

Acceptance criteria:
- The KIOSK class list record is updated (remove date, balance, allocated count
  = balance + registered count, updated-by date/time/user) only when the remove
  date or the balance actually changed.
- If the new remove date equals the system date OR the new balance is zero, the
  KIOSK class list record is additionally set to status 'I' (Inactive) and its
  stored remove date is set to the system date.
- The class master record is updated with reserved count = existing reserved
  count + new KIOSK balance (waiting count not added) and the updated-by
  date/time/user.
- If the class already has a KIOSK course schedule record and the remove date
  or balance changed: when the new balance is zero OR the new remove date is
  today, the schedule record is deleted; otherwise the schedule record is
  updated with the allocated count, the new balance, the KIOSK reserve count
  reset to zero, and the updated-by date/time/user.
- If the class has no KIOSK course schedule record yet, and the class start
  date is on/before today, the KIOSK remove date is after today, and the status
  is 'A', program KSC510 is called with the class number to add the class to
  the KIOSK course schedule.
- After the update and upload, the list screen is re-loaded with the current
  search criteria.

### US-011 | Be protected while a KIOSK registration is in process
As a school administration user, I want the update to be blocked while a KIOSK
registration against the class is still in process, so that I never corrupt an
in-flight registration.

Acceptance criteria:
- On the first Cmd 07 for the detail screen, if the class already has a KIOSK
  course schedule record whose KIOSK reserve count is greater than zero, the
  message "KIOSK reserve count >0. KIOSK reg is in process.Pls chk." is shown
  and no update is written.
- After this check has run once for the screen, it is not repeated for further
  Cmd 07 attempts on the same screen session.

### US-012 | Be warned when the class master is locked by another job
As a school administration user, I want a clear prompt when the class master
record is locked, so that I can resolve the lock before the update proceeds.

Acceptance criteria:
- When the class master record is locked at Cmd 07, the shared message program
  (DEV500) shows the warning "Determine who is using class master before
  pressing Cmd 05." and offers retry or unlock.
- If the user chooses retry, the class master is re-chained and the update
  proceeds when the lock is gone.
- If the user chooses unlock, the record is unlocked, no update is written, and
  control returns to the detail screen.

## Known Gaps And Business Risks

- The internal behaviour of program KSC510 (the add-to-KIOSK-schedule program
  called on the new-record upload path) is not staged for this module: "Unable
  to determine from source code." (its interface as called from KSC504 -- one
  parameter, the class number -- is fully determined).
- The internal logic of SGM526 (school search), SWS561 (course search), SGM525
  (date format check), DAT506 (year-range check), SGM695 (class counts), SGM601
  (class info popup) and DEV500 (lock message) is not staged for this module;
  only their interface as called from KSC504 is documented.
- DDS (file description) sources for all files used by KSC504 are not staged;
  key structures and field definitions are inferred from program usage only.
- The subfile command area of the list screen still shows the stale prompt
  "Cmd 07 = Accept"; the command has no handler on the list screen (no
  business function is lost -- the effective update is Cmd 07 on the detail
  screen).

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2 user stories generated from staged source |

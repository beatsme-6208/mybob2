# Add KIOSK Class From Class List
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for module S640 "Add KIOSK Class From Class List" (program KSC501, no CLP
wrapper). Every story and acceptance criterion is traceable to the staged source
(KSC501.RPG, KSC501FM.DSPF). Where behaviour is not provable from the staged source,
the text says "Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | S640 -- Add KIOSK Class From Class List |
| Primary Program | KSC501 (RPG OPM) |
| Controller | None (no CLP staged; menu calls KSC501 directly) |
| Menu | S640 "Add KIOSK Class From Class List" |
| Access Level | Menu and IBM i object authority only; in-program school authority checks via SGM527 (cross-school) |
| Source Files | KSC501.RPG (1,366 lines), KSC501FM.DSPF (362 lines) |
| Source Folder | 01_SOURCE_FILE\KSC501_Add_KIOSK_Class_From_Class_List\ |
| Written (source) | 28/12/2018, Janice Tay; amendments by TAYLH 2019-2024 |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Module Access | US-001 |
| Epic 2: Date Window Entry | US-002 |
| Epic 3: Candidate Class Search | US-003, US-004 |
| Epic 4: Selection and Review | US-005, US-006 |
| Epic 5: Accept and Load | US-007, US-008, US-009 |

## How to Access This Module

The school administration user opens menu S640 "Add KIOSK Class From Class List". The
program runs directly (no CLP, no program-level authority gate); the user must hold
school access authority (SGM527) for the school being searched and for each class in
the candidate list. The first screen asks for the KIOSK upload date (from when the
classes appear on the KIOSK) and the KIOSK remove date (when they are taken off).

## Epic 1: Module Access

### US-001 | Open the module from the menu
As a school administration user, I want to open "Add KIOSK Class From Class List" from
the menu, so that I can load existing classes onto the KIOSK course schedule in one
batch.

Acceptance criteria:
- The menu option S640 starts program KSC501 directly; there is no CLP wrapper and no
  program-level authentication step in the staged source.
- The first screen shows the system date/time and the two date fields (KIOSK upload
  date, KIOSK remove date) with Cmd 01 (Return) and Cmd 07 (Accept).
- The user's internal user number is resolved from the menu preference file; if the
  user has no menu preference record, the internal user number is treated as zero.
- The screen header control record (screen 1) is loaded and displayed.

## Epic 2: Date Window Entry

### US-002 | Enter the KIOSK upload and remove dates
As a school administration user, I want to specify the period during which the classes
will appear on the KIOSK, so that the schedule records carry correct start and remove
dates.

Acceptance criteria:
- Upload date: required; must be a valid calendar date; must pass the year-range
  check; must be on or after the system date (error "Kiosk upload date must be >=
  system date." otherwise).
- Remove date: required; must be a valid calendar date; must pass the year-range
  check (helper supplies its own error text); must be later than the upload date
  (error "Kiosk remove date cannot be EARLIER than KIOSK upload date."); must be
  strictly after the system date (error "Kiosk remove date must be greater than
  system date.").
- If either date fails validation, the screen is redisplayed with the error and
  nothing further is processed.
- Cmd 01 on this screen ends the program without loading anything.

## Epic 3: Candidate Class Search

### US-003 | Search candidate classes by school, course, unit, month and day
As a school administration user, I want to find classes using school number, course
short name, course unit short name, year/month and day of week, so that I can build a
targeted candidate list.

Acceptance criteria:
- School number: must be non-zero and must exist in the school table (error "Please
  enter valid school number."); the user must be authorised for the school
  (error "You are not authorised to access this school." otherwise).
- Course short name: optional; if entered it must resolve to a course (error "Please
  enter valid course.") and the course must be enabled for the KIOSK (present in the
  KIOSK course header with status "A"; error "This course not allow for KIOSK class
  schedule." otherwise).
- Course unit short name: optional; if entered it must resolve to a course unit
  (error "Please enter valid course unit.").
- Year/month: optional; if entered it must be a valid month (01-12) and not earlier
  than the current system month ("Yr/Month must be greater than system month."). If
  omitted, the month of the upload date is used.
- Day of week: optional; a valid day code from the day-code table is required
  ("Please enter valid day code."); entering "?" opens the day-code popup, and
  cancelling the popup restores the previous day value.
- Search helpers: school number search (Cmd 02), course unit search (Cmd 03), course
  search (Cmd 06).
- Search modes: the search starts in the school / course / course unit / month / day
  mode; Cmd 05 switches to the school / class number mode (and back); Cmd 04 displays
  the list of available search keys, from which the user can select one.
- The candidate list is displayed as a paged subfile (9 lines per page) showing:
  selection mark, school, class number, course unit short name, actual start date,
  day, start time, studio, teacher name, and class size / current / reserved counts.

### US-004 | Have unsuitable classes filtered out automatically
As a school administration user, I want classes that cannot go on the KIOSK to be
excluded from the candidate list, so that I only see viable options.

Acceptance criteria:
- Excluded: classes whose status is not "A" (active), or whose class type is not "N"
  (normal).
- Excluded: classes that cannot be matched to a course unit, a course, or a class
  master record.
- Excluded: classes whose actual start date is before the upload date or on/after the
  remove date, or whose actual end date is before the upload date or before the remove
  date (the class must run throughout the KIOSK window).
- Excluded: classes that already have an active KIOSK class schedule record (a class
  cannot be loaded twice).
- Excluded: classes with no vacant seats (class size minus current enrolment minus
  reserved count is zero or less).
- Excluded: classes in a school the user is not authorised for (SGM527, silent
  exclusion).
- When a day of week is specified, the schedule row shown for the class is the one
  for that day; if no forward schedule row matches, the most recent matching schedule
  row is used.
- The class release-status filter (skipping unreleased classes) is no longer applied
  (removed 10/04/2023; code commented out).

## Epic 4: Selection and Review

### US-005 | Select classes and see their fee and seat figures
As a school administration user, I want to mark classes "X" and then see a review
list with the computed monthly fee, payment period and seat counts, so that I can
confirm the KIOSK figures before loading.

Acceptance criteria:
- A selected course unit without an age group master record is flagged with "Course
  unit age group record not found."; a record whose age range is unusable (both
  bounds zero, or upper bound lower than lower bound) is flagged with "Course unit
  does not have age range in age group master."; the screen returns to the list for
  correction.
- The review list shows, per selected class: class number, course unit short name,
  actual start date, day, start time, teacher name, monthly fee without GST, period
  (payment code), period months, class size, enrolled + reserved count, and the
  default KIOSK count (available seats = size minus current minus reserved).
- Monthly fee: the course unit fee for the school and payment period whose effective
  period contains the class actual start date (tuition + facility + miscellaneous +
  additional service components); if none, the all-store fee (school = zero) is used.
  If no fee matches at all, the class is omitted from the review list without a
  message.
- If no class survives fee resolution, the screen returns to the list (nothing to
  review).

### US-006 | Adjust the KIOSK seat allocation per class
As a school administration user, I want to reduce the KIOSK seat count for a class, so
that the KIOSK does not expose more seats than I want to release.

Acceptance criteria:
- The KIOSK count is editable on the review screen and defaults to the available
  seats.
- The entered count may not exceed the available seats (class size minus current
  enrolment minus reserved count); otherwise "Allocate count to KIOSK cannot > allow
  count." is shown for that row.
- The review screen shows the school number and name and both KIOSK dates in the
  header; Cmd 01 returns to the class list (nothing loaded); Cmd 07 (Accept) is
  offered once the list is present and valid.

## Epic 5: Accept and Load

### US-007 | Accept and write the KIOSK class schedule records
As a school administration user, I want to accept the reviewed list so that the
classes are written to the KIOSK class schedule with seat reservation and audit
fields.

Acceptance criteria:
- For each accepted class with a non-zero KIOSK count, one KIOSK class schedule
  record is written: status "A", KIOSK start date = upload date, KIOSK remove date =
  remove date, class number, course/unit short names, course short name, course
  unit, payment period code and period months, actual start date, day, start/end
  time, monthly fee, allocated KIOSK count (stored as both the allocated count and
  the balance count), and create/update audit fields = current user, system date and
  time.
- Student birth-date range on the record: birth-date-from = class actual start date
  minus the age-range upper bound in months; birth-date-to = class actual start date
  minus the age-range lower bound in months; where the age-range upper bound is 13 or
  higher, birth-date-from is zero (unrestricted); the month delta is capped at 999
  months.
- The class master reserved count is increased by the KIOSK allocation when the
  class master chain does not find the record (see US-008 and the Known Gaps section
  for the found-record path).
- After the load (or after an interruption), the program returns to the date screen
  so a further batch can be loaded.

### US-008 | Be protected when the class master is locked
As a school administration user, I want a clear message when the class master record
is in use by another user, so that I do not lose track of a class whose reservation
could not be applied.

Acceptance criteria:
- When the class master record is found during acceptance, the record lock audit
  handler (DEV500) is invoked with the warning "Determine who is using CLASS Master
  before re-do."; the handler screen lets the user cancel the request (Cmd 1,
  allowed), display who holds the record (Cmd 3, which calls DEV504CL), or retry
  (Cmd 5).
- As written in the staged source, KSC501 does not examine the handler's returned
  key: after the handler returns, the program goes back to the first screen, and the
  seat reservation and KIOSK write for that row do not execute. (DEV504CL is not
  staged; its display is: Unable to determine from source code.)
- Because of the above, for a class whose master record exists (the normal case)
  acceptance stops at the lock message; classes are only written to the KIOSK
  schedule via the not-found branch. This source-level finding is carried in the
  Functional Specification, Technical Observations.

### US-009 | Load a second batch with a new date window
As a school administration user, I want to load another set of classes with a
different upload/remove window in the same session, so that I can manage KIOSK
availability over time.

Acceptance criteria:
- After a successful load, the first screen (dates) is redisplayed.
- Entering new dates and repeating the search loads further classes; classes already
  on the KIOSK with an active record are excluded automatically (dedupe by class
  number and status "A").
- Cmd 01 at any point ends the program; only already-written KIOSK records remain.

## Known Gaps and Business Risks

1. **Acceptance path for existing classes (US-007/US-008).** As written, the record-
   found path shows the lock message and aborts; the reserved-count increase and the
   KIOSK write only occur on the not-found path. Whether this reflects intended
   operation or a defect is: Unable to determine from source code -- confirm with the
   source owner.
2. **Silent skips.** Classes with no resolvable fee or failing the candidate filters
   are skipped without an on-screen explanation.
3. **No program-level authentication.** Only menu/object authority plus SGM527 school
   checks protect the module.
4. **SWS562 (course unit search) not staged**; its behaviour is: Unable to determine
   from source code.
5. **Mode 2 school validation message mismatch**: in the "school / class number"
   search mode (reached via Cmd 05), a school number that is not in the school table
   raises the "Please enter valid course unit." text (message index mismatch in the
   staged source; see the Functional Specification, Technical Observations).

## Considerations for Modernisation

1. Make the class master reservation and the KIOSK write a single atomic operation
   (or move them together into one clearly guarded path) and surface lock outcomes
   per row instead of aborting the batch.
2. Show a "skipped classes" reason summary after each accept.
3. Replace the 5-screen command-key flow (dates, list, control, review, exit) with a
   single paged screen: date window header, class grid, review and accept.
4. Consolidate date validation (four separate helper programs) into one service.
5. The class-number search mode (Cmd 05) and the available-searches screen (Cmd 04)
   are functional; modernise or retire them deliberately, and fix the mode-2 school
   validation message index (Known Gap 5).

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2; generated from staged source KSC501.RPG and KSC501FM.DSPF, S640 batch. |

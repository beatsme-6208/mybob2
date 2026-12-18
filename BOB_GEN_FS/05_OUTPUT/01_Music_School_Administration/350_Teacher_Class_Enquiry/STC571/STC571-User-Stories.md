# Teacher Class Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the user stories for the Teacher Class Enquiry module.
Acceptance criteria are testable and traceable to the staged source (STC571.RPG,
STC571CL.CLP, STC571FM.DSPF). Business rule cross-references (BR-xxx) point to
`STC571-Business-Rules-Wiki.md`.

## Metadata

| Item | Value |
|---|---|
| Module | Teacher Class Enquiry |
| Primary Program | STC571 |
| Controller | STC571CL |
| Menu | Music School Administration |
| Access Level | School user, minimum level 1 (program STC571) |
| Source Files | STC571.RPG (661 lines), STC571CL.CLP (42 lines), STC571FM.DSPF (156 lines) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Security | US-001 |
| Epic 2: Teacher Selection | US-002, US-012 |
| Epic 3: Class List and Filters | US-003, US-004, US-005, US-006, US-007, US-008 |
| Epic 4: Detail and Related Views | US-009, US-010, US-011 |
| Epic 5: Integration Modes | US-013 |
| Epic 6: Leaving the Module | US-014 |

## Epic 1: Access and Security

### US-001 -- Access the enquiry as an authorised school user

As a school administration user I want to open the enquiry only after my user
authority is checked, so that only authorised users can see teaching class
lists.

**Acceptance criteria**

- The controller retrieves the signed-on user profile and calls the school
  authority check with type 'SCH', minimum level 1 and program name STC571
  (BR-001).
- An authorised user proceeds to work-file setup and the screen "Teacher
  Teaching Class Enquiry" with the current date shown.
- An unauthorised user's job ends before any screen or work-file activity.

## Epic 2: Teacher Selection

### US-002 -- Open the class list by teacher number

As a school administration user I want to enter a teacher number and see the
classes that teacher is scheduled to teach, so that I can review one teacher's
teaching load at a glance.

**Acceptance criteria**

- The teacher number must exist in the teacher master; otherwise error 01
  "Please enter valid teacher number." is shown in red, the field is
  highlighted and the screen redisplays without building a list (BR-004).
- When the teacher exists, the teacher's assembled name is displayed beside
  the number (BR-004).
- The list shows one row per class: school number, class number, course unit
  short name, class actual start date, schedule start date, day code, schedule
  start/end times, studio number, maximum size, current enrolment, reserved
  size (net of kiosk bookings) and kiosk booking count (BR-008, BR-010).
- A schedule row whose class has no class-master record is skipped (BR-008).
- A class whose class-keyed schedule lookup fails its teacher/day/date checks
  does not appear (BR-009).

### US-012 -- Find a teacher or course unit with the search commands

As a school administration user I want helper searches so that I do not have to
remember numbers.

**Acceptance criteria**

- Cmd 02 (F4) opens the teacher-number search (STC501); the selected teacher
  number replaces the entered one and the list rebuilds on the next Enter
  (BR-003).
- Cmd 03 (F5) opens the course-unit search (SGM551); the chosen short name is
  resolved to its number and description shown beside the field; an empty
  search result redisplays the screen unchanged (BR-003).
- An unknown course-unit short name yields error 02 "Please eneter a valid
  course unit" (typo preserved) when the list is run (BR-005).

## Epic 3: Class List and Filters

### US-003 -- Filter the list by course unit

As a school administration user I want to narrow the list to one course unit,
so that I can see only that unit's classes for the teacher.

**Acceptance criteria**

- The course-unit short name must resolve in the course-unit file; otherwise
  error 02 (BR-005).
- Only classes whose course unit matches are listed (BR-008).
- The unit description is displayed beside the field once resolved (BR-003).

### US-004 -- Filter the list by weekday code

As a school administration user I want to filter by day, so that I can see one
weekday's schedule.

**Acceptance criteria**

- The day code is validated against the SZDAYC table; an invalid code yields
  error 03 "Please eneter a valid day code" and the day description is cleared
  (BR-005).
- Entering '?' substitutes the table default day code (BR-005).
- A valid code shows its description beside the field and keeps only schedule
  rows with that day (BR-005, BR-008).

### US-005 -- Filter the list by class status

As a school administration user I want to include only active (or only
inactive) classes.

**Acceptance criteria**

- Blank means all statuses; 'A'/'I' filter accordingly (BR-005).
- The status is validated against the SCLSTS table; an invalid value yields
  error 04 "Please eneter a valid class status or blank." (BR-005).
- Entering '?' substitutes the table default status (BR-005).
- The field starts from the SZSTSF table default at start-up (BR-007).

### US-006 -- Limit the list by an actual-start lower bound

As a school administration user I want to exclude classes that already started
before a given date.

**Acceptance criteria**

- The Actual Start Date From field accepts DDMMYYYY; an invalid format yields
  error 06 "Actual Date From must be in DDMMYYYY format." (BR-005).
- Classes whose actual start date is earlier than the entered date are
  excluded (BR-008).
- The field is optional; message 05 "Actual Date From must be entered." is
  never shown (BR-014, Known Gaps).

### US-007 -- Limit the list by an end month

As a school administration user I want to stop the list at a given month, so
that I see only classes scheduled up to that month.

**Acceptance criteria**

- The End Month field accepts YYYYMM; an invalid format yields error 07 "End
  month must be in YYYYMM format."; an out-of-range year yields the DAT506
  year-range error (BR-005).
- Schedule rows whose schedule end date is earlier than the first day of the
  entered month are excluded (BR-008).

### US-008 -- End month and status must agree

As a quality control I want the module to reject inconsistent end-month and
status combinations.

**Acceptance criteria**

- End month at or after the current system month with status 'I' yields error
  08 "End month >= System Month, class status must be 'A'-Active." (BR-006).
- End month before the current system month with status 'A' yields error 09
  "End month < System Month, class status must be 'I'-Inactive." (BR-006).
- The current system month is computed from the system date (BR-006).
- Known limitation: a '?' status passes this check because it is expanded
  afterwards (BR-006, Known Gaps).

## Epic 4: Detail and Related Views

### US-009 -- Open class detail from a row

As a school administration user I want to drill into a class from its list row.

**Acceptance criteria**

- A row marked 'L' calls the class-detail program SGM601 with the row's class
  number; the select mark is cleared before the call (BR-012).
- Known gap: the select column is Bypass in the current screen definition, so
  the letter cannot be keyed as the screen stands (Known Gaps 4).

### US-010 -- Open the class student list from a row

As a school administration user I want to see which students are in a listed
class.

**Acceptance criteria**

- A row marked 'S' calls SST605 with the row's class number; the select mark is
  cleared before the call (BR-012).
- Known gaps: the select column is Bypass (Known Gaps 4) and SST605 is Not
  found in staging (Known Gaps 2).

### US-011 -- Review the teacher's relieved classes

As a school administration user I want to jump to the relieved-classes view for
the same teacher.

**Acceptance criteria**

- Cmd 06 (F6) calls STC773 (Teacher Relieved Class Enquiry) with the current
  teacher number in enquiry mode, then returns to this screen (BR-003).

## Epic 5: Integration Modes

### US-013 -- Receive a pre-selected teacher from the class-selection module

As the class-selection module STC565 I want to hand off a teacher to this
enquiry with the teacher already fixed, so that the user cannot change it.

**Acceptance criteria**

- With flag 'I' the teacher-number field is protected, the teacher number is
  taken from the entry parameter, and the Cmd 02/03/06 prompts are hidden
  (BR-002).
- With a blank flag (normal CLP launch) everything is enterable and the
  prompts show (BR-002).
- Known gap: STC565 is Not found; the hand-off is documented from this
  program's flag handling only (Known Gaps 1).

## Epic 6: Leaving the Module

### US-014 -- Return to the menu

As a school administration user I want to leave with the Return command key.

**Acceptance criteria**

- Cmd 01 (F3) ends the module; the prompt "Cmd 01 = Return" is shown (BR-003).
- On exit the controller deletes the per-run work-file member (BR-011).

## Known Gaps (summary)

1. STC565 (hand-off caller) Not found.
2. SST605 ('S' selection callee) Not found.
3. SST508 (name assembly) staged as a 155-byte stub.
4. SEL column defined Bypass -- 'L'/'S' cannot be keyed as the screen stands.
5. More than 10 matching rows: no paging (roll key disabled after the single
   full load).
6. End-month/status check runs before '?' status expansion.
7. Message 05 defined but never shown.
8. JL1 lookup key semantics Unable to determine from source code.
9. WRKREG fields reused with stale captions (WSTELH = unit short name, WPRDTE
   = schedule start date, WGUTYP 'G' = matched-row flag).
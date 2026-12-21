# KIOSK Course Schedule Enquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**

> **Module:** S642 -- KIOSK Course Schedule Enquiry
> **Primary Program:** KSC503 (RPG OPM, no CLP wrapper)
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

User stories for the "KIOSK Course Schedule Enquiry" module. Each story is written
from the perspective of a user of the enquiry (typically a school administrator or
reception staff working at a KIOSK-booking school). Acceptance criteria are traced to
the staged source of program KSC503 and display file KSC503FM. Where a behaviour
cannot be traced to source, the story says "Unable to determine from source code."

## Personas

| Persona | Description |
|---|---|
| School Administrator | A user with a menu user preference, associated with one school. Wants to see the KIOSK course schedule for their school and drill into class details. |
| Multi-School Staff | A user associated with more than one school (or all authorised schools). Wants to list courses across their authorised schools and filter by school or course. |
| KIOSK Support / Enquirer | A user who needs to read class fees, GST, counts and schedule detail without making any change. |

## User Stories

### US-001: I Can Open The Module From The Menu

As a School Administrator, I want to open "KIOSK Course Schedule Enquiry" from my
menu, so that I can look up KIOSK course schedules.

**Acceptance criteria**

- The menu entry opens program KSC503 directly (there is no CLP wrapper and no
  SGM580/GETUSR gate); entry access is by menu authority and IBM i object authority
  on KSC503 and the files it opens.
- Once opened, I only ever see schedule data for schools I am authorised for: a
  school I enter must be one I am authorised for (error 03 if not), and when
  browsing "all schools" only my authorised schools' records are listed.
- On first display the header shows the screen control text (if available), the
  current date and time, my pre-loaded school (if one is associated with me), and
  an initial course list.

### US-002: I See My School And Course List On Start-Up

As a School Administrator, I want my own school to be pre-filled and the course
schedule list loaded automatically when the module opens, so that I do not have to
re-enter my school every time.

**Acceptance criteria**

- If I am associated with a school, that school number is loaded into the school
  field and the school name is shown beside it.
- If I am not associated with a school, the school field is left blank, the
  school-name area shows "Blank for all authorised schools", and the list covers
  all schools I am authorised for.
- The course list shows one row per matching course schedule header: school code,
  course code, course description, and the birth date from/to window.
- The list shows at most 10 rows; there is no page-down command, so to see more
  rows I narrow the search by school or course.

### US-003: I Can Pick A School Or A Course To Refilter The List

As a Multi-School Staff, I want to select a specific school (Cmd 02) or course
(Cmd 03), so that the course list shows only what I need.

**Acceptance criteria**

- Cmd 02 opens a school-selection screen; if I pick a school, it is loaded into
  the school field and the course list is rebuilt for that school. If I make no
  selection, nothing changes.
- Cmd 03 opens a course-selection screen; if the course I pick exists in the
  course master, its short name and description are loaded and the course list is
  rebuilt. If it does not exist, the course fields are cleared.
- If I enter a school that does not exist, I get "Please enter valid school
  number." If I enter a school I am not authorised for, I get "You are not
  authorised to access this school." If I enter a course that does not exist, I
  get "Please enter valid course code." On any error the screen is redisplayed
  with the message; no new search runs until I act again.
- A blank course is valid and means "all courses" (the course-description area
  then shows "Blank for all courses").

### US-004: I Can View All Classes For The School And Course

As a KIOSK Support user, I want to see all classes for the school and course I
have, so that I can choose the class whose full detail I need.

**Acceptance criteria**

- Cmd 05 (enabled when the course list has rows) opens the class list for the
  entered school and course.
- Alternatively, I can mark an individual course row with "X" on the course list;
  that opens the class list for that specific school and course.
- The class list shows one row per matching class: school, class number, course
  unit, start date, day code, start time, end time, total fee without GST, GST
  amount, payment period, and the allocated/registered/balance counts.
- The class list is likewise capped at 10 rows with no page-down.
- I can go back to the course screen with Cmd 01 (Return).

### US-005: I Can View The Full Detail Of A Class

As a KIOSK Support user, I want the full schedule detail of a class, so that I
can read the fees, GST, capacity and audit information.

**Acceptance criteria**

- On the class list I mark a class row with "I" (View KIOSK Schedule Details).
  The detail screen shows: school and its name, class number, course unit and its
  description, course code, day of week (day code and its text), class start
  date, start/end times, payment period, course type, the birth date from/to
  window, the KIOSK allocated/registered/reserved/balance counts, and the
  creation and update date, time and by-user names.
- The detail screen shows three fee groups, each with a net amount, the GST
  amount and a computed total: course fee, registration fee and deposit (total =
  net + GST for each group).
- Alternatively I mark a class row with "L" (View Class Details) to open the
  general class-details enquiry for that class number.
- If a lookup (school name, unit description, day text, user name) has no
  matching record, the corresponding field is simply blank on the screen.
- I return to the class list with Cmd 01 (Return).

### US-006: I Can Move Back And Leave The Module

As any user, I want to move back a level at any time and leave the module
cleanly, so that I am never trapped on a deep screen.

**Acceptance criteria**

- Cmd 01 on the class list returns to the course screen; Cmd 01 on the schedule
  detail screen returns to the class list; Cmd 01 on the course screen ends the
  module.
- The module is read-only: no screen in it creates, updates or deletes any data;
  the only "changes" made are clearing the selection box on the row I acted on.
- The display file is defined as printable, but the program performs no print;
  nothing is printed by this module.

## Story-to-Rule Traceability

| Story | Primary rules (KSC503-Business-Rules-Wiki.md) |
|---|---|
| US-001 | BR-001, BR-002, BR-003, BR-006, BR-010, BR-012, BR-014 |
| US-002 | BR-004, BR-005, BR-012, BR-013, BR-014, BR-024 |
| US-003 | BR-007, BR-008, BR-009, BR-010, BR-011 |
| US-004 | BR-015, BR-016, BR-017, BR-023 |
| US-005 | BR-018, BR-019, BR-020, BR-021, BR-023 |
| US-006 | BR-022, BR-023 |

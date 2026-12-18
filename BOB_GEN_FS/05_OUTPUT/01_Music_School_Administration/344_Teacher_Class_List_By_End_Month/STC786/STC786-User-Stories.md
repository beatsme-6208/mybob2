# Teacher Class List By End Month
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document lists the user stories for the **Teacher Class List By End Month** module
(S344, program STC786 / controller STC786CL, written 28 Dec 2015 by Janice Tay). The
module selects a class end month (YYYYMM), a school (single, multi-selected, or all) and
a course (single, multi-selected, or all), plus an optional course level, and then runs
or schedules the printing of the teacher class list as a background batch job.

Every acceptance criterion is traceable to the staged source files (STC786CL.CLP,
STC786.RPG, STC786FM.DSPF). Where the source cannot prove a behaviour, the criterion says
so explicitly.

## Metadata

| Item | Value |
|---|---|
| Module | S344 -- Teacher Class List By End Month |
| Primary program | STC786 (RPG selection screen, 461 lines) |
| Controller | STC786CL (CL, 77 lines) |
| Menu | Teacher Class List By End Month (menu item 11, teacher reporting group) |
| Access level | No controller gate (no SGM580); in-screen SGM527 per-school authority check |
| Source files | STC786CL.CLP (77L), STC786.RPG (461L), STC786FM.DSPF (102L) |
| Batch program | STC787JQ (job STC787JQ) -- source not staged |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access | US-001 |
| Epic 2: Defining the Listing Scope | US-002, US-003, US-004, US-005 |
| Epic 3: Running the Listing | US-006, US-007, US-008 |

## How to Access This Module

The user opens **Teacher Class List By End Month** from the Music School Administration
menu (teacher reporting group, menu item 11). The menu calls STC786CL, which allocates a
private member (shared by the WRKDLC and WRKDPT work files) and opens the selection screen
(STC786, titled "Class List By End Month").

## Epic 1: Access

### US-001 | Access the Teacher Class List By End Month

As a school administration user,
I want to open the Teacher Class List By End Month from the menu,
so that I can produce the class list for a month.

**Acceptance criteria**

- Selecting the menu item opens the selection screen with fresh, session-private members
  of both work files (WRKDLC for schools, WRKDPT for courses) allocated by the controller.
- Note (observed): the controller performs no SGM580 authority gate; the in-screen
  per-school authority check (SGM527) runs on every key press instead.

Source: STC786CL.CLP lines 33-40; STC786.RPG lines 100-110.

## Epic 2: Defining the Listing Scope

### US-002 | Set the class end month (required)

As a school administration user,
I want to choose the class end month (YYYYMM) whose teacher class list I need,
so that the report covers exactly that month.

**Acceptance criteria**

- The month is required; blank is rejected with "Report month must not be blank !".
- An invalid month is rejected with "Report month must be in YYYYMM format."
- A year outside the allowed range is rejected with the system-supplied message (DAT506).
- Note (observed): the message "Report month must be <= system month." exists but is never
  enforced -- future months are not blocked (see Known Gaps).

Source: STC786.RPG lines 124-163; ERR messages 07, 08, 09.

### US-003 | Select schools for the listing

As a school administration user,
I want to choose which schools' classes appear in the list -- one school, several schools,
or all schools,
so that the report matches the scope I need.

**Acceptance criteria**

- Single school: I key a school code (up to 3 digits). The school must be authorised for
  me (SGM527 returns 'Y'), must exist in the extended school table with the eligible flag
  set (STBSCI='Y'), and must exist in the school table -- otherwise the corresponding
  error is shown ("You are not authorised to select this school." / "This is not valid
  school code." / "School entered does not exist."). When valid, the school name is
  displayed beside the field.
- Multiple schools: Cmd02 (Multi School) opens the school multi-selection screen. After
  selecting schools there, the school field shows "Multi-selected" and becomes
  write-protected.
- All schools: leaving the school field blank includes every eligible school that is not
  closed before the month start (STBSCI='Y' and STBCDT = 0 or on/after the report month's
  first day).
- On accept, the school selection is written to my session-private WRKDLC member.

Source: STC786.RPG lines 64-81 (multi-select), 100-119 (authority + eligibility checks),
CHKSTR (lines 367-382), WRTDTA (lines 291-324).

### US-004 | Select courses for the listing

As a school administration user,
I want to choose which courses' classes appear in the list -- one course, several courses,
or all courses,
so that the report matches the scope I need.

**Acceptance criteria**

- Single course: I key a course code (up to 8 characters). It must exist in the course
  master, otherwise "Course code selected does not exist." is shown. When valid, the
  course description is displayed beside the field.
- Multiple courses: Cmd03 (Multi Course) opens the course multi-selection screen. After
  selecting courses there, the course field shows "Multi-selected" and becomes
  write-protected.
- All courses: leaving the course field blank includes every course in the course master.
- On accept, the course selection is written to my session-private WRKDPT member.

Source: STC786.RPG lines 82-97 (multi-select), CHKCSE (lines 386-402), WRTDTA (lines
326-361).

### US-005 | Optionally set a course level

As a school administration user,
I want to optionally restrict the listing by course level,
so that I can focus on one level's classes.

**Acceptance criteria**

- The course level is a 2-digit field; it is carried to the batch job as a parameter.
- Note (observed): the staged source performs NO validation on this field, and the
  message "Please key in 1,2 or 3 only !" is defined but never used -- any value is
  accepted and how the batch job interprets the level is Unable to determine from source
  code.

Source: STC786.RPG line 33 (parameter only); ERR message 11 (unused).

## Epic 3: Running the Listing

### US-006 | Schedule or immediately run the listing

As a school administration user,
I want to either run the class list right away or schedule it for a later date and time,
so that the printout is produced when I need it.

**Acceptance criteria**

- If I leave both the run-at date and run-at time at zero, the job runs immediately on
  accept (Cmd07).
- If I enter a run-at date (DD/MM/YYYY) and time (HH:MM:SS), the job is scheduled for
  that date and time.
- Run-at date validation: zero with a time or invalid calendar date -> "Invalid Run at
  Date entered."; out-of-range year -> DAT506 message; earlier than today -> "Run at Date
  cannot be before Current Date." (this check is live).
- Run-at time validation: zero with a date -> "Run at Time can only be 0 if the Run at
  Date is blank."; out of range / min or sec over 59 / same-day time earlier than now ->
  "Invalid Run at Time entered."
- The job is submitted to the job queue configured for system option 9322.

Source: STC786.RPG lines 165-273; STC786CL.CLP lines 50-72.

### US-007 | Cancel the request and clean up

As a school administration user,
I want to return to the menu without running the listing,
so that I can correct my selection or change my mind.

**Acceptance criteria**

- Pressing Cmd01 (Return) ends the module without submitting any job.
- The private work-file members (both WRKDLC and WRKDPT) are removed, so no leftover data
  remains.

Source: STC786.RPG lines 59-62; STC786CL.CLP lines 42-44, 74-77.

### US-008 | Receive confirmation that the print job was submitted

As a school administration user,
I want to be told that my class list job was submitted,
so that I know the report is running and where to look for it.

**Acceptance criteria**

- After submission (scheduled or immediate), a job-submission message referencing job name
  STC787JQ is posted to me (MSGJOBQ with padded name 'STC787JQ  ').
- The job carries my selection: school-selection flag, course-selection flag, course
  level, report month, and the work-file member name.
- The printed report contents themselves are produced by the batch program STC787JQ,
  whose source is not staged -- Unable to determine from source code.

Source: STC786CL.CLP lines 61-71.

## Known Gaps and Business Risks

- No controller-level authority gate (no SGM580); protection relies on the menu hierarchy
  plus the in-screen SGM527 school check.
- Future class end months are not blocked (message 09 defined but unused; the system
  month is computed at start-up but never compared).
- The course level is passed through unvalidated (message 11 unused).
- The schedule date is handed to the job scheduler as a 6-digit value without an explicit
  format; digit layouts may not match the scheduler's default interpretation (see Business
  Rules Wiki, Known Gaps item 5).
- The batch program (STC787JQ) source is not staged, so the report layout and data scope
  cannot be verified; the batch program number differs from the module number.
- Dead command keys CF04/CF05/CF06 (N27) are declared on the screen but never handled.

## Considerations for Modernisation

- Add the standard school-user authority check (SGM580) at the controller.
- Enforce (or remove) the "month <= system month" rule; validate the course level.
- Replace 6-digit date parameters and the format-ambiguous schedule-date hand-off with
  native date/time types end to end.
- Remove dead command keys and unused messages.
- Recover or re-document STC787JQ so the end-to-end class listing is auditable.

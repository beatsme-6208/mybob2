# Teacher Qualification Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document lists the user stories for the **Teacher Qualification Listing** module
(S345, program STC511 / controller STC511CL, written 28 Oct 2002 by Janice Tay;
amendments 281103, 260705, 240407). The module selects schools, courses, teacher type,
teacher status, exam board, and/or a specific teacher number, and then runs or schedules
the printing of the teacher qualification listing as a background batch job.

Every acceptance criterion is traceable to the staged source files (STC511CL.CLP,
STC511.RPG, STC511FM.DSPF). Where the source cannot prove a behaviour, the criterion says
so explicitly.

## Metadata

| Item | Value |
|---|---|
| Module | S345 -- Teacher Qualification Listing |
| Primary program | STC511 (RPG selection screen, 499 lines) |
| Controller | STC511CL (CL, 78 lines) |
| Menu | Teacher Qualification Listing (menu item 12, teacher reporting group) |
| Access level | None enforced -- no SGM580, no SGM527, no MENUPRF lookup (see Known Gaps) |
| Source files | STC511CL.CLP (78L), STC511.RPG (499L), STC511FM.DSPF (129L) |
| Batch program | STC510JQ (job QUAL_LST) -- source not staged |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access | US-001 |
| Epic 2: Defining the Listing Scope | US-002, US-003, US-004, US-005, US-006 |
| Epic 3: Running the Listing | US-007, US-008, US-009 |

## How to Access This Module

The user opens **Teacher Qualification Listing** from the Music School Administration
menu (teacher reporting group, menu item 12). The menu calls STC511CL, which allocates a
private member (shared by the WRKDPT and WRKDLC work files) and opens the selection screen
(STC511, titled "Teacher Qualification Listing").

## Epic 1: Access

### US-001 | Access the Teacher Qualification Listing

As a school administration user,
I want to open the Teacher Qualification Listing from the menu,
so that I can produce the teacher qualification report.

**Acceptance criteria**

- Selecting the menu item opens the selection screen with fresh, session-private members
  of both work files (WRKDPT for courses, WRKDLC for schools) allocated by the controller.
- Note (observed): no authority check of any kind is performed -- no SGM580 gate, no
  per-school check, no user-profile lookup (see Known Gaps).

Source: STC511CL.CLP lines 36-43; STC511.RPG lines 26-27 (user ID declared, never used).

## Epic 2: Defining the Listing Scope

### US-002 | Select schools for the listing

As a school administration user,
I want to choose which schools' teachers appear in the listing -- one school, several
schools, or all schools,
so that the report matches the scope I need.

**Acceptance criteria**

- Single school: I key a school code (up to 3 digits). It must exist in the school table,
  otherwise "School selected does not exist." is shown. When valid, the school name is
  displayed beside the field.
- Multiple schools: Cmd02 (Multi School) opens the school multi-selection screen. After
  selecting schools there, the school field shows "Multi-selected" and becomes
  write-protected.
- All schools: leaving the school field blank includes every school in the school table
  (no eligibility or close-date filtering in this module -- contrast S344).
- On accept, the school selection is written to my session-private WRKDLC member; the
  school flag distinguishes selected ('Y') from all ('A').

Source: STC511.RPG CHKSTR (lines 406-420), WRTDTA (lines 338-363).

### US-003 | Select courses for the listing

As a school administration user,
I want to choose which courses' teachers appear in the listing -- one course, several
courses, or all courses,
so that the report matches the scope I need.

**Acceptance criteria**

- Single course: I key a course code (up to 8 characters). It must exist in the course
  master, otherwise "Course code selected does not exist." is shown. When valid, the
  course description is displayed beside the field.
- Multiple courses: Cmd04 (Multi Course) opens the course multi-selection screen. After
  selecting courses there, the course field shows "Multi-selected" and becomes
  write-protected.
- All courses: leaving the course field blank includes every course in the course master.
- On accept, the course selection is written to my session-private WRKDPT member.

Source: STC511.RPG CHKBSE (lines 424-437), WRTDTA (lines 367-401).

### US-004 | Filter by teacher type and status

As a school administration user,
I want to filter the listing by teacher type and teacher status, with help showing the
valid defaults,
so that I can isolate the teachers I care about.

**Acceptance criteria**

- Teacher type: a 1-character code validated against the STCTTY table; invalid codes are
  rejected with "Teacher type is not valid."; pressing '?' shows the table default (or
  re-displays my previous entry); when valid, the type description is displayed.
- Teacher type '0': if I set type '0', the school and course fields must be blank (and no
  multi-select may be active), otherwise "If type is '0', school base & course code must
  be blank." is shown. Per the screen note, when the teacher type is a non-YMS teacher,
  all non-YMS teachers will be printed out.
- Teacher status: a 1-character code validated against the SZSTSF table; invalid codes are
  rejected with "Teacher status is not valid."; '?' shows the default; when valid, the
  status description is displayed.
- Blank type and/or status mean no filter on that dimension.

Source: STC511.RPG lines 93-173; ERR messages 07, 08, 09; STC511FM.DSPF note lines.

### US-005 | Optionally filter by exam board

As a school administration user,
I want to filter the listing by examination board,
so that I can see qualifications awarded by a specific board.

**Acceptance criteria**

- I key an 8-character exam board code; it must exist in the exam-board master, otherwise
  "Exam Board is not valid." is shown. When valid, the board description is displayed.
- Blank means all boards ("(Blank = all)" is displayed).
- The exam board travels to the batch job as its own filter parameter.

Source: STC511.RPG lines 195-207; ERR message 10; STC511CL.CLP lines 65-67.

### US-006 | Alternatively select a single teacher number (exclusive scope)

As a school administration user,
I want to run the listing for one specific teacher by number, as an alternative to the
school/course/type/status filters,
so that I can produce a single teacher's qualification record quickly.

**Acceptance criteria**

- I key a teacher number (up to 5 digits) in the "Teacher #" field.
- The teacher number is exclusive: if any other filter is set (multi-school, multi-course,
  teacher type, teacher status, school code, course code), the entry is rejected with
  "Teacher # must be zeros if other is not blank." and the other checks are skipped.
- When accepted, the teacher number is passed to the batch job as the scope.
- Note (observed): the screen has a teacher-name display field that is never populated --
  no teacher master is consulted (see Known Gaps).

Source: STC511.RPG lines 175-193; ERR message 11.

## Epic 3: Running the Listing

### US-007 | Schedule or immediately run the listing

As a school administration user,
I want to either run the listing right away or schedule it for a later date and time,
so that the printout is produced when I need it.

**Acceptance criteria**

- If I leave both the run-at date and run-at time at zero, the job runs immediately on
  accept (Cmd07).
- If I enter a run-at date (DD/MM/YYYY) and time (HH:MM:SS), the job is scheduled for
  that date and time.
- Run-at date validation: zero with a time or invalid calendar date -> "Invalid Run at
  Date entered."; out-of-range year -> the system-supplied message; earlier than today ->
  "Run at Date cannot be before Current Date." (live check).
- Run-at time validation: zero with a date -> "Run at Time can only be 0 if the Run at
  Date is blank."; out of range / min or sec over 59 / same-day time earlier than now ->
  "Invalid Run at Time entered."
- The job is submitted to the job queue configured for system option 8228 (note: this
  module uses 8228; the sibling reporting modules use 9322).

Source: STC511.RPG lines 209-318; STC511CL.CLP lines 55-75.

### US-008 | Cancel the request and clean up

As a school administration user,
I want to return to the menu without running the listing,
so that I can correct my selection or change my mind.

**Acceptance criteria**

- Pressing Cmd01 (Return) ends the module without submitting any job.
- The private work-file members (both WRKDPT and WRKDLC) are removed, so no leftover data
  remains.

Source: STC511.RPG lines 56-59; STC511CL.CLP lines 45-49.

### US-009 | Receive confirmation that the print job was submitted

As a school administration user,
I want to be told that my qualification listing job was submitted,
so that I know the report is running and where to look for it.

**Acceptance criteria**

- After submission (scheduled or immediate), a job-submission message referencing job name
  QUAL_LST is posted to me (MSGJOBQ with padded name 'QUAL_LST  ').
- The job carries my filters: teacher type, teacher status, school-selection flag, teacher
  number, exam board, and the work-file member name.
- The printed report contents themselves are produced by the batch program STC510JQ,
  whose source is not staged -- Unable to determine from source code.

Source: STC511CL.CLP lines 65-75.

## Known Gaps and Business Risks

- No authority check anywhere: no SGM580 gate, no SGM527 school-authority check, no
  MENUPRF lookup; the user-ID field is declared but never used.
- The teacher-name display field is never populated (no teacher master file is opened).
- The batch program (STC510JQ) source is not staged; its number differs from the module
  number (family quirk), so the report layout, the type '0'/non-YMS handling, and the
  filter application cannot be verified.
- The job queue option (8228) differs from the family's 9322.
- The all-schools scan writes every school in TBLSTR with no eligibility/close-date
  filtering (contrast S344).
- The display file's TEXT keyword is stale ("Event performance reporting selection
  screen").
- The schedule date is handed to the job scheduler as a 6-digit value without an explicit
  format (see Business Rules Wiki, Known Gaps item 7).

## Considerations for Modernisation

- Add the standard school-user authority check (SGM580) and consider per-school SGM527.
- Populate or remove the teacher-name display field.
- Unify the job-queue option and the batch-program naming.
- Decide whether the all-schools scan should apply eligibility filters.
- Replace the 6-digit schedule-date hand-off with native date/time types; refresh the
  stale DSPF text.
- Recover or re-document STC510JQ so the end-to-end listing is auditable.

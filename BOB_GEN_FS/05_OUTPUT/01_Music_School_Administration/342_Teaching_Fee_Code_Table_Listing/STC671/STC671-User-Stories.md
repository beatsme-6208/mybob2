# Teaching Fee Code Table Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document lists the user stories for the **Teaching Fee Code Table Listing** module
(S342, program STC671 / controller STC671CL). The module selects the teaching fee code
records to print (course, course type, created date, record status) and runs or schedules
the listing as a background batch job.

Every acceptance criterion is traceable to the staged source files (STC671CL.CLP, STC671.RPG,
STC671FM.DSPF). Where the source cannot prove a behaviour, the criterion says so explicitly.

## Metadata

| Item | Value |
|---|---|
| Module | S342 -- Teaching Fee Code Table Listing |
| Primary program | STC671 (RPG selection screen) |
| Controller | STC671CL (CL) |
| Menu | Teaching Fee Code Table Listing (menu item 9, teacher reporting group) |
| Access level | School user, minimum level 1 (SGM580, user group SCH) -- checked under program name 'SPM610' |
| Source files | STC671CL.CLP (91L), STC671.RPG (372L), STC671FM.DSPF (99L) |
| Batch program | STC538JQ (job TCH_FEE) -- source not staged |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Security | US-001 |
| Epic 2: Selecting Courses | US-002 |
| Epic 3: Setting Listing Filters | US-003 |
| Epic 4: Running the Listing | US-004, US-005, US-006 |

## How to Access This Module

The user opens **Teaching Fee Code Table Listing** from the Music School Administration menu
(teacher reporting group, menu item 9). The menu calls STC671CL, which verifies the user's
school-user authority (SGM580, group SCH, minimum level 1) and, on success, opens the
selection screen (STC671) with today's date pre-filled as the default schedule date.

## Epic 1: Access and Security

### US-001 | Access the Teaching Fee Code Table Listing with authority control

As a school administration user,
I want the system to verify my school-user authority before I can use this module,
so that only authorised users can run fee-code listings.

**Acceptance criteria**

- On launch, the controller retrieves my user profile and calls the school-user authority
  check with user group SCH and minimum level 1.
- If the check does not return OK, the module ends immediately: no screen is shown and no
  job is submitted.
- On success, my school user number is carried through the module and is passed to the
  batch job with my request.
- Note (observed): the authority check is evaluated under program name 'SPM610', not
  'STC671' -- the access level actually enforced is the one configured for SPM610.

Source: STC671CL.CLP lines 44-47, 53-54, 76-84.

## Epic 2: Selecting Courses

### US-002 | Select courses for the listing

As a school administration user,
I want to choose which courses' fee codes the listing should cover -- one course, several
courses, or all courses,
so that the printed table matches exactly what I need.

**Acceptance criteria**

- Single course: I key a course code (up to 8 characters). The code must exist in the course
  master; otherwise "Course code selected does not exist." is shown and the entry is not
  accepted. When valid, the course description is displayed beside the field.
- Multiple courses: Cmd02 (MultiCourseSelect) opens the course multi-selection screen. After
  selecting courses there, the course code field shows "Multi-selected" and becomes
  write-protected; the chosen courses are stored for the listing.
- All courses: leaving the course code blank means all courses in the course master are
  included.
- On accept, the course selection is stored in a private work file that only my batch job
  can use.

Source: STC671.RPG lines 63-77 (multi-select), 297-313 (single-course check), 318-357
(work-file write).

## Epic 3: Setting Listing Filters

### US-003 | Set the listing filters (course type, created date, record status)

As a school administration user,
I want to narrow the listing by course type, the date the records were created, and record
status,
so that I can isolate exactly the fee-code records I am reviewing.

**Acceptance criteria**

- Course type: G (Group), I (Individual), or blank for all. Any other value is rejected with
  "Please key G=Group ,I=Individual or Blank for all !".
- Records created date: DD/MM/YYYY, or blank for all records. An invalid date is rejected
  (the message shown is "Run at Date cannot be before Current Date." -- a reused message,
  see Known Gaps); a year outside the allowed range is rejected with the system-supplied
  message.
- Record status: A (Active), I (Inactive), or blank for all. Any other value is rejected
  (the message shown is the course-code message -- a reused message, see Known Gaps).
- On any error the screen stays up, the offending field is highlighted, and I can correct
  and re-submit.

Source: STC671.RPG lines 92-136; ERR messages 02, 03, 04, 06.

## Epic 4: Running the Listing

### US-004 | Schedule or immediately run the listing

As a school administration user,
I want to either run the listing right away or schedule it for a later date and time,
so that the printout is produced when I need it.

**Acceptance criteria**

- If I leave both the schedule date and schedule time at zero, the job runs immediately on
  accept.
- If I enter a schedule date (DD/MM/YYYY) and time (HH:MM:SS), the job is scheduled for that
  date and time.
- Schedule date validation: invalid calendar dates are rejected ("Invalid Run at Date
  entered."); out-of-range years are rejected with the system-supplied message.
- Schedule time validation: zero time with a date is rejected; times outside 00:00:00-
  23:59:59 (including minutes or seconds over 59) are rejected ("Invalid Run at Time
  entered.").
- Note (observed): the "schedule date cannot be before today" and "same-day time must be in
  the future" checks exist in the code but are effectively disabled (see Known Gaps), so a
  past schedule date is not actually blocked.
- The job is submitted to the job queue configured for system option 9322.

Source: STC671.RPG lines 47-48, 137-244; STC671CL.CLP lines 63-78.

### US-005 | Cancel the request and clean up

As a school administration user,
I want to return to the menu without running the listing,
so that I can correct my selection or change my mind.

**Acceptance criteria**

- Pressing Cmd01 (Return) ends the module without submitting any job.
- The private work-file member created for my session is removed, so no leftover data
  remains.

Source: STC671.RPG lines 60-61; STC671CL.CLP lines 56-58, 89-90.

### US-006 | Receive confirmation that the print job was submitted

As a school administration user,
I want to be told that my listing job was submitted,
so that I know the report is running and where to look for it.

**Acceptance criteria**

- After submission (scheduled or immediate), a job-submission message referencing job name
  TCH_FEE is posted to me.
- The job carries my selection: user number, course code (or blank), course type, created
  date, record status, and the work-file member name holding the course selection.
- The printed report contents themselves are produced by the batch program STC538JQ, whose
  source is not staged -- Unable to determine from source code.

Source: STC671CL.CLP lines 76-86.

## Known Gaps and Business Risks

- The authority check runs under program name 'SPM610' rather than 'STC671'; the effective
  access level is whatever is configured for SPM610 (STC671CL.CLP line 16).
- The course code filter is optional: blank means all courses, which causes the whole course
  master to be written into the work file on accept (one row per course).
- The "schedule date cannot be before today" and "same-day time in the future" validations
  are dead code (initialisation never runs), so past schedule dates are not blocked.
- The schedule date is handed to the job scheduler as a 6-digit value without an explicit
  format; the digit layout may not match the scheduler's default interpretation (see
  Business Rules Wiki, Known Gaps item 4).
- Several error messages are reused across unrelated fields, which can mislead users about
  what to correct.
- The batch program (STC538JQ) source is not staged, so the report layout and data scope
  cannot be verified.

## Considerations for Modernisation

- Use the module's own program name in the authority check or adopt centralised
  role-based authorisation.
- Pass "all courses" as a flag rather than materialising one work-file row per course.
- Re-enable (or remove) the past-date schedule validations; use native date/time types
  end to end, eliminating the format-ambiguous schedule-date hand-off.
- Give each validation its own accurate message.
- Recover or re-document STC538JQ so the end-to-end listing is auditable.

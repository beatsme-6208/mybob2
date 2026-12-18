# Teacher Schedule Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document lists the user stories for the **Teacher Schedule Listing** module (S343,
program STC619 / controller STC619CL). The module selects the report month, the schools
(single, multi-selected, or all) and optionally a specific teacher, and then runs or
schedules the printing of the active teachers' teaching schedule as a background batch job.

Every acceptance criterion is traceable to the staged source files (STC619CL.CLP,
STC619.RPG, STC619FM.DSPF). Where the source cannot prove a behaviour, the criterion says
so explicitly.

## Metadata

| Item | Value |
|---|---|
| Module | S343 -- Teacher Schedule Listing |
| Primary program | STC619 (RPG selection screen, 426 lines) |
| Controller | STC619CL (CL) |
| Menu | Teacher Schedule Listing (menu item 10, teacher reporting group) |
| Access level | None enforced by this module's controller (no SGM580 call) -- see Known Gaps |
| Source files | STC619CL.CLP, STC619.RPG (426L), STC619FM.DSPF |
| Batch program | STC618JQ (jobs TCH_CLS / TCH_SCH) -- source not staged |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access | US-001 |
| Epic 2: Defining the Listing Scope | US-002, US-003, US-004 |
| Epic 3: Running the Listing | US-005, US-006, US-007 |

## How to Access This Module

The user opens **Teacher Schedule Listing** from the Music School Administration menu
(teacher reporting group, menu item 10). The menu calls STC619CL, which allocates a
private member of the WRKDLC work file and opens the selection screen (STC619). The
screen title reads "Active Teachers Tching Schedule Printing" (verbatim from the display
file).

## Epic 1: Access

### US-001 | Access the Teacher Schedule Listing

As a school administration user,
I want to open the Teacher Schedule Listing from the menu,
so that I can produce the teaching schedule report for a month.

**Acceptance criteria**

- Selecting the menu item opens the selection screen with a fresh, session-private work
  file (a private member of WRKDLC) allocated by the controller.
- Note (observed): the controller performs no user-authority check (no SGM580 call);
  access is limited only by the menu hierarchy (see Known Gaps).
- My session's work file cannot be seen by other sessions; the member name travels with
  my batch job.

Source: STC619CL.CLP (MBRGET/ADDMBR/OVRDBF allocation; absence of any authority call);
STC619.RPG F-spec (WRKDLC ... A, automatic locking).

## Epic 2: Defining the Listing Scope

### US-002 | Select the report month

As a school administration user,
I want to choose the month whose teaching schedules I need,
so that the listing covers exactly that month.

**Acceptance criteria**

- The report month (year + month) is a required input.
- An invalid month, or a month earlier than the current system month, is rejected with a
  report-month error message; the screen stays up and I can correct the entry.

Source: STC619.RPG (report-month validation block); ERR messages 07-09.

### US-003 | Select schools for the listing

As a school administration user,
I want to choose which schools' teachers appear in the schedule listing -- one school,
several schools, or all schools,
so that the report matches the scope I need.

**Acceptance criteria**

- Single school: I key a school code; it must exist in the school table, otherwise
  "School not exist" is shown and the entry is not accepted.
- Multiple schools: Cmd03 (MultiSchoolSelect) opens the school multi-selection screen.
  After selecting schools there, the school field shows "Multi-selected" and becomes
  write-protected; the chosen schools are stored for the listing.
- All schools: leaving the school field blank includes every school in the school table.
- On accept, the school selection is written to my session-private work file (one row per
  school, deduplicated by key).

Source: STC619.RPG (CHKSTR and WRTDTA subroutines; CF03 handling).

### US-004 | Optionally select a single teacher

As a school administration user,
I want to restrict the listing to one specific teacher, found by name,
so that I can produce a schedule for a particular teacher only.

**Acceptance criteria**

- Leaving the teacher field blank means all teachers in the selected schools.
- Cmd04 opens the teacher search screen; I find the teacher by name.
- The found teacher is verified against the teacher master; if it cannot be found, a
  teacher-not-found error is shown.
- When valid, the teacher's name is displayed beside the field, and the teacher number is
  carried to the batch job on accept.

Source: STC619.RPG (CF04 handling; ERR message 02; WRTDTA assignment).

## Epic 3: Running the Listing

### US-005 | Schedule or immediately run the listing

As a school administration user,
I want to either run the schedule listing right away or schedule it for a later date and
time,
so that the printout is produced when I need it.

**Acceptance criteria**

- If I leave both the schedule date and schedule time at zero, the job runs immediately on
  accept.
- If I enter a schedule date and time, the job is scheduled for that date and time
  (SCDDATE/SCDTIME on the job submission).
- Schedule date: invalid calendar dates and out-of-range years are rejected (run-date
  family messages).
- Schedule time: a zero time while a date is present, or a time outside 00:00:00-23:59:59
  (including minutes or seconds over 59), is rejected (run-time family messages).
- The job is submitted to the job queue configured for system option 9322.

Source: STC619.RPG (schedule validation block; Cmd05 accept handling); STC619CL.CLP
(SBMJOB with or without SCDDATE/SCDTIME; MENU16 option 9322).

### US-006 | Cancel the request and clean up

As a school administration user,
I want to return to the menu without running the listing,
so that I can correct my selection or change my mind.

**Acceptance criteria**

- Pressing Cmd01 (Return) ends the module without submitting any job.
- The private work-file member created for my session is removed, so no leftover data
  remains.

Source: STC619.RPG (Cmd01 handling); STC619CL.CLP (cancel path: ZAPMBR).

### US-007 | Receive confirmation that the print job was submitted

As a school administration user,
I want to be told that my schedule listing job was submitted,
so that I know the report is running and where to look for it.

**Acceptance criteria**

- After submission (scheduled or immediate), a job-submission message is posted to me
  (MSGJOBQ, job-name strings 'TCH_SCHED' / 'TCH_SCHEDU').
- The job carries my selection: report year-month, teacher number, and the work-file
  member name holding the school selection.
- The printed report contents themselves are produced by the batch program STC618JQ,
  whose source is not staged -- Unable to determine from source code.

Source: STC619CL.CLP (SBMJOB CALL STC618JQ; MSGJOBQ).

## Known Gaps and Business Risks

- **No user-authority check.** The controller never calls SGM580; there is no minimum
  level or school-user gate for this module.
- **School authorisation is commented out.** The 02/03/2012 change (02032) that was to
  check each selected school against the user's authorised stores (SCHUAL + SGM527) is
  present in the source but entirely commented out; the "not authorised to access this
  school" message is unreachable and any school can be selected by any user.
- **Batch program number mismatch.** The job calls STC618JQ, not STC619JQ; unless shared
  intentionally, this indicates a copy/paste history between two modules.
- **Job-name variation.** The two submission paths use job names TCH_CLS and TCH_SCH,
  while the notification strings are 'TCH_SCHED' and 'TCH_SCHEDU'; the relationship
  between these strings and job lookup is Unable to determine from source code.
- The batch program (STC618JQ) source is not staged, so the report layout and data scope
  cannot be verified.

## Considerations for Modernisation

- Add the standard school-user authority check (SGM580) consistent with the rest of the
  reporting family.
- Re-enable or formally remove the 02032 per-school authorisation check (and delete the
  now-dead message 11 if removed).
- Align batch program / job / notification naming (STC618JQ, TCH_CLS/TCH_SCH,
  TCH_SCHED/TCH_SCHEDU) to one consistent scheme.
- Replace the multi-member work-file hand-off with a parameterised job or transient
  selection object.
- Recover or re-document STC618JQ so the end-to-end schedule listing is auditable.

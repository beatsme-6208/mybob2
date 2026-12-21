# Studio Booking Receipt Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Studio Booking Receipt Listing**
module (menu S650, program SPM800 / controller SPM800CL). Every story is
traceable to the staged source (`SPM800CL.CLP`, `SPM800.RPG`, `SPM800FM.DSPF`).
Acceptance criteria are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S650 -- Studio Booking Receipt Listing |
| Primary Program | SPM800 |
| Controller | SPM800CL |
| Menu | S650 Studio Booking Receipt Listing |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH') |
| Source Files | SPM800CL.CLP (81L), SPM800.RPG (265L), SPM800FM.DSPF (64L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and Security | US-001, US-002, US-003 |
| Epic 2: Scheduling the Batch Print | US-004, US-005 |
| Epic 3: Submission and Confirmation | US-006, US-007, US-008 |

## How to Access This Module

Menu S650 "Studio Booking Receipt Listing" runs controller SPM800CL. After the
school user authorisation check (SGM580, group 'SCH', minimum level 1, program
'SPM800') succeeds, the user sees a single screen titled "Studio Receipt Listing
Printing" with the line "To Print Studio Listing For" and fields for Year/Month
(yyyymm), Run at Date (dd/mm/yyyy, pre-filled with today), and Run at Time
(hh:mm:ss, pre-filled with zero). The command hints are "Cmd 01 = Return" and
"Cmd 07 = Accept Print".

## Epic 1: Entry and Security

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority
before anything runs, so that only authorised school users can request studio
receipt listings.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school
  authority check (SGM580, group 'SCH', minimum level 1, program 'SPM800').
- If the check does not return 'OK', the controller ends immediately and no
  screen is shown.
- On success, my internal user number is available to the module and is later
  passed to the batch print job.

### US-002 | Choose the year/month to print and have it validated
As a **school administration user**, I want to state which year/month the studio
booking receipt listing should cover, so that I get the right financial period.
Acceptance criteria:
- The Year/Month is expressed as six digits in YYYYMM form.
- If it is blank/zero, the message "Printing Year / Month must not be blank !"
  is shown and I can re-enter.
- If it does not form a valid calendar first-of-month date, the message "Year/
  Month must be in YYYYMM format." is shown.
- If the year is outside the allowed year range (system options 9911 to 9912),
  the message "Year MUST be within <from> and <to>." is shown.
- The accepted year/month is passed to the batch print job.

### US-003 | Have a sensible default for the run date
As a **school administration user**, I want the Run at Date field pre-filled
with today's date and the Run at Time pre-filled with zero, so that I see the
current state before I choose to schedule or run immediately.
Acceptance criteria:
- On screen entry, the Run at Date shows today's date (dd/mm/yyyy) and the Run
  at Time shows zero.
- The screen also displays the system date and time in the header.

## Epic 2: Scheduling the Batch Print

### US-004 | Schedule the print job for a later date and time
As a **school administration user**, I want to enter a future Run at Date and
Run at Time so that the listing is printed by the batch system at a convenient
moment.
Acceptance criteria:
- I can enter a Run at Date (dd/mm/yyyy) and a Run at Time (hh:mm:ss).
- The Run at Date must be a valid calendar date; otherwise "Invalid Run at Date
  entered." is shown.
- The Run at Date must be within the allowed year range; otherwise the year
  range message is shown.
- The Run at Date must not be before the current system date; otherwise "Run at
  Date cannot be before Current Date." is shown.
- When I accept, the controller schedules the batch job with SCDDATE (run date)
  and SCDTIME (run time).

### US-005 | Understand the run date and time validation messages
As a **school administration user**, I want clear, specific messages when my
run date/time combination is inconsistent, so that I can correct it quickly.
Acceptance criteria:
- Run at Date blank with a Run at Time entered: "Invalid Run at Date entered."
- Run at Date present with Run at Time zero: "Run at Time can only be 0 if the
  Run at Date is blank."
- Run at Time outside 00:00:00-23:59:59, or failing the staged minute/second
  range checks: "Invalid Run at Time entered." (see Business Rules BR-009 for
  the defect observation on the staged checks).
- If the Run at Date is today and the Run at Time is already past the current
  system time: "Invalid Run at Time entered."
- Any failure returns me to the same screen with the message on the error line.

## Epic 3: Submission and Confirmation

### US-006 | Have the print job submitted to the correct batch queue
As a **school administration user**, I want the print job to go to the job
queue configured for this purpose, so that it runs with the school's batch
setup.
Acceptance criteria:
- On Cmd 07 (Accept Print), the controller looks up menu option 8228 (via
  MENU16) and uses its value as the batch job queue name.
- The job SPM801JQ is submitted with exactly two parameters: my internal user
  number and the print year/month.
- If both the Run at Date and Run at Time are blank, the job is submitted
  immediately; otherwise it is scheduled.

### US-007 | See confirmation that the job was queued
As a **school administration user**, I want a confirmation display about the
queued print job after I accept, so that I know the request was taken.
Acceptance criteria:
- After the job is submitted, the controller calls MSGJOBQ with parameter
  'SPM801JQ', which displays the job-queue status for that job.

### US-008 | Cancel out without submitting any print job
As a **school administration user**, I want to leave the module at any point
without submitting a print job, so that a mistaken entry cannot trigger a
batch run.
Acceptance criteria:
- Cmd 01 (Return) at any time before acceptance ends the run; the module
  returns command key 'KA' and the controller ends without submitting anything.
- Validation failures never submit a job; they only re-display the screen.

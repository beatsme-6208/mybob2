# Reg Fee Details Download By Date
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document
This document lists the business user stories for the Reg Fee Details Download
By Date module (S656). The module is a download-request facility: the user
selects the school scope and the from/to date range for school registration fee
details, optionally schedules the run, and the system validates the request,
records the selection, and submits a background batch job that delivers the
result as a CSV file by email to the requesting user.

## Metadata
| Item | Value |
|---|---|
| Module | S656 -- Reg Fee Details Download By Date |
| Primary Program | SPM170 (selection screen RPG) |
| Controller | SPM170CL (CL) |
| Menu | S656 -- Reg Fee Details Download By Date |
| Access Level | Enforced by the calling menu + IBM i object authority (no controller auth call, flagged deviation); school-level access checked in-RPG via SGM527 |
| Source Files | SPM170CL.CLP, SPM170.RPG, SPM170FM.DSPF |

## Story Map Overview
| Epic | Stories |
|---|---|
| Epic 1: Verify who is requesting | US-001 |
| Epic 2: Choose the school scope | US-002, US-003 |
| Epic 3: Define the download request | US-004, US-005 |
| Epic 4: Submit and control the run | US-006, US-007, US-008 |

## How to Access This Module
Select menu S656 -- Reg Fee Details Download By Date. The selection screen
(SCRN1) opens with the title "Sch Reg Fee Details Download By - Date" and the
note "Note: Receive Data in CSV format thru email". The user enters the school
(one number, blank for all authorised schools, or Cmd 02 for the multi-school
selector), the Date From and Date To (dd/mm/yyyy), and optionally a Run at Date
and Run at Time to schedule the run, then presses Cmd 07 (Accept Selections).
Cmd 01 (Return) cancels the run.

## Epic 1: Verify who is requesting

### US-001 | Have my prerequisite records verified before the module runs
As a school administration user,
I want the system to confirm that my employee master record exists and that it
carries my email address, before the module lets me run a download,
So that the CSV result can be delivered to me by email and requests from
unregistered users are stopped early.

Acceptance Criteria:
- On start-up (and on every screen pass), the system checks the employee master
  record for my company number and staff number; if it is missing, the screen
  shows "You do not have employee master record." and no run can proceed.
- If my employee record has a blank email address, the screen shows "You do not
  have email address,not allow to process." and no run can proceed.
- My staff number is taken from my user menu preference record; if that record
  is missing, the employee check fails.
- The delivery destination is my email address, as stated on the screen note
  "Note: Receive Data in CSV format thru email".

## Epic 2: Choose the school scope

### US-002 | Have my school access checked when I pick a specific school
As a school administration user,
I want the system to verify that the school I type exists and that I am
authorised for it,
So that I can only request registration fee details for schools I may access.

Acceptance Criteria:
- If I enter a school number that does not exist in the school table, the
  screen shows "School selected does not exist." and I must correct the entry.
- If I am not authorised for the entered school, the screen shows "You are not
  authorised to access this school." and I must correct the entry.
- On success the school name is displayed on the school name line.
- In multi-school mode the per-school authorisation is applied by the
  multi-school selector itself from its staged source (Business Rules Wiki
  BR-007).

### US-003 | Choose one school, all authorised schools, or several schools
As a school administration user,
I want to limit the download to one school, to all schools I am authorised
for, or to several schools chosen at once,
So that the CSV covers exactly the registration activity I need.

Acceptance Criteria:
- Entering a three-digit school number selects that single school.
- Leaving the school number blank selects all authorised schools; the name line
  shows "(Blank = all authorised schools)".
- Cmd 02 opens the multi-school selector; when at least one school is selected
  the name line shows "Multi-selected", the school number field is protected
  and hidden from further key-in, and the selection is stored in the run's
  work-file member.
- If the multi-school selector returns no selection, the screen falls back to
  all-authorised-schools mode.

## Epic 3: Define the download request

### US-004 | State the from/to date range and have it validated
As a school administration user,
I want to enter a Date From and a Date To in dd/mm/yyyy and have both validated,
So that the CSV contains registration fee details for exactly the period I
asked for.

Acceptance Criteria:
- A blank Date From is rejected with "Date from must not be blank !"; a blank
  Date To is rejected with "Date to must not be blank !".
- A date that is not a valid dd/mm/yyyy calendar date is rejected with "Date
  from must be in DDMMYYYY format." or "Date to must be in DDMMYYYY format.".
- A date outside the system's allowed year range is rejected with the date
  range utility's message "Year MUST be within <from> and <to>.".
- A Date From later than the Date To is rejected with "Date from must be <=
  date to.".
- Both dates, converted to yyyymmdd form, are passed to the batch job.

### US-005 | Schedule the download for a later date and time
As a school administration user,
I want to optionally enter a Run at Date and a Run at Time,
So that the CSV download job runs at a chosen later moment instead of
immediately.

Acceptance Criteria:
- Leaving both run fields blank runs the job immediately (the default).
- A run time without a run date is rejected with "Invalid Run at Date
  entered."; a run date with a zero run time is rejected with "Run at Time can
  only be 0 if the Run at Date is blank.".
- An invalid or out-of-range run date is rejected with "Invalid Run at Date
  entered." or the year-range message.
- A run date earlier than the current system date is rejected with "Run at Date
  cannot be before Current Date.".
- An out-of-range run time is rejected with "Invalid Run at Time entered."; if
  the run date is today, the run time must be later than the current system
  time. (See the Business Rules Wiki, BR-013, for an observed defect in the
  staged minute/second checks.)
- When scheduled, the controller submits the job with the run date and time
  (SCDDATE/SCDTIME) to the configured job queue.

## Epic 4: Submit and control the run

### US-006 | Submit the download and see the job-queue confirmation
As a school administration user,
I want to press Accept Selections and see the status of the submitted job,
So that I know my download request has been queued and I can expect the CSV by
email.

Acceptance Criteria:
- On Cmd 07 with all entries valid, the selection is recorded (school scope in
  the run's work-file member where applicable) and the program returns
  'ACCEPT  ' to the controller.
- The controller looks up the batch job queue name from system option 8228 and
  submits the batch job SPM171JQ with the from date, to date, school mode, and
  work-file member name.
- The controller then displays the job-queue status message for SPM171JQ
  (program MSGJOBQ).
- The result itself (a CSV file) arrives by email; the interactive screen
  shows no report data.

### US-007 | Submit several downloads in one session
As a school administration user,
I want to request another download after an immediate one without leaving the
module,
So that I can queue a series of date-range extracts in a single sign-on.

Acceptance Criteria:
- After an immediate (unscheduled) submission, the controller clears the file
  overrides, reserves a fresh work-file member, and re-displays the selection
  screen.
- Each submission in the session uses its own work-file member, so selections
  do not mix between runs.
- A scheduled (run-at-date) submission ends the controller instead; further
  runs require a new menu entry.

### US-008 | Cancel out without leaving a stray work-file member
As a school administration user,
I want to press Return at any point to cancel the run,
So that no unused work-file member is left behind from my session.

Acceptance Criteria:
- Cmd 01 (Return) returns 'CANCEL  ' to the controller.
- The controller deletes the work-file member reserved for the cancelled run
  (program ZAPMBR) and ends.
- Members belonging to runs already accepted earlier in the session are kept
  (the batch jobs need them).

## Known Gaps and Business Risks
- The batch job program (SPM171JQ) is not staged; the exact content, layout,
  scope and email delivery of the CSV download are Unable to determine from
  source code.
- There is no controller-level authorisation call (deviation); entry is
  controlled by the calling menu and IBM i object authority only.
- The employee record and email address preconditions (US-001) cannot be
  corrected from within the module; when they fail the screen re-displays with
  the error and Cmd 01 (cancel) is the only exit.
- The staged run-time validation appears defective (Business Rules Wiki
  BR-013); the production behaviour is Unable to determine from source code.
- The work-file members of accepted runs are not deleted by the controller;
  whether the batch job deletes its own member is Unable to determine from
  source code.

## Considerations for Modernisation
- Add the standard controller-level authorisation gate used by the rest of the
  system.
- Add error handling around the job-queue lookup and submission with a clear
  user-facing failure message.
- Provide a self-service path or clear instruction for users failing the
  employee/email preconditions.
- Define the work-file member lifecycle end to end (deletion after the batch
  job completes) and consider a module-specific selection object instead of the
  shared multi-purpose work file.

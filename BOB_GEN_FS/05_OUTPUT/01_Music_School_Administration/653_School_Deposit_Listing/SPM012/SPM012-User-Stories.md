# School Deposit Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document lists the user stories for the **School Deposit Listing** module
(menu S653). The module requests a print of the school deposit listing: the user
scopes the listing by school (one, several, or all), chooses the report types
(detailed by school and student, and/or a summary by school), sets the report date
as at, and either runs the listing immediately or schedules it for a later date and
time. The print itself is produced by a background batch job (program SPM013JQ,
source not staged).

Stories are written in plain business language. Acceptance criteria are testable
and traceable to the staged source (SPM012CL.CLP, SPM012.RPG, SPM012FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S653 -- School Deposit Listing |
| Primary Program | SPM012 |
| Controller | SPM012CL |
| Menu | S653 (School Deposit Listing) |
| Business Area | School finance reporting |
| Access Level | No program-level auth in controller (menu + object authority); school-level authority check via SGM527 for specific schools |
| Source Files | SPM012CL.CLP (76 lines), SPM012.RPG (375 lines), SPM012FM.DSPF (104 lines) |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Entry and Security | US-001, US-002 | Getting into the module safely |
| Epic 2: Selecting the Listing Scope | US-003, US-004, US-005, US-006 | Choosing schools, reports and date |
| Epic 3: Scheduling, Submission and Cancellation | US-007, US-008, US-009, US-010 | Running now, running later, backing out |

## How to Access This Module

Menu option S653 "School Deposit Listing" calls the controller program SPM012CL.
The controller prepares a private temporary work file for the selections and opens
the selection screen. The staged controller performs no program-level
authorisation call (no SGM580, no GETUSR); entry is protected by the calling menu
and by IBM i object authority, while school-level access is enforced inside the
main program for any specific school chosen.

| Menu | Option | Called Program |
|---|---|---|
| S653 | School Deposit Listing | SPM012CL |

## Epic 1: Entry and Security

### US-001 | Open the School Deposit Listing module
As a school finance user, I want to open the School Deposit Listing selection
screen from the menu, so that I can request a deposit listing print.

- Priority: P0 (Must Have) | Confidence: High

Acceptance Criteria:
- Given I am at the menu, when I choose option S653, then a screen titled
  "School Deposit Listing" is displayed showing the current system date and time.
- Given the screen is displayed, when I look at it, then it shows a school field
  (with the hint "(Blank = all authorised schools)"), a Report Date As At field
  pre-filled with today's date, two report checkboxes, Run at Date and Run at Time
  fields, and a command-key help line.
- Given the screen is displayed, when I use the command keys, then Cmd 01 returns
  (cancels) and Cmd 02 opens the multi-school selection.

Business Rules Covered: BR-001, BR-012

User Interface: School Deposit Listing, Key Entry mode
(green-screen title: 'Event performance reporting selection screen' -- carried-over
label; see Known Gaps). Fields: School, Report Date As At, report checkboxes
(1. Details By School, Student # / 2. Summary By School), Run at Date, Run at
Time. Action keys: Cmd 01 Return, Cmd 02 Multi School (Cmd 04 and Cmd 07 hints are
displayed but not actioned by the program).

### US-002 | Be protected from schools I am not authorised for
As a school finance user, I want the system to reject any school I am not
authorised for, so that I cannot request a deposit listing outside my access
rights.

- Priority: P0 (Must Have) | Confidence: High

Acceptance Criteria:
- Given I enter a school number that does not exist in the school master, when I
  accept the screen, then the message "School selected does not exist." is shown
  and the screen stays open.
- Given I enter an existing school number that I am not authorised for, when I
  accept the screen, then the message "You are not authorised to access this
  school." is shown and the screen stays open (authorisation is checked via the
  user-school access check SGM527).
- Given I enter a school I am authorised for, when I accept the screen, then no
  authorisation error is shown and the school name is displayed next to the school
  field.

Business Rules Covered: BR-003, BR-004

## Epic 2: Selecting the Listing Scope

### US-003 | Request the listing for a single school
As a school finance user, I want to enter one school number, so that the listing
covers exactly that school.

- Priority: P0 (Must Have) | Confidence: High

Acceptance Criteria:
- Given I enter a valid, authorised school number, when I accept the screen and
  all other validations pass, then the school is recorded in the temporary work
  file (without duplicating an already-present entry) and the run is marked as
  school-specific.
- Given the school field is blank, when I accept the screen, then the run is
  marked as all-schools and nothing is added to the work file by the main program.

Business Rules Covered: BR-002, BR-004, BR-010

### US-004 | Request the listing for several schools at once
As a school finance user, I want to pick several schools with the multi-school
selection, so that one listing covers all of them.

- Priority: P1 (Should Have) | Confidence: High

Acceptance Criteria:
- Given I press Cmd 02, when I complete the multi-school selection subfile and
  confirm a selection, then the screen returns with the school display reading
  "Multi-selected", the school number field becomes read-only, and the selected
  schools are written to the temporary work file by the subfile.
- Given I press Cmd 02, when I back out without selecting any school, then the
  screen returns in normal (single/blank) mode with the school name showing the
  blank-selection hint.

Business Rules Covered: BR-002, BR-010

### US-005 | Request the listing for all schools
As a head-office finance user, I want to leave the school field blank, so that the
listing covers all schools.

- Priority: P1 (Should Have) | Confidence: Medium

Acceptance Criteria:
- Given the school field is blank, when I accept the screen and the other
  validations pass, then the run is marked as all-schools.
- Note for Business Owners: the staged interactive program performs no per-school
  access check on the all-schools path; any restriction of the resulting report to
  my authorised schools would have to happen inside the batch job, whose source is
  not staged (Unable to determine from source code).

Business Rules Covered: BR-002

### US-006 | Choose the report types and the report date as at
As a school finance user, I want to choose which deposit report(s) to print and
for which "as at" date, so that the print reflects exactly the position I need.

- Priority: P0 (Must Have) | Confidence: High

Acceptance Criteria:
- Given I leave both report checkboxes empty, when I accept the screen, then the
  message "At least one report must be selected." is shown and the screen stays
  open.
- Given I mark one or both report checkboxes with X, when I accept the screen,
  then that selection is passed to the batch job.
- Given I leave the Report Date As At blank, when I accept the screen, then the
  message "Report date as at must not be blank !" is shown.
- Given I enter a date that is not a valid calendar date, when I accept the
  screen, then the format error message is shown and the screen stays open.
- Given the field was left at its default, when I open the screen, then the
  Report Date As At shows today's date.

Business Rules Covered: BR-005, BR-006

## Epic 3: Scheduling, Submission and Cancellation

### US-007 | Run the listing immediately
As a school finance user, I want the print job to be submitted at once when I
leave the run-at fields blank, so that I get the listing without extra steps.

- Priority: P0 (Must Have) | Confidence: High

Acceptance Criteria:
- Given all validations pass and the Run at Date and Run at Time are both blank,
  when the screen is accepted, then a batch job named SPM013JQ is submitted
  immediately to the system batch job queue (queue taken from system option 8228)
  and a job-queue status message is displayed.

Business Rules Covered: BR-007, BR-011

### US-008 | Schedule the listing for a later date and time
As a school finance user, I want to schedule the print for a later date and time,
so that I can batch the print with other end-of-month reports.

- Priority: P1 (Should Have) | Confidence: High

Acceptance Criteria:
- Given I enter a Run at Date in the past, when I accept the screen, then the
  message "Run at Date cannot be before Current Date." is shown.
- Given I enter a Run at Date without a Run at Time (or a zero time), when I
  accept the screen, then an error message is shown (invalid run-at date, or
  "Run at Time can only be 0 if the Run at Date is blank.").
- Given I enter a Run at Time that is not a valid clock time, when I accept the
  screen, then "Invalid Run at Time entered." is shown.
- Given I enter today's date with a time earlier than now, when I accept the
  screen, then "Invalid Run at Time entered." is shown.
- Given a valid future date and time, when I accept the screen, then the batch
  job SPM013JQ is scheduled for that date and time and the job-queue status
  message is displayed.

Business Rules Covered: BR-007, BR-008, BR-011

### US-009 | Cancel without submitting anything
As a school finance user, I want to back out of the selection, so that no print
job is created and no leftover data remains.

- Priority: P0 (Must Have) | Confidence: High

Acceptance Criteria:
- Given I am at the selection screen, when I press Cmd 01 (Return), then the
  module ends without submitting a job and the temporary work-file member created
  for this run is deleted.

Business Rules Covered: BR-009, BR-012

### US-010 | Get confirmation that the batch job was submitted
As a school finance user, I want to see a confirmation that my print job was
accepted into the batch queue, so that I know the listing is on its way.

- Priority: P1 (Should Have) | Confidence: High

Acceptance Criteria:
- Given the selection is accepted, when the controller finishes submitting the
  job, then a job-queue status message for job SPM013JQ is displayed.

Business Rules Covered: BR-011

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch report not staged | The content, layout and any security restriction of the printed reports cannot be verified (SPM013JQ source not staged). | US-007, US-008 |
| All-schools path unchecked | The blank-school (all schools) selection runs no per-school access check in the staged interactive program; whether the report is restricted to authorised schools in the batch job is unprovable. | US-005 |
| No controller-level authorisation | The controller makes no SGM580/GETUSR call; entry depends on menu and object authority. Deviation from the family pattern -- to be reviewed. | US-001 |
| Acceptance gate definition absent | The indicator that keeps the screen open while an error is active is not defined in the staged source; behaviour is inferred from control flow. | All stories |
| Date utility stubs | DATGET and DATCHG are staged as placeholders; their exact behaviour cannot be verified. | US-006, US-007, US-008 |

## Considerations for Modernisation

1. Add an explicit entry-point authorisation to the controller (or confirm the
   menu-level control is sufficient by design) and decide how all-schools reports
   are restricted to authorised schools.
2. Replace the temporary work-file hand-off to the batch job with a parameter or
   selection table that is guaranteed to be cleaned up even after abnormal
   termination.
3. Fix the carried-over screen label and the dead command-key hints (Cmd 04,
   Cmd 07); make acceptance an explicit action if the business expects Cmd 07.
4. Align the report-date error wording ("YYYYMM") with the actual DD/MM/YYYY
   validation, or change the validation to match the wording -- pick one.
5. Provide a modern scheduling experience (date/time picker, next-run
   confirmation, job status lookup) instead of a batch-queue message line.

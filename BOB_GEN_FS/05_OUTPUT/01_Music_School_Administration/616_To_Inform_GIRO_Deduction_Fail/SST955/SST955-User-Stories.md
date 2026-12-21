# To Inform GIRO Deduction Fail
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories of the **To Inform GIRO Deduction Fail** module
(S No. S616). Every acceptance criterion is traceable to the staged source of
SST955CL (controller), SST955 (main program) and SST955FM (display file). Behaviour
that the staged source cannot prove is stated as "Unable to determine from source
code."

## Metadata

| Item | Value |
|---|---|
| Module | S616 -- To Inform GIRO Deduction Fail |
| Primary program | SST955 (RPG) |
| Controller | SST955CL (CLP) |
| Menu | "To Inform GIRO Deduction Fail" |
| Access level | School user, 'SCH' group, minimum level 1 (SGM580, program 'SST955') |
| Source files | SST955CL.CLP, SST955.RPG, SST955FM.DSPF (staged folder 01_SOURCE_FILE/SST955CL_To_Inform_GIRO_Deduction_Fail) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Authorisation and session set-up | US-001, US-002 |
| Epic 2: Preparing the message | US-003, US-004, US-005, US-006 |
| Epic 3: Building and reviewing the recipient list | US-007, US-008, US-009 |
| Epic 4: Sending the batch | US-010, US-011, US-012 |

## How to Access This Module

The menu "To Inform GIRO Deduction Fail" (S616) runs the controller, which first
checks the signed-in user's school authority. Only a passing user sees the module
screens. A school user authorised for the selected school can run the module; the
school search is restricted to the user's authorised schools.

## Epic 1: Authorisation and session set-up

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send GIRO deduction-fail SMS.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program 'SST955').
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number and default school number are available to the
  program.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work
files that are cleared afterwards, so that a previous or interrupted run can never mix
data into my batch.
Acceptance criteria:
- The controller creates a new work-file member and overrides the recipient batch list
  and message text files to it before the program runs.
- The program deletes any leftover records in those files before the first screen.
- After the run (whether accepted or cancelled), overrides are removed and the members
  are zapped.

## Epic 2: Preparing the message

### US-003 | See the fixed SMS template wording before entering anything
As a **school administration user**, I want to see the exact message wording that will
be used, so that I know what students will receive.
Acceptance criteria:
- The module always loads SMS template number 24 (the number is hardcoded and not
  user-editable).
- If template 24 does not exist, no wording is loaded; the template active status is
  not checked in the staged source.
- The template preview text is displayed on the entry screen and again on the list
  screen.

### US-004 | Know the bank deduction date and the GIRO admin charge shown in the message
As a **school administration user**, I want the screen to show the bank deduction date
and the amount that will be quoted in the message, so that I can verify them before
sending.
Acceptance criteria:
- The module reads the latest GIRO submission batch; its bank value date is shown as
  "Bank Deduction Date" on both screens, and its month and year are woven into the
  message.
- If no submission batch exists, "GIRO submission record not found.Please check your
  record." is shown and nothing can be sent.
- If the batch's value-date year is earlier than the system year, "GIRO submission
  date's month <> system month.Not allow to send." is shown and nothing can be sent.
- The quoted amount is the school admin fee plus GST, computed from the annual
  admin-fee master (a current-year record yields a zero fee) and the GST rate for the
  GST code in system option 7503.

### US-005 | Pick the school by number or by searching my authorised schools
As a **school administration user**, I want to enter or search the school number, so
that I target the correct school quickly and only within my scope.
Acceptance criteria:
- A school number is mandatory; zero/blank produces "Please enter a valid school
  code."
- The school must exist; otherwise "School code does not exist." is shown.
- If the selected school differs from my default school, my school access authority
  (SGM527) is checked and "You are not authorised to send sms for this store." is
  shown on failure.
- Cmd 02 opens the authorised school search (SGM526) and fills the school field and
  name.

### US-006 | Choose the school contact that appears in the SMS
As a **school administration user**, I want the school contact (name and number) that
appears in the SMS to be correct, so that students see who the message is from.
Acceptance criteria:
- If my school has exactly one contact of type 'S' in the school contact file, it is
  filled in automatically.
- Cmd 03 (available once a school is found) opens the school contact selection (SST862)
  to change or pick the contact.
- A missing contact phone produces "Contact phone number not found.Pls check SMS
  school contact file."; a missing contact name produces "Store Name is blank, check
  School Contac# !".

## Epic 3: Building and reviewing the recipient list

### US-007 | See the list of failed-deduction students who still owe money
As a **school administration user**, I want a list built only from the students of my
school whose GIRO deduction failed in the latest batch and who still have an active
outstanding balance, so that I do not message students who have no debt.
Acceptance criteria:
- The list is built from the submission details of the latest GIRO batch; only rows
  with the failed-deduction status ('1') and with the selected school qualify.
- Each candidate is traced from the outstanding detail to its invoice detail; the
  student is listed only if at least one invoice is active ('A').
- Each row shows student number, name, enrolment start date, enrolment end date, the
  mobile number to be used, and the phone source label.
- If no student qualifies, "There is no record selected for SMS to be sent." is shown.

### US-008 | Trust the mobile number that will be used per student
As a **school administration user**, I want the displayed mobile number to be the one
that will actually receive the SMS, with its source labelled, so that I can judge
delivery.
Acceptance criteria:
- The student's own number is used when it carries the '+65' prefix (stripped before
  use) and passes the mobile validity check; the label is "Student".
- If the student's own number is missing or unusable, the first valid household number
  (also '+65', also validity-checked) is used, labelled by relationship: Father,
  Mother or Guardian.
- Per the 18/12/2024 change, a student whose age (from the birth date) is below the
  household age limit (system option 8220) is sent to the parent or guardian instead
  of the own number (this rule is active in the staged source; byte-verified).
- A row without a valid number is shown but not selectable.

### US-009 | Select the recipients and mark information rows
As a **school administration user**, I want to mark exactly which students receive the
SMS and to flag rows for maintenance, so that one screen does everything.
Acceptance criteria:
- 'X' selects the student for the SMS; at least one 'X' is required to accept.
- 'I' locates the student's failed-deduction submission row and calls the GIRO
  submission update (SPM929).
- 'S' calls the outstanding action (SPM938) for the student.
- Any other entry produces "Pls use 'X' to select student." and is cleared.
- A student who appears twice (two classes in the failed batch) is sent only once; the
  duplicate row is deselected on acceptance.
- The screen reminds me that all sent SMS are logged and that I am responsible for the
  message contents.

## Epic 4: Sending the batch

### US-010 | Have the SMS balance checked before sending
As a **school administration user**, I want the batch size checked against the
available SMS count, so that sending is not attempted when the count is insufficient.
Acceptance criteria:
- If system option 0183 exists, the available count is treated as zero and no send can
  proceed.
- Otherwise the available count is the value in the options record; if the number of
  selectable students exceeds it, "SMS bal qty is not sufficient for this school to
  send message." is shown and acceptance is not possible.

### US-011 | Accept the batch and hand it to the SMS sender
As a **school administration user**, I want one Accept action to prepare and hand over
the whole batch, so that sending is a single controlled step.
Acceptance criteria:
- Cmd 07 (Accept) on the list screen writes, for every 'X' student, a batch detail
  record (student, name, phone used, school) to the batch list and the final
  per-student message (template parts + student name + deduction month/year + admin
  charge amount + contact name and phone) to the message text file.
- The program returns status 'OK' to the controller.
- The controller then calls the SMS sender program (SST895) with the batch and cleans
  up the temporary files. The sender's internal behaviour is "Unable to determine
  from source code." (SST895 is not staged).

### US-012 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run with a non-'OK' status; no SMS is
  prepared or sent, and the controller still cleans up the temporary files.
- Cmd 01 (Return) on the list screen goes back to the entry screen without sending.

## Known Gaps and Business Risks

- The SMS sender (SST895) and the contact selector, mobile checker, month-description
  and submission-update programs (SST862, CHKMBL, DAT509, SPM929) are not staged; their
  behaviour is documented from call sites only.
- The business reason for the zero-amount rule when a current-year admin-fee record
  exists is not documented in source.

## Considerations for Modernisation

- Named configuration for the template number, option numbers and status codes.
- Explicit buttons for the I/S maintenance actions instead of overloaded selection
  codes.

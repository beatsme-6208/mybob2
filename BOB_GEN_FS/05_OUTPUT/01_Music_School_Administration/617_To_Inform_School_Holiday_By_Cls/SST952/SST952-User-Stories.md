# To Inform School Holiday - By Cls
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document lists the user stories for the **To Inform School Holiday - By Cls**
module (menu S617, controller SST952CL, main program SST952). Each story is written
from the perspective of a school administration user and is derived strictly from the
staged source. Where behaviour could not be traced from source, the story states:
"Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | S617 To Inform School Holiday - By Cls |
| Controller | SST952CL (CLP) |
| Primary program | SST952 (RPG) |
| Display file | SST952FM (SCRN1, SCRN2, SCRN3, SCRN4) |
| SMS sender | SST895 (called by the controller only on acceptance) |
| SMS template | Number 60 (hardcoded) |
| Primary actor | School administration user |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry, Security and Session Setup | US-001, US-002, US-003 |
| Epic 2: Choosing The Class | US-004 |
| Epic 3: Defining The Holiday Period | US-005 |
| Epic 4: Recipient Contact And Message Preview | US-006, US-007 |
| Epic 5: Selecting Students And Sending | US-008, US-009, US-010, US-011, US-012, US-013 |

## How to Access This Module

Menu S617 "To Inform School Holiday - By Cls" runs controller SST952CL, which
authorises the user (SGM580, 'SCH', minimum level 1, program 'SST952'), prepares a
temporary per-session workspace, runs SST952, and -- only on acceptance -- hands the
batch to SMS sender SST895 before cleaning up.

## Epic 1: Entry, Security and Session Setup

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send school-holiday SMS.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program 'SST952').
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number and default school number are available to the
  program.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work
files that are cleared afterwards, so that a previous or interrupted run can never mix
data into my batch.
Acceptance criteria:
- The controller creates a new work-file member (batch list, its logical member, and
  message text) and overrides them before the program runs.
- The program deletes any leftover records in those files before the first screen.
- After the run (whether accepted or cancelled), overrides are removed and the
  members are zapped.

### US-003 | See the fixed SMS template wording before entering anything
As a **school administration user**, I want the exact message wording to be based on
the fixed school-holiday template, so that I know what students will receive.
Acceptance criteria:
- The module always loads SMS template number 60 (hardcoded in the program; there is
  no on-screen template field).
- The template preview text is displayed on the entry screen and again on the list
  screen.
- The program does not check that the template exists or is active (the corresponding
  error messages are defined but never raised); if the template is absent the message
  parts stay blank and the module can still proceed.

## Epic 2: Choosing The Class

### US-004 | Pick a class by number or by searching
As a **school administration user**, I want to enter or search the class number, so
that I can target the correct class quickly.
Acceptance criteria:
- Cmd 02 opens the class number search (SGM602) for my school and fills the class
  field.
- The class must exist; otherwise the error shows the class number in alphabetic form.
- If the school of the class differs from my default school, my school access
  authority (SGM527) is checked and the unauthorised error appears when it fails.
- Cmd 05 opens the class detail view (SGM601); Cmd 03 (school contact selection) and
  Cmd 05 become available once a class has been entered.
- On the list screen the class header shows the school name, course unit, actual
  commencement/end dates, the scheduled day and start/end time, and the teacher.

## Epic 3: Defining The Holiday Period

### US-005 | Be validated on the holiday From/To dates
As a **school administration user**, I want invalid holiday dates rejected with a
clear message, so that students are never informed about an impossible holiday period.
Acceptance criteria:
- The School Holiday From date is mandatory, a valid DD/MM/YYYY date within the
  allowed year range, and on or after today.
- The School Holiday To date is mandatory, a valid DD/MM/YYYY date within the allowed
  year range, and on or after the From date.
- Both dates are looked up in the inventory calendar for the day-of-week text shown in
  the message; a date missing from the calendar degrades that text to the placeholder
  'DAT' without stopping the module.
- The holiday dates are not bounded by the class's actual commencement/end dates.

## Epic 4: Recipient Contact And Message Preview

### US-006 | Choose the school contact that appears in the SMS
As a **school administration user**, I want the school contact (name and number) that
appears in the SMS to be correct, so that students see who the message is from.
Acceptance criteria:
- If my school has exactly one contact of type 'S' in the school contact file, it is
  filled in automatically.
- Cmd 03 opens the school contact selection (SST862) to change or pick the contact.
- Both the contact phone number and the contact/store name are mandatory; missing
  values produce the corresponding errors.
- When I switch to a different class school, the contact default is re-evaluated.

### US-007 | See the full message that will be sent
As a **school administration user**, I want to read the complete assembled message
before accepting, so that I can verify the holiday dates and the sender name.
Acceptance criteria:
- The preview combines the template text parts with the holiday period ("From
  DD/MM/YYYY day To DD/MM/YYYY day"), the contact name and the contact phone.
- The preview is shown on the entry screen once all validations pass, and again on the
  list screen.
- The screen reminds me that all sent SMS are logged and that I am responsible for the
  message contents.

## Epic 5: Selecting Students And Sending

### US-008 | See the list of class students in the holiday window with their mobile numbers
As a **school administration user**, I want a list of the class students whose
enrolments fall within the holiday period, with the mobile number that will be used,
so that I can judge who can actually receive the SMS.
Acceptance criteria:
- The list is built from the class's enrolments; students are skipped when their
  enrolment is a single-day enrolment already past, when the enrolment ended before
  the system date, when the enrolment end date is before the holiday start date, or
  when the enrolment start date is after the holiday end date.
- Each row shows student number, name, enrolment start and end dates, the mobile
  number to be used, and the phone source (Student, Father, Mother or Guardian).
- A row is selectable only if a valid mobile number was found: the student's own
  number (with '+65' prefix, prefix stripped before use) or, failing that, the first
  valid household number; the number must pass the mobile validity check.
- A student without a detail record is shown but not selectable.
- Rows without a valid number are shown but not selectable.

### US-009 | Have young students informed via a parent or guardian
As a **school administration user**, I want students below the household age limit to
be informed through a parent or guardian number, so that young students are reached
by their adults.
Acceptance criteria:
- The student's age is calculated from the birth date when present.
- The household age limit is taken from system option 8220 (zero when the option
  record is absent).
- A student younger than the limit bypasses the student's own phone and is offered
  only through the household phone path; the phone source is labelled Father, Mother
  or Guardian.

### US-010 | Select the students to be informed
As a **school administration user**, I want to mark exactly which students receive the
SMS, so that I can limit the batch.
Acceptance criteria:
- The selection column accepts 'X' (select) or blank only; any other character
  produces the selection error and is cleared.
- Cmd 03 on the list screen can re-open the class detail view.
- If no student is present in the list, or none is selected, the "no record selected"
  message is shown and acceptance is not possible.

### US-011 | Have the SMS balance checked before sending
As a **school administration user**, I want the batch size checked against the
available SMS count, so that sending is not attempted when the count is insufficient.
Acceptance criteria:
- If the number of selectable students exceeds the available SMS count, the
  insufficient-balance message is shown and I return to the entry screen.
- The available count is the control-queue value (offset 103) when system option
  0183 is present; it is zero (all sends blocked) when the record is absent.

### US-012 | Accept the batch and hand it to the SMS sender
As a **school administration user**, I want one Accept action to prepare and hand over
the whole batch, so that sending is a single controlled step.
Acceptance criteria:
- Cmd 07 (Accept) on the list screen writes, for every 'X' student, a batch detail
  record (student, name, phone used, class, school, teacher, class times) and a
  per-student final message text (template parts with the student's name and the
  holiday period, plus the contact parts).
- The program returns status 'OK' and the class school to the controller.
- The controller then calls the SMS sender program (SST895) with the message header
  and cleans up the temporary files. The sender's internal behaviour is "Unable to
  determine from source code." (SST895 is not staged).

### US-013 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run with a non-'OK' status; no SMS is
  prepared or sent and the controller skips the sender call.
- Cmd 01 (Return) on the list screen goes back to the entry screen without sending.

## Known Gaps and Business Risks

- No template existence/status check: a missing template 60 produces an effectively
  empty message that can still be dispatched.
- No class status check and no class-date bounds on the holiday period.
- Inventory-calendar misses are silent (day-of-week text becomes 'DAT').
- SST895 and several support programs (SST862, SGM525, DAT506, SST509, CHKMBL,
  MBRGET, ADDMBR, ADDLFMBR, ZAPMBR) are not staged; their internal behaviour is
  "Unable to determine from source code."

## Considerations for Modernisation

- Enforce the dormant template checks (error messages 09/11 already exist) or make
  the template configurable with validation.
- Share the class guard set (status check, class-date bounds) with the related
  class-cancel SMS module.
- Extract the +65/CHKMBL mobile validation and the household age-limit logic into
  shared services used by the whole SST SMS family.

# To Inform Class Cancel
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **To Inform Class Cancel** module
(menu S606, program SST896 / controller SST896CL). Every story is traceable to the
staged source (`SST896CL.CLP`, `SST896.RPG`, `SST896FM.DSPF`). Acceptance criteria are
written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S606 -- To Inform Class Cancel |
| Primary Program | SST896 |
| Controller | SST896CL |
| Menu | S606 To Inform Class Cancel |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH') |
| Source Files | SST896CL.CLP (49L), SST896.RPG (1,343L), SST896FM.DSPF (241L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry, Security and Session Setup | US-001, US-002, US-003 |
| Epic 2: Choosing the Class | US-004, US-005 |
| Epic 3: Defining the Cancelled and Replacement Lesson | US-006, US-007 |
| Epic 4: Recipient Contact and Message Preview | US-008, US-009 |
| Epic 5: Selecting Students and Sending | US-010, US-011, US-012, US-013, US-014 |

## How to Access This Module

Menu S606 "To Inform Class Cancel" runs controller SST896CL. After the school-user
authorisation check (SGM580, group 'SCH', level 1, program 'SST896') succeeds, the user
sees the entry screen with the date/time banner, the fixed SMS template preview, and
fields for class number, class cancel date/time, class resume date/time, and the school
contact.

## Epic 1: Entry, Security and Session Setup

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send class-cancellation SMS.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, 'SCH', minimum level 1, program 'SST896').
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number and default school number are available to the
  program.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work
files that are cleared afterwards, so that a previous or interrupted run can never mix
data into my batch.
Acceptance criteria:
- The controller creates a new work-file member and overrides the batch list and
  message text files to it before the program runs.
- The program deletes any leftover records in those files before the first screen.
- After the run (whether accepted or cancelled), overrides are removed and the member
  is zapped.

### US-003 | See the fixed SMS template and its wording before entering anything
As a **school administration user**, I want to see the exact message wording that will
be used, so that I know what students will receive.
Acceptance criteria:
- The module always loads SMS template number 15 (the number field is not user-editable).
- If template 15 does not exist, or its status is not active, an error is shown and
  nothing can be sent.
- The template preview text is displayed on the entry screen and again on the list
  screen.

## Epic 2: Choosing the Class

### US-004 | Pick a class by number or by searching
As a **school administration user**, I want to enter or search the class number, so
that I can target the correct class quickly.
Acceptance criteria:
- Cmd 02 opens the class number search (SGM602) for my school and fills the class field.
- The class must exist; otherwise the error shows the class number in alphabetic form.
- The class must be active; an inactive class cannot be used.
- If the school of the run differs from my default school, my school access authority
  (SGM527) is checked and the message "You are not authorised to send sms for this
  class." appears when I am not authorised.
- Cmd 05 opens the class detail view (SGM601).
- Once a class is accepted, the screen shows the class's day, start/end time and
  teacher on the list screen.

### US-005 | Have sensible defaults for the cancel and resume date/time
As a **school administration user**, I want the cancel and resume date/time to default
from the class schedule, so that I only correct what actually changes.
Acceptance criteria:
- On selecting a new class, the cancel time defaults to the class start time and the
  cancel date defaults to the next occurrence of the class's scheduled day of the week.
- If I have not entered a resume date, the resume date defaults to the following
  occurrence of the same day of the week and the resume time defaults to the class
  start time; my entered values are never overwritten.

## Epic 3: Defining the Cancelled and Replacement Lesson

### US-006 | Be validated on the cancel date and time
As a **school administration user**, I want invalid cancel date/time entries rejected
with a clear message, so that students are never informed about an impossible lesson
time.
Acceptance criteria:
- The cancel date is mandatory, a valid DDMMYYYY date within the allowed year range,
  on or after today, and between the class's actual commencement and actual end dates.
- The cancel date must be a day that exists in the inventory calendar.
- The cancel time is mandatory, between 0000 and 2359; if the cancel date is today the
  time must be later than the current time.
- The cancel/replacement time must fall within the school's operating hours for that
  day.
- If the cancel day/time differs from the class master schedule day/time, I am warned,
  but I may continue after acknowledging.

### US-007 | Be validated on the resume (replacement) date and time
As a **school administration user**, I want the replacement lesson date/time validated
the same way, so that the resumption I communicate is feasible.
Acceptance criteria:
- The resume date is mandatory, a valid DDMMYYYY date within the allowed year range,
  on or after today, and strictly after the cancel date.
- The resume date must be a day that exists in the inventory calendar.
- The resume time is mandatory, between 0000 and 2359; if the resume date is today the
  time must be later than the current time.
- The resume time must fall within the school's operating hours for that day.

## Epic 4: Recipient Contact and Message Preview

### US-008 | Choose the school contact that appears in the SMS
As a **school administration user**, I want the school contact (name and number) that
appears in the SMS to be correct, so that students see who the message is from.
Acceptance criteria:
- If my school has exactly one contact of type 'S' in the school contact file, it is
  filled in automatically.
- Cmd 03 opens the school contact selection (SST862) to change or pick the contact.
- Both the contact phone number and the contact/store name are mandatory; missing
  values produce "Contact phone number not found. Pls check school SMS contact file."
  or "Store Name is blank, check school SMS contact file."

### US-009 | See the full message that will be sent
As a **school administration user**, I want to read the complete assembled message
before accepting, so that I can verify all dates, times and the sender name.
Acceptance criteria:
- The preview combines the template text parts with the cancel date/time, the resume
  date/time, the contact phone number and the contact name.
- The preview is shown on the entry screen once all validations pass, and again on the
  list screen.
- The screen reminds me that all sent SMS are logged and that I am responsible for the
  message contents.

## Epic 5: Selecting Students and Sending

### US-010 | See the list of class students with their mobile numbers
As a **school administration user**, I want a list of the class students with the
mobile number that will be used, so that I can judge who can actually receive the SMS.
Acceptance criteria:
- The list is built from the class's enrolments; students whose enrolment has ended are
  excluded, and students whose enrolment starts after the cancel date (future start)
  are excluded.
- Each row shows student number, name, enrolment start and end dates, the mobile
  number to be used, and the phone source (Student, Father, Mother or Guardian).
- A row is selectable only if a valid mobile number was found: the student's own number
  (with '+65' prefix, prefix stripped before use) or, failing that, the first valid
  household number; the number must pass the mobile validity check.
- Students below the system age limit (option 8220) skip their own number and use the
  household number lookup directly; the rule is inactive only when the option record is
  absent (limit zero).
- Rows without a valid number are shown but not selectable.

### US-011 | Select the students to be informed
As a **school administration user**, I want to mark exactly which students receive the
SMS, so that I can limit the batch.
Acceptance criteria:
- The selection column accepts 'X' (select) or blank only; any other character produces
  "Pls use 'X' to select student." and is cleared.
- The list screen (Cmd 03) can re-open the class detail view.
- If no student is present in the list, or none is selected, the message "There is no
  record selected for SMS to be sent." is shown and acceptance is not possible.

### US-012 | Have the SMS balance checked before sending
As a **school administration user**, I want the batch size checked against the
available SMS count, so that sending is not attempted when the count is insufficient.
Acceptance criteria:
- If the number of students in the batch exceeds the available SMS count, the message
  "SMS bal qty is not sufficient for this class to send message." is shown and the
  user returns to entry.

### US-013 | Accept the batch and hand it to the SMS sender
As a **school administration user**, I want one Accept action to prepare and hand over
the whole batch, so that sending is a single controlled step.
Acceptance criteria:
- Cmd 07 (Accept) on the list screen writes, for every 'X' student, a batch detail
  record (student, name, phone used, class, school, teacher, class times) and a
  per-student final message text (template with the student's name and all dates
  filled in).
- The program returns status 'OK' to the controller.
- The controller then calls the SMS sender program (SST895) with the batch and cleans
  up the temporary files. The sender's internal behaviour is "Unable to determine from
  source code." (SST895 is not staged).

### US-014 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run with status 'NK'; no SMS is
  prepared or sent.
- Cmd 01 (Return) on the list screen goes back to the entry screen without sending.

## Known Gaps and Business Risks

- The SMS sender program SST895 is not staged; sending, logging and failure handling
  cannot be verified ("Unable to determine from source code.").
- Support programs not staged (behaviour documented from call sites only): SST862,
  SGM525, DAT506, DAT513, SST509, CHKMBL, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR.
- Template 15 is hardcoded; there is no user-selectable alternative message wording.
- The age-limit rule is applied: a student whose age (from the birth date) is below
  system option 8220 (age limit, zero when the option record is absent) bypasses the
  student's own number and uses the household number lookup instead of it.
- The business meaning of system option 0183 (it forces the SMS balance to zero when
  present) is "Unable to determine from source code."

## Considerations for Modernisation

- Allow configurable templates per message type instead of a hardcoded number.
- Provide a country-aware mobile number format check instead of the '+65' assumption.
- Consolidate the two work files (batch detail + message text) into one batch record.
- Surface the SMS balance and the reason for a zero balance on screen, rather than a
  single error message.
- Add confirmation of what SST895 does (sending channel, logging, retry) as part of any
  modernisation effort, since it is outside the staged source.

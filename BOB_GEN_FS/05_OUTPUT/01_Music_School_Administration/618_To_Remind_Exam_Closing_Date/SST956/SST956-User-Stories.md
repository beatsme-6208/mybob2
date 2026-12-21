# To Remind Exam Closing Date
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **To Remind Exam Closing Date**
module (menu S618, program SST956 / controller SST956CL). Every story is traceable
to the staged source (`SST956CL.CLP`, `SST956.RPG`, `SST956FM.DSPF`). Acceptance
criteria are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S618 -- To Remind Exam Closing Date |
| Primary Program | SST956 |
| Controller | SST956CL |
| Menu | S618 To Remind Exam Closing Date |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH') |
| Source Files | SST956CL.CLP (52L), SST956.RPG (852L), SST956FM.DSPF (199L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry, Security and Session Setup | US-001, US-002, US-003 |
| Epic 2: Choosing the Class and Exam | US-004, US-005, US-006 |
| Epic 3: Recipient Contact and Message Preview | US-007, US-008 |
| Epic 4: Selecting Students and Sending | US-009, US-010, US-011, US-012, US-013 |

## How to Access This Module

Menu S618 "To Remind Exam Closing Date" runs controller SST956CL. After the school
user authorisation check (SGM580, group 'SCH', level 1, program 'SST956') succeeds,
the user sees the entry screen with the date/time banner, the fixed SMS template
preview, and fields for class number, exam grade, exam closing date (with day of
week), and the school contact.

## Epic 1: Entry, Security and Session Setup

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send exam closing date
reminders.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, 'SCH', minimum level 1, program 'SST956').
- If the check does not return 'OK', the controller ends immediately and no screen
  is shown.
- On success, my internal user number and school number are available to the
  program.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work
files that are cleared afterwards, so that a previous or interrupted run can never
mix data into my batch.
Acceptance criteria:
- The controller creates a new work-file member (and the logical member over the
  batch list) and overrides the batch list and message text files to it before the
  program runs.
- The program deletes any leftover records in those files before the first screen.
- After the run (whether accepted or cancelled), overrides are removed and the
  members are zapped.

### US-003 | See the fixed SMS template and its wording before entering anything
As a **school administration user**, I want to see the exact message wording that
will be used, so that I know what students will receive.
Acceptance criteria:
- The module always loads SMS template number 27 (the template number is not
  user-editable).
- If template 27 does not exist, or its status is not active, an error is shown and
  nothing can be sent ("Template Message is not active, not allow to send.").
- The template preview text is displayed on the entry screen and again on the review
  screen.

## Epic 2: Choosing the Class and Exam

### US-004 | Pick a class by number or by searching
As a **school administration user**, I want to enter or search the class number, so
that I can target the correct class quickly.
Acceptance criteria:
- Cmd 02 opens the class number search (SGM602) for my school and fills the class
  field.
- The class number must not be blank ("Please enter a valid class number.").
- The class must exist; otherwise the error shows the class number in alphabetic
  form ("Class # ____ does not exist.").
- If the school of the run differs from my default school, my school access
  authority (SGM527) is checked and "You are not authorised to send sms for this
  class." appears when I am not authorised.
- Cmd 05 opens the class detail view (SGM601).
- Once a class is accepted, the course unit code and description appear on the
  review screen.

### US-005 | Choose the exam grade for the reminder
As a **school administration user**, I want to select the exam grade that the
reminder refers to, so that the message is specific.
Acceptance criteria:
- Cmd 04 opens the exam grade enquiry/search (SXM508) and fills the exam grade
  field; the grade description is displayed.
- The exam grade must not be blank ("Exam Grade must be not be blank.").
- The exam grade must be a valid grade code ("Please enter valid exam grade code.").
- The exam grade description is inserted into the assembled message.

### US-006 | Be validated on the exam closing date
As a **school administration user**, I want invalid closing date entries rejected
with a clear message, so that students are never reminded about an impossible date.
Acceptance criteria:
- The closing date is mandatory ("Closing Date must not be blank.").
- The closing date must be a valid DDMMYYYY calendar date ("Closing Date must be in
  DDMMYYYY format.") and within the allowed year range.
- The closing date must be on or after the system date ("Closing Date must be >=
  System Date.").
- The closing date must be a day that exists in the inventory calendar ("Closing
  date not found in inventory calendar."); the resolved day of week is shown next to
  the date and is included in the message.

## Epic 3: Recipient Contact and Message Preview

### US-007 | Choose the school contact that appears in the SMS
As a **school administration user**, I want the school contact (name and number)
that appears in the SMS to be correct, so that students see who the message is
from.
Acceptance criteria:
- If my school has exactly one contact of type 'S' in the school contact file, it is
  filled in automatically.
- Cmd 03 (available once a class is found) opens the school contact selection
  (SST862) to change or pick the contact.
- Both the contact phone number and the contact/store name are mandatory; missing
  values produce "Contact phone number not found. Pls check SMS school contact
  file." or "Store Name is blank, check School Contac# !".

### US-008 | See the full message that will be sent
As a **school administration user**, I want to read the complete assembled message
before accepting, so that I can verify the date, the exam grade and the sender
name.
Acceptance criteria:
- The preview combines the template text parts with the exam grade description, the
  closing date (DD/MM/YY plus day of week), the contact phone number and the
  contact name.
- The preview is shown on the entry screen once all validations pass, and again on
  the review screen.
- The screen reminds me that all sent SMS are logged and that I am responsible for
  the message contents.

## Epic 4: Selecting Students and Sending

### US-009 | See the list of class students with their mobile numbers
As a **school administration user**, I want a list of the class students with the
mobile number that will be used, so that I can judge who can actually receive the
SMS.
Acceptance criteria:
- The list is built from the class's enrolments; students whose enrolment period has
  ended (end date before today, or start date equal to end date) are excluded.
- Each row shows student number, name, enrolment start and end dates, the mobile
  number to be used, and the phone source (Student, Father, Mother or Guardian).
- A row is selectable only if a valid mobile number was found: the student's own
  number (with '+65' prefix, prefix stripped before use) or, failing that, the first
  valid household number; the number must pass the mobile validity check.
- When a student is below the household age limit (option 8220; the limit is zero
  when the option record is absent), the student's own number is not used: the
  household number is used and the row is labelled Father / Mother / Guardian.
- Rows without a valid number are shown but not selectable, and the phone column is
  blank for them.

### US-010 | Select the students to be reminded
As a **school administration user**, I want to mark exactly which students receive
the SMS, so that I can limit the batch.
Acceptance criteria:
- The selection column accepts 'X' (select) or blank only; any other character
  produces "Pls use 'X' to select student." and is cleared.
- The review screen (Cmd 03) can re-open the class detail view.
- If no student is present in the list, or none is selectable or selected, the
  message "There is no record selected for SMS to be sent." is shown and acceptance
  is not possible.

### US-011 | Have the SMS balance checked before sending
As a **school administration user**, I want the batch size checked against the
available SMS count, so that sending is not attempted when the count is
insufficient.
Acceptance criteria:
- If the number of students in the batch exceeds the available SMS count, the
  message "SMS bal qty is not sufficient for this class to send message." is shown
  and the user returns to entry.

### US-012 | Accept the batch and hand it to the SMS sender
As a **school administration user**, I want one Accept action to prepare and hand
over the whole batch, so that sending is a single controlled step.
Acceptance criteria:
- Accept (Cmd 07) on the review screen writes, for every 'X' student, a batch detail
  record (student number, name, phone used, class number, school number) and a
  per-student final message text (template with the student's name inserted, plus
  the contact name and number).
- The program returns status 'OK' to the controller.
- The controller then calls the SMS sender program (SST895) with the batch and
  cleans up the temporary files. The sender's internal behaviour is "Unable to
  determine from source code." (SST895 is not staged).

### US-013 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run with status 'NK'; no SMS is
  prepared or sent.
- Cmd 01 (Return) on the review screen goes back to the entry screen without
  sending.

## Known Gaps and Business Risks

- The SMS sender program SST895 is not staged; sending, logging and failure
  handling cannot be verified ("Unable to determine from source code.").
- Support programs not staged (behaviour documented from call sites only): SST862,
  CHKMBL, DAT512, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR.
- Template 27 is hardcoded; there is no user-selectable alternative message wording.
- The age-limit rule (181224) that routes under-age students to the parent or
  guardian number is active in the staged code (the 18124 marks are column 1-5
  change markers, not comments); it is effective only when the option 8220 record
  exists and the student's birth date is present (otherwise the limit is zero and
  only blank or invalid student numbers fall back to household numbers).
- Household walk loop termination (potential): when a student routed to the
  household walk has no valid household number, no exit from the walk loop (lines
  692-698) is visible in the staged code; the runtime outcome for that case is
  "Unable to determine from source code."
- The business meaning of system option 0183 (present: the SMS balance is the
  control-queue value at offset 103; absent: the balance is forced to zero) is
  "Unable to determine from source code."
- The school number compared against my default school for the SGM527 re-check is
  not assigned in the staged listing; the value actually compared is "Unable to
  determine from source code."

## Considerations for Modernisation

- Allow configurable templates per message type instead of a hardcoded number.
- Provide a country-aware mobile number format check instead of the '+65'
  assumption.
- Consolidate the two work files (batch detail + message text) into one batch
  record.
- Surface the SMS balance and the reason for a zero balance on screen, rather than a
  single error message.
- Add confirmation of what SST895 does (sending channel, logging, retry) as part of
  any modernisation effort, since it is outside the staged source.

# To Remind TEACHER on Trial Lesson
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **To Remind TEACHER on Trial Lesson**
module (menu S612, program SST110 / controller SST110CL). Every story is traceable to
the staged source (`SST110CL.CLP`, `SST110.RPG`, `SST110FM.DSPF`). Acceptance criteria
are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S612 -- To Remind TEACHER on Trial Lesson |
| Primary Program | SST110 |
| Controller | SST110CL |
| Menu | S612 To Remind TEACHER on Trial Lesson |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH') |
| Source Files | SST110CL.CLP (46L), SST110.RPG (677L), SST110FM.DSPF (163L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry, Security and Session Setup | US-001, US-002, US-003 |
| Epic 2: Trial Lesson Entry and Validation | US-004, US-005, US-006, US-007 |
| Epic 3: Message and Recipients | US-008, US-009, US-010 |
| Epic 4: Dispatch and Exit | US-011, US-012 |

---

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send trial-lesson reminder SMS.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program name 'SST110').
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number, access level, default school number and spell
  level are available to the program.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work file
that is cleared afterwards, so that a previous or interrupted run can never mix data
into my batch.
Acceptance criteria:
- The controller creates a new work-file member and overrides the work list file (and
  its logical) to it before the program runs.
- The program deletes any leftover records in that file before the first screen.
- After the run (whether accepted or cancelled), overrides are removed and the member
  is zapped.

### US-003 | See the fixed SMS template and its wording before entering anything
As a **school administration user**, I want to see the exact message wording that will
be used, so that I know what students will receive.
Acceptance criteria:
- The module always loads SMS template number 59 (hardcoded; there is no on-screen
  template number field).
- If template 59 does not exist, an error is shown; if it exists but is not active
  (status other than 'A'), an error is shown; in both cases nothing can be sent.
- The template preview text is displayed on the entry screen and again on the list
  screen.

### US-004 | Pick the teacher by number or by searching
As a **school administration user**, I want to enter or search the teacher number, so
that I can target the correct teacher quickly.
Acceptance criteria:
- Cmd 02 opens the teacher number search (program STC501) and fills the teacher field.
- The teacher number must exist in the teacher master; otherwise "Please enter valid
  teacher number." is shown.
- Once a valid teacher is entered, the teacher name is displayed on screen.
- The module runs against my default school (no cross-school selection is provided).

### US-005 | Be validated on the trial lesson date
As a **school administration user**, I want invalid trial lesson date entries rejected
with a clear message, so that students are never reminded about an impossible lesson
date.
Acceptance criteria:
- The trial lesson date is mandatory; blank shows "Trial Lesson Date must not be
  blank."
- The date must be a valid DDMMYYYY calendar date and within the allowed year range
  (format check by SGM525, year-range check by DAT506 which supplies its own message).
- The date must be on or after the system date.
- The date must exist in the inventory calendar; otherwise "Trial Lesson Date not found
  in inventory calendar." is shown.
- The day of week of the date is shown on screen.

### US-006 | Be validated on the trial lesson start time
As a **school administration user**, I want invalid trial lesson time entries rejected,
so that the reminder I send is feasible.
Acceptance criteria:
- The trial lesson time is mandatory; blank shows "Trial Lesson Time must not be
  blank."
- The time must be between 08:00 and 20:59 (inclusive); otherwise "Invalid Trial Lesson
  Time entered." is shown.
- If the trial lesson date is today, the time must be later than the current system
  time; otherwise the "Time must be > system time, if Trial lesson date is today."
  message is shown.
- The time must fall within the school's operating hours for that day of the week
  (operating-day valid range must cover the date; time within the start/end window);
  otherwise "Trial Lesson Time not within operation hour." is shown.

### US-007 | Choose the school contact that appears in the SMS
As a **school administration user**, I want the school contact (name and number) that
appears in the SMS to be correct, so that students see who the message is from.
Acceptance criteria:
- If my school has exactly one contact of type 'S' in the school contact file, it is
  filled in automatically on the first pass.
- Cmd 03 opens the school contact selection (program SST862) to change or pick the
  contact.
- Both the contact phone number and the contact/store name are mandatory; a missing
  phone shows "Contact phone number not found.Pls check SMS school contact file." and a
  missing name shows "Store Name is blank, check School Contac# !".

### US-008 | See the full message that will be sent
As a **school administration user**, I want to read the complete assembled message
before accepting, so that I can verify the teacher, dates, time and the sender name.
Acceptance criteria:
- The preview combines the template 59 text parts with the teacher name, the trial
  lesson date (DD/MM/YYYY with day of week), the start time (HH:MM), the school
  contact phone number and the contact name.
- The preview is shown on the entry screen once all validations pass, and again on the
  list screen.
- The screen reminds me that all sent SMS are logged and that I am responsible for the
  message contents.

### US-009 | See the list of the teacher's students with their mobile numbers
As a **school administration user**, I want a list of the teacher's students with the
mobile number that will be used, so that I can judge who can actually receive the SMS.
Acceptance criteria:
- The list is built from the teacher's student schedule rows (file STCMST), starting at
  the teacher's first row in key order; the read stops at the first row whose primary
  schedule date is after the system date, or whose secondary schedule date (when
  present) is before the system date.
- Each row shows the student number, student name and the student's phone number.
- A row is selectable only if the phone number starts with '+65' (the prefix is
  stripped before use) and the remaining number passes the mobile validity check
  (CHKMBL).
- Rows without a usable number are shown but not selectable (select flag locked to
  blank).
- If no student row is produced, an error is shown and I must re-enter (the displayed
  message text is the one stored at message number 09 in the program).

### US-010 | Select the students to be reminded
As a **school administration user**, I want to mark exactly which students receive the
SMS, so that I can limit the batch.
Acceptance criteria:
- The list screen must contain at least one row; otherwise "There is no record in the
  browse list. Please check." is shown.
- The list must contain at least one selectable row; otherwise "There is no record
  selected for SMS to be sent." is shown.
- The selection column accepts 'X' (select) or blank only; any other character produces
  the selection error and is cleared.
- If no student is marked 'X', acceptance is blocked with the same selection error.
- Cmd 01 (Return) from the list screen goes back to the entry screen without sending.

### US-011 | Accept the batch and have the SMS sent
As a **school administration user**, I want one Accept action to prepare and dispatch
the whole batch, so that sending is a single controlled step.
Acceptance criteria:
- Cmd 07 (Accept) on the list screen writes, for every 'X' student, a batch record to
  the session work file carrying the student number, student name, the phone number to
  be used, and the school number.
- A student number already present in the work file is skipped (its select flag is
  cleared); if nothing is written, the selection error is shown.
- The program then calls the SMS dispatch program MKT660 (message source '3', type
  'SCH', the school number, source type 'E' (teacher), the assembled message text, and
  a blank second text field) and ends.
- The dispatch program's internal send/logging behaviour is "Unable to determine from
  source code." (MKT660 is not staged).
- The controller then removes overrides and zaps the work-file members.

### US-012 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run with status 'NK'; no SMS is prepared
  or sent.
- Cmd 01 (Return) on the list screen sets status 'NK' and returns to the entry screen
  without sending; a later Accept resets the status to 'OK' and proceeds.

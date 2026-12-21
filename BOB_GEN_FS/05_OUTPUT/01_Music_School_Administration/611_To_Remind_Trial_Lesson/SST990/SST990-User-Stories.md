# To Remind Trial Lesson
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **To Remind Trial Lesson** module
(menu S611, program SST990 / controller SST990CL). Every story is traceable to the
staged source (`SST990CL.CLP`, `SST990.RPG`, `SST990FM.DSPF`). Acceptance criteria are
written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S611 -- To Remind Trial Lesson |
| Primary Program | SST990 |
| Controller | SST990CL |
| Menu | S611 To Remind Trial Lesson |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH') |
| Source Files | SST990CL.CLP (46L), SST990.RPG (588L), SST990FM.DSPF (190L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry, Security and Session Setup | US-001, US-002, US-003 |
| Epic 2: Composing the Reminder | US-004, US-005, US-006 |
| Epic 3: Managing Recipients | US-007, US-008, US-009, US-010 |
| Epic 4: Preview and Send | US-011, US-012, US-013 |

## How to Access This Module

- Menu: **S611** -- To Remind Trial Lesson
- Called Program: **SST990CL** (controller) -> **SST990** (main)

Menu S611 "To Remind Trial Lesson" runs controller SST990CL. After the school-user
authorisation check (SGM580, group 'SCH', level 1, program 'SST990') succeeds, the user
sees the entry screen with the date/time banner, the fixed SMS template preview, and
fields for the trial lesson date, the trial lesson start time, the school contact
phone, and the name that appears in the SMS. The module always runs for the user's
default school; there is no school selection.

## Epic 1: Entry, Security and Session Setup

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send trial-lesson reminder
SMS.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, 'SCH', minimum level 1, program 'SST990').
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number and default school number are available to the
  program.
User interface: no screen shown before authorisation succeeds.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work
file that is cleared afterwards, so that a previous or interrupted run can never mix
numbers into my batch.
Acceptance criteria:
- The controller obtains a free member name, creates members for the recipient work
  file and its logical view, and overrides both to that member before the program
  runs.
- The program deletes any leftover records in the work file before the first screen.
- After the run (whether accepted or cancelled), the overrides are removed and the
  members are zapped.

### US-003 | Have the module run for my default school without a school choice
As a **school administration user**, I want the module to use my own default school
automatically, so that I cannot send a reminder against another school.
Acceptance criteria:
- The run school is taken from the default school returned by the authorisation
  check; there is no school field on any screen.
- If that school cannot be found in the school master file, the program ends silently
  without showing a screen.
- The school contact search and the operating-hours checks all use this same school.
User interface: `(green-screen title: 'SST990-1')` entry screen -- no school entry
field present.

## Epic 2: Composing the Reminder

### US-004 | See the fixed SMS template and its wording
As a **school administration user**, I want to see the exact message wording that
will be used, so that I know what the candidates will receive.
Acceptance criteria:
- The module always loads SMS template number 37 (the number is not user-editable).
- If template 37 does not exist, or its status is not active, an error is shown and
  nothing can be sent.
- The template preview text is displayed on the entry screen and again on the list
  and handphone-entry screens.
User interface: `(green-screen title: 'SST990-1')` -- the "The following message will
be sent:" preview block.

### US-005 | Enter a valid trial lesson date and time
As a **school administration user**, I want invalid trial-lesson date/time entries
rejected with a clear message, so that candidates are never reminded about an
impossible lesson time.
Acceptance criteria:
- The trial lesson date is mandatory, a valid DDMMYYYY date within the allowed year
  range, on or after today, and a day that exists in the inventory calendar.
- The day of week for the date is shown automatically next to the date.
- The trial lesson time is mandatory, between 0000 and 2359, with minutes 00-59.
- If the date is today, the time must be later than the current time.
- The time must fall within the school's operating hours for that day.
User interface: `(green-screen title: 'SST990-1')` -- "Trial Lesson Date" and "Trial
Lesson Start Time" fields.

### US-006 | Have the school contact filled in or selected
As a **school administration user**, I want the school contact (name and number) that
appears in the SMS to be correct, so that candidates see who the message is from.
Acceptance criteria:
- If my school has exactly one contact of type 'S' in the school contact file, it is
  filled in automatically.
- Cmd 03 opens the school contact search (SST862) to change or pick the contact.
- Both the contact phone number and the contact/store name are mandatory; missing
  values produce "Contact phone number not found.Pls check SMS school contact file."
  or "Store Name is blank, check School Contac# !".
User interface: `(green-screen title: 'SST990-1')` -- "School Contact#" and "Name
Appeared in SMS" fields; "Cmd 03 = School Contact#".

## Epic 3: Managing Recipients

### US-007 | Add the mobile numbers of the trial-lesson candidates
As a **school administration user**, I want to add the mobile numbers of the
candidates who are attending the trial lesson, so that the reminder reaches the right
people.
Acceptance criteria:
- The recipient list is not derived from students; I enter each mobile number one at
  a time on the handphone entry screen.
- The handphone entry screen opens automatically when the list is empty, and can be
  re-opened any time from the list screen with Cmd 09 (Add Rec).
- Each accepted number is added to the list shown on the list screen.
User interface: `(green-screen title: 'SST990-3')` -- "Handphone" entry field;
`(green-screen title: 'SST990-2')` -- list screen with "Cmd 09 = Add Rec".

### US-008 | Have each mobile number validated
As a **school administration user**, I want each number I type to be checked as a
valid mobile number, so that the batch does not contain numbers that cannot receive
SMS.
Acceptance criteria:
- A handphone number that fails the mobile validity check is rejected with "Invalid
  mobile number entered." and stays on the entry screen.
- Only numbers that pass the check are written to the batch list.
User interface: `(green-screen title: 'SST990-3')` -- handphone field, error line
below.

### US-009 | Have the SMS count guard the batch size
As a **school administration user**, I want the batch size checked against the
available SMS count as I add numbers, so that I never build a batch that cannot be
sent.
Acceptance criteria:
- When I add a number, the planned total (numbers already listed plus the new one) is
  checked against the available count.
- If the planned total would exceed the count, the message "SMS bal qty is not
  sufficient for send message." is shown and the number is not added.
- The batch can therefore never grow past the available count.

### US-010 | Remove a number from the batch before sending
As a **school administration user**, I want to remove a number I added by mistake, so
that the batch contains only the intended recipients.
Acceptance criteria:
- On the list screen I mark a row "D" in the selection column to delete that number.
- The marked number is removed from the batch and the list is reloaded.
- Every number remaining in the list is a recipient on acceptance (there is no
  select-only-some mechanism).
User interface: `(green-screen title: 'SST990-2')` -- "Sel: D = Delete Rec".

## Epic 4: Preview and Send

### US-011 | See the full message that will be sent
As a **school administration user**, I want to read the complete assembled message
before accepting, so that I can verify the date, time and the sender name.
Acceptance criteria:
- The preview combines the template text with the trial lesson date (DD/MM/YYYY plus
  day of week), the start time (HH:MM), the contact phone number and the contact name.
- The preview is shown on the entry screen once the date/time and contact are valid,
  and again on the list and handphone-entry screens.
- The screen reminds me that all sent SMS are logged and that I am responsible for
  the message contents.
User interface: `(green-screen title: 'SST990-1')`, `'SST990-2'`, `'SST990-3'` -- the
message preview block on each.

### US-012 | Accept and send the reminder batch
As a **school administration user**, I want one Accept action to send the whole
batch, so that sending is a single controlled step.
Acceptance criteria:
- Acceptance is only possible when the recipient list is not empty; accepting an empty
  list shows "SMS bal qty is not sufficient for send message."
- Cmd 07 (Accept) on the list screen returns status 'OK' and calls the SMS sending
  program (MKT660) with the assembled message and the work file of numbers.
- The sending, logging and failure handling inside MKT660 is "Unable to determine
  from source code." (MKT660 is not staged).
- The controller then removes the overrides and zaps the work-file members.
User interface: `(green-screen title: 'SST990-2')` -- "Cmd 07 = Accept".

### US-013 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run with status 'NK'; no SMS is sent.
- Cmd 01 (Return) on the list screen goes back to the entry screen without sending.
- Cmd 01 (Return) on the handphone entry screen ends the whole run with status 'NK';
  any numbers added so far are discarded and nothing is sent.
User interface: `(green-screen title: 'SST990-1')`, `'SST990-2'`, `'SST990-3'` --
"Cmd 01 = Return".

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| SMS sender not staged | MKT660 sending, logging and failure handling cannot be verified ("Unable to determine from source code.") | US-012 |
| Support programs not staged | SST862 (contact search) and CHKMBL (mobile validity) behaviour documented from call sites only | US-006, US-008 |
| Hardcoded template | Template 37 is fixed; there is no user-selectable alternative message wording | US-004 |
| Phone truncation | The contact phone is inserted into the message truncated to 8 characters | US-011 |
| Misleading corner-case messages | The empty-list accept and the defensive empty-list checks reuse unrelated message texts (11 and 09); messages 12 and 14 are defined but unused | US-012 |
| Return ends the run | Return on the handphone entry screen discards the whole session | US-007, US-013 |

## Considerations for Modernisation

1. Allow configurable templates per message type instead of a hardcoded number.
2. Derive the recipient list automatically from a trial-lesson registration record
   where one exists, instead of manual one-by-one entry.
3. Widen the phone position in the message template so the sender number is never
   truncated.
4. Repair the error catalog to use the intended "no record selected" and "invalid
   mobile number" messages.
5. Surface the available SMS count on screen instead of a single error message.
6. Make the Return key on the handphone entry screen go back to the list (or prompt)
   instead of ending the run.
7. Confirm what MKT660 does (sending channel, logging, retry) as part of any
   modernisation effort, since it is outside the staged source.

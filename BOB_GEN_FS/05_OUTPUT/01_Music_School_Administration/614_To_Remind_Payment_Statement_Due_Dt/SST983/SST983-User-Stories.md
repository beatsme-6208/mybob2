# To Remind Payment Statement Due Dt
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **To Remind Payment Statement Due Dt**
module (menu S614, program SST983 / controller SST983CL). Every story is traceable to
the staged source (`SST983CL.CLP`, `SST983.RPG`, `SST983FM.DSPF`). Acceptance criteria
are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S614 -- To Remind Payment Statement Due Dt |
| Primary Program | SST983 |
| Controller | SST983CL |
| Menu | S614 To Remind Payment Statement Due Dt |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH') |
| Source Files | SST983CL.CLP (60L), SST983.RPG (978L), SST983FM.DSPF (160L) |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Entry, Security and Session Setup | US-001, US-002, US-003, US-004 | Authorisation, clean workspace, monthly statement gate, fixed template |
| Epic 2: Choosing the School and Contact | US-005, US-006 | School selection with authority, SMS contact resolution |
| Epic 3: Message Preview | US-007 | Full assembled message with reminded amount |
| Epic 4: Student List and Selection | US-008, US-009, US-010 | O/S student list, selection with inspection, balance check |
| Epic 5: Sending | US-011, US-012 | Accept and hand-off, safe cancellation |

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| S614 To Remind Payment Statement Due Dt | S614 | SST983CL |

Menu S614 "To Remind Payment Statement Due Dt" runs controller SST983CL. After the
school-user authorisation check (SGM580, group 'SCH', level 1, program 'SST983')
succeeds, the user sees the entry screen with the date/time banner, the fixed SMS
message preview, and fields for the school number, the school contact number, and the
name that appears in the SMS.

(green-screen title: 'SST983-1', banner text "Send SMS To Remind O/S Due Day - By Sch")

## Epic 1: Entry, Security and Session Setup

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send payment statement reminder
SMS.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, 'SCH', minimum level 1, program 'SST983').
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number, access level and school number are available to
  the program.
Business Rules Covered: BR-001.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work
files that are cleared afterwards, so that a previous or interrupted run can never mix
data into my batch.
Acceptance criteria:
- The controller creates a new work-file member and overrides the batch list, message
  text, student payment flag and logical batch list files to it before the program runs.
- The program clears the payment flag file before the first student list is built, and
  empties the batch list and message text files at final acceptance before writing the
  new batch.
- After the run (whether accepted or cancelled), overrides are removed and the four
  members are zapped.
Business Rules Covered: BR-002, BR-003.

### US-003 | Be stopped when this month's payment statement has not been generated yet
As a **school administration user**, I want the module to refuse to run before the
monthly payment statement has been generated, so that I never remind students about a
statement that does not exist yet.
Acceptance criteria:
- If the monthly statement control record for the current month is missing, the entry
  screen shows "Payment statement generation date not found." and nothing can proceed.
- If the statement generation day of the month is still in the future, the entry screen
  shows "Payment statement not generated yet.Not allow to send SMS." and nothing can
  proceed.
- Both checks re-run on every pass through the entry screen.
Business Rules Covered: BR-005.

### US-004 | See the fixed SMS template message and its wording
As a **school administration user**, I want to see the exact message wording that will
be used, so that I know what students will receive.
Acceptance criteria:
- The module always loads SMS template number 35 (the number is not user-editable; the
  template is shared with the SST979 module).
- If template 35 does not exist, the program ends without sending anything (no error
  text is displayed; the defined template error messages are not raised).
- The template preview text is displayed on the entry screen and again on the list
  screen.
Business Rules Covered: BR-004.
Notes for Business Owners: a deleted or renamed template 35 makes the module unusable
with no visible explanation -- see Known Gaps.

## Epic 2: Choosing the School and Contact

### US-005 | Pick the school by number or by searching, with authorisation enforced
As a **school administration user**, I want to enter or search the school number, so
that I can target the correct school quickly and safely.
Acceptance criteria:
- The school number must not be zero ("Please enter a valid school code.").
- The school must exist ("School code does not exist.").
- Cmd 02 opens the school number search (program SGM526) and fills the school field.
- On every school entry my school access authority (SGM527) is checked; when I am not
  authorised the message "You are not authorised to send sms for this store." appears
  and the school cannot be used.
- The school name is displayed once a valid school is entered.
Business Rules Covered: BR-006.

### US-006 | Have the school SMS contact defaulted or selected
As a **school administration user**, I want the school contact (name and number) that
appears in the SMS to be correct, so that students see who the message is from.
Acceptance criteria:
- At start-up, a type 'D' contact for the school (if any) fills the initial display.
- When I select a school for the first time, if the school has exactly one contact of
  type 'S' it is filled in automatically; otherwise I am prompted to select a contact
  (program SST862).
- Cmd 03 (enabled once a school is present) re-opens the contact selection.
- Both the contact phone number and the contact/store name are mandatory; missing
  values produce "Contact phone number not found.Pls check SMS school contact file."
  or "Store Name is blank, check School Contac# !".
Business Rules Covered: BR-007.

## Epic 3: Message Preview

### US-007 | See the full message that will be sent, including the reminded amount
As a **school administration user**, I want to read the complete assembled message
before accepting, so that I can verify the reminded amount and the sender name.
Acceptance criteria:
- The preview combines the template 35 text parts with the next month's activity amount
  (GST applied at the rate in force on the first day of the next month) and the contact
  name/number.
- The preview is shown on the entry screen and again on the list screen.
- The screen reminds me that all sent SMS are logged and that I am responsible for the
  message contents.
Business Rules Covered: BR-008, BR-009.

## Epic 4: Student List and Selection

### US-008 | See the list of students who still have O/S with their mobile numbers
As a **school administration user**, I want a list of the school's students who are on
the payment statement and still have outstanding payment, with the mobile number that
will be used, so that I can judge who can actually receive the SMS.
Acceptance criteria:
- The list is built from the school payment statement detail rows: only rows with a
  non-blank payment-by field, a blank account field, and a statement type other than
  ADV, COV or DEP are considered.
- A student is included only if they still have O/S: they have a student invoice
  record, or a currently running class (started on/before today, ending on/after
  today) with an open end date and a paid-up month on/before the system month, or a
  currently running class with a closed (dated) end date whose paid-up month is
  before the class end month and on/before the system month, or a class starting
  on/after today with a paid-up month on/before the system month.
- Each row shows student number, name, the mobile number to be used, and the phone
  source (Student, Father, Mother or Guardian).
- A row is selectable only if a valid mobile number was found: the student's own number
  (with '+65' prefix, prefix stripped before use) or, failing that (or when the
  student's age, calculated from the birth date, is below the age limit in system
  option 8220), the first valid household number; the number must pass the mobile
  validity check.
- Rows without a valid number are shown but not selectable.
Business Rules Covered: BR-010, BR-011, BR-012.

### US-009 | Select students and inspect a student's class or O/S before selecting
As a **school administration user**, I want to mark exactly which students receive the
SMS, and to check a student's class or O/S details while doing so, so that I can limit
the batch confidently.
Acceptance criteria:
- The selection column accepts 'X' (select), 'S' (view the student's class via program
  SST604, which also selects the row), 'O' (view the student's O/S via program SPM938,
  which also selects the row), or blank (clear selection); any other character produces
  "Pls use 'X' to select student." and is cleared.
- If the list is empty, the message "There is no record selected for SMS to be sent."
  is shown; if the subfile shows no records, "There is no record in the browse list.
  Please check." is shown.
- Before acceptance, at least one student row must be marked 'X'.
Business Rules Covered: BR-014.

### US-010 | Have the SMS balance checked before sending
As a **school administration user**, I want the batch size checked against the
available SMS count, so that sending is not attempted when the count is insufficient.
Acceptance criteria:
- If a specific system option record (0183) exists, the available count is treated as
  zero and all sends are blocked.
- Otherwise the available count equals the value held in the menu control record.
- If the built list exceeds the available count, the message "SMS bal qty is not
  sufficient for this school to send message." is shown and the user returns to entry.
Business Rules Covered: BR-013.

## Epic 5: Sending

### US-011 | Accept the batch and hand it to the SMS sender
As a **school administration user**, I want one Accept action to prepare and hand over
the whole batch, so that sending is a single controlled step.
Acceptance criteria:
- Cmd 07 (Accept) on the list screen empties the batch list and message text files,
  then writes, for every 'X' student, a batch detail record (student number, name,
  phone used, school number) and a per-student final message text (template with the
  student name, the amount, and the contact details).
- The program returns status 'OK' together with the selected school number.
- The controller then calls the SMS sender program (SST895) with the message header
  (source 'by other/school', type 'from school', reference 'student'), the school
  number and the two message text fields, and cleans up the temporary files. The
  sender's internal behaviour is "Unable to determine from source code." (SST895 is not
  staged).
Business Rules Covered: BR-015, BR-016.

### US-012 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run without 'OK' status; no SMS is
  prepared or sent and the controller skips the sender call.
- Cmd 01 (Return) on the list screen goes back to the entry screen without sending.
Business Rules Covered: BR-017.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| SMS sender not verifiable | The SMS sender program SST895 is not staged; sending, logging and failure handling cannot be verified ("Unable to determine from source code.") | US-011 |
| Silent template failure | Template 35 is hardcoded and shared with SST979; if it is missing the module ends with no error message, and editing it changes both modules' wording | US-004 |
| Monthly statement gate | The gate depends on a control record for program 'SPM649' created by the payment statement generation process, which is outside the staged source | US-003 |
| O/S rule change (31/12/2024) | A closed-end class counts as O/S only while its paid-up month is before the class end month and on/before the system month; "paid-up month" semantics are not documented | US-008 |
| Support programs not staged | SST862, SPM938, CHKMBL, SGM526 and the member utilities (MBRGET/ADDMBR/ADDLFMBR/ZAPMBR) are stubs or absent; behaviour is documented from call sites only | US-005, US-006, US-008, US-009 |
| SMS balance derivation | The business meaning of system option 0183 (it forces the balance to zero when present) is "Unable to determine from source code." | US-010 |

## Considerations for Modernisation

1. Allow configurable templates per message type instead of a hardcoded number shared
   with another module, and raise the already-defined template error messages.
2. Show the statement generation date, the reminded month and the reminded amount on
   screen instead of relying on error messages.
3. Provide a country-aware mobile number format check instead of the '+65' assumption.
4. Consolidate the two work files (batch detail + message text) into one batch record.
5. Surface the SMS balance and the reason for a zero balance on screen.
6. Document or retire the "paid-up month" field used by the O/S inclusion rule.
7. Add confirmation of what SST895 does (sending channel, logging, retry) as part of
   any modernisation effort, since it is outside the staged source.

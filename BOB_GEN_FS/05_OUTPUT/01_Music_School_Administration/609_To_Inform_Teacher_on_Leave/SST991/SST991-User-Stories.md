# To Inform Teacher on Leave
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document contains the user stories for the To Inform Teacher on Leave module
(SST991, menu S609). It describes what the user can do, in plain business language, with
testable acceptance criteria traced to the staged source code
(`01_SOURCE_FILE\SST991CL_To_Inform_Teacher_on_Leave`). Statements marked "Unable to
determine from source code" indicate areas the source cannot prove.

The module composes and submits an SMS to the students/parents/guardians of a class whose
teacher is on leave, informing them of the class cancel date/time, the resume date/time,
and the leave type.

---

## Metadata

| Item | Value |
|---|---|
| Module | To Inform Teacher on Leave (S609) |
| Primary Program | SST991 |
| Controller | SST991CL |
| Menu | To Inform Teacher on Leave (S609) |
| Screen File | SST991FM (SCRN1, SCRN2, SCRN3, SCRN4) |
| Access Level | School User ('SCH'), minimum access level 1, program 'SST991'; per-school check via SGM527 |
| Source Files | SST991CL.CLP, SST991.RPG, SST991FM.DSPF |

---

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Secure access | US-001 |
| Epic 2: Set up the class and the leave | US-002, US-003, US-004, US-005 |
| Epic 3: Plan the cancel and the resume | US-006, US-007 |
| Epic 4: Choose recipients and review the message | US-008, US-009, US-010 |
| Epic 5: Accept and dispatch | US-011 |

---

## How to Access This Module

1. Log in to the IBM i system with a valid user profile.
2. From the menu, select S609 "To Inform Teacher on Leave".
3. The controller runs the school user authority check (SGM580, group 'SCH', level 1,
   program 'SST991'). If it fails, nothing is shown and the run ends.
4. If authorised, screen 1 ("Send SMS To Inform Teacher On Leave") opens with SMS
   template 38 already loaded for display.

---

## Epic 1: Secure access

### US-001 | Secure access via school user authority

**As a** system administrator,
**I want** only registered school users with sufficient access level to open this module,
**So that** SMS to students' households can be sent only by authorised staff.

**Acceptance criteria:**

- Given a signed-in user whose IBM i profile resolves to a school user, when the module
  is selected, then the program runs and screen 1 opens.
- Given a user whose school user access level is below level 1 (or below the program
  access level for 'SST991' where set), when the module is selected, then the program
  ends silently without opening any screen.
- Given an unresolvable IBM i profile (no user preference record), when the module is
  selected, then the program ends without processing.
- The school user ID returned by the authority check is used for the per-school
  authority check later in the run.

**Priority:** P0 -- Must Have | **Confidence:** High

---

## Epic 2: Set up the class and the leave

### US-002 | Identify and validate the class

**As a** school administration user,
**I want** to enter or search the class number and have the system validate it,
**So that** the SMS can target the right class only when it is real and active.

**Acceptance criteria:**

- When I leave the class number blank or zero, then I see "Please enter a valid class
  number." and no further processing happens.
- When the class number does not exist in the class master, then I see "Class # ... does
  not exist !" with the number shown.
- When the class is not active, then I see "Class is not active, not allow to send
  message."
- When the class belongs to a school for which I hold no school access authority, then I
  see "You are not authorised to send sms for this class." (in the staged source this
  check is effectively applied to every class entered, because the default-school
  parameter arrives as zero).
- I can press Cmd02 to open the class number search (program SGM602) and the chosen
  class fills the Class # field; searching to a blank/zero result leaves the field
  unchanged.
- Cmd05 opens the class detail popup (program SGM601) for the entered class.

**Priority:** P0 -- Must Have | **Confidence:** High (SGM602/SGM601 staged; internal
search behaviour Unable to determine from source code beyond the interface)

### US-003 | View class details

**As a** school administration user,
**I want** to see the class details (school, course unit, actual dates, day, times,
teacher) without leaving the module,
**So that** I confirm I am informing the right class before sending.

**Acceptance criteria:**

- Screen 2 shows class number, school name, course unit number and description, actual
  commence date, actual end date, scheduled day, scheduled start/end times, and teacher
  number and name.
- Cmd03 on screen 2 re-opens the class detail popup for the current class.
- The teacher name shown is the one that will appear in the SMS.

**Priority:** P1 -- Should Have | **Confidence:** High

### US-004 | Select the teacher leave type

**As a** school administration user,
**I want** to select the teacher leave type for this absence,
**So that** the students are told the reason in standard terms.

**Acceptance criteria:**

- When I leave the leave type blank, then I see "Leave type must be entered."
- When I enter a type code that does not exist, then I see "Leave type is not valid."
- When the type exists but is not active, then I see "Leave type is not active."
- The leave type description displays beside the field and is included in the SMS text.
- Cmd04 opens the leave type search (program STC841); the source initializes the search
  with value '88'.

**Priority:** P0 -- Must Have | **Confidence:** High for validation; STC841 search
behaviour Unable to determine from source code (not staged)

### US-005 | Receive automatic defaults from the class schedule

**As a** school administration user,
**I want** the cancel and resume date/time fields to pre-fill from the class schedule,
**So that** I only correct them when the actual arrangement differs.

**Acceptance criteria:**

- When I enter a class and a cancel date covered by a class schedule period, then the
  scheduled day, start time, end time, and teacher are displayed.
- When I change to a different class number, then the cancel time defaults to the
  scheduled start time and the cancel date defaults to the next occurrence of the class
  day of week on or after today.
- When the resume date is still zero after defaults, then it is set to the next scheduled
  occurrence after the cancel date and the resume time to the scheduled start time.
- When no schedule period covers the entered date, then the teacher is still shown (from
  the schedule logical view) and no date/time defaults are forced.

**Priority:** P1 -- Should Have | **Confidence:** High

---

## Epic 3: Plan the cancel and the resume

### US-006 | Plan the cancel date and time with full validation

**As a** school administration user,
**I want** the system to reject an invalid class cancel date or time,
**So that** students are never told about a cancellation that is impossible or already
past.

**Acceptance criteria:**

- Blank cancel date: "Cancel Date must not be blank !".
- Not DDMMYYYY: "Cancel Date must be in DDMMYYYY format."; outside the allowed year
  range: the year-range program's message.
- Cancel date before the system date: "Class Cancel Date must be >= System Date."
- Cancel date outside the class actual start/end dates: "Class Cancel Date must be
  between actual start and actual end Date."
- Cancel date not present in the inventory calendar: "Class cancel date not found in
  inventory calendar."
- Cancel time blank, outside 0000-2359, or with minutes above 59: "Invalid replacement
  time entered."
- Cancel date equals today with a time not after the system time: "Time must be > system
  time, if is replacement date is today." (Note: in the staged source the system time is
  only computed later in the accept step, so this comparison effectively uses zero at
  entry -- see Known Gaps.)
- Cancel time outside the school's operating hours for that day: "Replacement lesson time
  not within operation hour."
- Cancel day/time different from the class master schedule day/time: "Cancel day/time <>
  Class master schedule day/Time." shown once; the user may continue once acknowledged
  (a prompt, not a hard block).

**Priority:** P0 -- Must Have | **Confidence:** High (same-day time caveat noted)

### US-007 | Plan the resume date and time after the cancel

**As a** school administration user,
**I want** the system to validate the class resume date and time,
**So that** the announcement tells students a real future resumption.

**Acceptance criteria:**

- Blank resume date: "Class Resume Date must not be blank !"; format and year-range
  errors 22 and the year-range message apply as for the cancel date.
- Resume date before the system date: "Class Resume Date must be >= System Date."
- Resume date earlier than or equal to the cancel date: "Resume Date cannot be
  earlier/same as Cancel Date, please check."
- Resume date outside the class actual start/end dates: "Class Resume Date must be
  between actual start and actual end Date."
- Resume date not in the inventory calendar: "Class Resume date not found in inventory
  calendar."
- Resume time blank or outside 0000-2359/minutes above 59: "Class Resume Time must not
  be blank !" / "Invalid Class Resume time entered."
- Resume date equals today with a time not after the system time: "Time must be > system
  time, if is Class Resume date is today."
- Resume time outside operating hours for that day: "Class Resume lesson time not within
  operation hour."
- Resume day/time different from the schedule: "Class Resume day/time <> Class master
  schedule day/Time." shown once, acknowledgeable.

**Priority:** P0 -- Must Have | **Confidence:** High (same-day time caveat noted)

---

## Epic 4: Choose recipients and review the message

### US-008 | Choose the school SMS contact

**As a** school administration user,
**I want** the school SMS contact number and the name that will appear in the SMS to be
filled or searched,
**So that** the message is signed correctly and verifiably.

**Acceptance criteria:**

- When the school has exactly one SMS contact (type 'S' in the school contact file), then
  the contact number and name are filled in automatically on first validation.
- Cmd03 opens the school SMS contact search (program SST862); the returned number and
  name fill the School Contact# and Name Appeared in SMS fields.
- If no contact number is available: "Contact phone number not found.Pls check SMS school
  contact file."
- If a number exists but the name is blank: "Store Name is blank, check School Contac# !"
- The contact name and phone are embedded in the outgoing SMS.

**Priority:** P0 -- Must Have | **Confidence:** High for logic; SST862 search behaviour
Unable to determine from source code (not staged)

### US-009 | Review the assembled SMS message

**As a** school administration user,
**I want** to see the full SMS text before accepting,
**So that** I am responsible for accurate content (all SMS are logged).

**Acceptance criteria:**

- The screen shows the assembled message built from template 38 with the teacher name,
  leave type description, cancel date (DD/MM/YYYY + day) and time (HH:MM), and resume
  date (DD/MM/YYYY + day) and time filled in.
- The contact name and phone appear in the closing part of the message.
- The screen notice states that all SMS sent will be logged and the user is responsible
  for the message contents.
- If template 38 is missing or not active, the send is blocked (error 01 / 14).

**Priority:** P0 -- Must Have | **Confidence:** High

### US-010 | Select students with resolvable mobile numbers

**As a** school administration user,
**I want** a list of the class's current students with each one's best valid mobile
number,
**So that** the SMS reaches each household.

**Acceptance criteria:**

- The list shows only current enrolments: enrolments with no period, finished before
  today, or starting after the cancel date are excluded.
- Each row shows student number, name, enrolment start and end dates, the resolved mobile
  number, and the contact type (Student, or Father/Mother/Guardian when a household
  number is used).
- A student with a valid own mobile number (leading '+65' stripped and validated by the
  mobile check) is selectable ('X').
- A student whose own number is missing or unusable falls back to the first valid
  household history number; the label reflects the household member type (F/M/G).
- A student whose computed age is below the household age limit (option 8220) is routed
  to the household number path even if the own number would otherwise be usable
  (BR-018).
- A student with no usable number anywhere is not selectable.
- Only 'X' or blank is accepted in the Sel column; anything else shows "Pls use 'X' to
  select student."
- If the list is empty: "There is no record in the browse list. Please check."
- If the number of selectable students exceeds the SMS balance: "SMS bal qty is not
  sufficient for this class to send message."
- If no student can be selected: "There is no record selected for SMS to be sent."

**Priority:** P0 -- Must Have | **Confidence:** High (mobile check rules Unable to
determine from source code -- CHKMBL not staged)

---

## Epic 5: Accept and dispatch

### US-011 | Accept, write the SMS batch, and dispatch via the controller

**As a** school administration user,
**I want** to accept the selection and have the batch prepared for sending,
**So that** the SMS goes out through the standard, logged channel.

**Acceptance criteria:**

- Cmd07 on screen 2 with at least one 'X' row writes, for each selected student: a
  recipient detail record (student number and name, recipient phone, class number,
  school, teacher name, scheduled start/end times) and a personalized text record
  (student's name inserted into the message, text split into two parts), into the
  run's work files.
- The program returns success ('OK') together with the school number and the two message
  text parts to the controller.
- The controller then calls the SMS sending program SST895 with the message variables
  and the work files in effect. (What SST895 does with the batch -- sending, logging,
  retries -- is Unable to determine from source code; SST895 is not staged.)
- On any exit (success or Cmd01 cancel), the controller removes the file overrides and
  deletes the run's work-file members, so no recipient data persists between runs.
- Cmd01 on screen 2 returns to screen 1 (the student list is rebuilt); Cmd01 on screen 1
  cancels the run and nothing is sent.
- If zero selected rows remain at accept, "There is no record selected for SMS to be
  sent." is shown and nothing is written.

**Priority:** P0 -- Must Have | **Confidence:** Medium (dispatch behaviour depends on
non-staged SST895)

---

## Known Gaps and Business Risks

| # | Gap / Risk | Impact |
|---|---|---|
| 1 | SST895 (SMS send/dispatch), SST862 (contact search), STC841 (leave type search), CHKMBL (mobile validation), DAT513 (calendar helper) are not staged. | Their internal behaviour cannot be documented; only the calling interface is proven. |
| 2 | The "time after system time when date is today" checks compare against a field computed only at the accept step, so at entry the comparison effectively uses zero. | Past times today may not be rejected at entry. |
| 3 | The age-based parent/guardian routing (18/12/2024 change) is active in code, but its threshold is the live value of option 8220, which is not fixed in source. | With a zero or absent option the rule never fires; rebuild tests must cover the configured and unconfigured cases, and the no-birth-date case (age-routed whenever the limit is positive). |
| 4 | The default-school parameter arrives as zero (SGM580 does not populate it), so the cross-school authority branch always executes and the class search receives a zero school. | The documented "if different school" intent is never observed as written. |
| 5 | Work file physical definitions (WRKLBL/WRKFIL) are not staged; layouts are inferred from program usage. | Recipient data layout cannot be fully verified. |

---

## Considerations for Modernisation

1. Move SMS dispatch from the CLP work-file hand-off to a managed, logged outbox with
   retry and status visible to the user.
2. Compute the current time at entry so same-day time checks work as intended.
3. Keep the age-based parent/guardian routing (BR-018) explicit and tested: the
   threshold is live option 8220 data, and a student with no birth date is age-routed
   whenever the limit is positive.
4. Make the SMS template configurable (per school / per leave type) and versioned.
5. Centralize phone normalization and validation with explicit, tested rules, and keep
   the contact type (Student/Father/Mother/Guardian) as a first-class attribute in the
   send log.
6. Provide an end-of-run summary (X of Y recipients sent, Z skipped and why) -- currently
   the user has no confirmation screen after accept.

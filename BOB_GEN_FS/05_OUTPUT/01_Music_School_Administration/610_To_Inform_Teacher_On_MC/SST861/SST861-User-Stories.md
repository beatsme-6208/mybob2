# To Inform Teacher On MC
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document lists the user stories for the To Inform Teacher On MC module
(SST861). Each story is written in business language ("As a / I want to / So that")
with acceptance criteria that are testable and traceable to the staged source code.
Roles are described in plain business terms.

The module informs, by SMS, the students (or their household contacts) of a class
that a lesson has been cancelled and when the class resumes. The message wording
comes from a fixed SMS template (template number 2); the program fills in the
teacher name, the cancel date/day/time, the resume date/time, the school contact
name, and the contact phone.

---

## Metadata

| Item | Value |
|---|---|
| Module | S610 -- To Inform Teacher On MC |
| Primary Program | SST861 |
| Controller | SST861CL |
| Menu | Music School Administration menu, option "To Inform Teacher On MC" |
| Access Level | School user, access level at least 1 (SGM580, program type 'SCH', program name 'SST861') |
| Screen File | SST861FM (record formats SCRN1, SCRN2, SCRN3, SCRN4) |
| Source Files | 01_SOURCE_FILE\SST861CL_To_Inform_Teacher_On_MC\SST861.RPG, SST861CL.CLP, SST861FM.DSPF |

---

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Security | US-001 |
| Epic 2: Set Up the Cancellation Message | US-002, US-003, US-004, US-005, US-006 |
| Epic 3: Choose the Recipients | US-007, US-008 |
| Epic 4: Send and Exit | US-009, US-010 |

---

## How to Access This Module

1. Log in to the IBM i system with a valid user profile.
2. Open the Music School Administration menu.
3. Select "To Inform Teacher On MC".
4. If the school user check (SGM580, minimum access level 1) fails, nothing is
   shown and the program ends. Otherwise the entry screen opens with the message
   template pre-loaded.

---

## Epic 1: Access and Security

### US-001 | Secure access to the teacher-MC SMS module

**As a** school administration user with an authorised school account,
**I want to** open the To Inform Teacher On MC module only when my account is a
registered school user with at least the minimum access level,
**so that** only authorised staff can compose and send class-cancellation SMS to
students.

**Acceptance Criteria:**
- The controller retrieves my IBM i user id and calls the school user authority
  check (SGM580) with program type 'SCH', minimum access level 1, and program name
  'SST861' before any screen appears. (Source: SST861CL.CLP lines 25-29)
- If the check does not return 'OK', the program ends without displaying any screen
  or error message. (Source: SST861CL.CLP lines 28-29, 50)
- My school user number and default school number are passed to the screen program
  and drive the default contact resolution and the per-school authority check.
  (Source: SST861CL.CLP lines 39-40)
- If I select a class belonging to a school other than my default school, my
  authority for that school is checked (SGM527); if I am not authorised, the error
  "You are not authorised to send sms for this class." is shown and no message can
  proceed. (Source: SST861.RPG lines 280-293)

---

## Epic 2: Set Up the Cancellation Message

### US-002 | Pick the class and see its schedule-based defaults

**As a** school administration user,
**I want to** enter the class that was cancelled and immediately see the class's
meeting day, lesson times, teacher, and pre-filled cancel and resume date/time,
**so that** I do not have to type the routine details for a normal cancellation.

**Acceptance Criteria:**
- Cmd02 (Search Class #) resolves the class reference through the class search
  program (SGM602) into a class number. (Source: SST861.RPG lines 245-252)
- The class must exist and be active; otherwise "Please enter a valid class
  number.", "Class # does not exist !", or "Class is not active, not allow to send
  message." is shown. (Source: lines 254-279)
- The class schedule row whose period covers the cancel date is used: the cancel
  date defaults to the next occurrence of the class meeting day on or after today
  and the cancel time defaults to the class start time. (Source: lines 300-343,
  1139-1172)
- The resume date defaults to the following occurrence of the class meeting day and
  the resume time to the class start time, but only if I have not already entered a
  resume date. (Source: lines 327-343, 1176-1225; change note 27/01/2011)
- The screen displays the class meeting day, start/end times, teacher number and
  name, and (on the selection screen) the school name, course unit, and the class
  actual start/end dates. (Source: lines 327-362, 775-799; SST861FM.DSPF SCRN2)
- Cmd05 (View Class Detail) opens the class detail popup (SGM601) without losing my
  entry. (Source: lines 377-380)

---

### US-003 | State the class cancel date and time

**As a** school administration user,
**I want to** confirm or change the date and time the class is cancelled,
**so that** the students are told exactly when the missed lesson occurs.

**Acceptance Criteria:**
- The cancel date must be entered, must be a valid calendar date within the allowed
  year range, must be on or after today, and must fall between the class actual
  start and actual end dates; otherwise the matching error is shown (messages 05,
  06, 07, 11). (Source: lines 383-430)
- The cancel date must exist in the school calendar so its weekday can be shown
  ("Class cancel date not found in inventory calendar." otherwise). (Source: lines
  432-468)
- The cancel time must be between 0000 and 2359 with minutes at most 59, must be
  later than the current time if the cancel date is today, and must fall within the
  school's operation hours for that weekday; otherwise the matching error is shown
  (messages 17, 16, 18). (Source: lines 470-504)
- If the cancel day/time differs from the class schedule day/time, I am prompted
  once with "Cancel day/time <> Class master schedule day/Time." and pressing
  Accept again confirms it for the session. (Source: lines 507-515)

---

### US-004 | State the class resume date and time

**As a** school administration user,
**I want to** confirm or change the date and time the class resumes,
**so that** the students know when to expect the lesson again.

**Acceptance Criteria:**
- The resume date must be entered, valid, within the allowed year range, on or
  after today, strictly after the cancel date ("Resume Date cannot be
  earlier/same as Cancel Date, please check !"), between the class actual start and
  actual end dates, and present in the school calendar; otherwise the matching
  error is shown (messages 21, 22, 23, 31, 24, 25). (Source: lines 519-613)
- The resume time must be between 0000 and 2359 with minutes at most 59, later
  than the current time if the resume date is today, and within the school's
  operation hours for its weekday; otherwise the matching error is shown (messages
  26, 27, 28, 29). (Source: lines 615-650)
- If the resume time differs from the class schedule time, I am prompted once with
  "Class Resume day/time <> Class master schedule day/Time." and pressing Accept
  again confirms it. (Source: lines 653-661)

---

### US-005 | Resolve the school SMS contact (name and phone shown in the message)

**As a** school administration user,
**I want to** have the school SMS contact (the name that appears in the SMS and the
contact phone given to students) resolved automatically when there is only one,
and selectable through the contact selection program otherwise,
**so that** the message carries the right sender identity.

**Acceptance Criteria:**
- If the school has exactly one SMS contact record of type 'S', its phone and name
  are used automatically on the first pass. (Source: lines 1043-1062)
- Cmd03 (School Contact#) opens the contact selection program (SST862) and returns
  a phone and an 8-character name. (Source: lines 365-374)
- If the phone or the name is still blank after resolution, the selection program
  is invoked again; if the phone remains blank, "Contact phone number not found.
  Pls check SMS school contact file." is shown; if the name remains blank, "Store
  Name is blank, check School Contac# !" is shown. (Source: lines 664-691)

---

### US-006 | Review the message preview assembled from the fixed template

**As a** school administration user,
**I want to** see the exact message that will be sent, assembled from the fixed SMS
template with my entered details filled in,
**so that** I can verify the content before it is sent (I am responsible for the
message contents, per the screen notice).

**Acceptance Criteria:**
- The module uses SMS template number 2 (hardcoded); the template must exist and be
  active (status 'A'), otherwise the pass is aborted ("Template Message is not
  active, not allow to send." when inactive). (Source: lines 203-215, 229-242,
  695-707)
- The preview shows the assembled message: template fragment 1 with the teacher
  name, template fragment 3 with the teacher name, and template fragment 2 with the
  cancel date (DD/MM/YY) and weekday, cancel time (HH:MM), resume date and time,
  the school contact name, and the school contact phone substituted in. (Source:
  lines 701-753)
- The screen shows the notice that all SMS sent will be logged and that I am
  responsible for the message contents sent. (Source: SST861FM.DSPF lines 40-44)

---

## Epic 3: Choose the Recipients

### US-007 | Review the student list with resolved mobile phones

**As a** school administration user,
**I want to** see the students of the class who are enrolled at the cancel date,
each with the mobile phone that will receive the SMS and the source of that phone,
**so that** I know who will actually be contacted.

**Acceptance Criteria:**
- The list is built from the class's student registration records; a registration is
  included only if it has not ended before today and the student's start date is on
  or before the cancel date (students starting after the cancel date are skipped).
  (Source: lines 924-935; change note 25/08/2015)
- Each row shows the Sel mark, student number, student name, enrolment start date,
  enrolment end date, resolved mobile phone, and phone source. (Source:
  SST861FM.DSPF SCRN3)
- A student's own phone is used only if it is stored with the Singapore country
  code prefix "+65" and the number passes mobile validation; the prefix is stripped
  in the stored value. (Source: lines 976-1003)
- A student whose age is below the household age limit (option record 8220; the
  age comes from SST509 on the birthdate) is routed directly to the household
  phone, skipping the own-phone check. (Source: lines 957-971, active code; change
  note 13/12/2024)
- When the student's own phone is missing or invalid (or the age test above
  applies), the first valid household contact phone (father, mother, or guardian)
  is used, and the row shows the relationship as the phone source. (Source: lines
  1011-1031, 1243-1301; change note 24/11/2022)
- Students with no resolvable phone are listed but cannot be selected. (Source:
  lines 972-974, 987-990, 1023-1026)

---

### US-008 | Select the students to be informed

**As a** school administration user,
**I want to** mark the students who should receive the SMS with the "X" mark and
change the pre-selection,
**so that** I control exactly who is contacted.

**Acceptance Criteria:**
- Selectable students are pre-marked "X"; I can clear or add marks. (Source: lines
  999-1001, DSPF SCRN3 CHECK(ER) on Sel)
- On the selection screen, any Sel mark other than blank or "X" raises "Pls use 'X'
  to select student." (Source: lines 834-847)
- If the list is empty, "There is no record in the browse list. Please check." is
  shown; if no student is marked, "There is no record selected for SMS to be sent."
  is shown. (Source: lines 821-829, 854-857)
- The number of selectable students must not exceed the SMS balance quantity (from
  option record 0183); otherwise "SMS bal qty is not sufficient for this class to
  send message." is shown. (Source: lines 159-161, 760-764)
- Cmd01 returns to the entry screen without sending; Cmd03 opens the class detail
  popup. (Source: lines 810, 814-818)

---

## Epic 4: Send and Exit

### US-009 | Accept and hand the message to the SMS sending chain

**As a** school administration user,
**I want to** press Cmd07 (Accept) to hand the selected students and the assembled
message to the SMS sending program,
**so that** the students are informed of the cancellation and the resume time.

**Acceptance Criteria:**
- On Accept, one row per selected student is written to the selection work file
  (student number, name, phone, class, school, teacher name, lesson start and end
  times) and the assembled message (plus the raw template text in the second text
  field) is written to the message work file. (Source: lines 869-904)
- The screen program returns success code 'OK' with the school number, and the CL
  controller then calls the SMS sending program (SST895) with the message header
  fields (source '1 ', type 'SCH', source type 'C') and the school. (Source: lines
  149-153, 778, 904; SST861CL.CLP lines 41-43)
- The per-session work-file members are released and deleted after the send call,
  whether or not sending was performed. (Source: SST861CL.CLP lines 45-48)
- The actual gateway transmission and logging behaviour is performed by SST895;
  its source is not staged, so the detailed send/logging steps are unable to
  determine from source code.

---

### US-010 | Return without sending

**As a** school administration user,
**I want to** press Cmd01 (Return) at any stage to abort,
**so that** I can cancel the operation without contacting any student.

**Acceptance Criteria:**
- Cmd01 on the entry screen returns a non-OK code; the controller skips the SMS
  sending program and goes straight to work-file cleanup. (Source: lines 223-226;
  SST861CL.CLP line 41)
- Cmd01 on the selection screen returns to the entry screen without writing any
  work-file rows. (Source: line 810)

---

## Known Gaps and Business Risks

- The SMS sending program (SST895), the contact selection program (SST862), and the
  mobile validator (CHKMBL) are not staged; their internal behaviour (send
  mechanics, logging, accepted phone formats) is unable to determine from source
  code.
- The raw template text is written to the second message text field for each
  student; the effect on the sent message is unable to determine from source code.
- The household age limit option is read and used in recipient routing: per
  change 131224, a student whose age is below the limit (option record 8220) is
  routed directly to the household phone. The commented-out code is the old
  *STHHD household chain (lines 1015-1017), replaced by the SSTHHYL1 read; the
  *STHHD file spec (line 40) is also commented out, so the file is not opened.
- Whether the SMS balance is decremented after a successful send is unable to
  determine from source code (would be in the sending chain).

---

## Considerations for Modernisation

- Make the SMS template configurable per message type instead of hardcoding
  template number 2, and add a proper "template missing" error.
- Expose the recipient-eligibility rules (enrolment covers cancel date, future
  start dates skipped, phone format rules, household fallback) as documented,
  testable policy settings.
- Provide a confirmation/audit screen listing who received the SMS and when, since
  the current logging happens in a separate program whose source is not available
  here.
- Replace the work-file hand-off to the sending program with an explicit,
  documented interface so the send contract (payload fields, second text field)
  can be verified.
- Offer dry-run / preview of the per-recipient message list before sending, and a
  cancellation window if a send is in progress.

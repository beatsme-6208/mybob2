# To Inform Urgent Matters By Sch
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the To Inform Urgent Matters
By Sch module (SST571CL/SST571) from the perspective of the people who use it. Stories are
written in plain business language, grouped by theme, so that business stakeholders, product
owners, and testers can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

The distinguishing feature of this module: the message period must be the present or the
future (the Date From must be on/after the system date -- no backdating), and the phone
used for each student is decided by the household age limit (own handphone for adults,
household contact phone for younger students).

---

## Metadata

| Field | Value |
|---|---|
| Module | To Inform Urgent Matters By Sch |
| S No | S600 |
| Primary Program | SST571 |
| Controller | SST571CL |
| Menu | Music School Administration -- Student/SMS (option number not confirmed from source) |
| Business Area | Music School Administration -- Student / SMS |
| Primary Users | School administration users (registered School Users, access level 1 or higher) |
| Access Level | SGM580 gate: program type 'SCH', minimum level 1, program name 'SST571' |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST571CL.CLP, SST571.RPG, SST571FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authentication gate for the module |
| Epic 2: Composing the Message and Setup | US-002, US-003, US-004 | Template-based text (single field), school/contact setup, future-only date period |
| Epic 3: Selecting Recipients | US-005, US-006 | Reviewing enrolled students and accepting the selection |
| Epic 4: Dispatch and Exit | US-007 | Controller send hand-off and clean return |

---

## How to Access This Module

This module is accessed from the Music School Administration menu. Access requires a
registered School User account (SGM580 check, program type 'SCH', minimum access level 1,
program name 'SST571').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Student/SMS | (option number not confirmed from source) | SST571CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the Urgent-Matters SMS

**As a** system operator,
**I want to** the module to verify that only registered School Users with at least access
level 1 can open this screen,
**so that** only authorised school staff can initiate urgent-matters SMS to students.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a user profile without a registered School User account, or with an access level
  below 1, then selecting the menu option ends the program silently (no error screen,
  return to the menu).
- Given a registered School User with access level 1 or higher, then the controller
  prepares the four per-session work-file members (send log, send-log logical, message
  file, weekday audit) and the message text screen (SCRN0) opens.
- Given any user reaches the screen, then the screen shows the notice that all SMS sent
  will be logged and the user is responsible for the message contents.

**Business Rules Covered:** BR-001, BR-002

#### User Interface

The screen displays the centred system name (row 1), the module marker "SST571-1" (text
screen) / "SST571-2" (setup screen) / "SST571-3" (selection screen), and the footer line.

---

## Epic 2: Composing the Message and Setup

---

### US-002 | Compose the Urgent Message From the Fixed Template (Single Editable Field)

**As a** school administration user,
**I want to** the message to be pre-filled from the standard urgent-matters template into a
single editable field,
**so that** the urgent SMS follows the standard wording and I only type the specifics
(location, date and time).

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the message field (255 characters, labelled "Location, Date
  and Time:") is pre-filled with the full text of SMS template number 57 (hardcoded).
- Given template 57 does not exist, then "Template Message does not exist." is shown and no
  send can proceed.
- Given template 57 exists but is not active (status other than 'A'), then "Template
  Message is not active, not allow to send." is shown and no send can proceed.
- Given I leave the message field blank and move on, then "Please enter your text." is
  shown.
- Given I confirm a school and contact, then the full message preview is assembled as the
  user text followed by the contact block (template fragment + name + template fragment +
  contact phone + trailing fragment from the template) and is shown in the preview field;
  the preview refreshes after the contact is resolved and again before the send pass.
- Given I press Cmd01 on the text screen, then nothing is sent and the program ends.

**Business Rules Covered:** BR-003, BR-004, BR-005

#### User Interface

SCRN0 shows the message field (underline highlight) with the "Location, Date and Time:"
label and the "Cmd 01 = Return" label. SCRN1 shows the full message preview (WMHTXT).

---

### US-003 | Choose the School Base and the SMS School Contact

**As a** school administration user,
**I want to** confirm the school to send from (my default is loaded on the first pass) and
have the correct school contact phone and name used in the message,
**so that** students receive an SMS that identifies the right school and contact number.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a zero or blank School Base, then "Please enter a valid school code." is
  shown.
- Given I enter a school that is not in the School Master, then "School code does not
  exist." is shown.
- Given I enter (or search, via Cmd02) a school I am not authorised for, then "You are not
  authorised to send sms for this store." is shown.
- Given the school has exactly one registered school-type SMS contact, then the contact
  phone and the "Name Appeared in SMS" are filled automatically.
- Given the school has no such contact or several, then the contact search screen (SST862)
  opens and I can pick the contact; Cmd03 re-opens the search at any time once a valid
  school is entered.
- Given the contact phone is missing, then "Contact phone number not found.Pls check SMS
  school contact file." is shown.
- Given the name to appear in the SMS is blank, then "Store Name is blank, check School
  Contac# !" is shown.

**Business Rules Covered:** BR-006, BR-007, BR-008

#### User Interface

SCRN1 fields: School Base (YTRNUM) and School name (YTRNAM); contact phone (WTEPHN) and
Name Appeared in SMS (TSNAM); full message preview (WMHTXT); "Cmd 02 = Search School" and
"Cmd 03 = School Contact#" labels; error line.

---

### US-004 | Enter the Date From / Date To Period (Present or Future Only)

**As a** school administration user,
**I want to** specify a Date From and a Date To (day-month-year) for the period of the
urgent matter -- starting no earlier than today -- and have the system verify the dates,
**so that** the recipient list covers exactly the students enrolled during that upcoming
period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Date From blank, then "Date from must not be blank !" is shown.
- Given I enter a Date From that is not a valid date, then "Date from must be in YYYYMM
  format." is shown (wording quirk: the check is a date-format check).
- Given I enter a Date From outside the allowed year range, then the year-range message
  from the shared date check is shown.
- Given I enter a Date From before the system date, then "Date from must be >= system
  date." is shown (no backdating in this module).
- Given I leave the Date To blank, then "Date to must not be blank !" is shown.
- Given I enter a Date To that is not a valid date, then "Date to must be in YYYYMM
  format." is shown.
- Given I enter a Date To outside the allowed year range, then the year-range message from
  the shared date check is shown.
- Given the Date To is before the Date From, then "Date to must be >= date from." is shown.
- Given a valid period, then the module collects the distinct weekdays occurring in the
  period and the student list is built for that period.
- Given the weekday of each date, then it is echoed next to the date as a literal (e.g.
  Monday).

**Business Rules Covered:** BR-009, BR-010, BR-011

#### User Interface

SCRN1 fields: Date From (VFRDT, 8 digits day-month-year) and Date To (VTODT, 8 digits);
the weekday literal of each date is echoed in pink beside it; the period is echoed on the
selection screen header.

---

## Epic 3: Selecting Recipients

---

### US-005 | Review and Select the Students Enrolled in the Period

**As a** school administration user,
**I want to** see the students enrolled in the school's classes during the chosen period --
with each student's phone resolved by age (own handphone for adults, household contact
phone for younger students) -- pre-selected where a valid number exists,
**so that** I can adjust the recipient list before sending.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a valid school, contact, and period, then the subfile lists students whose
  enrolment at a class of the school overlaps the period, from (a) normal classes whose
  scheduled meeting day occurs within the period, and (b) active on-demand classes with
  eligible sessions.
- Given a normal class has no schedule that both overlaps the period and meets on a
  weekday occurring in the period, then the class contributes no students.
- Given an on-demand class is not active (status other than 'A'), then it contributes no
  students; given it is active, then its eligible sessions (status 'W' or 'B') whose
  session start date falls within the period are listed, with the session start and end
  dates (day-month-year) shown on the row.
- Given a student's enrolment is currently inactive (quit or ended) but overlaps the
  chosen period, then the student is still listed (no GIRO/payment filter in this module).
- Given a student's age is on/after the household age limit (option value; missing option
  record means a limit of 0), then the student's own handphone is used and must be valid
  (non-blank, '+65' prefix, mobile format); given it is not, then the row is shown but not
  selectable (no household fallback for adults).
- Given a student's age is below the household age limit, then the student's household
  contacts are looked up and the first valid household phone is used (labelled Father,
  Mother, or Guardian); given none is valid, then the row is shown but not selectable.
- Given a valid phone is found, then the row is pre-marked 'X' and counted, with the
  phone-type label (Student / Father / Mother / Guardian).
- Given the count of selectable students exceeds the school SMS balance, then "SMS bal qty
  is not sufficient for this school to send message." is shown and the user stays on the
  school screen.
- Given there are no selectable students, then "There is no record selected for SMS to be
  sent." is shown.
- Given I key 'I' in Sel, then the class information (normal classes) or the student
  detail opens, and the row is not counted as selected.
- Given I key a value other than 'X', 'I', or blank in Sel, then the value is cleared and
  "Pls use 'X' to select student." is shown.

**Business Rules Covered:** BR-012, BR-013, BR-014, BR-015, BR-016, BR-017, BR-018

#### User Interface

SCRN2/SCRN3 subfile columns: Sel, student number, student name, enrolment start date,
enrolment end date, handphone (red when invalid), phone-type label. Help labels: "Cmd 01 =
Return", "Cmd 07 = Accept"; "Sel: I-View Class Details X-Sel".

---

### US-006 | Accept and Hand the Selected Students to the SMS Sending Chain

**As a** school administration user,
**I want to** press Cmd07 to accept the selection and have every selected student logged
with the composed message,
**so that** the SMS chain can dispatch one SMS per selected student (or household contact).

**Priority:** P0 -- Must Have | **Confidence:** Medium (the sender program SST951 is not
staged)

#### Acceptance Criteria

- Given I press Cmd07 with at least one 'X' row, then for each selected student the module
  writes a send-log record (name, handphone, school) and a message record (row key, first
  message segment, second message segment) to the session work files, skips students
  already logged, and returns the sending school and status 'OK' to the controller.
- Given I press Cmd07 with no 'X' rows, then "There is no record selected for SMS to be
  sent." is shown and nothing is written.
- Given the status returned is 'OK', then the controller calls the shared SMS sender
  (SST951) with the message headers (source 'By Others', type 'From School', the school
  number, reference source type 'C' for student) and the two message segments; the
  internal behaviour of the sender is Unable to determine from source code (not staged).

**Business Rules Covered:** BR-019, BR-020, BR-021

#### User Interface

No additional screen; on success the program ends and the user returns to the menu.

---

## Epic 4: Dispatch and Exit

---

### US-007 | Return Without Sending

**As a** school administration user,
**I want to** leave the module at any time without sending,
**so that** a changed mind costs nothing and nothing is logged.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 on the text screen, then the status is set to 'NK', the program
  ends, and the controller skips the SMS sending call entirely.
- Given I press Cmd01 on the school screen, then the error line is cleared and the module
  steps back to the text screen.
- Given I press Cmd01 on the selection screen, then the module steps back to the school
  screen without sending.
- Given the program ends without status 'OK', then no SMS is dispatched and the controller
  still removes the file overrides and zeroes the four work members.
- Given the module re-enters the date pass, then any leftover records in the session work
  files from the previous session are deleted first, so a stale log can never be sent.

**Business Rules Covered:** BR-022, BR-023

#### User Interface

"Cmd 01 = Return" labels on all screens.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| SMS chain not staged | SST951 (dispatcher), SST862 (contact search), CHKMBL (format check), and SST509 (age computation) are not in staging; delivery mechanics, balance decrement, and the age algorithm cannot be documented. | US-006, US-005, US-003 |
| Template locked to number 57 | Message wording is controlled entirely by template 57; the module has no template selection. | US-002 |
| Household age-limit option | The age limit comes from a system option; the exact business meaning and units of the value are Unable to determine from source code; a missing option record means a limit of 0 (everyone treated as an adult). | US-005 |
| Future-only period | The Date From cannot be before the system date; past urgent matters cannot be messaged via this module. | US-004 |
| Household fallback broadens recipients | Younger students without a valid personal phone may be sent to a family member's number. | US-005 |
| Balance treated as 0 | A missing balance record silently becomes 0 with no dedicated error. | US-005 |

---

## Considerations for Modernisation

1. **Make the template selectable** (or configurable per school) instead of hardcoding
   number 57.
2. **Recover or rebuild the SMS chain** (SST951, SST862, CHKMBL, SST509) and the
   work-file definitions before any migration.
3. **Document the household age-limit option** and its units before re-implementing the
   phone-resolution rule.
4. **Correct the date-format error wording** ("YYYYMM" -> day/month/year).
5. **Keep or retire the household-phone fallback** consciously; it broadens the recipient
   set to family members for younger students.
6. **Replace shared date utilities** (DATE10, DAT507, DAT512, SGM525, DAT506, INVCAL
   scan) with native date handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SST571CL_To_Inform_Urgent_Matters_By_Sch\SST571FM.DSPF*

*Provenance: S600 -- copied+adapted from S590 set (same program SST571 under two S Nos); S-No metadata updated*

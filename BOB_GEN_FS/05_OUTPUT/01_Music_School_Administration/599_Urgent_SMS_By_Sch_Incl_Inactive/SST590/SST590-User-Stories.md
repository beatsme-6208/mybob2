# Urgent SMS By Sch - Incl Inactive
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Urgent SMS By Sch -
Incl Inactive module (SST590CL/SST590) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

The distinguishing feature of this module: the message period can be in the past, so
students who are currently inactive (enrolment already ended) are still included.

---

## Metadata

| Field | Value |
|---|---|
| Module | Urgent SMS By Sch - Incl Inactive |
| S No | S599 |
| Primary Program | SST590 |
| Controller | SST590CL |
| Menu | Music School Administration -- Student/SMS (option number not confirmed from source) |
| Business Area | Music School Administration -- Student / SMS |
| Primary Users | School administration users (registered School Users, access level 1 or higher) |
| Access Level | SGM580 gate: program type 'SCH', minimum level 1, program name 'SST590' |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST590CL.CLP, SST590.RPG, SST590FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authentication gate for the module |
| Epic 2: Composing the Message and Setup | US-002, US-003, US-004 | Template-based text (two portions), school/contact setup, date period |
| Epic 3: Selecting Recipients | US-005, US-006 | Reviewing enrolled students and accepting the selection |
| Epic 4: Dispatch and Exit | US-007 | Controller send hand-off and clean return |

---

## How to Access This Module

This module is accessed from the Music School Administration menu. Access requires a
registered School User account (SGM580 check, program type 'SCH', minimum access level 1,
program name 'SST590').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Student/SMS | (option number not confirmed from source) | SST590CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the Backdatable Urgent-Matters SMS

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

The screen displays the centred system name (row 1), the module marker "SST590-1" (text
screen) / "SST590-2" (setup screen), and the footer line.

---

## Epic 2: Composing the Message and Setup

---

### US-002 | Compose the Urgent Message Text From the Fixed Template (Two Portions)

**As a** school administration user,
**I want to** the message to be pre-filled from the standard urgent-matters template into
two editable text portions,
**so that** the urgent SMS follows the standard wording and I only type the specifics.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then both text portions are loaded from SMS template number 50
  (hardcoded): the first portion (up to 256 characters) and the second portion (up to 120
  characters on screen).
- Given template 50 does not exist, then "Template Message does not exist." is shown and
  no send can proceed.
- Given template 50 exists but is not active (status other than 'A'), then "Template
  Message is not active, not allow to send." is shown and no send can proceed.
- Given I leave the first text portion blank and move on, then "Please enter message in
  the 1st portion of the msg text." is shown.
- Given I leave the second text portion blank, then no error is raised in the actual code
  (the second check present in the source is redundant; the intended behaviour is Unable
  to determine from source code).

**Business Rules Covered:** BR-003, BR-004

#### User Interface

SCRN0 shows the two message text portions (green preview style) plus the "Cmd 01 =
Return" label.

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

**Business Rules Covered:** BR-005, BR-006, BR-007, BR-008

#### User Interface

SCRN1 fields: School Base (YTRNUM) and School name (YTRNAM); contact phone (WTEPHN) and
Name Appeared in SMS (TSNAM); full message preview (WMHTXT); "Cmd 02 = Search School" and
"Cmd 03 = School Contact#" labels; error line.

---

### US-004 | Enter the Date From / Date To Period (Backdating Allowed)

**As a** school administration user,
**I want to** specify a Date From and a Date To (day-month-year) for the period of the
urgent matter -- including past periods -- and have the system verify the dates,
**so that** the recipient list covers exactly the students who were enrolled during that
period, even if they are not enrolled now.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Date From blank, then "Date from must not be blank !" is shown.
- Given I enter a Date From that is not a valid date, then "Date from must be in YYYYMM
  format." is shown (wording quirk: the check is a date-format check).
- Given I enter a Date From outside the allowed year range, then the year-range message
  from the shared date check is shown.
- Given I leave the Date To blank, then "Date to must not be blank !" is shown.
- Given I enter a Date To that is not a valid date, then "Date to must be in YYYYMM
  format." is shown.
- Given I enter a Date To outside the allowed year range, then the year-range message from
  the shared date check is shown.
- Given the Date To is before the Date From, then "Date to must be >= date from." is
  shown.
- Given a valid period, then the module collects the distinct weekdays occurring in the
  period and the student list is built for that period.
- Given the period is entirely in the past, then the list still builds (backdating is a
  feature: currently inactive students are included).

**Business Rules Covered:** BR-009, BR-010, BR-011

#### User Interface

SCRN1 fields: Date From (VFRDT, 8 digits day-month-year) and Date To (VTODT, 8 digits);
the weekday of each date is echoed next to it; the period is echoed on the selection
screen header.

---

## Epic 3: Selecting Recipients

---

### US-005 | Review and Select the Students Enrolled in the Period

**As a** school administration user,
**I want to** see the students who were enrolled in the school's classes during the chosen
period -- with a household phone shown when a student has no valid personal handphone --
pre-selected where a valid number exists,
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
  students; given it is active, then its eligible sessions (status 'W' or 'B') are listed
  (the session start-date window check is disabled in the code, so eligible sessions are
  listed regardless of their start date).
- Given a student is currently inactive (enrolment ended) but was enrolled in the period,
  then the student is still listed.
- Given a student's personal handphone is blank, starts with '+' but not '+65', or fails
  the mobile format check, then the module looks up the student's household contacts and
  uses the first valid household phone (labelled Father, Mother, or Guardian).
- Given no valid phone (personal or household), then the row is shown but not selectable
  (blank Sel, highlighted).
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
  writes a send-log record (name, handphone, school) and a message record (student number,
  first message segment, second message segment) to the session work files, skips
  students already logged, and returns status 'OK' to the controller.
- Given I press Cmd07 with no 'X' rows, then "There is no record selected for SMS to be
  sent." is shown and nothing is written.
- Given the status returned is 'OK', then the controller calls the shared SMS sender
  (SST951) with the message headers and the composed text; the internal behaviour of the
  sender is Unable to determine from source code (not staged).

**Business Rules Covered:** BR-019, BR-020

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
- Given I press Cmd01 on the school screen, then the contact fields are cleared and the
  module steps back to the text screen.
- Given I press Cmd01 on the selection screen, then the module steps back to the school
  screen without sending.
- Given the program ends without status 'OK', then no SMS is dispatched and the controller
  still removes the file overrides and zeroes the four work members.

**Business Rules Covered:** BR-021, BR-022

#### User Interface

"Cmd 01 = Return" labels on all screens.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| SMS chain not staged | SST951 (dispatcher), SST862 (contact search), and CHKMBL (format check) are not in staging; delivery mechanics and balance decrement cannot be documented. | US-006, US-005, US-003 |
| Template locked to number 50 | Message wording is controlled entirely by template 50; the module has no template selection. | US-002 |
| Second text portion not enforced | A blank second portion does not raise an error in the actual code; the intended behaviour is Unable to determine from source code. | US-002 |
| On-demand session window disabled | Eligible on-demand sessions are listed regardless of their start date (window check disabled, 20072). | US-005 |
| Household fallback broadens recipients | Students without a valid personal phone may be sent to a family member's number. | US-005 |
| Backdating by design | The period may be in the past; currently inactive students receive the SMS. No system-date guard exists (the declared "system date" error text is unused). | US-004, US-005 |

---

## Considerations for Modernisation

1. **Make the template selectable** (or configurable per school) instead of hardcoding
   number 50.
2. **Recover or rebuild the SMS chain** (SST951, SST862, CHKMBL) and the work-file
   definitions before any migration.
3. **Decide the intent for the second text portion** and correct the date-format error
   wording ("YYYYMM" -> day/month/year).
4. **Re-enable or consciously remove the on-demand session window check** (20072).
5. **Keep or retire the household-phone fallback** consciously.
6. **Replace shared date utilities** (DATE10, DAT507, DAT512, SGM525, DAT506, INVCAL
   scan) with native date handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SST590CL_Urgent_SMSBy_Sch_Incl_Inactive\SST590FM.DSPF*

*Provenance: S599 -- copied+adapted from S589 set (same program SST590 under two S Nos); S-No metadata updated*

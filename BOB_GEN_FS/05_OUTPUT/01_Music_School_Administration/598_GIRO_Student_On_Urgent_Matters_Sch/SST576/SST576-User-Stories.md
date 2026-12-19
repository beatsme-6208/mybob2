# GIRO Student On Urgent Matters -Sch
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the GIRO Student On Urgent
Matters -Sch module (SST576CL/SST576) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | GIRO Student On Urgent Matters -Sch |
| S No | S598 |
| Primary Program | SST576 |
| Controller | SST576CL |
| Menu | Music School Administration -- Student/SMS (option number not confirmed from source) |
| Business Area | Music School Administration -- Student / SMS |
| Primary Users | School administration users (registered School Users, access level 1 or higher) |
| Access Level | SGM580 gate: program type 'SCH', minimum level 1, program name 'SST576' |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST576CL.CLP, SST576.RPG, SST576FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authentication gate for the module |
| Epic 2: Composing the Message and Setup | US-002, US-003, US-004 | Template-based text, school/contact setup, GIRO month |
| Epic 3: Selecting Recipients | US-005, US-006 | Reviewing GIRO students and accepting the selection |
| Epic 4: Dispatch and Exit | US-007 | Controller send hand-off and clean return |

---

## How to Access This Module

This module is accessed from the Music School Administration menu. Access requires a
registered School User account (SGM580 check, program type 'SCH', minimum access level 1,
program name 'SST576').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Student/SMS | (option number not confirmed from source) | SST576CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the GIRO-Student Urgent-Matters SMS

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
  prepares the per-session work-file members and the message text screen (SCRN0) opens
  with the user's default school pre-filled.
- Given any user reaches the screen, then the screen shows the notice that all SMS sent
  will be logged and the user is responsible for the message contents.

**Business Rules Covered:** BR-001, BR-002

#### User Interface

The screen displays the centred system name (row 1), the module marker "SST576-2", and the
footer line.

---

## Epic 2: Composing the Message and Setup

---

### US-002 | Compose the Urgent Message Text From the Fixed Template

**As a** school administration user,
**I want to** the message frame to be pre-filled from the standard urgent-matters template,
with an editable text portion for the specific details (for example a road name and period
of road closure),
**so that** the urgent SMS follows the standard wording and I only type the specifics.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the message frame is loaded from SMS template number 33
  (hardcoded) and the editable text field (SCRN0, 227 characters) is shown.
- Given template 33 does not exist, then "Template Message does not exist." is shown and no
  send can proceed.
- Given template 33 exists but is not active (status other than 'A'), then "Template
  Message is not active, not allow to send." is shown and no send can proceed.
- Given I leave the text blank and move on, then "Please enter road name & period of road
  closure." is shown.
- Given the controller passes a pre-filled text header, then the text screen is skipped and
  the preview is assembled directly (note: the template-existence and blank-text checks are
  bypassed on this path).

**Business Rules Covered:** BR-003, BR-004, BR-021

#### User Interface

SCRN0 shows the message preview (green) and the "Location, Date and Time"-style entry
field (YTXT2H) plus the "Cmd 01 = Return" label.

---

### US-003 | Choose the School Base and the SMS School Contact

**As a** school administration user,
**I want to** confirm the school to send from (my default is pre-filled) and have the
correct school contact phone and name used in the message,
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

### US-004 | Set and Validate the Active GIRO Month

**As a** school administration user,
**I want to** specify the month for which GIRO students are being reminded, and have the
system verify the month,
**so that** the recipient list covers exactly the right enrolment window.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Active GIRO month blank, then "Active month not be blank." is shown.
- Given I enter a month that is not a valid YYYYMM month, then "Active month must be YYYYMM
  format." is shown.
- Given I enter a month outside the allowed year range, then the year-range message from
  the shared date check is shown.
- Given a valid month, then the processing window is the first day of that month through
  the first day plus 30 days, and the student list is built for that window.

**Business Rules Covered:** BR-009

#### User Interface

SCRN1 field: "Student Active Month:" (WFMTH, 6 digits YYYYMM); the month is echoed on the
selection screen header.

---

## Epic 3: Selecting Recipients

---

### US-005 | Review and Select the Active GIRO Students to Receive the SMS

**As a** school administration user,
**I want to** see the active GIRO students for the chosen month -- with a household
phone shown when a student has no valid personal handphone -- pre-selected where a valid
number exists,
**so that** I can adjust the recipient list before sending.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a valid school, contact, and month, then the subfile lists students whose enrolment
  at a class of the school overlaps the window and who pass the GIRO/payment filter (the
  exact business meaning of the payment filter is Unable to determine from source code).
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
- Given I key 'I' in Sel, then the class information (normal classes) or the student detail
  opens, and the row is not counted as selected.
- Given I key a value other than 'X', 'I', or blank in Sel, then the value is cleared and
  "Pls use 'X' to select student." is shown.

**Business Rules Covered:** BR-010, BR-011, BR-012, BR-013, BR-014, BR-015, BR-016

#### User Interface

SCRN2/SCRN3 subfile columns (row 14): Sel, student number, student name, enrolment start
date, enrolment end date, handphone (red when invalid), phone-type label. Help labels:
"Cmd 01 = Return", "Cmd 07 = Accept"; "Sel: I-View Class Details X-Sel".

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
  message segment, contact segment) to the session work files, skips students already
  logged, and returns status 'OK' to the controller.
- Given I press Cmd07 with no 'X' rows, then "There is no record selected for SMS to be
  sent." is shown and nothing is written.
- Given the status returned is 'OK', then the controller calls the shared SMS sender
  (SST951) with the message headers and the composed text; the internal behaviour of the
  sender is Unable to determine from source code (not staged).

**Business Rules Covered:** BR-017, BR-018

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

- Given I press Cmd01 on the text screen, then the status is set to 'NK', the program ends,
  and the controller skips the SMS sending call entirely.
- Given I press Cmd01 on the school or selection screens, then the module steps back to the
  previous screen without sending.
- Given the program ends without status 'OK', then no SMS is dispatched and the controller
  still removes the file overrides and zeroes the three work members.

**Business Rules Covered:** BR-019, BR-020

#### User Interface

"Cmd 01 = Return" labels on all screens.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Payment filter meaning unknown | The SSTPYM-based filter (students with a payment record are skipped) cannot be fully explained without the file definition; the "already paid" reading is an interpretation. | US-005 |
| Sender chain not staged | SST951 (dispatcher), SST862 (contact search), and CHKMBL (format check) are not in staging; delivery mechanics and balance decrement cannot be documented. | US-006, US-005, US-003 |
| Template locked to number 33 | Message wording is controlled entirely by template 33; the module has no template selection. | US-002 |
| Pre-fill path skips checks | A non-blank pre-filled header bypasses the template-existence and blank-text checks. | US-002 |
| Household fallback broadens recipients | Students without a valid personal phone may be sent to a family member's number. | US-005 |

---

## Considerations for Modernisation

1. **Make the template selectable** (or configurable per school) instead of hardcoding
   number 33.
2. **Recover or rebuild the SMS chain** (SST951, SST862, CHKMBL) and the work-file
   definitions before any migration.
3. **Document the SSTPYM filter** before re-implementing the student list.
4. **Keep or retire the household-phone fallback** consciously.
5. **Guard the pre-fill path** so validation still runs when a header is pre-filled.
6. **Replace shared date utilities** (DATE10, DAT507, SGM525, DAT506) with native date
   handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SST576CL_GIRO_Student_On_Urgent_MattersSch\SST576FM.DSPF*

*Provenance: S598 -- copied+adapted from S588 set (same program SST576 under two S Nos); S-No metadata updated*

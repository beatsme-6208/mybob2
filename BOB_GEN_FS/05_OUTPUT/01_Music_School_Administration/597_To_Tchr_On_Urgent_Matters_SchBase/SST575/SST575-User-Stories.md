# To Tchr On Urgent Matters -SchBase
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the To Tchr On Urgent
Matters -SchBase module (SST575CL/SST575) from the perspective of the people who use it.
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
| Module | To Tchr On Urgent Matters -SchBase |
| S No | S597 |
| Primary Program | SST575 |
| Controller | SST575CL |
| Menu | Music School Administration -- Teacher/SMS (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher / SMS |
| Primary Users | School administration users (registered School Users, access level 1 or higher) |
| Access Level | SGM580 gate: program type 'SCH', minimum level 1, program name 'SST575' |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST575CL.CLP, SST575.RPG, SST575FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authentication gate for the module |
| Epic 2: Composing the Message | US-002, US-003 | Template-based text entry and school/contact setup |
| Epic 3: Selecting Recipients | US-004, US-005 | Reviewing teachers and accepting the selection |
| Epic 4: Dispatch and Exit | US-006 | Controller send hand-off and clean return |

---

## How to Access This Module

This module is accessed from the Music School Administration menu. Access requires a
registered School User account (SGM580 check, program type 'SCH', minimum access level 1,
program name 'SST575').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher/SMS | (option number not confirmed from source) | SST575CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the Teacher Urgent-Matters SMS

**As a** system operator,
**I want to** the module to verify that only registered School Users with at least access
level 1 can open this screen,
**so that** only authorised school staff can initiate urgent-matters SMS to teachers.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a user profile without a registered School User account, or with an access level
  below 1, then selecting the menu option ends the program silently (no error screen,
  return to the menu).
- Given a registered School User with access level 1 or higher, then the controller prepares
  the per-session work-file members and the message text screen (SCRN0) opens.
- Given any user reaches the screen, then the screen shows the notice that all SMS sent will
  be logged and the user is responsible for the message contents.

**Business Rules Covered:** BR-001, BR-002

#### User Interface

The screen displays the centred system name (row 1), the module title "To Inform Teacher
Urgent Matters-SchBase", and the footer line.

---

## Epic 2: Composing the Message

---

### US-002 | Compose the Urgent Message Text From the Fixed Template

**As a** school administration user,
**I want to** the message frame to be pre-filled from the standard urgent-matters template,
with an editable "Location, Date and Time" portion,
**so that** the urgent SMS follows the standard wording and I only type the specifics.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the message frame is loaded from SMS template number 33
  (hardcoded) and the editable "Location, Date and Time" field (SCRN0) is shown.
- Given template 33 does not exist, then "Template Message does not exist." is shown and no
  send can proceed.
- Given template 33 exists but is not active (status other than 'A'), then "Template
  Message is not active, not allow to send." is shown and no send can proceed.
- Given I leave the text blank and move on, then "Please enter message text." is shown.

**Business Rules Covered:** BR-003, BR-004

#### User Interface

SCRN0 shows the "Location, Date and Time" entry field (YTXT2H) plus the "Cmd 01 = Return"
label.

---

### US-003 | Choose the School Base and the SMS School Contact

**As a** school administration user,
**I want to** pick the school base to send from and have the correct school contact phone
and name used in the message,
**so that** teachers receive an SMS that identifies the right school and contact number.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a zero or blank School Base, then "Please enter a valid school code." is
  shown with the field highlighted.
- Given I enter a school that is not in the School Master, then "School code does not
  exist." is shown.
- Given I enter (or search, via Cmd02) a school I am not authorised for, then "You are not
  authorised to send sms for this store." is shown.
- Given the school has exactly one registered SMS contact, then the contact phone and the
  "Name Appeared in SMS" are filled automatically.
- Given the school has no contact or several contacts, then the contact search screen
  (SST862) opens and I can pick the contact; Cmd03 re-opens the search at any time once a
  valid school is entered.
- Given the contact phone is missing, then "Contact phone number not found.Pls check SMS
  school contact file." is shown.
- Given the name to appear in the SMS is blank, then "Store Name is blank, check School
  Contac# !" is shown.
- Given I press Cmd02, then the authorised-school search (SGM526) opens and a returned
  school loads with its name displayed.

**Business Rules Covered:** BR-005, BR-006, BR-007, BR-008

#### User Interface

SCRN1 fields: School Base (YTRNUM) and School name (YTRNAM); contact phone (WTEPHN) and
Name Appeared in SMS (TSNAM); full message preview (WMHTXT); "Cmd 02 = Search School" and
"Cmd 03 = School Contact#" labels; error line.

---

## Epic 3: Selecting Recipients

---

### US-004 | Review and Select the Teachers to Receive the SMS

**As a** school administration user,
**I want to** see all currently active teachers at the chosen school base with their
handphone numbers, pre-selected where the number is valid,
**so that** I can adjust the recipient list before sending.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a valid school and contact, then the subfile lists teachers whose join date is not
  after the system date and whose quit date is zero or not before the system date.
- Given a teacher's handphone is blank, starts with '+' but not '+65', or fails the mobile
  format check, then that row is shown but not selectable (blank Sel, highlighted).
- Given a teacher's handphone passes the format check, then the row is pre-marked 'X'.
- Given the count of selectable teachers exceeds the school SMS balance, then "SMS bal qty
  is not sufficient for this school to send message." is shown and the user stays on the
  school screen.
- Given there are no selectable teachers, then "There is no record selected for SMS to be
  sent." is shown and the user stays on the school screen.
- Given I key a value other than 'X' or blank in Sel, then the value is cleared and "Pls
  use 'X' to select student." is shown.

**Business Rules Covered:** BR-009, BR-010, BR-011, BR-012, BR-013

#### User Interface

SCRN2/SCRN3 subfile columns: Sel, teacher number, teacher name, handphone. Help labels:
"Cmd 01 = Return", "Cmd 07 = Accept".

---

### US-005 | Accept and Hand the Selected Teachers to the SMS Sending Chain

**As a** school administration user,
**I want to** press Cmd07 to accept the selection and have every selected teacher logged
with the composed message,
**so that** the SMS chain can dispatch one SMS per selected teacher.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the sender program SST951 is not
staged)

#### Acceptance Criteria

- Given I press Cmd07 with at least one 'X' row, then for each selected teacher the module
  writes a send-log record (name, handphone, school) and a message record (teacher number,
  message segments, contact fragment) to the session work files, skips teachers already
  logged, and returns status 'OK' to the controller.
- Given I press Cmd07 with no 'X' rows, then "There is no record selected for SMS to be
  sent." is shown and nothing is written.
- Given the status returned is 'OK', then the controller calls the shared SMS sender (SST951)
  with the message headers and the composed text; the internal behaviour of the sender is
  Unable to determine from source code (not staged).

**Business Rules Covered:** BR-014, BR-015

#### User Interface

No additional screen; on success the program ends and the user returns to the menu.

---

## Epic 4: Dispatch and Exit

---

### US-006 | Return Without Sending

**As a** school administration user,
**I want to** leave the module at any time without sending,
**so that** a changed mind costs nothing and nothing is logged.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 on the text screen, then the status is set to 'NK', the program ends,
  and the controller skips the SMS sending call entirely.
- Given I press Cmd01 on the school or selection screens, then the module returns to the
  school screen (or ends) without sending.
- Given the program ends without status 'OK', then no SMS is dispatched and the controller
  still removes the file overrides and zeroes the four work members.

**Business Rules Covered:** BR-016, BR-017

#### User Interface

"Cmd 01 = Return" labels on all screens.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Sender chain not staged | SST951 (dispatcher), SST862 (contact search), and CHKMBL (format check) are not in staging; delivery mechanics and balance decrement cannot be documented. | US-005, US-004, US-003 |
| Template locked to number 33 | Message wording is controlled entirely by template 33; the module has no template selection. | US-002 |
| Stale help text | The overlay suggests Sel 'I' (view), which this program does not implement; 'I' is rejected as invalid. | US-004 |
| Missing balance record becomes 0 | A missing SMS balance record silently yields balance 0 (no dedicated "record does not exist" message in this variant). | US-004 |

---

## Considerations for Modernisation

1. **Make the template selectable** (or configurable per school) instead of hardcoding
   number 33.
2. **Recover or rebuild the SMS chain** (SST951, SST862, CHKMBL) and the work-file
   definitions before any migration.
3. **Align the Sel help text with the implemented behaviour.**
4. **Decide the policy for a missing SMS balance record** (silent 0 vs explicit error).
5. **Replace shared date utilities** (DATE10, DAT507) with native date handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SST575CL_To_Tchr_On_Urgent_Matters_SchBase\SST575FM.DSPF*

*Provenance: S597 -- copied+adapted from S587 set (same program SST575 under two S Nos); S-No metadata updated*

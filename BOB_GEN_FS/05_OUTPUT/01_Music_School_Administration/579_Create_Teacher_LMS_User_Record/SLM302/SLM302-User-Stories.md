# Create Teacher LMS User Record
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Create
Teacher LMS User Record module (SLM302) from the perspective of the people who
use it. Stories are written in plain business language, grouped by theme, so
that business stakeholders, product owners, and testers can review them without
needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so
that I get a business outcome. Acceptance criteria describe what must be true
for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Create Teacher LMS User Record |
| Module No | S579 |
| Primary Program | SLM302 |
| Controller | None (no CLP staged) |
| Menu | Calling menu (exact menu and option: Unable to determine from source code) |
| Access Level | No in-program check; access via calling menu and IBM i object authority |
| Business Area | Music School Administration -- LMS Interface |
| Primary Users | School Administrators |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SLM302.RPG, SLM302FM.DSPF (staged); no CLP staged |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics. Each epic covers a
distinct business theme within the Create Teacher LMS User Record module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Who can open this module |
| Epic 2: Finding the Teacher | US-002 | Locating the right teacher |
| Epic 3: Creating the LMS User Record | US-003, US-004, US-005 | Reviewing, creating, and preventing duplicates |

---

## How to Access This Module

The staged entry point for this module is the program SLM302 directly. No CL
controller is staged for this module, and no authentication program call exists
in the staged entry point. Access is enforced by the calling menu and by IBM i
object authority. The exact menu and option number are not confirmed from
source code (no menu definition is staged).

| Menu | Option | Called Program |
|---|---|---|
| (Unable to determine from source code) | (Unable to determine from source code) | SLM302 |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Create Teacher LMS User Record
module.

---

### US-001 | Controlled Access to the Module

**As a** School Administrator,
**I want to** be able to open the Create Teacher LMS User Record module from my
menu,
**so that** I can register teachers in the LMS user library.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I open the module from my calling menu, then the entry screen opens and
  I can enter a teacher number.
- Given the module has no in-program authentication (no SGM580/GETUSR call in
  the staged entry point), then who can open it is controlled by the calling
  menu and by the IBM i object authority on the program and its files.
- Given I do not have authority to the program, then I cannot run it (enforced
  by the operating system, not by the application).

**Business Rules Covered:** BR-001 (no in-program authentication)

**Note for Business Owners:** Unlike the other modules in this batch, this
module performs no user-level access check itself. If the calling menu does not
restrict the option, anyone with program authority can create LMS user records.

#### User Interface

No screen is presented for access control. The module opens directly to the
entry screen (green-screen title: '     Create Teacher LMS User Recor- d     ',
DDS record format: SCRN1).

---

## Epic 2: Finding the Teacher

This epic covers how the user locates and identifies the teacher whose LMS user
record is to be created.

---

### US-002 | Find and Identify the Teacher

**As a** School Administrator,
**I want to** enter a teacher number directly or pick one from a search popup,
and immediately see the teacher's name and email,
**so that** I am sure I am creating the record for the right person.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a teacher number and press Enter or Accept: the system checks
  that the number is not zero, that the teacher exists in the Teacher Master,
  that the teacher has an active LMS email in the school LMS file, that the
  teacher has not quit, and that the teacher has an email address; on success
  the teacher's full name (pink) and email (green on the next screen) are
  resolved for display.
- Given I leave the number blank and press Enter: the system shows "Teacher
  number cannot be zero." and stays on the entry screen.
- Given I enter a number that is not in the Teacher Master: the system shows
  "Teacher number not valid." and stays on the entry screen.
- Given the teacher has no active (status 'A') entry in the school LMS file:
  the system shows "Teacher LMS email not found in school system." and I cannot
  proceed.
- Given the teacher has a quit date: the system shows "Teacher already
  quited." and I cannot proceed.
- Given the teacher's email address in the Teacher Master is blank: the system
  shows "Teacher does not have email address." and I cannot proceed.
- Given I do not know the teacher number: I can press Cmd02 to open the
  teacher number search popup, select a teacher, and the number is filled in
  for me; I can re-open the popup as many times as I like.

**Business Rules Covered:** BR-002 (number required), BR-003 (teacher must
exist), BR-004 (email required), BR-005 (quit teachers blocked), BR-006 (active
LMS email required), BR-018 (Cmd02 search popup)

#### User Interface

**Screen:** entry screen (green-screen title: '     Create Teacher LMS User
Recor- d     ', DDS record format: SCRN1). A full-screen form (24 rows x 80
columns) with the system name and current date/time in the header. Row 8 shows
"Teacher Number.....:" + a 5-digit numeric entry field (underlined), and to its
right the resolved teacher name in pink (40 characters). Row 20 is the red
message line. Row 22 lists "Cmd 01 = Return", "Cmd 07 = Accept", and "Cmd 02 =
Search Teacher#".

---

## Epic 3: Creating the LMS User Record

This epic covers reviewing the details, committing the creation, and the
protection against duplicates.

---

### US-003 | Review the Teacher's LMS Details Before Creation

**As a** School Administrator,
**I want to** see a confirmation screen with the teacher's number, full name,
email, join date, SIS ID, and the LMS email that will be used, before anything
is saved,
**so that** I can verify everything is correct before the record is created.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given all entry-screen validations pass and I press Cmd07 (Accept): the
  confirmation screen (SCRN2) opens showing, read-only, the teacher number,
  full name (yellow), teacher email (green), teacher join date (day-month-year),
  the SIS ID in the form SGP-T followed by the zero-padded 5-digit teacher
  number (pink), and the LMS email that will be stored (pink).
- Given I am on the confirmation screen and press Cmd01: I return to the entry
  screen and nothing is created.

**Business Rules Covered:** BR-010 (SIS ID format), BR-011 (name forms),
BR-012 (LMS email source), BR-017 (join date display format)

#### User Interface

**Screen:** confirmation screen (green-screen title: '     Create Teacher LMS
User Recor- d     ', DDS record format: SCRN2). Rows 4-15 show, read-only:
Teacher Number (5 digits) and full name (yellow) on row 4; Teacher Join Date
(day/month/year) on row 6; Teacher SIS ID (30 characters, pink) on row 9;
Teacher Email (80 characters, green) on row 12; Teacher LMS Email (80
characters, pink) on row 15. Row 20 is the red message line. Row 22 lists
"Cmd 01 = Return" and "Cmd 07 = Accept".

---

### US-004 | Create the Teacher LMS User Record

**As a** School Administrator,
**I want to** create the teacher's LMS User record with one key press after
reviewing the details,
**so that** the teacher is registered in the LMS user library and ready to be
handed to the LMS.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I confirm the details and press Cmd07 (Accept) on the confirmation
  screen: the system writes a new LMS User record with user type 'Teacher',
  status 'ADD', the teacher number, the next sequence number, the teacher's
  first/last/full names, the SIS ID, the LMS email, and the creation time.
- Given the record is created: the creation date is set to the NEXT day (a
  known quirk of the current system) and no created-by user is recorded.
- Given the creation succeeds: I return to the entry screen and the message
  "Teacher LMS record created successfully." is displayed (on the red message
  line).
- Given the creation succeeds: the teacher number field is not cleared, so
  creating the next teacher requires entering a new number first.

**Business Rules Covered:** BR-009 (record contents and sequence), BR-010 (SIS
ID), BR-011 (names), BR-012 (LMS email), BR-013 (success message), BR-014
(creation only)

#### User Interface

No screen is shown for the write itself. The result appears as the message on
the entry screen (SCRN1, row 20).

---

### US-005 | Prevent Duplicate Teacher LMS User Records

**As a** School Administrator,
**I want to** be stopped if the teacher already has an active LMS User record,
or if the LMS email is already in use by another active record,
**so that** the LMS user library never contains conflicting entries for the
same teacher or the same email.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the teacher already has an LMS User record with status 'ADD' and a
  blank reset field: pressing Cmd07 on the confirmation screen shows "Teacher
  LMS user alreay created." and I stay on the confirmation screen; nothing is
  written.
- Given the teacher's LMS email already appears on an existing LMS User record
  with status 'ADD' and a blank reset field: pressing Cmd07 shows "LMS email
  already exist in LMS user record." and I stay on the confirmation screen;
  nothing is written.
- Given an existing record for the teacher has a reset value or a status other
  than 'ADD': creation is allowed and a new 'ADD' record is written.
- Given the same LMS email is used by a record that has been reset or is not in
  'ADD' status: creation is allowed.

**Business Rules Covered:** BR-007 (one active ADD record per teacher), BR-008
(LMS email uniqueness)

**Note for Business Owners:** There is no way to undo or correct a record once
created from this module (BR-014); the only guard against a wrong entry is to
catch it before pressing Cmd07 on the confirmation screen.

#### User Interface

Errors appear on the confirmation screen (SCRN2) message line (row 20); the
user stays on that screen until they press Cmd01 to return to the entry screen.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware
of these when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No in-program access check | Access relies on the calling menu and IBM i object authority only. | US-001 |
| Creation date is the next day | Records carry tomorrow's date as the creation date. | US-004 |
| No created-by audit | Who created a record cannot be determined from the record. | US-004 |
| No undo | Mistaken creations cannot be edited or cancelled from this module. | US-004, US-005 |
| Login field value ambiguous | The exact value written to the LMS login field (SLSLOG) is Unable to determine from source code (active LMS email or blank); confirm on the live system. | US-004 |
| Duplicate check ignores reset records | A teacher with a previous reset/non-ADD record can be created again. | US-005 |
| Sequence number collision risk | The next sequence number is computed once at program start; concurrent sessions can compute the same number. | US-004 |
| Success shown on the red error line | The success message uses the error line and can be mistaken for a failure. | US-004 |
| Teacher number not cleared after success | Re-pressing Accept re-runs the flow for the same teacher and shows the duplicate error. | US-004 |
| Shared date utilities not staged | DAT508, DAT505, DATCHG, DATE02 are not staged; the next-day algorithm is confirmed only by the subroutine name and comment. | US-004 |
| Menu not confirmed | The calling menu and option number are Unable to determine from source code. | US-001 |

---

## Considerations for Modernisation

1. **Add an explicit access check** (or document and enforce the menu-level
   restriction) so who can create LMS user records is auditable.

2. **Set the creation date to the actual creation day** and record who created
   the record.

3. **Add a guarded cancel/void function** so mistaken creations can be
   corrected within the application.

4. **Decide the policy for reset/non-ADD records** and make the duplicate check
   explicit (block, warn, or re-use the old record).

5. **Generate the sequence number at write time** to prevent collisions.

6. **Use a success line for the success message**, and clear the teacher number
   after a successful creation.

7. **Consolidate the shared date utilities** into one built-in date service.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SLM302_Create_Teacher_LMS_User_Record\SLM302FM.DSPF*

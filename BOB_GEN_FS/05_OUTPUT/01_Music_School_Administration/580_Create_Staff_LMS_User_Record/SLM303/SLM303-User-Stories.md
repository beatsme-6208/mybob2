# Create Staff LMS User Record
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Create Staff
LMS User Record module (SLM303) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners, and testers can review them without
needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so
that I get a business outcome. Acceptance criteria describe what must be true
for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Create Staff LMS User Record |
| Module No | S580 |
| Primary Program | SLM303 |
| Controller | None (no CLP staged) |
| Menu | Calling menu (exact menu and option: Unable to determine from source code) |
| Access Level | No in-program check; access via calling menu and IBM i object authority |
| Business Area | Music School Administration -- LMS Interface |
| Primary Users | School Administrators |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SLM303.RPG, SLM303FM.DSPF (staged); no CLP staged |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics. Each epic covers a
distinct business theme within the Create Staff LMS User Record module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Who can open this module |
| Epic 2: Finding the Staff Member | US-002 | Locating the right staff member |
| Epic 3: Creating the LMS User Record | US-003, US-004, US-005 | Reviewing, creating, and preventing duplicates |

---

## How to Access This Module

The staged entry point for this module is the program SLM303 directly. No CL
controller is staged for this module, and no authentication program call exists
in the staged entry point. Access is enforced by the calling menu and by IBM i
object authority. The exact menu and option number are not confirmed from
source code (no menu definition is staged).

| Menu | Option | Called Program |
|---|---|---|
| (Unable to determine from source code) | (Unable to determine from source code) | SLM303 |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Create Staff LMS User Record module.

---

### US-001 | Controlled Access to the Module

**As a** School Administrator,
**I want to** be able to open the Create Staff LMS User Record module from my
menu,
**so that** I can register staff members in the LMS user library.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I open the module from my calling menu, then the entry screen opens and
  I can enter a staff number.
- Given the module has no in-program authentication (no SGM580/GETUSR call in
  the staged entry point), then who can open it is controlled by the calling
  menu and by the IBM i object authority on the program and its files.
- Given I do not have authority to the program, then I cannot run it (enforced
  by the operating system, not by the application).

**Business Rules Covered:** BR-001 (no in-program authentication)

**Note for Business Owners:** Unlike the modules with a CL controller in this
batch, this module performs no user-level access check itself. If the calling
menu does not restrict the option, anyone with program authority can create LMS
user records.

#### User Interface

No screen is presented for access control. The module opens directly to the
entry screen (green-screen title: '       Create HQ LMS User Record  - ', DDS
record format: SCRN1).

---

## Epic 2: Finding the Staff Member

This epic covers how the user locates and identifies the staff member whose LMS
user record is to be created.

---

### US-002 | Find and Identify the Staff Member

**As a** School Administrator,
**I want to** enter a staff number and immediately see the staff member's name,
**so that** I am sure I am creating the record for the right person.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a staff number and press Enter or Accept: the system checks that
  the number was entered, that the staff member exists in the staff master,
  that the staff member has an email address, and that the staff member has no
  termination date; on success the staff member's name (pink) is resolved for
  display and the email is loaded for use as the LMS email.
- Given I leave the number blank and press Enter: the system shows "Staff
  number must be entered." and stays on the entry screen.
- Given I enter a number that is not in the staff master: the system shows
  "Staff number not valid." and stays on the entry screen.
- Given the staff member has no email address in the staff master: the system
  shows "Staff does not have email address." and I cannot proceed.
- Given the staff member has a termination date: the system shows "Staff
  already quited." and I cannot proceed.
- Given I do not know the staff number: there is no search popup in this
  module; I must know the staff number (a modernisation gap versus the teacher
  module, which offers Cmd02 search).

**Business Rules Covered:** BR-002 (number required), BR-003 (staff member must
exist), BR-004 (email required), BR-005 (terminated staff blocked)

#### User Interface

**Screen:** entry screen (green-screen title: '       Create HQ LMS User Record
  - ', DDS record format: SCRN1). A full-screen form (24 rows x 80 columns)
with the system name and current date/time in the header. Row 8 shows "Staff
Number.......:" + a 5-digit numeric entry field (underlined), and to its right
the resolved staff name in pink (30 characters). Row 20 is the red message
line. Row 22 lists "Cmd 01 = Return" and "Cmd 07 = Accept".

---

## Epic 3: Creating the LMS User Record

This epic covers reviewing the details, committing the creation, and the
protection against duplicates.

---

### US-003 | Review the Staff Member's LMS Details Before Creation

**As a** School Administrator,
**I want to** see a confirmation screen with the staff member's number, name,
email, join date, SIS ID, and the LMS email that will be used, before anything
is saved,
**so that** I can verify everything is correct before the record is created.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given all entry-screen validations pass and I press Cmd07 (Accept): the
  confirmation screen (SCRN2) opens showing, read-only, the staff number, name
  (yellow), staff email (green), staff join date (day-month-year), the SIS ID
  in the form SGP-H followed by the zero-padded 5-digit staff number (pink),
  and the LMS email that will be stored (pink).
- Given I am on the confirmation screen and press Cmd01: I return to the entry
  screen and nothing is created.

**Business Rules Covered:** BR-009 (SIS ID format), BR-010 (name storage),
BR-011 (LMS email source), BR-016 (join date display format)

#### User Interface

**Screen:** confirmation screen (green-screen title: '       Create HQ LMS User
Record  - ', DDS record format: SCRN2). Rows 4-15 show, read-only: Staff Number
(5 digits) and name (yellow) on row 4; Staff Email (80 characters, green) on
row 12; Staff Join Date (day/month/year) on row 6; Staff SIS ID (30 characters,
pink) on row 9; Staff LMS Email (80 characters, pink) on row 15. Row 20 is the
red message line. Row 22 lists "Cmd 01 = Return" and "Cmd 07 = Accept".

---

### US-004 | Create the Staff (HQ) LMS User Record

**As a** School Administrator,
**I want to** create the staff member's LMS User record with one key press
after reviewing the details,
**so that** the staff member is registered in the LMS user library and ready to
be handed to the LMS.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I confirm the details and press Cmd07 (Accept) on the confirmation
  screen: the system writes a new LMS User record with user type 'HQ', status
  'ADD', the staff number, the next sequence number, the staff member's name,
  the SIS ID, the staff master email as both the LMS email and the LMS login,
  and the creation time.
- Given the record is created: the creation date is set to the NEXT day (a
  known quirk of the current system, shared with the teacher module) and no
  created-by user is recorded.
- Given the record is created: the given-name field on the record is left
  blank; the staff master name is stored in the last-name and surname fields.
- Given the creation succeeds: I return to the entry screen and the message
  "Staff LMS record created successfully." is displayed (on the red message
  line).
- Given the creation succeeds: the staff number field is not cleared, so
  creating the next staff member requires entering a new number first.

**Business Rules Covered:** BR-008 (record contents and sequence), BR-009 (SIS
ID), BR-010 (name fields), BR-011 (LMS email/login), BR-012 (success message),
BR-013 (creation only)

#### User Interface

No screen is shown for the write itself. The result appears as the message on
the entry screen (SCRN1, row 20).

---

### US-005 | Prevent Duplicate Staff LMS User Records

**As a** School Administrator,
**I want to** be stopped if the staff member already has an active LMS User
record, or if the staff email is already in use by another active record,
**so that** the LMS user library never contains conflicting entries for the
same staff member or the same email.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the staff member already has an LMS User record with status 'ADD' and a
  blank reset field: the system blocks the creation and shows "Staff LMS user
  alreay created."; nothing is written.
- Given the staff member's email already appears on an existing LMS User record
  with status 'ADD' and a blank reset field: the system blocks the creation and
  shows "LMS email already exist in LMS user record."; nothing is written.
- Given an existing record for the staff member has a reset value or a status
  other than 'ADD': creation is allowed and a new 'ADD' record is written.
- Given the same email is used by a record that has been reset or is not in
  'ADD' status: creation is allowed.
- Given a conflict is found: I stay on the confirmation screen (or am sent back
  to the entry screen for an entry-stage conflict) and nothing is written.

**Business Rules Covered:** BR-006 (one active ADD record per staff member),
BR-007 (email uniqueness), BR-017 (checks run on confirmation-screen open and
on Cmd07)

**Note for Business Owners:** There is no way to undo or correct a record once
created from this module (BR-013); the only guard against a wrong entry is to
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
| No search popup | The user must know the staff number; the teacher module has Cmd02 search but this module does not. | US-002 |
| Creation date is the next day | Records carry tomorrow's date as the creation date. | US-004 |
| No created-by audit | Who created a record cannot be determined from the record. | US-004 |
| No undo | Mistaken creations cannot be edited or cancelled from this module. | US-004, US-005 |
| Given name field blank | The record's given-name field is left blank; the name is stored only in the last-name and surname fields. | US-004 |
| Duplicate check ignores reset records | A staff member with a previous reset/non-ADD record can be created again. | US-005 |
| Sequence number collision risk | The next sequence number is computed once at program start (shared space with the teacher module); concurrent sessions can compute the same number. | US-004 |
| Success shown on the red error line | The success message uses the error line and can be mistaken for a failure. | US-004 |
| Entry-flow duplicate error visibility | An entry-stage duplicate conflict returns to the entry screen, which clears the message line; the duplicate error may not be visible until the next key press. | US-005 |
| Staff number not cleared after success | Re-pressing Accept re-runs the flow for the same staff member and shows the duplicate error. | US-004 |
| Shared date utilities not staged | DAT508, DAT512, DAT505, DATCHG, DATE02 are not staged; the next-day algorithm is confirmed only by the subroutine name and comment. | US-004 |
| Menu not confirmed | The calling menu and option number are Unable to determine from source code. | US-001 |

---

## Considerations for Modernisation

1. **Add an explicit access check** (or document and enforce the menu-level
   restriction) so who can create LMS user records is auditable.

2. **Set the creation date to the actual creation day** and record who created
   the record.

3. **Add a guarded cancel/void function** so mistaken creations can be
   corrected within the application.

4. **Store the staff name in the given-name field as well**, for consistency
   with teacher records and downstream reports.

5. **Decide the policy for reset/non-ADD records** and make the duplicate check
   explicit (block, warn, or re-use the old record).

6. **Generate the sequence number at write time** to prevent collisions.

7. **Use a success line for the success message**, ensure the entry-flow
   duplicate error is visible, and clear the staff number after a successful
   creation.

8. **Add a search popup for the staff number** to match the teacher module's
   Cmd02 experience.

9. **Consolidate the shared date utilities** into one built-in date service.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SLM303_Create_Staff_LMS_User_Record\SLM303FM.DSPF*

# Teacher MOE Registration Maint
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher MOE
Registration Maintenance module (STC531CL/STC531) from the perspective of the people who
use it. Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher MOE Registration Maint |
| Primary Program | STC531 |
| Controller | STC531CL |
| Menu | Music School Administration -- Teacher (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher |
| Primary Users | Teacher administration users, Education department users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC531CL.CLP, STC531.RPG, STC531FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics. Each epic covers a distinct
business theme within the Teacher MOE Registration Maintenance module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Finding Records | US-002, US-006 | Browsing and searching MOE registration records |
| Epic 3: Maintaining MOE Registrations | US-003, US-004 | Creating and accepting MOE registrations |
| Epic 4: Reporting | US-005 | Producing the printed listing |

---

## How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu.
Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher | (option number not confirmed from source) | STC531CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Teacher MOE Registration Maintenance module and
what happens when access is verified before the screen appears.

---

### US-001 | Secure Access to Teacher MOE Registration Maintenance

**As a** Teacher Administration user,
**I want to** be sure that only authorised staff can open the Teacher MOE Registration
Maintenance module,
**so that** MOE registration data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity against
  the list of registered School Users, then only users with a School User account and
  access level 1 or higher are allowed in. Everyone else is turned away before the screen
  is shown.
- Given an authorised user passes the access check, then the entry screen (SCRN1) opens and
  the user can proceed.
- Given an unauthorised user attempts to open the module, then the screen never appears and
  the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required), BR-002 (minimum access level 1
applies)

**Key Dependency:** Requires the School User register (maintained elsewhere in the system)
to contain up-to-date user accounts and access levels.

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (green-screen title: 'Teacher MOE Registration Maintenance', DDS record
format: SCRN1)

---

## Epic 2: Finding Records

This epic covers how a user locates MOE registration records to work with.

---

### US-002 | Browse MOE Registration Records

**As a** Teacher Administration user,
**I want to** page through all MOE registration records using the roll keys,
**so that** I can review registrations and note down the details for a teacher, school,
and course.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press the Roll-Up key on the entry screen: the next MOE registration is loaded
  and the screen shows the teacher number and name, the course number, short name, and
  description, the school number and name, and the MOE effective date in DD/MM/YYYY format.
- Given I press the Roll-Down key: the previous record is loaded the same way.
- Given I roll past the last record forward: the list wraps around to the first record.
- Given I roll past the first record backward: the list wraps around to the last record.
- Given a reference record (teacher, course, or school) cannot be found while browsing: the
  corresponding name field is left blank and no error is shown.
- Given I press the Return key at any time: the module closes and I return to the menu.

**Business Rules Covered:** BR-014 (roll keys wrap at both ends), BR-018 (best-effort name
resolution during browse)

#### User Interface

**Screen:** Teacher MOE Registration Maintenance (green-screen title: 'Teacher MOE
Registration Maintenance', DDS record format: SCRN1). A 24x80 form with the system name in
the header and the current date and time in the top right. Entry fields: Teacher Number
(row 7), Course Short Name (row 9), Str/School Number (row 11), MOE Effective Date (row
13). Display fields: Teacher Name (row 7), Course Description (row 9), Course Number (row
10), School Name (row 11). Action keys: Cmd01 Return, Cmd03 Srch Tchr MOE, Cmd04 Srch
Tchr, Cmd05 Print, Cmd07 Accept, Cmd09 Add, plus the Roll keys.

---

### US-006 | Search an MOE Registration or a Teacher

**As a** Teacher Administration user,
**I want to** look up an MOE registration or a teacher from a search screen instead of
remembering the numbers,
**so that** I can quickly load a record and continue working on it.

**Priority:** P1 -- Should Have | **Confidence:** Medium (search program STC533 not
available in staging; STC501 is staged)

#### Acceptance Criteria

- Given I press Cmd03 (Srch Tchr MOE): the MOE registration search program (STC533) opens,
  pre-filled with the teacher, school, course, and MOE date currently on the entry screen.
- Given I pick an MOE registration in the search: the add flag is cleared and the picked
  record is handed to the maintenance program (STC532) immediately as an update -- no
  further confirmation and no field validation is performed in this module before the
  save.
- Given I cancel the MOE search without picking anything: all entry fields (teacher,
  school, course, MOE date and the looked-up names) are cleared and I return to the
  empty entry screen.
- Given I press Cmd04 (Srch Tchr): the teacher search program (STC501) opens.
- Given I pick a teacher in the search: the Teacher Number on the entry screen is filled
  and the entry screen is re-displayed; I then complete the other fields and use Enter or
  Cmd07 as normal.
- Given I cancel the teacher search without picking anything: the program continues with
  the Teacher Number still zero, so the "Teacher Number cannot be zero !" validation error
  is shown on the entry screen.

**Business Rules Covered:** BR-016 (MOE search pick re-saves the record), BR-016A (teacher
search fills the Teacher Number)

**Note for Business Owners:** picking a record in the Cmd03 search saves it right away.
The search layout and search criteria of STC533 are Unable to determine from source code
(STC533 not staged).

#### User Interface

**Screen:** Teacher MOE Registration Maintenance (DDS record format: SCRN1). The 'Cmd 03
= Srch Tchr MOE' and 'Cmd 04 = Srch Tchr' action keys are shown at row 23. Each opens its
own search screen (STC533 / STC501).

---

## Epic 3: Maintaining MOE Registrations

This epic covers creating new MOE registrations and accepting (re-saving) existing ones.

---

### US-003 | Add a New MOE Registration

**As a** Teacher Administration user,
**I want to** register a teacher's MOE course registration for a school and a course with
an effective date,
**so that** the registration is recorded in the system.

**Priority:** P0 -- Must Have | **Confidence:** Medium (behaviour of the save program STC532
not available in staging)

#### Acceptance Criteria

- Given I press Cmd09 (Add) on the entry screen: the entry is passed to the maintenance
  program (STC532) with an "add" flag together with the teacher number, school number,
  course number, MOE effective date, and my user identity.
- Given the add completes: all screen fields are cleared and I return to the entry screen
  to enter the next registration.
- Given I press Cmd09 without filling in the fields: the module performs no validation
  itself; whatever checking happens is done inside the maintenance program (STC532), whose
  source is not available: Unable to determine from source code.

**Business Rules Covered:** BR-012 (add path performs no in-module validation), BR-013
(save processing delegated to STC532)

**Important Note for Business Owners:** the Add path is the only way to create a new
registration, and it is the path with the least checking in this module.

#### User Interface

**Screen:** Teacher MOE Registration Maintenance (DDS record format: SCRN1). The 'Cmd 09 =
Add' action key is shown in red at row 23, column 58. The user fills in Teacher Number,
Course Short Name, Str/School Number, and MOE Effective Date, then presses Cmd09.

---

### US-004 | Accept an Existing MOE Registration With Full Validation

**As a** Teacher Administration user,
**I want to** accept a MOE registration entry with the system checking every field against
the master data,
**so that** only complete and correct registrations are saved.

**Priority:** P0 -- Must Have | **Confidence:** High (for the checks performed in this
module); Medium (for the final save, delegated to STC532)

#### Acceptance Criteria

- Given I enter a valid teacher, course short name, school, and MOE effective date for a
  registration that already exists, when I press Cmd07 (Accept): the system checks, in
  order, that the teacher number is not zero and exists; the course short name is not blank
  and exists; the school number is not zero and exists; the MOE effective date is present
  and is a valid calendar date; and that the MOE registration record exists for the
  teacher + school + course + effective date combination.
- Given any check fails: the specific error message is shown and I stay on the entry
  screen to correct the entry.
- Given the MOE registration record does not exist for my combination: the system shows
  "Teacher MOE record not exist, please check !" -- I cannot create a new record with
  Cmd07; I must use Cmd09 (Add).
- Given all checks pass and I press Cmd07: the entry is passed to the maintenance program
  (STC532) as an update, the screen is cleared, and I return to the entry screen.
- Given I press plain Enter instead of Cmd07: the same validations run (so I can see the
  resolved names), but nothing is saved.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006, BR-007, BR-008, BR-009, BR-010,
BR-011, BR-013, BR-017

#### User Interface

**Screen:** Teacher MOE Registration Maintenance (DDS record format: SCRN1). The 'Cmd 07 =
Accept' action key is shown in red at row 23. Error messages appear on row 19, and the
field at fault is highlighted.

---

## Epic 4: Reporting

This epic covers how staff produce the printed MOE registration listing.

---

### US-005 | Print the MOE Registration Listing

**As a** Teacher Administration user or Manager,
**I want to** produce a printed listing of the MOE registrations,
**so that** management can review the registrations on paper.

**Priority:** P2 -- Nice to Have | **Confidence:** Low (listing program STC534 not staged)

#### Acceptance Criteria

- Given I press Cmd05 (Print) on the entry screen: the system submits the listing program
  (STC534) to run as a background batch job.
- Given the job is submitted: I do not have to wait for it to finish and I return to the
  entry screen immediately.
- Given the report runs: its contents and layout are defined in the listing program
  (STC534): Unable to determine from source code (STC534 not staged).

**Business Rules Covered:** BR-015 (batch print submits STC534 via SBMPGM)

**Note for Business Owners:** the print function depends on the shared batch submission
utility (SBMPGM) and the listing program STC534. If either is unavailable in the target
environment, the print function will not work.

#### User Interface

**Screen:** Teacher MOE Registration Maintenance (DDS record format: SCRN1). The 'Cmd 05 =
Print' action key is shown at row 23, column 2.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these
when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No validation on the add path | Cmd09 passes the entry straight to the save program without checking it in this module. The save program's own checks are unknown (not staged). | US-003 |
| Accept cannot create records | Cmd07 requires the record to already exist, so creation is only possible via Cmd09 -- the path with the least checking. | US-004 |
| Search pick bypasses validation | Pressing Cmd03 and picking an MOE record saves it straight away as an update, with no field validation in this module. The checks (if any) that then run are inside STC532, which is not staged. | US-006 |
| Save and print programs missing from source staging | STC532, STC533, and STC534 have no staged source. Their exact behaviour cannot be documented or re-implemented from the staged library alone. | US-003, US-004, US-005 |
| Primary file layout unknown | The STCMOE file definition is not staged, so the complete record layout and key cannot be confirmed for migration. | US-002, US-004 |
| Minimum access level hardcoded | The required access level is set in the controller program source. Changing it requires a code change and recompile. | US-001 |

---

## Considerations for Modernisation

1. **Run the full validation on the add path as well.** The Cmd09 path should perform the
   same reference and date checks as Cmd07 before handing the record over for saving.

2. **Unify create and update.** A single save operation with create-or-update semantics
   would remove the confusing split between Cmd07 (update only) and Cmd09 (create only).

3. **Add confirmation or validation to the search-pick save.** A Cmd03 pick re-saves the
   picked MOE record as an update with no validation in this module. A modern system
   should validate (or at least confirm) before persisting.

4. **Make the access level configurable.** Move the minimum access level from the
   controller source into a security configuration table.

5. **Use native date handling.** Replace the shared date utilities (DATE10, DAT507,
   SGM525) with built-in date types and functions.

6. **Recover or rebuild the missing programs.** STC532 (save), STC533 (search), and STC534
   (print) must be located or rewritten before any migration can guarantee identical
   behaviour.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC531_Teacher_MOE_Registration_Maintenance\STC531FM.DSPF*

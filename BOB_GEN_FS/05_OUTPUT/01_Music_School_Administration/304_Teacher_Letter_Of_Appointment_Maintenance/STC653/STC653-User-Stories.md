# Teacher Letter Of Appointment Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Letter Of
Appointment Maintenance module (STC653CL/STC653) from the perspective of the people
who use it. Stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners, and testers can review them without needing to
understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story
to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Letter Of Appointment Maintenance |
| Primary Program | STC653 |
| Controller | STC653CL |
| Menu | Music School Administration -- Teacher (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher |
| Primary Users | Teacher administration users, Education department users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC653CL.CLP, STC653.RPG, STC653FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics. Each epic covers a
distinct business theme within the Teacher Letter Of Appointment Maintenance module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the module (no access check today) |
| Epic 2: Finding Records | US-002, US-006 | Browsing and searching LA records |
| Epic 3: Maintaining Records | US-003, US-004, US-005 | Creating, updating, and deleting LA records |
| Epic 4: Reporting | US-007 | Producing the printed listing |

---

## How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu.
There is no School User access check for this module (see US-001 and Known Gaps).

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher | (option number not confirmed from source) | STC653CL |

---

## Epic 1: Access

This epic covers how the module is opened. It records the current behaviour, which
differs from the rest of the module family.

---

### US-001 | Open The Module

**As a** user with access to the Teacher menu,
**I want to** open Teacher Letter Of Appointment Maintenance directly from the menu,
**so that** I can work with LA records without an extra access step.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the entry screen (SCRN1) opens
  immediately with blank fields -- the controller calls the main program directly
  with a zero teacher number and zero effective date.
- Given I open the module, when the system determines the user number that will be
  stamped on writes, then it uses the internal user number of my Menu User Preference
  record; if no such record exists for my user ID, the number used is zero.
- **Current-state note:** there is no School User access check (no minimum access
  level) for this module. Any user who can reach the menu option can open it.

**Business Rules Covered:** BR-001 (no access gate), BR-002 (audit user number from
Menu User Preference)

**Key Dependency:** Requires the Menu User Preference register to contain a record
for the user, otherwise the audit stamp is user number 0.

#### User Interface

No screen is presented during start-up. (green-screen titles: ' Maintain Teacher
Letter Of Appointment ', DDS record formats: SCRN1, SCRN2)

---

## Epic 2: Finding Records

This epic covers how a user locates letter-of-appointment records to work with.

---

### US-002 | Browse LA Records

**As a** Teacher Administration user,
**I want to** page through all letter-of-appointment records using the roll keys,
**so that** I can review appointments and note down the details for a teacher and an
effective date.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press the Roll-Up key on the entry screen: the next record is loaded and
  the screen shows the teacher number and name and the effective date in DD/MM/YYYY
  format.
- Given I press the Roll-Down key: the previous record is loaded the same way.
- Given I roll past the last record forward: the list wraps around to the first
  record.
- Given I roll past the first record backward: the list wraps around to the last
  record.
- Given the teacher record cannot be found while browsing: the name fields are left
  blank and no error is shown.
- Given I press the Return key at any time: the module closes and I return to the
  menu.

**Business Rules Covered:** BR-019 (roll keys wrap at both ends), BR-024 (best-effort
name resolution during browse)

#### User Interface

**Screen:** Maintain Teacher Letter Of Appointment, part 1 (green-screen title:
' Maintain Teacher Letter Of Appointment ', DDS record format: SCRN1). A 24x80 form
with the system name in the header and the current date and time in the top right.
Entry fields: Teacher Number (row 6), Effective Date (row 8). Display fields:
Teacher Name (row 6). Action keys: Cmd01 Return, Cmd03 Srch Letter Appointment,
Cmd04 Srch Tchr, Cmd05 Print, Cmd07 Accept, Cmd09 Add, plus the Roll keys.

---

### US-006 | Search An LA Record Or A Teacher

**As a** Teacher Administration user,
**I want to** look up a letter of appointment or a teacher from a search screen
instead of remembering the numbers,
**so that** I can quickly load a record and continue working on it.

**Priority:** P1 -- Should Have | **Confidence:** High (both search programs staged)

#### Acceptance Criteria

- Given I press Cmd03 (Srch Letter Appointment) on the entry screen: the LA search
  program (STC654) opens in maintenance mode, pre-filled with the teacher and
  effective date currently on screen.
- Given I pick a record in the search: the record goes straight to the maintenance
  screen (SCRN2) in update mode, ready for review; nothing is saved yet -- I must
  press Cmd07 there to save any change.
- Given I cancel the search without picking anything: the search screen re-opens (I
  am not returned to the entry screen).
- Given I press Cmd04 (Srch Tchr) on the entry screen: the teacher search program
  (STC501) opens.
- Given I pick a teacher in the search: the Teacher Number is filled (with the name,
  joined date, and quit date) and the entry screen re-displays.
- Given I am on the maintenance screen completing a new record (Add mode) and press
  Cmd04 (Srch Tchr): the same teacher search opens and fills the Teacher Number.

**Business Rules Covered:** BR-021 (search behaviour, 'M' maintenance flag, cancel
re-prompts the search)

**Note for Business Owners:** unlike a plain browse, an LA-search pick lands directly
on the full maintenance screen with the audit lines visible.

#### User Interface

**Screen:** Maintain Teacher Letter Of Appointment (DDS record formats: SCRN1 /
SCRN2). The 'Cmd 03 = Srch Letter Appointment' key is shown on SCRN1 at row 23; the
'Cmd 04 = Srch Tchr' key is shown on SCRN1 at row 22 and on SCRN2 at row 22 in Add
mode. Each opens its own search screen (STC654 / STC501).

---

## Epic 3: Maintaining Records

This epic covers creating, updating, and deleting letter-of-appointment records.

---

### US-003 | Add A New Letter Of Appointment

**As a** Teacher Administration user,
**I want to** record a new letter of appointment for a teacher,
**so that** the teacher's appointment history and teaching hours are on record.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 (Add) on the entry screen: the screen clears and the
  maintenance screen opens in Add mode with empty fields; the Teacher Number and the
  Effective Date are editable (and I can use Cmd04 to pick a teacher); the audit
  lines are hidden.
- Given I enter a teacher, a valid effective date, and press Cmd07 (Accept): the
  system checks that the teacher exists, the effective date is a valid calendar date
  in the allowed year range, the record does not already exist, and the teacher has
  no active (open-ended) LA record.
- Given I leave the End Date blank: the record is stored as open-ended (active).
- Given I enter an End Date: it must be a valid date and on or after the effective
  date, otherwise "End date must be in DDMMYYYY format." / "End date must be >=
  effective date." is shown.
- Given I enter an LA Signed Date: it must be a valid date and strictly before the
  End Date (a blank End Date is treated as the far future).
- Given I enter teaching hours: peak hours and non-peak hours must each be at most 60,
  at least one of them must be non-zero, and their total must not exceed 60.
- Given all checks pass and my new period does not overlap another LA period of the
  same teacher: a new record is written with the creating user, date, and time
  stamped on it, the screen clears, and I return to the entry screen.
- Given the record already exists: "Teacher's letter of appointment record already
  exist." is shown and nothing is saved.
- Given the teacher already has an active (open-ended) LA record: "Teacher has active
  LA record. Not allow to add new rec." is shown and nothing is saved.
- Given my new period overlaps another LA period of the same teacher: "Teacher's LA
  active period clashes with other rec." is shown and nothing is saved.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006, BR-009, BR-010, BR-011,
BR-012, BR-013, BR-014, BR-015, BR-016, BR-017, BR-022, BR-023

#### User Interface

**Screen:** Maintain Teacher Letter Of Appointment (DDS record format: SCRN2). The
'Cmd 09 = Add' action key is shown at row 23, column 65 on SCRN1. On SCRN2 in Add
mode, the 'Cmd 04 = Srch Tchr' key is available, the 'Cmd 24 = Delete' key is
hidden, and the error line is at row 20.

---

### US-004 | Update A Letter Of Appointment

**As a** Teacher Administration user,
**I want to** change the end date, the signed date, or the teaching hours of an
existing LA record,
**so that** the appointment record stays accurate as the teacher's situation changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I load an existing record (via entry screen Accept or an LA search pick): the
  maintenance screen shows the full record including the teacher's joined and quit
  dates, the creation audit (user, date, time) and the last-update audit (user,
  date, time); the Teacher Number and the Effective Date are displayed but cannot be
  edited.
- Given I change the End Date, the LA Signed Date, or the hours and press Cmd07
  (Accept): the changed values and the updating user, date, and time are saved, the
  screen clears, and I return to the entry screen.
- Given I change the values so that the period would now overlap another LA period of
  the same teacher: "Teacher's LA active period clashes with other rec." is shown
  and nothing is saved.
- Given I enter an End Date earlier than the effective date, an invalid date, a
  signed date on or after the end date, or hours that break the 60-hour rules: the
  corresponding error message is shown and nothing is saved.
- Given I press plain Enter instead of Cmd07: the validations run (so I can see any
  error) but nothing is saved.

**Business Rules Covered:** BR-004, BR-008, BR-010, BR-012, BR-013, BR-014, BR-015,
BR-016, BR-017, BR-023

#### User Interface

**Screen:** Maintain Teacher Letter Of Appointment, part 2 (DDS record format:
SCRN2). The 'Cmd 07 = Accept' action key is shown in pink at row 23. The error
message appears on row 20, and the field at fault is highlighted.

---

### US-005 | Delete A Letter Of Appointment

**As a** Teacher Administration user,
**I want to** remove an LA record that was entered in error,
**so that** the appointment history does not carry incorrect records.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I am on the maintenance screen for an existing record (update mode) and press
  Cmd24 (Delete): if the record still exists for the teacher + effective date key, it
  is deleted immediately and I return to the entry screen.
- Given the record no longer exists when I press Cmd24: nothing is deleted and the
  maintenance screen stays displayed.
- **Current-state note:** there is no confirmation prompt before deletion; the record
  is removed permanently.

**Business Rules Covered:** BR-018 (delete allowed, no confirmation)

**Note for Business Owners:** unlike the Teacher Contract module, deletion was never
removed from this module. Business owners should confirm whether a confirmation step
or an audit of deletions is needed.

#### User Interface

**Screen:** Maintain Teacher Letter Of Appointment, part 2 (DDS record format:
SCRN2). The 'Cmd 24 = Delete' action key is shown in red at row 22, column 65, and
is only available for an existing (update-mode) record.

---

## Epic 4: Reporting

This epic covers how staff produce the printed LA listing.

---

### US-007 | Print The LA Listing

**As a** Teacher Administration user or Manager,
**I want to** produce a printed listing of the letter-of-appointment records,
**so that** management can review the appointments on paper.

**Priority:** P2 -- Nice to Have | **Confidence:** Low (listing program STC655CL not
staged)

#### Acceptance Criteria

- Given I press Cmd05 (Print) on the entry screen: the listing program (STC655CL) is
  started in the foreground; I must wait for it to finish before the entry screen
  re-displays.
- Given the listing runs: its contents and layout are defined in the listing program
  (STC655CL): Unable to determine from source code (STC655CL not staged).

**Business Rules Covered:** BR-020 (foreground listing call)

**Note for Business Owners:** unlike the sibling modules, this print function does
not run in the background; the user's session is tied up while the listing runs.

#### User Interface

**Screen:** Maintain Teacher Letter Of Appointment (DDS record format: SCRN1). The
'Cmd 05 = Print' action key is shown at row 23, column 39.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of
these when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No access check | This module has no School User gate; anyone who can reach the menu option can add, update, and delete records. | US-001, US-003, US-004, US-005 |
| Audit can be user 0 | Without a Menu User Preference record for the OS user, writes are stamped with user number 0 and cannot be attributed. | US-003, US-004 |
| Delete without confirmation | A mistaken Cmd24 removes the record permanently; there is no confirmation prompt. | US-005 |
| Listing program missing from source staging | STC655CL has no staged source. Its exact behaviour cannot be documented or re-implemented from the staged library alone. | US-007 |
| Print blocks the user | The listing runs in the foreground; the user waits for it to finish. | US-007 |
| Primary file layout unknown | The STCLAP file definition is not staged, so the complete record layout and keys cannot be confirmed for migration. | US-002, US-003, US-004 |

---

## Considerations for Modernisation

1. **Add the missing access gate.** SGM580 with a minimum access level in the
   controller, matching the rest of the module family.

2. **Guarantee a reliable audit user.** Never stamp writes with user number 0; fall
   back to a defined "unknown" value with an alert, or block the write.

3. **Add a delete confirmation.** A confirmation step or a soft-delete with an audit
   log would protect against accidental deletion.

4. **Recover or rebuild the missing artifacts.** STC655CL (print) and the STCLAP file
   definition must be located or rebuilt before any migration can guarantee identical
   behaviour.

5. **Move the listing to batch.** A background-submitted listing would restore parity
   with the sibling modules and stop blocking the user.

6. **Use native date handling.** Replace the shared date utilities (DAT507, DAT508,
   DAT506, SGM525) with built-in date types and functions.

7. **Make the hours limits configurable.** The 60-hour limits are hardcoded; a
   configuration value would adapt to business changes without a code change.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC653_Teacher_Letter_Of_Appointment\STC653FM.DSPF*

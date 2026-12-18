# Teacher Contract Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Contract
Maintenance module (STC521CL/STC521) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story
to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Contract Maintenance |
| Primary Program | STC521 |
| Controller | STC521CL |
| Menu | Music School Administration -- Teacher (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher |
| Primary Users | Teacher administration users, Education department users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC521CL.CLP, STC521.RPG, STC521FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics. Each epic covers a
distinct business theme within the Teacher Contract Maintenance module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Finding Records | US-002, US-005 | Browsing and searching contract records |
| Epic 3: Maintaining Contracts | US-003, US-004 | Creating contracts and ending them |
| Epic 4: Reporting | US-006 | Producing the printed listing |

---

## How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu.
Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher | (option number not confirmed from source) | STC521CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Teacher Contract Maintenance module and what
happens when access is verified before the screen appears.

---

### US-001 | Secure Access to Teacher Contract Maintenance

**As a** Teacher Administration user,
**I want to** be sure that only authorised staff can open the Teacher Contract
Maintenance module,
**so that** teacher contract data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users, then only users with a School User
  account and access level 1 or higher are allowed in. Everyone else is turned away
  before the screen is shown.
- Given an authorised user passes the access check, then the entry screen (SCRN1)
  opens and the user can proceed.
- Given an unauthorised user attempts to open the module, then the screen never
  appears and the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required), BR-002 (minimum access
level 1 applies)

**Key Dependency:** Requires the School User register (maintained elsewhere in the
system) to contain up-to-date user accounts and access levels.

#### User Interface

No screen is presented during the access check. The check runs silently before any
screen is displayed. (green-screen title: 'Maintain Teacher Contract', DDS record
formats: SCRN1, SCRN2)

---

## Epic 2: Finding Records

This epic covers how a user locates teacher contract records to work with.

---

### US-002 | Browse Teacher Contract Records

**As a** Teacher Administration user,
**I want to** page through all teacher contract records using the roll keys,
**so that** I can review contracts and note down the details for a teacher, contract
type, and start date.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press the Roll-Up key on the entry screen: the next contract is loaded and
  the screen shows the teacher number and name, the contract type and description, and
  the contract start date in DD/MM/YYYY format.
- Given I press the Roll-Down key: the previous record is loaded the same way.
- Given I roll past the last record forward: the list wraps around to the first
  record.
- Given I roll past the first record backward: the list wraps around to the last
  record.
- Given a reference record (teacher or contract type) cannot be found while browsing:
  the corresponding name field is left blank and no error is shown.
- Given I press the Return key at any time: the module closes and I return to the
  menu.

**Business Rules Covered:** BR-017 (roll keys wrap at both ends), BR-022 (best-effort
name resolution during browse)

#### User Interface

**Screen:** Maintain Teacher Contract, part 1 (green-screen title: 'Maintain Teacher
Contract', DDS record format: SCRN1). A 24x80 form with the system name in the header
and the current date and time in the top right. Entry fields: Teacher Number (row 8),
Contract Type (row 10), Contract Start Date (row 12). Display fields: Teacher Name
(row 8), Contract Description (row 10). A red '?' hint sits beside the Contract Type
field. Action keys: Cmd01 Return, Cmd03 Srch Tchr Contract, Cmd04 Srch Tchr, Cmd05
Print, Cmd07 Accept, Cmd09 Add, plus the Roll keys.

---

### US-005 | Search a Contract or a Teacher

**As a** Teacher Administration user,
**I want to** look up a teacher contract or a teacher from a search screen instead of
remembering the numbers,
**so that** I can quickly load a record and continue working on it.

**Priority:** P1 -- Should Have | **Confidence:** High (both search programs staged)

#### Acceptance Criteria

- Given I press Cmd03 (Srch Tchr Contract) on the entry screen: the teacher contract
  enquiry program (STC524) opens, pre-filled with the teacher, contract type, and
  start date currently on screen.
- Given I pick a contract in the search: the record goes straight to the maintenance
  screen (SCRN2) in update mode, ready for review; nothing is saved yet -- I must
  press Cmd07 there to save any change.
- Given I cancel the contract search without picking anything: the entry screen
  re-displays.
- Given I press Cmd04 (Srch Tchr) on the entry screen: the teacher search program
  (STC501) opens.
- Given I pick a teacher in the search: the Teacher Number is filled and normal
  validation continues (Enter or Cmd07).
- Given I cancel the teacher search without picking anything: the entry screen
  re-displays with the Teacher Number still empty.
- Given I am on the maintenance screen completing a new contract (Add mode) and press
  Cmd02 (Srch Tchr): the same teacher search opens and fills the Teacher Number.

**Business Rules Covered:** BR-019 (search pick goes to maintenance screen; teacher
search fills the number)

**Note for Business Owners:** unlike a plain browse, a contract-search pick lands
directly on the full maintenance screen with the audit lines visible.

#### User Interface

**Screen:** Maintain Teacher Contract (DDS record format: SCRN1 / SCRN2). The 'Cmd 03
= Srch Tchr Contract' and 'Cmd 04 = Srch Tchr' keys are shown on SCRN1 at row 22; the
'Cmd 02 = Srch Tchr' key is shown on SCRN2 at row 22 only in Add mode. Each opens its
own search screen (STC524 / STC501).

---

## Epic 3: Maintaining Contracts

This epic covers creating new teacher contracts and ending existing ones.

---

### US-003 | Add a New Teacher Contract

**As a** Teacher Administration user,
**I want to** record that a teacher holds a new contract of a given type from a start
date,
**so that** the teacher's contract history is complete and payroll can be set up
correctly.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 (Add) on the entry screen: the screen clears and the
  maintenance screen opens in Add mode with empty fields; the Teacher Number,
  Contract Type, and Contract Start Date are editable (and I can still use Cmd02 to
  pick a teacher).
- Given I enter a teacher, a valid contract type, and a valid start date, when I press
  Cmd07 (Accept): the system checks that the teacher exists, the contract type exists,
  the start date is a valid calendar date, the teacher has no active (endless) contract
  of the same type, and the new period does not overlap any existing contract of the
  same type.
- Given I leave the Contract Expired Date blank: the contract is stored as active
  (open-ended).
- Given I enter a Contract Expired Date: it must be equal to or later than the start
  date, otherwise "Expired Date must be equal or later than Start Date !" is shown.
- Given all checks pass: a new contract record is written with the creating user,
  date, and time stamped on it, the screen clears, and I return to the entry screen.
- Given the teacher already has an active contract of the same type: "Teacher Contract
  is active. Not allow to add new rec." is shown and nothing is saved.
- Given my new period overlaps an existing contract period of the same type: "Teacher
  Contract clashes with existing record." is shown and nothing is saved.
- Given the record somehow already exists when I save: "Teacher Contract record
  already eixts, <ADD> is not allowed!" is shown (spelling as in source).

**Business Rules Covered:** BR-003, BR-005, BR-006, BR-007, BR-011, BR-012, BR-013,
BR-020, BR-021

#### User Interface

**Screen:** Maintain Teacher Contract (DDS record format: SCRN2). The 'Cmd 09 = Add'
action key is shown in red at row 23, column 62 on SCRN1. On SCRN2 in Add mode, the
'Cmd 02 = Srch Tchr' key is available and the error line is at row 20.

---

### US-004 | End a Teacher Contract by Changing the Expired Date

**As a** Teacher Administration user,
**I want to** set the expired date of an existing contract,
**so that** the contract ends at the right time and the teacher's fixed pay is closed
out at the same date.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I load an existing contract (via entry screen Accept or a search pick): the
  maintenance screen shows the full record including the creating user, date, and time
  and the last updating user, date, and time; the Teacher Number, Contract Type, and
  Contract Start Date are displayed but cannot be edited.
- Given I enter a new Contract Expired Date (equal to or later than the start date)
  and press Cmd07 (Accept): the contract's end date is updated, the updating user,
  date, and time are stamped, and the screen clears back to the entry screen.
- Given I change the expired date: every fixed-pay record of that teacher whose pay
  period covers the new end date has its end date set to the same date with the
  updating user, date, and time refreshed, in the same operation.
- Given the contract I loaded has an expired date earlier than today: the maintenance
  screen is read-only -- the Accept key is not shown and no field can be edited; I can
  only go back or browse to another record.
- Given I leave the expired date unchanged: the contract is re-saved with a fresh
  update audit stamp but no date change, and no fixed-pay records are modified.
- Given I press plain Enter instead of Cmd07: the validations run (so I can see any
  error) but nothing is saved.

**Business Rules Covered:** BR-004, BR-008, BR-010, BR-012, BR-014, BR-015, BR-021

**Note for Business Owners:** the expired-date calendar check has a known defect --
the system re-checks the start date instead of the expired date, so a
calendar-impossible expired date (for example 31/02) can be stored as long as it is
not earlier than the start date.

#### User Interface

**Screen:** Maintain Teacher Contract, part 2 (DDS record format: SCRN2). The 'Cmd 07
= Accept' action key is shown in red at row 22, column 65 (hidden when the contract is
read-only). The error message appears on row 20, and the field at fault is
highlighted.

---

## Epic 4: Reporting

This epic covers how staff produce the printed teacher contract listing.

---

### US-006 | Print the Teacher Contract Listing

**As a** Teacher Administration user or Manager,
**I want to** produce a printed listing of the teacher contracts,
**so that** management can review the contracts on paper.

**Priority:** P2 -- Nice to Have | **Confidence:** Low (listing program STC523 not
staged)

#### Acceptance Criteria

- Given I press Cmd05 (Print) on the entry screen: the system submits the listing
  program (STC523) to run as a background batch job.
- Given the job is submitted: I do not have to wait for it to finish and I return to
  the entry screen immediately.
- Given the report runs: its contents and layout are defined in the listing program
  (STC523): Unable to determine from source code (STC523 not staged).

**Business Rules Covered:** BR-018 (batch print submits STC523 via SBMPGM)

**Note for Business Owners:** the print function depends on the shared batch
submission utility (SBMPGM) and the listing program STC523. If either is unavailable
in the target environment, the print function will not work.

#### User Interface

**Screen:** Maintain Teacher Contract (DDS record format: SCRN1). The 'Cmd 05 = Print'
action key is shown at row 23, column 2.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of
these when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Expired date not calendar-validated | The calendar check for the Contract Expired Date actually re-checks the start date (wrong field passed). Calendar-impossible end dates can be stored. | US-004 |
| Fixed-pay close-out rule may be broader than intended | The selection conditional has two identical branches; every pay period covering the new end date is closed at that date. Payroll owners should confirm this is the intended rule. | US-004 |
| Listing program missing from source staging | STC523 has no staged source. Its exact behaviour cannot be documented or re-implemented from the staged library alone. | US-006 |
| Primary file layouts unknown | The STCCNT and STCPYH file definitions are not staged, so the complete record layouts and keys cannot be confirmed for migration. | US-002, US-003, US-004 |
| Contract type limited to one character | Only a limited set of contract types is possible; growth requires a data change. | US-003, US-004 |
| Deletion not possible | Records cannot be deleted (removed 16 Sept 2011); only ending via the expired date is supported. Data accumulates permanently. | US-004 |
| Minimum access level hardcoded | The required access level is set in the controller program source. Changing it requires a code change and recompile. | US-001 |

---

## Considerations for Modernisation

1. **Fix the expired-date validation.** Pass the expired date to the calendar checker
   instead of the start date.

2. **Review the fixed-pay close-out rule with payroll.** Confirm whether every
   covering pay period should be closed, or only specific ones, and simplify the
   conditional accordingly.

3. **Fix the lock message wording.** The record-in-use message says "press Cmd 05" but
   Cmd05 on this screen is Print; the message should describe the actual action.

4. **Make the access level configurable.** Move the minimum access level from the
   controller source into a security configuration table.

5. **Use native date handling.** Replace the shared date utilities (DAT507, DAT508,
   SGM525) with built-in date types and functions.

6. **Recover or rebuild the missing artifacts.** STC523 (print), and the STCCNT /
   STCPYH file definitions must be located or rebuilt before any migration can
   guarantee identical behaviour.

7. **Scale the contract type field.** Replace the single-character type with a coded
   lookup that can grow beyond 36 types.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC521_Teacher_Contract_Maintenance\STC521FM.DSPF*

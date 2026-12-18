# Maintain Tchr Quit/Rejoin Remarks
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Maintain Tchr
Quit/Rejoin Remarks module (STC693CL/STC693) from the perspective of the people who
use it. Stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners, and testers can review them without needing
to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

**Scope note:** STC693 is the entry and validation half of this feature. The actual
remarks maintenance screen is owned by a second program (STC694) whose source is
not staged; US-005 marks the parts that cannot be confirmed from the staged
sources.

---

## Metadata

| Field | Value |
|---|---|
| Module | Maintain Tchr Quit/Rejoin Remarks |
| Primary Program | STC693 |
| Controller | STC693CL |
| Next Program | STC694 (remarks maintenance; source not staged) |
| Menu | Music School Administration -- Teacher (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher |
| Primary Users | Teacher administration users, Education department users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC693CL.CLP, STC693.RPG, STC693FM.DSPF (staged) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics. Each epic covers a
distinct business theme within the Maintain Tchr Quit/Rejoin Remarks module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the module (access-checked) |
| Epic 2: Finding A Teacher | US-002, US-003 | Searching and validating a teacher |
| Epic 3: Maintaining Remarks | US-004, US-005 | Opening and using the remarks maintenance screen |

---

## How to Access This Module

This module is accessed from the Teacher area of the Music School Administration
menu. Access is checked with the standard access-check program at minimum level 1;
if the check fails the user silently returns to the menu.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher | (option number not confirmed from source) | STC693CL |

---

## Epic 1: Access

This epic covers how the module is opened and the access control applied.

---

### US-001 | Open The Module

**As a** authorised teacher administration user,
**I want to** open Maintain Tchr Quit/Rejoin Remarks from the menu,
**so that** I can go on to maintain a teacher's quit/rejoin remarks.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu and my access permits it (minimum level
  1), then the entry screen (SCRN1) opens with a blank Teacher Number field, the
  system name and screen title in the header, and the current date and time in the
  top right.
- Given I select the module but my access does not permit it, then the module does
  not open and I return to the menu -- no message is shown.
- Given I open the module, when the system records who I am for later audit
  stamping by the maintenance screen, then it uses the internal user number
  returned by the access check.

**Business Rules Covered:** BR-001 (access check), BR-003 (authenticated identity
passed on), BR-012 (screen header and date/time)

#### User Interface

**Screen:** Maintain Teacher Quit/Rejoin Remarks (green-screen title:
'  Maintain Teacher Quit/Rejoin Rem-arks  ', DDS record format: SCRN1). A 24x80
form. Action keys: Cmd01 Return, Cmd02 Search Teacher, Cmd07 Accept.

---

## Epic 2: Finding A Teacher

This epic covers how a user identifies the teacher whose remarks are to be
maintained.

---

### US-002 | Search A Teacher

**As a** Teacher Administration user,
**I want to** look up a teacher from a search screen instead of remembering the
teacher number,
**so that** I can quickly bring the right teacher onto the entry screen.

**Priority:** P1 -- Should Have | **Confidence:** High (search program STC501
staged)

#### Acceptance Criteria

- Given I press Cmd02 (Search Teacher) on the entry screen: the teacher search
  program (STC501) opens.
- Given I pick a teacher in the search: the Teacher Number is filled and the
  teacher's name is resolved; the system then checks that the teacher has a
  Quit/Rejoin Remarks record (the same checks as direct entry).
- Given I cancel the search without picking anything: the entry screen
  re-displays with the Teacher Number unchanged (the search is not re-opened).
- Given I press the Return key at any time: the module closes and I return to the
  menu.

**Business Rules Covered:** BR-010 (search behaviour, cancel returns to entry
screen), BR-006 (teacher existence and name resolution)

#### User Interface

**Screen:** Maintain Teacher Quit/Rejoin Remarks (DDS record format: SCRN1). The
'Cmd 02 = Search Teacher' action key is shown at row 22, column 30. The search
opens its own screen (STC501).

---

### US-003 | Validate A Teacher For Remarks Maintenance

**As a** Teacher Administration user,
**I want** the system to check that the teacher I entered is real and has remarks
to maintain,
**so that** I do not open a maintenance screen for the wrong or an impossible
case.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a teacher number and press Enter or Cmd07, when the Teacher
  Number is blank (zero), then "Teacher Number cannot be blank !" is shown and the
  Teacher Number field is highlighted.
- Given the Teacher Number is not in the Teacher Master, then "Teacher not exist,
  please check !" is shown and the Teacher Number field is highlighted.
- Given the teacher exists but has no Quit/Rejoin Remarks record, then "Teacher
  has no Quit/Rejoin Remarks to maitain !" (spelling as in source) is shown and
  the Teacher Number field is highlighted.
- Given all checks pass: the teacher's name is displayed next to the Teacher
  Number.
- Given I press plain Enter instead of Cmd07: the checks run (so I can see any
  error) but the maintenance screen is not opened.

**Business Rules Covered:** BR-005 (number mandatory), BR-006 (teacher must
exist), BR-007 (remarks record must exist), BR-011 (screen-level errors with
field highlighting)

#### User Interface

**Screen:** Maintain Teacher Quit/Rejoin Remarks (DDS record format: SCRN1). The
Teacher Number field is at row 8, column 27 (5 digits, zero-edited, turquoise);
the Teacher Name is displayed at row 8, column 33 (pink); the error message
appears at row 19, column 11 (red).

---

## Epic 3: Maintaining Remarks

This epic covers opening and using the remarks maintenance screen. The opening
hand-off is fully documented from the staged sources; the screen itself belongs
to STC694 (not staged).

---

### US-004 | Open The Remarks Maintenance Screen

**As a** Teacher Administration user,
**I want to** open the quit/rejoin remarks maintenance screen for a validated
teacher,
**so that** I can update the teacher's remarks.

**Priority:** P0 -- Must Have | **Confidence:** High for the hand-off (the
target screen itself is not staged)

#### Acceptance Criteria

- Given I have entered or searched a teacher and all validations pass, when I
  press Cmd07 (Accept): the maintenance program (STC694) is opened, receiving the
  internal user number, the teacher number, and the teacher name.
- Given the validations do not pass: the maintenance screen is not opened and the
  relevant error is shown (see US-003).
- Given the maintenance program finishes: the entry screen of this module
  re-displays.

**Business Rules Covered:** BR-008 (Cmd07 hand-off), BR-002 (no writes in STC693)

#### User Interface

**Screen:** Maintain Teacher Quit/Rejoin Remarks (DDS record format: SCRN1). The
'Cmd 07 = Accept' action key is shown in red at row 22, column 65. The target
maintenance screen (STC694) is a separate screen: its layout is Unable to
determine from source code (STC694 not staged).

---

### US-005 | Maintain The Teacher's Quit/Rejoin Remarks

**As a** Teacher Administration user,
**I want to** change a teacher's quit/rejoin remarks on the maintenance screen,
**so that** the remarks stay accurate as the teacher's situation changes.

**Priority:** P1 -- Should Have | **Confidence:** Low (maintenance program
STC694 not staged)

#### Acceptance Criteria

- Given I am on the maintenance screen opened from this module: the screen, its
  fields, its validations, and its save behaviour are defined in the maintenance
  program (STC694): Unable to determine from source code (STC694 not staged).
- Given I save changes there, then they are written to the Quit/Rejoin Remarks
  record (STCMSA) by STC694, not by this entry module; the identity used for any
  audit stamping is the internal user number this module passed on.

**Business Rules Covered:** BR-013 (STC694 scope), BR-002, BR-003

**Note for Business Owners:** the entry module guarantees that the teacher exists
and has a remarks record before the maintenance screen opens, but the content
rules of the remarks themselves live in STC694.

#### User Interface

**Screen:** the STC694 maintenance screen -- Unable to determine from source code
(STC694 not staged).

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of
these when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Maintenance screen source missing | STC694 has no staged source; the fields, rules, and save behaviour of the remarks screen cannot be documented or re-implemented from the staged library alone. | US-004, US-005 |
| Silent access denial | A rejected user simply returns to the menu with no explanation. | US-001 |
| Record must already exist | A teacher without a remarks record cannot be opened here; the error may confuse users who expect to create the record on the spot. | US-003 |
| No browsing on the entry screen | The roll keys declared on the screen do nothing; teachers must be entered or found via search. | US-002 |
| Primary file layout unknown | The STCMSA file definition is not staged, so the complete record layout cannot be confirmed for migration. | US-005 |

---

## Considerations for Modernisation

1. **Recover or rebuild the missing artifacts.** STC694 (the maintenance screen)
   and the STCMSA file definition must be located or rebuilt before any migration
   can guarantee identical behaviour.

2. **Explain access denial.** Show a message (or the standard menu behaviour) when
   the access check rejects the user.

3. **Remove the dead roll keys or implement a browse.** The screen advertises roll
   keys that have no effect.

4. **Unify the search error path.** A picked teacher number that is missing from
   the Teacher Master should raise the same error as direct entry.

5. **Use native date handling and string concatenation.** DATE10 and the SST508
   name assembly can be replaced by built-in functionality.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC693_Maintain_Teacher_Quit_Rejoin_Remarks\STC693FM.DSPF*

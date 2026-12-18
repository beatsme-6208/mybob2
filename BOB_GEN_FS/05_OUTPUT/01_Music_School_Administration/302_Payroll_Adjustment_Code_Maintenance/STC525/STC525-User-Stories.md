# Payroll Adjustment Code Maint
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Payroll Adjustment
Code Maintenance module (STC525CL/STC525) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story
to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Payroll Adjustment Code Maint |
| Primary Program | STC525 |
| Controller | STC525CL |
| Menu | Music School Administration -- Teacher (option number not confirmed from source) |
| Access Level | Minimum level 1 (hardcoded in STC525CL) |
| Source Files | STC525CL.CLP, STC525.RPG, STC525FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics. Each epic covers a
distinct business theme within the Payroll Adjustment Code Maintenance module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Finding Codes | US-002, US-005 | Browsing and searching adjustment codes |
| Epic 3: Maintaining Codes | US-003, US-004 | Checking/accepting existing codes and adding new ones |
| Epic 4: Reporting | US-006 | Producing the printed listing |

---

## How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu.
Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher | (option number not confirmed from source) | STC525CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Payroll Adjustment Code Maintenance module
and what happens when access is verified before the screen appears.

---

### US-001 | Secure Access to Payroll Adjustment Code Maintenance

**As a** Teacher Administration user,
**I want to** be sure that only authorised staff can open the Payroll Adjustment Code
Maintenance module,
**so that** the payroll adjustment code list is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users, then only users with a School User
  account and access level 1 or higher are allowed in. Everyone else is turned away
  before the screen is shown.
- Given an authorised user passes the access check, then the entry screen (SCRN1) opens
  and the user can proceed.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required), BR-002 (minimum access
level 1 applies)

#### User Interface

No screen is presented during the access check. The check runs silently before any
screen is displayed. (green-screen title: 'Maintain Payroll Adjustment Code', DDS
record format: SCRN1)

---

## Epic 2: Finding Codes

This epic covers how a user locates adjustment codes to work with.

---

### US-002 | Browse Adjustment Codes

**As a** Teacher Administration user,
**I want to** page through all payroll adjustment codes using the roll keys,
**so that** I can review the code list and find the code I need.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press the Roll-Up key on the entry screen: the next adjustment code is loaded
  and the screen shows the 2-character code with its description.
- Given I press the Roll-Down key: the previous code is loaded the same way.
- Given I roll past the last code forward: the list wraps around to the first code.
- Given I roll past the first code backward: the list wraps around to the last code.
- Given I press the Return key (Cmd01) at any time: the module closes and I return to
  the menu.

**Business Rules Covered:** BR-008 (roll keys wrap at both ends)

#### User Interface

**Screen:** Payroll Adjustment Code Maint (green-screen title: 'Maintain Payroll
Adjustment Code', DDS record format: SCRN1). A 24x80 form with the system name in the
header and the current date and time in the top right. Entry field: Adjustment Code
(row 10, 2 characters). Display field: Description (row 10, 40 characters, blue).
Action keys: Cmd01 Return, Cmd02 Adj Code Srch, Cmd05 Print, Cmd07 Accept, Cmd09 Add
Record, plus the Roll keys.

---

### US-005 | Search for an Adjustment Code

**As a** Teacher Administration user,
**I want to** pick an adjustment code from a search screen,
**so that** I do not have to remember or roll to the exact code.

**Priority:** P2 -- Nice to Have | **Confidence:** Low (search program STC527 not
staged)

#### Acceptance Criteria

- Given I press Cmd02 (Adj Code Srch) on the entry screen: the search program (STC527)
  opens. Its layout and search criteria are defined in STC527: Unable to determine
  from source code (STC527 not staged).
- Given I cancel the search: the description on the main screen is cleared and I stay
  on the entry screen.
- Given I pick a code from the search: the code is passed to the maintenance program
  (STC529) immediately as an update (re-save) together with my user identity -- there
  is no separate confirm step on this screen. What the save changes: Unable to
  determine from source code (STC529 not staged).

**Business Rules Covered:** BR-007 (search fill and immediate non-add save)

**Note for Business Owners:** a successful search is not just a fill-in -- it triggers
the save call right away.

#### User Interface

**Screen:** Payroll Adjustment Code Maint (DDS record format: SCRN1). The 'Cmd 02 =
Adj Code Srch' label is shown at row 22. The search itself runs in a separate program
(screen not staged).

---

## Epic 3: Maintaining Codes

This epic covers checking existing codes, accepting them, and adding new codes.

---

### US-003 | Check and Accept an Existing Adjustment Code

**As a** Teacher Administration user,
**I want to** enter an adjustment code and have the system show me its description and
check it,
**so that** I can confirm the code is valid before payroll uses it.

**Priority:** P0 -- Must Have | **Confidence:** High (for the checks in this module);
Medium (for the Cmd07 save, delegated to STC529)

#### Acceptance Criteria

- Given I enter a 2-character adjustment code and press Enter: the system checks that
  the code is not blank and that it exists in the adjustment code table; when it
  exists, the description is displayed next to the code and nothing is saved.
- Given the code is blank: the system shows "Adjustment Code cannot be blank !" and
  highlights the code field.
- Given the code does not exist: the system shows "Adjustment Code not exist, please
  check !", clears the description, and highlights the code field.
- Given I press Cmd07 (Accept) with a valid code: after the same checks, the code is
  passed to the maintenance program (STC529) with a non-add (update) flag and my user
  identity. The exact effect of that update is defined in STC529: Unable to determine
  from source code (STC529 not staged).

**Business Rules Covered:** BR-003 (code not blank), BR-004 (code must exist), BR-005
(accept passes a non-add save to STC529)

#### User Interface

**Screen:** Payroll Adjustment Code Maint (DDS record format: SCRN1). The 'Cmd 07 =
Accept' action key is shown in red at row 23. Error messages appear on row 19, and the
code field is highlighted (reverse video, protected) while an error is shown.

---

### US-004 | Add a New Adjustment Code

**As a** Teacher Administration user,
**I want to** add a new payroll adjustment code with a description,
**so that** payroll can apply the new adjustment type.

**Priority:** P0 -- Must Have | **Confidence:** Low (the actual new-code entry happens
in STC529, which is not staged)

#### Acceptance Criteria

- Given I press Cmd09 (Add Record) on the entry screen: the code field on this screen
  is cleared and the maintenance program (STC529) is called immediately in add mode
  with a blank code and my user identity.
- Given STC529 runs: the new code and description are collected and saved there -- the
  layout of that entry, its validation, and its save are defined in STC529: Unable to
  determine from source code (STC529 not staged).
- Given the add flow completes: control returns to the entry screen (SCRN1).

**Business Rules Covered:** BR-006 (add clears the code and launches STC529 in add
mode)

**Important Note for Business Owners:** this screen does not ask for the new code or
description itself; the add is finished inside the maintenance program.

#### User Interface

**Screen:** Payroll Adjustment Code Maint (DDS record format: SCRN1). The 'Cmd 09 =
Add Record' action key is shown in red at row 23, column 29. The subsequent entry
happens on STC529's own screen (not staged).

---

## Epic 4: Reporting

This epic covers how staff produce the printed adjustment code listing.

---

### US-006 | Print the Adjustment Code Listing

**As a** Teacher Administration user or Manager,
**I want to** produce a printed listing of the payroll adjustment codes,
**so that** payroll and management can review the code list on paper.

**Priority:** P2 -- Nice to Have | **Confidence:** Low (listing program STC528 not
staged)

#### Acceptance Criteria

- Given I press Cmd05 (Print) on the entry screen: the system submits the listing
  program (STC528) to run as a background batch job.
- Given the job is submitted: I do not have to wait for it to finish and I return to
  the entry screen immediately.
- Given the report runs: its contents and layout are defined in the listing program
  (STC528): Unable to determine from source code (STC528 not staged).

**Business Rules Covered:** BR-009 (batch print submits STC528 via SBMPGM)

**Note for Business Owners:** the print function depends on the shared batch
submission utility (SBMPGM) and the listing program STC528.

#### User Interface

**Screen:** Payroll Adjustment Code Maint (DDS record format: SCRN1). The 'Cmd 05 =
Print' action key is shown at row 22, column 63.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of
these when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Save, search, and print programs missing from source staging | STC527, STC528, and STC529 have no staged source. Their exact screens, validations, and effects cannot be documented or re-implemented from the staged library alone. | US-003, US-004, US-005, US-006 |
| Add entry happens off-screen | Cmd09 immediately leaves this screen for STC529; the user experience of adding a code is defined by an un-staged program. | US-004 |
| Search triggers a save without confirmation | A picked code is re-saved as an update immediately, with no confirm step in this module. | US-005 |
| Record status not shown or checked | The code table has carried a record-status field since 2008, but this module neither shows nor enforces it. | US-002, US-003 |
| Primary file layout unknown | The STCRSN file definition is not staged, so the complete record layout cannot be confirmed for migration. | US-002 |
| Minimum access level hardcoded | The required access level is set in the controller program source. Changing it requires a code change and recompile. | US-001 |

---

## Considerations for Modernisation

1. **Bring the add flow onto the main screen (or fully document STC529).** Users
   should enter the new code and description on a visible screen with explicit
   validation, rather than being handed to an unseen program.

2. **Add a confirmation step after a search pick.** Re-saving a code immediately after
   picking it, without confirmation, is surprising; a review-and-accept step would be
   safer.

3. **Show and enforce the record-status field.** The 2008 status addition is invisible
   to this module; the screen should display it and block operations on inactive
   codes.

4. **Make the access level configurable.** Move the minimum access level from the
   controller source into a security configuration table.

5. **Recover or rebuild the missing programs.** STC527, STC528, and STC529 must be
   located or rewritten before any migration can guarantee identical behaviour.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC525_Payroll_Adjustment_Code_Maintenance\STC525FM.DSPF*

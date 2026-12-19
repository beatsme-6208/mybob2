# Studio/Model Availability Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Studio/Model
Availability Listing module (SXM535CL/SXM535) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Studio/Model Availability Listing |
| S No | 502 |
| Primary Program | SXM535 |
| Controller | SXM535CL |
| Menu | Music School Administration -- Examination |
| Access Level | 1 (SGM580 minimum level, hardcoded) |
| Source Files | SXM535CL.CLP, SXM535.RPG, SXM535FM.DSPF (SXM534 not staged) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 4 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the Studio/Model Availability Listing module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Selecting the School | US-002 | Locating the right school for the listing |
| Epic 3: Launching the Listing | US-003, US-004 | Confirming and tracking the listing run |

---

## How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option not confirmed from source code) | SXM535CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Studio/Model Availability Listing module and
what happens when access is verified before the screen appears.

---

### US-001 | Secure Access to Studio/Model Availability Listing

**As a** school administration user,
**I want to** be sure that only authorised staff can open the Studio/Model Availability
Listing module,
**so that** examination studio and model availability data is protected from unauthorised
users.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (minimum access level 1), then only
  authorised users are allowed in. Everyone else is turned away before the screen is
  shown, with no error message.
- Given an authorised user passes the access check and the check returned a school
  number, then the school selection screen opens with that school pre-filled and its
  short description shown.

**Business Rules Covered:** BR-001 (access check required), BR-002 (own school
pre-filled)

#### User Interface

No screen is presented during the access check. If the user passes, the school selection
screen opens immediately (green-screen title: "Printing Studio/Model Availability List",
DDS record format: SCRN1). If the user does not pass, the system returns quietly to the
calling menu.

---

## Epic 2: Selecting the School

This epic covers how the user chooses the school or store the listing will be produced
for.

---

### US-002 | Select the School to List

**As a** school administration user,
**I want to** choose the school the listing will cover -- by typing its number or using
the store search --
**so that** I can get the listing for exactly the school I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a school number that exists, then the school's short description appears
  next to the number.
- Given I press Cmd02, then a store search opens. If I select a store, its number and
  description are filled in on the screen.
- Given the store search returns nothing, then the school field is cleared.
- Given I type a number that does not exist in the school register, then "Store / School
  not exist, please check !" is shown and I stay on the screen.

**Business Rules Covered:** BR-003 (number required), BR-004 (number must exist),
BR-005 (description auto-shown), BR-006 (store search fills the number)

#### User Interface

**Screen:** Studio/Model Availability Listing (green-screen title: "Printing
Studio/Model Availability List", DDS record format: SCRN1). School/Store number entry at
row 9, column 33 (3-digit, zero-decimal), short description displayed at row 9, column 37
(blue). "To Print Listing For:" label at row 6. Action keys: Cmd01 (Return), Cmd02
(Srch Store), Cmd07 (Accept).

---

## Epic 3: Launching the Listing

This epic covers confirming the selection, the progress indication, and the hand-over to
the listing program.

---

### US-003 | Confirm the Listing and See the Progress Screen

**As a** school administration user,
**I want to** confirm my school selection and see a clear indication that the report is
being produced,
**so that** I know the listing is running and do not think the system has frozen.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 with a valid, authorised school, then the screen changes to a
  progress screen showing "Report printing in progress" and "Press <Enter> to
  continue......".
- Given the listing program finishes, then the module ends and I am returned to the
  calling menu.
- Given I press Cmd01 at any time on the selection screen, then the module ends and I
  am returned to the menu.

**Business Rules Covered:** BR-008 (listing performed by SXM534 after progress screen),
BR-010 (Cmd01 exits)

#### User Interface

**Screen:** progress screen (green-screen title: "Printing Studio/Model Availability
List", DDS record format: SCRN2). "Report printing in progress" at row 9 (red), "Press
<Enter> to continue......" at row 11 (red).

**Note for Business Owners:** the content and layout of the actual printed listing are
defined in the listing program (SXM534), whose source is not staged. Unable to determine
from source code.

---

### US-004 | Clear Error Guidance When the Request Cannot Be Processed

**As a** school administration user,
**I want to** see a clear error when my selection is incomplete, invalid, or not
authorised,
**so that** I can correct my entry instead of wondering why nothing happens.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the school number is blank and I press Cmd07, then "Store / School must not be
  blank !" is shown and the field is highlighted.
- Given the school number does not exist, then "Store / School not exist, please check !"
  is shown.
- Given the user is not authorised for the selected school, then "You are not authorised
  to access this school." is shown.

**Business Rules Covered:** BR-003, BR-004, BR-007 (per-school authority check)

**Note for Business Owners:** in the staged source the authority check is partly
commented out and the flag it tests is never assigned, so the effective runtime
behaviour of the "not authorised" message cannot be determined from the staged source.
See the Business Rules Wiki, Known Gaps.

#### User Interface

Errors appear in the red ERROR field at SCRN1 row 19 with the offending field highlighted
(reverse image + position cursor).

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these
when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Authority check partly commented out | The per-school authority check is partly commented out in the staged source and the flag it tests is never assigned. Whether unauthorised users can actually be blocked on this screen cannot be confirmed from the staged source. | US-004 |
| Listing program not staged | SXM534, which produces the actual listing, is not staged. The output of this module cannot be fully documented. | US-003 |
| One-shot module | The program ends after one listing; another school requires re-entering the module. | US-003 |
| Shared utility dependencies | Date display and store search depend on shared utility programs (DATE10, SGM526). | US-002 |

---

## Considerations for Modernisation

1. **Repair or remove the dead authority check** so the "not authorised" path is
   provably correct.
2. **Re-display the selection screen after the listing** so users can run several
   schools in one session.
3. **Show the full school description** to reduce selection errors.
4. **Replace shared utilities** (DATE10, SGM526, SGM527) with native functions.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM535_Studio_Model_Availability_Listing\SXM535FM.DSPF*

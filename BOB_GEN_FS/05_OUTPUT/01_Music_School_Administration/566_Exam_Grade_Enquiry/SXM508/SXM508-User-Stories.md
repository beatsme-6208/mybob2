# Exam Grade Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Grade Enquiry
module (SXM508CL/SXM508) from the perspective of the people who use it. Stories are
written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Grade Enquiry |
| S Number | S566 |
| Primary Program | SXM508 |
| Controller | SXM508CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users, school administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM508CL.CLP, SXM508.RPG, SXM508FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001, US-006 | How the module is reached and how it is left |
| Epic 2: Looking Up Grades | US-002, US-003, US-004 | Browsing, starting point, and paging |
| Epic 3: Selecting a Grade | US-005 | Returning a grade code to a calling program |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
module's own controller performs no authentication check; access relies on the calling
menu and IBM i object authority (see US-001).

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM508CL |

---

## Epic 1: Access

---

### US-001 | Reach the Grade Enquiry Through the Menu

**As a** school administration user,
**I want to** open the Examination Grade Enquiry from the menu,
**so that** I can look up examination grade definitions.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller (SXM508CL) calls SXM508
  directly with the browse-only sentinel value '88888888' -- no user check, access level
  check, or menu-authority check runs inside this module.
- Given the module opens, then the grade listing appears in browse-only mode: the Sel
  column is protected and the 'Select with an X' help text is hidden.
- Given business owners assess protection: access to the grade master data depends on the
  calling menu's controls and IBM i object authority only. This is a documented risk
  (BR-001).

**Business Rules Covered:** BR-001, BR-002, BR-003

#### User Interface

Green-screen title: 'Search Examination Grade Master'. DDS record formats SCRN1
(control), SCRN2 (subfile), SCRN3 (overlay).

---

### US-006 | Exit the Enquiry

**As a** exam administration user,
**I want to** close the enquiry at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 (End) at any time, then the module closes and nothing is returned
  to any caller (the return parameter was cleared at startup).
- Given I press Cmd01 in selection mode, then the calling program receives no grade code
  and must treat the call as cancelled: behaviour inside the calling program is out of
  scope -- Unable to determine from source code.

**Business Rules Covered:** BR-009

#### User Interface

'Cmd 01 = End' is shown at row 24, column 2 (SCRN3 overlay).

---

## Epic 2: Looking Up Grades

---

### US-002 | Browse the Examination Grade Master

**As a** exam administration user,
**I want to** list the examination grade records with their descriptions, types, numbers,
and exam links,
**so that** I can review the grade definitions used by the exam system.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens in browse-only mode, then the listing starts at the beginning of
  the grade master and shows up to 14 rows per page load.
- Given each row, then it shows: the grade code, the grade description, the grade type,
  the grade number, the exam number, the exam name, the user who last updated the record,
  and the update date in day/month/year format.
- Given a grade record references an exam that no longer exists in the exam master, then
  the exam name is left blank and no error is shown.
- Given the end of the file is reached, then loading stops -- the list does not wrap
  around to the beginning.

**Business Rules Covered:** BR-004, BR-005, BR-010

#### User Interface

**Screen:** Search Examination Grade Master (SCRN1/SCRN2). Subfile columns: Grade Code,
Description, Typ, Number, Exam Num, Name, Updated By, Updated Date. Column group headers
read "Grade ... Exam ... Updated" (rows 6-7).

---

### US-003 | Start the Listing From a Specific Grade Code

**As a** exam administration user,
**I want to** start the listing at a known grade code instead of scrolling from the
beginning,
**so that** I reach the grade I am interested in quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a grade code into the "Start at Exam Grade Code" field and press Enter,
  then the listing re-positions at that code and reloads from there (change detection).
- Given I press Enter without changing anything, then no reload occurs and the current
  page stays.
- Given the starting code does not exist, then the listing positions at the next existing
  code at or after it (standard positioned-read behaviour); no error message is raised
  (the module has no validation).

**Business Rules Covered:** BR-006, BR-010

#### User Interface

The "Start at Exam Grade Code.:" prompt is at row 4, column 3; the input field holds the
8-character grade code.

---

### US-004 | Page Through the Grade Listing

**As a** exam administration user,
**I want to** page forward through the grade listing,
**so that** I can review more rows than fit on one screen.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press the Roll-Up key, then the next page of grade rows is loaded and the
  screen redisplayed.
- Given the end of the file is reached, then further page loads add nothing (no
  wrap-around).
- Given I want to go back to an earlier page, then there is no roll-down key: I must
  reload from a starting code (documented limitation, BR-007).

**Business Rules Covered:** BR-004, BR-007

#### User Interface

'Roll Keys to Page' is shown at row 24, column 63 (SCRN3 overlay). Only the Roll-Up key
is declared on the screen.

---

## Epic 3: Selecting a Grade

---

### US-005 | Select a Grade Code for a Calling Program

**As a** exam administration user working inside another exam program,
**I want to** pick a grade code from this search screen,
**so that** the calling program receives my choice.

**Priority:** P1 -- Should Have | **Confidence:** High (for this module); the calling
programs are out of scope

#### Acceptance Criteria

- Given a calling program opens this module with a real 8-character grade code (not the
  sentinel), then the listing is positioned at that code and the Sel column becomes
  active with the 'Select with an X' help text visible.
- Given I key 'X' in the Sel column of a row and press Enter, then the first marked
  row's grade code is returned to the caller through the parameter and the module ends.
- Given I mark more than one row, then only the first (top-most) marked row's grade code
  is returned.
- Given I press Enter with no 'X' marks, then the module simply redisplays the list.
- Given the module was opened from the menu (sentinel), then the Sel column is protected
  and no selection is possible.

**Business Rules Covered:** BR-002, BR-008

#### User Interface

**Screen:** Search Examination Grade Master (SCRN1/SCRN2). The Sel column header 'X'
appears at row 7, column 2 only when selection is allowed; the field itself is shown with
underline when active and protected when not.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No authentication in the module | The module itself performs no user check; protection relies on the calling menu and IBM i object authority. | US-001 |
| Primary file definition missing | SGMGRDL1 (and SGMEXM) are not staged; the complete record layout and key cannot be confirmed. | US-002 |
| Forward paging only | No roll-down handler; users cannot page backward except by reloading from a starting code. | US-004 |
| Sentinel coupling | The browse/selection mode switch relies on the magic value '88888888'. | US-001, US-005 |
| First-mark-wins selection | Only the top-most 'X' row is returned; other marks are ignored. | US-005 |

---

## Considerations for Modernisation

1. **Add an explicit mode parameter** instead of the '88888888' sentinel.
2. **Add roll-down paging** for backward navigation.
3. **Add an authentication gate** if the module is menu-reachable.
4. **Recover the SGMGRDL1/SGMEXM file definitions** from the live system before migration.
5. **Replace shared date utilities** (DATE10, DAT507) with native date handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508FM.DSPF*

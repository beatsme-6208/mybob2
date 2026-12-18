# Exam Payment Set Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Payment Set
Enquiry module (SXM686CL/SXM686) from the perspective of the people who use it. Stories
are written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Payment Set Enquiry |
| Primary Program | SXM686 |
| Controller | SXM686CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users, payment administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM686CL.CLP, SXM686.RPG, SXM686FM.DSPF (staged) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | How the module is reached and what protection exists |
| Epic 2: Looking Up Payment Sets | US-002, US-003, US-005 | Starting point, paging, and exit |
| Epic 3: Selecting a Payment Set | US-004 | Returning the grade pair to a calling program |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
module's own controller performs no authentication check; access relies on the calling
menu and IBM i object authority (see US-001).

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM686CL |

---

## Epic 1: Access

---

### US-001 | Reach the Payment Set Enquiry Through the Menu

**As a** School administration user,
**I want to** open the Examination Payment Set Enquiry from the menu,
**so that** I can look up how exam grades are linked into payment sets (bundles).

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller (SXM686CL) calls SXM686
  directly with the enquiry mode flag 'I' -- no user check, access level check, or
  menu-authority check runs inside this module.
- Given the module opens, then the listing appears in browse-only mode: the Sel column is
  protected and the 'Select with an X' help text is hidden.
- Given business owners assess protection: access to the payment set data depends on the
  calling menu's controls and IBM i object authority only. This is a documented risk
  (BR-001).

**Business Rules Covered:** BR-001, BR-002, BR-003

#### User Interface

Green-screen title: 'Search For Exam Payment Set Rec'. DDS record formats SCRN1 (control),
SCRN2 (subfile), SCRN3 (overlay).

---

## Epic 2: Looking Up Payment Sets

---

### US-002 | Browse the Examination Payment Sets

**As a** Exam administration user,
**I want to** list the examination payment set records with their exam and bundle grade
details,
**so that** I can review how exam grades are linked into payment sets.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the listing shows payment set records for exam type 32
  only (the type is fixed in the program).
- Given each row, then it shows: the exam grade code, the exam grade description, the
  linked bundle grade code, the bundle grade description, the payment set type, the
  option (O/M), and the status.
- Given a payment set references a bundle grade that no longer exists in the grade
  master, then the bundle description/name fields are left blank and no error is shown.
- Given the load, then it reads the grade master forward from the positioning point and,
  for each grade, that grade's payment sets -- with no page cap in the load loop; the
  display shows 14 rows per page.

**Business Rules Covered:** BR-004, BR-005, BR-006, BR-010

#### User Interface

**Screen:** Search For Exam Payment Set Rec (SCRN1/SCRN2). Column groups (row 6):
"Exam" / "Bundle Exam" / "Applicant"; column headers (row 7): Grade, Description, Grade,
Description, Type, O/M, Sts. The 'X' Sel header is shown only when selection is allowed.

---

### US-003 | Start the Listing From a Specific Exam Grade

**As a** Exam administration user,
**I want to** start the listing at a known exam grade code instead of scrolling from the
beginning,
**so that** I reach the payment sets I am interested in quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an exam grade code into the "Start From Exam Grade" field and press
  Enter, then the grade's description is displayed next to the field and the listing is
  re-positioned at that code and reloaded from there.
- Given the starting code does not exist, then the description stays blank and the
  listing positions at the next existing code at or after it; no error message is raised
  (the module has no validation).
- Given I press Enter without changing anything, then no reload occurs and the current
  rows stay.

**Business Rules Covered:** BR-007, BR-011

#### User Interface

The "Start From Exam Grade :" prompt is at row 4, column 2; the input field (8-char grade
code, turquoise underlined) is at row 4, column 26; the resolved description (green, 40
chars) is displayed at row 4, column 35.

---

### US-005 | Exit the Enquiry

**As a** Exam administration user,
**I want to** close the enquiry at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 (End) at any time, then the module closes and no selection value is
  returned to any caller (the numeric parameters retain their initial values).
- Given I press Cmd01 in selection mode, then the calling program receives no grade
  numbers and must treat the call as cancelled: Unable to determine from source code
  (behaviour inside the calling program is out of scope).

**Business Rules Covered:** BR-009

#### User Interface

'Cmd 01 = End' is shown at row 24, column 2.

---

## Epic 3: Selecting a Payment Set

---

### US-004 | Select a Payment Set Pair for a Calling Program

**As a** Exam administration user working inside another exam program,
**I want to** pick a payment set row from this search screen,
**so that** the calling program receives both the exam grade number and the linked bundle
grade number.

**Priority:** P1 -- Should Have | **Confidence:** High (for this module); the calling
programs are out of scope

#### Acceptance Criteria

- Given a calling program opens this module with the mode flag 'M', then the Sel column
  becomes active and the 'Select with an X' help text appears.
- Given I key 'X' in the Sel column of a row and press Enter, then the first marked row's
  exam grade number AND bundle grade number are returned to the caller through the two
  parameters and the module ends.
- Given I mark more than one row, then only the first (top-most) marked row is returned.
- Given I press Enter with no 'X' marks, then the module simply redisplays the list.
- Given a Sel value other than 'X' on a row, then the value is cleared on the row on the
  next screen pass (only values other than 'X' are cleared; blank stays blank).
- Given the module was opened from the menu (flag 'I'), then the Sel column is protected
  and no selection is possible.

**Business Rules Covered:** BR-002, BR-008

#### User Interface

**Screen:** Search For Exam Payment Set Rec (SCRN1/SCRN2). The Sel column is the first
subfile column ('X' header at row 7, column 2, shown only under indicator 61); the field
itself is turquoise/underline when active and protected/blue when not. The on-screen help
"Select with an 'X'" is shown at row 24, column 32 only when selection is allowed.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No authentication in the module | The module itself performs no user check; protection relies on the calling menu and IBM i object authority. | US-001 |
| Primary file definitions missing | SGMSET, SGMGRDL1, and SGMGRD are not staged; the complete layouts, key names, and the meanings of the type/option/status codes cannot be confirmed. | US-002 |
| Exam type 32 hard-coded | Only payment sets with exam type 32 are visible; any other type is invisible to this module. | US-002 |
| No page cap in the load loop | The load runs to end of file in one pass; on a large master the screen is slow. | US-002, US-003 |
| Flag coupling | The enquiry/selection mode switch relies on the single-character flag ('I' vs 'M'). | US-001, US-004 |
| First-mark-wins selection | Only the top-most 'X' row is returned; other marks are ignored. | US-004 |

---

## Considerations for Modernisation

1. **Add an explicit mode design** instead of the single-character flag.
2. **Add roll-down paging** for backward navigation.
3. **Add an authentication gate** if the module is menu-reachable.
4. **Restore a page cap** in the load loop for performance.
5. **Recover the SGMSET/SGMGRDL1/SGMGRD definitions** from the live system before
   migration; document the type/option/status codes and exam type 32.
6. **Replace shared date utilities** (DATE10, DAT507) with native date handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM686_Exam_Payment_Set_Enquiry\SXM686FM.DSPF*
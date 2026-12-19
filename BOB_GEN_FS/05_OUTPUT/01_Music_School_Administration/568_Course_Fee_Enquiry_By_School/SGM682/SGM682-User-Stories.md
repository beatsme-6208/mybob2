# Course Fee Enquiry By School
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

## About This Document

This document captures the user-facing stories for the **Course Fee Enquiry By School**
module (S568). Each story is written in the standard "As a / I want to / so that" form
with acceptance criteria. Stories are grouped by epic. Every statement is traced to the
staged IBM i (AS/400) source under `01_SOURCE_FILE\SGM682_Course_Fee_By_School\`.

## Metadata

| Item | Value |
|---|---|
| Module | S568 -- Course Fee Enquiry By School |
| Primary program | SGM682 (controller SGM682CL) |
| Document version | 2.0 |
| Date | December 2026 |
| Source basis | Staged IBM i source (Business View v2 prompt) |

## Story Map Overview

| Epic | Stories |
|---|---|
| 1. Access and Authority | US-001 |
| 2. Browsing Course Fees | US-002 |
| 3. Filtering and Scoping | US-003, US-004, US-005 |
| 4. Using a Fee | US-006, US-007, US-008 |
| 5. Exiting | US-009 |

## How to Access This Module

The user selects **Course Fee Enquiry By School** from the Music School Administration
menu. The controller runs the standard school-user authority check before the screen
opens.

## Epic 1: Access

### US-001 | Open the Course Fee Enquiry Through the Menu

**As a** school administration user,
**I want to** open the Course Fee Enquiry By School from the menu,
**so that** I can review the course fees that apply to a school.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller retrieves my user
  profile and calls the shared authority check with user type "SCH", minimum level 1,
  and program name SGM682.
- Given the authority check does not return "OK", then the program ends and the screen
  does not open.
- Given the authority check returns "OK", then the listing opens for my school with the
  record status defaulting to Active.

**Business Rules Covered:** BR-001, BR-002, BR-005

## Epic 2: Browsing Course Fees

### US-002 | See the Course Fees for a School

**As a** school administration user,
**I want to** see the course fees for a school on one screen,
**so that** I can review what students are charged for each course unit.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the listing shows, for each course unit the school
  offers, the matching course-unit-fee records (both the school-specific fee and the
  "all school" generic fee).
- Given I look at a row, then I can see the course unit name, description, school number
  and name, the total fee (including GST and the number of chargeable months), the fee
  payment indicator, the fee-term month, the start date, the end date, and a suspension
  flag and date when the unit is suspended.
- Given a fee row has no school (an all-school fee), then the school column shows "All
  Sch".
- Given the school on screen is my own, then it was defaulted from my user's school
  record.

**Business Rules Covered:** BR-003, BR-006, BR-007, BR-009, BR-010, BR-011

## Epic 3: Filtering and Scoping

### US-003 | Filter the Listing by Record Status

**As a** school administration user,
**I want to** see only Active, only Inactive, or All fees,
**so that** I find fees that are currently in force (or have ended).

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the status blank, then all (matching) fees are listed without a period
  test -- but only if I have also entered a specific course unit.
- Given I enter "A", then a fee is listed only if it is currently in force (end date on
  or after today and start date on or before today); ended and not-yet-started fees are
  hidden.
- Given I enter "I", then only fees whose end date is before today (ended fees) are
  listed.
- Given I enter a value other than A, I, or blank and press Enter, then the message
  "Rec status must be 'A' Active or 'I' Inactive." appears in red and the listing is not
  reloaded.
- Given I enter "?" , then the status code is resolved by a table lookup (an
  auto-complete aid).

**Business Rules Covered:** BR-005, BR-008

### US-004 | Scope the Listing by School and Starting Course Unit

**As a** school administration user,
**I want to** set the school and start the listing from a course unit,
**so that** I narrow the result to what I am looking for.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I change the school and press Enter, then the listing is rebuilt for that
  school.
- Given I leave the school blank and press Enter, then the message "School code must be
  entered." appears.
- Given I enter a school that is not authorised for me, then the message "School must be
  authorised school." appears and the listing is not run.
- Given I enter a course unit to start from and press Enter, then the listing starts at
  that course unit.

**Business Rules Covered:** BR-003, BR-004, BR-006

### US-005 | Search for a Course Unit

**As a** school administration user,
**I want to** use the course-unit search to pick a starting course unit,
**so that** I do not have to type the unit from memory.

**Priority:** P2 -- Nice to Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 03, then the course-unit search opens.
- Given I pick a course unit in the search and return, then the listing is rebuilt from
  that unit.
- Given I return from the search without picking a unit, then the listing is unchanged.

**Business Rules Covered:** BR-012

## Epic 4: Using a Fee

### US-006 | View a Fee Row's Detail

**As a** school administration user,
**I want to** open the detail for a course-fee row,
**so that** I can see the fee components, months, and GST in more detail.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row "I" and press Enter, then the course-fee detail screen opens for
  that row (course unit, school, fee peak status, start date).
- Given the detail screen returns, then my mark is cleared and the listing is
  redisplayed.

**Business Rules Covered:** BR-013

### US-007 | View a Suspended Course Unit

**As a** school administration user,
**I want to** open the suspended-course-unit screen for a flagged row,
**so that** I can see the suspension detail.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given a row is flagged as suspended (it has a suspend effective date) and I mark it
  "S" and press Enter, then the suspended-course-unit screen opens for that row.
- Given a row has no suspend effective date and I mark it "S", then nothing happens (the
  drill-down is only available on suspended rows).
- Given the suspended screen returns, then my mark is cleared and the listing is
  redisplayed.

**Business Rules Covered:** BR-011, BR-014

### US-008 | Select a Fee Row for a Calling Program

**As a** user working inside another program,
**I want to** pick a course-fee row and return it,
**so that** the calling program receives my choice.

**Priority:** P1 -- Should Have | **Confidence:** High for this module; the calling
programs are out of scope

#### Acceptance Criteria

- Given the module is in a mode that allows selection and I mark a row "X" and press
  Enter, then the row's course unit, school, fee peak status, and start date are returned
  to the caller and the module ends.
- Given the module was opened in browse-only mode (the special browse value), then no
  "X = Select" prompt is shown and a row cannot be selected.
- Given the module was opened from the menu, then any returned value is not used by the
  menu (the screen simply closes).
- Given I mark a row with anything other than X, I, or S, then the error is shown and
  the mark is cleared.

**Business Rules Covered:** BR-015, BR-016, BR-017

## Epic 5: Exiting

### US-009 | Exit the Enquiry

**As a** school administration user,
**I want to** close the enquiry at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 on the course-fee listing, then the enquiry ends and control
  returns to the menu.

**Business Rules Covered:** (exit handled in the main loop; no dedicated BR)

## Known Gaps and Business Risks

- The listing loads all matching rows in one pass but the display subfile is small (6
  rows / 5 per page) and the Roll-Up paging handler is commented out; how a user reaches
  rows beyond the first page is Unable to determine from source code.
- The "Cmd 06 = Toggle" prompt has no in-program handler in the staged source; its
  effect is Unable to determine from source code.
- Several reference files (SGMCCT, SGMCCY, TBLSTR, TBLFLD, INVDAT, OPTIONS, WRKPAY) are
  not staged; their full behaviour is inferred from usage only.

## Considerations for Modernisation

- A standard paged browse would let users reach all matching rows (currently limited by
  the fixed subfile and the removed paging handler).
- The duplicated Active/Inactive period logic (school-specific vs all-school) could be a
  single shared filter.
- The displayed total fee (components + GST + months) could be a view or field on the
  fee record rather than computed in-program.

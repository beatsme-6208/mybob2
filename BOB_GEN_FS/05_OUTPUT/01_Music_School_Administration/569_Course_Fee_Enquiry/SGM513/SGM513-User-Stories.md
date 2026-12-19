# Course Fee Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

## About This Document

This document captures the user-facing stories for the **Course Fee Enquiry** module
(S569, program SGM513). Each story is written in the standard "As a / I want to / so
that" form with acceptance criteria. Stories are grouped by epic. Every statement is
traced to the staged IBM i (AS/400) source under
`01_SOURCE_FILE\SGM513_Course_Unit_Fee_Enquiry\`.

## Metadata

| Item | Value |
|---|---|
| Module | S569 -- Course Fee Enquiry |
| Primary program | SGM513 (controller SGM513CL) |
| Document version | 2.0 |
| Date | December 2026 |
| Source basis | Staged IBM i source (Business View v2 prompt) |

## Story Map Overview

| Epic | Stories |
|---|---|
| 1. Access and Authority | US-001 |
| 2. Browsing Course-Unit Fees | US-002, US-003 |
| 3. Searching and Paging | US-004, US-005 |
| 4. Using a Fee | US-006 |
| 5. Exiting | US-007 |

## How to Access This Module

The user selects **Course Fee Enquiry** from the Music School Administration menu. The
controller runs the standard school-user authority check before the screen opens.

## Epic 1: Access

### US-001 | Open the Course Fee Enquiry Through the Menu

**As a** school administration user,
**I want to** open the Course Fee Enquiry from the menu,
**so that** I can review the course-unit fees.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller retrieves my user
  profile and calls the shared authority check with user type "SCH", minimum level 1,
  and program name SGM513.
- Given the authority check does not return "OK", then the program ends and the screen
  does not open.
- Given the authority check returns "OK", then the listing opens at the first course
  unit.

**Business Rules Covered:** BR-001, BR-002

## Epic 2: Browsing Course-Unit Fees

### US-002 | Browse Course Units and Their Fees

**As a** school administration user,
**I want to** see course units and their fee records in one listing,
**so that** I can review what is charged for each course unit.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the listing shows course units in short-name order and,
  for each, the fee records belonging to that unit (all stores/schools for the unit).
- Given I look at a row, then I can see the course unit name, the course description,
  the store/school number and name, the base fee, the fee-peak status, the chargeable
  month count, the GST-inclusive total fee, and the start date.
- Given a fee record has already ended (its end date is before today), then it is not
  shown.
- Given a fee record has no end date, then it is shown.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006, BR-007

### US-003 | Start the Listing From a Course Unit

**As a** school administration user,
**I want to** start the listing from a course unit,
**so that** I reach the course unit I care about instead of scrolling from the top.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a course unit in "Start at Course Unit" and press Enter, then the
  listing rebuilds and starts at that course unit (or the nearest following one).
- Given I leave the field blank, then the listing starts at the first course unit.

**Business Rules Covered:** BR-003

## Epic 3: Searching and Paging

### US-004 | Search for a Course Unit

**As a** school administration user,
**I want to** use the course-unit search to pick a starting course unit,
**so that** I do not have to type the unit from memory.

**Priority:** P2 -- Nice to Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 03, then the course-unit search opens.
- Given I pick a course unit in the search and return, then the listing is rebuilt from
  that unit.
- Given I return from the search without picking a unit, then the listing is unchanged.

**Business Rules Covered:** BR-008

### US-005 | Page Through the Listing

**As a** school administration user,
**I want to** page forward through the listing,
**so that** I can review more rows than fit on one screen.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press the Roll-Up key, then the next page of the listing (up to 15 rows) is
  loaded.
- Given the listing is rebuilt (after a search or a changed starting unit), then paging
  restarts from the first page.

**Business Rules Covered:** BR-010

## Epic 4: Using a Fee

### US-006 | View a Fee Row's Detail

**As a** school administration user,
**I want to** open the detail for a course-fee row,
**so that** I can see the fee components, months, and GST in more detail.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row "X" and press Enter, then the course-fee detail screen opens for
  that row (course unit, store, fee peak status, start date).
- Given the detail screen returns, then my mark is cleared and the listing is rebuilt.
- Given I mark a row with anything other than "X" and press Enter, then the message
  "Please select by 'X' only !" appears and the row is not acted on.

**Business Rules Covered:** BR-009

## Epic 5: Exiting

### US-007 | Exit the Enquiry

**As a** school administration user,
**I want to** close the enquiry at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 on the listing, then the enquiry ends and control returns to the
  menu.

**Business Rules Covered:** BR-011

## Known Gaps and Business Risks

- The school number passed by the controller is not used to filter the listing; the
  listing is by course unit only. Whether this is intentional is Unable to determine
  from source code.
- The exact chargeable-month resolution (course-number path vs special-billing path) is
  not fully clear from source in edge cases.
- Several reference files (SGMCCT, SGMCCY, TBLSTR, INVDAT, OPTIONS) are not staged;
  their full behaviour is inferred from usage only.
- This module has no Active/Inactive filter and no suspended-unit flag; those exist in
  the related "Course Fee Enquiry By School" module.

## Considerations for Modernisation

- A single keyed query with standard paging could replace the hand-rolled nested loop.
- The displayed total fee (components + GST + months) could be a view or field on the
  fee record rather than computed in-program.
- The unused school entry parameter could be removed or used to scope the listing.

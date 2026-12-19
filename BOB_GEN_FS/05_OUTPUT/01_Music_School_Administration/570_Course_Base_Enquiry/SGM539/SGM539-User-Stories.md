# Course Base Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

## About This Document

This document captures the user-facing stories for the **Course Base Enquiry** module
(S570, program SGM539 "Base Classification Search/Selection"). Each story is written in
the standard "As a / I want to / so that" form with acceptance criteria. Stories are
grouped by epic. Every statement is traced to the staged IBM i (AS/400) source under
`01_SOURCE_FILE\SGM539_Course_Base_Search\`.

## Metadata

| Item | Value |
|---|---|
| Module | S570 -- Course Base Enquiry |
| Primary program | SGM539 (controller SGM539CL) |
| Document version | 2.0 |
| Date | December 2026 |
| Source basis | Staged IBM i source (Business View v2 prompt) |

## Story Map Overview

| Epic | Stories |
|---|---|
| 1. Access | US-001 |
| 2. Browsing the Classification | US-002, US-003 |
| 3. Controlling the Search | US-004, US-005 |
| 4. Selecting a Course Base | US-006 |
| 5. Exiting | US-007 |

## How to Access This Module

The user selects **Course Base Enquiry** from the Music School Administration menu. The
controller opens the screen with blank starting values; there is no authority check in
this module (unlike the other enquiry modules).

## Epic 1: Access

### US-001 | Open the Course Base Enquiry Through the Menu

**As an** administration user,
**I want to** open the Course Base Enquiry from the menu,
**so that** I can look up the course base classification.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the screen opens with blank start
  values and the listing positioned at the first course base record.
- Given I open the module, then no authority check is performed and no message is
  shown before the listing appears.

**Business Rules Covered:** BR-002, BR-003, BR-013

## Epic 2: Browsing the Classification

### US-002 | Browse the Course Base Classification

**As an** administration user,
**I want to** see the course base records in hierarchical order,
**so that** I can find the base, sub-base, category and sub-category I am after.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the listing shows course base records in order of base
  number, then sub-base, then category, then sub-category, starting from the first
  record (the starting base defaults to 1).
- Given I look at a row, then I can see the base, sub-base, category and sub-category
  numbers, a base name, the base status, the finance major account number, the
  creation date, and the updated date.
- Given a row is at base level only, then its base name is shown in full in yellow; at
  sub-base level the first 8 characters in white; at category level the first 8
  characters in blue; at sub-category level the full name in pink.
- Given a record has any status, then it is listed (the module does not filter by
  status).

**Business Rules Covered:** BR-003, BR-004, BR-006, BR-007

### US-003 | Start the Search From a Classification Level

**As an** administration user,
**I want to** enter starting values for base, sub-base, category and sub-category,
**so that** I can position the listing near the classification I need.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter one or more start values and press Enter, then the listing is rebuilt
  and positioned at the matching (or nearest following) record.
- Given I leave the starting base blank, then the listing starts at base 1.

**Business Rules Covered:** BR-003, BR-004, BR-011

## Epic 3: Controlling the Search

### US-004 | Change Which Search Levels Are Offered

**As an** administration user,
**I want to** toggle which search levels appear on the screen,
**so that** I can search at the level I need.

**Priority:** P2 -- Nice to Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 05, then the set of search levels offered cycles: all four
  (base, sub-base, category, sub-category), then base only, then base plus sub-base,
  then back to all four.
- Given a level is switched off, then its start value is cleared and the listing is
  rebuilt from the remaining levels.

**Business Rules Covered:** BR-005

### US-005 | Page Through the Listing

**As an** administration user,
**I want to** page forward through the listing,
**so that** I can review more rows than fit on one screen.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press the Roll-Up keys when the page is full, then the next page of the
  listing (12 rows per page) is loaded.
- Given the listing is rebuilt (after a change to the start values or a level toggle),
  then paging restarts from the first page.

**Business Rules Covered:** BR-010, BR-011

## Epic 4: Selecting a Course Base

### US-006 | Select a Course Base for the Calling Program

**As an** administration user,
**I want to** mark a row "X" so that the calling program receives that course base's
classification,
**so that** I can choose the base for the screen that brought me here.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row "X" and press Enter, then the program returns that row's base,
  sub-base, category and sub-category numbers to the caller and ends.
- Given I mark a row with anything other than "X" and press Enter, then the mark is
  cleared silently (no message) and the listing stays open.
- Given I open the module from the menu (rather than from a calling program), then the
  selection is not used by the menu controller and the menu simply returns to its
  caller when the screen closes.

**Business Rules Covered:** BR-001, BR-008

## Epic 5: Exiting

### US-007 | End Without Selecting

**As an** administration user,
**I want to** close the screen at any time,
**so that** the calling program receives no selection.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 on the listing, then the module ends and the caller receives
  the values it passed in (no selection made).

**Business Rules Covered:** BR-009

## Known Gaps and Business Risks

- There is no authority check in this module; access depends on the (not staged) menu
  definition: Unable to determine from source code.
- The description output parameter is never populated by the program; callers expecting
  a returned description get the value they passed in.
- Invalid selection marks are cleared silently, with no feedback message.
- The status field is displayed but not used to filter the listing.

## Considerations for Modernisation

- A modern picker would return the selected record's key plus description, and remove
  the unused 5th parameter.
- The "toggle search levels" cycle could become a simple search-depth choice.
- Adding the standard shared authority check (used by the rest of the enquiry family)
  would bring this module in line with the others.

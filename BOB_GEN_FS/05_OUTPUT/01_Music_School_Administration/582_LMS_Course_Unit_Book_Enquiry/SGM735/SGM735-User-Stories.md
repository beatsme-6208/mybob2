# LMS Course Unit Book Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the LMS Course Unit Book
Enquiry module (SGM735CL/SGM735) from the perspective of the people who use it. Stories
are written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | LMS Course Unit Book Enquiry (S582) |
| Primary Program | SGM735 |
| Controller | SGM735CL |
| Menu | Music School Administration -- LMS |
| Business Area | Music School Administration |
| Primary Users | LMS administrators, school administration users |
| Access Level | No in-module auth call; menu + IBM i object authority |
| Source Files | SGM735.RPG, SGM735CL.CLP, SGM735FM.DSPF |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the LMS Course Unit Book Enquiry module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the module |
| Epic 2: Finding and Viewing Records | US-002, US-003, US-004 | Searching, filtering, and viewing detail |
| Epic 3: Supporting Maintenance Programs | US-005 | Returning a selected book record to a caller |

---

## How to Access This Module

This module is accessed from the Music School Administration menu area as "LMS Course
Unit Book Enquiry".

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- LMS | option number not confirmed from source code | SGM735CL |

---

## Epic 1: Access

This epic covers how a user opens the module and what protections apply.

---

### US-001 | Access the LMS Course Unit Book Enquiry

**As a** LMS administrator,
**I want to** open the LMS Course Unit Book Enquiry screen from the menu,
**so that** I can review the register of LMS Course Unit Book records.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the CL wrapper starts the program, then the search
  and listing screen opens with the Status field already set to Active.
- Given I select the menu option, when the screen opens, then the current date and time
  are shown in the header and the screen title reads LMS Course Unit Book Enquiry.
- Given the module is invoked by the menu, when the mode flag is 'I', then only the I
  (enquiry) selection key is available and no values are returned to anyone.

**Business Rules Covered:** BR-001 (no in-module auth call), BR-002 (two operating modes),
BR-003 (status defaults to Active), BR-015 (screen header from menu control file)

#### User Interface

**Screen:** LMS Course Unit Book Enquiry (green-screen title: 'LMS Course Unit Book
Enquiry', DDS record format: SCRN1). Row 4 holds the LMS Course Unit ID entry field
(8 characters) and the Status field (1 character, options A-Active / I-Inactive / blank
for all). Rows 6-7 hold the column captions. Up to 15 listing rows follow. Command keys:
Cmd01 = End, Sel I = Enquiry, roll keys to page.

---

## Epic 2: Finding and Viewing Records

This epic covers locating LMS Course Unit Book records and reading their full detail.

---

### US-002 | Search and Page Through LMS Course Unit Book Records

**As a** LMS administrator,
**I want to** start the listing at any LMS Course Unit ID I type in,
**so that** I can quickly see every book record for that unit and the units after it.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an LMS Course Unit ID and press Enter, when the module positions the
  register at that ID, then the listing shows every book record for that unit and for
  every higher unit, 15 rows per page.
- Given I leave the ID blank, when I press Enter, then the listing starts at the first
  record in the register.
- Given I reach the end of a page, when I press the roll keys, then the next page of
  matching records loads until no more records remain.
- Given the register contains no records at or after my ID, when I press Enter, then the
  subfile is empty and the screen simply re-displays with no rows.
- Given a row's LMS Course Unit has no record in the LMS Course Unit register, when I view
  the listing, then that row's Description column is blank while the rest of the row shows
  normally.

**Business Rules Covered:** BR-004 (search starts at entered ID and lists onward), BR-005
(row description resolved from the course unit register), BR-006 (row fields)

#### User Interface

**Screen:** LMS Course Unit Book Enquiry listing (DDS record format: SCRN1/SCRN2). Each
row shows: Sel (selection mark), LMS Course Unit ID, Description (resolved), Start Month,
Book#, Blue Print (40 characters), Status.

---

### US-003 | Filter the Listing by Status

**As a** LMS administrator,
**I want to** show only Active book records, only Inactive book records, or all records,
**so that** the listing contains exactly the population I need.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen just opened, when I read the Status field, then it already contains A
  (Active), and the listing shows only active records.
- Given I change Status to I and re-enter, when the listing reloads, then only inactive
  records are shown.
- Given I blank the Status field and re-enter, when the listing reloads, then active and
  inactive records are both shown.
- Given I change the status, when the module re-runs the search, then the page position
  resets to the first matching record.

**Business Rules Covered:** BR-003 (status filter defaults to Active)

---

### US-004 | View the Full Detail of a Book Record

**As a** LMS administrator,
**I want to** open the detail screen for any book record in the listing,
**so that** I can see the exact record I marked, with its course unit description and the
last update history.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row with I and press Enter, when the detail screen opens, then it shows
  the LMS Course Unit ID, the course unit description, the book number, the start month,
  the blueprint, the status with its text, and the last updated by (number and name),
  date and time -- all taken from the exact register record that matches the marked row.
- Given several book records share the same LMS Course Unit ID, when I mark one specific
  row, then the detail matches the row on blueprint, status, start month, and book number
  so I always see the record I pointed at.
- Given the row's LMS Course Unit has no record in the course unit register, when the
  detail opens, then the description area is blank while the rest of the detail is still
  shown.
- Given the status code has no matching entry in the shared table, when the detail opens,
  then the status text area is blank.
- Given I press Cmd01 on the detail screen, when I return, then I am back on the same
  listing page with my search position preserved.

**Business Rules Covered:** BR-006 (row fields), BR-007 (course unit description on
detail), BR-008 (exact row match), BR-009 (status to text translation), BR-010
(last-updated-by name resolution), BR-011 (date storage and display formats), BR-013
(invalid selection marks cleared), BR-014 (return to same listing)

#### User Interface

**Screen:** LMS Course Unit Book Enquiry detail (green-screen title: 'LMS Course Unit
Book Enquiry', DDS record format: SCRN4). Rows 4-18 show all detail fields. Command key:
Cmd01 = Return.

---

## Epic 3: Supporting Maintenance Programs

This epic covers the module's second use: acting as a pick-list for a maintenance program.

---

### US-005 | Select a Book Record for a Calling Maintenance Program

**As a** user of the LMS Course Unit Book maintenance screen,
**I want to** be dropped into this listing with an X selection key,
**so that** I can pick a book record and have the LMS Course Unit ID and book number
filled back into my maintenance screen.

**Priority:** P1 -- Should Have | **Confidence:** Medium (caller program not staged)

#### Acceptance Criteria

- Given the maintenance program starts this module with a non-'I' mode flag, when the
  screen opens, then the command key line additionally shows X - Select record.
- Given I mark a row with X and press Enter, when the module ends, then the LMS Course
  Unit ID and the book number of the marked row are returned to the calling program.
- Given I mark a row with I (enquiry) instead, when the detail screen opens, then no
  values are returned and I can keep browsing.
- Given I enter any other value in the Sel column, when I press Enter, then the value is
  cleared and the listing re-displays with no values returned.

**Business Rules Covered:** BR-002 (two operating modes), BR-013 (invalid selection marks
cleared)

#### User Interface

**Screen:** LMS Course Unit Book Enquiry in selection mode (DDS record format:
SCRN1/SCRN2/SCRN3). The X - Select record key is lit on the command key line only in
selection mode.

---

## Known Gaps and Business Risks

| Area | What Business Needs to Know |
|---|---|
| No in-module auth call | The CL wrapper does not call SGM580 or GETUSR; access depends on the menu and object authority. See BR-001. |
| Calling maintenance program not staged | The selection-mode caller is not part of this module's staged source; its exact screens and behaviour are "Unable to determine from source code." |
| Silent not-found | A non-existent start ID silently lists from the first record at or after it; there is no confirmation that the typed ID exists. |
| Shared ID across book records | Multiple book records per LMS Course Unit ID mean the row must carry all four identifying fields for the detail to be unambiguous. |

---

## Considerations for Modernisation

1. Add an explicit "no records found from this ID" message for a blank result set.
2. Present status as a pick-list sourced from the shared code table, with the raw code
   shown when no text exists.
3. Reuse the enquiry/selection dual mode as a standard lookup component across the LMS
   maintenance screens.
4. Replace the shared date utilities with native date handling.

---

*End of SGM735 User Stories (Business View v2.0)*
*Document standard: Business View v2 | December 2026*

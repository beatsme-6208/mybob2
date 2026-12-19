# LMS Course Unit ID Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the LMS Course Unit ID
Enquiry module (SGM733CL/SGM733) from the perspective of the people who use it. Stories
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
| Module | LMS Course Unit ID Enquiry (S581) |
| Primary Program | SGM733 |
| Controller | SGM733CL |
| Menu | Music School Administration -- LMS |
| Business Area | Music School Administration |
| Primary Users | LMS administrators, school administration users |
| Access Level | No in-module auth call; menu + IBM i object authority |
| Source Files | SGM733.RPG, SGM733CL.CLP, SGM733FM.DSPF |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the LMS Course Unit ID Enquiry module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the module |
| Epic 2: Finding and Viewing Units | US-002, US-003, US-004 | Searching, filtering, and viewing detail |
| Epic 3: Supporting Maintenance Programs | US-005 | Returning a selected ID to a caller |

---

## How to Access This Module

This module is accessed from the Music School Administration menu area as "LMS Course
Unit ID Enquiry".

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- LMS | option number not confirmed from source code | SGM733CL |

---

## Epic 1: Access

This epic covers how a user opens the module and what protections apply.

---

### US-001 | Access the LMS Course Unit ID Enquiry

**As a** LMS administrator,
**I want to** open the LMS Course Unit ID Enquiry screen from the menu,
**so that** I can review the register of LMS Course Unit IDs.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the CL wrapper starts the program, then the search
  and listing screen opens with the Status field already set to Active.
- Given I select the menu option, when the screen opens, then the current date and time
  are shown in the header and the screen title reads LMS Course Unit Enquiry.
- Given the module is invoked by the menu, when the mode flag is 'I', then only the I
  (enquiry) selection key is available and no ID is returned to anyone.

**Business Rules Covered:** BR-001 (no in-module auth call), BR-002 (two operating modes),
BR-003 (status defaults to Active), BR-012 (screen header from menu control file)

#### User Interface

**Screen:** LMS Course Unit ID Enquiry (green-screen title: 'LMS Course Unit Enquiry',
DDS record format: SCRN1). Row 4 holds the LMS Course Unit ID entry field (8 characters)
and the Status field (1 character, options A-Active / I-Inactive / blank for all). Rows 6-7
hold the column captions. Up to 15 listing rows follow. Command keys: Cmd01 = End,
Sel I = Enquiry, roll keys to page.

---

## Epic 2: Finding and Viewing Units

This epic covers locating LMS Course Units and reading their full detail.

---

### US-002 | Search and Page Through LMS Course Unit IDs

**As a** LMS administrator,
**I want to** start the listing at any LMS Course Unit ID I type in,
**so that** I can quickly reach the part of the register I am interested in.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an ID and press Enter (or change the search and re-enter), when the module
  positions the register at that ID, then the listing shows that unit and every unit with
  a higher ID, 15 rows per page.
- Given I leave the ID blank, when I press Enter, then the listing starts at the first
  record in the register.
- Given I reach the end of a page, when I press the roll keys, then the next page of
  matching records loads until no more records remain.
- Given the register contains no records at or after my ID, when I press Enter, then the
  subfile is empty and the screen simply re-displays with no rows.

**Business Rules Covered:** BR-004 (search starts at entered ID and lists onward)

#### User Interface

**Screen:** LMS Course Unit ID Enquiry listing (DDS record format: SCRN1/SCRN2). Each row
shows: Sel (selection mark), ID, Description, Abbreviation, Course Unit (unit reference),
Class Type, Status.

---

### US-003 | Filter the Listing by Status

**As a** LMS administrator,
**I want to** show only Active units, only Inactive units, or all units,
**so that** the listing contains exactly the population I need.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen just opened, when I read the Status field, then it already contains A
  (Active), and the listing shows only active units.
- Given I change Status to I and re-enter, when the listing reloads, then only inactive
  units are shown.
- Given I blank the Status field and re-enter, when the listing reloads, then both active
  and inactive units are shown.
- Given I change the status, when the module re-runs the search, then the page position
  resets to the first matching record.

**Business Rules Covered:** BR-003 (status filter defaults to Active)

---

### US-004 | View the Full Detail of an LMS Course Unit

**As a** LMS administrator,
**I want to** open the detail screen for any unit in the listing,
**so that** I can see the complete information including the linked course unit and the
last update history.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row with I and press Enter, when the detail screen opens, then it shows
  the Course Unit ID, description, abbreviation, course unit, course unit number, LMS class
  type with its text, status with its text, last updated by (number and name), last updated
  date and time.
- Given the unit's course unit reference has no matching course unit master record, when
  the detail opens, then the description and unit number areas are blank while the rest of
  the detail is still shown.
- Given the class type code or status code has no matching entry in the shared tables,
  when the detail opens, then the corresponding text area is blank.
- Given I press Cmd01 on the detail screen, when I return, then I am back on the same
  listing page with my search position preserved.

**Business Rules Covered:** BR-005 (parent course unit resolution), BR-006 (code to text
translation), BR-007 (last-updated-by name resolution), BR-008 (date storage and display
formats), BR-010 (invalid selection marks cleared), BR-011 (return to same listing)

#### User Interface

**Screen:** LMS Course Unit Enquiry detail (green-screen title: 'LMS Course Unit
Enquiry', DDS record format: SCRN4). Rows 4-18 show all detail fields. Command key:
Cmd01 = Return.

---

## Epic 3: Supporting Maintenance Programs

This epic covers the module's second use: acting as a pick-list for a maintenance program.

---

### US-005 | Select an LMS Course Unit ID for a Calling Maintenance Program

**As a** user of the LMS Course Unit maintenance screen,
**I want to** be dropped into this listing with an X selection key,
**so that** I can pick an LMS Course Unit ID and have it filled back into my maintenance
screen.

**Priority:** P1 -- Should Have | **Confidence:** Medium (caller program not staged)

#### Acceptance Criteria

- Given the maintenance program starts this module with a non-'I' mode flag, when the
  screen opens, then the command key line additionally shows X - Select record.
- Given I mark a row with X and press Enter, when the module ends, then the selected LMS
  Course Unit ID is returned to the calling program.
- Given I mark a row with I (enquiry) instead, when the detail screen opens, then no ID is
  returned and I can keep browsing.
- Given I enter any other value in the Sel column, when I press Enter, then the value is
  cleared and the listing re-displays with no ID returned.

**Business Rules Covered:** BR-002 (two operating modes), BR-010 (invalid selection marks
cleared)

#### User Interface

**Screen:** LMS Course Unit ID Enquiry in selection mode (DDS record format: SCRN1/SCRN2/
SCRN3). The X - Select record key is lit on the command key line only in selection mode.

---

## Known Gaps and Business Risks

| Area | What Business Needs to Know |
|---|---|
| No in-module auth call | The CL wrapper does not call SGM580 or GETUSR; access depends on the menu and object authority. See BR-001. |
| Calling maintenance program not staged | The selection-mode caller is not part of this module's staged source; its exact screens and behaviour are "Unable to determine from source code." |
| Silent not-found | A non-existent start ID silently lists from the first record at or after it; there is no confirmation that the typed ID exists. |
| Shared-table translation gaps | Blank text for an untranslatable code can be misread as missing data. |

---

## Considerations for Modernisation

1. Add an explicit "no records found from this ID" message for a blank result set.
2. Present class type and status as pick-lists sourced from the same code tables, with the
   raw code shown when no text exists.
3. Reuse the enquiry/selection dual mode as a standard lookup component across the LMS
   maintenance screens.
4. Replace the shared date utilities with native date handling.

---

*End of SGM733 User Stories (Business View v2.0)*
*Document standard: Business View v2 | December 2026*

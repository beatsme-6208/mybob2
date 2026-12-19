# Course Unit Conversion Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Course Unit
Conversion Enquiry module (S573, controller SGM588CL, program SGM588) from the
perspective of the people who use it. Stories are written in plain business language,
grouped by theme, with testable acceptance criteria traced to the staged source code.

---

## Metadata

| Field | Value |
|---|---|
| Module | Course Unit Conversion Enquiry (S573) |
| Primary Program | SGM588 |
| Controller | SGM588CL |
| Menu | Music School Administration (option number not confirmed from source) |
| Access Level | School User check via SGM580 (caller type SCH, minimum level 1, program SGM588) |
| Business Area | Music School Administration -- Course Master Data |
| Primary Users | Music school administration users, Education department users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SGM588CL.CLP, SGM588.RPG, SGM588FM.DSPF |

---

## Story Map Overview

The 3 user stories in this document are grouped into 2 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Browsing | US-001, US-002 | Authorised launch, viewing the conversion list |
| Epic 2: Conversion Selection | US-003 | Picking a conversion line for the caller |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SGM588CL |

---

## Epic 1: Access and Browsing

### US-001 | Launch The Enquiry And Pass The Authority Check

**As a** Music School Administration user,
**I want to** open the Course Unit Conversion Enquiry from the menu,
**so that** I can look up course unit conversion records, with access restricted to
authorised school users.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am at the Music School Administration menu, when I select Course Unit
  Conversion Enquiry, then the controller SGM588CL retrieves my user profile and calls
  SGM580 with caller type 'SCH', minimum level 1, and program name 'SGM588'.
- Given SGM580 returns a cancel code other than 'OK', then the controller ends and the
  enquiry screen never appears.
- Given SGM580 returns 'OK', then SGM588 starts in enquiry mode (flag 'I') and the
  conversion list is displayed.
- Given the module opens, then the menu title is read from the shared menu control file
  and the screen date comes from the DATE10 utility.

**Business Rules Covered:** BR-001, BR-002, BR-007, BR-008

---

### US-002 | View The Course Unit Conversion List

**As a** Music School Administration user,
**I want to** see the conversion records -- which units have been converted to which
other units --
**so that** I can check the conversion mapping used for course unit administration.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens from the menu, then the list starts at the first course unit
  (the controller passes unit number 0).
- Given the list is displayed, then one line is shown per conversion record, with the
  original unit (number, short name, description) and the conversion target (number,
  short name, description).
- Given a course unit with no conversion records, then it contributes no line to the
  list.
- Given the conversion list is longer than 15 lines, then only the first 15 lines fit
  the subfile and there is no on-screen way to page further (Change and Roll handlers
  are disabled in the current source).
- Given I press the Return command (Cmd 01), then the module ends and nothing is
  returned.

**Business Rules Covered:** BR-003, BR-004, BR-006

---

## Epic 2: Conversion Selection

### US-003 | Select A Conversion Line And Have Both Unit Numbers Returned

**As a** Music School Administration user,
**I want to** mark one conversion line with X and confirm,
**so that** the pair of units (original and converted) is passed back to the program
that launched the enquiry.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark exactly one list line with X and press Enter, then the program returns
  that line's original unit number and conversion target unit number into the caller's
  two output variables and ends.
- Given I press Enter with a mark other than X on a line, then the mark is cleared and
  the list re-displays with nothing returned.
- Given the caller is the plain controller SGM588CL, then the returned values are
  placed into the controller's &OGUNUM / &NGUNUM variables, which the controller does
  not use further.
- Given a read-only mode caller (non-'I' flag): the select column is disabled and no
  selection is possible; such a caller is Unable to determine from source code.

**Business Rules Covered:** BR-002, BR-005

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No paging | Lists longer than 15 lines are truncated silently; the command line still advertises "Roll Keys to Page". | US-002 |
| Read-only mode caller unknown | The non-'I' flag mode has no staged caller. | US-003 |
| File definitions not staged | SGMCCU, SGMCCUL1, SGMCCV, MENUCTL are not staged; the full conversion record layout is Unable to determine from source code. | US-002 |

---

## Considerations for Modernisation

1. Restore paging (roll-up handler is in source, disabled) or replace the subfile with
   a scrollable/filtered list so long conversion histories are fully viewable.
2. Confirm the read-only mode's live caller before simplifying the dual-mode design.
3. Recover the SGMCCV file definition into the migration baseline.
4. Keep the SGM580 authority gate in any re-implementation.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SGM588CL_Course_Unit_Conversion_Enquiry\ (SGM588CL.CLP, SGM588.RPG, SGM588FM.DSPF)*

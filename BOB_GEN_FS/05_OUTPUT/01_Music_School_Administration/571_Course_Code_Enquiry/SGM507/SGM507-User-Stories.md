# Course Code Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Course Code Enquiry
module (S571, controller SGM507CL, program SGM507) from the perspective of the people
who use it. Stories are written in plain business language, grouped by theme, with
testable acceptance criteria traced to the staged source code.

---

## Metadata

| Field | Value |
|---|---|
| Module | Course Code Enquiry (S571) |
| Primary Program | SGM507 |
| Controller | SGM507CL |
| Menu | Music School Administration (option number not confirmed from source) |
| Access Level | None enforced in staged source (no SGM580 check) |
| Business Area | Music School Administration -- Course Master Data |
| Primary Users | Music school administration users, Education department users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SGM507CL.clp, SGM507.rpg, SGM507FM.dspf |

---

## Story Map Overview

The 4 user stories in this document are grouped into 2 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Browsing | US-001, US-002, US-003 | Opening the enquiry, paging, searching from a code |
| Epic 2: Course Selection | US-004 | Picking a course for the calling program |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SGM507CL |

---

## Epic 1: Access and Browsing

### US-001 | Launch the Course Code Enquiry

**As a** Music School Administration user,
**I want to** open the Course Code Enquiry from the menu,
**so that** I can look up course master (course code) records.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am at the Music School Administration menu, when I select Course Code Enquiry,
  then the controller SGM507CL runs and calls SGM507.
- Given SGM507 starts, then the menu title is read from the shared menu control file and
  shown in the header, and the screen date is the system date with century from the
  DATE10 utility.
- Given the module opens, then a list of course records is displayed starting at the
  beginning of the course master (no search key typed).
- Given the controller and program themselves: no School User (SGM580) or access-level
  check is performed; access depends on the menu and IBM i object authority only.

**Business Rules Covered:** BR-001, BR-007, BR-008

---

### US-002 | Browse Course Records Page by Page

**As a** Music School Administration user,
**I want to** see a page of course records and page through the list,
**so that** I can review many courses without scrolling through one long screen.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the list is displayed, then each page shows at most 14 course lines, and only
  records whose status is active ('A') are shown.
- Given I press the Roll key, then the next 14 active course lines are loaded and
  displayed in sequence.
- Given the end of the course master is reached, then the screen re-displays with no new
  lines and no error is raised.
- Given a listed course, then its base short name is shown where a matching course base
  record exists (matched on base number with category and sub-category zero); otherwise
  the base name area is blank.

**Business Rules Covered:** BR-003, BR-004, BR-006

---

### US-003 | Restart the List From a Given Course Code

**As a** Music School Administration user,
**I want to** type a course short name and restart the list from there,
**so that** I can jump directly to a section of the course master instead of paging.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a course short name in the "Start at Course Code" field and confirm the
  change, then the list is re-positioned at that short name and reloaded.
- Given the typed short name exactly matches a course master record, then that course's
  number and description appear in the list header above the subfile.
- Given the typed short name does not exactly match any record, then the header area is
  blank and the list starts at or after the typed value.
- Given the typed value is beyond the last record, then the list comes up empty (silent
  miss; no message is shown).

**Business Rules Covered:** BR-002, BR-004

---

## Epic 2: Course Selection

### US-004 | Select a Course and Have It Returned to the Caller

**As a** Music School Administration user,
**I want to** mark one listed course with X and confirm,
**so that** the course I picked is passed back to the program that launched the enquiry.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark exactly one list line with X and press Enter, then the program returns
  that line's course short name and course number into the caller's two output
  variables and ends.
- Given I press Enter with no X marked, then nothing is returned and the list simply
  re-displays.
- Given I press Cmd 01 (Return/End), then the module ends without returning a selection.
- Given the caller is the plain controller SGM507CL, then the returned values are placed
  into the controller's local variables and discarded (the controller performs no
  further processing with them).

**Business Rules Covered:** BR-005

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No authorisation gate | Neither SGM507CL nor SGM507 checks the user; any menu-reachable profile can open the module. | US-001 |
| Silent search miss | A search key beyond the last record produces an empty list with no message. | US-003 |
| Stale-selection risk | If a marked line's record changed or was added after the page was loaded, the stale line values are returned without re-verification. | US-004 |
| File definitions not staged | SGMCCTL1 and SGMBSE DDS are not in staging; field meanings beyond program usage are Unable to determine from source code. | US-002 |

---

## Considerations for Modernisation

1. Add a standard School User (SGM580-style) authorisation gate in the controller.
2. Add "no records from here" feedback when the search key misses the end of file.
3. Re-verify a selected line against the file before returning it, to guard against
   stale subfile data.
4. Recover the SGMCCTL1 / SGMBSE file definitions into the migration baseline.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SGM507_Course_Search\ (SGM507CL.clp, SGM507.rpg, SGM507FM.dspf)*

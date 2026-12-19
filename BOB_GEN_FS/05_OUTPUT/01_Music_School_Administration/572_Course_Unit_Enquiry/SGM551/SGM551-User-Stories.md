# Course Unit Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Course Unit Enquiry
module (S572, controller SGM551CL, program SGM551) from the perspective of the people
who use it. Stories are written in plain business language, grouped by theme, with
testable acceptance criteria traced to the staged source code.

**Scope note:** a large portion of SGM551's interactive logic (search-field entry,
search-key switching, paging, X-select, I-details) is present in the source but
commented out. Stories are written for the behaviour the staged source currently
implements; the disabled capabilities are listed under Known Gaps so migration can
decide whether to restore them.

---

## Metadata

| Field | Value |
|---|---|
| Module | Course Unit Enquiry (S572) |
| Primary Program | SGM551 |
| Controller | SGM551CL |
| Menu | Music School Administration (option number not confirmed from source) |
| Access Level | None enforced in staged source (no SGM580 check) |
| Business Area | Music School Administration -- Course Master Data |
| Primary Users | Music school administration users, Education department users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SGM551CL.clp, SGM551.rpg, SGM551FM.dspf |

---

## Story Map Overview

The 3 user stories in this document are grouped into 2 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Browsing | US-001, US-002 | Opening the enquiry, viewing a page of units |
| Epic 2: Program-Driven Use | US-003 | Being launched pre-focused on a unit by another program |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SGM551CL |

---

## Epic 1: Access and Browsing

### US-001 | Launch the Course Unit Enquiry

**As a** Music School Administration user,
**I want to** open the Course Unit Enquiry from the menu,
**so that** I can look up course unit master records.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am at the Music School Administration menu, when I select Course Unit Enquiry,
  then the controller SGM551CL runs and calls SGM551 with unit number 999999 and a blank
  short name.
- Given SGM551 starts from the controller, then the module runs in enquiry-only mode
  (the selection flag stays off because the unit number is the 999999 sentinel).
- Given SGM551 starts, then the menu title is read from the shared menu control file and
  shown in the header, and the screen date is the system date with century from the
  DATE10 utility.
- Given the controller and program themselves: no School User (SGM580) or access-level
  check is performed; access depends on the menu and IBM i object authority only.

**Business Rules Covered:** BR-001, BR-002, BR-008, BR-009

---

### US-002 | View A Page Of Course Unit Records

**As a** Music School Administration user,
**I want to** see a page of course unit records,
**so that** I can review course unit master data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the search key is set to course unit short name (the
  default after the initial toggle) and the course unit file is positioned at the
  beginning.
- Given the list is displayed, then up to 10 course unit lines are shown, each with the
  unit short name, description, course short name, level, and type.
- Given the age-from / age-to / lessons-per-month columns are displayed, then in the
  current source their population code is commented out, so they appear blank/zero.
- Given I press the Return command (Cmd 01), then the module ends and nothing is
  returned.
- Given I press the Change, Roll, Toggle, or Search-Key-Fields commands, then in the
  current source their handlers are commented out, so the screen re-displays unchanged.

**Business Rules Covered:** BR-004, BR-005, BR-006

---

## Epic 2: Program-Driven Use

### US-003 | Be Launched Pre-Focused On A Course Unit

**As a** developer of another program that needs a course unit,
**I want to** call SGM551 with a real unit number or a unit short name,
**so that** the enquiry opens pre-focused on that unit instead of the whole list.

**Priority:** P2 -- Could Have | **Confidence:** Medium (caller-side usage is not in
this module's staged source)

#### Acceptance Criteria

- Given a calling program passes a non-blank unit short name, when SGM551 starts, then
  the search key is forced to course unit short name and the value is pre-filled into
  the screen field before the list is loaded.
- Given a calling program passes a real (non-999999) unit number, when SGM551 starts,
  then the "selection enabled" flag is switched on, so the design allows a selected
  unit to be returned to that caller.
- Given the passed values have been consumed, then the program blanks the short name
  parameter and zeroes the unit number parameter before the session loop begins.
- Note: because the selection-processing block is commented out in the current source,
  a program caller cannot actually receive a selected unit back today; the flag only
  reflects the design. Whether any live caller relies on the older selection behaviour
  is Unable to determine from source code.

**Business Rules Covered:** BR-002, BR-003

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Interactive logic disabled | Search-field entry, key toggle, paging, X-select and I-details are commented out; the screen help text still advertises them. The live module is effectively browse-only. | US-002 |
| Age/lessons columns blank | The 2014 columns are displayed but their population code is disabled. | US-002 |
| No authorisation gate | Neither the controller nor the program checks the user. | US-001 |
| File definitions not staged | SGMCCU and its views, SGMCCA, SGMCCT, SCHUSR, MENUCTL are not staged; field details beyond program usage are Unable to determine from source code. | US-002 |
| Program-caller contract unclear | The selection flag exists but the selection block is disabled, so no live caller can receive a unit back. | US-003 |

---

## Considerations for Modernisation

1. Decide the target behaviour: restore the commented interactive block (the logic is
   fully present in source) or simplify the screen to a documented browse-only list.
2. Re-enable or remove the age/lessons column population (SGMCCA chain) so the 2014
   columns carry real values.
3. Add a standard School User (SGM580-style) authorisation gate in the controller.
4. Recover the SGMCCU/SGMCCA/SGMCCT/SCHUSR file definitions into the migration baseline.
5. Replace the GOTO/toggle-key screen loop with a parameterised lookup service that
   preserves the four documented search keys.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SGM551_Course_Unit_Search\ (SGM551CL.clp, SGM551.rpg, SGM551FM.dspf)*

# Subject Master Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Subject Master
Enquiry module (S574, controller SGM593CL, program SGM593) from the perspective of
the people who use it. Stories are written in plain business language, grouped by
theme, with testable acceptance criteria traced to the staged source code.

**Scope note:** the interactive logic of SGM593 (search-field entry, paging, key
switching, the key picker, and the X-select processing) is present and ACTIVE in the
staged source. A column-7 audit of the calculation specification confirms this: in
this OPM fixed-format source a line is commented or disabled only when column 7 holds
`*` or `-`, and the `-`/`|` characters in the sequence-number area (columns 1-5) are
decorative nesting marks that do not disable the code. Column 7 is blank on all of
these interactive lines, so they execute and the module is a fully functional subject
enquiry screen. The stories below describe the behaviour the staged source
implements; the genuine remaining gaps (blank key descriptions, no controller
authorisation, un-staged file definitions) are listed under Known Gaps.

---

## Metadata

| Field | Value |
|---|---|
| Module | Subject Master Enquiry (S574) |
| Primary Program | SGM593 |
| Controller | SGM593CL |
| Menu | Music School Administration (option number not confirmed from source) |
| Access Level | None enforced in staged source (no SGM580 check) |
| Business Area | Music School Administration -- Subject Master Data |
| Primary Users | Music school administration users, Education department users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SGM593CL.CLP, SGM593.RPG, SGM593FM.DSPF |

---

## Story Map Overview

The 3 user stories in this document are grouped into 2 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Browsing | US-001, US-002 | Opening the enquiry, viewing subject records |
| Epic 2: Program-Driven Use | US-003 | Being launched by a maintenance program to pick a subject |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SGM593CL |

---

## Epic 1: Access and Browsing

### US-001 | Launch the Subject Master Enquiry

**As a** Music School Administration user,
**I want to** open the Subject Master Enquiry from the menu,
**so that** I can look up subject master records.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am at the Music School Administration menu, when I select Subject Master
  Enquiry, then the controller SGM593CL runs and calls SGM593 with subject number 0,
  a blank short name, and the enquiry flag 'I'.
- Given SGM593 starts from the controller, then the module runs in enquiry mode: the
  select column on list lines is protected (not editable) and the "X = Select" hint is
  hidden from the command line.
- Given SGM593 starts, then the menu title is read from the shared menu control file
  and shown in the header, and the screen date is the system date with century from
  the DATE10 utility.
- Given the controller and program themselves: no School User (SGM580) or access-level
  check is performed; access depends on the menu and IBM i object authority only.
- Given I press the Return command (Cmd 01) at any point, then the module ends and
  returns to the menu with nothing selected.

**Business Rules Covered:** BR-001, BR-002, BR-008, BR-009, BR-010

---

### US-002 | Browse Subject Master Records

**As a** Music School Administration user,
**I want to** see subject records -- number, short name, description, total duration
and per-session duration --
**so that** I can review subject master data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module is designed to list subjects, then each list line carries the
  subject number (zero-filled), the subject short name, the description, the total
  duration in hours (2 decimal places), and the duration per subject session (2
  decimal places), with up to 10 lines per page.
- Given the design offers two search keys -- subject short name and subject number --
  then the active key's "Start at" field is the editable one, the other start-at field
  is protected and blanked, and the "Now Searching on.." header shows the active key's
  description.
- Given a caller passes a non-zero subject number, then the enquiry opens pre-focused
  on the subject number key with that value in the start-at field.
- Given the user enters a search value and presses Change (key 02), then the search is
  re-run on that value and the list is repositioned and reloaded.
- Given the user presses the Roll key (03), then the next page of the list is loaded.
- Given the user presses Cmd 04, then the key-picker screen is shown; marking one of
  the available searches with X and pressing Enter switches to that search key.
- Given the user presses Cmd 05, then the active search key toggles (short name /
  number), the list is repositioned, and the screen is re-displayed.
- Given the module is running, then the subject list is loaded and displayed (the key
  switch turns the active key indicator on at start-up, so the file is positioned and
  a page is loaded).

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006

---

## Epic 2: Program-Driven Use

### US-003 | Be Launched By A Maintenance Program To Select A Subject

**As a** developer of a maintenance program that needs a subject,
**I want to** call SGM593 with a maintenance flag (and optionally a subject number to
pre-focus the list),
**so that** the user can mark a subject with X and I receive the subject number and
short name back.

**Priority:** P2 -- Could Have | **Confidence:** Medium (no maintenance caller is in
this module's staged source, but the selection and return path are active)

#### Acceptance Criteria

- Given a calling program uses a non-enquiry flag, when SGM593 runs, then the select
  column is editable, the "X = Select" hint is shown, and the session keeps
  redisplaying after each Enter (maintenance mode).
- Given the user marks one list line with X and presses Enter in maintenance mode,
  then that line's subject number and short name are copied into the program's two
  return parameters and the program ends, so the caller receives the selected subject.
- Given the caller is in enquiry mode (flag 'I'), then the selection test is false
  (the X mark is not acted on), the return parameters hold their initial values (zero
  and blank), and the session ends via the enquiry path.
- Given a subject number was passed, then the start-at field reflects it at start-up;
  no short-name input parameter exists (the short name is an output-only parameter),
  so a caller cannot pre-focus the enquiry on a short name.

**Business Rules Covered:** BR-002, BR-004, BR-006, BR-008

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Key descriptions blank | The key-description texts ("Now Searching on..", key picker rows) are never loaded anywhere in the staged source, so those areas display blank. | US-002 |
| No authorisation gate | Neither the controller nor the program checks the user. | US-001 |
| File definitions not staged | SGMSUB, SGMSUBL1, MENUCTL are not staged; field details beyond program usage are Unable to determine from source code. | US-002 |

---

## Considerations for Modernisation

1. Add the missing key-description texts and fix the program header, which documents
   the keys with the wrong (course-unit) field names.
2. Add a standard School User (SGM580-style) authorisation gate in the controller.
3. Recover the SGMSUB/SGMSUBL1/MENUCTL file definitions into the migration baseline.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SGM593CL_Subject_Master_Enquiry\ (SGM593CL.CLP, SGM593.RPG, SGM593FM.DSPF)*

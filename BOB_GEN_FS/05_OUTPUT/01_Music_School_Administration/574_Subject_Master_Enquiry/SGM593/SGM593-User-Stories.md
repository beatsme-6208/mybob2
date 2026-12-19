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

**Scope note:** a large portion of SGM593's interactive logic (search-field entry,
paging, key switching, the key picker, and the X-select processing) is present in the
staged source but marked disabled (the disabled-code marker of this source family: a
`-` or `|` character in the sequence-number area of the line). In particular, the loop
that switches on the active search key is disabled, so under a strict reading of the
staged source the subject list is never loaded and the screen shows the header only.
Stories are written for the behaviour the staged source currently implements where
that can be proved; the designed (disabled) capabilities are listed under Known Gaps
so migration can decide whether to restore them, and live-compiled behaviour that
cannot be confirmed is marked "Unable to determine from source code".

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

**Priority:** P0 -- Must Have | **Confidence:** Medium (see the staged-source caveat
below)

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
- Given the staged source, then the interactive handlers (Change for a new search,
  Roll for the next page, Cmd 04 key picker, Cmd 05 toggle) and the key-indicator loop
  are marked disabled; under a strict reading of the staged source the list is never
  positioned and the subfile area is not displayed, so the screen shows the header
  only and ends only via Cmd 01. Whether the live compiled program includes or
  excludes those marked lines is Unable to determine from source code.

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
this module's staged source, and the return path is in the disabled block)

#### Acceptance Criteria

- Given a calling program uses a non-enquiry flag, when SGM593 runs, then the select
  column is editable, the "X = Select" hint is shown, and the session keeps
  redisplaying after each Enter (maintenance mode).
- Given the user marks one list line with X and presses Enter in maintenance mode,
  then the design copies that line's subject number and short name into the program's
  two return parameters and ends.
- Given the staged source, then the copies into the return parameters sit in the
  disabled selection block, so under a strict reading a caller cannot receive a
  subject back and the return parameters always hold their initial values (zero and
  blank). Whether the live compiled program honours the selection is Unable to
  determine from source code.
- Given a subject number was passed, then the start-at field reflects it at start-up;
  no short-name input parameter exists (the short name is an output-only parameter),
  so a caller cannot pre-focus the enquiry on a short name.

**Business Rules Covered:** BR-002, BR-004, BR-006, BR-008

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Interactive logic disabled | Search entry, paging, key switching, the key picker, and X-select are marked disabled, including the key-indicator loop; under a strict reading the screen shows no subject lines at all, and the command line still advertises the disabled commands. | US-002, US-003 |
| Selection contract unusable | A maintenance caller expecting a selected subject back cannot get one in the staged source. | US-003 |
| Orphan active line | One active flag-test line floats inside the disabled selection block (25/10/13 change); harmless today, must be preserved or deliberately removed at migration. | US-003 |
| Key descriptions blank | The key-description texts ("Now Searching on..", key picker rows) are never loaded anywhere in the staged source, so those areas display blank. | US-002 |
| No authorisation gate | Neither the controller nor the program checks the user. | US-001 |
| File definitions not staged | SGMSUB, SGMSUBL1, MENUCTL are not staged; field details beyond program usage are Unable to determine from source code. | US-002 |

---

## Considerations for Modernisation

1. Decide the target behaviour: restore the disabled interactive blocks (the logic is
   fully present in the staged source) or redesign a documented browse-only screen
   whose help text matches the behaviour.
2. Verify the live compiled behaviour against the staged source before migration,
   since the disabled-line markers do not settle the running behaviour on their own.
3. Add the missing key-description texts and fix the program header, which documents
   the keys with the wrong (course-unit) field names.
4. Add a standard School User (SGM580-style) authorisation gate in the controller.
5. Recover the SGMSUB/SGMSUBL1/MENUCTL file definitions into the migration baseline.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SGM593CL_Subject_Master_Enquiry\ (SGM593CL.CLP, SGM593.RPG, SGM593FM.DSPF)*

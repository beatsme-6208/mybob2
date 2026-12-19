# Age Group Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Age Group Enquiry
module (S575, controller SGM583CL, program SGM583) from the perspective of the people
who use it. Stories are written in plain business language, grouped by theme, with
testable acceptance criteria traced to the staged source code.

**Scope note:** a 2012 change to this module ("Add call by CLP, only enquiry") is only
partially present in the staged source. The two lines that were supposed to block a
selection when the module is called from the menu (the "if the code is the 999
sentinel" test and the indicator switch it drives) are marked disabled (the
disabled-code marker of this source family: a `-` or `|` character in the
sequence-number area of the line), while the rest of the change remains active.
Stories are written for the behaviour the staged source currently implements where
that can be proved; the designed capabilities are listed under Known Gaps so
migration can decide whether to restore them, and live-compiled behaviour that cannot
be confirmed is marked "Unable to determine from source code".

---

## Metadata

| Field | Value |
|---|---|
| Module | Age Group Enquiry (S575) |
| Primary Program | SGM583 |
| Controller | SGM583CL |
| Menu | Music School Administration (option number not confirmed from source) |
| Access Level | None enforced in staged source (no SGM580 check) |
| Business Area | Music School Administration -- Age Group Master Data |
| Primary Users | Music school administration users, Education department users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SGM583CL.CLP, SGM583.RPG, SGM583FM.DSPF |

---

## Story Map Overview

The 3 user stories in this document are grouped into 2 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Browsing | US-001, US-002 | Opening the enquiry, viewing age group records |
| Epic 2: Program-Driven Use | US-003 | Being launched by a maintenance program to pick an age group |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SGM583CL |

---

## Epic 1: Access and Browsing

### US-001 | Launch the Age Group Enquiry

**As a** Music School Administration user,
**I want to** open the Age Group Enquiry from the menu,
**so that** I can look up age group master records.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am at the Music School Administration menu, when I select Age Group
  Enquiry, then the controller SGM583CL runs and calls SGM583 with the sentinel code
  999.
- Given SGM583 starts, then the menu title is read from the shared menu control file
  and shown in the header, and the screen date is the system date with century from
  the DATE10 utility.
- Given the controller and program themselves, no School User (SGM580) or access-level
  check is performed; access depends on the menu and IBM i object authority only.
- Given the sentinel 999 is always used as the list start code in the staged source,
  then the age group file is positioned past the last age group code (the positioning
  misses silently) and the first screen shows no list lines; I must type a real age
  group code and press Change to load the list from that code.
- Given I press the Return command (Cmd 01) at any point, then the module ends and
  returns to the menu with nothing selected.

**Business Rules Covered:** BR-001, BR-003, BR-007, BR-008

---

### US-002 | Browse, Page And Re-Search Age Group Records

**As a** Music School Administration user,
**I want to** see age group records -- code, description, short name, minimum and
maximum age -- and move through them in pages,
**so that** I can review age group master data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an age group code in the "Start at Age Group Code" field and press
  Change, then the list loads from that code with up to 15 lines per page; each line
  carries the age group code (zero-filled), the description (40 characters), the short
  name (8 characters), the minimum age (2 decimal places) and the maximum age (2
  decimal places).
- Given the list has loaded, then the subfile area is displayed (the display file
  shows the subfile only when at least one line has been loaded); when no lines are
  loaded, the subfile area is not shown.
- Given the list has loaded and more age groups remain, when I press the Roll key,
  then the next 15 lines are loaded and the screen re-displays; the Roll key is
  deactivated by the display file once the end of the age group file has been reached.
- Given the list is empty, when I press Enter, then the screen simply re-displays
  (no selection processing runs).
- Given the staged source, then unlike the sibling enquiry modules in this batch the
  re-search (Change) and paging (Roll) handlers are active, so browsing works as
  described above.

**Business Rules Covered:** BR-003, BR-004, BR-005

---

## Epic 2: Program-Driven Use

### US-003 | Select An Age Group And Have Its Code Returned

**As a** developer of a maintenance program that needs an age group,
**I want to** call SGM583 with a start code so the user can list age groups from
there,
**so that** the user can mark one with X and I receive the age group code back.

**Priority:** P2 -- Could Have | **Confidence:** Medium (the 2012 menu-call change is
only partially present in the staged source)

#### Acceptance Criteria

- Given a calling program passes an age group start code (any value other than the
  999 sentinel), when SGM583 runs, then the list opens at that code and the command
  line invites the user to select with an X.
- Given the user marks one list line with X and presses Enter, then the program
  copies that line's age group code into the return parameter and ends immediately,
  so the caller receives the selected code.
- Given the user types any other character on a line and presses Enter, then the
  design clears the mark and re-writes the line; in the staged source the clear is
  marked disabled while the re-write remains active, so the mark would persist on the
  line across re-reads (a quirk to note at migration).
- Given the staged source, then the 2012 "only enquiry" guard for menu calls (the
  "if 999" test and its indicator switch) is marked disabled while the selection
  condition still checks that (never-set) indicator; under a strict reading a menu
  call can also return a selected code, contrary to the documented intent. Whether
  the live compiled program enforces the enquiry-only restriction is Unable to
  determine from source code.

**Business Rules Covered:** BR-002, BR-006

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Partially disabled 2012 change | The "if 999" test and the selection-block indicator switch are marked disabled while the rest of the change is active. Under a strict reading a menu call can return a selected age group code, against the "only enquiry" intent. Live compiled behaviour is Unable to determine from source code. | US-001, US-003 |
| Empty initial list from the menu | The sentinel 999 is always used as the start code, so the list the user first sees is empty; a real code must be typed and Change pressed. If the disabled branch were restored, the menu list would start at the first age group. | US-001 |
| Non-X marks persist | The clear of an invalid select mark is disabled while the line update is active, so stray characters in the select column persist across re-reads in the staged source. | US-003 |
| Stray label in the page load | Line 127 defines an unused label ("READER") -- almost certainly a typing slip for a read operation; harmless at run time, to be corrected or removed at migration. | US-002 |
| No authorisation gate | Neither the controller nor the program checks the user; the controller also has no header comment at all. | US-001 |
| File definitions not staged | SGMAGE and MENUCTL are not staged; field details beyond program usage are Unable to determine from source code. | US-002 |

---

## Considerations for Modernisation

1. Complete or reverse the 2012 change: either restore the disabled "if 999" branch
   (menu calls block selection and the sentinel no longer becomes a start code) or
   delete the vestigial indicator and condition. Verify the live behaviour first.
2. Make the menu list start at the first age group (or a sensible default) instead of
   an empty page caused by the 999 sentinel start code.
3. Restore or remove the invalid-mark clear so the select column behaves
   consistently.
4. Add a standard School User (SGM580-style) authorisation gate in the controller.
5. Recover the SGMAGE/MENUCTL file definitions into the migration baseline and add a
   header comment block to the controller.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SGM583CL_Age_Group_Enquiry\ (SGM583CL.CLP, SGM583.RPG, SGM583FM.DSPF)*

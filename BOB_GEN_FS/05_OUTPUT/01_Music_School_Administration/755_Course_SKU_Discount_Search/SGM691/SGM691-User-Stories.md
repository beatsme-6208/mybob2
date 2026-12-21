# Course SKU Discount Search
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document collects the user stories of the **Course SKU Discount Search**
module (module S755, primary program SGM691). Stories are written in plain business
language; each is traceable to the staged source file SGM691.rpg (116 lines -- the
only staged file for this module; no CL controller and no display file are staged).
Where the source cannot prove a behaviour, the story says so explicitly ("Unable to
determine from source code.").

## Metadata

| Item | Value |
|---|---|
| Module | S755 -- Course SKU Discount Search |
| Primary Program | SGM691 (RPG, OPM; 116 lines, 5,070 bytes; source header banners are separator lines only -- no program note or author line in the staged source) |
| Controller | None -- the menu calls the RPG program directly; no CLP staged (build rule 10.4 analog; access enforced by the calling menu and IBM i object authority) |
| Menu | Course SKU Discount Search (module S755) |
| Access Level | Enforced by the calling menu and IBM i object authority; no in-program authorisation check exists |
| Source Files | 01_SOURCE_FILE\SGM691_Course_SKU_Discount_Search\SGM691.rpg (116 lines); display file SGM691FM NOT staged; no CLP staged |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Course SKU Discount Search | US-001, US-002, US-003, US-004 | Two-key search, row detail resolution, paging, new search |
| Epic 2: Access and Security | US-005 | Menu-level access control for a module with no built-in auth check |

## How to Access This Module

The module is reached from the menu option **Course SKU Discount Search** (module
S755). The menu calls the RPG program SGM691 directly -- no CL controller is
staged for this module. The module presents an interactive search screen listing
discount records -- up to 12 per screen -- with each row carrying the discount
percentage, the resolved SKU description, the resolved course description, and the
record's date range in day-month-year-with-century form. The menu definition itself
is not staged in the project sources, so the exact option number and call
parameters: Unable to determine from source code.

| Menu | Option | Called Program |
|---|---|---|
| Course SKU Discount Search (S755) | Unable to determine from source code (menu definition not staged) | SGM691 (direct RPG call, no CLP) |

## Epic 1: Course SKU Discount Search

### US-001 | Search discount records by course number and SKU number

**As a** school administration user
**I want** to enter a course number and a SKU number and see the matching discount
records on screen
**So that** I can check the discount terms for a course and product combination
without leaving the terminal session

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given the module is opened with its default keys, when it initialises, then both
  search keys (course number and SKU number, both numeric) are zeroed and the
  discount table is positioned at the head of the file (inference from
  set-position semantics; the table's key definition is not staged).
- Given the user enters a course number and SKU number and submits the new-search
  option, when the search runs, then the discount table is positioned on the
  two-field key with the course number as the first element and the SKU number as
  the second, and up to 12 matching records are loaded into the on-screen list.
- Given a key pair that matches no record, then the list is simply empty -- the
  module defines no "not found" message (no messages exist anywhere in the staged
  source).
- Given the module runs, then no database file is updated -- the module is strictly
  read-only with screen output only.

Business Rules Covered: BR-001, BR-002, BR-003, BR-007

Notes for Business Owners: the screen layout itself cannot be documented from the
staged source because the display file (SGM691FM) is not staged: Unable to
determine from source code.

### US-002 | See each discount's percent, descriptions, and date range on one row

**As a** school administration user
**I want** each listed discount to show its percentage, the SKU's description, the
course's description, and the record's date range in day-month-year form
**So that** I can read the discount terms in one line without looking up the SKU or
course separately

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given a loaded discount record, when the row is built, then the record's
  discount percentage is carried unchanged into the row.
- Given the record's SKU number, when the item master contains a matching record,
  then the item's description is shown on the row; when it does not, then the
  description field is blank and the row is still displayed.
- Given the record's course number, when the course master contains a matching
  record, then the course's description is shown on the row; when it does not,
  then the description field is blank and the row is still displayed.
- Given the record's two dates (stored as 6-digit year-month-day values), when the
  row is built, then each is converted to day-month-year form and extended to
  day-month-year-with-century (8 digits) for display.
- Given the display file is not staged, then the exact column presentation on
  screen: Unable to determine from source code.

Business Rules Covered: BR-004, BR-005

### US-003 | Page through the search results, 12 records per screen

**As a** school administration user
**I want** to page through the search results
**So that** I can review all matching discount records without overloading one
screen

Priority: P1 | Confidence: Medium

Acceptance Criteria:

- Given the user requests the next page (source comment: "Rollup Key Pressed?"),
  when the roll branch runs, then the load routine resumes from the saved file
  position and loads the next batch of up to 12 records.
- Given end of file during a load, then the remaining load attempts are no-ops and
  the list simply stops growing; no message is issued.
- Given the screen key that triggers the roll branch is defined by the unstaged
  display file, then the exact key: Unable to determine from source code.
- Given any row is displayed, then its per-row selection flag is blank -- the
  module provides no row-action path (read-only list).

Business Rules Covered: BR-003, BR-006, BR-013

### US-004 | Start a new search without leaving the module

**As a** school administration user
**I want** to change the course or SKU and reload the list
**So that** I can move directly from one discount enquiry to another

Priority: P1 | Confidence: Medium

Acceptance Criteria:

- Given the user changes the search keys on the screen and submits the new-search
  option (source comment: "New search option?"), when the reload branch runs, then
  the program resets the list position state, clears the on-screen list,
  repositions the discount table on the current key values, and reloads up to 12
  records.
- Given the screen field mapping that supplies the new key values is defined by the
  unstaged display file, then the exact mapping: Unable to determine from source
  code.
- Given the user presses the exit command (source annotation: "Cmd 01= Return"),
  when the exit branch runs, then the program ends and returns to the menu.

Business Rules Covered: BR-007, BR-008

## Epic 2: Access and Security

### US-005 | Menu-level access control for a module with no built-in auth check

**As a** school administration user responsible for system security
**I want** access to the course SKU discount search to be controlled at the menu
and object level
**So that** only authorised staff can read the discount table interactively

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a user who can reach menu option S755 and holds IBM i object authority on
  SGM691 and files TBLCSD, INVMST, SGMCCT, MENUCTL, SGM691FM, when the option is
  selected, then the search screen is presented.
- Given the module source, then it contains no call to any authorisation utility
  (no SGM580, no GETUSR, no other auth program) -- verified across the entire RPG
  program (116 lines); no CL controller exists in the staged entry path.
- Given a user without object authority, then the call fails at the IBM i level and
  no screen is presented (behaviour of the platform, not of the program).
- Note: the module performs no user filtering -- every authorised caller sees the
  same search scope, and no batch job is ever submitted.

Business Rules Covered: BR-011, BR-012

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Screen layout unknown | The display file SGM691FM is not staged; field positions, headings, and the command key list are undocumented. | US-001, US-002, US-003, US-004 |
| No CL controller staged | The menu calls the RPG program directly; whether a wrapper exists on the live system: Unable to determine from source code. | US-001, US-005 |
| Discount table key structure | TBLCSD's definition is not staged; the key order (course first, SKU second) is provable from the set-position key list, but the key's full structure and the table's other fields are not. | US-001 |
| Item master key structure | INVMST's definition is not staged; which key element the SKU matches: Unable to determine from source code. | US-002 |
| Command keys not verifiable | Exit/new-search/roll branch keys are defined by the unstaged display file; the source annotations are the only evidence of their business meaning. | US-003, US-004 |
| No in-program security | No authorisation call exists; access rests on menu and object authority only. | US-005 |
| Unused start-up reads | The system control record, both system date fetches, and the captured job name and user ID have no visible effect on output. | US-001 |
| Date utility placeholders | DATGET and DATCHG staged copies are placeholders; their behaviour is documented from call sites, not their own staged text. | US-002 |

## Considerations for Modernisation

1. Replace the position-and-scroll enquiry with a query screen that supports search
   by course number, SKU number, or description, with wildcard support (today only
   the staged two-key numeric position is provable).
2. Add an explicit "no records match" message; an empty list today is
   indistinguishable from a list still loading.
3. Surface the start/end nature of the two discount dates with clear column labels
   (the staged source proves the values are converted and displayed, but not the
   on-screen labels -- display file not staged).
4. Remove or wire the dead start-up reads (system control record, both date
   fetches, job name and user ID capture).
5. Consider adding an in-program authority check if the module is ever exposed
   beyond the controlled menu.

---

*End of SGM691 User Stories -- Business View v2.0, module S755.*
*Sources: 01_SOURCE_FILE\SGM691_Course_SKU_Discount_Search\ (SGM691.rpg, 116 lines; no CLP staged; no DSPF staged).*

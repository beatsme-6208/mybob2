# Exam Code Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document collects the user stories of the **Exam Code Enquiry** module
(module S724, primary program SXM692). Stories are written in plain business
language; each is traceable to the staged source files SXM692.rpg and SXM692CL.clp.
Where the source cannot prove a behaviour, the story says so explicitly ("Unable
to determine from source code.").

## Metadata

| Item | Value |
|---|---|
| Module | S724 -- Exam Code Enquiry |
| Primary Program | SXM692 (RPG, OPM; header: "EXAMINATION MASTER SEARCH PROGRAM", created by Janice Tay, modified 21/06/2021, note "Examination Master Enquiry") |
| Controller | SXM692CL -- thin wrapper; declares one 8-character parameter (declared default: blanks) and calls SXM692; no authorisation |
| Menu | Exam Code Enquiry (module S724) |
| Access Level | Enforced by the calling menu and IBM i object authority; no in-program authorisation check exists |
| Source Files | 01_SOURCE_FILE\SXM692_Exam_Code_Enquiry\SXM692.rpg (73 lines), SXM692CL.clp (9 lines); display file SXM692FM NOT staged |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Exam Code Enquiry | US-001, US-002, US-003, US-004 | Code-based search, paging, new search, update-date visibility |
| Epic 2: Access and Security | US-005 | Menu-level access control for a module with no built-in auth check |

## How to Access This Module

The module is reached from the menu option **Exam Code Enquiry** (module S724).
The menu calls the CL controller SXM692CL, which passes a single 8-character
search code (declared default: blanks) to program SXM692. The module presents an
interactive enquiry screen listing examination records -- up to 15 per screen --
with each record's examination name and its last update date converted to
day-month-year form. The menu definition itself is not staged in the project
sources, so the exact option number and call parameters: Unable to determine from
source code.

| Menu | Option | Called Program |
|---|---|---|
| Exam Code Enquiry (S724) | Unable to determine from source code (menu definition not staged) | SXM692CL -> SXM692 |

## Epic 1: Exam Code Enquiry

### US-001 | Search the examination master by exam code and view matching records

**As a** school administration user
**I want** to enter an examination code and see the matching examination records on
screen
**So that** I can check examination details without leaving the terminal session

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given the module is called with a search code, when it initialises, then it
  positions the examination master logical file on that code and loads up to 15
  records into the on-screen list.
- Given the default blank code from the controller, then the enquiry starts at the
  head of the file (inference from set-position semantics; the logical's key
  definition is not staged).
- Given a code that matches no record, then the list is simply empty -- the module
  defines no "not found" message (no messages exist anywhere in the staged source).
- Given the module runs, then no database file is updated -- the module is strictly
  read-only with screen output only.

Business Rules Covered: BR-001, BR-002, BR-003

Notes for Business Owners: the screen layout itself cannot be documented from the
staged source because the display file (SXM692FM) is not staged: Unable to
determine from source code.

### US-002 | Page through the enquiry results, 15 records per screen

**As a** school administration user
**I want** to page through the enquiry results
**So that** I can review the whole examination master without overloading one screen

Priority: P1 | Confidence: Medium

Acceptance Criteria:

- Given the user requests the next page (family template: roll key), when the roll
  branch runs, then the load subroutine resumes from the saved file position and
  loads the next batch of up to 15 records.
- Given end of file during a load, then the remaining load attempts are no-ops and
  the list simply stops growing; no message is issued.
- Given the screen key that triggers the roll branch is defined by the unstaged
  display file, then the exact key: Unable to determine from source code.

Business Rules Covered: BR-003, BR-005, BR-012

### US-003 | Start a new search without leaving the module

**As a** school administration user
**I want** to change the search code and reload the list
**So that** I can move directly from one examination enquiry to another

Priority: P1 | Confidence: Medium

Acceptance Criteria:

- Given the user changes the search code on the screen and submits, when the reload
  branch runs, then the program repositions on the current search field value,
  clears the on-screen list, and reloads up to 15 records.
- Given the family template maps the screen search field directly to the program's
  search field, then a changed code takes effect on the next reload -- the screen
  field mapping is not staged: Unable to determine from source code.
- Given the user presses the exit command (family convention: Cmd01), when the exit
  branch runs, then the program ends and returns to the menu.

Business Rules Covered: BR-006, BR-007

### US-004 | See each examination's last update date in day-month-year form

**As a** school administration user
**I want** each listed examination to show its last update date in the local
date form
**So that** I can tell how current each examination record is

Priority: P2 | Confidence: High

Acceptance Criteria:

- Given a loaded record with an update date, when the row is built, then the date
  is converted from year-month-day form to day-month-year form by the shared
  conversion utility and carried into the row data.
- Given the record's examination name, then it is shown exactly as stored -- the
  program moves it to the display field without transformation.
- Given the display file is not staged, then the exact column presentation on
  screen: Unable to determine from source code.

Business Rules Covered: BR-004

## Epic 2: Access and Security

### US-005 | Menu-level access control for a module with no built-in auth check

**As a** school administration user responsible for system security
**I want** access to the exam code enquiry to be controlled at the menu and object
level
**So that** only authorised staff can read the examination master interactively

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a user who can reach menu option S724 and holds IBM i object authority on
  SXM692CL, SXM692, and files SGMEXML1, MENUCTL, SXM692FM, when the option is
  selected, then the enquiry screen is presented.
- Given the module source, then it contains no call to any authorisation utility
  (no SGM580, no GETUSR, no other auth program) -- verified across the CL
  controller (9 lines) and the entire RPG program (73 lines).
- Given a user without object authority, then the call fails at the IBM i level and
  no screen is presented (behaviour of the platform, not of the program).
- Note: the module performs no user filtering -- every authorised caller sees the
  same enquiry scope, and no batch job is ever submitted.

Business Rules Covered: BR-010, BR-011

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Screen layout unknown | The display file SXM692FM is not staged; field positions, headings, and the command key list are undocumented. | US-001, US-002, US-003 |
| Logical key structure unknown | The key definition of SGMEXML1 is not staged; sibling programs chain it on the examination name, so the key likely leads with the name -- inference. | US-001 |
| Search parameter semantics | The controller's parameter defaults to blanks and its name suggests a grade-like value, but the menu is "Exam Code Enquiry"; what the 8-character code matches: Unable to determine from source code. | US-001 |
| Command keys not verifiable | Exit/reload/roll branch keys are defined by the unstaged display file; the family convention is inferred from sibling sources, not from this module. | US-002, US-003 |
| No in-program security | No authorisation call exists; access rests on menu and object authority only. | US-005 |
| Unused start-up reads | The system control record and system date fetch have no visible effect on output. | US-001 |

## Considerations for Modernisation

1. Replace the position-and-scroll enquiry with a query screen that supports search
   by code and by examination name (today only the staged 8-character position
   value is provable).
2. Resolve the search parameter semantics against the live system before migration;
   the staged source cannot prove what the 8-character code matches.
3. Add an explicit "no records match" message; an empty list today is
   indistinguishable from a list still loading.
4. Remove or wire the dead start-up reads (system control record, system date).
5. Consider adding an in-program authority check if the module is ever exposed
   beyond the controlled menu.

---

*End of SXM692 User Stories -- Business View v2.0, module S724.*
*Sources: 01_SOURCE_FILE\SXM692_Exam_Code_Enquiry\ (SXM692.rpg, 73 lines; SXM692CL.clp, 9 lines).*
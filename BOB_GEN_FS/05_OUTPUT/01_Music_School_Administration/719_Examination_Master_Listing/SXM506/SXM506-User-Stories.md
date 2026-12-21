# Examination Master Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document collects the user stories of the **Examination Master Listing** module
(module S719, primary program SXM506). Stories are written in plain business language;
each is traceable to the staged source SXM506.rpg. Where the source cannot prove a
behaviour, the story says so explicitly ("Unable to determine from source code.").

## Metadata

| Item | Value |
|---|---|
| Module | S719 -- Examination Master Listing |
| Primary Program | SXM506 (RPG, OPM; created 15/01/2001 by TEECH) |
| Controller | None -- no CLP wrapper staged; menu calls SXM506 directly |
| Menu | Examination Master Listing (module S719) |
| Access Level | Enforced by the calling menu and IBM i object authority; no in-program authorisation check exists |
| Source Files | 01_SOURCE_FILE\SXM506_Examination_Master_Listing\SXM506.rpg (72 lines) |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-004 | Menu-level access control for a program with no built-in auth check |
| Epic 2: Examination Master Reporting | US-001, US-002, US-003 | On-demand printing of the full examination master with update information and readable pagination |

## How to Access This Module

The module is reached from the menu option **Examination Master Listing** (module
S719). The menu calls program SXM506 directly; there is no CLP controller and no
display screen -- the program runs to completion and spools the listing to printer
file SXM506RPO. The menu definition itself is not staged in the project sources, so
the exact option number and call parameters: Unable to determine from source code.

| Menu | Option | Called Program |
|---|---|---|
| Examination Master Listing (S719) | Unable to determine from source code (menu definition not staged) | SXM506 (direct call, no CLP) |

## Epic 1: Access and Security

### US-004 | Menu-level access control for a program with no built-in auth check

**As a** school administration user responsible for system security
**I want** access to the examination master listing to be controlled at the menu and
object level
**So that** only authorised staff can obtain the full examination register printout

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a user who can reach menu option S719 and holds IBM i object authority on
  program SXM506 and on files SGMEXM, SCHUSR, SGMBSE, MENUCTL and printer file
  SXM506RPO, when the option is selected, then the listing runs to completion.
- Given the program source, then it contains no call to any authorisation utility
  (no SGM580, no GETUSR, no other auth program) -- verified across all 72 lines.
- Given a user without object authority, then the call fails at the IBM i level and no
  listing is produced (behaviour of the platform, not of the program).
- Note: the signed-on user id is read from job information at start-up but is not
  referenced by any visible operation, so no in-program user filtering exists.

Business Rules Covered: BR-011, BR-009, BR-010

Notes for Business Owners: Because the program performs no authority check of its own,
any profile that can call it can print the whole examination master. Object authority
on SXM506 and the four files is the only gate.

## Epic 2: Examination Master Reporting

### US-001 | Print the complete examination master listing on demand

**As a** school administration user
**I want** to print a listing of every examination on the examination master
**So that** I have an up-to-date hard copy of the examination register

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given the module is called, when it runs, then it writes a report header, one detail
  line per examination master record, and one report footer to printer file SXM506RPO.
- Given the program takes no parameters and shows no screen, then every run lists the
  whole examination master in physical file order; no record can be selected out.
- Given end of file on the examination master, then the loop ends, the footer is
  written, and the program ends.
- Given the program runs, then no database file is updated -- the module is strictly
  read-only with printer output.

Business Rules Covered: BR-001, BR-002, BR-007

Notes for Business Owners: The printed columns themselves cannot be documented from the
staged source because the printer file (PRTF) definition is not staged: Unable to
determine from source code.

### US-002 | See update information on each listed examination

**As a** school administration user
**I want** each listed examination to show the name and date of its last update
**So that** I can tell how current each examination record is

Priority: P2 | Confidence: Medium

Acceptance Criteria:

- Given an examination record with an update date, when the detail line is produced,
  then the date is converted from year-month-day form to day-month-year form by the
  shared conversion utility and carried into the printed detail data.
- Given the user id stored on the examination record, when the school user file is
  looked up on that id, then -- as coded -- the update-name field is set to blanks when
  the lookup succeeds, and takes the record-area school name when the lookup fails.
- Given this inverted behaviour, then whether the printed update-name column is correct
  or systematically wrong cannot be decided from the source alone: Unable to determine
  from source code. The anomaly is flagged for business review.

Business Rules Covered: BR-004, BR-005

Notes for Business Owners: This is the top defect candidate found in the source. A live
spool comparison against the expected output is recommended before any change.

### US-003 | Keep long listings readable with repeated page headers

**As a** school administration user reading a printed listing
**I want** every page of a long listing to carry the report header
**So that** each sheet is self-identifying

Priority: P2 | Confidence: High

Acceptance Criteria:

- Given the line counter exceeds 50 detail lines since the last header, when the next
  detail line is due, then a fresh report header is written and the counter resets.
- Given a listing of 50 or fewer records, then exactly one header and one footer are
  printed.
- Given the last partial page holds exactly 51 lines, then one redundant header is
  printed immediately before the footer (edge-case defect in the final overflow check);
  this is documented, not corrected, in this specification.

Business Rules Covered: BR-003, BR-007

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Update-name inversion | The name/blank assignment on the school user lookup appears inverted; the printed update-name column may be systematically wrong. Unable to determine from source code whether defect or intentional. | US-002 |
| Printer layout unknown | The PRTF member for SXM506RPO is not staged; printed columns, header and footer text are undocumented. | US-001 |
| No in-program security | No authorisation call exists in the program; access rests on menu and object authority only. | US-004 |
| Dead lookups | The course base chain, the system control record read, the system date fetch, and the user id read have no visible effect on output. | US-001, US-004 |
| Redundant header edge case | Exactly 51 lines on the last partial page prints one extra header before the footer. | US-003 |
| File layouts unknown | Definitions of SGMEXM, SCHUSR, SGMBSE, MENUCTL are not staged; field meanings are inferred from usage only. | US-001, US-002 |

## Considerations for Modernisation

1. Replace the parameter-less single-pass print with a configurable query/report so
   users can filter by school, exam type, or update-date range (today every run prints
   everything).
2. Resolve the update-name branch inversion (US-002) against live output before any
   migration; the fix is a two-line branch swap once confirmed.
3. Wire or remove the dead reads (system date, user id, system control record, course
   base chain) so the modernised report states exactly what it shows.
4. Move the hard-coded 50-line header threshold to report configuration.
5. Add spool completion feedback; the current program gives the operator no confirmation
   that the listing printed.
6. Consider adding an optional in-program authority check if the module is ever exposed
   beyond the controlled menu.

---

*End of SXM506 User Stories -- Business View v2.0, module S719.*
*Sources: 01_SOURCE_FILE\SXM506_Examination_Master_Listing\ (SXM506.rpg, 72 lines).*
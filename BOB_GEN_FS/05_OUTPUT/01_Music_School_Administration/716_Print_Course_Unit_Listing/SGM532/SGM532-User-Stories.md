# Print Course Unit Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document collects the user stories of the **Print Course Unit Listing** module
(module S716, primary program SGM532). Stories are written in plain business language;
each is traceable to the staged source SGM532.rpg (78 lines). Where the source cannot
prove a behaviour, the story says so explicitly ("Unable to determine from source
code.").

## Metadata

| Item | Value |
|---|---|
| Module | S716 -- Print Course Unit Listing |
| Primary Program | SGM532 (RPG report program, 78 lines) |
| Controller | None -- the menu calls the RPG directly (no CLP staged) |
| Menu | S716 "Print Course Unit Listing" (source: Menu and Programs - 16122026 SCH_Fritz.csv) |
| Access Level | Unable to determine from source code -- no authorization call exists in the program; access is enforced by the calling menu and IBM i object authority |
| Source Files | SGM532.rpg only (no CLP, no display file, no printer-file or database-file definitions staged) |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Entry control for the listing |
| Epic 2: Reporting | US-002, US-003 | The printed listing itself |
| Epic 3: Data Completeness and Integrity | US-004, US-005 | Row enrichment and read-only assurance |

## How to Access This Module

From the music school administration menu, select option S716 "Print Course Unit
Listing". The menu calls program SGM532 directly; there is no CLP wrapper and no
selection screen. The listing prints immediately.

| Menu | Option | Called Program | Source |
|---|---|---|---|
| Music school administration menu | S716 | SGM532 (direct call, no CLP) | Menu and Programs - 16122026 SCH_Fritz.csv |

## Epic 1: Access and Security

### US-001 | Run the listing from the authorized menu

As a school administration user
I want the course unit listing to be available only through the administration menu
So that unauthorised users cannot produce master-data printouts

Priority: P0 | Confidence: Medium

Acceptance Criteria:

- Given the menu shows option S716, when the option is selected, then program SGM532
  runs and prints the listing.
- Given a user cannot see option S716 in the menu, then the listing cannot be run from
  the menu (menu-level control).
- Given no CLP wrapper is staged, then no SGM580 or GETUSR authorization check runs
  inside the program -- access relies on the menu and IBM i object authority.
- Given the program reads the user profile name at start-up, then note that the value
  is never used -- no user-based restriction exists in the program.

Business Rules Covered: BR-003

Notes for Business Owners: the program itself applies no authorization and no logging;
if menu-level visibility is misconfigured, the listing is unprotected beyond IBM i
object authority.

User Interface: none -- the module has no display screen (no display file is staged).
The listing prints as soon as the option is selected.

## Epic 2: Reporting

### US-002 | Print all course units with their details

As a school administration user
I want a printed listing of every course unit in the system
So that I have an up-to-date hard-copy reference of the course unit master data

Priority: P2 | Confidence: High

Acceptance Criteria:

- Given the course unit listing source contains records, when the listing runs, then
  every record is printed as one detail row.
- Given the module takes no input, then no selection or filtering is possible -- the
  whole file prints.
- Given a record has a course number, then its row carries the unit number, level,
  class type code, unit description, unit code, certificate type code, minimum and
  maximum class size and next unit number.
- Given the printer file definition is not staged, then the exact column layout of the
  printed page cannot be determined from source code.

Business Rules Covered: BR-001, BR-008, BR-011

Notes for Business Owners: print order follows the record sequence of the logical source
file (keyed by unit code per cross-referenced analysis).

User Interface: none -- immediate print, no screen.

### US-003 | Readable multi-page output

As a school administration user
I want every printed page to carry the report header, and the run to finish with a
single footer
So that a multi-page listing stays readable and its completeness is evident

Priority: P2 | Confidence: High

Acceptance Criteria:

- Given printing starts, then the report header is written once at the start.
- Given the page overflow indicator turns on, then the header is reprinted at the top of
  the next page and the indicator is reset -- this check happens before every detail row
  and once more after the last record.
- Given all records have been printed, then exactly one report footer is written.
- Given the printer definition is not staged, then the page depth and header/footer text
  cannot be determined from source code.

Business Rules Covered: BR-005, BR-009, BR-010

User Interface: none -- output is the printed page only.

## Epic 3: Data Completeness and Integrity

### US-004 | Self-explanatory rows

As a curriculum user
I want each printed row to show the owning course name and the successor unit code
So that the listing can be read without cross-referencing other screens

Priority: P2 | Confidence: High

Acceptance Criteria:

- Given a course unit record, when the program looks up the course master by the
  record course number, then the course name is printed if the course exists.
- Given the course is missing, then the course name area is printed blank and no error
  is raised.
- Given a course unit record with a next-unit number, when the program looks up the
  course unit file by that number, then the successor unit code is printed if it exists.
- Given the successor is missing, then the next-unit code area is printed blank and no
  error is raised.

Business Rules Covered: BR-006, BR-007

Notes for Business Owners: blank areas are the only indication of a broken reference --
no warning is printed.

User Interface: none.

### US-005 | Printing changes no data

As a data owner
I want assurance that producing the listing does not alter any master data
So that the print can be run safely at any time

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given the source, then the module only opens, reads and chains the database files --
  no create, update or delete operation against any business file exists in the program.
- Given the run completes, then the only output is the printed report.

Business Rules Covered: BR-002

User Interface: none.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Printer layout unstaged | Header/footer text, detail columns and page depth cannot be determined from source code (SGM532RPO not staged). | US-002, US-003 |
| File definitions unstaged | Field layouts inferred from program usage plus published sibling analyses (SGM551, SGM530). | US-002, US-004 |
| No definition lines in member | Work fields are referenced but not declared in the staged member; completeness cannot be determined from source code. | US-002 |
| Header names SGM515 | Source header anomaly; flagged for traceability only. | US-002 |
| No in-program authorization | No SGM580/GETUSR call; protection relies on menu visibility plus object authority; user profile is read but unused. | US-001 |

## Considerations for Modernisation

1. Add selection criteria and on-demand filtering before any re-platforming.
2. Decode class type and certificate type codes at print time via the shared table
   utility (as the sibling enquiry does).
3. Add an explicit in-program authorization check if menu-level control is not trusted.
4. Capture the already-read user profile into the report header or an audit record.
5. Replace spoolfile printing with PDF/HTML to remove the dependency on the unstaged
   printer layout.
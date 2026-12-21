# SGM532 -- Print Course Unit Listing
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Status | Mermaid Source Location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | To be rendered separately | Section 5.2 of this document |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | To be rendered separately | Section 20 of this document |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | To be rendered separately | Section 19 of this document |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | To be rendered separately | Section 12.5 of this document and section 9A (Embedded ERD) |

No images are generated for this module; the mermaid source blocks below are the
authoritative diagram sources.

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

Print Course Unit Listing (module S716) is a small, self-contained RPG batch-style
report program. Menu option S716 calls program SGM532 directly -- there is no CLP
wrapper, no display screen and no selection parameters. The program reads every course
unit record from the course unit listing source file, enriches each row with the owning
course name and the successor unit code (both optional lookups, blank when missing), and
prints the result to printer file SGM532RPO with a page header on every page and a
single footer at the end. The module is read-only and contains no authorization logic,
no error messages and no user input.

### 1.1 Source Files Analyzed

| File | Lines | Role | Staged |
|---|---|---|---|
| SGM532.rpg | 78 | RPG report program -- the entire module | Yes (01_SOURCE_FILE\SGM532_Print_Course_Unit_Listing\) |
| CLP controller | -- | None staged; the menu calls the RPG directly | Not applicable (rule 10.4 module) |
| Display file (DSPF) | -- | None staged; the module has no screen | No |
| Printer file SGM532RPO | -- | Report layout definition | No -- Not found |
| File definitions (MENUCTL, SGMCCUL1, SGMCCT, SGMCCU) | -- | Database layouts | No -- Not found |

Column 7 ground truth for SGM532.rpg: 78 lines, 16 comment lines (column 7 = "*"), 0
lines with column 7 = "-". No commented-out code exists in the source.

### 1.2 Scope

In scope: the behaviour of SGM532 as staged (initialisation, report printing, overflow
handling, completion), its file access, and its single program call (DATE10). Out of
scope: the report layout (printer file not staged -- "Unable to determine from source
code."), menu-level access configuration (not in source), and the contents of the
database files (definitions not staged).

## 2. Program Overview

### 2.1 SGM532.rpg -- RPG Report Program

78 lines of fixed-format OPM RPG. Structure:

- H-specifications (lines 1-6): header comments -- program name SGM532 (note: the
  internal header comment line names SGM515 -- a source anomaly), created 30/05/2000 by
  Janice Tay, Yamaha requirement "Printing of Course Unit Master".
- F-specifications (lines 7-12): five files -- MENUCTL (disk, unique key), SGMCCT
  (disk, keyed), SGMCCU (disk, keyed), SGMCCUL1 (disk, keyed; a renamed record format
  RSGMCCU is declared on line 11, the same pattern as program SGM530), and SGM532RPO
  (printer file, device 01).
- I-specifications (lines 15-16): the system data structure, positions 254-263 mapped
  to the user profile name field (read but never used afterwards).
- C-specifications (lines 17-78): the mainline and three subroutines -- INIT, OVRFLW,
  PRTDTA. No D-specifications exist in the staged member; the work fields referenced by
  the calculation logic are not declared anywhere in the member (see section 23.3).

No CLP, no display file, no query member and no submit-job logic exist in the staged
source.

### 2.2 Missing Staged Components (Not found)

| Component | Status |
|---|---|
| CLP wrapper | Not staged -- the menu calls SGM532 directly (rule 10.4 module) |
| SGM532RPO printer file definition | Not found -- layout "Unable to determine from source code." |
| MENUCTL / SGMCCUL1 / SGMCCT / SGMCCU file definitions | Not found -- layouts inferred from program usage plus the published SGM551/SGM530 analyses |

## 3. Functional Specification

### 3.1 Initialisation (INIT subroutine)

Opens the menu control table, chains the start-up control record on key 1, and closes
the file. The found/not-found indicator is never tested. Then calls the shared date
utility DATE10, passing the run-date field with the "with century" option, and ends.

### 3.2 Print Data (PRTDTA subroutine)

Writes the report header. Then reads the first course unit record from SGMCCUL1. While
the end-of-file indicator is not set:

1. Checks the page overflow indicator (via OVRFLW -- reprints the header if it is on).
2. Builds the detail row: unit number, course name area (cleared first), level, class
   type, unit description, unit code, certificate type, maximum class size, minimum
   class size, next unit number.
3. Chains the course master (SGMCCT) by the record course number; if found, the course
   name fills the cleared area.
4. Chains the course unit file (SGMCCU) by the next-unit number; if found, the
   successor unit code fills the cleared next-unit-code area.
5. Writes the detail row to printer file SGM532RPO.
6. Reads the next course unit record.

The loop ends at end of file.

### 3.3 Overflow Check (OVRFLW subroutine)

If the page overflow indicator is on: writes the report header and resets the indicator.
The indicator is set by the printer file when the page limit is reached; the printer
definition is not staged, so the page depth "Unable to determine from source code."

### 3.4 Completion

After the print loop: one final overflow check, then the report footer is written once,
and the program ends (last-record indicator set, return).

## 4. Logical Application Structure

Single RPG program, no overlays, no job, no batch submission:

- Mainline: INIT -> PRTDTA -> OVRFLW (final) -> WRITEFOOTER -> END.
- INIT: control record read plus run date.
- PRTDTA: header, sequential read loop with two optional lookups per record, detail
  write.
- OVRFLW: conditional header reprint.
- External: one CALL (DATE10); four disk files (one control, three data); one printer
  file.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Program starts; reads the start-up control record from the menu control table (chain
   on key 1; the not-found indicator is not tested).
2. Calls the shared date utility to obtain the current date with century.
3. Writes the report header (first page).
4. Reads the first course unit record from the course unit listing source.
5. While more records exist: check the page overflow indicator (reprint the header if
   it is on); build the detail row from the record; look up the course name (blank if
   the course is missing); look up the next unit code (blank if the successor is
   missing); write the detail row; read the next record.
6. When end of file is reached: make a final overflow check, then write the report
   footer once.
7. End the program.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start program] --> B[Read start-up control record from menu control file]
    B --> C[Get current date via DATE10]
    C --> D[Write report header]
    D --> E[Read first course unit record]
    E --> F{More records}
    F -- yes --> G[Check page overflow indicator]
    G --> H[Enrich row with course name and next unit code]
    H --> I[Write report detail row]
    I --> J[Read next course unit record]
    J --> F
    F -- no --> K[Final overflow check]
    K --> L[Write report footer once]
    L --> M[End program]
```

## 6. Decision Logic

| # | Decision | Condition | True Branch | False Branch |
|---|---|---|---|---|
| D1 | Page overflow check | Overflow indicator on | Reprint header, reset indicator | Continue |
| D2 | End of file on listing source | End-of-file indicator on | Exit loop, final overflow check plus footer | Process the record |
| D3 | Course lookup found | Chain to SGMCCT by course number finds a record | Course name printed | Course name area stays blank |
| D4 | Successor lookup found | Chain to SGMCCU by next-unit number finds a record | Successor unit code printed | Area stays blank |

All decisions are non-fatal: no branch raises an error or message.

## 7. State Transitions

The module persists no state. It is read-only: no create/update/delete against any
business file. Run lifecycle: initialising -> printing -> complete (last-record
indicator set on return). The page overflow indicator is the only mutable flag, set by
the printer file and reset by the program after a header reprint.

## 8. Business Rules
# Print Course Unit Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Print Course Unit Listing** module
(module S716, primary program SGM532). It is written in plain business language for
functional readers; program identifiers appear only where they are the evidence source.
Every rule is traceable to the staged source member SGM532.rpg (78 lines). Where the
source cannot prove a behaviour, the document says so explicitly ("Unable to determine
from source code.").

Staged source for this module: SGM532.rpg only. No CLP controller, no display file, no
printer-file definition, and no database-file definitions are staged. The module runs as
an immediate batch-style print: it reads the course unit records, enriches each row with
the owning course name and the successor unit code, and writes the result to a printer
file.

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

Print Course Unit Listing produces a hard-copy listing of the course unit master data.
Menu option S716 calls program SGM532 directly. The program:

1. reads its start-up control record from the menu control table;
2. obtains the current date from the shared date utility;
3. reads every course unit record from the course unit listing source (a logical file
   keyed by unit code);
4. for each record, looks up the owning course name and the successor unit code;
5. prints one detail row per course unit, with a page header on every page and a single
   footer at the end;
6. changes nothing -- the module is read-only.

| Program | Type | Purpose |
|---|---|---|
| SGM532 | RPG report program (78 lines) | Prints the course unit listing; called directly by menu S716 |
| DATE10 | Shared utility (CTLSRC) | Returns the current date with century |

The program header comments record: created 30/05/2000 by Janice Tay; Yamaha requirement
"Printing of Course Unit Master". Note the anomaly: the header comment line names SGM515
although the program is SGM532 (see Known Gaps).

## 2. How to Access This Module

From the music school administration menu, select option S716 "Print Course Unit
Listing". The menu calls program SGM532 directly -- there is no CLP wrapper and no
selection screen: the listing prints as soon as the option is selected.

| Menu | Option | Called Program | Source |
|---|---|---|---|
| Music school administration menu | S716 | SGM532 (direct call, no CLP) | Menu and Programs - 16122026 SCH_Fritz.csv |

Access is enforced by the calling menu and IBM i object authority. No authorization
program is called by this module (see section 9).

## 3. User Stories

Full stories with acceptance criteria are in SGM532-User-Stories.md.

1. US-001 -- Run the listing from the authorized menu (access and security)
2. US-002 -- Print all course units with their details (reporting)
3. US-003 -- Readable multi-page output with header and footer (reporting)
4. US-004 -- Self-explanatory rows with course name and next unit code (data completeness)
5. US-005 -- Assurance that printing changes no data (data integrity)

## 4. Business Rules

### BR-001: The listing covers every course unit -- no selection criteria

The program prints every course unit record held in the course unit listing source. The
source contains no input screen, no parameters and no selection logic: selecting menu
option S716 prints the whole file.
Source: SGM532.rpg lines 17-32 (mainline), lines 55-77 (PRTDTA: sequential read loop; no input or selection operations anywhere in the source).

### BR-002: The module is read-only

The module reads the menu control table, the course unit listing source, the course
master and the course unit file, but it never creates, updates or deletes any business
record. Its only output is the printed report.
Source: SGM532.rpg -- no create/update/delete operations against any database file appear anywhere in the source; only printer writes (header/detail/footer).

### BR-003: Start-up control record read, not verified

At start-up the program opens the menu control table, chains the control record on key
1, and closes it. The not-found indicator is never tested: the program continues even if
the control record is absent. This is the established pattern across the program family.
Source: SGM532.rpg lines 37-46 (INIT: OPEN, CHAIN on key 1 with indicator 99 untested, CLOSE).

### BR-004: Run date obtained with century

The program calls the shared date utility DATE10, passing the run-date field with the
"with century" option. Where the date appears on the printed page cannot be determined
from source code (printer file not staged).
Source: SGM532.rpg lines 43-44 (CALL DATE10, PARM run-date field, with century).

### BR-005: Page header on first page and on every page overflow

The report header is written once at the start of printing. The page overflow indicator
is checked before every detail row and once more after the last record; whenever the
indicator is on, the header is reprinted and the indicator reset. The indicator itself is
set by the printer file when the page limit is reached; the printer definition is not
staged, so the page depth cannot be determined from source code.
Source: SGM532.rpg lines 48-53 (OVRFLW), line 56 (first header), line 59 (check inside loop), line 27 (final check).

### BR-006: Course name lookup -- blank when the course is missing

For each course unit record, the program looks up the course master by the record's
course number. If the course exists, the course name is printed on the row; if it does
not, the course name area is left blank. No error or message is raised.
Source: SGM532.rpg lines 61-63 (clear course name area, chain course master by course number, move course name only when found).

### BR-007: Next unit code lookup -- blank when the successor is missing

The program looks up the course unit file by the record's next-unit number. If the
successor unit exists, its unit code is printed on the row; if it does not, the area is
left blank. No error or message is raised.
Source: SGM532.rpg lines 71-74 (clear next-unit code area, chain course unit file by next-unit number, move the successor unit code only when found).

### BR-008: One detail row per course unit record

Every course unit record produces exactly one detail row carrying: unit number, level,
class type code, unit description, unit code, certificate type code, minimum class size,
maximum class size and next unit number -- plus the enriched course name (BR-006) and
next unit code (BR-007). The exact column placement of these values on the printed page
cannot be determined from source code (printer file not staged).
Source: SGM532.rpg lines 60-75 (PRTDTA: build the row, then WRITEDETAIL).

### BR-009: Report footer written exactly once

After the last record is printed and a final overflow check is made, the program writes
the report footer once, then ends.
Source: SGM532.rpg lines 27-28 (final OVRFLW then WRITEFOOTER in the mainline).

### BR-010: End of file terminates the print run

When no further course unit record exists (end of file on the listing source), the print
loop ends and the program completes.
Source: SGM532.rpg lines 57-58 (READ with end-of-file indicator, loop while not at end), lines 76-77 (next record read, loop close).

### BR-011: Print order follows the listing source record sequence

Records print in the record sequence of the course unit listing source. That logical file
is keyed by unit code (cross-referenced from the published SGM551 and SGM530 analyses);
its DDS definition is not staged, so the exact ordering cannot be determined from source
code.
Source: SGM532.rpg line 10 (file declaration SGMCCUL1), lines 57 and 76 (sequential READ); cross-reference 05_OUTPUT\01_Music_School_Administration\30_Course_Unit_Enquiry\SGM551\SGM551-ERD.md.

## 5. Process Flow

1. Program starts; reads the start-up control record from the menu control table (chain
   on key 1; the not-found indicator is not tested).
2. Calls the shared date utility to obtain the current date with century.
3. Writes the report header (first page).
4. Reads the first course unit record from the course unit listing source.
5. While more records exist: check the page overflow indicator (reprint the header if
   it is on); build the detail row from the record; look up the course name (blank if
   the course is missing); look up the next unit code (blank if the successor is
   missing); write the detail row; read the next record.
6. When end of file is reached: make a final overflow check, then write the report
   footer once.
7. End the program.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start program] --> B[Read start-up control record from menu control file]
    B --> C[Get current date via DATE10]
    C --> D[Write report header]
    D --> E[Read first course unit record]
    E --> F{More records}
    F -- yes --> G[Check page overflow indicator]
    G --> H[Enrich row with course name and next unit code]
    H --> I[Write report detail row]
    I --> J[Read next course unit record]
    J --> F
    F -- no --> K[Final overflow check]
    K --> L[Write report footer once]
    L --> M[End program]
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| None | -- | The module takes no input and performs no field validation. Missing course or next-unit references do not raise errors; the affected areas are printed blank (BR-006, BR-007). |

No user input exists in this module, so no input validation is possible. Whether any
menu-level access checks apply cannot be determined from source code.

## 7. Data Entities

| Business Entity | Physical File | Role |
|---|---|---|
| Course Unit Listing Source | SGMCCUL1 (logical file, keyed by unit code per cross-referenced analysis) | Primary read source; one printed row per record |
| Course Unit | SGMCCU | Looked up by next-unit number to obtain the successor unit code |
| Course | SGMCCT | Looked up by course number to obtain the course name |
| Menu Control | MENUCTL | Start-up control record read (chain on key 1) |
| Course Unit Report Output | SGM532RPO (printer file) | Report header/detail/footer output |

Field-level detail is in SGM532-ERD.md. File definitions are not staged; field meanings
are cross-referenced from the published SGM551 and SGM530 analyses.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Returns the current date with century into the run-date field | Available (CTLSRC) |

No other program is called. The three internal subroutines (initialisation, print data,
overflow check) are part of SGM532 itself. No SGM580 or GETUSR authorization call exists
anywhere in the staged source.

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| MENUCTL | Open, chain on key 1, close | Start-up control record |
| SGMCCUL1 | Sequential read (first to last) | Course unit records to print |
| SGMCCT | Chain by course number | Course name lookup |
| SGMCCU | Chain by next-unit number | Next unit code lookup |

File definitions are not staged. No file is written, updated or deleted by this module.

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Run the listing (menu option S716) | Menu visibility for option S716 + IBM i object authority to SGM532 | No CLP wrapper; no SGM580/GETUSR call in the program |

- No CLP controller is staged; the menu calls SGM532 directly. Access is enforced by the
  calling menu and IBM i object authority.
- No SGM580 or GETUSR authorization call exists in the staged entry point or anywhere
  else in the source. No authorization program should be assumed that is not in source.
- The program reads the signed-on user profile name from the system data structure at
  start-up, but never uses it -- no user-based restriction, logging or message routing
  is applied (see Known Gaps).

## 10. Error Messages

| Message | When Shown |
|---|---|
| None | The source contains no message identifiers, no message-sending operations and no error branches. Missing lookups leave the affected areas blank (BR-006, BR-007); a missing start-up control record is not detected (BR-003). |

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Printer file not staged | The printed layout -- header text, detail columns, footer text, page depth -- cannot be determined from source code (SGM532RPO definition missing). | All |
| File definitions not staged | MENUCTL, SGMCCUL1, SGMCCT and SGMCCU layouts are inferred from the program usage and cross-referenced published analyses; exact field sizes and keys cannot be determined from source code. | US-002, US-004 |
| No definition lines in staged member | The staged source references work fields that are not declared in the member itself; whether the member is complete cannot be determined from source code. | US-002 |
| Header names SGM515 | The program header comment names SGM515 although the program is SGM532 -- a source anomaly, not a functional difference; flagged for traceability. | US-002 |
| Start-up control record not verified | The menu control chain is never tested for found/not-found; the program prints even if the control record is missing (established family pattern). | US-001 |
| User profile read but unused | The user profile is read at start-up but never used; no user-based control exists in the program. | US-001, US-005 |

## 12. Considerations for Modernisation

1. Add selection criteria (course, level, status) -- the current whole-file print offers
   no filtering.
2. Decode class type and certificate type codes at print time; the sibling course unit
   enquiry module decodes them via the shared table utility (TBLF04, Available (MMSRC)),
   while this module prints the stored codes as-is.
3. Add an explicit authorization check at entry if the menu-level control is to be
   reinforced in-program.
4. Replace spooled printing with an on-demand PDF/HTML output to remove the dependency on
   the unstaged printer layout.
5. Record the user profile (already read at start-up) in the report header or an audit
   trail.
6. Consider free-format conversion; the logic is simple enough to migrate with low risk.## 9. User Stories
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
   printer layout.## 9A. Embedded ERD (Business View)
# Print Course Unit Listing
## Entity Relationship Diagram (Business View)

> **Module:** Print Course Unit Listing (SGM532; no CLP -- menu calls the RPG directly)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** MENUCTL, SGMCCUL1, SGMCCT, SGMCCU; printer file SGM532RPO
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Course Unit Listing Source | SGMCCUL1 (logical file; keyed by unit code per cross-referenced analysis) | Unit code (logical key, per cross-reference) | Primary read source -- one printed detail row per record; read sequentially first to last |
| Course Unit | SGMCCU | Unit number | Lookup file -- looked up by next-unit number to obtain the successor unit code |
| Course | SGMCCT | Course number | Lookup file -- looked up by course number to obtain the course name |
| Menu Control | MENUCTL | Control key (chained on 1) | Start-up control record; chained at start, not-found indicator not tested |
| Course Unit Report Output | SGM532RPO (printer file) | Header/detail/footer record formats | Report output -- header per page, one detail row per record, one footer at end |

## 2. ERD Diagrams

### Figure 1 -- Course Unit Listing Data Relationships

> **Figure 1 -- Course Unit Listing Data Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE {
        number CourseNumber
        string CourseName
    }
    COURSE_UNIT {
        number UnitNumber
        string UnitCode
    }
    COURSE_UNIT_LISTING_SOURCE {
        number UnitNumber
        number CourseNumber
        number Level
        string ClassType
        string UnitDescription
        string UnitCode
        string CertificateType
        number MinClassSize
        number MaxClassSize
        number NextUnitNumber
    }
    COURSE ||--o{ COURSE_UNIT : "groups"
    COURSE_UNIT_LISTING_SOURCE }o--o| COURSE : "looks up course name by course number"
    COURSE_UNIT_LISTING_SOURCE }o--o| COURSE_UNIT : "looks up next unit code by next unit number"
```

Menu Control (MENUCTL) and the report output (SGM532RPO) are listed in the Entity
Overview and Entity Definitions but are deliberately not drawn as relationship partners
of the data entities: the menu control record is a start-up read with no data link, and
the printer file is an output target, not a data relationship.

## 3. Entity Definitions

> Field meanings are cross-referenced from the published SGM551 and SGM530 analyses
> (same physical files). The file definitions themselves are NOT staged; exact field
> sizes, keys and nullability cannot be determined from source code. Type basis: uses
> of the field in a numeric-add operation imply numeric; uses in a character-move
> operation imply alphanumeric.

### 3.1 Course Unit Listing Source (SGMCCUL1)

Primary read source. The program reads it sequentially (first record to last); a renamed
record format (RSGMCCU) is declared for this file, matching the declaration pattern of
course unit maintenance program SGM530. Fields referenced by this module:

| Business Field | Type | Business Meaning | Source Field |
|---|---|---|---|
| Unit number | numeric | Course unit number printed in the row | SGUNUM (line 60) |
| Course number | numeric | Owning course; lookup key to Course | SGCNUM (lines 62-63) |
| Level | numeric | Teaching level | SGULVL (line 64) |
| Class type | alphanumeric | Class type code, printed as stored | SGUTYP (line 65) |
| Unit description | alphanumeric | Full descriptive name of the unit | SGUDSC (line 66) |
| Unit code | alphanumeric | Short name of the unit | SGUSNM (line 67) |
| Certificate type | alphanumeric | Certificate type code, printed as stored | SGUCTY (line 68) |
| Max class size | numeric | Maximum class size | SGUMAX (line 69) |
| Min class size | numeric | Minimum class size | SGUMIN (line 70) |
| Next unit number | numeric | Successor unit; lookup key to Course Unit | SGUNCU (lines 71-73) |

### 3.2 Course Unit (SGMCCU)

Lookup file for the successor unit. The program clears the next-unit code area, chains
this file by the next-unit number, and takes the successor unit code if found.

| Business Field | Type | Business Meaning | Source Field |
|---|---|---|---|
| Chain key | numeric | Value used for the lookup -- the next-unit number from the listing source | WGUNCU (lines 71-73) |
| Unit code | alphanumeric | Successor unit short name, printed in the row | SGUSNM (line 74) |

Note: the key field of SGMCCU itself cannot be determined from source code (the file
DDS is not staged); the lookup uses the next-unit number value as the chain argument.

### 3.3 Course (SGMCCT)

Lookup file for the course name. The program clears the course name area, chains this
file by the record course number, and takes the course name if found.

| Business Field | Type | Business Meaning | Source Field |
|---|---|---|---|
| Course number | numeric | Chain key -- the listing source record course number | SGCNUM (lines 62-63) |
| Course name | alphanumeric | Printed in the row when the course exists | SGCSNM (line 63) |

Note: the sibling course master analysis (SGM530) also shows a course description
field; this module does not read it.

### 3.4 Menu Control (MENUCTL)

Start-up control record. Chained on key 1 at start-up; the found/not-found indicator is
not tested (established family pattern -- see Known Gaps).

| Business Field | Type | Business Meaning | Source Field |
|---|---|---|---|
| Control key | -- | Chain argument 1 (start-up control record) | line 40 |

Layout of MENUCTL cannot be determined from source code (definition not staged).

### 3.5 Course Unit Report Output (SGM532RPO, printer file)

Output target. The program writes three record types: a header record (first page and
after every page overflow), a detail record (one per course unit record) and a footer
record (once at the end). The printer file definition is not staged; its layout,
header/footer text and page depth cannot be determined from source code.

## 4. Relationship Descriptions

1. **Course groups Course Unit.** Each course unit belongs to exactly one course (the
   listing source record carries the owning course number). Established by the
   cross-referenced SGM551/SGM530 analyses; not independently provable from this
   module source beyond the course number lookup.
2. **Listing source looks up Course name (optional).** For each printed row the program
   chains SGMCCT by the record course number. Found: the course name is printed. Not
   found: the course name area stays blank; no error. Many listing rows may reference
   the same course; a row may also reference no course at all.
3. **Listing source looks up Course Unit code (optional).** For each printed row the
   program chains SGMCCU by the record next-unit number. Found: the successor unit code
   is printed. Not found: the area stays blank; no error. The successor reference is a
   curriculum-sequence pointer; a blank result means no successor exists or the pointer
   is broken -- the source does not distinguish the two.
4. **Menu Control is not data-related to the listing.** It is read once at start-up
   (chain on key 1, indicator untested) and plays no part in row construction.

## 5. Key Design Notes

1. SGMCCUL1 is a logical file keyed by unit code (cross-referenced from published
   SGM551/SGM530 analyses); the sequential read therefore prints in the logical file
   record sequence. The DDS definition is not staged.
2. Both lookups are optional and fail silently (blank area, no message) -- the report
   tolerates orphan references; no referential-integrity check exists in the module.
3. A renamed record format (RSGMCCU) is declared for SGMCCUL1 -- the same declaration
   pattern used by course unit maintenance program SGM530.
4. The start-up chain on MENUCTL never tests found/not-found (family-wide pattern).
5. The module is read-only; the only output is the printer file SGM532RPO (device 01).
6. Class type and certificate type codes are printed as stored -- no decode step exists
   in this module (the sibling enquiry module decodes them via the shared table
   utility).

## 6. Known Gaps and Migration Notes

| Gap / Risk | Note |
|---|---|
| File definitions not staged | MENUCTL, SGMCCUL1, SGMCCT, SGMCCU: exact keys, field sizes and nullability cannot be determined from source code. |
| Printer file not staged | SGM532RPO layout, header/footer text, page depth and overflow definition cannot be determined from source code. |
| No definition lines in staged member | Work fields are referenced but not declared in SGM532.rpg; member completeness cannot be determined from source code. |
| Header names SGM515 | The program header comment names SGM515 although the program is SGM532; traceability anomaly only. |
| Migration | Map the three data entities to the new schema keeping the optional-lookup semantics; preserve blank-on-missing behaviour or replace it with an explicit warning if desired. |

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 1 -- Course Unit Listing Data Relationships | diagrams/fig4_erd.jpg | To be rendered separately (mermaid source in section 2) |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build (Business View v2) from staged source SGM532.rpg (78 lines); business names cross-referenced from published SGM551 and SGM530 analyses. |## 10. Validation Rules

No user input exists in this module; no field validation is performed. Missing course
or successor references do not raise errors -- the affected areas print blank (BR-006,
BR-007). The start-up control record chain on the menu control table is never tested
for found/not-found (BR-003, family-wide pattern).

## 11. Business Objects

| Business Object | Type | Source | Notes |
|---|---|---|---|
| Course unit record | Read entity | SGMCCUL1 (logical file, keyed by unit code per cross-referenced analysis) | One printed detail row per record |
| Course name enrichment | Optional lookup | SGMCCT chained by course number | Blank when the course is missing |
| Successor unit code enrichment | Optional lookup | SGMCCU chained by next-unit number | Blank when the successor is missing |
| Run date | Derived value | DATE10 call (with century) | Where it prints: unable to determine from source code |
| Printed report | Output | SGM532RPO printer file | Header per page, one detail per record, one footer |

## 12. Database Analysis

### 12.1 Files Accessed

| File | Access | Keys Used | Purpose |
|---|---|---|---|
| MENUCTL | OPEN / CHAIN / CLOSE | Literal 1 (start-up control record) | Start-up control read; indicator untested |
| SGMCCUL1 | Sequential READ (first to last) | n/a (logical file, keyed by unit code per cross-reference) | Primary print source |
| SGMCCT | CHAIN | Course number | Course name lookup |
| SGMCCU | CHAIN | Next-unit number | Successor unit code lookup |
| SGM532RPO | Printer writes (header/detail/footer) | n/a | Report output, device 01 |

File definitions are not staged; key and field details for the data files are inferred
from program usage plus the published SGM551 and SGM530 analyses. Exact layouts are
"Unable to determine from source code."

### 12.2 Data Modification

None. No create, update or delete operation against any file exists in the source.
The module is read-only apart from printer writes.

## 13. Data Flow

1. Menu option S716 calls SGM532 (no CLP).
2. INIT: MENUCTL chained on key 1 (read, indicator untested); DATE10 returns the
   current date with century into the run-date field.
3. PRTDTA: report header written; SGMCCUL1 read sequentially; per record, SGMCCT and
   SGMCCU chained for enrichment; each enriched row written to SGM532RPO.
4. Completion: final overflow check, footer written once, program ends.

```mermaid
flowchart TD
    MENU[Menu option S716] --> PGM[SGM532]
    PGM --> CTL[MENUCTL control read]
    PGM --> DT[DATE10 run date]
    PGM --> SRC[SGMCCUL1 sequential read]
    SRC --> CCT[SGMCCT course name lookup]
    SRC --> CCU[SGMCCU successor unit lookup]
    CCT --> PRT[SGM532RPO printer write]
    CCU --> PRT
    PRT --> END[Footer and end]
```

> **Figure 2 -- Component Dependency** (also the basis of the call hierarchy):
> SGM532 calls only DATE10; it has no sub-programs.

## 14. User Interface Analysis

No display file exists in the staged source. The module has no screen, no prompts and
no parameters: selecting menu option S716 prints the listing immediately. The only
"interface" is the printed report (layout: unable to determine from source code --
printer file not staged).

## 15. Reports

| Report | Output File | Records | Notes |
|---|---|---|---|
| Course unit listing | SGM532RPO (printer, device 01) | Header (first page and after each overflow), one detail per course unit record, footer (once) | Layout, header/footer text and page depth: unable to determine from source code |

Detail row content (from program usage): unit number, course name (optional), level,
class type code, unit description, unit code, certificate type code, maximum class
size, minimum class size, next unit number, successor unit code (optional). Exact
column placement on the page cannot be determined from source code.

## 16. External Interfaces

| Interface | Direction | Detail |
|---|---|---|
| DATE10 call | Program call | Returns current date with century into the run-date field. Available (CTLSRC) |
| Menu option S716 | Caller | Calls SGM532 directly; no CLP staged |
| SGM532RPO | Output | Spooled print file; layout not staged |

No SGM580, GETUSR, MENUPRF, JQ or GETQJ references exist in the source. No job
submission logic exists -- the program runs inside the calling menu job.

## 17. Error Handling

| Condition | Handling |
|---|---|
| Course not found on lookup | Area printed blank; no message; execution continues (BR-006) |
| Successor unit not found on lookup | Area printed blank; no message; execution continues (BR-007) |
| Start-up control record missing | Not detected -- indicator untested; execution continues (BR-003) |
| End of file on listing source | Expected termination path; footer written once (BR-009, BR-010) |
| Other runtime errors | None handled in source; no message identifiers or error branches exist |

## 18. Security

- No SGM580 or GETUSR authorization call exists in the staged entry point or anywhere
  else in the source. Access is enforced by the calling menu (visibility of option
  S716) and IBM i object authority to SGM532. Do not assume any absent authorization
  program.
- The program reads the signed-on user profile name from the system data structure
  (positions 254-263) at start-up but never uses it -- no user-based restriction,
  filtering, logging or message routing exists in the program.
- No CLP wrapper is staged; there is therefore no CLP-level check either.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
    MENU[Menu S716] --> SGM532[SGM532 report program]
    SGM532 --> DATE10[DATE10 shared date utility]
    SGM532 --> PRT[SGM532RPO printer file]
```

SGM532 has no sub-programs; its three subroutines (INIT, PRTDTA, OVRFLW) are internal.

## 20. Component Dependency Diagram

```mermaid
flowchart TD
    SGM532[SGM532 RPG program] --> MENUCTL[MENUCTL disk file]
    SGM532 --> SGMCCUL1[SGMCCUL1 logical file]
    SGM532 --> SGMCCT[SGMCCT disk file]
    SGM532 --> SGMCCU[SGMCCU disk file]
    SGM532 --> DATE10[DATE10 call CTLSRC]
    SGM532 --> SGM532RPO[SGM532RPO printer file]
```

## 21. Logical Architecture

Single-tier RPG report program: one entry point, three internal subroutines, one
external program call, four disk files (read-only), one printer file. The program is
synchronous within the calling menu job; no job queue, no batch submission, no
timeout or retry logic.

## 22. Diagram Index

| Figure | File | Mermaid Source |
|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | Section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | Section 13 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Section 9A (embedded full ERD) |

## 23. Technical Observations

### 23.1 Header Anomaly

The program header comment names SGM515 although the program is SGM532 (created
30/05/2000 by Janice Tay). Source anomaly; no functional difference.

### 23.2 Column 7 Ground Truth

SGM532.rpg: 78 lines total; 16 comment lines (column 7 = "*"); 0 lines with column 7
= "-". No commented-out code exists. Bare "C" separator lines (columns 5-6 area) have
a blank column 7 and are treated as active per the strict column 7 rule; they carry no
opcodes and are harmless.

### 23.3 No Definition Lines in the Staged Member

The staged member contains no D-specifications; the work fields referenced by the
calculation logic (run-date field, row work areas) are not declared in the member.
Whether the member is complete as staged: unable to determine from source code.

### 23.4 Untested Indicator Pattern

The CHAIN to MENUCTL uses indicator 99 but never tests it -- consistent with the
family-wide pattern confirmed across sibling programs (SGM530, SGM534-536, SGM560-562).

## Appendix A: Dependency Inventory

| Dependency | Type | Availability | Notes |
|---|---|---|---|
| SGM532 | RPG program | Available | Staged: 01_SOURCE_FILE\SGM532_Print_Course_Unit_Listing\ |
| DATE10 | Shared utility program | Available (CTLSRC) | Called for run date with century |
| MENUCTL | Database file | Not found | Definition not staged; used (open/chain/close on key 1) |
| SGMCCUL1 | Logical file | Not found | Definition not staged; primary print source; keyed by unit code per cross-referenced analyses |
| SGMCCT | Database file | Not found | Definition not staged; course name lookup |
| SGMCCU | Database file | Not found | Definition not staged; successor unit code lookup |
| SGM532RPO | Printer file | Not found | Definition not staged; report output, device 01 |
| CLP wrapper | CLP | Not found | None staged; rule 10.4 module -- menu calls the RPG directly |
| Display file | DSPF | Not found | None staged; no screen in module |
| SGM580 / GETUSR | Auth program | Not called | No authorization call exists in the staged entry point or source |

## Appendix B: Source Code Listing

Staged source: SGM532.rpg (78 lines). Full listing available at
01_SOURCE_FILE\SGM532_Print_Course_Unit_Listing\SGM532.rpg. Not reproduced here; the
analysis above is line-referenced throughout.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source under Business View v2 and batch S601_S765 build instructions (rules 10.4, 10.5). |

## Appendix D: Program Call Matrix

| Caller | Callee | Type | Condition |
|---|---|---|---|
| Menu S716 | SGM532 | Program call (direct, no CLP) | Option selected |
| SGM532 | DATE10 | Program call | Every run (INIT) |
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
6. Consider free-format conversion; the logic is simple enough to migrate with low risk.
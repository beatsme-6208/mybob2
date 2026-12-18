# SXM558 -- Exam Schedule Batch Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | To be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | To be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | To be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.9 |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The Exam Schedule Batch Enquiry module (SXM558, S No S491; the same program is also
issued as S491) is a search/browse popup over the Examination Schedule Batch Header file
(SXMSDH). It lists schedule batches starting from an optional starting batch number
(sentinel '99999999' from the menu controller means "start from the beginning"), filtered
by an optional schedule status (S = Schedule, C = Completed, V = Void, blank = ALL), 14
rows per page. Each row shows the batch number, exam code, centre number and name,
studio, schedule date, start/end times, the candidate record count (counted from the
schedule detail file SXMSDD), and the status character.

The listing is positioned with SETGT (strictly-after) on the batch file and loaded with
BACKWARD reads (READP): it runs from the starting point toward lower batch numbers and
stops at the beginning of file (no wrap-around). Roll-Up pages further backward.

Row actions: 'X' returns the batch number through the parameter and ends; 'R' calls the
result viewer SXM671; 'S' calls the schedule view SXM542 in display mode (option '2').
Neither launched program is staged. The module performs no authentication (the controller
passes only the sentinel; the in-listing per-school check SGM527 was removed on 24/6/16)
and writes nothing to the database. One error message exists: an invalid status
character.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM558CL.CLP | CL controller (sentinel + launch; no auth) | 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry\SXM558CL.CLP |
| SXM558.RPG | Main search/browse program (264 lines staged) | 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry\SXM558.RPG |
| SXM558FM.DSPF | Display file (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry\SXM558FM.DSPF |
| TBLSTR.pf / MENUPRF.pf | Reference files (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### 1.2 Scope

**In scope:** everything done by SXM558CL and SXM558 with the staged sources, including
the sentinel/positioning handling, the status filter, the backward page load with the
per-row detail count, the centre-name resolution branch, and the X/R/S row actions.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical/logical
file definitions of SXMSDH, SXMSDD, SGMEXM, TBLSTX, and SFCSTR; the behaviour of the
launched programs SXM671 and SXM542; and the handling inside any calling program.

---

## 2. Program Overview

### 2.1 SXM558CL -- CL Controller

The controller is minimal: it declares the 8-digit parameter &BATCH with the default
value 99999999 and calls SXM558 with it. There is no security check, no menu handling,
and no post-call logic. The END label exists but no GOTO targets it in the staged source.

### 2.2 SXM558 -- Examination Schedule Batch Search

A fixed-format OPM RPG program (264 lines staged; header comments record creation in
2003, a 2004 status-filter addition, and later modifications through 2022). Main
characteristics:

- Opens the work-station display file SXM558FM (with INFDS for the subfile record
  number) and eight database files, all input-only: MENUCTL, MENUPRF, SXMSDH, SXMSDD,
  SGMEXM, TBLSTR, TBLSTX, SFCSTR.
- Accepts one parameter: ES# (8-digit batch number). Sentinel 99999999 -> ES# cleared to
  zero and indicator 71 ON.
- Resolves the staff user number from MENUPRF (used by the REMOVED SGM527 school check).
- Status filter field STS initialised to 'S'; validated against 'S'/'C'/'V'/blank before
  any reload.
- Main loop (EXFMT on SCRN1 with subfile SCRN2, SFLSIZ 15 / SFLPAG 14) routing on
  Cmd01 (KA), change (02), roll-up (03), and the selection scan.
- Two subroutines: NEWOPT (SETGT positioning at ES# or *HIVAL, subfile clear, first page
  load) and LDSFLE (load one page of up to 14 rows with backward reads, status filter,
  centre/exam name resolution, date conversion, and the SXMSDD candidate count).
- Selection scan: 'X' returns the first marked batch number and ends; 'R' calls SXM671;
  'S' calls SXM542 with option '2'; R/S clear the mark and redisplay.
- Error message table: one entry (invalid status).

### 2.3 SXM558FM -- Display File

Three record formats:

- **SCRN1** (control record, SFLCTL of SCRN2, SFLSIZ 15 / SFLPAG 14): header 'SXM558'
  (row 1, col 2), centred system name (row 1, col 20), title 'Search Examination
  Schedule Batch' (row 2), 'Date:' + current date (row 1, col 71), 'Time:' + current
  time (row 2). Input fields: "Schedule Batch#.:" (ES#, 8-digit, row 3 col 20, hint
  "(Blank - to view all)") and "Schedule Status.:" (STS, 1 char, row 4 col 20, hint
  "( S=Schedule,C=Completed,V=Void,Blank=ALL )" in green). Column headers at rows 6-7:
  Sel / Batch# / Code / # (centre) / Name / Studio / Exam / Date / Start Time / End
  Time / Recs / Sts. Command keys: CF01, ROLLUP(03) gated on N55, CHANGE(02). SFLRCDNBR
  = SFSTRT.
- **SCRN2** (subfile detail row, KEEP): Sel (1 char, CHECK(ER), col 2), Batch# (SXSBCH,
  col 4), Exam Code (EXAM, yellow, col 14), Centre # (SXSSTR, col 24), Name (STSHRT,
  red, col 29), Studio (SXSSTD, blue, col 39), Date (SCHDTE, col 44), Start Time
  (SXSSTI, pink, col 56), End Time (SXSETI, blue, col 63), Recs (TOTAL#, col 70), Sts
  (SXSSTS, red, col 77).
- **SCRN3** (overlay): screen footer from MENUCTL (row 23), 'Cmd 01 = Return' (row 24,
  col 2), "Sel: R - View Result   S - Schedule Details" (row 24, col 22, blue), ERROR
  (60 chars, red, row 22, col 11).

---

## 3. Functional Specification

### 3.1 SXM558CL -- Launch

SXM558CL declares &BATCH (DEC 8, VALUE 99999999) and calls SXM558 PARM(&BATCH). No other
statements.

### 3.2 SXM558 -- Startup and Positioning

1. SCRNSZ (page size) = 14; STS (status filter) = 'S'.
2. Staff user number: chain MENUPRF by the running user id (QUSER); found -> INUSR# =
   MENUSR; not found -> INUSR# = 0. (Feeds only the removed SGM527 check.)
3. MENUCTL chained (key 1) for header/footer text; DATE10 supplies the screen date.
4. Indicator 71 cleared; if ES# = 99999999 then ES# = 0 and indicator 71 set (sentinel
   mode).
5. NEWOPT: if ES# = 0 -> SETGT SXMSDH at *HIVAL; else SETGT SXMSDH at ES#. Row counters
   cleared; subfile clear indicator 50 on; first page loaded via LDSFLE.

### 3.3 SXM558 -- Main Loop and Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (KA) | Return | GOTO END -- program ends. |
| Status validation | Every cycle | STS must be 'S', 'C', 'V', or blank; otherwise ERROR = ERR 01 ("Status not valid, use only 'S','C','V' or blank !"), indicator 22 on, redisplay. |
| Enter with changes (02) | Reload | NEWOPT repositions at the current batch number (or end of file) and reloads. |
| Roll-Up (03) | Next page | LDSFLE loads the next page (further backward through the file). |
| Enter (no changes) | Action scan | N51 (subfile empty) -> redisplay. Otherwise READC over loaded rows: first 'X' -> ES# = SXSBCH, END. 'R' -> CALL SXM671 (batch number), clear mark, UPDATSCRN2. 'S' -> OPT = '2', CALL SXM542 (batch number + runtime/from-to dates/base#/option/exam-type), clear mark, UPDATSCRN2. After the scan: redisplay. |

### 3.4 SXM558 -- Page Load (LDSFLE)

LDSFLE loads one page:

- Outer DO runs at most SCRNSZ (14) iterations; READER tag re-enters the read for each
  attempt.
- Each iteration: SETOF 55; READP SXMSDH (backward read) with end-of-file indicator 55.
  On a read record (N55): status filter -- if STS is blank the record passes; otherwise a
  status mismatch skips to READER (the skipped record does not consume a page row).
- The removed school-authorisation block (SGM527, commented out 24/6/16) sits between the
  filter and the field moves.
- Field moves: E# = batch number; centre name resolution -- STSHRT cleared; CHAIN TBLSTX
  by centre: found and STBSCI = 'N' -> CHAIN SFCSTR, found -> STSHRT = SFLOSN; found and
  STBSCI not 'N' -> CHAIN TBLSTR, not found -> STSHRT = 'Licencee' (the found path moves
  no name -- see Technical Observations); TBLSTX not found -> STSHRT stays blank.
- First row of the load: indicator 51 on (subfile has records), RRN incremented.
- Exam code: CHAIN SGMEXM by exam number; found -> EXAM = SXMSNM; not found -> blank.
- Schedule date: DAT507 converts SXSDTE (YMD) to DMY.
- Candidate count: TOTAL# = 0; SETLL SXMSDD at the batch number; READE loop counts detail
  records until end-of-batch/end-of-file (indicator 97).
- Sel cleared; WRITESCRN2.
- End of file stops the loops; SFSTRT and SAVRRN are set to the final RRN.

### 3.5 SXM558 -- Selection and Row Actions

The scan runs only when the subfile is not empty (N51 gate). The FIRST 'X'-marked row
returns its batch number through ES# and ends the program (LR on). 'R' and 'S' marks act
per row and then clear themselves, so the list stays on screen.

---

## 4. Logical Application Structure

```
SXM558CL (CL controller -- no auth)
 |-- CALL SXM558 PARM(99999999 sentinel)
 |-- SXM558 internals
      |-- Startup: MENUPRF user-number resolve (removed check), MENUCTL header,
      |            DATE10, sentinel -> ES# = 0 + indicator 71
      |-- NEWOPT       SETGT SXMSDH at ES# (or *HIVAL when 0); clear subfile; LDSFLE
      |-- SCRN1/2/3    Batch# + status inputs, subfile listing, footer/help overlay
      |-- Cmd01        Exit
      |-- Change(02)   NEWOPT reload
      |-- RollUp(03)   LDSFLE next page (backward)
      |-- Enter        Scan: first X -> return batch#, END;
      |                R -> CALL SXM671 (result view); S -> CALL SXM542 option '2'
      |-- LDSFLE       READP SXMSDH backward; status filter; centre name (TBLSTX ->
      |                SFCSTR / TBLSTR 'Licencee'); SGMEXM exam code; DAT507 date;
      |                SXMSDD candidate count; write row
      |-- Files read
      |    |-- SXMSDH  Schedule batch header (SETGT + backward READ)
      |    |-- SXMSDD  Schedule detail (positioned count per row)
      |    |-- SGMEXM  Exam master (chain)
      |    |-- TBLSTX  Centre extension (chain; branch flag STBSCI)
      |    |-- SFCSTR  Sat/Lic school table (chain)
      |    |-- TBLSTR  Centre table (chain; 'Licencee' fallback)
      |    |-- MENUPRF Staff profile (chain; removed check)
      |    |-- MENUCTL System control (header/footer)
      |-- Utilities
           |-- DATE10  Screen date with century
           |-- DAT507  YMD -> DMY conversion for the schedule date
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. A caller invokes SXM558 with an 8-digit parameter: the menu controller always passes
   the sentinel '99999999' (start from the beginning); calling programs (e.g. SXM541
   Cmd02) pass the batch field.
2. The program resolves the staff user number (no longer used), reads the system header
   text, gets the screen date, positions the batch file (SETGT at the number, or *HIVAL
   when blank), and loads the first page.
3. The user filters by status, edits the starting number, pages backward with Roll-Up,
   or marks rows: 'X' returns the batch number; 'R'/'S' launch the viewers.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Caller: menu via SXM558CL or direct program call] --> B{Parameter value}
    B -- sentinel 99999999 --> C[Start cleared: position at end of batch file]
    B -- real batch number --> D[Position just after that number]
    C --> E[Load first page: backward reads of SXMSDH, status filter, 14 rows]
    D --> E
    E --> F[SCRN1/SCRN2: batch listing opens]
    F --> G{User action}
    G -- Cmd01 --> H[Program ends]
    G -- Edit start number or status, Enter --> I[Validate status, reload from new start] --> F
    G -- Roll-Up --> J[Load next page backward] --> F
    G -- Enter, no changes --> K{Subfile empty?}
    K -- yes --> F
    K -- no --> L{Scan rows for marks}
    L -- first X --> M[Return that batch number via parameter, end]
    L -- R on a row --> N[Call SXM671 view result, clear mark, redisplay] --> F
    L -- S on a row --> O[Call SXM542 display option 2, clear mark, redisplay] --> F
```

---

## 6. Decision Logic

### 6.1 Sentinel / Positioning Decision

'99999999' -> ES# = 0, indicator 71 ON, SETGT at *HIVAL (highest batches first). Any
other value -> SETGT strictly after that number. The parameter is then only ever written
on selection.

### 6.2 Status Filter

Blank -> every record passes. 'S'/'C'/'V' -> only matching status records pass; mismatch
skips the record without consuming a page row. Any other value -> ERR 01, no reload.

### 6.3 Centre-Name Branch

TBLSTX not found -> blank. Found + STBSCI = 'N' -> SFCSTR school name (blank on miss).
Found + STBSCI not 'N' -> TBLSTR: miss -> 'Licencee'; found -> no name moved (blank in
the staged source).

### 6.4 First-X-Wins Selection

The scan stops at the first 'X' row and returns its batch number. 'R'/'S' marks are
processed per row (call + clear + update) and never end the module.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Listing loaded | Subfile shows batch rows from the current positioning point | Program start; after every reload; after every page load | Any user action |
| Error shown | ERR 01 on the red line, indicators 21-27 set | Invalid status character | Next EXFMT cycle start (MOVEA clears 21-27) |
| Row acted on | 'R'/'S' launched, mark cleared, row rewritten | Scan finds R/S mark | Scan continues; redisplay |
| Selection returned | Batch number copied to the parameter, program ended | Scan finds first X row | -- |
| Program ended | -- | Cmd01; selection return | -- |

Screen state note: a reload (change or NEWOPT) clears the subfile (indicator 50) and
rewrites rows with blank Sel flags, so marks do not survive a reload.

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: The Module Performs No Authentication Check

SXM558CL contains no security call. It declares the parameter with the sentinel value
'99999999' and calls SXM558 directly. The per-school authorisation check (SGM527) inside
the listing loader was explicitly removed on 24/6/16. Protection depends entirely on the
calling menu and IBM i object authority.

Source: SXM558CL.CLP lines 3-9; SXM558.RPG lines 202-210.

### BR-002: The Sentinel Starts the Listing from the Beginning; a Real Number Positions It

Sentinel '99999999': starting number cleared, listing positioned at end of file (highest
batches first via backward reads). Any other value: SETGT positioning just after it. On
selection the chosen row's batch number returns through the same parameter.

Source: SXM558.RPG lines 65-69, 164-172, 123-128.

### BR-003: The Schedule Status Filter Accepts Only S, C, V, or Blank

Filter initialised to 'S'; only 'S', 'C', 'V', or blank accepted, else ERR 01. Non-blank
filters list only matching-status batches; blank lists all.

Source: SXM558.RPG lines 51, 81-91, 195-200; O-spec line 264; DSPF row 4 hint.

### BR-004: Each Listed Row Shows Batch Detail with Resolved Names and a Candidate Count

Row shows batch number, exam code (best effort from SGMEXM), centre number and name,
studio, schedule date (DAT507 YMD -> DMY), start/end times, candidate record count (SETLL
+ READE count over SXMSDD), and status character.

Source: SXM558.RPG lines 212-253; DSPF SCRN2 positions.

### BR-005: Centre/School Name Resolution Has a Sat/Lic Branch and a 'Licencee' Fallback

CHAIN TBLSTX by centre: found + STBSCI = 'N' -> CHAIN SFCSTR, school name (SFLOSN) when
found; found + STBSCI not 'N' -> CHAIN TBLSTR, 'Licencee' when TBLSTR misses (found path
moves no name in the staged source); TBLSTX miss -> blank.

Source: SXM558.RPG lines 214-224.

### BR-006: The Listing Loads Backward, 14 Rows per Page, Stopping at Beginning of File

Backward reads (READP) from the positioning point; up to 14 rows per load (SCRNSZ);
status-skipped records do not consume rows; beginning of file stops the load; no
wrap-around; Roll-Up pages further backward.

Source: SXM558.RPG lines 50, 184-260; DSPF line 36.

### BR-007: Changing a Field Reloads the Listing from the New Starting Point

Change indicator 02 -> NEWOPT repositions and reloads; both input fields are editable.

Source: SXM558.RPG lines 96-101; DSPF line 37.

### BR-008: 'X' Selection Returns the First Marked Batch Number and Ends

READC scan returns the FIRST 'X' row's batch number through ES# and ends; no qualifying
row -> redisplay.

Source: SXM558.RPG lines 111-129.

### BR-009: 'R' Views the Result and 'S' Views the Schedule Details Without Leaving the List

'R' -> CALL SXM671 with the batch number; 'S' -> CALL SXM542 with option '2' and the
seven parameters; both clear the mark, update the row, and redisplay. Internal behaviour
of SXM671/SXM542: Unable to determine from source code (not staged).

Source: SXM558.RPG lines 130-148; DSPF SCRN3 row 24 labels.

### BR-010: The Staff User Number Is Resolved but No Longer Used for Authorisation

MENUPRF chain resolves the staff number (0 when no profile); the value fed the removed
SGM527 check and now gates nothing.

Source: SXM558.RPG lines 53-55, 202-210.

### BR-011: The Module Is Read-Only

All files opened input-only; the only side effects are launching SXM671 / SXM542.

Source: SXM558.RPG F-specs lines 23-32.

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Reach the Batch Search Through the Menu or a Calling Program

**As a** School administration user, **I want to** open the Exam Schedule Batch search
from the menu (or from a calling exam program), **so that** I can find schedule batches.
P0 | High. Acceptance: SXM558CL calls SXM558 directly with sentinel '99999999' -- no
user check runs inside this module; the listing opens with status filter 'S'; protection
relies on the calling menu and IBM i object authority (documented risk BR-001).
BR-001, BR-002, BR-003, BR-010.

### US-002 | Browse Schedule Batches with a Status Filter

**As a** Exam administration user, **I want to** list schedule batches filtered by
status, **so that** I see only the batches I care about. P0 | High. Acceptance: blank =
ALL; 'S'/'C'/'V' filter on the status character; invalid character raises ERR 01; each
row shows batch#, exam code, centre #/name, studio, date, start/end times, Recs count,
and status; missing exam reference leaves the code blank. BR-003, BR-004, BR-005.

### US-003 | Start the Listing From a Specific Batch Number

**As a** Exam administration user, **I want to** start the listing at a known batch
number, **so that** I reach the batches around it quickly. P1 | High. Acceptance: change
+ Enter repositions and reloads; blank positions at end of file (highest first); the list
runs backward toward lower batch numbers, 14 rows per page, stopping at beginning of
file; a non-existent starting number raises no error. BR-002, BR-006, BR-007.

### US-004 | Select a Batch Number for the Calling Program

**As a** Exam administration user working inside another exam program, **I want to** pick
a batch from this search screen, **so that** the calling program receives my choice. P1 |
High (calling programs out of scope). Acceptance: first 'X' row's batch number returns
through the parameter and the module ends; multiple marks -> only the first; no marks ->
redisplay; selection works in both menu and direct-call modes. BR-002, BR-008.

### US-005 | View the Result of a Batch

**As a** Exam administration user, **I want to** open the result viewer for a batch
straight from the list, **so that** I can inspect results without navigating away. P1 |
Medium (SXM671 not staged). Acceptance: 'R' + Enter calls SXM671 with the row's batch
number; the mark clears and the list redisplays; what the viewer shows: Unable to
determine from source code. BR-009.

### US-006 | View the Schedule Details of a Batch

**As a** Exam administration user, **I want to** open the schedule detail view for a
batch straight from the list. P1 | Medium (SXM542 not staged). Acceptance: 'S' + Enter
calls SXM542 in display mode (option '2') with the batch number and the runtime,
from/to date, base number, and exam-type parameters; the mark clears and the list
redisplays. BR-009.

### US-007 | Page Through the Listing and Exit

**As a** Exam administration user, **I want to** page through the list with Roll-Up and
close it with Cmd01. P1 | High. Acceptance: Roll-Up loads the next page (further
backward); beginning of file stops loading (no roll-down handler); Cmd01 closes the
module, returning nothing if no selection was made. BR-006, BR-008.

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Schedule Batch Enquiry (SXM558CL / SXM558)
> **Physical Files:** SXMSDH, SXMSDD, SGMEXM, TBLSTX, SFCSTR, TBLSTR, MENUPRF, MENUCTL

### 9A.1 Entity Overview

Eight database files are accessed. The central entity is the **Examination Schedule Batch
Header** (SXMSDH); its detail file (SXMSDD) supplies the per-batch candidate count. The
remaining files are read-only references.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Schedule Batch Header | SXMSDH | SCSRC | Batch number (8-digit) -- keyed logical | Central -- listed backward from the positioning point; source of the returned batch number on selection |
| Schedule Detail | SXMSDD | SCSRC | Batch number + detail key (inferred) | Candidate record count per listed batch |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam code resolution for each row |
| Centre Extension Table | TBLSTX | -- | Centre number | Centre branch decision (STBSCI indicator) |
| Sat/Lic School Table | SFCSTR | -- | Centre number | School name for Sat/Lic centres |
| Centre Table | TBLSTR | -- (staged in _SUBPROGRAMS) | Centre number | 'Licencee' literal fallback branch |
| Staff Profile | MENUPRF | -- (staged in _SUBPROGRAMS) | User id | Staff number resolution (authorisation removed 2016) |
| System Control | MENUCTL | CTLSRC | (chain on key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHEDULE_BATCH {
        numeric BatchNumber PK
        numeric CentreNumber FK
        numeric StudioNumber
        numeric ExamNumber FK
        numeric ScheduleDate
        numeric ScheduleStartTime
        numeric ScheduleEndTime
        string BatchStatus
    }
    SCHEDULE_DETAIL {
        numeric BatchNumber FK
        string DetailKey
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortCode
    }
    CENTRE_EXTENSION {
        numeric CentreNumber PK
        string BranchIndicator
    }
    SAT_LIC_SCHOOL {
        numeric CentreNumber PK
        string SchoolName
    }
    CENTRE {
        numeric CentreNumber PK
    }
    STAFF_PROFILE {
        string UserId PK
        numeric StaffNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SCHEDULE_DETAIL }o--|| SCHEDULE_BATCH : "counts for batch"
    SCHEDULE_BATCH }o--|| EXAM_MASTER : "for exam"
    SCHEDULE_BATCH }o--|| CENTRE_EXTENSION : "at centre"
    CENTRE_EXTENSION }o--o| SAT_LIC_SCHOOL : "sat lic name src"
    CENTRE_EXTENSION }o--o| CENTRE : "licencee fallback chk"
    STAFF_PROFILE ||--o{ SCHEDULE_BATCH : "viewer session"
    SYSTEM_CONTROL ||--o{ SCHEDULE_BATCH : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Examination Schedule Batch Header (SXMSDH)

One record per examination schedule batch. Read-only; positioned with SETGT and read
backward (READP) for listing. Gap: file source not staged; fields provable from SXM558.RPG
usage and the display file only. Full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | SXSBCH | Numeric 8 | PK (inferred) | SETGT key; returned on 'X' selection |
| Centre Number | SXSSTR | Numeric 3 (inferred) | FK | -> centre tables |
| Studio Number | SXSSTD | Numeric 3 (inferred) | -- | Studio column |
| Exam Number | SXEXMN | Numeric (inferred) | FK | -> Exam Master |
| Schedule Date | SXSDTE | Numeric 8 | -- | YMD -> DMY via DAT507 |
| Schedule Start Time | SXSSTI | Numeric 4 (inferred) | -- | HHMM |
| Schedule End Time | SXSETI | Numeric 4 (inferred) | -- | HHMM |
| Batch Status | SXSSTS | Character 1 | -- | 'S' Schedule, 'C' Completed, 'V' Void |

#### 9A.3.2 Schedule Detail (SXMSDD)

Detail records belonging to a batch; counted (SETLL + READE) per listed row to produce
the "Recs" column. Gap: file source not staged. Full layout: Unable to determine from
source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | (key part, inferred) | Numeric 8 | PK part | SETLL key = batch number |
| Detail Record | (remainder of key, inferred) | -- | PK part | Counted, not displayed |

#### 9A.3.3 Exam Master (SGMEXM)

Register of exams; read-only, chained by exam number (best effort). Gap: file source not
staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (chain key) | Numeric | PK (inferred) | Chain key |
| Exam Short Code | SXMSNM | Character 8 | -- | Code column; blank when the exam record is missing |

#### 9A.3.4 Centre Extension Table (TBLSTX)

Chained by centre number; carries the STBSCI branch indicator (added 10-Aug-2018,
"Display Lic/Sat sch name"). Gap: file source not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Centre Number | (chain key) | Numeric 3 (inferred) | PK (inferred) | Chain key |
| Branch Indicator | STBSCI | Character 1 | -- | 'N' routes to SFCSTR; otherwise TBLSTR branch |

#### 9A.3.5 Sat/Lic School Table (SFCSTR)

Sat/Lic school register; chained by centre number when STBSCI = 'N'. Gap: file source not
staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Centre Number | (chain key) | Numeric 3 (inferred) | PK (inferred) | Chain key |
| School Name | SFLOSN | Character 8 | -- | Name column; blank when missing |

#### 9A.3.6 Centre Table (TBLSTR)

Standard centre register; chained by centre number in the non-'N' branch. 'Licencee'
literal on miss. Found path moves no name in the staged source (flagged). Source:
`01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Centre Number | (chain key) | Numeric 3 (inferred) | PK (inferred) | Chain key |
| (Short name) | STSHRT (per SXM541 usage) | Character 8 | -- | NOT moved to the display field on the found path here |

#### 9A.3.7 Staff Profile (MENUPRF)

Maps the running user id to a staff number; read-only; computed for the removed SGM527
check. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | (chain key) | Character 10 | PK (inferred) | = running user (QUSER) |
| Staff Number | MENUSR | Numeric 5 (inferred) | -- | Copied to INUSR# when found |

#### 9A.3.8 System Control (MENUCTL)

Screen header/footer source. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer at SCRN3 row 23 |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | Examination Schedule Batch Header | Schedule Detail | SXMSDH -> SXMSDD | One-to-many, read-only count | Detail records counted per listed batch. |
| R-002 | Examination Schedule Batch Header | Exam Master | SXMSDH -> SGMEXM | Many-to-one, best effort | Exam code resolution; blank on miss. |
| R-003 | Examination Schedule Batch Header | Centre Extension Table | SXMSDH -> TBLSTX | Many-to-one, read-only | Branch flag selects the name source. |
| R-004 | Centre Extension Table | Sat/Lic School Table | TBLSTX -> SFCSTR | Many-to-one, best effort | STBSCI = 'N': school name. |
| R-005 | Centre Extension Table | Centre Table | TBLSTX -> TBLSTR | Many-to-one, read-only | 'Licencee' on miss; blank on found path. |
| R-006 | Staff Profile | Examination Schedule Batch Header | MENUPRF -> (session) | n/a (user context) | Staff number for the removed school check. |
| R-007 | Examination Schedule Batch Header | System Control | SXMSDH -> MENUCTL | n/a (screen header) | Header/footer at startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Dual-direction parameter | Input = starting point; output = selected batch number; sentinel '99999999' = start from beginning. |
| SETGT + backward reads | Listing runs from the start point toward LOWER batch numbers; blank start = *HIVAL. |
| Filter inside the load loop | Status-skipped records do not consume page rows. |
| Per-row count | SXMSDD SETLL + READE count per listed row. |
| Three-way centre name | TBLSTX branch -> SFCSTR name or TBLSTR 'Licencee' fallback. |
| Row actions in-list | X returns/ends; R and S act and redisplay. |
| Removed authorisation | SGM527 block remains commented out ("Remove check on 24/6/16"). |

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| ERR-01 | Schedule Status field | Must be 'S', 'C', 'V', or blank | "Status not valid, use only 'S','C','V' or blank !" (red error line, row 22) |

No other validation. The starting batch number is not checked for existence; all
reference lookups are best-effort (blank on miss; 'Licencee' only in the TBLSTR branch).

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Start Batch Number (ES#) | Positioning point for the listing (0/blank = beginning of file listing) | Edited on screen or passed by the caller; returned on selection |
| Status Filter (STS) | 'S' / 'C' / 'V' / blank listing filter | Edited on screen; initialised to 'S' |
| Batch Row | One listed batch with resolved names, date, and candidate count | Loaded per page; Sel flags live on the row |
| Selection | The 'X' / 'R' / 'S' mark identifying the row action | 'X' ends; R/S clear themselves after acting |
| User Number (INUSR#) | Staff number resolved from MENUPRF | Computed at startup; unused after the 2016 check removal |
| Return Value | The selected batch number carried out through the parameter | Set on the first X-marked row; consumed by the caller |

---

## 12. Database Analysis

### 12.1 SXMSDH -- Examination Schedule Batch Header

Opened read-only (IF, keyed). SETGT positioning (at ES# or *HIVAL) then backward READP
with end-of-file indicator 55. Fields used: batch number (SXSBCH), centre (SXSSTR),
studio (SXSSTD), exam number (SXEXMN), date (SXSDTE), times (SXSSTI/SXSETI display;
SXSSTS status), status character. File definition not staged: full layout Unable to
determine from source code.

### 12.2 SXMSDD -- Schedule Detail

Opened read-only (IF, keyed). Per listed row: SETLL at the batch number, READE loop
counting detail records until end-of-batch/end-of-file (indicator 97). File definition
not staged.

### 12.3 SGMEXM -- Exam Master

Opened read-only (IF, keyed). Chained by exam number for the exam short code (SXMSNM).
File definition not staged.

### 12.4 TBLSTX / SFCSTR / TBLSTR -- Centre Name Resolution

Opened read-only (IF, keyed). TBLSTX by centre (branch flag STBSCI); SFCSTR by centre
(school name SFLOSN) when STBSCI = 'N'; TBLSTR by centre with 'Licencee' fallback in the
other branch. TBLSTX and SFCSTR definitions not staged; TBLSTR staged in _SUBPROGRAMS.

### 12.5 MENUPRF -- Staff Profile

Opened read-only (IF, keyed). Chained by running user id for the staff number (MENUSR);
value unused after the 2016 school-check removal. Staged in _SUBPROGRAMS.

### 12.6 MENUCTL -- System Control

Single control record (chain on key 1) for the header (CTLCTR) and footer (CTLSCR).
Staged at `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.7 No Write Access

No file is opened for update; the module writes nothing to the database.

### 12.8 INFDS

The work-station file carries an INFDS; the subfile last-record-written position (SFLLOC,
positions 378-379) feeds SFSTRT, which the display file uses as the subfile record number
(SFLRCDNBR).

### 12.9 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHEDULE_BATCH {
        numeric BatchNumber PK
        numeric CentreNumber FK
        numeric StudioNumber
        numeric ExamNumber FK
        numeric ScheduleDate
        numeric ScheduleStartTime
        numeric ScheduleEndTime
        string BatchStatus
    }
    SCHEDULE_DETAIL {
        numeric BatchNumber FK
        string DetailKey
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortCode
    }
    CENTRE_EXTENSION {
        numeric CentreNumber PK
        string BranchIndicator
    }
    SAT_LIC_SCHOOL {
        numeric CentreNumber PK
        string SchoolName
    }
    CENTRE {
        numeric CentreNumber PK
    }
    STAFF_PROFILE {
        string UserId PK
        numeric StaffNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SCHEDULE_DETAIL }o--|| SCHEDULE_BATCH : "counts for batch"
    SCHEDULE_BATCH }o--|| EXAM_MASTER : "for exam"
    SCHEDULE_BATCH }o--|| CENTRE_EXTENSION : "at centre"
    CENTRE_EXTENSION }o--o| SAT_LIC_SCHOOL : "sat lic name src"
    CENTRE_EXTENSION }o--o| CENTRE : "licencee fallback chk"
    STAFF_PROFILE ||--o{ SCHEDULE_BATCH : "viewer session"
    SYSTEM_CONTROL ||--o{ SCHEDULE_BATCH : "screen header for"
```

---

## 13. Data Flow

```
Caller (menu via SXM558CL, or direct program call, e.g. SXM541 Cmd02)
  |  8-digit parameter: '99999999' = start from beginning, or a real batch number
  v
SXM558 startup
  |-- CHAIN MENUPRF by QUSER -> INUSR# (removed-check residue)
  |-- read: MENUCTL (header/footer); call: DATE10 (screen date)
  |-- sentinel -> ES# = 0, indicator 71 ON
  |-- NEWOPT: SETGT SXMSDH at ES# (or *HIVAL when 0); clear subfile
  v
LDSFLE (per page, up to 14 rows, BACKWARD)
  |-- read: READP SXMSDH (stop at beginning of file)
  |-- status filter: blank = pass; else keep only STS = record status
  |-- centre name: CHAIN TBLSTX -> STBSCI='N'? CHAIN SFCSTR (name)
  |                                  : CHAIN TBLSTR (miss -> 'Licencee')
  |-- CHAIN SGMEXM (exam code; blank on miss)
  |-- call: DAT507 (schedule date YMD -> DMY)
  |-- count: SETLL SXMSDD at batch#; READE loop -> TOTAL#
  |-- write: subfile row (Sel cleared)
  v
User action
  |-- Cmd01 -> end
  |-- change -> NEWOPT reload
  |-- Roll-Up -> LDSFLE next page (backward)
  |-- Enter -> scan: first X -> ES# = SXSBCH, end
  |             R -> CALL SXM671 (batch#); clear mark; update row
  |             S -> CALL SXM542 (option '2' + params); clear mark; update row
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SXM558FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,2 | 'SXM558' | Text | Program id |
| 1,20 | Centred system name (MENUCTL CTLCTR) | Output | System branding |
| 1,71 | 'Date:' + current date (yellow, highlighted) | Output (DATE10) | Screen date |
| 2,20 | Title 'Search Examination Schedule Batch' | Text | Screen purpose |
| 2,65/71 | 'Time:' + current time (yellow) | Output | Current time |
| 3,2/20 | 'Schedule Batch#.:' + ES# | Input, 8-digit, hint "(Blank - to view all)" | Starting batch number |
| 4,2/20 | 'Schedule Status.:' + STS | Input, 1 char, hint "( S=Schedule,C=Completed,V=Void,Blank=ALL )" | Status filter, initial 'S' |
| 6-7 | Column headers: Sel / Batch# / Code / # / Name / Studio / Exam / Date / Start Time / End Time / Recs / Sts | Text | Column titles |

Function keys declared: CF01, ROLLUP(03) gated on N55, CHANGE(02); KEEP, BLINK, OVERLAY;
SFLRCDNBR = SFSTRT; subfile indicators 50/51/55 drive display, clear, and roll-up.

### 14.2 SCRN2 -- Subfile Detail Row

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 8,2 | Sel | Input, 1 char, CHECK(ER) | 'X' select / 'R' result / 'S' details |
| 8,4 | Batch# (SXSBCH) | Output, 8-digit zero-edited | Batch number |
| 8,14 | Code (EXAM) | Output, 8 chars, yellow | Exam short code (blank if exam missing) |
| 8,24 | # (SXSSTR) | Output, 3-digit zero-edited | Centre number |
| 8,29 | Name (STSHRT) | Output, 8 chars, red | Centre/school name or 'Licencee' |
| 8,39 | Studio (SXSSTD) | Output, 3-digit zero-edited, blue | Studio number |
| 8,44 | Date (SCHDTE) | Output, 8-digit with '  /  /    ' separators | Schedule date, DMY |
| 8,56 | Start Time (SXSSTI) | Output, 4-digit with '  :  ', pink | Schedule start time |
| 8,63 | End Time (SXSETI) | Output, 4-digit with '  :  ', blue | Schedule end time |
| 8,70 | Recs (TOTAL#) | Output, 4-digit zero-edited | Candidate record count |
| 8,77 | Sts (SXSSTS) | Output, 1 char, red | Batch status |

### 14.3 SCRN3 -- Overlay

| Position | Item | Business meaning |
|---|---|---|
| 23,2 | Screen footer (MENUCTL CTLSCR) | Standard footer |
| 24,2 | 'Cmd 01 = Return' | Exit |
| 24,22 | "Sel: R - View Result   S - Schedule Details" | Row-action help |
| 22,11 | ERROR (60 chars, red) | Error message line |

---

## 15. Reports

None. The module produces no printed or spooled output of its own (the display file
carries the PRINT keyword for printer-file passthrough of the screen image, standard for
this family).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SXM558CL | Menu | Controller (sentinel + launch; no auth) | This module |
| SXM558 | SXM558CL / calling programs (e.g. SXM541 Cmd02) | Main search/browse program | This module |
| SXM671 | SXM558 ('R' rows) | Result viewer | Not found |
| SXM542 | SXM558 ('S' rows) | Schedule view (option '2') | Not found |
| DATE10 | SXM558 | Screen date with century | Available (CTLSRC) |
| DAT507 | SXM558 | Date conversion (YMD -> DMY) | Available (CTLSRC) |
| SGM527 | (removed) | Per-school authorisation check | REMOVED 24/6/16; program not staged |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SXM558FM | SCRN1 (control), SCRN2 (subfile row), SCRN3 (overlay) | Start number + status filter, batch listing, footer/help/error |

---

## 17. Error Handling

One module-defined message (ERR table, 60-char red line at row 22): '01' invalid status
character. Indicators 21-27 are cleared at each cycle start (MOVEA '0000000'), and the
Sel column uses CHECK(ER) so invalid entries raise the system error indicator. All
reference-lookup misses are silent (best-effort blanks; 'Licencee' only in the TBLSTR
branch). File-level or message-queue errors would fall through to operating system default
handling: Unable to determine from source code (no monitoring is coded).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | NONE in this module. SXM558CL performs no security check; it passes the sentinel and calls SXM558 directly. The in-listing school check (SGM527) was removed on 24/6/16. |
| Access level | Not applicable inside the module; relies on the calling menu and IBM i object authority |
| Write authority | None -- the module only reads |
| Launched functions | 'R' launches SXM671 and 'S' launches SXM542; their authority behaviour is out of scope and undocumented (not staged) |
| Data exposure | Every batch passing the status filter is visible; no per-school or per-user filtering remains |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SXM558CL, no auth]
    CALLER[Calling programs, e.g. SXM541 Cmd02] --> MAIN[SXM558 main program]
    CLP --> MAIN
    MAIN --> SXM671[SXM671 result view, not staged]
    MAIN --> SXM542[SXM542 schedule view, not staged]
    MAIN --> DATE10[DATE10 screen date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN -->|read| SXMSDH[(SXMSDH batch header)]
    MAIN -->|read| SXMSDD[(SXMSDD schedule detail)]
    MAIN -->|read| REFS[(SGMEXM, TBLSTX, SFCSTR, TBLSTR, MENUPRF, MENUCTL)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu / calling programs | 0 |
| 1 | SXM558CL -> SXM558 (or SXM558 directly) | 1 |
| 2 | SXM671, SXM542, DATE10, DAT507 | 2 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SXM558FM screen file] --> RPG[SXM558]
    CLP[SXM558CL] --> RPG
    RPG --> SXM671[SXM671 not staged]
    RPG --> SXM542[SXM542 not staged]
    RPG --> SXMSDH[SXMSDH not staged]
    RPG --> SXMSDD[SXMSDD not staged]
    RPG --> REFNF[SGMEXM, TBLSTX, SFCSTR not staged]
    RPG --> REFSTAGED[TBLSTR, MENUPRF, MENUCTL staged]
    RPG --> UTILS[DATE10, DAT507]
```

Dependencies not available in staging: SXMSDH, SXMSDD, SGMEXM, TBLSTX, SFCSTR file
definitions and the SXM671 / SXM542 programs (marked Not found).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III; files and
  programs referenced by simple name without library qualification.
- **Screen processing:** classic work-station display file with EXFMT-driven main loop,
  command-key routing (KA), change detection, and backward subfile paging (SFLSIZ 15 /
  SFLPAG 14, INFDS record-number feedback via SFSTRT).
- **Data access:** SETGT positioning + backward sequential reads on the batch header; one
  positioned count per row on the detail file; chains for all name resolutions. No write
  operations.
- **Controller pattern:** a minimal pass-through CLP carrying the sentinel; all behaviour
  lives in the RPG.
- **Parameter contract:** the single 8-digit parameter doubles as start point and return
  value -- compact but tightly coupled.
- **Error model:** one-message ERR table; CHECK(ER) on the Sel column.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including sentinel handling and row actions |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu/caller through controller to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A.2 / 12.9 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Medium-low: one screen, two subroutines (NEWOPT, LDSFLE), one selection scan, and a
  pass-through controller. The staged RPG is 264 lines.
- Control flow is tag/goto/indicator-block based (START, END, READER; DO blocks keyed on
  indicators 02/03), typical of OPM RPG III.

### 23.2 Notable Patterns

- Sentinel-parameter dual-use: '99999999' encodes "no start point"; the listing then runs
  from the highest batch number downward.
- Backward-read listing: the 06072 modification replaced SETLL+READ with SETGT+READP --
  the list direction is descending batch number.
- Row-action marks that do not end the session ('R'/'S' clear themselves and redisplay).
- Per-row aggregate: the candidate count is computed on the fly per listed row (SETLL +
  READE over SXMSDD).
- Commented-out authorisation: the SGM527 school check remains visible in the source with
  the removal note (24/6/16).

### 23.3 Missing Documentation

- SXMSDH, SXMSDD, SGMEXM, TBLSTX, SFCSTR file definitions not staged; keys and layouts
  inferred from usage only.
- SXM671 and SXM542 not staged; only their call interfaces are documented.
- The calling programs' handling of the returned batch number is out of scope.

### 23.4 Commented-out / Removed Code

- **Removed school-authorisation block:** lines 202-210 hold the commented-out SGM527
  check ("Check authorise school -Remove check on 24/6/16"), including the commented
  OUTCDA test. Not active.
- **Positioning swap (06072):** lines 167-171 and 191-192 show the earlier SETLL+READ /
  *LOVAL forms commented out and replaced by SETGT+READP / *HIVAL -- the current
  behaviour is the descending listing.
- **Redundant selection assignment (101022 "Amend logic error"):** lines 125-126 move
  SXSBCH to ES# twice for the 'X' selection (one unconditional line, one under indicator
  71). Both move the same value; harmless residue.
- **Indicator 71 residue:** indicator 71 is set only in sentinel mode, yet both
  assignment lines above produce the same result, so indicator 71 has no effective effect
  in the staged source.
- **Unused END label in SXM558CL.CLP:** the controller declares `END: ENDPGM` but no
  GOTO targets the label in the staged source.
- **Sequence-area residue:** several lines carry stray characters in the leading
  sequence-number area (columns 1-5, e.g. the 04125/06072/08125/10088/24026 markers and
  the pipe/garbage characters). In OPM fixed-format RPG the sequence area is ignored; a
  line is a comment only when column 7 holds a star or dash. These markers have no effect
  on behaviour.
- **TBLSTR-found path moves no name:** in the centre-name branch, when TBLSTX is found
  with STBSCI not 'N' and TBLSTR is found, no name is moved into the display field (it
  stays blank). Whether production behaves this way: Unable to determine from source
  code.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SXMSDH | Read (IF; SETGT + backward READ) | Not found | Central entity; definition not staged |
| SXMSDD | Read (IF; positioned count) | Not found | Schedule detail; definition not staged |
| SGMEXM | Read (IF, chain) | Not found | Exam master; definition not staged |
| TBLSTX | Read (IF, chain) | Not found | Centre extension; definition not staged |
| SFCSTR | Read (IF, chain) | Not found | Sat/Lic school table; definition not staged |
| TBLSTR | Read (IF, chain) | Available | Staged in _SUBPROGRAMS\TBLSTR.pf |
| MENUPRF | Read (IF, chain) | Available | Staged in _SUBPROGRAMS\MENUPRF.pf |
| MENUCTL | Read (IF, chain key 1) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM558CL | Controller | This module |
| SXM558 | Main program | This module |
| SXM671 | Result viewer ('R' rows) | Not found |
| SXM542 | Schedule view ('S' rows) | Not found |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| SGM527 | School authority check | REMOVED 24/6/16 (commented out); program not staged |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM558FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SXM558) | -- |

### A.5 Summary

8 database files (3 available: TBLSTR, MENUPRF, MENUCTL; 5 not found: SXMSDH, SXMSDD,
SGMEXM, TBLSTX, SFCSTR). 6 live programs in the call map (4 available, 2 not found:
SXM671, SXM542) plus 1 removed program reference (SGM527). 1 display file (staged). No
printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM558CL.CLP | 9 | 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry\SXM558CL.CLP |
| SXM558.RPG | 264 | 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry\SXM558.RPG |
| SXM558FM.DSPF | 103 | 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry\SXM558FM.DSPF |
| TBLSTR.pf / MENUPRF.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\ |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S451_S500_DOC_BUILD_INSTRUCTIONS.md; module S No S491 (duplicate pair: same program also issued as S491) |

---

## Appendix D: Program Call Matrix

### D.1 SXM558CL (1 called program)

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM558 | Main program (parm: &BATCH = 99999999 sentinel) | This module |

### D.2 SXM558 (4 distinct called programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DATE10 | Screen date with century | 62 | Available (CTLSRC) |
| DAT507 | Schedule-date conversion (YMD -> DMY), per listed row | 233 | Available (CTLSRC) |
| SXM671 | Result viewer ('R' rows) | 131 | Not found |
| SXM542 | Schedule view ('S' rows, option '2') | 138 | Not found |
| (SGM527) | School authority check | 204 (commented out, removed 24/6/16) | Not applicable |

### D.3 Summary Statistics

- Total CALL sites in SXM558: 4 distinct live programs (DATE10 once, DAT507 per listed
  row, SXM671 per 'R' action, SXM542 per 'S' action); 1 removed (SGM527).
- Total database files opened by SXM558: 8 (all read-only).
- Total subroutines: 2 (NEWOPT, LDSFLE).
- Error messages: 1 defined (01).

---

*End of SXM558 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: SXM558CL.CLP, SXM558.RPG, SXM558FM.DSPF plus staged reference files in 01_SOURCE_FILE\_SUBPROGRAMS*
*Document standard: Business View v2 | December 2026*
*Provenance: copy+adapt of the S452 document set (S-No 452 -> 491) per rule 10.1, December 2026*

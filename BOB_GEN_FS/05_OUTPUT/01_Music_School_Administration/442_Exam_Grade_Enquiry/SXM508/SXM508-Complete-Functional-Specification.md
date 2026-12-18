# SXM508 -- Exam Grade Enquiry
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.5 |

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

The Exam Grade Enquiry module (SXM508) is a search/browse popup over the Examination
Grade Master. It lists grade records from a starting grade code (or from the beginning of
the file), 14 rows per page, forward paging only. Each row shows the grade code,
description, type, number, exam number, exam name (best-effort resolution from the Exam
Master), updating user id, and update date.

The module has two operating modes driven by its single 8-character parameter: the menu
controller (SXM508CL) always passes the sentinel value '88888888', which starts the
listing at the beginning of the grade master and protects the Sel column (browse-only);
a calling screen that passes a real grade code gets a listing positioned at that code
with the Sel column active -- marking a row 'X' and pressing Enter returns that row's
grade code through the same parameter.

The module performs no authentication, no field validation, and no per-row authority
checks. It is a pure lookup screen in a fixed-format OPM RPG III program.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM508CL.CLP | CL controller (sentinel + launch; no auth) | 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508CL.CLP |
| SXM508.RPG | Main search/browse program | 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508.RPG |
| SXM508FM.DSPF | Display file (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508FM.DSPF |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |

### 1.2 Scope

**In scope:** everything done by SXM508CL and SXM508 with the staged sources, including
the sentinel/mode handling, the positioned sequential listing, paging, change-driven
reload, and the first-X selection return.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical/logical
file definitions of SGMGRDL1 and SGMEXM, and the behaviour of any calling screen programs
that invoke SXM508 in selection mode.

---

## 2. Program Overview

### 2.1 SXM508CL -- CL Controller

The controller is minimal: it declares the 8-character parameter &GRDE with the default
value '88888888' and calls SXM508 with it. There is no security check, no menu handling,
and no post-call logic. The END label exists but no GOTO targets it in the staged source.

### 2.2 SXM508 -- Examination Grade Master Search

A fixed-format OPM RPG program (~149 lines staged). Main characteristics:

- Opens the work-station display file SXM508FM and the database files MENUCTL (system
  header), SGMGRDL1 (Examination Grade Master, keyed), SGMEXM (Exam Master, keyed). All
  database files are opened for input only.
- Accepts one parameter: INCDEX (8 characters). Sentinel '88888888' -> browse-only mode
  (internal start code blanked, allow-selection indicator 61 OFF); any other value ->
  selection mode (internal start code = parameter, indicator 61 ON). The parameter is
  then blanked so it only ever carries a returned value.
- Reads the system control record (chain on key 1) and calls DATE10 for the screen date.
- Main loop (EXFMT on SCRN1 with subfile SCRN2, SFLSIZ 15 / SFLPAG 14) routing on the
  command keys and the change indicator.
- Two subroutines: NEWOPT (reposition at the start code and reload) and LDSFLE (load one
  page of 14 grade rows with best-effort exam-name resolution and date conversion).
- No error-message table; no validation logic of any kind.

### 2.3 SXM508FM -- Display File

Three record formats:

- **SCRN1** (control record, SFLCTL of SCRN2, SFLSIZ 15 / SFLPAG 14): header 'SXM508'
  (row 1, col 3), centred system name (row 1), 'Date:' + current date (row 1), title
  'Search Examination Grade Master' (row 2), 'Time:' + current time (row 2), group
  header (row 6), column headers (row 7), and the input field "Start at Exam Grade
  Code" (INCDE, 8 chars, row 4 col 30, underlined). Command keys: CF01 (Cmd01),
  ROLLUP(03) gated on N55, CHANGE(02) change detection.
- **SCRN2** (subfile detail row): Sel 'X' (col 2, shown only under indicator 61,
  turquoise/underline when active, blue when protected), Grade Code (8 chars),
  Description (26 chars, pink), Typ (1 char), Number (6-digit zero-edited), Exam Num
  (6-digit zero-edited), Exam Name (8 chars, red), Updated By (5-digit, pink), Updated
  Date (8-digit with '  /  /    ' separators, turquoise).
- **SCRN3** (overlay): screen footer from System Control (row 23), command-key labels
  'Cmd 01 = End' (row 24, col 2), "Select with an 'X'" (row 24, col 32 -- only under
  indicator 61), 'Roll Keys to Page' (row 24, col 63). There is NO error-message field
  in this screen file.

---

## 3. Functional Specification

### 3.1 SXM508CL -- Launch

SXM508CL declares &GRDE (CHAR 8, VALUE '88888888') and calls SXM508 PARM(&GRDE). No
other statements. The program ends after the call.

### 3.2 SXM508 -- Mode Resolution (before the loop)

1. Allow-selection indicator 61 is turned OFF.
2. If INCDEX = '88888888': the internal start code (INCDE) is blanked (the listing will
   start at the beginning of SGMGRDL1) and selection stays OFF.
3. Otherwise: INCDE = INCDEX and indicator 61 is turned ON ("Alw sel" per the source
   comment) -- the listing will be positioned at the passed code and selection is
   allowed.
4. INCDEX is blanked so the parameter only ever carries a returned value.
5. Page size SCRNSZ is set to 14.

### 3.3 SXM508 -- Initialisation

The system control record is chained (key 1) for the screen header/footer text; DATE10
supplies the screen date. NEWOPT positions the SGMGRDL1 read at INCDE (SETLL) and loads
the first page.

### 3.4 SXM508 -- Main Loop and Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (End) | Exit | Ends immediately (END: SETON LR, RETRN). Nothing is returned because INCDEX was blanked at startup. |
| Enter with field changes | Reload | Change indicator 02 -> NEWOPT (reposition at the current start code, reload). |
| Roll-Up | Next page | LDSFLE loads the next page of 14 rows from the current read position. |
| Enter (no changes) | Selection scan | If the subfile is not empty, READC scans the loaded rows: the FIRST row with Sel='X' (and indicator 61 ON) has its grade code moved to INCDEX and the program ends. With no 'X' row (or selection off), the screen redisplays. |

### 3.5 SXM508 -- Listing Load (NEWOPT / LDSFLE)

NEWOPT chains SGMGRDL1 on the start code only to resolve the display copy of the grade
record (indicator 99; on not-found the internal grade number field is zeroed -- the SETLL
below still positions at the next-higher existing code); resets the row counters, turns
on indicator 50 (subfile clear), writes SCRN1, clears indicators 50/51/55, and runs
LDSFLE.

LDSFLE loads one page:

- Outer DO runs at most SCRNSZ (14) iterations.
- Each iteration: READ SGMGRDL1 forward with end-of-file indicator 55; when a record is
  read (N55), it is written to the subfile: the grade description is moved to the
  display field, the update date (SXGUDT, YMD) is converted to day/month/year by DAT507,
  the Exam Master is chained by the grade's exam number (best effort -- the result
  indicator is not branched on, so a missing exam record leaves the name blank), the Sel
  flag is cleared, and the row is written to the subfile.
- When the end of file is reached the loops stop; there is no wrap-around.

There is no status filter, no date filter, and no authority check on the grade rows.

### 3.6 SXM508 -- Selection Return

The selection scan runs only when the subfile is not empty (indicator N51 gate). It uses
READC over the loaded subfile rows and returns the FIRST row whose Sel value is 'X'
while the allow-selection indicator 61 is ON: the row's grade code (SXMGNM) is moved to
the return parameter (INCDEX) and the program ends with LR on. If no qualifying row is
found, control returns to the screen.

---

## 4. Logical Application Structure

```
SXM508CL (CL controller -- no auth)
 |-- CALL SXM508 PARM('88888888')      (browse-only sentinel)
 |-- SXM508 internals
      |-- Mode resolution: sentinel -> browse; real code -> selection (indicator 61)
      |-- SCRN1/2/3    Start-code field + subfile listing + footer overlay
      |-- Cmd01        Exit (nothing returned)
      |-- Enter        Change -> NEWOPT reload; else selection scan (first X, needs 61)
      |-- Roll-Up      LDSFLE next page (14 rows)
      |-- NEWOPT       SETLL SGMGRDL1 at start code; clear subfile; reload
      |-- LDSFLE       Read grade rows forward; DAT507 date; CHAIN SGMEXM name (best effort)
      |-- Files read
      |    |-- SGMGRDL1  Examination Grade Master (positioned sequential)
      |    |-- SGMEXM   Exam Master (chain by exam number, best effort)
      |    |-- MENUCTL  System Control (header/footer)
      |-- Utilities
           |-- DATE10  Screen date with century
           |-- DAT507  YMD -> DMY conversion for the update date
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. A caller invokes SXM508CL (menu path, sentinel '88888888') or calls SXM508 directly
   with a real grade code (selection path).
2. The program resolves the mode, clears the parameter, reads the system header text,
   gets the screen date, and loads the first page of grade rows from the positioning
   point.
3. The user browses, pages forward with Roll-Up, or edits the start code and presses
   Enter to reload.
4. In selection mode, marking a row 'X' and pressing Enter returns that grade code to
   the caller; Cmd01 exits without returning anything.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Caller: menu via SXM508CL or direct program call] --> B{Parameter value}
    B -- sentinel 88888888 --> C[Browse mode: start at beginning, Sel column protected]
    B -- real grade code --> D[Selection mode: position listing at that code, Sel column active]
    C --> E[Load subfile: grade rows from start, 14 per page, stop at end of file]
    D --> E
    E --> F[SCRN1/SCRN2: grade listing opens]
    F --> G{User action}
    G -- Cmd01 End --> H[Program ends, nothing returned]
    G -- Edit start code or any field, Enter --> I[Reload listing from new starting code] --> F
    G -- Roll-Up --> J[Load next page of grade rows] --> F
    G -- Enter, no changes --> K{Selection allowed and any row marked X?}
    K -- no --> F
    K -- yes --> L[Return first X row grade code via parameter, end]
```

---

## 6. Decision Logic

### 6.1 Mode Decision

The single parameter decides everything: '88888888' -> browse-only (start code blank,
indicator 61 OFF); any other value -> selection (start code = parameter, indicator 61
ON). The parameter is cleared immediately after, so it is output-only thereafter.

### 6.2 First-X-Wins Selection

The selection scan stops at the first subfile row with Sel='X' while indicator 61 is ON.
Later marks are ignored. With indicator 61 OFF (browse mode) no row can qualify -- and
the Sel column is protected on screen anyway.

### 6.3 Reload vs Page vs Scan

The change indicator (02) forces a NEWOPT reload; the Roll-Up indicator (03) appends the
next page; a plain Enter with no changes runs the selection scan. N51 (subfile has rows)
gates the scan.

### 6.4 Best-Effort Name Resolution

The SGMEXM chain for the exam name has no error branching: a missing exam record simply
leaves the name field as it stands (blank on a fresh row). No message, no skip.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Listing loaded | Subfile shows grade rows from the current positioning point | Program start; after every reload; after every page load | Any user action |
| Sel marked | Rows may carry 'X' (selection mode only) | User keys Sel values | Reload clears the subfile; selection return |
| Selection returned | Grade code copied to the parameter, program ended | Selection scan finds first X row | -- |
| Program ended | Nothing returned (browse exit or Cmd01) | Cmd01 | -- |

Screen state note: a reload (change or NEWOPT) clears the subfile (indicator 50) and
rewrites rows with blank Sel flags, so marks do not survive a reload.

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: The Module's Controller Performs No Authentication Check

SXM508CL contains no security call. It declares the grade parameter with the default
sentinel value '88888888' and calls SXM508 directly. Protection of the grade master data
depends entirely on the calling menu's controls and on IBM i object authority.

Source: SXM508CL.CLP lines 1-9.

### BR-002: The Parameter Works in Both Directions and Controls Selection

The single 8-character parameter is both input and output. Sentinel '88888888': start
code cleared, listing from the beginning of the grade master, Sel column protected. Any
other value: it becomes the starting grade code and selection is allowed (indicator 61
ON). The parameter itself is cleared at startup so it only ever carries a returned value.

Source: SXM508.RPG lines 24-34.

### BR-003: Menu Access Is Browse-Only

Because the menu controller always passes the sentinel, menu users can browse but cannot
select; the Sel column is protected and the 'Select with an X' help text is hidden.

Source: SXM508CL.CLP line 4; SXM508.RPG lines 27-33; DSPF indicators 61/N61.

### BR-004: The Listing Reads Grade Master Rows Sequentially, 14 per Page, Stopping at End of File

The subfile is loaded by reading SGMGRDL1 sequentially from the positioning point, writing
up to 14 rows per page load (DO SCRNSZ). End of file stops the load; there is no
wrap-around.

Source: SXM508.RPG line 35 (SCRNSZ = 14), lines 104-114 (NEWOPT), 118-149 (LDSFLE).

### BR-005: Each Listed Row Shows Grade Details with Best-Effort Exam Name

Each row shows grade code, description, type, number, exam number, exam name (chained
from the Exam Master; blank when missing, no error), updating user id, and update date
(SXGUDT converted YMD -> DMY by DAT507).

Source: SXM508.RPG lines 123-142; DSPF field positions.

### BR-006: Changing a Field Reloads the Listing from the New Starting Point

Change indicator 02 -> NEWOPT repositions at the current start code and reloads.

Source: SXM508.RPG lines 59-62; DSPF CHANGE(02).

### BR-007: Roll-Up Pages Forward Only

Only ROLLUP(03) is declared on the screen; there is no roll-down handler.

Source: SXM508.RPG lines 67-70; DSPF line 37.

### BR-008: Selection Returns the First X-Marked Grade Code and Ends

The scan returns the FIRST row with Sel='X' while the allow-selection indicator 61 is
ON; the grade code goes out through the parameter and the program ends. No qualifying
row -> back to the screen.

Source: SXM508.RPG lines 80-95.

### BR-009: Cmd01 Exits Without Returning Anything

Cmd01 ends the program; the parameter was blanked at startup, so the caller sees an
empty value.

Source: SXM508.RPG lines 52, 34.

### BR-010: No Validation, No Filtering, No Authority Check on the Data

No status filter, no range limit, no authority check; the module defines no error
messages. Every grade record from the positioning point to end of file is a candidate
row.

Source: SXM508.RPG subroutine LDSFLE lines 118-149; absence of any ERR array.

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Reach the Grade Enquiry Through the Menu

**As a** School administration user,
**I want to** open the Examination Grade Enquiry from the menu,
**so that** I can look up examination grade definitions.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I select the module from the menu, then SXM508CL calls SXM508 directly with the
  browse-only sentinel '88888888' -- no user check runs inside this module.
- Given the module opens, then the listing is browse-only: Sel column protected, 'Select
  with an X' help text hidden.
- Given business owners assess protection: access depends on the calling menu and IBM i
  object authority only (documented risk BR-001).

**Business Rules Covered:** BR-001, BR-002, BR-003

### US-002 | Browse the Examination Grade Master

**As a** Exam administration user,
**I want to** list the examination grade records with their descriptions, types, numbers,
and exam links,
**so that** I can review the grade definitions used by the exam system.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given the module opens, then the listing starts at the beginning of the grade master
  and shows up to 14 rows per page.
- Given each row, then it shows grade code, description, type, number, exam number, exam
  name, updating user id, and update date in day/month/year format.
- Given a grade record references a missing exam, then the exam name is left blank and no
  error is shown.
- Given end of file is reached, then loading stops; the list does not wrap around.

**Business Rules Covered:** BR-004, BR-005, BR-010

### US-003 | Start the Listing From a Specific Grade Code

**As a** Exam administration user,
**I want to** start the listing at a known grade code,
**so that** I reach the grade I am interested in quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I type a grade code into the start field and press Enter, then the listing
  re-positions at that code and reloads from there.
- Given the starting code does not exist, then the listing positions at the next existing
  code at or after it; no error is raised (no validation in this module).

**Business Rules Covered:** BR-006, BR-010

### US-004 | Select a Grade Code for a Calling Program

**As a** Exam administration user working inside another exam program,
**I want to** pick a grade code from this search screen,
**so that** the calling program receives my choice.

**Priority:** P1 -- Should Have | **Confidence:** High (calling programs out of scope)

**Acceptance Criteria**

- Given a caller passes a real grade code, then the listing is positioned at that code
  and the Sel column is active.
- Given I key 'X' on a row and press Enter, then the first marked row's grade code is
  returned through the parameter and the module ends.
- Given I mark more than one row, then only the top-most is returned.
- Given I press Enter with no marks, then the list redisplays.
- Given the module was opened from the menu, then selection is impossible (column
  protected).

**Business Rules Covered:** BR-002, BR-008

### US-005 | Exit the Enquiry

**As a** Exam administration user,
**I want to** close the enquiry at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd01 (End), then the module closes and nothing is returned to any caller.
- Given Cmd01 in selection mode, then the caller receives an empty grade code (behaviour
  inside the caller: Unable to determine from source code).

**Business Rules Covered:** BR-009

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Grade Enquiry (SXM508CL / SXM508)
> **Physical Files:** SGMGRDL1, SGMEXM, MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Grade Master | SGMGRDL1 | SCSRC | Grade code (8 chars) -- keyed logical | Central -- listed sequentially from the positioning point; source of the returned grade code on selection |
| Exam Master | SGMEXM | SCSRC | Exam number | Best-effort exam name resolution for each grade row |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE {
        string GradeCode PK
        string GradeDescription
        string GradeType
        numeric GradeNumber
        numeric ExamNumber FK
        numeric UpdatedBy
        numeric UpdatedDate
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_GRADE }o--|| EXAM_MASTER : "graded for exam"
    SYSTEM_CONTROL ||--o{ EXAM_GRADE : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Examination Grade Master (SGMGRDL1)

One record per examination grade. Read-only; listed sequentially (SETLL at the starting
code, then forward READ). Gap: file source not staged; fields provable from SXM508.RPG
usage and the display file only. Full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | SXMGNM | Character 8 | PK (inferred) | SETLL key / returned on selection |
| Grade Description | SXMGDS | Character 26 | -- | Description column |
| Grade Type | SXMTYP | Character 1 | -- | Typ column |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Number column |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Links to the Exam Master |
| Updated By | SXGUID | Numeric 5,0 (inferred) | -- | Updated By column |
| Update Date | SXGUDT | Numeric 8,0 | -- | YMD; converted to DMY for display via DAT507 |

#### 9A.3.2 Exam Master (SGMEXM)

Register of exams; read-only, chained by exam number (best effort). Gap: file source not
staged. Full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric 6,0 | PK (inferred) | Chain key |
| Exam Name | SXMSNM | Character 8 | -- | Name column; blank when the exam record is missing |

#### 9A.3.3 System Control (MENUCTL)

Screen header/footer source. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Not used directly |
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer at SCRN3 row 23 |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | Examination Grade Master | Exam Master | SGMGRDL1 -> SGMEXM | Many-to-one, read-only, best effort | Each grade row's exam number chains the Exam Master for the name; missing reference leaves the field blank. |
| R-002 | Examination Grade Master | System Control | SGMGRDL1 -> MENUCTL | n/a (screen header) | Header/footer text read once at startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Dual-direction parameter | Input = starting code; output = selected grade code; sentinel '88888888' = browse-only. |
| Positioned sequential read | SETLL at the start code, then forward READ -- efficient lookup; can list every record from the start point. |
| Page load | DO of SCRNSZ (14) per load; stops at end of file; no wrap-around. |
| Forward paging only | Only ROLLUP(03) declared; no roll-down handler. |
| Best-effort names | Exam-name chain has no error branching. |
| Runtime date conversion | SXGUDT (YMD) converted to DMY by DAT507. |

---

## 10. Validation Rules

This module performs no field validation and defines no error messages. The only
conditional behaviour is the Sel-column protection driven by the caller's parameter
(BR-002/BR-008): in browse mode a 'X' mark cannot be entered because the column is
protected.

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| -- | (none) | The module has no validation rules; the grade master is read as-is. | -- |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Mode | Browse-only vs selection, derived from the sentinel at startup | Fixed for the session |
| Start Code | The positioning point for the listing (blank = beginning of file) | Edited on screen; drives every reload |
| Grade Row | One listed grade record with resolved exam name and converted date | Loaded per page; Sel flags live on the row |
| Selection | The 'X' mark identifying the row to return | Survives until reload or program end |
| Return Value | The selected grade code carried out through the parameter | Set on the first X-marked row; consumed by the caller |

---

## 12. Database Analysis

### 12.1 SGMGRDL1 -- Examination Grade Master

Opened read-only (IF, keyed). SETLL at the start code, then sequential READ with the
end-of-file indicator 55. Fields used: grade code (SXMGNM), grade description (SXMGDS),
grade type (SXMTYP), grade number (SXMGNU), exam number (SXMNUM), updating user id
(SXGUID), update date (SXGUDT). File definition not staged: full layout Unable to
determine from source code.

### 12.2 SGMEXM -- Exam Master

Opened read-only (IF, keyed). Chained by exam number (best effort) to resolve the exam
name (SXMSNM). File definition not staged.

### 12.3 MENUCTL -- System Control

Single control record (chain on key 1) for the header (CTLCTR) and footer (CTLSCR).
Staged at `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.4 No Write Access

No file is opened for update; the module writes nothing to the database.

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE {
        string GradeCode PK
        string GradeDescription
        string GradeType
        numeric GradeNumber
        numeric ExamNumber FK
        numeric UpdatedBy
        numeric UpdatedDate
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_GRADE }o--|| EXAM_MASTER : "graded for exam"
    SYSTEM_CONTROL ||--o{ EXAM_GRADE : "screen header for"
```

---

## 13. Data Flow

```
Caller (menu via SXM508CL, or direct program call)
  |  8-char parameter: '88888888' = browse-only, or a real grade code = selection
  v
SXM508 mode resolution
  |-- sentinel -> INCDE blank, indicator 61 OFF
  |-- real code -> INCDE = code, indicator 61 ON
  |-- parameter blanked (output-only from here)
  v
Initialisation
  |-- read: MENUCTL (header/footer)
  |-- call: DATE10 (screen date)
  |-- NEWOPT: SETLL SGMGRDL1 at INCDE; clear subfile
  v
LDSFLE (per page, 14 rows)
  |-- read: SGMGRDL1 forward (stop at end of file)
  |-- call: DAT507 (update date YMD -> DMY)
  |-- read: SGMEXM chain by exam number (best effort, name)
  |-- write: subfile row (Sel cleared)
  v
User action
  |-- Cmd01 -> end, nothing returned
  |-- change -> NEWOPT reload
  |-- Roll-Up -> LDSFLE next page
  |-- Enter -> selection scan: first Sel='X' row (indicator 61 ON) -> INCDEX = SXMGNM, end
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SXM508FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,3 | 'SXM508' | Text | Program id |
| 1,20 | Centred system name (System Control) | Output | System branding |
| 1,65 | 'Date:' + current date (yellow) | Output (DATE10) | Screen date |
| 2,20 | Title 'Search Examination Grade Master' | Text | Screen purpose |
| 2,65 | 'Time:' + current time | Output | Current time |
| 3,3 | 'Start at Exam Grade Code..:' label | Text | Start-code prompt |
| 4,30 | Start code (INCDE) | Input, 8 chars, underlined | Positioning point for the listing |
| 6,3 | Group header 'Grade / App Grade Exam / Exam / <---Updated--->' | Text | Column groups |
| 7,x | Column headers: Code / Description / Typ / Number / Exam Num / Name / By / Date | Text | Column titles; 'X' Sel header only under indicator 61 |

### 14.2 SCRN2 -- Subfile Detail Row

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 8,2 | Sel ('X') | Input, 1 char, check-validated; turquoise/underline when indicator 61, protected blue when not | Selection mark |
| 8,4 | Grade Code | Output, 8 chars | SXMGNM |
| 8,13 | Description | Output, 26 chars, pink | SXMGDS |
| 8,40 | Typ | Output, 1 char | SXMTYP |
| 8,42 | Number | Output, 6-digit zero-edited, blue | SXMGNU |
| 8,49 | Exam Num | Output, 6-digit zero-edited | SXMNUM |
| 8,56 | Name | Output, 8 chars, red | SXMSNM from the Exam Master (blank if missing) |
| 8,65 | Updated By | Output, 5-digit, pink | SXGUID |
| 8,71 | Updated Date | Output, 8-digit with '  /  /    ' separators, turquoise | SXGUDT converted to DMY |

### 14.3 SCRN3 -- Overlay

| Position | Item | Business meaning |
|---|---|---|
| 23,2 | Screen footer (System Control) | Standard footer |
| 24,2 | 'Cmd 01 = End' | Exit |
| 24,32 | "Select with an 'X'" (only under indicator 61) | Selection help |
| 24,63 | 'Roll Keys to Page' | Browse help |

There is no error-message field on this screen; the module raises no messages.

---

## 15. Reports

None. The module produces no printed or spooled output.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SXM508CL | Menu | Controller (sentinel + launch; no auth) | This module |
| SXM508 | SXM508CL / calling screens | Main search/browse program | This module |
| DATE10 | SXM508 | Screen date with century | Available (CTLSRC) |
| DAT507 | SXM508 | Date format conversion (YMD -> DMY) | Available (CTLSRC) |

No other programs are called; no search popups or writers.

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SXM508FM | SCRN1 (control), SCRN2 (subfile row), SCRN3 (overlay) | Start code, grade listing, footer/help labels |

---

## 17. Error Handling

The module defines no error-message table and raises no messages of its own. The display
file has no error field. File-level or message-queue errors would fall through to the
operating system default handling: Unable to determine from source code (no monitoring is
coded in the program).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | NONE in this module. SXM508CL performs no security check; it passes the sentinel and calls SXM508 directly. |
| Access level | Not applicable inside the module; relies on the calling menu and IBM i object authority |
| Write authority | None -- the module only reads |
| Selection control | The Sel column is protected unless the caller passes a real starting grade code (selection mode, indicator 61) |
| Data exposure | The full grade master is browsable from the positioning point with no per-user filtering |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SXM508CL, no auth]
    CALLER[Calling exam screens, selection mode] --> MAIN[SXM508 main program]
    CLP --> MAIN
    MAIN --> DATE10[DATE10 screen date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN -->|read| SGMGRDL1[(SGMGRDL1 grade master)]
    MAIN -->|read| SGMEXM[(SGMEXM exam master)]
    MAIN -->|read| MENUCTL[(MENUCTL system control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu / calling screens | 0 |
| 1 | SXM508CL -> SXM508 (or SXM508 directly) | 1 |
| 2 | DATE10, DAT507 | 2 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SXM508FM screen file] --> RPG[SXM508]
    CLP[SXM508CL] --> RPG
    RPG --> SGMGRDL1[SGMGRDL1 not staged]
    RPG --> SGMEXM[SGMEXM not staged]
    RPG --> MENUCTL[MENUCTL]
    RPG --> UTILS[DATE10, DAT507]
```

Dependencies not available in staging: SGMGRDL1 and SGMEXM file definitions (marked Not
found).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III; files and
  programs referenced by simple name without library qualification.
- **Screen processing:** classic work-station display file with EXFMT-driven main loop,
  command-key routing, and change detection; forward-only subfile paging (SFLSIZ 15 /
  SFLPAG 14).
- **Data access:** one positioned sequential read (SETLL + READ) plus one keyed chain
  per row. No write operations.
- **Controller pattern:** a minimal pass-through CLP; all behaviour lives in the RPG.
- **Parameter contract:** the single 8-character parameter doubles as start code, mode
  switch (sentinel), and return value -- a compact but tightly coupled interface.
- **Error model:** none at the module level; the display file carries no error field.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including mode decision and selection return |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu/caller through controller to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A.2 / 12.5 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Low: one screen, two subroutines (NEWOPT, LDSFLE), a selection scan, and a pass-through
  controller. The staged RPG is ~149 lines.
- Control flow is tag/goto based (START, END, READER), typical of OPM RPG III.

### 23.2 Notable Patterns

- Sentinel-parameter dual-use: '88888888' encodes both "no start code" and "no
  selection"; the parameter is blanked after mode resolution so it is output-only.
- Selection gating via indicator 61 ("Alw sel", set only in selection mode) both
  protects the Sel column on screen and gates the selection scan in code.
- Best-effort name resolution: the SGMEXM chain result indicator is never branched on.
- Date values converted at runtime with DAT507 (YMD -> DMY).

### 23.3 Missing Documentation

- SGMGRDL1 and SGMEXM file definitions not staged; key definitions and full layouts
  inferred from usage only.
- Calling screens that invoke SXM508 in selection mode are out of scope; their handling
  of the returned code cannot be documented.

### 23.4 Commented-out / Removed Code

- **No functional code is commented out in the staged source.** All handlers (Cmd01,
  change reload, roll-up, selection scan, load loops) are fully active.
- **Line 49 of SXM508.RPG:** `Z-ADD1 SFSTRT` is commented out in the START section (the
  same assignment already runs once before the loop at line 46) -- harmless residue.
- **Sequence-area residue:** several lines carry stray characters in the leading
  sequence-number area (columns 1-5, e.g. lines 27, 30-32). In OPM fixed-format RPG the
  sequence area is ignored; a line is a comment only when column 7 holds a star or dash.
  These markers have no effect on behaviour.
- **Unused END label in SXM508CL.CLP:** the controller declares `END: ENDPGM` but no
  GOTO targets the label in the staged source.
- **No roll-down:** the DSPF declares only ROLLUP(03); there is no ROLLDOWN keyword, so
  backward paging cannot be implemented without a screen change.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SGMGRDL1 | Read (IF, SETLL + sequential) | Not found | Central entity; definition not staged |
| SGMEXM | Read (IF, chain) | Not found | Exam master; definition not staged |
| MENUCTL | Read (IF) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM508CL | Controller | This module |
| SXM508 | Main program | This module |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM508FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SXM508) | -- |

### A.5 Summary

3 database files (1 available: MENUCTL; 2 not found: SGMGRDL1, SGMEXM). 4 programs in the
call map (all available -- 2 are this module, 2 are CTLSRC utilities). 1 display file
(staged). No printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM508CL.CLP | 9 | 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508CL.CLP |
| SXM508.RPG | 149 | 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508.RPG |
| SXM508FM.DSPF | 92 | 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508FM.DSPF |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SXM508CL (1 called program)

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM508 | Main program (parm: &GRDE = '88888888' sentinel) | This module |

### D.2 SXM508 (2 called programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DATE10 | Screen date with century | 42 | Available (CTLSRC) |
| DAT507 | Update-date conversion (YMD -> DMY) | 130 (per listed row) | Available (CTLSRC) |

### D.3 Summary Statistics

- Total CALL sites in SXM508: 2 (DATE10 once, DAT507 per listed row); 2 distinct programs.
- Total database files opened by SXM508: 3 (all read-only).
- Total subroutines: 2 (NEWOPT, LDSFLE).
- Error messages: none defined.

---

*End of SXM508 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: SXM508CL.CLP, SXM508.RPG, SXM508FM.DSPF plus staged reference layout MENUCTL.pf*
*Document standard: Business View v2 | December 2026*
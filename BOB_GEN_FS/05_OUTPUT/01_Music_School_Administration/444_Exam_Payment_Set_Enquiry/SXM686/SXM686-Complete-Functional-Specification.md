# SXM686 -- Exam Payment Set Enquiry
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

The Exam Payment Set Enquiry module (SXM686) is a search/browse popup over the
Examination Payment Set records. For an exam grade starting point entered by the user (or
the beginning of the grade master), it lists every payment set record whose exam type is
32, showing the exam grade and description, the linked bundle ("other") grade and its
description, and the payment set's type, option (O/M), and status.

The module has two operating modes driven by its flag parameter: the menu controller
(SXM686CL) always passes 'I' (enquiry), which protects the Sel column -- browse-only; a
calling screen that passes 'M' enables selection, and marking a row 'X' and pressing
Enter returns the row's exam grade number AND bundle grade number through the two numeric
parameters.

The module performs no authentication, no field validation, and no error messages. It is
a pure lookup screen in a fixed-format OPM RPG III program (created 11/03/2016, "Search
For Exam Payment Set Rec -- Only select exam type=32").

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM686CL.CLP | CL controller (flag 'I' + launch; no auth) | 01_SOURCE_FILE\SXM686_Exam_Payment_Set_Enquiry\SXM686CL.CLP |
| SXM686.RPG | Main search/browse program (193 lines) | 01_SOURCE_FILE\SXM686_Exam_Payment_Set_Enquiry\SXM686.RPG |
| SXM686FM.DSPF | Display file (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\SXM686_Exam_Payment_Set_Enquiry\SXM686FM.DSPF |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |

### 1.2 Scope

**In scope:** everything done by SXM686CL and SXM686 with the staged sources, including
the mode-flag handling, the grade-code positioning, the exam-type-32 payment set listing,
the bundle-grade resolution, and the first-X selection return.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical/logical
file definitions of SGMSET, SGMGRDL1, and SGMGRD (including the meanings of the
type/option/status codes and of exam type 32), and the behaviour of any calling screen
programs that invoke SXM686 in selection mode.

---

## 2. Program Overview

### 2.1 SXM686CL -- CL Controller

The controller is minimal: it declares the mode flag &FLG (CHAR 1, VALUE 'I'), two numeric
grade variables &GRD# and &OGRD# (6,0, no initial value), and calls SXM686 with all three.
There is no security check and no post-call logic. The END label exists but no GOTO
targets it in the staged source.

### 2.2 SXM686 -- Search For Exam Payment Set Record

A fixed-format OPM RPG program (193 lines staged). Main characteristics:

- Opens the work-station display file SXM686FM and the database files MENUCTL (system
  header), SGMGRD (Examination Grade Master, keyed), SGMGRDL1 (grade master logical,
  keyed; its record format RSGMGRD is renamed XGMGRDL1 in this program), SGMSET
  (Examination Payment Set, keyed). All database files are opened for input only.
- Accepts three parameters: WGPNUM (6,0, exam grade number -- output on selection),
  WGPONM (6,0, bundle/"other" grade number -- output on selection), WFLG (1 char, 'I'
  enquiry / 'M' selection).
- Mode resolution: the allow-selection indicator (61) is turned OFF; when WFLG = 'M' it is
  turned ON.
- Initialisation: blanks the search fields; reads the system control record (chain key
  1); calls DATE10 for the screen date (DDMMYYYY) and DAT507 to convert it (stored in
  YYMMDD -- not used further).
- Main loop: START runs NEWOPT once; SCR1 writes the overlay and EXFMTs SCRN1, routing on
  the command keys and the change indicator.
- Three subroutines: NEWOPT (resolve the start grade's description, position, clear and
  load), LDSFLE (two-level load: grade rows forward; per grade the type-32 payment sets),
  INTDAT (reset the per-row working fields).
- No error-message table; no validation logic of any kind.

### 2.3 SXM686FM -- Display File

Three record formats:

- **SCRN1** (control record, SFLCTL of SCRN2, SFLSIZ 15 / SFLPAG 14): header 'SXM686'
  (row 1, col 3), centred system name (row 1), 'Date:' + screen date (row 1), title
  'Search For Exam Payment Set Rec' (row 2), 'Time:' + current time (row 2), group header
  (row 6: "<--------- Exam --------------><------ Bundle Exam ---------> Applicant"),
  column headers (row 7: Grade / Description / Grade / Description / Type / O/M / Sts;
  the 'X' Sel header at col 2 is shown only under indicator 61), the input field "Start
  From Exam Grade" (WXMGNM, 8 chars, row 4 col 26, turquoise underlined) with the
  resolved description output (WXMGDS, 40 chars, green, row 4 col 35). Command keys:
  CF01 (Cmd01), ROLLUP(03) gated on N55, CHANGE(02) change detection.
- **SCRN2** (subfile detail row): Sel (1 char, row 8 col 2 -- turquoise/underline under
  indicator 61, protected/blue otherwise), Exam Grade code (XGPSNM, 8 chars, green), Exam
  Grade description (XGPDSC, 28 chars, pink), Bundle Grade code (XGPOSM, 8 chars, green),
  Bundle description (XGPODS, 18 chars, yellow), Option O/M (XGPPOPT -> XGPOPT, 1 char,
  row 8 col 75), Type (XGPTYP, 1 char, pink, row 8 col 71), Status (XGPSTS, 1 char, red,
  row 8 col 80). Hidden fields: XGPNUM, XGPONM (the numeric grade numbers).
- **SCRN3** (overlay): screen footer from System Control (row 23), command-key labels
  'Cmd 01 = End' (row 24, col 2), "Select with an 'X'" (row 24, col 32 -- only under
  indicator 61), 'Roll Keys to Page' (row 24, col 63). There is NO error-message field on
  this screen.

---

## 3. Functional Specification

### 3.1 SXM686CL -- Launch

SXM686CL declares &FLG (VALUE 'I'), &GRD#, &OGRD#, and calls SXM686 PARM(&GRD# &OGRD#
&FLG). No other statements.

### 3.2 SXM686 -- Mode Resolution and Initialisation

1. Allow-selection indicator 61 is turned OFF; when WFLG = 'M' it is turned ON.
2. The search fields (WXMGNM code, WXMGDS description) are blanked.
3. The INTDAT reset subroutine runs; the system control record is chained (key 1);
   DATE10 supplies the screen date (DDMMYYYY); DAT507 converts it (DMY -> YMD into
   YYMMDD -- the converted value is not used further).
4. START: NEWOPT positions and loads the listing; SFSTRT is set to 1.

### 3.3 SXM686 -- Main Loop and Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (End) | Exit | Ends immediately (END: SETON LR). The numeric parameters carry no selection value. |
| Enter with field changes | Reload | Change indicator 02 -> NEWOPT (resolve description, reposition, reload). |
| Roll-Up | Load further rows | LDSFLE continues from the current read position and appends rows. |
| Enter (no changes) | Selection scan | If the subfile is not empty (N51), rows RRN 1..SAVRRN are chained and scanned: the FIRST row with Sel='X' while WFLG='M' returns XGPNUM -> WGPNUM and XGPONM -> WGPONM and ends. Any Sel value other than 'X' is cleared on the row (UPDAT). With no qualifying row, the screen redisplays. |

### 3.4 SXM686 -- Positioning and Load (NEWOPT / LDSFLE)

NEWOPT:

1. Resets the row counters, turns on the subfile-clear indicator (50), writes SCRN1,
   clears indicators 50/55/51.
2. When the start grade code (WXMGNM) is not blank: chains SGMGRDL1 -- when found, the
   description is displayed (WXMGDS = SXMGDS) and the grade number is cached (QGPNUM =
   SXMGNU); when not found (indicator 91), both are left blank/zero. A blank code leaves
   the description blank.
3. SETLL SGMGRDL1 on the start code (positions at the code or the next existing code).
4. Runs LDSFLE.

LDSFLE (no page cap):

1. Builds the two-field key list KSET: XGPTXN (fixed to 32) + XGPNUM.
2. Runs INTDAT (clears the per-row working fields: XGPONM, XGPOSM, XGPODS, XGPTYP,
   XGPSTS, XGPOPT).
3. Reads SGMGRDL1 forward (end-of-file indicator 66). For each grade row: caches the
   grade number (XGPNUM = SXMGNU), the grade code (XGPSNM = SXMGNM), and the grade
   description (XGPDSC = SXMGDS).
4. SETLL/READE SGMSET by KSET (exam type 32 + grade number). For each payment set
   record: copies type (XGPTYP = SGPTYP), status (XGPSTS = SGPSTS), option (XGPOPT =
   SGPOPT), and bundle number (XGPONM = SGPONM); then chains SGMGRD on the bundle number
   -- when found, the bundle description/name are displayed (XGPODS = SXMGDS, XGPOSM =
   SXMGNM); when not found they stay blank (best effort).
5. Writes the row to the subfile with a blank Sel flag (indicator 51 marks "subfile has
   records"), increments the row counter, runs INTDAT again, and reads the next payment
   set record.
6. When the payment sets for a grade are exhausted, the next grade row is read; when the
   grade master reaches end of file, the load stops. SFSTRT is reset to 1 and SAVRRN is
   set to the number of rows loaded.

### 3.5 SXM686 -- Selection Return

The scan covers ALL loaded rows (RRN 1..SAVRRN), not just the visible page. The first row
with Sel='X' while WFLG='M' returns the exam grade number and the bundle grade number
through the two parameters and ends the program with LR on. Values other than 'X' are
cleared on their rows. If nothing qualifies, control returns to the screen.

---

## 4. Logical Application Structure

```
SXM686CL (CL controller -- no auth)
 |-- CALL SXM686 PARM(&GRD# &OGRD# &FLG='I')   (menu path: enquiry mode)
 |-- SXM686 internals
      |-- Mode resolution: WFLG 'M' -> indicator 61 ON (selection); else OFF
      |-- SCRN1/2/3    Start grade field + subfile listing + footer/help overlay
      |-- Cmd01        Exit (nothing selected)
      |-- Enter        Change -> NEWOPT reload; else scan rows for first X (needs 'M')
      |-- Roll-Up      LDSFLE continues loading further rows
      |-- NEWOPT       Chain SGMGRDL1 (description display); SETLL at start code; clear + load
      |-- LDSFLE       Read grades forward; per grade READE SGMSET by (32, grade#);
      |                CHAIN SGMGRD for bundle description (best effort); WRITESCRN2
      |-- INTDAT       Reset per-row working fields before each payment set read
      |-- Files read
      |    |-- SGMGRDL1  Grade master logical (positioned sequential row source)
      |    |-- SGMSET    Payment sets (SETLL/READE by exam type 32 + grade number)
      |    |-- SGMGRD    Grade master (chain by grade number for bundle names)
      |    |-- MENUCTL   System Control (header/footer)
      |-- Utilities
           |-- DATE10, DAT507  Screen date (converted value unused)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. A caller invokes SXM686 with three parameters: exam grade number, bundle grade number,
   and the mode flag. The menu controller always passes 'I' (enquiry).
2. The program sets the allow-selection indicator from the flag, resolves the starting
   grade's description, positions the grade master read, and loads the listing.
3. The user browses, pages forward with Roll-Up, or edits the starting grade and presses
   Enter to reload.
4. In selection mode, marking a row 'X' and pressing Enter returns the exam grade number
   and the bundle grade number to the caller; Cmd01 exits without selecting.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Caller: menu via SXM686CL or direct program call] --> B{Mode flag parameter}
    B -- I Enquiry --> C[Browse mode: Sel column protected]
    B -- M --> D[Selection mode: Sel column active]
    C --> E[NEWOPT: resolve start grade description, position at grade code]
    D --> E
    E --> F[Load: grade rows forward, each grade payment sets exam type 32]
    F --> G[SCRN1/SCRN2: payment set listing opens]
    G --> H{User action}
    H -- Cmd01 End --> I[Program ends, nothing selected]
    H -- Edit start grade or any field, Enter --> J[NEWOPT reload from new starting grade] --> G
    H -- Roll-Up --> K[LDSFLE continues loading further rows] --> G
    H -- Enter, no changes --> L{Selection allowed and any row marked X?}
    L -- no --> G
    L -- yes --> M[Return first X row exam grade number and bundle grade number, end]
```

---

## 6. Decision Logic

### 6.1 Mode Decision

The flag parameter decides everything: 'M' turns the allow-selection indicator ON (Sel
column active, selection scan effective); 'I' (or any other value) leaves it OFF (Sel
column protected, scan can never return). The numeric parameters are output-only in
practice -- they are written only on a successful selection.

### 6.2 First-X-Wins Selection

The scan covers all loaded rows (RRN 1..SAVRRN) and stops at the first row with
Sel='X' while the flag is 'M'. Later marks are ignored. Values other than 'X' are cleared
on their rows.

### 6.3 Reload vs Continue vs Scan

The change indicator (02) forces a NEWOPT reload (reposition at the start code); the
Roll-Up indicator (03) runs LDSFLE from the current read position (append); a plain Enter
with no changes runs the selection scan.

### 6.4 Exam Type Filter

The payment set key's first field is fixed to 32 in the program; no other type is ever
read. There is no status or authority filter on the rows.

### 6.5 Best-Effort Bundle Resolution

The SGMGRD chain for the bundle grade has no error branching: a missing bundle grade
record leaves the description/name fields blank on the row.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Listing loaded | Subfile shows payment set rows from the current positioning point | Program start (START -> NEWOPT); after every reload | Any user action |
| Sel marked | Rows may carry 'X' (selection mode only) | User keys Sel values | Reload clears the subfile; selection return; non-X values cleared on scan |
| Selection returned | Grade number + bundle number copied to the parameters, program ended | Selection scan finds first X row with flag 'M' | -- |
| Program ended | Return to menu / caller | Cmd01; selection return | -- |

Screen state note: a reload (change -> NEWOPT) clears the subfile (indicator 50) and
rewrites rows with blank Sel flags, so marks do not survive a reload. In enquiry mode a
'X' mark could not survive user input anyway (column protected); if one were present
programmatically it would neither be returned nor cleared (the clear branch only handles
values other than 'X').

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: The Module's Controller Performs No Authentication Check

SXM686CL contains no security call. It declares the mode flag with the default value 'I'
and the two grade variables, and calls SXM686 directly. Protection depends entirely on
the calling menu's controls and IBM i object authority.

Source: SXM686CL.CLP lines 1-12.

### BR-002: The Mode Flag Controls Selection

' I' (enquiry): allow-selection indicator OFF, Sel column protected, nothing returned.
'M': indicator ON, Sel column active; the first 'X' row's exam grade number and bundle
grade number are returned through the two parameters.

Source: SXM686.RPG lines 20-31, 90-95; DSPF indicators 61/N61.

### BR-003: Menu Access Is Browse-Only

The menu controller always passes 'I', so menu users can browse but cannot select.

Source: SXM686CL.CLP line 5; SXM686.RPG lines 25-28; DSPF 61/N61 keywords.

### BR-004: The Listing Is Limited to Exam Type 32

Payment sets are read through a two-field program key: exam type fixed to 32 + grade
number. Only type-32 records are listed ("Only select exam type=32" per the program
header). The business meaning of type 32: Unable to determine from source code.

Source: SXM686.RPG lines 139-142, 153-154; header comment line 6.

### BR-005: The Listing Reads Grade Master Rows Forward and Each Grade's Payment Sets

The subfile is loaded by reading the grade master (SGMGRDL1) forward from the positioning
point; for each grade, its type-32 payment sets are read (SETLL/READE). The load runs to
end of file -- no page cap.

Source: SXM686.RPG subroutine LDSFLE lines 137-182.

### BR-006: Each Listed Row Shows the Exam Grade and Its Linked Bundle Grade

Row fields: exam grade code/description (grade row), bundle grade code/description
(SGPONM resolved through SGMGRD, best effort), payment type (SGPTYP), option (SGPOPT),
status (SGPSTS). Code meanings: Unable to determine from source code (SGMSET not staged).

Source: SXM686.RPG lines 147-164.

### BR-007: The Starting Grade Code Resolves Its Description

A non-blank code is chained on SGMGRDL1: found -> description displayed; not found ->
description blank, positioning still happens. Blank starts at the beginning. No error.

Source: SXM686.RPG subroutine NEWOPT lines 109-132.

### BR-008: Selection Returns the First X-Marked Pair and Ends

The scan (all loaded rows) returns the first 'X' row's exam grade number and bundle
number when the flag is 'M', then ends. Non-'X' values are cleared. No qualifying row ->
back to the screen.

Source: SXM686.RPG lines 86-102.

### BR-009: Cmd01 Exits Without Returning Anything

Cmd01 ends the program; the numeric parameters carry no selection value (they are not
blanked at startup and are only written on a successful selection).

Source: SXM686.RPG lines 65-66, 104-105.

### BR-010: No Validation, No Filtering Beyond Exam Type, No Authority Check

No status filter, no authority check, no error messages. Every type-32 payment set record
from the positioning point is a candidate row.

Source: SXM686.RPG subroutine LDSFLE; absence of any ERR array.

### BR-011: Change Detection Reloads; Roll-Up Appends the Next Rows

Change (02) -> NEWOPT reload; Roll-Up (03) -> LDSFLE continues from the current read
position.

Source: SXM686.RPG lines 68-78; DSPF CHANGE(02), ROLLUP(03).

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Reach the Payment Set Enquiry Through the Menu

**As a** School administration user,
**I want to** open the Examination Payment Set Enquiry from the menu,
**so that** I can look up how exam grades are linked into payment sets (bundles).

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I select the module from the menu, then SXM686CL calls SXM686 with the enquiry
  flag 'I' -- no user check runs inside this module.
- Given the module opens, then the listing is browse-only: Sel column protected, 'Select
  with an X' help text hidden.
- Given business owners assess protection: access depends on the calling menu and IBM i
  object authority only (BR-001).

**Business Rules Covered:** BR-001, BR-002, BR-003

### US-002 | Browse the Examination Payment Sets

**As a** Exam administration user,
**I want to** list the examination payment set records with their exam and bundle grade
details,
**so that** I can review how exam grades are linked into payment sets.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given the module opens, then the listing shows payment set records for exam type 32
  only.
- Given each row, then it shows exam grade code/description, bundle grade code/
  description, payment type, option (O/M), and status.
- Given a payment set references a missing bundle grade, then the bundle fields are blank
  and no error is shown.
- Given the load, then it reads to end of file in one pass (no page cap); the display
  shows 14 rows per page.

**Business Rules Covered:** BR-004, BR-005, BR-006, BR-010

### US-003 | Start the Listing From a Specific Exam Grade

**As a** Exam administration user,
**I want to** start the listing at a known exam grade code,
**so that** I reach the payment sets I am interested in quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I type a grade code and press Enter, then the description is displayed and the
  listing re-positions at that code and reloads.
- Given the code does not exist, then the description stays blank and the listing
  positions at the next existing code -- no error.

**Business Rules Covered:** BR-007, BR-011

### US-004 | Select a Payment Set Pair for a Calling Program

**As a** Exam administration user working inside another exam program,
**I want to** pick a payment set row from this search screen,
**so that** the calling program receives both the exam grade number and the linked bundle
grade number.

**Priority:** P1 -- Should Have | **Confidence:** High (calling programs out of scope)

**Acceptance Criteria**

- Given a caller passes flag 'M', then the Sel column is active.
- Given I key 'X' on a row and press Enter, then the first marked row's exam grade number
  and bundle grade number are returned and the module ends.
- Given I mark more than one row, then only the top-most is returned.
- Given I press Enter with no marks, then the list redisplays.
- Given values other than 'X', then they are cleared on the row.
- Given the module was opened from the menu, then selection is impossible.

**Business Rules Covered:** BR-002, BR-008

### US-005 | Exit the Enquiry

**As a** Exam administration user,
**I want to** close the enquiry at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd01 (End), then the module closes and no selection value is returned.
- Given Cmd01 in selection mode, then the caller receives no grade numbers (behaviour
  inside the caller: Unable to determine from source code).

**Business Rules Covered:** BR-009

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Payment Set Enquiry (SXM686CL / SXM686)
> **Physical Files:** SGMSET, SGMGRDL1, SGMGRD, MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Payment Set | SGMSET | SCSRC | Exam type + grade number (key field names not staged; this module reads type 32) | Central -- one subfile row per payment set record |
| Examination Grade Master (logical) | SGMGRDL1 | SCSRC | Grade code (8 chars) -- keyed logical | Row source: positioned at the starting grade, read forward |
| Examination Grade Master | SGMGRD | SCSRC | Grade number (keyed) | Resolves the linked bundle grade's description/name (best effort) |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PAYMENT_SET {
        numeric ExamTypeKey
        numeric GradeNumberKey
        string PaymentType
        string PaymentStatus
        string PaymentOption
        numeric BundleGradeNumber FK
    }
    EXAM_GRADE_MASTER {
        string GradeCode PK
        string GradeDescription
        numeric GradeNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_PAYMENT_SET }o--|| EXAM_GRADE_MASTER : "configured for grade"
    EXAM_PAYMENT_SET }o--|| EXAM_GRADE_MASTER : "links bundle grade"
    SYSTEM_CONTROL ||--o{ EXAM_PAYMENT_SET : "screen header for"
```

> **Rendering note:** the two EXAM_PAYMENT_SET relationships to EXAM_GRADE_MASTER
> represent the same physical master reached twice: once as the listing's row source
> (via the grade-code logical) and once as the bundle-grade resolver (via the grade
> number).

### 9A.3 Entity Definitions

#### 9A.3.1 Examination Payment Set (SGMSET)

The central data store: payment set records linking an exam grade to a bundle ("other")
grade. Read-only, read through a two-field program key (exam type fixed to 32 + grade
number) with SETLL/READE per grade. Gap: file source not staged; physical key field names
and code meanings: Unable to determine from source code. Full layout: Unable to determine
from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Type (key) | (program field XGPTXN, fixed 32) | Numeric 2,0 | Key part 1 (inferred) | Only type-32 records are read |
| Grade Number (key) | (program field XGPNUM) | Numeric 6,0 | Key part 2 (inferred) | The exam grade whose payment sets are read |
| Payment Type | SGPTYP | Character 1 | -- | Type column |
| Payment Status | SGPSTS | Character 1 | -- | Sts column |
| Payment Option | SGPOPT | Character 1 | -- | O/M column |
| Bundle Grade Number | SGPONM | Numeric 6,0 | -- | Returned on selection; resolved through the grade master |

#### 9A.3.2 Examination Grade Master (SGMGRDL1 logical over SGMGRD)

Register of examination grades; read-only. SGMGRDL1 (record format renamed XGMGRDL1) is
the positioned sequential row source; SGMGRD is chained by grade number for the bundle
name resolution. Gap: neither file source is staged. Full layout: Unable to determine from
source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | SXMGNM | Character 8 | PK of SGMGRDL1 (inferred) | Starting point and Grade column |
| Grade Description | SXMGDS | Character (inferred) | -- | Description columns and start-field display |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | PK of SGMGRD (inferred) | Chain key into payment sets and bundle resolver |

#### 9A.3.3 System Control (MENUCTL)

Screen header/footer source. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer at SCRN3 row 23 |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | Examination Payment Set | Examination Grade Master | SGMSET -> SGMGRDL1 | Many-to-one (by grade number) | The grade master drives the listing (positioned at the starting code, read forward); payment sets are read per grade. |
| R-002 | Examination Payment Set | Examination Grade Master | SGMSET -> SGMGRD | Many-to-one, read-only, best effort | The bundle grade number chains the grade master for description/name; missing reference leaves fields blank. |
| R-003 | Examination Payment Set | System Control | SGMSET -> MENUCTL | n/a (screen header) | Header/footer text read once at startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Two-field program key | Exam type fixed to 32 + grade number; only type-32 records are listed. |
| Two-level read | Grade master positioned and read forward; per grade, payment sets read by key until exhausted. |
| No page cap | LDSFLE has no page-size loop; it reads to end of file in one pass. |
| Mode flag | 'I' = enquiry; 'M' = selection (first 'X' row's grade pair returned). |
| Best-effort bundle resolution | SGMGRD chain has no error branching. |
| INTDAT reset | Per-row working fields are cleared before each payment set read to prevent stale leakage. |

---

## 10. Validation Rules

This module performs no field validation and defines no error messages. The only
conditional behaviour is the Sel-column protection driven by the caller's mode flag
(BR-002/BR-008): in enquiry mode a 'X' mark cannot be entered because the column is
protected.

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| -- | (none) | The module has no validation rules; the grade master and payment sets are read as-is. | -- |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Mode | Enquiry vs selection, derived from the flag at startup | Fixed for the session |
| Start Grade | The positioning point for the listing (8-char code; description resolved) | Edited on screen; drives every reload |
| Payment Set Row | One listed type-32 payment set with resolved bundle fields | Loaded during the load pass; Sel flags live on the row |
| Selection | The 'X' mark identifying the row to return | Survives until reload or program end |
| Return Pair | The exam grade number + bundle grade number carried out through the parameters | Set on the first X-marked row; consumed by the caller |

---

## 12. Database Analysis

### 12.1 SGMSET -- Examination Payment Set

Opened read-only (IF, keyed). Per grade: SETLL/READE by the two-field program key (exam
type 32 + grade number). Fields used: type (SGPTYP), status (SGPSTS), option (SGPOPT),
bundle grade number (SGPONM). File definition not staged: full layout Unable to determine
from source code.

### 12.2 SGMGRDL1 -- Examination Grade Master (logical)

Opened read-only (IF, keyed; record format RSGMGRD renamed XGMGRDL1). Chained on the
start grade code (description display) and SETLL + sequential READ (end-of-file indicator
66) as the listing's row source. Fields used: grade code (SXMGNM), grade description
(SXMGDS), grade number (SXMGNU). File definition not staged.

### 12.3 SGMGRD -- Examination Grade Master

Opened read-only (IF, keyed). Chained by grade number (the payment set's SGPONM) to
resolve the bundle description/name (best effort). File definition not staged.

### 12.4 MENUCTL -- System Control

Single control record (chain on key 1) for the header (CTLCTR) and footer (CTLSCR).
Staged at `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PAYMENT_SET {
        numeric ExamTypeKey
        numeric GradeNumberKey
        string PaymentType
        string PaymentStatus
        string PaymentOption
        numeric BundleGradeNumber FK
    }
    EXAM_GRADE_MASTER {
        string GradeCode PK
        string GradeDescription
        numeric GradeNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_PAYMENT_SET }o--|| EXAM_GRADE_MASTER : "configured for grade"
    EXAM_PAYMENT_SET }o--|| EXAM_GRADE_MASTER : "links bundle grade"
    SYSTEM_CONTROL ||--o{ EXAM_PAYMENT_SET : "screen header for"
```

---

## 13. Data Flow

```
Caller (menu via SXM686CL, or direct program call)
  |  3 parameters: exam grade number, bundle grade number, mode flag ('I' menu / 'M' selection)
  v
SXM686 mode resolution
  |-- flag 'M' -> indicator 61 ON (Sel active); else OFF
  v
Initialisation
  |-- read: MENUCTL (header/footer)
  |-- call: DATE10 (screen date DDMMYYYY), DAT507 (convert; result unused)
  v
NEWOPT
  |-- read: SGMGRDL1 chain on start code -> WXMGDS description (best effort)
  |-- SETLL SGMGRDL1 at start code; clear subfile
  v
LDSFLE (single pass to end of file)
  |-- read: SGMGRDL1 forward
  |-- per grade: SETLL/READE SGMSET by (32, grade number)
  |    |-- INTDAT resets working fields
  |    |-- copy SGPTYP/SGPSTS/SGPOPT/SGPONM
  |    |-- read: SGMGRD chain on bundle number -> XGPODS/XGPOSM (best effort)
  |    |-- write SCRN2 row (Sel cleared)
  v
User action
  |-- Cmd01 -> end, nothing selected
  |-- change -> NEWOPT reload
  |-- Roll-Up -> LDSFLE continues
  |-- Enter -> scan rows 1..SAVRRN: first Sel='X' with flag 'M' -> WGPNUM/XGPNUM,
  |            WGPONM/XGPONM, end; other values cleared (UPDAT)
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SXM686FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,3 | 'SXM686' | Text | Program id |
| 1,20 | Centred system name (System Control) | Output | System branding |
| 1,65 | 'Date:' + screen date (yellow, '  /  /    ' separators) | Output (DATE10) | Screen date |
| 2,20 | Title 'Search For Exam Payment Set Rec' | Text | Screen purpose |
| 2,65 | 'Time:' + current time | Output | Current time |
| 4,2 | 'Start From Exam Grade :' label | Text | Start-grade prompt |
| 4,26 | Start grade code (WXMGNM) | Input, 8 chars, turquoise underlined | Positioning point for the listing |
| 4,35 | Resolved description (WXMGDS) | Output, 40 chars, green | From the grade master (blank when not found) |
| 6,2 | Group header "< Exam / Bundle Exam / Applicant" | Text | Column groups |
| 7,2 | 'X' Sel header (only under indicator 61) | Text | Selection column title |
| 7,4 | Column headers: Grade / Description / Grade / Description / Type / O/M / Sts | Text | Column titles |

### 14.2 SCRN2 -- Subfile Detail Row

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 8,2 | Sel | Input, 1 char; turquoise/underline when indicator 61, protected blue otherwise | Selection mark |
| 8,4 | Exam Grade code (XGPSNM) | Output, 8 chars, green | From the grade row |
| 8,13 | Exam Grade description (XGPDSC) | Output, 28 chars, pink | From the grade row |
| 8,42 | Bundle Grade code (XGPOSM) | Output, 8 chars, green | SGMGRD resolution of SGPONM |
| 8,51 | Bundle description (XGPODS) | Output, 18 chars, yellow | SGMGRD resolution of SGPONM |
| 8,71 | Type (XGPTYP) | Output, 1 char, pink | SGPTYP |
| 8,75 | Option O/M (XGPOPT) | Output, 1 char | SGPOPT |
| 8,80 | Status (XGPSTS) | Output, 1 char, red | SGPSTS |
| (hidden) | XGPNUM, XGPONM | Hidden | The numeric grade numbers returned on selection |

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
| SXM686CL | Menu | Controller (flag 'I' + launch; no auth) | This module |
| SXM686 | SXM686CL / calling screens | Main search/browse program | This module |
| DATE10 | SXM686 | Screen date (DDMMYYYY) | Available (CTLSRC) |
| DAT507 | SXM686 | Date format conversion (result unused) | Available (CTLSRC) |

No other programs are called; no search popups or writers.

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SXM686FM | SCRN1 (control), SCRN2 (subfile row), SCRN3 (overlay) | Start grade, payment set listing, footer/help labels |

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
| Entry gate | NONE in this module. SXM686CL performs no security check; it passes flag 'I' and calls SXM686 directly. |
| Access level | Not applicable inside the module; relies on the calling menu and IBM i object authority |
| Write authority | None -- the module only reads |
| Selection control | The Sel column is protected unless the caller passes flag 'M' (selection mode) |
| Data exposure | The full type-32 payment set table is browsable from the positioning point with no per-user filtering |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SXM686CL, no auth]
    CALLER[Calling exam screens, selection mode] --> MAIN[SXM686 main program]
    CLP --> MAIN
    MAIN --> DATE10[DATE10 screen date]
    MAIN --> DAT507[DAT507 date conversion, result unused]
    MAIN -->|read| SGMGRDL1[(SGMGRDL1 grade master logical)]
    MAIN -->|read| SGMSET[(SGMSET payment sets)]
    MAIN -->|read| SGMGRD[(SGMGRD grade master)]
    MAIN -->|read| MENUCTL[(MENUCTL system control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu / calling screens | 0 |
| 1 | SXM686CL -> SXM686 (or SXM686 directly) | 1 |
| 2 | DATE10, DAT507 | 2 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SXM686FM screen file] --> RPG[SXM686]
    CLP[SXM686CL] --> RPG
    RPG --> SGMSET[SGMSET not staged]
    RPG --> SGMGRDL1[SGMGRDL1 not staged]
    RPG --> SGMGRD[SGMGRD not staged]
    RPG --> MENUCTL[MENUCTL]
    RPG --> UTILS[DATE10, DAT507]
```

Dependencies not available in staging: SGMSET, SGMGRDL1, and SGMGRD file definitions
(marked Not found).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III; files and
  programs referenced by simple name without library qualification.
- **Screen processing:** classic work-station display file with EXFMT-driven main loop,
  command-key routing, and change detection; subfile SFLSIZ 15 / SFLPAG 14.
- **Data access:** two-level read (grade master positioned sequential; payment sets keyed
  per grade) plus one best-effort chain per row and one reference chain. No write
  operations.
- **Controller pattern:** a minimal pass-through CLP; all behaviour lives in the RPG.
- **Parameter contract:** two numeric output parameters (grade pair) plus the mode flag;
  the flag doubles as the Sel-column protection switch.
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

- Low-moderate: one screen, three subroutines (NEWOPT, LDSFLE, INTDAT), a two-level read,
  and a selection scan. The staged RPG is 193 lines.
- Control flow is tag/goto based (START, SCR1, END, READER-style loops), typical of OPM
  RPG III.

### 23.2 Notable Patterns

- Mode flag as mode switch: 'M' turns on the allow-selection indicator (61), which both
  protects the Sel column on screen and gates the selection scan in code.
- Fixed exam type: the program-side key list hard-codes XGPTXN = 32 (Z-ADD 32), matching
  the header note "Only select exam type=32".
- Two-level positioned read: grade master (SETLL + READ) driving payment sets (SETLL +
  READE per grade).
- Best-effort bundle resolution: the SGMGRD chain result indicator is not branched on.
- INTDAT reset subroutine clears the per-row working fields before each payment set read
  to prevent stale values leaking between rows.
- Record-format rename: the SGMGRDL1 logical's record format RSGMGRD is renamed XGMGRDL1
  in the F-spec (plumbing detail; the layout is the grade master layout).

### 23.3 Missing Documentation

- SGMSET, SGMGRDL1, and SGMGRD file definitions not staged; key definitions, full
  layouts, and the meanings of SGPTYP/SGPOPT/SGPSTS and exam type 32 cannot be confirmed.
- Calling screens that invoke SXM686 in selection mode are out of scope; their handling
  of the returned grade pair cannot be documented.

### 23.4 Commented-out / Removed Code

- **No functional code is commented out in the staged source.** All handlers (Cmd01,
  change reload, roll-up, selection scan, load loops) are fully active.
- **Unused conversion:** YYMMDD (the DAT507 DMY -> YMD conversion of the screen date,
  lines 49-53) is never used after assignment -- the screen displays SCDATE (DDMMYYYY)
  directly.
- **Numeric parameters not blanked at startup:** unlike sibling search programs, WGPNUM/
  WGPONM are not cleared at entry; on the menu path they simply retain their (numeric)
  initial values at exit.
- **X marks in enquiry mode:** the scan's clear branch only handles Sel values other than
  'X'; a programmatically-present 'X' in enquiry mode would neither be returned nor
  cleared (users cannot key it -- the column is protected). Cosmetic.
- **No page cap:** LDSFLE has no page-size loop at all (no DO SCRNSZ construct exists in
  this program), so the load always runs to end of file.
- **Sequence-area residue:** several lines carry stray characters in the leading
  sequence-number area (columns 1-5, e.g. lines 1, 7, 15-16, 19, 24, 34, 134, 178, 183).
  In OPM fixed-format RPG the sequence area is ignored; a line is a comment only when
  column 7 holds a star or dash. These markers have no effect on behaviour.
- **Unused END label in SXM686CL.CLP:** the controller declares `END: ENDPGM` but no GOTO
  targets the label in the staged source.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SGMSET | Read (IF, SETLL/READE) | Not found | Central entity; definition not staged |
| SGMGRDL1 | Read (IF, chain + SETLL/READ) | Not found | Grade master logical; definition not staged |
| SGMGRD | Read (IF, chain) | Not found | Grade master; definition not staged |
| MENUCTL | Read (IF) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM686CL | Controller | This module |
| SXM686 | Main program | This module |
| DATE10 | Screen date | Available (CTLSRC) |
| DAT507 | Date conversion (result unused) | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM686FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SXM686) | -- |

### A.5 Summary

4 database files (1 available: MENUCTL; 3 not found: SGMSET, SGMGRDL1, SGMGRD). 4
programs in the call map (all available -- 2 are this module, 2 are CTLSRC utilities).
1 display file (staged). No printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM686CL.CLP | 12 | 01_SOURCE_FILE\SXM686_Exam_Payment_Set_Enquiry\SXM686CL.CLP |
| SXM686.RPG | 193 | 01_SOURCE_FILE\SXM686_Exam_Payment_Set_Enquiry\SXM686.RPG |
| SXM686FM.DSPF | 92 | 01_SOURCE_FILE\SXM686_Exam_Payment_Set_Enquiry\SXM686FM.DSPF |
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

### D.1 SXM686CL (1 called program)

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM686 | Main program (parms: grade number, bundle grade number, flag 'I') | This module |

### D.2 SXM686 (2 called programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DATE10 | Screen date (DDMMYYYY) | 44 | Available (CTLSRC) |
| DAT507 | Date conversion (result unused) | 49 | Available (CTLSRC) |

### D.3 Summary Statistics

- Total CALL sites in SXM686: 2 (DATE10, DAT507); 2 distinct programs.
- Total database files opened by SXM686: 4 (all read-only).
- Total subroutines: 3 (NEWOPT, LDSFLE, INTDAT).
- Error messages: none defined.

---

*End of SXM686 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: SXM686CL.CLP, SXM686.RPG, SXM686FM.DSPF plus staged reference layout MENUCTL.pf*
*Document standard: Business View v2 | December 2026*
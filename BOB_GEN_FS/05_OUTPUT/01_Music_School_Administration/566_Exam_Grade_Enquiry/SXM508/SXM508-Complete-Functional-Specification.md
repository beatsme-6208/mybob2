# SXM508 -- Exam Grade Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Doc |
|---|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 9A / 12.4 |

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

The Exam Grade Enquiry module (S566) lets exam and school administration users search and
browse the Examination Grade Master. It is a classic OPM green-screen search popup: the
user enters an optional starting grade code, the system lists grade rows (code,
description, type, number, exam number, exam name, updated by, updated date) in pages of
up to 14 rows, and -- when opened by a calling program in selection mode -- the user can
mark one row 'X' to return its grade code to the caller.

The CL controller (SXM508CL) performs no authentication; it passes the browse-only
sentinel '88888888' and calls SXM508. Access control relies on the calling menu and IBM i
object authority.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| SXM508CL.CLP | CL source (controller) | 9 | 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508CL.CLP |
| SXM508.RPG | OPM RPG (main program) | 150 | 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508.RPG |
| SXM508FM.DSPF | Display file DDS | 92 | 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508FM.DSPF |

### 1.2 Scope

In scope: the search/browse behaviour, the two operating modes (browse-only via the CL
controller; selection via direct CALL), paging, selection return, and the reference reads
(MENUCTL, SGMEXM, SGMGRDL1, via DATE10/DAT507). Out of scope: the maintenance programs
that write the grade master; the calling programs that use the selection return value
(their behaviour is not staged).

---

## 2. Program Overview

### 2.1 SXM508CL (CL controller)

Declares an 8-character grade variable defaulting to the sentinel '88888888' and calls
PGM(SXM508) with it. No RTVUSRPRF, no SGM580 or GETUSR call, no parameter prompting.
Created 24 Feb 2011 (header comment block in the RPG history: 160317 TAYLH "Add CLP for
enquiry only").

### 2.2 SXM508 (OPM RPG main program)

Header comment: "EXAMINATION GRADE MASTER SEARCH PROGRAM". Created by Tee Chong Hong,
16/01/2001. Modified 16/03/17 by TAYLH (added the CLP; sentinel/start-code branch on the
entry parameter).

- File control: SXM508FM (display, with KINFDS/INFDS and a keyboard-input subfile view),
  MENUCTL (UC), SGMGRDL1 (keyed logical), SGMEXM (keyed).
- Entry: PLIST with one 8-character parameter (input start code / output selected code).
- Main loop: START tag -- display footer overlay (SCRN3), EXFMT SCRN1, branch on
  Cmd01 (end), field-change (reload), Roll-Up (next page), then selection scan.
- Subroutines: NEWOPT (position and first page load), LDSFLE (load one page of the
  subfile).

### 2.3 SXM508FM (display file)

Three record formats: SCRN1 (subfile control: SFLSIZ(15)/SFLPAG(14), CF01, ROLLUP(03),
CHANGE(02), SFLDSP/SFLDSPCTL/SFLCLR on indicators 50/51, "Start at Exam Grade Code"
input, Date/Time header), SCRN2 (subfile detail rows with Sel checkbox and all display
columns), SCRN3 (overlay: 'Cmd 01 = End', 'Select with an X' shown only when selection
is allowed, 'Roll Keys to Page'). MSGLOC(24).

---

## 3. Functional Specification

### 3.1 Startup (entry parameter handling)

1. The entry parameter (8 chars) is examined:
   - If it equals the sentinel '88888888': the internal starting code is cleared (the
     listing starts at the beginning of the grade master) and the allow-selection flag is
     left off.
   - Otherwise: the parameter value becomes the starting grade code and the
     allow-selection flag is turned on.
2. The parameter is then cleared, so it carries no value back unless a selection is made.
3. The page size constant is initialised to 14.
4. The system header (MENUCTL centred name and footer title) is read and the file closed.
5. The current date with century is obtained from DATE10 and shown in the Date header.
6. The first page of grade rows is loaded and the listing screen is displayed.

### 3.2 Browsing and paging

- The grade listing is read sequentially from the positioning point (SETLL at the
  starting code, or the start of the file). Each loaded row is written to the subfile;
  loading stops at end of file (no wrap-around).
- Roll-Up loads the next page; there is no Roll-Down handler (forward paging only).
- Any field change (including the starting code) followed by Enter re-positions the file
  at the current starting code, clears and reloads the subfile, and redisplays.

### 3.3 Row content

Each row displays: grade code, grade description, grade type, grade number, exam number,
exam name (best-effort chain to the Exam Master by exam number -- blank when the exam
record is missing, no error), updated-by user id, and the update date converted to
day/month/year by DAT507.

### 3.4 Selection and exit

- With the allow-selection flag on, the user may mark a row 'X' in the Sel column. On
  Enter, the loaded rows are scanned top-down; the first 'X' row's grade code is placed
  in the entry parameter and the program returns.
- Without the flag, the 'X' mark has no effect and the Sel column is protected.
- Cmd01 (End) returns immediately; the parameter is empty (nothing selected).

---

## 4. Logical Application Structure

| Layer | Component | Role |
|---|---|---|
| Entry | SXM508CL | Menu entry; passes the browse-only sentinel; no auth |
| Presentation | SXM508FM (SCRN1/SCRN2/SCRN3) | Search screen: control fields, subfile, footer overlay |
| Control | SXM508 main loop (START tag) | Waits for user actions and dispatches: end / reload / page / selection |
| Processing | NEWOPT | Positions the grade file and loads the first page |
| Processing | LDSFLE | Loads one page of grade rows, resolves exam name, formats dates |
| Data | SGMGRDL1, SGMEXM, MENUCTL | Grade master, exam master, system control text |
| Utilities | DATE10, DAT507 | Current date with century; YMD to DMY conversion |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SXM508CL, which calls SXM508 with the sentinel '88888888'. A direct
   calling program may call SXM508 with a real 8-character grade code (selection mode).
2. SXM508 tests the parameter: sentinel -> start at the beginning, selection off; real
   code -> position at that code, selection on. The parameter is cleared.
3. The system header is read, the current date fetched, and the first page of grade rows
   loaded (grade rows from the positioning point; exam name resolved; update date
   converted; up to 14 rows; stop at end of file).
4. The screen waits. Cmd01 ends the program. A field change reloads from the new
   starting code. Roll-Up loads the next page.
5. On Enter with rows loaded, the rows are scanned: if the selection flag is on and a
   row is marked 'X', the first marked row's grade code is returned in the parameter and
   the program ends. Otherwise the screen redisplays.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Caller: menu via SXM508CL or direct program call] --> B{Parameter value}
    B -- sentinel 88888888 --> C[Browse mode: start at beginning of grade master, allow-selection flag off]
    B -- real grade code --> D[Selection mode: position listing at that code, allow-selection flag on]
    C --> E[Load subfile: grade rows from start point, up to 14 per page, stop at end of file]
    D --> E
    E --> F[Grade listing screen opens]
    F --> G{User action}
    G -- Cmd01 End --> H[Program ends, nothing returned]
    G -- Edit start code or any field, Enter --> I[Reload listing from new starting code] --> F
    G -- Roll-Up --> J[Load next page of grade rows] --> F
    G -- Enter, no changes --> K{Selection flag on and any row marked X}
    K -- no --> F
    K -- yes --> L[Return first X row grade code via parameter, end]
```

---

## 6. Decision Logic

| # | Decision | Condition | True Action | False Action | Source |
|---|---|---|---|---|---|
| D-01 | Entry parameter is the sentinel | Parameter equals '88888888' | Clear internal start code; leave selection off | Internal start code = parameter; selection on | SXM508.RPG lines 28-33 |
| D-02 | Cmd01 pressed | KA indicator on | GOTO END (return) | Continue processing | SXM508.RPG line 52 |
| D-03 | Field change on screen | Indicator 02 on | EXSR NEWOPT; GOTO START | Continue | SXM508.RPG lines 59-62 |
| D-04 | Roll-Up key | Indicator 03 on | EXSR LDSFLE; GOTO START | Continue | SXM508.RPG lines 67-70 |
| D-05 | Subfile has detail rows | Indicator 51 off | Scan rows for selection | GOTO START (no detail records) | SXM508.RPG line 75 |
| D-06 | Row marked X and selection allowed | SEL = 'X' AND indicator 61 on | Return row grade code in parameter; GOTO END | Continue scanning | SXM508.RPG lines 84-88 |
| D-07 | Grade file record found (page load) | Indicator 55 off | Build row, resolve exam name, write subfile | Stop loading (end of file) | SXM508.RPG lines 125-144 |

---

## 7. State Transitions

The module has no persisted state; it is a stateless lookup screen. In-memory states:

| State | Entered By | Left By |
|---|---|---|
| Parameter test / initialisation | Program start | First screen display |
| Listing displayed (page loaded) | NEWOPT or LDSFLE complete | User action (end / change / page / selection) |
| Reloading | Field change (02) or Roll-Up (03) | Next display cycle |
| Returning to caller | Cmd01 (empty parameter) or selection (grade code in parameter) | -- |

---

## 8. Business Rules

(Full content from SXM508-Business-Rules-Wiki.md section 4.)

### BR-001: The Module's Controller Performs No Authentication Check

**Rule:** SXM508CL contains no security call. It declares the grade parameter with the
default sentinel value '88888888' and calls SXM508 directly. No user check, access level
check, or menu-authority check runs inside this module.

**Business Impact:** Protection of the grade master data depends entirely on the calling
menu's own controls and on IBM i object authority to the programs and files.

Source: SXM508CL.CLP lines 1-9 (DCL &GRDE VALUE('88888888'); CALL PGM(SXM508) PARM(&GRDE); no other statements).

### BR-002: The Single Parameter Works in Both Directions and Controls Selection

**Rule:** The single 8-character parameter is both input and output:

- If it equals the sentinel '88888888': the internal starting code is cleared, the
  listing runs from the beginning of the grade master, and the "allow selection" flag is
  left OFF -- the Sel column is protected and the 'X' help text is hidden.
- If it holds any other value: that value becomes the starting grade code (the listing is
  positioned at it) and the "allow selection" flag is turned ON -- the Sel column becomes
  active and the 'X' help text appears.

In both cases the parameter itself is cleared immediately after the test, so it only ever
carries a value back to the caller at the end of the call.

Source: SXM508.RPG lines 24-34 (PLIST INCDEX; IFEQ '88888888' -> INCDE blank + SETON 61 "Alw sel"; ELSE INCDE = INCDEX; then INCDEX blanked).

### BR-003: Menu Access Is Browse-Only

**Rule:** Because the menu controller always passes the sentinel, users who open this
module from the menu can browse the grade master but cannot select a row; the Sel column
is protected and no grade code is ever returned.

Source: SXM508CL.CLP line 4 (VALUE('88888888')) combined with SXM508.RPG lines 28-33 and DSPF indicators 61/N61 on the Sel column and the 'Select with an X' label.

### BR-004: The Listing Reads Grade Master Rows Sequentially, Stopping at End of File

**Rule:** The subfile is loaded by reading the Examination Grade Master sequentially from
the positioning point (the starting code, or the beginning of the file). A page load
iterates the 14-row page constant and stops when the end-of-file indicator is set --
there is no wrap-around to the beginning of the file.

Source: SXM508.RPG line 35 (SCRNSZ = 14), lines 104-114 (NEWOPT: SETLL at the starting code, subfile reset, first load), lines 118-149 (LDSFLE: read loop bounded by the page constant, end-of-file indicator stops the load).

### BR-005: Each Listed Row Shows Grade Details with Best-Effort Exam Name

**Rule:** Each row shows: the grade code, the grade description, the grade type, the
grade number, the exam number, the exam name (looked up from the Exam Master by the
grade's exam number -- if the exam record is missing the name field is simply left blank,
no error), the user who last updated the record, and the update date (converted from
year-month-day to day/month/year by the shared date utility DAT507).

Source: SXM508.RPG lines 123-142 (NAME from SXMGDS; DAT507 call on SXGUDT to UPDDTE; CHAIN SGMEXM by SXMNUM with no error branching; WRITESCRN2) and DSPF field positions.

### BR-006: Changing a Field Reloads the Listing from the New Starting Point

**Rule:** The screen detects field changes (change indicator). After a change and Enter,
the listing is re-positioned at the current starting code and reloaded from there. The
starting code can itself be edited on the screen ("Start at Exam Grade Code").

Source: SXM508.RPG lines 59-62 (indicator 02 -> EXSR NEWOPT, GOTO START) and DSPF SCRN1 (CHANGE(02)).

### BR-007: Roll-Up Pages Forward Only

**Rule:** The Roll-Up key loads the next page of grade rows. Only the Roll-Up key is
declared on the screen -- there is no roll-down (backward) handler, so the user cannot
page backward without editing the starting code and reloading.

Source: SXM508.RPG lines 67-70 (indicator 03 -> EXSR LDSFLE, GOTO START) and DSPF SCRN1 (ROLLUP(03) only; no ROLLDOWN keyword).

### BR-008: Selection Returns the First X-Marked Grade Code and Ends

**Rule:** Scanning the loaded rows for a 'X' mark returns the FIRST marked row's grade
code through the parameter and ends the program. The scan is gated by the
allow-selection flag set during the startup sentinel test, so a 'X' mark only takes
effect when that flag is on. If no row is marked (or the flag is off), the program simply
returns to the screen.

Source: SXM508.RPG lines 80-95 (READC scan; SEL IFEQ 'X' AND *IN61 -> MOVEL SXMGNM INCDEX, GOTO END; no selection -> GOTO START).

### BR-009: Cmd01 Exits Without Returning Anything

**Rule:** Pressing Cmd01 (End) ends the program immediately. Because the parameter was
cleared at startup, nothing is returned to the caller -- the caller sees an empty value.

Source: SXM508.RPG line 52 (KA -> GOTO END) and line 34 (parameter blanked at startup).

### BR-010: No Validation, No Filtering, No Authority Check on the Data

**Rule:** The module applies no status filter, no range limit, and no per-school or
per-user authority check to the grade rows it lists, and it defines no error messages.
Every grade record from the positioning point to the end of file is a candidate row.

Source: SXM508.RPG subroutine LDSFLE lines 118-149 (unconditional read/write loop); absence of any ERR array or validation block in the program.

---

## 9. User Stories

(Full content from SXM508-User-Stories.md.)

### US-001 | Reach the Grade Enquiry Through the Menu

**As a** school administration user,
**I want to** open the Examination Grade Enquiry from the menu,
**so that** I can look up examination grade definitions.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller (SXM508CL) calls SXM508
  directly with the browse-only sentinel value '88888888' -- no user check, access level
  check, or menu-authority check runs inside this module.
- Given the module opens, then the grade listing appears in browse-only mode: the Sel
  column is protected and the 'Select with an X' help text is hidden.
- Given business owners assess protection: access to the grade master data depends on the
  calling menu's controls and IBM i object authority only. This is a documented risk
  (BR-001).

**Business Rules Covered:** BR-001, BR-002, BR-003

### US-002 | Browse the Examination Grade Master

**As a** exam administration user,
**I want to** list the examination grade records with their descriptions, types, numbers,
and exam links,
**so that** I can review the grade definitions used by the exam system.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens in browse-only mode, then the listing starts at the beginning of
  the grade master and shows up to 14 rows per page load.
- Given each row, then it shows: the grade code, the grade description, the grade type,
  the grade number, the exam number, the exam name, the user who last updated the record,
  and the update date in day/month/year format.
- Given a grade record references an exam that no longer exists in the exam master, then
  the exam name is left blank and no error is shown.
- Given the end of the file is reached, then loading stops -- the list does not wrap
  around to the beginning.

**Business Rules Covered:** BR-004, BR-005, BR-010

### US-003 | Start the Listing From a Specific Grade Code

**As a** exam administration user,
**I want to** start the listing at a known grade code instead of scrolling from the
beginning,
**so that** I reach the grade I am interested in quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a grade code into the "Start at Exam Grade Code" field and press Enter,
  then the listing re-positions at that code and reloads from there (change detection).
- Given I press Enter without changing anything, then no reload occurs and the current
  page stays.
- Given the starting code does not exist, then the listing positions at the next existing
  code at or after it (standard positioned-read behaviour); no error message is raised
  (the module has no validation).

**Business Rules Covered:** BR-006, BR-010

### US-004 | Page Through the Grade Listing

**As a** exam administration user,
**I want to** page forward through the grade listing,
**so that** I can review more rows than fit on one screen.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press the Roll-Up key, then the next page of grade rows is loaded and the
  screen redisplayed.
- Given the end of the file is reached, then further page loads add nothing (no
  wrap-around).
- Given I want to go back to an earlier page, then there is no roll-down key: I must
  reload from a starting code (documented limitation, BR-007).

**Business Rules Covered:** BR-004, BR-007

### US-005 | Select a Grade Code for a Calling Program

**As a** exam administration user working inside another exam program,
**I want to** pick a grade code from this search screen,
**so that** the calling program receives my choice.

**Priority:** P1 -- Should Have | **Confidence:** High (for this module); the calling
programs are out of scope

#### Acceptance Criteria

- Given a calling program opens this module with a real 8-character grade code (not the
  sentinel), then the listing is positioned at that code and the Sel column becomes
  active with the 'Select with an X' help text visible.
- Given I key 'X' in the Sel column of a row and press Enter, then the first marked
  row's grade code is returned to the caller through the parameter and the module ends.
- Given I mark more than one row, then only the first (top-most) marked row's grade code
  is returned.
- Given I press Enter with no 'X' marks, then the module simply redisplays the list.
- Given the module was opened from the menu (sentinel), then the Sel column is protected
  and no selection is possible.

**Business Rules Covered:** BR-002, BR-008

### US-006 | Exit the Enquiry

**As a** exam administration user,
**I want to** close the enquiry at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 (End) at any time, then the module closes and nothing is returned
  to any caller (the return parameter was cleared at startup).
- Given I press Cmd01 in selection mode, then the calling program receives no grade code
  and must treat the call as cancelled: behaviour inside the calling program is out of
  scope -- Unable to determine from source code.

**Business Rules Covered:** BR-009

---

## 9A. Embedded ERD (Business View)

(Full content from SXM508-ERD.md.)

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

### 9A.3 Examination Grade Master (SGMGRDL1)

**Purpose:** One record per examination grade. Read-only in this module; listed
sequentially (SETLL at the starting code, then forward READ) and written to the subfile.
The module returns the selected row's grade code to the caller.

> **Gap:** the SGMGRDL1 file source is not staged. The fields below are those provable
> from SXM508.RPG usage and the display file only. Full record layout: Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | SXMGNM | Character 8 | PK (inferred) | The starting point (SETLL key); returned to the caller when a row is selected |
| Grade Description | SXMGDS | Character 26 | -- | Displayed in the Description column |
| Grade Type | SXMTYP | Character 1 | -- | Displayed in the Typ column |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Displayed in the Number column |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Links the grade to the Exam Master |
| Updated By | SXGUID | Numeric 5,0 (inferred) | -- | User id shown in the "Updated By" column |
| Update Date | SXGUDT | Numeric 8,0 | -- | YYYYMMDD; converted to DD/MM/YYYY for display via DAT507 |

### 9A.4 Exam Master (SGMEXM)

**Purpose:** Register of exams. Read-only. Chained by exam number (best effort -- the
result indicator is not branched on) to resolve the exam name shown on each grade row.

> **Gap:** the SGMEXM file source is not staged. Fields below are provable from usage.
> Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric 6,0 | PK (inferred) | Chain key |
| Exam Name | SXMSNM | Character 8 | -- | Displayed in the Name column; blank when the exam record is missing |

### 9A.5 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the
screen. Accessed as a single control record (chain on key 1). Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name (not used directly) |
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN3 row 23 |

### 9A.6 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Grade Master | Exam Master | SGMGRDL1 -> SGMEXM | Many-to-one, read-only, best effort | Confirmed | Each grade row carries an exam number; the module chains the Exam Master to show the exam name. A missing exam record leaves the name blank -- no error. |
| R-002 | Examination Grade Master | System Control | SGMGRDL1 -> MENUCTL | n/a (screen header) | Confirmed | The screen displays the centred system name and footer from System Control. Read once at program startup. No writes. |

### 9A.7 Key Design Notes

| Note | Detail |
|---|---|
| Dual-direction parameter | The single 8-character parameter is the starting code on input and the selected grade code on output; the sentinel '88888888' means "no starting code, no selection". |
| Positioned sequential read | SETLL at the starting grade code, then forward READ -- efficient lookup, but the module can list every record from the start point to end of file. |
| Page load | The LDSFLE load loop is bounded by the 14-row page constant (SCRNSZ) and stops at end of file via the end-of-file indicator. |
| Forward paging only | Only the Roll-Up key is declared; there is no roll-down handler. |
| Best-effort name resolution | The exam-name chain has no error branching; missing references leave the field blank. |
| Dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DD/MM/YYYY for display. |

---

## 10. Validation Rules

This module performs no field validation and raises no error messages.

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| -- | -- | (none) | The module has no validation rules; the grade master is read as-is. | -- |

The only conditional behaviour is the allow-selection gating driven by the entry
parameter (BR-002/BR-008).

---

## 11. Business Objects

| Business Object | Physical Representation | Used As |
|---|---|---|
| Examination grade (row) | SGMGRDL1 record + resolved exam name | Listed; selectable (selection mode) |
| Starting grade code | Entry parameter (8 chars) | Positions the listing; sentinel '88888888' = browse from start |
| Selected grade code | Entry parameter (output) | Returned to caller on 'X' selection |
| System header text | MENUCTL control record | Screen header and footer |
| Current date | DATE10 result | Date header display |

---

## 12. Database Analysis

### 12.1 SGMGRDL1 -- Examination Grade Master

Keyed logical file (definition not staged). Read with SETLL at the starting grade code,
then forward READ for page loads. The fields provable from this module are listed in
9A.3. Full layout: Unable to determine from source code.

### 12.2 SGMEXM -- Exam Master

Keyed file (definition not staged). Read with CHAIN by exam number to resolve the exam
name on each grade row (best effort). Fields provable from this module are listed in
9A.4.

### 12.3 MENUCTL -- System Control

Single-record control file (staged in 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf). CHAINed
once at startup for the centred system name and screen footer title.

### 12.4 ERD Diagram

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

1. Caller -> SXM508: 8-character entry parameter (start code or sentinel).
2. MENUCTL -> screen: centred system name (header), screen title (footer).
3. DATE10 -> screen: current date with century (Date header).
4. SGMGRDL1 -> subfile: grade rows from the positioning point (up to 14 per page load).
5. SGMEXM -> subfile: exam name per grade row (best effort, blank when missing).
6. DAT507 -> subfile: update date converted YMD to DMY per row.
7. Subfile -> caller: on selection, the first 'X' row's grade code in the entry
   parameter.

---

## 14. User Interface Analysis

### 14.1 SCRN1 (subfile control)

- Row 1: centred system name; 'Date:' label and current date (top right).
- Row 2: '    Search Examination Grade Master     ' (RI); 'Time:' and the time of day.
- Row 4: 'Start at Exam Grade Code.:' -- the 8-character starting code input (underline,
  change-detects).
- Row 6-7: column headers 'Code / Description / Typ / Number / Exam Num / Name /
  Updated By / Updated Date' with group labels 'Grade', 'Exam', '<---Updated--->'; the
  Sel column header 'X' shows only when selection is allowed.
- Subfile: SFLSIZ(15), SFLPAG(14); SFLDSP/SFLDSPCTL/SFLCLR on indicators 50/51.
- Keys: CF01 (Cmd01 = End), ROLLUP(03) on indicator 55 off, CHANGE(02).

### 14.2 SCRN2 (subfile detail row)

Fields per row (left to right): Sel (1 char, checkbox, protected or underline per the
allow-selection indicator), Grade Code (8), Description (26, pink), Typ (1), Grade
Number (6,0), Exam Number (6,0), Name (8, red), Updated By (5,0, pink), Updated Date
(8,0, day/month/year words).

### 14.3 SCRN3 (overlay)

- Row 23: screen footer title (MENUCTL).
- Row 24: 'Cmd 01 = End'; 'Select with an X' (shown only when selection is allowed,
  blue); 'Roll Keys to Page'.

Messages display at line 24 (MSGLOC(24)); input defaults changed to cursor (CHGINPDFT(CS)).

---

## 15. Reports

The display file is declared with the PRINT keyword, but no printer file is attached and
no report program is called. Printing of the listing is therefore not part of this
module's behaviour: Unable to determine from source code beyond the PRINT keyword
declaration.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Called Program | Purpose | Where Staged / Availability |
|---|---|---|---|
| SXM508CL | SXM508 | Launch the search with the sentinel | This module |
| SXM508 | DATE10 | Current date with century | Available (CTLSRC) |
| SXM508 | DAT507 | YMD to DMY date conversion (per row) | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Formats | Used By |
|---|---|---|
| SXM508FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (overlay) | SXM508 |

---

## 17. Error Handling

- No ERR monitor, no error-message table, no explicit message sends in SXM508 or
  SXM508CL.
- File-open and chain errors on MENUCTL/SGMGRDL1/SGMEXM would terminate the program via
  the operating system's default handling: exact operator-visible behaviour is Unable to
  determine from source code (no coding controls it).
- The SGMEXM chain result is not branched on: a missing exam record is silently treated
  as "no exam name".

---

## 18. Security

- No CLP-level authentication: SXM508CL contains no SGM580/GETUSR call and no RTVUSRPRF.
- No in-program authority checks.
- Access is enforced by the calling menu and by IBM i object authority to SXM508CL,
  SXM508, and the data files.
- The module is read-only; no write or delete authority is exercised.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Music School Administration menu] --> CL[SXM508CL]
    CL --> RPG[SXM508]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    CP[Calling programs, not staged] -. direct CALL .-> RPG
    RPG --> F1[SGMGRDL1 read]
    RPG --> F2[SGMEXM read]
    RPG --> F3[MENUCTL read]
```

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu (not staged) | -- | SXM508CL |
| 1 | SXM508CL | Menu | SXM508 |
| 2 | SXM508 | SXM508CL / direct callers | DATE10, DAT507 |
| 3 | DATE10 / DAT507 | SXM508 | -- |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CL[SXM508CL controller] --> RPG[SXM508 main program]
    RPG --> DSP[SXM508FM display SCRN1/SCRN2/SCRN3]
    RPG --> L1[SGMGRDL1 grade master logical]
    RPG --> M1[SGMEXM exam master]
    RPG --> UC[MENUCTL system control]
    RPG --> U1[DATE10 utility]
    RPG --> U2[DAT507 utility]
```

---

## 21. Logical Architecture

Classic OPM single-partition enquiry: a CL entry stub passes a sentinel into an RPG
workstation program; the RPG program owns the display file (with keyboard-input subfile
for direct screen selection), performs positioned reads on a keyed logical file,
decorates rows with reference data (exam name via chain, dates via DAT507), and returns
a selection value through the same parameter it received. No partitions, no ILE
boundaries, no spooled output.

---

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 / 12.4 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Low. ~150 RPG lines, one main loop with GOTO-based dispatch, two short subroutines
(NEWOPT, LDSFLE). Complexity comes from indicator-driven control (02, 03, 50, 51, 55,
61, KA, 99) rather than logic depth.

### 23.2 Notable Patterns

- Sentinel-driven dual-mode parameter ('88888888' = browse; any other value = start
  position + selection allowed).
- Keyboard-input subfile (KINFDS/KSFILE) so a selected row is detected directly from the
  screen buffer rather than re-read from the file.
- Best-effort reference chain (SGMEXM) with the result indicator ignored.
- Shared header read (MENUCTL) and shared date utilities (DATE10, DAT507) -- the
  standard family pattern of this codebase.

### 23.3 Missing Documentation

- The grade master (SGMGRDL1) and exam master (SGMEXM) file definitions are not staged;
  full layouts are undocumented here.
- No menu definition staged, so the menu option number and the menu's own access
  control cannot be confirmed.
- The 16/03/17 change added the CLP and the sentinel branch (history header in the RPG);
  the earlier direct-call-only usage history is not documented in source.

### 23.4 Commented-out / removed code

- None found in SXM508.RPG, SXM508CL.CLP, or SXM508FM.DSPF (no column-7 '-' or
  commented-out operation lines).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Availability | Access |
|---|---|---|---|
| SGMGRDL1 | SCSRC | Not found (file definition not staged; program usage proves fields only) | Read (SETLL + READ) |
| SGMEXM | SCSRC | Not found (file definition not staged; program usage proves fields only) | Read (CHAIN) |
| MENUCTL | CTLSRC | Available (CTLSRC) | Read (CHAIN) |

### A.2 Programs

| Program | Availability | Role |
|---|---|---|
| SXM508CL | Available (this module, staged) | Controller |
| SXM508 | Available (this module, staged) | Main program |
| DATE10 | Available (CTLSRC) | Current date with century |
| DAT507 | Available (CTLSRC) | Date conversion |

### A.3 Display Files

| File | Availability | Formats |
|---|---|---|
| SXM508FM | Available (this module, staged) | SCRN1, SCRN2, SCRN3 |

### A.4 Printer Files

None.

### A.5 Summary

3 database files (1 staged definition, 2 usage-proven only), 2 programs of this module,
2 shared utilities, 1 display file, 0 printer files. No "Not found" program
dependencies -- all called programs are confirmed available.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM508CL.CLP | 9 | 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508CL.CLP |
| SXM508.RPG | 150 | 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508.RPG |
| SXM508FM.DSPF | 92 | 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508FM.DSPF |

Full text is in the staged source folder listed above; this document quotes only the
lines needed as rule evidence.

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| 1.0 | December 2026 | Initial functional specification generated from staged source (Business View v2 prompt) |
| 2.0 | December 2026 | Business View v2 standard: menu-name titles, business-language prose, UPPER_SNAKE business-term ERD entities, embedded full Business Rules / User Stories / ERD (sections 8/9/9A) |

---

## Appendix D: Program Call Matrix

### D.1 SXM508CL.CLP

| Call Target | Purpose | Where Staged |
|---|---|---|
| SXM508 | Launch the grade search with sentinel '88888888' | This module (staged) |

### D.2 SXM508.RPG

| Call Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Current date with century for the Date header | Available (CTLSRC) |
| DAT507 | Convert the row update date YMD to DMY | Available (CTLSRC) |

No other CALL statements exist in the staged source.

---

*End of SXM508 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source under 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\; unprovable behaviour marked "Unable to determine from source code."*

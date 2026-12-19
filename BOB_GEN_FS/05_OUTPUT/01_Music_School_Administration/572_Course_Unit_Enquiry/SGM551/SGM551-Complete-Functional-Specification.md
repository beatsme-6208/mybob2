# SGM551 -- Course Unit Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.1 and Section 9A |

---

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

---

## 1. Executive Summary

The Course Unit Enquiry module (S572) is a course unit master lookup with a designed
four-key search (unit short name, unit number, course short name, course number), a
detail screen, and a select-and-return contract for program callers. The controller
SGM551CL calls SGM551 with the sentinel unit number 999999 and a blank short name, which
puts the module in enquiry-only mode.

A critical finding: the interactive parts of the current source -- search-field entry,
search-key toggle, paging, X-select, and the I-details screen -- are commented out. The
module as staged therefore displays a single page (10 lines) of course unit records
ordered by unit short name and can only be left via Cmd 01. The disabled logic is fully
documented in this specification (Sections 3, 8, 23.4) so it can be restored or
deliberately dropped during migration.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SGM551CL.clp | 01_SOURCE_FILE\SGM551_Course_Unit_Search\ | Controller (11 lines) |
| SGM551.rpg | 01_SOURCE_FILE\SGM551_Course_Unit_Search\ | OPM RPG main program (464 lines) |
| SGM551FM.dspf | 01_SOURCE_FILE\SGM551_Course_Unit_Search\ | Workstation display file (262 lines) |
| DATE10, DAT507, TBLF04 | CTLSRC / MMSRC (shared utilities) | Date and code-table lookups (utilities available per batch rules) |

### 1.2 Scope

In scope: the controller call, the full SGM551 design (active and commented-out logic),
all file access, and the display file layouts. Out of scope: contents of the referenced
physical/logical file definitions (none staged).

---

## 2. Program Overview

### 2.1 SGM551CL (Controller, CLP)

- 11 lines total. Declares &XGUNUM (DEC 6 0, value 999999) and &XGUSNM (CHAR 8,
  uninitialised/blank).
- Single statement: CALL PGM(SGM551) PARM(&XGUNUM &XGUSNM).
- No authorisation, no message handling.

### 2.2 SGM551 (RPG)

- OPM fixed-format, written 22/06/2000 (Janice Tay). Change history: 08/08/06 add
  detail screen; 22/10/08 remove close-files during toggle; 21/01/13 rename unit/code
  fields; 18/02/14 add age from/to and lessons-per-month to the subfile.
- PLIST: input/output parameter XGUNUM (6,0) unit number; input/output parameter
  XGUSNM (8) unit short name.
- Search-key design: internal toggle counter 1-4 mapped to indicators:
  1 = unit short name, 2 = unit number, 3 = course short name, 4 = course number.
- Subroutines: NEWOPT (re-position and reload), LDSFLE (load one page), DSPDTL
  (detail screen), TOGGLE (next search key), SETSRC (set key description, blank
  inactive fields), KEYS (key-picker screen).
- Files: SGM551FM (workstation, KINFDS), SGMCCA (K), SGMCCU (K), SGMCCUL1 (K, plus a
  renamed copy of the SGMCCU record), SGMCCUL2 (K, plus a renamed copy), SGMCCT (K),
  SGMCCTJ1 (K), SCHUSR (K), MENUCTL (UC).

### 2.3 SGM551FM (Display File)

- SCRN1 (SFLCTL of SCRN2, SFLSIZ 11, SFLPAG 10, KEEP, CF01/CF04/CF05, Change 02,
  Rollup 03): header with menu title, "Now Searching on.." key description, the four
  search fields (unit short name, unit number, course short name, course number --
  only the active one is unprotected), and the subfile area.
- SCRN2 (SFL, KEEP): select flag, unit short name, unit description, course short
  name, level, type, age, plus hidden unit/course numbers and age/lessons fields.
- SCRN3 (KEEP): command line "Cmd 01 = Return", "Cmd 04 = Search Key Fields",
  "Cmd 05 = Toggle Search", "X = Select", "I = Details", "Roll Key To Page".
- SCRN4 (KEEP, BLINK): the "Display Available Searches" key-picker (SL01-SL04 +
  KEY01-KEY04) -- designed to let the user pick any of the four keys at once.
- SCRN5 (KEEP, BLINK, OVERLAY): the detail screen -- unit number, short name,
  description, course code/description, level, class type (+ text), mini/max size,
  age from/to, lessons per month, certificate type (+ text), next unit (short name +
  number + description), and the created/updated date-time-by audit blocks.

---

## 3. Functional Specification

### 3.1 Start-up (active code)

1. MENUCTL is opened, chained (error 99 not acted on), and closed; the menu title is
   shown in the header. DATE10 is called for the header date.
2. Page size is set to 10; the "selection enabled" flag is set ON only when the unit
   number parameter is not the 999999 sentinel (never true from SGM551CL).
3. If the short name parameter is not blank (program callers only), the search key is
   forced to unit short name and the value pre-filled; the passed parameters are then
   blanked/zeroed.
4. TOGGLE runs once: key counter becomes 1, indicator 41 (unit short name) is set,
   and SETSRC displays the key description and blanks the inactive search fields.
5. NEWOPT positions SGMCCUL1 on the (blank) unit short name and LDSFLE loads the first
   page.

### 3.2 Screen loop (active code)

- Display SCRN3 command line + SCRN1. Cmd 01 ends the program.
- All other designed commands are commented out (Section 23.4): 02 (new search), 03
  (roll-up), Cmd 04 (key picker), Cmd 05 (toggle), and the X/I selection scan. The
  screen therefore re-displays unchanged for every other input.

### 3.3 Designed search-key behaviour (present in source, commented out)

- 02 Change: re-run NEWOPT (re-position on the currently active key's field value).
- 03 Roll-up: LDSFLE loads the next page.
- Cmd 04 (KEYS subroutine): show SCRN4, user marks one of the four key rows with X,
  that key becomes active.
- Cmd 05 (TOGGLE): cycle the key 1->2->3->4->1; reopen the relevant file; re-display
  the key description; reload the list.
- Selection scan: for each subfile line, X (only when the selection flag is ON, i.e.
  a program caller) returns the line's unit number and short name to the caller;
  I blanks the mark and runs DSPDTL.

### 3.4 Detail screen (DSPDTL, present in source, unreachable in current behaviour)

1. Chain SGMCCU on the line's unit number; copy identity, level, type, course number.
2. Translate the class type code and certificate type code to descriptions via TBLF04
   (tables 'SGUTYP' and 'SGUCTY').
3. Convert the update and create dates (YMD to DMY) via DAT507; resolve the update and
   create user ids to names via CHAIN SCHUSR (miss blanks the name).
4. Chain SGMCCU again on the unit's next-unit number to show the following unit's
   short name, number and description (miss blanks them).
5. Chain SGMCCT on the unit's course number to show the course description and short
   name (miss blanks them).
6. Display SCRN5; only Cmd 01 returns to the list.

---

## 4. Logical Application Structure

```
Menu
  -> SGM551CL (controller, sentinel 999999)
       -> SGM551
            -> DATE10                 (screen date)
            -> MENUCTL                (menu title)
            -> SGMCCUL1 / SGMCCU / SGMCCTJ1 / SGMCCUL2   (list positioning by search key)
            -> [design, disabled:]
            -> SGMCCA                 (age/lessons, commented out)
            -> SGMCCU (chain)         (detail screen)
            -> TBLF04, DAT507         (detail translations)
            -> SCHUSR                 (detail user names)
            -> SGMCCT                 (detail course description)
            -> SGM551FM               (SCRN1/2 list, SCRN3 commands, SCRN4 key picker, SCRN5 detail)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu runs SGM551CL; SGM551 starts in enquiry-only mode (sentinel 999999).
2. Menu title (MENUCTL) and date (DATE10) are fetched.
3. The initial toggle selects search key 1 (unit short name); the list is positioned at
   the start and one page of 10 lines is loaded.
4. Screen displays. Cmd 01 ends the session. All other designed commands are disabled
   in the current source, so the screen re-displays unchanged.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Course Unit Enquiry] --> B[SGM551CL calls SGM551 with unit number 999999 and blank short name]
    B --> C[Enquiry-only mode - selection flag stays off]
    C --> D[Read menu control file, fetch screen date via DATE10]
    D --> E[Initial toggle sets search key 1 = course unit short name]
    E --> F[Position course unit file on unit short name, load first page of 10 lines]
    F --> G[Display list screen]
    G --> H{User action}
    H -->|Cmd 01| I[End - nothing returned]
    H -->|Keys 02/03/04/05 and X/I marks| J[Handlers commented out - no effect in current behaviour]
    J --> G
```

---

## 6. Decision Logic

| Decision | Condition (business terms) | Outcome |
|---|---|---|
| Caller mode | Unit number parameter = 999999 | Enquiry-only (selection flag off) -- always true from the menu |
| Caller mode | Unit number parameter is a real number | Selection enabled (design; currently unusable because the selection block is commented out) |
| Pre-fill | Short name parameter not blank | Force key 1 and pre-fill the unit short name field |
| Key active (design) | Toggle counter 1/2/3/4 | SETLL/READ on SGMCCUL1 / SGMCCU / SGMCCTJ1 / SGMCCUL2 respectively |
| Selection (design) | Line marked X and selection flag on | Return unit number + short name, end |
| Details (design) | Line marked I | Run the detail screen routine |
| Detail lookups | Chain misses (SCHUSR, next unit, course) | Blanks for the looked-up values |
| End | Cmd 01 | End, no return values |

---

## 7. State Transitions

No business state transitions occur. Session state only: the active search key
(currently fixed at key 1), the list position, and transient select flags. The module
is read-only.

---

## 8. Business Rules

### BR-001: No Controller-Level Authorisation Check

**Rule:** The controller SGM551CL declares a unit number (fixed value 999999) and a
blank 8-character short name, and calls SGM551 passing both. It contains no SGM580
School User check, no user-profile retrieval, and no access-level logic. Access control
therefore relies entirely on the calling menu and on IBM i object authority.

Source: SGM551CL.clp lines 1-11 (two DCL statements and one CALL SGM551 PARM(&XGUNUM
&XGUSNM)).

### BR-002: Enquiry-Only Mode When Called From The Menu

**Rule:** The program distinguishes its caller: if the unit number parameter is the
sentinel 999999 (what SGM551CL always passes), the "selection enabled" flag is left
OFF and the module runs as a plain enquiry. A program caller passing a real unit number
would switch the flag ON, allowing the design to return a selected unit. Through the
menu, selection is never available.

Source: SGM551.rpg lines 79-83 (if unit number parameter not 999999 set the selection
indicator); SGM551CL.clp line 3 (VALUE(999999)).

### BR-003: A Pre-Passed Unit Short Name Forces The Unit-Short-Name Search

**Rule:** If the caller passes a non-blank unit short name, the search key is forced to
"course unit short name" and the value is pre-filled into the screen field. The passed
values are blanked/zeroed afterwards.

Source: SGM551.rpg lines 86-94.

### BR-004: Four Search Keys Are Defined; Only The First Is Reached In Current Behaviour

**Rule:** The design toggles between four search keys: (1) unit short name,
(2) unit number, (3) course short name, (4) course number. The active key drives the
SETLL/READ source. The user actions that change the key (Toggle, key picker, new search
field) are commented out, so only key 1 (the default) is ever used.

Source: SGM551.rpg header lines 10-15 (key mapping), NEWOPT lines 187-190 (SETLL per
key), commented blocks at lines 114-136 (Cmd 04, Cmd 05, Change key 02 disabled).

### BR-005: The List Page Holds 10 Lines

**Rule:** Every page load writes exactly 10 records to the subfile regardless of the
active search key; the display subfile physically accommodates 11 lines with a page
size of 10. The initial menu-driven run shows up to 10 course unit lines.

Source: SGM551.rpg line 71 (page size = 10), LDSFLE lines 202-232 and 237-268;
SGM551FM.dspf lines 26-27 (SFLSIZ 11, SFLPAG 10).

### BR-006: List Lines Show Course Unit Identity; Age And Lessons Columns Are Blank In Current Behaviour

**Rule:** Each list line is written with the unit short name, description, course short
name, level, type, unit number, course number, and age/lessons values. The 18/02/14
change added the age and lessons columns and their population code, but the population
statements (description copy and the SGMCCA chain) are commented out, so those columns
are written with zeroed/blank values.

Source: SGM551.rpg LDSFLE lines 214-229 and 250-265; header lines 21-22.

### BR-007: The Course Short Name Key Lists Courses, Not Units

**Rule:** When key 3 (course short name) is active, the page loop reads the course
master logical file SGMCCTJ1 in course short name order and writes each line with the
course record's unit-view fields. Keys 1/2/4 read the course unit views.

Source: SGM551.rpg LDSFLE lines 205-233 (key 3 branch) vs 235-269 (keys 1/2/4 branch).

### BR-008: Screen Date Comes From The Shared DATE10 Utility

**Rule:** The header date is the system date with century, fetched from DATE10 at
start-up.

Source: SGM551.rpg lines 68-69; SGM551FM.dspf line 71.

### BR-009: The Menu Title Is Read From The Menu Control File

**Rule:** At start-up MENUCTL is opened, chained, and closed; the stored menu title is
displayed in the top line.

Source: SGM551.rpg lines 63-65; SGM551FM.dspf line 42.

### BR-010: A Detail Screen And Its Lookups Exist But Are Unreachable In Current Behaviour

**Rule:** The detail routine chains SGMCCU for the unit, translates class type and
certificate type codes via TBLF04, converts audit dates via DAT507, resolves the
creating/updating user names via SCHUSR, looks up the next unit record, and chains
SGMCCT for the course description. Its only entry point (the 'I' mark) is inside the
commented-out selection block, so the screen cannot be reached today.

Source: SGM551.rpg DSPDTL lines 280-369; only caller in the commented block at
lines 160-164.

---

## 9. User Stories

### US-001 | Launch the Course Unit Enquiry

**As a** Music School Administration user,
**I want to** open the Course Unit Enquiry from the menu,
**so that** I can look up course unit master records.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am at the Music School Administration menu, when I select Course Unit Enquiry,
  then the controller SGM551CL runs and calls SGM551 with unit number 999999 and a
  blank short name.
- Given SGM551 starts from the controller, then the module runs in enquiry-only mode
  (the selection flag stays off because the unit number is the 999999 sentinel).
- Given SGM551 starts, then the menu title is read from the shared menu control file
  and shown in the header, and the screen date is the system date with century from the
  DATE10 utility.
- Given the controller and program themselves: no School User (SGM580) or access-level
  check is performed; access depends on the menu and IBM i object authority only.

### US-002 | View A Page Of Course Unit Records

**As a** Music School Administration user,
**I want to** see a page of course unit records,
**so that** I can review course unit master data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the search key is set to course unit short name (the
  default after the initial toggle) and the course unit file is positioned at the
  beginning.
- Given the list is displayed, then up to 10 course unit lines are shown, each with the
  unit short name, description, course short name, level, and type.
- Given the age-from / age-to / lessons-per-month columns are displayed, then in the
  current source their population code is commented out, so they appear blank/zero.
- Given I press the Return command (Cmd 01), then the module ends and nothing is
  returned.
- Given I press the Change, Roll, Toggle, or Search-Key-Fields commands, then in the
  current source their handlers are commented out, so the screen re-displays unchanged.

### US-003 | Be Launched Pre-Focused On A Course Unit

**As a** developer of another program that needs a course unit,
**I want to** call SGM551 with a real unit number or a unit short name,
**so that** the enquiry opens pre-focused on that unit instead of the whole list.

**Priority:** P2 -- Could Have | **Confidence:** Medium

#### Acceptance Criteria

- Given a calling program passes a non-blank unit short name, when SGM551 starts, then
  the search key is forced to course unit short name and the value is pre-filled into
  the screen field before the list is loaded.
- Given a calling program passes a real (non-999999) unit number, when SGM551 starts,
  then the "selection enabled" flag is switched on, as designed.
- Given the passed values have been consumed, then the program blanks the short name
  parameter and zeroes the unit number parameter before the session loop begins.
- Note: because the selection-processing block is commented out, a program caller
  cannot actually receive a selected unit back today. Whether any live caller relies on
  the older selection behaviour is Unable to determine from source code.

---

## 9A. Embedded ERD (Business View)

> **Module:** Course Unit Enquiry (SGM551CL / SGM551)
> **Physical Files:** SGMCCU, SGMCCA, SGMCCT, SCHUSR, MENUCTL (definitions not staged);
> views SGMCCUL1, SGMCCUL2, SGMCCTJ1 (definitions not staged)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Course Unit Master | SGMCCU | Unit number (as chained in the detail routine) | The listed/selected data |
| Course Unit Short-Name View | SGMCCUL1 (logical over SGMCCU) | Unit short name (key 1) | List positioning, default key |
| Course Unit Course-Number View | SGMCCUL2 (logical over SGMCCU) | Course number (key 4) | List positioning |
| Course Unit By Course View | SGMCCTJ1 (logical) | Course short name (key 3) | List positioning |
| Course Unit Additional Information | SGMCCA | Unit number (as chained in the design) | Age from/to, lessons per month (code currently disabled) |
| Course Master | SGMCCT | Course number (as chained in the detail routine) | Course description on the detail screen |
| School User Master | SCHUSR | User id (as chained in the detail routine) | Creating/updating user names |
| Menu Control | MENUCTL | Menu control key | Menu title in the header |

### 9A.2 Entity Definitions

#### 9A.2.1 Course Unit Master (SGMCCU)

**Purpose:** Master record per course unit. Listed through the three unit views; the
detail routine chains it directly on the unit number.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Unit number | SGUNUM | Numeric (6,0) | Identity; returned to a program caller in the design |
| Unit short name | SGUSNM | Character (8) | Search key 1; list and detail |
| Unit description | SGUDSC | Character | List (design) and detail |
| Level | SGULVL | Numeric (2,0) | Unit level |
| Unit type | SGUTYP | Character (1) | Class type code; TBLF04 on detail |
| Course short name | SGCSNM | Character (8) | The course of this unit |
| Course number | SGCNUM | Numeric (6,0) | Join to course master; key 4 via SGMCCUL2 |
| Class size minimum | SGUMIN | Numeric (3,0) | Detail screen |
| Class size maximum | SGUMAX | Numeric (3,0) | Detail screen |
| Certificate type | SGUCTY | Character (1) | Detail screen; TBLF04 |
| Next unit number | SGUNCU | Numeric (6,0) | Self-link to the following unit |
| Update date/time/id | SGUCDT / SGUCTI / SGUCID | Date / Time / Numeric (5,0) | Audit (update); DAT507 + SCHUSR |
| Create date/time/id | SGUUDT / SGUUTI / SGUUID | Date / Time / Numeric (5,0) | Audit (create); DAT507 + SCHUSR |

#### 9A.2.2 Course Unit Views (SGMCCUL1, SGMCCUL2, SGMCCTJ1)

**Purpose:** Logical views for the four search keys. SGM551 declares renamed copies of
the SGMCCU record over SGMCCUL1 and SGMCCUL2 (KRENAME) so one record variable serves
all unit views. Definitions not staged; key composition inferred from SETLL/READ usage.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| (view fields) | Same as SGMCCU | -- | See Course Unit Master above |

#### 9A.2.3 Course Unit Additional Information (SGMCCA)

**Purpose:** Companion record per unit holding age range and lesson frequency. Chained
in the design (commented out) to fill the 2014 list columns.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Age from | SGAAFR | Numeric (4,2) | Age range lower bound |
| Age to | SGAATO | Numeric (4,2) | Age range upper bound |
| Lessons per month | SGALE# | Numeric (2,0) | Lesson frequency |

#### 9A.2.4 Course Master (SGMCCT)

**Purpose:** Course records. Used by the detail routine: chained on the unit's course
number for the description and short name (miss blanks them).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Course number | SGCNUM | Numeric (6,0) | Key (as chained) |
| Course short name | SGCSNM | Character (8) | Detail screen |
| Course description | SGCDSC | Character (35) | Detail screen |

#### 9A.2.5 School User Master (SCHUSR)

**Purpose:** User records. Chained in the detail routine on the creating/updating user
ids to resolve names (miss blanks the name).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| User id | (key, as chained) | Numeric (5,0) | Identifies the creating/updating user |
| User name | SCHNAM | Character (30) | Displayed on the detail screen |

#### 9A.2.6 Menu Control (MENUCTL)

**Purpose:** Shared menu/session control record; the menu title only is used.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Menu title | CTLCTR | Character | Printed in the top header line |
| Screen control line | CTLSCR | Character | Printed in the bottom command line |

### 9A.3 Relationship Descriptions

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Course Master | Course Unit Master | SGMCCT <- SGMCCU | One course to many units (inferred) | Confirmed as an application join | Each unit carries the course number/short name; the detail routine chains SGMCCT. |
| R-002 | Course Unit Master | Course Unit Additional Info | SGMCCU <- SGMCCA | One unit to at most one addl info | Confirmed (design) | Design chains SGMCCA on the unit number; population code commented out. |
| R-003 | Course Unit Master | Course Unit Master (next) | SGMCCU (self) | One unit to at most one next unit | Confirmed (design) | Detail routine chains SGMCCU on the next-unit number. |
| R-004 | School User Master | Course Unit Master | SCHUSR <- SGMCCU | One user to many units (created/updated) | Confirmed (design) | Two SCHUSR chains resolve user names on the detail screen. |
| R-005 | Menu Control | (none) | MENUCTL | Independent | Confirmed | Read once at start-up for the header title. |

### 9A.4 Key Design Notes

- View-per-search-key pattern: three logical views plus the master keyed on unit
  number, with KRENAME aliases so one record variable serves all unit views.
- Detail-screen enrichment is the only user of SGMCCA, SGMCCT, TBLF04, DAT507 and
  SCHUSR; the routine is currently unreachable.
- Audit trail stored as ids, resolved to names at display time (miss blanks).
- Read-only module; no write/update/delete.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_UNIT_MASTER {
        numeric UnitNumber "identity of the course unit"
        string UnitShortName "search key 1"
        string UnitDescription "description shown on list and detail"
        numeric Level "unit level"
        string UnitType "class type code"
        numeric CourseNumber "points at the course master"
        string CourseShortName "course of this unit"
        numeric ClassSizeMin "minimum class size"
        numeric ClassSizeMax "maximum class size"
        string CertificateType "certificate type code"
        numeric NextUnitNumber "link to the following unit"
        numeric UpdatedDateId "audit - update"
        numeric CreatedDateId "audit - create"
    }
    COURSE_UNIT_ADDITIONAL_INFO {
        numeric UnitNumber "same unit as the master record"
        numeric AgeFrom "age range lower bound"
        numeric AgeTo "age range upper bound"
        numeric LessonsPerMonth "lesson frequency"
    }
    COURSE_MASTER {
        numeric CourseNumber "identity of the course"
        string CourseShortName "search key 3"
        string CourseDescription "description on the detail screen"
    }
    SCHOOL_USER {
        numeric UserId "identity of the user"
        string UserName "displayed on the detail screen"
    }
    MENU_CONTROL {
        string MenuTitle "menu name printed in the screen header"
    }
    COURSE_MASTER ||--o{ COURSE_UNIT_MASTER : "contains units of"
    COURSE_UNIT_MASTER ||--o| COURSE_UNIT_ADDITIONAL_INFO : "has additional info for"
    COURSE_UNIT_MASTER ||--o| COURSE_UNIT_MASTER : "next unit link"
    SCHOOL_USER ||--o{ COURSE_UNIT_MASTER : "creates and updates"
```

---

## 10. Validation Rules

No validation logic is active. The design included protected-field handling (SETSRC
blanks the non-active search fields) and numeric editing (EDTCDE Z) on the unit/course
number fields; the change handler that would accept new search values is commented out.

---

## 11. Business Objects

| Object | Type | Notes |
|---|---|---|
| Search key counter | Session state | 1-4, maps to the four search keys; fixed at 1 in current behaviour |
| Course unit list line | Runtime (subfile record) | KEEP subfile, 10 lines per page |
| Returned unit | PLIST output | Unit number (6,0) + short name (8); design-only (selection disabled) |

---

## 12. Database Analysis

### 12.1 SGMCCU Family / SGMCCA / SGMCCT / SCHUSR / MENUCTL

Field-level analysis is in Section 9A.2. None of the file definitions is staged; the
descriptions derive from SGM551's file specs, SETLL/READ/CHAIN usage, and the display
fields it feeds.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_UNIT_MASTER {
        numeric UnitNumber "identity of the course unit"
        string UnitShortName "search key 1"
        numeric CourseNumber "points at the course master"
        numeric NextUnitNumber "link to the following unit"
    }
    COURSE_MASTER {
        numeric CourseNumber "identity of the course"
    }
    COURSE_MASTER ||--o{ COURSE_UNIT_MASTER : "contains units of"
```

---

## 13. Data Flow

1. Caller parameters (unit number, short name) flow in; the short name may pre-fill the
   search field and force key 1; both are then blanked.
2. The active key's field value flows into SETLL on the matching view; records flow
   into subfile lines (identity fields active; age/lessons population disabled).
3. Design-only: an X-marked line would flow the unit number + short name into the
   PLIST outputs; an I-marked line would drive the DSPDTL lookups (SGMCCA, SGMCCU,
   TBLF04, DAT507, SCHUSR, SGMCCT) into the detail screen.
4. MENUCTL title and DATE10 date flow into the header only.

---

## 14. User Interface Analysis

### 14.1 Screen 1 -- Unit List (SCRN1 + SCRN2)

- Header: menu title, "Course Unit Search", date, "Now Searching on.." key description.
- Search fields (only the active key's field is unprotected): Unit Short Name, Unit
  Number, Course Short Name, Course Number.
- Subfile columns: select flag, unit short name, unit description, course short name,
  level, type, age, plus hidden unit number, course number, and age/lessons fields.
- Designed commands (currently disabled except Cmd 01): Change key (new search), Roll
  key (page), Cmd 04 (key picker), Cmd 05 (toggle), X (select), I (details).

### 14.2 Screen 4 -- Key Picker (SCRN4, design, unreachable)

- Four rows, each with an X mark and a 30-character key description (the KEY01-KEY04
  array holds the four search key descriptions).

### 14.3 Screen 5 -- Unit Detail (SCRN5, design, unreachable)

- Course unit number, short name, description; course code and description; level;
  class type with translated text; mini/max class size; age from/to; lessons per month;
  certificate type with translated text; next unit (short name, number, description);
  created and updated date/time/by blocks.

---

## 15. Reports

None. No printer file or print processing exists in the staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Called By | Purpose | Availability |
|---|---|---|---|
| SGM551 | SGM551CL | The enquiry itself (outputs: unit number, short name -- design only) | Available (staged, this module) |
| DATE10 | SGM551 | Screen date with century | Available (CTLSRC) |
| TBLF04 | SGM551 (detail, unreachable) | Class type / certificate type translation | Available (MMSRC) |
| DAT507 | SGM551 (detail, unreachable) | YMD to display-date conversion | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Used By | Formats |
|---|---|---|
| SGM551FM | SGM551 | SCRN1 (controller), SCRN2 (subfile), SCRN3 (commands), SCRN4 (key picker), SCRN5 (detail) |

---

## 17. Error Handling

No user-defined messages. Indicator 99 from the MENUCTL chain is not acted on. SETLL
misses reposition to file start (silent). In the (disabled) detail routine, chain misses
on SCHUSR / SGMCCU / SGMCCT blank the looked-up values. IBM i system messages surface
directly to the user.

---

## 18. Security

No authorisation: SGM551CL has no SGM580 call or RTVUSRPRF; SGM551 performs no user
check. The module is read-only, so the residual risk is information visibility only.
Access is enforced by the calling menu and IBM i object authority.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SGM551CL]
    CLP --> PGM[SGM551]
    PGM --> DATE10[DATE10 - screen date]
    PGM -.-> TBLF04[TBLF04 - type translation, detail only, disabled]
    PGM -.-> DAT507[DAT507 - date conversion, detail only, disabled]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SGM551CL | Controller |
| 1 | SGM551 | Main enquiry |
| 2 | DATE10 (active); TBLF04, DAT507 (design, disabled) | Shared utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SGM551CL] --> PGM[SGM551]
    PGM --> FM[(SGM551FM)]
    PGM --> MENUCTL[(MENUCTL)]
    PGM --> CCUL1[(SGMCCUL1)]
    PGM --> CCU[(SGMCCU)]
    PGM --> CCUL2[(SGMCCUL2)]
    PGM --> CCTJ1[(SGMCCTJ1)]
    PGM -.-> CCA[(SGMCCA - disabled)]
    PGM -.-> CCT[(SGMCCT - detail only)]
    PGM -.-> USR[(SCHUSR - detail only)]
    PGM --> D10[DATE10]
    PGM -.-> T4[TBLF04 - detail only]
    PGM -.-> D7[DAT507 - detail only]
```

---

## 21. Logical Architecture

Presentation: SGM551FM (list controller + subfile + command line + key picker +
detail). Control: GOTO-based screen loop with a toggle-key search design inside
SGM551. Data: four unit/course views for listing, SGMCCA/SGMCCT/SCHUSR for detail
enrichment, MENUCTL for the title. No shared business layer is visible.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process Flow | Section 5.2 |
| fig2 | Component Dependency | Section 20 |
| fig3 | Call Hierarchy | Section 19 |
| fig4 | ERD | Section 12.1 / 9A.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Moderate: 464 lines of OPM RPG, six subroutines, four search keys, five screen formats,
and a large volume of commented-out code. Roughly a third of the calculation spec is
disabled.

### 23.2 Notable Patterns

- Toggle-key search design: one counter, four indicators (41-44), per-key SETLL/READ
  branches, and a key-description display via a 30-character KEY array.
- KRENAME over SGMCCUL1/SGMCCUL2 so the SGMCCU record variable serves three physical
  access paths.
- Sentinel-parameter caller detection (999999 = menu call, enquiry-only).
- Detail-screen enrichment through table-lookup (TBLF04), date-format (DAT507) and
  user-resolve (SCHUSR) utilities.

### 23.3 Missing Documentation

- No file definitions staged (SGMCCU family, SGMCCA, SGMCCT, SCHUSR, MENUCTL, the
  three views); key composition beyond usage is Unable to determine from source code.
- The screen help text (SCRN3) does not match the compiled behaviour (see 23.4).

### 23.4 Commented-out / removed code

Substantial -- documented per project rules:

- Lines 114-117: Cmd 04 (key picker) handler -- disabled.
- Lines 120-124: Cmd 05 (toggle) handler -- disabled.
- Lines 127-130: Change key 02 (new search field) handler -- disabled.
- Lines 133-136: Roll-up key 03 (next page) handler -- disabled.
- Lines 145-166: the entire selection scan (X select returning the unit, I details) --
  disabled; includes the 17/02/14 change (170214 lines) that switched the returned
  fields from the record copy to the line copy.
- Lines 215-229 / 251-265 (partial): unit description copy and SGMCCA chain that fill
  the age/lessons list columns -- disabled (17024 lines added 18/02/14, then disabled).
- Lines 377-380: file CLOSE during toggle -- removed 22/10/08 (intentional change,
  matches header note).
- Lines 384-396 (partial): TOGGLE range guard and indicator loop -- parts disabled,
  the toggle counter still advances once at start-up.
- TOGGLE also closes/reopens the view files (lines 204-205, 222-223) as part of the
  design key switch.

None of the disabled blocks are recoverable from anything but this staged source; they
must be either re-enabled or deleted at migration, together with a decision on the
SCRN3 help text.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| SGMCCU | Physical (course unit master) | SETLL, READ, CHAIN | Not found (definition not staged; usage confirmed) |
| SGMCCUL1 | Logical (unit short name key) | SETLL, READ | Not found (definition not staged; usage confirmed) |
| SGMCCUL2 | Logical (course number key) | SETLL, READ | Not found (definition not staged; usage confirmed) |
| SGMCCTJ1 | Logical (course short name key) | SETLL, READ | Not found (definition not staged; usage confirmed) |
| SGMCCA | Physical (unit additional info) | CHAIN (design, disabled) | Not found (definition not staged; usage confirmed) |
| SGMCCT | Physical (course master) | CHAIN (detail, disabled) | Not found (definition not staged; usage confirmed) |
| SCHUSR | Physical (school user master) | CHAIN (detail, disabled) | Not found (definition not staged; usage confirmed) |
| MENUCTL | Physical (menu control) | OPEN, CHAIN, CLOSE | Not found (definition not staged; shared utility file) |
| SGM551FM | Display file | WORKSTN | Available (staged, this module) |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM551 | Available (staged, this module) |
| SGM551CL | Available (staged, this module) |
| DATE10 | Available (CTLSRC) |
| TBLF04 | Available (MMSRC) |
| DAT507 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SGM551FM | Available (staged, this module) |

### A.4 Printer Files

None.

### A.5 Summary

3 module files staged (CLP, RPG, DSPF). 3 external utilities referenced (all
Available). 8 database files referenced (all definitions Not found in staging).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM551CL.clp | 11 | 01_SOURCE_FILE\SGM551_Course_Unit_Search\ |
| SGM551.rpg | 464 | 01_SOURCE_FILE\SGM551_Course_Unit_Search\ |
| SGM551FM.dspf | 262 | 01_SOURCE_FILE\SGM551_Course_Unit_Search\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S501_S600_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### SGM551CL.clp

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM551 | Run the course unit enquiry (sentinel 999999, blank short name) | 01_SOURCE_FILE\SGM551_Course_Unit_Search\SGM551.rpg |

### SGM551.rpg

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Screen date with century | CTLSRC (shared utility; confirmed available per batch rules) |
| TBLF04 | Translate class type and certificate type codes (detail routine, currently unreachable) | MMSRC (shared utility; confirmed available per batch rules) |
| DAT507 | Convert audit dates YMD to DMY (detail routine, currently unreachable) | CTLSRC (shared utility; confirmed available per batch rules) |

---

*End of SGM551 Functional Specification -- Business View v2.0*
*Built from staged source: SGM551CL.clp, SGM551.rpg, SGM551FM.dspf.*

# SGM507 -- Course Code Enquiry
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

The Course Code Enquiry module (S571) is a read-only course master lookup. The controller
SGM507CL calls the program SGM507 with two blank output variables. SGM507 displays the
course master in a 14-line subfile starting at a user-typed course short name, lists only
active (status 'A') courses, enriches each line with the base short name from the course
base file, and returns the short name and number of a course the user marks with X back
to the caller.

All three source files of the module are staged and fully analysed. No physical file
definitions (SGMCCTL1, SGMBSE, MENUCTL) are staged, so field details beyond program usage
are flagged as Unable to determine from source code.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SGM507CL.clp | 01_SOURCE_FILE\SGM507_Course_Search\ | Controller (11 lines) |
| SGM507.rpg | 01_SOURCE_FILE\SGM507_Course_Search\ | OPM RPG main program (179 lines) |
| SGM507FM.dspf | 01_SOURCE_FILE\SGM507_Course_Search\ | Workstation display file (93 lines) |
| DATE10 | CTLSRC (shared utility) | Screen date with century |

### 1.2 Scope

In scope: the controller call, the complete SGM507 screen session (search, paging,
selection, return values), all file access, and the display file layouts. Out of scope:
the contents and layout of SGMCCTL1 / SGMBSE / MENUCTL beyond the fields the program
uses (definitions not staged).

---

## 2. Program Overview

### 2.1 SGM507CL (Controller, CLP)

- 11 lines total. Declares &XGCSNM (CHAR 8, uninitialised) and &XGCNUM (DEC 6 0,
  uninitialised).
- Single statement: CALL PGM(SGM507) PARM(&XGCSNM &XGCNUM).
- No authorisation (no SGM580, no RTVUSRPRF), no message handling, no further
  processing of the returned values.

### 2.2 SGM507 (RPG)

- OPM fixed-format, written Nov 1987 (Yuey Low per header block; modified 30/03/2000
  Tee Chong Hong; 21/01/13 and 22/01/13 TAYLH: rename course code/number fields and
  filter to active courses only).
- PLIST: output parameter INCDEX (8) course short name; output parameter CNUM (6,0)
  course number.
- Subroutines: NEWOPT (re-position and reload the subfile), LDSFLE (load one page).
- Control structure: GOTO-based main loop over tags START and END; no subfile
  selection service program; selection processed by re-reading the KEEP subfile.
- Files: SGM507FM (workstation, KINFDS, subfile keyed on SCRN2), MENUCTL (UC),
  SGMCCTL1 (K), SGMBSE (K).

### 2.3 SGM507FM (Display File)

- 3 record formats:
  - SCRN1 (SFLCTL of SCRN2, SFLSIZ 29, SFLPAG 14, KEEP, CF01, Change key 02, Rollup
    key 03, BLINK, OVERLAY): header with menu title, date, "Search For Course Short
    Name", Start at Course Code field, header course number and description, and the
    subfile area.
  - SCRN2 (SFL, KEEP): select flag, course short name, course number, base number,
    three category flags, level, type, product type, fee term, registration flag,
    royalty, base short name.
  - SCRN3 (KEEP): bottom command line "Cmd 01 = End", "Select with an X", "Roll Keys
    to Page".

---

## 3. Functional Specification

### 3.1 Start-up

1. The PLIST values are zeroed (INCDEX zeroed into the screen header, CNUM zeroed).
2. MENUCTL is opened, chained (error 99 not acted on), and closed; its menu title is
   shown in the header.
3. DATE10 is called and the century date is stored for the header.
4. NEWOPT runs: all line fields are blanked, the header is chained on the (blank)
   search key, SETLL positions SGMCCTL1 at the search key, and LDSFLE loads the first
   page.

### 3.2 Search / re-position (NEWOPT)

- All subfile line fields are reset.
- CHAIN SGMCCTL1 on the search short name: on a hit the course number and description
  are shown in the header block ("Course / Course Crse" fields).
- SETLL SGMCCTL1 on the same key positions the file; the file is then read
  sequentially by LDSFLE.

### 3.3 Page loading (LDSFLE)

- Up to 14 records are read from SGMCCTL1.
- A record whose status field is not 'A' is skipped (the 22/01/13 active-only rule).
- The three category flags are copied from the record; the base file SGMBSE is chained
  on (base number, 0, 0, 0); the base short name is shown when found, blanked on a
  miss.
- The line's select flag is blanked and the line is written to the subfile.

### 3.4 Selection

- On Enter with a non-empty subfile, the subfile is re-read from the current cursor.
- If a line's select flag is 'X', that line's course short name and course number are
  copied into the PLIST outputs and the program ends (LR on).
- Any other line with a flag set has the flag cleared and the subfile updated.
- Cmd 01 ends the program with no return values set.

---

## 4. Logical Application Structure

```
Menu
  -> SGM507CL (controller)
       -> SGM507
            -> DATE10            (screen date)
            -> MENUCTL           (menu title: open/chain/close)
            -> SGMCCTL1          (course master: CHAIN, SETLL, sequential READ)
            -> SGMBSE            (course base: CHAIN per list line)
            -> SGM507FM          (SCRN1 subfile controller, SCRN2 subfile, SCRN3 command line)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu runs SGM507CL; SGM507 starts (no authorisation check anywhere).
2. Menu title fetched (MENUCTL), screen date fetched (DATE10).
3. NEWOPT positions the course master at the search key and loads the first 14 active
   lines.
4. Loop: display screen; Cmd 01 ends; a new search key re-runs NEWOPT; the Roll key
   loads the next 14 active lines; Enter with an X-marked line returns the course
   short name and number and ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Course Code Enquiry] --> B[SGM507CL calls SGM507 with two blank output parameters]
    B --> C[Read menu control file, fetch screen date via DATE10]
    C --> D{User typed a new Start at Course Code}
    D -->|yes| E[Chain course master on short name - show header number and description if matched]
    E --> F[Position list at typed short name, load first 14 active lines]
    D -->|no| F
    F --> G[Display list screen]
    G --> H{User action}
    H -->|Cmd 01| I[End - no course returned]
    H -->|Roll key| J[Load next 14 active lines and redisplay]
    J --> G
    H -->|Enter with X marked on one line| K[Return that line's course short name and course number to caller]
    K --> L[Program ends, caller receives the values]
    H -->|Enter with no X| G
```

---

## 6. Decision Logic

| Decision | Condition (business terms) | Outcome |
|---|---|---|
| New search | Change key (02) pressed after typing a course code | NEWOPT re-positions and reloads |
| Next page | Roll key (03) pressed | LDSFLE loads the next 14 lines |
| Active filter (page load) | Course status not 'A' | Record skipped, not displayed |
| Base found | SGMBSE chain hits | Base short name shown |
| Base missing | SGMBSE chain misses | Base short name blanked |
| Selection | Select flag 'X' on a line | Return short name + number, end |
| No selection | Enter with no flag, or flag on line | Flag cleared, re-display |
| End | Cmd 01 | End, no return values |

---

## 7. State Transitions

No business state transitions occur. The module is read-only; the only state is the
in-session list position (search key, page offset) and the transient select flags.

---

## 8. Business Rules

### BR-001: No Controller-Level Authorisation Check

**Rule:** The controller SGM507CL declares two variables (an 8-character name and a
6-position number, both uninitialised) and immediately calls SGM507, passing them as
output parameters. It contains no SGM580 School User check, no user-profile retrieval
(RTVUSRPRF), and no access-level logic. Access control therefore relies entirely on the
calling menu and on IBM i object authority.

Source: SGM507CL.clp lines 1-11 (entire program body: two DCL statements and one CALL).

### BR-002: Search Starts From A User-Typed Course Short Name

**Rule:** The list is positioned with a SETLL on the course master's short-name key using
the value typed in the "Start at Course Code" field. If that short name exactly matches a
course master record, the matching course's number and description are shown in the list
header; otherwise the header shows blanks and the list simply starts at or after the
typed value.

Source: SGM507.rpg NEWOPT lines 116-122 (CHAIN SGMCCTL1 by short name fills description
and number; SETLL SGMCCTL1 on the same key positions the list).

### BR-003: Only Active Course Records Are Listed

**Rule:** While scanning the course master for list lines, every record whose course
status is not 'A' (active) is skipped and never displayed. This is the documented
22/01/13 change ("Only display active course code").

Source: SGM507.rpg LDSFLE lines 145-148 (read SGMCCTL1; if status not 'A', loop back to
the next record without writing the line).

### BR-004: The List Shows 14 Lines Per Page; Roll Loads the Next Page

**Rule:** Each page of the subfile holds 14 course lines. Pressing the Roll key loads the
next 14 lines in sequence from the course master; when the file ends, the screen simply
re-displays with no new lines.

Source: SGM507FM.dspf SCRN1 lines 36-37 (SFLSIZ 29, SFLPAG 14); SGM507.rpg line 33
(SCRNSZ = 14) and lines 63-66 (03 rollup key calls the load-one-page routine).

### BR-005: Selection Returns Course Short Name and Course Number To The Caller

**Rule:** The user marks exactly one line with X and presses Enter. The program then
returns that line's course short name and course number into the caller's output
variables and ends immediately. If Enter is pressed with no X marked, the program
re-displays the list; pressing Cmd 01 ends the module without returning a selection.

Source: SGM507.rpg lines 76-87 (read subfile, if SEL = 'X' copy short name and number
into the parameters and GOTO END); SGM507CL.clp line 9 (CALL SGM507 PARM(&XGCSNM
&XGCNUM)).

### BR-006: Base Information Is Joined From The Course Base File

**Rule:** For each listed course the program looks up the course base file by the
course's base number with all three category selectors zeroed. When a base record is
found its base short name is shown on the line; when the lookup misses the base short
name is displayed blank. The three category flag columns on the line are copied straight
from the course record itself.

Source: SGM507.rpg LDSFLE lines 150-165 (copy category flags; build key base number,
0, 0, 0; CHAIN SGMBSE; on miss blank the base short name).

### BR-007: Screen Date Comes From The Shared DATE10 Utility

**Rule:** The date shown in the screen header is the system date with century, fetched
from the shared utility program DATE10 at start-up.

Source: SGM507.rpg lines 40-41 (CALL DATE10, parameter SCDATE); SGM507FM.dspf line 71
(SCDATE output field).

### BR-008: The Menu Title Is Read From The Menu Control File

**Rule:** At start-up the program opens, chains, and closes the shared menu control file
MENUCTL. The menu title stored there is displayed in the top line of the screen.

Source: SGM507.rpg lines 35-37 (OPEN/CHAIN/CLOSE MENUCTL); SGM507FM.dspf line 50
(CTLCTR REFFLD from MENUCTL).

---

## 9. User Stories

### US-001 | Launch the Course Code Enquiry

**As a** Music School Administration user,
**I want to** open the Course Code Enquiry from the menu,
**so that** I can look up course master (course code) records.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am at the Music School Administration menu, when I select Course Code Enquiry,
  then the controller SGM507CL runs and calls SGM507.
- Given SGM507 starts, then the menu title is read from the shared menu control file and
  shown in the header, and the screen date is the system date with century from the
  DATE10 utility.
- Given the module opens, then a list of course records is displayed starting at the
  beginning of the course master (no search key typed).
- Given the controller and program themselves: no School User (SGM580) or access-level
  check is performed; access depends on the menu and IBM i object authority only.

### US-002 | Browse Course Records Page by Page

**As a** Music School Administration user,
**I want to** see a page of course records and page through the list,
**so that** I can review many courses without scrolling through one long screen.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the list is displayed, then each page shows at most 14 course lines, and only
  records whose status is active ('A') are shown.
- Given I press the Roll key, then the next 14 active course lines are loaded and
  displayed in sequence.
- Given the end of the course master is reached, then the screen re-displays with no new
  lines and no error is raised.
- Given a listed course, then its base short name is shown where a matching course base
  record exists (matched on base number with category and sub-category zero); otherwise
  the base name area is blank.

### US-003 | Restart the List From a Given Course Code

**As a** Music School Administration user,
**I want to** type a course short name and restart the list from there,
**so that** I can jump directly to a section of the course master instead of paging.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a course short name in the "Start at Course Code" field and confirm the
  change, then the list is re-positioned at that short name and reloaded.
- Given the typed short name exactly matches a course master record, then that course's
  number and description appear in the list header above the subfile.
- Given the typed short name does not exactly match any record, then the header area is
  blank and the list starts at or after the typed value.
- Given the typed value is beyond the last record, then the list comes up empty (silent
  miss; no message is shown).

### US-004 | Select a Course and Have It Returned to the Caller

**As a** Music School Administration user,
**I want to** mark one listed course with X and confirm,
**so that** the course I picked is passed back to the program that launched the enquiry.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark exactly one list line with X and press Enter, then the program returns
  that line's course short name and course number into the caller's two output
  variables and ends.
- Given I press Enter with no X marked, then nothing is returned and the list simply
  re-displays.
- Given I press Cmd 01 (Return/End), then the module ends without returning a selection.
- Given the caller is the plain controller SGM507CL, then the returned values are placed
  into the controller's local variables and discarded.

---

## 9A. Embedded ERD (Business View)

> **Module:** Course Code Enquiry (SGM507CL / SGM507)
> **Physical Files:** SGMCCTL1, SGMBSE, MENUCTL (definitions not staged)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Course Master | SGMCCTL1 | Course short name (as used by SETLL/CHAIN in SGM507) | The listed data: one line per active course record |
| Course Base | SGMBSE | Base number + category + sub-category (0/0/0 used here) | Base short name enrichment per listed course |
| Menu Control | MENUCTL | Menu control key (as used by CHAIN in SGM507) | Menu title shown in the screen header |

### 9A.2 Entity Definitions

#### 9A.2.1 Course Master (SGMCCTL1)

**Purpose:** The master record for each course code. SGM507 positions on the short-name
key (SETLL), scans sequentially, and lists only records whose status is 'A'. The header
CHAIN on the same key shows the matched record's number and description.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Course short name | SGCSNM | Character (8) | Key; the code the user searches and selects |
| Course number | SGCNUM | Numeric (6,0) | Returned to the caller on selection |
| Course description | SGCDSC | Character | Shown in the list header when the search matches |
| Course status | SGCSTS | Character (1) | Only 'A' (active) records are listed |
| Base number | SGBNUM | Numeric (3,0) | Join to the course base file |
| Base category flags | SGBSBS / SGBCAT / SGBSCT | Numeric (3,0) each | Copied to the list's category columns |
| Level | SGCMLV | Numeric (2,0) | Course level |
| Course type | SGCTYP | Character (2) | Two-character type code |
| Product type | SGCPTY | Character (1) | One-character product type flag |
| Fee term | SGCFTM | Numeric (2,0) | Fee term code |
| Registration flag | SGCREG | Character (1) | Registration flag shown on the list |
| Royalty | SGCROY | Numeric (6,0) | Royalty value |

#### 9A.2.2 Course Base (SGMBSE)

**Purpose:** Base records. For each listed course, SGM507 chains this file with key
(base number, category 0, sub-category 0) and, when found, prints the base short name on
the course line; on a miss the base short name is blank.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Base number | SGBNUM | Numeric (3,0) | Key part 1 |
| Category | CAT | Numeric (3,0) | Key part 2 (zero in this module) |
| Sub-category | SCAT | Numeric (3,0) | Key part 3 (zero in this module) |
| Base short name | SGBSNM | Character (8) | Shown on the course list line |

#### 9A.2.3 Menu Control (MENUCTL)

**Purpose:** Shared menu/session control record. SGM507 opens, chains, and closes it
purely to obtain the menu title for the screen header.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Menu title | CTLCTR | Character | Printed in the top header line |
| Screen control line | CTLSCR | Character | Printed in the bottom command line |

### 9A.3 Relationship Descriptions

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Course Base | Course Master | SGMBSE <- SGMCCTL1 | One base to many courses (inferred) | Confirmed as an application join | Each course line chains SGMBSE by (base number, 0, 0, 0); a miss blanks the base short name. |
| R-002 | Menu Control | (none) | MENUCTL | Independent | Confirmed | Read once at start-up for the header title. |

### 9A.4 Key Design Notes

- Active-only listing applied in the page-load routine (22/01/13 change).
- SETLL position-then-scan access pattern on the short-name key.
- Per-line CHAIN join to the course base; no batching or caching.
- Read-only module; no write/update/delete anywhere.

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_MASTER {
        string CourseShortName "key of the course master"
        numeric CourseNumber "course number"
        string CourseDescription "free text description"
        string CourseStatus "must be A active to be listed"
        numeric BaseNumber "points at the course base"
        numeric Level "course level"
        string CourseType "two character type code"
        string ProductType "one character product type"
        numeric FeeTerm "fee term code"
        string RegistrationFlag "one character flag"
        numeric Royalty "royalty value"
    }
    COURSE_BASE {
        numeric BaseNumber "base number"
        string BaseShortName "base short name shown on the list"
    }
    MENU_CONTROL {
        string MenuTitle "menu name printed in the screen header"
    }
    COURSE_BASE ||--o{ COURSE_MASTER : "supplies base short name to"
```

---

## 10. Validation Rules

None in the staged source. The search field is free text (8 characters); a non-matching
value silently positions the list. Subfile lines are display-only.

---

## 11. Business Objects

| Object | Type | Notes |
|---|---|---|
| Course list line | Runtime (subfile record) | KEEP subfile, 14 lines per page |
| Search key | Session state | The typed course short name; drives SETLL |
| Returned course | PLIST output | Short name (8) + number (6,0) |

---

## 12. Database Analysis

### 12.1 SGMCCTL1 / SGMBSE / MENUCTL

Field-level analysis is given in Section 9A.2. Physical file definitions are not staged;
the descriptions above derive from SGM507's file specs and usage.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_MASTER {
        string CourseShortName "key of the course master"
        numeric CourseNumber "course number"
        string CourseStatus "must be A active to be listed"
        numeric BaseNumber "points at the course base"
    }
    COURSE_BASE {
        numeric BaseNumber "base number"
        string BaseShortName "base short name shown on the list"
    }
    COURSE_BASE ||--o{ COURSE_MASTER : "supplies base short name to"
```

---

## 13. Data Flow

1. Search key (typed course short name) flows into the header CHAIN and the SETLL on
   SGMCCTL1.
2. SGMCCTL1 records flow into subfile lines; each line also triggers a SGMBSE CHAIN for
   the base short name.
3. On selection, the subfile line's short name and number flow into the PLIST outputs,
   then into SGM507CL's &XGCSNM / &XGCNUM.
4. MENUCTL title and DATE10 date flow into the screen header only.

---

## 14. User Interface Analysis

### 14.1 Screen 1 -- Course List (SCRN1 + SCRN2 subfile)

- Header: menu title, date (century), "Search For Course Short Name", time.
- "Start at Course Code" field (8 characters) -- the search key.
- Header block: course number and 35-character course description (filled when the
  search key exactly matches a record).
- Subfile columns: select flag X, course short name, course number, base number,
  category-base flag, category flag, sub-category flag, level, type, fee term, product
  type, registration flag, royalty, base short name, course number (second column).
- Commands: Cmd 01 = End; select with X; Roll key to page; Change key accepts a new
  search key.

### 14.2 Command Line (SCRN3)

- "Cmd 01 = End", "Select with an X", "Roll Keys to Page".

---

## 15. Reports

None. No printer file or print processing exists in the staged source (the display file
carries a PRINT keyword but no print file is referenced by the program).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Called By | Purpose | Availability |
|---|---|---|---|
| SGM507 | SGM507CL | The enquiry itself (output: short name, number) | Available (staged, this module) |
| DATE10 | SGM507 | Screen date with century | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Used By | Formats |
|---|---|---|
| SGM507FM | SGM507 | SCRN1 (subfile controller), SCRN2 (subfile), SCRN3 (command line) |

---

## 17. Error Handling

Minimal. No DCL MSG / DSPMSG, no indicator handling for most file operations:

- CHAIN MENUCTL error 99 is not acted on (title may be blank).
- SETLL SGMCCTL1 has no error indicator: a miss silently starts the list at the first
  record.
- CHAIN SGMCCTL1 (header) on miss leaves the header blank.
- CHAIN SGMBSE on miss blanks the base short name.

IBM i system messages (busy file, display error) surface directly to the user.

---

## 18. Security

No authorisation: SGM507CL contains no SGM580 call, no RTVUSRPRF, and SGM507 performs no
user check. The module is read-only, so the residual risk is information visibility
only. Access is enforced by the calling menu and IBM i object authority.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SGM507CL]
    CLP --> PGM[SGM507]
    PGM --> DATE10[DATE10 - screen date]
```

| Level | Program | Notes |
|---|---|---|
| 0 | SGM507CL | Controller |
| 1 | SGM507 | Main enquiry |
| 2 | DATE10 | Shared date utility |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SGM507CL] --> PGM[SGM507]
    PGM --> FM[(SGM507FM)]
    PGM --> MENUCTL[(MENUCTL)]
    PGM --> CCTL1[(SGMCCTL1)]
    PGM --> BSE[(SGMBSE)]
    PGM --> D10[DATE10]
```

---

## 21. Logical Architecture

Presentation: SGM507FM (one subfile controller + subfile + command line). Control:
GOTO-based screen loop inside SGM507. Data: SGMCCTL1 (primary), SGMBSE (join), MENUCTL
(title). No shared business layer is visible; the module is a self-contained
subfile lookup.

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

Low-moderate. 179 lines of GOTO-driven OPM RPG with two subroutines (NEWOPT, LDSFLE).
The main loop is a classic 1980s subfile pattern (KEEP subfile, re-read on Enter,
flag-scan for selection).

### 23.2 Notable Patterns

- SETLL + sequential scan page loading (14 lines) with a status filter applied in the
  scan (active-only rule added 22/01/13).
- Header CHAIN to show the matched record's description -- a convenience preview, not a
  separate function.
- Per-line CHAIN join to the base file with a blank-on-miss convention.
- Output-parameter contract: the PLIST outputs double as the "selection result" for any
  caller; the plain controller discards them.

### 23.3 Missing Documentation

- SGMCCTL1, SGMBSE, MENUCTL file definitions not staged; exact key composition beyond
  program usage is Unable to determine from source code.
- The header comment block contains a typo ("SEACRH") and two 2013 change notes without
  requirement references.

### 23.4 Commented-out / removed code

No column-6/7 commented-out operation code lines exist in SGM507.rpg. The only
commented region is the historical header block (creation and modification notes),
which is preserved documentation, not disabled code.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability |
|---|---|---|---|
| SGMCCTL1 | Physical (course master) | CHAIN, SETLL, READ | Not found (definition not staged; usage confirmed) |
| SGMBSE | Physical (course base) | CHAIN | Not found (definition not staged; usage confirmed) |
| MENUCTL | Physical (menu control) | OPEN, CHAIN, CLOSE | Not found (definition not staged; shared utility file) |
| SGM507FM | Display file | WORKSTN | Available (staged, this module) |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM507 | Available (staged, this module) |
| SGM507CL | Available (staged, this module) |
| DATE10 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SGM507FM | Available (staged, this module) |

### A.4 Printer Files

None.

### A.5 Summary

3 module files staged (CLP, RPG, DSPF). 1 external program referenced (DATE10,
Available). 3 database files referenced (all definitions Not found in staging).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM507CL.clp | 11 | 01_SOURCE_FILE\SGM507_Course_Search\ |
| SGM507.rpg | 179 | 01_SOURCE_FILE\SGM507_Course_Search\ |
| SGM507FM.dspf | 93 | 01_SOURCE_FILE\SGM507_Course_Search\ |

Full text of each file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build per S501_S600_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### SGM507CL.clp

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM507 | Run the course code enquiry; receive selected short name and number | 01_SOURCE_FILE\SGM507_Course_Search\SGM507.rpg |

### SGM507.rpg

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Screen date with century | CTLSRC (shared utility; confirmed available per batch rules) |

---

*End of SGM507 Functional Specification -- Business View v2.0*
*Built from staged source: SGM507CL.clp, SGM507.rpg, SGM507FM.dspf.*

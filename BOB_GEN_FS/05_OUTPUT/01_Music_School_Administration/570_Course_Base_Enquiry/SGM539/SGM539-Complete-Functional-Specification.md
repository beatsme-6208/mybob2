# SGM539 -- Course Base Enquiry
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

The Course Base Enquiry module (S570, program SGM539 "Base Classification
Search/Selection") is a search and selection screen for the course base
classification. It browses the course base master file (SGMBSE) in its 4-level key
order -- course base number, sub-base number, category number, sub-category number --
and shows one row per record: the four classification numbers, a base name (short
name, coloured by the level of the record), the base status, the finance major account
number, and the creation and updated dates.

The module is a **picker**: it is called with five output parameters (the four
classification numbers and an 8-character description). When the user marks a row "X",
the four numeric values are copied from the selected row into the output parameters and
the program returns to the caller. The staged CL controller (menu entry) passes blank
defaults and does not use the returned values, and it performs **no authority check**
-- as does the RPG program itself.

The user can start the search at any of the four levels, toggle which search levels
are offered (Cmd 05 cycles: all four, base only, base plus sub-base, all four), page
forward (Roll-Up), and end without selecting (Cmd 01). The module is read-only.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| SGM539CL.clp | CL source (controller) | 15 | 01_SOURCE_FILE\SGM539_Course_Base_Search\SGM539CL.clp |
| SGM539.rpg | OPM RPG (main search/selection) | 278 | 01_SOURCE_FILE\SGM539_Course_Base_Search\SGM539.rpg |
| SGM539FM.dspf | Display file DDS | 119 | 01_SOURCE_FILE\SGM539_Course_Base_Search\SGM539FM.dspf |

File definitions referenced: SGMBSE.pf (staged in _SUBPROGRAMS and in the SGM537
module folder), MENUCTL.pf (staged in _SUBPROGRAMS). No other file definitions are
needed: the module reads exactly two files.

### 1.2 Scope

In scope: the course base browse, the 4-level start-value positioning, the Cmd 05
search-level toggle, the level-based row display, the "X" selection return, the
Roll-Up paging, and the reference reads (MENUCTL, SGMBSE). Out of scope: the
maintenance program that writes SGMBSE (SGM537 "Course Base Administration", a separate
module); the internal behaviour of DATE10 and DAT507 (documented as called programs);
the menu definition (not staged); the calling programs that use SGM539 as a picker
(their call lists are not staged).

---

## 2. Program Overview

### 2.1 SGM539CL (CL controller)

A minimal stub. Declares five variables: &XGBNUM (dec 3 0), &XGBSBS (dec 3 0),
&XGBCAT (dec 3 0), &XGBSCT (dec 3 0), &XGBDSC (char 8) -- all at blank/zero defaults --
then `CALL PGM(SGM539) PARM(&XGBNUM &XGBSBS &XGBCAT &XGBSCT &XGBDSC)` and ends
(ENDPGM). There is no RTVUSRPRF, no SGM580/GETUSR authority call, and no message
handling.

### 2.2 SGM539 (OPM RPG main program)

Header: "THIS PROGRAM WAS WRITTEN BY YUEY LOW - JULY 30,1986"; "PROGRAM DOES THE
FOLLOWING: BASE CLASSIFICATION SEARCH/SELECTION"; modified 07/MAY/2000 by TEECH,
requirement "BASE COURSE SEARCH" (FR INV005).

- File control: SGM539FM (display, KINFDS/INFDS keyboard subfile, RRN/KSFILE SCRN2),
  MENUCTL (UC, input), SGMBSE (IF E K DISK -- keyed input only). One internal data
  structure INFDS with SFLLOC (B 378 379 0). **No E-spec: no message table.**
- Entry: PLIST with five parameters, all output to the caller: OUT01 (30), OUT02 (30),
  OUT03 (30), OUT04 (30), IDESCR (8).
- Screen size: SCRNSZ = 30 (records read per load pass).
- Main loop (START tag): display overlay (SCRN3), EXFMT SCRN1; branch on Cmd 01
  (return), Cmd 05 (toggle search levels), field change (indicator 02 -> rebuild),
  Roll-Up (indicator 03 -> next page); then a selection scan of the subfile for 'X'.
- Subroutines: NEWOPT (default base to 1, SETLL at the start values, first page load),
  LDSFLE (load up to 30 records forward, decorate each row by level, step the file
  position past the read records), DSPDAT (convert the row's creation/updated dates
  YMD to DMY via DAT507).

### 2.3 SGM539FM (display file)

Three record formats:
- SCRN1 (subfile control): SFLSIZ(25)/SFLPAG(12), CF01, ROLLUP(03) on indicator 55,
  CHANGE(02), CF05, KEEP, BLINK, OVERLAY, SFLDSP/SFLDSPCTL/SFLCLR on indicators
  50/51, SFLRCDNBR SFSTRT. Row 1: 'SGM539' tag, centred system name, 'Date:' and the
  screen date. Row 2: 'Course Base Search - ' title, 'Time:' and time of day. Row 4:
  'Start Search at:' with 'Base', 'Sub-Base', 'Category', 'Sub-Category' labels and
  the four input fields. Rows 7-8: subfile column headers (X / Base / Sub / Category /
  Category / Base-Name / Status / Fin Code / Creation Date / Updated Date).
- SCRN2 (subfile detail row, single-line): SEL (B, CHECK(ER), turquoise), SGBNUM
  (yellow), SGBSBS (white), SGBCAT (blue), SGBSCT (pink), BSESHT (coloured by
  indicators 31-34), SGBSTS, SGBMAJ, CREDTE (date words), UPDDTE (date words).
- SCRN3 (overlay): row 21 screen footer (MENUCTL); row 22 'Cmd 01 = End', 'Select
  with an ''X''', 'Roll Keys to Page'; row 23 'Cmd 05 = Toggle Selection'.
  MSGLOC(24), CHGINPDFT(CS), PRINT keyword (no printer file attached).

---

## 3. Functional Specification

### 3.1 Controller

SGM539CL calls SGM539 with five blank/zero defaults and ends. It performs no
authority check and does not inspect the returned values.

### 3.2 Startup (SGM539)

1. MENUCTL is opened, chained once (titles), and closed.
2. DATE10 is called to fill the screen date with century (SCDATE, top right).
3. NEWOPT runs: the starting base number defaults to 1 if zero; the file is
   positioned (SETLL) by the in-program key built from the four start values; the
   first page is loaded (LDSFLE).

### 3.3 Building the listing (NEWOPT + LDSFLE)

- NEWOPT (lines 141-162): if BSENUM = 0, set to 1. SETLL SGMBSE by the in-program key
  KEYDPT (BSENUM, SBSNUM, CATNUM, SCTNUM). Reset the file-position/record counters
  (RRN, SAVRRN), write SCRN1, clear the subfile indicators, then load the first page.
- LDSFLE (lines 166-258): restore the saved record position (SFLLOC -> SFSTRT). For up
  to SCRNSZ (30) records: READ SGMBSE forward. For each record read, build the row:
  blank SEL, clear the level indicators (31-34), blank the base name; then set the
  level indicator and base name per the record's level (see 3.4); convert the row's
  creation/updated dates (DSPDAT); WRITE SCRN2. After the read, prepare the next
  position: build the in-program key KYFOOL from the record just read and, depending
  on the active search-level state, pad the trailing key fields with 999 and SETGT so
  the next read continues forward past the current level (lines 230-251). At end of
  file (indicator 55 off) the load stops; the record position is saved back to SFSTRT
  and SAVRRN.

### 3.4 Row level display (LDSFLE lines 190-222)

| Record condition (key fields) | Indicator | Base name shown | Colour |
|---|---|---|---|
| SGBNUM > 0, SGBSBS = 0, SGBCAT = 0, SGBSCT = 0 (base level) | 31 | full short name (MOVEL SGBSNM) | yellow |
| SGBNUM > 0, SGBSBS > 0, SGBCAT = 0, SGBSCT = 0 (sub-base level) | 32 | first 8 characters | white |
| SGBNUM > 0, SGBSBS > 0, SGBCAT > 0, SGBSCT = 0 (category level) | 33 | first 8 characters | blue |
| SGBNUM > 0, SGBSBS > 0, SGBCAT > 0, SGBSCT > 0 (sub-category level) | 34 | full short name (MOVE SGBSNM) | pink |

### 3.5 Cmd 05 search-level toggle (lines 51-76)

The program captures the current change-indicator state of the four start fields as a
3-character string (indicators 22/23/24) and cycles it: '111' (all fields present) ->
'000' -> '100' (base field only) -> '110' (base + sub-base) -> '111'. After the toggle
(GOTCFG tag) the values of the levels that are not offered are zeroed (SBSNUM, CATNUM,
SCTNUM for base-only; SCTNUM where the sub-category level is not active), and indicator
02 is set so the listing is rebuilt.

### 3.6 Selection and navigation

- **Cmd 01:** return (GOTO END); the output parameters are left as the caller passed
  them.
- **Cmd 05:** toggle the offered search levels (3.5) and rebuild.
- **Field change (02):** rebuild and reload from the new start values (NEWOPT).
- **Roll-Up (03):** load the next page (LDSFLE).
- **'X':** copy the row's SGBNUM/SGBSBS/SGBCAT/SGBSCT into OUT01..OUT04 and return
  (GOTO END). A row is selectable only when its base number is greater than 0.
- **Any other non-blank mark:** the mark is blanked and the row updated; no message;
  the program stays on the listing.

### 3.7 End

END tag: SETON LR; RETRN. The caller receives the output parameters (selection made,
or the original values on Cmd 01).

---

## 4. Logical Application Structure

| Layer | Component | Role |
|---|---|---|
| Entry | SGM539CL | Menu entry; passes 5 blank defaults; no authority gate |
| Presentation | SGM539FM (SCRN1/SCRN2/SCRN3) | Search screen: start values, subfile, error/legend lines |
| Control | SGM539 main loop (START tag) | Dispatch: end / Cmd 05 / reload / page / select |
| Processing | SGM539 NEWOPT, LDSFLE | Position at the start values and load rows with level decoration |
| Processing | SGM539 DSPDAT | Row date conversion (YMD to DMY) |
| Data | MENUCTL, SGMBSE | Titles; course base master (browsed) |
| Utilities | DATE10, DAT507 | Screen date with century; date conversion |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SGM539CL, which calls SGM539 with five blank/zero defaults. There is
   no authority check.
2. SGM539 reads the titles from MENUCTL, gets the screen date (DATE10), defaults the
   starting base to 1 if blank, positions SGMBSE at the start values, and loads the
   first page: for each course base record read, the row shows the four
   classification numbers, the base name coloured by the record's level, the status,
   the finance major account, and the creation/updated dates (DMY).
3. The screen waits. A changed start value rebuilds the listing. Cmd 05 toggles the
   offered search levels and rebuilds. Roll-Up loads the next page. 'X' returns the
   row's classification to the caller; any other mark is silently cleared. Cmd 01
   returns with no selection.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option] --> B[SGM539CL: call SGM539 with blank starting values, no authority check]
    B --> C[Read titles from MENUCTL; get screen date; position at the start values, base defaults to 1]
    C --> D[Course base listing screen]
    D --> E{User action}
    E -- change start values + Enter --> F[Rebuild and reload listing] --> D
    E -- Cmd 05 --> G[Toggle offered search levels, rebuild] --> D
    E -- Roll-Up --> H[Load next page of rows] --> D
    E -- mark X + Enter --> I[Return the row classification to the caller, end]
    E -- any other mark + Enter --> J[Mark is silently cleared, stay on listing] --> D
    E -- Cmd 01 --> K[End without selection, values unchanged]
```

---

## 6. Decision Logic

| # | Decision | Condition | True Action | False Action | Source |
|---|---|---|---|---|---|
| D-01 | Cmd 01 pressed | KA indicator on | GOTO END (return, no selection) | Continue | SGM539.rpg line 49 |
| D-02 | Cmd 05 pressed | KE indicator on | Cycle the search-level state; zero inactive values; force rebuild | Continue | SGM539.rpg lines 51-76 |
| D-03 | Toggle state is all fields | Indicator string = '111' | Set to '000', rebuild | Continue cycling | SGM539.rpg lines 53-56 |
| D-04 | Toggle state is none | Indicator string = '000' | Set to '100' (base only), rebuild | Continue cycling | SGM539.rpg lines 57-60 |
| D-05 | Toggle state is base only | Indicator string = '100' | Set to '110' (base + sub-base), rebuild | Continue cycling | SGM539.rpg lines 61-64 |
| D-06 | Toggle state is base + sub-base | Indicator string = '110' | Set to '111' (all), rebuild | Continue cycling | SGM539.rpg lines 65-67 |
| D-07 | Start base blank | BSENUM = 0 | Default to 1 | Use entered value | SGM539.rpg NEWOPT lines 145-147 |
| D-08 | Start values changed | Indicator 02 on | NEWOPT (rebuild), GOTO START | Continue | SGM539.rpg lines 85-88 |
| D-09 | Roll-Up key | Indicator 03 on | LDSFLE (next page), GOTO START | Continue | SGM539.rpg lines 96-99 |
| D-10 | Subfile has rows | Indicator 51 on | Scan rows for marks | GOTO START (no detail records) | SGM539.rpg line 104 |
| D-11 | Invalid selection mark | SEL not 'X' | Blank SEL, UPDAT SCRN2 (silent) | Continue scanning | SGM539.rpg lines 113-116 |
| D-12 | Row marked X and selectable | SEL = 'X' AND SGBNUM > 0 | Copy row key to OUT01..OUT04, GOTO END | Continue scanning | SGM539.rpg lines 118-124 |
| D-13 | Row at base level | SGBNUM > 0, SGBSBS/SGBCAT/SGBSCT = 0 | Indicator 31, full name, yellow | Next level test | SGM539.rpg LDSFLE lines 190-196 |
| D-14 | Row at sub-base level | SGBNUM/SGBSBS > 0, SGBCAT/SGBSCT = 0 | Indicator 32, 8-char name, white | Next level test | SGM539.rpg LDSFLE lines 198-205 |
| D-15 | Row at category level | SGBNUM/SGBSBS/SGBCAT > 0, SGBSCT = 0 | Indicator 33, 8-char name, blue | Next level test | SGM539.rpg LDSFLE lines 207-214 |
| D-16 | Row at sub-category level | all four > 0 | Indicator 34, full name, pink | Leave name blank | SGM539.rpg LDSFLE lines 216-222 |
| D-17 | End of file | Indicator 55 off (READ failed) | Stop loading the page | Build the row, continue | SGM539.rpg LDSFLE lines 179-180, 253 |
| D-18 | Next-position padding | active search-level state | Pad trailing key fields with 999 and SETGT past the current level | -- | SGM539.rpg LDSFLE lines 235-251 |

---

## 7. State Transitions

The program is read-only; there are no persisted state changes. In-memory states:

| State | Entered By | Left By |
|---|---|---|
| Initialisation / first load | Program start | Listing displayed |
| Listing displayed | NEWOPT/LDSFLE complete | User action (end / Cmd 05 / change / page / X) |
| Search-level state: all four / base only / base + sub-base | Cmd 05 toggle | Next Cmd 05 (cycle) |
| Returning selection to caller | 'X' selection | -- (RETRN) |
| Returning without selection | Cmd 01 | -- (RETRN) |

---

## 8. Business Rules

(Full content from SGM539-Business-Rules-Wiki.md section 4.)

### BR-001: The Module Is a Picker -- It Returns the Selected Classification to the Caller

**Rule:** The program is called with five output values: base number, sub-base number,
category number, sub-category number, and a description. When the user marks a row
"X" and presses Enter, the program copies that row's four classification numbers into
the four numeric output values and returns to the caller. The description output value
is declared but is never filled by the program, so it returns unchanged (blank when
the caller passed blank, as the menu controller does).

Source: SGM539.rpg lines 25-30 (entry PLIST: PARM OUT01 30, OUT02 30, OUT03 30,
OUT04 30, IDESCR 8); lines 118-124 (SEL = 'X' and base number greater than 0: Z-ADD
SGBNUM OUT01, Z-ADD SGBSBS OUT02, Z-ADD SGBCAT OUT03, Z-ADD SGBSCT OUT04, GOTO END).
IDESC is not referenced anywhere else in the program (only the PARM declaration at
line 30).

### BR-002: The Controller Passes Blank Starting Values and Ignores the Result

**Rule:** The staged CL controller (SGM539CL) declares five variables (base, sub-base,
category, sub-category numbers and an 8-character description), all at their blank/zero
defaults, and calls SGM539 with them. The controller does not read the values back
after the call. There is no authority check, no user profile retrieval, and no message
handling in the controller.

Source: SGM539CL.clp lines 3-7 (DCL &XGBNUM 3 0, &XGBSBS 3 0, &XGBCAT 3 0, &XGBSCT 3 0,
&XGBDSC char 8), line 12 (CALL PGM(SGM539) PARM(&XGBNUM &XGBSBS &XGBCAT &XGBSCT
&XGBDSC)), line 15 (ENDPGM).

### BR-003: The Listing Browses the Course Base Master in Hierarchical Key Order

**Rule:** The listing is a forward browse of the course base master file in its
natural key order (course base number, then sub-base, then category, then
sub-category). It positions at the starting values entered on the screen and reads
records forward. Within one page load the read always steps forward; the browse is not
a free random-access search.

Source: SGM539.rpg NEWOPT line 151 (SETLL SGMBSE by the in-program key KEYDPT built
from the four start values, lines 171-175); LDSFLE line 179 (READ SGMBSE, forward
read); staged SGMBSE.pf lines 21-24 (key: SGBNUM, SGBSBS, SGBCAT, SGBSCT).

### BR-004: The Starting Base Defaults to 1 When Left Blank

**Rule:** If the starting course base number is left blank (zero), the program
treats it as 1, so the listing always opens at the first base.

Source: SGM539.rpg NEWOPT lines 145-147 (if BSENUM = 0, Z-ADD 1 BSENUM).

### BR-005: Cmd 05 Toggles Which Search Levels Are Offered

**Rule:** Cmd 05 (Toggle Selection) cycles the set of search levels shown on the
screen through three working states: all four levels (base, sub-base, category,
sub-category), base only, and base plus sub-base; pressing it again returns to all
four. When levels are switched off, their start values are zeroed and the listing is
rebuilt from the remaining levels.

Source: SGM539.rpg lines 51-76 (KE handler: the current field-change indicator state
as a 3-character string cycles '111' -> '000' -> '100' -> '110' -> '111'; at the
GOTCFG tag the values of the inactive levels are zeroed -- SBSNUM/CATNUM/SCTNUM when
only base is active, SCTNUM where the sub-category level is not active -- and
indicator 02 is set to force a rebuild); SGM539FM SCRN1 line 47 (CF05) and SCRN3
line 118 ('Cmd 05 = Toggle Selection').

### BR-006: Each Row Shows a Base Name Coloured by Its Classification Level

**Rule:** Each row displays the course base short name coloured according to the level
of the record shown: records at base level (no sub-base, category or sub-category
number) show the full short name in yellow; records at sub-base level show the first
8 characters in white; records at category level show the first 8 characters in blue;
records at sub-category level (all four numbers present) show the full short name in
pink.

Source: SGM539.rpg LDSFLE lines 190-222 (four indicator blocks 31-34 selecting level
and full/8-character display); SGM539FM SCRN2 lines 17-33 (SGBNUM/SGBSBS/SGBCAT/
SGBSCT and BSESHT colours driven by indicators 31-34: yellow, white, blue, pink).

### BR-007: The Row Also Shows Status, Finance Major Account, and Creation/Updated Dates

**Rule:** Each row additionally shows the course base status (one character, shown as
stored -- the module does not filter by status), the finance major account number, and
the creation and updated dates. The stored dates (year-month-day numbers) are
converted to day-month-year for display.

Source: SGM539.rpg DSPDAT lines 263-277 (DAT507 converts SGBCDT -> CREDTE and SGBUDT
-> UPDDTE, YMD to DMY); SGM539FM SCRN2 lines 34-37 (SGBSTS, SGBMAJ, CREDTE, UPDDTE
output fields); staged SGMBSE.pf lines 13-15, 18 (SGBSTS 'Crse Bs Status', SGBMAJ
'Finance Major Acc No', SGBCDT 'Crse Bs Created Date', SGBUDT 'Crse Bs Updated Date').

### BR-008: Only the 'X' Mark Selects; Any Other Mark Is Silently Cleared

**Rule:** Marking a row "X" and pressing Enter performs the selection (BR-001). If a
row is marked with any other value, the program blanks that mark and updates the row;
no error message is displayed and the program stays on the listing. Only rows with a
base number greater than zero can be selected.

Source: SGM539.rpg lines 113-116 (SEL not 'X': MOVE ' ' SEL; UPDAT SCRN2) and lines
118-124 (SEL = 'X' AND SGBNUM > 0: selection and GOTO END). No message table exists
in the program (no E-spec).

### BR-009: Cmd 01 Ends the Module Without Returning a Selection

**Rule:** Cmd 01 (End) returns from the program without changing the output values, so
the caller receives whatever it passed in. This is the cancel path of the picker.

Source: SGM539.rpg line 49 (KA -> GOTO END); lines 134-136 (END tag: SETON LR;
RETRN); SGM539FM SCRN1 line 44 (CF01) and SCRN3 line 112 ('Cmd 01 = End').

### BR-010: The Listing Pages at 12 Rows Per Page

**Rule:** The subfile is 25 rows with 12 rows per page; the Roll-Up keys load the next
page (up to 30 records are read per load pass). The displayed row position is tracked
by the subfile record number field.

Source: SGM539FM SCRN1 lines 42-43 (SFLSIZ(0025), SFLPAG(0012)), line 45 (ROLLUP(03)
on indicator 55), line 54 (SFLRCDNBR SFSTRT); SGM539.rpg line 32 (SCRNSZ = 30), lines
96-99 (indicator 03 -> EXSR LDSFLE), lines 169-177 (DO 1 to SCRNSZ reading forward),
line 18 (INFDS B 378 379 0 SFLLOC).

### BR-011: Changing the Start Values Rebuilds the Listing

**Rule:** When one or more of the on-screen search values change and the user presses
Enter, the listing is reset to the new starting values and rebuilt from the top.

Source: SGM539FM SCRN1 line 46 (CHANGE(02)); SGM539.rpg lines 85-88 (indicator 02 ->
EXSR NEWOPT, GOTO START).

### BR-012: The Module Is Read-Only

**Rule:** The module performs no insert, update, or delete of any course base data.
The only screen-row write is clearing an invalid selection mark (BR-008).

Source: SGM539.rpg (no UPDATE/INSERT/DELETE against SGMBSE; the only row write is
UPDAT SCRN2 at line 115 to blank an invalid mark; the file is opened IF -- input only --
line 17).

### BR-013: There Is No Authority Check in This Module

**Rule:** Neither the controller nor the program performs any authority check: there
is no call to the shared authority check (SGM580), no user profile retrieval, and no
authorised-school check. Access is controlled only by whatever the calling menu
enforces.

Source: SGM539CL.clp (no CALL other than PGM(SGM539)); SGM539.rpg (only CALLs are
DATE10 at line 39 and DAT507 at lines 264/271).

### BR-014: The Screen Header, Footer and Dates Come From Shared Tables

**Rule:** The screen header (centred system name) and footer (screen title) are read
once from the system control file. The screen date shown at top right is fetched from
the shared date utility (with century). Row dates are converted by the shared date
conversion utility.

Source: SGM539.rpg lines 34-36 (OPEN MENUCTL; CHAIN; CLOSE -- read once for titles),
lines 39-40 (CALL DATE10 to SCDATE); SGM539FM SCRN1 lines 57-61 (CTLCTR header,
'Date:'), SCRN3 line 110 (CTLSCR footer).

---

## 9. User Stories

(Full content from SGM539-User-Stories.md.)

### US-001 | Open the Course Base Enquiry Through the Menu

**As a** administration user,
**I want to** open the Course Base Enquiry from the menu,
**so that** I can look up the course base classification.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the screen opens with blank start
  values and the listing positioned at the first course base record.
- Given I open the module, then no authority check is performed and no message is
  shown before the listing appears.

**Business Rules Covered:** BR-002, BR-003, BR-013

### US-002 | Browse the Course Base Classification

**As a** administration user,
**I want to** see the course base records in hierarchical order,
**so that** I can find the base, sub-base, category and sub-category I am after.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the listing shows course base records in order of base
  number, then sub-base, then category, then sub-category, starting from the first
  record (the starting base defaults to 1).
- Given I look at a row, then I can see the base, sub-base, category and sub-category
  numbers, a base name, the base status, the finance major account number, the
  creation date, and the updated date.
- Given a row is at base level only, then its base name is shown in full in yellow; at
  sub-base level the first 8 characters in white; at category level the first 8
  characters in blue; at sub-category level the full name in pink.
- Given a record has any status, then it is listed (the module does not filter by
  status).

**Business Rules Covered:** BR-003, BR-004, BR-006, BR-007

### US-003 | Start the Search From a Classification Level

**As a** administration user,
**I want to** enter starting values for base, sub-base, category and sub-category,
**so that** I can position the listing near the classification I need.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter one or more start values and press Enter, then the listing is rebuilt
  and positioned at the matching (or nearest following) record.
- Given I leave the starting base blank, then the listing starts at base 1.

**Business Rules Covered:** BR-003, BR-004, BR-011

### US-004 | Change Which Search Levels Are Offered

**As a** administration user,
**I want to** toggle which search levels appear on the screen,
**so that** I can search at the level I need.

**Priority:** P2 -- Nice to Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 05, then the set of search levels offered cycles: all four
  (base, sub-base, category, sub-category), then base only, then base plus sub-base,
  then back to all four.
- Given a level is switched off, then its start value is cleared and the listing is
  rebuilt from the remaining levels.

**Business Rules Covered:** BR-005

### US-005 | Page Through the Listing

**As a** administration user,
**I want to** page forward through the listing,
**so that** I can review more rows than fit on one screen.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press the Roll-Up keys when the page is full, then the next page of the
  listing (12 rows per page) is loaded.
- Given the listing is rebuilt (after a change to the start values or a level toggle),
  then paging restarts from the first page.

**Business Rules Covered:** BR-010, BR-011

### US-006 | Select a Course Base for the Calling Program

**As a** administration user,
**I want to** mark a row "X" so that the calling program receives that course base's
classification,
**so that** I can choose the base for the screen that brought me here.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row "X" and press Enter, then the program returns that row's base,
  sub-base, category and sub-category numbers to the caller and ends.
- Given I mark a row with anything other than "X" and press Enter, then the mark is
  cleared silently (no message) and the listing stays open.
- Given I open the module from the menu (rather than from a calling program), then the
  selection is not used by the menu controller and the menu simply returns to its
  caller when the screen closes.

**Business Rules Covered:** BR-001, BR-008

### US-007 | End Without Selecting

**As a** administration user,
**I want to** close the screen at any time,
**so that** the calling program receives no selection.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 on the listing, then the module ends and the caller receives
  the values it passed in (no selection made).

**Business Rules Covered:** BR-009

---

## 9A. Embedded ERD (Business View)

(Full content from SGM539-ERD.md. Physical field lists come from the staged
definition SGMBSE.pf.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Availability | Key | Role in this module |
|---|---|---|---|---|
| Course Base | SGMBSE | Available (staged) | Course base + sub-base + category + sub-category number (4-level unique) | Central -- the only data file; browsed in key order from the start values; selection source |
| System Control | MENUCTL | Available (CTLSRC) | (accessed by position) | Screen header and footer text, read once at start |

This module reads exactly two files. There are no cross-file chains: the course base
record is self-contained (its name, status, finance account and audit fields are all
on the same record).

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_BASE {
        numeric CourseBaseNo PK
        numeric SubBaseNo PK
        numeric CategoryNo PK
        numeric SubCategoryNo PK
        string Description
        string ShortName
        string Status
        numeric FinanceMajorAccNo
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SYSTEM_CONTROL ||--o{ COURSE_BASE : "screen header for"
```

### 9A.3 Course Base (SGMBSE)

**Purpose:** The course base master file. One record per course base / sub-base /
category / sub-category combination. This is the record the module browses and the
user selects. Staged definition: unique file, record RSGMBSE "Course Base Master
File", keyed on course base number + sub-base number + category number +
sub-category number. Read in this module with SETLL (by the in-program 4-field key
built from the start values) and forward READ.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Base Number | SGBNUM | Numeric 3,0 | PK part 1 | Shown per row (yellow); starts at 1 when blank |
| Sub-Base Number | SGBSBS | Numeric 3,0 | PK part 2 | Shown per row (white) |
| Category Number | SGBCAT | Numeric 3,0 | PK part 3 | Shown per row (blue) |
| Sub-Category Number | SGBSCT | Numeric 3,0 | PK part 4 | Shown per row (pink) |
| Course Base Description | SGBBSD | Character 40 | -- | Not shown by this module (the row shows the short name instead) |
| Course Base Short Name | SGBSNM | Character 8 | -- | The row "Base Name"; full or 8-char truncation by level (level is always 8 here, so full = 8 chars) |
| Course Base Status | SGBSTS | Character 1 | -- | Shown as stored; not used as a filter |
| Finance Major Acc No | SGBMAJ | Numeric 4,0 | -- | Shown per row |
| Created Date | SGBCDT | Numeric 8,0 | -- | YYYYMMDD; converted to DMY for display |
| Created Time | SGBCTI | Numeric 6,0 | -- | Not used by this module |
| Created By | SGBCID | Numeric 5,0 | -- | Not used by this module |
| Updated Date | SGBUDT | Numeric 8,0 | -- | YYYYMMDD; converted to DMY for display |
| Updated Time | SGBUTI | Numeric 6,0 | -- | Not used by this module |
| Updated By | SGBUID | Numeric 5,0 | -- | Not used by this module |

### 9A.4 System Control (MENUCTL)

**Purpose:** Provides the centred system name (header) and screen title (footer).
Accessed as a single control record (chain on key 1), opened once and closed at the
start of the program.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer line (row 21) |

### 9A.5 Relationship Descriptions

There are **no data relationships in this module**. SGMBSE is a standalone master
file with no fields that reference another table, and the module performs no chains
between files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Screen | System Control | (screen) -> MENUCTL | n/a (screen header) | Confirmed | Screen header/footer text, read once at program start. |

The 4-level key (base / sub-base / category / sub-category) expresses the
**intra-record hierarchy** of the classification: a record with a zero in a lower-level
key field represents a classification at the higher level (which is how the row
colouring distinguishes the level). No separate parent/child tables exist for the
hierarchy levels.

### 9A.6 Key Design Notes

| Note | Detail |
|---|---|
| Single-file module | The module reads only SGMBSE (plus MENUCTL for titles); there are no cross-file lookups, so the per-row decoration is trivial compared with the other enquiry modules. |
| Intra-record hierarchy | The base / sub-base / category / sub-category levels are encoded as the 4-level key of one record; a zero in a lower key field means "not present at that level". |
| Picker contract | The program's output is the selected record's key values (plus an unused description parameter); no other data leaves the module. |
| Read-only module | No inserts, updates, or deletes; the only row write is clearing an invalid selection mark. |
| Dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DMY for display. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What Is Checked | What Happens if It Fails |
|---|---|---|---|---|
| V-001 | SCRN2 | Selection mark | Must be "X" (or blank) | The mark is blanked and the row updated; no message is shown; the row is not selected |
| V-002 | SCRN2 | Selectable row | The row's base number must be greater than 0 for a selection to be returned | A row with a zero base number is never selected even if marked "X" |

There is no field-level validation on the start values: a combination that does not
match a course base record simply positions the listing at the nearest following
record (SETLL key positioning).

---

## 11. Business Objects

| Business Object | Physical Representation | Used As |
|---|---|---|
| Course base record (row) | SGMBSE record | Browsed; selection source ('X') |
| Classification key | SGBNUM + SGBSBS + SGBCAT + SGBSCT | Position key; the values returned to the caller |
| Base name (by level) | SGBSNM, coloured per level | Row display |
| Base status | SGBSTS | Row display (no filter) |
| Finance major account | SGBMAJ | Row display |
| Row dates | SGBCDT / SGBUDT via DAT507 | Creation / updated date display |
| Starting values | Entry/output parameters + screen fields | Positions the listing |
| System header text | MENUCTL control record | Screen header and footer |

---

## 12. Database Analysis

### 12.1 SGMBSE -- Course Base

Unique physical file (staged), record RSGMBSE "Course Base Master File", keyed on
SGBNUM + SGBSBS + SGBCAT + SGBSCT. Opened input-only (IF). Read with SETLL (in-program
key KEYDPT built from the four start values) and forward READ; the next position is
advanced with SETGT using the in-program key KYFOOL (last-read values with 999-padding
of the trailing key fields per the active search-level state). Full field table in
9A.3.

### 12.2 MENUCTL -- System Control

Input file (UC), accessed by chain on key 1 once at program start (titles only), then
closed. Full field table in 9A.4.

### 12.3 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(The mermaid erDiagram is embedded in Section 9A.2.)

### 12.4 No other files

This module reads no other database file. There are no work files, no temporary files,
and no journal references.

---

## 13. Data Flow

1. Menu -> SGM539CL -> SGM539: five blank/zero default output parameters (the picker
   contract).
2. MENUCTL -> SGM539: centred system name (header), screen title (footer).
3. DATE10 -> SGM539: screen date with century (top right).
4. SGMBSE -> subfile: the course base records in key order from the start values.
5. DAT507 -> subfile row: creation and updated dates (YMD to DMY).
6. SGM539 -> SGM539CL -> menu: the selected row's four classification numbers (on 'X'),
   or the original values (on Cmd 01 / no selection). The description parameter always
   returns unchanged.

---

## 14. User Interface Analysis

### 14.1 SCRN1 (subfile control)

- Row 1: 'SGM539' tag (cols 2-7, white), centred system name (MENUCTL, RI); 'Date:'
  (col 65) and the screen date with date words (col 71, SCDATE, HI yellow).
- Row 2: '           Course Base Search     - ' title (RI); 'Time:' (col 65) and time
  of day (col 71, HI yellow).
- Row 4: 'Start Search at:' (col 2); 'Base' (col 20, yellow), 'Sub-Base' (col 29,
  white), 'Category' (col 42, blue), 'Sub-Category' (col 53, pink); the four input
  fields BSENUM (row 5 col 20, yellow), SBSNUM (row 5 col 29, white), CATNUM (row 5
  col 42, blue), SCTNUM (row 5 col 53, pink) -- each change-detects on indicators
  22/23/24.
- Rows 7-8: subfile column headers (UL white): 'X', 'Base', 'Sub', 'Category',
  'Category', 'Base-Name', 'Status', 'Fin Code', 'Creation Date', 'Updated Date'.
- Subfile: SFLSIZ(25)/SFLPAG(12); SFLDSP/SFLDSPCTL/SFLCLR on indicators 50/51;
  SFLRCDNBR SFSTRT.
- Keys: CF01, ROLLUP(03) on indicator 55, CHANGE(02), CF05. KEEP, BLINK, OVERLAY.

### 14.2 SCRN2 (subfile detail row, single-line)

Fields per row: Sel (checkbox, turquoise, DSPATR HI, CHECK(ER)), base number (SGBNUM,
3,0, yellow), sub-base (SGBSBS, 3,0, white), category (SGBCAT, 3,0, blue),
sub-category (SGBSCT, 3,0, pink), base name (BSESHT, 8, coloured by indicators 31-34),
status (SGBSTS, 1), finance major account (SGBMAJ, 4,0), creation date (CREDTE, 8,0,
date words, HI yellow), updated date (UPDDTE, 8,0, date words).

### 14.3 SCRN3 (overlay)

- Row 21: screen footer title (MENUCTL, white).
- Row 22: 'Cmd 01 = End' (col 2, white); 'Select with an ''X''' (col 32, white);
  'Roll Keys to Page' (col 63, blue).
- Row 23: 'Cmd 05 = Toggle Selection' (col 32, white).

Messages display at line 24 (MSGLOC(24)); CHGINPDFT(CS). (The module defines no
message table, so no program-generated messages appear.)

---

## 15. Reports

The display file is declared with the PRINT keyword, but no printer file is attached
and no report program is called. Printing of the listing is therefore not part of this
module's behaviour: Unable to determine from source code beyond the PRINT keyword
declaration.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Called Program | Purpose | Where Staged / Availability |
|---|---|---|---|
| SGM539CL | SGM539 | Launch the search (5 picker parameters) | This module |
| SGM539 | DATE10 | Screen date with century | Available (CTLSRC) |
| SGM539 | DAT507 | Row date conversion (YMD to DMY, twice per row) | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Formats | Used By |
|---|---|---|
| SGM539FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (overlay) | SGM539 |

---

## 17. Error Handling

- SGM539 defines **no message table** (no E-spec) and sends no messages. The only
  error-like behaviour is the silent clearing of an invalid selection mark (BL: the
  mark is blanked and the row updated; no indicator, no line text).
- The controller (SGM539CL) has no MONITOR and no message handling.
- File-open and read errors on MENUCTL/SGMBSE would be handled by the operating
  system's default handling: exact operator-visible behaviour is Unable to determine
  from source code (no coding controls it).
- A SETLL that does not match a record positions at the nearest following record
  (standard key-sequence behaviour); no specific handling or message exists.

---

## 18. Security

- **No CLP-level authentication:** SGM539CL performs no authority check of any kind
  (no SGM580, no GETUSR, no RTVUSRPRF).
- **No in-program authority checks** in SGM539.
- **No authorised-school check (SGM527):** the module has no school context; the
  course base classification is a global reference.
- The module is read-only; no write or delete authority is exercised on any file.
- Who is actually permitted to reach the menu option is determined by the menu
  definition, which is not staged: Unable to determine from source code.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Music School Administration menu] --> CL[SGM539CL]
    CL --> RPG[SGM539]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> F1[SGMBSE read]
    RPG --> F2[MENUCTL read]
```

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu (not staged) | -- | SGM539CL |
| 1 | SGM539CL | Menu | SGM539 |
| 2 | SGM539 | SGM539CL | DATE10, DAT507 |
| 3 | DATE10 / DAT507 | as above | -- |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CL[SGM539CL controller, no auth] --> RPG[SGM539 main search]
    RPG --> DSP1[SGM539FM display SCRN1/SCRN2/SCRN3]
    RPG --> L1[SGMBSE course base master]
    RPG --> UC[MENUCTL system control]
    RPG --> U1[DATE10]
    RPG --> U2[DAT507]
```

---

## 21. Logical Architecture

Classic OPM picker: a CL stub (no authority gate) calls an RPG program that takes
output parameters, browses a single keyed master file (SGMBSE) from user-supplied
start values, decorates each row by the record's classification level, and either
returns the selected row's key to the caller ('X') or returns unchanged (Cmd 01).
Companion date utilities supply the screen date and the row date conversions. No
partitions, no ILE boundaries, no spooled output, no cross-file lookups.

---

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 / 12.3 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Low. SGM539 is 278 lines with a GOTO-driven main loop and a single page-load
subroutine. Complexity comes from the indicator-based control (02, 03, 22-24, 31-34,
50, 51, 55, 99, KA, KE) and the indicator-string toggle arithmetic (the '111'/'100'/
'110' cycle built from *IN,22 23 24).

### 23.2 Notable Patterns

- **No authority gate at all** -- the only module in this batch (with SXM508) that has
  no SGM580/GETUSR check in the controller and none in the program.
- **Picker contract via OUT parameters** (5 parameters, 1 unused): the same screen can
  serve as a free menu enquiry or as a selection service for other programs.
- In-program KLIST keys (KEYDPT for SETLL, KYFOOL for SETGT) built from screen/record
  fields with 999-padding to advance past a hierarchy level.
- Level-based row decoration driven by indicators 31-34 (yellow/white/blue/pink).
- Keyboard-input subfile (KINFDS/INFDS, KSFILE SCRN2) for direct mark detection.
- 1986 vintage (Yuey Low), modified 07/May/2000 (TEECH, FR INV005 "Base Course
  Search").

### 23.3 Missing Documentation

- The menu definition is not staged; the menu option number, title text and any
  menu-level access control cannot be confirmed.
- The calling programs that use SGM539 as a picker are not staged; the real-world use
  of the picker contract (and of the description parameter) is Unable to determine
  from source code.
- The valid values and meaning of SGBSTS (status) are not documented in the staged
  source.

### 23.4 Commented-out / removed code

Verified against the comment column of the staged SGM539.rpg: no commented-out
functional code blocks were found (the comment lines are header annotations and
blank-comment separators; the '14' at line 20 is a line-number artefact in the
sequence area, not a comment marker). All C-spec logic lines are live.

Two points require business clarification (Unable to determine from source code):

- The 5th output parameter (IDESC, 8) is declared but never populated; whether it was
  intended to carry the selected record's short name/description is not clear from the
  source.
- Why the module has no authority check while the sibling enquiry modules gate on
  SGM580 is not clear from the source.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Availability | Access |
|---|---|---|---|
| SGM539FM | SCSRC | Available (staged) | Screen (SCRN1/SCRN2/SCRN3) |
| SGMBSE | SCSRC | Available (staged) | Read (SETLL + READ + SETGT, keyed input) |
| MENUCTL | CTLSRC | Available (CTLSRC) | Read (chain once) |

### A.2 Programs

| Program | Availability | Role |
|---|---|---|
| SGM539CL | Available (this module, staged) | Controller (no authority gate) |
| SGM539 | Available (this module, staged) | Main search/selection |
| DATE10 | Available (CTLSRC) | Screen date with century |
| DAT507 | Available (CTLSRC) | Date conversions (row dates YMD to DMY) |

### A.3 Display Files

| File | Availability | Formats |
|---|---|---|
| SGM539FM | Available (this module, staged) | SCRN1, SCRN2, SCRN3 |

### A.4 Printer Files

None.

### A.5 Summary

3 database files (all staged/available), 4 programs (SGM539, SGM539CL and 2 shared
date utilities), 1 display file, 0 printer files. No "Not found" dependencies: every
file and program used by this module has a staged definition or a confirmed
CTLSRC/SCSRC source.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM539CL.clp | 15 | 01_SOURCE_FILE\SGM539_Course_Base_Search\SGM539CL.clp |
| SGM539.rpg | 278 | 01_SOURCE_FILE\SGM539_Course_Base_Search\SGM539.rpg |
| SGM539FM.dspf | 119 | 01_SOURCE_FILE\SGM539_Course_Base_Search\SGM539FM.dspf |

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

### D.1 SGM539CL.clp

| Call Target | Purpose | Where Staged |
|---|---|---|
| SGM539 | Launch the search with 5 picker parameters | This module (staged) |

### D.2 SGM539.rpg

| Call Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Row creation/updated dates YMD to DMY (called twice per row) | Available (CTLSRC) |

No other CALL statements exist in the staged source. No authority-check call exists
in either source file.

---

*End of SGM539 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source under 01_SOURCE_FILE\SGM539_Course_Base_Search\; unprovable behaviour marked "Unable to determine from source code."*

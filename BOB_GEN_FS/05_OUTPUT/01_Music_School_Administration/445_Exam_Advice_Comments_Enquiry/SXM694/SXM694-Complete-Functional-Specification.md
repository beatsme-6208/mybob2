# SXM694 -- Exam Advice Comments Enquiry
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

The Exam Advice Comments Enquiry module (SXM694) is a search/browse/enquiry popup over
the Exam Advice Comment master (SXMCMM). For an exam code and a starting comment number
entered by the user (or an exam number pre-filled by a calling program), it lists the
exam's advice comments -- comment number, group 1, group 2, description, and status --
with a status filter (A = active, I = inactive, blank = all).

The listing supports two row actions: marking a row 'X' and pressing Enter returns the
comment's identity (exam number, comment number, group 1, group 2) through the four
program parameters to a calling exam program; marking a row 'I' opens a full detail
popup (SCRN4) showing the complete comment text, translated group and status
descriptions (via TBLF04), and the created/updated audit trail (dates converted with
DAT507, user names resolved from the School User Master).

The module has no authentication in its controller, validates the exam code and status
filter with three error messages, and performs read-only access throughout. It is a
fixed-format OPM RPG III program (created 30/12/2021, "Exam Advice Comments Enquiry";
modified 100222 to add Group1 and Group2 as part of the key, and 210321 for cursor
position at the comment number).

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM694CL.CLP | CL controller (two params, launch; no auth) | 01_SOURCE_FILE\SXM694_Exam_Advice_Comments_Enquiry\SXM694CL.CLP |
| SXM694.RPG | Main search/enquiry program (283 lines) | 01_SOURCE_FILE\SXM694_Exam_Advice_Comments_Enquiry\SXM694.RPG |
| SXM694FM.DSPF | Display file (SCRN1/SCRN2/SCRN3/SCRN4) | 01_SOURCE_FILE\SXM694_Exam_Advice_Comments_Enquiry\SXM694FM.DSPF |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| SCHUSR.pf | School User Master layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |

### 1.2 Scope

**In scope:** everything done by SXM694CL and SXM694 with the staged sources, including
the caller-entry pre-fill, the exam code / status validation, the comment listing, the
'X' selection return, and the 'I' detail popup with its translation and audit-trail
resolutions.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical/logical
file definitions of SXMCMM, SGMEXM, and SGMEXML1 (including the meanings of the group
codes and status values), the TBLF04 translation table contents, and the behaviour of
calling programs that invoke SXM694 with parameters.

---

## 2. Program Overview

### 2.1 SXM694CL -- CL Controller

The controller is minimal: it declares two numeric variables &QXCEX# and &QXCMM# (both
DEC 6, VALUE 0) and calls SXM694 with them. There is no security check and no post-call
logic. The END label exists but no GOTO targets it in the staged source. Note: the RPG
declares FOUR parameters (group 1 and group 2 were added on 100222); the CLP (written
04/01/2022) passes only two -- the group parameters are output-only in the program, so
the menu path is unaffected (flagged in Section 23.4).

### 2.2 SXM694 -- Exam Advice Comments Enquiry

A fixed-format OPM RPG program (283 lines staged). Main characteristics:

- Opens the work-station display file SXM694FM (with INFDS for the subfile position
  field SFLLOC) and the database files MENUCTL (system header), SGMEXM (Examination
  Master, keyed by exam number), SGMEXML1 (exam master logical, keyed by exam code; its
  record format RSGMEXM is renamed KRENAMEGMEXML1), SXMCMM (Exam Advice Comment
  master, keyed), SCHUSR (School User Master, keyed by user number). All database files
  are opened for input only.
- Accepts four parameters: QXCEX# (exam number, 6,0), QXCMM# (comment number, 6,0),
  QXCGP1 (group 1, 6 char), QXCGP2 (group 2, 6 char). The first two are inputs (exam
  number drives the caller-entry pre-fill) and all four are outputs on selection.
- Initialisation: chains MENUCTL once (key 1); calls DAT508 for the screen date WITH
  century (SCDATE); sets the status filter default 'A'; blanks the exam name/code. When
  the exam number parameter is non-zero, chains SGMEXM to resolve the exam name/code,
  sets indicator 23 (cursor aid), and runs NEWOPT to load the listing.
- Main loop: START writes the SCRN3 overlay and EXFMTs SCRN1; routes on the command
  keys, the change indicator, and the row marks.
- Three subroutines: NEWOPT (resolve exam code to exam number, position, clear and
  load), LDSFLE (read comment records forward with the status filter), DSPDTL (detail
  popup with TBLF04 translations, DAT507 date conversion, and SCHUSR name resolution).
- Error table ERR: three 60-character messages.

### 2.3 SXM694FM -- Display File

Four record formats:

- **SCRN1** (control record, SFLCTL of SCRN2, SFLSIZ 13 / SFLPAG 12): header 'SXM694'
  (row 1, col 3), centred system name (row 1, REFFLD from MENUCTL), 'Date:' + screen
  date (row 1), title '    Search For Exam Advice Comments     ' (row 2), 'Time:' +
  current time (row 2). Search fields: "Exam Code..................:" XXMSNM (8 chars,
  row 3 col 32, turquoise underlined) with the resolved exam name output (XXMNAM, 40
  chars, pink, row 3 col 41); "Start at Comments Number...:" XXCMM# (6-digit, row 4
  col 32, turquoise underlined, zero-suppressed); "Sel All/Active/Inactive rec:" XXCSTS
  (1 char, row 5 col 32) with help "(A-Active rec, I-Inactive rec, Blank-All)". Column
  headers rows 7-8 ("X Comments <- Group -> ... Rec" / "I # / 1 / 2 / Description /
  Sts"). Command keys: CF01 (Cmd01), ROLLUP(03) gated on N55, CHANGE(02) change
  detection. Indicators 21/22 drive highlighting of the exam code / status fields on
  validation errors; indicator 23 (set for caller entry) aids cursor positioning.
- **SCRN2** (subfile detail row, row 9): Sel (1 char, col 2, underlined, CHECK(ER));
  Comment Number (YXCMM#, 6-digit, pink, zero-suppressed, col 4); Group 1 (YXCGP1, 6
  char, yellow, col 11); Group 2 (YXCGP2, 6 char, blue, col 18); Description (YXCDSC,
  53 char, col 25); Status (YXCSTS, 1 char, red, col 79). Hidden: YXCEX# (the exam
  number).
- **SCRN3** (overlay): screen footer from System Control (row 23), command-key labels
  'Cmd 01 = End' (row 24, col 2), 'I-Enquiry Details' (row 24, col 19, blue), 'X -
  Select Code' (row 24, col 41, yellow), 'Roll Keys to Page' (row 24, col 63). ERROR
  field (60 char, row 22 col 12, red).
- **SCRN4** (detail popup, 'SXM694-2'): title 'Exam Advice Comments Enquiry -'; exam
  code/name (row 5); comment number (WXCEX# at row 6 col 39, WXCMM# at row 7 col 29,
  both under the 'Exam Comment Number' label); Group 1 + description (row 9); Group 2 +
  description (row 10); Comment Description (180 char, row 12); Status + description
  (row 16); Created Date/Time/By (row 18) and Updated Date/Time/By (row 19); footer and
  'Cmd 01 = Return' (row 23). CF01. Note: the popup's CTLCTR header field is a plain
  output field the program never sets -- it displays blank (cosmetic).

---

## 3. Functional Specification

### 3.1 SXM694CL -- Launch

SXM694CL declares &QXCEX# and &QXCMM# (DEC 6, VALUE 0) and calls SXM694 PARM(&QXCEX#
&QXCMM#). No other statements.

### 3.2 SXM694 -- Initialisation and Caller Entry

1. MENUCTL is opened, chained (key 1, the codebase-wide pattern), and closed -- system
   header/footer source.
2. DAT508 supplies the screen date with century into SCDATE (8-digit numeric, displayed
   with date separators).
3. The status filter XXCSTS is set to 'A'; the exam name (XXMNAM) and exam code
   (XXMSNM) are blanked.
4. Caller entry: when the exam number parameter (QXCEX#) is not 0, SGMEXM is chained by
   it -- when found, the exam name and code are resolved onto the screen, indicator 23
   is set (cursor aid at the comment number, added 210321), and NEWOPT loads the
   listing. When not found, nothing is pre-filled.

### 3.3 SXM694 -- Main Loop and Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (End) | Exit | Ends immediately (END: SETON LR). The parameters carry no selection value. |
| Enter (always) | Validate | Exam code validated first (BR-005), then the status filter (BR-006). SFSTRT is reset from the INFDS subfile position field (SFLLOC). |
| Enter with field changes | Reload | Change indicator 02 -> NEWOPT (re-resolve, reposition, reload). |
| Enter (no changes) | Row scan | If the subfile is not empty (N51), rows are read (READC): the FIRST row with Sel='X' returns YXCEX#->QXCEX#, YXCMM#->QXCMM#, YXCGP1->QXCGP1, YXCGP2->QXCGP2 and ends. A row with Sel='I' has its mark cleared (UPDAT) and DSPDTL opens the detail popup for it. After the scan the listing redisplays. |
| Roll-Up | (declared, unhandled) | The DSPF declares ROLLUP(03) gated on N55 and the help text says "Roll Keys to Page", but the program contains no test of indicator 03 -- no roll-up behaviour is implemented in code. |

### 3.4 SXM694 -- Validation

1. Exam code blank -> ERROR = "Exam code must be entered." (ERR,1), indicator 21, redisplay.
2. Exam code chain on SGMEXML1: found -> exam name displayed (XXMNAM = SXMNAM). Not
   found -> name blanked, ERROR = "Exam code is not valid." (ERR,2), indicator 21,
   redisplay.
3. Status filter must be blank, 'A', or 'I'; otherwise ERROR = "Status must be A, I or
   Blank." (ERR,3), indicator 22, redisplay.

### 3.5 SXM694 -- Positioning and Load (NEWOPT / LDSFLE)

NEWOPT:

1. Resets the working exam number (XXCEX# = 0) and exam name (blank).
2. When the exam code (XXMSNM) is not blank: chains SGMEXML1 -- when found, the exam
   name is displayed and the exam number is cached (XXCEX# <- the exam number field of
   the exam master record, staged as SXMNUM). When not found, nothing loads.
3. SETLL SXMCMM on the two-field key list KCMM (exam number + start comment number).
4. Resets RRN and SAVRRN to 0, sets the subfile-clear indicator (50), writes SCRN1,
   clears indicators 50/51/55, and runs LDSFLE.

LDSFLE (no page cap):

1. At the READER tag: clears indicator 55 and reads SXMCMM forward (READE on KCMM;
   indicator 55 = no more records).
2. Status filter: when XXCSTS is not blank and differs from the record's status
   (SXCSTS), the record is skipped (GOTO READER reads the next record).
3. For each kept record: indicator 51 marks "subfile has records" on the first row; RRN
   is incremented; the row fields are set -- SEL blank, YXCEX# = SXCEX#, YXCMM# =
   SXCMM#, YXCGP1 = SXCGP1, YXCGP2 = SXCGP2, YXCDSC = SXCDSC, YXCSTS = SXCSTS -- and
   the row is written (WRITESCRN2); the next record is read.
4. When the read reaches the end of the records, SFSTRT is reset to 1 and the load
   ends. The load runs to end of file in one pass -- there is no page-cap loop.

### 3.6 SXM694 -- Selection Return ('X')

The scan covers all loaded subfile rows (READC). The first row with Sel='X' returns the
four identity values through the parameters and ends the program with LR on. The 'I'
branch (detail popup) runs inside the same scan: each 'I'-marked row pops its detail
view, the mark is cleared on the row, and the scan continues.

### 3.7 SXM694 -- Detail Popup (DSPDTL / SCRN4)

For an 'I'-marked row:

1. Clears the popup's exam name/code; chains SGMEXM on the row's exam number -- when
   found, the exam name/code are displayed (best effort).
2. Chains SXMCMM on the FOUR-field key KCMM1 (exam number, comment number, group 1,
   group 2). When found, loads the popup fields: WXCEX#, WXCMM#, WXCGP1, WXCGP2,
   WXCDSC, WXCSTS.
3. Resolves the group 1 description: TBLF04 with table name 'SXCGP1' and value =
   group 1 -- when the lookup returns 'Y', the description (TBLDSC) is displayed
   (WXCG1T), otherwise blank. Same for group 2 ('SXCGP2' -> WXCG2T).
4. Resolves the status description: TBLF04 with table name 'SZSTSF' and value = the
   record's status -- 'Y' -> WXCSTT = description, else blank.
5. Audit trail: DAT507 converts the created date (SXCCDT) YMD -> DMY for WXCCDT; the
   created time (SXCCTI, as staged) and user number (SXCCID) are copied; SCHUSR is
   chained on the user number -- when found, the user name (SCHNAM) is displayed
   (WXCCIT), otherwise blank. The same for the updated date/time/by (SXCUDT / SXCUTI /
   SXCUID -> WXCUDT / WXCUTI / WXCUIT / WXCUIT).
6. SCRN4 popup loop: EXFMT SCRN4; Cmd01 -> close the popup (ENDDSP). The popup loops
   until Cmd01; the detail fields are loaded once before the loop.

---

## 4. Logical Application Structure

```
SXM694CL (CL controller -- no auth; passes exam# 0, comment# 0)
 |-- CALL SXM694 PARM(&QXCEX# &QXCMM#)     (2 of 4 declared parms; groups output-only)
 |-- SXM694 internals
      |-- Caller entry: exam# <> 0 -> chain SGMEXM, resolve name/code, ind 23, NEWOPT
      |-- SCRN1/2/3    Search fields (exam code, start comment#, status filter) + subfile
      |-- SCRN3        Overlay: footer, key help, ERROR field
      |-- Cmd01        Exit (nothing selected)
      |-- Enter        Validate exam code (ERR,1 / ERR,2) + status (ERR,3);
      |                change -> NEWOPT reload; else scan rows:
      |                  'X' -> return exam#/comment#/group1/group2, end
      |                  'I' -> clear mark, DSPDTL popup
      |-- NEWOPT       Chain SGMEXML1 (exam# cache); SETLL SXMCMM at (exam#, start#);
      |                clear + load
      |-- LDSFLE       READE SXMCMM forward; status filter skip; WRITESCRN2
      |-- DSPDTL       Chain SGMEXM (name) + SXMCMM (4-field key);
      |                TBLF04 x3 (SXCGP1 / SXCGP2 / SZSTSF descriptions);
      |                DAT507 x2 (dates YMD->DMY); CHAIN SCHUSR x2 (user names);
      |                SCRN4 popup until Cmd01
      |-- Files read
      |    |-- SXMCMM    Exam Advice Comment master (positioned sequential row source)
      |    |-- SGMEXML1  Exam master logical (chain by exam code)
      |    |-- SGMEXM    Exam master (chain by exam number)
      |    |-- SCHUSR    School User Master (chain by user number, best effort)
      |    |-- MENUCTL   System Control (header/footer)
      |-- Utilities
           |-- DAT508   Screen date with century
           |-- DAT507   Date conversion YMD -> DMY (detail popup)
           |-- TBLF04   Translation lookup (group 1 / group 2 / status descriptions)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. A caller invokes SXM694 with up to four parameters. The menu controller always
   passes exam number 0 and comment number 0 (enquiry from a blank search).
2. The program initialises (system header, screen date, status filter default 'A');
   when a non-zero exam number was passed, it pre-fills the search and loads the
   listing immediately.
3. The user enters an exam code (and optionally a start comment number and status
   filter) and presses Enter; the exam code is validated, the listing is positioned and
   loaded.
4. The user marks a row 'I' to inspect the full comment detail (popup), or 'X' and
   presses Enter to return the comment identity to the caller. Cmd01 exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Caller: menu via SXM694CL or direct program call] --> B{Exam number parameter not zero?}
    B -- no, menu path --> C[Open with blank exam code, status filter A]
    B -- yes --> D[Chain exam master by number, resolve name and code, indicator 23]
    D --> E[NEWOPT loads listing if code resolves]
    C --> F[SCRN1/SCRN2: search fields and comment listing]
    E --> F
    F --> G{User action}
    G -- Cmd01 End --> H[Program ends, nothing selected]
    G -- Enter --> I{Validate exam code and status filter}
    I -- exam code blank or invalid --> J[Message 01 or 02, indicator 21, redisplay] --> F
    I -- status not A, I or blank --> K[Message 03, indicator 22, redisplay] --> F
    I -- valid, fields changed --> L[NEWOPT reposition and reload] --> F
    I -- valid, no changes --> M{Scan loaded rows}
    M -- row marked X, first wins --> N[Return exam number, comment number, group 1, group 2, end]
    M -- row marked I --> O[Clear mark, DSPDTL detail popup SCRN4]
    O --> P{Popup Cmd01?}
    P -- no --> O
    P -- yes --> M
    M -- scan done --> F
```

---

## 6. Decision Logic

### 6.1 Exam Code Validation (Every Enter)

Blank -> message 01. Present -> chain SGMEXML1: found -> name displayed; not found ->
name blanked + message 02. Either failure sets indicator 21 and redisplays the screen;
no listing load happens on a failed validation.

### 6.2 Status Filter Validation

Only blank, 'A', or 'I' are accepted (message 03 otherwise, indicator 22). The filter
default is 'A' (set at initialisation, line 39).

### 6.3 Reload vs Row Scan

The change indicator (02) forces a NEWOPT reload (re-resolve the exam code, reposition
at the start comment number). A plain Enter with no changes runs the row scan: first
'X' wins (return + end); 'I' rows pop the detail view (mark cleared) and the scan
continues.

### 6.4 Status Filtering of Rows

During the load, each comment record is kept only when the filter is blank or equals
the record's status. The filter is applied program-side after the read, not by the key.

### 6.5 Caller Entry Decision

The exam NUMBER parameter (not the code) decides pre-fill: non-zero -> chain SGMEXM,
resolve name/code, indicator 23, immediate NEWOPT. Zero (the menu path) -> blank
screen. The group parameters are never read as inputs -- they are written only on a
successful selection.

### 6.6 Detail Chain Key

The detail popup chains SXMCMM with the full four-field key (exam number, comment
number, group 1, group 2) -- the 100222 modification made both groups part of the key.
A chain miss leaves the popup detail fields empty (the popup still opens; no message).

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Blank search | Screen open, no exam code, filter 'A' | Program start (menu path) | Valid search + Enter |
| Listing loaded | Subfile shows comment rows from the positioning point | NEWOPT after a valid search; caller entry with resolved exam number | Any user action |
| Row marked | Rows may carry 'X' (select) or 'I' (enquiry) | User keys Sel values | 'X' -> selection return; 'I' -> mark cleared + popup; reload clears the subfile |
| Detail popup open | SCRN4 shows one comment's full detail | DSPDTL for an 'I'-marked row | Cmd01 in the popup |
| Selection returned | Four identity values copied to the parameters, program ended | Selection scan finds first X row | -- |
| Program ended | Return to menu / caller | Cmd01; selection return | -- |

Screen state note: a NEWOPT reload clears the subfile (indicator 50) and rewrites rows
with blank Sel flags, so marks do not survive a reload. The 'I' mark is cleared on its
row (UPDAT) when the popup opens, so a row cannot be re-popped without re-marking.

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: The Module's Controller Performs No Authentication Check

SXM694CL contains no security call. It declares the two numeric parameters with value 0
and calls SXM694 directly. Protection depends entirely on the calling menu's controls
and IBM i object authority.

Source: SXM694CL.CLP lines 7-13.

### BR-002: The Menu Path Enters With an Empty Search and the 'A' Filter

The controller passes exam number 0; the program skips the startup exam chain and opens
with a blank exam code and the status filter pre-set to 'A' (Active records only).

Source: SXM694.RPG lines 38-48; SXM694CL.CLP lines 9-13.

### BR-003: A Non-Zero Exam Number Pre-Fills the Search

Called with a non-zero exam number, the program chains SGMEXM; when found, the exam
name and code are resolved, indicator 23 is set (cursor aid at the comment number,
added 210321), and NEWOPT loads the listing immediately.

Source: SXM694.RPG lines 42-48; modification note line 8.

### BR-004: The Controller Passes Only Two of Four Declared Parameters

The RPG declares four parameters (groups added 100222); the CLP (04/01/2022) passes
two. The groups are output-only, so the menu path is unaffected -- flagged as a latent
interface defect.

Source: SXM694.RPG lines 24-28 vs SXM694CL.CLP line 13.

### BR-005: The Exam Code Is Mandatory and Must Exist

Blank -> "Exam code must be entered." (ERR,1, indicator 21). Chained on SGMEXML1:
found -> exam name displayed; not found -> name blanked + "Exam code is not valid."
(ERR,2, indicator 21). Failures redisplay without loading.

Source: SXM694.RPG lines 59-73; error table lines 281-282.

### BR-006: The Status Filter Accepts Only A, I, or Blank

Default 'A'. Any other value raises "Status must be A, I or Blank." (ERR,3, indicator
22) and redisplays.

Source: SXM694.RPG lines 75-82, line 39; DSPF help text; error table line 283.

### BR-007: A Changed Search Reloads From the New Position

Change indicator 02 -> NEWOPT: re-resolve the exam code to the exam number, SETLL the
comment master at (exam number, start comment number), clear and reload.

Source: SXM694.RPG lines 89-92; subroutine NEWOPT lines 129-150.

### BR-008: The Listing Reads the Exam's Comments Forward From the Start Number

SETLL/READE on the two-field key list (exam number + comment number) in key order, with
the program-side status filter (blank = all). The load runs to end of file in one pass
-- no page-cap loop in the code.

Source: SXM694.RPG subroutine LDSFLE lines 154-181 (status skip lines 161-164).

### BR-009: Each Row Shows Comment Number, Groups, Description, and Status

Row fields: comment number (pink), group 1 (yellow), group 2 (blue), description (53
chars), status (red); exam number hidden. Code meanings: Unable to determine from
source code (SXMCMM and the translation tables are not staged).

Source: SXM694.RPG lines 166-175; DSPF SCRN2 lines 11-22.

### BR-010: The Subfile Holds 13 Rows, Displays 12, and Has No Roll-Up Handler

SFLSIZ 13 / SFLPAG 12; the help text says "Roll Keys to Page" but the program never
tests indicator 03. Behaviour beyond subfile capacity: Unable to determine from source
code.

Source: DSPF lines 27-28, 98; SXM694.RPG main loop (no 03 test).

### BR-011: Key 'X' Returns the Comment Identity and Ends

The scan (all loaded rows) returns the first 'X' row's exam number, comment number,
group 1, and group 2 through the parameters, then ends. Values other than 'X'/'I' are
left as-is (no clearing coded).

Source: SXM694.RPG lines 97-120 (return lines 105-110).

### BR-012: Key 'I' Opens the Detail Popup

The mark is cleared on the row (UPDAT) and DSPDTL opens SCRN4 for that comment; the
popup loops until Cmd01, then the scan continues.

Source: SXM694.RPG lines 112-116; DSPDTL lines 185-278.

### BR-013: The Detail Popup Resolves All Display Texts

Group descriptions via TBLF04 (tables 'SXCGP1', 'SXCGP2'), status description via
TBLF04 ('SZSTSF'); missing translations leave text blank. Dates converted YMD -> DMY
with DAT507; created/updated user names resolved by chaining SCHUSR (best effort). The
detail chain uses the four-field key (groups added to the key on 100222).

Source: SXM694.RPG lines 198-268 (TBLF04 lines 207-246; DAT507 lines 248-263; SCHUSR
lines 256-257, 267-268).

### BR-014: The Screen Date Comes From DAT508 With Century

DAT508 returns the screen date with century into SCDATE (8-digit numeric), displayed on
both screens. (No DATE10 in this module.)

Source: SXM694.RPG lines 34-36; DSPF lines 44-48, 114-118.

### BR-015: System Control Supplies Header and Footer

MENUCTL is chained once (key 1) at startup; CTLCTR/CTLSCR feed the listing screen
(REFFLD). The SCRN4 popup's header field is never set (displays blank -- cosmetic).

Source: SXM694.RPG lines 30-32; DSPF lines 41, 92, 112.

### BR-016: Three Error Messages in the Listing Screen's Error Field

ERR table: 01 "Exam code must be entered.", 02 "Exam code is not valid.", 03 "Status
must be A, I or Blank." Shown in the ERROR field (SCRN3, row 22, red); indicators 21/22
highlight the offending fields; indicators 21-22 clear on the next screen write.

Source: SXM694.RPG lines 19, 53-54; DSPF line 102.

### BR-017: No Write Operations Anywhere

All five database files are opened input-only (IF). The only update is clearing an 'I'
mark on a display subfile record.

Source: SXM694.RPG F-spec lines 10-17; UPDAT line 114.

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Reach the Enquiry Through the Menu

**As a** School administration user,
**I want to** open the Exam Advice Comments Enquiry from the menu,
**so that** I can look up the advice comments recorded against exams.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I select the module from the menu, then SXM694CL calls SXM694 with exam number 0
  and comment number 0 -- no user check runs inside this module.
- Given the module opens, then the exam code is blank and the status filter defaults to
  'A'.
- Given business owners assess protection: access depends on the calling menu and IBM i
  object authority only (BR-001).

**Business Rules Covered:** BR-001, BR-002, BR-004

### US-002 | List the Advice Comments of an Exam

**As a** Exam administration user,
**I want to** enter an exam code and a starting comment number and see that exam's
advice comments,
**so that** I can review what advice comments exist and their status.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I type an exam code and press Enter, then the exam name is displayed when the
  code exists and the listing loads.
- Given the exam code is blank or invalid, then message 01 or 02 is shown (indicator
  21) and the screen redisplays.
- Given the status filter, then only A, I, or blank are accepted (message 03 otherwise);
  blank lists all records.
- Given a valid search, then each row shows comment number, group 1, group 2,
  description, and status; the load reads to end of file in one pass (no page-cap code).

**Business Rules Covered:** BR-005, BR-006, BR-007, BR-008, BR-009, BR-010

### US-003 | Inspect a Comment's Full Detail

**As a** Exam administration user,
**I want to** open a full detail view of a listed comment,
**so that** I can read the complete comment text with resolved descriptions and its
audit trail.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I key 'I' on a row and press Enter, then the mark is cleared and the SCRN4
  popup opens.
- Given the popup, then it shows exam code/name, comment number, group 1/2 +
  descriptions, the full description, status + description, and created/updated
  date/time/by.
- Given Cmd01 in the popup, then only the popup closes and the listing continues.

**Business Rules Covered:** BR-012, BR-013, BR-014

### US-004 | Select a Comment for a Calling Program

**As a** Exam administration user working inside another exam program,
**I want to** pick a comment row from this search screen,
**so that** the calling program receives the comment's identity.

**Priority:** P1 -- Should Have | **Confidence:** High (calling programs out of scope)

**Acceptance Criteria**

- Given I key 'X' on a row and press Enter, then the first marked row's exam number,
  comment number, group 1, and group 2 are returned and the module ends.
- Given I mark more than one row, then only the top-most is returned.
- Given I press Enter with no marks, then the list redisplays.

**Business Rules Covered:** BR-011

### US-005 | Enter Pre-Filled From a Calling Exam Program

**As a** Calling exam program's user,
**I want** the enquiry to open pre-filled when my program passes an exam number,
**so that** I land directly on that exam's comments.

**Priority:** P2 -- Could Have | **Confidence:** High (callers out of scope)

**Acceptance Criteria**

- Given a non-zero exam number parameter, then the exam master is chained, the name and
  code are resolved, indicator 23 is set, and the listing loads immediately.

**Business Rules Covered:** BR-003

### US-006 | Exit the Enquiry

**As a** Exam administration user,
**I want to** close the enquiry at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd01 (End), then the module closes and no selection value is returned.

**Business Rules Covered:** BR-011 (end path)

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Advice Comments Enquiry (SXM694CL / SXM694)
> **Physical Files:** SXMCMM, SGMEXM, SGMEXML1, SCHUSR, MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Advice Comment | SXMCMM | SCSRC | Exam number + comment number + group 1 + group 2 (field names not staged; four-field key proven by the detail chain and the 100222 note) | Central -- one subfile row per comment record |
| Examination Master (logical) | SGMEXML1 | SCSRC | Exam code (8 chars) | Validates the exam code; resolves the exam name; supplies the exam number |
| Examination Master | SGMEXM | SCSRC | Exam number (numeric) | Chains by exam number (caller pre-fill; detail popup name) |
| School User Master | SCHUSR | SCSRC | User number (SCHNUM, 5,0) | Resolves created-by / updated-by names (best effort) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_ADVICE_COMMENT {
        numeric ExamNumberKey
        numeric CommentNumberKey
        string Group1Key
        string Group2Key
        string CommentDescription
        string CommentStatus
        date CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        date UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamCode
        string ExamName
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_ADVICE_COMMENT }o--|| EXAM_MASTER : "belongs to exam"
    EXAM_ADVICE_COMMENT }o--o| SCHOOL_USER : "created by"
    EXAM_ADVICE_COMMENT }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAM_ADVICE_COMMENT : "screen header for"
```

> **Rendering note:** EXAM_ADVICE_COMMENT reaches SCHOOL_USER twice (created-by and
> updated-by). The comment key field names are not staged; the key shown is the
> program-side evidence (two-field listing key list; four-field detail chain key).

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Advice Comment (SXMCMM)

The central data store: advice comments attached to an exam, keyed by exam number +
comment number + group 1 + group 2. Read-only: positioned at (exam number, start
comment number) and read forward for the listing; chained by the full four-field key
for the detail popup. Gap: file source not staged; physical key field names and code
meanings: Unable to determine from source code. Full layout: Unable to determine from
source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number (key) | (program field SXCEX#) | Numeric 6,0 | Key part 1 (inferred) | Returned on selection; chains SGMEXM |
| Comment Number (key) | (program field SXCMM#) | Numeric 6,0 | Key part 2 (inferred) | Listing column; positioning point |
| Group 1 (key) | SXCGP1 | Character 6 | Key part 3 (inferred) | TBLF04 'SXCGP1' translation |
| Group 2 (key) | SXCGP2 | Character 6 | Key part 4 (inferred) | TBLF04 'SXCGP2' translation |
| Comment Description | SXCDSC | Character (inferred 180) | -- | 53 chars in the row, 180 in the popup |
| Comment Status | SXCSTS | Character 1 | -- | A/I per help text; TBLF04 'SZSTSF' translation |
| Created Date | SXCCDT | Numeric 8,0 (YMD) | -- | DAT507 YMD -> DMY for display |
| Created Time | SXCCTI (as staged) | Numeric 6,0 | -- | HH:MM:SS |
| Created By | SXCCID | Numeric 5,0 | -- | SCHUSR name resolution |
| Updated Date | SXCUDT | Numeric 8,0 (YMD) | -- | DAT507 YMD -> DMY for display |
| Updated Time | SXCUTI (as staged) | Numeric 6,0 | -- | HH:MM:SS |
| Updated By | SXCUID | Numeric 5,0 | -- | SCHUSR name resolution |

#### 9A.3.2 Examination Master (SGMEXML1 logical over SGMEXM)

Register of examinations; read-only. SGMEXML1 (record format renamed KRENAMEGMEXML1)
validates the exam code and supplies the exam name; SGMEXM is chained by exam number
(caller pre-fill, detail popup). Gap: neither file source is staged. Full layout:
Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (staged as SXMNUM in the NEWOPT move) | Numeric 6,0 | PK of SGMEXM (inferred) | Feeds the comment positioning key |
| Exam Code | SXMSNM | Character 8 | PK of SGMEXML1 (inferred) | The search field |
| Exam Name | SXMNAM | Character (inferred 40) | -- | Search field display + popup |

#### 9A.3.3 School User Master (SCHUSR)

Register of system users; read-only. Chained by user number for the audit-trail names
(best effort). Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (record format RSCHUSR,
key SCHNUM).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK; chain key (SXCCID / SXCUID) |
| User Name | SCHNAM | Character 30 | Created By / Updated By name |

#### 9A.3.4 System Control (MENUCTL)

Screen header/footer source. Chained once (key 1) at startup. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 (REFFLD on SCRN1) |
| Screen Title | CTLSCR | Character 78 | Footer at SCRN3 row 23 |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | Exam Advice Comment | Examination Master | SXMCMM -> SGMEXM | Many-to-one (by exam number) | The exam master drives the search: the entered exam code resolves to an exam number, which positions the comment read. |
| R-002 | Exam Advice Comment | School User Master | SXMCMM -> SCHUSR | Many-to-one, read-only, best effort (x2) | Created-by / updated-by numbers resolve to names; missing references leave blanks. |
| R-003 | Exam Advice Comment | System Control | SXMCMM -> MENUCTL | n/a (screen header) | Header/footer text read once at startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Four-field comment key | Detail chain uses exam number + comment number + group 1 + group 2 (100222: "Add Group1 & Group2 as part of key"); the listing key list uses the first two fields. |
| Position-and-read-forward | SETLL at (exam number, start comment number), READE forward, program-side status filter. |
| No page cap | LDSFLE reads to end of file in one pass; subfile 13 rows / 12 per page. |
| Two row actions | 'X' = select (four-value return + end); 'I' = enquiry (mark cleared, popup). |
| Best-effort lookups | SGMEXM, SCHUSR, and TBLF04 all degrade silently to blank fields. |
| Date utilities | DAT508 (screen date with century); DAT507 (YMD -> DMY in the popup). No DATE10. |

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | Exam code (XXMSNM) | Non-blank, then exists on the exam master logical (SGMEXML1) | "Exam code must be entered." (01) / "Exam code is not valid." (02), indicator 21 |
| V-002 | Status filter (XXCSTS) | Value in {blank, A, I} | "Status must be A, I or Blank." (03), indicator 22 |
| V-003 | Sel column (SCRN2) | CHECK(ER) on the Sel field (DSPF-enforced) | Device-level error indicator |

No other validation exists. The comment master, exam master, SCHUSR, and TBLF04 are
read as-is; failed lookups degrade silently (blank fields).

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Search | Exam code + start comment number + status filter (default 'A') | Edited on screen; drives every load |
| Exam Identity | The resolved exam number + name/code from the exam master | Cached per load; returned on selection |
| Comment Row | One listed advice comment (number, groups, description, status) with the hidden exam number | Loaded during the load pass; marks live on the row |
| Selection | The 'X' mark identifying the comment to return | Survives until reload or program end |
| Detail View | The SCRN4 popup state for one comment | Opens per 'I' mark; closes on Cmd01 |
| Return Identity | Exam number + comment number + group 1 + group 2 carried out through the parameters | Set on the first X-marked row; consumed by the caller |

---

## 12. Database Analysis

### 12.1 SXMCMM -- Exam Advice Comment

Opened read-only (IF, keyed). Positioned with SETLL on the two-field key list (exam
number + comment number) and read forward with READE; chained by the full four-field
key (exam number, comment number, group 1, group 2) for the detail popup. Fields used:
comment number, group 1, group 2, description, status, created/updated date/time/by.
File definition not staged: full layout Unable to determine from source code.

### 12.2 SGMEXML1 -- Examination Master (logical)

Opened read-only (IF, keyed; record format RSGMEXM renamed KRENAMEGMEXML1). Chained on
the exam code for validation and name display. Fields used: exam code (SXMSNM), exam
name (SXMNAM), exam number (staged as SXMNUM). File definition not staged.

### 12.3 SGMEXM -- Examination Master

Opened read-only (IF, keyed). Chained by exam number: at startup when the caller passes
a non-zero number, and in DSPDTL for the popup's exam name. File definition not staged.

### 12.4 SCHUSR -- School User Master

Opened read-only (IF, keyed). Chained by user number (5,0) to resolve the created-by /
updated-by names (best effort). Staged at `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`
(record format RSCHUSR, key SCHNUM, name field SCHNAM 30).

### 12.5 MENUCTL -- System Control

Single control record (chain on key 1) for the header (CTLCTR) and footer (CTLSCR).
Staged at `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_ADVICE_COMMENT {
        numeric ExamNumberKey
        numeric CommentNumberKey
        string Group1Key
        string Group2Key
        string CommentDescription
        string CommentStatus
        date CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        date UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamCode
        string ExamName
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_ADVICE_COMMENT }o--|| EXAM_MASTER : "belongs to exam"
    EXAM_ADVICE_COMMENT }o--o| SCHOOL_USER : "created by"
    EXAM_ADVICE_COMMENT }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAM_ADVICE_COMMENT : "screen header for"
```

---

## 13. Data Flow

```
Caller (menu via SXM694CL, or direct program call)
  |  4 parameters: exam number, comment number, group 1, group 2
  |  (menu passes 0, 0; groups are output-only)
  v
SXM694 initialisation
  |-- read: MENUCTL chain (header/footer)
  |-- call: DAT508 -> SCDATE (screen date with century)
  |-- filter default 'A'; exam name/code blanked
  |-- exam# <> 0 -> chain SGMEXM -> name/code resolved, ind 23, NEWOPT
  v
NEWOPT (on valid search or caller entry)
  |-- read: SGMEXML1 chain on exam code -> XXMNAM name, XXCEX# exam number
  |-- SETLL SXMCMM at (exam#, start comment#); clear subfile
  v
LDSFLE (single pass to end of file)
  |-- read: SXMCMM READE forward
  |    |-- status filter: skip unless blank or record status matches
  |    |-- copy SXCMM#/SXCGP1/SXCGP2/SXCDSC/SXCSTS + hidden SXCEX#
  |    |-- write SCRN2 row (Sel cleared)
  v
User action
  |-- Cmd01 -> end, nothing selected
  |-- change -> NEWOPT reload
  |-- Enter -> validate exam code (SGMEXML1) + status filter;
  |            scan rows (READC):
  |              'X' first -> QXCEX#/QXCMM#/QXCGP1/QXCGP2 returned, end
  |              'I' -> clear mark, DSPDTL:
  |                     chain SGMEXM (name) + SXMCMM 4-field key (detail)
  |                     call TBLF04 x3 (SXCGP1 / SXCGP2 / SZSTSF descriptions)
  |                     call DAT507 x2 (dates YMD -> DMY)
  |                     chain SCHUSR x2 (created/updated by names)
  |                     SCRN4 popup until Cmd01
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SXM694FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,3 | 'SXM694' | Text | Program id |
| 1,18 | Centred system name (CTLCTR, REFFLD MENUCTL) | Output | System branding |
| 1,65 | 'Date:' + screen date (yellow, '  /  /    ' separators) | Output (DAT508) | Screen date with century |
| 2,18 | Title '    Search For Exam Advice Comments     ' | Text | Screen purpose |
| 2,65 | 'Time:' + current time | Output | Current time |
| 3,3 | 'Exam Code..................:' label | Text | Exam prompt |
| 3,32 | Exam code (XXMSNM) | Input, 8 chars, turquoise underlined | Search key; highlighted (RI) under indicator 21 on error |
| 3,41 | Resolved exam name (XXMNAM) | Output, 40 chars, pink | From the exam master (blank when not found) |
| 4,3 | 'Start at Comments Number...:' label | Text | Positioning prompt |
| 4,32 | Start comment number (XXCMM#) | Input, 6-digit, turquoise underlined, zero-suppressed | Positioning point; indicator 23 cursor aid for caller entry |
| 5,3 | 'Sel All/Active/Inactive rec:' label | Text | Filter prompt |
| 5,32 | Status filter (XXCSTS) | Input, 1 char | A / I / blank; highlighted under indicator 22 on error |
| 5,39 | '(A-Active rec, I-Inactive rec, Blank-All)' | Text | Filter help |
| 7,2 | Group header 'X Comments <- Group -> ... Rec' | Text | Column groups |
| 8,2 | Column headers 'I # / 1 / 2 / Description / Sts' | Text | Column titles |

### 14.2 SCRN2 -- Subfile Detail Row

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 9,2 | Sel | Input, 1 char, underlined, CHECK(ER) | 'X' = select, 'I' = enquiry details |
| 9,4 | Comment Number (YXCMM#) | Output, 6-digit, pink, zero-suppressed | From the comment master |
| 9,11 | Group 1 (YXCGP1) | Output, 6 char, yellow | From the comment master |
| 9,18 | Group 2 (YXCGP2) | Output, 6 char, blue | From the comment master |
| 9,25 | Description (YXCDSC) | Output, 53 chars | From the comment master |
| 9,79 | Status (YXCSTS) | Output, 1 char, red | From the comment master |
| (hidden) | YXCEX# | Hidden | The exam number returned on selection |

### 14.3 SCRN3 -- Overlay

| Position | Item | Business meaning |
|---|---|---|
| 22,12 | ERROR (60 char, red) | Validation messages (01/02/03) |
| 23,2 | Screen footer (CTLSCR, System Control) | Standard footer |
| 24,2 | 'Cmd 01 = End' | Exit |
| 24,19 | 'I-Enquiry Details' (blue) | Detail popup help |
| 24,41 | 'X - Select Code' (yellow) | Selection help |
| 24,63 | 'Roll Keys to Page' | Browse help (no roll-up handler in code) |

### 14.4 SCRN4 -- Detail Popup ('SXM694-2')

| Position | Item | Business meaning |
|---|---|---|
| 1,18 | CTLCTR (plain output, never set) | Header shows blank (cosmetic) |
| 2,18 | Title 'Exam Advice Comments Enquiry -' | Popup purpose |
| 5,29 / 5,39 | Exam code / name (WXMSNM / WXMNAM) | Resolved via SGMEXM chain |
| 6,39 / 7,29 | WXCEX# / WXCMM# (blue, zero-suppressed) | Comment identity under 'Exam Comment Number' |
| 9,29 / 9,40 | Group 1 + description (WXCGP1 / WXCG1T) | TBLF04 'SXCGP1' translation |
| 10,29 / 10,40 | Group 2 + description (WXCGP2 / WXCG2T) | TBLF04 'SXCGP2' translation |
| 12,1 | Comment Description (WXCDSC, 180 chars) | Full comment text |
| 16,28 / 16,33 | Status + description (WXCSTS / WXCSTT) | TBLF04 'SZSTSF' translation |
| 18,25-51 | Created Date / Time / ID / name | DAT507 conversion; SCHUSR name |
| 19,25-51 | Updated Date / Time / ID / name | DAT507 conversion; SCHUSR name |
| 22,2 / 23,2 | Footer / 'Cmd 01 = Return' | Standard footer and exit |

---

## 15. Reports

None. The module produces no printed or spooled output.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SXM694CL | Menu | Controller (launch; no auth) | This module |
| SXM694 | SXM694CL / calling screens | Main search/enquiry program | This module |
| DAT508 | SXM694 | Screen date with century | Available |
| DAT507 | SXM694 | Date conversion YMD -> DMY (detail popup) | Available (CTLSRC) |
| TBLF04 | SXM694 | Translation lookup (group 1 / group 2 / status descriptions) | Available (MMSRC) |

No other programs are called.

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SXM694FM | SCRN1 (control), SCRN2 (subfile row), SCRN3 (overlay), SCRN4 (detail popup) | Search fields, comment listing, footer/help, detail view |

---

## 17. Error Handling

The module defines three error messages in the ERR table (60-char entries):

| No. | Message | Raised when | Indicator |
|---|---|---|---|
| 01 | Exam code must be entered. | The exam code is blank on Enter | 21 |
| 02 | Exam code is not valid. | The exam code does not exist on the exam master logical | 21 |
| 03 | Status must be A, I or Blank. | The status filter holds another value | 22 |

Messages display in the ERROR field (SCRN3, row 22, red); indicators 21/22 highlight
the offending search fields and clear on the next screen write. File-level or
message-queue errors would fall through to the operating system default handling:
Unable to determine from source code (no monitoring is coded in the program). All
reference lookups (exam master, SCHUSR, TBLF04) degrade silently to blank fields.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | NONE in this module. SXM694CL performs no security check; it passes zeros and calls SXM694 directly. |
| Access level | Not applicable inside the module; relies on the calling menu and IBM i object authority |
| Write authority | None -- the module only reads (the only UPDAT is on a display subfile record) |
| Row actions | 'X' returns identity to the caller; 'I' opens a read-only detail popup |
| Data exposure | The exam's comment set is browsable from the positioning point with no per-user filtering |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SXM694CL, no auth]
    CALLER[Calling exam screens, selection mode] --> MAIN[SXM694 main program]
    CLP --> MAIN
    MAIN --> DAT508[DAT508 screen date with century]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN --> TBLF04[TBLF04 translation lookup]
    MAIN -->|read| SXMCMM[(SXMCMM advice comments)]
    MAIN -->|read| SGMEXML1[(SGMEXML1 exam master logical)]
    MAIN -->|read| SGMEXM[(SGMEXM exam master)]
    MAIN -->|read| SCHUSR[(SCHUSR school users)]
    MAIN -->|read| MENUCTL[(MENUCTL system control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu / calling screens | 0 |
| 1 | SXM694CL -> SXM694 (or SXM694 directly) | 1 |
| 2 | DAT508, DAT507, TBLF04 | 2 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SXM694FM screen file] --> RPG[SXM694]
    CLP[SXM694CL] --> RPG
    RPG --> SXMCMM[SXMCMM not staged]
    RPG --> SGMEXML1[SGMEXML1 not staged]
    RPG --> SGMEXM[SGMEXM not staged]
    RPG --> SCHUSR[SCHUSR]
    RPG --> MENUCTL[MENUCTL]
    RPG --> UTILS[DAT508, DAT507, TBLF04]
```

Dependencies not available in staging: SXMCMM, SGMEXML1, and SGMEXM file definitions
(marked Not found).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III; files and
  programs referenced by simple name without library qualification.
- **Screen processing:** classic work-station display file with EXFMT-driven main loop,
  command-key routing, and change detection; subfile SFLSIZ 13 / SFLPAG 12; a second
  popup format (SCRN4) with its own EXFMT loop inside DSPDTL.
- **Data access:** one positioned sequential read (comment master), three chain types
  (exam code logical, exam number master, user master), plus three TBLF04 translation
  calls per detail popup. No write operations.
- **Controller pattern:** a minimal pass-through CLP; all behaviour lives in the RPG.
- **Parameter contract:** four parameters (exam number, comment number, group 1, group
  2); the first two are inputs (exam number drives caller pre-fill), all four are
  outputs on selection. The menu controller passes only two.
- **Error model:** three-message ERR table displayed in the overlay ERROR field;
  reference lookups degrade silently.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including validation, selection return, and detail popup |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu/caller through controller to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A.2 / 12.6 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: one search screen, one detail popup, three subroutines (NEWOPT, LDSFLE,
  DSPDTL), a positioned sequential read, and a selection scan with an embedded popup
  loop. The staged RPG is 283 lines.
- Control flow is tag/goto based (START, READER, SCR04, END, ENDDSP), typical of OPM
  RPG III.

### 23.2 Notable Patterns

- Caller entry via the exam NUMBER parameter: non-zero -> chain SGMEXM, resolve,
  indicator 23, immediate load. The menu path (zeros) opens blank.
- Four-field comment key: the 100222 modification ("Add Group1 & Group2 as part of
  key") added QXCGP1/QXCGP2 to the parameter list and the KCMM1 detail chain; the
  listing key list (KCMM) kept the first two fields.
- Position-and-read-forward with a program-side status filter (skip via GOTO READER).
- Two row marks with different semantics: 'X' (return + end) and 'I' (popup, mark
  cleared, scan continues) -- handled in one READC pass.
- Best-effort resolutions everywhere: SGMEXM name, SCHUSR user names, TBLF04
  descriptions -- all blank-on-miss with no branching errors.
- INFDS usage: the program reads SFLLOC (subfile position field) from the INFDS to
  reset SFSTRT on each screen refresh (line 84); LDSFLE resets SFSTRT to 1 at the end
  of the load.
- Record-format rename: the SGMEXML1 logical's record format RSGMEXM is renamed
  KRENAMEGMEXML1 in the F-spec (plumbing detail; the layout is the exam master).
- DAT508 (not DATE10) supplies the screen date with century -- a different date
  utility from the sibling enquiry screens.

### 23.3 Missing Documentation

- SXMCMM, SGMEXM, and SGMEXML1 file definitions not staged; key definitions, full
  layouts, and the meanings of the group codes and status values cannot be confirmed.
- TBLF04 table contents (SXCGP1 / SXCGP2 / SZSTSF) not staged.
- Calling screens that invoke SXM694 with parameters are out of scope.

### 23.4 Commented-out / Removed Code and Latent Defects

- **No functional code is commented out in the staged source.** All handlers (Cmd01,
  validation, reload, selection scan, popup, load loops) are fully active.
- **Controller parameter mismatch:** SXM694CL passes 2 of the 4 parameters SXM694
  declares (groups added 100222; CLP written 04/01/2022 and never updated). The group
  parameters are output-only in the program, so the menu path is unaffected; any future
  input use of those slots on the menu path would read undefined values. Flagged.
- **No roll-up handler:** the DSPF declares ROLLUP(03) (gated on N55) and the help text
  says "Roll Keys to Page", but the main loop never tests indicator 03 -- paging is not
  implemented. Combined with the uncapped load (SFLSIZ 13), behaviour beyond 13 loaded
  rows is Unable to determine from source code.
- **Unused fields:** RRN is incremented during the load but never read; SAVRRN is
  zeroed and never used (residue from the sibling scan pattern that chained
  RRN 1..SAVRRN -- this module scans with READC instead).
- **No Sel clearing for unknown values:** unlike sibling search programs, values other
  than 'X' and 'I' are neither returned nor cleared on the row.
- **SCRN4 header never set:** the popup's CTLCTR field is a plain output field the
  program never populates -- the popup header displays blank (cosmetic).
- **Garbled Cmd01 test factor:** the conditional GOTO factors for Cmd01 (lines 57, 274)
  appear garbled in staging ("KA"); CF01 is declared on both screens and the RPG
  comments read "Cmd 01 = Return", so the intent (exit on Cmd01) is unambiguous.
- **Sequence-area residue:** several lines carry stray characters in the leading
  sequence-number area (e.g. lines 1-3, 27-28, 34, 46, 50, 122, 126, 134, 156,
  190-191, 270). In OPM fixed-format RPG the sequence area is ignored; a line is a
  comment only when column 7 holds a star or dash. These markers have no effect on
  behaviour.
- **Unused END label in SXM694CL.CLP:** the controller's `END: ENDPGM` label has no GOTO
  target in the staged source.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SXMCMM | Read (IF, SETLL/READE + chain) | Not found | Central entity; definition not staged |
| SGMEXML1 | Read (IF, chain) | Not found | Exam master logical; definition not staged |
| SGMEXM | Read (IF, chain) | Not found | Exam master; definition not staged |
| SCHUSR | Read (IF, chain) | Available | Staged in _SUBPROGRAMS\SCHUSR.pf |
| MENUCTL | Read (IF) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM694CL | Controller | This module |
| SXM694 | Main program | This module |
| DAT508 | Screen date with century | Available (staged: _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | Date conversion YMD -> DMY | Available (CTLSRC) |
| TBLF04 | Translation lookup | Available (MMSRC; staged copy _SUBPROGRAMS\TBLF04.rpg) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM694FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SXM694) | -- |

### A.5 Summary

5 database files (2 available: SCHUSR, MENUCTL; 3 not found: SXMCMM, SGMEXML1, SGMEXM).
5 programs in the call map (all available -- 2 are this module, 3 are shared utilities).
1 display file (staged). No printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM694CL.CLP | 15 | 01_SOURCE_FILE\SXM694_Exam_Advice_Comments_Enquiry\SXM694CL.CLP |
| SXM694.RPG | 283 | 01_SOURCE_FILE\SXM694_Exam_Advice_Comments_Enquiry\SXM694.RPG |
| SXM694FM.DSPF | 169 | 01_SOURCE_FILE\SXM694_Exam_Advice_Comments_Enquiry\SXM694FM.DSPF |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| SCHUSR.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SXM694CL (1 called program)

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM694 | Main program (parms: exam number 0, comment number 0; 2 of 4 declared parms) | This module |

### D.2 SXM694 (3 called programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DAT508 | Screen date with century | 35 | Available |
| TBLF04 | Translation lookups (SXCGP1, SXCGP2, SZSTSF) | 211, 224, 236 | Available (MMSRC) |
| DAT507 | Date conversion YMD -> DMY (created / updated dates) | 248, 259 | Available (CTLSRC) |

### D.3 Summary Statistics

- Total CALL sites in SXM694: 6 (DAT508 x1, TBLF04 x3, DAT507 x2); 3 distinct programs.
- Total database files opened by SXM694: 5 (all read-only).
- Total subroutines: 3 (NEWOPT, LDSFLE, DSPDTL).
- Error messages: 3 defined (ERR table).

---

*End of SXM694 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: SXM694CL.CLP, SXM694.RPG, SXM694FM.DSPF plus staged reference layouts MENUCTL.pf and SCHUSR.pf*
*Document standard: Business View v2 | December 2026*
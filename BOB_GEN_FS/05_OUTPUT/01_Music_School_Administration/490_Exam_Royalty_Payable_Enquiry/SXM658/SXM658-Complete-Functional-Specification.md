# SXM658 -- Exam Royalty Payable Enquiry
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

The Exam Royalty Payable Enquiry module (SXM658, S No S490; the same program is also
issued as S490) is a search/browse listing over the Exam Royalty file (SXMRYT), grouped
by exam grade. The controller (SXM658CL) runs the shared SGM580 security check (group
'SCH', program 'SXM658', minimum level 1) and then calls SXM658 with grade code 0,
effective date 0, and flag 'I' (enquiry mode). A calling program may instead pass flag
'M' (call-by-method mode), which enables the 'X' selection action that returns the
selected grade number and effective date through the parameters.

The listing reads the Exam Grade Master Listing file (SGMGRDL1) in sequence from the
optional "Start from Exam Grade" code and, for each grade, reads its royalty records
(SXMRYT) in sequence. Each row shows the grade description, syllabus, royalty start/end
dates, charge type, rate, and currency. A Record Status filter (A = Active, I =
Inactive, blank = All) compares each record's date range against the session's system
date (resolved once at startup via DAT508/DAT507): under 'A' expired records (end date
before today) are hidden -- the not-yet-started check is commented out in the staged
source (marker 22036); under 'I' records currently in effect are hidden.

Row actions: 'I' opens the full-detail popup ("Exam Royalty Payable Detail", SCRN4)
with the complete royalty record, charge-type description (via TBLF04), and the
create/update audit trail (user names resolved from SCHUSR); 'X' (method mode only)
returns the grade number and effective date and ends. The module writes nothing to the
database. One error message exists: an invalid record-status character.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM658CL.CLP | CL controller (SGM580 check + launch) | 01_SOURCE_FILE\SXM658_Exam_Royalty_Payable_Enquiry\SXM658CL.CLP |
| SXM658.RPG | Main enquiry program (276 lines staged) | 01_SOURCE_FILE\SXM658_Exam_Royalty_Payable_Enquiry\SXM658.RPG |
| SXM658FM.DSPF | Display file (SCRN1/SCRN2/SCRN3/SCRN4) | 01_SOURCE_FILE\SXM658_Exam_Royalty_Payable_Enquiry\SXM658FM.DSPF |
| SCHUSR.pf / MENUCTL.pf / DAT508.rpg / TBLF04.rpg | Reference files | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### 1.2 Scope

**In scope:** everything done by SXM658CL and SXM658 with the staged sources, including
the security gate, the mode handling (I/M), the status filter, the grade-driven listing
load, and the I/X row actions with the detail popup.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical/logical
file definitions of SXMRYT, SGMGRDL1, and SGMGRD; and the handling inside any calling
program that passes flag 'M'.

---

## 2. Program Overview

### 2.1 SXM658CL -- CL Controller

The controller declares a set of variables (only GRN, EFFDT, FLAG, and the security
variables are used): &GRN (DEC 6, VALUE 0), &EFFDT (DEC 8, VALUE 0), &FLAG (CHAR 1,
VALUE 'I'), &MINLVL (DEC 1, VALUE 1), &PRGNM (CHAR 8, VALUE 'SXM658'), plus &ASUSR,
&INNBR, &USRLVL, &CANCOD, &STRNUM, &SPELVL for the security call. It retrieves the
running user profile (RTVUSRPRF), calls SGM580 with group 'SCH', and gates on
&CANCOD = 'OK'; then calls SXM658 PARM(&GRN &EFFDT &FLAG) (0, 0, 'I').

### 2.2 SXM658 -- Exam Royalty Payable Enquiry

A fixed-format OPM RPG program (276 lines staged; header records creation 26/10/2015 by
TAYLH, Yamaha Req "Exam Royalty Payable Enquiry"). Main characteristics:

- Opens the work-station display file SXM658FM (with INFDS for the subfile record
  number) and four database files, all input-only: MENUCTL, SCHUSR, SGMGRD, SGMGRDL1
  (with renamed record format), SXMRYT.
- Accepts three parameters: QXMGNU (6-digit grade number, output on selection), QXYEDT
  (8-digit effective date, output on selection), QFLG ('I' or 'M').
- Flag 'M' sets indicator 11 ("CallByMtd") enabling the 'X' selection action.
- Startup: chains MENUCTL; DAT508 supplies the screen date with century; DAT507
  converts it to YMD numeric (SYSDT8) for status comparisons; status filter WSTS = 'A'.
- Main loop (EXFMT on SCRN1 with subfile SCRN2, SFLSIZ 14 / SFLPAG 13) routing on
  Cmd01 (KA), change (02), the WSTS validation, and the selection scan.
- Two subroutines: NEWOPT (resolve the entered grade code's number for display, SETLL
  SGMGRDL1 at the code, clear subfile, first page load) and LDSFLE (read grades
  forward; per grade read royalty records forward with the A/I/blank status filter;
  DAT507 date conversions; write rows).
- One detail subroutine: DSPDTL ('I' rows) -- chain SXMRYT on grade + date, resolve
  grade description from SGMGRD, charge-type description via TBLF04, level/syllabus/
  rate/currency, create/update audit ids and names (SCHUSR), dates via DAT507, then
  EXFMT the SCRN4 overlay.
- Error message table: one entry (invalid record status).

### 2.3 SXM658FM -- Display File

Four record formats:

- **SCRN1** (control record, SFLCTL of SCRN2, SFLSIZ 14 / SFLPAG 14-1=13): header
  'SXM658' (row 1, col 2), centred system name (row 1, col 20), title 'Exam Royalty
  Payable Enquiry-' (row 2), 'Date:' + current date (row 1, col 65/71), 'Time:' +
  current time (row 2). Input fields: "Start from Exam Grade.:" (GRDCDE, 8 alpha, row
  4 col 27, CHECK(ER); resolved number INCDE displays at row 4 col 36) and "Record
  Status.........:" (WSTS, 1 char, row 5 col 27, hint "( A=Active, I=Inactive,
  Blank=All - )" at row 5 col 36). Column headers at rows 7-8: Sel / Grade /
  Description / Syllabus / Start Date / End Date / Type / Rate / Currency. Command
  keys: CF01, CHANGE(02). SFLRCDNBR = SFSTRT.
- **SCRN2** (subfile detail row, KEEP): Sel (1 char, CHECK(ER), col 2), Grade short
  name (YXMGNM, red, col 4), Description (YXMGDS, 25 chars, col 13), Syllabus
  (YXYSYL, yellow, col 40), Start date (VXYEDT, pink, col 42), End date (VXYNDT, blue,
  col 53), Type (YXYTYP, col 65), Rate (YXYAMT, yellow, edit code 3, col 68),
  Currency (YXYCUR, col 77); hidden carry fields YXYEDT/YXYNDT/YXMGNU.
- **SCRN3** (overlay): screen footer from MENUCTL (row 23), 'Cmd 01 = Return' (row 24,
  col 2), 'Roll Keys to Page' (row 24, col 63), "Sel: I - Enquiry" (row 24, col 25),
  "X - Sel Rec" (row 24, col 43, shown only when indicator 11 is on), ERROR (60 chars,
  red, row 22, col 9).
- **SCRN4** (detail popup 'SXM658-2'): title "Exam Royalty Payable Detail"; fields for
  grade description (WXMGDS, red, row 4 col 38), grade code number (YXYGRD, row 5
  col 29 -- no value moved in staged source), grade short name (YXMGNM, yellow),
  royalty start/end dates (VXYEDT row 7 col 29, VXYNDT row 8 col 29 green), grade level
  (YXYLVL, row 10 col 29), syllabus (WXYSYL, row 11 col 29 red), charge type +
  description (YXYTYP/YXYTYT, row 13), royalty rate + currency (WXYAMT 7,2 / YXYCUR,
  row 14), create audit (YXYCID/YXYCIT/VXYCDT/YXYCTI, row 16), update audit
  (YXYUID/YXYUIT/VXYUDT/YXYUTI, row 17), ERROR (row 20 col 11), footer (row 21), 'Cmd
  01= Return' (row 22 col 2). CF01.

---

## 3. Functional Specification

### 3.1 SXM658CL -- Security Check and Launch

SXM658CL retrieves the user profile, calls SGM580 ('SCH' group, PRGNM 'SXM658',
MINLVL 1), ends unless CANCOD = 'OK', then calls SXM658 PARM(&GRN=0 &EFFDT=0
&FLAG='I').

### 3.2 SXM658 -- Startup

1. Chain MENUCTL (header/footer text).
2. CALL DAT508 -> SCDATE (screen date with century); CALL DAT507 converts SCDATE
   ('DMY' form) to YMD numeric -> SYSDT8 (comparison date).
3. WSTS (record status filter) = 'A'.
4. Indicator 11 cleared; if QFLG = 'M' then indicator 11 set (call-by-method mode).
5. EXSR NEWOPT; then the START loop.

### 3.3 SXM658 -- Main Loop and Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (KA) | Return | GOTO END -- program ends (LR, RETRN). |
| Record status validation | Every cycle | WSTS must be blank, 'A', or 'I'; otherwise ERROR = ERR 01 ("Please key in A=Active, I-Inactive or Blank only !"), indicator 22 on, redisplay. |
| Enter with changes (02) | Reload | NEWOPT repositions and reloads; back to START. |
| Enter (no changes) | Action scan | N51 (subfile empty) -> redisplay. Otherwise READC over loaded rows: 'I' -> EXSR DSPDTL (detail popup). 'X' AND indicator 11 (method mode) -> QXMGNU = YXMGNU, QXYEDT = YXYEDT, SETON 02, clear mark, update row, END. Any other non-blank mark -> cleared + row updated. After the scan: redisplay. |

### 3.4 SXM658 -- Listing Load (NEWOPT + LDSFLE)

NEWOPT: chain SGMGRDL1 by the entered grade code (GRDCDE); found -> INCDE = the grade
number (displayed at row 4 col 36); not found -> INCDE = 0. SETLL SGMGRDL1 at GRDCDE;
row counters cleared; subfile clear (50) + WRITESCRN1; indicators 50/51/55 set; EXSR
LDSFLE.

LDSFLE: READER tag; READ SGMGRDL1 (forward) with end indicator 55. Per grade record:
carry grade number/description/short name into the row fields; SETLL SXMRYT by the
grade number; nested READE loop per royalty record with end indicator 97:

- VXYEDT (display start date) = SXYEDT; YXYNDT = 99999999 when SXYNDT = 0 (open-ended)
  else SXYNDT.
- Status filter: WSTS = 'A' -> skip when YXYNDT < SYSDT8 (expired); the YXYEDT >
  SYSDT8 (not-yet-started) line is commented out (marker 22036). WSTS = 'I' -> skip
  when YXYEDT <= SYSDT8 AND YXYNDT >= SYSDT8 (currently in effect). WSTS = blank -> no
  filter.
- DAT507 converts SXYEDT and SXYNDT (YMD -> DMY) for display (VXYEDT/VXYNDT).
- Row fields: YXYAMT = SXYAMT, YXYSYL = SXYSYL, YXYTYP = SXYTYP, YXYCUR = SXYCUR;
  first row sets indicator 51, RRN incremented; WRITESCRN2.
- After the inner loop: next grade; after all grades: SFSTRT/SAVRRN set.

Note: the loader has no page-cap counter in code; the subfile capacity (SFLSIZ 14)
bounds it. No roll key is declared in the staged screen file despite the overlay text.

### 3.5 SXM658 -- Detail Popup (DSPDTL)

Runs for the first 'I'-marked row: chain SXMRYT on ROYKEY (grade number + effective
date); when found:

- Chain SGMGRD by the record's grade number: found -> WXMGDS/YXMGNM = grade
  description/short name; not found -> both blank.
- Charge type: TBLNAM/TBLVAL/TBLDSC/TBLYN prepared; TBLVAL = the record's charge type;
  CALL TBLF04; when TBLYN = 'Y' -> YXYTYT = TBLDSC. (Technical observation: the staged
  source moves the quoted literal 'SXYTYP' into TBLNAM.)
- YXYLVL = SXYLVL; WXYSYL = SXYSYL; YXYTYP = SXYTYP; YXYCUR = SXYCUR; WXYAMT = SXYAMT.
- Create audit: YXYCID/YXYCTI from the record; SXYCDT converted YMD -> DMY (VXYCDT via
  DAT507). Update audit: YXYUID/YXYUTI; SXYUDT converted (VXYUDT).
- SCHUSR chain by SXYCID: found -> YXYCIT = SCHNAM; not found -> blank. Same for
  SXYUID -> YXYUIT.
- EXFMT SCRN4 (the detail overlay). Cmd01 returns to the list.

---

## 4. Logical Application Structure

```
SXM658CL (CL controller -- SGM580 security check)
 |-- CALL SXM658 PARM(0, 0, 'I')
 |-- SXM658 internals
      |-- Startup: MENUCTL, DAT508 + DAT507 -> SYSDT8, WSTS = 'A',
      |            QFLG 'M' -> indicator 11 (CallByMtd)
      |-- NEWOPT       INCDE from GRDCDE chain; SETLL SGMGRDL1; clear subfile; LDSFLE
      |-- SCRN1/2/3    Grade code + record status inputs, subfile listing, overlay
      |-- SCRN4        Detail popup (DSPDTL): royalty record + grade desc +
      |                TBLF04 charge-type text + SCHUSR audit names + DAT507 dates
      |-- Cmd01        Exit
      |-- Change(02)   NEWOPT reload
      |-- Enter        Scan: I -> DSPDTL popup;
      |                X + indicator 11 -> return grade#+date, END
      |-- LDSFLE       READ SGMGRDL1 forward; READE SXMRYT per grade;
      |                A/I/blank status filter vs SYSDT8; DAT507 dates; write row
      |-- Files read
      |    |-- SXMRYT    Exam royalty (SETLL/READE per grade; chain on selection)
      |    |-- SGMGRDL1  Exam grade master listing (sequential driver)
      |    |-- SGMGRD    Exam grade master (chain; popup description)
      |    |-- SCHUSR    Staff/user names (chain x2; popup audit)
      |    |-- MENUCTL   System control (header/footer)
      |-- Utilities
           |-- DAT508  Screen date with century
           |-- DAT507  Date conversion (YMD <-> DMY)
           |-- TBLF04  Table lookup (charge type description)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The controller runs the SGM580 security check (group 'SCH', program 'SXM658',
   minimum level 1); on success it calls SXM658 with grade code 0, date 0, flag 'I'.
2. The program resolves the system date (SYSDT8), sets the filter to 'A', positions on
   the grade code, and loads the listing (grades forward, royalty records per grade).
3. The user filters by record status, edits the start grade, marks rows: 'I' views the
   detail popup; 'X' selects in method mode.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu or calling program] --> B[SGM580 security check group SCH]
    B -- cancel code not OK --> Z[Controller ends, program not called]
    B -- OK --> C[SXM658: mode from flag, I = enquiry, M = method]
    C --> D[Resolve system date, status filter A, position on grade code]
    D --> E[Load listing: read grades, read royalty records, apply status filter]
    E --> F[SCRN1/SCRN2: royalty listing opens]
    F --> G{User action}
    G -- Cmd01 --> H[Program ends]
    G -- Edit grade code or status, Enter --> I[Validate status, reposition, reload] --> F
    G -- Enter, no changes --> K{Subfile empty?}
    K -- yes --> F
    K -- no --> L{Scan rows for marks}
    L -- I on a row --> M[Open detail popup SCRN4, return from popup] --> F
    L -- X on a row, method mode --> N[Return grade number and date via parameters, end]
    L -- X on a row, enquiry mode --> O[Clear mark, redisplay] --> F
```

---

## 6. Decision Logic

### 6.1 Mode Decision

QFLG = 'M' -> indicator 11 ON: 'X' help visible, selection returns grade number +
effective date and ends. QFLG = 'I' (menu) -> indicator 11 OFF: 'X' marks are silently
cleared.

### 6.2 Record Status Filter

Blank -> every record passes. 'A' -> skip when end date < today (expired); the
not-yet-started check is commented out (22036), so future records pass. 'I' -> skip when
start date <= today AND end date >= today (currently in effect). Any other value ->
ERR 01, no reload. End date zero = open-ended (99999999), never expires.

### 6.3 Row Actions

'I' -> DSPDTL popup (first I-row processed). 'X' + indicator 11 -> return + end. Other
non-blank marks -> cleared + row updated.

### 6.4 Detail Resolution Failures

Missing grade master record -> blanks; missing SCHUSR ids -> blanks; TBLF04 returning
YN not 'Y' -> no charge-type description. All silent.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Listing loaded | Subfile shows royalty rows from the positioning point | Program start; after every reload | Any user action |
| Error shown | ERR 01 on the red line, indicator 22 set | Invalid record-status character | Next cycle start |
| Detail popup | SCRN4 overlay shown for the selected record | 'I' mark + Enter | Cmd01 in popup |
| Selection returned | Grade number + date copied to parameters, program ended | Scan finds X row in method mode | -- |
| Program ended | -- | Cmd01; selection return | -- |

Screen state note: a reload (change or NEWOPT) clears the subfile (indicator 50), so
marks do not survive a reload.

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: The Controller Enforces a Security Check Before Launch

SXM658CL retrieves the user profile and calls SGM580 (group 'SCH', PRGNM 'SXM658',
MINLVL 1); unless CANCOD = 'OK' the program is not called.

Source: SXM658CL.CLP lines 22-25.

### BR-002: The Module Has Two Call Modes -- Menu Browse and Call-by-Method

Flag 'M' enables the 'X' selection (indicator 11, "X - Sel Rec" help); flag 'I' (menu)
disables it (marks silently cleared). On selection the row's grade number and effective
date return through the first two parameters.

Source: SXM658.RPG lines 23-26, 48-51, 94-102; DSPF SCRN3 line 102.

### BR-003: The Record Status Filter Accepts Only A, I, or Blank

WSTS initialised to 'A'; only blank/'A'/'I' accepted, else ERR 01.

Source: SXM658.RPG lines 45, 64-70; O-spec line 276; DSPF row 5 hint.

### BR-004: Active Filter Shows Records Whose End Date Has Not Passed

'A': skip when YXYNDT < SYSDT8 (expired); not-yet-started check commented out (22036).
'I': skip when currently in effect. Blank: no filter. End date 0 = open-ended
(99999999).

Source: SXM658.RPG lines 155-174.

### BR-005: Each Listed Row Shows Grade, Syllabus, Date Range, Type, Rate, Currency

Row fields from SGMGRDL1 (grade number/description/short name) and SXMRYT (dates via
DAT507, rate, syllabus, type, currency).

Source: SXM658.RPG lines 143-196; DSPF SCRN2 positions.

### BR-006: The Listing Reads Grade-by-Grade from the Positioned Grade Code

NEWOPT: INCDE from the grade-code chain; SETLL SGMGRDL1 at the code. LDSFLE: grades
forward; royalty records forward per grade; subfile SFLSIZ 14 / SFLPAG 13; no page-cap
in code.

Source: SXM658.RPG lines 120-204; DSPF lines 42-43.

### BR-007: 'I' Opens the Full Royalty Detail Popup

DSPDTL: chain SXMRYT (grade + date); SGMGRD description (blank on miss); TBLF04 charge
type text (when YN = 'Y'; quoted-literal table name -- flagged); level/syllabus/rate/
currency; create/update audit with SCHUSR names and DAT507 dates; EXFMT SCRN4.

Source: SXM658.RPG lines 208-270.

### BR-008: 'X' Selection Returns Grade Number and Date to the Caller (Method Mode Only)

First 'X' row (with indicator 11) -> QXMGNU/QXYEDT returned, END; other marks cleared.

Source: SXM658.RPG lines 94-107.

### BR-009: The System Date Is Resolved Once at Startup

DAT508 + DAT507 fix SYSDT8 for the session.

Source: SXM658.RPG lines 34-43.

### BR-010: The Module Is Read-Only

All files input-only; no writes to any database file.

Source: SXM658.RPG F-specs lines 9-16.

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Reach the Royalty Enquiry Through the Menu Under Security Control

**As a** School administration user, **I want to** open the module only if authorised,
**so that** royalty information stays protected. P0 | High. Acceptance: SGM580 check
('SCH'/'SXM658'/MINLVL 1) gates the call; menu path passes flag 'I' with grade 0 and
date 0; 'X' help hidden in menu mode. BR-001, BR-002, BR-003.

### US-002 | Browse Royalty Records with a Record-Status Filter

**As a** Exam administration user, **I want to** list royalty records filtered by their
status relative to today. P0 | High. Acceptance: 'A' hides expired records (future
records still listed -- commented check); 'I' hides currently-in-effect records; blank =
All; invalid character raises ERR 01; rows show grade, description, syllabus, dates,
type, rate, currency. BR-003, BR-004, BR-005.

### US-003 | Start the Listing From a Specific Exam Grade Code

**As a** Exam administration user, **I want to** start at a known grade code. P1 |
High. Acceptance: change + Enter repositions and reloads; resolved grade number displays
beside the field; blank/unknown starts from the first grade (shows 0), no error; grades
and royalty records read forward; subfile capacity 14 rows bounds the load (no page-cap
coded -- flagged). BR-006.

### US-004 | View the Full Detail of a Royalty Record

**As a** Exam administration user, **I want to** open the complete royalty record. P0 |
High. Acceptance: 'I' + Enter opens SCRN4 with dates, level, syllabus, charge type +
description (TBLF04, when valid), rate, currency, and create/update audit with names
(SCHUSR) and converted dates; grade description blank on miss; grade-code display field
never populated in staged source (flagged); Cmd01 closes the popup. BR-007.

### US-005 | Select a Royalty Record for the Calling Program

**As a** User of a calling exam program (method mode), **I want to** pick a royalty
record. P1 | Medium (callers out of scope). Acceptance: flag 'M' shows "X - Sel Rec";
first 'X' row returns grade number + effective date and ends; menu mode silently clears
'X'; no marks -> redisplay. BR-002, BR-008.

### US-006 | Exit the Module

**As a** Exam administration user, **I want to** close with Cmd01. P1 | High.
Acceptance: Cmd01 ends the module (nothing returned in menu mode); in the popup Cmd01
returns to the list. BR-010.

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Royalty Payable Enquiry (SXM658CL / SXM658)
> **Physical Files:** SXMRYT, SGMGRDL1, SGMGRD, SCHUSR, MENUCTL

### 9A.1 Entity Overview

Five database files are accessed. The central entity is the **Exam Royalty** record set
(SXMRYT); the listing is driven by the **Exam Grade Master Listing** (SGMGRDL1). The
remaining files are read-only references.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Royalty | SXMRYT | SCSRC | Grade number + effective start date | Central -- one row per surviving royalty record; re-chained for the detail popup |
| Exam Grade Master Listing | SGMGRDL1 | SCSRC | Grade number (keyed; renamed record format) | Listing driver -- SETLL at the entered grade code, then sequential reads |
| Exam Grade Master | SGMGRD | SCSRC | Grade number | Detail-popup grade description |
| Staff/User File | SCHUSR | -- (staged in _SUBPROGRAMS) | User id | Create/update audit-trail names |
| System Control | MENUCTL | CTLSRC | (chain on key) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_ROYALTY {
        numeric GradeNumber PK
        numeric EffectiveStartDate PK
        numeric EffectiveEndDate
        numeric RoyaltyRate
        string SyllabusChar
        string ChargeType
        string CurrencyCode
        numeric GradeLevel
        numeric CreateUserId
        numeric UpdateUserId
    }
    EXAM_GRADE_MASTER_LIST {
        numeric GradeNumber PK
        string GradeDescription
        string GradeShortName
    }
    EXAM_GRADE_MASTER {
        numeric GradeNumber PK
        string GradeDescription
    }
    STAFF_USER {
        string UserId PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_GRADE_MASTER_LIST ||--o{ EXAM_ROYALTY : "carries rates"
    EXAM_GRADE_MASTER }o--o| EXAM_ROYALTY : "description source"
    STAFF_USER ||--o{ EXAM_ROYALTY : "audit trail names"
    SYSTEM_CONTROL ||--o{ EXAM_ROYALTY : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Royalty (SXMRYT)

One record per royalty rate entry. Read sequentially per grade (SETLL/READE) and
chained on grade + date for the popup. Gap: file source not staged; fields provable
from SXM658.RPG usage and the display file only. Full layout: Unable to determine from
source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXYGRN | Numeric 6 | PK part | SETLL/READE + chain key; returned on 'X' |
| Effective Start Date | SXYEDT | Numeric 8 | PK part | YMD; DMY display via DAT507 |
| Effective End Date | SXYNDT | Numeric 8 | -- | Zero = open-ended (99999999 for filtering) |
| Royalty Rate | SXYAMT | Numeric 6, 2 dec | -- | Rate column (edit code 3) |
| Syllabus Character | SXYSYL | Character 1 | -- | Row/popup |
| Charge Type | SXYTYP | Character 1 | -- | Description via TBLF04 in popup |
| Currency Code | SXYCUR | Character 3 | -- | Row/popup |
| Grade Level | SXYLVL | Numeric 2 | -- | Popup |
| Create User Id | SXYCID | Numeric 5 | -- | Popup audit; name via SCHUSR |
| Create Date / Time | SXYCDT / SXYCTI | Numeric 8 / 6 | -- | DMY via DAT507 |
| Update User Id | SXYUID | Numeric 5 | -- | Popup audit; name via SCHUSR |
| Update Date / Time | SXYUDT / SXYUTI | Numeric 8 / 6 | -- | DMY via DAT507 |

#### 9A.3.2 Exam Grade Master Listing (SGMGRDL1)

Sequential listing driver with renamed record format. Gap: file source not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXMGNU | Numeric 6 | PK (inferred) | SETLL/READ key; Grade column |
| Grade Description | SXMGDS | Character 25 | -- | Description column |
| Grade Short Name | SXMGNM | Character 8 | -- | Short name (red) |

#### 9A.3.3 Exam Grade Master (SGMGRD)

Keyed by grade number; popup description source. Gap: file source not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | (chain key from SXYGRN) | Numeric 6 | PK (inferred) | Chain key |
| Grade Description | SXMGDS | Character 25 | -- | Popup; blank on miss |
| Grade Short Name | SXMGNM | Character 8 | -- | Popup; blank on miss |

#### 9A.3.4 Staff/User File (SCHUSR)

Resolves user ids to names for the popup audit trail. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | (chain key) | Numeric 5 | PK (inferred) | = SXYCID / SXYUID |
| User Name | SCHNAM | Character 25 | -- | Popup names; blank on miss |

#### 9A.3.5 System Control (MENUCTL)

Screen header/footer source. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer at SCRN3 row 23 / SCRN4 row 21 |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | Exam Grade Master Listing | Exam Royalty | SGMGRDL1 -> SXMRYT | One-to-many, read-only | Royalty records read per grade; one row per survivor. |
| R-002 | Exam Royalty | Exam Grade Master | SXMRYT -> SGMGRD | Many-to-one, best effort | Popup description; blanks on miss. |
| R-003 | Exam Royalty | Staff/User File | SXMRYT -> SCHUSR | Many-to-one, best effort | Audit-trail names (twice per popup). |
| R-004 | Exam Royalty | System Control | SXMRYT -> MENUCTL | n/a (screen header) | Header/footer at startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Composite key | Grade number + effective start date; popup re-chains on ROYKEY. |
| Open-ended validity | End date 0 = 99999999 for filtering; never expires. |
| Listing driver | Grade master listing drives the load; royalty file nested. |
| Status filter at record level | A/I/blank compared against the session system date. |
| Mode-gated selection | 'X' only in method mode (flag 'M'). |
| Read-only | No write operations anywhere. |

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| ERR-01 | Record Status field | Must be 'A', 'I', or blank | "Please key in A=Active, I-Inactive or Blank only !" (red error line, row 22) |

No other validation. The grade code is not checked for existence; the Sel column uses
CHECK(ER); all reference lookups are best-effort blanks.

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Start Grade Code (GRDCDE) | Positioning point for the listing | Edited on screen; resolved number shown as INCDE |
| Record Status Filter (WSTS) | 'A' / 'I' / blank filter | Edited on screen; initialised to 'A' |
| Royalty Row | One listed royalty record with resolved names and dates | Loaded per grade; Sel flags live on the row |
| Call Mode (QFLG / indicator 11) | 'I' enquiry vs 'M' method (selection enabled) | Fixed at startup from the parameter |
| System Date (SYSDT8) | Session comparison date (YMD) | Resolved once at startup |
| Return Values (QXMGNU / QXYEDT) | Selected grade number + effective date | Set on the first X-marked row in method mode; consumed by the caller |

---

## 12. Database Analysis

### 12.1 SXMRYT -- Exam Royalty

Opened read-only (IF, keyed). Per grade: SETLL by grade number + READE forward; for the
popup: chain on ROYKEY (grade + effective date). Fields used: grade number, effective
dates, rate, syllabus, type, currency, level, audit ids/dates/times. File definition not
staged: full layout Unable to determine from source code.

### 12.2 SGMGRDL1 -- Exam Grade Master Listing

Opened read-only (IF, keyed, renamed record format). SETLL at the entered grade code,
then sequential READ forward -- the listing driver. Supplies grade number, description,
and short name. File definition not staged.

### 12.3 SGMGRD -- Exam Grade Master

Opened read-only (IF, keyed). Chained by the royalty record's grade number in the
popup; description fields blank on miss. File definition not staged.

### 12.4 SCHUSR -- Staff/User File

Opened read-only (IF, keyed). Chained twice per popup (creator id, updater id) for
names. Staged in _SUBPROGRAMS.

### 12.5 MENUCTL -- System Control

Single control record for the header (CTLCTR) and footer (CTLSCR). Staged at
`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.6 No Write Access

No file is opened for update; the module writes nothing to the database.

### 12.7 INFDS

The work-station file carries an INFDS; the subfile last-record-written position
(SFLLOC, positions 378-379) feeds SFSTRT, which the display file uses as the subfile
record number (SFLRCDNBR).

---

## 13. Data Flow

```
Menu (SXM658CL) or calling program (flag M)
  |  RTVUSRPRF -> SGM580('SCH', user, 1, 'SXM658') -> CANCOD gate
  |  CALL SXM658 PARM(grade 0, date 0, flag I/M)
  v
SXM658 startup
  |-- read: MENUCTL (header/footer)
  |-- call: DAT508 (screen date) -> DAT507 (to YMD) -> SYSDT8
  |-- WSTS = 'A'; flag 'M' -> indicator 11 (CallByMtd)
  |-- NEWOPT: INCDE from GRDCDE chain; SETLL SGMGRDL1; clear subfile
  v
LDSFLE (grades forward; royalty records per grade)
  |-- read: READ SGMGRDL1 (stop at end of file)
  |-- read: SETLL + READE SXMRYT by grade number
  |-- status filter vs SYSDT8: A = skip expired (22036 start-check commented out);
  |                             I = skip currently-in-effect; blank = pass
  |-- call: DAT507 (start/end dates YMD -> DMY)
  |-- write: subfile row
  v
User action
  |-- Cmd01 -> end
  |-- change -> NEWOPT reload
  |-- Enter -> scan: I -> DSPDTL (chain SXMRYT; SGMGRD desc; TBLF04 type text;
  |                              SCHUSR names; DAT507 dates; EXFMT SCRN4)
  |             X + indicator 11 -> QXMGNU/QXYEDT returned, end
  |             other marks -> cleared
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SXM658FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,2 | 'SXM658' | Text | Program id |
| 1,20 | Centred system name (MENUCTL CTLCTR) | Output | System branding |
| 1,71 | 'Date:' + current date (yellow, highlighted) | Output (DAT508) | Screen date |
| 2,20 | Title 'Exam Royalty Payable Enquiry-' | Text | Screen purpose |
| 2,65/71 | 'Time:' + current time (yellow) | Output | Current time |
| 4,2/27 | 'Start from Exam Grade.:' + GRDCDE | Input, 8 alpha, CHECK(ER) | Starting grade code |
| 4,36 | INCDE | Output, 6-digit zero-edited | Resolved grade number (0 when not found) |
| 5,2/27 | 'Record Status.........:' + WSTS | Input, 1 char | A / I / blank filter, initial 'A' |
| 5,36 | '( A=Active, I=Inactive, Blank=All - )' | Text | Filter help |
| 7-8 | Column headers: Sel / Grade / Description / Syllabus / Start Date / End Date / Type / Rate / Currency | Text | Column titles |

Function keys declared: CF01, CHANGE(02); KEEP, BLINK, OVERLAY; SFLRCDNBR = SFSTRT;
subfile indicators 50/51/55 drive clear, display, and roll-up. SFLSIZ 14 / SFLPAG 13.

### 14.2 SCRN2 -- Subfile Detail Row

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 9,2 | Sel | Input, 1 char, CHECK(ER) | 'I' enquiry / 'X' select (method mode) |
| 9,4 | Grade short name (YXMGNM) | Output, 8 chars, red | Grade identity |
| 9,13 | Description (YXMGDS) | Output, 25 chars | Grade description |
| 9,40 | Syllabus (YXYSYL) | Output, 1 char, yellow | Syllabus |
| 9,42 | Start date (VXYEDT) | Output, 8-digit with '  /  /    ', pink | Royalty start |
| 9,53 | End date (VXYNDT) | Output, 8-digit with '  /  /    ', blue | Royalty end |
| 9,65 | Type (YXYTYP) | Output, 1 char | Charge type |
| 9,68 | Rate (YXYAMT) | Output, 6-digit, edit code 3, yellow | Royalty rate |
| 9,77 | Currency (YXYCUR) | Output, 3 chars | Currency code |
| (hidden) | YXYEDT / YXYNDT / YXMGNU | Hidden (H) | Carry fields for filtering and selection |

### 14.3 SCRN3 -- Overlay

| Position | Item | Business meaning |
|---|---|---|
| 23,2 | Screen footer (MENUCTL CTLSCR) | Standard footer |
| 24,2 | 'Cmd 01 = Return' | Exit |
| 24,63 | 'Roll Keys to Page' | Paging help (no roll key declared in staged source) |
| 24,25 | 'Sel: I - Enquiry' | Detail action help |
| 24,43 | 'X - Sel Rec' (indicator 11 only) | Selection help (method mode only) |
| 22,9 | ERROR (60 chars, red) | Error message line |

### 14.4 SCRN4 -- Detail Popup ('SXM658-2')

| Position | Item | Business meaning |
|---|---|---|
| 2,2 / 2,18 | 'SXM658-2' / "Exam Royalty Payable Detail" | Popup identity |
| 4,8/29/38 | 'Exam Grade Code....:' + YXYGRD + YXMGNM | Grade code (never populated -- flagged) + short name |
| 4,38 | WXMGDS (40 chars, red) | Grade description |
| 7,8/29 | 'Royalty Start Date.:' + VXYEDT | Start date |
| 8,8/29 | 'Royalty End Date...:' + VXYNDT (green) | End date |
| 10,8/29 | 'Grade Level........:' + YXYLVL (edit code 3) | Grade level |
| 11,8/29 | 'Syllabus...........:' + WXYSYL (red) | Syllabus |
| 13,8/29/34 | 'Charge Type........:' + YXYTYP + YXYTYT | Charge type + TBLF04 description |
| 14,8/29/39 | 'Royalty Rate.......:' + WXYAMT (7,2) + YXYCUR | Rate + currency |
| 16,8/29/35/61/72 | 'Create By/Date/Time:' + YXYCID + YXYCIT + VXYCDT + YXYCTI | Create audit |
| 17,8/29/35/61/72 | 'Update By/Date/Time:' + YXYUID + YXYUIT + VXYUDT + YXYUTI | Update audit |
| 20,11 | ERROR (60 chars, red) | Error line |
| 21,2 | CTLSCR footer | Standard footer |
| 22,2 | 'Cmd 01= Return' | Popup close |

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
| SXM658CL | Menu | Controller (SGM580 check + launch) | This module |
| SXM658 | SXM658CL / calling programs (flag 'M') | Main enquiry program | This module |
| SGM580 | SXM658CL | Security check (group 'SCH', PRGNM 'SXM658') | Available |
| DAT508 | SXM658 | Screen date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | SXM658 | Date conversion (YMD <-> DMY) | Available (CTLSRC) |
| TBLF04 | SXM658 (DSPDTL) | Charge-type table lookup | Available (MMSRC; staged in _SUBPROGRAMS) |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SXM658FM | SCRN1 (control), SCRN2 (subfile row), SCRN3 (overlay), SCRN4 (detail popup) | Grade code + status filter, royalty listing, footer/help/error, full detail |

---

## 17. Error Handling

One module-defined message (ERR table, 60-char red line at row 22): '01' invalid record
status. Indicator 22 gates the error display on the input fields. All reference-lookup
misses are silent (best-effort blanks; charge-type description shown only when TBLF04
returns YN = 'Y'). File-level or message-queue errors would fall through to operating
system default handling: Unable to determine from source code (no monitoring is coded).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 in the controller: group 'SCH', program 'SXM658', minimum level 1; cancel code must be 'OK' |
| Access level | User level against SXM658 within group 'SCH' |
| Write authority | None -- the module only reads |
| Selection authority | 'X' return action works only in method mode (flag 'M'); the menu path disables it |
| Data exposure | All royalty records passing the status filter are visible to authorised users |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SXM658CL]
    CLP --> SGM580[SGM580 security check]
    CLP --> MAIN[SXM658 main program]
    CALLER[Calling programs, flag M] --> MAIN
    MAIN --> DAT508[DAT508 screen date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN --> TBLF04[TBLF04 table lookup]
    MAIN -->|read| SXMRYT[(SXMRYT exam royalty)]
    MAIN -->|read| SGMGRDL1[(SGMGRDL1 grade listing)]
    MAIN -->|read| REFS[(SGMGRD, SCHUSR, MENUCTL)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu / calling programs | 0 |
| 1 | SXM658CL -> SXM658 (or SXM658 directly) | 1 |
| 2 | SGM580 (from CLP), DAT508, DAT507, TBLF04 | 2 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SXM658FM screen file] --> RPG[SXM658]
    CLP[SXM658CL] --> RPG
    CLP --> SGM580[SGM580]
    RPG --> SXMRYT[SXMRYT not staged]
    RPG --> SGMGRDL1[SGMGRDL1 not staged]
    RPG --> SGMGRD[SGMGRD not staged]
    RPG --> REFSTAGED[SCHUSR, MENUCTL staged]
    RPG --> UTILS[DAT508, DAT507, TBLF04]
```

Dependencies not available in staging: SXMRYT, SGMGRDL1, and SGMGRD file definitions
(marked Not found).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III; files and
  programs referenced by simple name without library qualification.
- **Screen processing:** classic work-station display file with EXFMT-driven main loop,
  command-key routing (KA), change detection, and a second overlay screen (SCRN4) for
  detail.
- **Data access:** nested sequential reads (grade driver + royalty detail) with a
  record-level status filter; chains for all name/description resolutions. No write
  operations.
- **Controller pattern:** CLP with the shared security check and fixed parameters; the
  mode flag distinguishes menu browse from method-mode selection.
- **Parameter contract:** QXMGNU / QXYEDT double as output parameters in menu mode and
  return values in method mode.
- **Error model:** one-message ERR table; CHECK(ER) on the Sel and grade-code columns.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including security gate and row actions |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu/caller through controller to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A.2 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Medium: one screen with four record formats (including a detail popup), three
  subroutines (NEWOPT, LDSFLE, DSPDTL), one selection scan, and a security-check
  controller. The staged RPG is 276 lines.
- Control flow is tag/goto/indicator-block based (START, END, READER, NXTERF; DO
  blocks keyed on indicators), typical of OPM RPG III.

### 23.2 Notable Patterns

- Mode flag: the single-character parameter gates the selection action; the menu path
  hard-codes 'I'.
- Nested sequential listing: grade file drives; royalty file nested per grade; the
  status filter runs per royalty record against a session-fixed system date.
- Open-ended validity: end date zero normalised to 99999999 for filtering.
- Renamed record format: SGMGRDL1 opens with RSGMGRD/KRENAMEGMGRD1 (record format
  rename) -- evidence the physical layout is shared with another file family.

### 23.3 Missing Documentation

- SXMRYT, SGMGRDL1, SGMGRD file definitions not staged; keys and layouts inferred from
  usage only.
- The calling programs that pass flag 'M' are not identified in the staged source.

### 23.4 Commented-out / Removed Code

- **Not-yet-started filter check (22036):** line 162 (`YXYEDT IFGT SYSDT8`) and its
  ORLT continuation (line 163) are commented out; only the expired-record skip
  (`YXYNDT IFLT SYSDT8`, line 164) is active. Under filter 'A', future-dated records
  are listed. Whether production intends this: Unable to determine from source code.
- **Quoted-literal table name:** line 226 moves `'SXYTYP'` (quoted literal, not the
  field value) into TBLNAM before the TBLF04 call; the charge-type description may
  therefore never resolve. UI/behaviour impact: Unable to determine from source code
  without the live system.
- **Detail-screen grade code never populated:** YXYGRD (SCRN4 row 5 col 29) has no
  move statement in the staged source; the field always displays zero.
- **Unused controller variables:** SXM658CL.CLP declares &INCNTR, &NAME, &CMD (and the
  duplicate &FLAG declaration at line 8 after the VALUE(6) one) that are never used in
  the staged body.
- **Sequence-area residue:** lines carry stray modification markers (e.g. the 22036C
  prefixes and pipe characters) in columns 1-6. In OPM fixed-format RPG these areas are
  ignored unless column 7 holds a star/dash; the 22036 lines above ARE column-7 comments
  and therefore inactive.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SXMRYT | Read (IF; SETLL/READE per grade; chain on grade+date) | Not found | Central entity; definition not staged |
| SGMGRDL1 | Read (IF; SETLL + sequential READ) | Not found | Listing driver; definition not staged |
| SGMGRD | Read (IF, chain) | Not found | Popup description; definition not staged |
| SCHUSR | Read (IF, chain x2) | Available | Staged in _SUBPROGRAMS\SCHUSR.pf |
| MENUCTL | Read (IF, chain) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM658CL | Controller | This module |
| SXM658 | Main program | This module |
| SGM580 | Security check (controller) | Available |
| DAT508 | Screen date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date conversion | Available (CTLSRC) |
| TBLF04 | Charge-type table lookup | Available (MMSRC; staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM658FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SXM658) | -- |

### A.5 Summary

5 database files (2 available: SCHUSR, MENUCTL; 3 not found: SXMRYT, SGMGRDL1, SGMGRD).
6 live programs in the call map (all available). 1 display file (staged). No printer
files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM658CL.CLP | 28 | 01_SOURCE_FILE\SXM658_Exam_Royalty_Payable_Enquiry\SXM658CL.CLP |
| SXM658.RPG | 276 | 01_SOURCE_FILE\SXM658_Exam_Royalty_Payable_Enquiry\SXM658.RPG |
| SXM658FM.DSPF | 179 | 01_SOURCE_FILE\SXM658_Exam_Royalty_Payable_Enquiry\SXM658FM.DSPF |
| SCHUSR.pf / MENUCTL.pf / DAT508.rpg / TBLF04.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\ |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S451_S500_DOC_BUILD_INSTRUCTIONS.md; module S No S490 (duplicate pair: same program also issued as S453) |

---

## Appendix D: Program Call Matrix

### D.1 SXM658CL (2 called programs)

| CALL target | Purpose | Notes |
|---|---|---|
| SGM580 | Security check | PARM('SCH', &ASUSR, &MINLVL=1, &INNBR=0, &USRLVL, &PRGNM='SXM658', &CANCOD, &STRNUM, &SPELVL); gate on CANCOD='OK' |
| SXM658 | Main program | PARM(&GRN=0, &EFFDT=0, &FLAG='I') |

### D.2 SXM658 (3 distinct called programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DAT508 | Screen date with century | 34 | Available (_SUBPROGRAMS) |
| DAT507 | Date conversions (system date; row dates; popup dates) | 38, 177, 184, 244, 253 | Available (CTLSRC) |
| TBLF04 | Charge-type description | 228 | Available (MMSRC; _SUBPROGRAMS) |

### D.3 Summary Statistics

- Total CALL sites in SXM658: 3 distinct programs (DAT508 once at startup; DAT507 five
  sites -- system date once, row start/end dates per row, popup create/update dates;
  TBLF04 once per detail popup).
- Total database files opened by SXM658: 5 (all read-only).
- Total subroutines: 3 (NEWOPT, LDSFLE, DSPDTL).
- Error messages: 1 defined (01).

---

*End of SXM658 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: SXM658CL.CLP, SXM658.RPG, SXM658FM.DSPF plus staged reference files in 01_SOURCE_FILE\_SUBPROGRAMS*
*Document standard: Business View v2 | December 2026*
*Provenance: copy+adapt of the S453 document set (S-No 453 -> 490) per rule 10.1, December 2026*

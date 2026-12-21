# SXM632 -- Print Licencee Exam Notification
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S694 | Primary Program: SXM632 | Controller: SXM632CL | Batch: S691-S700 (batch 10)

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.3) |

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

## 1. Executive Summary

S694 (Print Licencee Exam Notification) prepares the exam notifications for
licensee (franchise-run) centres' **lower-grade** examinations. The module
is a print selector, not a printer: a single green-screen panel carries the
selection header (examination code with its name, examination period in
YYYYMM form, and studio number) above a scrollable list of examination
schedule rows (batch number, exam date, centre name, candidate count,
reporting time). The operator marks rows **X** to select them for printing
or **I** to inspect their detail, uses Cmd 02 to search an examination code
and Cmd 06 to select every row in the current list, and presses Cmd 07
(F7) to accept: the program then calls the partner print program **SXM634CL**
once per selected row -- synchronously, in the operator's own interactive
job -- and ends.

Three structural facts define the module:

1. **Authorization is the standard school-user gate.** The 39-line
   controller SXM632CL retrieves the signed-on profile and calls **SGM580**
   with user group **SCH**, minimum level **1** and program name
   **'SXM632'** -- the name matches the program actually called, so there is
   no cross-naming quirk in this module. Any result other than 'OK' ends the
   run before the screen appears.
2. **Everything runs in the interactive job.** The controller contains no
   SBMJOB, no MSGJOBQ and no job-queue lookup, in contrast to the sibling
   module S695 (SXM636CL) which submits its print program as a batch job.
   Every print call happens inside the operator's job.
3. **The module writes no business data.** All seven files the RPG opens
   are input-only (the display file is the only non-disk file). The only
   write-family opcodes in the active code update the program's own display
   subfile (the SEL flags). All persistence, if any, happens inside
   SXM634CL or SXM635, whose sources are not staged.

Notable source-level findings (details in section 23 and in the embedded
Business Rules Wiki):

- The F-spec opens the display file **SXM632FMCF**, which is **not staged**;
  the staged SXM632FM.DSPF is a base/related version carrying the same
  three record formats, title and most fields, but not the work fields the
  program uses.
- The controller passes **uninitialized parameters** to the RPG (a zero
  batch, a zero reporting time and a blank studio); the studio check
  ("Please enter Studio #.") was added on 14/6/19 together with the third
  call parameter.
- Only exams whose category is **LG**, **LP** or **AT** (the program's GRD
  table) can be processed; two of the eleven defined messages (06, 07) are
  dead, and four table slots (12-15 of the declared 15) are never defined.
- After the F7 print walk the program ends unconditionally; no return value
  from SXM634CL is inspected, so a failed or partial print is invisible.

### 1.1 Source Files Analyzed

| File | Lines | Status | Role |
|---|---|---|---|
| SXM632CL.CLP | 39 | staged | controller: SGM580 authorization, then CALL SXM632 |
| SXM632.RPG | 447 | staged | the selection/validation/print-dispatch panel (151 column-7 `*` comment lines, 0 column-7 `-` lines; the rest is active code) |
| SXM632FM.DSPF | 120 | staged | base/related display file (record formats SCRN1, SCRN2, SCRN3); the file the RPG actually opens is SXM632FMCF (not staged) |
| SGM525.rpg | 48 | staged (_SUBPROGRAMS) | calendar-date validity checker called by the panel |
| DAT506.rpg | 71 | staged (_SUBPROGRAMS) | year-range checker (OPTIONX records 9911/9912) called by the panel |

### 1.2 Scope

In scope: the controller's authorization and call, the panel's selection,
validation, subfile loading and per-row dispatch to SXM634CL/SXM635, the
screen layout as far as the staged display file proves it, and the behaviour
of the two staged helper programs (SGM525, DAT506).

Out of scope / undetermined (stated as "Unable to determine from source
code." wherever relevant): what SXM634CL prints and whether it updates any
status or audit record; what the SXM635 detail screen shows; the selection
behaviour of the SXM505 exam search; the exact layout and subfile sizing of
SXM632FMCF; the meaning of schedule or candidate status values other than
'S'; the business meaning of the LP and AT category codes.

## 2. Program Overview

### 2.1 SXM632CL.CLP (CLP, controller, 39 lines)

The controller performs authorization and dispatch only; it contains no
business logic, no date overrides and no job submission.

| CLP element | Value / behaviour | Lines |
|---|---|---|
| &MINLVL | decimal 1 0, initial value 1 | 9 |
| &PRGNM | character 8, initial value 'SXM632' (exact match to the called program) | 16 |
| &BATCH | decimal 8 0, no initial value (0) | 19 |
| &RTIME | decimal 2 0, no initial value (0) | 20 |
| &STDO# | character 8, no initial value (blank); added 14/6/19 | 21 |
| RTVUSRPRF | signed-on profile into &ASUSR (10 characters) | 26 |
| CALL SGM580 | PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL) | 27-28 |
| IF CANCOD *NE 'OK' | GOTO END (screen never shown) | 29 |
| CALL SXM632 | PARM(&BATCH &RTIME &STDO#); the old two-parameter call is preserved as a comment | 36-37 |

The internal user number returned by SGM580 (&INNBR) is **not** passed to
SXM632; the three parameters passed are the controller's own uninitialized
variables (zero batch, zero time, blank studio). There is no SBMJOB, no
MSGJOBQ, no GETQJ and no MENU16 anywhere in the controller: the module is
entirely in-job interactive.

### 2.2 SXM632.RPG (OPM RPG, 447 lines)

**File specifications (lines 21-28):**

| F-spec | File | Access | Use |
|---|---|---|---|
| line 21 | SXM632FMCF | E WORKSTN KINFDS INFDS | the display file (not staged; staged base SXM632FM) |
| line 22 | (SCRN2 subfile) | RRN KSFILE | subfile record-number addressing |
| line 23 | SXMSDHL2 | IF E K DISK | exam schedule logical view; SETLL + READE by exam number |
| line 24 | SXMSDD | IF E K DISK | candidate detail; SETLL + READE by schedule batch |
| line 25 | SGMEXML1 | IF E K DISK | exam master logical view; CHAIN by exam code |
| line 26 | SXMECA | IF E K DISK | exam category; CHAIN by exam number |
| line 27 | SFCMST | IF E K DISK | centre master; CHAIN by centre number |
| line 28 | MENUCTL | IF E DISK UC | captions; CHAIN record 1 at start-up (hit/miss not tested) |

**Other specifications:** E-spec `ERR 1 15 60` (line 31: the message table
declares 15 entries, 11 are defined at lines 433-443), `GRD 1 12 2` (line
32: the 3-entry category table at lines 444-447: LG, LP, AT), and the
tables AR/OUT/TEE (lines 33-35, declared, never referenced). I-specs: an
INFDS data structure exposing SFLLOC (bytes 378-379), a year/month overlay
on SXSDTE (XYY/XMM/XDD), and a date overlay (TEMDAT/TEMMM/TEMDD).

**Parameters (lines 52-55):** SXSBCH, RTIME and WXSSTD (Studio#; the third
added 14/6/19, change mark `14069` in the sequence area). None of the three
is ever used as a value -- the CLP passes 0, 0 and blank, and the operator's
keying of the screen governs everything.

**Program structure (tags, subroutines, key blocks):**

- `START` tag (line 80): WRITESCRN3 + EXFMT SCRN1, then the indicator
  clearing (`MOVEA '000000' *IN,21`, blank ERROR) and the subfile-position
  restore (`Z-ADD SFLLOC SFSTRT`).
- KA (Cmd 01, line 88): GOTO END.
- KB (Cmd 02, lines 95-115): SXM505 exam search; on a hit, CHAIN SGMEXML1
  loads exam number/name/base number, then NEWOPT (which reloads the list).
- KF (Cmd 06, lines 120-134): select-all loop over the current subfile
  (chains rows 1..SAVRRN; SEL='X' where SXSBCH is non-zero), then falls
  through directly into the validation block.
- Header validation (lines 136-226): exam code, exam existence, category
  record and category set, period, period month validity (SGM525), period
  year range (DAT506), studio.
- Indicators 02/03 (lines 231-242): field change -> NEWOPT; rollup key ->
  LDSFLE (next page).
- `N51` guard (line 247): empty subfile -> GOTO START.
- Row walk (lines 257-307): `1 DO SAVRRN XRRN` + CHAIN SCRN2 by record
  number; SEL code check; reporting-time checks; SEL='I' -> OPT='1' + CALL
  SXM635 (SXSBCH, RTIME as 20 positions, WXSSTD), then SEL cleared.
- `NKG` guard (line 309): GOTO START (F7 not pressed).
- KG block (lines 313-337): `1 DO SAVRRN XRRN` + CHAIN SCRN2; for each
  SEL='X' row CALL SXM634CL (SXSBCH, RTIME, WXSSTD); then GOTO END.
- `END` tag (lines 339-341): SETON LR, RETRN.
- `NEWOPT` BEGSR (lines 346-357): SETLL SXMSDHL2 on EXAMNO; zero RRN and
  SAVRRN; SETON 50 (SFLCLR) + WRITESCRN1; SETOF 50/51/55; EXSR LDSFLE.
- `LDSFLE` BEGSR (lines 361-426): up to SCRNSZ (11) rows; READE
  SXMSDHL2 from the current position; a row is listed only when SXSSTS='S',
  the year-month part of SXSDTE equals PERIOD, and the centre chains to
  SFCMST; the candidate count is the number of SXMSDD rows for the batch
  with SXDSTS='S'; each listed row is written to SCRN2 with SEL blank;
  SFSTRT and SAVRRN are set to the final RRN.

**Column-7 / change-marker audit:** 447 lines; **151** lines are comments
by the column-7 rule (column 7 = `*`); **0** lines have column 7 = `-`; all
other lines are active code, including the five lines whose sequence area
carries the 14/6/19 change mark `14069` (lines 55, 222, 226, 299, 326) and
the three lines whose sequence area starts with `|` (lines 223-225) -- in
all cases column 7 is blank, which marks the line active.

### 2.3 SXM632FM.DSPF (display file, 120 lines)

`DSPSIZ(24 80 *DS3)`, `CHGINPDFT(CS)`, `MSGLOC(24)`, `PRINT`. Three record
formats:

- **SCRN2** (SFL, KEEP): the subfile row -- SEL 1A B (ind 23), SXSBCH 8Y 0 O
  pink, EXMDTE 8Y 0 O blue EDTWRD('  /  /    '), CENTRE 30A O, CAND# 4Y 0 O
  red, RTIME 2Y 0 B (ind 24), plus five hidden fields (SGUNUM, STRNUM,
  SCLAED, SXSSTR, SXSDTE).
- **SCRN1** (SFLCTL SCRN2): SFLSIZ(0012) / SFLPAG(0011); CF01, CF07, CF02,
  CF06; `N55 ROLLUP(03)`; `CHANGE(02)`; KEEP/BLINK/OVERLAY; `N50 51
  SFLDSP`, `N50 SFLDSPCTL`, `50 SFLCLR`; SFSTRT SFLRCDNBR (hidden); literal
  'SXM632' (1,2); CTLCTR caption REFFLD MENUCTL (1,20); 'Date:' + SCDATE
  (1,65/71, yellow); title '  Licencee Lower Grade Exam Notifi-cation'
  (2,20); 'Time:' + TIME (2,65/71, yellow); column headings (8,3: "Sel
  Batch School - Exam Number Repo-rting"); EXAM 8A B (4,19, ind 21);
  PERIOD 6Y 0 B (5,19, ind 22) with hint '( YYYYMM )' (5,27); ENAME 40A O
  pink (4,28); 'Studio #.....:' + WXSSTD 8A B (6,19, ind 23, added 14/6/19).
- **SCRN3** (KEEP): CTLSCR caption REFFLD MENUCTL (22,2); legends 'Cmd 01 =
  Return' (23,2), 'Cmd 02 = Srch Exam' (23,31), 'Cmd 06 = Select All'
  (23,61), 'Select Record = X' (24,2, blue), 'View Detail = I' (24,31),
  'Cmd 07 = Accept' (24,63, red); ERROR 60A O red (21,11).

**Display file mismatch:** the RPG's F-spec (line 21) opens **SXM632FMCF**,
which is not staged. The staged SXM632FM carries the same program title
('SXM632'), the same three record formats and most field names, but it does
not define the work fields the RPG references (EXAMNO, EXMCAT, B#, MYM,
RRN, SAVRRN, SCRNSZ, TBLNAM, TBLVAL, ERRFDT, XYYMM, ZYYMM, OPT, GRD1/2/3,
SXSSTS, SXDSTS, SFFRDS, SXMNUM, SXMNAM, SGBNUM, SXECAT, CURDTE, OTDATE,
TEMDAT/TEMMM/TEMDD), and the detail call passes RTIME as 20 positions while
the staged row field is 2 display digits wide. The exact layout of
SXM632FMCF is "Unable to determine from source code." Screen statements in
this document cite the staged file and are the closest available evidence.
The sibling screens SXM636FM/SXM631FM show the same FMCF pattern (the RPG
opens a CF-named file; the staged FM is the base).

## 3. Functional Specification

### 3.1 What the module does (business language)

The module lets an exam administrator prepare and print the exam
notifications for a licensee centre's lower-grade examination. The
administrator keys (or searches) the examination, the exam period (YYYYMM)
and the studio number; the panel lists the matching examination schedule
sessions -- one row per schedule batch with its date, centre and candidate
count. The administrator marks the sessions to print (X) or to inspect
(I), supplies a reporting time of 1-60 minutes for each marked session, and
presses F7: each marked session is handed to the print program SXM634CL in
turn, and the program then ends. The panel changes nothing in the database;
it only selects and dispatches.

### 3.2 Inputs (panel fields)

| Field | Screen position | Type | Business meaning | Check |
|---|---|---|---|---|
| EXAM | 4,19 | 8A | examination code | mandatory; must exist in the exam master (ERR 01/02) |
| ENAME | 4,28 | 40A O | examination name (display, pink) | filled from the exam master / search |
| PERIOD | 5,19 | 6Y 0 | examination period YYYYMM | mandatory; valid calendar month (SGM525); year within option range (DAT506) (ERR 03/04 + DAT506 message) |
| WXSSTD | 6,19 | 8A | studio number (added 14/6/19) | mandatory (ERR 11) |
| SEL (row) | 10,3 | 1A | selection flag: X select / I view / blank | X, I or blank only (ERR 05) |
| RTIME (row) | 10,70 | 2Y 0 | reporting time in minutes | required on marked rows, 1-60 (ERR 09/10) |
| Function keys | -- | -- | Cmd 01 end; Cmd 02 search exam; Cmd 06 select all; Cmd 07 accept/print; rollup key (03) next page; field change (02) reload | -- |

### 3.3 Processing

1. The controller authorizes (SGM580, group SCH, level 1, 'SXM632') and
   calls the RPG with zero batch, zero time and blank studio.
2. Start-up: MENUCTL record 1 (captions via REFFLD), DATE10 (system date
   with century), DAT507 DMY->YMD into CURDTE (dead value), then NEWOPT
   positions the schedule file on the initial exam number and loads the
   first page.
3. Every pass: SCRN3 (legends) is written, SCRN1 is issued, highlights
   (indicators 21-24 range, batch-cleared with MOVEA from bit 21) and the
   error line are reset, and the subfile start position is restored from
   SFLLOC.
4. Cmd 02 (F2): SXM505 search; blank result clears the name; a hit loads
   exam number/name/base number and reloads the list (NEWOPT).
5. Cmd 06 (F6): every row of the current subfile with a non-zero batch is
   marked X; control falls into the validation chain.
6. Plain Enter (or after Cmd 06): the header validation chain runs in
   order (exam keyed / exists / category record / category in LG-LP-AT /
   period keyed / period month valid / period year in range / studio
   keyed); any failure re-issues the screen with the field highlighted.
7. When the header passes: a changed field (02) clears and reloads the
   list; the rollup key (03) loads the next page while records remain; an
   empty subfile simply re-issues.
8. Otherwise the row walk runs: invalid SEL -> ERR 05; a marked row with a
   zero or over-60 reporting time -> ERR 09/10; a row marked I is handed to
   SXM635 (batch, time as 20 positions, studio) and its flag is cleared.
9. F7 (Cmd 07): a second walk calls SXM634CL once per X row (batch, time,
   studio), then the program ends unconditionally.

### 3.4 Outputs

- Screen output only: the panel and the per-row X/I marks (subfile updates
  are the program's only write-family operations).
- One synchronous CALL to SXM634CL per X row on F7 (payload: batch,
  reporting time, studio) -- the actual notification printing; what
  SXM634CL produces is "Unable to determine from source code."
- One synchronous CALL to SXM635 per I row (payload: batch, reporting time
  as 20 positions, studio, plus the program's internal option flag set to
  1) -- the detail view; "Unable to determine from source code."
- No file writes, no spooled output and no batch job from this module. The
  `PRINT` keyword on the display file merely permits operator screen
  copies.

## 4. Logical Application Structure

| Layer | Component | Responsibility |
|---|---|---|
| Authorization | SXM632CL (CLP) + SGM580 | retrieve the profile, enforce group SCH / level 1 / program 'SXM632', end the run on any result other than 'OK' |
| Selection | SXM632 (RPG) + SXM632FMCF (display) | the panel: header keying, the 11-row schedule subfile, X/I marks, reporting times |
| Query | SGMEXML1, SXMECA, SXMSDHL2, SXMSDD, SFCMST, MENUCTL, OPTIONX (via DAT506) | all read-only: exam resolution, category guard, schedule listing, candidate counts, centre names, captions, year range |
| Dispatch | SXM634CL (print, F7 per X row) / SXM635 (detail, per I row) / SXM505 (search, Cmd 02) | the business effect of the module; none of the three sources is staged |
| Utilities | DATE10, DAT507, SGM525, DAT506 | system date, date-format conversion, calendar-month validity, year-range check |

The interactive job is the entire boundary: no background job, no message
queue, no data area, no OVRDBF. The module performs no transaction of its
own -- any persistence happens inside SXM634CL or SXM635.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[CLP: RTVUSRPRF then SGM580 auth, group SCH, level 1, program SXM632] --> B{Cancel code is OK}
    B -- no --> Z0[Exit CLP, screen never shown]
    B -- yes --> C[Call SXM632 with batch 0, time 0, studio blank]
    C --> D[Load MENUCTL captions, DATE10 date, DAT507 to YMD, position schedule file, load page]
    D --> E[Issue screen: exam code, period, studio, schedule subfile]
    E --> F{Key pressed}
    F -- Cmd 01 F1 --> Z[End program]
    F -- Cmd 02 F2 --> G[SXM505 exam search, fill code and name, reload list] --> E
    F -- Cmd 06 F6 --> H[Mark every non-zero batch row as X] --> J
    F -- Cmd 03 rollup --> I[Load next page, while records remain] --> E
    F -- plain Enter --> J{Exam code keyed}
    J -- no --> M1[Error 01, highlight exam code] --> E
    J -- yes --> K{Exam code found in exam master}
    K -- no --> M2[Error 02] --> E
    K -- yes --> L{Category of exam is LG, LP or AT}
    L -- no --> M3[Error 08, lower grade only] --> E
    L -- yes --> N{Period keyed, valid month, year in range}
    N -- no --> M4[Error 03, 04 or year-range message] --> E
    N -- yes --> O{Studio number keyed}
    O -- no --> M5[Error 11] --> E
    O -- yes --> P{Field changed since last pass}
    P -- yes --> Q[Clear and reload subfile] --> E
    P -- no --> R{Subfile has rows}
    R -- no --> E
    R -- yes --> S{Each row: selection is X or I or blank}
    S -- no --> M6[Error 05 on the row] --> E
    S -- yes --> T{Selected row: time keyed and 60 or less}
    T -- no --> M7[Error 09 or 10 on the row] --> E
    T -- yes --> U{Row marked I}
    U -- yes --> V[SXM635 view detail, clear row flag] --> E
    U -- no --> W{F7 pressed}
    W -- no --> E
    W -- yes --> X[For every X row: SXM634CL print with batch, time, studio]
    X --> Z
```

## 6. Decision Logic

Every decision below is a source-observable branch. "Re-issue" means: load
the message, highlight the field (indicator), GOTO START, keep the keyed
data.

| # | Decision | True -> | False -> | Source |
|---|---|---|---|---|
| D01 | CLP: SGM580 cancel code = 'OK' | call SXM632 | GOTO END (run over) | CLP 29 |
| D02 | Key KA (Cmd 01) | GOTO END (program ends) | continue | RPG 88 |
| D03 | Key KB (Cmd 02) | SXM505 search path | continue | RPG 95 |
| D04 | After search: EXAM blank | clear name, re-issue | load exam master, reload list | RPG 100-110 |
| D05 | Key KF (Cmd 06) | select-all loop, then validation | continue | RPG 120 |
| D06 | EXAM not blank | continue | ERR 01, highlight 21 | RPG 138 |
| D07 | EXAM chains to SGMEXML1 | load number/name/base number | ERR 02, highlight 21 | RPG 144 |
| D08 | EXAMNO chains to SXMECA | load category | ERR 08, highlight 21 | RPG 159 |
| D09 | Category equals LG or LP or AT | continue | ERR 08, highlight 21 | RPG 172-178 |
| D10 | PERIOD not zero | continue | ERR 03, highlight 22 | RPG 182 |
| D11 | SGM525 flag for period month = 'Y' (invalid) | ERR 04, highlight 22 | continue | RPG 202-209 |
| D12 | DAT506 flag = 'Y' (year out of range) | DAT506 message, highlight 22 | continue | RPG 212-219 |
| D13 | WXSSTD not blank | continue | ERR 11, highlight 23 | RPG 222 |
| D14 | Indicator 02 (field changed) | NEWOPT (clear + reload list), re-issue | continue | RPG 231 |
| D15 | Indicator 03 (rollup key) | LDSFLE (next page), re-issue | continue | RPG 239 |
| D16 | Indicator 51 (subfile has rows) | row walk | GOTO START | RPG 247 |
| D17 | Row chain by RRN hits | check the row | skip the row | RPG 258-259 |
| D18 | SEL not X/I/blank | ERR 05, highlight 23, park on row, re-issue | continue | RPG 261-269 |
| D19 | SEL non-blank and RTIME = 0 | ERR 09, highlight 24, re-issue | continue | RPG 274-281 |
| D20 | RTIME greater than 60 | ERR 10, highlight 24, re-issue | continue | RPG 283-289 |
| D21 | SEL = 'I' | OPT='1', CALL SXM635, clear SEL, re-issue | continue | RPG 292-304 |
| D22 | Indicator KG (F7) | F7 print walk | GOTO START | RPG 309, 313 |
| D23 | Row SEL = 'X' (in F7 walk) | CALL SXM634CL | skip the row | RPG 319-330 |
| D24 | LDSFLE: SXMSDHL2 read hits (ind 55 off) | test the row | end the page | RPG 372-374 |
| D25 | Row SXSSTS = 'S' | continue | skip (READER) | RPG 378 |
| D26 | Row year-month (MYM) = PERIOD | continue | skip (READER) | RPG 384 |
| D27 | Row centre chains to SFCMST | copy centre name | skip (READER) | RPG 396-398 |
| D28 | Candidate row SXDSTS = 'S' (LDSFLE) | increment CAND# | skip | RPG 408 |

## 7. State Transitions

The panel has no database state of its own; the states below describe the
screen session.

| State | Meaning | Event | Next state | Effect |
|---|---|---|---|---|
| AUTH | controller running | SGM580 returns 'OK' | BLANK | CALL SXM632 (zero batch, zero time, blank studio) |
| AUTH | controller running | SGM580 returns not 'OK' | EXIT (CLP) | screen never shown |
| BLANK | start-up screen | start-up completes | LISTED | NEWOPT: list loaded for the initial exam number (initial value defined in SXM632FMCF) |
| LISTED | list displayed | field change (02) or Cmd 02 hit | LISTED | subfile cleared (SFLCLR), list reloaded; all row marks and times lost |
| LISTED | list displayed | rollup key (03), records remain | LISTED | next page appended (RRN accumulates) |
| LISTED | list displayed | plain Enter, header or row invalid | REJECTED | message + highlight, keyed data kept |
| REJECTED | message shown | Enter | LISTED | re-issue, clear of highlights |
| LISTED | list displayed | row marked I (Enter pass) | DETAIL | SXM635 invoked (batch, time, studio); on return the row flag is cleared and the screen re-issues |
| LISTED | list displayed | F7 (Cmd 07) | PRINTING | per-X-row calls to SXM634CL in row order |
| PRINTING | print walk running | walk completes | EXIT | SETON LR, RETRN -- unconditional, no confirmation |
| any state | Cmd 01 (F1) | key | EXIT | GOTO END |

There is no "schedule status" state machine in this module: the schedule
status value 'S' is a read filter, and any status update after printing
would happen inside SXM634CL ("Unable to determine from source code.").

## 8. Business Rules

# Print Licencee Exam Notification
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S694 | Primary Program: SXM632 | Controller: SXM632CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Print
Licencee Exam Notification** module (menu S694). The screen combines a
selection header (examination code with its name, examination period in
YYYYMM form, and a studio number) with a scrollable list of examination
schedule records for that exam in that period. Each row shows the schedule
batch, the exam date, the centre name and the number of candidates, plus a
per-row reporting time. The operator marks rows **X** (select for printing)
or **I** (view detail), uses Cmd 02 to search an exam code, Cmd 06 to
select all rows, and Cmd 07 (F7) to accept: for every selected row the
module calls the partner print program `SXM634CL` -- synchronously, in the
user's own job -- and then ends.

The screen title in the staged display file is "Licencee Lower Grade Exam
Notification" (SXM632FM.DSPF lines 58-59) and the RPG header comment reads
"Printing of Lower Grade Exam Notification for licencee centres" (SXM632.RPG
lines 10-11).

Two source boundaries matter for this document:

1. **The display file actually referenced by the program is `SXM632FMCF`**
   (SXM632.RPG file specification, line 21), which is **not staged**. The
   staged `SXM632FM.DSPF` is a base/related version: it carries the same
   program title ('SXM632'), the same three record formats (SCRN1 main
   screen, SCRN2 subfile, SCRN3 legends) and most field names, but it
   lacks several fields the program uses (see Known Gaps). Screen-layout
   statements in this document cite the staged file and are marked
   accordingly.
2. **This program writes no business file.** The print work is delegated to
   `SXM634CL` (F7, per selected row) and the detail view to `SXM635`
   (row marked I); neither source is staged, so what they do is "Unable to
   determine from source code."

The content is derived strictly from the staged source:

- `SXM632CL.CLP` (controller, 39 lines)
- `SXM632.RPG` (interactive program, 447 lines; 151 lines are column-7 `*`
  comment lines, 0 are column-7 `-` lines -- the rest is active code)
- `SXM632FM.DSPF` (display file, 120 lines; record formats SCRN2, SCRN1,
  SCRN3)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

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
13. Modification History

## 1. System Overview

Exam notifications for licensee (franchise-run) centres are prepared on one
screen that acts as a print selector:

- **Header** -- system date and system time (yellow, lines 1-2 of the
  staged DSPF) and the programme captions from the central menu control
  file.
- **Selection fields** -- Examination Code plus its description (line 4,
  description shown in pink), Examination Period in YYYYMM form (line 5,
  with the on-screen hint "( YYYYMM )"), and Studio # (line 6, added
  14/6/19).
- **Schedule list (subfile, 11 rows per page)** -- each row shows: the
  selection flag (Sel), the schedule batch number, the exam date (displayed
  D/M/YYYY), the centre name, the candidate count and the reporting time in
  minutes. Five further fields are held on each row but not displayed
  (hidden fields in the staged DSPF: school group number, school number,
  calendar edition, centre number, schedule date in internal form).
- **Selection model** -- per row, `X` = select for printing, `I` = view
  detail; Cmd 06 marks every row of the current subfile pass with a
  non-zero batch number as X; Cmd 02 searches an examination code and
  rebuilds the list; the rollup key loads the next page (only while more
  schedule records remain); a change of the exam
  code, period or studio rebuilds the list (and clears all row marks).
- **Accept** -- Cmd 07 (F7, "Cmd 07 = Accept") calls the partner print
  program once per X row, in row order, with the row's batch, the row's
  reporting time and the studio number, and then the program ends.
- **Scope guard** -- only exams whose category code is LG, LP or AT (the
  program's GRD table) may be processed; anything else is rejected with
  "Printing is only allowed for Yamaha Lower Grade Examination!".
- The module runs entirely in the interactive job: the controller contains
  no SBMJOB, so nothing here runs as a batch job.
- The module writes no business data; the only writes in the program are
  updates to its own display subfile (the SEL flags).

## 2. How to Access This Module

- Menu: S694 -- Print Licencee Exam Notification.
- The controller `SXM632CL` performs the authorization before the screen
  ever appears:
  1. `RTVUSRPRF RTNUSRPRF(&ASUSR)` retrieves the signed-on user profile
     (CLP line 26).
  2. `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM
     &CANCOD &STRNUM &SPELVL)` where `&MINLVL = 1` (decimal 1 0) and
     `&PRGNM = 'SXM632'` (CLP lines 9, 16, 27-28). User group **SCH**,
     minimum access level **1**, and the program name matches the program
     actually called (`SXM632`) -- there is no cross-naming quirk in this
     module.
  3. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- any other result
     ends the program before SXM632 is reached (CLP line 29).
  4. `CALL PGM(SXM632) PARM(&BATCH &RTIME &STDO#)` (CLP line 37). The
     controller passes `&BATCH` (decimal 8 0, value 0), `&RTIME` (decimal
     2 0, value 0) and `&STDO#` (character 8, **no initial value -- blank**).
     The internal user number returned by SGM580 (`&INNBR`) is **not**
     passed on: the partner programs never see the operator's user number
     from this call.
  5. The former two-parameter call is preserved as a comment above the
     active call: `/** 14/6/19  CALL PGM(SXM632) PARM(&BATCH &RTIME) **/`
     (CLP line 36), replaced when the studio parameter was added.
- The RPG program runs **in the interactive job** -- the CLP contains no
  `SBMJOB` and no `MSGJOBQ`; the print program is called synchronously
  from the RPG.

## 3. User Stories

Short summary (full stories with acceptance criteria are in the companion
User Stories document):

- As an exam administrator I can open the panel only with school-user
  rights, so that only authorized staff reach it.
- As an exam administrator I can key (or search) the exam, the period and
  the studio, so that the schedule list shows exactly the sessions I need.
- As an exam administrator I see each listed schedule with its date,
  centre and candidate count, so that I know what each notification covers.
- As an exam administrator I mark rows X or I, key per-row reporting times,
  so that I control exactly what is printed and what I inspect.
- As an exam administrator I get a precise message with the offending field
  highlighted when my data is wrong, so that I correct exactly the right
  field.
- As an exam administrator I press F7 to print the selected notifications
  and the run ends, so that a print run is a deliberate, closed action.

## 4. Business Rules

### BR-01 -- Access requires a passed school-user authorization

Only a user in school-user group **SCH** with access level at least **1**
for program **SXM632** reaches the screen. The controller calls `SGM580`
with the user group, minimum level, internal user number, user level,
program name, cancel code, school number and special level; if the returned
cancel code is not `OK` the controller ends immediately.

Evidence: SXM632CL.CLP lines 9, 16, 26-29.

### BR-02 -- The module runs entirely in the interactive job

The controller calls the RPG program directly and the RPG calls the print
program directly; there is no `SBMJOB`, no job-queue option lookup and no
spooled batch anywhere in the 39-line CLP. All screen activity and every
print call happen in the user's own job.

Evidence: SXM632CL.CLP (no SBMJOB/MSGJOBQ/MENU16 anywhere).

### BR-03 -- Screen captions come from the central menu control file

At start-up the program opens `MENUCTL`, chains record 1 (no miss handler)
and closes it; the two caption fields are referenced into the screen
(`CTLCTR` top line, `CTLSCR` bottom line, both REFFLD-referenced from
MENUCTL in the staged DSPF). If record 1 is missing the captions simply
display blank and the program continues.

Evidence: SXM632.RPG lines 59-61; SXM632FM.DSPF lines 53, 106.

### BR-04 -- The header shows the system date and time

At start-up the program calls `DATE10` to obtain the system date with
century (displayed yellow on line 1 of the staged DSPF) and the time is
shown on line 2 by the display file. The same date is also converted
DMY to YMD into a working value (`CURDTE`) whose only assignment is dead
code -- nothing reads it afterwards (see Known Gaps).

Evidence: SXM632.RPG lines 64-72; SXM632FM.DSPF lines 56-65.

### BR-05 -- The examination code is mandatory and must exist

A blank exam code is rejected with error 1 ("Exam Code must not be blanks
!"). A keyed code must be found in the exam master logical file
`SGMEXML1`; on a hit the exam number, the exam name (shown in pink) and
the school base number are loaded -- the base number is stored but never
used afterwards. A missing code is rejected with error 2 ("Exam Code does
not exist, please check !"). The exam number obtained here positions the
schedule search (SETLL), so the list contents are always scoped to the
keyed exam.

Evidence: SXM632.RPG lines 138-157 (validation), 100-110 (search path),
348 (SETLL on exam number).

### BR-06 -- Cmd 02 (F2) searches the examination code

Cmd 02 calls the exam search program `SXM505` with the exam code as an
in/out parameter. If the search returns a blank code, the name is cleared
and the screen is re-issued without validation. On a hit, the exam number,
name and school base number are loaded, the subfile is cleared, and the
schedule file is repositioned and reloaded from the start of that exam
number (the NEWOPT step calls the page loader); the screen is then
re-issued. A second list-load immediately afterwards (line 113) is
commented out. The source of `SXM505` is not staged, so its selection
behaviour is "Unable to determine from source code."

Evidence: SXM632.RPG lines 95-115.

### BR-07 -- Only exams of the lower-grade family may be processed

The exam number must exist in the exam category file `SXMECA` (chain by
exam number) and the exam's category must equal one of the three codes in
the program's GRD table: **LG**, **LP**, **AT**. A missing category record
or an out-of-set category is rejected with error 8 ("Printing is only
allowed for Yamaha Lower Grade Examination!"), which is used for both
failures. The business meaning of the LP and AT codes is "Unable to
determine from source code." (the module title and screen text identify
the family as the licensee lower-grade exams).

Evidence: SXM632.RPG lines 159-178 (guard), 444-447 (GRD table).

### BR-08 -- The exam period is mandatory, a valid calendar month, and within the allowed year range

The period is keyed as YYYYMM and passes three checks:

1. A zero period is rejected with error 3 ("Exam Period must not be blank
   !").
2. The program builds the first day of the period month (YYYYMM01 in
   internal form, converted to D/M/YYYY) and calls `SGM525`, the
   calendar-validity checker (month 01-12, day within month, leap-year
   aware). An invalid month -- for example a period whose month part is
   13-99 -- is rejected with error 4 ("Exam Period not valid, please check
   !").
3. `DAT506` checks the year of the period against the system option year
   range (option records 9911/9912 of the option file). On failure the
   utility's own message ("Year MUST be within ... and ...") is displayed
   in the error line and the screen is re-issued.

Evidence: SXM632.RPG lines 182-219; SGM525.rpg lines 25-48; DAT506.rpg
lines 33-64.

### BR-09 -- The studio number is mandatory

A blank studio number is rejected with error 11 ("Please enter Studio #.")
with the studio field highlighted. This check was added on 14/6/19 together
with the studio parameter. The controller declares its studio variable
without an initial value, so every session starts with a blank studio and
the operator must always key it before anything can be accepted.

Evidence: SXM632CL.CLP lines 21, 36-37; SXM632.RPG lines 55, 222-226;
SXM632FM.DSPF lines 95-100.

### BR-10 -- The schedule list shows only listed-status schedules of the keyed exam and period at known centres

One page (up to 11 rows) is loaded by positioning the schedule logical
file `SXMSDHL2` on the exam number and reading forward. A schedule record
is listed only when all of the following hold:

- its schedule status is `S`;
- the year-month part of its schedule date equals the keyed exam period;
- its centre number is found in the centre master `SFCMST` (the centre
  description is shown on the row; a record with an unknown centre is
  skipped).

The row's candidate count is the number of candidate detail records
(`SXMSDD`) for that schedule batch whose candidate status is `S`. The
exam date is converted from internal form to D/M/YYYY for display. The
meaning of status values other than `S` (for schedules and for candidates)
is "Unable to determine from source code."

Evidence: SXM632.RPG lines 361-426 (LDSFLE subroutine), 346-357 (NEWOPT).

### BR-11 -- Per-row selection codes: X selects, I views, anything else is rejected

On each pass over the subfile, a row whose selection flag is not X, I or
blank is rejected with error 5 ("Please key in X=SELECT and I=VIEW Detail
only !"), the row is highlighted, and the subfile position is parked on
that row.

Evidence: SXM632.RPG lines 261-269; SXM632FM.DSPF lines 110-114 (legends).

### BR-12 -- A reporting time is required on selected rows and is capped at 60 minutes

For every row with a non-blank selection flag: a zero reporting time is
rejected with error 9 ("Reporting Time must not be blank !"); a reporting
time greater than 60 is rejected with error 10 ("Reporting Time must not
be longer than 60 minutes !"). In both cases the row's time field is
highlighted and the subfile position is parked on the row.

Evidence: SXM632.RPG lines 274-289; SXM632FM.DSPF lines 29-31 (row time
field and highlight).

### BR-13 -- Cmd 06 (F6) selects all rows with a non-zero batch number

Cmd 06 walks the subfile and sets the selection flag to X on every row
whose batch number is non-zero (in practice every listed row, since the
batch number is the key of each schedule record). The pass then falls
through into the normal validation -- there is no direct return to the
screen after a select-all.

Evidence: SXM632.RPG lines 120-136 (KF block falls into "Validate Input").

### BR-14 -- I (view detail) delegates to the partner detail program

A row marked I is validated (reporting time rules of BR-12), then the
program sets its option flag to 1 and calls `SXM635` with the row's batch
number, the row's reporting time (passed as 20 positions) and the studio
number. The row's selection flag is then cleared and the screen is
re-issued. The source of `SXM635` is not staged, so the detail screen it
produces is "Unable to determine from source code."

Evidence: SXM632.RPG lines 292-304.

### BR-15 -- F7 (Cmd 07, Accept) prints per selected row and then ends the program

With F7 pressed and every row valid, the program walks the subfile again
and, for every row whose selection flag is X, calls `SXM634CL` with the
row's batch number, the row's reporting time and the studio number. The
call is synchronous and happens once per selected row, in subfile order,
inside the user's job. After the walk the program ends unconditionally --
even if no row was selected. A commented-out block (lines 328-329) that
would have ended the program after the first non-X row is dead. The source
of `SXM634CL` is not staged, so the notification layout and any status or
audit updates it performs are "Unable to determine from source code." No
return value from `SXM634CL` is inspected.

Evidence: SXM632.RPG lines 313-337 (KG block), 339-341 (END tag).

### BR-16 -- Changing the search fields or paging rebuilds the list

The staged DSPF declares `CHANGE(02)` and `ROLLUP(03)` on the main record.
A change of the exam code, period or studio (indicator 02) repositions the
schedule file on the exam number and reloads the first page. The rollup key
(indicator 03) loads the **next** page of the list -- the RPG comment reads
"LOAD NEXT PAGE" and the list read advances forward -- and the key is
available only while further schedule records remain (DSPF condition N55,
set when the schedule read runs out). The current subfile position is
tracked by the subfile start record-number field (SFSTRT), set from the
subfile location at each screen issue and from the last row number after
each page load. The subfile is cleared (SFLCLR, indicator 50) before every
rebuild, so the X/I marks and the per-row reporting-time entries made on
the previous list are lost when the list is rebuilt: the operator must
re-mark rows after start-up, after Cmd 02 and after every change of exam,
period or studio.

Evidence: SXM632FM.DSPF lines 39-40, 47-50; SXM632.RPG lines 86, 90, 229-242,
346-357, 361-426.

### BR-17 -- Errors are shown in the red line with field highlighting

Every rejection loads a 60-character message from the program's message
table (11 entries, numbers 1-11) into the red error line of the bottom
record, and switches on the indicators that highlight the offending field
(exam code, exam period, studio, or the row's time). Before every screen
issue the program clears the highlight indicators (21-26) and blanks the
error line, so no stale highlight survives. The year-range failure (BR-08)
displays the 34-character message produced by `DAT506` instead of a table
entry.

Evidence: SXM632.RPG lines 83-84 (clearing), 215-219 (DAT506 message),
433-443 (message table); SXM632FM.DSPF line 116 (error line).

### BR-18 -- This program writes no business record

Every file the program opens is input-only (the display file is the only
non-disk file). The only write-family opcodes in the active code update the
program's own display subfile (the SEL flags). All persistence, if any,
happens inside `SXM634CL` or `SXM635`, whose sources are not staged.

Evidence: SXM632.RPG lines 21-28 (file specifications), zero disk-file
WRITE/UPDAT/DELET opcodes in the active code.

## 5. Process Flow

1. Controller retrieves the user profile and calls SGM580 (group SCH,
   minimum level 1, program SXM632). Cancel code other than OK ends the
   run before the screen appears.
2. Controller calls SXM632 with batch 0, reporting time 0 and a blank
   studio number.
3. SXM632 loads the MENUCTL captions, takes the system date (DATE10) and
   converts it to internal form (DAT507), positions the schedule file on
   the (initial) exam number and loads the first page of the subfile.
4. The screen is issued: exam code, exam period, studio number, and the
   schedule list (up to 11 rows: batch, exam date, centre name, candidate
   count, time).
5. Function keys: Cmd 01 (F1) ends the program. Cmd 02 (F2) runs the exam
   code search (SXM505), fills code and name, rebuilds the list and
   returns to the screen without validating. Cmd 06 (F6) marks every
   non-zero batch row X, then falls through into validation.
6. On a plain Enter (or after Cmd 06), the program validates, in order:
   exam code keyed; exam code exists; exam number has a category of LG, LP
   or AT; period keyed; period a valid calendar month (SGM525); period
   year within the option range (DAT506); studio keyed.
7. Any failure loads the error text, highlights the field, and re-issues
   the screen with the keyed data kept.
8. When the header passes: a changed field (02) clears and rebuilds the
   list and returns; the rollup key (03) loads the next page (while more
   schedule records remain) and returns; an empty subfile simply returns.
9. Otherwise the program walks the subfile rows: invalid selection code
   gives error 5; a selected row with a blank or over-60 reporting time
   gives error 9/10; a row marked I is handed to SXM635 (view detail),
   its flag cleared, and the screen is re-issued.
10. With F7 (Cmd 07) the program walks the subfile again and calls
    SXM634CL once per X row (batch, time, studio), then ends the program.

```mermaid
flowchart TD
    A[CLP: RTVUSRPRF then SGM580 auth, group SCH, level 1, program SXM632] --> B{Cancel code is OK}
    B -- no --> Z0[Exit CLP, screen never shown]
    B -- yes --> C[Call SXM632 with batch 0, time 0, studio blank]
    C --> D[Load MENUCTL captions, DATE10 date, DAT507 to YMD, position schedule file, load page]
    D --> E[Issue screen: exam code, period, studio, schedule subfile]
    E --> F{Key pressed}
    F -- Cmd 01 F1 --> Z[End program]
    F -- Cmd 02 F2 --> G[SXM505 exam search, fill code and name, rebuild list] --> E
    F -- Cmd 06 F6 --> H[Mark every non-zero batch row as X] --> J
    F -- Cmd 03 rollup --> I[Load next page, while records remain] --> E
    F -- plain Enter --> J{Exam code keyed}
    J -- no --> M1[Error 01, highlight exam code] --> E
    J -- yes --> K{Exam code found in exam master}
    K -- no --> M2[Error 02] --> E
    K -- yes --> L{Category of exam is LG, LP or AT}
    L -- no --> M3[Error 08, lower grade only] --> E
    L -- yes --> N{Period keyed, valid month, year in range}
    N -- no --> M4[Error 03, 04 or year-range message] --> E
    N -- yes --> O{Studio number keyed}
    O -- no --> M5[Error 11] --> E
    O -- yes --> P{Field changed since last pass}
    P -- yes --> Q[Reposition and reload subfile] --> E
    P -- no --> R{Subfile has rows}
    R -- no --> E
    R -- yes --> S{Each row: selection is X or I or blank}
    S -- no --> M6[Error 05 on the row] --> E
    S -- yes --> T{Selected row: time keyed and 60 or less}
    T -- no --> M7[Error 09 or 10 on the row] --> E
    T -- yes --> U{Row marked I}
    U -- yes --> V[SXM635 view detail, clear row flag] --> E
    U -- no --> W{F7 pressed}
    W -- no --> E
    W -- yes --> X[For every X row: SXM634CL print with batch, time, studio]
    X --> Z
```

## 6. Validation Rules

All header checks run on every plain-Enter pass and after Cmd 06, in the
listed order; row checks run only when the subfile is not empty (BR-11 to
BR-13). "Ind." = the screen field highlighted when the rule fails.

| # | Rule | Failure message | Ind. | Source lines |
|---|---|---|---|---|
| V01 | Exam code keyed | ERR,01 | 21 | 138-142 |
| V02 | Exam code exists in exam master | ERR,02 | 21 | 144-151 |
| V03 | Exam number exists in exam category file | ERR,08 | 21 | 159-164 |
| V04 | Exam category is LG, LP or AT | ERR,08 | 21 | 166-178 |
| V05 | Exam period keyed | ERR,03 | 22 | 182-185 |
| V06 | Period is a valid calendar month (SGM525) | ERR,04 | 22 | 201-209 |
| V07 | Period year within option year range (DAT506) | DAT506 message | 22 | 211-219 |
| V08 | Studio number keyed | ERR,11 | 23 | 222-226 |
| V09 | Row selection code is X, I or blank | ERR,05 | 23 | 261-269 |
| V10 | Reporting time keyed (selected rows) | ERR,09 | 24 | 274-281 |
| V11 | Reporting time not greater than 60 (selected rows) | ERR,10 | 24 | 283-289 |

## 7. Data Entities

| Entity (business term) | Physical/logical file | How this module uses it |
|---|---|---|
| Menu control | MENUCTL (record 1) | Read: screen captions |
| Exam master | SGMEXML1 (logical) | Read: validate exam code, get exam number, name, school base number |
| Exam category | SXMECA | Read: the lower-grade family guard (category must be LG, LP or AT) |
| Exam schedule | SXMSDHL2 (logical) | Read: the listed rows (status, batch, date, centre); positioned on exam number |
| Exam candidate | SXMSDD | Read: candidate count per schedule batch (status S only) |
| Exam centre | SFCMST | Read: validate centre number, get centre description |
| Selection subfile | SXM632FMCF (display file referenced by the RPG; not staged) with staged base SXM632FM | The panel itself: header fields plus the 11-row schedule list |
| Year range option | OPTIONX (records 9911/9912, via DAT506) | Read: the allowed year window for the exam period |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called from | Parameters (order) | Role |
|---|---|---|---|
| SGM580 | SXM632CL line 27 | user group 'SCH', user profile, min level (1), internal no, user level, program name 'SXM632', cancel code, school no, special level | School-user authorization |
| DATE10 | SXM632.RPG line 64 | system date out (with century) | System date |
| DAT507 | SXM632.RPG lines 67, 194, 388 | in-date, in-form, out-form, out-date | Date format conversion |
| SXM505 | SXM632.RPG line 97 (Cmd 02) | exam code (in/out) | Exam code search -- source not staged |
| SGM525 | SXM632.RPG line 202 | date in, flag out | Calendar-date validity |
| DAT506 | SXM632.RPG line 212 | date in, flag out, 34-char message out | Year-range check against option records 9911/9912 |
| SXM635 | SXM632.RPG line 296 (row I) | batch (8), reporting time (20 positions), studio (8) | View detail -- source not staged |
| SXM634CL | SXM632.RPG line 323 (F7, per X row) | batch (8), reporting time (full field), studio (8) | Print the exam notification -- source not staged |

### Database Files Used

See the Data Entities table in section 7. All files are opened
input-only; the module writes nothing to disk.

## 9. Security and Authorization

- Pattern: **SGM580** (the standard school-user check), called from the CLP
  before the RPG program starts.
- Parameters: user group **SCH**, user profile (RTVUSRPRF), minimum level
  **1** (decimal 1 0), internal user number (out), user level (out), program
  name **'SXM632'**, cancel code (out), school number (out), special level
  (out).
- Cross-naming quirk: **none** -- the program name passed ('SXM632') matches
  the program actually called (SXM632).
- Denial: cancel code not `OK` ends the CLP immediately; the screen is never
  shown.
- In-program: no further authorization checks. Notably, the internal user
  number obtained by SGM580 is **not** passed to SXM632 (the controller
  passes batch, time and studio instead), so the partner programs SXM635
  and SXM634CL cannot identify the operator from this call path.
- The screen carries no record-selection authorization; everything listed
  is read-only master/schedule data plus the user's own keyed input.

## 10. Error Messages

The message table (SXM632.RPG lines 433-443) declares 15 entries but
defines 11; numbers 12-15 are absent from the staged source. Texts below
are verbatim from source, including original spelling and punctuation.

| # | Message (verbatim) | Status | Used at (RPG line) |
|---|---|---|---|
| 01 | Exam Code must not be blanks ! | ACTIVE | 140 |
| 02 | Exam Code does not exist, please check ! | ACTIVE | 148 |
| 03 | Exam Period must not be blank ! | ACTIVE | 183 |
| 04 | Exam Period not valid, please check ! | ACTIVE | 206 |
| 05 | Please key in X=SELECT and I=VIEW Detail only ! | ACTIVE | 264 |
| 06 | No Records available for select, please check ! | DEAD | never used |
| 07 | Please select only Lower Grade Examination ! | DEAD | never used (the category guard uses 08) |
| 08 | Printing is only allowed for Yamaha Lower Grade Examination! | ACTIVE | 161, 175 |
| 09 | Reporting Time must not be blank ! | ACTIVE | 276 |
| 10 | Reporting Time must not be longer than 60 minutes ! | ACTIVE | 284 |
| 11 | Please enter Studio #. | ACTIVE | 224 |

Two messages (06, 07) are defined but never raised by the active code.

## 11. Known Gaps and Business Risks

1. **The actual display file is not staged.** The F-spec references
   `SXM632FMCF`; the staged member is `SXM632FM`. The staged file matches
   the program's three record formats, title and most fields, but the
   program also uses fields that the staged file does not define (among
   them: the exam number, exam category, batch copy, year-month copy, page
   counter, saved/current record-number fields, the table-name and
   table-value key fields, the validity flag, the two date work fields,
   the option flag, the three category work fields, the converted system
   date, and the subfile location), and the detail call passes the
   reporting time as 20 positions while the staged row field is 2
   display-digits wide. The exact layout of SXM632FMCF is "Unable to
   determine from source code."
2. **Print and detail partners are not staged.** `SXM634CL` (the F7 print
   target) and `SXM635` (the I view target) are absent from staging: the
   notification layout, any audit/status updates, and the detail screen are
   "Unable to determine from source code." No return value from SXM634CL is
   inspected, so a failed or partial print is invisible to this program.
3. **Fragile subfile walking.** All three passes (Cmd 06 select-all, the
   Enter validation pass, and the F7 print pass) iterate `1 DO SAVRRN
   XRRN`, chaining subfile rows by relative record number. The counters
   (RRN, SAVRRN) accumulate across page loads: rollup appends rows after
   the existing ones instead of replacing the page, and the subfile is
   cleared (SFLCLR, indicator 50) only at start-up, after Cmd 02 and after
   a field change. The staged base display file holds SFLSIZ 12 / SFLPAG
   11, so rows written beyond 12 by a second page load have no home under
   the staged definition; with the actual SXM632FMCF unstaged, the
   multi-page behaviour is "Unable to determine from source code."
4. **Unconditional exit after F7.** The program ends after the F7 walk
   regardless of selection state or print outcome; the operator has no
   on-screen confirmation that printing completed.
5. **Status semantics are undocumented.** Only schedule status `S` and
   candidate status `S` are listed/counted; the meaning of other status
   values is "Unable to determine from source code." (no DDS staged).
6. **Initial list content is data-dependent.** The first page load runs
   with the exam-number field at its display-file initial value (unknown --
   field defined in SXM632FMCF); what the subfile shows before the operator
   keys an exam code is "Unable to determine from source code."
7. **Dead code of note.** The converted system date (CURDTE) is computed but
   never read; the KEYFDS key list (table name / table value) is defined but
   never used; the school base number (BASE#) is loaded from the exam master
   but never used; the AR/OUT/TEE tables are declared but never referenced;
   a SETOF/READC subfile-read block is commented out (lines 252-255); an
   ELSE/GOTO-END block inside the F7 walk is commented out (lines 328-329);
   messages 06 and 07 are never raised; ERR table entries 12-15 are
   undefined.
8. **The studio parameter is always passed blank.** The CLP declares its
   studio variable without an initial value and never assigns it, so every
   session begins at the "Please enter Studio #." prompt (BR-09).
9. **Sibling drift (S695, SXM636).** The sibling "Print Licencee Exam
   Schedule" module is a different design (single batch-number screen,
   print delegated to a CLP-launched batch job SXM637); the two share the
   family conventions and the slot-2 "not exist, please check !" message
   phrasing but no detectable code copy.
10. **Staging condition.** The staged SXM632.RPG contains 25 non-ASCII
    bytes confined to the sequence-number area (columns 1-6); none affect
    the active code columns. The CLP and DSPF are clean.

## 12. Considerations for Modernisation

- Reconcile the display file naming: resolve SXM632FM vs SXM632FMCF into a
  single staged, documented definition so the screen layout is provable.
- Replace the record-number subfile walking with a plain subfile read; the
  current from/to/by pattern with a shared key field is the module's
  biggest correctness unknown.
- Pass the authorized user identity to SXM635/SXM634CL (or re-authenticate
  inside them) so print/detail activity is attributable to the operator.
- Inspect the result of the print call and surface a completion or failure
  message instead of exiting silently.
- Move the 11-message table into a proper message file and retire the dead
  entries (06, 07, 12-15).
- Remove the dead fields, tables and key list (section 11.7) and document
  the schedule/candidate status codes and the LG/LP/AT category codes in
  the data dictionary.
- Add a miss handler (or a fallback caption) for the MENUCTL chain.
- Make the studio number explicit in the controller (initial value or
  prompt) rather than relying on a blank variable.

## 13. Modification History

Evidence comes from the source headers and in-line notes (no separate
history file is staged).

| Date (as recorded) | Author (as recorded) | Change | Evidence |
|---|---|---|---|
| 23 Feb 2011 | TeeCH | Program created ("Printing of Lower Grade Exam Notification for licencee centres") | RPG lines 8-11 |
| 08 Feb 2012 | TeeCH | "Remove logic to end loop when no records being selected." | RPG lines 13-16; the commented-out subfile-read block at lines 252-255 is the preserved remnant |
| 140619 (14/6/19) | TAYLH | Add studio number parameter: CLP variable + 3rd call parameter (old 2-parameter call kept as a comment) and the "Please enter Studio #." check in the RPG | CLP lines 3, 21, 36-37; RPG lines 55, 222-226, 299, 326; DSPF lines 95-100 |

The staged display file carries WDS/PW1/UT1 re-save stamps (20190614 TAYLH;
91/05/17 VINCENT REL-R03M00; same-day QPGMR REL-R08M00) -- legacy
regeneration markers, not code changes. No further change notes are
recorded in the staged source.

## 9. User Stories

# Print Licencee Exam Notification

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Print
Licencee Exam Notification module (SXM632CL/SXM632) from the point of view
of the people who use it. Stories are written in plain business language and
grouped by theme so that business stakeholders, product owners and testers
can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must
be true for the story to be considered complete.

Three boundaries matter when reading the criteria:

1. The module is a **print selector, not a printer**. It collects the exam,
   the period, the studio and the row selections, and hands every selected
   row to the partner print program SXM634CL on F7. The source of SXM634CL
   is not staged, so criteria about the notification layout stop at the
   call ("Unable to determine from source code.").
2. The module writes **no business record**; it never changes a schedule
   or a candidate status itself. Any status or audit work happens inside
   SXM634CL or SXM635, which are not staged.
3. Only exams of the **lower-grade family** (category LG, LP or AT) can be
   processed here; the panel rejects every other exam outright.

---

## Metadata

| Field | Value |
|---|---|
| Module | Print Licencee Exam Notification (S694) |
| Primary Program | SXM632 (selection/print-dispatch panel, 447 source lines) |
| Controller | SXM632CL (39 source lines) |
| Display File | SXM632FMCF (referenced by the program, not staged); staged base SXM632FM.DSPF (3 record formats SCRN1/SCRN2/SCRN3, 120 source lines) |
| Called print program | SXM634CL (per selected row on F7) -- source not staged |
| Called detail program | SXM635 (per row marked I) -- source not staged |
| Batch job | none -- everything runs in the interactive job (no SBMJOB, no MSGJOBQ) |
| Menu | S694 Print Licencee Exam Notification |
| Business Area | Music School Administration -- licensee lower-grade examination notifications |
| Primary Users | Exam administration staff with school-user group SCH and access level 1 or higher |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM632CL.CLP, SXM632.RPG, SXM632FM.DSPF (staged); SGM580, DATE10, DAT507, SGM525, DAT506 (staged references); MENUCTL, SGMEXML1, SXMECA, SXMSDHL2, SXMSDD, SFCMST, OPTIONX (files referenced, no DDS staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Getting to the panel safely | US-01, US-02 | Authorized entry, a screen I can trust |
| E2 -- Preparing the notification run | US-03, US-04, US-05 | Pick the exam, search for it, mark the rows |
| E3 -- Running the print and closing | US-06, US-07 | Clear rejections, F7 print and exit |

---

## Epic E1 -- Getting to the panel safely

### US-01 -- Only authorized exam administrators can open the panel

**As a** exam administrator,
**I want to** be checked against my school-user rights before the print
panel appears,
**so that** nobody without notification-printing authority can reach it.

**Acceptance criteria**

1. Before the screen is shown, the controller performs the standard
   school-user check (SGM580) for user group SCH, minimum access level 1,
   program name SXM632 (BR-01).
2. If the check returns anything other than OK, the program ends
   immediately and the screen is never displayed (BR-01).
3. The whole run, including every print call, happens in my own interactive
   job -- no background job is started (BR-02).

### US-02 -- The panel shows reliable context before I start typing

**As a** exam administrator,
**I want to** see the standard programme captions and today's date and time
at the top of the panel,
**so that** I am working in the right programme and I know the current date
while I key the exam period.

**Acceptance criteria**

1. The top and bottom caption lines come from the central menu control file
   (MENUCTL, record 1) -- the same captions used across the examination
   menus (BR-03).
2. The system date (with century) is shown on line 1 and the system time on
   line 2 of the screen (BR-04).
3. If the menu control record is missing, the captions show blank and the
   panel still opens -- the missing record does not stop the session
   (BR-03; source-observable behaviour, no miss handler exists).
4. The screen is titled "Licencee Lower Grade Exam Notification" and tells
   me the selection codes: Select Record = X, View Detail = I (staged DSPF
   lines 58-59, 110-114).

---

## Epic E2 -- Preparing the notification run

### US-03 -- I pick the exam, the period and the studio and see the matching sessions

**As a** exam administrator,
**I want to** key the examination code, the examination period (YYYYMM) and
the studio number, and immediately see the matching examination schedule
rows,
**so that** I know exactly which notifications are available for the
session I am preparing.

**Acceptance criteria**

1. The screen offers: Examination Code with its description (line 4, shown
   in pink), Examination Period in YYYYMM form (line 5, hint "( YYYYMM )")
   and Studio # (line 6, added 14/6/19) (BR-05, BR-08, BR-09).
2. Keying or changing the exam code, period or studio reloads the list and
   clears all my row marks and reporting-time entries; the list shows up
   to 11 rows per page, and the rollup key advances to the next page while
   more sessions remain (BR-16).
3. Each row shows: the selection flag, the schedule batch number, the exam
   date in D/M/YYYY form, the centre name, the candidate count and the
   reporting time in minutes (BR-10).
4. Only schedule sessions that are in listed status (S), whose year-month
   equals the keyed period, and whose centre is a known centre are listed;
   the candidate count counts only candidates in listed status (S)
   (BR-10).
5. Only lower-grade exams pass: a keyed exam whose category is not one of
   LG, LP or AT is rejected with "Printing is only allowed for Yamaha
   Lower Grade Examination!" (BR-07).
6. The exam period is checked as a valid calendar month and as a year
   within the system option year range before any rows are processed
   (BR-08).
7. The studio number must be keyed before anything can be accepted
   (BR-09).

### US-04 -- I can search for the exam code I do not remember

**As a** exam administrator,
**I want to** use Cmd 02 to search the examination code,
**so that** I can find an exam by its name or other attribute and let the
panel fill the code in for me.

**Acceptance criteria**

1. Cmd 02 (F2) opens the exam code search; if the search returns a code,
   the panel loads the exam name (shown in pink) and rebuilds the schedule
   list for that exam before returning to the screen (BR-06).
2. If the search returns nothing, the code and the name are cleared and the
   panel is re-issued without validation (BR-06).
3. What the search lets me find by (name, partial code, etc.) is determined
   by the search program SXM505, whose source is not staged -- "Unable to
   determine from source code."

### US-05 -- I mark exactly the rows to print, and I can inspect a row before printing

**As a** exam administrator,
**I want to** mark rows X to select them for printing, mark a row I to view
its detail, and use Cmd 06 to select every row in one action,
**so that** I control precisely what is printed and I can check any
session before it goes to the printer.

**Acceptance criteria**

1. Each row accepts only X (select), I (view detail) or blank; any other
   character is rejected with "Please key in X=SELECT and I=VIEW Detail
   only !" and the row highlighted (BR-11).
2. Every row that carries a selection needs a reporting time of at least 1
   and at most 60 minutes; violations are rejected with the row's time
   field highlighted (BR-12).
3. Cmd 06 (F6) marks every row with a non-zero batch number as X and then
   continues into the normal validation -- it never bypasses the checks
   (BR-13).
4. A row marked I is handed to the detail program SXM635 with the row's
   batch number, its reporting time and the studio number; afterwards the
   row's flag is cleared and the screen is re-issued. What the detail
   screen shows is "Unable to determine from source code." (SXM635 not
   staged) (BR-14).
5. Nothing I do on the panel changes any schedule or candidate data in the
   database -- the only marks stored anywhere are my X/I selections on the
   screen (BR-18).

---

## Epic E3 -- Running the print and closing

### US-06 -- I get a precise rejection with the offending field highlighted

**As a** exam administrator,
**I want to** get one specific message in the red line with the exact field
highlighted whenever something is wrong,
**so that** I correct the right field and re-issue without re-keying the
whole panel.

**Acceptance criteria**

1. Header rejections, in check order: exam code not keyed (error 01), exam
   code does not exist (02), exam not in the lower-grade family (08), exam
   period not keyed (03), exam period not a valid month (04), period year
   outside the allowed range (the year-range utility's own message), studio
   not keyed (11) -- each highlights its own field (BR-05 to BR-09, BR-17).
2. Row rejections: invalid selection code (05), reporting time blank (09),
   reporting time longer than 60 minutes (10) -- each highlights the
   offending row field and parks the cursor on that row (BR-11 to BR-12).
3. My keyed data is preserved on every rejection; I re-issue with Enter and
   continue from where I stopped (BR-17).
4. No stale highlight survives: before every screen issue the highlights
   are cleared and the error line blanked (BR-17).

### US-07 -- I press F7, the selected notifications are printed, and the run ends

**As a** exam administrator,
**I want to** press Cmd 07 (F7) to print every selected notification and
have the program end when it is done,
**so that** a print run is a deliberate, closed action.

**Acceptance criteria**

1. On F7, the program walks the subfile once and calls the print program
   SXM634CL once per row marked X, in row order, passing the row's batch
   number, its reporting time and the studio number (BR-15).
2. The calls are synchronous and happen in my own job -- I see the print
   activity as it occurs (BR-15, BR-02).
3. After the walk the program ends unconditionally, whether or not any row
   was selected; there is no on-screen confirmation that printing
   completed, and no result of a print call is inspected (BR-15).
4. What SXM634CL prints and whether it updates any status is "Unable to
   determine from source code." (source not staged).

---

## Traceability

| Story | Business Rules (BR) | Source evidence |
|---|---|---|
| US-01 | BR-01, BR-02 | SXM632CL.CLP lines 9, 16, 26-29, 37; no SBMJOB in CLP |
| US-02 | BR-03, BR-04 | SXM632.RPG lines 59-72; SXM632FM.DSPF lines 53, 56-65, 106, 110-114 |
| US-03 | BR-05 to BR-10, BR-16 | SXM632.RPG lines 100-226, 346-426; SXM632FM.DSPF lines 20-50, 95-100 |
| US-04 | BR-06 | SXM632.RPG lines 95-115 |
| US-05 | BR-11 to BR-14, BR-18 | SXM632.RPG lines 120-136, 261-304, 313-341 |
| US-06 | BR-17 (with BR-05 to BR-12) | SXM632.RPG lines 83-84, 138-289, 433-443 |
| US-07 | BR-15, BR-02 | SXM632.RPG lines 313-341 |

## 9A. Embedded ERD (Business View)

# Print Licencee Exam Notification

## Entity Relationship Diagram (Business View)

> **Module:** Print Licencee Exam Notification (SXM632CL / SXM632)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SXM632CL_Print_Licencee_Exam_Notification)
> **Physical Files:** MENUCTL, SFCMST, SGMEXML1 (logical), SXMECA, SXMSDHL2 (logical), SXMSDD, OPTIONX (via DAT506); the display file referenced by the program is SXM632FMCF (not staged), staged base SXM632FM
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| USER | AS/400 user profile (RTVUSRPRF) | user profile name | Supplies the profile to SGM580 for authorization; the internal user number it returns is NOT forwarded to SXM632 (see design notes) |
| MENU_CONTROL | MENUCTL (record 1) | control record no | Top and bottom screen captions |
| EXAM | SGMEXML1 (logical; physical file DDS not staged) | exam code | Validates the Examination Code field; supplies the exam number, exam name and school base number |
| EXAM_CATEGORY | SXMECA | exam number | The lower-grade family guard: the exam's category must be LG, LP or AT |
| EXAM_SCHEDULE | schedule file, read through logical view SXMSDHL2 (DDS not staged) | positioned on exam number | The listed rows: schedule batch, schedule date, schedule status, centre number |
| EXAM_CANDIDATE | SXMSDD | schedule batch number | Candidate count per schedule batch; only candidates in status S are counted |
| EXAM_CENTRE | SFCMST | centre number | Validates the schedule row's centre; supplies the centre name shown on the row |
| YEAR_RANGE_OPTION | OPTIONX (records 9911 and 9912, read by DAT506) | option record no | The allowed year window for the keyed exam period |
| SELECTION_SUBFILE | display file SXM632FMCF (not staged); staged base SXM632FM SCRN2 | relative record number (RRN) | The panel itself: exam/period/studio header plus the 11-row schedule list with X/I flags and reporting times |
| PRINT_REQUEST | (no physical file -- 3-parameter call handed to SXM634CL on F7) | n/a | One request per selected row: batch number, reporting time, studio number |
| DETAIL_REQUEST | (no physical file -- 3-parameter call handed to SXM635 on a row marked I) | n/a | One request per detail row: batch number, reporting time (passed as 20 positions), studio number |
| EXAM_SEARCH_REQUEST | (no physical file -- 1-parameter call handed to SXM505 on Cmd 02) | n/a | One request per Cmd 02: exam code in/out |

Note: this module **writes no business file at all**. Every file SXM632
opens is input-only (the display file is the only non-disk file). The only
write-family opcodes in the active code update the program's own display
subfile (the SEL flags). All persistence, if any, happens inside SXM634CL
or SXM635, which are not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**

```mermaid
erDiagram
    USER ||--o{ SELECTION_SUBFILE : "keys exam, period, studio"
    USER ||--o{ PRINT_REQUEST : "F7 accepts selected rows"
    USER ||--o| DETAIL_REQUEST : "I row view detail"
    USER ||--o| EXAM_SEARCH_REQUEST : "Cmd 02 exam code search"
    EXAM ||--o| EXAM_CATEGORY : "guard reads the category"
    EXAM ||--o{ EXAM_SCHEDULE : "sessions run one exam"
    EXAM_CENTRE ||--o{ EXAM_SCHEDULE : "sessions held at a centre"
    EXAM_SCHEDULE ||--o{ EXAM_CANDIDATE : "candidate detail rows per batch"
    EXAM_SCHEDULE ||--o| SELECTION_SUBFILE : "listed rows shown on the panel"
    SELECTION_SUBFILE ||--o| PRINT_REQUEST : "X rows handed to SXM634CL"
    SELECTION_SUBFILE ||--o| DETAIL_REQUEST : "I rows handed to SXM635"
    YEAR_RANGE_OPTION ||--o| SELECTION_SUBFILE : "bounds the keyed period year"
    MENU_CONTROL ||--o| SELECTION_SUBFILE : "captions shown on the panel"

    USER {
        char PROFILE "signed-on user profile, 10 characters"
        numeric INNBR "internal user number returned by SGM580, not forwarded"
    }

    MENU_CONTROL {
        numeric CTLREC "record 1"
        char CTLCTR "top caption, line 1 col 20"
        char CTLSCR "bottom caption, line 22 col 2"
    }

    EXAM {
        char EXAM "exam code keyed, 8 characters"
        numeric SXMNUM "exam number"
        char SXMNAM "exam name, shown in pink"
        numeric SGBNUM "school base number, loaded but unused"
    }

    EXAM_CATEGORY {
        numeric EXAMNO "exam number, file key"
        char SXECAT "exam category, 2 characters"
    }

    EXAM_SCHEDULE {
        numeric EXAMNO "exam number, position key"
        numeric SXSBCH "schedule batch number, shown in pink"
        char SXSSTS "schedule status, S listed"
        numeric SXSDTE "schedule date YMD, packed 8"
        numeric SXSSTR "centre number, 3 digits"
    }

    EXAM_CANDIDATE {
        numeric SXSBCH "schedule batch number, SETLL key"
        char SXDSTS "candidate status, S counted"
    }

    EXAM_CENTRE {
        numeric SXSSTR "centre number, file key"
        char SFFRDS "centre description, copied to the 30-character row field"
    }

    YEAR_RANGE_OPTION {
        numeric REC9911 "option record 9911, from year"
        numeric REC9912 "option record 9912, to year"
    }

    SELECTION_SUBFILE {
        char EXAM "exam code, line 4"
        numeric PERIOD "exam period YYYYMM, line 5"
        char WXSSTD "studio number, line 6, added 14/6/19"
        char SEL "row flag, X select or I view"
        numeric SXSBCH "row batch number"
        numeric EXMDTE "row exam date D/M/YYYY display"
        char CENTRE "row centre name, 30 characters"
        numeric CANDX "row candidate count"
        numeric RTIME "row reporting time in minutes"
    }

    PRINT_REQUEST {
        numeric SXSBCH "batch number"
        numeric RTIME "reporting time, full field"
        char WXSSTD "studio number, 8 characters"
    }

    DETAIL_REQUEST {
        numeric SXSBCH "batch number"
        numeric RTIME "reporting time, passed as 20 positions"
        char WXSSTD "studio number, 8 characters"
    }

    EXAM_SEARCH_REQUEST {
        char EXAM "exam code in and out, 8 characters"
    }
```

## 3. Entity Definitions

### 3.1 USER

The signed-on AS/400 profile. The controller retrieves it with RTVUSRPRF
and passes it to SGM580 (group SCH, minimum level 1, program SXM632). The
internal user number SGM580 returns (INNBR) is **not** passed on: the
controller calls SXM632 with a zero batch number, a zero reporting time
and a blank studio number instead, so the operator identity does not flow
into the partner programs from this path.

### 3.2 MENU_CONTROL

Record 1 of MENUCTL. Two fields (CTLCTR, CTLSCR) are referenced into the
screen by REFFLD and display as the top (line 1, col 20) and bottom
(line 22, col 2) captions. Read at start-up with no miss handler.

### 3.3 EXAM

Exam master, read through the logical file SGMEXML1 keyed on the 8-character
exam code. A hit supplies the exam number (positions the schedule search),
the exam name (shown in pink on line 4) and the school base number (stored,
never used afterwards). A miss rejects the panel with error 02.

### 3.4 EXAM_CATEGORY

Exam category file SXMECA, keyed on the exam number. The exam's category
(SXECAT, 2 characters) must equal one of the three codes in the program's
GRD table (LG, LP, AT, source lines 444-447); a missing record or an
out-of-set category rejects the panel with error 08. The business meaning
of the LP and AT codes is "Unable to determine from source code."

### 3.5 EXAM_SCHEDULE

The licensee exam schedule, read through the logical view SXMSDHL2
positioned on the exam number (SETLL) and read forward. A record is listed
only when its schedule status (SXSSTS) is S, the year-month part of its
schedule date (SXSDTE, packed YMD) equals the keyed period, and its centre
number (SXSSTR) exists in the centre master. The batch number (SXSBCH) is
the row's identity for the print and detail calls.

### 3.6 EXAM_CANDIDATE

Exam candidate detail SXMSDD, positioned on the schedule batch number
(SETLL) and read to the end of the batch's range. Only rows whose candidate
status (SXDSTS) is S are added to the row's candidate count (CAND#, 4
display digits).

### 3.7 EXAM_CENTRE

Examination centre master SFCMST, keyed on the schedule row's centre number.
The description (SFFRDS) is copied into the 30-character row field CENTRE;
a row whose centre is not found is skipped from the list.

### 3.8 YEAR_RANGE_OPTION

Option records 9911 (from year) and 9912 (to year) of OPTIONX, read and
compared inside DAT506. On failure the utility's 34-character message
("Year MUST be within ... and ...") is displayed in the red error line.

### 3.9 SELECTION_SUBFILE

The panel. The main record (SCRN1 of the staged base) carries the exam code
(line 4), the exam period in YYYYMM form (line 5), the studio number
(line 6, added 14/6/19) and the exam name (line 4, output, pink). The
subfile record (SCRN2) holds, per row: the selection flag SEL (X/I/blank),
the batch number (pink), the exam date in D/M/YYYY form (blue), the centre
name, the candidate count (red) and the reporting time in minutes; five
further fields are hidden on the row (school group number, school number,
calendar edition, centre number, schedule date in internal form). The staged
base declares SFLSIZ 12 / SFLPAG 11; the file the program actually opens
(SXM632FMCF) is not staged.

### 3.10 PRINT_REQUEST

One per row marked X, issued on F7 in row order, synchronously, in the
user's job: batch number (SXSBCH), reporting time (RTIME, full field) and
studio number (WXSSTD). No return value is inspected. What SXM634CL does
with the request is "Unable to determine from source code."

### 3.11 DETAIL_REQUEST

One per row marked I, issued during the Enter pass: batch number (SXSBCH),
reporting time passed as 20 positions (wider than the staged 2-digit row
field) and studio number (WXSSTD), after the program sets its internal
option flag to 1. The row's flag is cleared afterwards. What SXM635 shows
is "Unable to determine from source code."

### 3.12 EXAM_SEARCH_REQUEST

One per Cmd 02 press: the exam code as a single in/out parameter handed to
SXM505. On a blank result the name is cleared; on a hit the exam master
re-read fills number, name and base number and the list is rebuilt.

## 4. Relationship Descriptions

- One USER may key and accept many SELECTION_SUBFILE sessions over time;
  each accepted F7 run yields one PRINT_REQUEST per row marked X.
- One EXAM has at most one EXAM_CATEGORY row; a missing row or a category
  outside LG/LP/AT rejects the panel (error 08).
- One EXAM is run by many EXAM_SCHEDULE rows; the schedule file is always
  positioned on the exam number, so the listed rows are always scoped to
  the keyed exam.
- One EXAM_CENTRE hosts many EXAM_SCHEDULE rows; each row is held at
  exactly one centre, and rows with an unknown centre are skipped.
- One EXAM_SCHEDULE batch has many EXAM_CANDIDATE rows; only candidates
  with status S are counted on the row.
- Only EXAM_SCHEDULE rows with schedule status S whose year-month equals
  the keyed period appear on the SELECTION_SUBFILE.
- One SELECTION_SUBFILE row yields at most one PRINT_REQUEST (flag X) or
  one DETAIL_REQUEST (flag I) per pass; the flags and reporting times do
  not survive a list rebuild.
- YEAR_RANGE_OPTION bounds the year part of the keyed period through
  DAT506.
- MENU_CONTROL record 1 captions the panel during all activity.

## 5. Key Design Notes

1. **Read-only module.** SXM632 is a pure selection/print-dispatch panel:
   six input-only disk files plus the display file. All persistence, if
   any, sits in SXM634CL or SXM635.
2. **The print path is a synchronous per-row call.** F7 walks the subfile
   and calls SXM634CL once per X row in the user's own interactive job;
   there is no SBMJOB anywhere in the controller (unlike the sibling
   SXM636CL, which submits SXM637 as a batch job).
3. **The category guard is a table, not a file flag.** The allowed family
   is the 3-entry GRD table {LG, LP, AT} in the source; both a missing
   category record and an out-of-set category produce the same message 08.
4. **Date duality.** The period is keyed as YYYYMM (packed 6 0); the
   schedule date is packed YMD; display form is D/M/YYYY via DAT507;
   calendar validity is checked by SGM525 (month/day, leap-year aware) and
   the year window by DAT506 (OPTIONX 9911/9912).
5. **Operator identity does not flow through.** The controller uses the
   profile and internal user number only for SGM580; the parameters passed
   to SXM632 are a zero batch, a zero time and a blank studio, so
   SXM635/SXM634CL cannot identify the operator from this call path.
6. **Display file mismatch.** The F-spec opens SXM632FMCF; the staged base
   SXM632FM carries the same three record formats, title and most fields,
   but not the work fields the program uses (exam number, category,
   record counters, table key, validity flag, date work fields, option
   flag, category work fields, subfile location). The exact layout of
   SXM632FMCF is "Unable to determine from source code."

## 6. Known Gaps and Migration Notes

1. **No DDS staged for any referenced file.** MENUCTL, SGMEXML1, SXMECA,
   SXMSDHL2, SXMSDD, SFCMST and OPTIONX have no staged definitions; field
   names and keys above are those referenced by SXM632's active code and
   by DAT506.
2. **SXM632FMCF not staged.** The actual display file is absent; the
   staged SXM632FM is a base/related version. The exact row layout and
   subfile sizing of the live screen is "Unable to determine from source
   code."
3. **SXM634CL, SXM635 and SXM505 not staged.** The notification layout,
   any status or audit updates, the detail screen and the search
   behaviour are "Unable to determine from source code."
4. **Status semantics undocumented.** Only schedule status S and candidate
   status S are listed/counted; the meaning of other values is "Unable to
   determine from source code." (no DDS staged).
5. **Category codes partially undocumented.** LG is identified by the
   module and screen text as the licensee lower-grade family; the meaning
   of LP and AT is "Unable to determine from source code."
6. **Hidden row fields are unreferenced.** SGUNUM, STRNUM and SCLAED on
   the staged subfile row are never referenced by the active RPG code.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | (embedded mermaid, no image file) | mermaid source embedded in section 2; markdown-only build, no rendered image |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged sources in 01_SOURCE_FILE\SXM632CL_Print_Licencee_Exam_Notification. ASCII only, no rendered images; mermaid fenced block for Figure 4. |

## 10. Validation Rules

All header checks run on every plain-Enter pass and after Cmd 06, in the
listed order (the search-key handler returns to the screen first; the
F7 walk is the final gate). Row checks run only when the subfile is not
empty. "On-screen effect" is always: the red message on line 21, the named
field highlighted, and a redisplay that keeps the keyed data.

| # | Test | Failure message |
|---|---|---|
| V0 | SGM580 (SCH, min level 1, PRGNM 'SXM632') returns 'OK' (CLP) | controller exits at END; SGM580's own error handling, panel never runs |
| V01 | exam code keyed | 01 "Exam Code must not be blanks !" |
| V02 | exam code exists in SGMEXML1 | 02 "Exam Code does not exist, please check !" |
| V03 | exam number exists in SXMECA | 08 "Printing is only allowed for Yamaha Lower Grade Examination!" (used for the missing-category case) |
| V04 | exam category is LG, LP or AT (GRD table) | 08 (same message as V03) |
| V05 | exam period keyed (not zero) | 03 "Exam Period must not be blank !" |
| V06 | period is a valid calendar month (SGM525, via first-day-of-month construction) | 04 "Exam Period not valid, please check !" |
| V07 | period year within option year range (DAT506, OPTIONX 9911/9912) | DAT506's own 34-character message ("Year MUST be within ... and ...") |
| V08 | studio number keyed (added 14/6/19) | 11 "Please enter Studio #." |
| V09 | row selection code is X, I or blank | 05 "Please key in X=SELECT and I=VIEW Detail only !" |
| V10 | reporting time keyed on marked rows (not zero) | 09 "Reporting Time must not be blank !" |
| V11 | reporting time not greater than 60 on marked rows | 10 "Reporting Time must not be longer than 60 minutes !" |

All failures re-issue the panel; none abort the job. Messages 06 and 07 are
defined but never raised (dead, section 17).

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Exam notification (to be printed) | the 3-value F7 request to SXM634CL, one per X row | the unit of output of the screen; the panel itself stores nothing |
| Examination schedule session | one subfile row (batch, date, centre, candidate count) | the selectable unit; read from SXMSDHL2 |
| Examination (code) | SGMEXML1 (logical) | validates the code, supplies the exam number, name and (unused) base number |
| Exam category | SXMECA + the GRD table | the lower-grade family guard (LG/LP/AT) |
| Examination centre | SFCMST | validates the row's centre, supplies the name |
| Candidate detail | SXMSDD | the per-row candidate count (status S only) |
| Year range option | OPTIONX records 9911/9912 (via DAT506) | bounds the period year |
| Screen captions | MENUCTL record 1 | start-up only (REFFLD on the screen) |
| Operator identity | profile + internal user number inside the CLP | **not** forwarded to SXM632 or the partner programs |
| Selection state | the subfile SEL flags + RTIME values | volatile; wiped by every list rebuild (SFLCLR) |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| SXM632FMCF | DSPF (not staged) | CF E WORKSTN KINFDS INFDS | the actual display file (SCRN1/SCRN2/SCRN3); staged base SXM632FM |
| MENUCTL | PF (staged; CTLSRC) | IF E DISK UC, CHAIN record 1 (start-up) | captions; the chain's hit/miss is never tested (ind 99 unused) |
| SXMSDHL2 | LF (not staged) | IF E K DISK, SETLL + READE by exam number | the listed schedule rows (NEWOPT/LDSFLE) |
| SXMSDD | PF/LF (not staged) | IF E K DISK, SETLL + READE by schedule batch | candidate count per batch (LDSFLE) |
| SGMEXML1 | LF (not staged) | IF E K DISK, CHAIN by exam code | exam number + name + base number (Cmd 02 and Enter) |
| SXMECA | PF (not staged) | IF E K DISK, CHAIN by exam number | the category guard (Enter) |
| SFCMST | PF (not staged) | IF E K DISK, CHAIN by centre number | centre name per listed row (LDSFLE) |
| OPTIONX | PF (not staged) | read by DAT506 (CHAIN 9911, CHAIN 9912) | the year-range window for the period |

### 12.2 Key relationships

See section 9A (embedded ERD). In short: the **exam number** is the hub --
it resolves from the keyed code (SGMEXML1), drives the category guard
(SXMECA) and positions the schedule listing (SXMSDHL2). Each listed row
fans out to the **centre master** (name) and to the **candidate detail**
(count). The keyed **period** is validated against the calendar (SGM525)
and the **year range** (OPTIONX via DAT506). Authorization sits entirely
outside these entities (SGM580 and its files inside the CLP step). No file
is written by this module.

### 12.3 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full mermaid source is embedded in section 9A (ERD document); the
entity overview, definitions and relationship descriptions are there as
well.

## 13. Data Flow

1. Signed-on profile -> SGM580 -> cancel code 'OK' + internal user number
   + school number (CLP lines 26-29). The internal user number is dropped
   here -- it is not passed on.
2. CLP -> SXM632: &BATCH (0), &RTIME (0), &STDO# (blank) -- all
   uninitialized controller variables (CLP line 37).
3. Start-up: MENUCTL record 1 -> captions (via the display file's REFFLD);
   DATE10 -> SCDATE (system date with century, displayed) and the time;
   DAT507 DMY->YMD -> CURDTE (dead value, section 23.6).
4. NEWOPT: SETLL SXMSDHL2 on the exam number; SFLCLR; LDSFLE: up to 11 rows
   -> SXMSDHL2 (status/date/centre filters) -> SFCMST (centre name) ->
   SXMSDD (candidate count) -> SCRN2.
5. Every pass: SCRN3 (legends) written; SCRN1 issued; input fields EXAM /
   PERIOD / WXSSTD + per-row SEL / RTIME back in.
6. Cmd 02: EXAM (in/out) -> SXM505; on hit SGMEXML1 -> EXAMNO / ENAME /
   BASE#; NEWOPT reloads the list.
7. Enter: SGMEXML1 (existence), SXMECA (category), SGM525 (month
   validity), DAT506 (year range, message out); then the row walk:
   SXM635 (batch, time as 20 positions, studio) per I row.
8. F7: SXM634CL (batch, time, studio) per X row; then RETRN.
9. No other data leaves or enters the job; **this module writes no file**
   and nothing is spooled.

## 14. User Interface Analysis

A 24x80 green screen, three record formats (staged base SXM632FM; the
actual file SXM632FMCF is not staged).

**SCRN1 (SFLCTL, the main record):**

- Row 1: literal 'SXM632' (white, 1,2) + CTLCTR caption (REFFLD MENUCTL,
  reverse, white, 1,20) + 'Date:' (1,65) + SCDATE 8Y 0 yellow high at 1,71,
  EDTWRD('  /  /    ').
- Row 2: title '  Licencee Lower Grade Exam Notifi-cation' (white, 2,20) +
  'Time:' (2,65) + DDS TIME yellow at 2,71.
- Row 3 (yellow, high): 'Exam Code....:' label at 4,4; row 5: 'Exam
  Period..:' at 5,4; row 6: 'Studio #.....:' at 6,4 -- all white labels.
- Row 4: EXAM 8A B turquoise at 4,19 (indicator 21) + ENAME 40A O pink at
  4,28.
- Row 5: PERIOD 6Y 0 B turquoise at 5,19 (indicator 22) + hint '( YYYYMM )'
  at 5,27.
- Row 6: WXSSTD 8A B at 6,19 (indicator 23; the field and label were added
  14/6/19).
- Rows 8-9: column headings (white, underlined): "Sel  Batch    School
  - Exam     Number   Repo-rting" (Sel at col 3, Batch at 6, School/centre
  at 17, Exam date at 49, Number/candidates at 61, Reporting time at 70).
- Row 21: ERROR 60A **red** at 21,11 -- the in-program message line
  (MSGLOC(24) reserves row 24 for system messages).
- Keys: CF01, CF02, CF06, CF07 unconditional; `N55 ROLLUP(03)` -- the
  rollup key is available only while further schedule records remain;
  `CHANGE(02)` fires on a change of any keyed field; KEEP/BLINK/OVERLAY.
- Subfile control: SFLSIZ 12 / SFLPAG 11 (RPG loads 11 per page, SCRNSZ=11);
  `50 SFLCLR` (subfile cleared whenever NEWOPT writes the control record
  with indicator 50 on); `N50 SFLDSPCTL` / `N50 51 SFLDSP`; SFSTRT
  SFLRCDNBR (hidden).

**SCRN2 (the subfile row):** SEL 1A B at 10,3 (ind 23); SXSBCH 8Y 0 O pink
at 10,6, EDTCDE(Z); CENTRE 30A O at 10,17; EXMDTE 8Y 0 O blue at 10,49,
EDTWRD('  /  /    '); CAND# 4Y 0 O red at 10,61, EDTCDE(Z); RTIME 2Y 0 B at
10,70, EDTCDE(Z) (ind 24); hidden: SGUNUM 6S 0, STRNUM 3S 0, SCLAED 8S 0,
SXSSTR 3S 0, SXSDTE 8S 0 (the first three are never referenced by the RPG).

**SCRN3 (legends, written every pass):** CTLSCR caption (REFFLD MENUCTL,
22,2); 'Cmd 01 = Return' (23,2); 'Cmd 02 = Srch Exam' (23,31); 'Cmd 06 =
Select All' (23,61); 'Select Record = X' (24,2, blue); 'View Detail = I'
(24,31); 'Cmd 07 = Accept' (24,63, **red**).

Note: the legend prints 'Cmd 01 = Return' although the code ends the
program (KA -> GOTO END).

## 15. Reports

None from this program. SXM632 produces no printed or spooled output of its
own; `PRINT` on the display file merely permits operator screen copies. The
exam notifications themselves are produced by SXM634CL (called once per X
row on F7), whose source is not staged -- the notification layout, the
printer file used and any spool files created are "Unable to determine from
source code." There is no batch job to hand anything over to.

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 (from CLP) | CALL | in: 'SCH', user profile, MINLVL 1, PRGNM 'SXM632'; out: internal no, user level, CANCOD 'OK'/other, school no, special level |
| SXM632 (from CLP) | CALL | in: &BATCH (0), &RTIME (0), &STDO# (blank) -- all uninitialized controller variables |
| SXM505 | CALL | Cmd 02: exam code (in/out, 8 characters); **source not staged** -- search behaviour untraceable |
| SXM635 | CALL | row marked I: SXSBCH, RTIME as 20 positions, WXSSTD; internal flag OPT='1' set beforehand; **source not staged** |
| SXM634CL | CALL | F7, once per X row: SXSBCH, RTIME (full field), WXSSTD; no return value inspected; **source not staged** |
| DATE10 | CALL | start-up: system date with century (SCDATE) + time |
| DAT507 | CALL | 3 uses: start-up SCDATE DMY->YMD (dead CURDTE); period first-day YMD->DMY; per listed row SXSDTE YMD->DMY (EXMDTE) |
| SGM525 | CALL | Enter: calendar validity of the period month (first-day construction); flag out |
| DAT506 | CALL | Enter: year range vs OPTIONX 9911/9912; flag + 34-character message out |
| SGMEXML1 / SXMECA / SXMSDHL2 / SXMSDD / SFCMST / MENUCTL | file CHAIN / SETLL+READE | read-only lookups (section 12.1) |

No SBMJOB, no job queue, no message queue, no data area, no OVRDBF, no
member services, no FTP/OLE/mail. **The module is entirely in-job
interactive**, and the module's own job writes no file at all.

## 17. Error Handling

- Eleven in-program messages in the `ERR` table (E-spec line 31: `ERR 1 15
  60` -- the table **declares 15 entries, only 11 are defined** at lines
  433-443; slots 12-15 are absent). **Two of the eleven are dead**: 06
  ("No Records available for select, please check !") and 07 ("Please
  select only Lower Grade Examination !") -- neither is referenced by any
  active line; the category guard uses 08 for both its failures.
- A failure never stops the program: `MOVEL ERR,n ERROR`, SETON the
  highlight indicator (21 exam code, 22 period, 23 studio/row flag, 24 row
  time), `GOTO START` (redisplay, keyed data kept). Before every issue the
  highlight range is batch-cleared (`MOVEA '000000' *IN,21`, line 83) and
  the error line blanked (line 84), so no stale highlight survives.
- The year-range failure (DAT506) bypasses the table: the utility's own
  34-character message is loaded into ERROR directly (line 215).
- Where a lookup miss has no message of its own, the flow reports the
  business consequence in the next check (exam existence 02, category 08,
  centre skip in LDSFLE). The MENUCTL chain's hit/miss (ind 99) is never
  tested: the captions arrive via the display file's REFFLD.
- The OPM idiom `Nnn DO ... GOTO START ... ENDDO` is used for every
  chain/lookup miss branch (standard OPM polarity: the file indicator is
  set when the I/O **fails**, so `N90 DO` = record found).
- No MONITOR, no *PSSR, no escape handling in CLP or RPG. Since the panel
  writes nothing, an escape inside a lookup ends the job; the only business
  writes in the call chain happen inside SXM634CL/SXM635, whose error
  handling is "Unable to determine from source code."
- No return value from SXM634CL or SXM635 is inspected: a failed or
  partial print (or detail) is invisible to this program, which simply
  ends after the F7 walk.
- SGM580 (which runs before this program) performs its own error handling
  inside the authorization check.

## 18. Security

- **Entry gate (the only effective gate)**: SGM580 with user group
  **'SCH'**, minimum level **1**, program name **'SXM632'** -- called from
  the CLP after `RTVUSRPRF` (line 26). The **PRGNM has no cross-naming
  quirk**: 'SXM632' is exactly the program the CLP calls (contrast the
  family exception SGM664CL -> 'SWS556', and the IU family's GETUSR with
  USRGRP='EDU', MINLVL='C').
- **In-job, no batch**: the controller contains no SBMJOB/MSGJOBQ/GETQJ;
  the panel and every print call run in the menu job. (The batch-print CLPs
  of the family that use MBRGET/ADDMBR/ZAPMBR do not apply to this module;
  the sibling SXM636CL does submit a batch job, this one does not.)
- **Operator identity is not propagated**: the internal user number
  SGM580 returns (&INNBR) is dropped; the CLP passes its own zero batch,
  zero time and blank studio to SXM632, and SXM632 passes only row data to
  SXM635/SXM634CL. The partner programs cannot identify the operator from
  this call path.
- **No in-program authorization**: after the CLP gate there are no further
  checks; everything the panel lists is read-only master/schedule data plus
  the operator's own keyed input, and the panel writes no business record.
- **No step confirmation on F7**: F7 hands the selected rows straight to
  SXM634CL (no prompt, no summary) and the program ends without a
  completion message.
- **Direct-call path**: calling SXM632 directly bypasses SGM580 entirely;
  object authority on the program is the only protection on that path.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S694] --> CLP[SXM632CL]
  CLP --> S580[SGM580 school user authorization]
  S580 --> MP[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  CLP --> PGM[SXM632]
  PGM --> DSP[(SXM632FMCF, not staged; staged base SXM632FM)]
  PGM --> D10[DATE10 system date and time]
  PGM --> D507[DAT507 date format conversion]
  PGM --> S525[SGM525 calendar month check]
  PGM --> D506[DAT506 year range check]
  PGM --> D506F[(OPTIONX 9911 9912)]
  PGM --> F505[SXM505 exam search, Cmd 02, NOT STAGED]
  PGM --> W634[SXM634CL print notification, F7 per X row, NOT STAGED]
  PGM --> W635[SXM635 view detail, row I, NOT STAGED]
  PGM --> RF[(MENUCTL SGMEXML1 SXMECA SXMSDHL2 SXMSDD SFCMST)]
```

Figure 3 -- call hierarchy (render separately). SGM580's internals are
outside this module's scope; SXM634CL, SXM635 and SXM505 are not staged, so
anything below them is "Unable to determine from source code."

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S694c [S694 components]
    CLP[SXM632CL]
    PGM[SXM632]
    DSP[SXM632FMCF, staged base SXM632FM]
  end
  CLP --> AUTH[SGM580]
  AUTH --> AUTHF[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  PGM --> DSP
  PGM --> MCT[(MENUCTL)]
  PGM --> EXF[(SGMEXML1)]
  PGM --> CAT[(SXMECA)]
  PGM --> SCH[(SXMSDHL2)]
  PGM --> CND[(SXMSDD)]
  PGM --> CTR[(SFCMST)]
  PGM --> D2[(OPTIONX, via DAT506)]
  PGM --> U1[DATE10 DAT507 SGM525 DAT506]
  PGM --> F505[SXM505 NOT STAGED]
  PGM --> W634[SXM634CL NOT STAGED]
  PGM --> W635[SXM635 NOT STAGED]
```

Figure 2 -- component dependency (render separately). Solid edges are proven
by F-specs and operations in SXM632/SXM632CL, and every file edge is
**read** access: the module contains no write, update or delete opcode on
any disk file.

## 21. Logical Architecture

Two-tier OPM with the effect layer pushed out: the single RPG is
simultaneously the query layer (exam resolution, the category guard, the
schedule listing with candidate counts), the validation layer (the section
10 chain) and the dispatch layer (the F7 per-row hand-off and the I-row
detail call) -- yet it contains no write, update, delete or clear opcode on
any disk file. Consequences:

- The interactive job is the transaction boundary, and this module performs
  no transaction at all: the only persistence happens inside SXM634CL or
  SXM635, whose commit behaviour is "Unable to determine from source
  code."
- Coupling to the helper programs (SXM505, SXM635, SXM634CL) is by
  positional parameter convention with **no return value inspected at all**
  (stronger even than the family's two-character-key pattern); all three
  are black boxes in this staging.
- The authorization tier is a shared library program (SGM580) reached from
  a 39-line CLP; the module's own security surface is therefore one CALL
  and a single 'OK' test, and the operator identity stops there.
- The volatile subfile (SEL flags, reporting times) is the module's only
  working state, and it is wiped by every list rebuild -- the design
  assumes a single-page working set.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded wiki repeats it) / 12.3 | mermaid only |

## 23. Technical Observations

### 23.1 Key handling and indicator hygiene

The panel keys map to indicators as the screen declares: KA = Cmd 01
(GOTO END, line 88), KB = Cmd 02 (SXM505), KF = Cmd 06 (select-all, then
validation), KG = Cmd 07 (F7 print walk, gated by `NKG GOTO START` at line
309). Cmd 03 is the DSPF rollup key (`N55 ROLLUP(03)`, loaded by LDSFLE)
and Cmd 02-of-DSPF (`CHANGE(02)`) is the field-change indicator -- note the
RPG's KF (Cmd 06) and the DSPF's CHANGE(02) are different things: the RPG
key codes and the DSPF field-change indicators both live in the 02-06 range
but in separate indicator spaces. Field-highlight indicators 21-24 are
batch-cleared at the top of every pass with `MOVEA '000000' *IN,21`
(line 83) and the error line is blanked at line 84. The subfile-control
indicators 50 (SFLCLR/SFLDSPCTL), 51 (SFLDSP, "subfile has rows") and 55
(schedule read exhausted, gates the rollup key) are managed inside
NEWOPT/LDSFLE. The Cmd 06 loop and both walk loops chain the subfile by
record number (`XRRN CHAINSCRN2 98`); the row is skipped on a chain miss.

### 23.2 No business write path

SXM632 contains no WRITE, UPDAT, DELET or CLEAR opcode on any disk file;
the only WRITE-family opcodes are `WRITESCRN1/2/3` and `UPDATSCRN2` on the
display file (subfile row updates for the SEL flags). The print work is
SXM634CL's (F7, per X row) and the detail work is SXM635's (I rows). What
either writes, with what status, and how failures are handled is "Unable to
determine from source code." (not staged). No return value from either call
is inspected.

### 23.3 Display file mismatch (SXM632FMCF vs SXM632FM)

The F-spec (line 21) opens SXM632FMCF; only SXM632FM is staged. The staged
file matches the three record formats, the 'SXM632' title and most field
names, but the RPG references a dozen fields it does not define (EXAMNO,
EXMCAT, B#, MYM, RRN, SAVRRN, SCRNSZ, TBLNAM, TBLVAL, ERRFDT, XYYMM, ZYYMM,
OPT, GRD1/2/3, SXSSTS, SXDSTS, SFFRDS, SXMNUM, SXMNAM, SGBNUM, SXECAT,
CURDTE, OTDATE, TEMDAT/TEMMM/TEMDD), and the detail call passes RTIME as 20
positions against a staged 2-digit field. The siblings SXM636/SXM631 show
the same FMCF pattern. The live screen layout and subfile sizing are
"Unable to determine from source code."

### 23.4 Controller passes uninitialized parameters

The CLP declares &BATCH, &RTIME and &STDO# without initial values and
passes all three to SXM632 (line 37). The RPG's third parameter (WXSSTD,
added 14/6/19 with change mark `14069` in the sequence area of lines 55,
222-226, 299, 326) therefore always starts blank, which is exactly what the
mandatory studio check (ERR 11) then enforces. The PLIST values are never
used as values anywhere in the RPG; the operator's keying governs. The
superseded two-parameter call is kept as a comment (line 36).

### 23.5 Subfile walking: RRN accumulation and the SFLCLR wipe

The three row passes (Cmd 06, Enter validation, F7 print) all run `1 DO
SAVRRN XRRN` + `CHAINSCRN2`. NEWOPT zeroes RRN/SAVRRN and clears the
subfile (SFLCLR via ind 50) before every **rebuild** (start-up, Cmd 02 hit,
field change); LDSFLE then sets SAVRRN to the number of rows written. The
rollup key (03) calls LDSFLE **without** a clear: rows are appended after
the existing ones (RRN accumulates). Under the staged base's SFLSIZ 12, a
second full page would write rows beyond 12 -- with the real SXM632FMCF
unstaged, the multi-page behaviour is "Unable to determine from source
code." Consequence either way: **every rebuild wipes all X/I marks and
reporting-time entries**, so a run spanning a list rebuild requires
re-marking.

### 23.6 Dead code inventory

- **CURDTE** (line 72): the DAT507 result (system date DMY->YMD) -- never
  read.
- **KEYFDS/TBLNAM/TBLVAL** (lines 74-76): a KLIST key definition -- never
  used.
- **BASE#** (lines 109, 155): the school base number loaded from the exam
  master -- never used afterwards.
- **AR / OUT / TEE tables** (E-spec lines 33-35): declared, never
  referenced.
- **Lines 252-255**: a commented-out `SETOF 99 / READCSCRN2 99 / *IN,99
  DOWEQ` subfile-read block -- the preserved remnant of the 08 Feb 2012
  change ("Remove logic to end loop when no records being selected").
- **Lines 328-329**: a commented-out `ELSE GOTO END` inside the F7 walk
  (would have ended after the first non-X row).
- **Messages 06 and 07**: defined, never raised.
- **ERR table slots 12-15**: declared (`ERR 1 15 60`), never defined.
- **SGUNUM / STRNUM / SCLAED** (staged subfile row): hidden fields never
  referenced by the active RPG code.
- **MENUCTL chain indicator 99** (line 60): hit/miss never tested; the
  captions arrive via REFFLD.
- **&INNBR** (CLP line 11): obtained by SGM580, never passed on.

### 23.7 Column-7 / change-marker audit

`SXM632.RPG` (447 lines): **151** lines are comments by the column-7 rule
(column 7 = `*`); **0** lines have column 7 = `-`; every other line is
active code, including the five lines with the `14069` change mark in the
sequence area (55, 222, 226, 299, 326) and the three lines whose sequence
area starts with `|` (223-225) -- in all of these, column 7 is blank, which
marks the line active. The staged member carries 25 non-ASCII
(EBCDIC-derived) bytes, one per line in the sequence-number area of the
H-spec comment block (lines 7-20 region) and a few isolated lines (e.g.
lines 63, 181, 425); none falls in an active code column, so no active
behaviour is affected. Line endings are CRLF in staging; this document and
its companions are normalized to LF. `SXM632FM.DSPF` (120 lines) carries
WDS/PW1/UT1 timestamp lines (`%%TS` / `%%EC`) and is otherwise clean
ASCII; `SXM632CL.CLP` (39 lines) is clean ASCII.

### 23.8 Commented-out code and superseded logic (Modification History input)

- Lines 252-255: the old subfile-read loop prologue (SETOF 99 / READC
  SCRN2 / *IN,99 DOWEQ), disabled -- remnant of the 08 Feb 2012 change
  recorded in the H-spec header.
- Lines 328-329: the `ELSE GOTO END` inside the F7 walk, disabled -- the
  program now always ends after the walk regardless of selection state.
- CLP line 36: the old two-parameter `CALL PGM(SXM632) PARM(&BATCH &RTIME)`,
  superseded 14/6/19 by the three-parameter call when the studio parameter
  was added.
- Dated change records: H-spec header (23 Feb 2011 TeeCH create; 08 Feb
  2012 TeeCH loop change; 14/6/19 TAYLH studio parameter) and CLP header
  line 3 (140619 TAYLH). No other dated change notes appear in the staged
  source.

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SXM632CL | CLP | Available (staged, this module folder) | controller for menu S694 |
| SXM632 | RPG | Available (staged, this module folder) | the panel program |
| SXM632FM | DSPF | Available (staged, this module folder) | base/related display file (SCRN1/SCRN2/SCRN3) |
| SXM632FMCF | DSPF | **Not found** (referenced by F-spec line 21; not staged) | the display file the program actually opens |
| SGM580 | RPG | Available (CTLSRC) | school-user authorization (called by the CLP) |
| SGM525 | RPG | Available (_SUBPROGRAMS, full source) | calendar-month validity of the period |
| DAT506 | RPG | Available (_SUBPROGRAMS, full source) | year-range check vs OPTIONX 9911/9912 |
| DATE10 | RPG | Available (CTLSRC) | system date (with century) + time |
| DAT507 | RPG | Available (CTLSRC) | date format conversion (DMY<->YMD) |
| SXM505 | RPG | **Not found** | Cmd 02 exam code search |
| SXM635 | RPG | **Not found** | I-row detail view |
| SXM634CL | CLP | **Not found** | F7 print of the exam notification (per X row) |
| MENUCTL | PF | Available (CTLSRC) | panel captions (CHAIN rec 1; REFFLD on the screen) |
| SGMEXML1 | LF | **Not found** | exam code -> exam number + name + base number |
| SXMECA | PF | **Not found** | the category guard (LG/LP/AT) |
| SXMSDHL2 | LF | **Not found** | the listed schedule rows (read-only) |
| SXMSDD | PF/LF | **Not found** | candidate count per batch (read-only) |
| SFCMST | PF | **Not found** | centre name per listed row (read-only) |
| OPTIONX | PF | **Not found** (read by DAT506) | the year-range window (records 9911/9912) |
| MENUPRF / SCHUSR / SCHPAL / SCHUAL | PF | Available (CTLSRC, via SGM580) | SGM580 internals |

No live IBM i search was performed in this offline pass; availability
reflects the staged folders `01_SOURCE_FILE` and
`01_SOURCE_FILE\_SUBPROGRAMS`. Per the project rule, utilities confirmed in
`BIBASSRC/CTLSRC` or `BIBASSRC/MMSRC` count as available (DATE10, DAT507,
SGM580 and MENUCTL are CTLSRC-confirmed; SGM525 and DAT506 are staged with
full source). The not-found entries are the actual display file
(SXM632FMCF), the three partner programs (SXM505, SXM635, SXM634CL) and the
business files whose source is not staged.

### A.5 Summary

| Count | Value |
|---|---|
| Total dependencies listed | 20 |
| Available (staged module folder) | 3 |
| Available (CTLSRC / _SUBPROGRAMS) | 8 |
| Not found | 9 |

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SXM632CL.CLP | 39 | 01_SOURCE_FILE\SXM632CL_Print_Licencee_Exam_Notification\SXM632CL.CLP |
| SXM632.RPG | 447 | 01_SOURCE_FILE\SXM632CL_Print_Licencee_Exam_Notification\SXM632.RPG |
| SXM632FM.DSPF | 120 | 01_SOURCE_FILE\SXM632CL_Print_Licencee_Exam_Notification\SXM632FM.DSPF |
| SGM525.rpg | 48 | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg |
| DAT506.rpg | 71 | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg |

The full text of each file is in the staged source folder listed above; it
is not reproduced here. The staged SXM632.RPG carries 25 non-ASCII
(EBCDIC-derived) bytes in sequence-number areas (section 23.7); all other
staged members are clean ASCII.

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch prompt (col-7 comment rule included) | 2026-12-21 | Built for S694 from staged sources (SXM632CL_Print_Licencee_Exam_Notification) with the three FINAL standalone markdown files (Business Rules Wiki, User Stories, ERD) embedded verbatim as sections 8, 9 and 9A; ASCII only, no rendered images; mermaid fenced blocks for all figures. Delivered as 05_OUTPUT\01_Music_School_Administration\694_Print_Licencee_Exam_Notification\SXM632\SXM632-Complete-Functional-Specification.md. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu option S694 | SXM632CL | CALL | entry |
| SXM632CL | RTVUSRPRF | command | always, before authorization (profile into &ASUSR) |
| SXM632CL | SGM580 | CALL | always (user group SCH, MINLVL 1, PRGNM 'SXM632') |
| SGM580 | MENUPRF, SCHUSR, SCHUAL, SCHPAL | file CHAIN / EXFMT | inside the authorization check |
| SXM632CL | SXM632 | CALL | only when CANCOD='OK'; PARM(&BATCH &RTIME &STDO#) -- all three uninitialized (0, 0, blank) |
| SXM632 | SXM632FMCF | EXFMT SCRN1 | every pass (**file not staged**; staged base SXM632FM) |
| SXM632 | SXM632FMCF (SCRN3) | WRITESCRN3 | every pass (legends) |
| SXM632 | MENUCTL | CHAIN rec 1 | start-up only (hit/miss not tested; captions via REFFLD) |
| SXM632 | DATE10 | CALL | start-up (century date + time) |
| SXM632 | DAT507 | CALL | start-up once (SCDATE DMY to YMD, dead CURDTE); once per Enter pass (period first-day YMD to DMY); once per listed row in LDSFLE (SXSDTE YMD to DMY) |
| SXM632 | SXM505 | CALL | Cmd 02 (search exam) -- **source not staged** |
| SXM632 | SGMEXML1 | CHAIN (exam code) | Cmd 02 (number + name + base number) + Enter (existence) |
| SXM632 | SXMECA | CHAIN (exam number) | Enter (category guard) |
| SXM632 | SGM525 | CALL | Enter -- calendar-month validity of the period |
| SXM632 | DAT506 | CALL | Enter -- year range vs OPTIONX 9911/9912; message out |
| SXM632 | SXMSDHL2 | SETLL + READE | NEWOPT (position on exam number) + LDSFLE (up to 11 rows per pass) |
| SXM632 | SFCMST | CHAIN (centre number) | per candidate row in LDSFLE (centre name; miss skips the row) |
| SXM632 | SXMSDD | SETLL + READE (batch) | per candidate row in LDSFLE (candidate count, status S only) |
| SXM632 | SXM632FMCF (SCRN2) | WRITESCRN2 / UPDATSCRN2 / CHAINSCRN2 | subfile row writes, SEL updates, record-number chains in the three walks |
| SXM632 | SXM635 | CALL | row marked I -- 3 parameters (batch, time as 20 positions, studio); **source not staged** |
| SXM632 | SXM634CL | CALL | F7 (Cmd 07), once per X row in row order -- 3 parameters (batch, time, studio); **source not staged**; no return inspected |

No SBMJOB, no job-queue service (MSGJOBQ/GETQJ) and no member services
(MBRGET/ADDMBR/ZAPMBR) appear anywhere in this module: the call matrix is
entirely in-job.

# SXM670 -- Gen Satellite Examiner/Royalty Dtl
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.2) |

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

**Gen Satellite Examiner/Royalty Dtl** (menu S696) is the interactive
selection screen that drives generation of the satellite examiner and
royalty detail. For a chosen exam code and exam period (six-digit
year-month), the program lists the qualifying satellite exam batches; each
row carries a selection mark, the batch, the school, the examination, the
number of qualifying candidates and the exam date. The user marks rows for
inspection (I) or generation (X): I-marked rows display the batch detail
via SXM591, and X-marked rows are each handed to the generation program
SXM649. **The module writes no business file of its own** -- all seven
business F-specs are input-only (IF ... DISK); the only updates it performs
are on its display file (loaded rows and selection marks). All writing
happens inside SXM649, whose source is **not staged** (neither are SXM591
and SXM505), so what they write, validate and display is "Unable to
determine from source code."

Other structural facts that shape the module:

- **No batch job exists**: no `SBMJOB`, no `MSGJOBQ`, no job-queue lookup,
  no work-member handling. Everything runs in the user's interactive job.
- **The Accept path is not gated by a command key**: Cmd 07, plain Enter,
  Cmd 02 and the unused Cmd 04 / Cmd 05 all reach the same generation pass;
  the "Cmd 07 = Accept" legend is cosmetic (see 23.7).
- **Cmd 06 (Select All) marks every loaded row X and falls directly into
  the same generation path** -- there is no review pause between marking
  and generating (BR-007).
- **No subfile paging and no capacity guard**: the loader writes rows
  without limiting them to the 12-row page, and F11 / F12 do not browse
  the list (see 23.3).
- **Family-wide lookup polarity convention**: the master lookups copy the
  record inside the block gated on the NEGATED chain indicator and raise
  the "does not exist" handling on the positive indicator -- the reverse of
  standard IBM i chain semantics. The identical pattern is verified across
  roughly twenty staged sibling programs of the exam family (see 23.2).

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SXM670CL.CLP | 22 | Controller: RTVUSRPRF, SGM580 authorization gate (SCH / MINLVL 1 / PRGNM 'SXM670'), parameterless CALL SXM670 |
| SXM670.RPG | 352 | Interactive program: header, system date, search / reload / select-all / view / generate dispatch, batch list load (NEWOPT / LDSFLE), six-message ERR list; 90 column-7 `*` comment lines, 0 column-7 `-` lines |
| SXM670FM.DSPF | 108 | Display file: SCRN1 subfile control, SCRN2 subfile (12 rows), SCRN3 command panel; PRINT control level (never exercised by the program) |
| SGM580.RPG | 149 | Staged shared authorization program called by the controller (MENUPRF / SCHUSR / SCHUAL / SCHPAL) |
| SGM525.RPG | staged, _SUBPROGRAMS | Date format check (DD/MM/YYYY) used for the exam period |
| DAT506.RPG | 71 | Staged year-range check (OPTIONX keys 9911 / 9912) used for the exam period |

### 1.2 Scope

In scope: the controller's authorization and entry, every screen field and
its behaviour, the search / reload / select-all dispatch, the validation
chain, the batch list load with all of its filters, the I / X processing
passes, the display file behaviour, and the program's dead / unreachable
code. Out of scope / not traceable: `SXM505`, `SXM591`, `SXM649` (unstaged)
and the DDS of `SXMSDHL2` / `SXMSDD` / `SGMEXML1` / `SFCSTR` / `TBLSTX` /
`SXMEAP` / `SXMEPR` / `OPTIONX` (unstaged) -- where those internals matter
this document states: "Unable to determine from source code."

## 2. Program Overview

### 2.1 SXM670CL (CLP, controller, 22 lines)

1. Declares its variables; `&PRGNM = 'SXM670'`, `&MINLVL = 1` (lines 4-11).
2. `RTVUSRPRF RTNUSRPRF(&ASUSR)` -- the signed-on profile (line 16).
3. `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM
   &CANCOD &STRNUM &SPELVL)` -- user group SCH, the user id, minimum level
   1, program name **'SXM670'** (lines 17-18). SGM580 returns the internal
   user number in `&INNBR` and the cancel code in `&CANCOD`.
4. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- unauthorized users
   never see the screen; the label `END` is the `ENDPGM` line itself
   (lines 19, 22).
5. `CALL PGM(SXM670)` -- **no parameters** (line 21). Then `ENDPGM`.

**PRGNM quirk: none.** The controller passes the same program name it calls
(`'SXM670'`), unlike e.g. SGM664CL which passes `'SWS556'` for SGM664, and
unlike the IU family which uses GETUSR with USRGRP=EDU.

**No batch submission.** No `SBMJOB`, no job-queue lookup, no `MSGJOBQ`, no
`OVRDBF`, no MBRGET/ADDMBR/ZAPMBR work-member handling: the module is
entirely in-job and interactive. Unlike sibling exam modules, the call to
SXM670 carries **no parameter list at all** -- the internal user number
computed by SGM580 is not passed to the RPG, so the RPG never knows the
signed-on user.

### 2.2 SXM670 (OPM RPG, 352 lines)

| Aspect | Value |
|---|---|
| Header specs | **none active** -- lines 1-6 are H-spec comment lines (column 7 `*`), line 17 an F-spec comment line, line 19 an E-spec comment line, lines 22/28/40/50 I-spec comment lines; no H-spec keywords are present, so the program runs with default settings. The title block reads: Program Name SXM670, Created On 17/12/2015, Created By TAYLH, Yamaha Req "Satellite Examiner Payment/Royalty Generation" |
| Files (F-specs 7-16) | SXM670FM (CF E WORKSTN KINFDS INFDS, sub-line `RRN KSFILE SCRN2` making the subfile keyed on RRN); SXMSDHL2, SXMSDD, SGMEXML1, SFCSTR, TBLSTX, SXMEAP, SXMEPR (all `IF E K DISK` -- **every business file is input-only**); MENUCTL (`IF E K DISK ... UC`) |
| E-list | `E ERR 1 15 60` (line 18): 6 message texts, 15-character items, item numbers in the trailing source columns (texts are the trailing lines 347-352) |
| I-list | INFDS (SFLLOC = B 378 379, the subfile position); the SXSDTE layout (subfields XYYMM 1-6, ZYYMM 7-80); the TEMDAT layout (TEMDD 1-6, TEMDD 7-8); key sets KEYFDS (TBLNAM + TBLVAL, built but never used) and KEPR (YXSFID + YXSSTR + SXSBCH, used for the examiner SETLL). The subfile counter fields SAVRRN / YRRN are used but declared nowhere in the staged members (see 23.5) |
| *ENTRY PLIST | **none** -- the program takes no parameters |
| Start-up (36-61) | `1 CHAIN MENUCTL` for the caption (miss untested); DATE10 into SCDATE; DAT507 DMY to YMD into CURDTE (unused); KEYFDS and KEPR KLISTs built; PERIOD zeroed; EXAM blanked |
| Main loop (63-232) | TAG START: WRITE SCRN3; EXFMT SCRN1; indicators 21-26 cleared (`MOVEA '000000' *IN,21`); ERROR blanked. KA (F1) to END. SFSTRT = SFLLOC. KC (F3): SXM505 search loop -- blank cancels to START, a code chains SGMEXML1 and reloads via NEWOPT. KF (F6): mark all subfile rows X, then falls through. Validation chain (exam code, exam period). `02 DO`: NEWOPT. N51: ERR 6. READC pass over the subfile (invalid SEL and I rows). NKG to START. CHAIN pass: one CALL SXM649 per X row; then NEWOPT and GOTO START |
| NEWOPT (241-252) | SETLL SXMSDHL2 by the exam number; RRN and SAVRRN zeroed; SFLCLR via WRITE SCRN1 (indicator 50 on then off); indicators 50 / 51 / 55 off; EXSR LDSFLE |
| LDSFLE (256-341) | READE loop over SXMSDHL2 with four gates (header status 'C', exam-date year-month equals the period, satellite-school resolution, at least one 'V' examiner), candidate count via SXMSDD + SXMEAP, WRITE SCRN2 per qualifying row (**no page limit**), then SFSTRT = SAVRRN = rows written |
| End (234-236) | TAG END: SETON LR; RETRN |

### 2.3 SXM670FM.DSPF (108 lines)

Control level: `DSPSIZ(24 80 *DS3)`, `CHGINPDFT(CS)`, `MSGLOC(24)`,
`PRINT` (lines 5-8).

- **SCRN2** (subfile record, KEEP; lines 11-27): SEL 1A B (row 9 col 3,
  reverse-input + position cursor under indicator 23); YXSBCH 8Y 0O (col 6,
  pink, EDTCDE(Z)); EXMDTE 8Y 0O (col 30, blue, EDTWRD '  /  /    ');
  CENTRE 8A O (col 17); CAND# 4Y 0O (col 45, yellow); hidden YXEXMN 6S 0H,
  YXSFID 3 0H, YXSSTR 3S 0H, YXSDTE 8S 0H.
- **SCRN1** (subfile control SFLCTL(SCRN2), KEEP, BLINK, OVERLAY;
  lines 30-88): `SFLSIZ(0012)`, `SFLPAG(0011)`, CF01 / CF07 / CF03 / CF06 /
  CF04 / CF05, `N55 ROLLUP(03)`, `CHANGE(02)`; `N50 51 SFLDSP`, `N50
  SFLDSPCTL`, `50 SFLCLR`; SFLRCDNBR = SFSTRT; literal 'SXM670' (row 1 col
  3, white); CTLCTR via REFFLD(CTLCTR MENUCTL) (row 1 col 20, RI, white);
  'Date:' + SCDATE 8Y 0 (row 1 col 71, HI, yellow, EDTWRD '  /  /    ');
  title 'Satellite Exam Payment/Royalty Gen-erate ' (row 2 col 20, RI,
  white); 'Time:' + the DDS reserved word TIME (row 2 col 71, yellow);
  column heading 'X    Number    Name        Date   - Candidates' (row 8,
  underline); 'Exam Code....:' (row 4 col 4) with EXAM 8A B (row 4 col 19,
  turquoise, HI, RI + PC under indicator 21); 'Exam Period..:' (row 5 col
  4) with PERIOD 6Y 0B (row 5 col 19, EDTCDE(Z), RI + PC under indicator
  22) and hint '( YYYYMM )' (row 5 col 27); ENAME 40A O (row 4 col 28,
  pink).
- **SCRN3** (command panel, KEEP; lines 91-108): CTLSCR via REFFLD(CTLSCR
  MENUCTL) (row 22 col 2, white); ERROR 60A O (row 21 col 11, red); legend:
  'Cmd 01 = Return' (row 23 col 2), 'Cmd 03 = Srch Exam' (row 23 col 19),
  "Select with an 'X'" (row 24 col 23, blue), " View Detail = 'I'" (row 24
  col 42, pink), 'Cmd 07 = Accept' (row 24 col 62, red), 'Cmd 06 = Select
  All' (row 24 col 2, white).

The only input fields are EXAM, PERIOD and the per-row SEL mark; everything
else is output, hidden, or literal.

## 3. Functional Specification

### 3.1 What the module does (business language)

The module is the generation workbench for satellite (franchise) school
examinations. The administrator keys an exam (picked through the shared
exam search, Cmd 03) and an exam period (a year-month such as 201512). The
program then lists the satellite exam batches that qualify for that exam
and period: batches whose exam is confirmed, whose exam date falls in the
keyed month, whose school is a satellite school, which already have at
least one valid examiner, and which contain at least one complete candidate
with a complete exam application. The administrator inspects a batch (I) or
marks it for generation (X), and Accept (Cmd 07, or plain Enter) hands the
marked batches to the generation program SXM649, one by one, which builds
the examiner and royalty detail that the downstream satellite examiner
payment and royalty reports consume. The module itself never writes a
business file, and no batch job is involved.

### 3.2 Inputs (panel fields)

| Field | Location | Attribute | Behaviour |
|---|---|---|---|
| Exam code | row 4 col 19 | 8 characters, input | Keyed or supplied by the Cmd 03 search; validated against the exam code master on the Accept path; highlighted while error 1 or 2 is shown |
| Exam period | row 5 col 19 | 6-digit numeric, input, zero-decimal | Year-month (YYYYMM); validated for non-zero, valid month and year range on the Accept path; highlighted while error 3 or 4 (or the year-range text) is shown |
| Selection mark | row 9 col 3 (per subfile row) | 1 character, input | X = generate, I = view detail, blank = ignore; any other value raises error 5; highlighted while error 5 is shown |

Display fields (no user input): exam name (row 4 col 28, pink), and per
row: batch, school, exam date (day/month/year), number of candidates.

### 3.3 Processing (per key)

| Key | Action |
|---|---|
| Cmd 01 (F1, KA) | End the program immediately (TAG END: SETON LR, RETRN). |
| Cmd 02 (F2, indicator 02 via CHANGE(02)) | Reload the batch list (NEWOPT with the current exam number and period), then continue into the validation chain and the generation passes -- identical to Enter / Cmd 07 (with a fresh load all selection marks are blank, so nothing is generated). |
| Cmd 03 (F3, KC) | Open the exam code search (CALL SXM505 with the exam code field). A blank return (cancel) clears the exam name and returns to the start of the screen loop without reloading the list. A returned code is chained to the exam code master; the exam number and exam name are taken into the search (see 23.2 for the indicator-polarity convention), the list is reloaded (NEWOPT), and the loop returns to the start. The search repeats until cancelled. Note F3 is also the subfile rollup key in the display file (ROLLUP(03), see 23.4). |
| Cmd 04 (F4, CF04) / Cmd 05 (F5, CF05) | Declared in the display file but **not handled in the RPG**: the key press falls through exactly like plain Enter. |
| Cmd 06 (F6, KF) | Select All: chain the subfile row by row (from the saved position to the last row, up to 50 iterations) and set the selection mark X on every row found, updating the subfile. The code then falls directly into the validation chain and the generation passes (no GOTO START in between). |
| Cmd 07 (F7, CF07) / plain Enter (CF01) | The full Accept path: validation chain (exam code, exam period), the "list not empty" check, the row scan (invalid mark rejected with error 5; an I row displays the detail via SXM591, clears its mark and returns to the start of the loop, ending the cycle), then the X pass (one CALL SXM649 per X row, in row order), then a reload of the list and return to the start. |
| F12 (KG) | Passes the validation chain and the row scan, then `NKG GOTO START`: a validate-only key -- it neither generates nor reloads the list. |
| F11 | Not mapped in the display file; the scroll keys do not browse the subfile (see 23.3). |

### 3.4 Outputs

- **Display only**: the loaded subfile rows and the selection marks are
  written to the display file; the module writes no business file.
- **Delegated calls**: one SXM591 call per I row (batch, period, exam code,
  school, candidate count) and one SXM649 call per X row (school
  identifier/FID, school, examination, period, batch). What SXM649 writes
  is "Unable to determine from source code" (not staged).
- **No report** is produced by this module (see section 15).

## 4. Logical Application Structure

| Unit | Kind | Responsibility |
|---|---|---|
| SXM670CL | CL controller | Authorization gate (SGM580) and entry to the interactive program; no parameters, no batch |
| SXM670 -- main loop (lines 63-236) | RPG | Screen refresh, key dispatch, Cmd 03 search, Cmd 06 select-all, validation chain, row scan (I / invalid), X generation pass, end |
| SXM670 -- NEWOPT (lines 241-252) | RPG BEGSR | Position the schedule header file on the exam number and (re)load the subfile |
| SXM670 -- LDSFLE (lines 256-341) | RPG BEGSR | Read the qualifying batches, apply the four gates, count candidates, and write the subfile rows |
| SXM670FM SCRN1 / SCRN2 / SCRN3 | Display file | Subfile control, 12-row subfile, command panel and error line |
| SXM505 / SXM591 / SXM649 | External programs | Exam search / batch detail view / generation engine (none staged) |
| DATE10 / DAT507 / SGM525 / DAT506 | Shared utilities | Date retrieval, conversion, period format check, period year-range check |

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S696] --> B[Controller SXM670CL]
    B --> C{SGM580 authorization OK}
    C -->|no| Z[ENDPGM]
    C -->|yes| D[Start screen: exam code, period, empty subfile, system date and time]
    D --> E{User key}
    E -->|Cmd 01 F1| Z
    E -->|Cmd 03 F3| F[Exam code search SXM505]
    F -->|cancelled, blank| G[Clear exam name]
    G --> D
    F -->|code returned| H[Chain exam code master, take exam number and name]
    H --> L[NEWOPT: clear subfile, load qualifying batches]
    L --> D
    E -->|Cmd 02 F2| L
    E -->|Cmd 06 F6| J[Mark all loaded rows X]
    J --> K[Validation chain]
    E -->|Cmd 07 F7, Enter, Cmd 04 F4, Cmd 05 F5| K
    K -->|exam code blank| V1[Error 1, lock exam code]
    K -->|exam code not resolved| V2[Error 2, lock exam code]
    K -->|period zero| V3[Error 3, lock period]
    K -->|period invalid or year out of range| V4[Error 4 or year-range text, lock period]
    V1 --> D
    V2 --> D
    V3 --> D
    V4 --> D
    K -->|valid| M{Subfile has rows}
    M -->|no| V6[Error 6: no records available]
    V6 --> D
    M -->|yes| N{F12}
    N -->|yes| D
    N -->|no| O[Row scan, continue read]
    O -->|invalid mark| V5[Error 5, lock selection column]
    V5 --> D
    O -->|row marked I| P[CALL SXM591 detail view, clear I]
    P --> D
    O -->|row marked X| Q[Continue]
    O -->|end of subfile| R[CHAIN pass over saved rows]
    R -->|row marked X| S[CALL SXM649 with fid, school, examination, period, batch]
    S --> R
    R -->|all rows done| L
    Q --> O
```

## 6. Decision Logic

Line references are to SXM670.RPG as staged (column-7 `*` lines are
comments; all other lines are active code -- see 23.9).

| Line(s) | Decision | Effect |
|---|---|---|
| 66 | `MOVEA '000000' *IN,21` at START | Indicators 21-26 cleared on every loop entry (all field locks and the error release) |
| 70 | KA (F1) | GOTO END |
| 76-92 | KC (F3) search loop; line 80 `EXAM IFEQ *BLANK` | Cancel: clear ENAME, GOTO START; otherwise chain SGMEXML1 (indicator 95), take exam number / name (N95 block, see 23.2), NEWOPT, GOTO START |
| 95-103 | KF (F6) | Mark subfile rows X (chain by row key 1..50), then fall through |
| 107-111 | `EXAM IFEQ *BLANKS` | ERR 1, lock exam code (21), GOTO START |
| 113-123 | CHAIN SGMEXML1 (indicator 90) | Found-gated error ERR 2 (90 block) / number+name copy (N90 block) -- polarity per 23.2; ERR 2 locks the exam code and GOTO START |
| 128-131 | `PERIOD IFEQ *ZERO` | ERR 3, lock period (22), GOTO START |
| 133-144 | Period to first-day-of-month construction; DAT507 YMD to DMY | Build the DDMMYYYY test value for the period |
| 148-155 | SGM525 result `ERRFDT IFEQ 'Y'` | ERR 4, lock period, GOTO START |
| 157-165 | DAT506 result `ERRFDT IFEQ 'Y'` | DAT506's own message in the error line, lock period, GOTO START |
| 170-172 | Indicator 02 (F2) | EXSR NEWOPT (reload), then fall through |
| 179-182 | N51 (no rows loaded) | ERR 6, GOTO START |
| 188-198 | READC subfile loop; `SEL IFNE 'I' ANDNE 'X' ANDNE *BLANK` | ERR 5, lock selection column (23), UPDAT, GOTO START |
| 200-211 | `SEL IFEQ 'I'` | CALL SXM591 (batch, period, exam, school, count); blank SEL; UPDAT; GOTO START |
| 216 | NKG (F12) | GOTO START (validate-only exit) |
| 218-230 | Second pass: chain subfile rows 1..SAVRRN (up to 50); `SEL IFEQ 'X'` | CALL SXM649 (FID, school, examination, period, batch) per X row |
| 231-232 | After the X pass | NEWOPT (reload) and GOTO START |
| 266 | `SXSSTS IFNE 'C'` (LDSFLE) | Skip header row |
| 271 | `MYM IFNE PERIOD` (exam-date year-month vs keyed period) | Skip header row |
| 277-288 | Chain TBLSTX (indicator 93); `STBSCI IFEQ 'Y'` | Flagged school: skip; otherwise chain SFCSTR (indicator 99): school display / identifier / FID, blank display on miss |
| 290-297 | SETLL/READE SXMEPR by (FID, school, batch) | No examiner record with status 'V': skip header row |
| 314-328 | SETLL/READE SXMSDD by batch; `SXDSTS IFEQ 'C'`; CHAIN SXMEAP (indicator 95); `SXESTS IFNE 'C'` | Count the complete candidates with complete applications |
| 330-335 | `CAND# IFGT 0` | Write the subfile row (row key incremented, mark blanked, indicator 51 set) |

## 7. State Transitions

The module has no persistent state of its own; the only state is on the
screen and in the subfile.

| State | Entered by | Left by |
|---|---|---|
| EMPTY subfile | Screen start; NEWOPT before any qualifying row is written | Cmd 03 search result, F2, or a completed Accept cycle (reload) |
| LOADED subfile (indicator 51 on) | NEWOPT wrote at least one row | Any reload (NEWOPT clears it first via indicators 50/51 off) |
| Row mark blank | Row write in LDSFLE | User keys X or I |
| Row marked X | User keying, or Cmd 06 | Consumed by the X pass (cleared by the subsequent reload) |
| Row marked I | User keying | Detail view: the I is blanked and the row updated when SXM591 returns (cycle aborted) |
| Exam-code lock (indicator 21) | ERR 1 or ERR 2 | Next loop entry (START clears 21-26) |
| Period lock (indicator 22) | ERR 3, ERR 4, or the year-range failure | Next loop entry |
| Selection-column lock (indicator 23) | ERR 5 | Next loop entry |
| SFL cleared (indicator 50 on) | Instantaneous, inside NEWOPT (WRITE SCRN1 with 50 on, then 50/51/55 off) | Same statement sequence |

## 8. Business Rules

# Gen Satellite Examiner/Royalty Dtl

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Gen Satellite Examiner/Royalty Dtl
module (menu S696: controller program SXM670CL, interactive program SXM670,
display file SXM670FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module is the selection screen that drives generation of the satellite
examiner and royalty detail. For a chosen exam code and exam period
(year-month), it lists the qualifying satellite exam batches. The user marks
each row for generation (X) or for inspection (I); the marked rows are then
handed, one by one, to the generation program SXM649 (source not staged).
The module itself only reads, validates and displays; it writes no business
file.

Source basis: staged members SXM670CL.CLP (22 lines), SXM670.RPG (352
lines), SXM670FM.DSPF (108 lines) in
01_SOURCE_FILE\SXM670CL_Gen_Satellite_ExaminerRoyalty_Dtl. No live system
access was used; wherever the staged source cannot prove a behaviour, the
statement reads exactly "Unable to determine from source code."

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

## 1. System Overview

The Gen Satellite Examiner/Royalty Dtl menu (S696) supports generation of the
examiner and royalty detail for satellite (franchise) school examinations.
From one screen the user can:

- search the exam to work on (Cmd 03, via a shared exam code search),
- key the exam period as a year-month (for example 201512),
- load the list of qualifying satellite exam batches for that exam and
  period (the list shows, per batch: selection mark, batch, school,
  examination, number of candidates, exam date),
- mark each listed batch for generation (X) or for inspection (I),
- inspect a batch's detail (I mark, via the detail program SXM591),
- generate the examiner/royalty detail for all X-marked batches (Cmd 07
  Accept, via the generation program SXM649),
- mark every loaded batch at once (Cmd 06 Select All), and
- return to the menu (Cmd 01).

| Program | Type | Purpose |
|---|---|---|
| SXM670CL | CL controller | Access check (SGM580, user group 'SCH', minimum level 1, program 'SXM670'); then runs SXM670 in the same job |
| SXM670 | Interactive RPG | The single screen: search, load, select, view, generate; delegates all writing to SXM649 |
| SXM670FM | Display file | The one screen (24 rows by 80 columns): header, exam code / period fields, a 12-row batch subfile, and the command legend |
| SXM505 | Exam code search | Invoked by Cmd 03 (source not staged: Unable to determine from source code) |
| SXM591 | Batch detail viewer | Invoked for each I-marked row (source not staged: Unable to determine from source code) |
| SXM649 | Generation program | Invoked for each X-marked row; the actual examiner/royalty writer (source not staged: Unable to determine from source code) |
| SGM525 / DAT506 | Date validators | Exam period format check and year-range check (Available) |
| DATE10 / DAT507 | Date utilities | System date with century; date format conversion (Available) |

The module performs no direct write to any database file: every business
file it opens is input-only. All examiner/royalty writing is delegated to
SXM649. There is no delete path on this screen and no batch job is
submitted; all work runs in the user's own job.

## 2. How to Access This Module

This module is offered as menu option "Gen Satellite Examiner/Royalty Dtl"
(S No 696; menu option number not confirmed from source). The controller
SXM670CL first runs the standard school-user authorization check (user group
'SCH', minimum access level 1, program name 'SXM670') and only then starts
the interactive program SXM670. An unauthorized user is never shown the
screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SXM670CL |

No parameters are passed from the controller to the interactive program;
the module is not scoped to any particular school or user beyond the entry
authorization.

## 3. User Stories

The seven user stories in the companion User Stories document are grouped
into five epics:

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the generation screen (standard entry access check) |
| Epic 2: Selection and Load | US-002, US-003, US-004 | Search an exam and load the batch list; reload with Cmd 02; mark all with Cmd 06 |
| Epic 3: View | US-005 | Inspect a batch's detail with the I mark |
| Epic 4: Generate | US-006 | Generate the examiner/royalty detail for the marked batches |
| Epic 5: Exit | US-007 | Returning to the menu |

## 4. Business Rules

### BR-001: Only authorized school users may enter the module

The controller runs the standard school-user authorization before the screen
is shown: user group 'SCH', minimum access level 1, program name
'SXM670' (SGM580). If the user is not authorized, the program ends before
anything is displayed. No further (record-level) access checks exist inside
the module: any authorized school user can work any satellite exam batch in
the files.

### BR-002: All work runs in the user's own interactive job

No batch job is submitted anywhere in the staged members (no job
submission, no job-queue notification). The screen, the validation, and the
generation calls all run synchronously in the user's own job.

### BR-003: The screen carries the current system date and time

At entry the system date (century inclusive) is retrieved through the
standard date utility and shown in the header; the current time is shown in
the header. A second, converted copy of the system date is computed at
start-up but never displayed or used (technical observation).

### BR-004: The batch list starts empty and is loaded on demand

The list (subfile) is empty when the screen first appears. It is (re)loaded
when the user searches an exam code (Cmd 03), presses Cmd 02 (F2) to
re-run the load, or completes a Cmd 07/Enter cycle in which rows were
generated (reload after generation). The load always re-filters by the
current exam number and the current exam period.

### BR-005: Cmd 01 (Return, F1) ends the module at any time

Cmd 01 ends the program immediately, at any point, without confirmation and
without writing any data.

### BR-006: Cmd 03 (Srch Exam, F3) chooses the exam through a search popup

Cmd 03 calls the shared exam code search program (SXM505, source not
staged). If the user cancels (a blank is returned), the exam name display
is cleared and the module returns to the start of the screen loop without
reloading the list (rows previously loaded remain visible, while the exam
code field is blank). If a code is returned, it is checked against the exam
code master; when it resolves, the exam number and exam name are loaded and
the list is reloaded, then the module returns to the start of the screen
loop. The search may be repeated; each returned code triggers a new load.
(See Known Gaps, row 2, on the master-lookup indicator polarity.)

### BR-007: Cmd 06 (Select All, F6) marks every loaded row X and immediately continues into the Accept path

Cmd 06 marks every row currently loaded in the list with X. The code then
falls directly into the same validation and generation sequence that Cmd 07
runs: the user has no chance to review or adjust the marks between the
marking and the generation, and if the validation fails the rows are
already marked X.

### BR-008: The exam code is mandatory and must exist in the exam code master

A blank exam code is rejected with error 1 "Exam Code must not be blanks."
A code that does not resolve in the exam code master (as gated by the
code's indicator blocks; see Known Gaps, row 2) is rejected with error 2
"Exam Code does not exist." A code that does resolve loads the exam number
and exam name into the search. While the error is shown, the exam code
field is highlighted (reverse input) and the cursor is placed on it.

### BR-009: The exam period is mandatory, must be a valid year-month, and must fall within the allowed year range

The exam period is keyed as a six-digit year-month (for example 201512; the
screen hint reads '( YYYYMM )'). A zero period is rejected with error 3
"Exam Period must not be blank." The period is converted to the first day
of that year-month; if the result is not a valid date (for example month 00
or 13), error 4 "Exam Period not valid." is raised (format check by SGM525,
which is staged). The year must also fall inside the system year range
maintained in the options table (read by the staged year-range check
DAT506); when that fails, the message shown is the one supplied by DAT506
itself ("Year MUST be within ... and ."), not error 4. While the error is
shown, the exam period field is highlighted and the cursor is placed on it.

### BR-010: Only satellite-school batches are listed

A list row can only come from an exam schedule header of the chosen exam
whose status is 'C' and whose exam-date year-month matches the keyed exam
period. A row is dropped when the school has a staging-table entry carrying
the school flag 'Y' (staging table TBLSTX, not staged; behaviour traced
from usage). All remaining schools are treated as satellite candidates:
the school is looked up in the satellite school master (SFCSTR, not
staged); the school identifier from that master is shown on the row, or the
row's school field stays blank when the school does not resolve.

### BR-011: A row is listed only if at least one valid examiner exists for it

The satellite examiner file is positioned by (school identifier, school,
batch) and scanned: if no examiner record with status 'V' is found, the row
is dropped. A row therefore represents a batch that already has at least
one valid examiner in place.

### BR-012: The candidate count on a row counts only complete candidates with complete applications; zero-count rows are not listed

For every exam schedule detail of the batch, the candidate is counted only
when the detail status is 'C' and the candidate's exam application (looked
up by application number in the exam application file) has status 'C'. Only
rows with a count greater than zero are placed in the list. If nothing
survives all the filters, Cmd 07 (or plain Enter) reports error 6 "No
Records available for select, please check."

### BR-013: Only X, I or blank are accepted in the selection column

Any other character keyed in a row's selection column raises error 5
"Please key in X=SELECT and I=VIEW Detail only." and highlights the
selection column (reverse input); the Accept cycle is aborted at that row.

### BR-014: Cmd 07 (Accept) and plain Enter run the same generation sequence; I rows are handled one at a time and abort the cycle

Rows are scanned in order. A row marked I first displays the batch detail
(program SXM591, source not staged), clears the I on that row, and returns
to the start of the screen loop; the remaining marked rows wait for the
next Accept. A row marked X is handed, in batch order, to the generation
program SXM649 (source not staged) with the school identifier, school,
examination, period and batch. After every X-marked row has been processed,
the list is reloaded with the same exam and period. Because the code does
not distinguish Cmd 07 from plain Enter, Cmd 02 or the unused Cmd 04 /
Cmd 05, pressing Enter with X-marked rows present also runs the generation
(see Known Gaps, row 5).

### BR-015: Accept is rejected when there is nothing to select

After a load, when the list contains no rows, Cmd 07 (or plain Enter)
raises error 6 (see BR-012).

### BR-016: The module writes no business file itself

Every business file is opened for input only. The only updates the module
performs are on its display file (the selection marks and the loaded
rows). All examiner/royalty writing happens inside SXM649: exactly what it
writes is "Unable to determine from source code." There is no delete path
on this screen.

### BR-017: Errors appear on one red line and clear at the next key press

The error text is shown on a single red line on the command panel. The
affected input field (exam code or exam period) is highlighted in reverse
and the cursor is placed on it. The highlight and the message clear as soon
as the user presses any further key.

## 5. Process Flow

```mermaid
flowchart TD
    A[Menu S696] --> B[Controller SXM670CL]
    B --> C{SGM580 authorization OK}
    C -->|no| Z[End of program]
    C -->|yes| D[Screen shown: exam code, period, empty batch list]
    D --> E{User key}
    E -->|Cmd 01 F1| Z
    E -->|Cmd 03 F3| F[Exam code search popup SXM505]
    F -->|cancelled, blank| D
    F -->|code returned| G[Check exam code master, reload batch list]
    G --> D
    E -->|Cmd 02 F2| I[Reload batch list]
    I --> K[Validation chain]
    E -->|Cmd 06 F6| J[Mark all loaded rows X]
    J --> K
    E -->|Cmd 07 F7 or Enter| K
    K -->|exam code blank| E1[Error 1: exam code required]
    K -->|code not in master| E2[Error 2: exam code does not exist]
    K -->|period zero| E3[Error 3: exam period required]
    K -->|period invalid or year out of range| E4[Error 4 or year-range text]
    E1 --> D
    E2 --> D
    E3 --> D
    E4 --> D
    K -->|valid| L{List has rows}
    L -->|no| E6[Error 6: no records available]
    E6 --> D
    L -->|yes| M[Scan rows in order]
    M -->|invalid selection value| E5[Error 5: key X or I only]
    E5 --> D
    M -->|row marked I| N[Show batch detail SXM591, clear I]
    N --> D
    M -->|row marked X| O[Generate batch SXM649]
    O --> M
    M -->|all rows done| Q[Reload batch list]
    Q --> D
```

## 6. Validation Rules

| # | Rule | Checked when | Outcome on failure |
|---|---|---|---|
| 1 | Exam code must not be blank | Cmd 07 / Enter / Cmd 06 / Cmd 02 path | Error 1 "Exam Code must not be blanks."; exam code field highlighted; back to screen |
| 2 | Exam code must exist in the exam code master | same as 1 | Error 2 "Exam Code does not exist."; exam code field highlighted; back to screen |
| 3 | Exam period must not be zero | same as 1, after rule 2 passes | Error 3 "Exam Period must not be blank."; period field highlighted; back to screen |
| 4 | Exam period must be a valid year-month (first day of the month must be a real date) | same as 1, after rule 3 passes | Error 4 "Exam Period not valid."; period field highlighted; back to screen |
| 5 | Exam period year must be within the system year range (options table entries 9911 / 9912, via DAT506) | same as 1, after rule 4 passes | Error text supplied by DAT506 ("Year MUST be within ... and ."); period field highlighted; back to screen |
| 6 | Selection column must be X, I or blank | while scanning rows, after rules 1-5 pass | Error 5 "Please key in X=SELECT and I=VIEW Detail only."; selection column highlighted; cycle aborted |
| 7 | The loaded list must contain at least one row | before the row scan, after rules 1-5 pass | Error 6 "No Records available for select, please check."; back to screen |

Rules 1-5 are shared by every key press that reaches the Accept path
(Cmd 07, plain Enter, Cmd 02, and Cmd 06 after it has marked the rows);
Cmd 03 and Cmd 01 never run them.

## 7. Data Entities

Business data used by the module (all physical file definitions not staged;
fields as used by the program):

| Business Entity | Physical File | How the module uses it |
|---|---|---|
| Exam code master | SGMEXML1 (logical on the exam master) | Exam code, exam number and exam name lookups (Cmd 03 and validation) |
| Satellite exam schedule header | SXMSDHL2 (logical) | The rows being listed: exam, status, exam date, school, batch, examination |
| Satellite exam schedule detail | SXMSDD | Per-candidate rows of a batch; detail status and application number feed the candidate count |
| Satellite school master | SFCSTR | School identifier / school display for the row; satellite-school resolution |
| Staging flag table | TBLSTX | School flag that excludes flagged schools from the list |
| Exam application | SXMEAP | Application status of each counted candidate |
| Satellite examiner | SXMEPR | Examiner status 'V' gate per (school identifier, school, batch) |
| Screen control | MENUCTL | Header caption (control record 1) |
| Year range options | OPTIONX | From/to year for the period year-range check (used inside the staged DAT506) |

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SXM580 -> SXM670CL | called by controller | entry authorization (group SCH, level 1, program 'SXM670') |
| SXM505 | called by SXM670 (Cmd 03) | exam code search popup; returns the chosen exam code (source not staged) |
| SXM591 | called by SXM670 (I rows) | batch detail view; receives batch, period, exam code, school, candidate count (source not staged) |
| SXM649 | called by SXM670 (X rows) | the examiner/royalty generation; receives school identifier, school, examination, period, batch (source not staged) |
| DATE10 / DAT507 / SGM525 / DAT506 | called by SXM670 | date retrieval, conversion, and the two period validations (staged / available) |
| Downstream reports (S697 / S698) | consume generated data | The satellite exam fee collection report (SXM678) and the satellite examiner payment reports (SXM669), both staged in the same batch, read the examiner royalty detail file SXMEPRL1. SXM649 is the generator invoked by this module; exactly which file(s) SXM649 writes is "Unable to determine from source code", but the sibling reports confirm the examiner/royalty detail data this module triggers is the data they list. |

## 9. Security and Authorization

- Entry gate: SGM580 called by SXM670CL with user group 'SCH', minimum
  access level 1, and program name exactly 'SXM670' (the controller's own
  program name; no cross-named program, unlike the SGM664CL precedent).
- The signed-on user profile is read by the controller (RTVUSRPRF) and only
  the internal user number and access level come back from SGM580; the
  interactive program receives no parameters at all.
- No record-level authorization: any authorized school user can select and
  generate any satellite batch in the files.
- No batch or job-queue security surface: everything runs in the user's
  interactive job.

## 10. Error Messages

| # | Message (verbatim, 15-char fixed format) | Raised by |
|---|---|---|
| 1 | Exam Code must not be blanks. | blank exam code on the Accept path |
| 2 | Exam Code does not exist. | exam code master lookup miss (see Known Gaps, row 2) |
| 3 | Exam Period must not be blank. | zero exam period |
| 4 | Exam Period not valid. | invalid year-month (SGM525 format failure) |
| 5 | Please key in X=SELECT and I=VIEW Detail only. | invalid selection-column value |
| 6 | No Records available for select, please check. | empty list on the Accept path |

In addition, the year-range failure does not use one of these six texts:
the staged DAT506 writes its own message ("Year MUST be within ... and .",
with the from/to years from the options table) into the same error line.

All messages appear on the single red error line (command panel row 21);
the related input field is highlighted until the next key press.

## 11. Known Gaps and Business Risks

| # | Gap / Risk | Impact |
|---|---|---|
| 1 | Generation engine not staged | SXM649 (what actually writes the examiner/royalty detail), SXM591 (batch detail view) and SXM505 (exam search) have no staged source: the writes performed, their own validations, and their screens are "Unable to determine from source code." |
| 2 | Master-lookup indicator polarity is the reverse of standard IBM i semantics | In this program, and in the whole staged exam family (SXM590, SXM595, SXM599, SXM632, SXM650, SXM678, SXM669, SFC734, SFC802, SFC805, SST591, SST593, SST957, SST959, SXM504, SXM514, SXM538, SXM544, SXM559, SXM561, SXM574, SXM623), the master record is copied inside the block gated on the NEGATED chain indicator, and the "does not exist" error inside the block gated on the positive indicator. Standard IBM i chain semantics set the indicator ON when the record IS found, so the coded polarity is inverted family-wide (a systemic convention or a systemic defect). Which outcome the production system actually produces: Unable to determine from source code. |
| 3 | No subfile capacity guard and no browse | The list loader writes rows without limiting them to the 12-row page, and the scroll keys are not wired to move the page (F11 / F12 do not browse the list). Rows beyond the first 12 are not reachable from the screen, and a large exam/period could overflow the display structure at run time. |
| 4 | No Accept gating | The generation of X-marked rows is reached by plain Enter, Cmd 02 and the unused Cmd 04 / Cmd 05 as well as Cmd 07; the "Cmd 07 = Accept" legend is cosmetic. A casual Enter with X marks present generates data. |
| 5 | Cmd 06 marks and generates in one step | Select All leaves no review pause; a failed validation still leaves all rows marked X. |
| 6 | Stale list after a cancelled search | Cancelling the Cmd 03 search blanks the exam code but keeps the previously loaded rows on screen; the user must re-key and re-validate before anything else works. |
| 7 | Status code meanings inferred | The 'C' / 'V' status values are taken from usage; the code tables (staging table flag, statuses) are not staged, so their full value sets are "Unable to determine from source code." |
| 8 | Business file layouts not staged | SXMSDHL2 / SXMSDD / SGMEXML1 / SFCSTR / TBLSTX / SXMEAP / SXMEPR definitions are not staged; field lengths and key structures are inferred from usage (see ERD and FS section 12.4). |

## 12. Considerations for Modernisation

1. **Recover or rebuild SXM649, SXM591 and SXM505** so the end-to-end
   generation, inspection and search behaviour, including all validation
   and the exact written files, is known and documented.
2. **Standardize the chain found/not-found polarity** across the exam
   family (or document it as an intentional convention with a runtime
   proof) so the exam-code validation cannot be misread.
3. **Add real subfile paging (F11/F12) and a capacity guard**, or move the
   row load and the generation loop to a batch engine with progress
   reporting.
4. **Gate generation on the Cmd 07 command key** and add a confirmation
   step before generating many batches; make Cmd 06 mark-only.
5. **Document the reference data**: staging-table flag values, the
   schedule / application / examiner status codes, and the options-table
   year-range entries (9911 / 9912).
6. **Remove the dead surfaces**: unused command codes 04/05, the unused
   second system-date copy, and the unused table key set (technical
   observations in the Functional Specification).

---

*Document standard: Business View v2 | Source session: December 2026*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM670CL_Gen_Satellite_ExaminerRoyalty_Dtl\SXM670FM.DSPF*

## 9. User Stories

# Gen Satellite Examiner/Royalty Dtl

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Gen
Satellite Examiner/Royalty Dtl module (SXM670CL/SXM670) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must
be true for the story to be considered complete.

This is a selection-and-generate module: it lists the qualifying satellite
exam batches for a chosen exam code and exam period, lets the user mark
them for inspection or generation, and hands the marked batches to the
generation program SXM649 (source not staged) so that the satellite
examiner and royalty detail is produced.

---

## Metadata

| Field | Value |
|---|---|
| Module | Gen Satellite Examiner/Royalty Dtl (S696) |
| Primary Program | SXM670 |
| Controller | SXM670CL |
| Display file | SXM670FM (one screen: header + exam/period fields + 12-row batch subfile + command legend) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Examinations / Satellite Examiner and Royalty Generation |
| Primary Users | School / head-office administration users (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM670CL.CLP, SXM670.RPG, SXM670FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the generation screen (with the standard entry access check) |
| Epic 2: Selection and Load | US-002, US-003, US-004 | Search an exam and load the batch list; reload with Cmd 02; mark all with Cmd 06 |
| Epic 3: View | US-005 | Inspect a batch's detail with the I mark |
| Epic 4: Generate | US-006 | Generate the examiner/royalty detail for the marked batches |
| Epic 5: Exit | US-007 | Returning to the menu |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as
option "Gen Satellite Examiner/Royalty Dtl" (S No 696; option number not
confirmed from source). Entry is protected by the standard school-user
access check (user group 'SCH', minimum access level 1, program name
'SXM670').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SXM670CL |

---

## Epic 1: Access

---

### US-001 | Open the Satellite Examiner/Royalty Generation Screen

**As a** school or head-office administration user,
**I want to** open the generation screen and see today's date and time,
**so that** I know I am in the right module and I can work for the current
day.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am an authorized school user, when I select menu option S696,
  then the screen is shown with the program caption, the current system
  date, the current time, the exam code field, the exam period field and
  an empty batch list.
- Given I am not authorized (school user group check fails or access level
  below 1 for program 'SXM670'), when I select the menu option, then the
  program ends without showing the screen.
- Given I have opened the screen, then the batch list is empty until I
  search an exam or request a load.

**Business Rules Covered:** BR-001 (entry authorization), BR-002 (in-job
work), BR-003 (date and time on screen), BR-004 (list starts empty)
(Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single generation screen (24 rows by 80 columns). Header
row 1: program id 'SXM670' (col 3), control caption (col 20), 'Date:' +
system date (col 71, yellow); row 2: 'Satellite Exam Payment/Royalty
Gen-erate' (col 20), 'Time:' + current time (col 71, yellow). Fields:
'Exam Code....:' (row 4 col 4) with the 8-character exam code (col 19);
'Exam Period..:' (row 5 col 4) with the six-digit year-month (col 19) and
the '( YYYYMM )' hint (col 27); the exam name display (row 4 col 28,
pink). Command legend (rows 23-24): 'Cmd 01 = Return', 'Cmd 03 = Srch
Exam', 'Cmd 06 = Select All', 'Cmd 07 = Accept', "Select with an 'X'",
"View Detail = 'I'".

---

## Epic 2: Selection and Load

---

### US-002 | Search an Exam and Load the Qualifying Batch List

**As a** school or head-office administration user,
**I want to** pick an exam through the exam search and see the satellite
batches that qualify for my period,
**so that** I can choose which batches to generate the examiner/royalty
detail for.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the search popup SXM505 and the batch files are not staged)

#### Acceptance Criteria

- Given I press Cmd 03 (F3), then the exam code search is opened; the
  search returns a code or a blank.
- Given the search returns a blank (I cancelled), then the exam name
  display is cleared and the screen is re-shown without reloading the
  list.
- Given the search returns a code that resolves in the exam code master,
  then the exam number and exam name are taken into the search and the
  batch list is reloaded for that exam and the keyed period.
- Given the batch list is loaded, then it contains only batches whose
  exam status is 'C', whose exam-date year-month matches my keyed period,
  whose school is not flagged out by the staging table, and which have at
  least one valid examiner and at least one complete candidate with a
  complete application.
- Given a loaded row, then it shows: selection mark, batch, school,
  examination, number of qualifying candidates and the exam date (as
  day/month/year).

**Business Rules Covered:** BR-006 (search behaviour), BR-010 (satellite
schools only), BR-011 (valid examiner gate), BR-012 (candidate count)
(Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single generation screen. Cmd 03 (F3) opens the search
(legend row 23 col 19 'Cmd 03 = Srch Exam'). The list appears as a
12-row subfile under the header row 'X    Number    Name        Date   -
Candidates' (row 8); columns: select mark (col 3), batch/Number (col 6,
pink), school/Name (col 17), exam date (col 30, blue, shown as  /  /),
examination (hidden column driving the 'Examination' header area) and
number of candidates (col 45, yellow).

---

### US-003 | Reload the Batch List with Cmd 02

**As a** school or head-office administration user,
**I want to** re-run the load without re-searching the exam,
**so that** the list always reflects the current data for my exam and
period.

**Priority:** P2 -- Nice to Have | **Confidence:** High

#### Acceptance Criteria

- Given I have keyed a valid exam code and period, when I press Cmd 02
  (F2), then the batch list is cleared and reloaded for the current exam
  and period, and the screen validation sequence runs (because Cmd 02
  falls into the same path as Accept; with no rows marked, nothing is
  generated).
- Given my exam code or period fails validation, when I press Cmd 02,
  then the corresponding error is shown instead of a reload.

**Business Rules Covered:** BR-004 (on-demand load), BR-008/BR-009
(validation shared by all Accept-path keys) (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** the single generation screen. Cmd 02 (F2) is the DDS change
key mapped by the display file (CHANGE(02)); it is not named in the
on-screen legend, which documents only Cmd 01, 03, 06 and 07.

---

### US-004 | Mark Every Loaded Batch at Once

**As a** school or head-office administration user,
**I want to** mark all the batches currently in the list for generation,
**so that** I do not have to key an X on every row.

**Priority:** P1 -- Should Have | **Confidence:** High (with the caveat that the marking continues straight into generation, see Known Gaps)

#### Acceptance Criteria

- Given the batch list contains loaded rows, when I press Cmd 06 (F6),
  then every row currently loaded is marked X.
- Given I have pressed Cmd 06, then the same sequence as Cmd 07 Accept
  runs immediately: validation, then generation of every X-marked row
  (there is no review pause between marking and generating).
- Given validation fails after the marking, then the error is shown and
  all the rows remain marked X until I re-enter the screen cycle.

**Business Rules Covered:** BR-007 (Select All continues into the Accept
path) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single generation screen. Cmd 06 (F6) legend: row 24 col
2 'Cmd 06 = Select All'.

---

## Epic 3: View

---

### US-005 | Inspect a Batch's Detail

**As a** school or head-office administration user,
**I want to** view the detail of a batch before generating it,
**so that** I can confirm the batch content is what I expect.

**Priority:** P1 -- Should Have | **Confidence:** Low (the detail viewer SXM591 is not staged; its screen content is Unable to determine from source code)

#### Acceptance Criteria

- Given I key 'I' in the selection column of a row and press Cmd 07 (or
  Enter), then after the validation chain passes, that row's detail is
  displayed by the detail program SXM591 (invoked with the batch, the
  period, the exam code, the school and the candidate count).
- Given the detail has been shown, then the I mark on that row is cleared
  and the screen returns to the start of the loop; any other marked rows
  wait for the next Accept.
- Given a row with any selection value other than X, I or blank, then
  error 5 "Please key in X=SELECT and I=VIEW Detail only." is shown and
  the selection column is highlighted.

**Business Rules Covered:** BR-013 (selection values), BR-014 (I handled
one at a time, aborts the cycle) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single generation screen. "View Detail = 'I'" (legend row
24 col 42, pink): the I is keyed in the row's selection column (col 3),
not as a command key.

---

## Epic 4: Generate

---

### US-006 | Generate the Examiner/Royalty Detail for the Marked Batches

**As a** school or head-office administration user,
**I want to** generate the satellite examiner and royalty detail for the
batches I marked X,
**so that** the downstream examiner payment and royalty reports have their
data for the period.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the generation program SXM649 is not staged; exactly what it writes is Unable to determine from source code)

#### Acceptance Criteria

- Given I have marked one or more rows X and the validation chain passes,
  when I press Cmd 07 (Accept) or plain Enter, then each X-marked row is
  handed in batch order to the generation program SXM649 with the school
  identifier, school, examination, period and batch.
- Given all X-marked rows have been processed, then the batch list is
  reloaded with the same exam and period.
- Given the list has no rows, when I press Cmd 07 (or Enter), then error
  6 "No Records available for select, please check." is shown and nothing
  is generated.
- Given a row marked I is reached before the X rows, then the I row's
  detail view takes priority for that cycle and the X rows wait for the
  next Accept.
- Given no rows are marked X, then pressing Cmd 07 (or Enter) validates
  and reloads but generates nothing.

**Business Rules Covered:** BR-014 (generation sequence), BR-015 (empty
list rejected), BR-016 (the module itself writes no business file)
(Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single generation screen. "Cmd 07 = Accept" (legend row 24
col 62, red) and "Select with an 'X'" (legend row 24 col 23, blue). Note:
the generation path is also reached by plain Enter (see Known Gaps and
Business Risks, row on Accept gating).

---

## Epic 5: Exit

---

### US-007 | Return to the Menu

**As a** school or head-office administration user,
**I want to** leave the module at any time,
**so that** I can return to the menu without committing anything.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return, F1) at any time, then the module closes
  immediately.
- Given I leave the module, then no data is written by this module (all
  writing is delegated to SXM649 only when generation is actually run).

**Business Rules Covered:** BR-005 (Return ends the module), BR-016 (no
own writes) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single generation screen. Cmd 01 (F1) legend: row 23 col 2
'Cmd 01 = Return'.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Generation engine not staged | SXM649 (the actual examiner/royalty writer), SXM591 (batch detail view) and SXM505 (exam search) are not in staging: what is written, their validations, number allocation and their screens cannot be documented. | US-002, US-005, US-006 |
| No Accept gating | Plain Enter, Cmd 02 and the unused Cmd 04 / Cmd 05 all reach the same generation path as Cmd 07; the 'Cmd 07 = Accept' legend is cosmetic. A casual Enter with X marks present generates data. | US-006, US-004, US-003 |
| Cmd 06 marks and generates in one step | Select All leaves no review pause; if validation then fails, every row is already marked X. | US-004 |
| List capacity and paging | The loader is not limited to the 12 visible rows and the scroll keys do not page the list; a large exam/period can show at most the first 12 rows, and the run-time behaviour beyond that is not safe to assume. | US-002, US-006 |
| Master-lookup indicator polarity | The exam-code master lookup is coded with the found/not-found blocks in the reverse of standard IBM i semantics (family-wide convention across ~20 staged programs). Which outcome production actually produces is Unable to determine from source code. | US-002 |
| Stale list after a cancelled search | Cancelling the search blanks the exam code but keeps the previously loaded rows visible; the screen then fails validation on the blank code before any generation. | US-002 |
| Business file layouts not staged | The batch, candidate, examiner, school, application and staging-table file definitions are not staged; field meanings are inferred from usage. | US-002, US-005, US-006 |

---

## Considerations for Modernisation

1. **Recover or rebuild SXM649, SXM591 and SXM505** so the end-to-end
   search / inspect / generate behaviour, including validation and the
   exact written files, is known and documented.
2. **Gate generation on the Cmd 07 command key** and add a confirmation
   step before generating many batches; make Cmd 06 mark-only.
3. **Add real paging (F11/F12) and a capacity guard** for the batch list,
   or move the load and generation to a batch engine with progress
   reporting.
4. **Document the reference data** (staging-table flag, schedule /
   application / examiner status codes, options-table year range) and the
   meaning of the selection marks in the operator guide.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM670CL_Gen_Satellite_ExaminerRoyalty_Dtl\SXM670FM.DSPF*

## 9A. Embedded ERD (Business View)

# Gen Satellite Examiner/Royalty Dtl

## Entity Relationship Diagram (Business View)

> **Module:** Gen Satellite Examiner/Royalty Dtl (SXM670CL / SXM670)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMSDHL2 (logical), SXMSDD, SGMEXML1 (logical), SFCSTR, TBLSTX, SXMEAP, SXMEPR, MENUCTL, OPTIONX (via staged DAT506); SXM670FM (display file, not an entity)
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

| Business Entity | Physical File | Key (as used by this module) | Role in this module |
|---|---|---|---|
| SATELLITE_EXAM_SCHEDULE_HEADER | SXMSDHL2 (logical, base file not staged) | Exam number (SETLL with the resolved exam number) | The rows being listed: exam status, exam date, school, batch, examination |
| SATELLITE_EXAM_SCHEDULE_DETAIL | SXMSDD (definition not staged) | Batch (SETLL/READ with the batch number) | Per-candidate rows of a batch; detail status and application number feed the candidate count |
| EXAM_CODE_MASTER | SGMEXML1 (logical, base file not staged) | Exam code (CHAIN with the keyed 8-character code) | Exam code, exam number and exam name lookups |
| SATELLITE_SCHOOL | SFCSTR (definition not staged) | School code (CHAIN with the header's school) | School identifier / school display on the list row |
| STAGING_FLAG | TBLSTX (definition not staged) | Table name + table value (6 + 6 characters; chained with the school code) | School flag that excludes flagged schools from the list |
| EXAM_APPLICATION | SXMEAP (definition not staged) | Application number (CHAIN with the detail's application number) | Application status of each counted candidate |
| SATELLITE_EXAMINER | SXMEPR (definition not staged) | School identifier + school + batch (SETLL/READ with the three-part key) | Examiner status 'V' gate per batch |
| MENU_CONTROL | MENUCTL (Available, CTLSRC) | Record 1 (chained without a visible key field) | Header caption at entry |
| YEAR_RANGE_OPTION | OPTIONX (definition not staged; used only inside the staged DAT506) | Keys '9911' and '9912' | From/to year for the exam period year-range check |
| USER | (resolved by SGM580; no physical file in this module) | User ID | Signed-in user; entry access gate only |

Note: this module writes no data file itself. Every business file is
opened for input only; the examiner/royalty detail writing is delegated to
SXM649 (not staged), so the written entity and its fields are "Unable to
determine from source code."

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_CODE_MASTER ||--o{ SATELLITE_EXAM_SCHEDULE_HEADER : "exam number"
    SATELLITE_EXAM_SCHEDULE_HEADER ||--o{ SATELLITE_EXAM_SCHEDULE_DETAIL : "batch"
    SATELLITE_EXAM_SCHEDULE_HEADER }|--|| SATELLITE_SCHOOL : "school code"
    SATELLITE_EXAM_SCHEDULE_DETAIL }o--o| EXAM_APPLICATION : "application number"
    SATELLITE_EXAMINER }o--|| SATELLITE_SCHOOL : "school identifier and school code"
    SATELLITE_EXAMINER }o--o| SATELLITE_EXAM_SCHEDULE_HEADER : "batch"
    STAGING_FLAG }o--o| SATELLITE_SCHOOL : "school code as table value, inferred"
    USER ||--o| MENU_CONTROL : "control record chained at entry"
    USER ||--o{ SATELLITE_EXAM_SCHEDULE_HEADER : "selects and generates via the module"

    SATELLITE_EXAM_SCHEDULE_HEADER {
        string EXAM_NO PK
        string EXAM_STATUS
        string EXAM_DATE
        string SCHOOL_CODE
        string BATCH_NO
        string EXAMINATION
    }

    SATELLITE_EXAM_SCHEDULE_DETAIL {
        string BATCH_NO PK
        string DETAIL_STATUS
        string APPLICATION_NO
    }

    EXAM_CODE_MASTER {
        string EXAM_CODE PK
        string EXAM_NO
        string EXAM_NAME
    }

    SATELLITE_SCHOOL {
        string SCHOOL_CODE PK
        string SCHOOL_IDENTIFIER
        string SCHOOL_DISPLAY
        string FID
    }

    STAGING_FLAG {
        string TABLE_NAME PK
        string TABLE_VALUE PK
        string SCHOOL_FLAG
    }

    EXAM_APPLICATION {
        string APPLICATION_NO PK
        string APPLICATION_STATUS
    }

    SATELLITE_EXAMINER {
        string SCHOOL_IDENTIFIER PK
        string SCHOOL_CODE PK
        string BATCH_NO PK
        string EXAMINER_STATUS
    }

    MENU_CONTROL {
        string CONTROL_KEY PK
        string CONTROL_CAPTION
        string SCREEN_CAPTION
    }

    YEAR_RANGE_OPTION {
        string OPTION_KEY PK
        string YEAR_VALUE
    }
```

## 3. Entity Definitions

Field names and attributes below are as used by SXM670 (and the staged
DAT506); the physical/logical file definitions of the business files are
not staged, so lengths and key structures are inferred and marked as such.

### 3.1 SATELLITE_EXAM_SCHEDULE_HEADER (SXMSDHL2)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| exam number | numeric (length not staged) | SETLL search key for the whole list load (the resolved exam number from the exam code master) |
| exam status (SXSSTS) | 1 character | Only 'C' rows are listed; other statuses skipped |
| exam date (SXSDTE) | 8-digit year-month-day (the program converts it YMD to DMY for display with the staged DAT507, proving the 8-digit YMD storage) | Its first six digits (year-month) must equal the keyed exam period for the row to be listed |
| school code (SXSSTR) | 3 characters (inferred) | Joined to the staging flag table and to the satellite school master |
| batch (SXSBCH) | 8-digit numeric (inferred) | The list row's batch; search key into the schedule detail and into the examiner file |
| examination (SXEXMN) | 6-digit numeric (inferred) | Shown on the row; passed to the detail and generation programs |

### 3.2 SATELLITE_EXAM_SCHEDULE_DETAIL (SXMSDD)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| batch | numeric (length not staged) | SETLL/READ search key (the header's batch) |
| detail status (SXDSTS) | 1 character | Only 'C' details are candidates for the count |
| application number (SXDAP#) | numeric (length not staged) | CHAIN key into EXAM_APPLICATION |

### 3.3 EXAM_CODE_MASTER (SGMEXML1)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| exam code | 8 characters (the keyed field is 8A) | CHAIN key (Cmd 03 and validation) |
| exam number (SXMNUM) | numeric (length not staged) | Copied into the list-load search key |
| exam name (SXMNAM) | character, at least 40 characters (copied by length into the 40-character name display) | Shown in the exam name display |

### 3.4 SATELLITE_SCHOOL (SFCSTR)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| school code | 3 characters (inferred from the 3-character header field chained against it) | CHAIN key |
| school display (SFLOSN) | 8 characters (copied by length into the 8-character row field) | The row's school value |
| school identifier (SFLOCN) | 3 characters (inferred) | First part of the examiner file key |
| FID (SFLINO) | 3 characters (inferred) | First part of the generation call and the examiner file key |

### 3.5 STAGING_FLAG (TBLSTX)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| table name (TBLNAM) | 6 characters | First key part (a key set of table name + table value is built at start-up but the chain in this program is made directly on the school code) |
| table value (TBLVAL) | 6 characters | Second key part |
| school flag (STBSCI) | 1 character | 'Y' excludes the school's rows from the list |

### 3.6 EXAM_APPLICATION (SXMEAP)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| application number | numeric (length not staged) | CHAIN key (the detail's application number) |
| application status (SXESTS) | 1 character | Only 'C' applications are counted |

### 3.7 SATELLITE_EXAMINER (SXMEPR)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| school identifier (FID) | 3 characters (inferred) | First part of the three-part key |
| school code | 3 characters (inferred) | Second part of the key |
| batch | 8-digit numeric (inferred) | Third part of the key |
| examiner status (SXPSTS) | 1 character | The row is listed only when at least one record with 'V' exists |

### 3.8 MENU_CONTROL (MENUCTL)

Available (CTLSRC; staged copy in _SUBPROGRAMS).

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| control key | numeric | Record 1 chained at start-up (miss untested) |
| control caption (CTLCTR) | character | Header caption, row 1 col 20 |
| screen caption (CTLSCR) | character | Command-panel caption, row 22 col 2 |

### 3.9 YEAR_RANGE_OPTION (OPTIONX)

Definition not staged; used only inside the staged DAT506.

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| option key | character | Keys '9911' (from year) and '9912' (to year); a missing key falls back to a compile-time default year |
| year value | 4 characters | From / to year bound of the period year-range check |

### 3.10 USER

Resolved by SGM580 (Available, CTLSRC; staged copy in _SUBPROGRAMS). The
controller passes the signed-on profile, user group 'SCH', minimum level 1
and program 'SXM670'; SGM580 consults the school user files (MENUPRF,
SCHUSR, SCHUAL, SCHPAL per the staged SGM580 source) and returns the
cancel code. The interactive program receives no user parameters.

## 4. Relationship Descriptions

1. **EXAM_CODE_MASTER ||--o{ SATELLITE_EXAM_SCHEDULE_HEADER** -- one exam
   code (and its exam number) can own many satellite schedule headers; the
   list load is a SETLL on the header logical file by the resolved exam
   number.
2. **SATELLITE_EXAM_SCHEDULE_HEADER ||--o{
   SATELLITE_EXAM_SCHEDULE_DETAIL** -- one batch (one header row) owns many
   candidate detail rows; the candidate count is a SETLL/READ over the
   details of the batch.
3. **SATELLITE_EXAM_SCHEDULE_HEADER }|--|| SATELLITE_SCHOOL** -- each
   header carries a school code that chains to the satellite school
   master; the school display, school identifier and FID come from that
   master (blank display when the chain misses).
4. **SATELLITE_EXAM_SCHEDULE_DETAIL }o--o| EXAM_APPLICATION** -- each
   detail row references one exam application by application number; the
   count only includes details whose application status is 'C'.
5. **SATELLITE_EXAMINER }o--|| SATELLITE_SCHOOL and }o--o|
   SATELLITE_EXAM_SCHEDULE_HEADER** -- examiner records are keyed by
   (school identifier, school, batch), i.e. they reference both the school
   and the header's batch; at least one 'V' examiner record is required
   before a row is listed.
6. **STAGING_FLAG }o--o| SATELLITE_SCHOOL (inferred)** -- the staging
   table is chained with the school code; a row with the school flag 'Y'
   marks a school to be excluded from the list. The table-name
   partitioning of TBLSTX is generic (many tables live in one file), so
   the exact partition name used for schools is "Unable to determine from
   source code."
7. **USER ||--o| MENU_CONTROL** -- the control record is chained once at
   entry for the captions.
8. **USER ||--o{ SATELLITE_EXAM_SCHEDULE_HEADER (via the module)** -- the
   user selects rows; the actual writing is delegated to SXM649 (not
   staged), so no write relationship of this module to any entity is
   provable.

## 5. Key Design Notes

1. **Read-only selection shell.** Every business file F-spec is input-only
   (IF ... DISK). The module's only writes are to its display file. The
   write side of the "generation" is entirely in SXM649.
2. **Date storage convention.** The header exam date is stored as an
   8-digit year-month-day value; the program reads its first six digits
   (year-month) for the period filter and converts the full value to
   day-month-year for the row display. The layout subfields are named in
   two-digit-year style but are used as four-digit-year values.
3. **Status-gated visibility.** A row appears only after four independent
   status gates: header status 'C', period match, at least one 'V'
   examiner, and at least one detail 'C' with application 'C'. Any gate
   failing silently drops the row (no on-screen explanation).
4. **Three-part examiner key.** The examiner file is keyed by (school
   identifier, school, batch); the school identifier and FID both come
   from the satellite school master, so a school that does not resolve in
   SFCSTR can never satisfy the examiner gate (its identifier fields are
   blank).
5. **Display capacity.** The subfile is 12 rows (11 visible + control
   line); the loader has no page loop and the scroll keys are not wired,
   so at most the first 12 qualifying rows are usable on screen.

## 6. Known Gaps and Migration Notes

- All business file definitions (SXMSDHL2 and its base, SXMSDD, SGMEXML1
  and its base, SFCSTR, TBLSTX, SXMEAP, SXMEPR) are not staged: field
  lengths, additional fields, and full key structures are inferred from
  usage only.
- The target entity (or entities) written by SXM649 is "Unable to
  determine from source code." Cross-module observation: the sibling
  reports S697 (SXM678) and S698 (SXM669), staged in the same batch, read
  the examiner royalty detail file SXMEPRL1, which is consistent with
  SXM649 being the writer of that detail data, but this is not provable
  from staged source.
- The TBLSTX partition name used for the school flag is "Unable to
  determine from source code" (the program chains on the school code
  directly; a generic key set is built but never used).
- On migration: replace the indicator-polarity convention of the master
  lookups (see Business Rules Wiki, Known Gaps row 2) with explicit
  found/not-found handling, and add paging or a batch engine for the list
  load.

## 7. Diagram File Index

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 2 |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 (Business View) | 2026-12-21 | Generated for S696 from staged sources (SXM670CL_Gen_Satellite_ExaminerRoyalty_Dtl); ASCII only, no rendered images; mermaid fenced block for the ERD. |

---

*Document standard: Business View v2 | Source session: December 2026*

## 10. Validation Rules

| # | Rule | Checked on | Failure behaviour (message, lock, line ref) |
|---|---|---|---|
| 1 | Exam code must not be blank | Accept path (Cmd 07 / Enter / Cmd 02 / Cmd 04 / Cmd 05 / Cmd 06 fall-through) | ERR 1 "Exam Code must not be blanks."; exam code field reverse-input locked (indicator 21); back to the screen (line 107-111) |
| 2 | Exam code must resolve in the exam code master | same | ERR 2 "Exam Code does not exist."; exam code field locked; back to the screen (lines 113-119; indicator polarity per 23.2) |
| 3 | Exam period must not be zero | same, after rule 2 | ERR 3 "Exam Period must not be blank."; period field locked (indicator 22); back to the screen (lines 128-131) |
| 4 | Exam period must be a valid year-month (first day of the month must be a real date) | same, after rule 3 | ERR 4 "Exam Period not valid."; period field locked; back to the screen (SGM525, lines 148-155) |
| 5 | Exam period year must be within the system year range | same, after rule 4 | DAT506's own message ("Year MUST be within ... and .") in the error line; period field locked; back to the screen (DAT506 + OPTIONX 9911/9912, lines 157-165) |
| 6 | Selection column must be X, I or blank | row scan, after rules 1-5 | ERR 5 "Please key in X=SELECT and I=VIEW Detail only."; selection column locked (indicator 23); row updated; cycle aborted (lines 191-198) |
| 7 | The loaded list must contain at least one row | before the row scan, after rules 1-5 | ERR 6 "No Records available for select, please check."; back to the screen (lines 179-182, indicator 51) |

Cmd 03 and Cmd 01 never run any of these rules.

## 11. Business Objects

| Object | Composition | Lifecycle |
|---|---|---|
| List row (subfile record SCRN2) | Selection mark, batch (8-digit), school (8-character display), exam date (day/month/year), number of candidates (4-digit), plus hidden examination, FID, school identifier, exam date value; keyed by the row number RRN | Created by LDSFLE (marks blank), updated by Cmd 06 / the user / the I pass, destroyed by every reload (SFLCLR in NEWOPT) |
| Selection mark | X (generate), I (view), blank (ignore), anything else (rejected) | Set by the user or Cmd 06; consumed by the passes; reset by the reload |
| Exam search result | Exam code (8A), exam number (packed), exam name (40A display) | Set by Cmd 03 or keying; drives the NEWOPT positioning and the list load |
| Load cursor | Row counter, saved row position, subfile record-number field | Reset by NEWOPT; set to the number of written rows by LDSFLE; used by Cmd 06 and the second pass |

## 12. Database Analysis

### 12.1 Files used

| File | F-spec | Key / position used | Operations |
|---|---|---|---|
| SXM670FM | CF E WORKSTN KINFDS INFDS; `RRN KSFILE SCRN2` | Subfile keyed on RRN | EXFMT SCRN1; WRITE SCRN1 / SCRN2 / SCRN3; UPDAT SCRN2; READC SCRN2; CHAIN SCRN2 (by RRN) |
| SXMSDHL2 | IF E K DISK | SETLL by exam number; READE sequential | SETLL, READE (indicator 55) |
| SXMSDD | IF E K DISK | SETLL by batch; READE sequential | SETLL, READE (indicator 92) |
| SGMEXML1 | IF E K DISK | CHAIN by exam code (8A) | CHAIN (indicators 95 in the search, 90 in validation) |
| SFCSTR | IF E K DISK | CHAIN by school code | CHAIN (indicator 99) |
| TBLSTX | IF E K DISK | CHAIN with the school code (a generic key set TBLNAM+TBLVAL is built but unused) | CHAIN (indicator 93) |
| SXMEAP | IF E K DISK | CHAIN by application number | CHAIN (indicator 95) |
| SXMEPR | IF E K DISK | SETLL/READE by (FID, school, batch) key set KEPR | SETLL, READE (indicator 94) |
| MENUCTL | IF E K DISK UC | Record 1 | CHAIN once at start-up (miss untested) |

Every business file is input-only; no WRITE / UPDATE / DELETE / CLEAR
appears against any business file in SXM670.

### 12.2 Key relationships

See section 9A (Embedded ERD) for the full entity diagram and relationship
descriptions: exam code master to schedule headers (by exam number),
headers to schedule details (by batch), headers to the satellite school
master (by school code), details to exam applications (by application
number), examiner records to (FID, school, batch), and the staging flag
table to schools.

### 12.3 Staged layouts relevant to this module

No business file layout of this module is staged (see 12.4). Staged
components that are directly relevant:

- **SGM580** (149 lines, _SUBPROGRAMS; CTLSRC): the entry authorization;
  consults MENUPRF, SCHUSR, SCHUAL, SCHPAL; returns cancel code, internal
  user number, access level.
- **SGM525** (_SUBPROGRAMS): date-format checker -- passed a DD/MM/YYYY
  value and an error flag; the flag is 'Y' when the date is invalid.
- **DAT506** (71 lines, _SUBPROGRAMS): year-range checker -- passed a
  DDMMYYYY value, an error flag and a 34-character message field; reads the
  from/to year from OPTIONX keys '9911' / '9912' (falling back to
  compile-time defaults on a chain miss) and writes its own message
  ("Year MUST be within      and     ." with the two years) into the
  program's error line when the year is out of range. OPTIONX itself is not
  staged.

### 12.4 Field names inferred from usage (files NOT staged)

Field meanings below are inferred strictly from how SXM670 (and the staged
DAT506) use them; lengths marked "inferred" follow from the copy targets
and key sets in the staged RPG.

| File | Fields used by this module | Inferred attributes |
|---|---|---|
| SXMSDHL2 | exam number (SETLL key); SXSSTS; SXSDTE; SXSSTR; SXSBCH; SXEXMN | status 1A ('C' observed); exam date 8-digit YMD (converted with 8-character YMD in DAT507); school 3A; batch 8Y 0; examination 6S 0 |
| SXMSDD | batch (SETLL key); SXDSTS; SXDAP# | detail status 1A ('C' observed); application number numeric (length not staged) |
| SGMEXML1 | exam code (CHAIN key); SXMNUM; SXMNAM | code 8A; exam number numeric (length not staged); exam name at least 40A (copied by length into the 40-character display) |
| SFCSTR | school code (CHAIN key); SFLOSN; SFLOCN; SFLINO | school 3A; display 8A (copied by length into the 8-character row field); identifier 3A; FID 3A |
| TBLSTX | TBLNAM (6A); TBLVAL (6A); STBSCI | flag 1A ('Y' observed); partition name used for schools: Unable to determine from source code |
| SXMEAP | application number (CHAIN key); SXESTS | status 1A ('C' observed) |
| SXMEPR | FID (3A); school (3A); batch (8Y 0) as key set KEPR; SXPSTS | status 1A ('V' observed) |
| OPTIONX | keys '9911' / '9912'; year values (4A) | used only inside the staged DAT506 |
| MENUCTL | record 1; CTLCTR; CTLSCR | Available (CTLSRC; staged copy in _SUBPROGRAMS) |

## 13. Data Flow

> **Figure 3 (data view)** -- see the call hierarchy in section 19 for the
> control flow.

```mermaid
flowchart TD
    S1[Exam code master SGMEXML1] --> P[SXM670 selection program]
    S2[Satellite schedule headers SXMSDHL2] --> P
    S3[Satellite schedule details SXMSDD] --> P
    S4[Satellite school master SFCSTR] --> P
    S5[Staging flag table TBLSTX] --> P
    S6[Exam applications SXMEAP] --> P
    S7[Satellite examiners SXMEPR] --> P
    P -->|I rows| V[SXM591 batch detail view, not staged]
    P -->|X rows, one call per batch| G[SXM649 generation engine, not staged]
    G --> D[(Examiner and royalty detail data)]
    D --> R1[S697 Satellite Exam Fee Collection Rpt, SXM678 reads SXMEPRL1]
    D --> R2[S698 Satellite Examiner Payment Reports, SXM669 reads SXMEPRL1]
    P --> DSC[(Display file SXM670FM: rows and marks only)]
```

Note: the edge from SXM649 to the detail data is the intended production
data flow; the exact written file(s) of SXM649 are "Unable to determine
from source code" (SXM649 not staged). The two report readers (SXM678,
SXM669) are staged in this batch and both open SXMEPRL1, which is
consistent with the generated examiner/royalty detail being SXMEPRL1.

## 14. User Interface Analysis

**Screen geometry:** 24 rows by 80 columns (DSPSIZ 24 80 *DS3); default
input handling CHGINPDFT(CS); default message position row 24
(MSGLOC 24); a PRINT control level is declared (never exercised -- see
section 15).

**Header (rows 1-2):** program id 'SXM670' (row 1 col 3, white); control
caption from MENUCTL (row 1 col 20, reverse, white); 'Date:' and the system
date with century (row 1 col 71, highlight, yellow, shown with '  /  /    '
separators); the module title 'Satellite Exam Payment/Royalty Gen-erate '
(row 2 col 20, reverse, white); 'Time:' and the current time (row 2 col
71, yellow).

**Search area (rows 4-8):** 'Exam Code....:' (row 4 col 4, white) with the
8-character exam code input (row 4 col 19, blank-in, turquoise, highlight;
reverse-input + position cursor while error 1/2 is shown); the exam name
display (row 4 col 28, pink, 40 characters); 'Exam Period..:' (row 5 col
4, white) with the six-digit year-month input (row 5 col 19, blank-in,
zero-decimal; reverse-input + position cursor while error 3/4 is shown) and
the '( YYYYMM )' hint (row 5 col 27, white); the subfile column heading
'X    Number    Name        Date   - Candidates' (row 8, underline, white).

**Subfile (rows 9-20, 11 visible of 12):** per row -- selection mark (col 3,
1A, blank-in; reverse-input + position cursor under the error-5 lock),
batch (col 6, 8-digit, pink, zero-decimal), school (col 17, 8 characters),
exam date (col 30, day/month/year with '  /  /    ' separators, blue),
number of candidates (col 45, 4-digit, yellow, zero-decimal); hidden per
row: examination, FID, school identifier, exam date value (used by the
chain-by-row and by the SXM591 / SXM649 calls). Subfile control: 12 rows,
11 per page; SFLDSP when the load flag (51) is on and the clear flag (50)
is off; SFLCLR when 50 is on (instantaneous inside the reload); the
subfile record-number field is set to the total rows written (SFSTRT) but
no browse command is ever activated by the program (see 23.3).

**Command panel (SCRN3, rows 21-24):** the red 60-character error line
(row 21 col 11); the control caption (row 22 col 2, from MENUCTL); legend:
'Cmd 01 = Return' (row 23 col 2), 'Cmd 03 = Srch Exam' (row 23 col 19),
"Select with an 'X'" (row 24 col 23, blue), " View Detail = 'I'" (row 24
col 42, pink), 'Cmd 07 = Accept' (row 24 col 62, red), 'Cmd 06 = Select
All' (row 24 col 2, white).

**Command key map:** CF01 Enter, CF02 (F2, via CHANGE(02) -- not in the
legend), CF03 (F3, also ROLLUP(03)), CF06 (F6), CF07 (F7), CF04 / CF05
(F4 / F5, declared but unhandled in the RPG). KEEP is set on both SCRN1 and
SCRN3, so keyed values survive the refreshes; BLINK and OVERLAY are set on
the subfile control.

## 15. Reports

This module produces **no report**: the staged members contain no printer
file, no print record, and the RPG contains no print output statement. The
display file declares a `PRINT` control level (SXM670FM line 8) that the
program never triggers.

Downstream, the examiner/royalty detail generated through this module is
consumed by the sibling report modules of this batch:

- **S697 -- Satellite Exam Fee Collection Rpt (SXM678, staged):** a
  selection program of the same family; reads SGMEXM and SXMEPRL1; for each
  selected exam/period calls SXM654CL (not staged).
- **S698 -- Satellite Examiner Payment Reports (SXM669, staged):** the
  family twin; reads the same files; calls SXM651CL (not staged) per
  selection.

Which file(s) the generation program SXM649 actually writes: "Unable to
determine from source code."

## 16. External Interfaces

### 16.1 Programs called by SXM670CL

| Callee | Parameters (in order) | Condition |
|---|---|---|
| SGM580 | 'SCH' (user group), signed-on user id, 1 (minimum level), 0 (internal number, in/out), access level (out), 'SXM670' (program name), cancel code (out), start number (out), special level (out) | Always, before the panel; the panel only runs when the cancel code is 'OK' |
| SXM670 | (none) | After a successful authorization |

### 16.2 Programs called by SXM670

| Callee | Parameters (in order) | Condition |
|---|---|---|
| DATE10 | system date with century (DMY display format, 8-character) | Start-up once |
| DAT507 | (a) DMY to YMD on the system date; (b) YMD to DMY on the period first-day value; (c) YMD to DMY on each row's exam date | Start-up, period validation, per list row |
| SXM505 | exam code (8-character, in/out) | Cmd 03 loop (not staged) |
| SGM525 | DDMMYYYY test value (8-character), error flag (1-character) | Period validation (staged) |
| DAT506 | DDMMYYYY test value (8-character), error flag (1-character), error message (34-character, written by DAT506) | Period year-range validation (staged) |
| SXM591 | batch (80), period (60), exam code (8), school (8), candidate count (40) | Per I row (not staged) |
| SXM649 | FID (30), school (30), examination (60), period (60), batch (80) | Per X row (not staged) |

### 16.3 Files

See 12.1. No data is written to any file by this module.

## 17. Error Handling

| Message # | Text (verbatim) | Trigger | Lock / display |
|---|---|---|---|
| 1 | Exam Code must not be blanks. | Blank exam code on the Accept path | Exam code reverse-input + cursor (indicator 21) |
| 2 | Exam Code does not exist. | Exam code master lookup (indicator 90 block; polarity per 23.2) | Exam code reverse-input + cursor (indicator 21) |
| 3 | Exam Period must not be blank. | Zero exam period | Period reverse-input + cursor (indicator 22) |
| 4 | Exam Period not valid. | SGM525 format failure on the period first-day value | Period reverse-input + cursor (indicator 22) |
| 5 | Please key in X=SELECT and I=VIEW Detail only. | Selection column value other than X / I / blank | Selection column reverse-input + cursor (indicator 23) |
| 6 | No Records available for select, please check. | Empty loaded list on the Accept path | none |

Additional behaviour:

- The year-range failure (DAT506) does **not** use message 4: DAT506
  writes its own 34-character text ("Year MUST be within ... and .", with
  the from/to years from OPTIONX) into the same error line (message #4's
  trailing source line carries a stray '!' marker, a comment artifact).
- All messages appear on the single red error line (row 21 col 11,
  SCRN3); DDS default messages (e.g. file errors) would go to row 24
  (MSGLOC 24).
- Every loop entry clears indicators 21-26 and blanks the error line, so
  locks and messages always release on the next key press.
- No error recovery or retry logic exists; every failure returns to the
  start of the screen loop (GOTO START). No DEV500 lock handler is invoked
  in this program.

## 18. Security

- **Entry authorization:** SGM580 (Available, CTLSRC; staged copy in
  _SUBPROGRAMS) called by SXM670CL with user group 'SCH', minimum access
  level 1, and program name exactly **'SXM670'** (the controller's own name
  -- no cross-named program, no GETUSR). The signed-on profile is read by
  RTVUSRPRF; the cancel code gates the call to SXM670.
- **No parameters to the RPG:** unlike sibling modules, SXM670 receives
  nothing -- no internal user number, no school scoping. Any authorized
  school user can work any satellite exam batch in the files (no
  record-level authority).
- **In-job only:** no batch job, no job-queue notification, no override
  commands; all file access happens under the user's interactive job.

## 19. Program Call Hierarchy

```
Menu S696 "Gen Satellite Examiner/Royalty Dtl"
|
+-- SXM670CL (controller)
    |
    +-- SGM580 (authorization gate; before the panel)
    +-- SXM670 (interactive program, no parameters)
        |
        +-- MENUCTL ............ CHAIN record 1, start-up
        +-- DATE10 ............. CALL, start-up (system date)
        +-- DAT507 ............. CALL x3 (date conversions)
        +-- SGMEXML1 ........... CHAIN by exam code (Cmd 03, validation)
        +-- SXM505 ............. CALL, Cmd 03 loop [not staged]
        +-- SGM525 ............. CALL, period format check
        +-- DAT506 ............. CALL, period year-range check
        |   +-- OPTIONX ........ CHAIN 9911/9912 (inside DAT506) [not staged]
        +-- SXMSDHL2 ........... SETLL/READE (list load)
        +-- TBLSTX ............. CHAIN per row (school flag)
        +-- SFCSTR ............. CHAIN per row (satellite school)
        +-- SXMEPR ............. SETLL/READE per row (examiner gate)
        +-- SXMSDD ............. SETLL/READE per row (candidate details)
        +-- SXMEAP ............. CHAIN per detail (application status)
        +-- SXM670FM ........... SCRN1/SCRN2/SCRN3 (display)
        +-- SXM591 ............. CALL per I row [not staged]
        +-- SXM649 ............. CALL per X row (generation) [not staged]
```

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S696] --> CLP[SXM670CL controller]
    AUTH[SGM580 authorization, CTLSRC] --> CLP
    CLP --> RPG[SXM670 interactive program]
    RPG --> DSPF[SXM670FM display file]
    RPG --> U1[DATE10 / DAT507 date utilities]
    RPG --> U2[SGM525 / DAT506 period validators]
    RPG --> F1[SGMEXML1 exam code master]
    RPG --> F2[SXMSDHL2 schedule headers]
    RPG --> F3[SXMSDD schedule details]
    RPG --> F4[SFCSTR satellite school master]
    RPG --> F5[TBLSTX staging flags]
    RPG --> F6[SXMEAP exam applications]
    RPG --> F7[SXMEPR satellite examiners]
    RPG --> X1[SXM505 exam search, not staged]
    RPG --> X2[SXM591 batch detail, not staged]
    RPG --> X3[SXM649 generation engine, not staged]
    X3 --> DT[(Examiner / royalty detail data)]
    DT --> R1[SXM678 S697 fee collection report]
    DT --> R2[SXM669 S698 examiner payment reports]
```

## 21. Logical Architecture

- **Menu layer:** the Music School Administration menu option S696 starts
  the controller.
- **Authorization layer:** SGM580 (shared, CTLSRC) checks the school user
  group, access level and per-program level for 'SXM670'.
- **Interactive selection layer:** SXM670 owns one screen and the whole
  selection / validation / dispatch logic; it is strictly read-only against
  the business files.
- **Delegated processing layer:** SXM505 (search), SXM591 (inspection) and
  SXM649 (generation) are external programs; SXM649 is the only component
  of the module that writes business data, and its source is not staged.
- **Reporting layer (downstream, same batch):** SXM678 (S697) and SXM669
  (S698) consume the generated examiner/royalty detail (they read
  SXMEPRL1).

## 22. Diagram Index

| Figure | Subject | Mermaid source | Rendered file |
|---|---|---|---|
| Figure 1 | Process flow | section 5 | diagrams/fig1_process_flow.jpg (to be rendered separately) |
| Figure 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg (to be rendered separately) |
| Figure 3 | Call hierarchy | section 19 (ASCII tree) | diagrams/fig3_call_hierarchy.jpg (to be rendered separately) |
| Figure 3 (data) | Data flow | section 13 | (no separate file) |
| Figure 4 | ERD | section 9A | diagrams/fig4_erd.jpg (to be rendered separately) |

## 23. Technical Observations

### 23.1 Dead code and unused values

- **CURDTE** (line 49): the system date converted DMY to YMD is computed at
  start-up and never used again (the screen shows SCDATE in DMY form).
- **KEYFDS** (lines 51-53): the TBLNAM + TBLVAL key set is built at
  start-up but the TBLSTX chain (line 277) is made directly on the school
  code field; the key set is never referenced.
- **CF04 / CF05** (F4 / F5): declared in the display file (SXM670FM lines
  40-41) but no K4 / K5 factor exists in the RPG; the keys behave exactly
  like plain Enter.
- **PRINT control level** (SXM670FM line 8): declared, never exercised.
- **ROLLUP(03) gated by N55** (SXM670FM line 35): indicator 55 is only ever
  turned off (SETOF 55 in LDSFLE; cleared at NEWOPT), never on, so the
  gate is permanently true (see 23.4).

### 23.2 Family-wide chain found/not-found polarity convention

Every master lookup in this program copies the record inside the block
gated on the NEGATED chain indicator and handles the miss in the block
gated on the positive indicator:

- SGMEXML1 in the Cmd 03 loop: `CHAIN ... 95` then `N95 DO` copies SXMNUM
  / SXMNAM (lines 84-89).
- SGMEXML1 in validation: `CHAIN ... 90` then `90 DO` raises ERR 2 while
  `N90 DO` copies SXMNUM / SXMNAM (lines 113-123).
- TBLSTX: `N93 DO` is the block that reads STBSCI (line 278).
- SFCSTR: `N99 DO` copies the school fields, `99` blanks them (lines
  282-286).
- SXMEAP: `N95 DO` is the block that tests the application status (lines
  319-325).

Standard IBM i chain semantics set the result indicator ON when the record
IS found, so read literally the code copies master data on a miss and
errors on a hit. The identical pattern is verified in the staged siblings
SXM590, SXM595, SXM597, SXM599, SXM632, SXM650, SXM678, SXM669, SFC734,
SFC802, SFC805, SST591, SST593, SST957, SST959, SXM504, SXM514, SXM538,
SXM544, SXM559, SXM561, SXM574 and SXM623 -- a systemic family convention
(or a systemic defect). Which outcome the production system actually
produces: "Unable to determine from source code." This document describes
the intended behaviour per the family convention (N-block = found path)
and flags the polarity wherever it matters.

### 23.3 No subfile capacity guard and no browse

LDSFLE writes one subfile record per qualifying batch with no counter
against SFLSIZ(12) and no SFLPAG page loop: for an exam/period with more
than 12 qualifying batches the program keeps issuing WRITE SCRN2 past the
subfile capacity (run-time behaviour cannot be verified from source).
There is also no browse: no SETONKG / SETOFKG anywhere, F11 is not mapped,
and F12 (NKG, line 216) merely GOTO START after the validation. The
subfile record-number field (SFLRCDNBR = SFSTRT) is set to the total rows
written but no command activates it. Rows beyond the first 12 are not
reachable from the screen.

### 23.4 F3 is double-mapped

The display file maps F3 to both the subfile rollup (ROLLUP(03), active
because its N55 gate is permanently true) and command code 03; the RPG
treats Cmd 03 as the exam search. Pressing F3 therefore both pages the
subfile and opens the search popup.

### 23.5 Subfile counter fields are declared nowhere in the staged set

SAVRRN and YRRN (used in the Cmd 06 loop, the second pass, and stored by
LDSFLE) are not declared in the staged RPG I-list and are not fields of the
staged display file. They must be declared in the live (unstaged) display
file or a live RPG member difference: "Unable to determine from source
code." (RRN itself is defined by the F-spec sub-line `RRN KSFILE SCRN2`.)

### 23.6 Stale list after a cancelled search

Cancelling the Cmd 03 search (blank return) blanks the exam name and
returns to the start of the loop without clearing or reloading the
subfile: the previous exam's rows remain visible while the exam code field
is blank. The subsequent Accept path fails on rule 1 before any
generation, so no cross-exam generation can result, but the screen state
is misleading.

### 23.7 The Accept path is not gated on Cmd 07

There is no CF07 / CF01 distinction in the RPG: every key press that
survives the dispatch (Cmd 07, plain Enter, Cmd 02 after its reload, and
the unhandled Cmd 04 / Cmd 05) reaches the X-row generation pass. The
"Cmd 07 = Accept" legend is cosmetic; a casual Enter with X marks present
generates data. F12 is the only validate-only path.

### 23.8 The year-range error text bypasses the ERR list

The sixth validation (DAT506) passes the program's own 60-character ERROR
field as DAT506's 34-character message parameter, so a year-range failure
displays DAT506's text ("Year MUST be within ... and .", with the from/to
years from OPTIONX keys 9911/9912; compile-time defaults when a key is
missing) rather than ERR message 4. ERR 4 is used only for the SGM525
format failure.

### 23.9 Column-7 / change-marker audit

SXM670.RPG as staged: 352 lines; 90 lines with column 7 `*` (comments,
including the title banner lines 1-6 and the section dividers); 0 lines
with column 7 `-` (no commented-out code). The single characters in
columns 1-6 on lines 1-19 (H / F / E / I / C in the sequence area) are
annotation markers on active code lines, not comment indicators. SXM670CL
has 0 comment-indicator issues; SXM670FM carries DDS save timestamps
(`*%%TS`: 91/05/17 VINCENT; 15/10/2015, 02/12/2015 and 17/12/2015 TAYLH),
consistent with the RPG creation date 17/12/2015 (TAYLH, Yamaha Req
"Satellite Examiner Payment/Royalty Generation").

### 23.10 Layout naming versus actual date format

The SXSDTE layout subfields are named in two-digit-year style (XYY / XMM /
XDD) and the TEMDAT subfields TEMDD/TEMDD, but the values are used as
four-digit year-month-day dates: the row date is converted with
8-character YMD in DAT507, and the period filter compares the first six
digits (year-month) against the six-digit YYYYMM period. The subfield
names are a legacy misnomer.

### 23.11 The I-row pass depends on the subfile read position

The first pass uses READC (continue read) over the subfile with no explicit
repositioning after the reload (SFLCLR + rewrite). If the subfile position
is left at the end of the freshly written records, that pass (the I-row
detail view and the invalid-mark check) is skipped for the cycle; the X
pass is unaffected because it chains the rows explicitly by row number.
The effective position after SFLCLR is a display-file implementation detail
not provable from source: "Unable to determine from source code."

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SXM670CL | CLP | Available (staged folder) | controller for menu S696 |
| SXM670 | RPG | Available (staged folder) | the interactive program |
| SXM670FM | DSPF | Available (staged folder) | the screen (SCRN1 / SCRN2 / SCRN3) |
| SGM580 | RPG | Available (CTLSRC; staged copy in _SUBPROGRAMS, 149 lines) | school-user authorization (called by the CLP) |
| DATE10 | RPG | Available (CTLSRC; staged copy in _SUBPROGRAMS) | system date with century |
| DAT507 | RPG | Available (CTLSRC; staged copy in _SUBPROGRAMS) | date format conversion (3 uses) |
| SGM525 | RPG | Available (staged copy in _SUBPROGRAMS) | exam period format check (DD/MM/YYYY) |
| DAT506 | RPG | Available (staged copy in _SUBPROGRAMS, 71 lines) | exam period year-range check |
| SXM505 | RPG | **Not found** (not in any staged folder) | exam code search popup (Cmd 03) |
| SXM591 | RPG | **Not found** (not in any staged folder) | batch detail view (I rows) |
| SXM649 | RPG | **Not found** (not in any staged folder) | the examiner/royalty generation engine (X rows) -- the core writer of this module |
| MENUCTL | PF | Available (CTLSRC; staged copy in _SUBPROGRAMS) | screen captions (record 1) |
| SXMSDHL2 | LF | **Not found** | satellite exam schedule headers (list source; base file also not staged) |
| SXMSDD | PF | **Not found** | satellite exam schedule details (candidate count) |
| SGMEXML1 | LF | **Not found** | exam code master lookup (base file SGMEXM also not staged here; SXM678 uses SGMEXM directly) |
| SFCSTR | PF | **Not found** | satellite school master (school display, identifier, FID) |
| TBLSTX | PF | **Not found** | staging flag table (school flag STBSCI) |
| SXMEAP | PF | **Not found** | exam applications (application status gate) |
| SXMEPR | PF | **Not found** | satellite examiners (status 'V' gate; three-part key) |
| OPTIONX | PF | **Not found** (referenced only by the staged DAT506) | from/to year for the period year-range check (keys 9911 / 9912) |

No live IBM i search was performed in this offline pass; availability
reflects the staged folders `01_SOURCE_FILE` and
`01_SOURCE_FILE\_SUBPROGRAMS`. Per the project rule, utilities confirmed in
`BIBASSRC/CTLSRC` or `BIBASSRC/MMSRC` count as available -- the not-found
entries are the three SXM partner programs (SXM505, SXM591, SXM649) and the
eight business / option files.

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed below. They are verbatim except for two normalisations: (1) every non-ASCII (EBCDIC-derived) byte in the sequence-number area has been replaced by a single space, so fixed-format column alignment is preserved one-for-one and this document stays ASCII-only; (2) trailing blanks are trimmed. No line was added, removed or re-ordered -- line numbers below refer to the original staged members. Non-ASCII byte counts in the staged members: SXM670CL.CLP = 0, SXM670.RPG = 30, SXM670FM.DSPF = 0.

### B.1 SXM670CL.CLP (controller, 22 lines)

```
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SXM670')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
             CALL       PGM(SXM670)
 END:        ENDPGM

```

### B.2 SXM670.RPG (interactive program, 352 lines)

```
     H**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     H** Program Name : SXM670                                       **
     H** Created On   : 17/12/2015                                   **
     H** Created By   : TAYLH                                        **
     H** Yamaha Req   : Satellite Examiner Payment/Royalty Generation**
     H*--------------------------------------------------------------*
     FSXM670FMCF  E                    WORKSTN      KINFDS INFDS
     F                                        RRN   KSFILE SCRN2
     FSXMSDHL2IF  E           K        DISK
     FSXMSDD  IF  E           K        DISK
     FSGMEXML1IF  E           K        DISK
     FSFCSTR  IF  E           K        DISK
     FTBLSTX  IF  E           K        DISK
     FSXMEAP  IF  E           K        DISK
     FSXMEPR  IF  E           K        DISK
     FMENUCTL IF  E                    DISK                           UC
     F*******************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
     E*******************************************************
     IINFDS       DS
     I                                    B 378 3790SFLLOC
     I** Year/Month
     I            DS
     I                                        1   80SXSDTE
     I                                        1   40XYY
     I                                        5   60XMM
     I                                        7   80XDD
     I** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     C*
     C*****************************************************************
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C***
     C* Get the screen system date with the century inclusive
     C                     CALL 'DATE10'
     C                     PARM           SCDATE           With Century
     C*
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C*
     C           KEYFDS    KLIST
     C                     KFLD           TBLNAM  6
     C                     KFLD           TBLVAL  6
     C*
     C           KEPR      KLIST
     C                     KFLD           YXSFID
     C                     KFLD           YXSSTR
     C                     KFLD           SXSBCH
     C*
     C                     Z-ADD0         PERIOD
     C                     MOVEL*BLANK    EXAM
     C*
     C           START     TAG
     C                     WRITESCRN3
     C                     EXFMTSCRN1                      SCRN1
     C                     MOVEA'000000'  *IN,21
     C                     MOVEL*BLANKS   ERROR
     C*
     C*  Cmd 01 = Return
     C   KA                GOTO END
     C*
     C                     Z-ADDSFLLOC    SFSTRT
     C*
     C*
     C** Cmd 03 = Search Exam Code
     C   KC                DO
     C                     CALL 'SXM505'
     C                     PARM           EXAM
     C*
     C           EXAM      IFEQ *BLANK
     C                     MOVEL*BLANK    ENAME
     C                     GOTO START
     C                     ENDIF
     C                     SETOF                     95
     C           EXAM      CHAINSGMEXML1             95
     C  N95                DO
     C                     Z-ADDSXMNUM    EXAMNO
     C                     MOVELSXMNAM    ENAME
     C                     ENDDO
     C                     EXSR NEWOPT
     C                     GOTO START
     C                     ENDDO
     C*
     C*  Cmd 06 = Select All
     C   KF                DO
     C           1         DO   SAVRRN    YRRN    50
     C           YRRN      CHAINSCRN2                98
     C           *IN98     IFEQ '0'
     C                     MOVEL'X'       SEL
     C                     UPDATSCRN2
     C                     ENDIF
     C                     ENDDO
     C                     ENDDO
     C*
     C* Validate input
     C*                                                     RECORDS
     C           EXAM      IFEQ *BLANKS
     C                     MOVEL*BLANKS   ENAME
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C           EXAM      CHAINSGMEXML1             90
     C   90                DO
     C                     MOVEL*BLANKS   ENAME
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C  N90                DO
     C                     Z-ADDSXMNUM    EXAMNO  60
     C                     MOVELSXMNAM    ENAME
     C                     ENDDO
     C                     ENDIF
     C*
     C* Validate Exam Period
     C*
     C           PERIOD    IFEQ *ZERO
     C                     MOVELERR,3     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDPERIOD    TEMMM
     C                     Z-ADD01        TEMDD
     C                     Z-ADDTEMDAT    XYYMM   80        YMD
     C                     Z-ADD0         ZYYMM   80        DMY
     C                     CALL 'DAT507'
     C                     PARM XYYMM     INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           ZYYMM     PARM           OTDATE  80        DMY
     C*
     C*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,4     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
     C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF                           WFRMTH<>0
     C*
     C* New Search Field Entered ?
     C*
     C   02                DO                              02 = CHG ON SCR
     C                     EXSR NEWOPT
     C                     END
     C*
     C*-------------------------------------------------------
     C* SEE IF THERE WAS A SELECTION (IF SUBFILE NOT EMPTY)
     C*
     C*
     C* Issue error msg if no rec
     C  N51                DO
     C                     MOVELERR,6     ERROR
     C                     GOTO START                       NO DETAIL
     C                     ENDDO
     C*                                                     RECORDS
     C*----------------------------------------------------------------
     C* PROCESS DETAIL RECORDS - FIND OUT IF ANY WERE SELECTED
     C*
     C                     SETOF                     99
     C                     READCSCRN2                    99
     C           *IN,99    DOWEQ'0'
     C*
     C           SEL       IFNE 'I'
     C           SEL       ANDNE'X'
     C           SEL       ANDNE*BLANK
     C                     MOVELERR,5     ERROR
     C                     SETON                     23
     C                     UPDATSCRN2
     C                     GOTO START
     C                     ENDIF
     C*
     C           SEL       IFEQ 'I'
     C                     CALL 'SXM591'
     C                     PARM YXSBCH    QXSBCH  80
     C                     PARM PERIOD    QERIOD  60
     C                     PARM EXAM      QXAM    8
     C                     PARM CENTRE    QENTRE  8
     C                     PARM CAND#     QAND#   40
     C*
     C                     MOVEL*BLANK    SEL
     C                     UPDATSCRN2
     C                     GOTO START
     C                     ENDIF
     C*
     C                     READCSCRN2                    99
     C                     ENDDO
     C*
     C  NKG                GOTO START
     C*
     C           1         DO   SAVRRN    YRRN    50
     C           YRRN      CHAINSCRN2                98
     C           *IN98     IFEQ '0'
     C           SEL       IFEQ 'X'
     C                     CALL 'SXM649'
     C                     PARM YXSFID    QXSFID  30
     C                     PARM YXSSTR    QXSSTR  30
     C                     PARM YXEXMN    QXEXMN  60
     C                     PARM PERIOD    QERIOD  60
     C                     PARM YXSBCH    QXSBCH  80
     C                     ENDIF
     C                     ENDIF
     C                     ENDDO                           Do SAVRRN
     C                     EXSR NEWOPT
     C                     GOTO START
     C*
     C           END       TAG
     C                     SETON                     LR
     C                     RETRN
     C*****************************************************************
     C* A NEW SELECTION OPTION WAS SPECIFIED SO GO AND REDISPLAY THE
     C* SUBFILE
     C*
     C           NEWOPT    BEGSR
     C*
     C           EXAMNO    SETLLSXMSDHL2
     C*
     C                     Z-ADD0         RRN     50
     C                     Z-ADD0         SAVRRN  50
     C                     SETON                     50
     C                     WRITESCRN1
     C                     SETOF                     505155
     C                     EXSR LDSFLE
     C*
     C                     ENDSR
     C********************************************************************
     C* LDSFLE - LOAD ONE PAGE OF SUBFILE.                               *
     C********************************************************************
     C           LDSFLE    BEGSR
     C*
     C                     SETOF                     55
     C*
     C*--------------------Beginning Of retrieve records
     C*
     C           NXTSDH    TAG
     C           EXAMNO    READESXMSDHL2                 55
     C           *IN55     DOWEQ'0'
     C*
     C           SXSSTS    IFNE 'C'
     C                     GOTO NXTSDH
     C                     ENDIF
     C*
     C                     MOVELSXSDTE    MYM     60
     C           MYM       IFNE PERIOD
     C                     GOTO NXTSDH
     C                     ENDIF
     C*
     C* only select Satellite schools
     C*
     C           SXSSTR    CHAINTBLSTX               93
     C  N93                DO
     C           STBSCI    IFEQ 'Y'
     C                     GOTO NXTSDH
     C                     ELSE
     C           SXSSTR    CHAINSFCSTR              N99
     C  N99                MOVELSFLOSN    CENTRE
     C  N99                Z-ADDSFLOCN    YXSSTR
     C  N99                Z-ADDSFLINO    YXSFID
     C   99                MOVEL*BLANKS   CENTRE
     C                     ENDIF
     C                     ENDDO                           Do N93
     C*
     C           KEPR      SETLLSXMEPR
     C           KEPR      READESXMEPR                   94
     C  N94                DO
     C           SXPSTS    IFNE 'V'
     C                     GOTO NXTSDH
     C                     ENDIF
     C           KEPR      READESXMEPR                   94
     C                     ENDDO
     C*
     C                     Z-ADDSXSBCH    YXSBCH
     C                     Z-ADDSXEXMN    YXEXMN
     C                     Z-ADDSXSDTE    YXSDTE
     C                     CALL 'DAT507'
     C                     PARM SXSDTE    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    EXMDTE
     C*
     C*
     C*Count Number of candidates
     C*
     C                     Z-ADD0         CAND#
     C*
     C           YXSBCH    SETLLSXMSDD
     C           NXTDET    TAG
     C           YXSBCH    READESXMSDD                   92
     C           *IN92     DOWEQ'0'
     C           SXDSTS    IFEQ 'C'
     C           SXDAP#    CHAINSXMEAP               95
     C  N95                DO
     C           SXESTS    IFNE 'C'
     C                     GOTO NXTDET
     C                     ENDIF
     C                     ADD  1         CAND#
     C                     ENDDO
     C                     ENDIF
     C           YXSBCH    READESXMSDD                   92
     C                     ENDDO
     C*
     C           CAND#     IFGT 0
     C  N51                SETON                     51
     C                     ADD  1         RRN
     C                     MOVE *BLANK    SEL
     C                     WRITESCRN2
     C                     ENDIF
     C           EXAMNO    READESXMSDHL2                 55
     C                     ENDDO
     C*
     C                     Z-ADDRRN       SFSTRT
     C                     Z-ADDRRN       SAVRRN
     C                     ENDSR
     C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C*
     O* T A B L E S
     O*=====================================================================
**
       Exam Code must not be blanks.                         1
       Exam Code does not exist.                             2
       Exam Period must not be blank.                        3
       Exam Period not valid.              !                 4
       Please key in X=SELECT and I=VIEW Detail only.        5
     No Records available for select, please check.          6

```

### B.3 SXM670FM.DSPF (display file, 108 lines)

```
     A*%%TS  SD  20151217  083810  TAYLH       REL-V7R1M0  5770-WDS
     A*  91/05/17  12:51:06    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      MSGLOC(24)
     A                                      PRINT
     A*  91/05/17  12:36:34    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN2                     SFL
     A*%%TS  SD  20151015  104157  TAYLH       REL-V7R1M0  5770-WDS
     A                                      KEEP
     A            SEL            1A  B  9  3
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A            YXSBCH         8Y 0O  9  6EDTCDE(Z)
     A                                      COLOR(PNK)
     A            EXMDTE         8Y 0O  9 30EDTWRD('  /  /    ')
     A                                      COLOR(BLU)
     A            CENTRE         8A  O  9 17
     A            CAND#          4Y 0O  9 45EDTCDE(Z)
     A                                      COLOR(YLW)
     A            YXEXMN         6S 0H
     A            YXSFID         3  0H
     A            YXSSTR         3S 0H
     A            YXSDTE         8S 0H
     A*  91/05/17  12:51:06    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1                     SFLCTL(SCRN2)
     A*%%TS  SD  20151202  160933  TAYLH       REL-V7R1M0  5770-WDS
     A                                      SFLSIZ(0012)
     A                                      SFLPAG(0011)
     A                                      CF01
     A N55                                  ROLLUP(03)
     A                                      CHANGE(02)
     A                                      CF07
     A                                      CF03
     A                                      CF06
     A                                      CF04
     A                                      CF05
     A                                      KEEP
     A                                      BLINK
     A                                      OVERLAY
     A N50 51                               SFLDSP
     A N50                                  SFLDSPCTL
     A  50                                  SFLCLR
     A            SFSTRT         4S 0H      SFLRCDNBR
     A                                  1  3'SXM670'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 20REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 20'Satellite Exam Payment/Royalty Gen-
     A                                      erate '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A                                      DSPATR(HI)
     A                                  8  3'X    Number    Name        Date   -
     A                                             Candidates'
     A                                      DSPATR(UL)
     A                                      COLOR(WHT)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                  5  4'Exam Period..:'
     A                                      COLOR(WHT)
     A                                  7  3'Sel  Batch     School      Examina-
     A                                      tion   Number Of'
     A                                      COLOR(WHT)
     A                                  4  4'Exam Code....:'
     A                                      COLOR(WHT)
     A            EXAM           8A  B  4 19
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      DSPATR(HI)
     A  21                                  COLOR(TRQ)
     A            PERIOD         6Y 0B  5 19EDTCDE(Z)
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                  5 27'( YYYYMM )'
     A            ENAME         40A  O  4 28COLOR(PNK)
     A*  91/05/17  12:36:34    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN3
     A*%%TS  SD  20151008  144326  TAYLH       REL-V7R1M0  5770-WDS
     A                                      KEEP
     A            CTLSCR    R        O 22  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                 23  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 24 23'Select with an ''X'''
     A                                      COLOR(BLU)
     A                                 24 62'Cmd 07 = Accept'
     A                                      COLOR(RED)
     A                                 24 42' View Detail = ''I'''
     A                                      COLOR(PNK)
     A            ERROR         60A  O 21 11COLOR(RED)
     A                                 24  2'Cmd 06 = Select All'
     A                                      COLOR(WHT)
     A                                 23 19'Cmd 03 = Srch Exam'
     A                                      COLOR(WHT)

```


## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch prompt (col-7 comment rule included) | 2026-12-21 | Generated for S696 from staged sources (SXM670CL_Gen_Satellite_ExaminerRoyalty_Dtl); ASCII only, no rendered images; mermaid fenced blocks for all figures. Delivered as 4 markdown files (Business Rules Wiki, User Stories, ERD, Complete Functional Specification) in 05_OUTPUT\01_Music_School_Administration\696_Gen_Satellite_Examiner_Royalty_Dtl\SXM670. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu S696 | SXM670CL | CALL | entry |
| SXM670CL | SGM580 | CALL | always, before the panel (user group SCH, MINLVL 1, PRGNM 'SXM670') |
| SGM580 | MENUPRF, SCHUSR, SCHUAL, SCHPAL | file CHAIN / EXFMT | inside the authorization check |
| SXM670CL | SXM670 | CALL | only when SGM580 returns CANCOD='OK'; **no parameters at all** |
| SXM670 | MENUCTL | CHAIN (record 1) | start-up only; miss untested |
| SXM670 | DATE10 | CALL | start-up (system date with century, into SCDATE) |
| SXM670 | DAT507 | CALL | start-up once (DMY to YMD, into CURDTE, unused); period validation (YMD to DMY); per list row (YMD to DMY of the row exam date) |
| SXM670 | SXM670FM | EXFMT SCRN1; WRITE SCRN1/SCRN2/SCRN3; READC SCRN2; UPDAT SCRN2; CHAIN SCRN2 | every key; rows written in NEWOPT/LDSFLE; I-row update; Cmd 06 and the X pass chain by row number |
| SXM670 | SGMEXML1 | CHAIN (exam code) | Cmd 03 loop (indicator 95) and validation (indicator 90; polarity per 23.2) |
| SXM670 | SXM505 | CALL (exam code, 8-character) | Cmd 03 loop (blank = cancel) -- **source not staged** |
| SXM670 | SGM525 | CALL (DDMMYYYY value, error flag) | period validation (format check) |
| SXM670 | DAT506 | CALL (DDMMYYYY value, error flag, 34-character message field) | period validation (year range; DAT506 writes its own message) -- uses OPTIONX keys 9911/9912 internally (OPTIONX not staged) |
| SXM670 | SXMSDHL2 | SETLL (exam number) + READE | every list load (NEWOPT/LDSFLE); gates on status 'C' and exam-date year-month |
| SXM670 | TBLSTX | CHAIN (school code) | per candidate header row; STBSCI='Y' drops the row (polarity per 23.2) |
| SXM670 | SFCSTR | CHAIN (school code) | per candidate header row; display / identifier / FID, blank display on miss |
| SXM670 | SXMEPR | SETLL/READE (FID, school, batch) | per candidate header row; row dropped without at least one status 'V' record |
| SXM670 | SXMSDD | SETLL/READE (batch) | per candidate header row; candidate detail scan |
| SXM670 | SXMEAP | CHAIN (application number) | per detail row with status 'C'; application status must be 'C' for the count |
| SXM670 | SXM591 | CALL (batch, period, exam code, school, candidate count) | per I-marked row, first pass; cycle ends after the call -- **source not staged** |
| SXM670 | SXM649 | CALL (FID, school, examination, period, batch) | per X-marked row, second pass (one call per row) -- **source not staged** |

No SBMJOB, no job-queue service (MSGJOBQ) and no member services
(MBRGET/ADDMBR/ZAPMBR) appear anywhere in this module: the call matrix is
entirely in-job and interactive.


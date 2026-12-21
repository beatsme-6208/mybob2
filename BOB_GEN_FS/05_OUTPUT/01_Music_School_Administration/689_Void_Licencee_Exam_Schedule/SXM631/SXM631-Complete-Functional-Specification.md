# SXM631 -- Void Licencee Exam Schedule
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

**Void Licencee Exam Schedule** (menu option S689) is the interactive screen
through which an authorised school user cancels an examination schedule batch.
It is a **single-record enquiry-and-void panel**: the operator supplies one
examination batch number (typed, searched via F2, or reached by roll-up /
roll-down), the panel loads the full detail of that batch -- centre and name,
date, exam code and description, start/end times, the two tea-break and lunch
time pairs, status letter plus description, up to three examiners with number
and type and name, and the creation/update audit block -- and the operator
presses **F7 (Cmd 07 = Confirm Void)** to void it.

A "void" is a **status change, not a deletion**. On a successful F7:

- every exam detail line in the batch that is not already 'V' is set to 'V';
- the batch header status (SXSSTS) is set to 'V';
- each updated record is stamped with the acting user number, current date
  and current time;
- by design the linked application should be reset to 'A' and the session
  records for it should have their session dates zeroed -- but this cleanup
  is coded in the application-lookup-**miss** branch (section 23.2), so in
  the normal case it does not run.

Nothing is deleted anywhere in the module, there is **no confirmation prompt**
(F7 both confirms and commits), there is **no success message** (the program
simply ends after a void), and there is **no batch job**: no SBMJOB, no job
queue, no work member -- everything runs in the interactive job.

Guard rails, in order of application:

1. the batch number must be non-zero (message 01);
2. the batch must exist in the schedule header file (message 02);
3. the fundamental-exam gate: if the exam is not found in SXMECA and the
   header flag SXEASF is 'N', message 06 is raised (the condition and message
   text are at odds -- section 23.5);
4. no detail line may have status 'C' (completed) (message 03);
5. at F7 the header status must be 'S' (message 04).

The per-keystroke school-authority re-check (SCHUAL, message 05 "You are not
authorised to access this school.") is **commented out** in the source, as is
the CHUAL file definition; the only effective security gate is the SGM580
entry check in the controller.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SXM631CL.CLP | 31 | Controller: RTVUSRPRF, SGM580 authorization gate (SCH / MINLVL 1 / PRGNM 'SXM631'), CALL SXM631 with the internal user number only |
| SXM631.RPG | 540 | Panel program: captions, date derivation, batch lookup, roll-up/roll-down, detail build (GETREC), pre-void gates, void loop, audit |
| SXM631FM.DSPF | 136 | Display file: single record SCRN1 (24x80), legends, ROLLUP(88) / ROLLDOWN(89), CF01/CF02/CF03/CF07 |
| SXM558.RPG (+ CLP + DSPF) | staged | separate batch-search program called by F2 (its own module) |
| SGM580.RPG | staged | shared school-user authorization program called by the controller |

### 1.2 Scope

In scope: the controller's authorization and parameter hand-off, every key
path in the panel (F1, F2, F3, F8, roll-down, Enter, F7), the detail-build
subroutine GETREC, the display file behaviour, the six in-program messages,
and the program's dead/defective code. Out of scope / not traceable: SXM542
(not staged; the F3 "Display Only" helper), and the DDS of SXMSDH, SXMSDD,
SXMEAP, SXMESJ, SXMECA, SGMEXM, SFCMST, SXMENR, SXMTCH (all unstaged) -- where
those internals matter this document states: "Unable to determine from source
code."

## 2. Program Overview

### 2.1 SXM631CL.CLP (CLP, controller, 31 lines)

```
RTVUSRPRF  RTNUSRPRF(&ASUSR)                       signed-on profile
CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR
         &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
  &MINLVL = 1   &PRGNM = 'SXM631'
IF &CANCOD *NE 'OK' THEN(GOTO CMDLBL(END))
CALL PGM(SXM631) PARM(&INNBR)
END: ENDPGM
```

- **Auth pattern**: the standard SGM580 pattern of the family -- user group
  **'SCH'**, minimum level **1**, and **PRGNM 'SXM631'**, which is the program
  actually called: **no PRGNM cross-naming quirk** (contrast SGM664CL, which
  passes 'SWS556', and the IU family, which uses GETUSR with USRGRP=EDU).
- The only parameter passed to the panel is the internal user number
  (`&INNBR`); the store number returned by SGM580 (`&STRNUM`) is not used
  further.
- **No batch job is submitted**: no SBMJOB, no MSGJOBQ/GETQJ, no member
  services. The panel runs in the caller's job and every update is committed
  by the OPM runtime in that same job.
- Unused controller variables: &FLAG, &INCNTR, &NAME, &CMD.

### 2.2 SXM631 (OPM RPG, 540 lines)

**F-specs** (lines 8-22):

| File | Spec | Use |
|---|---|---|
| SXM631FM | CF E WORKSTN | the screen (SCRN1) |
| MENUCTL | IF E K DISK | captions (CHAIN rec 1 at start-up) |
| STCMST | IF E K DISK | teacher names (examiner type not '0') |
| SXMTCH | IF E K DISK | trainer names (examiner type '0') |
| SGMEXM | IF E K DISK | exam code + description |
| SXMSDH | **UF** E K DISK | batch header -- the void target |
| SXMSDD | **UF** E K DISK | batch detail lines -- the void target |
| SCHUSR | IF E K DISK | creator/updater names |
| SFCMST | IF E K DISK | centre name |
| SXMENR | IF E K DISK | examiner number/type |
| SXMEAP | **UF** E K DISK | application -- update issued in the miss branch only |
| SXMESJ | **UF** E K DISK | sessions -- zeroed in the miss branch only |
| TBLFLD | IF E K DISK | status-letter description |
| CHUAL | commented out (`F*CHUAL`) | former authority file -- disabled |
| SXMECA | IF E K DISK | fundamental-exam existence gate |

**E-list** (line 24): `ERR 1 15 60` -- six in-program messages with the texts
at lines 535-540.

**Structure**:

- Start-up (lines 33-55): *ENTRY PLIST PARM INNUMB (5 0); ES# zeroed;
  `1 CHAIN MENUCTL` (indicator 99, result unused); CALL DATE10 for the
  century date (SCDATE) and the time (PTIME); CALL DAT507 DMY-to-YMD to build
  CURYMD (the audit date in YMD).
- Main loop TAG START (56): EXFMT SCRN1; clear field-highlight indicators
  21-27 (`MOVEA '0000000' *IN,21`); clear the message line.
- KA = F1: GOTO END (set LR).
- KB = F2 (66-71): ES# zeroed, CALL SXM558 with ES# by reference; fall
  through to the detail-load path.
- KC = F3 (76-114): blank check, CHAIN SXMSDH; found -> MOVEL '2' OPT,
  CALL SXM542 (display only); not found -> ERR,2; then GOTO START.
- Indicator 88 = roll-up (116-125) and 89 = roll-down (127-136): locate the
  neighbouring batch and copy its number (SXSBCH) into ES#, GOTO START.
- Straight-line section (138-261): runs on Enter **and** on F7 (and on any
  unhandled key): blank check, GETREC, SXMECA gate (ERR,6), detail 'C' scan
  (ERR,3), commented-out SCHUAL check, then `NKG GOTO START` (line 193) --
  so without F7 the pass ends in a redisplay. With F7: status gate (ERR,4),
  the void loop (195-255), the header update (257-261), and fall-through to
  END (263-264).
- Subroutine GETREC (268-530): builds every detail field (section 3.3).

### 2.3 SXM631FM.DSPF (136 lines)

Single control record **SCRN1**, 24x80, *DS3, CHGINPDFT, MSGLOC(24), PRINT,
KEEP. Function keys: CF01, CF02, CF07, CF03 (all always available), plus
**ROLLUP(88)** and **ROLLDOWN(89)**. No subfile. Layout:

- Row 1: literal 'SXM631' (white) + CTLCTR caption (RI, REFFLD MENUCTL) +
  'Date:' + SCDATE 8Y 0 EDTWRD('  /  /    ') yellow HI at col 71.
- Row 2: title 'Void Licencee Examination Schedule' (RI, white) + CTLSCR
  caption + 'Time:' + DDS TIME (yellow) at col 71.
- Row 3: 'Examination Batch#...:' label; **ES#** 8Y 0 **B** EDTCDE(Z) at
  3,31 -- the only input field -- with DSPATR(RI)+DSPATR(PC) under
  indicator 21 (the highlight-on-error mechanism).
- Rows 4-19: detail output fields (centre, date, exam, times, status,
  examiners, audit) -- see section 14.
- Row 20: **ERROR** 60A **red** at 20,11 -- the only message line.
- Row 22: legend 'Cmd 01 = Return'; row 22/23: 'Cmd 02 = Srch Schedule
  Batch', 'Cmd 07 = Confirm Void' (**red**), 'Cmd 03 = View Detail'.

## 3. Functional Specification

### 3.1 What the module does (business language)

The operator who needs to cancel an examination schedule (entered by mistake,
withdrawn, or superseded) opens this screen, gets to the batch in question --
typing its number, searching for it with F2, or stepping through batches with
the roll keys -- reads the full detail the panel assembles, and presses F7.
The panel refuses the void when the batch is blank or missing, when it is a
fundamental exam schedule (as gated), when any exam line in it is already
completed, or when the batch is not in scheduled status. Otherwise every line
and the batch itself are marked void with the operator's audit stamp, and the
panel returns the operator to the menu. Nothing is deleted; no report is
printed; no other job is involved.

### 3.2 Inputs (panel fields)

| Field | Position | Type | Meaning |
|---|---|---|---|
| Examination Batch# (ES#) | row 3, col 31 | 8 digits, edit Z, **the only input** | the batch to display / void |
| Function keys | -- | F1 return, F2 search, F3 view detail, F7 confirm void, F8 roll-up, roll-down key | the only other inputs |

There are no other entry fields on the panel; every other item is output.

### 3.3 Processing

**Enter path (and F7 path up to line 193):**

1. Batch# must be non-zero (else ERR,1, highlight, redisplay).
2. GETREC: CHAIN SXMSDH by batch. Miss: every detail field zeroed/blanked,
   ERR,2, highlight, redisplay. Hit: build the panel --
   - centre: STRNO = SXSSTR; CHAIN SFCMST -> CTRNAM = SFFRDS (miss: blank);
   - date: SXSDTE YMD->DMY -> SCHDTE;
   - exam: CHAIN SGMEXM by SXEXMN -> EXAM = SXMSNM, EXMDSC = SXMNAM
     (miss: blanks);
   - times: start/end and the four break times copied verbatim;
   - status: SCHSTS = SXSSTS; CHAIN TBLFLD (FLD1 'SXSSTS', FLD2 = status)
     -> STSDSC (miss: blank);
   - examiners 1-3: ENn = SXEEMn; CHAIN SXMENR -> EXMNN = SXRTNU, EXMNTn =
     SXETTY (miss: 0/blank); name via CHAIN SXMTCH (type '0') or STCMST
     (other), then CALL SST508 (first/middle/last parts -> 40-char SNAME)
     into EXNERn (miss: blank). **Defect:** examiner 2's name is written to
     EXNER1 in both branches (lines 389/392/402 area); see 23.3.
   - audit: CREID/CRETIM from SXHCID/SXHCTI; CREDTE = SXHCDT YMD->DMY;
     UPDID/UPDTIM from SXHUID/SXHUTI; UPDDTE = SXHUDT YMD->DMY; CRENAM and
     UPDNAM from CHAIN SCHUSR by SXHCID / SXHUID (miss: blank).
3. Fundamental gate: CHAIN SXMECA by the exam number. **Miss** AND SXEASF =
   'N' -> ERR,6, redisplay. (See 23.5 for the condition/message mismatch.)
4. Detail scan: SETLL SXMSDD by batch; for each line, if SXDSTS = 'C' stop
   with ERR,3 ("Schedule had been updated, Void is not allowed !"),
   redisplay. No 'C' lines -> continue.
5. KEYSTR (INNUMB, STRNO) is built and a CHAIN SCHUAL block follows it --
   **the whole block is commented out** (would have raised ERR,5).
6. `NKG GOTO START`: F7 not pressed -> redisplay. Stop here on Enter.

**F7 path (F7 pressed, from line 199):**

7. Header status gate: SXSSTS must be 'S' else ERR,4, redisplay.
8. Void loop: SETLL SXMSDD by batch, READE each line; for every line whose
   SXDSTS is not already 'V': set 'V', stamp SXDUDT = CURYMD, SXDUTI = PTIME,
   SXDUID = INNUMB, UPDAT. Then (per line) CHAIN SXMEAP by the line's
   application number SXDAP#:
   - **chain found**: nothing is done to the application or the sessions;
   - **chain missed (N86 DO)**: if SXESTS is not 'A' set it to 'A' with
     audit and UPDAT the application; then SETLL SXMESJ by the same
     application number and, for each session found, zero SXSSDT/SXSSSD/
     SXSSED, stamp SXSUDT/SXSUTI/SXSUID, and -- when the session's batch
     reference equals the voided batch -- also zero SXSBT#/SXSTD#; UPDATRX
     each session. (This miss-branch placement is assessed as a probable
     defect -- 23.2.)
9. After the loop: SXSSTS = 'V', stamp SXHUDT/SXHUTI/SXHUID, UPDATRX SXMSDH.
10. Fall through to END: SETON LR, program returns; the menu is re-shown.
    There is no success message and no redisplay.

**F2 path:** ES# zeroed; CALL SXM558 (the separate Exam Schedule Batch
Search module, staged) with ES# passed by reference; when SXM558 returns the
chosen batch number, control falls into the Enter path above and that
batch's detail is displayed.

**F3 path:** blank check (ERR,1); CHAIN SXMSDH by ES#; found -> MOVEL '2'
into OPT and CALL SXM542 with (ES#, RTIME 20, FRDTE 80, TODTE 80, BASE# 30,
OPT 1, ETYPE 1) -- source comment: "Display Only". SXM542 is not staged, so
what it displays is "Unable to determine from source code." Not found ->
ERR,2. Then redisplay.

**Roll-up (ind 88, F8):** SETOF 55, READ SXMSDH; at end-of-file ES# is set to
0 and SETLL+READ re-enters from the first record; ES# = SXSBCH of the
located record; redisplay.

**Roll-down (ind 89):** SETOF 55, READP SXMSDH; at the first record ES# is
set to *HIVAL and SETGT+READP re-enters from the last record; ES# = SXSBCH;
redisplay.

### 3.4 Outputs

| Output | Where |
|---|---|
| Six in-program messages (red, row 20) + batch-box highlight (ind 21) | panel |
| Full batch detail (centre, date, exam, times, status, examiners, audit) | panel |
| Updates to SXMSDD detail lines (status 'V' + audit) | database |
| Update to SXMSDH header (status 'V' + audit) | database |
| Intended (defective-branch) updates to SXMEAP (status 'A' + audit) and SXMESJ (session dates zeroed, batch refs cleared, audit) | database |
| Printed/spooled output | **none** |
| Submitted jobs | **none** |

## 4. Logical Application Structure

```
Menu S689
  |
  +-- SXM631CL (CLP)
        |-- SGM580 ................ authorization gate, SCH / min 1 / 'SXM631'
        |      (MENUPRF, SCHUSR, SCHUAL, SCHPAL inside SGM580)
        +-- SXM631 (RPG) .......... the panel
              |-- SXM631FM ........ SCRN1 display record
              |-- SXM558 .......... F2 batch search (separate module, staged)
              |-- SXM542 .......... F3 display-only helper (NOT staged)
              |-- DATE10 / DAT507 / SST508 ... shared utilities
              |-- read files: MENUCTL, SFCMST, SGMEXM, TBLFLD, SXMENR,
              |               SXMTCH, STCMST, SCHUSR, SXMECA
              +-- write files: SXMSDH, SXMSDD (+ SXMEAP, SXMESJ in the
                               chain-miss branch)
```

Two layers: a thin CLP that owns authorization and passes the single
parameter (user number), and one RPG that is simultaneously the query layer
(captions, lookups, detail build), the guard layer (the five checks) and the
write layer (the void updates) -- unlike the SFC742 pattern, where writes are
pushed out to separate programs, here the writes are in-module, which makes
the module's own commit behaviour the only transaction boundary.

## 5. Process Flow

```mermaid
flowchart TD
  A[Enter S689 menu option] --> B[SGM580 authorization: SCH min 1 program SXM631]
  B -->|not OK| B1[SGM580 error screen, panel never runs]
  B -->|OK| C[Panel: batch# box, date and time header]
  C --> D{operator key}
  D -->|F1 Cmd 01| Z[Return to menu]
  D -->|F2 Cmd 02| E[SXM558 batch search, chosen batch returned]
  E --> G[Load detail: header and 7 lookups]
  D -->|F8 roll-up| RU[Next batch number, redisplay]
  D -->|roll-down key| RD[Previous batch number, redisplay]
  RU --> C
  RD --> C
  D -->|F3 Cmd 03| H[Batch zero check]
  H -->|blank| H1[ERR 01 message, redisplay]
  H -->|exists| H2[CALL SXM542 display only, redisplay]
  H -->|not found| H3[ERR 02 not exist message, redisplay]
  H1 --> C
  H2 --> C
  H3 --> C
  D -->|Enter| G
  G --> I[ERR 06 gate: exam in SXMECA or flag not N]
  I -->|blocked| J[ERR 06 fundamental message, redisplay]
  I -->|passed| K[Detail status C scan]
  J --> C
  K -->|line C found| L[ERR 03 completed message, redisplay]
  L --> C
  K -->|no C lines| M[F7 pressed check]
  M -->|no| C
  M -->|yes F7 Cmd 07| N[Header status S check]
  N -->|no| O[ERR 04 completed or voided message, redisplay]
  O --> C
  N -->|yes| P[Void loop: details set to V with audit]
  P --> Q[Application lookup by detail app number]
  Q -->|chain miss branch| R[App status A, SXMESJ dates zeroed, batch refs cleared]
  Q -->|chain found| S[No application change on this path]
  R --> T[Header set to V with audit]
  S --> T
  T --> Z2[Program ends, back to menu]
```

## 6. Decision Logic

| # | Decision (source) | Outcomes |
|---|---|---|
| D1 | KA (F1) set? (line 61) | yes -> END. no -> next decision |
| D2 | KB (F2) set? (line 66) | yes -> clear ES#, CALL SXM558, continue to D8 |
| D3 | KC (F3) set? (line 76) | yes -> blank check, CHAIN SXMSDH: found -> CALL SXM542; missed -> ERR,2; redisplay |
| D4 | ind 88 (roll-up)? (line 116) | yes -> locate next batch, ES# = SXSBCH, redisplay |
| D5 | ind 89 (roll-down)? (line 127) | yes -> locate previous batch, ES# = SXSBCH, redisplay |
| D6 | ES# = 0? (line 140) | yes -> ERR,1, redisplay |
| D7 | GETREC: CHAIN SXMSDH hit? (line 270) | miss -> blank detail + ERR,2, redisplay; hit -> build detail |
| D8 | CHAIN SXMECA miss AND SXEASF = 'N'? (lines 150-156) | yes -> ERR,6, redisplay |
| D9 | any SXMSDD line with SXDSTS = 'C'? (lines 161-179) | yes -> ERR,3, redisplay |
| D10 | NKG -- F7 not pressed? (line 193) | yes -> redisplay (Enter path ends) |
| D11 | SXSSTS = 'S'? (line 199) | no -> ERR,4, redisplay |
| D12 | per line: SXDSTS = 'V' already? (line 210) | yes -> skip; no -> set 'V' + audit + UPDAT |
| D13 | CHAIN SXMEAP by SXDAP#: found or missed? (line 217) | found -> nothing; missed -> app 'A' update + SXMESJ cleanup (miss branch, see 23.2) |
| D14 | in cleanup: session SXSBT# = ES#? (line 239) | yes -> also zero SXSBT#/SXSTD# |

## 7. State Transitions

**Batch header (SXMSDH.SXSSTS):**

| From | Event | To | Where |
|---|---|---|---|
| S | F7 void (all guards passed) | V | RPG 257-261 |
| any other (incl. V) | F7 | unchanged (ERR,4) | RPG 199-203 |

**Detail lines (SXMSDD.SXDSTS):**

| From | Event | To | Where |
|---|---|---|---|
| C | any | unchanged -- blocks the whole void (ERR,3) | RPG 161-179 |
| V | F7 void | unchanged (skipped) | RPG 210 |
| anything else | F7 void | V (+ audit) | RPG 210-216 |

**Application (SXMEAP.SXESTS) -- as coded:**

| From | Event | To | Where |
|---|---|---|---|
| (chain found) | F7 void | unchanged | RPG 217 (found path does nothing) |
| (chain missed) | F7 void, per line | 'A' if not already 'A' (+ audit), UPDAT issued on unpopulated buffer | RPG 218-224 -- see 23.2 |

**Sessions (SXMESJ) -- as coded (miss branch only):**

| Field | Effect | Where |
|---|---|---|
| SXSSDT / SXSSSD / SXSSED | zeroed, per session of the application | RPG 233-235 |
| SXSUDT / SXSUTI / SXSUID | audit stamp | RPG 236-238 |
| SXSBT# / SXSTD# | zeroed additionally when SXSBT# = voided batch | RPG 239-242 |

No record is ever deleted; there is no reverse (un-void) transition anywhere
in the module.

## 8. Business Rules


# Void Licencee Exam Schedule

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S689 | Version 2.0 (Business View) | December 2026
Programs: SXM631CL (controller) / SXM631 (panel) / SXM631FM (display file)

---

## About This Document

This wiki describes, in business language, how the **Void Licencee Exam
Schedule** function works: what an operator can do with it, what the system
checks, what changes are made, and where the documented behaviour diverges
from what the source code actually does. It is one of four deliverables for
module S689; the companion documents are the User Stories wiki, the ERD and
the Complete Functional Specification (which embeds this document verbatim in
section 8).

Screen field names in this document are the on-screen labels, not the RPG
field names. Where a behaviour cannot be traced from the staged source, the
document states "Unable to determine from source code."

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

Void Licencee Exam Schedule is the screen through which an authorised school
user cancels (voids) an examination schedule batch that has been entered in
error, withdrawn, or superseded.

The screen is a **single-record enquiry-and-void panel**, not a list:

- One "Examination Batch#" box is on the screen at a time.
- Pressing **Enter** (or F3) displays the full detail of that batch: centre,
  date, exam code and description, start/end times, all four tea-break and
  lunch time pairs, schedule status with its description, up to three
  examiners (number, type, name), and the creation/update audit block.
- Pressing **F7 (Cmd 07 = Confirm Void)** after reviewing the detail performs
  the void immediately. There is no separate confirmation prompt: the key on
  which the operator confirms is the key on which the data is changed.

A "void" in this system is a **status change, not a deletion**. The batch
header is marked void, every exam detail line in the batch that is not already
void is marked void, the session records that reference the batch have their
session dates cleared (and, where the session pointed at this batch, the batch
references are removed), and the linked application is reset to "active"
status. No record is deleted anywhere in this module.

The panel also offers:

- **F2 (Cmd 02 = Srch Schedule Batch)**: an interactive batch-search screen
  (a separate program) from which the operator picks a batch by scrolling;
  the chosen batch is returned to this screen and its detail is displayed.
- **F3 (Cmd 03 = View Detail)**: a "display only" call into a separate
  schedule-detail presentation program.
- **F8 / the roll-down key**: move to the next / previous schedule batch in
  sequence without typing its number.

No printed or spooled output is produced by this module, and no batch job is
submitted; everything runs inside the interactive job.

## 2. How to Access This Module

- Menu option **S689** launches controller `SXM631CL`.
- The controller retrieves the signed-on user profile (`RTVUSRPRF`) and calls
  the shared school-user authorization program **SGM580** with user group
  **SCH**, minimum access level **1** and program name **'SXM631'**.
- If SGM580 does not return 'OK', the controller ends and the panel never
  runs. The operator sees SGM580's own error screen (one of: school user does
  not exist, access level below minimum, no access level set, program access
  level needed).
- On success the controller calls the panel program `SXM631` passing the
  internal user number only.
- There is **no batch job** (no SBMJOB, no job queue, no work member): the
  screen, the checks and the updates all happen in the caller's job.

## 3. User Stories

See the companion file `SXM631-User-Stories.md`. In one line each:

- US-01: As an admin I can void a batch by typing its number and confirming with F7.
- US-02: As an admin I can find a batch I do not know the number of, via F2 search.
- US-03: As an admin I can step through neighbouring batches with roll-up / roll-down.
- US-04: As an admin I can read the full schedule detail before I void.
- US-05: As an admin I can see a schedule's examiners, times and audit trail at a glance.
- US-06: As an admin I am blocked from voiding a schedule that has completed exam lines.
- US-07: As an admin I am blocked from voiding a schedule that is not in "scheduled" status.
- US-08: As an admin I am blocked from voiding a fundamental exam schedule.
- US-09: As an auditor I can see who voided each batch, when, from the audit fields.
- US-10: As an admin I never see a batch or perform an action outside my school authorization.

## 4. Business Rules

### BR-01 -- Only authorised school users reach the screen

Access is gated by SGM580 before the panel exists: user group 'SCH', minimum
level 1, program 'SXM631'. Anything SGM580 rejects stops at SGM580's own
screen; this module never sees the user.

### BR-02 -- The screen holds exactly one batch at a time

There is one "Examination Batch#" input box and no subfile. Every action
(search, roll, detail, void) operates on that single batch number.

### BR-03 -- The batch number may be typed or searched

The operator may type a number in the box, or press F2 to open the Exam
Schedule Batch Search screen (program SXM558, a separate module) and pick a
batch there. The search program returns the chosen batch number to this
screen, which then displays that batch's detail.

### BR-04 -- A batch that does not exist is refused

If the batch number is blank/zero when the operator presses Enter, the
message "Examination Schedule Batch# cannot be blank !" appears. If the number
is non-zero but no schedule header record exists for it, the message
"Examination Schedule Batch# not exist, please check!" appears and the box is
highlighted. In both cases nothing else happens; the operator re-enters.

### BR-05 -- F3 View Detail is display only

F3 requires a non-zero batch number (otherwise the blank message of BR-04).
When the batch exists, the panel calls the schedule-detail program SXM542
with the batch number and a set of presentation parameters; the source comment
marks this call "Display Only". SXM542's source is not staged, so the exact
content of the display it produces is "Unable to determine from source
code." When the batch does not exist, F3 behaves like BR-04 (not-exist
message).

### BR-06 -- Roll-up and roll-down walk the batch sequence

- Roll-up (F8): the system finds the first schedule batch at or after the
  current number; if the current number is already past the last batch, it
  wraps to the very first batch.
- Roll-down: the system moves to the previous batch in sequence; at the first
  batch it wraps to the last batch.
- In both cases the batch box is filled with the neighbouring batch's number
  and the screen redisplayed. The detail fields are not refreshed by the roll
  keys themselves; the operator then presses Enter (or F3) to load the detail.
- Note the shared family quirk: the roll-down wrap-to-last is done by seeking
  above *HIVAL, so the "previous of the first" becomes the highest batch.

### BR-07 -- Detail display is assembled from seven lookups, all silent

On Enter (or after an F2 search) the detail panel is built from:

| Panel area | Source |
|---|---|
| Centre number + name | centre master (SFCMST) by the batch's centre number |
| Exam code + description | exam master (SGMEXM) by the batch's exam number |
| Schedule date | batch header date, converted YMD to DMY for display |
| Schedule status + description | header status letter + code-description table (TBLFLD, type 'SXSSTS') |
| Start/end time, tea-break 1/2, lunch | header time fields |
| Examiner 1-3 number and type | examiner reference (SXMENR) |
| Examiner 1-3 name | trainer master (SXMTCH) when examiner type is '0', otherwise teacher master (STCMST); the full name is built by the shared name-concatenation program SST508 |
| Created by / date / time | header creation fields + user master (SCHUSR) for the name |
| Updated by / date / time | header update fields + user master (SCHUSR) for the name |

A failed lookup is never reported: the relevant panel area simply stays blank
or zero. The operator cannot distinguish "not set" from "lookup failed".

### BR-08 -- Fundamental exam schedules are refused when their exam is not in the fundamental list

Before any void can proceed, the batch's exam number is looked up in the
fundamental-exam master (SXMECA). When that lookup **fails** and the batch
header's flag field (SXEASF) equals 'N', the panel is refused with "Fundamental
Exam Schedule is not allowd to 'VOID' !" (sic).

Documented reading: a schedule whose exam is a fundamental exam is protected
from voiding. Traceable source reading: the refusal fires exactly when the
exam is **not** found in SXMECA **and** SXEASF = 'N' -- which, read literally,
refuses schedules whose exam is not in the fundamental list. The condition and
the message text are at odds; the business meaning of the SXEASF flag value 'N'
cannot be resolved from this source alone. See section 11.

### BR-09 -- A batch with any completed exam line cannot be voided

Every exam detail line in the batch is scanned. If **any** line carries status
'C' (completed), the panel shows "Schedule had been updated, Void is not
allowed !" and stops. The message text ("had been updated") does not describe
the actual test ("a completed line exists"); operators should understand the
real rule as "voiding is refused once any exam in the batch has been
completed".

### BR-10 -- Only a schedule in 'S' status can be voided

At the moment F7 is pressed, the batch header status must be 'S' (the
scheduled/valid state). Any other status -- including an already-voided
batch -- is refused with "Schedule had been Completed/Voided, Void not
allowed!". This is the rule that makes a second void a no-op refusal.

### BR-11 -- Voiding is a status change, never a deletion

On a successful F7 void:

1. Every exam detail line in the batch whose status is not already 'V' is set
   to 'V' (void) and updated.
2. The batch header status is set to 'V' and updated.

No record in any file is deleted.

### BR-12 -- The void has no confirmation prompt

After the operator has loaded the detail (Enter or F3), pressing F7 performs
the void immediately -- there is no "are you sure" prompt and no summary of
what will change. The screen legend "Cmd 07 = Confirm Void" is the only
warning the operator gets. (Pressing Enter **without** F7 only redisplay the
detail.)

### BR-13 -- Every record touched by a void is audited

Each detail line that is voided, the header that is voided, and the
application/session records that are reset all receive the voiding operator's
user number, the current date and the current time, written into that record's
"updated by/date/time" fields. The header's previous audit values become the
only memory of who changed it before the void.

### BR-14 -- Session records for the batch's application are cleaned up

For each voided detail line the system looks at the linked application:
it searches the session records (SXMESJ) for that application and, for each
session found, zeroes the session's three date fields (session start /
scheduled / end) and stamps the audit fields. When the session record's batch
reference equals the voided batch, the session's start-batch and batch
references are also cleared, releasing the batch from that session.

**Important source finding:** this cleanup block sits in the branch that runs
only when the application lookup **fails** (see BR-15), so the cleanup
practically runs against the wrong (or missing) application context. See
section 11 for the assessment.

### BR-15 -- The linked application is reset to 'A' -- but only when the lookup misses

When, for a voided detail line, the lookup of the linked application record
(SXMEAP) **fails**, the code:

- sets the application status to 'A' (active) with audit fields and issues an
  update of the application record, and
- runs the SXMESJ session cleanup of BR-14.

When the application lookup **succeeds** (the normal case: the application
exists), nothing is done to the application at all. Because an update issued
after a failed lookup acts on a buffer that was not populated from the
application file, the practical effect of this block is "Unable to determine
from source code"; it is assessed as a probable indicator-inversion defect
(see section 11). The business intent is clear from the layout: a voided
batch should release its application back to 'A'.

### BR-16 -- After a successful void the program ends

There is no redisplay after the void. Control falls to the program end and
the operator returns to the menu. There is no "voided successfully" message.

### BR-17 -- Examiner names depend on the examiner type

For each of the three examiner positions: the number and type come from the
examiner reference (SXMENR) by the stored examiner number; if that reference
is missing, the position shows zero and blank. The name is then built from:

- trainer master (SXMTCH) when the type is '0' (a trainee/trainer record), or
- teacher master (STCMST) for any other type,

with the first/middle/last-name parts concatenated by SST508 into a 40-char
name. A missing trainer/teacher record leaves the name blank.

**Source defect:** for examiner position 2 the name is written into the
examiner-1 name field in both branches (a copy-paste of the examiner-1 code),
so examiner 2's name overwrites examiner 1's and the examiner-2 name field is
always blank. Examiner 3 is coded correctly.

### BR-18 -- The status letter is translated by the code-description table

The schedule status letter shown in red on the panel is paired with a
description looked up in TBLFLD under type 'SXSSTS' and the status value. A
missing table row leaves the description blank. The set of possible status
letters is defined in that table, not in this program.

### BR-19 -- Creator and updater names come from the user master

The "Created By" and "Updated By" names are looked up in the school-user
master (SCHUSR) by the user numbers stored on the header. A missing user
record (e.g. a user since deleted) leaves the name blank; the number still
shows.

### BR-20 -- Errors redisplay, never abort

Every check failure writes its message to the red message line (row 20) and
highlights the batch number box (reverse image + pointer). The screen is then
redisplayed for correction. There is no message queue, no monitor and no
escape handling: the only messages an operator ever sees are these six.

### BR-21 -- The per-keystroke school-authority re-check is disabled in code

Both places where the code would re-check the operator's authority for this
specific school (chain SCHUAL by user number + centre number, message 05
"You are not authorised to access this school.") are **commented out**, and
the CHUAL authority file is commented out of the F-spec. The only effective
gate is the SGM580 entry check of BR-01. See section 11.

### BR-22 -- Everything is in-job; nothing is spooled or submitted

No SBMJOB, no MSGJOBQ, no print file use beyond the DDS PRINT attribute
(operator screen copies only), no data areas, no OVRDBF. A mid-void failure
(e.g. an escape from an UPDATE) therefore takes down the interactive job with
no recovery path.

### BR-23 -- Screen date and time are the system values

The panel header shows the current date with century (DATE10, displayed
DD/MM/YYYY) and the current time as captured at program start (the DDS TIME
attribute renders the actual terminal time). The audit dates written by the
void use the same day's date converted to YMD and the start-of-pass time.

### BR-24 -- F1 is the only exit key

F1 (Cmd 01 = Return) ends the program back to the menu. F7-void success also
ends the program (BR-16). There is no cancel key and no in-panel help.

## 5. Process Flow

```mermaid
flowchart TD
  A[Enter S689 menu option] --> B[SGM580 authorization SCH min 1 program SXM631]
  B -->|not OK| B1[SGM580 error screen, panel never runs]
  B -->|OK| C[Panel: batch# box, date/time header]
  C --> D{operator key}
  D -->|F1 Cmd 01| Z[Return to menu]
  D -->|F2 Cmd 02| E[SXM558 batch search, chosen batch returned]
  E --> G[Load detail: header + 7 lookups]
  D -->|F8 roll-up| F1[Next batch number, redisplay]
  D -->|roll-down key| F2[Previous batch number, redisplay]
  F1 --> C
  F2 --> C
  D -->|F3 Cmd 03| H[Batch zero check]
  H -->|exists| H2[CALL SXM542 display only]
  H -->|not found| H3[not exist message, redisplay]
  H2 --> C
  H3 --> C
  D -->|Enter| G
  G --> I[Exam in SXMECA check]
  I -->|no AND flag N| J[ERR 06 fundamental schedule, redisplay]
  I -->|yes OR flag not N| K[Detail status C scan]
  J --> C
  K -->|line C found| L[ERR 03 completed, redisplay]
  L --> C
  K -->|no C lines| M[F7 pressed check]
  M -->|no| C
  M -->|yes F7 Cmd 07| N[Header status S check]
  N -->|no| O[ERR 04 completed or voided, redisplay]
  O --> C
  N -->|yes| P[Void loop: each detail not V set to V + audit]
  P --> Q[Application lookup by detail app number]
  Q -->|lookup failed branch| R[App status set A + SXMESJ session dates zeroed, batch refs cleared]
  Q -->|lookup found| S[No application change on this path]
  R --> T[Header status V + audit, update]
  S --> T
  T --> Z2[Program ends, back to menu]
```

## 6. Validation Rules

| # | Test | Failure | On-screen effect |
|---|---|---|---|
| V0 | SGM580 ('SCH', min 1, 'SXM631') returns 'OK' | controller exits | SGM580's own screen |
| V1 | Batch# non-zero on Enter or F3 | ERR,1 "cannot be blank !" | red message row 20, batch box highlighted, redisplay |
| V2 | Batch# exists in SXMSDH (Enter path via GETREC) | ERR,2 "not exist, please check!" | same presentation |
| V3 | Batch# exists in SXMSDH (F3 path) | ERR,2 | same presentation |
| V4 | Exam number found in SXMECA **or** header flag SXEASF not 'N' | ERR,6 "Fundamental Exam Schedule is not allowd to 'VOID' !" | same presentation |
| V5 | No detail line with status 'C' | ERR,3 "Schedule had been updated, Void is not allowed !" | same presentation |
| V6 | (disabled) operator authorised for the centre -- commented out | ERR,5 never raised | none |
| V7 | Header status = 'S' at F7 | ERR,4 "Schedule had been Completed/Voided, Void not allowed!" | same presentation |

All failures redisplay the panel; none abort the job.

## 7. Data Entities

| Entity | File | Role in this module |
|---|---|---|
| Exam schedule batch header | SXMSDH | read on every action; **written on void** (status 'V' + audit). Key: batch number |
| Exam schedule detail | SXMSDD | scanned for 'C' lines; **written on void** (status 'V' + audit). Key: batch number |
| Exam application | SXMEAP | looked up by the detail's application number; **update issued in the lookup-failed branch only** (status 'A' + audit) |
| Exam session | SXMESJ | searched by the detail's application number in the lookup-failed branch; **written** (session dates zeroed, audit, batch refs cleared when matching) |
| Fundamental exam master | SXMECA | existence check by exam number (ERR,6 gate) |
| Exam master | SGMEXM | exam code + description for display |
| Centre/franchise master | SFCMST | centre name for display |
| Examiner reference | SXMENR | examiner number/type for display |
| Trainer master | SXMTCH | examiner name when type '0' |
| Teacher master | STCMST | examiner name for other types |
| Code-description table | TBLFLD | status letter -> description (type 'SXSSTS') |
| School user master | SCHUSR | creator/updater names; also examiner-name source for SST508 |
| Menu control | MENUCTL | panel captions (centre text, screen name) |
| School user authority | SCHUAL | **commented out** -- former per-keystroke authority check |
| CHUAL | -- | **commented out** of the F-spec (authority check disabled) |

## 8. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 (from CLP) | CALL | in: 'SCH', AS/400 user id, min level 1, program 'SXM631'; out: internal user number, user level, 'OK'/'NO', store number, special level |
| SXM558 | CALL | in: batch number (by reference, pre-zeroed). Interactive batch-search panel; returns the chosen batch number into the parameter |
| SXM542 | CALL | in: batch number, report time (20), from-date (80), to-date (80), base number (30), option (1), exam type (1). "Display Only" per source comment; **source not staged**, output unknown |
| DATE10 | CALL | out: system date with century (panel date), system time (audit time) |
| DAT507 | CALL | date format conversion: DMY to YMD once at start-up; YMD to DMY for the three displayed dates (schedule, created, updated) |
| SST508 | CALL | builds a 40-char full name from first/middle/last name parts (up to three calls per detail display) |
| SXMSDH / SXMSDD / SXMEAP / SXMESJ | file I/O | the four updatable files; void updates only |
| Everything else | file CHAIN | read-only lookups |

No job submission, no job queue, no message queue, no data area, no OVRDBF,
no member services, no FTP/OLE/mail.

## 9. Security and Authorization

- **Entry gate**: SGM580, user group 'SCH', minimum access level **1**,
  program name **'SXM631'** -- the program actually called, so there is no
  PRGNM cross-naming quirk in this controller (contrast the family exceptions
  SGM664CL->'SWS556' and the IU family's GETUSR/USRGRP=EDU pattern).
- **Effective scope**: a single user number. The batch number is **free
  entry** -- any user who passes SGM580 can type any batch number that exists
  in SXMSDH, in any school. The per-keystroke re-check that would restrict
  voiding to the user's own school (SCHUAL chain by user + centre, ERR,5) is
  **commented out**, as is the CHUAL file definition.
- **Object authority** on SXM631/SXM631CL/SXM631FM is the only remaining
  protection on the direct-call path.
- **Data protection**: status rules (BR-09, BR-10, BR-08) are the substantive
  guard; there is no "are you sure" prompt (BR-12) and no post-void
  confirmation (BR-16).
- Calling `SXM631` directly (bypassing the controller) would run with
  INNUMB = 0: every void audit would then record user 0, and the (disabled)
  authority check would be the only thing that could have stopped it.

## 10. Error Messages

| No | Text (as in source) | Raised when | Status |
|---|---|---|---|
| 01 | Examination Schedule Batch# cannot be blank ! | Enter or F3 with a zero/blank batch | active |
| 02 | Examination Schedule Batch# not exist, please check! | typed batch has no header record (Enter or F3) | active |
| 03 | Schedule had been updated, Void is not allowed ! | at least one detail line has status 'C' | active (text does not match the test, see BR-09) |
| 04 | Schedule had been Completed/Voided, Void not allowed! | header status not 'S' at F7 | active |
| 05 | You are not authorised to access this school. | SCHUAL authority failure | **dead** -- both reference points are commented out |
| 06 | Fundamental Exam Schedule is not allowd to 'VOID' ! | exam not in SXMECA and header flag 'N' | active (condition/message mismatch, see BR-08; "allowd" typo is in the source) |

All six are in-program E-list messages presented on the red row-20 line with
the batch box highlighted; none are queued or monitored.

## 11. Known Gaps and Business Risks

1. **Application/session cleanup runs in the wrong branch (probable defect).**
   The block that resets the linked application to 'A' and zeroes the
   SXMESJ session dates (BR-14/BR-15) is inside the `N86` DO group -- i.e. it
   executes only when the application chain **misses**. When the application
   exists (the normal case) nothing is done to it or to the sessions. Inside
   the miss branch the update is issued against a buffer that was not
   populated from SXMEAP, so the practical runtime effect (silent failure,
   error message, or update of stale contents) is "Unable to determine from
   source code". The business consequence: after a normal void the
   application and its sessions are **not** released/cleaned as the layout
   intends.
2. **Examiner-2 name overwrites examiner-1 (defect).** In the detail
   display, both the '0'-type and the non-'0'-type branches for examiner 2
   write the computed name into the examiner-1 name field. Examiner 1's name
   is replaced by examiner 2's; examiner 2's own field is never filled; if
   examiner 2's lookup misses, examiner 1's field is blanked. Examiner 3 is
   coded correctly.
3. **Fundamental-exam gate condition vs message.** ERR,6 ("Fundamental Exam
   Schedule is not allowd to 'VOID'") fires when the exam is **not** in
   SXMECA and the header flag is 'N'. Read literally this refuses
   non-fundamental schedules; the intent was presumably the opposite. The
   true meaning of SXEASF 'N' and of SXMECA's role is "Unable to determine
   from source code" from this module alone.
4. **No school scoping.** With the SCHUAL re-check commented out, any
   authorised user can void any school's batch by number (or via F2 search,
   which lists all batches).
5. **No confirmation step.** F7 both confirms and commits (BR-12). A single
   mis-key on a batch loaded with Enter voids the batch immediately, with no
   success message afterwards (BR-16).
6. **Message 03 misleads.** "Schedule had been updated" does not describe the
   real condition (a completed detail line), so operators cannot tell from
   the message which line blocks the void.
7. **No error containment.** No MONITOR in CLP or RPG; an escape during a
   void update (e.g. record lock, F5407 from the application update in the
   miss branch) ends the job mid-void: some details may already be 'V' while
   the header is not, leaving the batch in a half-voided state that is then
   refused by BR-10 (status not 'S') and cannot be re-voided from this
   screen.
8. **Dead code.** Message 05 and both SCHUAL blocks are dead; the CHUAL
   F-spec is commented out; several display fields in GETREC are computed
   but the examiner-2 name field is unreachable (see 2).

## 12. Considerations for Modernisation

- Re-enable (or replace) the school-authority check as a row-level gate, and
  make the batch number listable only within the user's scope.
- Fix the application/session cleanup to run on the chain-**found** path, and
  make the whole void (details + application + sessions + header) a single
  unit of work with commit control, so a failure cannot leave a half-voided
  batch.
- Add a confirmation prompt between "detail loaded" and "void executed", and
  a success message with the batch number after the void.
- Correct the examiner-2 name field writes and the ERR,03/ERR,06 text to
  match the actual tests.
- Replace free-entry batch numbers with an in-panel list restricted to
  status-'S' batches, and surface the blocking detail line when ERR,03 fires.
- Remove the dead message 05 / SCHUAL code or restore it, so the source tells
  the truth about the security model.

## 13. Modification History

| Date | Author | Note (from source) |
|---|---|---|
| 22/02/2011 | TeeCH | Program created: "Allow Voiding of Licencee examination schedule" (RPG header) |
| 22/02/2011 11:19 | TEECH | Display file last saved (WDS timestamp line 1) |
| 91/05/15 09:42 | VINCENT | Earlier DSPF save (timestamp line 2) |
| -- | QPGMR | Earlier DSPF save, REL-R08M00 (timestamp line 3) |
| n/a | n/a | SCHUAL authority blocks and CHUAL F-spec present but commented out; no dated change note explains when or why. |

No col-7 `-` comment lines exist in SXM631.RPG; all 137 comment lines use
col-7 `*`. The commented-out authority blocks (RPG lines 78-84 and 185-191)
are the only superseded logic visible in the source.

## 9. User Stories

# Void Licencee Exam Schedule

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S689 | Version 2.0 (Business View) | December 2026
Programs: SXM631CL (controller) / SXM631 (panel) / SXM631FM (display file)

---

## About This Document

This document expresses, in business language, what an operator can achieve
with the Void Licencee Exam Schedule screen (menu S689) and why. It is one of
four deliverables for module S689 and is embedded verbatim in section 9 of the
Complete Functional Specification. Each story is traceable to the staged
source of SXM631CL / SXM631 / SXM631FM; where behaviour depends on a program
that is not staged, the story says so instead of guessing.

## Metadata

| Item | Value |
|---|---|
| Module | S689 -- Void Licencee Exam Schedule |
| Menu option | S689 (controller SXM631CL) |
| Panel program | SXM631 (OPM RPG, 540 lines) |
| Display file | SXM631FM (single record SCRN1, 24x80) |
| Primary actor | Authorised school admin user (SGM580 'SCH', level 1+) |
| Secondary actors | Auditor (reads audit fields), Exam scheduling admin (creates/edits batches elsewhere) |
| Data changed | SXMSDH (header status), SXMSDD (detail statuses), SXMEAP / SXMESJ (intended release, currently restricted -- see US-07 notes) |
| Frequency | Occasional corrective action; low volume |
| Batch job | None -- all in-job |

## Story Map Overview

| Epic | Stories |
|---|---|
| E1 -- Getting to the right batch | US-01, US-02, US-03 |
| E2 -- Understanding the batch before acting | US-04, US-05 |
| E3 -- Voids that cannot happen (protective) | US-06, US-07, US-08 |
| E4 -- Voids that do happen (the action) | US-09, US-10 |
| E5 -- Trust and safety | US-11 |

## Epic E1 -- Getting to the right batch

### US-01 -- Find a batch I know the number of

As a school admin, I type the examination batch number into the batch box and
press Enter, so that I can see its full schedule detail and decide whether to
void it.

Acceptance criteria:

- Given a valid batch number, when I press Enter, then the detail panel is
  filled with the batch's centre, date, exam, times, status and audit block.
- Given a blank batch number, when I press Enter, then the message
  "Examination Schedule Batch# cannot be blank !" is shown and nothing is
  loaded.
- Given a number with no matching schedule, when I press Enter, then the
  message "Examination Schedule Batch# not exist, please check!" is shown and
  the batch box is highlighted.

Source basis: RPG lines 138-161 (blank check), GETREC subroutine lines 268-530
(chain + miss handling).

### US-02 -- Find a batch I do not know the number of

As a school admin, I press F2 (Cmd 02 = Srch Schedule Batch), so that I can
search the schedule batches in the interactive batch-search screen (SXM558),
pick the batch I want, and have its detail appear on this screen.

Acceptance criteria:

- When I press F2, the batch-search screen opens with my batch box cleared.
- When I select a batch there and return, its detail is loaded and displayed
  here as if I had typed its number.
- The search screen lists batches in scrollable sequence and accepts a date
  range, per its own module (SXM558, staged separately).

Source basis: RPG lines 66-71 (F2: clear ES#, CALL SXM558 with the batch
parameter by reference), then fall-through to the detail-load path; SXM558.RPG
staged (PLIST PARM ES#, subfile selection, returns chosen batch).

### US-03 -- Step through neighbouring batches

As a school admin, I use the roll-up and roll-down keys, so that I can walk
the schedule batches in sequence without typing each number.

Acceptance criteria:

- Roll-up loads the batch after the current one; past the last batch it wraps
  to the first.
- Roll-down loads the batch before the current one; at the first batch it
  wraps to the last.
- The batch box is updated to the neighbouring batch's number; I then press
  Enter to load its detail.

Source basis: RPG lines 116-136 (indicators 88/89; SETLL/SETGT on SXMSDH;
ES# = SXSBCH of the located record).

## Epic E2 -- Understanding the batch before acting

### US-04 -- See the whole schedule at a glance

As a school admin, I want the detail panel to show the centre and its name,
the schedule date, the exam code and description, the start/end time, both
tea-break and the lunch time pairs, and the schedule status with a readable
description, so that I can confirm this is the right batch before voiding.

Acceptance criteria:

- All of the above appear for a valid batch.
- If a lookup (centre name, exam description, status description, user name)
  cannot be resolved, the corresponding area is left blank rather than
  raising an error.
- Schedule and audit dates are shown as DD/MM/YYYY; times as H:MM.

Source basis: GETREC (RPG lines 268-476): CHAIN SXMSDH, SFCMST, SGMEXM,
TBLFLD, SCHUSR; DAT507 YMD-to-DMY conversions for the three displayed dates.

### US-05 -- See who was assigned to examine

As a school admin, I want the three examiner positions to show each examiner's
number, type and full name, so that I can tell whether the batch has been
staffed and by whom.

Acceptance criteria:

- Each examiner position shows number and type from the examiner reference; a
  missing reference shows zero/blank.
- The name is the trainer's name when the type is '0', otherwise the
  teacher's name, built from first/middle/last parts.
- A missing trainer or teacher record leaves the name blank.
- **Known defect:** the examiner-2 name is written into the examiner-1 name
  field, so examiner 1's name is overwritten and the examiner-2 name line is
  always blank (examiner 3 is correct).

Source basis: RPG lines 326-447 (per-examiner SXMENR chain, SXMTCH vs STCMST
branch, SST508 name build; EXNER1/EXNER2 mix-up at lines 389/392).

## Epic E3 -- Voids that cannot happen (protective)

### US-06 -- Have a completed schedule refused

As a school admin, when I try to void a batch in which any exam line is
already completed, I want to be stopped with a clear message, so that
completed examination results cannot be wiped by a void.

Acceptance criteria:

- If at least one detail line has status 'C', the message "Schedule had been
  updated, Void is not allowed !" appears and nothing is changed.
- If no line is completed, processing continues toward the void.
- **Gap:** the message text does not name the real condition and does not
  identify the blocking line; the operator must find it separately.

Source basis: RPG lines 161-179 (SETLL SXMSDD by batch, READE loop, SXDSTS
' C' test, ERR,3).

### US-07 -- Have an already-voided or non-scheduled batch refused

As a school admin, when I try to void a batch whose status is not 'S', I want
the system to refuse, so that a batch cannot be voided twice or voided from a
state that is not a valid starting point.

Acceptance criteria:

- Header status 'S': the void proceeds.
- Any other status (including 'V'): "Schedule had been Completed/Voided, Void
  not allowed!" appears and nothing is changed.

Source basis: RPG lines 199-203 (SXSSTS IFNE 'S' -> ERR,4).

### US-08 -- Have a fundamental exam schedule protected

As an exam administrator, I do not want fundamental exam schedules to be
voided from this screen, so that the fundamental exam programme stays intact.

Acceptance criteria (as coded):

- When the batch's exam is not found in the fundamental-exam master (SXMECA)
  **and** the batch header's flag is 'N', the message "Fundamental Exam
  Schedule is not allowd to 'VOID' !" appears and nothing is changed.
- **Gap:** the coded condition (exam NOT in the fundamental list) and the
  message (fundamental schedules are protected) describe opposite situations;
  the true business intent and the meaning of flag value 'N' are "Unable to
  determine from source code."

Source basis: RPG lines 148-157 (CHAIN SXMECA by exam number, N86 branch,
SXEASF IFEQ 'N' -> ERR,6); comment at line 148 references an additional
SXMEAP status condition that is no longer coded.

## Epic E4 -- Voids that do happen (the action)

### US-09 -- Void a batch in one confirmed action

As a school admin, after I have reviewed the batch detail I press F7
(Cmd 07 = Confirm Void), so that the batch and all its lines are marked void
in one action, each stamped with my user number, date and time.

Acceptance criteria:

- The batch header status becomes 'V'.
- Every detail line that was not already 'V' becomes 'V'.
- Each changed record's update user/date/time fields carry my number, the
  current date and the current time.
- Pressing Enter **without** F7 never changes anything -- it only redisplay
  the detail.

Source basis: RPG lines 193 (NKG redisplay) and 199-261 (void loop, detail
updates, header update).

### US-10 -- Have the batch's application and sessions released

As a school admin, when I void a batch I expect the linked application to be
reset to active ('A') and the session records for that application to have
their session dates cleared (and the batch references removed where the
session pointed at this batch), so that the capacity is freed for a re-entry.

Acceptance criteria (as intended by the layout):

- The linked application's status is set back to 'A' with an audit stamp.
- Each session record for the application has its three session date fields
  zeroed with an audit stamp.
- Where the session's batch reference equals the voided batch, the batch
  references are cleared.
- **Defect as coded:** this cleanup sits in the branch that runs only when the
  application lookup fails, so in the normal case (application exists) it
  does not run at all; inside the miss branch the update acts on a buffer not
  populated from the application file, whose practical effect is "Unable to
  determine from source code."

Source basis: RPG lines 217-250 (SXMEAP chain, N86 block: SXESTS 'A' update,
SXMESJ SETLL/READE zeroing of SXSSDT/SXSSSD/SXSSED, SXSTD#/SXSBT# clearing).

## Epic E5 -- Trust and safety

### US-11 -- Stay inside my authority and know what happened

As a school admin (and as an auditor), I am only able to reach this screen
within my school-user authorization, and every change I make is stamped with
my identity, so that voids are attributable.

Acceptance criteria:

- The entry check is SGM580 with user group 'SCH', minimum level 1, program
  'SXM631'; failure stops before the panel exists.
- Every record written by a void carries the acting user's number, date and
  time.
- **Gap:** the per-keystroke re-check of authority for the specific school
  (SCHUAL by user + centre, message 05 "You are not authorised to access
  this school.") is commented out in the source; as shipped, any authorised
  user may void any batch number of any school. There is also no confirmation
  prompt before the F7 void and no success message after it.

Source basis: CLP lines 20-23 (SGM580 call, CANCOD test); RPG lines 78-84 and
185-191 (commented-out SCHUAL blocks); F-spec line 21 (CHUAL commented out);
RPG lines 211-261 (audit stamps).

## Traceability

| Story | Screen / key | Source location (SXM631.RPG unless noted) |
|---|---|---|
| US-01 | batch box + Enter | 138-161, GETREC 268-530 |
| US-02 | F2 (Cmd 02) | 66-71; SXM558.RPG (staged) |
| US-03 | roll-up / roll-down | 116-136 (ind 88/89) |
| US-04 | Enter detail | GETREC 270-476 |
| US-05 | Enter detail (examiners) | 326-447 |
| US-06 | Enter/F7 (detail scan) | 161-179 |
| US-07 | F7 (Cmd 07) | 199-203 |
| US-08 | Enter (pre-void gate) | 148-157 |
| US-09 | F7 (Cmd 07) | 193, 199-261 |
| US-10 | F7 (Cmd 07) | 217-250 |
| US-11 | entry + all writes | CLP 20-29; RPG 78-84, 185-191, 211-261 |

## 9A. Embedded ERD (Business View)

# Void Licencee Exam Schedule

## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S689 | Version 2.0 (Business View) | December 2026
Programs: SXM631CL (controller) / SXM631 (panel) / SXM631FM (display file)

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

Void Licencee Exam Schedule reads one core aggregate -- an **exam schedule
batch** (header SXMSDH + its detail lines SXMSDD) -- plus the masters that
explain it, and writes void status into that aggregate and, by design, into
the application and session entities attached to it.

| Group | Entities |
|---|---|
| Core aggregate (written by void) | SXMSDH (batch header), SXMSDD (batch details) |
| Release targets (intended writes) | SXMEAP (exam application), SXMESJ (exam sessions) |
| Exam masters | SGMEXM (exam master), SXMECA (fundamental exam master) |
| People masters | SCHUSR (school user), SXMENR (examiner reference), SXMTCH (trainer), STCMST (teacher) |
| Text / caption | TBLFLD (code descriptions), MENUCTL (screen captions) |
| Authorization (via SGM580) | MENUPRF (profile), SCHUAL (user access level), SCHPAL (program access level) |
| Helper programs (not entities) | SXM558 (batch search), SXM542 (display only, not staged) |

## 2. ERD Diagram

### Figure 4 -- Entity Relationship Diagram

```mermaid
erDiagram
    SXMSDH ||--o{ SXMSDD : "one batch has many detail lines"
    SXMEAP ||--o{ SXMSDD : "one application has many detail lines"
    SXMEAP ||--o{ SXMESJ : "one application appears in many sessions"
    SGMEXM ||--o{ SXMSDH : "exam code of the batch"
    SFCMST ||--o{ SXMSDH : "centre of the batch"
    SXMECA ||--o{ SXMSDH : "fundamental exam existence gate"
    SCHUSR ||--o{ SXMSDH : "creator and updater user"
    SXMENR ||--o{ SXMSDH : "up to three examiner references"
    SXMTCH ||--o| SXMENR : "trainer name when examiner type is 0"
    STCMST ||--o| SXMENR : "teacher name for other examiner types"
    TBLFLD ||--o| SXMSDH : "status letter description"
    MENUPRF ||--o| SCHUAL : "profile to access levels"
    SCHUSR ||--o| SCHUAL : "school user to access levels"
    SCHPAL ||--o| MENUPRF : "program access level per profile"

    SXMSDH {
        SXSBCH "batch number, key"
        SXSSTS "status, S scheduled, V void"
        SXSSTR "centre number"
        SXSDTE "schedule date, YMD"
        SXEXMN "exam number"
        SXEASF "flag, N value gates the fundamental check"
        SXHCID "created by user"
        SXHUID "updated by user"
        SXHUDT "updated date, YMD"
        SXHUTI "updated time"
    }
    SXMSDD {
        SXSBCH "batch number, key part 1"
        SXDSTS "status, C completed, V void"
        "SXDAP#" "application number, key part 2"
        SXDUDT "updated date, YMD"
        SXDUID "updated by user"
    }
    SXMEAP {
        "SXDAP#" "application number, key"
        SXESTS "status, A active, S and other values"
        SXEUDT "updated date, YMD"
        SXEUID "updated by user"
    }
    SXMESJ {
        "SXDAP#" "application number, key part"
        "SXSBT#" "session batch reference"
        "SXSTD#" "session start batch reference"
        SXSSDT "session start date, zeroed on cleanup"
        SXSSSD "session scheduled date, zeroed on cleanup"
        SXSSED "session end date, zeroed on cleanup"
    }
    SGMEXM {
        SXNUM "exam number, key"
        SXMSNM "exam code, displayed"
        SXMNAM "exam description, displayed"
    }
    SFCMST {
        FID "centre number, key"
        SFFRDS "centre name, displayed"
    }
    SXMECA {
        EXNUM "exam number, key"
    }
    SCHUSR {
        USRNO "user number, key"
        SCHNAM "user name, displayed"
    }
    SXMENR {
        ENO "examiner number, key"
        SXRTNU "examiner number, displayed"
        SXETTY "examiner type, 0 means trainer"
    }
    SXMTCH {
        TCHNO "trainer number, key"
        SXFNAM "first name part"
        SXLNAM "last name part"
        SXONAM "other name part"
    }
    STCMST {
        TCHNO "teacher number, key"
        STFNAM "first name part"
        STLNAM "last name part"
        STONAM "other name part"
    }
    TBLFLD {
        FLD1 "code type, SXSSTS for status"
        FLD2 "code value"
        TBLDSC "description, displayed"
    }
    MENUCTL {
        CTLCTR "centre caption, row 1"
        CTLSCR "screen caption, row 2"
    }
```

Notes on the diagram: the attribute lists show only the fields this module
touches; full record layouts are "Unable to determine from source code" for
the unstaged files. The MENUCTL self-loop marks it as a caption source used
once per pass, not a data relationship.

## 3. Entity Definitions

### 3.1 EXAM_SCHEDULE_BATCH (SXMSDH) -- written

Header of an examination schedule batch. Key: batch number (SXSBCH). The void
sets status SXSSTS to 'V' and stamps SXHUID / SXHUDT / SXHUTI. Fields read for
display: centre (SXSSTR), date (SXSDTE), exam number (SXEXMN), status
(SXSSTS), the flag SXEASF, the three time pairs (SXSSTI/SXSETI,
SXEB1S/SXEB1E, SXELCS/SXELCE, SXEB2S/SXEB2E), examiners (SXEEM1..3), creator
(SXHCID, SXHCDT, SXHCTI), updater (SXHUID, SXHUDT, SXHUTI).

### 3.2 EXAM_SCHEDULE_DETAIL (SXMSDD) -- written

One exam line within a batch. Key: batch number (plus a line discriminator).
The void scans all lines of the batch for status 'C' (completed -- blocks the
void) and then sets every line whose status is not already 'V' to 'V' with
audit SXDUID / SXDUDT / SXDUTI. Each line carries the application number
SXDAP# used for the (defective-branch) application/session cleanup.

### 3.3 EXAM_APPLICATION (SXMEAP) -- update intended, restricted

The application under which the schedule was entered. The coded intent is to
reset status SXESTS to 'A' (active) with audit on void. As coded, this update
is issued only in the application-chain-miss branch (see 5, note 1).

### 3.4 EXAM_SESSION (SXMESJ) -- update intended, restricted

Session records that reference an application. Intended cleanup on void:
zero SXSSDT / SXSSSD / SXSSED, stamp audit; when the session's batch reference
(SXSBT#) equals the voided batch, also clear SXSBT# and SXSTD#. Coded in the
same chain-miss branch as 3.3.

### 3.5 EXAM_MASTER (SGMEXM)

Keyed exam master; supplies the displayed exam code (SXMSNM) and description
(SXMNAM) by the batch's exam number. A miss leaves both blank.

### 3.6 FUNDAMENTAL_EXAM_MASTER (SXMECA)

Used only for an existence check by exam number (the ERR,06 gate). Its
relationship to the SXEASF flag on SXMSDH is "Unable to determine from source
code."

### 3.7 CENTRE_MASTER (SFCMST)

Centre/franchise master; supplies the centre name (SFFRDS) by the batch's
centre number (SXSSTR). A miss leaves the name blank.

### 3.8 SCHOOL_USER (SCHUSR)

School user master. Supplies creator/updater names (SCHNAM) by user number;
also the profile basis of SGM580 (its own staged copy lists SCHNAM/SCHPAS).
A miss leaves the name blank.

### 3.9 EXAMINER_REFERENCE (SXMENR)

Maps the stored examiner number (SXEEM1..3) to a display number (SXRTNU) and
type (SXETTY). Type '0' selects the trainer master for the name, any other
value the teacher master. A miss shows zero/blank.

### 3.10 TRAINER (SXMTCH) and TEACHER (STCMST)

Name sources for examiners: first/middle/last parts (SXFNAM/SXLNAM/SXONAM and
STFNAM/STLNAM/STONAM) concatenated by SST508 into the 40-char displayed name.

### 3.11 CODE_DESCRIPTION (TBLFLD)

Two-field-keyed description table; queried with FLD1 = 'SXSSTS' and FLD2 = the
status letter to produce the status description shown beside the red status
letter.

### 3.12 MENU_CONTROL (MENUCTL)

Caption file; row 1 supplies the centre caption (CTLCTR) and row 2 the screen
name (CTLSCR), referenced by the display file via REFFLD.

### 3.13 Authorization entities (via SGM580)

MENUPRF (profile to internal user number), SCHUAL (user access levels; the
level of the row with the default flag is compared), SCHPAL (per-program
access level for 'SXM631'; a missing row falls back to the minimum level 1).
These are staged and documented with SGM580; they gate entry only, never the
void path itself (the in-program SCHUAL re-check is commented out).

## 4. Relationship Descriptions

| From | To | Type | How used here |
|---|---|---|---|
| SXMSDH | SXMSDD | 1 to many | SETLL by batch, sequential scan (completed test; void loop) |
| SXMEAP | SXMSDD | 1 to many | detail lines reference the application by SXDAP# |
| SXMEAP | SXMESJ | 1 to many | SETLL by application, READE loop in the session cleanup |
| SGMEXM | SXMSDH | 1 to many | CHAIN by exam number for display |
| SFCMST | SXMSDH | 1 to many | CHAIN by centre number for display |
| SXMECA | SXMSDH | 1 to many (check) | CHAIN by exam number; miss + flag 'N' blocks the void |
| SCHUSR | SXMSDH | 1 to many | CHAIN by creator and updater user numbers |
| SXMENR | SXMSDH | 1 to many (x3) | CHAIN per examiner position |
| SXMTCH | SXMENR | 1 to 1 | name source when examiner type '0' |
| STCMST | SXMENR | 1 to 1 | name source for other examiner types |
| TBLFLD | SXMSDH | many to 1 | CHAIN (type, value) for the status description |
| MENUCTL | panel | 1 to 1 | CHAIN record 1 at start-up |
| MENUPRF/SCHUSR/SCHUAL/SCHPAL | entry | gate | inside SGM580, before the panel runs |

## 5. Key Design Notes

1. **The write set is status-only.** No entity is ever deleted; the void
   toggles letters ('S' to 'V', detail status to 'V', intended 'A' reset) and
   zeroes session date fields. This makes the module reversible in principle
   but not in practice: there is no un-void path in this system, and a
   half-voided batch (some details 'V', header still 'S') is stuck, because
   the completed/voided refusal (BR-10/US-07) then blocks any further action.
2. **The application/session link is the weak point.** The cleanup of SXMEAP
   and SXMESJ is coded in the chain-**miss** branch of the application
   lookup, and the SXMEAP update in that branch acts on a buffer not
   populated from the file. Both the intent (release on void) and the defect
   (wrong branch) are evident from the source; the runtime effect of the
   miss-branch update is "Unable to determine from source code."
3. **The key fan-out is batch number.** SXMSDD is accessed exclusively by
   SETLL on the batch number; there is no other access path in this module,
   which keeps the void loop simple but means every action on a batch reads
   all its lines.
4. **People lookups are display-only and silent.** SCHUSR, SXMENR, SXMTCH,
   STCMST, TBLFLD and SFCMST misses never raise errors; the panel degrades to
   blanks. The examiner-name chain (SXMENR to SXMTCH or STCMST by type '0')
   is the only polymorphic reference in the module.
5. **Authorization entities sit entirely outside the write path.** MENUPRF /
   SCHUSR / SCHUAL / SCHPAL protect entry via SGM580 only; the in-program
   per-keystroke SCHUAL check and the CHUAL file are commented out, so no
   authorization entity participates in the void itself.

## 6. Known Gaps and Migration Notes

- SXMSDH, SXMSDD, SXMEAP, SXMESJ, SXMECA, SGMEXM, SFCMST, SXMENR, SXMTCH are
  **not staged**; all attributes above are inferred from this program's usage
  plus the display file. Real layouts: "Unable to determine from source
  code."
- SXMTCH, SXMENR, SXMESJ, SXMEAP, SXMECA, SXMSDH, SXMSDD, SGMEXM and SFCMST
  may have additional keys/fields used by sibling exam modules; this ERD
  asserts only what SXM631 proves.
- The examiner-2 name defect (EXNER1 written twice) is a presentation defect,
  not a data-model defect: the underlying records are fine.
- For a rebuild: model the void as one unit of work over (SXMSDD rows +
  SXMEAP + SXMESJ rows + SXMSDH), move the application/session cleanup onto
  the chain-found path, and add an explicit status-domain table for SXSSTS /
  SXDSTS / SXESTS whose current values are only partially evidenced here
  ('S', 'V', 'C', 'A' observed).

## 7. Diagram File Index

| Figure | Content | Source |
|---|---|---|
| Figure 4 -- ERD | section 2 of this file | mermaid fenced block (not rendered this pass) |

The Complete Functional Specification embeds this document in section 9A and
repeats the diagram reference in its section 12 (Database Analysis).

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 (Business View) | 2026-12-20 | Generated for S689 from staged sources (SXM631CL_Void_Licencee_Exam_Schedule); ASCII only, mermaid fenced block, unstaged files documented as inference-only. |

## 10. Validation Rules

| # | Test (source) | Failure | On-screen effect |
|---|---|---|---|
| V0 | SGM580 ('SCH', MINLVL 1, PRGNM 'SXM631') returns CANCOD='OK' (CLP line 23) | controller exits at END | SGM580's own error screen; panel never runs |
| V1 | ES# <> 0 on Enter/F3 (RPG 86-90, 140-144) | ERR,1 "Examination Schedule Batch# cannot be blank !" | red row 20, ES# highlighted (ind 21), redisplay |
| V2 | ES# exists in SXMSDH (GETREC line 270; F3 line 92) | ERR,2 "Examination Schedule Batch# not exist, please check!" | same presentation; GETREC also blanks the whole detail |
| V3 | exam not in SXMECA AND SXEASF = 'N' (RPG 150-156) | ERR,6 "Fundamental Exam Schedule is not allowd to 'VOID' !" | same presentation (condition/message mismatch, 23.5) |
| V4 | any SXMSDD.SXDSTS = 'C' (RPG 161-179) | ERR,3 "Schedule had been updated, Void is not allowed !" | same presentation |
| V5 | (disabled) operator authorised for centre -- SCHUAL chain commented out (RPG 78-84, 185-191) | ERR,5 never raised | none |
| V6 | SXSSTS = 'S' at F7 (RPG 199-203) | ERR,4 "Schedule had been Completed/Voided, Void not allowed!" | same presentation |

All failures redisplay the panel; none abort the job. There are no
mandatory-entry fields beyond the batch number, and no field-level format
tests: the display file applies only standard numeric entry checks to ES#.

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Exam schedule batch | SXMSDH row (ES# = SXSBCH) | the unit of work of the screen |
| Exam line in a batch | SXMSDD row | scanned for 'C', voided to 'V' |
| Exam application | SXMEAP row (SXDAP#) | intended 'A' reset on void -- currently miss-branch only |
| Exam session | SXMESJ rows per application | intended date-zeroing -- currently miss-branch only |
| Fundamental exam list | SXMECA existence by exam number | the ERR,6 gate |
| Exam master | SGMEXM (SXMSNM / SXMNAM) | display only |
| Centre | SFCMST (SFFRDS) | display only |
| Examiner | SXMENR + (SXMTCH or STCMST) + SST508 | display only; examiner-2 name defective |
| Status text | TBLFLD (type 'SXSSTS') | display only |
| User identity | INNUMB from SGM580; names from SCHUSR | audit stamps + display |
| Screen captions | MENUCTL rec 1 | start-up only |
| Audit stamp | (user, CURYMD, PTIME) written into 3 field groups | on every voided record |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| SXM631FM | DSPF | CF E WORKSTN | SCRN1 only; the only "output file" (display) |
| MENUCTL | PF (staged) | IF E K DISK, `1 CHAIN` (ind 99) | captions; chain result not consumed |
| SXMSDH | PF/LF (not staged) | UF E K DISK; CHAIN, SETLL, SETGT, READ, READP, **UPDATRX** | batch header -- void target |
| SXMSDD | PF/LF (not staged) | UF E K DISK; SETLL, READE, **UPDAT** | detail lines -- void target |
| SXMEAP | PF/LF (not staged) | UF E K DISK; CHAIN, **UPDAT** (miss branch) | application -- intended release |
| SXMESJ | PF/LF (not staged) | UF E K DISK; SETLL, READE, **UPDATRX** (miss branch) | sessions -- intended cleanup |
| SXMECA | PF (not staged) | IF E K DISK, CHAIN EXMNUM | fundamental-exam existence gate |
| SGMEXM | PF (not staged) | IF E K DISK, CHAIN EXMNUM | exam code/description |
| SFCMST | PF (not staged) | IF E K DISK, CHAIN STRNO | centre name |
| TBLFLD | PF (staged) | IF E K DISK, CHAIN (FLD1, FLD2) | status description |
| SXMENR | PF (not staged) | IF E K DISK, CHAIN ENn (x3) | examiner number/type |
| SXMTCH | PF (not staged) | IF E K DISK, CHAIN EXMNN (x3, type '0' only) | trainer name parts |
| STCMST | PF (staged copy) | IF E K DISK, CHAIN EXMNN (x3, other types) | teacher name parts |
| SCHUSR | PF (staged) | IF E K DISK, CHAIN user no (x2 per display) | creator/updater names |
| CHUAL | -- | **commented out of the F-spec** | former authority file |

### 12.2 Key relationships

See section 9A (embedded ERD). In short: the **batch number** is the hub key
-- it heads the header (SXMSDH), groups the detail lines (SXMSDD), and drives
both roll operations. The detail lines carry the **application number**
(SXDAP#), which links the void outward to the application (SXMEAP) and its
sessions (SXMESJ). Display lookups fan out from the header to the exam
master, centre master, status table, examiner references (then trainer or
teacher), and the user master. Authorization sits entirely outside these
entities (SGM580 + its four files).

### 12.3 Field names inferred from usage (files NOT staged)

Attributes below are what SXM631 uses; the real layouts are "Unable to
determine from source code."

| File | Fields (evidence) |
|---|---|
| SXMSDH | SXSBCH (batch no; loaded into ES# on roll), SXSSTS (1A status 'S'/'V'), SXSSTR (centre no -> STRNO), SXSDTE (8S date, YMD), SXEXMN (exam no -> EXMNUM 60), SXEASF (1A flag; 'N' tested), SXSSTI/SXSETI (4S times), SXEB1S/SXEB1E, SXELCS/SXELCE, SXEB2S/SXEB2E (break times), SXEEM1/2/3 (examiner nos), SXHCID/SXHCTI/SXHCDT (creation), SXHUID/SXHUTI/SXHUDT (update), key: batch no |
| SXMSDD | SXDSTS (1A; 'C' completed, 'V' void), SXDAP# (application no -> CHAIN SXMEAP/SXMESJ), SXDUID/SXDUDT/SXDUTI (update), key: batch no (+line) |
| SXMEAP | SXESTS (1A; 'A' active; 'S' mentioned in the superseded comment at line 148), SXEUID/SXEUDT/SXEUTI (update), key: application no |
| SXMESJ | SXSBT# (session batch ref, compared to ES#), SXSTD# (start batch ref), SXSSDT/SXSSSD/SXSSED (session dates, zeroed), SXSUID/SXSUDT/SXSUTI (update), key: application no |
| SXMECA | exam no (key only -- existence test) |
| SGMEXM | SXMSNM (8A exam code), SXMNAM (40A description), key: exam no |
| SFCMST | SFFRDS (35A centre name), key: centre no |
| SXMENR | SXRTNU (examiner no shown), SXETTY (1A type; '0' = trainer), key: examiner no |
| SXMTCH | SXFNAM/SXLNAM/SXONAM (name parts for SST508), key: trainer no |
| STCMST | STFNAM/STLNAM/STONAM (name parts for SST508), key: teacher no (staged copy: STCNUM) |

Staged layouts that are confirmed: TBLFLD (FLD1/FLD2/TBLDSC), SCHUSR
(SCHNAM), STCMST (STFNAM/STLNAM/STONAM), MENUCTL (CTLCTR/CTLSCR) -- all as
used by this program and consistent with the staged DDS.

## 13. Data Flow

1. Signed-on profile -> SGM580 (MENUPRF/SCHUSR/SCHUAL/SCHPAL) -> INNUMB +
   'OK' (CLP).
2. CLP -> SXM631: INNUMB only.
3. Start-up: MENUCTL rec 1 -> captions; DATE10 -> SCDATE (century date) +
   PTIME; DAT507 DMY->YMD -> CURYMD (the audit date).
4. Every pass: SCRN1 input -> key dispatch (F1/F2/F3/F8/roll-down/Enter/F7).
5. Detail build (GETREC): SXMSDH row + SFCMST + SGMEXM + TBLFLD + SXMENR +
   (SXMTCH or STCMST) + SCHUSR + DAT507 (x3) + SST508 (x3) -> panel fields.
6. Gates: SXMECA existence + SXEASF; SXMSDD 'C' scan; (SCHUAL disabled);
   SXSSTS 'S' test.
7. Void: SXMSDD UPDAT per line ('V' + audit); SXMEAP UPDAT + SXMESJ UPDATRX
   (miss branch only); SXMSDH UPDATRX ('V' + audit).
8. F2: ES# (by reference) out to SXM558, back in as the chosen batch.
9. No other data leaves or enters the job; nothing is spooled.

## 14. User Interface Analysis

A 24x80 green-screen single-record panel (SCRN1, KEEP):

- Row 1: literal 'SXM631' (white) + CTLCTR caption (RI, white) + 'Date:' +
  SCDATE 8Y 0 EDTWRD('  /  /    ') yellow HI at col 71.
- Row 2: title 'Void Licencee Examination Schedule' (RI, white) + CTLSCR
  caption (UL) + 'Time:' + DDS TIME yellow at col 71.
- Row 3: 'Examination Batch#...:' label (white) at 3,8; **ES#** 8Y 0 B
  EDTCDE(Z) at 3,31 -- reverse image + pointer under indicator 21 (the only
  field that is ever highlighted).
- Row 4: 'Date / Centre........:' -- SCHDTE 8Y 0 EDTWRD('  /  /    ') pink at
  4,31; '/' at 4,42; STRNO 3Y 0 EDTCDE(Z) at 4,44; CTRNAM 35A blue at 4,48.
- Row 5: 'Examination Studio...:' -- STDNO 3Y 0 EDTCDE(Z) at 5,31. (The
  on-screen label is "Studio"; the field carries the header's SXSSTD value --
  a legacy label, since the centre name is already shown on row 4.)
- Row 6: 'Examination Code.....:' -- EXAM 8A at 6,31; EXMDSC 40A pink at
  6,40.
- Rows 8-11: schedule start/end (8,31 / 8,64), tea-break 1 (9,31 / 9,64,
  yellow), lunch (10,31 / 10,64), tea-break 2 (11,31 / 11,64, yellow) -- all
  4Y 0 EDTWRD('  :  ').
- Row 12: 'Schedule Batch Status:' -- SCHSTS 1A **red** at 12,31 + STSDSC 35A
  blue at 12,33.
- Rows 13-15: 'Examiner#/Type/Name..:' -- ENn 8Y 0 EDTCDE(Z) turquoise at
  col 31, EXMNN 5Y 0 EDTCDE(Z) at col 40, EXMNTn 1A yellow at col 46,
  EXNERn 30A blue at col 48.
- Rows 16-19: audit block -- CREID (5Y 0 Z) + CRENAM 40A pink, CREDTE
  (EDTWRD) + CRETIM (EDTWRD('  :  :  ')), then the UPD* pair the same.
- Row 20: **ERROR** 60A **red** at 20,11 (MSGLOC(24) means system messages
  go to row 24, keeping row 20 for in-program text).
- Row 22: 'Cmd 01 = Return' (22,2), 'Cmd 02 = Srch Schedule Batch' (22,25),
  'Cmd 03 = View Detail' (22,60) -- all white; row 23 col 25:
  'Cmd 07 = Confirm Void' in **red** -- the only legend rendered in an alarm
  colour.
- Keys: CF01, CF02, CF07, CF03 always available; ROLLUP(88), ROLLDOWN(89).
  No cancel key, no help, no print key (the DDS PRINT attribute only permits
  operator screen copies).

## 15. Reports

None. This module produces no printed or spooled output; `PRINT` on the DSPF
merely permits operator screen copies. There is no report to hand over to a
batch job, and no batch job exists (section 16).

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 (from CLP) | CALL | in: 'SCH', AS/400 user id, MINLVL 1, PRGNM 'SXM631'; out: internal user number, user level, CANCOD 'OK'/'NO', store number, special level |
| SXM558 | CALL | in: batch number (by reference, pre-zeroed); interactive batch-search panel; out: chosen batch number into the same parameter |
| SXM542 | CALL | in: ES# 80, RTIME 20, FRDTE 80, TODTE 80, BASE# 30, OPT 1, ETYPE 1; "Display Only" per comment; **source not staged** -- output unknown |
| DATE10 | CALL | out: SCDATE (system date with century), PTIME (time) |
| DAT507 | CALL | (date, in-format, out-format, converted): once DMY->YMD at start-up; three times YMD->DMY in GETREC (schedule, created, updated dates) |
| SST508 | CALL | (first, middle, last name parts, 40-char result): builds each examiner name; up to 3 calls per detail display |
| SXMSDH / SXMSDD / SXMEAP / SXMESJ | file I/O | the four updatable files (void updates) |
| all other files | file CHAIN | read-only lookups |

No SBMJOB, no job queue, no message queue, no data area, no OVRDBF, no
member services, no FTP/OLE/mail. **The module is entirely in-job
interactive.**

## 17. Error Handling

- Six in-program messages in the `ERR` E-list (E-spec line 24, `ERR 1 15 60`,
  texts at lines 535-540, indicator columns 71-72). **Message 05 is dead**:
  both of its reference points (the F3 SCHUAL check, lines 78-84, and the
  pre-void SCHUAL check, lines 185-191) are commented out.
- A failure never stops the program: `MOVEL ERR,n ERROR`, `SETON 21`
  (highlight the batch box), `GOTO START` (redisplay). The message text and
  indicators 21-27 are cleared at the top of every pass (lines 58-59).
- Chain misses on the display-lookup files (SFCMST, SGMEXM, TBLFLD, SXMENR,
  SXMTCH, STCMST, SCHUSR) are never reported: the panel area simply stays
  blank or zero.
- The OPM idiom `Nnn DO ... GOTO START ... ENDDO` is used for every I/O-fail
  branch (standard OPM polarity: the file indicator is set when the I/O
  **fails**, so `N91 DO` = record found).
- No MONITOR, no *PSSR, no escape handling in CLP or RPG. An escape during a
  void update (record lock, an F5407-style error from the application update
  issued in the chain-miss branch, or a storage problem) ends the job
  mid-void: some detail lines may already be 'V' while the header is not,
  leaving a half-voided batch that BR-10 then refuses to touch.
- SGM580 (which runs before this program) shows its own screen with one of
  four texts: "School User not exist !", "Access Level is lower than Min
  Access Level !", "User Access Level not being set !", "Program Access
  Level is needed !".

## 18. Security

- **Entry gate (the only effective gate)**: SGM580 with user group **'SCH'**,
  minimum level **1**, program name **'SXM631'** -- called from the CLP after
  `RTVUSRPRF`. The **PRGNM has no cross-naming quirk**: 'SXM631' is exactly
  the program the CLP calls (contrast the family exceptions SGM664CL ->
  'SWS556', and the IU family's GETUSR with USRGRP='EDU', MINLVL='C').
- **In-job, no batch**: the controller contains no SBMJOB/MSGJOBQ/GETQJ; the
  panel and all its updates run in the menu job. (The batch-print CLPs of the
  family that use MBRGET/ADDMBR/ZAPMBR do not apply to this module.)
- **PRGNM-level check**: inside SGM580, a SCHPAL row for 'SXM631' (if
  present) is compared against the user's level; without a row the user level
  is compared against the minimum (1). The staged SGM580 source confirms this
  sequence.
- **No school scoping**: the batch number is free entry; SGM580's store
  result (&STRNUM) is discarded; the in-program SCHUAL re-check that would
  restrict the user to their own school is commented out, so any user who
  passes the entry gate can void any batch of any school (the F2 search
  lists all batches as well).
- **No step confirmation**: F7 both confirms and commits (no prompt, no
  summary), and success is silent (program end). The audit stamp is the only
  after-the-fact evidence.
- **Direct-call path**: calling SXM631 directly bypasses SGM580; INNUMB would
  be whatever the caller passes (0 in practice), so every audit stamp would
  record user 0. Object authority on the three objects is the only protection
  on that path.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S689] --> CLP[SXM631CL]
  CLP --> S580[SGM580 school user authorization]
  S580 --> MP[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  CLP --> PGM[SXM631]
  PGM --> D10[DATE10 system date and time]
  PGM --> D507[DAT507 date format conversion]
  PGM --> S508[SST508 name concatenation]
  PGM --> F558[SXM558 batch search, F2, staged]
  PGM --> F542[SXM542 display only, F3, NOT STAGED]
  PGM --> W[(SXMSDH SXMSDD SXMEAP SXMESJ)]
```

Figure 3 -- call hierarchy (render separately). SXM558 in turn calls its own
date utilities and reads SXMSDH/SXMSDD for its search list (its module is
documented separately); SGM580's internals are outside this module's scope.

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S689c [S689 components]
    CLP[SXM631CL]
    PGM[SXM631]
    DSP[SXM631FM]
  end
  CLP --> AUTH[SGM580]
  AUTH --> AUTHF[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  PGM --> DSP
  PGM --> HD[(SXMSDH)]
  PGM --> DT[(SXMSDD)]
  PGM --> AP[(SXMEAP)]
  PGM --> SJ[(SXMESJ)]
  PGM --> CEA[(SXMECA)]
  PGM --> EXF[(SGMEXM)]
  PGM --> FCF[(SFCMST)]
  PGM --> TB[(TBLFLD)]
  PGM --> ENF[(SXMENR)]
  PGM --> TRF[(SXMTCH)]
  PGM --> STF[(STCMST)]
  PGM --> UF[(SCHUSR)]
  PGM --> MCT[(MENUCTL)]
  PGM --> U1[DATE10 DAT507 SST508]
  PGM --> F558[SXM558 staged]
  PGM --> F542[SXM542 NOT STAGED]
  F558 -.-> HD
```

Figure 2 -- component dependency (render separately). Solid edges are proven
by F-specs and operations in SXM631; the dotted edge is SXM558's own use of
the header file (its source is staged and confirmed).

## 21. Logical Architecture

Two-tier OPM, but unlike the SFC742 pattern the **write layer is not
pushed out**: the single RPG is simultaneously the query layer (captions,
seven display lookups, detail build), the guard layer (five checks) and the
write layer (SXMSDD/SXMSDH updates, and the intended SXMEAP/SXMESJ
updates). Consequences:

- The interactive job is the transaction boundary; there is no commit control
  and no unit of work spanning the void, so a mid-void escape leaves a
  half-voided batch with no recovery path in this module.
- Coupling to the helper programs (SXM558, SXM542) is by positional
  parameter convention with no status returned; SXM542 in particular is a
  black box (not staged).
- The authorization tier is a shared library program (SGM580) reached from a
  31-line CLP; the module's own security surface is therefore one CALL and a
  single 'OK' test, with the finer-grained in-program check disabled.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded wiki repeats it) | mermaid only |

## 23. Technical Observations

### 23.1 Key handling and indicator hygiene

The panel keys map to indicators exactly as the screen legend claims
("Cmd 01/02/07/03" = F1/F2/F7/F3): KA = F1 (return), KB = F2 (search), KC =
F3 (view detail), KG = F7 (confirm void, via `NKG GOTO START` at line 193),
88 = ROLLUP, 89 = ROLLDOWN. Field-highlight indicators 21-27 are batch-cleared
with `MOVEA '0000000' *IN,21` at the top of every pass; only 21 is ever set
(by the DSPF, on ES#). The DO/ENDDO structure of the F3 block is balanced:
the KC DO at line 76 closes at line 114, with the inner N91/91 DO groups at
93-105 and 107-111.

### 23.2 Application/session cleanup sits in the chain-miss branch (probable defect)

Lines 217-250: after each detail line is voided, `SXDAP# CHAIN SXMEAP 86` is
issued. The entire application-reset and SXMESJ-cleanup block is inside the
`N86 DO` group -- i.e. it executes **only when the application chain fails**.
When the application exists (the normal case, since detail lines reference a
real application), the found-path does nothing: the application is not reset
to 'A' and its sessions are not cleaned. Inside the miss branch, the code
tests `SXESTS IFNE 'A'` and issues `UPDAT SXMEAP` against a buffer that was
not populated from the application file, then runs the SXMESJ SETLL/READE
zeroing loop. The practical runtime effect of that update (silent failure,
escape, or update of stale contents) is "Unable to determine from source
code." The layout and the session-cleanup logic make the intent obvious --
release the application and its sessions on void -- and the indicator
polarity used everywhere else in this program (Nxx = success) suggests this
block should sit on the found path. Assessed as a probable
indicator-inversion defect; documented as-is.

### 23.3 Examiner-2 name is written into the examiner-1 field (defect)

In GETREC, the examiner-2 type-'0' branch (lines 384-390) ends with
`MOVEL SNAME EXNER1` (line 389) and its miss line is `98 MOVEL *BLANK EXNER1`
(line 392); both are copy-pastes of the examiner-1 code (343-351). The
non-'0' branch is correctly written (line 402, `MOVEL SNAME EXNER2`). Net
effect on the panel: whenever examiner 2's type is '0', examiner 1's name is
overwritten by examiner 2's (or blanked on a miss), and the examiner-2 name
line is never filled. Examiner 3 (425-447) is correct.

### 23.4 Dead code inventory

- **ERR,5** ("You are not authorised to access this school.", E-list line
  539): both reference blocks are commented out (RPG 78-84, 185-191).
- **CHUAL F-spec** (line 21, `F*CHUAL IF E K DISK`): the authority file is
  disabled in the F-spec as well.
- **KEYSTR KLIST** (lines 181-183, INNUMB + STRNO): built every pass but its
  only consumer is the commented-out SCHUAL chain -- dead weight.
- **Line 288**: `C* MOVEL CTRNAM STDDSC` -- a commented-out load of a studio
  description into a field (STDDSC) that is not even on this screen.
- **ADDFLG** (line 38, `MOVEL *BLANKS ADDFLG 1`): set at start-up, never read.
- **QPROG / QPARMS / QJOBN / QUSER I-specs** (lines 28-31): declared, never
  used.
- **CLP variables** &FLAG, &INCNTR, &NAME, &CMD: declared, never used.
- **MENUCTL chain result** (line 40, indicator 99): the chain's hit/miss is
  never tested; the captions arrive via the display file's REFFLD, not via
  this chain.

### 23.5 Fundamental-exam gate: condition and message disagree

Lines 148-157: the gate raises ERR,6 ("Fundamental Exam Schedule is not
allowd to 'VOID' !", sic) when the exam is **not** found in SXMECA **and**
SXEASF = 'N'. Read literally, that refuses schedules whose exam is absent
from the fundamental list -- the opposite of what the message says. The
comment at line 148 ("if SXEASF='N' and SXMEAP.SXESTS='S','A', continue")
references an additional SXMEAP status condition that is no longer coded,
showing the gate was simplified at some point. The business meaning of the
SXEASF flag value 'N' and of SXMECA's membership is "Unable to determine from
source code" from this module alone.

### 23.6 Roll-up / roll-down wrap behaviour

Both navigation keys wrap around: roll-up at end-of-file re-enters with
`Z-ADD 0 ES#` + `SETLL` (first record); roll-down at the first record
re-enters with `MOVEL *HIVAL ES#` + `SETGT` + `READP` (last record). After
the (re)location, ES# is taken from the located record's batch number (SXSBCH
), not from the seek key. If the file is entirely empty, the post-wrap ES#
stays 0 and the next pass reports ERR,1. Note the small asymmetry: the
roll-up zero-seek and the roll-down *HIVAL-seek are each correct for their
direction; the wrap is by design, not a bug.

### 23.7 No confirmation, no success message, no monitor

F7 commits without a prompt (BR-12); a successful void ends the program
silently (BR-16); neither the CLP nor the RPG contains a MONITOR. Combined
with 23.2 (an UPDAT issued in an abnormal branch), the most dangerous
failure mode is a half-voided batch: detail lines 'V', header still 'S'
(update not reached) -- or the reverse -- which the status gate (ERR,4) then
permanently blocks from this screen. Any modernisation must add commit
control around the four write targets.

### 23.8 The F3 helper is a black box

`CALL SXM542` (lines 97-104) is marked "Display Only" by the comment at line
94 and receives (ES#, RTIME 20, FRDTE 80, TODTE 80, BASE# 30, OPT 1, ETYPE
1). SXM542 is not in the staged source set, so what the operator actually
sees on F3 is "Unable to determine from source code." The parameters
(suggestion of a time/date report window plus an option and an exam-type
flag) indicate a printed-style or detailed presentation, but this is
inference, not source proof.

### 23.9 Column-7 / change-marker audit

`SXM631.RPG` (540 lines): **137** lines are comments by the column-7 rule
(column 7 = `*`), **0** lines have column 7 = `-`; every other line is active
code. No 5-digit change markers appear in the sequence area. Thirteen
non-ASCII (EBCDIC-derived) bytes survive in the sequence area: lines 1-7
(column 5, in front of the H-spec), lines 23 and 25 (column 5, F- and E-spec
ruling lines), line 42 (column 5, before a C-spec comment), line 55 (column
2), line 74 (column 5, before a C-spec comment), line 472 (column 5, before a
blank C-spec) -- they are not column-7 comment markers and are treated as
non-significant. `SXM631FM.DSPF` (136 lines) carries four WDS/PW1/UT1
timestamp lines (`%%TS` / `%%EC`); `SXM631CL.CLP` (31 lines) is clean ASCII.

### 23.10 Commented-out code and superseded logic (Modification History input)

- Line 21: `F*CHUAL IF E K DISK` -- the CHUAL authority file, disabled.
- Lines 78-84 (F3 path): `SETOF 96 / KEYSTR CHAIN SCHUAL 96 / 96 DO ->
  ERR,5 + SETON 21 + GOTO START / ENDDO` -- the per-key school-authority
  check, disabled.
- Lines 185-191 (pre-void path): the same SCHUAL block after the KEYSTR
  build, disabled.
- Line 288: `MOVEL CTRNAM STDDSC` -- studio-description load into a
  field not on the screen.
- Line 94: `*Display Only` -- annotates the SXM542 call (kept).
- Line 148: comment describing an SXMEAP status condition that no longer
  exists in the code (superseded gate logic, see 23.5).
- No other superseded logic is visible; the void loop itself shows no
  change markers.

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SXM631CL | CLP | Available (staged, this module folder) | controller for menu S689 |
| SXM631 | RPG | Available (staged, this module folder) | the panel program |
| SXM631FM | DSPF | Available (staged, this module folder) | screen (SCRN1) |
| SGM580 | RPG | Available (_SUBPROGRAMS; also staged with SGM534/SGM537; CTLSRC) | school-user authorization (called by the CLP) |
| SXM558 (+ CLP + DSPF) | RPG/CLP/DSPF | Available (staged folder SXM558_Exam_Schedule_Batch_Enquiry) | F2 batch search (separate module) |
| SXM542 | RPG | **Not found** (not in any staged folder) | F3 display-only helper |
| DATE10 | RPG | Available (_SUBPROGRAMS; CTLSRC) | system date (century) + time |
| DAT507 | RPG | Available (_SUBPROGRAMS; CTLSRC) | date format conversion |
| SST508 | RPG | Available (_SUBPROGRAMS; SAVED per subprogram README) | name concatenation (first/middle/last -> 40-char) |
| MENUCTL | PF | Available (_SUBPROGRAMS) | panel captions |
| TBLFLD | PF | Available (_SUBPROGRAMS) | status-letter description |
| SCHUSR | PF | Available (_SUBPROGRAMS) | creator/updater names; SGM580 internal |
| STCMST | PF | Available (staged copy in SST930 folder) | teacher names (examiner type not '0') |
| MENUPRF | PF | Available (_SUBPROGRAMS) | profile -> internal user number (inside SGM580) |
| SCHPAL | PF | Available (_SUBPROGRAMS) | program access level for 'SXM631' (inside SGM580) |
| SCHUAL | PF | Available (_SUBPROGRAMS) | referenced only in commented-out code (disabled gate) |
| SXMSDH | PF/LF | **Not found** | batch header -- the void target (written) |
| SXMSDD | PF/LF | **Not found** | detail lines -- the void target (written) |
| SXMEAP | PF/LF | **Not found** | application (update issued in the miss branch) |
| SXMESJ | PF/LF | **Not found** | sessions (zeroed in the miss branch) |
| SXMECA | PF | **Not found** | fundamental-exam existence gate |
| SGMEXM | PF | **Not found** | exam code/description |
| SFCMST | PF | **Not found** | centre name |
| SXMENR | PF | **Not found** | examiner number/type |
| SXMTCH | PF | **Not found** | trainer names (examiner type '0') |
| CHUAL | -- | **Not found** (referenced only in a commented-out F-spec) | former authority file |

No live IBM i search was performed in this offline pass; availability
reflects the staged folders `01_SOURCE_FILE` and
`01_SOURCE_FILE\_SUBPROGRAMS`. Per the project rule, utilities confirmed in
`BIBASSRC/CTLSRC` or `BIBASSRC/MMSRC` count as available (DATE10, DAT507,
MENUCTL are CTLSRC-confirmed; TBLFLD is MMSRC-confirmed). None of the
not-found entries belongs to those libraries -- the missing items are the
exam business files and the two helper programs SXM542 (RPG) and CHUAL.

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed below. They are verbatim
except for two normalisations: (1) the 13 non-ASCII (EBCDIC-derived) bytes
that survive in the RPG sequence area (lines 1-7, 23, 25, 42, 55, 74, 472)
have each been replaced by a single space, so fixed-format column alignment
is preserved one-for-one and this document stays ASCII-only; (2) trailing
blanks are trimmed. No line was added, removed or re-ordered -- line numbers
in this document refer to the original staged members and match the listings
below.

### B.1 SXM631CL.CLP (controller, 31 lines)

```
/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SXM631')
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
/*===================================================================*/
/*   Business Table                                                  */
/*===================================================================*/

             CALL       PGM(SXM631) PARM(&INNBR)

 END:        ENDPGM
```

### B.2 SXM631.RPG (panel program, 540 lines)

```
     H****************************************************************
     H*--------------------------------------------------------------*
     H* Program Name : SXM631                                        *
     H* Created By   : TeeCH                                         *
     H* Created Date.: 22/02/2011                                    *
     H* Description  : Allow Voiding of Licencee examination schedule*
     H*--------------------------------------------------------------*
     FSXM631FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK
     FSTCMST  IF  E           K        DISK
     FSXMTCH  IF  E           K        DISK
     FSGMEXM  IF  E           K        DISK
     FSXMSDH  UF  E           K        DISK
     FSXMSDD  UF  E           K        DISK
     FSCHUSR  IF  E           K        DISK
     FSFCMST  IF  E           K        DISK
     FSXMENR  IF  E           K        DISK
     FSXMEAP  UF  E           K        DISK
     FSXMESJ  UF  E           K        DISK
     FTBLFLD  IF  E           K        DISK
     F*CHUAL  IF  E           K        DISK
     FSXMECA  IF  E           K        DISK
     F*******************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
     E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
     I*=====================================================================
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C*
     C                     Z-ADD0         ES#
     C*
     C                     MOVEL*BLANKS   ADDFLG  1
     C*
     C           1         CHAINMENUCTL              99
     C*
     C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DATE10'
     C                     PARM           SCDATE           With Century
     C                     TIME           PTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C*
     C                     Z-ADDOTDATE    CURYMD  80
     C*
     C           START     TAG
     C                     EXFMTSCRN1
     C                     MOVEA'0000000' *IN,21
     C                     MOVEL*BLANKS   ERROR
     C*
     C   KA                GOTO END                        CMD 01
     C*
     C*=============================================================
      *CMD 02 = SEARCH Examination Schedule Batch#
     C*=============================================================
     C   KB                DO
     C                     Z-ADD*ZERO     ES#
     C                     CALL 'SXM558'
     C                     PARM           ES#
     C*
     C                     ENDDO
     C*
     C*=============================================================
     C*  View Detail
     C*=============================================================
     C   KC                DO
     C*
     C*                    SETOF                     96
     C*          KEYSTR    CHAINSCHUAL               96
     C*  96                DO
     C*                    MOVELERR,5     ERROR
     C*                    SETON                     21
     C*                    GOTO START
     C*                    ENDDO
     C*
     C           ES#       IFEQ 0
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C           ES#       CHAINSXMSDH               91
     C  N91                DO
     C*Display Only
     C*
     C                     MOVEL'2'       OPT     1
     C                     CALL 'SXM542'
     C                     PARM           ES#
     C                     PARM           RTIME   20
     C                     PARM           FRDTE   80
     C                     PARM           TODTE   80
     C                     PARM           BASE#   30
     C                     PARM           OPT     1
     C                     PARM           ETYPE   1
     C                     ENDDO
     C*
     C   91                DO
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C*
     C                     GOTO START
     C                     ENDDO
     C*
     C   88                DO
     C                     SETOF                     55
     C                     READ SXMSDH                   55
     C   55                Z-ADD0         ES#
     C   55      ES#       SETLLSXMSDH
     C   55                READ SXMSDH                   55
     C                     Z-ADDSXSBCH    ES#
     C*
     C                     GOTO START
     C                     ENDDO
     C*
     C   89                DO
     C                     SETOF                     55
     C                     READPSXMSDH                   55
     C   55                MOVEL*HIVAL    ES#
     C   55      ES#       SETGTSXMSDH
     C   55                READPSXMSDH                   55
     C                     Z-ADDSXSBCH    ES#
     C*
     C                     GOTO START
     C                     ENDDO
     C*
     C*Check record exist
     C*
     C           ES#       IFEQ 0
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C                     EXSR GETREC
     C*
     C*Check SXMECA, if SXEASF='N' and SXMEAP.SXESTS='S','A', continue
     C*
     C           EXMNUM    CHAINSXMECA               86
     C  N86                DO
     C           SXEASF    IFEQ 'N'
     C                     MOVELERR,6     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C                     ENDDO
     C*
     C                     MOVEL*BLANK    FOUND   1
     C*
     C           ES#       SETLLSXMSDD
     C           AGAIN     TAG
     C           ES#       READESXMSDD                   87
     C  N87                DO
     C*
     C           SXDSTS    IFEQ 'C'
     C                     MOVEL'Y'       FOUND
     C                     GOTO OUT
     C                     ENDIF
     C                     MOVEL*BLANK    FOUND
     C                     GOTO AGAIN
     C                     ENDDO
     C*
     C           OUT       TAG
     C           FOUND     IFNE *BLANK
     C                     MOVELERR,3     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C           KEYSTR    KLIST
     C                     KFLD           INNUMB
     C                     KFLD           STRNO
     C*
     C*                    SETOF                     96
     C*          KEYSTR    CHAINSCHUAL               96
     C*  96                DO
     C*                    MOVELERR,5     ERROR
     C*                    SETON                     21
     C*                    GOTO START
     C*                    ENDDO
     C*
     C  NKG                GOTO START
     C*
     C*--------------------Cmd 07 - Accept Records
     C*
     C*Void only allow for Uncompleted Schedule
     C*
     C           SXSSTS    IFNE 'S'
     C                     MOVELERR,4     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C           ES#       SETLLSXMSDD
     C           AGAIN1    TAG
     C           ES#       READESXMSDD                   87
     C  N87                DO
     C*
     C           SXDSTS    IFNE 'V'
     C                     MOVEL'V'       SXDSTS
     C                     Z-ADDCURYMD    SXDUDT
     C                     Z-ADDPTIME     SXDUTI
     C                     Z-ADDINNUMB    SXDUID
     C*
     C                     UPDATRSXMSDD
     C           SXDAP#    CHAINSXMEAP               86
     C  N86                DO
     C           SXESTS    IFNE 'A'
     C                     MOVEL'A'       SXESTS
     C                     Z-ADDCURYMD    SXEUDT
     C                     Z-ADDPTIME     SXEUTI
     C                     Z-ADDINNUMB    SXEUID
     C                     UPDATRSXMEAP
     C*
     C*Update SXMESJ
     C*
     C                     SETOF                     83
     C           SXDAP#    SETLLSXMESJ
     C           AGAIN2    TAG
     C           SXDAP#    READESXMESJ                   83
     C  N83                DO
     C                     Z-ADD0         SXSSDT
     C                     Z-ADD0         SXSSSD
     C                     Z-ADD0         SXSSED
     C                     Z-ADDCURYMD    SXSUDT
     C                     Z-ADDPTIME     SXSUTI
     C                     Z-ADDINNUMB    SXSUID
     C           ES#       IFEQ SXSBT#
     C                     Z-ADD0         SXSTD#
     C                     Z-ADD0         SXSBT#
     C                     ENDIF
     C*
     C                     UPDATRSXMESJ
     C                     GOTO AGAIN2
     C*
     C                     ENDDO
     C*
     C                     ENDIF
     C                     ENDDO
     C*
     C                     ENDIF
     C*
     C                     GOTO AGAIN1
     C                     ENDDO
     C*
     C                     MOVEL'V'       SXSSTS
     C                     Z-ADDCURYMD    SXHUDT
     C                     Z-ADDPTIME     SXHUTI
     C                     Z-ADDINNUMB    SXHUID
     C                     UPDATRSXMSDH
     C*
     C           END       TAG
     C                     SETON                     LR
     C********************************************************************
     C* Retrieve Schedule Information                                    *
     C********************************************************************
     C           GETREC    BEGSR
     C*
     C           ES#       CHAINSXMSDH               91
     C  N91                DO
     C                     Z-ADDSXSSTR    STRNO
     C*
     C                     MOVEL*BLANK    CTRNAM
     C           STRNO     CHAINSFCMST               98
     C  N98                MOVELSFFRDS    CTRNAM
     C*
     C*
     C                     CALL 'DAT507'
     C                     PARM SXSDTE    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     MOVELOTDATE    SCHDTE
     C*
     C                     Z-ADDSXSSTD    STDNO
     C                     Z-ADDSXEXMN    EXMNUM  60
     C*                    MOVELCTRNAM    STDDSC
     C*
     C                     SETOF                     84
     C           EXMNUM    CHAINSGMEXM               84
     C  N84                DO
     C                     MOVELSXMSNM    EXAM
     C                     MOVELSXMNAM    EXMDSC
     C                     ENDDO
     C   84                DO
     C                     MOVEL*BLANKS   EXAM
     C                     MOVEL*BLANKS   EXMDSC
     C                     ENDDO
     C*
     C                     Z-ADDSXSSTI    SSTIME
     C                     Z-ADDSXSETI    SETIME
     C                     Z-ADDSXEB1S    TB1STM
     C                     Z-ADDSXEB1E    TB1ETM
     C                     Z-ADDSXELCS    LBSTM
     C                     Z-ADDSXELCE    LBETM
     C                     Z-ADDSXEB2S    TB2STM
     C                     Z-ADDSXEB2E    TB2ETM
     C                     MOVELSXSSTS    SCHSTS
     C*
     C           TYPCDE    KLIST
     C                     KFLD           FLD1    6
     C                     KFLD           FLD2    6
     C*
     C                     MOVEL*BLANKS   FLD1
     C                     MOVEL*BLANKS   FLD2
     C*
     C                     MOVEL'SXSSTS'  FLD1
     C                     MOVELSCHSTS    FLD2
     C*
     C                     SETOF                     99
     C           TYPCDE    CHAINTBLFLD               99
     C  N99                MOVELTBLDSC    STSDSC
     C   99                MOVEL*BLANK    STSDSC
     C*
     C                     Z-ADDSXEEM1    EN1
     C                     SETOF                     93
     C           EN1       CHAINSXMENR               93
     C  N93                DO
     C                     Z-ADDSXRTNU    EXMN1
     C                     MOVELSXETTY    EXMNT1
     C                     ENDDO
     C   93                DO
     C                     Z-ADD0         EXMN1
     C                     MOVEL*BLANK    EXMNT1
     C                     ENDDO
     C*
     C           EXMNT1    IFEQ '0'
     C                     SETOF                     98
     C           EXMN1     CHAINSXMTCH               98
     C  N98                DO
     C*
     C                     CALL 'SST508'
     C                     PARM           SXFNAM
     C                     PARM           SXLNAM
     C                     PARM           SXONAM
     C                     PARM           SNAME  40
     C                     MOVELSNAME     EXNER1
     C                     ENDDO
     C*
     C   98                MOVEL*BLANK    EXNER1
     C                     ELSE
     C                     SETOF                     97
     C           EXMN1     CHAINSTCMST               97
     C  N97                DO
     C                     CALL 'SST508'
     C                     PARM           STFNAM
     C                     PARM           STLNAM
     C                     PARM           STONAM
     C                     PARM           SNAME  40
     C                     MOVELSNAME     EXNER1
     C                     ENDDO
     C*
     C   97                MOVEL*BLANK    EXNER1
     C                     ENDIF
     C*
     C                     Z-ADDSXEEM2    EN2
     C                     SETOF                     93
     C           EN2       CHAINSXMENR               93
     C  N93                DO
     C                     Z-ADDSXRTNU    EXMN2
     C                     MOVELSXETTY    EXMNT2
     C                     ENDDO
     C   93                DO
     C                     Z-ADD0         EXMN2
     C                     MOVEL*BLANK    EXMNT2
     C                     ENDDO
     C*
     C           EXMNT2    IFEQ '0'
     C                     SETOF                     98
     C           EXMN2     CHAINSXMTCH               98
     C  N98                DO
     C*
     C                     CALL 'SST508'
     C                     PARM           SXFNAM
     C                     PARM           SXLNAM
     C                     PARM           SXONAM
     C                     PARM           SNAME  40
     C                     MOVELSNAME     EXNER1
     C                     ENDDO
     C*
     C   98                MOVEL*BLANK    EXNER1
     C                     ELSE
     C                     SETOF                     97
     C           EXMN2     CHAINSTCMST               97
     C  N97                DO
     C                     CALL 'SST508'
     C                     PARM           STFNAM
     C                     PARM           STLNAM
     C                     PARM           STONAM
     C                     PARM           SNAME  40
     C                     MOVELSNAME     EXNER2
     C                     ENDDO
     C*
     C   97                MOVEL*BLANK    EXNER2
     C                     ENDIF
     C*
     C                     Z-ADDSXEEM3    EN3
     C                     SETOF                     93
     C           EN3       CHAINSXMENR               93
     C  N93                DO
     C                     Z-ADDSXRTNU    EXMN3
     C                     MOVELSXETTY    EXMNT3
     C                     ENDDO
     C   93                DO
     C                     Z-ADD0         EXMN3
     C                     MOVEL*BLANK    EXMNT3
     C                     ENDDO
     C*
     C           EXMNT3    IFEQ '0'
     C                     SETOF                     98
     C           EXMN3     CHAINSXMTCH               98
     C  N98                DO
     C*
     C                     CALL 'SST508'
     C                     PARM           SXFNAM
     C                     PARM           SXLNAM
     C                     PARM           SXONAM
     C                     PARM           SNAME  40
     C                     MOVELSNAME     EXNER3
     C                     ENDDO
     C*
     C   98                MOVEL*BLANK    EXNER3
     C                     ELSE
     C                     SETOF                     97
     C           EXMN3     CHAINSTCMST               97
     C  N97                DO
     C                     CALL 'SST508'
     C                     PARM           STFNAM
     C                     PARM           STLNAM
     C                     PARM           STONAM
     C                     PARM           SNAME  40
     C                     MOVELSNAME     EXNER3
     C                     ENDDO
     C*
     C   97                MOVEL*BLANK    EXNER3
     C                     ENDIF
     C*
     C                     MOVELSXHCID    CREID
     C                     MOVELSXHCTI    CRETIM
     C*
     C                     CALL 'DAT507'
     C                     PARM SXHCDT    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     MOVELOTDATE    CREDTE
     C*
     C                     MOVELSXHUID    UPDID
     C                     MOVELSXHUTI    UPDTIM
     C*
     C                     CALL 'DAT507'
     C                     PARM SXHUDT    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     MOVELOTDATE    UPDDTE
     C*
     C           SXHCID    CHAINSCHUSR               88
     C  N88                MOVELSCHNAM    CRENAM
     C   88                MOVEL*BLANK    CRENAM
     C*
     C           SXHUID    CHAINSCHUSR               89
     C  N89                MOVELSCHNAM    UPDNAM
     C   89                MOVEL*BLANK    UPDNAM
     C                     ENDDO
     C*
     C   91                DO
     C                     Z-ADD0         STRNO
     C                     MOVEL*BLANKS   SNAME
     C                     Z-ADD0         SCHDTE
     C*
     C                     Z-ADD0         STDNO
     C                     Z-ADD0         EXMNUM  60
     C                     MOVEL*BLANKS   CTRNAM
     C*
     C                     MOVEL*BLANKS   EXAM
     C                     MOVEL*BLANKS   EXMDSC
     C*
     C                     Z-ADD0         SSTIME
     C                     Z-ADD0         SETIME
     C                     Z-ADD0         TB1STM
     C                     Z-ADD0         TB1ETM
     C                     Z-ADD0         LBSTM
     C                     Z-ADD0         LBETM
     C                     Z-ADD0         TB2STM
     C                     Z-ADD0         TB2ETM
     C                     MOVEL*BLANKS   SCHSTS
     C                     MOVEL*BLANK    STSDSC
     C                     Z-ADD0         EN1
     C                     Z-ADD0         EXMN1
     C                     MOVEL*BLANKS   EXMNT1
     C                     MOVEL*BLANKS   EXNER1
     C                     Z-ADD0         EN2
     C                     Z-ADD0         EXMN2
     C                     MOVEL*BLANKS   EXMNT2
     C                     MOVEL*BLANKS   EXNER2
     C                     Z-ADD0         EN3
     C                     Z-ADD0         EXMN3
     C                     MOVEL*BLANKS   EXMNT3
     C                     MOVEL*BLANKS   EXNER3
     C*
     C                     Z-ADD0         CREID
     C                     Z-ADD0         CRETIM
     C*
     C                     Z-ADD0         CREDTE
     C*
     C                     Z-ADD0         UPDID
     C                     Z-ADD0         UPDTIM
     C*
     C                     Z-ADD0         UPDDTE
     C*
     C                     MOVEL*BLANK    CRENAM
     C                     MOVEL*BLANK    UPDNAM
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C*
     C                     ENDSR
     C*
     O* T A B L E S
     O*=====================================================================
**
         Examination Schedule Batch# cannot be blank !      01
     Examination Schedule Batch# not exist, please check!   02
       Schedule had been updated, Void is not allowed !     03
  Schedule had been Completed/Voided, Void not allowed!     04
     You are not authorised to access this school.          05
    Fundamental Exam Schedule is not allowd to 'VOID' !     06
```

### B.3 SXM631FM.DSPF (display file, 136 lines)

```
     A*%%TS  SD  20110222  111954  TEECH       REL-V5R4M0  5722-WDS
     A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
     A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT
     A                                      MSGLOC(24)
     A                                      PRINT
     A                                      ROLLUP(88)
     A                                      ROLLDOWN(89)
     A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
     A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1
     A*%%TS  SD  20110222  111954  TEECH       REL-V5R4M0  5722-WDS
     A                                      CF02
     A                                      CF07
     A                                      CF01
     A                                      CF03
     A                                      KEEP
     A                                  1  2'SXM631'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 18'   Void Licencee Examination Sched-
     A                                      ule   '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A            CTLSCR    R        O 21  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 22 25'Cmd 02 = Srch Schedule Batch'
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A            ERROR         60A  O 20 11COLOR(RED)
     A                                  3  8'Examination Batch#...:'
     A                                      COLOR(WHT)
     A            ES#            8Y 0B  3 31EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A                                 23 25'Cmd 07 = Confirm Void'
     A                                      COLOR(RED)
     A                                  9  8'Tea Break Start Time1:'
     A                                      COLOR(WHT)
     A                                  4  8'Date / Centre........:'
     A                                      COLOR(WHT)
     A                                  6  8'Examination Code.....:'
     A                                      COLOR(WHT)
     A                                  5  8'Examination Studio...:'
     A                                      COLOR(WHT)
     A                                  8  8'Schedule Start Time..:'
     A                                      COLOR(WHT)
     A                                  8 43'Schedule End Time..:'
     A                                      COLOR(WHT)
     A                                  9 43'Tea Break End Time1:'
     A                                      COLOR(WHT)
     A                                 10  8'Lunch Start Time.....:'
     A                                      COLOR(WHT)
     A                                 10 43'Lunch End Time.....:'
     A                                      COLOR(WHT)
     A                                 11  8'Tea Break Start Time2:'
     A                                      COLOR(WHT)
     A                                 11 43'Tea Break End Time2:'
     A                                      COLOR(WHT)
     A            STRNO          3Y 0O  4 44EDTCDE(Z)
     A            CTRNAM        35A  O  4 48COLOR(BLU)
     A            SCHDTE         8Y 0O  4 31EDTWRD('  /  /    ')
     A                                      COLOR(PNK)
     A            STDNO          3Y 0O  5 31EDTCDE(Z)
     A            EXAM           8A  O  6 31
     A            SSTIME         4Y 0O  8 31EDTWRD('  :  ')
     A            SETIME         4Y 0O  8 64EDTWRD('  :  ')
     A            TB1STM         4Y 0O  9 31EDTWRD('  :  ')
     A                                      COLOR(YLW)
     A            TB1ETM         4Y 0O  9 64EDTWRD('  :  ')
     A                                      COLOR(YLW)
     A            LBSTM          4Y 0O 10 31EDTWRD('  :  ')
     A            LBETM          4Y 0O 10 64EDTWRD('  :  ')
     A            TB2STM         4Y 0O 11 31EDTWRD('  :  ')
     A                                      COLOR(YLW)
     A            TB2ETM         4Y 0O 11 64EDTWRD('  :  ')
     A                                      COLOR(YLW)
     A            EXMDSC        40A  O  6 40COLOR(PNK)
     A                                 12  8'Schedule Batch Status:'
     A                                      COLOR(WHT)
     A            SCHSTS         1A  O 12 31COLOR(RED)
     A            STSDSC        35A  O 12 33COLOR(BLU)
     A                                 16  8'Creation By..........:'
     A                                      COLOR(WHT)
     A                                 17  8'Created Date / Time..:'
     A                                      COLOR(WHT)
     A                                 18  8'Updated By...........:'
     A                                      COLOR(WHT)
     A                                 19  8'Updated Date / Time..:'
     A                                      COLOR(WHT)
     A            CREID          5Y 0O 16 31EDTCDE(Z)
     A            CRENAM        40A  O 16 37COLOR(PNK)
     A            CREDTE         8Y 0O 17 31EDTWRD('  /  /    ')
     A                                      COLOR(BLU)
     A            CRETIM         6Y 0O 17 42EDTWRD('  :  :  ')
     A            UPDID          5Y 0O 18 31EDTCDE(Z)
     A            UPDNAM        40A  O 18 37COLOR(PNK)
     A            UPDDTE         8Y 0O 19 31EDTWRD('  /  /    ')
     A                                      COLOR(BLU)
     A            UPDTIM         6Y 0O 19 42EDTWRD('  :  :  ')
     A                                 13  8'Examiner#/Type/Name..:'
     A                                      COLOR(WHT)
     A            EXMN1          5Y 0O 13 40EDTCDE(Z)
     A            EXMN2          5Y 0O 14 40EDTCDE(Z)
     A            EXMN3          5Y 0O 15 40EDTCDE(Z)
     A            EXMNT1         1A  O 13 46COLOR(YLW)
     A            EXMNT2         1A  O 14 46COLOR(YLW)
     A            EXMNT3         1A  O 15 46COLOR(YLW)
     A            EXNER1        30A  O 13 48COLOR(BLU)
     A            EXNER2        30A  O 14 48COLOR(BLU)
     A            EXNER3        30A  O 15 48COLOR(BLU)
     A            EN1            8Y 0O 13 31COLOR(TRQ)
     A                                      EDTCDE(Z)
     A            EN2            8Y 0O 14 31COLOR(TRQ)
     A                                      EDTCDE(Z)
     A            EN3            8Y 0O 15 31COLOR(TRQ)
     A                                      EDTCDE(Z)
     A                                 22 60'Cmd 03 = View Detail'
     A                                      COLOR(WHT)
     A                                  4 42'/'
```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch prompt (col-7 comment rule included) | 2026-12-20 | Generated for S689 from staged sources (SXM631CL_Void_Licencee_Exam_Schedule); ASCII only, no rendered images; mermaid fenced blocks for all figures. Delivered as 4 markdown files (Business Rules Wiki, User Stories, ERD, Complete Functional Specification) in 05_OUTPUT\01_Music_School_Administration\689_Void_Licencee_Exam_Schedule\SXM631. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu option S689 | SXM631CL | CALL | entry |
| SXM631CL | SGM580 | CALL | always, before the panel (user group SCH, MINLVL 1, PRGNM 'SXM631') |
| SGM580 | MENUPRF, SCHUSR, SCHUAL, SCHPAL, SGM580FM | file CHAIN / EXFMT | inside the authorization check |
| SXM631CL | SXM631 | CALL | only when CANCOD='OK'; PARM(&INNBR) only |
| SXM631 | MENUCTL | CHAIN rec 1 | start-up only (hit/miss not tested) |
| SXM631 | DATE10 | CALL | start-up (century date + time) |
| SXM631 | DAT507 | CALL | start-up once (DMY to YMD) + 3 times per detail display (YMD to DMY) |
| SXM631 | SXM631FM | EXFMT SCRN1 | every pass |
| SXM631 | SXM558 | CALL | F2 (Cmd 02) -- ES# passed by reference (**staged**) |
| SXM631 | SXM542 | CALL | F3 (Cmd 03), only when the batch exists -- **source not staged** |
| SXM631 | SXMSDH | CHAIN / SETLL / SETGT / READ / READP / UPDATRX | F3, Enter (GETREC), roll-up, roll-down, void header |
| SXM631 | SXMSDD | SETLL + READE loop / UPDAT | Enter ('C' scan) and F7 (void loop) |
| SXM631 | SXMECA | CHAIN (exam number) | every Enter/F7 pass, before the 'C' scan |
| SXM631 | SXMEAP | CHAIN + UPDAT | F7, per detail line -- UPDAT only in the chain-miss branch (see 23.2) |
| SXM631 | SXMESJ | SETLL + READE / UPDATRX | F7, per detail line -- chain-miss branch only |
| SXM631 | SFCMST | CHAIN (centre no) | detail display |
| SXM631 | SGMEXM | CHAIN (exam no) | detail display |
| SXM631 | TBLFLD | CHAIN (type 'SXSSTS', status) | detail display |
| SXM631 | SXMENR | CHAIN x3 | detail display (examiner positions) |
| SXM631 | SXMTCH | CHAIN x3 | detail display, examiner type '0' |
| SXM631 | STCMST | CHAIN x3 | detail display, examiner type not '0' |
| SXM631 | SCHUSR | CHAIN x2 | detail display (creator + updater names) |
| SXM631 | SST508 | CALL (up to 3) | detail display (examiner name build) |

No SBMJOB, no job-queue service (MSGJOBQ/GETQJ) and no member services
(MBRGET/ADDMBR/ZAPMBR) appear anywhere in this module: the call matrix is
entirely in-job.

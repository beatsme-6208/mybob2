# SXM626 -- Licencee Examination Application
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

**Licencee Examination Application** (menu S687) is the interactive panel
through which examination applications of non-student candidates at licensee
(franchise-run) centres are found, added, accepted and inspected. It is a
**navigation-and-validation panel, not a keyed-entry form**: the examination
application number is the only input field, and every function either hands the
application to a partner program (Cmd 02/F2 search opens it via SXM579 +
SXM627, Cmd 09/F9 adds via SXM627, Cmd 07/F7 accepts after a full validation
chain and hands it to SXM627 for change, Cmd 03/F3 views the subjects taken via
SXM537), or steps through the application file with the scroll keys (skipping
non-licensee applications, wrapping at both ends).

**The program writes no business file of its own.** Every business file it
opens is input-only (all six business F-specs are `IF ... DISK`); its only
output is the display file. All create and update logic lives in `SXM627`, and
**its source is not staged** (neither are SXM579 and SXM537), so what they
validate and write is "Unable to determine from source code." There is **no
change form and no delete path on this panel**; where a deletion of an
application happens: "Unable to determine from source code."

Other structural facts that shape the module:

- The panel is **not scoped by the caller**: the controller passes exactly one
  parameter, the internal user number. Any authorised school user can work any
  licensee application in the file (no row-level authority file).
- **No batch job exists**: no `SBMJOB`, no job-queue lookup, no work member.
  Everything happens in the interactive job.
- The staged display file and the staged RPG **disagree about eleven program
  fields** (ADDFLG, FLD1, FLD2, TYPCDE, FLAG, CURYMD, INDATE, OTDATE, TTIME,
  EXMGRD, GRADE): the RPG uses them, the staged DSPF does not define them and
  the RPG has no I-list -- they must be hidden fields of the live display file
  (see 23.3).

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SXM626CL.CLP | 31 | Controller: RTVUSRPRF, SGM580 authorization gate (SCH / MINLVL 1 / PRGNM 'SXM626'), CALL SXM626 with the internal user number |
| SXM626.RPG | 404 | Panel program: captions, system date, search/add/view/accept dispatch, application-file navigation, validation chain, display refresh; 95 lines are column-7 `*` comments, 0 column-7 `-` lines |
| SXM626FM.DSPF | 71 | Display file: single record SCRN1, five function keys, scroll keys on 88/89, PRINT portion |
| SGM580.RPG | 149 | Staged shared authorization program called by the controller (MENUPRF / SCHUSR / SCHUAL / SCHPAL) |
| SXMCAN.PF | 38 | Staged layout of the Non-Student Exam Candidate Master (key SXNUMB) |
| TBLFLD.PF | 8 | Staged layout of the description table (keys TBLNAM + TBLVAL) |

### 1.2 Scope

In scope: the controller's authorization and parameter hand-off, every screen
field and its validation, the search/add/view/accept dispatch logic, the
application-file navigation loops, the display refresh after each SXM627
return, the display file behaviour, and the program's own dead/unreachable
code. Out of scope / not traceable: `SXM627`, `SXM579`, `SXM537` (unstaged)
and the DDS of `SXMEAP`, `SFCMST`, `SGMGRD` (unstaged) -- where those internals
matter this document states: "Unable to determine from source code."

## 2. Program Overview

### 2.1 SXM626CL (CLP, controller, 31 lines)

1. Declares its variables; `&PRGNM = 'SXM626'`, `&MINLVL = 1` (lines 4-15).
2. `RTVUSRPRF RTNUSRPRF(&ASUSR)` -- the signed-on profile (line 20).
3. `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD
   &STRNUM &SPELVL)` -- user group SCH, the user id, minimum level 1, program
   name **'SXM626'** (lines 21-22). SGM580 returns the internal user number in
   `&INNBR` and the cancel code in `&CANCOD`.
4. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- unauthorized users
   never see the panel; the label `END` is the `ENDPGM` line itself (lines 23,
   31).
5. `CALL PGM(SXM626) PARM(&INNBR)` -- one packed parameter: the internal user
   number (line 29). Then `ENDPGM`.

**PRGNM quirk: none.** The controller passes the same program name it calls
(`'SXM626'`), unlike e.g. SGM664CL which passes `'SWS556'` for SGM664, and
unlike the IU family which uses GETUSR with USRGRP=EDU.

**No batch submission.** No `SBMJOB`, no MENU16/OPTIONS job-queue lookup, no
`MSGJOBQ`, no `OVRDBF`, no MBRGET/ADDMBR/ZAPMBR work-member handling: the
module is entirely in-job and interactive. Four declared variables (`&FLAG`,
`&INCNTR`, `&NAME`, `&CMD`) are never used for anything; `&USRLVL`, `&STRNUM`
and `&SPELVL` are SGM580 outputs only.

### 2.2 SXM626 (OPM RPG, 404 lines)

| Aspect | Value |
|---|---|
| Header specs | **none active** -- lines 1-7 are H-spec comment lines (column 7 `*`), line 16 an F-spec comment line and line 18 an E-spec comment line; no H-spec keywords are present, so the program runs with default settings. The title block reads: Program Name SXM626, Written By TEECH, MODIFIED ON 14 Feb 2011, NOTE Licencees Candidates Examination Application Entry |
| Files (F-specs 8-15) | SXM626FM (CF E WORKSTN); MENUCTL, SFCMST, SXMCAN, SXMEAP, SGMGRD, TBLFLD (all IF E K DISK) -- **every business file is input-only**; line 11 (`F*STMST`) is a commented-out file spec, STMST is never opened |
| E-list | `E ERR 1 15 60` (line 17): 4 message texts, 15 characters each, item numbers in the trailing source columns (texts are the trailing lines 401-404) |
| I-list | **none** -- only the SDS declarations (QJOBN 244-253, QUSER 254-263, lines 19-24), both unused; the program fields ADDFLG, FLD1, FLD2, TYPCDE, FLAG, CURYMD, INDATE, OTDATE, TTIME, EXMGRD, GRADE are referenced but declared nowhere in the staged members (see 23.3) |
| *ENTRY PLIST | INNUMB 5 0 (internal user number, line 27) |
| Start-up (29-50) | APP#/STUDN zeroed, SNAME/TYPE/CTYPE/ADDFLG blanked; `1 CHAIN MENUCTL` for the caption (miss unhandled); DATE10 into SCDATE; TIME into TTIME (unused); DAT507 DMY to YMD into OTDATE; CURYMD = OTDATE (unused) |
| Main loop (52-387) | TAG START: EXFMT SCRN1, indicators 21-27 cleared, ERROR blanked; KA(F1) -> END; KB(F2) -> SXM579 prompt, chain SXMEAP, hand to TAG02; KC(F3) -> validation, SXM537; KI(F9) -> ADDFLG 'A', TAG02; 88 -> next record loop; 89 -> previous record loop; fall-through -> full validation chain, then NKG(F7) gate into TAG02 |
| TAG02 (344-384) | CALL SXM627 (INNUMB, APP#, STUDN, TYPE, ADDFLG); then the post-return display refresh: STUDN 0 -> blank name/type/description; TYPE 'O' -> re-read candidate; TDESC/TYPDSC re-resolved from TBLFLD; ADDFLG blanked; GOTO START |
| Subroutines | RTRPAY (391-397): CALL SST508 with (SXCFNA, SXCLNA, SXCONA, SNAME) -- builds the 40-character candidate name |
| End (386-387) | TAG END: SETON LR -- no cleanup, no final message |

### 2.3 SXM626FM.DSPF (71 lines)

One record format, `DSPSIZ(24 80 *DS3)`, `CHGINPDFT`, `MSGLOC(24)`, `PRINT`,
`ROLLUP(88)`, `ROLLDOWN(89)` (F-spec keywords, lines 5-10):

- **SCRN1** (`CF02`, `CF07`, `CF01`, `CF09`, `CF03`, `KEEP`, lines 13-19) --
  the panel: program id literal "SXM626" (row 1 col 2, white); CTLCTR caption
  via `REFFLD(CTLCTR MENUCTL)` (row 1 col 18, RI, white); "Date:" + SCDATE 8Y 0
  with century (row 1 col 71, HI, yellow, EDTWRD '  /  /    '); title literal
  "  Licencee Candidates Exam Application  " (row 2 col 18, RI, white);
  "Time:" + the DDS **TIME** reserved word (row 2 col 71, yellow); the `ERROR`
  60A **red** line (row 20 col 11); "Exam Application#:" (row 7) with `APP#`
  8Y 0 **input** (BLANKIN, EDTCDE(Z), turquoise, DSPATR(RI)+DSPATR(PC) under
  indicator 21); "Application Type..:" (row 12) with `TYPE` 1A output
  (turquoise) and `TDESC` 40A output (blue); "Candidate Name....:" (row 9) with
  `STUDN` 8Y 0 output (EDTCDE(Z)) and `SNAME` 40A output (pink);
  "Candidate Type....:" (row 10) with `CTYPE` 1A output and `TYPDSC` 40A
  output (blue); legend row 22: "Cmd 01 = Return" (col 2), "Cmd 02 = Srch
  Application" (col 24), "Cmd 03 = View Subject Taken" (col 53); legend row 23:
  "Cmd 07 = Accept" (col 2, red), "Cmd 09 = Add Record" (col 62, pink).

`APP#` is the **only input field**; everything else is output or literal.

## 3. Functional Specification

### 3.1 What the module does (business language)

- Shows one examination application at a time: number, candidate number and
  name, candidate type and description, application type and description.
- Lets the operator search an application by prompted number (Cmd 02) and open
  it for work in SXM627.
- Lets the operator start a new application (Cmd 09), which SXM627 performs.
- Validates an application on Enter/Cmd 07 (exists; belongs to a licensee
  centre; is not a non-licensee type; has a valid candidate) and, on Cmd 07
  with a passing chain, hands it to SXM627 for change.
- Views the subjects taken for a validated application via SXM537 (Cmd 03).
- Steps forward and backward through the application file with the scroll
  keys, skipping non-licensee applications and wrapping at both ends.
- Refuses blank/unknown/non-licensee applications with one of four messages
  and, in that pass, hands nothing on.

### 3.2 Inputs (panel fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| Exam Application# | APP# | 8Y 0, EDTCDE(Z), turquoise, BLANKIN | required for F3 and Enter/F7 (ERR,1) | BR-004, BR-009 (V1) |

Everything else on the screen is output. There is no candidate field, no
confirm field, no command field and no month/period field: the application
number alone selects the record.

### 3.3 Processing (per key)

- **F1 (Cmd 01)**: end tag, LR on, return (line 57, lines 386-387).
- **F2 (Cmd 02)**: CALL SXM579 with APP#; 0 returned -> re-display; otherwise
  chain SXMEAP (miss -> ERR,2), copy candidate number/type to the display,
  blank ADDFLG, GOTO TAG02 (lines 62-86).
- **F3 (Cmd 03)**: APP# non-zero (ERR,1); chain SXMEAP (ERR,2); type not '1'
  (ERR,4); FLAG = 'C' when SXESTS = 'C' else blank; copy candidate number,
  type, exam grade; chain SXMCAN -- found: type must be 'S'/'L' (ERR,4), build
  name, set CTYPE; not found: blank SNAME; TDESC from TBLFLD ('STTYPE'); grade
  name from SGMGRD (blank on miss); CALL SXM537 with 8 parameters; re-display
  (lines 90-161).
- **F9 (Cmd 09)**: ADDFLG = 'A'; GOTO TAG02 (lines 165-168, 344-350).
- **Scroll up (88) / scroll down (89)**: next/previous application record
  loops with type-'1' skip and end-of-file wrap (lines 170-259).
- **Enter / F7 (fall-through)**: APP# non-zero (ERR,1); chain SXMEAP (ERR,2);
  chain SXESTR in SFCMST (ERR,3); type not '1' (ERR,4); chain SXMCAN -- found:
  type must be 'S'/'L' (ERR,4), build name, set CTYPE, TYPDSC from TBLFLD; not
  found: blank SNAME; TDESC from TBLFLD ('STTYPE'); final CTYPE must be
  'S'/'L' (ERR,4); then F7 not pressed -> re-display, F7 pressed -> TAG02
  (lines 263-342).
- **TAG02 (shared hand-over)**: CALL SXM627 (INNUMB, APP#, STUDN, TYPE,
  ADDFLG); post-return refresh: STUDN 0 -> blank SNAME/TYPE/TDESC; TYPE 'O' ->
  re-chain SXMCAN (N98: name + CTYPE; 98: blank SNAME); TDESC/TYPDSC
  re-resolved from TBLFLD; ADDFLG blanked; re-display (lines 344-384).

### 3.4 Outputs

- No business-file writes, no print file, no spooled output, no data area.
- `CALL SXM579` once per F2: parameter APP# (8 0, by reference -- SXM579 may
  change it). Effect beyond the return value: "Unable to determine from source
  code."
- `CALL SXM627` once per F9 / F7 / F2-found: parameters INNUMB, APP#, STUDN,
  TYPE, ADDFLG ('A' on F9, blank otherwise). Effect: "Unable to determine from
  source code."
- `CALL SXM537` once per F3: eight parameters (INNUMB, APP#, GRADE, STUDN,
  SNAME, SXSCAT, TDESC, FLAG). Effect: "Unable to determine from source code."
- Screen output only: the application display fields, the candidate name, the
  two descriptions, the system date/time and the error line.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S687 "Licencee Examination Application" (menu name from the module reference, not from source) | entry |
| Controller | SXM626CL | SGM580 gate + one-parameter hand-off; no batch side |
| Presentation | SXM626FM (SCRN1) | single 24x80 panel, 5 function keys + scroll keys |
| Application logic | SXM626.RPG | dispatch, navigation loops, validation chain, display refresh |
| Data access | SXMEAP, SXMCAN, SFCMST, SGMGRD, TBLFLD, MENUCTL -- all read-only | no output file |
| Services | SGM580 (auth, via CLP), DATE10, DAT507, SST508 (name build) | family utilities |
| Write layer | SXM627 (add/change) | **NOT STAGED**; SXM579 (prompt) and SXM537 (view) also not staged |

## 5. Process Flow

```mermaid
flowchart TD
    A["Menu S687 calls SXM626CL"] --> B["RTVUSRPRF and SGM580 with PRGNM SXM626 MINLVL 1"]
    B --> C{"Cancel code OK"}
    C -- "no" --> Z["End - nothing runs"]
    C -- "yes" --> D["CALL SXM626 with internal user number only"]
    D --> E["MENUCTL caption, DATE10 system date, panel displayed"]
    E --> F{"Key or Enter"}
    F -- "F1 Cmd 01" --> Y["Return - end of program"]
    F -- "F2 Cmd 02" --> G["SXM579 prompts for application number"]
    G --> H{"Number returned"}
    H -- "zero, cancelled" --> E
    H -- "number" --> I{"Application in SXMEAP"}
    I -- "no" --> M2["Message ERR 2, number box highlighted"]
    I -- "yes" --> T["Open application in SXM627"]
    M2 --> E
    F -- "F9 Cmd 09" --> U["Add flag set to A, open application in SXM627"]
    U --> T
    T --> R["Refresh display after SXM627"]
    R --> E
    F -- "F3 Cmd 03" --> V{"Number non-zero, exists, not type 1, candidate S or L"}
    V -- "no" --> M3["Message ERR 1 or ERR 2 or ERR 4, number box highlighted"]
    V -- "yes" --> W["SXM537 displays subjects taken"]
    M3 --> E
    W --> E
    F -- "scroll up 88" --> X["Next application record, type 1 skipped, file-end wrap leaves stale display"]
    F -- "scroll down 89" --> X2["Previous application record, type 1 skipped, file-start wrap leaves stale display"]
    X --> E
    X2 --> E
    F -- "Enter or F7" --> K{"Validation chain: number non-zero, exists, establishment in licensee master, not type 1, candidate S or L"}
    K -- "no" --> M4["Message ERR 1 to ERR 4, number box highlighted"]
    K -- "yes, F7 not pressed" --> R
    K -- "yes, F7 pressed" --> T
    M4 --> E
```

Figure 1 -- process flow (render separately).

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | SGM580 returns CANCOD <> 'OK' | controller ends; panel never called | CLP 21-23 |
| D2 | indicator KA (F1) | GOTO END, SETON LR | RPG 57, 386-387 |
| D3 | indicator KB (F2) | CALL SXM579 with APP# | RPG 62-66 |
| D4 | F2: APP# = 0 after SXM579 | re-display, no error (prompt cancelled) | RPG 67-68 |
| D5 | F2: CHAIN SXMEAP misses (97) | ERR,2 + SETON 21 + re-display | RPG 71-77 |
| D6 | F2: found (N97) | STUDN = SXNUMB, TYPE = SXTYPE, ADDFLG blank, GOTO TAG02 | RPG 78-84 |
| D7 | indicator KC (F3) | subjects-view path | RPG 90 |
| D8 | F3: APP# = 0 | ERR,1 + SETON 21 | RPG 91-95 |
| D9 | F3: CHAIN SXMEAP misses (97) | ERR,2 + SETON 21 | RPG 97-103 |
| D10 | F3: TYPE (display field, previous-pass value -- see 23.6) = '1' | ERR,4 + SETON 21 | RPG 105-109 |
| D11 | F3: SXESTS = 'C' | FLAG = 'C', else blank | RPG 111-115 |
| D12 | F3: candidate found (N98): SXNTYP not 'S' and not 'L' | ERR,4 + SETON 21 | RPG 122-128 |
| D13 | F3: candidate found | name built (RTRPAY), CTYPE = SXNTYP; candidate missed (98): SNAME blanked, CTYPE stale | RPG 129-132 |
| D14 | F3: TYPE not blank | TDESC from TBLFLD ('STTYPE', TYPE), blank on miss | RPG 134-141 |
| D15 | F3: CHAIN SGMGRD misses (85) | GRADE blanked, else SXMGNM | RPG 143-146 |
| D16 | F3: (after all) | CALL SXM537 (8 params), re-display | RPG 148-159 |
| D17 | indicator KI (F9) | ADDFLG = 'A', GOTO TAG02 | RPG 165-168 |
| D18 | indicator 88 (scroll up) | READ SXMEAP forward; EOF: STUDN 0, SETLL STUDN, re-READ only if the positioning fails (on success the screen keeps the previous values -- wrap defect); TYPE = '1': repeat; else fill screen | RPG 170-214 |
| D19 | indicator 89 (scroll down) | READP backward; EOF: APP# = *HIVAL, SETGT APP#, re-READP only if the positioning fails (same wrap defect); TYPE = '1': repeat; else fill screen | RPG 216-259 |
| D20 | fall-through (Enter/F7): APP# = 0 | ERR,1 + SETON 21 | RPG 263-266 |
| D21 | fall-through: CHAIN SXMEAP misses (97) | ERR,2 + SETON 21 | RPG 269-270, 327-331 |
| D22 | fall-through: CHAIN SFCMST on SXESTR misses (92) | ERR,3 + SETON 21 | RPG 272-277 |
| D23 | fall-through: SXTYPE = '1' | ERR,4 + SETON 21 | RPG 281-284 |
| D24 | fall-through: candidate found (N98): SXNTYP not 'S' and not 'L' | ERR,4 + SETON 21; found: CTYPE = SXNTYP, TYPDSC from TBLFLD, name built; missed (98): SNAME blanked | RPG 286-311 |
| D25 | fall-through: TYPE not blank | TDESC from TBLFLD ('STTYPE', TYPE), blank on miss | RPG 314-323 |
| D26 | fall-through: display CTYPE not 'S' and not 'L' | ERR,4 + SETON 21 (stale-value caveat, see 23.5) | RPG 334-339 |
| D27 | fall-through: F7 not pressed (NKG) | re-display; F7 pressed: GOTO TAG02 | RPG 342 |
| D28 | TAG02 | CALL SXM627 (INNUMB, APP#, STUDN, TYPE, ADDFLG) | RPG 344-350 |
| D29 | after SXM627: STUDN = 0 | SNAME/TYPE/TDESC blanked | RPG 352-356 |
| D30 | after SXM627: TYPE = 'O' | re-chain SXMCAN: N98 name + CTYPE; 98 SNAME blank | RPG 358-363 |
| D31 | after SXM627: TYPE / CTYPE not blank | TDESC / TYPDSC re-resolved from TBLFLD; ADDFLG blanked; re-display | RPG 365-384 |

Indicator map: 21 = error highlight (APP# RI+PC; cleared with 22-27 on every
pass by `MOVEA '0000000' *IN,21`, line 54); 55 = EOF in the SXMEAP navigation
loops; 85 = CHAIN SGMGRD miss; 88 = scroll up (next record); 89 = scroll down
(previous record); 92 = CHAIN SFCMST miss (licensee gate); 96 = CHAIN SXMCAN
miss in the two unreachable nav-loop lines; 97 = CHAIN SXMEAP miss and the
start-up MENUCTL chain (unhandled); 98 = CHAIN SXMCAN miss; 99 = CHAIN TBLFLD
miss (description blanked); KA = F1, KB = F2, KC = F3, KI = F9, KG = F7 (only
the "not pressed" test NKG is used).

## 7. State Transitions

The module keeps no persistent state of its own. The lifecycle of one session
is: AUTHORIZED (SGM580) -> DISPLAYED (panel shown) -> a loop of transitions:
SEARCHED (F2: prompted number resolved), VIEWED (F3: SXM537 shown),
NAVIGATED (88/89: next/previous record), VALIDATED or VALIDATION_FAILED
(Enter/F7: message + redisplay, nothing handed on), DISPATCHED (F9/F7/F2-found:
one call to SXM627, display refreshed from what it leaves behind) -> EXIT (F1,
LR on). The only intra-session state is the file position of SXMEAP (carried
between navigation steps and chain calls) and the display fields APP#, STUDN,
SNAME, TYPE, CTYPE, TDESC, TYPDSC, ADDFLG. The application record itself
changes only inside SXM627: "Unable to determine from source code."

## 8. Business Rules

# Licencee Examination Application

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Licencee Examination Application module
(menu S687: controller program SXM626CL, interactive program SXM626, display
file SXM626FM) in plain business language. It is one of four module documents;
the companion documents are the User Stories, the ERD, and the Complete
Functional Specification (which embeds this wiki in full).

The module is the entry (maintenance) screen for examination applications of
candidates from Licencee centres. From a single screen the user can search an
application by number, browse applications in sequence, view the subjects
taken for an application, add a new application, and update an existing
application. All data writing is delegated to the application detail program
SXM627 (source not staged); SXM626 itself only reads, validates and displays.

Source basis: staged members SXM626CL.CLP (31 lines), SXM626.RPG (404 lines),
SXM626FM.DSPF (71 lines) in
01_SOURCE_FILE\SXM626CL_Licencee_Examination_Application. No live system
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

The Licencee Examination Application menu (S687) supports head-office
administration of examination applications submitted by candidates from
Licencee centres. The user works from one screen (green-screen title:
'  Licencee Candidates Exam Application  ') and can:

- search an existing application by number (Cmd 02) and hand it to the
  application detail program,
- view the subjects taken for an application (Cmd 03),
- add a new application (Cmd 09),
- validate and update an application by typing its number and pressing Cmd 07
  (Accept),
- validate only, without changing anything (plain Enter),
- browse applications one after another with the rollup / rollown keys.

| Program | Type | Purpose |
|---|---|---|
| SXM626CL | CL controller | Access check (SGM580, user group 'SCH', minimum level 1, program 'SXM626'); then runs SXM626 in the same job |
| SXM626 | Interactive RPG | The single screen: search, browse, view, add, update, validate; delegates all writing to SXM627 and the subjects-taken display to SXM537 |
| SXM626FM | Display file | The one screen (24 rows by 80 columns), five command functions (01, 02, 03, 07, 09) plus rollup / rollown |
| SXM579 | Search program | Exam application number search, invoked by Cmd 02 (source not staged: Unable to determine from source code) |
| SXM627 | Application detail program | The add/update engine, invoked by Cmd 02, Cmd 09 and Enter (source not staged: Unable to determine from source code) |
| SXM537 | Subjects-taken display program | Invoked by Cmd 03 (source not staged: Unable to determine from source code) |
| SST508 | Name utility | Builds the 40-character candidate display name from the candidate's name fields (Available) |
| DATE10 / DAT507 | Date utilities | System date with century; date format conversion (Available) |

The module performs no direct write to any database file: every add or change
is delegated to SXM627. There is no delete path on this screen (whether SXM627
offers one: Unable to determine from source code). No batch job is submitted;
all work runs in the user's own job.

## 2. How to Access This Module

This module is offered as menu option "Licencee Examination Application" (S No
687) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SXM626'); a user who fails the check never sees the screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 687) | (option number not confirmed from source) | SXM626CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SXM626-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Licencee Examination Application Screen | P0 | BR-001, BR-002, BR-003, BR-004 |
| US-002 | Search an Application by Number | P0 | BR-006 |
| US-003 | View the Subjects Taken for an Application | P0 | BR-007, BR-013, BR-014, BR-015 |
| US-004 | Add a New Application | P0 | BR-008, BR-014, BR-017 |
| US-005 | Update an Existing Application | P0 | BR-009, BR-010, BR-015, BR-016 |
| US-006 | Validate an Application Without Changing It | P1 | BR-009, BR-012 |
| US-007 | Browse Applications in Sequence | P1 | BR-011, BR-014, BR-015 |
| US-008 | Return to the Menu | P0 | BR-005 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in user ID and runs the standard access
check SGM580 with user group 'SCH', minimum access level 1 (variable &MINLVL
initialized to 1) and program name 'SXM626' (variable &PRGNM initialized to
'SXM626' -- the module's own name, no cross-naming quirk). If the returned
cancel code is not 'OK', the controller ends immediately: no screen, no
processing, and no message raised by the controller itself (the failure
presentation is the shared check program's own). On success the internal user
number returned by the check (&INNBR) is passed to the interactive program.

Source: SXM626CL.CLP -- RTVUSRPRF RTNUSRPRF(&ASUSR); CALL PGM(SGM580)
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL);
IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END)); CALL PGM(SXM626)
PARM(&INNBR).

### BR-002: All work runs in the user's own job

The controller calls the interactive program directly. It submits no batch
job (no SBMJOB statement) and posts no job-queue message (no MSGJOBQ call).
All screen processing, validation, and the delegated SXM579 / SXM627 / SXM537
work happens synchronously inside the user's own job.

Source: SXM626CL.CLP -- the only program calls are SGM580 and SXM626; the CLP
contains no SBMJOB and no MSGJOBQ.

### BR-003: The screen carries the system date and time

At program start the system date with century is fetched (DATE10) and the
current time is read. The date is converted to year-month-day form (DAT507)
for program use, and the day-month-year form is displayed on the screen
(shown as DD/MM/YYYY). A year-month-day copy is also stored in a program
field, but it is never used again (dead assignment, observation in the
Functional Specification).

Source: SXM626.RPG -- CALL 'DATE10' PARM SCDATE, TIME TTIME, CALL 'DAT507'
with 'DMY' input and 'YMD' output, Z-ADD OTDATE CURYMD; SXM626FM.DSPF --
'Date:' / 'Time:' labels and the date / time fields on rows 1 and 2.

### BR-004: Only the exam application number is user input on the main screen

The screen has a single input field: Exam Application# (8-digit number,
zero-suppressed display). The candidate number, candidate name, candidate
type, application type and both description fields are display-only. The user
therefore identifies an application either by typing its number or through
the Cmd 02 search.

Source: SXM626FM.DSPF -- APP# is the only field with the B (both input and
output) attribute; STUDN, SNAME, CTYPE, TYPDSC, TYPE, TDESC are O (output)
only.

### BR-005: Cmd 01 Return ends the module at any time

Pressing Cmd 01 (F1) ends the program immediately. The module holds no
working files or temporary data, so no cleanup is needed.

Source: SXM626.RPG -- F1 test GOTO END; END TAG followed by SETON LR (end of
program).

### BR-006: Cmd 02 Search finds an application and hands it to the detail program in update mode

Cmd 02 (F2) blanks the application number and calls the search program
SXM579, which returns an application number. If the search returns zero
(nothing selected), the screen is simply re-displayed. Otherwise the number
must exist in the exam application file (SXMEAP): if it does not, error 02 is
shown and the number field is locked. If it does, the record's candidate
number and application type are loaded onto the screen and the application is
handed to the detail program SXM627 in update mode (add flag blank). The
search can be repeated. The behaviour of the SXM579 search screen itself is
Unable to determine from source code (SXM579 not staged).

Source: SXM626.RPG -- F2 loop: Z-ADD *ZERO APP#, MOVEL *BLANK ADDFLG, CALL
'SXM579' PARM APP#, APP# IFEQ 0 re-displays, CHAIN SXMEAP with error 02 on
miss, on hit STUDN = SXNUMB and TYPE = SXTYPE, ADDFLG blank, jump to the
detail-program call (SXM627).

### BR-007: Cmd 03 displays the subjects taken for an application

Cmd 03 (F3) requires a non-zero application number (error 01) and a record
that exists in SXMEAP (error 02). An application of type '1' is rejected with
error 04 (see BR-015). If the application's status field is 'C' (cancelled),
a cancelled flag is set and passed to the display program. If the
candidate record does not exist, the name is displayed blank (no error on
this path for the missing candidate itself); if it exists, the candidate type
must be 'S' or 'L' (otherwise error 04). Implementation note (as coded): the
type '1' test on this path reads the application type value already on the
screen from the previous pass; the chained record's type is copied onto the
screen afterwards, so the test effectively fires against the previously
displayed value. The candidate
display name is built by SST508, the application type description and the
grade name (from the grade master SGMGRD) are looked up, and the subjects
taken display program SXM537 is invoked with the internal user number, the
application number, the grade name, the candidate number, the candidate name,
the exam category from the application record, the type description, and the
cancelled flag. The view can be repeated. The content of the SXM537 display
is Unable to determine from source code (SXM537 not staged).

Source: SXM626.RPG -- F3 loop: APP# zero test (error 01), CHAIN SXMEAP (error
02), TYPE '1' test (error 04), SXESTS 'C' flag, CHAIN SXMCAN (miss blanks the
name, hit requires type 'S' or 'L'), EXSR RTRPAY (SST508), TBLFLD type
description lookup, CHAIN SGMGRD grade-name lookup, CALL 'SXM537' with eight
parameters.

### BR-008: Cmd 09 Add hands the screen to the detail program in add mode

Cmd 09 (F9) sets the add flag to 'A' and hands the current screen values to
SXM627: the internal user number, the application number entered on the
screen (zero if none entered), the candidate number (zero at screen level), a
blank application type, and the add flag 'A'. After SXM627 returns: if the
returned candidate number is zero, the candidate name, application type and
type description are cleared; if the returned application type is 'O', the
candidate record is looked up to fill the name and candidate type; the
application type and candidate type descriptions are looked up from the
reference table; the add flag is cleared and the screen is re-displayed. The
main screen performs no record-existence re-check after the add path (the
check chain of BR-009 is not run after Cmd 09). Whether SXM627 writes the new
record, allocates or checks the application number, or offers any delete
function is Unable to determine from source code (SXM627 not staged).

Source: SXM626.RPG -- F9 loop sets the add flag to 'A' and jumps to the
detail-program call (SXM627 with INNUMB, APP#, STUDN, TYPE, ADDFLG); the
post-call block clears or fills the display fields as described.

### BR-009: The shared validation chain (plain Enter and Cmd 07 Accept)

Both plain Enter (no command key) and Cmd 07 (F7, Accept) run the same "check
record exist" validation chain: (1) the application number must not be zero
(error 01); (2) the record must exist in SXMEAP (error 02); (3) the record's
exam centre code must exist in the Licencee centre master SFCMST (error 03,
see BR-016); (4) an application type of '1' is rejected (error 04); (5) the
candidate record in SXMCAN is looked up -- if found, its type must be 'S' or
'L' (otherwise error 04) and its name is retrieved; if the candidate record
is missing, the name is blanked (note: the final candidate type check then
tests whatever candidate type value was already on screen, see BR-012 and
Known Gaps); (6) the application type description is looked up. The two keys
then diverge: plain Enter re-displays the screen and hands nothing on, while
Cmd 07 Accept hands the application to SXM627 in update mode (add flag blank)
-- see BR-010.

Source: SXM626.RPG -- the "Check record exist" block: APP# zero test (error
01), CHAIN SXMEAP (error 02), CHAIN SFCMST (error 03), TYPE '1' test (error
04), CHAIN SXMCAN (type 'S'/'L' test, error 04; miss blanks the name), final
candidate type check (error 04), TBLFLD type description lookup; then the
F7 indicator decides the outcome (see BR-010).

### BR-010: Cmd 07 Accept hands the application to the detail program in update mode

Cmd 07 (F7) is the update trigger: after the validation chain of BR-009
passes, the program falls through to the detail-program call and hands the
application to SXM627 with the add flag blank (update mode). Plain Enter runs
the same chain but, after a pass, simply re-displays the screen -- SXM627 is
NOT called on plain Enter. As-coded behaviour, traced directly from the F7
indicator test (flagged in Known Gaps because it contradicts a naive reading
of the screen legend, where "Accept" could be mistaken for validate-only).

Source: SXM626.RPG -- after the "Check record exist" block the test "F7 not
pressed" (NKG) jumps back to the screen; when F7 WAS pressed the program
falls through to the detail-program call (SXM627) with the add flag blank.

### BR-011: Rollup / rollown browse the application file in sequence

The rollup key displays the next application record: on reaching the end of
the file the program tries to wrap around to the first record by positioning
to a zero candidate number, but it only re-reads the file if that positioning
fails; when the positioning succeeds, no read follows, so the displayed
fields keep the values of the last record read (the forward browse does not
visibly wrap -- reported as a source defect). The rollown key displays the
previous record; at the first record it positions to the last record but,
like the forward direction, does not re-read it, so the screen keeps showing
the first record's values until the next key press (the backward browse does
not visibly wrap either -- the same source defect). In both
directions, application records of type '1' are skipped (not displayed). Each
browsed record loads its application number, candidate number, application
type, candidate name and candidate type, plus the table-driven descriptions,
onto the main screen.

Source: SXM626.RPG -- rollup block (READ, end-of-file wrap via SETLL to a
zero candidate number with the follow-up READ conditional on positioning
failure) and rollown block (READP, wrap via SETGT to the highest value;
the follow-up READP runs only if the positioning fails); both skip type '1'
records; SXM626FM.DSPF -- ROLLUP and
ROLLDOWN key definitions.

### BR-012: Errors lock the application number field and clear on the next key

Any validation failure loads the message onto the red error line (row 20) and
sets indicator 21, which displays the Exam Application# field in reverse video
and protects it (it cannot be entered). At the start of every screen pass the
error indicator is cleared and the error line is blanked, so the message and
the field lock last for one screen display.

Source: SXM626.RPG -- at the top of each screen pass indicator 21 is cleared
and the error field is blanked; every error path loads the message and sets
indicator 21; SXM626FM.DSPF -- the error field on row 20 (red) and the
reverse-video / protect attributes under indicator 21 on the application
number field.

### BR-013: The candidate display name is built by a shared name utility

Whenever a candidate record is found, SST508 is called with the candidate's
three name fields as they appear on SXMCAN and the resulting 40-character
display name is shown on the screen.

Source: SXM626.RPG -- subroutine RTRPAY: CALL 'SST508' PARM SXCFNA, SXCLNA,
SXCONA, SNAME; SST508 staged in _SUBPROGRAMS (SAVED: "Concatenate name into
40-char string").

### BR-014: Application type and candidate type descriptions are table-driven

Application type descriptions are looked up in the table field file TBLFLD
under table name 'STTYPE' with the type code as key; candidate type
descriptions under table name 'SXNTYP'. A code not present in the table
yields a blank description (no error is raised). The contents of these table
partitions are data, not source: the business labels of the individual codes
(other than the special handling of '1' and 'O' described in this document)
are Unable to determine from source code.

Source: SXM626.RPG -- repeated two-key lookups (table name plus code, each 6
characters) against TBLFLD with table name 'STTYPE' for the application type
and 'SXNTYP' for the candidate type.

### BR-015: Applications of type '1' are out of scope for this module

An application of type '1' is rejected with error 04 in the view (Cmd 03) and
update/accept (Enter, Cmd 07) paths, and is skipped (not displayed) in the
rollup / rollown browse. The module is for Licencee centre applications and
the error 04 message identifies such applications as "not from Licencee
centre". The full list of application type codes is data in the 'STTYPE'
table partition: Unable to determine from source code.

Source: SXM626.RPG -- TYPE '1' tests in the Cmd 03 block, the "Check record
exist" block, and the skip tests in both browse blocks; error message 04.

### BR-016: The application must belong to a known Licencee centre

On the Enter / Cmd 07 path, the application record's exam centre code (field
SXESTR) is chained against the Licencee centre master (SFCMST); if no such
centre exists, error 03 ("Application is not for Licencee centre, please
check !") is shown and the number field is locked. Note that this check is
NOT performed on the Cmd 02 search, Cmd 03 view, Cmd 09 add or browse paths
(as coded).

Source: SXM626.RPG -- CHAIN SFCMST keyed on the application record's exam
centre field, inside the "Check record exist" block only; error 03.

### BR-017: The main program writes nothing itself; there is no delete path on this screen

SXM626 opens its data files for read-only keyed access (no update attribute
on any file) and performs all adds and changes through SXM627. There is no
delete command on the SXM626FM screen; whether deletion is available inside
SXM627 is Unable to determine from source code.

Source: SXM626.RPG -- all file specs are keyed disk reads with no update
attribute; SXM626FM.DSPF -- no delete command function; SXM627 not staged.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Licencee Examination Application" from the menu; the
   controller SXM626CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SXM626'). If the check does not return OK, the run ends silently.
3. The screen is shown: application number (the only input field), candidate
   and type lines, the system date and time, and the command legend.
4. The user works through the screen:
   - Cmd 02: search for an application number; a hit loads the record and
     opens the detail program (update mode).
   - Cmd 03: after validating the number, record, type and candidate, show
     the subjects taken via SXM537.
   - Cmd 09: hand the screen to the detail program in add mode.
   - Enter: run the full validation chain and re-display the screen (nothing
     is handed on).
   - Cmd 07: run the same validation chain; on a pass open the detail
     program in update mode.
   - Rollup / rollown: step through the application file (type '1' skipped).
5. Any failed validation shows the message on the error line and locks the
   application number field for one screen pass.
6. Cmd 01 ends the module at any time.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Licencee Examination Application S687"] --> B["Controller SXM626CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SXM626"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no message"]
    D -- "yes" --> F["Screen shown: application number, candidate, type, date and time"]
    F --> G{"User key"}
    G -- "Cmd 01 Return" --> H["End of program"]
    G -- "Cmd 02 Search" --> I["Search SXM579 returns an application number"]
    I --> J{"Number found"}
    J -- "no" --> F
    J -- "yes" --> K{"Record exists in SXMEAP"}
    K -- "no" --> R2["Error 02, number locked"]
    R2 --> F
    K -- "yes" --> L["Detail program SXM627 opens in update mode"]
    L --> F
    G -- "Cmd 03 View" --> M{"Number, record, type, candidate all valid"}
    M -- "no" --> R3["Error 01, 02 or 04, number locked"]
    R3 --> F
    M -- "yes" --> N["Subjects taken display SXM537"]
    N --> F
    G -- "Cmd 09 Add" --> O["Detail program SXM627 opens in add mode"]
    O --> F
    G -- "plain Enter" --> P{"Full check chain passes: number, record, Licencee centre, type, candidate"}
    P -- "no" --> R4["Error 01, 02, 03 or 04, number locked"]
    R4 --> F
    P -- "yes" --> U["Screen re-displayed, nothing handed on"]
    U --> F
    G -- "Cmd 07 Accept" --> T{"Same check chain as Enter"}
    T -- "no" --> R5["Error shown, number locked"]
    R5 --> F
    T -- "yes" --> S["Detail program SXM627 opens in update mode"]
    S --> F
    G -- "Rollup or rollown" --> V["Next or previous SXMEAP record, type 1 skipped"]
    V --> F
```

## 6. Validation Rules

All validations run in the interactive program on the main screen. Any
failure loads the message onto the error line, locks the application number
field (reverse video, protected), and re-displays the screen.

| # | Rule | Field or Condition | What Happens if it Fails | Applied on |
|---|---|---|---|---|
| V1 | Application number required | Exam Application# zero / blank | "Examination Application# cannot be blank !"; number locked | Cmd 03, Enter, Cmd 07 |
| V2 | Application must exist | Number not found in SXMEAP | "Examination Application# not exist, please check !"; number locked | Cmd 02 (after search), Cmd 03, Enter, Cmd 07 |
| V3 | Application must belong to a known Licencee centre | Exam centre code not found in SFCMST | "Application is not for Licencee centre, please check !"; number locked | Enter, Cmd 07 only |
| V4 | Application type '1' not allowed | Application type = '1' | "Application candidate is not from Licencee centre, pls check !"; number locked | Cmd 03, Enter, Cmd 07 (skipped in browse) |
| V5 | Candidate type must be 'S' or 'L' | Candidate type neither 'S' nor 'L' | "Application candidate is not from Licencee centre, pls check !"; number locked | Cmd 03, Enter, Cmd 07 |

Quirk (as coded): on the Enter / Cmd 07 path, when the candidate record is
missing, the candidate type field is not refreshed; the final candidate type
check (V5) then tests the previous value on screen (often blank), which always
fires error 04 with the "not from Licencee centre" wording even though the
underlying problem is the missing candidate record.

## 7. Data Entities

| Entity (physical file) | Description | Role in this module |
|---|---|---|
| Exam application (SXMEAP) | One examination application: application number (key), candidate number, application type, status, exam centre code, grade number, exam category | Read-only here (search, view, browse, validate); written through SXM627 |
| Candidate (SXMCAN) | Candidate record keyed on candidate number: candidate type, three name fields | Read-only; candidate type and name drive the screen and validations |
| Licencee centre (SFCMST) | Master of Licencee centre codes | Read-only; the centre check on the Enter / Cmd 07 path |
| Grade master (SGMGRD) | Exam grades keyed on grade number, with grade name | Read-only; grade name shown in the subjects taken view |
| Table field (TBLFLD) | Generic reference table keyed on table name + code, with description | Read-only; 'STTYPE' and 'SXNTYP' partitions supply the on-screen descriptions |
| Menu control (MENUCTL) | Screen control lines | Chained once at start; fills the two screen control lines |
| User (resolved by SGM580; no file in this module) | Signed-in user, resolved at entry into an internal user number, a user level, and a school number | Gate at entry; the internal user number is passed to SXM537 and SXM627 |
| Subjects taken record (physical file Unable to determine from source code) | The per-application subjects-taken data shown by Cmd 03 | Read by SXM537 (not staged); layout Unable to determine from source code |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SXM626CL | Access check (user group 'SCH', minimum level 1, program 'SXM626') | Available (staged, _SUBPROGRAMS - SAVED, real content) |
| SXM626 | SXM626CL | The interactive screen program (this module) | Available (SCSRC) -- staged with this module |
| DATE10 | SXM626 | System date with century for the screen header | Available (CTLSRC) |
| DAT507 | SXM626 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| SXM579 | SXM626 | Application number search (Cmd 02) | Not found |
| SXM627 | SXM626 (three paths) | The add / update detail program | Not found |
| SXM537 | SXM626 | Subjects taken display (Cmd 03) | Not found |
| SST508 | SXM626 | Candidate display name concatenation | Available (staged, _SUBPROGRAMS - SAVED) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SXM626FM | SXM626 | The single screen (SCRN1) | Available (SCSRC) -- staged with this module |
| MENUCTL | SXM626 | Control record chained once at start; fills the screen control lines | Available (CTLSRC); file definition staged (_SUBPROGRAMS) |
| SXMEAP | SXM626 | Exam application records (search, view, browse, validate) | Not found (file definition not staged; fields traced from usage) |
| SXMCAN | SXM626 | Candidate records (type and name lookups) | Not found (file definition not staged; fields traced from usage) |
| SFCMST | SXM626 | Licencee centre master (the centre check) | Not found (file definition not staged) |
| SGMGRD | SXM626 | Grade master (grade name for the view) | Not found (file definition not staged) |
| TBLFLD | SXM626 | Reference table ('STTYPE', 'SXNTYP' partitions) | Available (MMSRC; shared reference file) |
| STMST | SXM626 | File spec is commented out (col 7 '*') -- not compiled, not used | Not found (not used) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SXM626' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Search / view / browse | No additional in-program check in the staged source | The internal user number (INNUMB) is received by the screen program but not used for filtering there; it is passed on to SXM537 and SXM627, where any scoping would have to be enforced: Unable to determine from source code (both programs not staged) |
| Add / update | No additional in-program check in the staged source | All writing happens inside SXM627: Unable to determine from source code |

Risk note: the module maintains examination application data that is later
used by the Licencee exam scheduling and reporting modules. No per-school or
per-centre authorization filter exists in the staged source of this module;
whether SXM627 or SXM537 restricts access by school or centre is Unable to
determine from source code. Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). All four entries are used by active code:

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Examination Application# cannot be blank ! | Application number left blank on Cmd 03, Enter or Cmd 07 |
| 02 | Examination Application# not exist, please check ! | Number not found in the exam application file (after Cmd 02 search, Cmd 03, Enter, Cmd 07) |
| 03 | Application is not for Licencee centre, please check ! | The record's exam centre code not found in the Licencee centre master (Enter, Cmd 07 only) |
| 04 | Application candidate is not from Licencee centre, pls check ! | Application type '1', or candidate type not 'S' / 'L', or (on the Enter / Cmd 07 path) the candidate record missing so the stale candidate type value fails the final check |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Detail program not staged | SXM627 (the add/update engine) is not in staging: the actual field-level writes, its own validations, number allocation on add, and whether it offers a delete cannot be documented. The add path performs no record-existence re-check on the main screen afterwards. | BR-008, BR-017; US-004, US-005 |
| Search program not staged | SXM579's search screen behaviour (criteria, result list) is Unable to determine from source code. | BR-006; US-002 |
| Display program not staged | SXM537's subjects-taken content and layout are Unable to determine from source code. | BR-007; US-003 |
| Update is triggered by Cmd 07, not plain Enter | Plain Enter runs the check chain and then merely re-displays; it never calls the detail program. It is Cmd 07 (F7, Accept) that, after a passing chain, hands the application to the detail program in update mode. Traced from the F7 indicator test; flagged because the screen legend "Cmd 07 = Accept" reads naturally as this, but the split is easy to get wrong when testing. | BR-009, BR-010; US-005, US-006 |
| Browse wrap-around defect (both directions) | At the last application, rollup positions to the first record but does not re-read it; at the first application, rollown positions to the last record but likewise does not re-read it. In both directions the screen keeps the previous record's values until the next key press. | BR-011; US-007 |
| Stale candidate type on missing candidate | When the candidate record is missing on the Enter / Cmd 07 path, the final candidate type check tests the previous value (often blank) and always raises error 04 with the "not from Licencee centre" wording. | BR-012; US-005 |
| Licencee centre check only on one path | The SFCMST centre check (error 03) runs only on the Enter / Cmd 07 path, not on search, view, add or browse. | BR-016; US-002, US-003, US-004 |
| Type code meaning partly unknown | Application type and candidate type codes are data in TBLFLD ('STTYPE', 'SXNTYP'); only '1', 'O', 'S' and 'L' behaviours are traceable in source. | BR-014, BR-015 |
| File definitions not staged | SXMEAP, SXMCAN, SFCMST and SGMGRD definitions are not staged; field names above are traced from usage, key layouts and field lengths are Unable to determine from source code. | BR-006 to BR-016 |
| Dead and commented-out code | Both browse blocks contain unreachable code after a jump, the former type-'C' filter is commented out, a converted date field is set but never used, and the STMST file spec is commented out. See the Functional Specification, section 23. | US-007 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SXM579, SXM627 and SXM537** (the search, detail and
   display programs) so the end-to-end add / update / view behaviour,
   including validation and any delete, is known and documented.
2. **Replace the shared date utilities** (DATE10, DAT507) with native IBM i
   date/time handling and the manual DMY/YMD conversions.
3. **Fix the browse wrap-around (both directions)**: read the record after the
   end-of-file positioning so rollup and rollown actually wrap.
4. **Document the Enter vs Cmd 07 semantics in the operator guide**: plain
   Enter re-validates and re-displays only; Cmd 07 (Accept) is the update
   trigger that hands the application to the detail program.
5. **Fix the missing-candidate error path**: clear or refresh the candidate
   type when the candidate record is absent, or issue a dedicated message, so
   error 04 is not raised with misleading wording.
6. **Remove dead and commented-out code**: the unreachable lines in both
   browse blocks, the commented-out type-'C' filter, the unused converted
   date field, the unused STMST file spec, and the unused CL variables.
7. **Document the reference data**: publish the 'STTYPE' and 'SXNTYP' table
   contents (application type and candidate type codes) as part of the module
   documentation.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM626CL_Licencee_Examination_Application\SXM626FM.DSPF*

## 9. User Stories

# Licencee Examination Application

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Licencee
Examination Application module (SXM626CL/SXM626) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

This is an entry (maintenance) module: it maintains examination applications
for candidates from Licencee centres. The add, update, search, browse and
view paths and their validation chains are documented in full below.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licencee Examination Application (S687) |
| Primary Program | SXM626 |
| Controller | SXM626CL |
| Display file | SXM626FM (single screen, SCRN1) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Examinations / Licencee Applications |
| Primary Users | School / franchise administration users (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM626CL.CLP, SXM626.RPG, SXM626FM.DSPF (staged) |

---

## Story Map Overview

The 8 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the application screen (with the standard entry access check) |
| Epic 2: Search and Browse | US-002, US-007 | Searching an application by number; browsing the application file in sequence |
| Epic 3: View | US-003 | Viewing the subjects taken for an application |
| Epic 4: Maintenance | US-004, US-005, US-006 | Add a new application; update an existing application; validate without changing |
| Epic 5: Exit | US-008 | Returning to the menu |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Licencee Examination Application" (S No 687; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SXM626').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SXM626CL |

---

## Epic 1: Access

---

### US-001 | Open the Licencee Examination Application Screen

**As a** school or franchise administration user,
**I want to** open the "Licencee Candidates Exam Application" screen,
**so that** I can search, view, add and update examination applications for
candidates from Licencee centres.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SXM626'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the whole module runs inside my own job
  (no batch job is submitted, no job-queue message is posted); there is no
  background processing.
- Given the screen opens, then it shows the program reference 'SXM626', the
  title "  Licencee Candidates Exam Application  ", the current system date
  and time, a blank Exam Application# field (the only input field), blank
  candidate and type lines, and the command legend (Cmd 01 Return, Cmd 02
  Search, Cmd 03 View, Cmd 07 Accept, Cmd 09 Add).
- Given I am on the screen, then only the Exam Application# field is
  enterable; the candidate number, candidate name, candidate type,
  application type and both description fields are display-only.
- Given the screen opens, then nothing is written to any file until I take an
  add or update action (and even then the writing is done by the delegated
  detail program, not by this screen).

**Business Rules Covered:** BR-001 (entry access check), BR-002 (in-job
processing), BR-003 (screen date/time), BR-004 (single input field) --
Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Licencee Examination Application -- single screen (record SCRN1,
24 rows by 80 columns). (green-screen title: '  Licencee Candidates Exam
Application  ')

Row 1 shows the program reference 'SXM626' at column 1, the title at column
18, a control line at column 21, "Date:" at column 65 and the current system
date at column 71 (DD/MM/YYYY). Row 2 shows "Time:" at column 65 and the
current system time at column 71. The application number label "Exam
Application#.:" is at row 7, column 12 with the application number field at
row 7, column 32 (8-digit number, zero-suppress, the only input field). The
candidate lines are: "Candidate Name....:" at row 9, column 12 with the
candidate number at column 32 and the candidate name at column 41; "Candidate
Type....:" at row 10, column 12 with the candidate type at column 32 and its
description at column 34. "Application Type..:" is at row 12, column 12 with
the application type at column 32 and its description at column 34. The red
error line is at row 20. Command labels: 'Cmd 01 = Return' at row 22 column 2,
'Cmd 02 = Srch Application' at row 22 column 24, 'Cmd 03 = View Subject
Taken' at row 22 column 53, 'Cmd 07 = Accept' at row 23 column 2, 'Cmd 09 =
Add Record' at row 23 column 62. The rollup / rollown keys step through the
application file.

---

## Epic 2: Search and Browse

---

### US-002 | Search an Application by Number

**As a** school or franchise administration user,
**I want to** search for an existing examination application by number,
**so that** I can load it and hand it to the detail program for update.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the search program
SXM579 is not staged; its screen behaviour is Unable to determine from source
code)

#### Acceptance Criteria

- Given I press Cmd 02 (Search), then the application number field is blanked
  and the search program is invoked.
- Given the search returns nothing (no number selected), then the screen is
  simply re-displayed with no change.
- Given the search returns a number that does not exist in the exam
  application file, then "Examination Application# not exist, please check !"
  is shown and the application number field is locked.
- Given the search returns a number that exists, then the record's candidate
  number and application type are loaded onto the screen and the application
  is handed to the detail program (SXM627) in update mode (add flag blank).
- Given a search loads a record, then I can search again (the search is
  repeatable).

**Business Rules Covered:** BR-006 (search and hand-off) (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** the single application screen. Pressing Cmd 02 (F2) opens the
search program (SXM626FM: 'Cmd 02 = Srch Application' at row 22 column 24).
On a hit the application number, candidate number, candidate name, candidate
type, application type and descriptions populate the display lines.

---

### US-007 | Browse Applications in Sequence

**As a** school or franchise administration user,
**I want to** step through the examination application file one record at a
time,
**so that** I can review applications in sequence without typing each number.

**Priority:** P1 -- Should Have | **Confidence:** Medium (wrap-around in
both directions has a source defect)

#### Acceptance Criteria

- Given I press the rollup key, then the next application record is displayed:
  its application number, candidate number, application type, candidate name
  and candidate type, and the table-driven descriptions, load onto the main
  screen.
- Given I press the rollown key, then the previous application record is
  displayed.
- Given a record's application type is '1', then it is skipped (not
  displayed) in either direction.
- Given I am at the last application and press rollup, then the program tries
  to wrap to the first record but does not re-read it, so the screen keeps
  showing the last record's values (source defect -- the forward browse does
  not visibly wrap).
- Given I am at the first application and press rollown, then the program
  positions to the last record but does not re-read it, so the screen keeps
  showing the first record's values (source defect -- the backward browse
  does not visibly wrap either).

**Business Rules Covered:** BR-011 (sequential browse), BR-014 (table-driven
descriptions), BR-015 (type '1' skipped) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single application screen. The display file defines the
rollup and rollown keys (ROLLUP / ROLLDOWN) which drive the sequential
browse; each step refreshes the application number, candidate and type lines
and their descriptions.

---

## Epic 3: View

---

### US-003 | View the Subjects Taken for an Application

**As a** school or franchise administration user,
**I want to** view the subjects taken for an examination application,
**so that** I can confirm what the candidate applied to sit.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the display program
SXM537 is not staged; its content and layout are Unable to determine from
source code)

#### Acceptance Criteria

- Given I leave the application number blank and press Cmd 03 (View), then
  "Examination Application# cannot be blank !" is shown and the field is
  locked.
- Given the number does not exist in the exam application file, then
  "Examination Application# not exist, please check !" is shown and the field
  is locked.
- Given the application's type is '1', then "Application candidate is not
  from Licencee centre, pls check !" is shown and the field is locked.
- Given the candidate record is missing, then the candidate name is shown
  blank (no error on this path for the missing candidate itself).
- Given the candidate type is neither 'S' nor 'L', then "Application
  candidate is not from Licencee centre, pls check !" is shown and the field
  is locked.
- Given every check passes, then the candidate display name is built, the
  application type description and the grade name are looked up, and the
  subjects taken display program is shown with the internal user number, the
  application number, the grade name, the candidate number, the candidate
  name, the exam category, the type description and a cancelled flag (set
  when the application status is 'C').
- Given I view one application, then I can view another (the view is
  repeatable).

**Business Rules Covered:** BR-007 (view validation and hand-off), BR-013
(candidate name build), BR-014 (type descriptions), BR-015 (type '1'
rejected) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single application screen. Pressing Cmd 03 (F3) after a valid
application number loads the candidate and type lines and opens the subjects
taken display (SXM626FM: 'Cmd 03 = View Subject Taken' at row 22 column 53).

---

## Epic 4: Maintenance

---

### US-004 | Add a New Application

**As a** school or franchise administration user,
**I want to** add a new examination application,
**so that** a candidate from a Licencee centre can be registered for the
examination.

**Priority:** P0 -- Must Have | **Confidence:** Low (the detail program
SXM627 is not staged; the actual writes, number allocation and any delete
cannot be documented)

#### Acceptance Criteria

- Given I type an application number (or none) and press Cmd 09 (Add), then
  the add flag is set and the current screen values (internal user number,
  the entered application number, the candidate number at screen level, a
  blank application type, and the add flag) are handed to the detail program
  in add mode.
- Given the detail program returns with no candidate number, then the
  candidate name, application type and type description are cleared on the
  screen.
- Given the detail program returns an application type of 'O', then the
  candidate record is looked up to fill the candidate name and candidate
  type.
- Given the detail program returns, then the application type and candidate
  type descriptions are looked up from the reference table and the screen is
  re-displayed.
- Given I add a record, then the main screen performs no record-existence
  re-check afterwards (the full check chain is not run after the add path).
- Given the add is confirmed, then the actual write of the new record is
  performed by the detail program: Unable to determine from source code
  (SXM627 not staged).

**Business Rules Covered:** BR-008 (add hand-off and post-processing),
BR-014 (type descriptions), BR-017 (no direct write, no delete path)
(Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single application screen. Pressing Cmd 09 (F9) after typing
the application number hands the screen to the detail program in add mode
(SXM626FM: 'Cmd 09 = Add Record' at row 23 column 62).

---

### US-005 | Update an Existing Application

**As a** school or franchise administration user,
**I want to** update an existing examination application,
**so that** the candidate's application details are corrected.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the update is
delegated to SXM627, which is not staged; this story documents the main
screen's validation chain and hand-off)

#### Acceptance Criteria

- Given I type an application number and press Cmd 07 (Accept), then
  the full "record exists" validation chain runs: the number must not be
  blank (error 01), the record must exist in the exam application file (error
  02), the record's exam centre must exist in the Licencee centre master
  (error 03), the application type must not be '1' (error 04), and the
  candidate type must be 'S' or 'L' (error 04).
- Given any check fails, then the relevant message is shown on the error line
  and the application number field is locked for one screen pass.
- Given the candidate record is missing on this path, then the candidate name
  is blanked and the final candidate type check tests the previous value on
  screen (often blank), which raises error 04 with the "not from Licencee
  centre" wording (source quirk).
- Given every check passes, then the application is handed to the detail
  program (SXM627) in update mode (add flag blank).
- Given I update a record, then the actual field-level changes are performed
  by the detail program: Unable to determine from source code (SXM627 not
  staged).

**Business Rules Covered:** BR-009 (validation chain), BR-010 (Accept update
hand-off), BR-012 (error handling), BR-015 (type '1' rejected), BR-016
(Licencee centre check) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single application screen. Typing the application number and
pressing Cmd 07 (Accept) runs the validation chain and, on a pass,
opens the detail program in update mode.

---

### US-006 | Validate an Application Without Changing It

**As a** school or franchise administration user,
**I want to** validate an application without changing it,
**so that** I can confirm the application is in a valid state before
proceeding.

**Priority:** P1 -- Should Have | **Confidence:** High (validate-only
behaviour is as-coded and traced)

#### Acceptance Criteria

- Given I type an application number and press Enter (no command key), then
  the full validation chain runs (number present, record
  exists, Licencee centre exists, type not '1', candidate type 'S' or 'L').
- Given any check fails, then the relevant message is shown and the
  application number field is locked for one screen pass.
- Given every check passes, then the screen is simply re-displayed and
  nothing is changed (the detail program is NOT called).
- Given I press Enter, then no write occurs and no detail program is opened.

**Business Rules Covered:** BR-009 (Enter validation chain, no hand-off), BR-012 (error
handling) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single application screen. Pressing Enter (no command key) after typing
the application number runs the check chain and re-displays the screen with
no change; the legend 'Cmd 07 = Accept' (row 23 column 2) marks the update
trigger, not this validate-only path.

---

## Epic 5: Exit

---

### US-008 | Return to the Menu

**As a** school or franchise administration user,
**I want to** leave the module at any time,
**so that** I can return to the menu without committing anything.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return) at any time, then the module closes
  immediately.
- Given I leave the module, then no data is written and no temporary data is
  left behind (this module uses no working files).

**Business Rules Covered:** BR-005 (Return ends the module) (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** the single application screen. Pressing Cmd 01 (F1) returns to
the menu (SXM626FM: 'Cmd 01 = Return' at row 22 column 2).

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Detail program not staged | SXM627 (the add/update engine) is not in staging: the actual field-level writes, its own validations, number allocation on add, and whether it offers a delete cannot be documented. | US-004, US-005 |
| Search program not staged | SXM579's search screen behaviour (criteria, result list) is Unable to determine from source code. | US-002 |
| Display program not staged | SXM537's subjects-taken content and layout are Unable to determine from source code. | US-003 |
| Update is triggered by Cmd 07, not plain Enter | Plain Enter runs the check chain and then merely re-displays; it never calls the detail program. It is Cmd 07 (F7, Accept) that, after a passing chain, hands the application to the detail program in update mode. Testers must drive updates via Cmd 07. | US-005, US-006 |
| Browse wrap-around defect (both directions) | At the last application, rollup positions to the first record but does not re-read it; at the first application, rollown positions to the last record but likewise does not re-read it. In both directions the screen keeps the previous record's values until the next key press. | US-007 |
| Stale candidate type on missing candidate | When the candidate record is missing on the Enter / Cmd 07 path, the final candidate type check tests the previous value and always raises error 04 with misleading wording. | US-005 |
| Licencee centre check only on one path | The SFCMST centre check (error 03) runs only on the Enter / Cmd 07 path, not on search, view, add or browse. | US-002, US-003, US-004 |
| Type code meaning partly unknown | Application type and candidate type codes are data in TBLFLD ('STTYPE', 'SXNTYP'); only '1', 'O', 'S' and 'L' behaviours are traceable in source. | US-003, US-005, US-007 |

---

## Considerations for Modernisation

1. **Recover or rebuild SXM579, SXM627 and SXM537** so the end-to-end
   search / add / update / view behaviour, including validation and any
   delete, is known and documented.
2. **Fix the browse wrap-around (both directions)** so rollup and rollown
   actually wrap.
3. **Document the Enter vs Cmd 07 semantics in the operator guide** (plain
   Enter re-validates and re-displays only; Cmd 07 Accept is the update
   trigger).
4. **Fix the missing-candidate error path** so error 04 is not raised with
   misleading wording.
5. **Document the reference data** ('STTYPE' and 'SXNTYP' table contents).

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM626CL_Licencee_Examination_Application\SXM626FM.DSPF*

## 9A. Embedded ERD (Business View)

# Licencee Examination Application

## Entity Relationship Diagram (Business View)

> **Module:** Licencee Examination Application (SXM626CL / SXM626)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMEAP, SXMCAN, SFCMST, SGMGRD, TBLFLD, MENUCTL; SXM626FM (display file, not an entity)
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
| EXAM_APPLICATION | SXMEAP | Exam application number (SXEAP#) | The record maintained: searched, viewed, browsed, validated here; written through SXM627 |
| CANDIDATE | SXMCAN | Candidate number (SXNUMB) | The candidate of the application; type and name drive the screen and validations |
| LICENSEE_CENTRE | SFCMST | Centre code (name Unable to determine from source code) | Licencee centre master; the centre check on the Enter / Cmd 07 path |
| GRADE_MASTER | SGMGRD | Grade number (key field name Unable to determine from source code; chained with the application's grade number) | Exam grades with grade name; grade name shown in the subjects taken view |
| TABLE_FIELD | TBLFLD | Table name + table code (6 + 6 characters) | Reference table; 'STTYPE' and 'SXNTYP' partitions supply the on-screen type descriptions |
| MENU_CONTROL | MENUCTL | Unable to determine from source code (externally keyed file, chained without a visible key field) | Control record chained once at start; fills the two screen control lines |
| USER | (resolved by SGM580; no file in this module) | User ID | Signed-in user; entry access gate; internal user number passed to SXM537 and SXM627 |
| EXAM_SUBJECT | (physical file Unable to determine from source code -- read by SXM537, which is not staged) | Unable to determine from source code | The per-application subjects-taken data displayed by Cmd 03 |

Note: this module writes no data file itself. All adds and updates are
delegated to SXM627 (not staged); the ERD therefore shows SXMEAP as the
written entity with the write path marked as delegated.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_APPLICATION }o--|| CANDIDATE : "candidate number"
    EXAM_APPLICATION }o--|| LICENSEE_CENTRE : "exam centre code"
    EXAM_APPLICATION }o--o| GRADE_MASTER : "grade number"
    EXAM_APPLICATION ||--o{ EXAM_SUBJECT : "application number, via SXM537"
    TABLE_FIELD ||--o{ EXAM_APPLICATION : "STTYPE partition describes application type"
    TABLE_FIELD ||--o{ CANDIDATE : "SXNTYP partition describes candidate type"
    USER ||--o| MENU_CONTROL : "control record chained at entry"
    USER ||--o{ EXAM_APPLICATION : "searches, adds and updates via the module"

    EXAM_APPLICATION {
        string EXAM_APPLICATION_NO PK
        string CANDIDATE_NO
        string APPLICATION_TYPE
        string APPLICATION_STATUS
        string EXAM_CENTRE
        string GRADE_NO
        string EXAM_CATEGORY
    }

    CANDIDATE {
        string CANDIDATE_NO PK
        string CANDIDATE_TYPE
        string NAME_1
        string NAME_2
        string NAME_3
    }

    LICENSEE_CENTRE {
        string CENTRE_CODE PK
    }

    GRADE_MASTER {
        string GRADE_NO PK
        string GRADE_NAME
    }

    TABLE_FIELD {
        string TABLE_NAME PK
        string TABLE_CODE PK
        string DESCRIPTION
    }

    MENU_CONTROL {
        string CONTROL_LINE_1
        string CONTROL_LINE_2
    }

    USER {
        string USER_ID PK
        string INTERNAL_USER_NO
        string USER_LEVEL
        string SCHOOL_NO
    }

    EXAM_SUBJECT {
        string RECORD_LAYOUT
    }
```

The single attribute of EXAM_SUBJECT is a placeholder: the physical file and
its layout are not staged, so no field names are claimed (see section 6).

## 3. Entity Definitions

### 3.1 EXAM_APPLICATION (SXMEAP)

The examination application record. Read-only from this module (search,
view, browse, validate); written through SXM627 (not staged). File
definition not staged: field names below are traced from their use in
SXM626.RPG; field lengths and the key layout are Unable to determine from
source code.

| Field (as used in SXM626) | Type | Business meaning |
|---|---|---|
| EXAM_APPLICATION_NO (SXEAP#) | numeric | Exam application number; the chain key and the only user-input field on the screen |
| CANDIDATE_NO (SXNUMB) | numeric | The candidate of the application; loaded to the screen candidate number |
| APPLICATION_TYPE (SXTYPE) | char | Application type code; '1' out of scope, 'O' triggers candidate lookup after SXM627; description from TBLFLD 'STTYPE' |
| APPLICATION_STATUS (SXESTS) | char | Application status; 'C' sets the cancelled flag passed to SXM537 |
| EXAM_CENTRE (SXESTR) | char | Exam centre code; chained against the Licencee centre master on the Enter / Cmd 07 path |
| GRADE_NO (SXGRDN) | numeric | Grade number; chained against the grade master to fetch the grade name for the view |
| EXAM_CATEGORY (SXSCAT) | char | Exam category; passed to the subjects taken display program |

### 3.2 CANDIDATE (SXMCAN)

The candidate record, keyed on the candidate number. File definition not
staged: field names traced from use in SXM626.RPG; lengths Unable to
determine from source code.

| Field (as used in SXM626) | Type | Business meaning |
|---|---|---|
| CANDIDATE_NO (SXNUMB) | numeric | Candidate number (chain key) |
| CANDIDATE_TYPE (SXNTYP) | char | Candidate type; must be 'S' or 'L' for the application to be valid in this module; description from TBLFLD 'SXNTYP' |
| NAME_1 (SXCFNA) | char | Candidate name field 1 (input to the name utility) |
| NAME_2 (SXCLNA) | char | Candidate name field 2 (input to the name utility) |
| NAME_3 (SXCONA) | char | Candidate name field 3 (input to the name utility) |

The three name fields are concatenated by SST508 into the 40-character
display name shown on the screen; the concatenated name is not stored by
this module.

### 3.3 LICENSEE_CENTRE (SFCMST)

The Licencee centre master. File definition not staged; the key field name
is Unable to determine from source code. Used once in this module: the
application record's exam centre code (SXESTR) is chained against it on the
Enter / Cmd 07 path; a miss raises error 03 ("Application is not for
Licencee centre, please check !").

### 3.4 GRADE_MASTER (SGMGRD)

The exam grade master. File definition not staged. Chained with the
application's grade number (SXGRDN) to fetch the grade name (SXMGNM, 8
characters as used), which is passed to the subjects taken display program.

### 3.5 TABLE_FIELD (TBLFLD)

Generic reference table, keyed on table name + table code (each 6
characters), with a description field. Available (MMSRC; shared reference
file). Two partitions are used by this module:

| Partition (table name) | Codes validated / described |
|---|---|
| STTYPE | Application type codes (SXTYPE); description shown on the screen application type line |
| SXNTYP | Candidate type codes (SXNTYP); description shown on the screen candidate type line |

A code not present in the partition yields a blank description (no error).
The partition contents are data, not source: Unable to determine from source
code.

### 3.6 MENU_CONTROL (MENUCTL)

Menu control file. Chained once at program start (conditional chain, result
indicator not tested); the file's two control lines (same-named fields)
merge with the same-named display-file fields and fill the two screen
control lines. Available (CTLSRC); file definition staged (_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| CONTROL_LINE_1 (CTLCTR) | as staged | First screen control line (row 1, reverse video) |
| CONTROL_LINE_2 (CTLSCR) | as staged | Second screen control line (row 2) |

### 3.7 USER (resolved by SGM580; no physical file in this module)

The signed-in AS/400 user. Resolved at entry by the access check SGM580
(user group 'SCH', minimum access level 1, program name 'SXM626').

| Field | Type | Business meaning |
|---|---|---|
| USER_ID | char 10 | Signed-in AS/400 user ID (read by the controller) |
| INTERNAL_USER_NO | numeric 5 0 | Internal user number returned by the access check; passed to SXM537 and SXM627 |
| USER_LEVEL | numeric 1 0 | User access level returned by the access check |
| SCHOOL_NO | numeric 3 0 | School number returned by the access check (not used further by the staged module source) |

### 3.8 EXAM_SUBJECT (physical file Unable to determine from source code)

The per-application subjects-taken data displayed by Cmd 03. The display is
performed by SXM537, which is not staged; the physical file it reads, its
layout and its key are Unable to determine from source code. The single
diagram attribute RECORD_LAYOUT is a placeholder, not a field claim.

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| EXAM_APPLICATION -- CANDIDATE | Many-to-one | Each application references one candidate by candidate number; the candidate's type and name drive the screen and the 'S' / 'L' validation |
| EXAM_APPLICATION -- LICENSEE_CENTRE | Many-to-one | Each application carries an exam centre code; it is verified against the Licencee centre master on the Enter / Cmd 07 path (error 03 on a miss) |
| EXAM_APPLICATION -- GRADE_MASTER | Many-to-one (optional) | Each application carries a grade number; the grade name is fetched for the subjects taken view (a miss leaves the grade name blank) |
| EXAM_APPLICATION -- EXAM_SUBJECT | One-to-many | The subjects taken for an application are shown by the display program (file and layout not staged) |
| TABLE_FIELD -- EXAM_APPLICATION | One-to-many (reference) | The 'STTYPE' partition describes the application type codes |
| TABLE_FIELD -- CANDIDATE | One-to-many (reference) | The 'SXNTYP' partition describes the candidate type codes |
| USER -- MENU_CONTROL | One-to-one (at entry) | The menu control record is chained once when the screen program starts |
| USER -- EXAM_APPLICATION | One-to-many | Each authorized user searches, adds, updates and browses application records through the module |

## 5. Key Design Notes

1. **Read-only module, delegated writes.** SXM626 opens every data file for
   keyed read-only access; all adds and updates happen inside SXM627 (not
   staged). There is no delete path on the screen.
2. **No foreign-key enforcement.** The Licencee centre check is an
   in-program chain on one path only (Enter / Cmd 07); the candidate, grade
   and table lookups are unenforced lookups. All database integrity between
   SXMEAP, SXMCAN, SFCMST and SGMGRD is by convention, not by constraint.
3. **Type code policy is partly in code.** Application type '1' is rejected
   or skipped by hard-coded tests (this module is for Licencee centre
   applications); candidate type validity ('S' or 'L') is also hard-coded;
   the description of every code is table-driven (TBLFLD).
4. **The display name is derived, not stored.** The candidate's three name
   fields are concatenated at display time by SST508 into the 40-character
   screen name.
5. **Single access gate.** Authorization happens once at entry (SGM580, user
   group 'SCH', minimum level 1, program 'SXM626'); the internal user number
   is passed to SXM537 and SXM627, where any per-school or per-centre
   scoping would have to be enforced (Unable to determine from source code).

## 6. Known Gaps and Migration Notes

- **SXMEAP, SXMCAN, SFCMST and SGMGRD file definitions are not staged.**
  Field names in this document are traced from their use in SXM626.RPG;
  field lengths, exact key layouts and the SFCMST / SGMGRD key field names
  are Unable to determine from source code.
- **SXM627 (write path) is not staged.** The entities actually written on
  add / update, plus any additional tables touched, cannot be documented.
- **SXM537 (display path) is not staged.** The EXAM_SUBJECT entity, its
  file, layout and key are placeholders.
- **SXM579 (search path) is not staged.** The search criteria and result
  behaviour cannot be documented.
- **TBLFLD partition contents are data.** The 'STTYPE' and 'SXNTYP' code
  lists (and their labels) are Unable to determine from source code.
- **Menu control key:** the MENUCTL file is externally described and chained
  without any visible key field; the key used for the entry chain is Unable
  to determine from source code.
- **Migration notes:** on a modern platform this module becomes a maintained
  form over the exam application table with referential checks (centre,
  candidate, grade) enforced by the database; the shared date utilities
  (DATE10, DAT507) map to native date/time handling, and the TBLFLD
  reference lookups map to configuration-driven code lists.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SXM626CL_Licencee_Examination_Application); Business View v2 standard |

## 10. Validation Rules

| # | Field / condition | Test (source) | Failure | Indicator |
|---|---|---|---|---|
| V0 | Entry | SGM580 (SCH, MINLVL 1, PRGNM 'SXM626') must return CANCOD='OK' | SGM580's own screen; the CLP ends and the panel never runs | SGM580 internal |
| V1 | Exam Application# (F3, Enter/F7) | must be non-zero | ERR,1 "Examination Application# cannot be blank !"; number locked | 21 |
| V2 | Exam Application# (F2, F3, Enter/F7) | must exist in SXMEAP | ERR,2 "Examination Application# not exist, please check !"; number locked | 21 |
| V3 | Establishment (Enter/F7 only) | SXESTR must exist in the licensee master SFCMST | ERR,3 "Application is not for Licencee centre, please check !"; number locked | 92 (internal) + 21 |
| V4 | Application type (F3, Enter/F7) | type '1' is rejected; on F3 the test reads the previous-pass display value (23.6) | ERR,4 "Application candidate is not from Licencee centre, pls check !"; number locked | 21 |
| V5 | Candidate type (F3 if the candidate is found; Enter/F7 if found, plus a final check on the display field) | must be 'S' or 'L'; on Enter/F7 the final check can test a stale value (23.5) | ERR,4; number locked | 21 |
| V6 | Navigation (88/89) | records with application type '1' are skipped silently | none | -- |
| V7 | F2 search | **no** centre / type / candidate validation on this path | see Known Gaps | -- |
| V8 | F9 add | **no** validation in SXM626 before calling SXM627 | none | -- |

The Enter/F7 fall-through is the only path that enforces the full chain
(V1-V5). F2 and F9 rely entirely on SXM627 (unstaged), and F3 enforces V1, V2,
V4 and V5 only when the candidate record exists.

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Examination application | SXMEAP row -> display fields | the record this panel navigates and validates; written only through SXM627 |
| Application edit request | parameter set (INNUMB, APP#, STUDN, TYPE, ADDFLG) to SXM627 | one per F9 (flag 'A'), F7 (flag blank) and F2-found (flag blank); no return status |
| Number prompt request | parameter (APP#, by reference) to SXM579 | one per F2; 0 returned = cancelled |
| Subjects display request | 8-parameter set to SXM537 | one per F3 |
| Candidate | SXMCAN row (key SXNUMB) | name (built by SST508) and 'S'/'L' type validity |
| Licensee centre | SFCMST row (chained with SXESTR) | the "is this a licensee centre" gate (ERR,3) |
| Exam grade | SGMGRD row (chained with SXGRDN) | grade name for the F3 path |
| Description entry | TBLFLD ('STTYPE' / 'SXNTYP' partitions) | the two on-screen type descriptions; miss blanks the description |
| Screen caption | MENUCTL record 1 (CTLCTR, CTLSCR) | header/footer lines; miss unhandled |
| User | INNUMB from SGM580 | first parameter of SXM627 and SXM537 |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| SXM626FM | DSPF | CF E WORKSTN | SCRN1; the only file this program writes (display records) |
| MENUCTL | PF (staged) | IF E DISK; CHAIN record 1 (ind 99, untested) | caption text CTLCTR / CTLSCR |
| SFCMST | PF (not staged) | IF E K DISK; CHAIN on SXESTR (92) | licensee/centre master; the centre gate |
| SXMCAN | PF (staged .pf) | IF E K DISK; CHAIN on STUDN (98; one dead 96) | candidate type and name parts |
| SXMEAP | PF (not staged) | IF E K DISK; CHAIN on APP# (97); READ / READP / SETLL / SETGT for navigation | the examination application record |
| SGMGRD | PF (not staged) | IF E K DISK; CHAIN on EXMGRD (85) | grade name (SXMGNM) for the F3 path |
| TBLFLD | PF (staged .pf, MMSRC) | IF E K DISK; CHAIN on KLIST TYPCDE (99) | type descriptions ('STTYPE', 'SXNTYP') |

No file is opened for update, add or delete. There is no print file and no
override anywhere in the module.

### 12.2 Key relationships

See section 9A (embedded ERD). In short: SGM580 turns the signed-on profile
into the internal user number (INNUMB); the application number (APP#) keys the
application in SXMEAP; the application's candidate number (SXNUMB) keys the
candidate in SXMCAN; its establishment code (SXESTR) keys the licensee master
SFCMST on the Enter/F7 path only; its exam grade (SXGRDN) keys the grade name
in SGMGRD on the F3 path only; and the two type codes resolve to descriptions
in TBLFLD ('STTYPE' for the application type, 'SXNTYP' for the candidate
type).

### 12.3 Staged layouts relevant to this module

- **SXMCAN** (staged `_SUBPROGRAMS\SXMCAN.pf`, record RSXMCAN, TEXT "Non-Student
  Exam Candidate Master File", UNIQUE, key `K SXNUMB`): SXNUMB 8 0 'Candidate
  Number', **SXNTYP 1** 'Non-student Candidate Type', SXCFNA 12 'First Name
  (Surname)', SXCLNA 16 'Middle or Last Name', SXCONA 16 'Last or Maiden
  Name', address parts SXADD1-4, postal/country/state, gender, birth date,
  identity number, telephone/e-mail, CRH reference, created/updated audit
  triplets. The panel uses only the key, the type and the three name fields.
- **TBLFLD** (staged `_SUBPROGRAMS\TBLFLD.pf`, record RTBLFLD, UNIQUE, keys
  `K TBLNAM` and `K TBLVAL`): TBLNAM 6 'Field Name', TBLVAL 6 'Field Value',
  TBLDSC 35 'Description', TBLDEF 1 'Y IF DEFAULT'.
- **MENUCTL** (staged `_SUBPROGRAMS\MENUCTL.pf`, record RMENUCTL): CTLNAM 40,
  **CTLCTR 40** (centred caption), CTLSHT 10, **CTLSCR 78** (screen line),
  CTLUS1..CTLUS5 10. The staged PF has no key fields and the F-spec has no
  `K`, yet the program does `1 CHAIN MENUCTL` -- the runtime object must be a
  keyed member/logical in BIBASSRC; the staged copy cannot confirm it. "Unable
  to determine from source code."
- **Files behind SGM580** (staged, 149-line copy): MENUPRF (profile ->
  internal user number), SCHUSR (school user record), SCHUAL (user access
  levels; the default row is taken), SCHPAL (program access level keyed by
  program name).
- **SST508**: the staged copy `_SUBPROGRAMS\SST508.rpg` is a 3-line placeholder
  stub ("SOURCE PLACEHOLDER -- Read live from IBM i", path
  BIBASSRC/SCSRC/SST508.RPG); its body is not available offline. The call
  contract from this module is: in SXCFNA / SXCLNA / SXCONA (the candidate's
  three name fields), out SNAME (40A). The `_SUBPROGRAMS` README inventory
  describes it as "Concatenate name into 40-char string (no files, no DSPF)".
  What exactly it concatenates (separators, truncation) is "Unable to
  determine from source code."

### 12.4 Field names inferred from usage (files NOT staged)

The following names are what this program uses against unstaged files;
attributes are given only where an operation or the display file proves them.
Real record layouts: "Unable to determine from source code."

| File | Field | Evidence in this module |
|---|---|---|
| SXMEAP | SXEAP# (application number, chain key, 8 digits), SXNUMB (candidate number), SXTYPE (application type, 1A), SXESTS (status, 1A, 'C' tested), SXESTR (establishment code), SXGRDN (exam grade), SXSCAT (exam category) | F-spec line 13; CHAIN at lines 72, 98, 270; loads at lines 116-118, 180-182, 226-228, 278-279; SXESTS tested at line 111; SXSCAT passed at line 154 |
| SFCMST | establishment/centre key (chained with SXESTR) | CHAIN at line 272; miss raises ERR,3 |
| SGMGRD | grade key (chained with EXMGRD), SXMGNM (grade name, moved into the 8-character display field GRADE) | CHAIN at lines 143-146 |

## 13. Data Flow

1. Signed-on profile -> SGM580 (MENUPRF / SCHUSR / SCHUAL / SCHPAL) -> INNUMB
   + 'OK', or the run ends (nothing else happens).
2. CLP parameter -> SXM626(INNUMB).
3. MENUCTL record 1 -> CTLCTR / CTLSCR captions; DATE10 -> SCDATE (displayed);
   TIME -> TTIME (unused); DAT507 DMY->YMD -> OTDATE -> CURYMD (unused).
4. APP# (typed, or returned by SXM579 on F2) -> CHAIN SXMEAP -> display
   fields; SXNUMB -> CHAIN SXMCAN -> SNAME (via SST508) + CTYPE; SXTYPE ->
   TBLFLD ('STTYPE') -> TDESC; CTYPE -> TBLFLD ('SXNTYP') -> TYPDSC.
5. F3: EXMGRD -> CHAIN SGMGRD -> GRADE name; CALL SXM537 with 8 parameters.
6. F9 / F7 / F2-found: CALL SXM627 with 5 parameters; the display refreshes
   from the fields SXM627 leaves behind (23.8).
7. No data leaves or enters the job in any other direction: no print, no
   batch, no queue.

## 14. User Interface Analysis

A 24x80 single-record panel (SCRN1, KEEP; file keywords `CHGINPDFT`,
`MSGLOC(24)`, `PRINT`, `ROLLUP(88)`, `ROLLDOWN(89)`; keys CF01, CF02, CF03,
CF07, CF09):

- Row 1: program id literal "SXM626" (col 2, white); CTLCTR caption via
  `REFFLD(CTLCTR MENUCTL)` (col 18, RI, white); "Date:" (col 65) and SCDATE
  8Y 0 with century, EDTWRD '  /  /    ' (col 71, yellow HI).
- Row 2: title literal "  Licencee Candidates Exam Application  " (col 18, RI,
  white); "Time:" (col 65) and the DDS **TIME** reserved word (col 71, yellow)
  -- which is why the program's own `TIME TTIME` result is never shown.
- Row 21: CTLSCR screen line via `REFFLD(CTLSCR MENUCTL)` (col 2, underlined,
  white).
- Row 7: "Exam Application#.:" (col 12) with `APP#` 8Y 0 **input** (BLANKIN,
  EDTCDE(Z), turquoise; DSPATR(RI)+DSPATR(PC) under indicator 21) at col 32.
  This is the **only input field** on the screen.
- Row 9: "Candidate Name....:" (col 12) with STUDN 8Y 0 EDTCDE(Z) (col 32) and
  SNAME 40A (col 41, pink).
- Row 10: "Candidate Type....:" (col 12, blue label) with CTYPE 1A (col 32)
  and TYPDSC 40A (col 34, blue).
- Row 12: "Application Type..:" (col 12) with TYPE 1A (col 32, turquoise) and
  TDESC 40A (col 34, blue).
- Row 20: `ERROR` 60A **red** at col 11.
- Row 22 legend: "Cmd 01 = Return" (col 2), "Cmd 02 = Srch Application" (col
  24), "Cmd 03 = View Subject Taken" (col 53) -- all white.
- Row 23 legend: "Cmd 07 = Accept" (col 2, red), "Cmd 09 = Add Record" (col
  62, pink).
- The "Cmd nn" legends denote function keys F1/F2/F3/F7/F9; the scroll-up key
  is wired to indicator 88 and the scroll-down key to indicator 89 (they
  double as next/previous record keys, 23.4).
- Error presentation: the failing number box gets reverse image + protection
  through indicator 21, the message appears in red on row 20, and the
  message/indicator are cleared at the top of the next pass (lines 54-55).

## 15. Reports

None. This module produces no printed or spooled output; `PRINT` in the DSPF
merely permits operator screen copies. There is no report to hand over to a
batch job.

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 | CALL (from the CLP) | in: 'SCH', AS/400 id, MINLVL 1, PRGNM 'SXM626'; out: internal user no (INNBR), user level, cancel code 'OK'/'NO', school no, special level |
| SXM579 | CALL (F2) | APP# 8 0 by reference; returns the chosen number or 0 (cancelled); **NOT STAGED** |
| SXM627 | CALL (F9 / F7 / F2-found) | INNUMB, APP#, STUDN, TYPE, ADDFLG ('A' on F9, blank otherwise); no return status; **NOT STAGED** |
| SXM537 | CALL (F3) | INNUMB, APP#, GRADE, STUDN, SNAME, SXSCAT, TDESC, FLAG; **NOT STAGED** |
| SST508 | CALL (per found candidate, EXSR RTRPAY) | in: SXCFNA, SXCLNA, SXCONA; out: SNAME 40A |
| DATE10 | CALL | out: SCDATE 8 0, system date DDMMYYYY with century |
| DAT507 | CALL | (date, 'DMY', 'YMD', converted): once at start-up; the result is unused (23.1) |

No job submission, no job queue, no message queue, no data area, no OVRDBF,
no member handling, no FTP/OLE/mail.

## 17. Error Handling

- Four in-program messages in the `ERR` E-list (E-spec line 17; the texts are
  the trailing source lines 401-404 with their item numbers 01-04 in the
  trailing columns). **All four are raised** by active code.
- A failure never stops the program: message into `ERROR`, `SETON 21`
  (locks/highlights the number box), `GOTO START` to redisplay. The message
  and indicators 21-27 are cleared at the top of every pass (lines 54-55).
- Chain misses on the *enrichment* files are not reported: a TBLFLD miss (99)
  blanks the description, an SGMGRD miss (85) blanks the grade, and the
  start-up MENUCTL miss (99) is untested -- the captions are simply blank.
- An SXMCAN miss (98) on F3 and Enter/F7 blanks SNAME but **not** CTYPE --
  the stale-value gate of 23.5. The 96-indicator chain (line 231) is dead
  code and never runs.
- No MONITOR, no *PSSR, no escape-message handling in either CLP or RPG. If
  SXM627, SXM579 or SXM537 raises an escape message, the interactive job ends
  with the panel's in-memory state lost; there is no recovery point.
- The attention key is not trapped (no *INLR): pressing it escapes the job
  rather than exiting cleanly.
- SGM580 (which runs before the panel) can show its own screen with one of
  four texts: "School User not exist !", "Access Level is lower than Min
  Access Level !", "User Access Level not being set !", "Program Access
  Level is needed !".

## 18. Security

- **Entry gate**: SGM580 with user group 'SCH', MINLVL 1, PRGNM 'SXM626'.
  Sequence inside SGM580 (staged copy, 149 lines): the profile must exist in
  MENUPRF, a SCHUSR record must exist (else its ERR,1), the user must have at
  least one SCHUAL level, taking the level of the default row (else its
  ERR,3); then SCHPAL is chained by program name -- with a row for 'SXM626'
  the user level must be >= the program level (else its ERR,4), **without** a
  row the user level is compared against MINLVL (1) instead (else its ERR,2).
  Only CANCOD='OK' lets the CLP continue.
- **PRGNM quirk: none** -- 'SXM626' is the program the controller actually
  calls (contrast the family exceptions: SGM664CL passes 'SWS556' for SGM664;
  the IU family uses GETUSR with USRGRP=EDU, MINLVL=C).
- **No row-level authority** is chained by this module: any authorised school
  user can navigate, search, add, accept and view **any** licensee
  examination application in the file. The SFCMST check (ERR,3) is a
  data-validity gate, not a user-authorization gate, and it runs on one path
  only (V3).
- The controller passes exactly one parameter (the internal user number): the
  panel is not scoped by school, franchise or period.
- Calling `SXM626` directly, bypassing the menu and controller, skips SGM580
  entirely; INNUMB is then whatever the caller passes (0 in practice) and the
  panel still runs in full. Object authority on SXM626 / SXM626CL / SXM626FM
  is the only protection on that path.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S687] --> CLP[SXM626CL]
  CLP --> S580[SGM580 school user authorization]
  S580 --> MP[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  CLP --> PGM[SXM626]
  PGM --> D10[DATE10 system date with century]
  PGM --> D507[DAT507 date format conversion]
  PGM --> N508[SST508 name concatenation]
  PGM --> P579[SXM579 number prompt NOT STAGED]
  PGM --> P627[SXM627 add and change NOT STAGED]
  PGM --> P537[SXM537 subjects display NOT STAGED]
```

Figure 3 -- call hierarchy (render separately). The DATE utilities call
further date services internally in their staged copies; those transitive
internals are outside this module's scope.

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S687c [S687 components]
    CLP[SXM626CL]
    PGM[SXM626]
    DSP[SXM626FM]
  end
  CLP --> AUTH[SGM580]
  AUTH --> AUTHF[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  PGM --> DSP
  PGM --> EAPF[(SXMEAP)]
  PGM --> CANF[(SXMCAN)]
  PGM --> FRF[(SFCMST)]
  PGM --> GRDF[(SGMGRD)]
  PGM --> TBLF[(TBLFLD)]
  PGM --> MCT[(MENUCTL)]
  PGM --> U1[DATE10 DAT507 SST508]
  PGM --> P579[SXM579 NOT STAGED]
  PGM --> P627[SXM627 NOT STAGED]
  PGM --> P537[SXM537 NOT STAGED]
  P627 -.-> EAPF
```

Figure 2 -- component dependency (render separately). The dotted edge is
inferred: SXM627 is the application detail program (the screen legend and the
parameter set both point at the application record); which file it actually
writes is "Unable to determine from source code."

## 21. Logical Architecture

Two-tier OPM pattern with the write layer pushed out of the module: (1) a
thin CLP controller that owns authorization and a single-parameter contract
(internal user number only -- no scope value is passed); (2) a single RPG
that is a *navigation, validation and dispatch* layer -- it owns no business
writes at all. The three operations that touch data (number prompt, add/
change, subjects display) live in SXM579, SXM627 and SXM537, all unstaged,
and all are called with plain parameter lists and **no return status**; the
panel infers what happened from the fields the callee leaves behind (23.8).
There is no batch tier, no work member and no transaction boundary: coupling
to the write layer is by convention, with no contract and no confirmation.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded wiki repeats it) | mermaid only |

## 23. Technical Observations

### 23.1 Unused computed values

- `TTIME` (line 42): the `TIME` result is never used; the screen shows the
  DDS TIME reserved word instead.
- `INDATE`, `OTDATE`, `CURYMD` (lines 45-50): the DAT507 conversion and the
  copy of it are computed once at start-up and never used again.
- The I-list holds only the SDS declarations `QJOBN` (244-253) and `QUSER`
  (254-263, lines 19-24) -- both unused.
- Result indicators are set but never tested: `1` on lines 112 and 130, `8`
  on lines 145-146, `60` on line 118.
- Controller variables `&FLAG`, `&INCNTR`, `&NAME`, `&CMD` are declared and
  never used; `&USRLVL`, `&STRNUM`, `&SPELVL` are SGM580 outputs only.

### 23.2 Dead code inventory

- Lines 231-233 (rollown loop): `CHAIN SXMCAN 96`, `MOVEL SXNTYP CTYPE`,
  `EXSR RTRPAY` sit **after** the `GOTO AGAINU` inside the `TYPE IFEQ '1'`
  branch (lines 229-230) -- unreachable copy-paste residue from the rollup
  loop, which has the same statements reachable (lines 186-188).
- The rollup-loop `SETOF 96` (line 185) is commented out; indicator 96 is
  therefore never cleared by active code and is set only by the unreachable
  line 231. It is never tested, so there is no visible effect.
- Commented-out type-'C' skip tests in both browse loops (lines 177-179 and
  223-225).
- Line 11: `F*STMST` -- a commented-out file spec; STMST is never opened.

### 23.3 Staged display file and staged RPG disagree about eleven fields

The program references `ADDFLG`, `FLD1`, `FLD2`, `TYPCDE`, `FLAG`, `CURYMD`,
`INDATE`, `OTDATE`, `TTIME`, `EXMGRD` and `GRADE`, but the staged
SXM626FM.DSPF defines none of them and the RPG declares no I-list for them.
In OPM RPG they must therefore be **hidden fields of the live display
file**; the staged DSPF is out of sync with the live object. Their exact
layout is "Unable to determine from source code."

### 23.4 Browse wrap-around defect in both directions

Both loops position at end-of-file and re-read **only if the positioning
fails**: rollup does `Z-ADD0 STUDN`, `SETLL STUDN`, then `55 READ` (lines
174-176); rollown does `MOVEL *HIVAL APP#`, `SETGT APP#`, then `55 READP`
(lines 220-222). A successful positioning clears 55, so no read follows and
the screen keeps the previous record's values until the next key press: the
forward browse does not visibly wrap to the first record, and the backward
browse does not visibly wrap to the last record. Note also that the mapping
is inverted relative to physical intuition: **scroll up = next record,
scroll down = previous record** (DSPF `ROLLUP(88)` / `ROLLDOWN(89)`). The
wrap positioning also uses values (STUDN, APP#) against a key defined in the
unstaged SXMEAP DDS: the effective starting record of the first navigation
is "Unable to determine from source code."

### 23.5 Stale candidate-type gate on the Enter/F7 path

The final 'S'/'L' check (lines 334-339) tests the **display** field CTYPE.
When the SXMCAN chain misses, the code blanks SNAME (line 311) but **not**
CTYPE, so the check runs on the value left by the previous pass. A blank
stale value always fails the test, raising ERR,4 with the "not from Licencee
centre" wording even though the real problem is the missing candidate record
(misleading message).

### 23.6 The F3 type test reads a stale display value

On the F3 path the `TYPE IFEQ '1'` test (line 105) runs **before** the
chained record's type is copied into the display field (line 117). The test
therefore fires against the previously shown application's type (or blank on
a fresh session), not against the application on screen: a type '1'
application can pass F3, and a non-'1' application shown after a type '1'
one is rejected in error. The Enter/F7 path does not share this defect: it
copies SXTYPE into TYPE (line 279) **before** testing (line 281).

### 23.7 Light validation on F2 and F9

F2 hands whatever number SXM579 returns to SXM627 after only the existence
check (no centre, type or candidate check); F9 hands the screen state with no
check at all (the number may be 0 on a fresh session). The heavy validation
chain exists only on the Enter/F7 path and partially on F3. All delegated
checking inside SXM627 is "Unable to determine from source code."

### 23.8 No confirmation, no status from the write layer

`CALL SXM627` returns no status; the panel infers the outcome from residual
fields: STUDN left at zero -> name/type/description blanked (nothing
selected); TYPE left at 'O' -> the candidate is re-chained in SXMCAN to
refresh the name and candidate type. Combined with the missing monitors (17),
a failed or cancelled SXM627 run is indistinguishable on screen from a
successful one.

### 23.9 Column-7 / change-marker audit

`SXM626.RPG` (404 lines): **95** lines are comments by the column-7 rule
(column 7 = `*`), **0** lines have column 7 = `-`; every other line is active
code. **No 5-digit change markers** occur in columns 1-5 (unlike the sibling
SFC742 program). Ten non-ASCII (EBCDIC-derived) bytes occur in the sequence
area: 9A (EBCDIC 'Z') at column 5 of lines 1, 4, 5, 6, 7, 16, 18, 38 and 163,
and 88 (EBCDIC 'H') at column 3 of line 51. All are in comment/sequence
positions, not column-7 comment markers, and were replaced by spaces in the
Appendix B listing. `SXM626FM.DSPF` (71 lines): 0 non-ASCII bytes; the WDS
timestamp block carries 2011-02-21 09:58:25 TEECH REL-V5R4M0 (SD),
1991-05-15 09:42:41 VINCENT REL-R03M00 and an undated 13:19:47 QPGMR
REL-R08M00 entry -- the screen object predates this program (header says
written/modified 14 Feb 2011); what the 1991/1998-era object was is "Unable
to determine from source code." `SXM626CL.CLP`: 0 non-ASCII bytes.

### 23.10 Commented-out code and superseded logic (Modification History input)

- Lines 177-179 / 223-225: `SXTYPE IFNE 'C' -> GOTO` skip tests in both browse
  loops -- an earlier version of the navigation excluded application type 'C';
  the current domain handling uses the type '1' skip instead.
- Line 185: `SETOF 96` commented out (see 23.2).
- Line 11: `F*STMST` file spec commented out; STMST is not opened anywhere
  (see 23.2).

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SXM626CL | CLP | Available (SCSRC, staged folder) | controller for menu S687 |
| SXM626 | RPG | Available (SCSRC, staged folder) | the panel program |
| SXM626FM | DSPF | Available (SCSRC, staged folder) | screen (SCRN1) |
| SXM579 | RPG | **Not found** (not in any staged folder) | application number prompt (F2) |
| SXM627 | RPG | **Not found** (not in any staged folder) | the add/change detail program (F9 / F7 / F2-found) |
| SXM537 | RPG | **Not found** (not in any staged folder) | subjects-taken display (F3) |
| SGM580 | RPG | Available (CTLSRC; staged copy in _SUBPROGRAMS, 149 lines) | school-user authorization (called by the CLP) |
| SGM580FM | DSPF | Available (CTLSRC; staged copy in _SUBPROGRAMS) | authorization messages |
| DATE10 | RPG | Available (CTLSRC; staged copy in _SUBPROGRAMS) | system date with century |
| DAT507 | RPG | Available (CTLSRC; staged copy in _SUBPROGRAMS) | date format conversion (one start-up use) |
| SST508 | RPG | Not found (staged copy is a 3-line placeholder stub; live source per README is BIBASSRC/SCSRC/SST508.RPG) | candidate display-name concatenation |
| MENUPRF | PF | Available (CTLSRC; staged copy in _SUBPROGRAMS) | profile -> internal user number (inside SGM580) |
| SCHUSR | PF | Available (CTLSRC; staged copy in _SUBPROGRAMS) | school user record (inside SGM580) |
| SCHUAL | PF | Available (CTLSRC; staged copy in _SUBPROGRAMS) | user access level (inside SGM580) |
| SCHPAL | PF | Available (CTLSRC; staged copy in _SUBPROGRAMS) | program access level for 'SXM626' (inside SGM580) |
| MENUCTL | PF | Available (CTLSRC; staged PF in _SUBPROGRAMS) | CTLCTR/CTLSCR captions |
| TBLFLD | PF | Available (MMSRC; staged PF in _SUBPROGRAMS) | description table ('STTYPE', 'SXNTYP') |
| SXMCAN | PF | Available (staged PF in _SUBPROGRAMS) | Non-Student Exam Candidate Master |
| SXMEAP | PF | **Not found** | examination application -- the record navigated and validated |
| SFCMST | PF | **Not found** | licensee/centre master |
| SGMGRD | PF | **Not found** | exam grade master |
| STMST | PF | **Not found** (referenced only in a commented-out F-spec) | never used |

No live IBM i search was performed in this offline pass; availability
reflects the staged folders `01_SOURCE_FILE` and `01_SOURCE_FILE\_SUBPROGRAMS`.
Per the project rule, utilities confirmed in `BIBASSRC/CTLSRC` or
`BIBASSRC/MMSRC` count as available -- the not-found entries are the three
SXM partner programs, the three business files and the stubbed SST508.

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed below. They are verbatim
except for two normalisations: (1) the 10 non-ASCII (EBCDIC-derived) bytes
that survive in the RPG sequence area (columns 3 and 5) have each been
replaced by a single space, so fixed-format column alignment is preserved
one-for-one and this document stays ASCII-only; (2) trailing blanks are
trimmed. No line was added, removed or re-ordered -- line numbers in this
document refer to the original staged members and match the listings below.

### B.1 SXM626CL.CLP (controller, 31 lines)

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
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SXM626')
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

             CALL       PGM(SXM626) PARM(&INNBR)

 END:        ENDPGM
```

### B.2 SXM626.RPG (interactive program, 404 lines)

```
     H****************************************************************
     H* Program Name : SXM626                                        *
     H* Written By   : TEECH                                         *
     H* MODIFIED ON  : 14 Feb 2011                                   *
     H* NOTE         : Licencees Candidates Examination Application  *
     H*                Entry.                                        *
     H*--------------------------------------------------------------*
     FSXM626FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK
     FSFCMST  IF  E           K        DISK
     F*STMST  IF  E           K        DISK
     FSXMCAN  IF  E           K        DISK
     FSXMEAP  IF  E           K        DISK
     FSGMGRD  IF  E           K        DISK
     FTBLFLD  IF  E           K        DISK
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
     C                     Z-ADD0         APP#
     C                     Z-ADD0         STUDN
     C                     MOVEL*BLANKS   SNAME
     C                     MOVEL*BLANKS   TYPE
     C                     MOVEL*BLANKS   CTYPE
     C                     MOVEL*BLANKS   ADDFLG  1
     C*
     C           1         CHAINMENUCTL              99
     C*
     C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DATE10'
     C                     PARM           SCDATE           With Century
     C                     TIME           TTIME   60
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
      *CMD 02 = SEARCH Application
     C*=============================================================
     C   KB                DO
     C                     Z-ADD*ZERO     APP#
     C                     MOVEL*BLANK    ADDFLG
     C                     CALL 'SXM579'
     C                     PARM           APP#
     C           APP#      IFEQ 0
     C                     GOTO START
     C                     ELSE
     C*
     C                     SETOF                     97
     C           APP#      CHAINSXMEAP               97
     C   97                DO
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C  N97                DO
     C                     Z-ADDSXNUMB    STUDN
     C                     MOVELSXTYPE    TYPE
     C                     MOVEL*BLANK    ADDFLG
     C                     GOTO TAG02
     C                     ENDDO
     C                     ENDIF
     C*
     C                     ENDDO
     C*=============================================================
      *CMD 03 = VIEW SUBJECTS TAKEN
     C*=============================================================
     C   KC                DO
     C           APP#      IFEQ 0
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C                     SETOF                     97
     C           APP#      CHAINSXMEAP               97
     C   97                DO
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C  N97                DO
     C           TYPE      IFEQ '1'
     C                     MOVELERR,4     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C           SXESTS    IFEQ 'C'
     C                     MOVEL'C'       FLAG    1
     C                     ELSE
     C                     MOVEL*BLANK    FLAG
     C                     ENDIF
     C                     Z-ADDSXNUMB    STUDN
     C                     MOVELSXTYPE    TYPE
     C                     Z-ADDSXGRDN    EXMGRD  60
     C*
     C                     SETOF                     98
     C           STUDN     CHAINSXMCAN               98
     C  N98                DO
     C           SXNTYP    IFNE 'S'
     C           SXNTYP    ANDNE'L'
     C                     MOVELERR,4     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C                     EXSR RTRPAY
     C                     MOVELSXNTYP    CTYPE   1
     C                     ENDDO
     C   98                MOVEL*BLANKS   SNAME
     C*
     C           TYPE      IFNE *BLANK
     C                     MOVEL'STTYPE'  FLD1
     C                     MOVELTYPE      FLD2
     C*
     C           TYPCDE    CHAINTBLFLD               99
     C  N99                MOVELTBLDSC    TDESC
     C   99                MOVEL*BLANK    TDESC
     C                     ENDIF
     C*
     C                     SETOF                     85
     C           EXMGRD    CHAINSGMGRD               85
     C  N85                MOVELSXMGNM    GRADE   8
     C   85                MOVEL*BLANK    GRADE
     C*
     C                     CALL 'SXM537'
     C                     PARM           INNUMB
     C                     PARM           APP#
     C                     PARM           GRADE
     C                     PARM           STUDN
     C                     PARM           SNAME
     C                     PARM           SXSCAT
     C                     PARM           TDESC
     C                     PARM           FLAG
     C*
     C                     ENDDO
     C                     GOTO START
     C*
     C                     ENDDO
     C*=====================================
     C*  ADD RECORDS
     C*=====================================
     C   KI                DO
     C                     MOVEL'A'       ADDFLG
     C                     GOTO TAG02
     C                     ENDDO
     C*
     C   88                DO
     C           AGAIND    TAG
     C                     SETOF                     55
     C                     READ SXMEAP                   55
     C   55                Z-ADD0         STUDN
     C   55      STUDN     SETLLSXMEAP
     C   55                READ SXMEAP                   55
     C*          SXTYPE    IFNE 'C'
     C*                    GOTO AGAIND
     C*                    ENDIF
     C                     Z-ADDSXEAP#    APP#
     C                     Z-ADDSXNUMB    STUDN
     C                     MOVELSXTYPE    TYPE
     C           TYPE      IFEQ '1'
     C                     GOTO AGAIND
     C*                    SETOF                     96
     C           STUDN     CHAINSXMCAN               96
     C                     MOVELSXNTYP    CTYPE
     C                     EXSR RTRPAY
     C                     ELSE
     C*
     C                     SETOF                     98
     C           STUDN     CHAINSXMCAN               98
     C  N98                MOVELSXNTYP    CTYPE
     C                     EXSR RTRPAY
     C                     ENDIF
     C*
     C           TYPE      IFNE *BLANK
     C                     MOVEL'STTYPE'  FLD1
     C                     MOVELTYPE      FLD2
     C*
     C           TYPCDE    CHAINTBLFLD               99
     C  N99                MOVELTBLDSC    TDESC
     C   99                MOVEL*BLANK    TDESC
     C                     ENDIF
     C*
     C                     MOVEL'SXNTYP'  FLD1
     C                     MOVELCTYPE     FLD2
     C*
     C           TYPCDE    CHAINTBLFLD               99
     C  N99                MOVELTBLDSC    TYPDSC
     C   99                MOVEL*BLANK    TYPDSC
     C*
     C                     GOTO START
     C                     ENDDO
     C*
     C   89                DO
     C           AGAINU    TAG
     C                     SETOF                     55
     C                     READPSXMEAP                   55
     C   55                MOVEL*HIVAL    APP#
     C   55      APP#      SETGTSXMEAP
     C   55                READPSXMEAP                   55
     C*          SXTYPE    IFNE 'C'
     C*                    GOTO AGAINU
     C*                    ENDIF
     C                     Z-ADDSXEAP#    APP#
     C                     Z-ADDSXNUMB    STUDN
     C                     MOVELSXTYPE    TYPE
     C           TYPE      IFEQ '1'
     C                     GOTO AGAINU
     C           STUDN     CHAINSXMCAN               96
     C                     MOVELSXNTYP    CTYPE
     C                     EXSR RTRPAY
     C                     ELSE
     C*
     C                     SETOF                     98
     C           STUDN     CHAINSXMCAN               98
     C  N98                MOVELSXNTYP    CTYPE
     C                     EXSR RTRPAY
     C                     ENDIF
     C*
     C           TYPE      IFNE *BLANK
     C                     MOVEL'STTYPE'  FLD1
     C                     MOVELTYPE      FLD2
     C*
     C           TYPCDE    CHAINTBLFLD               99
     C  N99                MOVELTBLDSC    TDESC
     C   99                MOVEL*BLANK    TDESC
     C                     ENDIF
     C*
     C                     MOVEL'SXNTYP'  FLD1
     C                     MOVELCTYPE     FLD2
     C*
     C           TYPCDE    CHAINTBLFLD               99
     C  N99                MOVELTBLDSC    TYPDSC
     C   99                MOVEL*BLANK    TYPDSC
     C*
     C                     GOTO START
     C                     ENDDO
     C*
     C*Check record exist
     C*
     C           APP#      IFEQ 0
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C*
     C                     SETOF                     97
     C           APP#      CHAINSXMEAP               97
     C  N97                DO
     C           SXESTR    CHAINSFCMST               92
     C   92                DO
     C                     MOVELERR,3     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C                     Z-ADDSXNUMB    STUDN
     C                     MOVELSXTYPE    TYPE
     C*
     C           TYPE      IFEQ '1'
     C                     MOVELERR,4     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C*
     C                     SETOF                     98
     C           STUDN     CHAINSXMCAN               98
     C  N98                DO
     C                     MOVELSXNTYP    CTYPE
     C*
     C                     MOVEL*BLANKS   FLD1
     C                     MOVEL*BLANKS   FLD2
     C*
     C                     MOVEL'SXNTYP'  FLD1
     C                     MOVELCTYPE     FLD2
     C*
     C           TYPCDE    CHAINTBLFLD               99
     C  N99                MOVELTBLDSC    TYPDSC
     C   99                MOVEL*BLANK    TYPDSC
     C*
     C           SXNTYP    IFNE 'S'
     C           SXNTYP    ANDNE'L'
     C                     MOVELERR,4     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C                     EXSR RTRPAY
     C                     MOVELSXNTYP    CTYPE   1
     C                     ENDDO
     C   98                MOVEL*BLANKS   SNAME
     C                     ENDIF
     C*
     C           TYPCDE    KLIST
     C                     KFLD           FLD1    6
     C                     KFLD           FLD2    6
     C*
     C                     MOVEL'STTYPE'  FLD1
     C                     MOVELTYPE      FLD2
     C*
     C           TYPCDE    CHAINTBLFLD               99
     C  N99                MOVELTBLDSC    TDESC
     C   99                MOVEL*BLANK    TDESC
     C*
     C                     ENDDO
     C*
     C   97                DO
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
     C           CTYPE     IFNE 'S'
     C           CTYPE     ANDNE'L'
     C                     MOVELERR,4     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C*
     C  NKG                GOTO START
     C*
     C           TAG02     TAG
     C                     CALL 'SXM627'
     C                     PARM           INNUMB
     C                     PARM           APP#
     C                     PARM           STUDN
     C                     PARM           TYPE
     C                     PARM           ADDFLG
     C*
     C           STUDN     IFEQ *ZERO
     C                     MOVEL*BLANKS   SNAME
     C                     MOVEL*BLANKS   TYPE
     C                     MOVEL*BLANKS   TDESC
     C                     ENDIF
     C*
     C           TYPE      IFEQ 'O'
     C           STUDN     CHAINSXMCAN               98
     C  N98                EXSR RTRPAY
     C  N98                MOVELSXNTYP    CTYPE
     C   98                MOVEL*BLANKS   SNAME
     C                     ENDIF
     C*
     C           TYPE      IFNE *BLANK
     C                     MOVEL'STTYPE'  FLD1
     C                     MOVELTYPE      FLD2
     C*
     C           TYPCDE    CHAINTBLFLD               99
     C  N99                MOVELTBLDSC    TDESC
     C   99                MOVEL*BLANK    TDESC
     C                     ENDIF
     C*
     C           CTYPE     IFNE *BLANK
     C                     MOVEL'SXNTYP'  FLD1
     C                     MOVELCTYPE     FLD2
     C*
     C           TYPCDE    CHAINTBLFLD               99
     C  N99                MOVELTBLDSC    TYPDSC
     C   99                MOVEL*BLANK    TYPDSC
     C                     ENDIF
     C*
     C                     MOVEL*BLANK    ADDFLG
     C                     GOTO START
     C*
     C           END       TAG
     C                     SETON                     LR
     C********************************************************************
     C* Retrieve Student name                                            *
     C********************************************************************
     C           RTRPAY    BEGSR
     C                     CALL 'SST508'
     C                     PARM           SXCFNA
     C                     PARM           SXCLNA
     C                     PARM           SXCONA
     C                     PARM           SNAME
     C                     ENDSR
     O* T A B L E S
     O*=====================================================================
**
         Examination Application# cannot be blank !            01
     Examination Application# not exist, please check !        02
Application is not for Licencee centre, please check !         03
Application candidate is not from Licencee centre, pls check ! 04
```

### B.3 SXM626FM.DSPF (display file, 71 lines)

```
     A*%%TS  SD  20110221  095825  TEECH       REL-V5R4M0  5722-WDS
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
     A*%%TS  SD  20110221  095825  TEECH       REL-V5R4M0  5722-WDS
     A                                      CF02
     A                                      CF07
     A                                      CF01
     A                                      CF09
     A                                      CF03
     A                                      KEEP
     A                                  1  2'SXM626'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 18'  Licencee Candidates Exam Applica-
     A                                      tion  '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A            CTLSCR    R        O 21  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 22 24'Cmd 02 = Srch Application'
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
     A                                  7 12'Exam Application#.:'
     A                                      COLOR(WHT)
     A            APP#           8Y 0B  7 32EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A                                 23  2'Cmd 07 = Accept'
     A                                      COLOR(RED)
     A                                 12 12'Application Type..:'
     A                                      COLOR(WHT)
     A            TYPE           1A  O 12 32COLOR(TRQ)
     A            TDESC         40A  O 12 34COLOR(BLU)
     A                                 14 31' '
     A                                 23 62'Cmd 09 = Add Record'
     A                                      COLOR(PNK)
     A                                  9 12'Candidate Name....:'
     A                                      COLOR(WHT)
     A            SNAME         40A  O  9 41COLOR(PNK)
     A            STUDN          8Y 0O  9 32EDTCDE(Z)
     A                                 22 53'Cmd 03 = View Subject Taken'
     A                                      COLOR(WHT)
     A                                 10 12'Candidate Type....:'
     A                                      COLOR(BLU)
     A            CTYPE          1   O 10 32
     A            TYPDSC        40   O 10 34COLOR(BLU)
```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch prompt (col-7 comment rule included) | 2026-12-20 | Generated for S687 from staged sources (SXM626CL_Licencee_Examination_Application); ASCII only, no rendered images; mermaid fenced blocks for all figures. Delivered as 4 markdown files (Business Rules Wiki, User Stories, ERD, Complete Functional Specification) in 05_OUTPUT\01_Music_School_Administration\687_Licencee_Examination_Application\SXM626. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu S687 | SXM626CL | CALL | entry |
| SXM626CL | SGM580 | CALL | always, before the panel (user group SCH, MINLVL 1, PRGNM 'SXM626') |
| SGM580 | MENUPRF, SCHUSR, SCHUAL, SCHPAL, SGM580FM | file CHAIN / EXFMT | inside the authorization check |
| SXM626CL | SXM626 | CALL | only when SGM580 returns CANCOD='OK'; one parameter (internal user number) |
| SXM626 | MENUCTL | CHAIN (record 1) | start-up only; miss untested |
| SXM626 | DATE10 | CALL | start-up (system date with century) |
| SXM626 | DAT507 | CALL | start-up once (DMY -> YMD; result unused) |
| SXM626 | SXMEAP | CHAIN | F2, F3 and Enter/F7 with the application number |
| SXM626 | SXMEAP | READ / READP / SETLL / SETGT | the 88/89 browse loops, including the end-of-file positioning |
| SXM626 | SFCMST | CHAIN (SXESTR) | Enter/F7 path only (ERR,3 on miss) |
| SXM626 | SXMCAN | CHAIN (STUDN) | F3, Enter/F7, both browse loops, the unreachable dead line 231, and the TYPE='O' refresh after SXM627 |
| SXM626 | SGMGRD | CHAIN (EXMGRD) | F3 path only (grade name; blank on miss) |
| SXM626 | TBLFLD | CHAIN (KLIST TYPCDE) | every description lookup: ('STTYPE', type) and ('SXNTYP', candidate type) |
| SXM626 | SST508 | CALL (EXSR RTRPAY) | once per found candidate (name build) |
| SXM626 | SXM579 | CALL | F2 (Cmd 02) -- **source not staged** |
| SXM626 | SXM627 | CALL | F9 (Cmd 09, add flag 'A'), F7 (Cmd 07, add flag blank), F2-found (add flag blank) -- **source not staged** |
| SXM626 | SXM537 | CALL | F3 (Cmd 03, eight parameters) -- **source not staged** |

No SBMJOB, no job-queue service (MENU16/MSGJOBQ) and no member services
(MBRGET/ADDMBR/ZAPMBR) appear anywhere in this module: the call matrix is
entirely in-job.

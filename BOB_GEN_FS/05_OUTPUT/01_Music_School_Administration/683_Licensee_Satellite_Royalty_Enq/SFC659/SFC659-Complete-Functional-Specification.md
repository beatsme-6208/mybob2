# SFC659 -- Licensee/Satellite Royalty % Enq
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

**Licensee/Satellite Royalty % Enq** (menu S683) is a subfile enquiry screen
for the franchise (licensee/satellite) royalty family. The user enters one
3-digit Franchise ID (and optionally a Start-at-Course-Unit) and presses F2
(the change key; F2 carries no screen legend). The panel validates the
inputs (franchise exists in `SFCMST`, a typed unit exists in `SGMCCUL1`) and
the subfile lists up to 13 course-unit rows from that franchise/unit
position, each with the royalty receive percentage, the royalty period dates
and the creating/updating audit fields. F3 opens the family course-unit
search (SGM551); F5 is the roll-up (next-page) key; F1 (Cmd 01 = Return)
leaves the screen at once.

**No in-program authorization call and no batch job.** The controller
`SFC659CL` declares four variables and does exactly one thing:
`CALL PGM(SFC659) PARM(&FID &CRSU &STRD &CMDKEY)`, with `&FID` fixed at its
declared value 999. There is no `SGM580`, no `GETUSR`, no `RTVUSRPRF`, no
`SBMJOB`, no `MSGJOBQ` and no print override: the whole run is synchronous
in the calling job and access is enforced by the calling menu and IBM i
object authority. This deviates from the family pattern (SFC753CL/S678,
SFC746CL/S681 and SFC773CL/S682 all gate entry through SGM580, user group
'SCH').

Two data behaviours are stated up front because they define what the screen
shows: (1) the subfile reads run on the external key (franchise ID, course
unit), so the "Start at Course Unit" field is a start position and the 13-
row window is not franchise-bounded in the code; (2) the start-up search
runs with franchise 0 and a blank unit, so the first panel is pre-loaded
from the top of `SFCCSU` before the user has typed anything (BR wiki
BR-16, Known Gaps 9).

The physical files `SFCMST`, `SFCCSU` and `SGMCCUL1` are **not staged** --
their record layouts and physical keys, beyond what this program proves, are
"Unable to determine from source code." The F3 search program `SGM551` is
also not staged; its call convention is documented from 20+ sibling
programs that share the identical idiom.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SFC659CL.CLP | 16 | Controller: declares FID/CRSU/STRD/CMDKEY and calls the panel (no auth, no batch) |
| SFC659.RPG | 264 | Subfile enquiry: MENUCTL captions, DAT508 header date, input validation, (franchise, unit) subfile search, F3 unit search, exit command key |
| SFC659FM.DSPF | 110 | Display file: SCRN1 (control), SCRN2 (subfile), SCRN3 (legends) |

Column-7 audit ground truth (project rule: a line is a comment only if
column 7 is '*' or '-'): SFC659.RPG 264 lines, column-7 '*' = 94 comment
lines, column-7 '-' = 0. Fifteen non-ASCII bytes (0x9B at lines 8-11, 0x9A
at lines 24, 26, 58, 77, 109-113, 126 and 257) sit in the sequence-number
area (column 5) of column-7 comment lines, so no active statement is hidden
and no active line is a comment; Appendix B normalizes them to '?'.
SFC659CL.CLP: 16 lines, 6 comment lines, 0 non-ASCII bytes. SFC659FM.DSPF:
110 lines, 13 column-7 '*' history comments, 0 non-ASCII bytes. No BOM in
any of the three files.

### 1.2 Scope

In scope: the controller's parameter contract, the panel's inputs,
validation order and messages, the (franchise, unit) subfile search, the F3
unit-search dispatch, the paging/selection mechanics, and the exit command
key. Out of scope / not traceable: SGM551's own screen and selection rules,
and the record structures of SFCMST/SFCCSU/SGMCCUL1 -- all unstaged; where
those internals matter this document states: "Unable to determine from
source code."

## 2. Program Overview

### 2.1 SFC659CL (CLP, controller, 16 lines)

1. `PGM` (line 7); four variables declared (lines 8-11): `&FID` 3-digit
   decimal with `VALUE(999)`, `&CRSU` 8 chars, `&STRD` 8-digit decimal,
   `&CMDKEY` 2 chars.
2. `CALL PGM(SFC659) PARM(&FID &CRSU &STRD &CMDKEY)` (line 14).
3. `END: ENDPGM` (line 16) -- no action on the returned variables.

**Auth pattern: none** -- no SGM580, no GETUSR, no RTVUSRPRF, no other gate
anywhere in the 16 lines. Access is enforced by the calling menu and IBM i
object authority. **Batch job: none** -- no SBMJOB, no MSGJOBQ, no OVRPRTF;
work runs in-job. `&FID` keeps its declared value 999 for the whole run, so
the program's `FID IFEQ 999` start-up branch (the 14/07/2017 "Allow FID to
be changed" change) always executes on the menu path.

### 2.2 SFC659 (OPM RPG, 264 lines)

| Aspect | Value |
|---|---|
| Files | SFC659FMCF (E WORKSTN KINFDS INFDS; KSFILE SCRN2, file pointer RRN); MENUCTL (IF E ... UC); SFCCSU (IF E K); SGMCCUL1 (IF E K); SFCMST (IF E K) -- all externally described, SFC659.RPG lines 17-22 |
| E-list | ERR: 1 set, 15 elements x 60 chars (line 25); 3 messages initialized (lines 262-264) |
| DS | INFDS (line 27) with SFLLOC at positions 378 3790 (line 28) |
| *ENTRY PLIST | FID, SFCCUN, SFCUSD, CMDKEY (lines 31-34) |
| Start-up | MOVEL 'KA' CMDKEY (36); Z-ADD 13 SCRNSZ 30 (38); SETOF 12 (40); FID IFEQ 999 -> FID 0, FNAME blank, SETON 12, ELSE FID CHAIN SFCMST 96 with N96 name echo (41-48, change marks 14077C); RTRCDE KLIST KFLD FID KFLD CUNIT (50-52); OPEN MENUCTL, 1 CHAIN MENUCTL 99, CLOSE MENUCTL (54-56); CALL 'DAT508' PARM SCDATE (60-61); EXSR NEWOPT (63) |
| Panel loop | START TAG (65): Z-ADD 1 SFSTRT (66), WRITE SCRN3 (67), EXFMT SCRN1 (68), MOVEA '0000000' *IN,21 (69), blank ERROR (70); KA exit (72-75); validation per section 6; KC unit search (114-125); Z-ADD SFLLOC SFSTRT (127); 02 -> NEWOPT (132-135); 03 -> NEWOPT + LDSFLE (140-144); N51 skip (149); subfile selection scan (154-170); GOTO START (174) |
| Exit | END TAG (176): SETON LR (177), RETRN (178) |
| NEWOPT (183-198) | CUNIT CHAIN SGMCCUL1 99 with number/description echo (185-189); RTRCDE SETLL SFCCSU (191); Z-ADD 0 RRN / 0 SAVRRN (192-193); SETON 50, WRITE SCRN1 (triggers SFLCLR) (194-195); SETOF 50 51 55 (196); EXSR LDSFLE (197) |
| LDSFLE (202-256) | Z-ADD SAVRRN RRN (204); DO 1..SCRNSZ (205): FID READE SFCCSU 55 (211, 248, change marks 01026C; old unkeyed READ preserved as comments 209, 249); per row: four CALL 'DAT507' (YMD to DMY) for SFCUSD/SFCUED/SFCCDT/SFCUDT (213-240); N51 SETON 51 (242); ADD 1 RRN (243); SEL blanked (245); WRITE SCRN2 (246); N55 ENDDO at file end (250-251); Z-ADD RRN SFSTRT / RRN SAVRRN (253-254) |

### 2.3 SFC659FM.DSPF (110 lines)

Three record formats (DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24), PRINT):

- **SCRN2 (SFL, KEEP)** -- one subfile row (lines 14-32): SEL 1A B 8 2
  CHECK(ER) turquoise; SFCCUN 8A O 8 4 red; SDATE 8Y 0O 8 14 green
  (edit word '  /  /    '); ENDDTE 8Y 0O 8 26 yellow (same edit word);
  SFRYRP 5Y 2O 8 38 EDTCDE(3) white; SFCCID 5Y 0O 8 46 EDTCDE(Z); CREDTE 8Y
  0O 8 52 pink; SFCUID 5Y 0O 8 64 EDTCDE(Z); UPDDTE 8Y 0O 8 70 blue; hidden:
  SGUNUM 6S 0H, SCFSDT 8S 0H, SCFPEK 1A H, SFCUSD 8S 0H.
- **SCRN1 (SFLCTL(SCRN2))** -- SFLSIZ(0014), SFLPAG(0013) (lines 37-38);
  keys CF01, N55 ROLLUP(03), CHANGE(02), CF09, CF03 (lines 39-43) -- no
  CF07, so F7 is not a key on this screen; KEEP BLINK OVERLAY (44-46); N50
  51 SFLDSP, N50 SFLDSPCTL, 50 SFLCLR (47-49); SFSTRT 4S 0H SFLRCDNBR (50).
  Header: 'SFC659' (1,2 white); CTLCTR from MENUCTL (1,20, reverse image);
  title " Royalty Course Percentage Receive- Srch " (2,20, reverse image,
  two-line literal); "Date:" + SCDATE (1,71 yellow, highlighted, edit word
  '  /  /    '); "Time:" + TIME built-in (2,71 yellow, highlighted). Body:
  "Franchise ID........:" + FID 3 0 B 3 24 yellow EDTCDE(Z) (RI+PC on 22,
  underline) + FNAME 40A O 3 28; "Start at Course Unit:" + CUNIT 8A B 4 24
  (RI+PC on 21, underline); INCDE 6Y 0O 5 24 EDTCDE(Z); CUDSC 40A O 4 33
  pink. Two-line column header at rows 6-8 (underlined, white).
- **SCRN3 (KEEP)** -- legends (lines 97-110): CTLSCR from MENUCTL (22,2
  white); "Cmd 01 = Return" (23,2 white); "Cmd 03 = Search Course Unit"
  (23,29 white); "Roll Keys to Page" (23,63 green); "Select with an 'X'"
  (24,29 yellow, shown only while indicator 12 is OFF, line 104); ERROR 60A
  O 21 11 red.

%%TS stamps: SCRN2 = 20051228 TEECH REL-V5R2M0; SCRN1 and SCRN3 = 20170714
TAYLH REL-V7R1M0.

## 3. Functional Specification

### 3.1 What the module does (business language)

- Lists, for one licensee/satellite franchise, the royalty receive
  percentage of its course units with the royalty period and audit fields.
- Lets the user start the listing at a course unit ("Start at Course Unit")
  or locate one through the F3 course-unit search.
- Guarantees before display that the franchise exists (echoing its name) and
  that a typed course unit exists (echoing its number and description).
- Runs entirely in the user's interactive job; no scheduling, no queueing,
  no printing, no writes.

### 3.2 Inputs (panel fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| Franchise ID | FID | 3 0 B EDTCDE(Z) | yes (nonzero, must exist) | BR-04 (V1, V2) |
| Start at Course Unit | CUNIT | 8A B | no (if present must exist; acts as start position) | BR-03, BR-05 (V3) |
| Row selection | SEL | 1A B per subfile row | no (dormant on the menu path) | BR-09, BR-14 |

The controller parameters &CRSU (mapped into SFCCUN) and &STRD (mapped into
SFCUSD) land in subfile fields that the first file read overwrites; on the
menu path they enter blank/zero and have no effect (section 23.6).

### 3.3 Processing (search path)

With all checks passed, F2 runs NEWOPT: refresh the unit echo, SETLL the
(franchise, unit) key, clear the subfile and load up to 13 rows with the
four per-row date conversions. F3-found re-runs the same search after
replacing the unit; F5 re-runs it plus a second load batch (intended next
page). A row marked X exits the program with command key 'KG' -- dormant on
the menu path, because the controller never reads the result back (BR-09).
There is no path in this module that writes a database record.

### 3.4 Outputs

- The on-screen subfile (up to 13 rows) plus the franchise name and the unit
  number/description echo. No spooled output: the DSPF carries a PRINT
  keyword (SFC659FM.DSPF line 8) but no printer file is used in the code.
- Exit command key in CMDKEY: 'KA' (entry default / F1 exit) or 'KG'
  (selection) -- not read back by the controller.
- No database writes; no submitted batch jobs; no work files.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S683 (menu number not confirmed from source) | entry |
| Controller | SFC659CL | parameter hand-off only (no auth, no batch) |
| Presentation | SFC659FM SCRN1/SCRN2/SCRN3 | subfile form, KEEP, separate legends format |
| Application logic | SFC659.RPG | validation, search, paging, selection |
| Data access | SFCMST/SFCCSU/SGMCCUL1/MENUCTL (read-only) | no writes |
| Services | SGM551 (F3 unit search -- NOT STAGED), DAT507 (row dates), DAT508 (header date) | family utilities |

## 5. Process Flow

```mermaid
flowchart TD
  A[Menu S683] --> B[SFC659CL, no auth no batch, FID 999]
  B --> C[SFC659 start-up: FID cleared, flag 12 on, MENUCTL rec1, DAT508]
  C --> D[NEWOPT with FID 0 and blank unit: pre-load up to 13 rows from top of SFCCSU]
  D --> E[Panel loop, screen SFC659FM]
  E -->|F1| Z[SETON LR, RETRN, command key KA]
  E --> F{FID and unit valid}
  F -->|no| M[Red message plus field highlight, redraw]
  M --> E
  F -->|yes| G{Key pressed}
  G -->|F3 cancel| E
  G -->|F3 found| H[Unit field replaced, NEWOPT from new franchise-unit point]
  G -->|F2| H2[NEWOPT from current franchise-unit point]
  G -->|F5| I[NEWOPT plus second load batch, intended next page]
  G -->|Enter or F9| E
  G -->|Row marked X| J[Command key KG, GOTO END]
  H --> E
  H2 --> E
  I --> E
  J --> Z
```

Figure 1 -- process flow (render separately).

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | *INKA (F1) on | MOVEL 'KA' CMDKEY, GOTO END (SETON LR, RETRN) | RPG 72-75, 176-178 |
| D2 | FID = 0 | FNAME blank, ERR,2, indicator 22, redraw | RPG 79-83 |
| D3 | FID not found in SFCMST (ind 98) | FNAME blank, ERR,3, indicator 22, redraw | RPG 84-92 |
| D4 | CUNIT not blank and not found in SGMCCUL1 (ind 99) | INCDE 0, CUDSC blank, ERR,1, indicator 21, redraw | RPG 96-107 |
| D5 | *INKC (F3) | CALL SGM551 (XGUNUM in/out, CUNIT -> XGUSNM); blank back = cancel -> redraw; found -> CUNIT replaced, INCDE set, NEWOPT, redraw | RPG 114-125 |
| D6 | *IN02 (F2) | NEWOPT, redraw | RPG 132-135 |
| D7 | *IN03 (F5, ROLLUP, active while ind 55 off) | NEWOPT + LDSFLE, redraw | RPG 140-144 |
| D8 | N51 (no rows loaded) | redraw without the selection scan | RPG 149 |
| D9 | SEL = 'X' and *IN12 ANDEQ '0' | SGUNUM -> CU#, SGUSNM -> CUNIT, 'KG' -> CMDKEY, GOTO END | RPG 154-167 |
| D10 | selection scan ends without a hit | GOTO START (redraw) | RPG 169-174 |

Indicator map: 02 = F2 (CHANGE), 03 = F5 (ROLLUP(03)), 12 = selection-
permission flag (and the "Select with an 'X'" hint), 21 = course-unit field
error, 22 = franchise ID field error, 50 = SFLCLR, 51 = row loaded (SFLDSP),
55 = READE end-of-file (and N-gate of the roll-up key), 96 = SFCMST start-up
chain (unchecked), 98 = SFCMST validation chain, 99 = SGMCCUL1/MENUCTL
chain. Function keys: *INKA = F1, *INKC = F3; the screen legends "Cmd 01"/
"Cmd 03" map to F1/F3. CF09 (F9) is accepted but untested -- it acts as a
plain Enter. F7 (CF07) is not declared at all. `MOVEA '0000000' *IN,21`
clears indicators 21-27 after every EXFMT (line 69).

## 7. State Transitions

The module keeps no persistent state: nothing is written, nothing is queued.
Lifecycle of one invocation: START-UP (FID 999 -> cleared, flag 12 on, pre-
load from the top of SFCCSU) -> PANEL loop (every pass re-validates; F2/F5/
F3-found re-run the search; the subfile otherwise keeps its KEEP contents)
-> either F1-exit (command key 'KA') or X-selection exit (command key 'KG').
Indicators are the only intra-session state and are reset every panel pass;
the subfile row positions (RRN/SAVRRN/SFSTRT) are the only other state and
live in memory only.

## 8. Business Rules

# Licensee/Satellite Royalty % Enq
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S683 | Primary Program: SFC659 | Controller: SFC659CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Licensee/
Satellite Royalty % Enq** module (menu S683; menu text "Licensee/Satellite
Royalty % Enq"). The module is a subfile enquiry screen: the user enters a
3-digit franchise (licensee/satellite) ID, and the screen lists, for that
outlet, one row per course unit carrying the royalty receive percentage and
the row's creation/update audit fields. A course unit can be located through
a course-unit search (F3). The screen re-runs the search (F2), pages the
results (F5) and returns (F1, "Cmd 01 = Return").

The module is completely read-only and fully synchronous: it never writes a
database record and it never submits a batch job.

**Notable in-program pattern (stated up front because the functional
specification repeats it):** the controller `SFC659CL` makes **no
authorization call** -- no `SGM580`, no `GETUSR`, nothing. Access is enforced
by the calling menu and IBM i object authority. The controller also performs
no batch submission (no `SBMJOB`, no `MSGJOBQ`): all work runs in the calling
job.

The content is derived strictly from the staged source:

- `SFC659CL.CLP` (controller, 16 lines)
- `SFC659.RPG` (enquiry program, 264 lines)
- `SFC659FM.DSPF` (display file, 110 lines, 3 record formats: SCRN1, SCRN2,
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

Licensee and Satellite outlets are franchise music schools operated under
Yamaha. Each course unit that an outlet runs carries a **royalty receive
percentage** -- the percentage relevant to the franchise royalty settlement
for that unit (the program's description line, SFC659.RPG line 10; the
header title line 6 still reads "COURSE FEE MAINTENANCE" -- see Known Gaps
7; the on-screen title reads "Royalty Course Percentage Receive- Srch"). This module lets a user look those percentages up:
enter the 3-digit franchise ID, and the screen lists the outlet's course units
with, per row: the course unit code, the royalty receive percentage (2
decimal places), the royalty period start and end dates, the creating user
and creation date, and the updating user and update date.

Screen behaviour, in plain terms:

- Enter the Franchise ID (and optionally a Start-at-Course-Unit) and press
  F2: the subfile loads up to 13 rows from that (franchise, unit) position.
  The first screen is already pre-loaded: the start-up search runs with a
  zero franchise and a blank unit, so up to 13 rows from the beginning of
  the data file are shown before any input (BR-16).
- F3 (screen legend "Cmd 03 = Search Course Unit") opens a course-unit
  search; the unit the search returns replaces the Start-at-Course-Unit field
  and the subfile is re-run. Cancelling the search changes nothing.
- F5 (green legend "Roll Keys to Page") is the next-page key; F2 re-runs the
  search from the first row (section 4, BR-07/BR-08).
- F1 (screen legend "Cmd 01 = Return") leaves the screen at once.
- F9 is enabled on the screen but has no programmed behaviour: it re-displays
  the panel after validation (BR-11).

The franchise ID is validated against the licensee/satellite master and its
name is echoed on screen; a typed course unit is validated against the course
unit master and its number and description are echoed. Every validation
failure puts a message on the red message line and highlights the offending
field (section 6).

Function keys: F1, F2, F3 and F5 carry programmed behaviour; F9 is
unprogrammed; F7 is not a function key on this screen (it is not declared on
the control format -- SFC659FM.DSPF lines 39-49).

## 2. How to Access This Module

The module is reached from the Licensee/Satellite menu as option **S683**
(exact menu number and menu file: Unable to determine from source code.). The
menu calls the controller `SFC659CL`, which declares four variables and calls
the program:

```
CALL PGM(SFC659) PARM(&FID &CRSU &STRD &CMDKEY)
```

(SFC659CL.CLP line 14). `&FID` is declared with `VALUE(999)` and is never
changed by the controller (lines 8 and 14), so the standard entry path always
starts the program with franchise ID 999. `&CRSU` (8-char course unit),
`&STRD` (8-digit date) and `&CMDKEY` (2-char command key) enter blank/zero.
The program's parameter fields are also its screen fields (OPM parameter/
field sharing), so after the program ends the variables would hold the
last-entered values -- but the controller performs no action with them before
`ENDPGM` (line 16); the selection outcome is therefore not propagated to the
menu (BR-09).

**Authorization call: none.** The staged CLP contains no `RTVUSRPRF`, no
`SGM580`, no `GETUSR` and no other gate (SFC659CL.CLP lines 1-16 in full).
Access is enforced by the calling menu and by IBM i object authority. This
deviates from the family pattern: the sibling controllers SFC753CL (S678),
SFC746CL (S681) and SFC773CL (S682) all gate entry through `SGM580` with user
group 'SCH'. See section 9 and Known Gaps 2.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a franchise administration user, I want to see the royalty
  receive percentages of the course units of one licensee/satellite outlet
  (a 13-row window from the start position, BR-16).
- **US-02** As a user, I want the row's royalty period and audit fields
  (start/end dates, creating and updating user and date) alongside the
  percentage.
- **US-03** As a user, I want precise, field-pointing errors for a blank or
  unknown franchise ID and for an unknown course unit.
- **US-04** As a user, I want to locate a course unit through the course-unit
  search (F3) instead of typing its code.
- **US-05** As a user, I want to re-run the search (F2), page the results
  (F5) and leave (F1) without side effects.
- **US-06** As a security administrator, access to this screen must be
  controlled -- note that this module carries no in-program authorization
  gate (section 9).

## 4. Business Rules

### BR-01 -- Entry is a thin controller with no authorization and no batch
`SFC659CL` declares four variables (`&FID` 3-digit initial 999, `&CRSU` 8
chars, `&STRD` 8 digits, `&CMDKEY` 2 chars) and does exactly one thing:
`CALL PGM(SFC659) PARM(&FID &CRSU &STRD &CMDKEY)` (SFC659CL.CLP lines 7-16).
There is no authorization call of any kind (no SGM580, no GETUSR, no
RTVUSRPRF), no `SBMJOB`, no job-queue reference, no `MSGJOBQ` and no print
override. The whole run is synchronous in the calling job.

### BR-02 -- The standard entry always starts with the default franchise 999
The CLP passes `&FID` with its declared value 999 and never changes it, so
the program's startup branch `FID IFEQ 999` (SFC659.RPG lines 41-48, change
mark 14077C) always executes on the menu path: the franchise ID is cleared to
0, the name field is blanked, and an internal "selection not offered" flag
(indicator 12) is set ON for the whole session. Consequences: the user must
type the franchise ID (a zero ID is refused per BR-04), and the on-screen
hint "Select with an 'X'" (shown only when the flag is OFF, SFC659FM.DSPF
line 104) stays hidden (BR-09/BR-14). This branch is the 14/07/2017 change
"Allow FID to be changed": before it, the default 999 could not be typed
over; with it, the field is a normal input (DSPF change marks 14077A on the
FID error highlighting, SFC659FM.DSPF lines 91-92).

### BR-03 -- The subfile lists the franchise's course units from the entered course unit
After a valid franchise ID, pressing F2 (or a found F3) runs the search: the
program positions the licensee course unit file `SFCCSU` with a two-part
external key -- franchise ID then course unit, set once at start-up by
`RTRCDE KLIST KFLD FID KFLD CUNIT` (SFC659.RPG lines 50-52) -- so `SETLL`
places the file at the first row at or after the (franchise, unit) position
(line 191), and up to 13 rows (screen page size 13, SFC659.RPG lines 38 and
205) are then loaded into the subfile (SFC659.RPG lines 185-256). Each row shows: selection mark (X column), course unit code
(SFCCUN), royalty period start date (SFCUSD, converted from the stored 8-digit
YMD value to a display date by `DAT507`), royalty period end date (SFCUED,
same conversion), royalty receive percentage (SFRYRP, 5-digit 2-decimal),
creation user (SFCCID), creation date (SFCCDT, same conversion), update user
(SFCUID) and update date (SFCUDT, same conversion) (SFC659.RPG lines 213-240;
SFC659FM.DSPF lines 14-32). The rows are read in file-key order by
`FID READE SFCCSU` (SFC659.RPG lines 211 and 248, change marks 01026C; the
old unkeyed `READ SFCCSU` survives as a comment on lines 209 and 249). The
01/02/2016 change "Amend program logic" introduced this keying and is what
makes the Start-at-Course-Unit field a start position. Consequences
(provable from code; the file data itself is unstaged): with a blank unit
the window starts at the franchise's first row; with a unit it starts at
that row (the field is a start position, not a filter -- BR-05); and
nothing in the load routine re-tests a row against the franchise ID, so a
batch ends only when the subfile is full (13 rows) or the file is
exhausted (indicator 55) -- the window can carry into the next
franchise's rows if fewer than 13 rows remain from the start point
(Known Gaps 9).

### BR-04 -- The franchise ID is mandatory and must exist
A zero (blank) franchise ID gives the message "Franchise/Licensee cannot be
blank." with the ID field highlighted (reverse image + cursor) and the screen
re-displayed (SFC659.RPG lines 79-84). An ID that is not in the
licensee/satellite master `SFCMST` (chained at lines 85-86) gives
"Franchise/Licensee does not exist,pls check." (spacing verbatim) with the
name field blanked and the ID highlighted (lines 87-92). On a hit the 40-
character outlet name `SFFRDS` is echoed next to the ID on the next screen
refresh (SFC659FM.DSPF line 94). The report is per single franchise -- there
is no all-franchises mode and no ID range.

### BR-05 -- A typed course unit is validated but does not filter the listing
If the Start-at-Course-Unit field is not blank, it is chained in the course
unit master `SGMCCUL1` (SFC659.RPG lines 96-97). On a hit the unit number
(SGUNUM) and description (SGUDSC) are echoed under the subfile header (DSPF
lines 85-86); a miss gives "Course Unit Code not found." with the unit field
highlighted (lines 98-106). The entered unit is also the prefill value for
the F3 search popup (BR-06). Note: the unit is a start position, not a filter -- the subfile is read
on the (franchise, unit) external key (BR-03), so the listing begins at the
entered unit and continues in file order rather than matching only that
unit.

### BR-06 -- F3 (Cmd 03 = Search Course Unit) is a course-unit lookup
On F3 the program calls the family course-unit search `SGM551`, preloading
the current Start-at-Course-Unit value as the search key (SFC659.RPG lines
114-125; the identical call idiom occurs in 20+ sibling programs, e.g.
CPD515, SGM513, SGM578, SGM600). If the user cancels the search, the program
returns to the panel with nothing changed; if a unit is found, its 8-character
code replaces the unit field, its number is copied into the echoed unit
number, and the subfile search is re-run from the new (franchise, unit)
position (lines 120-124).
`SGM551` itself is not staged: its own screen layout and selection logic are
"Unable to determine from source code."

### BR-07 -- F2 re-runs the search from the first row
The change key (F2, declared `CHANGE(02)`, SFC659FM.DSPF line 41) triggers
the NEWOPT routine: refresh the echoed unit number/description, reposition
the file at the current (franchise, unit) key, clear the subfile and load
the first page (SFC659.RPG lines 132-135 and 183-198). This is the key that applies a
changed franchise ID or course unit.

### BR-08 -- F5 is the next-page key (legend "Roll Keys to Page")
The roll-up key (F5, declared `N55 ROLLUP(03)`, SFC659FM.DSPF line 40) runs
the search-restart routine and then loads a further batch of up to 13 rows
(SFC659.RPG lines 140-144). The second batch continues from the row counter left at the end of
the first load (SFC659.RPG line 204), so up to 26 row slots are written
against a subfile sized for 14 records (SFC659FM.DSPF line 37); the
intended business effect is the next page of results, but the exact screen
result of this double load is "Unable to determine from source code." See Known Gaps 4 and the functional
specification, section 23.

### BR-09 -- Row selection is a dormant feature on the standard entry path
A row marked 'X' is processed on the next Enter: the program copies the row's
unit number into a working field, the row's unit code into the unit field,
sets the command key to the "selected" value ('KG') and returns to the
caller (SFC659.RPG lines 154-167; the default command key at entry is the
"cancelled" value 'KA', line 36). Three things keep this from being a live
feature through the menu: (a) the "selection not offered" flag set at startup
(BR-02) hides the "Select with an 'X'" hint for the whole session, and the
selection test additionally requires that flag to be OFF (line 159 -- see
BR-14); (b) the controller never reads back the command key or the unit after
the CALL (SFC659CL.CLP line 16), so even a completed selection reaches no one;
(c) the menu path always enters via (a). If the program were called directly
with a real franchise ID (not 999), the flag would stay OFF and selection
would be fully operative -- the screen is built as a reusable
find-or-select panel (see Technical Observations, functional specification
section 23).

### BR-10 -- F1 (Cmd 01 = Return) exits immediately
After every screen read the first branch tested is the F1 indicator: the
program sets the "return" flag and returns without further processing
(SFC659.RPG lines 72-75). F1 is not blocked by pending validation errors.
The command key returns as 'KA' (cancelled), per BR-09.

### BR-11 -- Every other key re-displays after validation
F9 is declared on the control format (SFC659FM.DSPF line 42) but no program
logic tests it; a plain Enter, or F9, simply re-runs the validation chain and
re-displays the panel with the subfile as it stands (the subfile is NOT
reloaded by a plain Enter -- only F2/F5/F3-found re-run the search).

### BR-12 -- Screen identity comes from MENUCTL plus fixed literals
At start-up the program opens the menu control file `MENUCTL`, chains
record 1 and closes it (SFC659.RPG lines 54-56); the chain result is not
checked, so a missing record 1 would leave the captions blank without error.
The header captions (top control line from MENUCTL, reverse image; bottom
control line from MENUCTL, underlined) and the fixed literals -- program ID
'SFC659' (top-left), the title "Royalty Course Percentage Receive- Srch",
"Franchise ID........:", "Start at Course Unit:", the column headers and the
key legends -- are hard-coded in SFC659FM.DSPF (lines 51-108). The header
also shows the system date from `DAT508` (yellow, highlighted, row 1) and a
live clock (row 2). The legend format (SCRN3) is written explicitly on every
panel pass (SFC659.RPG line 67).

### BR-13 -- Error messages are carried by a 3-message E-list
The program defines an error message list of 15 elements of 60 characters
(SFC659.RPG line 25) and initializes exactly three of them (lines 261-264):
"Course Unit Code not found." (01), "Franchise/Licensee cannot be blank."
(02), "Franchise/Licensee does not exist,pls check." (03). Messages 04-15
are blank and are never referenced. Each failure copies one of the three into
the 60-character red ERROR line (row 21) and highlights the offending field:
indicator 21 = course unit field, indicator 22 = franchise ID field
(SFC659FM.DSPF lines 82-83 and 91-92).

### BR-14 -- The selection-permission flag and its guard
At start-up the program turns the internal flag 12-30 band OFF, then (on the
default-999 entry) turns flag 12 ON; flag 12 is never turned OFF again
(SFC659.RPG lines 40-48). The flag has two effects: the "Select with an
'X'" hint is printed only when it is OFF (SFC659FM.DSPF line 104), and the
row-selection test is written as "row marked X AND flag 12 equals zero"
(SFC659.RPG line 159). The second condition is the codebase's house idiom
for testing an indicator state (the same `*INnn ANDEQ '0'` form, paired with
`ANDEQ '1'`, appears in SGM570, SGM583, SFC746, SGM600, SGM632 and other
staged programs, where it plainly means "indicator off"); under a strict
reading of the OPM ANDEQ operator definition ((factor 1 AND factor 2) = 0),
a constant-zero second factor would make the condition always true. Which
reading governs is "Unable to determine from source code." -- but either way
the selection outcome is discarded by the controller (BR-09), so the
business effect on the menu path is the same: the screen is a browse-only
enquiry.

### BR-15 -- The module is read-only
Every database file used (SFCMST, SFCCSU, SGMCCUL1, MENUCTL -- all
input-only, externally described, SFC659.RPG lines 19-22) is read; the
program writes nothing anywhere. No database record is created, changed or
deleted; there is no work file, no journaling and no spooled output from this
module (the display file carries a PRINT keyword, SFC659FM.DSPF line 8, but
no printer file is used in the code).

### BR-16 -- The first screen is pre-loaded from the top of the data file
At start-up, before the first panel, the program runs the search routine
with the franchise ID cleared to zero and the unit blank (BR-02). The
SETLL key (0, blank) positions at the first row of `SFCCSU` in file-key
order, and the first load batch fills the subfile with up to 13 rows from
the beginning of the file (SFC659.RPG lines 63 and 183-256). The first
screen the user sees therefore already shows rows -- from the lowest
franchise in the file -- while the Franchise ID field is zero (shown
blank by the Z edit code); because a plain Enter does not re-run the
search (BR-11), those rows stay on screen until the user presses F2, F5
or finds a unit on F3.

## 5. Process Flow

1. Menu option S683 calls `SFC659CL`, which calls `SFC659` with (FID = 999,
   blank unit, zero date, blank command key). No auth gate, no batch
   submission.
2. `SFC659` start-up: command key <- 'KA'; page size <- 13; flags 12-30 off;
   FID = 999 -> FID cleared, name blanked, flag 12 ON; chain MENUCTL
   record 1 (open/close); call DAT508 for the header date; first subfile
   run -- searched with the zero franchise and the blank unit, so it
   pre-loads up to 13 rows from the top of the data file; then the panel
   loop.
3. Panel loop: F1 -> return (command key 'KA'). Otherwise validate: FID zero
   -> "Franchise/Licensee cannot be blank."; FID not in SFCMST ->
   "Franchise/Licensee does not exist,pls check." (name blanked); unit not
   blank but not in SGMCCUL1 -> "Course Unit Code not found."; any failure ->
   red message + field highlight + re-display.
4. F3 -> course-unit search SGM551: cancel -> re-display unchanged; found ->
   unit field replaced, search re-run from the new (franchise, unit)
   position.
5. F2 -> search re-run from the (franchise, unit) position (first page).
   F5 -> search re-run plus a second load batch (intended: next page).
   Plain Enter / F9 -> re-display as is (subfile NOT reloaded).
6. A row marked 'X' -> selection recorded (unit + 'KG' command key) and
   return; on the menu path the controller discards the result (BR-09).

```mermaid
flowchart TD
  A[Menu S683] --> B[Controller SFC659CL, no auth no batch]
  B --> C[SFC659 start-up, FID 999 means type it in]
  C --> D[Panel loop, screen SFC659FM]
  D -->|F1| Z[Return, command key KA]
  D --> E{FID and unit valid}
  E -->|no| M[Red message plus highlight, redraw]
  M --> D
  E -->|yes| F{Key pressed}
  F -->|F3 cancel| D
  F -->|F3 found| G[Unit replaced, search re-run]
  F -->|F2| G
  F -->|F5| H[Search re-run plus second load batch]
  F -->|Enter or F9| D
  G --> D
  H --> D
  F -->|Row marked X| I[Selection recorded, command key KG]
  I --> Z
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / highlight |
|---|---|---|---|
| V1 | Franchise ID | must not be zero/blank | "Franchise/Licensee cannot be blank." / ID field |
| V2 | Franchise ID | must exist in SFCMST | "Franchise/Licensee does not exist,pls check." / ID field (name blanked) |
| V3 | Start-at-Course-Unit | if not blank, must exist in SGMCCUL1 | "Course Unit Code not found." / unit field (echoed number/description blanked) |

Execution order is V1, V2, V3 (SFC659.RPG lines 79-107); the first failure
short-circuits back to the panel. All three run on every key press that
reaches them (Enter, F2, F5, F3-cancel, F9), not only on the search keys.
Validation side effects on success: V2 loads the franchise name for display;
V3 loads the unit number and description for display.

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Licensee/Satellite master | SFCMST (PF, keyed; DDS not staged) | Existence check of the 3-digit franchise ID; name SFFRDS echoed on screen |
| Licensee course unit (royalty) | SFCCSU (PF; external key (franchise ID, course unit) set by RTRCDE; DDS not staged) | SETLL/READE rows for the subfile: course unit, royalty receive %, period and audit fields |
| Course unit master | SGMCCUL1 (PF, keyed on course unit; DDS not staged) | Validation of a typed unit; echoed number SGUNUM and description SGUDSC |
| Menu control | MENUCTL (PF; staged) | Record 1: top and bottom screen caption lines |
| Course-unit search | SGM551 (program; not staged) | F3 lookup popup (source not available) |
| Date conversion | DAT507, DAT508 (staged, CTLSRC) | YMD-to-DMY row date conversion; header system date |
| Screen | SFC659FM (DSPF) | SCRN1 control format, SCRN2 subfile, SCRN3 legends |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SFC659 | CALL from SFC659CL | The enquiry program; parameters (FID, unit, date, command key) |
| SGM551 | CALL from SFC659 on F3, in-job | Course-unit search popup; returns found unit code/number or blank (cancel); **source not staged** |
| DAT507 | CALL from SFC659, per row, 4x per page | Convert stored 8-digit YMD dates to display DMY dates |
| DAT508 | CALL from SFC659 at start-up | System date for the screen header |
| SFCMST, SFCCSU, SGMCCUL1, MENUCTL | File reads | Existence checks, row source, unit echo, captions |

No program in this module is called for authorization, and no job is
submitted anywhere.

## 9. Security and Authorization

- **No in-program authorization gate.** The staged controller SFC659CL
  contains no `SGM580`, no `GETUSR`, no `RTVUSRPRF` and no other check
  (SFC659CL.CLP lines 1-16). Access is enforced by the calling menu and by
  IBM i object authority only. This is a deviation from the family pattern:
  the sibling controllers SFC753CL (S678), SFC746CL (S681) and SFC773CL
  (S682) all gate through SGM580 (user group 'SCH', minimum level 1).
- **No per-outlet entitlement.** Any franchise ID that exists in SFCMST can
  be browsed once the screen is reached; there is no school/region filter in
  the program.
- **No audit.** The program writes nothing, so no usage trail is produced by
  the module itself.
- A direct CALL of SFC659 (bypassing SFC659CL) is also unauthenticated; the
  parameter contract would additionally allow a caller to pre-seed the
  franchise ID and re-activate the dormant selection path (BR-09).

## 10. Error Messages

| Ref | Text (verbatim from the E-list, SFC659.RPG lines 261-264) | Trigger |
|---|---|---|
| 01 | Course Unit Code not found. | V3 -- typed unit not in SGMCCUL1 |
| 02 | Franchise/Licensee cannot be blank. | V1 -- franchise ID zero |
| 03 | Franchise/Licensee does not exist,pls check. | V2 -- franchise ID not in SFCMST |

E-list elements 04-15 are declared (15 elements x 60 characters, line 25)
but uninitialized and never referenced.

## 11. Known Gaps and Business Risks

1. **No authorization gate in the entry path** -- the only franchise-family
   module in this batch whose controller checks nothing. Royalty percentage
   data for every outlet is reachable by any profile the menu admits
   (section 9). Sibling modules gate through SGM580.
2. **SGM551 not staged**: the F3 course-unit search popup's layout,
   selection rules and behaviour are "Unable to determine from source
   code." Its interface is documented only from the call convention shared
   by 20+ sibling programs.
3. **File DDS not staged (SFCMST, SFCCSU, SGMCCUL1)**: record layouts, full
   key structures and field meanings beyond what this program proves are
   "Unable to determine from source code." Three working fields (the
   search-number field, the search-code field and the selection-copy target,
   RPG lines 115-122 and 161) are not defined in any staged spec; their
   roles are inferred from the identical house idiom.
4. **F5 next-page mechanics are arithmetically suspect**: the F5 path issues
   the search-restart (which resets the row counter to the start and clears
   the subfile) and then a second load batch, so up to 26 row slots are
   requested against a subfile sized for 14 records (SFLSIZ(0014),
   SFC659FM.DSPF line 37); the second batch is re-issued from the same start
   position because the restart resets the position first. The exact screen
   outcome of paging is "Unable to determine from source code."
5. **Selection is dead on the menu path** (BR-09): the hint is suppressed,
   and the controller discards the selection result even if one were made.
   The feature only lives if SFC659 is called directly with a real franchise
   ID.
6. **Three unprovable/dead touches in the code**: the start-of-pass
   subfile-position increment is always overwritten before use (RPG lines 66
   and 127); the selection copy of the row's unit number is never read
   (line 161); the MENUCTL chain result is unchecked (line 55). None cause
   observable behaviour, but they inflate maintenance surface.
7. **Header comment mislabels the program**: the program header block says
   "COURSE FEE MAINTENANCE" (line 6) while the description line says
   "Royalty Receive Percentage Search" (line 10); the screen title and all
   the logic match the royalty-search description.
8. **No audit and no print**: pure on-screen enquiry; a user can view
   another outlet's royalty percentages without any record of who did so.
9. **The listing window is not franchise-bounded, and the first screen is
   pre-loaded**: the reads run on the external key (franchise ID, course
   unit) (RPG lines 50-52) and the load routine re-tests no row against the
   franchise ID, so a 13-row batch stops only at end-of-file or a full
   page; where the entered franchise has fewer than 13 rows left from the
   start point, the window can carry into the next franchise's rows. The
   start-up search (zero franchise, blank unit) pre-loads the first panel
   from the beginning of the file (BR-16). The file's key structure and
   data are unstaged: the exact extent is "Unable to determine from source
   code."

## 12. Considerations for Modernisation

- Add the standard SGM580 gate (or an equivalent) to the controller to match
  the family; today the module is the unguarded exception (section 9).
- Decide the selection path's fate: either wire the controller to return the
  command key and unit to the menu (making find-or-select real), or remove
  the selection column and the flag logic entirely.
- Replace the hand-rolled subfile paging with a system-managed one (or fix
  the F5 double-load); the 14-slot subfile versus 26-slot request (Known
  Gaps 4) should be reconciled.
- Keep the (franchise, unit) keying (the 01/02/2016 change) -- it is what
  makes the Start-at-Course-Unit field work -- but add an explicit
  per-row franchise test so the 13-row window cannot carry into the next
  franchise, and decide whether the first panel should be pre-loaded from
  the top of the file (BR-16) or empty.
- Replace the fixed-format RPG and the 15-element/3-used E-list with a
  modern structure and a proper message file; carry over the three messages
  verbatim or with the "doest"-style spacing corrected deliberately.

## 13. Modification History

| Date | Change |
|---|---|
| 28/12/2005 | SFC659 written by Tee Chong Hong (program header, SFC659.RPG lines 8-10; DSPF %%TS stamp 20051228 TEECH REL-V5R2M0 on the SCRN2 format). |
| 01/02/2016 | TAYLH: "Amend program logic" (change marks 010216/01026C, RPG lines 14, 209, 211, 248, 249): the subfile read was changed from the unkeyed `READ SFCCSU` to a `FID READE SFCCSU` on the (franchise, course unit) external key, so the listing starts at the entered course unit (the Start-at-Course-Unit field). |
| 14/07/2017 | TAYLH: "Allow FID to be changed" (change marks 14077C, RPG lines 41-48, 79, 159; DSPF change marks 14077A, lines 91-92; DSPF %%TS stamps 20170714 TAYLH on SCRN1 and SCRN3): the default-999 handling was added so the franchise ID becomes a user input, with FID validation and error highlighting. |
| 2026-12-20 | Initial reverse-engineered document generated from staged sources (SFC659CL.CLP 16 lines, SFC659.RPG 264 lines, SFC659FM.DSPF 110 lines). |

## 9. User Stories

# Licensee/Satellite Royalty % Enq

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Licensee/
Satellite Royalty % Enq module (SFC659CL/SFC659) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Royalty % Enq (S683) |
| Primary Program | SFC659 (subfile enquiry) |
| Controller | SFC659CL |
| Course unit search | SGM551 (called on F3; source not staged) |
| Menu | Licensee/Satellite menu option S683 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- franchise (Licensee/Satellite) royalty receive percentages |
| Primary Users | Franchise administration / licensee liaison users (family siblings gate on the SCH user group; this module carries no in-program gate) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC659CL.CLP, SFC659.RPG, SFC659FM.DSPF (all staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Browsing royalty percentages | US-01, US-02 | Franchise input and the 13-row listing |
| E2 -- Trustworthy input | US-03, US-04 | Validation and course unit search |
| E3 -- Trust and safety | US-06 | Access-control note |
| E4 -- Way out and navigation | US-05 | Re-search, paging, clean exit |

---

## Epic E1 -- Browsing royalty percentages

### US-01 -- See the royalty receive percentage of a licensee/satellite outlet's course units

**As a** franchise administration user,
**I want to** enter the 3-digit Franchise ID (and optionally a Start-at-
Course-Unit) and press F2,
**so that** I can see the royalty receive percentage of the outlet's course
units, with the royalty period and audit fields on every row.

**Acceptance criteria**

1. With a valid franchise ID, F2 positions the data file at the
   (franchise, unit) point and loads up to 13 rows into the subfile; each
   row shows the course unit code, the royalty receive percentage (2
   decimal places), the royalty period start and end dates, and the
   creating and updating user and date.
2. A blank Start-at-Course-Unit starts the window at the franchise's first
   row; an entered unit starts it at that row (the field is a start
   position, not a filter).
3. (Known gap, acknowledged) The 13-row window is not franchise-bounded in
   the code: where fewer than 13 rows remain from the start point, it can
   carry into the next franchise's rows; the file key structure is not
   staged, so the extent is "Unable to determine from source code."
4. (Known gap, acknowledged) The first screen is pre-loaded from the top of
   the data file (searched with a zero franchise and a blank unit); a plain
   Enter does not re-run the search, so the pre-loaded rows stay until
   F2/F5/F3-found.

### US-02 -- See the royalty period and audit trail on each row

**As a** user,
**I want** each row to show the royalty period start and end dates and the
creating and updating user and date,
**so that** I can check when a percentage applies and who set or changed it.

**Acceptance criteria**

1. All four dates display as day/month/year (the file stores them as 8-digit
   year-month-day values; the program converts each to a display date before
   writing the row).
2. The percentage displays with 2 decimal places; the creating and updating
   columns show the 5-digit user number that created / last updated the row.
3. The row's course unit code shows in red at the left of the row; the
   selection column (X) precedes it.

---

## Epic E2 -- Trustworthy input

### US-03 -- Get precise, field-pointing error messages

**As a** user of the screen,
**I want** each input mistake to produce its own red message on line 21 and
highlight the offending field,
**so that** I can fix the exact problem instead of guessing.

**Acceptance criteria**

1. Blank (zero) Franchise ID: "Franchise/Licensee cannot be blank." (ID field
   highlighted).
2. Franchise ID not in the franchise master: "Franchise/Licensee does not
   exist,pls check." (spacing exactly as in the program; ID field
   highlighted, name field blanked).
3. Start-at-Course-Unit not blank and not in the course unit master: "Course
   Unit Code not found." (unit field highlighted).
4. After any error the screen redraws keeping everything I typed; messages
   and highlights clear on the next pass.
5. Validation runs on every key pass that reaches it, not only on F2.

### US-04 -- Locate a course unit with the search instead of typing it

**As a** user,
**I want** F3 (screen legend "Cmd 03 = Search Course Unit") to locate a
course unit for me,
**so that** I do not have to know the exact 8-character unit code.

**Acceptance criteria**

1. F3 opens the course unit search (SGM551) preloaded with the current
   Start-at-Course-Unit value as the search key.
2. Cancelling the search returns to the panel with nothing changed.
3. A found unit replaces the unit field, its number is echoed under the
   subfile header, and the subfile search re-runs from the new
   (franchise, unit) position.
4. (Known gap, acknowledged) The SGM551 source is not staged: the search
   popup's layout and selection rules are "Unable to determine from source
   code."; the call convention is documented from 20+ sibling programs that
   share the identical idiom.

---

## Epic E3 -- Trust and safety

### US-06 -- Access to this screen is controlled

**As a** security administrator,
**I want** access to the royalty percentage enquiry to be controlled,
**so that** franchise royalty data is visible only to staff who should see
it.

**Acceptance criteria**

1. (Known gap, acknowledged) The staged controller SFC659CL contains no
   authorization call of any kind (no SGM580, no GETUSR, no RTVUSRPRF):
   access is enforced by the calling menu and by IBM i object authority
   only.
2. (Known gap, acknowledged) This deviates from the family pattern: sibling
   controllers SFC753CL (S678), SFC746CL (S681) and SFC773CL (S682) all gate
   entry through SGM580 (user group 'SCH').
3. Beyond access there is no per-outlet entitlement: any franchise ID that
   exists in the master can be browsed once the screen is reached.

---

## Epic E4 -- Way out and navigation

### US-05 -- Re-run, page, and leave without side effects

**As a** user,
**I want** to re-run the search (F2), page the results (F5, legend "Roll
Keys to Page") and leave the screen (F1, legend "Cmd 01 = Return"),
**so that** I can browse the listing at my own pace and abandon it cleanly.

**Acceptance criteria**

1. F1 exits the screen at once -- even with invalid screen contents; nothing
   is written and no job is submitted anywhere (the module is read-only and
   never submits batch work).
2. F2 re-runs the search from the current (franchise, unit) position and
   displays the first page.
3. F5 is intended to page the results; (Known gap, acknowledged) the code
   runs the full re-search and then a second load batch, which can request
   more row slots than the subfile is sized for -- the exact screen outcome
   is "Unable to determine from source code."
4. F9 is enabled on the screen but unprogrammed: it re-displays the panel
   after validation, like a plain Enter.
5. F7 is not a function key on this screen (not declared on the control
   format).

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-02, BR-03, BR-07, BR-16 | SFC659.RPG lines 38, 50-52, 63, 132-135, 183-256; SFC659FM.DSPF lines 37-38 |
| US-02 | BR-03 | SFC659.RPG lines 213-240; SFC659FM.DSPF lines 14-32 |
| US-03 | BR-04, BR-05, BR-13 | SFC659.RPG lines 79-107, 261-264; SFC659FM.DSPF lines 82-83, 91-92 |
| US-04 | BR-06 | SFC659.RPG lines 114-125; SFC659FM.DSPF line 108 |
| US-05 | BR-08, BR-09, BR-10, BR-11 | SFC659.RPG lines 65-75, 127-174; SFC659FM.DSPF lines 39-43, 102-107 |
| US-06 | BR-01, BR-09 | SFC659CL.CLP lines 1-16 (entire file) |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC659CL_LicenseeSatellite_Royalty_Enq*

## 9A. Embedded ERD (Business View)

# Licensee/Satellite Royalty % Enq

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Royalty % Enq (SFC659CL / SFC659)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC (staged folder SFC659CL_LicenseeSatellite_Royalty_Enq)
> **Physical Files:** SFCMST, SFCCSU, SGMCCUL1, MENUCTL (read); SFC659FM is a display file (not an entity); SGM551 is a program (not an entity)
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
| LICENSEE_SATELLITE | SFCMST (PF; DDS not staged) | 3-digit franchise id (CHAIN factor FID 3S0) | Existence check + 40-char name SFFRDS echoed on the panel |
| ROYALTY_COURSE_UNIT | SFCCSU (PF; DDS not staged) | External key (franchise id, course unit) set by RTRCDE KLIST | The listed rows: unit, royalty receive %, period, audit fields |
| COURSE_UNIT_MASTER | SGMCCUL1 (PF; DDS not staged) | Course unit code (CHAIN factor CUNIT 8A) | Existence check of a typed unit; echoed number SGUNUM and description SGUDSC |
| MENU_CONTROL | MENUCTL (PF; staged in _SUBPROGRAMS) | Record 1 | Screen header/footer caption text (CTLCTR/CTLSCR) |
| ENQUIRY_SESSION | (no physical file -- screen fields FID + CUNIT + CMDKEY, SFC659FM subfile) | n/a | In-job enquiry state; CMDKEY is the exit code (KA/KG) |

Note: this module is completely read-only -- it writes no database records
and produces no print output. It is a screen-only enquiry.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LICENSEE_SATELLITE ||--o{ ROYALTY_COURSE_UNIT : "royalty rows per franchise -- key inferred from RTRCDE KLIST, DDS not staged"
    COURSE_UNIT_MASTER ||--o{ ROYALTY_COURSE_UNIT : "unit code carried per row -- inferred, unprovable from staged DDS"
    ENQUIRY_SESSION }o--|| LICENSEE_SATELLITE : "franchise id chained in SFCMST on every pass"
    ENQUIRY_SESSION }o--o| COURSE_UNIT_MASTER : "start-at course unit chained in SGMCCUL1"
    ENQUIRY_SESSION ||--o{ ROYALTY_COURSE_UNIT : "13-row subfile window loaded by SETLL and READE"
    MENU_CONTROL ||--o| ENQUIRY_SESSION : "caption lines shown on the panel"

    LICENSEE_SATELLITE {
        numeric FID "3-digit franchise id"
        string SFFRDS "40-char outlet name shown on panel"
    }

    ROYALTY_COURSE_UNIT {
        numeric FID "franchise id, first key part"
        string SFCCUN "8-char course unit code, second key part"
        numeric SFRYRP "royalty receive percentage 5Y2"
        numeric SFCUSD "period start date, stored YMD 8S0"
        numeric SFCUED "period end date, stored YMD 8S0"
        numeric SFCCID "creating user number 5Y0"
        numeric SFCCDT "creation date, stored YMD 8S0"
        numeric SFCUID "updating user number 5Y0"
        numeric SFCUDT "update date, stored YMD 8S0"
    }

    COURSE_UNIT_MASTER {
        string CUNIT "8-char course unit code, chain key"
        numeric SGUNUM "6-digit course unit number echoed on panel"
        string SGUDSC "40-char course unit description echoed on panel"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "header caption, field CTLCTR"
        string CONTROL_LINE_2 "footer caption, field CTLSCR"
    }

    ENQUIRY_SESSION {
        numeric FID "franchise id input field"
        string CUNIT "start-at course unit input field"
        string CMDKEY "exit code, KA cancel or KG selected"
    }
```

## 3. Entity Definitions

### 3.1 LICENSEE_SATELLITE (SFCMST)

The franchise master: one row per licensee or satellite outlet, keyed by the
3-digit franchise id the user types. This module chains it read-only on
every panel pass (SFC659.RPG lines 46 and 85); a hit fills the name field
SFFRDS (40A) shown next to the ID. Full record layout and file key:
"Unable to determine from source code." (file not staged; the same file is
used by the sibling module SFC753).

### 3.2 ROYALTY_COURSE_UNIT (SFCCSU)

The royalty data: one row per franchise course unit carrying the royalty
receive percentage, the royalty period start/end dates and the row's
audit fields. This module proves its key only through the external key set
with `RTRCDE KLIST KFLD FID KFLD CUNIT` (SFC659.RPG lines 50-52), which
drives the SETLL (line 191) and the READEs (lines 211, 248) -- so the file
is positioned and extended on (franchise id, course unit). Field usage is
provable from the subfile load (lines 213-246): SFCCUN 8A, SFRYRP 5Y2,
SFCUSD/SFCUED/SFCCDT/SFCUDT 8S0 (YMD), SFCCID/SFCUID 5Y0. The rest of the
record layout: "Unable to determine from source code."

### 3.3 COURSE_UNIT_MASTER (SGMCCUL1)

The course unit master. Chained read-only on the 8-character unit code
(SFC659.RPG lines 97 and 185); a hit provides the 6-digit number SGUNUM
(echoed in the subfile header) and the 40-character description SGUDSC
(echoed under the header in pink). Record layout and key: "Unable to
determine from source code." (file not staged).

### 3.4 MENU_CONTROL (MENUCTL)

Record 1 supplies the header caption (CTLCTR, reverse image, row 1) and the
footer caption (CTLSCR, row 22) of the panel (SFC659.RPG lines 54-56; DSPF
REFFLD references). The chain result indicator (99) is never tested. Layout
maintenance happens outside this module.

### 3.5 ENQUIRY_SESSION (logical)

The in-job state of one run: the franchise id and start-at-course-unit
input fields, the 13-row subfile window, the exit command key (CMDKEY:
'KA' = cancelled, 'KG' = a row was selected) and the session indicators
(21/22 field errors, 50/51/55 subfile mechanics, 12 selection-permission
flag). Nothing is persisted: the session dies with the program, and the
controller discards its outcome (SFC659CL.CLP line 16).

## 4. Relationship Descriptions

- ENQUIRY_SESSION references exactly one LICENSEE_SATELLITE: the franchise
  id is chained in SFCMST on every panel pass until it exists.
- ENQUIRY_SESSION optionally references one COURSE_UNIT_MASTER: a non-blank
  start-at-course-unit is chained in SGMCCUL1 on every pass and again at
  each search re-run (NEWOPT).
- The subfile window is a bounded view over ROYALTY_COURSE_UNIT: SETLL
  positions at the (franchise, unit) key and READE extends in file-key
  order until 13 rows are loaded or the file is exhausted. The window is
  not franchise-bounded in the code: no row is re-tested against the
  franchise id (BR wiki, Known Gaps 9).
- LICENSEE_SATELLITE to ROYALTY_COURSE_UNIT (one outlet has many royalty
  rows) is inferred from the key structure; it cannot be proven from staged
  DDS because neither file's layout is staged.
- MENU_CONTROL only decorates the panel.

## 5. Key Design Notes

1. The module is a pure reader: 4 input files, zero writes, no print output;
   the only "artifact" of a run is the exit command key, which the
   controller discards.
2. The (franchise, unit) external key is the module's data contract with
   SFCCSU: it is what makes the Start-at-Course-Unit field a start position
   for the 13-row window.
3. Dates cross a format boundary: SFCCSU stores 8-digit YMD values; the
   panel shows day/month/year via four per-row calls to DAT507 (YMD to DMY).
4. The selection path (X column, 'KG' exit code) is built into the model but
   dormant on the menu path: the selection-permission flag (indicator 12) is
   forced ON at start-up when the controller's default franchise 999 is
   received, hiding the hint and gating the selection test (BR wiki BR-09/
   BR-14).

## 6. Known Gaps and Migration Notes

- SFCCSU, SFCMST and SGMCCUL1 are not staged: full record layouts, physical
  keys and any fields beyond those this program proves are "Unable to
  determine from source code." Rebuild requirements must recover these from
  the live system.
- SGM551 (the F3 course unit search) is not staged: its screen and
  selection behaviour are "Unable to determine from source code."; only the
  call convention (number in, code in/out, blank = cancel) is documented,
  from 20+ sibling programs.
- The 13-row window is not franchise-bounded in the code, and the first
  screen is pre-loaded from the top of SFCCSU (BR wiki BR-16, Known Gaps
  9); a migration should make the window explicitly franchise-scoped.
- The dormant selection path ('KG' exit, X column) either needs to be wired
  to a caller that uses it or removed, so the model matches observable
  behaviour.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-21 | Initial Business View ERD from staged sources (SFC659CL.CLP 16 lines, SFC659.RPG 264 lines, SFC659FM.DSPF 110 lines). |

## 10. Validation Rules

| # | Field | Test (source) | Failure | Indicator |
|---|---|---|---|---|
| V1 | Franchise ID | FID = 0 (IFEQ 0 rejected) | ERR,2 Franchise/Licensee cannot be blank. | 22 |
| V2 | Franchise ID | FID CHAIN SFCMST, result indicator 98 must be off | ERR,3 Franchise/Licensee does not exist,pls check. (name blanked) | 22 |
| V3 | Start-at-Course-Unit | if not blank, CHAIN SGMCCUL1, result indicator 99 must be off | ERR,1 Course Unit Code not found. (INCDE/CUDSC blanked) | 21 |

Notes. (1) Execution order is V1, V2, V3 and the first failure
short-circuits back to the panel (GOTO START) (SFC659.RPG lines 79-107).
(2) All three run on every key pass that reaches them (Enter, F2, F5, F3-
cancel, F9), because they sit before the key handlers (D5-D7). (3) Success
side effects: V2 loads the franchise name SFFRDS for display; V3 loads the
unit number SGUNUM and description SGUDSC for display. (4) The ERR E-list
is declared with 15 elements but only 3 are initialized; ERR,4..ERR,15 are
blank and never referenced.

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Royalty enquiry request | FID + CUNIT panel fields, CMDKEY exit code | the panel is a form for this object |
| Licensee/Satellite outlet | SFCMST row (id + name SFFRDS) | existence-checked, never stored |
| Royalty course-unit record | SFCCSU row (unit, %, period, audit) | the subfile's listed rows |
| Course unit | SGMCCUL1 row (SGUNUM + SGUDSC) | existence-checked, number/description echoed |
| Screen session | SFC659FM subfile + indicators | in-memory only, dies with the program |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| SFCMST | PF (DDS not staged) | IF E K, CHAIN by 3-digit franchise id | Licensee/Satellite master; supplies name SFFRDS |
| SFCCSU | PF (DDS not staged) | IF E K; external key (FID, CUNIT) via RTRCDE; SETLL + READE | royalty rows listed in the subfile |
| SGMCCUL1 | PF (DDS not staged) | IF E K, CHAIN by 8-char unit | course unit master; supplies SGUNUM/SGUDSC |
| MENUCTL | PF (staged in _SUBPROGRAMS) | IF E, OPEN/CHAIN rec 1/CLOSE | caption lines CTLCTR/CTLSCR |
| SFC659FM | DSPF | EXFMT SCRN1; WRITE SCRN2/SCRN3 | screen |

No file is opened for update anywhere in this module.

### 12.2 Key relationships

See section 9A (embedded ERD): SFCMST is probed by franchise id, SFCCSU is
positioned by (franchise, unit) and extended by READE, SGMCCUL1 is probed
by unit -- all independently, on every pass; MENUCTL record 1 is chained
once at start-up (result unchecked).

### 12.3 Field usage provable from this module

| Field | Declared | Source | Use |
|---|---|---|---|
| FID | 3 0 B | SFC659FM line 89 | franchise id input; CHAIN key into SFCMST; first part of the SFCCSU external key; *ENTRY parameter |
| CUNIT | 8A B | SFC659FM line 81 | start-at-unit input; second part of the SFCCSU external key; CHAIN key into SGMCCUL1; F3 search preload |
| FNAME | 40A O | SFC659FM line 94 | franchise name echo (SFFRDS from SFCMST) |
| INCDE | 6Y 0O | SFC659FM line 85 | echoed unit number (SGUNUM from SGMCCUL1 / SGM551) |
| CUDSC | 40A O | SFC659FM line 86 | echoed unit description (SGUDSC) |
| SFCCUN | 8A O | SFC659FM line 20 | subfile row course unit code; also *ENTRY parameter (inert on menu path) |
| SFRYRP | 5Y 2O | SFC659FM line 22 | subfile row royalty receive percentage |
| SDATE/ENDDTE/CREDTE/UPDDTE | 8Y 0O | SFC659FM lines 16, 18, 26, 28 | display dates from DAT507 (YMD to DMY) |
| SFCUSD | 8S 0H | SFC659FM line 32 | stored period start date (YMD); DAT507 input; *ENTRY parameter |
| SFCUED/SFCCDT/SFCUDT | 8S 0 | from SFCCSU read | stored YMD dates; DAT507 inputs |
| SFCCID/SFCUID | 5Y 0O | SFC659FM lines 30, 31 | creating / updating user numbers |
| SEL | 1A B | SFC659FM line 14 | X selection column (dormant on menu path) |
| ERROR | 60A O | SFC659FM line 110 | in-program message line (red, row 21) |
| CTLCTR / CTLSCR | REFFLD MENUCTL | SFC659FM lines 53, 100 | header / footer captions |
| SCDATE | 8Y 0O | SFC659FM line 74 | header date from DAT508 |
| SFSTRT | 4S 0H | SFC659FM line 50 | SFLRCDNBR subfile display-start field |
| ERR,1..ERR,3 | E-list 60-char elements | SFC659.RPG 25, 262-264 | message texts |

Record layouts of SFCMST, SFCCSU and SGMCCUL1: "Unable to determine from
source code." (not staged).

## 13. Data Flow

1. Menu S683 -> SFC659CL -> SFC659 with (FID = 999, blank unit, zero date,
   blank command key). No auth gate, no batch submission.
2. MENUCTL record 1 -> CTLCTR/CTLSCR caption fields (chain result
   unchecked).
3. DAT508 -> SCDATE header field; TIME built-in -> clock field.
4. Panel fields -> validation chain V1-V3; FID hit -> SFFRDS name; CUNIT
   hit -> SGUNUM/SGUDSC echo.
5. NEWOPT: (FID, CUNIT) -> SETLL SFCCSU -> up to 13 rows -> per-row DAT507
   x4 (YMD to DMY) -> subfile SCRN2.
6. F3: CUNIT -> SGM551 -> found unit (number + code) or blank (cancel).
7. Exit: CMDKEY 'KA' or 'KG' -> controller -> ENDPGM (result discarded).

## 14. User Interface Analysis

SCRN1/SCRN2/SCRN3 (24x80 *DS3, subfile KEEP, MSGLOC(24), CHGINPDFT(CS)):

- Row 1: 'SFC659' (white), CTLCTR (reverse image), "Date:" + SCDATE
  (yellow, highlighted, '  /  /    ' edit word).
- Row 2: fixed title " Royalty Course Percentage Receive- Srch " (reverse
  image, two-line literal), "Time:" + TIME built-in (yellow, highlighted).
- Row 3: "Franchise ID........:" + FID (yellow, EDTCDE(Z); RI+PC on 22,
  underline) + FNAME name.
- Row 4: "Start at Course Unit:" + CUNIT (RI+PC on 21, underline) + CUDSC
  description (pink, 4,33).
- Row 5: INCDE unit number (zoned, 5,24).
- Rows 6-8: two-line column headers (underlined, white): "X Unit / Date /
  Date / Percentage / User Date / User Date" over "Course / Start Royalty /
  End Royalty / <-- Creation ---> / <-- Updated --->".
- Row 8 (subfile rows): SEL (turquoise), SFCCUN (red), SDATE (green),
  ENDDTE (yellow), SFRYRP (white, 2 decimals, EDTCDE(3)), SFCCID (zoned),
  CREDTE (pink), SFCUID (zoned), UPDDTE (blue).
- Row 21: ERROR (60A, red).
- Row 22: CTLSCR control line (white).
- Row 23: "Cmd 01 = Return" (white), "Cmd 03 = Search Course Unit" (white),
  "Roll Keys to Page" (green).
- Row 24: "Select with an 'X'" (yellow) -- shown only while indicator 12 is
  OFF; the menu path forces 12 ON at start-up, so the hint never appears
  through SFC659CL.
- Legacy note: legends "Cmd 01"/"Cmd 03" map to F1 (*INKA) / F3 (*INKC).
  F2 (CHANGE) re-runs the search; F5 (ROLLUP, active while 55 is OFF) is
  the next-page key; F9 (CF09) is accepted but unprogrammed and acts as a
  plain Enter; F7 is not a key on this screen (no CF07).

## 15. Reports

None. This module produces no report: the PRINT keyword on the display
file (SFC659FM.DSPF line 8) is unused -- no printer file is opened or
referenced in the code, and no spooled output exists. The royalty data is
browsed on screen only.

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SFC659 | CALL PGM (from SFC659CL) | in: FID 3S0 (999), unit 8A (blank), date 8S0 (0), command key 2A (blank); out: last field values, never read |
| SGM551 | CALL (RPG, in-job, F3 only) | in: XGUNUM 6S0 (pre-zeroed), CUNIT 8A as search key; out: XGUNUM = found number, XGUSNM = found code or blank (cancel). Source not staged |
| DAT507 | CALL (RPG, per row, 4x per page) | in: 8S0 YMD date, 'YMD'/'DMY' formats; out: 8Y0 display date |
| DAT508 | CALL (RPG, start-up) | out: SCDATE system date with century |
| SFCMST / SFCCSU / SGMCCUL1 / MENUCTL | file CHAIN / SETLL / READE | read-only data access |

No program is called for authorization, and no job is submitted anywhere.

## 17. Error Handling

- All validation failures place one of ERR,1/2/3 in the 60-character ERROR
  line (row 21, red) and reverse-image + cursor-position the offending
  field via indicators 21/22; the panel re-displays (GOTO START).
- After every EXFMT the program blanks ERROR and clears indicators 21-27
  (`MOVEA '0000000' *IN,21`, line 69).
- No message file usage; all texts are the in-program ERR E-list (section
  10 of the embedded wiki lists the 3 initialized messages; 04-15 are
  blank).
- The CLP has no monitor and nothing to monitor: there is no authorization
  call to fail and no job to clean up. An escape inside SFC659 surfaces to
  the interactive job. Nothing needs cleanup because nothing is written.
- The MENUCTL chain result (indicator 99) is unchecked: a missing record 1
  would leave the captions blank without any error.

## 18. Security

- **No entry gate**: the staged SFC659CL contains no SGM580, no GETUSR, no
  RTVUSRPRF (all 16 lines listed in Appendix B.1). Access to the module is
  whatever the calling menu and IBM i object authority allow. This
  deviates from the family pattern: SFC753CL (S678), SFC746CL (S681) and
  SFC773CL (S682) all gate through SGM580 (user group 'SCH', minimum level
  1, PRGNM = the program invoked).
- **No per-outlet entitlement**: once inside, any franchise id that exists
  in SFCMST can be browsed; there is no school/region/user filter in the
  program.
- **No audit**: the module writes nothing, so it produces no usage trail.
- A direct CALL of SFC659 (bypassing SFC659CL) is also unauthenticated,
  and the parameter contract would additionally allow a caller to pre-seed
  a real franchise id (not 999), re-activating the dormant selection path
  (BR-09/BR-14).

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S683] --> CLP[SFC659CL]
  CLP --> PGM[SFC659]
  PGM --> MCT[(MENUCTL)]
  PGM --> D508[DAT508]
  PGM --> M1[(SFCMST)]
  PGM --> M2[(SFCCSU)]
  PGM --> M3[(SGMCCUL1)]
  PGM -->|F3 only| U551[SGM551 unit search NOT STAGED]
  PGM -->|per row| D507[DAT507]
```

Figure 3 -- call hierarchy (render separately). No authorization program,
print file or batch queue appears anywhere.

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S683c [S683 components]
    CLP[SFC659CL]
    PGM[SFC659]
    DSP[SFC659FM]
  end
  CLP --> PGM
  PGM --> DSP
  PGM --> MST[(SFCMST)]
  PGM --> RDT[(SFCCSU)]
  PGM --> CUL[(SGMCCUL1)]
  PGM --> MCT[(MENUCTL)]
  PGM --> DTE[DAT508]
  PGM --> DTD[DAT507]
  PGM -->|CALL F3| U551[SGM551 NOT STAGED]
```

Figure 2 -- component dependency (render separately).

## 21. Logical Architecture

The thinnest member of the franchise enquiry family: a 16-line CLP that
only hands parameters (no auth, no batch, no print attributes) and an RPG
subfile enquiry that reads four files (three masters + menu control) to
certify the inputs and fill a 13-row KEEP subfile. The entire "processing"
is the (franchise, unit) SETLL/READE window with per-row date conversion.
Coupling to the F3 search is by the bare parameter convention shared with
20+ sibling programs (SGM551). The built-in selection path (X column, 'KG'
exit code) is the only mechanism that would let this screen drive a
caller; nothing staged consumes it.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded wiki repeats it) | mermaid only |

## 23. Technical Observations

### 23.1 Stale program header title
The header block says "COURSE FEE MAINTENANCE" (SFC659.RPG line 6) while
the description line (line 10) says "Royalty Receive Percentage Search".
The screen title and all logic match the royalty search; the title is a
leftover from the template this screen descended from (cf. the vestigial
SCFSDT/SCFPEK fields, 23.3).

### 23.2 Dead-code inventory
- CU# (Z-ADD SGUNUM CU# 60, line 161): the selected row's unit number is
  copied into a working field that is never read.
- &CRSU/&STRD path: parameters SFCCUN and SFCUSD land in subfile fields
  that the first READE overwrites; inert on the menu path (23.8 note in
  BR wiki section 3.2 applies).
- Start-of-pass Z-ADD 1 SFSTRT (line 66) is always overwritten by Z-ADD
  SFLLOC SFSTRT (line 127) before any display.
- The SFCMST chain in the start-up ELSE branch (line 46, indicator 96)
  only matters for a direct call with a non-999 FID; N96 name echo is its
  only use.
- The selection copy of the row unit code (MOVEL SGUSNM CUNIT, line 162)
  is visible to the caller only if the controller ever read it back -- it
  does not.

### 23.3 Vestigial subfile fields
SCFSDT (8S 0H) and SCFPEK (1A H) (SFC659FM.DSPF lines 24-25) are hidden
subfile fields never referenced in SFC659.RPG -- likely remnants of the
course-fee program from which this screen was derived (see 23.1).

### 23.4 The ANDEQ'0' selection guard
The selection test (line 159, change mark 14077C) is `*IN12 ANDEQ '0'`.
This is the codebase's house idiom for testing indicator state (the same
form, paired with ANDEQ '1', appears in SGM570, SGM583, SFC746, SGM600,
SGM632 and other staged programs, where it plainly means "indicator off");
under a strict OPM ANDEQ definition ((factor 1 AND factor 2) = 0), a
constant-zero factor 2 would make the condition always true. Which reading
governs is "Unable to determine from source code." -- but the business
effect on the menu path is identical either way: flag 12 is ON for the
whole session and the controller discards the selection result
(BR-09/BR-14).

### 23.5 F5 double-load arithmetic
The F5 path runs NEWOPT (repositions, clears, loads up to 13 rows, leaving
SAVRRN at the count) and then LDSFLE, which starts from SAVRRN and would
write rows 14..26 against SFLSIZ(0014) (SFC659FM.DSPF line 37). The exact
screen result (including whether the overflow is ignored or raised at
runtime) is "Unable to determine from source code." The roll-up key is at
least gated: N55 ROLLUP(03) makes F5 active only while indicator 55 is
off, i.e. only when the last read succeeded (more rows exist).

### 23.6 Message wording artefacts (preserved verbatim)
"Franchise/Licensee does not exist,pls check." (missing space after the
comma). The other two messages end with a period. All three are preserved
verbatim in the embedded wiki, section 10 of it, and Appendix B.

### 23.7 Column-7 / byte-mark audit
SFC659.RPG (264 lines): 94 column-7 '*' comment lines, 0 column-7 '-'
lines. Fifteen bytes above 127 exist -- 0x9B at column 5 on lines 8-11 and
0x9A at column 5 on lines 24, 26, 58, 77, 109-113, 126 and 257 --
EBCDIC-derived change/debug marks in the sequence-number area. Every
affected line is a column-7 '*' comment, so all active code was treated as
active and no comment was misread as code. Appendix B normalizes those
bytes to '?'. CLP and DSPF: 0 non-ASCII bytes. No BOM in any file.

### 23.8 RTRCDE external key is set once
The RTRCDE KLIST (lines 50-52) is issued once at start-up and governs all
subsequent SETLL/READE on SFCCSU. The key fields (FID, CUNIT) hold their
current values at each call, so the same statement implements both
"search on the current inputs" (F2) and "search after F3 replaced CUNIT"
without re-issuing the KLIST.

### 23.9 First-pass pre-load
The EXSR NEWOPT before the panel loop (line 63) runs with FID = 0 and a
blank CUNIT (BR-16). Combined with the fact that a plain Enter does not
re-run the search (BR-11), the user sees up to 13 rows from the top of the
file until F2/F5/F3-found. Whether this is intended (a "latest data"
preview) or accidental is "Unable to determine from source code."

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SFC659CL | CLP | Available (staged folder) | controller |
| SFC659 | RPG | Available (staged folder) | subfile enquiry |
| SFC659FM | DSPF | Available (staged folder) | screen (SCRN1/SCRN2/SCRN3) |
| MENUCTL | PF | Available (_SUBPROGRAMS; CTLSRC per project rule) | screen captions (record 1) |
| DAT507 | RPG | Available (_SUBPROGRAMS; CTLSRC per project rule) | YMD to DMY row date conversion |
| DAT508 | RPG | Available (_SUBPROGRAMS; CTLSRC per project rule) | header system date with century |
| DAT505 / DATCHG / INVDAT | RPG / PF | DATCHG staged as 3-line placeholder stub; INVDAT no staged copy -> Not found | date-conversion internals of the DAT507/DAT508 family |
| SGM551 | RPG | **Not found** (no staged copy; called by 20+ sibling programs) | F3 course unit search popup |
| SGMCCUL1 | PF | **Not found** (no staged DDS; usage provable from this program) | course unit master (existence + echo) |
| SFCCSU | PF | **Not found** (no staged DDS; usage provable from this program) | royalty rows listed in the subfile |
| SFCMST | PF | **Not found** (no staged DDS; used across the SFC franchise family) | licensee/satellite master (existence + name) |

No live IBM i search was performed in this offline pass; availability
reflects the staged folders 01_SOURCE_FILE and 01_SOURCE_FILE\_SUBPROGRAMS.
Shared utilities in BIBASSRC/CTLSRC or BIBASSRC/MMSRC are marked Available
per the project classification rule.

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed verbatim below (non-
printable EBCDIC-derived bytes normalized to '?'; trailing blanks trimmed).

### B.1 SFC659CL.CLP (controller, 16 lines)

```
/*  Program     : SFC659CL                                          */
/*  Created By  : Janice Tay                                         */
/*  Created Date: 14/07/17                                           */
/*  Modified   :                                                     */
/*  Date    By    Description                                        */
/*===================================================================*/
             PGM
             DCL        VAR(&FID)  TYPE(*DEC)  LEN(3 0) VALUE(999)
             DCL        VAR(&CRSU) TYPE(*CHAR) LEN(8)
             DCL        VAR(&STRD) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CMDKEY) TYPE(*CHAR) LEN(2)
/*===================================================================*/

             CALL       PGM(SFC659) PARM(&FID &CRSU &STRD &CMDKEY)

 END:        ENDPGM
```

### B.2 SFC659.RPG (subfile enquiry, 264 lines)

```
     F*****************************************************************
     F*****************************************************************
     F*                                                               *
     F*  PROGRAM DOES THE FOLLOWING:                                  *
     F*                                                               *
     F*  COURSE FEE MAINTENANCE
     F*                                                               *
     ?F* Created By   : Tee Chong Hong                                 *
     ?F* Creation Date: 28/12/2005                                     *
     ?F* Description  : Royalty Receive Percentage Search              *
     ?F*                                                               *
     F* ------------------------------------------------------------------
     F* Date     Name    Description                                  *
     F* 010216   TAYLH   Amend program logic                          *
     F* 140717   TAYLH   Allow FID to be changed                      *
     F* ------------------------------------------------------------------
     FSFC659FMCF  E                    WORKSTN      KINFDS INFDS
     F                                        RRN   KSFILE SCRN2
     FMENUCTL IF  E                    DISK                           UC
     FSFCCSU  IF  E           K        DISK
     FSGMCCUL1IF  E           K        DISK
     FSFCMST  IF  E           K        DISK
     F*
     ?F*****************************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
     ?E*****************************************************************
     IINFDS       DS
     I                                    B 378 3790SFLLOC
     C*****************************************************************
     C           *ENTRY    PLIST
     C                     PARM           FID
     C                     PARM           SFCCUN
     C                     PARM           SFCUSD
     C                     PARM           CMDKEY
     C*
     C                     MOVEL'KA'      CMDKEY
     C*
     C                     Z-ADD13        SCRNSZ  30
     C*
     C                     SETOF                     12
14077C           FID       IFEQ 999
  |  C                     Z-ADD0         FID
  |  C                     MOVEL*BLANK    FNAME
  |  C                     SETON                     12
14077C                     ELSE
     C           FID       CHAINSFCMST               96
     C  N96                MOVELSFFRDS    FNAME
14077C                     ENDIF
     C*
     C           RTRCDE    KLIST
     C                     KFLD           FID
     C                     KFLD           CUNIT
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C***
     ?C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DAT508'
     C                     PARM           SCDATE           With Century
     C*
     C                     EXSR NEWOPT
     C*
     C           START     TAG
     C                     Z-ADD1         SFSTRT
     C                     WRITESCRN3
     C                     EXFMTSCRN1                      SCRN1
     C                     MOVEA'0000000' *IN,21
     C                     MOVEL*BLANKS   ERROR
     C*
     C   KA                DO
     C                     MOVEL'KA'      CMDKEY
     C                     GOTO END
     C                     ENDDO
     C*
     ?C* Valid Licensee Id,
     C*
14077C           FID       IFEQ 0
     C                     MOVEL*BLANKS   FNAME
     C                     MOVELERR,2     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ELSE
     C           FID       CHAINSFCMST               98
     C  N98                MOVELSFFRDS    FNAME
     C   98                DO
     C                     MOVEL*BLANKS   FNAME
     C                     MOVELERR,3     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
     C*
     C           CUNIT     IFNE *BLANKS
     C           CUNIT     CHAINSGMCCUL1             99
     C  N99                Z-ADDSGUNUM    INCDE
     C  N99                MOVELSGUDSC    CUDSC
     C   99                DO
     C                     Z-ADD0         INCDE
     C                     MOVEL*BLANK    CUDSC
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
     ?C*================================================================
     ?C** Search Course Unit
     ?C*================================================================
     ?C*
     ?C*  Cmd 03 = Search Course Unit
     C   KC                DO
     C                     Z-ADD0         XGUNUM
     C                     MOVEL*BLANK    XGUSNM
     C                     CALL 'SGM551'
     C                     PARM           XGUNUM  60
     C                     PARM CUNIT     XGUSNM  8
     C           XGUSNM    CABEQ*BLANK    START
     C                     MOVELXGUSNM    CUNIT
     C                     Z-ADDXGUNUM    INCDE
     C                     EXSR NEWOPT
     C                     GOTO START
     C                     END
     ?C*
     C                     Z-ADDSFLLOC    SFSTRT
     C*
     C*-------------------------------------------------------
     C* NEW SEARCH FIELD ENTERED?
     C*
     C   02                DO                              02 = CHG ON SCR
     C                     EXSR NEWOPT
     C                     GOTO START
     C                     END
     C*
     C*-------------------------------------------------------
     C* ROLLUP KEY ACTIVATED, LOAD NEXT PAGE
     C*
     C   03                DO
     C                     EXSR NEWOPT
     C                     EXSR LDSFLE
     C                     GOTO START
     C                     END
     C*
     C*-------------------------------------------------------
     C* SEE IF THERE WAS A SELECTION (IF SUBFILE NOT EMPTY)
     C*
     C  N51                GOTO START                       NO DETAIL
     C*                                                     RECORDS
     C*----------------------------------------------------------------
     C* PROCESS DETAIL RECORDS - FIND OUT IF ANY WERE SELECTED
     C*
     C                     SETOF                     99
     C                     READCSCRN2                    99
     C           *IN,99    DOWEQ'0'
     C*
     C           SEL       IFEQ 'X'
14077C           *IN12     ANDEQ'0'
     C*
     C                     Z-ADDSGUNUM    CU#     60
     C                     MOVELSGUSNM    CUNIT
     C*
     C                     MOVEL'KG'      CMDKEY  2
     C*
     C                     GOTO END
     C                     ENDIF
     C*
     C                     READCSCRN2                    99
     C                     ENDDO                           END DO 99
     C*
     C*-------------------------------------------------------
     C*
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
     C           CUNIT     CHAINSGMCCUL1             99
     C  N99                Z-ADDSGUNUM    INCDE
     C  N99                MOVELSGUDSC    CUDSC
     C   99                Z-ADD0         INCDE
     C   99                MOVEL*BLANK    CUDSC
     C*
     C           RTRCDE    SETLLSFCCSU
     C                     Z-ADD0         RRN     50
     C                     Z-ADD0         SAVRRN  50
     C                     SETON                     50
     C                     WRITESCRN1
     C                     SETOF                     505155
     C                     EXSR LDSFLE
     C                     ENDSR
     C********************************************************************
     C* LDSFLE - LOAD ONE PAGE OF SUBFILE.                               *
     C********************************************************************
     C           LDSFLE    BEGSR
     C*
     C                     Z-ADDSAVRRN    RRN
     C           1         DO   SCRNSZ
     C*
     C           READER    TAG
     C                     SETOF                     55
01026C***                  READ SFCCSU                   55
     C           NXTREC    TAG
01026C           FID       READESFCCSU                   55
     C           *IN55     DOWEQ'0'
     C*
     C                     Z-ADD0         SDATE
     C                     CALL 'DAT507'
     C                     PARM SFCUSD    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           SDATE
     C*
     C                     Z-ADD0         ENDDTE
     C                     CALL 'DAT507'
     C                     PARM SFCUED    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           ENDDTE
     C*
     C                     Z-ADD0         CREDTE
     C                     CALL 'DAT507'
     C                     PARM SFCCDT    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           CREDTE
     C*
     C                     Z-ADD0         UPDDTE
     C                     CALL 'DAT507'
     C                     PARM SFCUDT    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           UPDDTE
     C*
     C  N51                SETON                     51
     C                     ADD  1         RRN
     C*
     C                     MOVE *BLANK    SEL
     C                     WRITESCRN2
     C*
01026C           FID       READESFCCSU                   55
01026C***                  READ SFCCSU                   55
     C  N55                ENDDO
     C                     ENDDO
     C*
     C                     Z-ADDRRN       SFSTRT
     C                     Z-ADDRRN       SAVRRN
     C*
     C                     ENDSR
     ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C*****************************************************************
     O* T A B L E S
     O*=====================================================================
 **
Course Unit Code not found.                             01
Franchise/Licensee cannot be blank.                     02
Franchise/Licensee does not exist,pls check.            03
```

### B.3 SFC659FM.DSPF (screen, 110 lines)

```
     A*%%TS  SD  20170714  154226  TAYLH       REL-V7R1M0  5770-WDS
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
     A*%%TS  SD  20051228  161820  TEECH       REL-V5R2M0  5722-WDS
     A                                      KEEP
     A            SEL            1A  B  8  2CHECK(ER)
     A                                      COLOR(TRQ)
     A            SDATE          8Y 0O  8 14EDTWRD('  /  /    ')
     A                                      COLOR(GRN)
     A            ENDDTE         8Y 0O  8 26EDTWRD('  /  /    ')
     A                                      COLOR(YLW)
     A            SFCCUN         8A  O  8  4COLOR(RED)
     A            SGUNUM         6S 0H
     A            SFRYRP         5Y 2O  8 38EDTCDE(3)
     A                                      COLOR(WHT)
     A            SCFSDT         8S 0H
     A            SCFPEK         1A  H
     A            CREDTE         8Y 0O  8 52EDTWRD('  /  /    ')
     A                                      COLOR(PNK)
     A            UPDDTE         8Y 0O  8 70EDTWRD('  /  /    ')
     A                                      COLOR(BLU)
     A            SFCCID         5Y 0O  8 46EDTCDE(Z)
     A            SFCUID         5Y 0O  8 64EDTCDE(Z)
     A            SFCUSD         8S 0H
     A*  91/05/17  12:51:06    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1                     SFLCTL(SCRN2)
     A*%%TS  SD  20170714  135258  TAYLH       REL-V7R1M0  5770-WDS
     A                                      SFLSIZ(0014)
     A                                      SFLPAG(0013)
     A                                      CF01
     A N55                                  ROLLUP(03)
     A                                      CHANGE(02)
     A                                      CF09
     A                                      CF03
     A                                      KEEP
     A                                      BLINK
     A                                      OVERLAY
     A N50 51                               SFLDSP
     A N50                                  SFLDSPCTL
     A  50                                  SFLCLR
     A            SFSTRT         4S 0H      SFLRCDNBR
     A                                  1  2'SFC659'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 20REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 20' Royalty Course Percentage Receive-
     A                                       Srch '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A                                      DSPATR(HI)
     A                                  4  2'Start at Course Unit:'
     A                                      COLOR(WHT)
     A                                  7  2'X Unit       Date        Date     -
     A                                      Percentage User  Date        User  -
     A                                      Date     '
     A                                      DSPATR(UL)
     A                                      COLOR(WHT)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                  6  3' Course     Start       End       -
     A                                      Royalty <-- Creation ---> <--  Upda-
     A                                      ted --->'
     A                                      COLOR(WHT)
     A            CUNIT          8A  B  4 24
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      DSPATR(UL)
     A            INCDE          6Y 0O  5 24EDTCDE(Z)
     A            CUDSC         40A  O  4 33COLOR(PNK)
     A                                  3  2'Franchise ID........:'
     A                                      COLOR(WHT)
     A            FID            3  0B  3 24COLOR(YLW)
     A                                      EDTCDE(Z)
14077A  22                                  DSPATR(RI)
14077A  22                                  DSPATR(PC)
     A                                      DSPATR(UL)
     A            FNAME         40A  O  3 28
     A*  91/05/17  12:36:34    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN3
     A*%%TS  SD  20170714  154226  TAYLH       REL-V7R1M0  5770-WDS
     A                                      KEEP
     A            CTLSCR    R        O 22  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                 23  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A N12                             24 29'Select with an ''X'''
     A                                      COLOR(YLW)
     A                                 23 63'Roll Keys to Page'
     A                                      COLOR(GRN)
     A                                 23 29'Cmd 03 = Search Course Unit'
     A                                      COLOR(WHT)
     A            ERROR         60A  O 21 11COLOR(RED)
```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch-9 prompt (col-7 comment rule included) | 2026-12-21 | Generated for S683 from staged sources; ASCII only, no rendered images; mermaid fenced blocks for all figures; markdown-only deliverables. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu S683 | SFC659CL | CALL | entry |
| SFC659CL | SFC659 | CALL PGM | always, with &FID = 999, &CRSU, &STRD, &CMDKEY |
| SFC659 | SFCMST | file CHAIN | start-up ELSE branch (non-999 direct calls only) and V2 on every pass |
| SFC659 | MENUCTL | file OPEN / CHAIN rec 1 / CLOSE | start-up (result unchecked) |
| SFC659 | DAT508 | CALL | start-up |
| SFC659 | SGMCCUL1 | file CHAIN | V3 (unit not blank), NEWOPT echo, and the F3-found echo path |
| SFC659 | SGM551 | CALL | F3 only, in-job |
| SFC659 | SFCCSU | file SETLL (external key FID, CUNIT) | every NEWOPT: start-up, F2, F5, F3-found |
| SFC659 | SFCCSU | file READE | per row of each page load (up to 13, twice on the F5 path) |
| SFC659 | DAT507 | CALL | 4x per subfile row loaded (period start/end, created, updated) |

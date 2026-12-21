# SFC742 -- Licensee Monthly Data Entry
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

**Licensee Monthly Data Entry** (menu S673) is the interactive screen through
which licensee (franchise-run) classes are reported for the current month. It is
a **search-and-mark panel, not a data-entry form**: it lists up to 13 matching
licensee classes per page -- class number, franchise id, store number, course
unit short name, day code, schedule start/end date, start time, teacher name,
status and `ClsCurr` (how many monthly count records the class already has this
month) -- the operator types `X` in the `SelClass` column of the classes that
actually ran, and presses Enter. For every marked row the program then calls
`SFC741` ("AddMonthlyClassCount", per the screen legend) with the internal user
number and the class number. F9 ("Cmd 09 = AddNewClass") calls `SFC738` with the
typed class number.

**The program writes no business file of its own.** Every database file it opens
is input-only (all nine business F-specs are `IF ... DISK`); its only output
operations are subfile `WRITE`/`UPDAT` against the display file. All create
logic lives in `SFC741` and `SFC738`, and **neither source is staged**, so what
they validate and write is "Unable to determine from source code." There is no
change path and no delete path on this screen at all.

Other structural facts that shape the module:

- The month is **never chosen by the user**: `CURYM` (YYYYMM) is derived from the
  system date once at start-up, so the screen can only work on the current month.
- The store scope is a **constant of the caller**: the controller `SFC742CL`
  passes store **100 (Licensee)**; the twin controller `SFC742C2` (menu S685,
  Satellite Monthly Data Entry) passes **1**, and both call the same `SFC742`
  object and the same display file -- exactly what the program's own change note
  "111215 TAYLH Pass in sch Licensee=100 Satellite=1" describes.
- **No batch job exists**: no `SBMJOB`, no job-queue lookup, no work member.
  Everything happens in the interactive job.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SFC742CL.CLP | 33 | Controller: RTVUSRPRF, SGM580 authorization gate (SCH / MINLVL 1 / PRGNM 'SFC742'), CALL SFC742 with (user no, franchise 0, store 100) |
| SFC742.RPG | 361 | Panel program: captions, current-month derivation, search validation, paged subfile load, mark validation, calls to SFC741 / SFC738 |
| SFC742FM.DSPF | 130 | Display file: SCRN1 (subfile control + search fields), SCRN2 (subfile rows), SCRN3 (error + footer line) |
| SGM580.RPG | 149 | Staged shared authorization program called by the controller (MENUPRF / SCHUSR / SCHUAL / SCHPAL) |
| SFC742C2.CLP | 33 | Staged twin controller for menu S685 (Satellite), passes store 1 -- used here only to prove the store-constant pattern |

### 1.2 Scope

In scope: the controller's authorization and parameter hand-off, every screen
field and its validation, the paging and row-filter logic of the load routine,
the mark-validation and dispatch logic, the display file behaviour, and the
program's own dead/unreachable code. Out of scope / not traceable: `SFC741`,
`SFC738` and the DDS of `SFRCLS`, `SFRDTLL1`, `SFRUAL`, `SFCMST`, `SFCSTR` (all
unstaged) -- where those internals matter this document states: "Unable to
determine from source code."

## 2. Program Overview

### 2.1 SFC742CL (CLP, controller, 33 lines)

1. Declares its variables; `&PRGNM = 'SFC742'`, `&MINLVL = 1`, `&FID = 0`,
   `&STR = 100` (lines 4-17).
2. `RTVUSRPRF RTNUSRPRF(&ASUSR)` -- the signed-on profile (line 22).
3. `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD
   &STRNUM &SPELVL)` -- user group SCH, the user id, minimum level 1, program
   name **'SFC742'** (lines 23-24). SGM580 returns the internal user number in
   `&INNBR` and the cancel code in `&CANCOD`.
4. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- unauthorized users never
   see the panel; the label `END` is the `ENDPGM` line itself (lines 25, 33).
5. `CALL PGM(SFC742) PARM(&INNBR &FID &STR)` -- three packed parameters:
   internal user number, franchise id 0, store **100** (line 31). Then `ENDPGM`.

**PRGNM quirk: none.** The controller passes the same program name it calls
(`'SFC742'`), unlike e.g. SGM664CL which passes `'SWS556'` for SGM664. The
Satellite controller SFC742C2 also passes `'SFC742'` (its own name is
SFC742C2), so one SCHPAL authority row covers both menus.

**No batch submission.** No `SBMJOB`, no MENU16/OPTIONS job-queue lookup, no
`MSGJOBQ`, no `OVRDBF`, no MBRGET/ADDMBR/ZAPMBR work-member handling: the module
is entirely in-job and interactive. Five declared variables (`&ITMYM`,
`&INCNTR`, `&NAME`, `&CMD`, and `&USRLVL`/`&STRNUM`/`&SPELVL` which are SGM580
outputs only) are never used for anything.

### 2.2 SFC742 (OPM RPG, 361 lines)

| Aspect | Value |
|---|---|
| Header specs | **none active** -- lines 18-20 carry an `H` in column 6 but column 7 is `*`, so they are comments; the program relies on default H-spec settings |
| Files (F-specs 22-32) | SFC742FM (CF E WORKSTN, KINFDS INFDS, RRN KSFILE SCRN2); MENUCTL (IF E DISK, UC mark); SFRUAL, SFCMST, SFRCLS, SGMCCUL1, SFCSTR, SFRDTLL1, STCMST, ECMMBR (all IF E K DISK) -- **every business file is input-only** |
| E-list | `E ERR 1 20 70` (line 35): 6 message texts, 20 chars each, error-indicator numbers in cols 71-72 (the texts are the trailing lines 356-361) |
| I-list | none -- all fields come from the externally described files |
| *ENTRY PLIST | INNUMB 5 0 (internal user no), FID 3 0 (franchise id), SCHSTR 3 0 (store/school) |
| Key lists | KEYS1 = (FID, SCHSTR) for SFCSTR; KEYCLS = (FID, SCHSTR), **never used in active code**; KEYDTL = (SFCCL#, CURYM) for SFRDTLL1; KUAL1 is defined inside LDSFLE = (INNUMB, SFCLID) |
| Start-up (59-88) | SFCSTR lookup for SCHNAM (unused, 59-62); OPEN/CHAIN(rec 1)/CLOSE MENUCTL for the captions (64-66); `CALL DAT508` -> SCDATE with century (70-71); `TIME TTIME` (73, result unused -- the screen uses the DDS TIME reserved word); `CALL DAT507` DMY->YMD -> CURDTE (75-80); CURYM = first 6 digits of CURDTE = YYYYMM (82); SCRNSZ = 13 (84); `EXSR NEWOPT` first load (87); SFSTRT = 1 (88) |
| Main loop (90-196) | TAG START: WRITE SCRN3, EXFMT SCRN1, `MOVEA '000000' *IN,21` (clears 21-26), ERROR cleared, `Z-ADD SFLLOC SFSTRT`; F1 -> END; F9 -> CALL SFC738 + reload; FID check (SFCMST); franchise+store check (SFCSTR); course unit check (SGMCCUL1); indicator 02 -> reload; indicator 03 -> next page; N51 (no rows) -> loop; READC mark validation; 1..SAVRRN dispatch loop calling SFC741 |
| Subroutines | NEWOPT (205-220) clears the subfile and positions SFRCLS; LDSFLE (224-342) loads/append one page of 13 rows; GETFRC (346-351) duplicates the start-up school lookup and is **never called** |
| End (198-200) | TAG END: SETON LR, RETRN -- no cleanup, no final message |

### 2.3 SFC742FM.DSPF (130 lines)

Three record formats, `DSPSIZ(24 80 *DS3)`, `CHGINPDFT(CS)`, `MSGLOC(24)`,
`PRINT`:

- **SCRN2** (`SFL`, `KEEP`) -- the list row: `SEL` 1A input (CHECK(ER),
  RI+PC under ind 21, PR/BLU under ind 14, TRQ when N14), `SFCCL#` 8Y 0 PNK,
  `SFCLID` 3Y 0, `SFCLOC` 3Y 0 RED, `SFCRSE` 8A, `SFCDAY` 1A BLU, `SDATE` 8Y 0
  PNK (DD/MM/YYYY), `ENDDTE` 8Y 0 YLW (DD/MM/YYYY), `SFCSTI` 4Y 0 (H:MM edit
  word), `TNAME` 14A BLU, `SFCSTS` 1A PNK, `CURCNT` 4Y 0 GRN HI RI EDTCDE(Z);
  hidden pass-through fields `SFCCS#`, `SFCCSD`, `SFCCED`, `SFCCDT`, `SFCETI`,
  `SFCGME`, `SFCTTY`, `SFCTCH`.
- **SCRN1** (`SFLCTL(SCRN2)`, `SFLSIZ(0014)`, `SFLPAG(0013)`, `CF01`, `CF09`,
  `CHANGE(02)`, `ROLLUP(03)` under N55, `KEEP BLINK OVERLAY`, `SFLDSP` on N50/51,
  `SFLCLR` on 50, `SFSTRT` = SFLRCDNBR) -- the panel: program id "SFC742",
  CTLCTR caption, title literal "Licensee Classes Search", Date: SCDATE, Time:
  TIME reserved word, the two-line column heading, and the four search fields
  `FID` 3Y 0 (ind 22), `CRSCDE` 8A (ind 24), `CRSU#` 6Y 0 RED output, `CLS#`
  8Y 0 (ind 23) with the green prompt "Start From:", plus `FNAME` 40A.
- **SCRN3** (`KEEP`) -- CTLSCR footer (row 22), `ERROR` 60A RED (row 21), and
  the legend row 23: "Cmd 01 = Return", "X = AddMonthlyClassCount" (PNK),
  "Cmd 09 = AddNewClass" (TRQ).

## 3. Functional Specification

### 3.1 What the module does (business language)

- Lists the licensee classes the operator is entitled to, that are active, and
  that belong to the store the module was started for (100 = Licensee).
- Lets the operator narrow that list by franchise id, by "class number starting
  from", and by course unit short name, and page through it with Roll-Up.
- Shows, per class, how many monthly class-count records already exist for the
  current system month.
- Records the month for every `X`-marked class by calling the add program once
  per row; records one class by number through the F9 add program.
- Refuses a half-typed selection (unknown franchise, unknown course unit code, a
  mark that is not `X`) and, in the mark case, records nothing at all in that
  pass.

### 3.2 Inputs (panel fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| Franchise ID | FID | 3Y 0, EDTCDE(Z), yellow | no | BR-07, BR-08 (V2) |
| CrseUnitCode | CRSCDE | 8A, white | no | BR-10 (V4) -- matched against the course unit **short name** |
| ClassNumber (Start From) | CLS# | 8Y 0, EDTCDE(Z) | no | BR-12 (V6); also the F9 payload (V11) |
| Course Unit No | CRSU# | 6Y 0, EDTCDE(Z), red, output | n/a | BR-11 -- **never written by the program** |
| SelClass (mark column) | SEL | 1A, input, CHECK(ER) | no | BR-18 (V5); legend "X = AddMonthlyClassCount" |

Everything else on the screen is output. There is no month field, no
confirm/accept key and no command field.

### 3.3 Processing (Enter path)

After `EXFMT SCRN1` the program clears indicators 21-26 and the error text,
re-validates the search fields (franchise, franchise+store pair, course unit
code -- each failure puts its message in `ERROR` and redisplays), then either
reloads (search field changed), appends the next page (Roll-Up), or -- when rows
are displayed -- scans the **changed** subfile records for an illegal mark and
finally walks rows 1..`SAVRRN`, calling `SFC741 (INNUMB, SFCCL#)` for each row
still marked `X`, clearing the mark and refreshing that row. The loop then
redisplays. F1 ends the program (LR on, nothing else happens).

### 3.4 Outputs

- No business-file writes, no print file, no spooled output, no data area.
- `CALL SFC741` once per marked row: parameters INNUMB (5S 0) and SFCCL# (8S 0
  from the class row). Effect: "Unable to determine from source code."
- `CALL SFC738` once per F9 press: parameters INNUMB and the `CLS#` screen field
  (8Y 0, passed by reference). Effect: "Unable to determine from source code."
- Screen output only: the 13-row page, the ClsCurr count per row, the franchise
  description, system date/time and error texts.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S673 (menu number from the module reference, not from source) | entry |
| Controller | SFC742CL | SGM580 gate + 3-parameter hand-off; no batch side |
| Presentation | SFC742FM (SCRN1/SCRN2/SCRN3) | paged subfile, 13 rows visible |
| Application logic | SFC742.RPG | search validation, row filtering, paging, mark validation, dispatch |
| Data access | SFRCLS, SFRDTLL1, SFRUAL, SFCMST, SFCSTR, SGMCCUL1, STCMST, ECMMBR, MENUCTL -- all read-only | no output file |
| Services | SGM580 (auth), DAT508 (system date), DAT507 (date conversion x4 per row + 1) | family utilities |
| Write layer | SFC741 (monthly class count), SFC738 (new class) | **NOT STAGED** |

## 5. Process Flow

```mermaid
flowchart TD
  A[Menu S673 calls SFC742CL] --> B[RTVUSRPRF and SGM580 with PRGNM SFC742 MINLVL 1]
  B --> C{Cancel code OK}
  C -->|no| Z[End - nothing runs]
  C -->|yes| D[CALL SFC742 with user no, franchise 0, store 100]
  D --> E[MENUCTL captions, DAT508 and DAT507 set current month, first load]
  E --> F[Display licensee class list]
  F --> G{Key or Enter}
  G -->|F1| Y[Return, LR on]
  G -->|F9 Cmd 09| H[CALL SFC738 with user no and class number]
  H --> R[Clear and reload list] --> F
  G -->|Enter| K{Franchise id valid}
  K -->|no| M1[Message ERR 5 and redisplay] --> F
  K -->|yes| L{Franchise and store pair known}
  L -->|no| M2[Message ERR 4 and redisplay] --> F
  L -->|yes or franchise blank| N{Course unit code known}
  N -->|no| M3[Message ERR 6 and redisplay] --> F
  N -->|yes or blank| O{Search field changed}
  O -->|yes| R
  O -->|no| P{Roll up pressed}
  P -->|yes| Q[Append next 13 rows] --> F
  P -->|no| S{Every changed mark is X or blank}
  S -->|no| M4[Message ERR 1, scroll to row, nothing added] --> F
  S -->|yes| T[For each row marked X call SFC741 and clear the mark]
  T --> F
```

Figure 1 -- process flow (render separately).

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | SGM580 returns CANCOD <> 'OK' | controller returns; panel never called | CLP 23-25 |
| D2 | indicator KA (F1) | GOTO END, SETON LR, return | RPG 99, 198-200 |
| D3 | indicator KI (F9) | CALL SFC738 (INNUMB, CLS#) then EXSR NEWOPT | RPG 104-109 |
| D4 | FID <> 0 and FID not in SFCMST | ERR,5 + SETON 22 + GOTO START | RPG 112-122 |
| D5 | FID <> 0 and found | FNAME = SFFRDS (description shown) | RPG 121 |
| D6 | SCHSTR <> 0 and FID <> 0 and pair not in SFCSTR | ERR,4 + SETON 23 + GOTO START | RPG 126-135 |
| D7 | CRSCDE not blank and not in SGMCCUL1 (short-name key) | ERR,6 + SETON 24 + GOTO START | RPG 136-143 |
| D8 | indicator 02 (CHANGE, i.e. Enter with a changed search field) | EXSR NEWOPT (full reload), GOTO START | RPG 149-152 |
| D9 | indicator 03 (ROLLUP) | EXSR LDSFLE (append next 13), GOTO START | RPG 155-158 |
| D10 | N51 -- no rows were written to the subfile | GOTO START (mark handling skipped) | RPG 163 |
| D11 | a changed SEL is neither blank nor 'X' | ERR,1 + SETON 21 + UPDAT + GOTO START; **no adds at all this pass** | RPG 165-178 |
| D12 | row exists (CHAIN SCRN2 ok) and SEL = 'X' | CALL SFC741 (INNUMB, SFCCL#); SEL cleared; UPDAT | RPG 180-194 |
| D13 | CLS# <> 0 at load time | SETLL SFRCLS at CLS# (else *LOVAL) | RPG 213-217 |
| D14 | (INNUMB, SFCLID) not in SFRUAL | row skipped silently | RPG 245-248 |
| D15 | SFCSTS <> 'A' | row skipped silently | RPG 249-251 |
| D16 | FID <> 0 and FID <> SFCLID | row skipped | RPG 258-261 |
| D17 | SCHSTR <> 0 and SCHSTR <> SFCLOC | row skipped | RPG 263-266 |
| D18 | CRSCDE not blank and <> SFCRSE | row skipped | RPG 268-271 |
| D19 | CLS# <> 0 and CLS# > SFCCL# | row skipped (start-from filter) | RPG 273-277 |
| D20 | SFCTTY = '1' | name from STCMST (first name + 2 initials); else name from ECMMBR (EMBNAM) | RPG 300-310 |
| D21 | SCRCTR >= SCRNSZ (13) | stop loading at the last displayed row (TAG ENDSCR: SFSTRT/SAVRRN = RRN) | RPG 328, 338-340 |
| D22 | EOF on SFRCLS (indicator 55 on) | load loop ends; Roll-Up key is removed (N55 ROLLUP(03)) | RPG 235-239, 334; DSPF 54 |

Indicator map: 01 = F1 return; 02 = CHANGE; 03 = ROLLUP (only when N55); 09 = F9;
14 = protect/grey `SEL` (never reached, see 23.4); 21 = mark error (RI+PC on
SEL); 22 = franchise error; 23 = **ClassNumber field** error position (also used
by the franchise+store check -- see 23.3); 24 = course unit code error; 50 =
SFLCLR; 51 = subfile has rows (SFLDSP); 55 = no more rows in SFRCLS; 91 = CHAIN
STCMST; 93 = READE SFRDTLL1; 94 = CHAIN SGMCCUL1; 95 = CHAIN SFCMST; 96 = CHAIN
SFCSTR (found); 97 = CHAIN SFRUAL / CHAIN ECMMBR; 98 = CHAIN SCRN2; 99 = READC
SCRN2 and the two start-up chains. Indicators 21-26 are cleared every panel pass
by `MOVEA '000000' *IN,21` (line 93).

## 7. State Transitions

No persistent state is created or modified. The lifecycle of one session is:
AUTHORIZED (SGM580) -> LOADED (first page) -> DISPLAY/INPUT loop with the
transitions VALIDATION_FAILED (message, redisplay), RELOAD (search changed),
PAGE_APPENDED (Roll-Up, until SFRCLS is exhausted -> Roll-Up withdrawn),
MARK_REJECTED (ERR,1, nothing written) and DISPATCHED (n calls to SFC741) ->
EXIT (F1, LR on). The only intra-session state is the subfile position set
(`RRN`, `SAVRRN`, `SFSTRT`, `SCRCTR`, indicators 50/51/55) and `CURYM`, which is
computed once and never changes again. The licensee class itself and its monthly
count records change only inside SFC741/SFC738: "Unable to determine from
source code."

## 8. Business Rules

# Licensee Monthly Data Entry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S673 | Primary Program: SFC742 | Controller: SFC742CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Licensee
Monthly Data Entry** module (menu S673). The screen is a searchable, paged list
of licensee classes. The operator narrows the list (franchise, class number,
course unit code), marks the classes that taught a class in the current month
with `X`, and presses Enter; the program then asks a partner program to add the
monthly class-count record for every marked class. Function key F9 (screen
legend "Cmd 09 = AddNewClass") adds a single class by number.

The screen file title is "Licensee Classes Search" (SFC742FM.DSPF line 71) and
the message-line legend reads "X = AddMonthlyClassCount" and "Cmd 09 =
AddNewClass" (lines 126, 129).

**This program writes no business file itself.** Every update is delegated:
`SFC741` is called once per `X`-marked row and `SFC738` is called for F9.
Neither program is in the staged source set, so what they write is "Unable to
determine from source code." (see section 11).

The content is derived strictly from the staged source:

- `SFC742CL.CLP` (controller, 33 lines)
- `SFC742.RPG` (interactive program, 361 lines; 121 lines are column-7 `*`
  comment lines, 0 are column-7 `-` lines -- every other line is active code)
- `SFC742FM.DSPF` (display file, 130 lines; three record formats: SCRN1 subfile
  control, SCRN2 subfile, SCRN3 message/legend line)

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

Licensee (franchise-run) classes are billed and paid through monthly franchise
reporting. Before the monthly franchise data can be processed, somebody must
record, class by class, how many classes actually ran in the month. This module
is that recording screen:

- It lists the licensee classes the operator is entitled to see, one page of 13
  rows at a time, showing class number, franchise id, school number, course unit
  code, day code, class start/end date, start time, teacher name, class status
  and -- the one number the operator cares about -- **ClsCurr**, how many
  monthly count records already exist for that class in the current month.
- The operator types `X` against the classes that ran and presses Enter. Each
  marked row is handed to `SFC741`, which performs the actual monthly
  class-count add (its own source is not staged).
- F9 hands a typed class number to `SFC738` ("AddNewClass"), which likewise is
  not staged.
- There is **no month field on the screen**: the month is always the system
  current month, taken from the system date at program start.
- There is **no change and no delete path** in this module: nothing in the
  program updates or removes a business record.

The same program object also serves menu S685 (Satellite Monthly Data Entry)
through the sibling controller `SFC742C2`. The two controllers are identical
apart from one constant: SFC742CL passes store/school **100** (Licensee),
SFC742C2 passes **1** (Satellite) -- exactly as the program's own change note
"111215 TAYLH Pass in sch Licensee=100 Satellite=1" describes.

## 2. How to Access This Module

Reached from the licensee/franchise menu as option **S673** (the menu number
comes from the module reference, not from the source: "Unable to determine from
source code."). The menu calls the controller `SFC742CL`, which:

1. reads the signed-on user profile (`RTVUSRPRF`, line 22);
2. calls the standard school-user authorization program **SGM580** with user
   group `'SCH'`, minimum access level **1** and **PRGNM = 'SFC742'** -- the
   same name as the program it is about to call, so there is **no cross-naming
   quirk** in this controller (lines 23-24; the program name constant is set at
   line 15);
3. stops immediately if SGM580 does not return cancel code `'OK'` (line 25);
4. calls `SFC742` with three parameters: the internal (JDA) user number returned
   by SGM580, franchise id 0 and store/school 100 (line 31).

**No batch job is submitted.** The controller contains no `SBMJOB`, no `MENU16`,
no `MSGJOBQ` and no work-member handling: the whole module runs interactively in
the caller's job, and all database work happens inside the same job.

The controller also declares five variables it never uses (`&ITMYM`, `&INCNTR`,
`&NAME`, `&CMD`, and `&USRLVL` which is only an SGM580 output) -- dead
declarations, no behaviour.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a franchise administrator, I want to see only the licensee
  classes I am entitled to and that are still active, so that my list is short
  and trustworthy.
- **US-02** As a franchise administrator, I want to narrow the list by
  franchise, by class number (from a given number onwards) or by course unit
  code.
- **US-03** As a franchise administrator, I want to see how many monthly count
  records a class already has for this month before I add one.
- **US-04** As a franchise administrator, I want to mark several classes with X
  and record them all with one Enter.
- **US-05** As a franchise administrator, I want to add one class directly by
  class number with F9.
- **US-06** As a franchise administrator, I want the screen to refuse a
  half-typed selection (unknown franchise, unknown course unit code, a mark
  that is not X) and to change nothing when it does.
- **US-07** As a supervisor, I need the module to be closed to users whose
  access level is below the minimum, and to classes of franchises they are not
  registered for.

## 4. Business Rules

### BR-01 -- Only authorised school users reach the screen
`SFC742CL` calls `SGM580` (user group `'SCH'`, `MINLVL = 1`, `PRGNM = 'SFC742'`).
SGM580 resolves the AS/400 profile in the user master MENUPRF, requires a
school-user record (SCHUSR), requires a set access level (SCHUAL) and compares
it with the program access level for `SFC742` (SCHPAL) or with the minimum
level. Anything other than cancel code `'OK'` and the panel is never called
(SFC742CL.CLP lines 22-25; SGM580.rpg lines 32-141).

### BR-02 -- The hand-over to the panel is exactly three numbers
`CALL PGM(SFC742) PARM(&INNBR &FID &STR)` (line 31): the internal user number
produced by SGM580 (`INNUMB`, 5 digits), the franchise id (`FID`, 3 digits,
0 = "all franchises") and the store/school code (`SCHSTR`, 3 digits, **100 =
Licensee**; the S685 controller passes 1 = Satellite). These three values, not
screen fields, decide the scope of the list (SFC742.RPG *ENTRY PLIST lines
40-43; change note line 19).

### BR-03 -- The module is a marking screen, not a keyed-entry form
`SFC742` opens every business file **input only** (F-specs lines 24-32 are all
`IF` = input, full procedural). It never issues WRITE/UPDATE/DELETE against a
business file. The only records it touches are subfile display records. All
business updates are performed by the called programs SFC741 and SFC738
(BR-19, BR-21).

### BR-04 -- A class is listed only if the user is registered for its franchise
For every candidate class row the program chains the user-authority file
`SFRUAL` with the key list `KUAL1` = (internal user number, class's franchise
id `SFCLID`); a miss skips the row silently -- no message, the row simply never
appears (SFC742.RPG lines 226-228, 245-248). The same (user, franchise) pattern
is used by the sibling programs SFC781/SFC712/SFC703, which confirms the key
meaning.

### BR-05 -- Only active classes are listed
Rows whose class status `SFCSTS` is not `'A'` are skipped (lines 249-251,
change marker 23015; prologue note "220115 TAYLH Skip class Sts<>'A'"). The
equivalent test is commented out earlier in the same routine (lines 241-243).
Because of the order of the two tests, the later "grey out and protect the X
box of a non-active class" logic (indicator 14, lines 253-256 with DSPF lines
20-22) is **unreachable dead code**: a non-active row never reaches it.

### BR-06 -- Only classes of the caller's store are listed
When `SCHSTR` is not zero the row must have school `SFCLOC` equal to it,
otherwise it is skipped (lines 263-266). For S673 that constant is 100, so the
screen is a Licensee-only list; the school number is shown in red in the list
(DSPF line 30).

### BR-07 -- An entered franchise must exist in the franchise master
If `FID` is not zero, it is chained in `SFCMST`; not found gives
"Franchise ID not exits, please check !" (ERR,5) and the franchise field is
highlighted (indicator 22) (lines 111-121). On a hit the franchise description
`SFFRDS` is placed next to the field (FNAME, DSPF line 98). Row filtering by
franchise follows at lines 258-261 (`FID` must equal `SFCLID`).

### BR-08 -- Franchise id may be left blank
`FID = 0` skips both the master check and the row filter, i.e. "all franchises
in store 100 that this user is entitled to". The message "Franchise ID must not
be blank !" (ERR,2) exists in the message list but is never raised (dead
message).

### BR-09 -- The franchise/school combination is checked only for a full pair
The franchise-school file `SFCSTR` is chained with the key list `KEYS1`
= (franchise id, store) **only when both are non-zero** (lines 126-128). A miss
gives "School/School not exist, please check !" (ERR,4). On a hit the school
description `SFLOCD` is moved into `SCHNAM`, which is **never displayed** -- no
screen field of that name exists (dead computation, see section 23 of the
functional specification).

### BR-10 -- A course unit code must exist -- and it is matched by short name
When the search field `CRSCDE` is not blank it is chained in `SGMCCUL1`; not
found gives "Course Unit Code is not exist, please check !" (ERR,6) with the
field highlighted (indicator 24) (lines 136-143). `SGMCCUL1` is the logical over
the Course Unit Master `SGMCCU` **keyed on `SGUSNM`, the 8-character short
name** (staged SGMCCUL1.LF: `K SGUSNM`), so the "CrseUnitCode:" field takes the
course unit *short name*, not the 6-digit course unit number. Matching for row
selection is exact: a row is kept only when `SFCRSE` equals `CRSCDE`
(lines 268-271).

### BR-11 -- The "Course Unit No" box on the screen is never filled
`CRSU#` (6Y 0, red, DSPF lines 108-109) is a display-only field that no line of
the program writes; it stays blank on every display, including after a
successful course unit lookup (BR-10) whose loaded record is not used for
anything except the existence test.

### BR-12 -- Class number search means "start from this number"
With a class number entered, the file `SFRCLS` is positioned with
`CLS# SETLL SFRCLS`, otherwise it starts at `*LOVAL` (lines 213-217); rows
whose class number is **lower** than the entered number are then skipped
(`CLS# ANDGT SFCCL#`, lines 273-277, change 180315 "If by Class#, Skip if
Class# < Input Class#"). The screen labels the field "ClassNumber:" with the
green prompt "Start From:" (DSPF lines 104-116).

### BR-13 -- Exactly one page of 13 rows is loaded per pass
`SCRNSZ` is 13 (line 84) and the load stops when 13 rows have been written
(`SCRCTR CABGE SCRNSZ`, line 328); a page-full exit stops reading the file at
the last displayed row so nothing is lost. The Roll-Up key (available only while
the file still has rows: `N55 ROLLUP(03)`, DSPF line 54) calls the load routine
again, which continues from the saved file position and appends the next 13
rows (lines 155-158, 230, 338-340). `SFLSIZ` is 14 / `SFLPAG` 13 (DSPF
lines 51-52).

### BR-14 -- Changing a search field reloads the whole list
The control format carries `CHANGE(02)` (DSPF line 55); when indicator 02 is
on the program clears the subfile and re-runs the load from the first matching
row, then redisplays (lines 149-152 via `NEWOPT`, lines 205-220). Because the
load clears the subfile, any `X` marks the operator had typed but not yet
submitted are discarded on this path.

### BR-15 -- The month is never chosen by the user
At start-up the program obtains the system date with century (`DAT508` ->
`SCDATE`, displayed DD/MM/YYYY), converts DMY to YMD (`DAT507`) and keeps the
first six digits as `CURYM` = **YYYYMM of the current system month**
(lines 70-82). There is no month field on the screen and no parameter to
override it, so the module can only ever work on the current month.

### BR-16 -- ClsCurr is the number of monthly records already booked for the class this month
For every displayed row the program counts records of the monthly class-count
file `SFRDTLL1` with key list `KEYDTL` = (class number `SFCCL#`, `CURYM`) using
SETLL/READE and displays the count in green as `CURCNT` (lines 55-57, 314-321;
DSPF lines 39-42). It is a "what is already in" indicator, not a total.

### BR-17 -- Teacher name depends on the class teacher type
If the hidden class teacher-type field `SFCTTY` is `'1'`, the teacher number
`SFCTCH` is chained in the Teacher Master `STCMST` and the name is built as
first-name/surname plus the first letter of each of the two remaining name
parts (`STFNAM + STLNAM:1 + STONAM:1`) (lines 300-306). For any other type the
hidden field `SFCGME` is treated as a membership number in the Web Member file
`ECMMBR` and `EMBNAM` is displayed (lines 308-309). Both targets are truncated
to the 14-character display field `TNAME`. What `SFCTTY` values other than '1'
mean: "Unable to determine from source code."

### BR-18 -- A mark must be X or nothing -- and one bad mark stops everything
After Enter the program scans the **changed** subfile records
(`SETOF 99` / `READC`, lines 165-178). A changed record whose `SEL` field is
neither blank nor `'X'` produces "Please select by 'X' only !" (ERR,1), the
subfile scrolls to that row (`Z-ADD RRN SFSTRT`), the row is re-written with
the mark box highlighted (indicator 21), and control returns to the top of the
loop. **No class is processed at all** in that pass -- validation is
all-or-nothing (lines 168-175).

### BR-19 -- Enter then adds every marked class, one call each
Once all changed rows are clean, the program loops over the displayed rows
1..`SAVRRN`, chains each row (`XRRN CHAIN SCRN2`) and, for every row still
marked `X`, calls `SFC741` with (internal user number, class number), clears
the `X`, refreshes that row and continues (lines 180-194). Order is strictly
top-to-bottom of the displayed page. What `SFC741` writes is "Unable to
determine from source code."; the screen legend names it "AddMonthlyClassCount".

### BR-20 -- Clearing the X before Enter is the only undo
Nothing in this module deletes a monthly count. A mark that has not yet been
submitted can be removed by blanking the `X` (a changed row with a blank `SEL`
passes BR-18 and is not picked up by BR-19). After the call to SFC741 the mark
is gone and cannot be reversed here.

### BR-21 -- F9 (Cmd 09) adds a new class by number
`*INKI` triggers `CALL 'SFC738'` with (internal user number, the ClassNumber
screen field, passed by reference so SFC738 may change it), then the list is
rebuilt with `NEWOPT` (lines 104-109; DSPF line 56 CF09, legend "Cmd 09 =
AddNewClass"). SFC742 performs **no validation of the class number before this
call** -- with a blank field it calls SFC738 with 0. The behaviour of SFC738 is
"Unable to determine from source code."

### BR-22 -- There is no change path and no delete path
No function key, no column and no command on this screen updates or deletes an
existing class row or an existing monthly count record; the program's only
output operations are subfile WRITE/UPDAT. Where the correction of a wrongly
added monthly count happens: "Unable to determine from source code."

### BR-23 -- Screen captions come from the shared menu-control file
`MENUCTL` is opened, chained with key **1** and closed once at start-up; the
retrieved `CTLCTR` (top line, DSPF line 66) and `CTLSCR` (footer, DSPF line
122) caption texts are then re-used on every display (lines 64-66).

### BR-24 -- Function keys are exactly F1 (return) and F9 (add new class)
The display file enables `CF01` and `CF09` and codes `CHANGE(02)` and
`ROLLUP(03)`; the program tests *INKA (F1), *INKI (F9), indicator 02 and
indicator 03 only (DSPF lines 53-56; RPG lines 99, 104, 149, 155). The legacy
legend "Cmd 01 = Return" therefore means **F1**. Indicators 21-26 are cleared
on every pass by `MOVEA '000000' *IN,21` (line 93).

## 5. Process Flow

1. Menu S673 -> `SFC742CL` -> `SGM580` (SCH, MINLVL 1, PRGNM 'SFC742');
   not 'OK' -> exit.
2. `SFC742` start-up: franchise-school lookup for the caption (unused),
   MENUCTL captions, `DAT508`/`DAT507` system date -> current month `CURYM`,
   `SCRNSZ` = 13, first `NEWOPT` load, `SFSTRT` = 1.
3. Panel loop: write the message line (SCRN3), display the list (EXFMT SCRN1),
   clear error indicators 21-26 and the error text, remember the top row.
4. F1 -> end. F9 -> `SFC738` + reload. Validate franchise (SFCMST),
   franchise/school (SFCSTR, only when both are non-zero) and course unit code
   (SGMCCUL1). Search-field changed -> reload. Roll-Up -> next page.
5. With rows on screen: scan changed rows for an illegal mark (ERR,1 stops the
   pass), then for each displayed row marked `X` call `SFC741` and clear the X.
6. Loop back to 3 until F1.

```mermaid
flowchart TD
  A[Menu S673 calls SFC742CL] --> B[RTVUSRPRF and SGM580 with PRGNM SFC742 MINLVL 1]
  B --> C{Cancel code OK}
  C -->|no| Z[End - nothing runs]
  C -->|yes| D[CALL SFC742 with user no, franchise 0, store 100]
  D --> E[MENUCTL captions, DAT508 and DAT507 set current month, first load]
  E --> F[Display licensee class list]
  F --> G{Key or Enter}
  G -->|F1| Y[Return, LR on]
  G -->|F9 Cmd 09| H[CALL SFC738 with user no and class number]
  H --> R[Clear and reload list] --> F
  G -->|Enter| K{Franchise id valid}
  K -->|no| M1[Message ERR 5 and redisplay] --> F
  K -->|yes| L{Franchise and store pair known}
  L -->|no| M2[Message ERR 4 and redisplay] --> F
  L -->|yes or franchise blank| N{Course unit code known}
  N -->|no| M3[Message ERR 6 and redisplay] --> F
  N -->|yes or blank| O{Search field changed}
  O -->|yes| R
  O -->|no| P{Roll up pressed}
  P -->|yes| Q[Append next 13 rows] --> F
  P -->|no| S{Every changed mark is X or blank}
  S -->|no| M4[Message ERR 1, scroll to row, nothing added] --> F
  S -->|yes| T[For each row marked X call SFC741 and clear the mark]
  T --> F
```

## 6. Validation Rules

| # | Field / condition | Rule (source) | Message / indicator |
|---|---|---|---|
| V1 | Entry | SGM580 must return cancel code 'OK' | SGM580 messages; program not called |
| V2 | Franchise ID | when not 0, must exist in SFCMST | ERR,5 / indicator 22 |
| V3 | Franchise + school | when **both** non-zero, must exist in SFCSTR | ERR,4 / indicator 23 (highlights ClassNumber) |
| V4 | CrseUnitCode | when not blank, must exist in SGMCCUL1 (short name key) | ERR,6 / indicator 24 |
| V5 | Mark column | every changed row must be 'X' or blank | ERR,1 / indicator 21 on that row |
| V6 | Class number | rows below the entered number are skipped ("start from") | silent filter |
| V7 | Class status | only status 'A' rows are listed | silent filter |
| V8 | Franchise / school of a row | must equal the entered franchise and the constant store 100 | silent filter |
| V9 | Course unit of a row | must equal the entered code | silent filter |
| V10 | Row authority | (user number, row franchise) must exist in SFRUAL | silent filter |
| V11 | Class number for F9 | **not validated by this program** before SFC738 | none |

There is no mandatory-field rule anywhere on the panel: every filter may be
left empty, in which case the list is "all active licensee classes of store 100
that this user is entitled to".

## 7. Data Entities

| Business entity | Physical file | Key / access here | Role in this module |
|---|---|---|---|
| Licensee class | SFRCLS | input, sequential read from a SETLL position | the list of classes (status, dates, teacher refs, school, franchise, course unit) |
| Monthly class count | SFRDTLL1 (logical; physical presumed SFRDTL by the family naming convention -- neither DDS staged) | SETLL/READE on (class number, YYYYMM) | counts records already booked for the class this month (ClsCurr) |
| User franchise authority | SFRUAL | CHAIN on (user number, franchise id) | decides which class rows the user may see |
| Franchise / licensee | SFCMST | CHAIN on franchise id, field SFFRDS | validates the franchise field, shows its description |
| Franchise school | SFCSTR | CHAIN on (franchise id, store), field SFLOCD | validates the pair; description read into an unused field |
| Course unit | SGMCCUL1 over SGMCCU | CHAIN on the 8-char short name SGUSNM | validates the course unit code field |
| Teacher | STCMST | CHAIN on teacher number, names STFNAM/STLNAM/STONAM | teacher name when class teacher type = '1' |
| Web member | ECMMBR | CHAIN on membership number EMBNUM, name EMBNAM | teacher name for other class teacher types |
| Menu control | MENUCTL | CHAIN record 1 (OPEN/CHAIN/CLOSE) | header and footer caption text |
| User master | MENUPRF | used by SGM580, not by SFC742 | resolves the internal user number handed to SFC742 |
| Screen | SFC742FM (SCRN1/SCRN2/SCRN3) | EXFMT/WRITE/UPDAT/CHAIN/READC | the list panel (not a data entity) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SGM580 | Out (CALL, via CLP) | School-user authorization; returns the internal user number used as INNUMB |
| SFC741 | Out (CALL) | "AddMonthlyClassCount": called once per X-marked class with (user number, class number); **source not staged** |
| SFC738 | Out (CALL) | "AddNewClass": called on F9 with (user number, class number); **source not staged** |
| DAT508 | Out (CALL) | system date with century (DDMMYYYY) for the screen and for the current month |
| DAT507 | Out (CALL) | date format conversion (DMY<->YMD), used 4 times: system date once, class dates 3 times per row |

No printer file, no job submission, no data queue, no OVRDBF and no work member
are involved: the module has no batch side at all.

## 9. Security and Authorization

- **Entry gate**: SGM580 with user group `'SCH'`, `MINLVL = 1` and program name
  `'SFC742'`. The user must exist in MENUPRF, must be a school user (SCHUSR),
  must have an access level (SCHUAL) and must meet the program access level
  registered for 'SFC742' in SCHPAL (or MINLVL when no program row exists).
  Failure leaves cancel code 'NO' and the CLP exits without calling the panel.
- **PRGNM quirk: none.** `SFC742CL` passes `'SFC742'`, which is the program it
  actually calls. (For contrast, the sibling S685 controller SFC742C2 also
  passes `'SFC742'` although the *controller* is SFC742C2 -- a deliberate
  shared-authority pattern for the shared program object.)
- **Data gate**: per class row, via SFRUAL (user number, franchise id). A row
  whose franchise the user is not registered for is skipped silently, so the
  operator never learns that it exists (BR-04).
- The entered franchise value itself is **not** checked against SFRUAL (unlike
  SFC781, which chains SFRUAL for the franchise field). It is only checked
  against the franchise master; the row-level filter and the row-level authority
  check are what keep the user inside their scope.
- Directly calling `SFC742` without the controller (bypassing the menu) skips
  the SGM580 gate but leaves INNUMB = 0, which in turn makes the SFRUAL row
  check fail for every row -- the panel then lists nothing.

## 10. Error Messages

Messages are the in-program error array ERR (E-spec line 35; the six message
texts are the trailing source lines 356-361 with their error-indicator numbers
in columns 71-72). They are written to the 60-character red ERROR line of
SCRN3 (DSPF line 128).

| Ref | Text (verbatim) | Raised when |
|---|---|---|
| ERR,1 | Please select by 'X' only ! | a changed mark is neither blank nor 'X' (line 170) |
| ERR,2 | Franchise ID must not be blank ! | **never raised -- dead message** |
| ERR,3 | School/School must not be blank ! | **never raised -- dead message** |
| ERR,4 | School/School not exist, please check ! | franchise+store pair not in SFCSTR (line 131) |
| ERR,5 | Franchise ID not exits, please check ! | franchise not in SFCMST (line 117) -- the typo "not exits" is in the source |
| ERR,6 | Course Unit Code is not exist, please check ! | code not in SGMCCUL1 (line 139) |

SGM580 (which runs before the panel) can display its own messages from its own
screen file: "School User not exist !", "Access Level is lower than Min Access
Level !", "User Access Level not being set !", "Program Access Level is needed
!".

## 11. Known Gaps and Business Risks

1. **The two programs that do the actual work are not staged.** SFC741 (add
   monthly class count) and SFC738 (add new class) are called by this module and
   are nowhere in the staged sources: what they validate and write is "Unable to
   determine from source code." This module cannot be re-built or re-tested
   without them.
2. **No business file definition is staged** for SFRCLS, SFRDTL/SFRDTLL1,
   SFRUAL, SFCMST or SFCSTR. Every field statement in this document is based on
   the field names used by this program (and, where noted, corroborated by
   sibling programs), not on the DDS.
3. **Month is fixed to "today's month" (BR-15).** A back-dated or early entry
   for next month cannot be made from this screen; the only remedy is to run it
   on the right day or to change the job date.
4. **Displayed counts go stale after an add (BR-19).** After SFC741 runs, the
   row is re-written with the count that was read *before* the call; only a
   reload (change a search field) recomputes ClsCurr. Double-marking the same
   class in one pass is not possible, but marking it again after a stale display
   is.
5. **No confirmation, no summary and no error handling around the adds.** If
   SFC741 escapes on row 3 of 10, rows 1-2 are already done, rows 3-10 are not,
   the marks are lost and the operator sees an escape message. The CLP has no
   monitor either.
6. **Indicator mismatch (BR-09)**: the school error ERR,4 highlights the
   *ClassNumber* field (indicator 23 in the DSPF belongs to CLS#), while ERR,6
   correctly highlights the course unit field. A user is pointed at the wrong
   field.
7. **Two dead messages** (ERR,2, ERR,3) and a dead subroutine (`GETFRC`, lines
   346-351, never called -- its body duplicates the start-up school lookup), a
   dead key list (`KEYCLS`, lines 51-53, used only by a commented-out READE), a
   dead field (`SCHNAM`, never displayed), an unused `TIME` result (`TTIME`, the
   screen uses the DDS TIME reserved word) and an unreachable status-guard block
   (indicator 14). All are documented in section 23 of the functional
   specification.
8. **Screen field "Course Unit No" (CRSU#) is never written** (BR-11), and the
   "CrseUnitCode:" field is really a short-name lookup (BR-10) -- both are
   usability traps for the operator.
9. **Second and later pages write subfile record numbers beyond SFLSIZ(0014)**
   (13 rows per page, RRN set explicitly before each WRITE). The OPM runtime
   behaviour of those writes -- overwrite of the oldest records or rejection
   (indicator 54 is not coded) -- cannot be established from the staged sources.
   The sibling enquiry program SFC746 uses the same pattern with 14 rows per
   page. "Unable to determine from source code."
10. **Menu number is not provable** from the module itself, and the meaning of
    class teacher types other than '1' (BR-17) is not either.

## 12. Considerations for Modernisation

- Keep the three-value contract (user number, franchise, store) as an explicit
  "scope" parameter object; the Licensee/Satellite split (100 / 1) should become
  a named enum rather than a magic number in a CL.
- Make the month an explicit, validated parameter (default current month) instead
  of a hidden system-date derivation -- that alone removes the biggest operational
  constraint (risk 3).
- Fold SFC741/SFC738 into one documented "record monthly class count" service
  with a per-row result so that a partial run can be reported and retried
  (risks 1, 5).
- Return the refreshed count with the add so the list never shows stale numbers
  (risk 4), and confirm the batch of marks with a count summary before writing.
- Repair the indicator mismatch (risk 6), delete the dead messages, the dead
  subroutine, the unused key list and the never-written Course Unit No field.
- Enforce the mark domain on the field itself (valid value list 'X'/blank) rather
  than by a post-hoc error scan.
- Row-level entitlement (SFRUAL) should become a query predicate on the list,
  not a silent per-row skip, so that "no rows" and "not entitled" can be told
  apart.

## 13. Modification History

| Date | Change |
|---|---|
| 18/07/2011 | Program created (Tee Chong Hong): "View from Class Detail and Create Monthly Franchise data". |
| 31/12/2013 | Tee Chong Hong: added SEARCH by Class# (the ClassNumber field path). |
| 22/01/2015 (source note 220115) | TAYLH: skip class status not 'A'. |
| 18/03/2015 (source note 180315) | If searching by class number, skip classes below the entered number; page loop re-worked with an explicit row counter. |
| 17/04/2015 (source note 170415) | TAYLH: check user authority to access class (the SFRUAL chain, key list KUAL1). |
| 11/12/2015 (source note 111215) | TAYLH: pass in school -- Licensee = 100, Satellite = 1 (the SCHSTR parameter and the two controllers). |
| 19/05/2016 (source note 190516) | TAYLH: add fields in SFRCLS. |
| 2026-12-20 | This reverse-engineered Business Rules Wiki generated from the staged sources (SFC742CL.CLP 33 lines, SFC742.RPG 361 lines, SFC742FM.DSPF 130 lines); ASCII only, no rendered images. |

## 9. User Stories

# Licensee Monthly Data Entry

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Licensee
Monthly Data Entry module (SFC742CL/SFC742) from the point of view of the people
who use it. Stories are written in plain business language and grouped by theme
so that business stakeholders, product owners and testers can review them
without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so
that [I get a business outcome]. Acceptance criteria describe what must be true
for the story to be considered complete.

Two boundaries matter when reading the criteria:

1. The module itself only **lists, validates and dispatches**. The actual
   monthly class-count add is done by SFC741 and the new-class add by SFC738;
   neither source is staged, so criteria about what those programs write stop at
   the call ("Unable to determine from source code.").
2. There is no change and no delete path in this module, so no story promises a
   correction.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee Monthly Data Entry (S673) |
| Primary Program | SFC742 (search / marking panel, 361 source lines) |
| Controller | SFC742CL (33 source lines) |
| Display File | SFC742FM (SCRN1 control, SCRN2 subfile, SCRN3 message line) |
| Called writers | SFC741 (add monthly class count) and SFC738 (add new class) -- sources not staged |
| Batch job | none -- everything runs in the interactive job |
| Menu | Licensee/franchise menu option S673 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- licensee (franchise) monthly class reporting |
| Primary Users | Franchise / licensee administration staff with school-user access level 1 or higher |
| Twin module | S685 Satellite Monthly Data Entry (SFC742C2 -- same program, store 1 instead of 100) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC742CL.CLP, SFC742.RPG, SFC742FM.DSPF (staged); SGM580.RPG, DAT507.RPG, DAT508.RPG, MENUCTL.PF, SGMCCUL1.LF, SGMCCU.PF, STCMST.PF, ECMMBR.PF (staged references) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Finding the right classes | US-01, US-02 | A short, trustworthy, paged list |
| E2 -- Recording this month's classes | US-03, US-04, US-05 | See the count, mark it, add it |
| E3 -- Trust and safety | US-06, US-07 | Clean rejection, authority boundaries |

---

## Epic E1 -- Finding the right classes

### US-01 -- See only the classes I am responsible for and that are still running

**As a** franchise administration user,
**I want to** the list to contain only licensee classes I am registered for and
that are still active,
**so that** I am not asked to record counts for classes that are not mine or
that have stopped.

**Acceptance criteria**

1. The panel is reached only after the standard school-user check passes:
   user group SCH, minimum access level 1, program name SFC742 (BR-01). Any
   other result and the screen never appears.
2. A class row appears only when my user number and that class's franchise id
   exist in the user-franchise authority file; otherwise the row is silently
   omitted (BR-04).
3. A class row appears only when its status is 'A' (active). Closed, suspended
   and draft classes never appear (BR-05).
4. Only classes of the store the module was started for appear -- store 100
   (Licensee) for this menu; the twin satellite menu shows only store 1
   (BR-06).
5. There is no "no rows" message: when nothing matches, the list is simply
   empty (acknowledged gap).

### US-02 -- Narrow the list to what I am looking for

**As a** franchise administration user,
**I want to** filter the list by franchise id, by "class number starting from"
and by course unit code,
**so that** a franchise with hundreds of classes can be worked a handful of rows
at a time.

**Acceptance criteria**

1. Every filter is optional; with all three empty the list is "all active
   licensee classes of store 100 that I am entitled to" (BR-08).
2. An entered franchise id must exist in the franchise master; otherwise
   "Franchise ID not exits, please check !" appears and nothing is reloaded
   (BR-07). When it exists, its description is shown beside the field.
3. An entered course unit code must exist; otherwise "Course Unit Code is not
   exist, please check !" appears and the field is highlighted (BR-10).
   Accepted codes are the course unit short names, not the 6-digit numbers.
4. A class number entered in "ClassNumber / Start From:" starts the list at that
   number and skips lower numbers; it is a starting point, not an exact-match
   filter (BR-12).
5. Any change to a search field (Enter with a change) clears the list and
   reloads from the first matching row (BR-14).
6. Up to 13 rows are shown at a time; the Roll-Up key brings the next 13 rows
   while more matching rows remain, and disappears when there are none
   (BR-13).
7. (Known gap, acknowledged) Marks I had typed but not submitted are lost when
   the list reloads.
8. (Known gap, acknowledged) The "Course Unit No" box is never filled in, so it
   is always blank (BR-11).

---

## Epic E2 -- Recording this month's classes

### US-03 -- See what is already recorded for the month before I add anything

**As a** franchise administration user,
**I want to** see, on every row, how many monthly class-count records that class
already has for the current month,
**so that** I do not record the same class twice or miss one that has not been
recorded.

**Acceptance criteria**

1. The ClsCurr column shows the number of monthly class-count records for that
   class number in the current month, counted from the monthly class-count file
   at the moment the row is loaded (BR-16).
2. The month is the system's current month (YYYYMM) worked out once at start-up;
   the screen shows the system date and offers no month field (BR-15).
3. Zero means "nothing recorded for this class this month yet" and is displayed
   as 0.
4. (Known gap, acknowledged) After I record a class, the row keeps showing the
   count from before the add until the list is reloaded (risk 4 of the wiki).
5. (Known gap, acknowledged) I cannot look at, or record for, any month other
   than the current one.

### US-04 -- Record many classes with one Enter

**As a** franchise administration user,
**I want to** type X against every class that held classes this month and press
Enter once,
**so that** a month of licensee reporting takes one pass instead of one screen
per class.

**Acceptance criteria**

1. The screen legend states the contract: "X = AddMonthlyClassCount".
2. For every row still marked X, the module hands (my user number, the class
   number) to the monthly class-count add program, in the order the rows are
   displayed, top to bottom (BR-19).
3. After the hand-over the X is cleared from that row and the row is refreshed,
   so the same row cannot be recorded twice by accident in the same pass.
4. A row whose mark box was changed to blank is not recorded.
5. What the add program actually writes, and what it validates, is outside this
   module: "Unable to determine from source code."
6. (Known gap, acknowledged) There is no confirmation prompt and no "n records
   added" summary.
7. (Known gap, acknowledged) If the add program fails part-way through the
   batch, the rows already processed stay done and the rest are not attempted.

### US-05 -- Add one class directly by class number

**As a** franchise administration user,
**I want to** put a class number in the ClassNumber field and press F9 (screen
legend "Cmd 09 = AddNewClass"),
**so that** a class that is not on the current page -- or not on the list at all
-- can be recorded without scrolling to it.

**Acceptance criteria**

1. F9 is the only key that reaches the add-new-class program; the program passes
   my user number and the class number field as it stands (BR-21).
2. The list is rebuilt immediately afterwards, so if the class became visible it
   appears in the list.
3. (Known gap, acknowledged) This module does not check that the class number
   exists, is active or is mine before calling the program -- with an empty
   field it calls with 0; the validation duty belongs entirely to the add
   program (source not staged).

---

## Epic E3 -- Trust and safety

### US-06 -- Have a half-typed selection refused without anything being recorded

**As a** franchise administration user,
**I want to** the screen refuse an incomplete or wrong selection,
**so that** a slip of the keyboard never records a monthly count I did not ask
for.

**Acceptance criteria**

1. A mark box containing anything other than X or blank is rejected with
   "Please select by 'X' only !", the list scrolls to that row and the mark box
   is highlighted (BR-18).
2. That Enter records **nothing at all** -- even valid X marks on other rows are
   not processed until the bad mark is corrected (all-or-nothing).
3. An unknown franchise or unknown course unit code stops the pass with its own
   message and no adds happen (BR-07, BR-10).
4. Nothing on this screen deletes or changes an existing monthly count; the only
   undo is to clear the X before pressing Enter (BR-20, BR-22).
5. (Known gap, acknowledged) The "School/School not exist" message highlights
   the ClassNumber field instead of a school field, because the franchise/school
   check reuses the ClassNumber error indicator (risk 6 of the wiki).

### US-07 -- Stay inside my authority

**As a** supervisor,
**I need to** the module to be closed to users below the minimum access level
and to classes of franchises they are not registered for,
**so that** licensee reporting cannot be done by, or seen by, the wrong people.

**Acceptance criteria**

1. Entry requires the school-user check to pass: user exists, is a school user,
   has an access level, and meets the level required for program SFC742 (or
   level 1 if none is set) (BR-01).
2. The controller passes PRGNM = 'SFC742' -- the same program it then calls;
   there is no cross-naming quirk here. The satellite controller also uses
   'SFC742', so one authority row covers both menus (BR-01, section 9 of the
   wiki).
3. Data scope is enforced row by row from the user-franchise authority file
   (BR-04); a franchise I am not registered for never appears, and the module
   gives me no way to enumerate it.
4. (Known gap, acknowledged) The franchise I type in the search field is not
   itself checked against my authority -- only against the franchise master;
   row filtering and the row-level authority check are what keep me in scope.
5. (Known gap, acknowledged) Calling the program directly, bypassing the menu,
   skips the entry check; the internal user number is then 0, so the row-level
   authority check fails and the list comes up empty rather than leaking data.

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-04, BR-05, BR-06 | SFC742.RPG lines 226-228, 245-251, 263-266 |
| US-02 | BR-07, BR-08, BR-10, BR-12, BR-13, BR-14 | SFC742.RPG lines 111-143, 149-158, 213-217, 258-277, 328; SFC742FM.DSPF lines 51-55, 94-116 |
| US-03 | BR-15, BR-16 | SFC742.RPG lines 55-57, 70-84, 314-321 |
| US-04 | BR-18, BR-19, BR-03 | SFC742.RPG lines 165-194; SFC742FM.DSPF line 129 |
| US-05 | BR-21 | SFC742.RPG lines 104-109; SFC742FM.DSPF line 56, line 126 |
| US-06 | BR-07, BR-09, BR-10, BR-18, BR-20, BR-22 | SFC742.RPG lines 111-143, 165-194; ERR lines 356-361 |
| US-07 | BR-01, BR-02, BR-04 | SFC742CL.CLP lines 22-31; SGM580.rpg lines 32-141; SFC742.RPG lines 226-228, 245-248 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC742CL_Licensee_Monthly_Data_Entry*

## 9A. Embedded ERD (Business View)

# Licensee Monthly Data Entry

## Entity Relationship Diagram (Business View)

> **Module:** Licensee Monthly Data Entry (SFC742CL / SFC742)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SFC742CL_Licensee_Monthly_Data_Entry)
> **Physical Files:** SFRCLS, SFRDTL (via SFRDTLL1), SFRUAL, SFCMST, SFCSTR, SGMCCU (via SGMCCUL1), STCMST, ECMMBR, MENUCTL; SFC742FM is a display file (not an entity)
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
| USER | MENUPRF (read by SGM580, not by SFC742) | AS/400 profile | Supplies the internal user number passed in as INNUMB |
| USER_FRANCHISE_AUTHORITY | SFRUAL | Internal user no + franchise id | Row gate: a class row is listed only when its franchise is authorised for this user |
| FRANCHISE | SFCMST | Franchise id | Validates the Franchise ID field; supplies its description |
| FRANCHISE_SCHOOL | SFCSTR | Franchise id + store no | Validates the (franchise, store) pair; description read into an unused field |
| LICENSEE_CLASS | SFRCLS | Class number | The list itself -- franchise, store, course unit, day, schedule dates, start time, teacher reference, status |
| MONTHLY_CLASS_COUNT | SFRDTLL1 (logical; physical presumed SFRDTL by the family naming convention -- neither DDS is staged) | Class no + month YYYYMM | Counted per row to fill the ClsCurr column; the record this module asks SFC741 to create |
| COURSE_UNIT | SGMCCU (logical SGMCCUL1) | 8-character short name | Validates the CrseUnitCode search field |
| TEACHER | STCMST | Teacher no | Teacher name when the class teacher type is '1' |
| WEB_MEMBER | ECMMBR | Membership no | Name shown as teacher for every other class teacher type |
| MENU_CONTROL | MENUCTL (record 1) | Control record no | Screen header/footer caption text |
| CLASS_COUNT_ADD_REQUEST | (no physical file -- parameter pair handed to SFC741) | n/a | One request per X-marked row: internal user no + class no |
| NEW_CLASS_ADD_REQUEST | (no physical file -- parameter pair handed to SFC738) | n/a | One request per F9 press: internal user no + class no from the screen |

Note: this module **writes no business file at all**. Every file it opens is
input-only. The two write paths are the calls to SFC741 and SFC738, whose
sources are not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ USER_FRANCHISE_AUTHORITY : "authorised franchise rows"
    FRANCHISE ||--o{ USER_FRANCHISE_AUTHORITY : "franchises a user may work with"
    USER ||--o{ CLASS_COUNT_ADD_REQUEST : "records counts for classes"
    USER ||--o{ NEW_CLASS_ADD_REQUEST : "adds a class by number on F9"
    FRANCHISE ||--o{ LICENSEE_CLASS : "classes belong to a franchise"
    FRANCHISE_SCHOOL ||--o{ LICENSEE_CLASS : "class runs at a franchise school"
    COURSE_UNIT ||--o{ LICENSEE_CLASS : "class teaches one course unit"
    TEACHER ||--o{ LICENSEE_CLASS : "teacher when class teacher type is 1"
    WEB_MEMBER ||--o{ LICENSEE_CLASS : "name when class teacher type is other"
    LICENSEE_CLASS ||--o{ MONTHLY_CLASS_COUNT : "one count record per class and month"
    LICENSEE_CLASS ||--o| CLASS_COUNT_ADD_REQUEST : "class marked X is handed to SFC741"
    LICENSEE_CLASS ||--o| NEW_CLASS_ADD_REQUEST : "typed class number handed to SFC738"
    MENU_CONTROL ||--o| CLASS_COUNT_ADD_REQUEST : "caption lines shown on the list panel"

    USER {
        string PROFILE "signed-on user profile"
        numeric INNUMB "internal user number passed to SFC742"
    }

    USER_FRANCHISE_AUTHORITY {
        numeric INNUMB "internal user number"
        numeric SFCLID "franchise id"
    }

    FRANCHISE {
        numeric FID "franchise id"
        string SFFRDS "franchise description"
    }

    FRANCHISE_SCHOOL {
        numeric FID "franchise id"
        numeric STRNUM "store or school number"
        string SFLOCD "school description"
    }

    LICENSEE_CLASS {
        numeric CLASSNO "class number"
        numeric SFCLID "franchise id"
        numeric SFCLOC "store or school number"
        string SFCRSE "course unit short name"
        string SFCDAY "day code"
        numeric SFCCSD "class start date"
        numeric SFCCED "class end date"
        numeric SFCSTI "class start time"
        string SFCSTS "class status"
        string SFCTTY "class teacher type"
        numeric SFCTCH "teacher number"
        numeric SFCGME "member number for non-teacher type"
    }

    MONTHLY_CLASS_COUNT {
        numeric CLASSNO "class number"
        numeric CURYM "month YYYYMM"
    }

    COURSE_UNIT {
        string SGUSNM "course unit short name, 8 characters"
        numeric SGUNUM "course unit number"
    }

    TEACHER {
        numeric TCHNO "teacher number"
        string STFNAM "first name"
        string STLNAM "second name part"
        string STONAM "third name part"
    }

    WEB_MEMBER {
        numeric EMBNUM "membership number"
        string EMBNAM "name"
    }

    MENU_CONTROL {
        string CTLCTR "header caption"
        string CTLSCR "footer caption"
    }

    CLASS_COUNT_ADD_REQUEST {
        numeric INNUMB "internal user number"
        numeric CLASSNO "class number of the marked row"
    }

    NEW_CLASS_ADD_REQUEST {
        numeric INNUMB "internal user number"
        numeric CLSNO "class number typed on the screen"
    }
```

## 3. Entity Definitions

### 3.1 USER (MENUPRF, via SGM580)

The signed-on profile is resolved by the authorization program SGM580 before
this panel is called; the internal user number it returns becomes the first
parameter of SFC742 (INNUMB, 5 digits). SFC742 never reads MENUPRF itself.

### 3.2 USER_FRANCHISE_AUTHORITY (SFRUAL)

Read with the key list KUAL1 = (INNUMB, class's franchise id SFCLID) for every
candidate class row (SFC742.RPG lines 226-228, 245-248). A miss is not an error:
the row is skipped silently, so a user cannot discover franchises they are not
registered for. The (user, franchise) key shape is corroborated by the sibling
programs SFC712, SFC781 and SFC703, which use the same two-field key lists
against SFRUAL.

### 3.3 FRANCHISE (SFCMST)

Chained on the Franchise ID screen field when it is not zero (lines 111-121);
miss gives "Franchise ID not exits, please check !". On a hit SFFRDS is displayed
beside the field. Rows are later filtered by the same value (lines 258-261).

### 3.4 FRANCHISE_SCHOOL (SFCSTR)

Chained with KEYS1 = (franchise id, store) **only when both are non-zero**
(lines 126-133). For menu S673 the store is the constant 100 passed by the
controller; for the twin satellite menu it is 1. The retrieved description
SFLOCD is moved into SCHNAM, which no screen field displays (dead computation),
and the same lookup is repeated in a never-called subroutine GETFRC.

### 3.5 LICENSEE_CLASS (SFRCLS)

The core entity and the source of the list. The program reads it sequentially
from a SETLL position (class number entered -> SETLL at that number; otherwise
*LOVAL) and applies five row filters: user authority, status 'A', franchise,
store, course unit code, and "class number not below the entered number". Its
fields are transmitted to the subfile through display-file fields that reuse the
identical names (see section 5, note 2).

### 3.6 MONTHLY_CLASS_COUNT (SFRDTLL1; presumed physical SFRDTL)

The record this module exists to have created. Its DDS is not staged: the file
this program opens is the logical `SFRDTLL1` (F-spec line 30), and the physical
behind it is assumed to be `SFRDTL` only because that is the naming convention
used by the family (compare SGMCCUL1 over SGMCCU). "Unable to determine from
source code." for the real record layout. It is **read, never written,
here**: a SETLL/READE loop over the logical SFRDTLL1 keyed (class number,
YYYYMM of the current system month) counts how many records the class already
has this month and the count is displayed as ClsCurr (lines 314-321). The create
path is SFC741 ("AddMonthlyClassCount" per the screen legend), not staged.

### 3.7 COURSE_UNIT (SGMCCU via SGMCCUL1)

SGMCCUL1 is the logical over the Course Unit Master keyed on **SGUSNM, the
8-character short name** (staged SGMCCUL1.LF: `K SGUSNM`). The CrseUnitCode
search field is chained there, so the operator enters a short name rather than
the 6-digit course unit number; class rows are then matched on their SFCRSE
value.

### 3.8 TEACHER (STCMST) and WEB_MEMBER (ECMMBR)

Class teacher type SFCTTY selects which entity supplies the displayed name.
Type '1' chains STCMST on SFCTCH and builds "first name + initial + initial"
(lines 300-306). Any other type chains ECMMBR on SFCGME and takes EMBNAM
(lines 307-310). Meaning of type values other than '1': "Unable to determine
from source code."

### 3.9 MENU_CONTROL (MENUCTL)

Opened, chained at record 1 and closed once at start-up; CTLCTR (header, DSPF
line 66) and CTLSCR (footer, line 122) are *referenced* fields, so the display
file itself points at the MENUCTL record layout.

### 3.10 CLASS_COUNT_ADD_REQUEST and NEW_CLASS_ADD_REQUEST (logical)

Not stored anywhere. Each is a two-parameter call: (INNUMB, class number) to
SFC741 for every X-marked row, in display order, and (INNUMB, ClassNumber field)
to SFC738 on F9. Both targets modify their parameters' file effects in ways that
cannot be established from the staged sources.

## 4. Relationship Descriptions

- USER and FRANCHISE are related many-to-many through USER_FRANCHISE_AUTHORITY;
  that relationship is the row-level security of this screen.
- FRANCHISE owns LICENSEE_CLASS rows -- each class carries its franchise id in
  SFCLID -- and, together with the store number, must exist as a
  FRANCHISE_SCHOOL row.
- LICENSEE_CLASS owns 0..n MONTHLY_CLASS_COUNT rows -- one per month in which
  classes were recorded. This screen shows that count; SFC741 creates the rows.
- COURSE_UNIT, TEACHER and WEB_MEMBER are lookups from a class row; a missing
  teacher or member row leaves the name blank (indicator 91/97 not checked on
  the member path, so a miss simply leaves the previous name in the buffer).
- CLASS_COUNT_ADD_REQUEST binds USER to the LICENSEE_CLASS rows selected in one
  Enter pass; NEW_CLASS_ADD_REQUEST binds USER to a single typed class number.
- MENU_CONTROL supplies caption text only; it has no data relationship.

## 5. Key Design Notes

1. **Read-only by construction.** Every F-spec of a business file is `IF ...
   DISK` (input, full, program-described access). There is no output file, no
   print file and no work file in this program.
2. **Implicit subfile load.** The subfile fields SFCCL#, SFCLID, SFCLOC, SFCRSE,
   SFCDAY, SFCSTI, SFCSTS and the hidden SFCTTY, SFCTCH, SFCGME, SFCCSD, SFCCED,
   SFCCDT, SFCETI, SFCCS# carry exactly the names used in SFRCLS and no MOVE
   statement sets them; the READ of SFRCLS and the WRITE of SCRN2 share one
   storage area per field (the RPG shared-external-field-name mechanism). Only
   the screen-only fields are moved explicitly: SEL, SDATE, ENDDTE, TNAME,
   CURCNT. Corroboration: change note 190516 "TAYLH Add fields in SFRCLS" and
   the fact that the Day and Start Time columns are never moved.
3. **The month is not an entity attribute the user controls.** CURYM (YYYYMM) is
   derived from the system date once, at start-up, and is fixed for the life of
   the job.
4. **Store number is a constant of the caller, not of the data.** 100 = Licensee
   (this menu), 1 = Satellite (SFC742C2 / menu S685); the same program object and
   the same display file serve both.
5. **Screen paging state (RRN, SAVRRN, SFSTRT, SCRCTR, indicator 55) is display
   state, not data**; it is deliberately excluded from the ERD.

## 6. Known Gaps and Migration Notes

- **SFRCLS, SFRDTL, SFRUAL, SFCMST and SFCSTR DDS is not staged.** The key and
  field lists above are reconstructed from the field names this program (and its
  siblings) use; exact attributes and any additional columns are "Unable to
  determine from source code."
- SFRDTLL1's key order is inferred from the key list used against it
  (class number, month). If the real logical is keyed differently the count in
  BR-16 would behave differently -- "Unable to determine from source code."
- SFC741 and SFC738 own the create paths for MONTHLY_CLASS_COUNT and for the new
  class; a rebuild must recover their rules from the live system before this
  entity model can be treated as complete.
- There is no month dimension, no audit stamp and no "who recorded it" attribute
  visible from this module -- only the internal user number handed to SFC741.
  Whether SFC741 stores it is unknown.
- TEACHER versus WEB_MEMBER is a polymorphic reference encoded in SFCTTY with
  only one value ('1') documented in this program. A rebuild needs the real
  domain of SFCTTY before this can be modelled as two distinct relationships.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD for S673 generated from the staged sources (SFC742CL.CLP 33 lines, SFC742.RPG 361 lines, SFC742FM.DSPF 130 lines); ASCII only, no rendered images. |

## 10. Validation Rules

| # | Field | Test (source) | Failure | Indicator |
|---|---|---|---|---|
| V0 | Entry | SGM580 (SCH, MINLVL 1, PRGNM 'SFC742') must return CANCOD='OK' | SGM580's own screen; CLP returns, panel never runs | SGM580 internal |
| V1 | Franchise ID | 0 (blank) skips the check entirely | -- | -- |
| V2 | Franchise ID | FID <> 0 -> CHAIN SFCMST | ERR,5 "Franchise ID not exits, please check !" | 22 (on FID) |
| V3 | Franchise + store | only when SCHSTR <> 0 **and** FID <> 0 -> CHAIN SFCSTR with KEYS1 | ERR,4 "School/School not exist, please check !" | 23 (on CLS#, see 23.3) |
| V4 | CrseUnitCode | not blanks -> CHAIN SGMCCUL1 (key SGUSNM, the 8-char short name) | ERR,6 "Course Unit Code is not exist, please check !" | 24 (on CRSCDE) |
| V5 | SelClass mark | every **changed** subfile record must have SEL = 'X' or blank | ERR,1 "Please select by 'X' only !" + UPDAT + scroll to row; no adds at all | 21 (on that row's SEL) |
| V6 | Class number | rows with SFCCL# < CLS# are skipped (SETLL + ANDGT filter) | silent filter | -- |
| V7 | Class status | SFCSTS <> 'A' -> row skipped | silent filter | -- |
| V8 | Row franchise | FID <> 0 and FID <> SFCLID -> row skipped | silent filter | -- |
| V9 | Row store | SCHSTR <> 0 and SCHSTR <> SFCLOC -> row skipped | silent filter | -- |
| V10 | Row course unit | CRSCDE not blanks and <> SFCRSE -> row skipped | silent filter | -- |
| V11 | Row authority | CHAIN SFRUAL with (INNUMB, SFCLID) must hit | silent filter | -- |
| V12 | Class number for F9 | **no test at all** before CALL SFC738 (0 is passed when the field is blank) | none | -- |
| V13 | Display-level | SEL has CHECK(ER) (DSPF line 23) -- the field itself rejects nothing beyond the standard entry check | -- | -- |

There is no mandatory field on this panel. With all three search fields empty
the list is "all active licensee classes of store 100 the user is authorised
for", and Enter with no marks does nothing but redisplay.

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Licensee class | SFRCLS row -> SCRN2 subfile record | the unit of work of the screen |
| Monthly class count | SFRDTLL1 rows counted per class/month (ClsCurr); created by SFC741 | read here, written elsewhere |
| Reporting month | CURYM (YYYYMM), derived once from the system date | user cannot influence it |
| User franchise entitlement | SFRUAL (INNUMB, SFCLID) | row-level security |
| Franchise / licensee | SFCMST (SFFRDS description shown as FNAME) | search filter |
| Franchise school | SFCSTR (SFLOCD read into the unused SCHNAM) | validated, never shown |
| Course unit | SGMCCU via SGMCCUL1 (short name SGUSNM) | search filter; CRSU# box never filled |
| Teacher / instructor | STCMST (type '1') or ECMMBR (other types) -> TNAME | polymorphic, see 23.6 |
| Class-count add request | (INNUMB, SFCCL#) parameters to SFC741 | one per marked row |
| New class add request | (INNUMB, CLS#) parameters to SFC738 | one per F9 press |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| SFC742FM | DSPF | CF E WORKSTN, KINFDS INFDS, RRN KSFILE SCRN2 | SCRN1/SCRN2/SCRN3; the only file this program writes (display records) |
| MENUCTL | PF (staged) | IF E DISK, UC mark; OPEN + CHAIN rec 1 + CLOSE | caption text CTLCTR (header) and CTLSCR (footer) |
| SFRUAL | PF/LF (not staged) | IF E K DISK, CHAIN (INNUMB, SFCLID) | user-to-franchise authority; row gate |
| SFCMST | PF (not staged) | IF E K DISK, CHAIN FID | franchise/licensee master; field SFFRDS |
| SFRCLS | PF/LF (not staged) | IF E K DISK, SETLL + sequential READ | the licensee class list |
| SGMCCUL1 | LF over SGMCCU (staged) | IF E K DISK, CHAIN | course unit by 8-char short name |
| SFCSTR | PF (not staged) | IF E K DISK, CHAIN KEYS1 | franchise-school table; field SFLOCD |
| SFRDTLL1 | LF (not staged; physical presumed SFRDTL) | IF E K DISK, SETLL + READE loop | monthly class-count records -> ClsCurr |
| STCMST | PF (staged copy) | IF E K DISK, CHAIN SFCTCH (key STCNUM) | teacher master; STFNAM/STLNAM/STONAM |
| ECMMBR | PF (staged copy, key EMBNUM) | IF E K DISK, CHAIN SFCGME | web member master; EMBNAM |

No file is opened for update, add or delete. There is no print file and no
override anywhere in the module.

### 12.2 Key relationships

See section 9A (embedded ERD). In short: SGM580 turns the signed-on profile into
the internal user number (INNUMB); INNUMB + the class's franchise id gate every
row through SFRUAL; the class row itself points at the franchise (SFCMST), the
franchise-school pair (SFCSTR), the course unit short name (SGMCCUL1) and one of
two name sources (STCMST or ECMMBR); and the class number + current month key
the monthly-count logical (SFRDTLL1) that produces ClsCurr.

### 12.3 Staged layouts relevant to this module

- **MENUCTL** (staged MENUCTL.PF, record RMENUCTL -- all staged copies are byte
  identical): CTLNAM 40 ('SYSTEM NAME'), **CTLCTR 40** ('SYSTEM NAME CENTERED'),
  CTLSHT 10, **CTLSCR 78** ('SCREEN NAME'), CTLUS1..CTLUS5 10 (fastpaths). The
  display file references CTLCTR/CTLSCR with REFFLD(MENUCTL). The staged PF has
  no key fields and the F-spec has no `K`, yet the program does `1 CHAIN MENUCTL`
  -- the runtime object must therefore be a keyed member/logical in BIBASSRC;
  the staged copy cannot confirm it. "Unable to determine from source code."
- **SGMCCU** (Course Unit Master, PF keyed on SGUNUM): SGUNUM 6 0 'Course Unit',
  SGCNUM 6 0, SGULVL 2 0, SGUTYP 1 'Class Type', SGUDSC 40, **SGUSNM 8 'Short
  Name'**, SGUNCU 6 0, SGUCTY 1, SGUMAX/SGUMIN 3 0, SGUCDT/SGUCTI/SGUCID,
  SGUUDT/SGUUTI/SGUUID.
- **SGMCCUL1** (staged LF): `UNIQUE`, `R RSGMCCU PFILE(SGMCCU)`, **`K SGUSNM`**
  -- this is the proof that the CrseUnitCode field is a short-name lookup.
- **STCMST** (Teacher Master, PF keyed on **STCNUM**): among others STFNAM 12
  'First Name (Surname)', STLNAM 16 'Middle or Last Name', STONAM 16 'Last or
  Maiden Name'. The program builds TNAME = STFNAM + STLNAM(first char) +
  STONAM(first char), truncated to 14.
- **ECMMBR** (Web Member, PF keyed on **EMBNUM** 9 0): EMBNAM 44 'Name' is the
  value shown for non-'1' teacher types.
- **Files behind SGM580** (staged): MENUPRF (profile -> MENUSR, the internal
  user number), SCHUSR (school user record: SCHNAM name, SCHPAS password),
  SCHUAL (user access levels; the scan takes the level of a row with SCHDFS='Y'
  and errors when the user has none), SCHPAL (program access level keyed by
  program name: SCHPCL level, SCHPSL special level).

### 12.4 Field names inferred from usage (files NOT staged)

The following names are what this program (and sibling SFC-family programs) uses
against unstaged files; attributes are given only where the display file or an
operation proves them. Real record layouts: "Unable to determine from source
code."

| File | Field | Evidence in this module |
|---|---|---|
| SFRCLS | SFCCL# (class no, 8 digits), SFCLID (franchise id 3), SFCLOC (store 3), SFCRSE (course unit short name 8A), SFCDAY (day 1A), SFCCSD / SFCCED (schedule start/end, 8-digit YMD), SFCSTI (start time 4), SFCSTS (status 1A, 'A' = active), SFCTTY (teacher type 1A), SFCTCH (teacher no 5S 0), SFCGME (member no 9S 0), SFCCDT (creation date 8S 0), SFCETI (end time 4S 0), SFCCS# (6S 0) | F-spec line 27; DSPF SCRN2 field definitions (identical names) |
| SFRUAL | INNUMB-equivalent (internal user no 5), SFCLID-equivalent (franchise id 3) | KUAL1 key list lines 226-228, CHAIN line 245 |
| SFRDTLL1 | class number, month YYYYMM (KEYDTL order) | key list lines 55-57, SETLL/READE 315-317 |
| SFCMST | FID (franchise no 3), SFFRDS (franchise description) | CHAIN 115, MOVE 121 |
| SFCSTR | FID, store number, SFLOCD (school description) | KEYS1 47-49, CHAIN 61/128, MOVE 62/129 |

## 13. Data Flow

1. Signed-on profile -> SGM580 (MENUPRF/SCHUSR/SCHUAL/SCHPAL) -> INNUMB + 'OK'.
2. CLP parameters -> INNUMB, FID = 0, SCHSTR = 100.
3. MENUCTL rec 1 -> CTLCTR/CTLSCR captions; DAT508 + DAT507 -> SCDATE, CURDTE,
   **CURYM = YYYYMM of today**.
4. SFRCLS (from CLS# or *LOVAL) -> row filters (SFRUAL, status, franchise,
   store, course unit, class-number floor) -> SCRN2 rows, with SFRDTLL1 counts
   (ClsCurr), DAT507 date conversions and STCMST/ECMMBR names.
5. Panel input -> search-field validation against SFCMST / SFCSTR / SGMCCUL1.
6. Enter -> changed-record mark validation -> one `CALL SFC741 (INNUMB, SFCCL#)`
   per marked row.
7. F9 -> `CALL SFC738 (INNUMB, CLS#)`.
8. No data leaves the job in any other direction.

## 14. User Interface Analysis

A 24x80 green-screen list panel (SCRN1 controls a 14/13 subfile, KEEP/BLINK/
OVERLAY):

- Row 1: program id literal "SFC742" (white) + CTLCTR caption (RI, white) +
  "Date:" + SCDATE 8Y 0 with century (EDTWRD '  /  /    ', yellow HI).
- Row 2: literal title "Licensee Classes Search" (RI, white, col 18), "Time:" +
  the DDS **TIME** reserved word (yellow HI, col 71) -- which is why the program's
  own `TIME TTIME` result is unused.
- Row 3: "Start From:" (green, RI), "Or:" and "ClassNumber:" prompts; input
  fields `CRSCDE` 8A (col 45, RI+PC under 24), `CRSU#` 6Y 0 red output (col 54),
  `CLS#` 8Y 0 EDTCDE(Z) (col 15, RI+PC under 23).
- Row 4: "Franchise ID:" prompt, `FID` 3Y 0 EDTCDE(Z) yellow (RI+PC under 22),
  `FNAME` 40A description output at col 20.
- Rows 6-7: two underlined white column headings -- "SelClass / X", "Frch ID /
  Number", "Sch Num", "Course UnitCode", "Day Code", "Start Date", "EndDate",
  "Start Time", "Teacher Name", "Cls Sts", "ClsCurr Count".
- Subfile rows (SCRN2, rows 8-20, KEEP): the mark box `SEL` (col 2) then the
  class data; class number pink, store number **red**, day/teacher blue, start
  date pink, end date yellow, `SFCSTS` pink, `CURCNT` green highlighted reverse
  image with EDTCDE(Z) so leading zeros are suppressed.
- Row 21: `ERROR` 60A **red**; row 22: CTLSCR footer; row 23 legend: "Cmd 01 =
  Return" (white), "X = AddMonthlyClassCount" (pink), "Cmd 09 = AddNewClass"
  (turquoise).
- Keys: CF01, CF09, CHANGE(02), ROLLUP(03) available only while N55 (more rows in
  SFRCLS). CF03 is **not** enabled -- there is no cancel key; the only exit is F1
  (or the attention key, which escapes rather than exits cleanly).
- Error presentation pattern: the failing field gets DSPATR(RI)+DSPATR(PC)
  through its indicator (21/22/23/24), the message appears in red on row 21 and
  the subfile scrolls so the offending row is visible (`SFSTRT` = RRN).
- Indicator 14 would protect and grey out the `SEL` box of a non-active class
  (DSPF lines 20-22) -- unreachable in practice, see 23.4.

## 15. Reports

None. This module produces no printed or spooled output; `DSPF PRINT` merely
permits operator screen copies. There is no report to hand over to a batch job.

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 | CALL (from CLP) | in: 'SCH', AS/400 id, MINLVL 1, PRGNM 'SFC742'; out: USRSCH (internal user no), USRLVL, CANCOD 'OK'/'NO', STRNUM, SPELVL |
| SFC741 | CALL | INNUMB 5 0, SFCCL# 8 0 -- "AddMonthlyClassCount"; **NOT STAGED**, effect unknown |
| SFC738 | CALL | INNUMB 5 0, CLS# 8 0 (by reference) -- "AddNewClass"; **NOT STAGED**, effect unknown |
| DAT508 | CALL | out: SCDATE 8 0, system date DDMMYYYY with century |
| DAT507 | CALL | (date, from-format, to-format, converted): used once DMY->YMD for the system date and three times YMD->DMY per displayed row (start date, end date, creation date) |

No job submission, no job queue, no message queue, no data area, no OVRDBF, no
member handling, no FTP/OLE/mail.

## 17. Error Handling

- Six in-program messages in the `ERR` E-list (E-spec line 35, texts on lines
  356-361). Two of them (ERR,2 "Franchise ID must not be blank !", ERR,3
  "School/School must not be blank !") are **never raised**.
- A failure never stops the program: message into `ERROR`, the field highlighted,
  `GOTO START` to redisplay. The message and indicators 21-26 are cleared at the
  top of every pass (lines 93-94).
- Chain misses on the *filter* files (SFRUAL, STCMST, ECMMBR, SFRDTLL1) are not
  reported at all: rows are skipped or a name is simply not filled.
- The miss handling for SFRUAL uses the localised OPM idiom `97 DO` / `GOTO
  NXTREC` / `ENDDO` (lines 246-248) -- the DO group is entered only when the
  chain failed and is left immediately by the GOTO; the same idiom builds the
  teacher name (`N91 DO`, lines 303-306) and the ClsCurr counter (`N93 DO` +
  `GOTO NXTDTL`, lines 316-321).
- No monitor, no *PSSR, no escape-message handling. If SFC741 or SFC738 escapes,
  the panel job dies mid-loop: earlier rows stay processed, later rows are not,
  the marks are lost and the operator gets an unmonitored escape message. The
  CLP has no monitor either.
- SGM580 (which runs before this program) shows its own screen with one of four
  texts: "School User not exist !", "Access Level is lower than Min Access
  Level !", "User Access Level not being set !", "Program Access Level is needed
  !".

## 18. Security

- **Entry gate**: SGM580 with user group 'SCH', MINLVL 1, PRGNM 'SFC742'.
  Sequence inside SGM580 (staged copy): profile must exist in MENUPRF (else
  error), a SCHUSR record must exist for the internal user (ERR,1), the user
  must have at least one SCHUAL level, taking the level of a row with SCHDFS='Y'
  (else ERR,3); then SCHPAL is chained by program name -- with a row for
  'SFC742' the user level must be >= SCHPCL (else ERR,4), **without** a row the
  user level is compared against MINLVL (1) instead (else ERR,2). Only
  CANCOD='OK' lets the CLP continue.
- **PRGNM quirk: none** -- 'SFC742' is the program actually called. The twin
  controller SFC742C2 (menu S685) also passes 'SFC742', so both menus share one
  SCHPAL row. Contrast the documented family exceptions (SGM664CL passes
  'SWS556'; the IU family uses GETUSR with USRGRP=EDU).
- **Row gate**: SFRUAL (INNUMB, SFCLID) per candidate class row -- silent skip,
  so unauthorised franchises are not even discoverable.
- The franchise typed into the search field is **not** checked against SFRUAL
  (contrast SFC781, which chains SFRUAL for the franchise field before
  accepting it); it is only checked against the franchise master, and the row
  filters then make it useless to guess.
- Calling `SFC742` directly skips SGM580 entirely; INNUMB is then whatever the
  caller passes (0 in practice), the SFRUAL check fails for every row and the
  panel lists nothing -- fail-safe by accident, not by design. Object authority
  on SFC742/SFC742CL/SFC742FM is the only real protection on that path.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S673] --> CLP[SFC742CL]
  CLP --> S580[SGM580 school user authorization]
  S580 --> MP[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  CLP --> PGM[SFC742]
  PGM --> D508[DAT508 system date with century]
  PGM --> D507[DAT507 date format conversion]
  PGM --> F741[SFC741 add monthly class count NOT STAGED]
  PGM --> F738[SFC738 add new class NOT STAGED]
```

Figure 3 -- call hierarchy (render separately). The DAT utilities call further
date services internally (DAT508 chains INVDAT and calls DATCHG in the staged
copy); those transitive internals are outside this module's scope.

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S673c [S673 components]
    CLP[SFC742CL]
    PGM[SFC742]
    DSP[SFC742FM]
  end
  CLP --> AUTH[SGM580]
  AUTH --> AUTHF[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  PGM --> DSP
  PGM --> CLSF[(SFRCLS)]
  PGM --> DTLF[(SFRDTLL1)]
  PGM --> AUTH2[(SFRUAL)]
  PGM --> FRF[(SFCMST)]
  PGM --> STRF[(SFCSTR)]
  PGM --> CUF[(SGMCCUL1 over SGMCCU)]
  PGM --> TCHF[(STCMST)]
  PGM --> MBRF[(ECMMBR)]
  PGM --> MCT[(MENUCTL)]
  PGM --> U1[DAT507 DAT508]
  PGM --> F741[SFC741 NOT STAGED]
  PGM --> F738[SFC738 NOT STAGED]
  F741 -.-> DTLF
```

Figure 2 -- component dependency (render separately). The dotted edge is
inferred from the screen legend "AddMonthlyClassCount"; SFC741 is not staged, so
which file it writes is "Unable to determine from source code."

## 21. Logical Architecture

Two-tier OPM pattern with the write layer pushed out of the module: (1) a thin
CLP controller that owns authorization and the three-value scope contract (user
number, franchise, store); (2) a single RPG that is a *query and dispatch* layer
-- it owns no business writes at all, and the two operations that change data
were extracted into SFC741 and SFC738 (both unstaged, both called with only two
parameters and no return status). The architecture is therefore unusual for the
family: there is no batch tier and no work member, but there is also no
transaction boundary -- N independent calls, each invisible to the others, with
no status returned to the caller. Coupling to the write layer is by convention
(two numeric parameters) with no contract and no confirmation.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded wiki repeats it) | mermaid only |

## 23. Technical Observations

### 23.1 Two dead messages and an unused error slot

`ERR,2` ("Franchise ID must not be blank !") and `ERR,3` ("School/School must
not be blank !") are defined in the E-list and never moved into `ERROR`. The
program treats both search fields as optional, so the texts are relics of an
earlier mandatory-field design.

### 23.2 Dead code inventory

- `KEYCLS` key list (lines 51-53): used only by the commented-out
  `// KEYCLS READE SFRCLSL2` (line 238). The referenced file SFRCLSL2 appears
  nowhere else and is not staged.
- Subroutine `GETFRC` (lines 346-351): never `EXSR`'d; its body duplicates the
  start-up SFCSTR lookup.
- `SCHNAM` (40): filled at start-up (62) and again after every franchise+store
  check (129) -- **no field of that name exists in SFC742FM**, so it is never
  displayed.
- `TTIME` (line 73): the `TIME` result is never used; the screen shows the DDS
  TIME reserved word instead.
- `CREDTE` (line 298): SFCCDT converted YMD->DMY for every displayed row -- the
  third DAT507 call per row -- and never displayed. A wasted conversion cost on
  a per-row basis.
- `CRSU#` (the "Course Unit No" box, DSPF line 108): output field, never written;
  permanently blank even after a successful course unit lookup.
- Controller variables `&ITMYM`, `&INCNTR`, `&NAME`, `&CMD` are never used.

### 23.3 Error indicator mismatch points at the wrong field

`ERR,4` ("School/School not exist, please check !") is raised with `SETON 23`,
but indicator 23 in the display file belongs to **ClassNumber** (`CLS#`, DSPF
line 116), not to a school or franchise field. The operator is shown a school
error with the cursor sitting in the class-number box. (ERR,5/ERR,6 use the
correct indicators 22/24.) Note also that the store number on this screen is not
an input field at all -- it is the constant 100 handed in by the controller --
so there is no field that this message could reasonably have highlighted.

### 23.4 Unreachable status-protection block

`SETOF 14` / `SFCSTS IFNE 'A' -> SETON 14` (lines 253-256) can never set
indicator 14: twenty lines earlier (249-251, change marker 23015) any row whose
status is not 'A' has already been skipped. The DSPF block that would protect
and colour the mark box under 14 (lines 20-22) is therefore dead. The earlier
equivalent skip test is still present as comments (lines 241-243), showing the
block was superseded rather than removed.

### 23.5 Displayed count goes stale after an add

`CURCNT` is computed while the row is loaded. After `SFC741` runs for a marked
row, the program `UPDAT`es that row **without recomputing ClsCurr** -- only the
`SEL` mark is cleared. The operator therefore sees the pre-add count until the
list is reloaded. Because a reload is triggered by changing a search field (D8),
a practical double-booking route exists: mark, add, mark again from a stale page.

### 23.6 Polymorphic teacher reference with an undocumented domain

`SFCTTY = '1'` -> teacher master; anything else -> web member file (ECMMBR) using
`SFCGME`. The set of possible SFCTTY values is defined nowhere in the staged
sources: "Unable to determine from source code." On the member path the chain
indicator (97) is not tested, so a miss leaves the previous row's name in
`TNAME` rather than blanking it (the STCMST path does clear it first, line 301)
-- a stale-name risk on a member record that has been deleted.

### 23.7 Second and later pages write subfile RRNs beyond SFLSIZ

`SFLSIZ(0014)` / `SFLPAG(0013)` and a 13-row page size, with `RRN` continued
across loads (`Z-ADDSAVRRN RRN`, line 230) and `WRITE SCRN2` at that explicit
RRN. Page 2 therefore writes records 14..26 into a 14-record subfile and page 3
writes 27..39. Indicator 54 (record-out-of-range) is not coded, so the OPM
runtime either overwrites the oldest records or the writes fail silently --
which of the two cannot be established from the staged sources ("Unable to
determine from source code."). The behaviour is nevertheless observable to users
(what page 2 and page 3 really show), and the sibling enquiry program SFC746
uses the same pattern with 14 rows per page. Any rebuild must re-test paging.

### 23.8 No confirmation, no summary, no status from the write layer

One Enter can produce 13 separate calls; there is no "about to add n records"
prompt, no "n added" confirmation, and no return parameter to indicate that an
add failed or was rejected. Combined with 23.5 and the missing monitor in both
CLP and RPG, a partial run is indistinguishable from a complete one on screen.

### 23.9 Column-7 / change-marker audit

`SFC742.RPG` (361 lines): **121** lines are comments by the column-7 rule
(column 7 = `*`), **0** lines have column 7 = `-`; every other line is active
code. The 5-digit change markers found in columns 1-5 are `11125` (1 line),
`17045` (7 lines), `18035` (9) and `23015` (2); column 6 holds the spec letter,
so each marked line was classified by its own column 7. Marked lines that are
**active** code: 25, 213, 215, 217, 226, 228, 231, 245, 248, 249, 251, 275, 325,
328, 335. Marked lines that are **comments** (column 7 = `*`): 45, 232, 234, 274,
333, 336. The marker text cannot be decoded from the source itself: the prologue
change notes (220115, 180315, 170415, 111215, 190516 -- lines 16-20) are the only
clue and no date mapping is asserted here. Note that the status skip is
attributed to note 220115 by the prologue while its active lines carry marker
23015.
A further 32 non-ASCII
(EBCDIC-derived) bytes occur in columns 2 and 5 of the sequence area (lines 6-21,
34, 36, 68, 98, 100-103, 144-145, 332, 338, 343-345, 354); they are **not**
column-7 comment markers and were treated as non-significant. Lines 332 (`TAG
NXTREC`) and 338 (`TAG ENDSCR`) are active for that reason -- note that the
`GOTO NXTREC` jumps therefore land at the *bottom* of the load loop (line 334
reads the next record), which is exactly the intended "skip to next record"
behaviour. `SFC742FM.DSPF` (130 lines) comments are column-7 `*` lines only,
plus the WDS timestamp lines (`%%TS`).

### 23.10 Commented-out code and superseded logic (Modification History input)

- Line 45: `Z-ADD 100 SCHSTR` -- the store constant was hard-coded until change
  111215 moved it into the controller parameter.
- Lines 232/336: the original `1 DO SCRNSZ` / `ENDDO` page loop, replaced by an
  explicit `SCRCTR` counter with `SCRCTR CABGE SCRNSZ ENDSCR` (18035 change).
- Lines 241-243: the original status skip, superseded by lines 249-251 (23015).
- Line 238: `KEYCLS READE SFRCLSL2` -- replaced by the plain `READ SFRCLS`.
- Line 274: `CLS# ANDNE SFCCL#` (exact match) replaced by `ANDGT` (start-from)
  by change 180315.
- Lines 234/332: two `TAG NXTREC` lines; line 234 is commented out, line 332 is
  active.
- Line 330: `GOTO NXTREC` inside the loop, removed when the counter was
  introduced.
- Line 355: a stray `**` plus a non-printable byte between the calculation specs
  and the E-list text lines -- source hygiene only.

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SFC742CL | CLP | Available (SCSRC, staged folder) | controller for menu S673 (store 100) |
| SFC742 | RPG | Available (SCSRC, staged folder) | the panel program |
| SFC742FM | DSPF | Available (SCSRC, staged folder) | screen (SCRN1/SCRN2/SCRN3) |
| SFC742C2 | CLP | Available (SCSRC, staged folder SFC742C2_...) | twin controller for menu S685 (store 1) -- proves the store constant |
| SFC741 | RPG | **Not found** (not in any staged folder) | adds the monthly class count for one class |
| SFC738 | RPG | **Not found** (not in any staged folder) | adds a new class (F9 / Cmd 09) |
| SGM580 | RPG | Available (_SUBPROGRAMS, also staged with SGM534/SGM537) | school-user authorization (called by the CLP) |
| SGM580FM | DSPF | Available (_SUBPROGRAMS) | authorization messages |
| DAT508 | RPG | Available (_SUBPROGRAMS) | system date with century |
| DAT507 | RPG | Available (_SUBPROGRAMS) | date format conversion (4 uses per row set) |
| MENUPRF | PF | Available (_SUBPROGRAMS) | profile -> internal user number (inside SGM580) |
| SCHUSR | PF | Available (_SUBPROGRAMS) | school user record (inside SGM580) |
| SCHUAL | PF | Available (_SUBPROGRAMS) | user access level (inside SGM580) |
| SCHPAL | PF | Available (_SUBPROGRAMS) | program access level for 'SFC742' (inside SGM580) |
| MENUCTL | PF | Available (_SUBPROGRAMS) | CTLCTR/CTLSCR captions |
| SGMCCU | PF | Available (_SUBPROGRAMS) | course unit master (behind SGMCCUL1) |
| SGMCCUL1 | LF | Available (_SUBPROGRAMS) | course unit by short name (the CrseUnitCode lookup) |
| STCMST | PF | Available (staged copy in SST930 folder) | teacher names |
| ECMMBR | PF | Available (_SUBPROGRAMS) | web member name (non-'1' teacher types) |
| SFRCLS | PF/LF | **Not found** | licensee class master -- the list source |
| SFRUAL | PF/LF | **Not found** | user-to-franchise authority |
| SFRDTLL1 | LF | **Not found** | monthly class count by (class, month) |
| SFRDTL | PF | **Not found** (presumed physical behind SFRDTLL1) | monthly class count records |
| SFCMST | PF | **Not found** | franchise/licensee master |
| SFCSTR | PF | **Not found** | franchise-school table |
| SFRCLSL2 | LF | **Not found** (referenced only in commented-out code) | former class-list logical, no longer used |

No live IBM i search was performed in this offline pass; availability reflects
the staged folders `01_SOURCE_FILE` and `01_SOURCE_FILE\_SUBPROGRAMS`. Per the
project rule, utilities confirmed in `BIBASSRC/CTLSRC` or `BIBASSRC/MMSRC` count
as available -- none of the not-found entries above belongs to those libraries
(the missing items are business files and the two SFC write programs).

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed below. They are verbatim
except for two normalisations: (1) the 32 non-ASCII (EBCDIC-derived) bytes that
survive in the RPG sequence area (columns 2 and 5) have each been replaced by a
single space, so fixed-format column alignment is preserved one-for-one and this
document stays ASCII-only; (2) trailing blanks are trimmed. No line was added,
removed or re-ordered -- line numbers in this document refer to the original
staged members and match the listings below.

### B.1 SFC742CL.CLP (controller, 33 lines)

```
/*===================================================================*/
             PGM

             DCL        VAR(&ITMYM) TYPE(*DEC) LEN(6) VALUE(0)
             DCL        VAR(&FID) TYPE(*DEC) LEN(3) VALUE(0)
             DCL        VAR(&STR) TYPE(*DEC) LEN(3) VALUE(100)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC742')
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

             CALL       PGM(SFC742) PARM(&INNBR &FID &STR)

 END:        ENDPGM
```

### B.2 SFC742.RPG (panel program, 361 lines)

```
     F*****************************************************************
     F*****************************************************************
     F*                                                               *
     F*  PROGRAM DOES THE FOLLOWING:                                  *
     F*                                                               *
     F* Created By   : Tee Chong Hong                                 *
     F* Date Created : 18/07/2011                                     *
     F* Notes        : View from Class Detail and Create Monthly      *
     F*                Franchise data.                                *
     F*---------------------------------------------------------------*
     F* Modified By  : Tee Chong Hong                                 *
     F* Date Modified: 31/12/2013                                     *
     F* Notes        : Added SEARCH by Class#                         *
     F*--------------------------------------------------------------*
     F* Date     Name    Description                                 *
     F* 220115   TAYLH   Skip class Sts<>'A'                         *
     F* 180315           If by Class#, Skip if Class#< Input Class#  *
     H* 170415   TAYLH   Check user authority to access class        *
     H* 111215   TAYLH   Pass in sch Licensee=100 Satellite=1        *
     H* 190516   TAYLH   Add fields in SFRCLS                        *
     F*--------------------------------------------------------------*
     FSFC742FMCF  E                    WORKSTN      KINFDS INFDS
     F                                        RRN   KSFILE SCRN2
     FMENUCTL IF  E                    DISK                           UC
17045FSFRUAL  IF  E           K        DISK
     FSFCMST  IF  E           K        DISK
     FSFRCLS  IF  E           K        DISK
     FSGMCCUL1IF  E           K        DISK
     FSFCSTR  IF  E           K        DISK
     FSFRDTLL1IF  E           K        DISK
     FSTCMST  IF  E           K        DISK
     FECMMBR  IF  E           K        DISK
     F*
     E**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     E                    ERR     1  20 70               error messages
     I**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     IINFDS       DS
     I                                    B 378 3790SFLLOC
     C*****************************************************************
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C                     PARM           FID     30
     C                     PARM           SCHSTR  30
     C*
11125C***                  Z-ADD100       SCHSTR  30
     C*
     C           KEYS1     KLIST
     C                     KFLD           FID
     C                     KFLD           SCHSTR
     C*
     C           KEYCLS    KLIST
     C                     KFLD           FID
     C                     KFLD           SCHSTR
     C*
     C           KEYDTL    KLIST
     C                     KFLD           SFCCL#
     C                     KFLD           CURYM
     C*
     C                     MOVEL*BLANKS   SCHNAM 40
     C                     SETOF                     99
     C           KEYS1     CHAINSFCSTR              N99
     C  N99                MOVELSFLOCD    SCHNAM
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C***
     C* Get the screen system date with the century inclusive
     C***
     C                     CALL 'DAT508'
     C                     PARM           SCDATE           With Century
     C*
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C*
     C                     MOVELCURDTE    CURYM   60
     C*
     C                     Z-ADD13        SCRNSZ  30
     C                     Z-ADDSAVRRN    RRN
     C*
     C                     EXSR NEWOPT
     C                     Z-ADD1         SFSTRT
     C*
     C           START     TAG
     C                     WRITESCRN3
     C                     EXFMTSCRN1                      SCRN1
     C                     MOVEA'000000'  *IN,21
     C                     MOVEL*BLANKS   ERROR  60
     C*
     C                     Z-ADDSFLLOC    SFSTRT
     C*
     C*---- Cmd 01 = Return
     C   KA                GOTO END
     C*
     C*===========================================
     C*CMD 09 = Add Record
     C*===========================================
     C   KI                DO
     C                     CALL 'SFC738'
     C                     PARM           INNUMB
     C                     PARM           CLS#    80
     C                     EXSR NEWOPT
     C                     ENDDO
     C*
     C                     MOVEL*BLANKS   FNAME
     C           FID       IFEQ 0
     C                     ELSE
     C*
     C           FID       CHAINSFCMST               95
     C   95                DO
     C                     MOVELERR,5     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDDO
     C  N95                MOVELSFFRDS    FNAME
     C                     ENDIF
     C*
     C                     MOVEL*BLANKS   SCHNAM
     C*
     C           SCHSTR    IFNE 0
     C           FID       ANDNE0
     C           KEYS1     CHAINSFCSTR              N96
     C  N96                MOVELSFLOCD    SCHNAM
     C   96                DO
     C                     MOVELERR,4     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C           CRSCDE    IFNE *BLANKS
     C           CRSCDE    CHAINSGMCCUL1             94
     C   94                DO
     C                     MOVELERR,6     ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
     C*
     C*-------------------------------------------------------
     C* NEW SEARCH FIELD ENTERED?
     C*
     C   02                DO                              02 = CHG ON SCR
     C                     EXSR NEWOPT
     C                     GOTO START
     C                     END
     C*-------------------------------------------------------
     C* ROLLUP KEY ACTIVATED, LOAD NEXT PAGE
     C   03                DO
     C                     EXSR LDSFLE
     C                     GOTO START
     C                     END
     C*
     C*-------------------------------------------------------
     C* SEE IF THERE WAS A SELECTION (IF SUBFILE NOT EMPTY)
     C*
     C  N51                GOTO START                       NO DETAIL
     C*
     C                     SETOF                     99
     C                     READCSCRN2                    99
     C           *IN,99    DOWEQ'0'
     C           SEL       IFNE *BLANK
     C           SEL       ANDNE'X'
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     Z-ADDRRN       SFSTRT           sfl start
     C                     UPDATSCRN2
     C                     GOTO START
     C                     ENDIF
     C*
     C                     READCSCRN2                    99
     C                     ENDDO                           END DO 99
     C*
     C           1         DO   SAVRRN    XRRN    50
     C*
     C           XRRN      CHAINSCRN2                98
     C           *IN98     IFEQ '0'
     C           SEL       ANDEQ'X'
     C                     CALL 'SFC741'
     C                     PARM           INNUMB
     C                     PARM           SFCCL#
     C*
     C                     MOVEL*BLANK    SEL
     C                     Z-ADDRRN       SFSTRT           sfl start
     C                     UPDATSCRN2
     C                     ENDIF
     C*
     C                     ENDDO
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
     C                     Z-ADD0         RRN     50
     C                     Z-ADD0         SAVRRN  50
     C                     SETON                     50
     C                     WRITESCRN1
     C                     SETOF                     505155
     C*
18035C           CLS#      IFNE 0
  |  C           CLS#      SETLLSFRCLS
18035C                     ELSE
     C           *LOVAL    SETLLSFRCLS
18035C                     ENDIF
     C                     EXSR LDSFLE
     C*
     C                     ENDSR
     C********************************************************************
     C* LDSFLE - LOAD ONE PAGE OF SUBFILE.                               *
     C********************************************************************
     C           LDSFLE    BEGSR
     C*
17045C           KUAL1     KLIST
  |  C                     KFLD           INNUMB
17045C                     KFLD           SFCLID
     C*
     C                     Z-ADDSAVRRN    RRN
18035C                     Z-ADD0         SCRCTR  20
18035C****       1         DO   SCRNSZ
     C*
17045C****       NXTREC    TAG
     C                     SETOF                     55
     C*
     C                     READ SFRCLS                   55
     C*          KEYCLS    READESFRCLSL2                 55
     C           *IN55     DOWEQ'0'
     C*
     C*          SFCSTS    IFNE 'A'
     C*                    GOTO NXTREC
     C*                    ENDIF
     C*
17045C           KUAL1     CHAINSFRUAL               97
  |  C   97                DO
  |  C                     GOTO NXTREC
17045C                     ENDDO
23015C           SFCSTS    IFNE 'A'
  |  C                     GOTO NXTREC
23015C                     ENDIF
     C*
     C                     SETOF                     14
     C           SFCSTS    IFNE 'A'
     C                     SETON                     14
     C                     ENDIF
     C*
     C           FID       IFNE 0
     C           FID       ANDNESFCLID
     C                     GOTO NXTREC
     C                     ENDIF
     C*
     C           SCHSTR    IFNE 0
     C           SCHSTR    ANDNESFCLOC
     C                     GOTO NXTREC
     C                     ENDIF
     C*
     C           CRSCDE    IFNE *BLANKS
     C           CRSCDE    ANDNESFCRSE
     C                     GOTO NXTREC
     C                     ENDIF
     C*
     C           CLS#      IFNE 0
18035C***        CLS#      ANDNESFCCL#
18035C           CLS#      ANDGTSFCCL#
     C                     GOTO NXTREC
     C                     ENDIF
     C*
     C                     CALL 'DAT507'
     C                     PARM SFCCSD    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    SDATE
     C*
     C                     CALL 'DAT507'
     C                     PARM SFCCED    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    ENDDTE
     C*
     C                     CALL 'DAT507'
     C                     PARM SFCCDT    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CREDTE  80       System Date
     C*
     C           SFCTTY    IFEQ '1'
     C                     MOVEL*BLANKS   TNAME
     C           SFCTCH    CHAINSTCMST               91
     C  N91                DO
     C           STFNAM    CAT  STLNAM:1  TNAME
     C           TNAME     CAT  STONAM:1  TNAME
     C                     ENDDO
     C                     ELSE
     C           SFCGME    CHAINECMMBR               97
     C                     MOVELEMBNAM    TNAME
     C                     ENDIF
     C*
     C*Count current month record in SFRDTL
     C*
     C                     Z-ADD0         CURCNT
     C           KEYDTL    SETLLSFRDTLL1
     C           NXTDTL    TAG
     C           KEYDTL    READESFRDTLL1                 93
     C  N93                DO
     C                     ADD  1         CURCNT
     C                     GOTO NXTDTL
     C                     ENDDO
     C*
     C  N51                SETON                     51
     C                     ADD  1         RRN
18035C                     ADD  1         SCRCTR
     C*
     C                     WRITESCRN2
18035C           SCRCTR    CABGESCRNSZ    ENDSCR
     C*
     C*****                GOTO NXTREC
     C*
     C           NXTREC    TAG
17045C**N55                END
     C                     READ SFRCLS                   55
17045C                     ENDDO
18035C***                  ENDDO
     C*
     C           ENDSCR    TAG
     C                     Z-ADDRRN       SFSTRT
     C                     Z-ADDRRN       SAVRRN
     C*
     C                     ENDSR
     C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C** Retrieve Franchise School                                   **
     C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C           GETFRC    BEGSR
     C                     MOVEL*BLANKS   SCHNAM
     C                     SETOF                     99
     C           KEYS1     CHAINSFCSTR              N99
     C  N99                MOVELSFLOCD    SCHNAM
     C                     ENDSR                           PRTDTA
     C*
     C*****************************************************************
     C*O*+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++*
**
Please select by 'X' only !                                           1
Franchise ID must not be blank !                                      2
School/School must not be blank !                                     3
School/School not exist, please check !                               4
Franchise ID not exits, please check !                                5
Course Unit Code is not exist, please check !                         6
```

### B.3 SFC742FM.DSPF (display file, 130 lines)

```
     A*%%TS  SD  20150318  112607  TAYLH       REL-V7R1M0  5770-WDS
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
     A*%%TS  SD  20110818  134847  TEECH       REL-V6R1M0  5761-WDS
     A                                      KEEP
     A            SFCRSE         8A  O  8 21
     A            SDATE          8Y 0O  8 32EDTWRD('  /  /    ')
     A                                      COLOR(PNK)
     A            SEL            1A  B  8  2
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A  14                                  DSPATR(PR)
     A N14                                  COLOR(TRQ)
     A  14                                  COLOR(BLU)
     A                                      CHECK(ER)
     A            SFCSTI         4Y 0O  8 54EDTWRD('0 :  ')
     A            SFCCS#         6S 0H
     A            SFCCSD         8S 0H
     A            TNAME         14A  O  8 60COLOR(BLU)
     A            SFCDAY         1A  O  8 30COLOR(BLU)
     A            SFCGME         9S 0H
     A            SFCLOC         3Y 0O  8 17COLOR(RED)
     A                                      EDTCDE(Z)
     A            SFCLID         3Y 0O  8 13EDTCDE(Z)
     A            SFCCDT         8S 0H
     A            SFCCL#         8Y 0O  8  4EDTCDE(Z)
     A                                      COLOR(PNK)
     A            SFCETI         4S 0H
     A            SFCTTY         1A  H
     A            SFCTCH         5S 0H
     A            CURCNT         4Y 0O  8 77COLOR(GRN)
     A                                      DSPATR(HI)
     A                                      DSPATR(RI)
     A                                      EDTCDE(Z)
     A            SFCSTS         1A  O  8 75COLOR(PNK)
     A            ENDDTE         8Y 0O  8 43EDTWRD('  /  /    ')
     A                                      COLOR(YLW)
     A            SFCCED         8S 0H
     A*  91/05/17  12:51:06    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1                     SFLCTL(SCRN2)
     A*%%TS  SD  20150318  112607  TAYLH       REL-V7R1M0  5770-WDS
     A                                      SFLSIZ(0014)
     A                                      SFLPAG(0013)
     A                                      CF01
     A N55                                  ROLLUP(03)
     A                                      CHANGE(02)
     A                                      CF09
     A                                      KEEP
     A                                      BLINK
     A                                      OVERLAY
     A N50 51                               SFLDSP
     A N50                                  SFLDSPCTL
     A  50                                  SFLCLR
     A            SFSTRT         4S 0H      SFLRCDNBR
     A                                  1  2'SFC742'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 18'        Licensee Classes Search   -
     A                                            '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A                                      DSPATR(HI)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                  6  2'SelClass  Frch Sch Course  Day Sta-
     A                                      rt      Schedule  Start Teacher    -
     A                                        ClsCurr'
     A                                      COLOR(WHT)
     A                                  7  2'X  Number  ID  Num UnitCodeCodeDat-
     A                                      e       EndDate   Time  Name       -
     A                                        StsCount'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                  4  2'Franchise ID:'
     A                                      COLOR(WHT)
     A            FID            3Y 0B  4 16EDTCDE(Z)
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                      COLOR(YLW)
     A            FNAME         40A  O  4 20
     A                                  3 31'CrseUnitCode:'
     A                                      COLOR(WHT)
     A            CRSCDE         8A  B  3 45
     A  24                                  DSPATR(RI)
     A  24                                  DSPATR(PC)
     A                                  2  2'Start From:'
     A                                      DSPATR(HI)
     A                                      COLOR(GRN)
     A                                      DSPATR(RI)
     A            CRSU#          6Y 0O  3 54EDTCDE(Z)
     A                                      COLOR(RED)
     A                                  3 26'Or:'
     A                                      COLOR(WHT)
     A                                  3  2'ClassNumber:'
     A                                      COLOR(WHT)
     A            CLS#           8Y 0B  3 15EDTCDE(Z)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A*  91/05/17  12:36:34    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN3
     A*%%TS  SD  20110726  113345  TEECH       REL-V6R1M0  5761-WDS
     A                                      KEEP
     A            CTLSCR    R        O 22  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                 23  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 23 27'X = AddMonthlyClassCount'
     A                                      COLOR(PNK)
     A            ERROR         60A  O 21 10COLOR(RED)
     A                                 23 60'Cmd 09 = AddNewClass'
     A                                      COLOR(TRQ)
```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch prompt (col-7 comment rule included) | 2026-12-20 | Generated for S673 from staged sources (SFC742CL_Licensee_Monthly_Data_Entry); ASCII only, no rendered images; mermaid fenced blocks for all figures. Delivered as 4 markdown files (Business Rules Wiki, User Stories, ERD, Complete Functional Specification) in 05_OUTPUT\01_Music_School_Administration\673_Licensee_Monthly_Data_Entry\SFC742. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu S673 | SFC742CL | CALL | entry |
| SFC742CL | SGM580 | CALL | always, before the panel (user group SCH, MINLVL 1, PRGNM 'SFC742') |
| SGM580 | MENUPRF, SCHUSR, SCHUAL, SCHPAL, DATE10, SGM580FM | file CHAIN / CALL / EXFMT | inside the authorization check |
| SFC742CL | SFC742 | CALL | only when SGM580 returns CANCOD='OK' |
| SFC742 | MENUCTL | OPEN + CHAIN(rec 1) + CLOSE | start-up only |
| SFC742 | DAT508 | CALL | start-up (system date with century) |
| SFC742 | DAT507 | CALL | start-up once + 3 times per displayed row |
| SFC742 | SFCMST | file CHAIN | Franchise ID field not zero, every Enter |
| SFC742 | SFCSTR | file CHAIN | start-up (result unused) and whenever franchise and store are both non-zero |
| SFC742 | SGMCCUL1 | file CHAIN | CrseUnitCode field not blank, every Enter |
| SFC742 | SFRCLS | SETLL + READ | every list load / Roll-Up |
| SFC742 | SFRUAL | file CHAIN | once per candidate class row while loading |
| SFC742 | SFRDTLL1 | SETLL + READE loop | once per displayed row (ClsCurr count) |
| SFC742 | STCMST | file CHAIN | displayed row with class teacher type '1' |
| SFC742 | ECMMBR | file CHAIN | displayed row with any other teacher type |
| SFC742 | SFC738 | CALL | F9 (Cmd 09 = AddNewClass) -- **source not staged** |
| SFC742 | SFC741 | CALL | once per X-marked row on Enter -- **source not staged** |

No SBMJOB, no job-queue service (MENU16/MSGJOBQ) and no member services
(MBRGET/ADDMBR/ZAPMBR) appear anywhere in this module: the call matrix is
entirely in-job.

# SFC781 -- Generate Satellite Monthly Data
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

**Generate Satellite Monthly Data** (menu S684) is the first step of the
satellite franchise monthly-data cycle. The user enters a Satellite Id
range (From / To), a Generation Year/Month (YYYYMM) and an Item Year/Month
(YYYYMM); the panel pre-fills the month (current month, or next month on/
after the school's TeacherPayroll/Royalty Processing Day) and the id range
(first/last id of the user's satellite entitlement list), then validates
everything, including two duplicate-generation guards (SFLPRD "already
processed", SFRDTL "records already created"). On F7 (Cmd 07= Accept) the
panel returns to the controller, which **submits a batch job** --
`SBMJOB CMD(CALL PGM(SFC751) PARM(&FIDFRC &FIDTOC &YYMMC &ITMYMC))
JOB(SFC751)` -- and announces it with `MSGJOBQ('SFC751')`. The interactive
session ends; the data is created by the batch job.

**Batch job: YES -- submitted via SBMJOB.** This is the defining trait of
the module (unlike the in-job sibling S678/SFC753). The submitted program
**SFC751 is the shared monthly-data generation engine reused from the
licensee twin S672 (SFC752CL)**: the same program, same four text
parameters. SFC751 is **not staged** -- the data it creates and anything it
prints is "Unable to determine from source code."

The controller `SFC781CL` gates entry through the family authorization
program `SGM580` (group 'SCH', minimum level 1, **PRGNM 'SFC781'** -- exact
match with the program actually called, no cross-naming quirk) and places
no print override (none belongs to this module; any print attributes live
inside SFC751). A job-queue name is looked up from option value 8228 via
MENU16 into &JOBQ, but the SBMJOB carries no JOBQ parameter, so the
variable is dead and the job runs on the default batch queue.

The physical files SFCMST, SFRUAL, SGMTRD, SFLPRD, SFRDTL are not staged;
only their use from this program is documentable.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SFC781CL.CLP | 72 | Controller: SGM580 auth gate, MENU16 option lookup (dead result), SBMJOB of SFC751, MSGJOBQ |
| SFC781.RPG | 343 | Selection panel: date/defaults block, 16-rule validation, two duplicate guards, F1/F7 handling |
| SFC781FM.DSPF | 80 | Display file: SCRN1 (single record format) |

Column-7 audit ground truth (project rule: a line is a comment only if
column 7 is '*' or '-'): SFC781.RPG 343 lines, column-7 '*' = 72 comment
lines, column-7 '-' = 0. 34 non-ASCII bytes sit in the sequence-number
area (column 5) -- 31 x 0x9A on lines 1-11, 19, 21, 28, 33, 60, 61, 64,
132, 155, 179, 185, 204, 214, 231, 232, 251, 261, 273, 317, 319 (all on
column-7 '*' comment lines) and 3 x 0x98 on lines 122, 304, 322 (active
C-spec TAG lines with a debug mark in the sequence area). No active
statement is hidden and no active line is a comment. SFC781CL.CLP: 72
lines, 0 non-ASCII bytes. SFC781FM.DSPF: 80 lines, 0 non-ASCII bytes.
Appendix B normalizes the non-ASCII marks to '?'.

### 1.2 Scope

In scope: the authorization gate, the panel's defaults, its four inputs,
validation order and messages, the two duplicate guards, the F1/F7
contract, and the batch dispatch (SBMJOB/MSGJOBQ). Out of scope / not
traceable: SFC751 itself (the generation engine), the record structures of
SFCMST/SFRUAL/SGMTRD/SFLPRD/SFRDTL, and the definitions of several C-spec
fields missing from the staged I-spec -- where those internals matter this
document states: "Unable to determine from source code."

## 2. Program Overview

### 2.1 SFC781CL (CLP, controller, 72 lines)

1. Declares 25 variables (lines 7-32): `&PRGNM` carries the constant
   'SFC781' (line 13), `&MINLVL` is packed 1-digit value 1 (line 7),
   `&INNBR` 5-digit initial 0 (line 8). The four values and their text
   forms: &FIDFR/&FIDFRC, &FIDTO/&FIDTOC (3-digit), &YYMM/&YYMMC,
   &ITMYM/&ITMYMC (6-digit); &KEY1 2-char key slot; &JOBQ 10-char; and the
   six &CTLQ* variables for the MENU16 option call.
2. `RTVUSRPRF RTNUSRPRF(&ASUSR)` puts the signed-on profile into &ASUSR
   (line 37).
3. Authorization: `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR
   &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)` (lines 38-39) -- user group,
   AS/400 id, min access level, OUT JDA user id (into &INNBR), OUT access
   level, program name, cancel code, school-number slot, special-level
   slot.
4. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` (line 40).
5. `CALL PGM(SFC781) PARM(&INNBR &KEY1 &FIDFR &FIDTO &YYMM &ITMYM)`
   (lines 45-46) -- all four value slots enter as zero/blank.
6. `IF COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))` (line 48) -- F1 cancel
   ends the program with no job.
7. Batch path (lines 52-70): `CHGVAR &CTLQS VALUE(8228)`; `CALL PGM(MENU16)
   PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL)`; `CHGVAR &JOBQ
   VALUE(&CTLQAL)` (the queue name is captured but **never used**); the
   four values are converted to text; `SBMJOB CMD(CALL PGM(SFC751)
   PARM(&FIDFRC &FIDTOC &YYMMC &ITMYMC)) JOB(SFC751)`; `CALL PGM(MSGJOBQ)
   PARM('SFC751')`. END label: plain ENDPGM (line 72).

**Auth pattern: SGM580, PRGNM = 'SFC781'** -- identical to the program
actually called; no cross-naming quirk in this module (contrast the SGM664
family notes). **Batch job: yes** -- SBMJOB submits SFC751 (job name
SFC751, no JOBQ/INL/output parameters; default queue) and MSGJOBQ
('SFC751') is called afterwards.

### 2.2 SFC781 (OPM RPG, 343 lines)

| Aspect | Value |
|---|---|
| Files | SFC781FMCF (E WORKSTN, line 12 -- F-spec name as staged; the display file delivered is SFC781FM); MENUCTL (IF E); SFLPRD (IF E K); SGMTRD (IF E K); SFRDTL (IF E K); SFCMST (IF E K); SFRUAL (IF E K) -- all externally described |
| E-lists | ERR: 1 set, 20 elements x 60 chars (line 20); 16 messages initialized (staged O-spec lines 328-343) |
| SDS | *PROGRAM/QPROG, *PARMS/QPARMS, QJOBN (244-253), QUSER (254-263) -- all defined, none used |
| I-spec DS | YYMM1(1-6)/INYY1(1-4)/INMM1(5-6) -- defined, never used; TEMDAT(1-8)/TEMMM(1-6)/TEMDD(7-8) -- used for month-date construction. The C-spec additionally uses ERROR, CURDTE, CURYM, DAY, MTH, PDAY, XCENT, XDATE, SCDATE, TTIME, WFRDSC, WTODSC, ERRFDT, XYYMM, ZYYMM, XGFNAM, which are NOT defined in the staged I-spec (section 23.5) |
| *ENTRY PLIST | INNUMB 50, CMDKEY 2, WFIDFR 30, WFIDTO 30, YYMM 60, ITMYM 60 (lines 39-45) -- the controller's six parameters |
| Key lists | KUAL1 = KLIST(INNUMB, WFIDFR); KUAL2 = KLIST(INNUMB, WFIDTO) (lines 47-53) -- (user number, satellite id) probe pairs for SFRUAL |
| Start-up | CHAIN MENUCTL record 1 (line 55, indicator 99 unchecked); XGFNAM blank/copy from CTLNAM (lines 57-58); date block: CALL DATGET PARM 0 QDATE (line 62), CALL DAT508 -> SCDATE (line 67), TIME TTIME (line 69), CALL DAT507 DMY-to-YMD -> CURDTE (lines 71-76), CURYM = YYMM part, DAY = day-of-month (lines 78-79); CHAIN SGMTRD on CURYM (line 81) -> PDAY = SGMPRD or ERR,10 (lines 82-87); YYMM = CURYM (line 89); month roll if DAY >= PDAY with +1 and +88 year rollover (lines 91-97); zero/blank From-To defaults (lines 99-102); if INNUMB <> 0: SETLL/READ SFRUAL walk -> From = first SFULID, To = last (lines 103-112); SFCMST chains -> WFRDSC/WTODSC names (lines 116-119) |
| Panel loop | START TAG; EXFMT SCRN1 (lines 122-123); MOVEA '0000000' *IN,21 (line 124); blank ERROR (line 125); F1: KA -> CMDKEY 'KA' GOTO END (lines 127-130); validations V1-V16 per section 6; NKG GOTO START (line 318); F7: CMDKEY 'KG' (line 320) |
| Exit | END TAG SETON LR (lines 322-323) |

### 2.3 SFC781FM.DSPF (80 lines)

One record format `SCRN1`: 24x80 *DS3, CHGINPDFT, MSGLOC(24), PRINT (screen
print key), ROLLUP(88)/ROLLDOWN(89) (lines 5-10); function keys CF07 and
CF01 enabled, KEEP (lines 15-17). Header: CTLCTR caption from MENUCTL
(1,18 reverse image, line 20); program id literal 'SFC781' (2,2 white,
line 18); fixed title literal "Generate Monthly Data For Satellite" at
(2,18), DDS lines 23-24 (one literal spanning two DDS lines), reverse
image white; "Date:" + SCDATE 8Y 0 output with
EDTWRD('  /  /    ') (1,71 yellow highlighted, lines 30-38); "Time:" +
TIME built-in (2,71 yellow, lines 32-34). Body: "Generate Data For :"
(5,4); "Satellite Id From..:" (7,4) + WFIDFR 3Y 0 (7,25, EDTCDE(Z), TRQ,
RI+PC on 22) + WFRDSC 40A output (7,33, line 63); "Satellite Id To....:"
(9,4) + WFIDTO 3Y 0 (9,25, EDTCDE(Z), TRQ, RI+PC on 23) + WTODSC 40A
(9,33); "Generate Year/Month:" (12,4) + "(yyyymm)" (12,33) + YYMM 6Y 0
(12,25, EDTCDE(Z), TRQ, RI+PC on 21); "For Item Year/Month:" (14,4) +
"(yyyymm)" (14,33) + ITMYM 6Y 0 (14,25, EDTCDE(Z), TRQ, RI+PC on 24).
Footer: ERROR 60A red (20,11, line 41); CTLSCR caption from MENUCTL
(21,2 underline, line 27); "Cmd 01= Return" (22,2 white, line 39); "Cmd
07= Accept" (22,65 red, line 57). Legacy note: "Cmd 01"/"Cmd 07" map to
F1/F7 (*INKA/*INGK).

## 3. Functional Specification

### 3.1 What the module does (business language)

- Starts the satellite franchise monthly-data cycle for a range of
  satellite outlets and one generation month, carrying one item month.
- Pre-fills the screen with the business-correct month (current, or next
  on/after the school's processing day) and the user's authorized satellite
  range.
- Guarantees before dispatch: ids present, authorized for this user, valid
  in the satellite master (names echoed); To >= From; both months real
  calendar months inside the configured year range; Item month not after
  Generation month; the month not already processed (SFLPRD) and not
  already carrying created records (SFRDTL) for any satellite in the range.
- Dispatches the generation as a detached batch job (SFC751) and frees the
  terminal.

### 3.2 Inputs (panel fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| Satellite Id From | WFIDFR | 3Y 0 EDTCDE(Z) | yes | BR-06 (V1-V3) |
| Satellite Id To | WFIDTO | 3Y 0 EDTCDE(Z) | yes | BR-07, BR-08 (V4-V7) |
| Generate Year/Month | YYMM | 6Y 0 EDTCDE(Z) yyyymm | yes (pre-filled) | BR-02, BR-09, BR-10, BR-13, BR-14 (V8-V10, V15, V16) |
| For Item Year/Month | ITMYM | 6Y 0 EDTCDE(Z) yyyymm | yes | BR-11, BR-12, BR-14 (V11-V14, V16) |

### 3.3 Processing (accept path)

With all checks passed, F7 sets CMDKEY 'KG' and the panel returns
(BR-15). The controller looks up option 8228 (result unused), converts the
four values to text and submits the batch job: `SBMJOB CMD(CALL PGM(SFC751)
PARM(&FIDFRC &FIDTOC &YYMMC &ITMYMC)) JOB(SFC751)`, then
`CALL PGM(MSGJOBQ) PARM('SFC751')` (BR-16). One accepted request per
invocation; the screen does not return after accept. What SFC751 does with
the values: "Unable to determine from source code." (not staged).

### 3.4 Outputs

- One submitted batch job (job name SFC751, default queue). Its data
  creation and any print output: "Unable to determine from source code."
- No database writes by this module; no work files; no print override.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S684 (menu number not confirmed from source) | entry |
| Controller | SFC781CL | SGM580 auth + MENU16 lookup + SBMJOB/MSGJOBQ |
| Presentation | SFC781FM.SCRN1 | single form, KEEP, PRINT, CF01/CF07 |
| Application logic | SFC781.RPG | defaults, validation, duplicate guards, F1/F7 |
| Data access | SGMTRD/SFRUAL/SFCMST/SFLPRD/SFRDTL/MENUCTL (read-only) | no writes |
| Services | SGM580 (auth), DATGET, DAT508, DAT507, SGM525, DAT506 (dates), MENU16 (option) | family utilities |
| Report/generation engine | SFC751 (batch, shared with S672) | NOT STAGED |

## 5. Process Flow

```mermaid
flowchart TD
  A[Menu S684] --> B[SFC781CL RTVUSRPRF]
  B --> C{SGM580 returns OK}
  C -->|no| Z1[ENDPGM silent exit]
  C -->|yes| D[CALL SFC781 with user number and zeroed values]
  D --> E[Startup: MENUCTL rec1, date block, SGMTRD processing day]
  E -->|SGMTRD missing| M0[ERR,10 screen, only F1 exits]
  E --> F[Defaults: month roll by day vs processing day, SFRUAL id range, SFCMST names]
  M0 --> G[EXFMT SCRN1]
  F --> G
  G -->|F1 Cmd 01| Z2[CMDKEY KA, return, ENDPGM no job]
  G --> H{Validation chain V1 to V16}
  H -->|any failure| M[ERROR message, indicator, redraw]
  M --> G
  H -->|all pass| I{F7 Cmd 07}
  I -->|other key| G
  I -->|F7| J[CMDKEY KG, return to controller]
  J --> K[MENU16 option 8228, result unused]
  K --> L[SBMJOB CALL SFC751 four text params, job name SFC751]
  L --> N[MSGJOBQ SFC751, ENDPGM]
  L --> P[Batch job SFC751 runs detached, content not staged]
```

Figure 1 -- process flow (render separately).

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | CLP: &CANCOD *NE 'OK' after SGM580 | GOTO END -- no screen, no job | CLP 38-40, 72 |
| D2 | CLP: &KEY1 = 'KA' after SFC781 returns | GOTO END -- F1 cancel, no job | CLP 48 |
| D3 | RPG start-up: SGMTRD chain error (ind 87) | ERR,10 + indicator 21, jump to screen | RPG 81-87 |
| D4 | RPG: *INKA (F1) on | CMDKEY 'KA', GOTO END (SETON LR) | RPG 127-130, 322-323 |
| D5 | WFIDFR = 0 | ERR,11 + indicator 22, redraw | RPG 134-137 |
| D6 | (INNUMB, WFIDFR) not in SFRUAL (ind 98) | ERR,14 + indicator 22, redraw | RPG 139-143 |
| D7 | WFIDFR not in SFCMST (ind 98) | blank WFRDSC, ERR,13 + indicator 22, redraw | RPG 145-152 |
| D8 | WFIDTO = 0 | ERR,12 + indicator 23, redraw | RPG 157-160 |
| D9 | (INNUMB, WFIDTO) not in SFRUAL (ind 98) | ERR,14 + indicator 23, redraw | RPG 162-166 |
| D10 | WFIDTO not in SFCMST (ind 98) | blank WTODSC, ERR,13 + indicator 23, redraw | RPG 169-176 |
| D11 | WFIDTO < WFIDFR | ERR,15 + indicators 21 and 23, redraw | RPG 180-184 |
| D12 | YYMM = 0 | ERR,1 + indicator 21, redraw | RPG 186-189 |
| D13 | SGM525 says generation month invalid | ERR,6 + indicator 21, redraw | RPG 191-213 |
| D14 | DAT506 says generation year out of range | DAT506 text in ERROR + indicator 21, redraw | RPG 215-223 |
| D15 | (future check YYMM > CURYM) | commented out since 220617 -- no decision | RPG 226-230 |
| D16 | ITMYM = 0 | ERR,1 + indicator 24, redraw | RPG 233-236 |
| D17 | SGM525 says item month invalid | ERR,6 + indicator 24, redraw | RPG 238-260 |
| D18 | DAT506 says item year out of range | DAT506 text in ERROR + indicator 24, redraw | RPG 262-270 |
| D19 | ITMYM > YYMM | ERR,16 + indicators 21 and 24, redraw | RPG 274-278 |
| D20 | SFLPRD scan finds SFLLID in From..To for YYMM (ind 11) | ERR,8 + indicator 21, redraw | RPG 284-300 |
| D21 | SFRDTL scan finds SFRLID in From..To with SFRAYM = ITMYM | ERR,9 + indicator 21, redraw | RPG 303-316 |
| D22 | *INGK (F7) not on | GOTO START (redraw) | RPG 318 |
| D23 | F7 with everything valid | CMDKEY 'KG', END (LR on) | RPG 320-323 |

Indicator map: 21 = Generate Year/Mth error (also the To<From pair with 23,
the Item>Gen pair with 24, and both duplicate guards); 22 = Satellite Id
From error; 23 = Satellite Id To error; 24 = Item Year/Mth error. All four
drive DSPATR(RI)+DSPATR(PC) on their field in the DSPF. Result/file
indicators: 87 = SGMTRD chain error, 96/98 = SFRDTL/SFLPRD read end-of-
file, 99 = MENUCTL chain (unchecked). `MOVEA '0000000' *IN,21` clears
indicators 21-27 after every EXFMT (line 124). Function keys: *INKA = F1,
*INGK = F7 (the screen's "Cmd 01"/"Cmd 07" legends); only CF01/CF07 are
enabled on the format.

## 7. State Transitions

The module keeps no persistent state of its own: nothing is written, and
the only durable effect is the submitted job. Lifecycle of one invocation:
AUTH (SGM580 'OK' or abort) -> START-UP (date block, processing-day roll,
id-range pre-fill; SGMTRD miss traps the user on the ERR,10 screen with
only F1 to leave) -> PANEL loop (screen repeatedly revalidated/re-
displayed; indicators 21-27 are the only intra-session state and are reset
every pass) -> either F1-exit (CMDKEY 'KA', controller ends) or VALID +
F7 (CMDKEY 'KG', controller submits SFC751 and ends). The batch job's own
state machine lives inside the unstaged SFC751: "Unable to determine from
source code."

## 8. Business Rules

# Generate Satellite Monthly Data
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S684 | Primary Program: SFC781 | Controller: SFC781CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Generate
Satellite Monthly Data** module (menu S684). The module is a selection screen
for the satellite franchise monthly-data pipeline: the user names a range of
Satellite outlet ids (From / To), a Generation Year/Month (YYYYMM) and an Item
Year/Month (YYYYMM), and presses F7 (screen legend "Cmd 07= Accept"). On accept
the controller submits a **batch job** that runs the shared monthly-data
generation engine **SFC751** with the four values; SFC751 is the same batch
program used by the licensee twin module S672 (SFC752CL). SFC751 is **not
staged**: what the batch job itself does to the data is "Unable to determine
from source code." What this module governs is the authorization gate, the
selection screen, the smart defaults, all validation, the two
already-generated/already-processed guards, and the batch dispatch.

The content is derived strictly from the staged source:

- `SFC781CL.CLP` (controller, 72 lines)
- `SFC781.RPG` (selection panel, 343 lines)
- `SFC781FM.DSPF` (display file, 80 lines, 1 record format: SCRN1)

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
Yamaha. Each month the school's satellite class/royalty data must be generated
before it can be keyed in (S685 "Satellite Monthly Data Entry"), processed
(S686 "Process Satellite Monthly Data") and checked (S675 and siblings). This
module is the first step of that monthly cycle for the satellite franchise:
"Generate Monthly Data For Satellite".

The screen collects four values (SFC781FM.DSPF):

- **Satellite Id From** (3-digit, zoned display) with the outlet's name echoed
  beside it;
- **Satellite Id To** (3-digit, zoned) with its name echoed;
- **Generate Year/Month** (6-digit, legend "(yyyymm)");
- **For Item Year/Month** (6-digit, legend "(yyyymm)").

The panel pre-fills the screen before the first display:

- the Generate Year/Month defaults to the **current month**, or the **next
  month** when today's day-of-month is on/after the school's
  TeacherPayroll/Royalty Processing Day (SGMTRD field SGMPRD) -- so a run done
  after the processing day targets the month just completed;
- when the user has an internal user number (school context), the From/To
  ids default to the first and last satellite id of the user's authorized
  satellite list (SFRUAL), with the two outlet names filled in.

Before F7 is allowed to dispatch, every value is re-validated (id range
present and authorized, ids valid, To >= From, both months real calendar
months inside the configured year range, Item month not after Generation
month, and neither "already processed" (SFLPRD) nor "records already created"
(SFRDTL) for the chosen month and id range).

Because the check for a future generation month was switched off in June 2017
("Allow to generate future month", change mark 220617), a user may generate a
month later than the current one -- the year range check (DAT506) is the only
remaining ceiling.

On F7 the interactive job returns control to the controller, which submits the
batch job (SBMJOB, job name SFC751) calling SFC751 with the four values as
text, and then calls MSGJOBQ('SFC751') to announce the job. The user's
terminal is free while the batch runs; the generated data is produced inside
SFC751 -- "Unable to determine from source code." (program not staged).

Function keys: F1 exits without submitting anything ("Cmd 01= Return"); F7
accepts and submits ("Cmd 07= Accept", shown in red). Only CF01 and CF07 are
enabled on the format.

## 2. How to Access This Module

The module is reached from the Licensee/Satellite menu as option **S684**
(exact menu number and menu file: Unable to determine from source code.). The
menu calls the controller `SFC781CL`, which authorises the user and then runs
the panel `SFC781`.

**Authorization call.** `SFC781CL` retrieves the signed-on profile
(`RTVUSRPRF RTNUSRPRF(&ASUSR)`, line 37) and calls the family gate:
`CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD
&STRNUM &SPELVL)` (lines 38-39) with user group `SCH`, minimum access level 1
(&MINLVL = 1, line 7) and `&PRGNM = 'SFC781'` (line 13) -- the program name
matches the called program exactly (no cross-naming quirk). If the returned
cancel code is not 'OK' the controller ends without showing anything (line 40;
END at line 72). This follows the standard SGM580 pattern of the family
(compare S678/SFC753); GETUSR is not used here.

**Batch dispatch.** After the panel returns a key other than 'KA' (F1 cancel),
the controller looks up option value 8228 through MENU16 into a job-queue
variable (lines 52-57 -- see BR-16), converts the four values to text, then
`SBMJOB CMD(CALL PGM(SFC751) PARM(&FIDFRC &FIDTOC &YYMMC &ITMYMC))
JOB(SFC751)` (lines 67-68) and `CALL PGM(MSGJOBQ) PARM('SFC751')` (line 70).

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a franchise administration user, I want to generate the monthly
  data for a range of satellite outlets for one month.
- **US-02** As a user, I want to name an Item month that is not later than the
  Generation month.
- **US-03** As a user, I want precise, field-highlighting error messages.
- **US-04** As a user, I want the satellite names echoed beside the ids I type.
- **US-05** As a user, I want the system to stop me re-generating a month that
  is already processed or already has records.
- **US-06** As a user, I want sensible defaults: next month after the
  processing day, and my full authorized satellite range.
- **US-07** As a security administrator, only authorized users may reach this
  screen, and only ids the user may access may be generated.
- **US-08** As a user, I want the heavy work to run as a background batch job
  so my terminal is freed.
- **US-09** As a user, F1 must let me leave without submitting anything.

## 4. Business Rules

### BR-01 -- Entry is gated by the school-user authorization check
The controller calls `SGM580` (class 'SCH', minimum level 1, `PRGNM 'SFC781'`)
before anything else; any reply other than cancel code 'OK' ends the
controller immediately (SFC781CL.CLP lines 7, 13, 37-40, 72). SGM580 (staged)
validates the signed-on profile against MENUPRF, SCHUSR, SCHUAL and the
program access level of PRGNM in SCHPAL. &INNBR (5-digit, initial 0, line 8)
is the slot SGM580 returns the internal JDA user number in, and it is passed
on to the panel as INNUMB.

### BR-02 -- The generation month defaults to the current month, or next month on/after the processing day
At start-up the panel builds the system date with century (DATGET -> DAT508
-> DAT507 DMY-to-YMD), yielding CURDTE (YYYYMMDD); CURYM = first 6 digits
(YYMM), DAY = day-of-month (SFC781.RPG lines 62-79). It then chains the
school monthly master record `SGMTRD` on CURYM (line 81): on a hit, PDAY =
SGMPRD, the TeacherPayroll/Royalty Processing Day (line 82); on a miss the
panel shows ERR,10 "TeacherPayroll/Royalty Processing Day not being set up !"
with indicator 21 and jumps to the screen (lines 83-87) -- this probe happens
once, before the panel loop, so if the record is missing the user only has
F1 to leave. Finally the Generate Year/Month field is pre-filled:
`Z-ADD CURYM YYMM` (line 89); if DAY >= PDAY the value is rolled forward one
month (YYMM + 1; if the month part then exceeds 12, YYMM + 88 rolls the year,
lines 91-97). So a run on/after the processing day targets the month just
completed; a run before it targets the current month.

### BR-03 -- The satellite id range is pre-filled from the user's authorized list
When INNUMB (the internal user number from SGM580) is non-zero (line 103),
the panel SETLL/READs `SFRUAL` from the user's position and walks the file to
end-of-file (lines 104-112): the first satellite id seen (field SFULID)
becomes WFIDFR (From) and every following id overwrites WFIDTO (To), so the
range defaults to the first and last authorized satellite id in file order
from the SETLL point. The two names are then echoed: CHAIN `SFCMST` on
WFIDFR / WFIDTO loads SFFRDS into WFRDSC / WTODSC when found (lines
116-119). The SFRUAL key layout is not staged; the SETLL factor being the
5-digit user number indicates the key starts with it -- full key: Unable to
determine from source code.

### BR-04 -- The panel collects exactly four inputs
SCRN1 (SFC781FM.DSPF) prompts: Satellite Id From `WFIDFR` 3-digit zoned
EDTCDE(Z) (lines 45-51) with name field WFRDSC 40A output (line 63);
Satellite Id To `WFIDTO` 3-digit zoned (lines 64-68) with name WTODSC 40A
(line 69); Generate Year/Month `YYMM` 6-digit zoned (lines 52-56) with legend
"(yyyymm)" (line 59); For Item Year/Month `ITMYM` 6-digit zoned (lines 76-80)
with legend "(yyyymm)" (line 74). Legends: "Cmd 01= Return" (line 39) and
"Cmd 07= Accept" (line 57, red). The From/To fields start at 0 and the names
start blank (SFC781.RPG lines 99-102).

### BR-05 -- F1 (Cmd 01 = Return) cancels without submitting
After every screen read the first branch is the F1 indicator (*INKA, factor
KA): CMDKEY is set to 'KA' and the panel returns (SFC781.RPG lines 127-130).
The controller then ends the program without submitting any job
(SFC781CL.CLP line 48). F1 is not blocked by pending validation errors.

### BR-06 -- Satellite Id From is mandatory, authorized and valid
Blank WFRDSC is cleared, then: WFIDFR = 0 gives ERR,11 "Satellite Id From
must be entered." (indicator 22); otherwise the (user number, From id) pair
must CHAIN in `SFRUAL` -- a miss gives ERR,14 "You are not authorised to
access this Id.Pls check." (indicator 22); and the id must CHAIN in `SFCMST`
-- a miss blanks the name and gives ERR,13 "Satellite Id not valid Id."
(indicator 22). On a SFCMST hit the 40-character name SFFRDS is displayed
beside the field (SFC781.RPG lines 133-153).

### BR-07 -- Satellite Id To is mandatory, authorized and valid
Same triple of checks for To: WFIDTO = 0 gives ERR,12 "Satellite Id To must
be entered." (indicator 23); SFRUAL miss gives ERR,14 (indicator 23); SFCMST
miss blanks the name and gives ERR,13 (indicator 23); on a hit WTODSC shows
the name (lines 156-177).

### BR-08 -- To must be greater than or equal to From
If WFIDTO < WFIDFR the panel gives ERR,15 with both From and To highlighted
(indicators 21+23, SETON 2223, lines 180-184). The stored message text reads
"Satellite Id To must >= Satellite Id To." -- a typo in the message itself
(the check is To vs From); the text is preserved verbatim in section 10.

### BR-09 -- Generate Year/Month must be a real month inside the allowed year range
YYMM = 0 gives ERR,1 "Yr/Mth cannot be blank." (indicator 21, lines 186-189).
Otherwise the value is turned into a first-of-month DDMMYYYY date (month part
of YYMM, day forced to 01, YMD to DMY via DAT507, lines 191-202) and checked
twice: `SGM525` (staged: calendar validity check) returns 'Y' for an invalid
date -> ERR,6 "Year/Month must be in YYYYMM format." (indicator 21, lines
205-213); `DAT506` (staged: year-range check against the option table)
returns 'Y' -> the panel re-displays with the DAT506 message in the ERROR
line (indicator 21, lines 215-223). DAT506's message is "Year MUST be within
{from} and {to}." with the bounds read from option keys 9911/9912.

### BR-10 -- Future months are allowed (check switched off 22/06/2017)
The original guard "YYMM > CURYM -> ERR,7 'Year/Month must not be FUTURE
month !'" is present in the source but fully commented out with change marks
22067C*** and | markers (SFC781.RPG lines 226-230; column-7 '*' on every one
of these lines, so none is active). The RPG header change log carries
"220617 TAYLH Allow to generate future month" (line 10). ERR,7 therefore
remains a dead message.

### BR-11 -- Item Year/Month must be a real month inside the allowed year range
ITMYM = 0 gives ERR,1 (indicator 24, lines 233-236). Otherwise the identical
SGM525 check gives ERR,6 on failure (indicator 24, lines 252-260) and the
identical DAT506 year-range check re-displays with its message (indicator 24,
lines 262-270).

### BR-12 -- Item month may not be after the Generation month
If ITMYM > YYMM the panel gives ERR,16 "Item Yr/Mth cannot be > Generation
Yr/Mth." with both months highlighted (indicators 21+24, SETON 2124, lines
274-278).

### BR-13 -- A month already processed in the range is refused
The panel SETLLs `SFLPRD` at the Generation month and scans forward; if any
record's satellite id (SFLLID) falls inside the From..To range, indicator 11
is set and the scan stops (lines 284-293). Indicator 11 then gives ERR,8
"Satellite Yr/Mth data had already processed, please check !" (indicator 21,
lines 296-300). The earlier single-CHAIN variant (lines 281-282) is
commented out -- superseded by the range scan.

### BR-14 -- A month whose royalty detail records already exist is refused
The panel SETLLs `SFRDTL` at the Generation month and scans forward (tag
NXTDTL, lines 303-316); if any record's satellite id (SFRLID) is inside
From..To AND its item year/month (SFRAYM) equals ITMYM, the panel gives
ERR,9 "Records for the Year/Month had been created, pls check !" (indicator
21) and returns to the screen. The earlier CHAIN variant (line 302) is
commented out. Both guards (BR-13, BR-14) run on every key pass that reaches
them, not only on F7.

### BR-15 -- F7 (Cmd 07 = Accept) is the only key that dispatches
After all validations pass, `NKG GOTO START` (line 318) re-displays the panel
unless F7 (*INGK) is on. On F7 the panel sets CMDKEY = 'KG' (line 320) and
reaches the END tag (LR on, lines 322-323): one accepted run terminates the
panel -- there is no panel loop after accept. Only CF01/CF07 are enabled on
the format, so no other function key has a distinct path; plain Enter simply
re-validates and redraws.

### BR-16 -- Accept submits a batch job (SFC751) and announces it
When the panel returns CMDKEY other than 'KA', the controller: (a) sets
&CTLQS = 8228 and calls `MENU16` with the standard CTLQ parameter set,
receiving the configured value in &CTLQAL, which is copied to &JOBQ (lines
52-57); (b) converts the four values to text; (c) submits
`SBMJOB CMD(CALL PGM(SFC751) PARM(&FIDFRC &FIDTOC &YYMMC &ITMYMC))
JOB(SFC751)` (lines 67-68); (d) calls `MSGJOBQ` with 'SFC751' (line 70).
Two notes: the SBMJOB carries **no JOBQ parameter**, so &JOBQ (the MENU16
result) is a dead variable and the job goes to the default batch queue
(QSYSNOMAX); and SFC751 is the **same batch engine reused from the licensee
twin S672** (SFC752CL) -- it is not staged, so the data the job creates and
its printed output are "Unable to determine from source code." There is no
OVRPRTF in this controller: any print attributes belong to SFC751.

### BR-17 -- Screen identity comes from MENUCTL plus fixed literals
Record 1 of `MENUCTL` is chained at start-up (SFC781.RPG line 55); its
CTLCTR caption prints top-of-screen (DSPF line 20, reverse image) and
CTLSCR prints the bottom control line (line 27, underline). The program id
literal 'SFC781' (line 18, at 2,2) and the fixed title "Generate Monthly
Data For Satellite" (at 2,18, DDS lines 23-24, reverse image) are
hard-coded; the
header also shows the system date with century SCDATE as DD/MM/YYYY (line 36,
yellow, highlighted) and a live clock TIME (line 34, yellow). The DSPF stamp
is 20150608 TAYLH (line 1).

### BR-18 -- Error line and error-field housekeeping
A 60-character red ERROR line at row 20 carries the message (DSPF line 41;
MSGLOC(24) at line 7). After each screen read the panel blanks ERROR and
resets indicators 21-27 with `MOVEA '0000000' *IN,21` (SFC781.RPG lines
124-125). Each validated field carries DSPATR(RI)+DSPATR(PC) under its own
error indicator: 21 = Generate Year/Month, 22 = Satellite Id From, 23 =
Satellite Id To, 24 = Item Year/Month.

### BR-19 -- All files used here are read-only
Every file in the F-spec is `IF` (input, externally described): SFC781FM (the
screen, WORKSTN), MENUCTL, SFLPRD, SGMTRD, SFRDTL, SFCMST, SFRUAL (SFC781.RPG
lines 12-18). The module writes no database records; the only durable effect
is the submitted batch job, whose writes happen inside the unstaged SFC751.

## 5. Process Flow

1. Menu option S684 calls `SFC781CL`: RTVUSRPRF -> SGM580 auth gate (SCH,
   level 1, PRGNM SFC781); not 'OK' -> exit.
2. `CALL SFC781` with (user number, key, from id 0, to id 0, month 0, item
   month 0).
3. `SFC781` start-up: CHAIN MENUCTL record 1; date block (DATGET/DAT508/
   DAT507) -> CURDTE/CURYM/DAY; CHAIN SGMTRD -> PDAY (or ERR,10); pre-fill
   Generate month (current, or next when DAY >= PDAY); if user number <> 0
   walk SFRUAL -> From/To defaults and SFCMST names.
4. Panel loop (SCRN1): F1 -> CMDKEY 'KA' -> return (controller ends, no
   job). Else validate in order: From present (ERR,11), From authorized
   (ERR,14), From valid (ERR,13, else name), To present (ERR,12), To
   authorized (ERR,14), To valid (ERR,13, else name), To >= From (ERR,15),
   Generation month present (ERR,1) / calendar (ERR,6) / year range
   (DAT506), Item month present (ERR,1) / calendar (ERR,6) / year range
   (DAT506), Item <= Generation (ERR,16), already processed in SFLPRD
   (ERR,8), records already created in SFRDTL (ERR,9); any failure -> ERROR
   line + indicator + re-display.
5. Valid screen + F7 -> CMDKEY 'KG' -> return. Controller: MENU16 option
   8228 (queue name, unused), SBMJOB CALL SFC751 (four text params, job
   name SFC751), MSGJOBQ('SFC751') -> ENDPGM.

```mermaid
flowchart TD
  A[Menu S684] --> B[SFC781CL RTVUSRPRF]
  B --> C{SGM580 auth OK}
  C -->|no| Z1[ENDPGM silent exit]
  C -->|yes| D[CALL SFC781 panel]
  D --> E[Startup: MENUCTL, date block, SGMTRD processing day]
  E -->|SGMTRD missing| M0[ERR,10 screen, only F1 exits]
  E --> F[Defaults: month roll, SFRUAL id range, SFCMST names]
  M0 --> G[EXFMT SCRN1]
  F --> G
  G -->|F1 Cmd 01| Z2[CMDKEY KA, return, no job]
  G --> H{Validation chain}
  H -->|any failure| M[ERROR line plus field highlight, redraw]
  M --> G
  H -->|all pass| I{F7 Cmd 07}
  I -->|other key| G
  I -->|F7| J[CMDKEY KG, return to controller]
  J --> K[MENU16 option 8228, result unused]
  K --> L[SBMJOB CALL SFC751 with 4 text params]
  L --> N[MSGJOBQ SFC751, ENDPGM]
  L --> P[Batch job SFC751 runs detached, content not staged]
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | Satellite Id From | must not be zero | ERR,11 / 22 |
| V2 | Satellite Id From | must exist in SFRUAL for this user | ERR,14 / 22 |
| V3 | Satellite Id From | must exist in SFCMST | ERR,13 / 22 |
| V4 | Satellite Id To | must not be zero | ERR,12 / 23 |
| V5 | Satellite Id To | must exist in SFRUAL for this user | ERR,14 / 23 |
| V6 | Satellite Id To | must exist in SFCMST | ERR,13 / 23 |
| V7 | To vs From | To must be >= From | ERR,15 / 21+23 |
| V8 | Generate Yr/Mth | must not be zero | ERR,1 / 21 |
| V9 | Generate Yr/Mth | must be a real calendar month (SGM525) | ERR,6 / 21 |
| V10 | Generate Yr/Mth | year within option-table range (DAT506) | DAT506 text / 21 |
| V11 | Item Yr/Mth | must not be zero | ERR,1 / 24 |
| V12 | Item Yr/Mth | must be a real calendar month (SGM525) | ERR,6 / 24 |
| V13 | Item Yr/Mth | year within option-table range (DAT506) | DAT506 text / 24 |
| V14 | Item vs Generation | Item must not be after Generation | ERR,16 / 21+24 |
| V15 | Generate month | no processed rows in SFLPRD for any id in range | ERR,8 / 21 |
| V16 | Generate month | no SFRDTL rows for any id in range with item month = Item Yr/Mth | ERR,9 / 21 |

Order of execution is V1, V2, V3, V4, V5, V6, V7, V8, V9, V10, V11, V12,
V13, V14, V15, V16 (SFC781.RPG lines 133-316); the first failure
short-circuits via GOTO START. The former future-month check (V-old: YYMM >
CURYM, ERR,7) is commented out (BR-10). V15 and V16 run on every key pass
that reaches them, not only on F7.

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Satellite outlet master | SFCMST (PF, keyed; DDS not staged) | Existence check of From/To ids; name SFFRDS shown on screen |
| Satellite id entitlement list | SFRUAL (PF, keyed; DDS not staged) | Per-user authorized satellite ids; From/To pre-fill and the "not authorised" check |
| School monthly master | SGMTRD (PF, keyed on current YYMM; DDS not staged) | SGMPRD processing day drives the month-roll default |
| Satellite monthly data (processed) | SFLPRD (PF, keyed with YYMM leading; DDS not staged) | "Already processed" guard (BR-13) |
| Satellite royalty detail | SFRDTL (PF, keyed with YYMM leading; DDS not staged) | "Records already created" guard (BR-14); fields SFRLID, SFRAYM |
| Menu control | MENUCTL (PF) | Record 1: CTLCTR/CTLSCR screen captions |
| User authorization | MENUPRF, SCHUSR, SCHUAL, SCHPAL (read inside SGM580) | Entry gate decision |
| Batch request | (no physical file -- 4 text parameters handed to SFC751 by SBMJOB) | The one accepted run |
| Screen file | SFC781FM | SCRN1 (DSPF) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SGM580 | In-program CALL (from CLP) | School-user authorization gate (class SCH, min level 1, PRGNM SFC781) |
| DATGET | Out (CALL from RPG) | System date QDATE for the header date block |
| DAT508 | Out (CALL from RPG) | Century-inclusive system date (DDMMYYYY) for SCDATE |
| DAT507 | Out (CALL from RPG) | DMY/YMD date conversion (start-up and per-pass month checks) |
| SGM525 | Out (CALL from RPG) | Calendar validity of a DDMMYYYY date (returns 'Y' when invalid) |
| DAT506 | Out (CALL from RPG) | Year-range check against option keys 9911/9912; supplies its own message text |
| MENU16 | Out (CALL from CLP) | Option value 8228 -> &CTLQAL/&JOBQ (declared and set, but never used by the SBMJOB) |
| SFC751 | Out (SBMJOB from CLP, batch) | Shared monthly-data generation engine (licensee twin S672 reuses it); **source not staged** |
| MSGJOBQ | Out (CALL from CLP) | Announce/track the submitted job 'SFC751' |
| SGMTRD, SFRUAL, SFCMST, SFLPRD, SFRDTL, MENUCTL | File reads (RPG) | Defaults, validation guards, captions |

## 9. Security and Authorization

- **Controller-level gate**: SGM580 with user group 'SCH', minimum access
  level 1, program name 'SFC781' (exact match with the program actually
  called -- no PRGNM cross-naming quirk in this module). Cancel code not
  'OK' -> the controller exits with no screen and no batch job
  (SFC781CL.CLP lines 37-40).
- SGM580 (staged) resolves the signed-on profile in MENUPRF, checks
  SCHUSR/SCHUAL for the user's access level and SCHPAL for the program
  access level of 'SFC781'.
- **Per-id entitlement check in the panel**: unlike S678/SFC753, this panel
  additionally checks that BOTH the From and the To id exist in SFRUAL for
  the user's internal number (ERR,14 "You are not authorised to access this
  Id.Pls check."). Note this only proves each endpoint is entitled, not that
  every id between From and To is entitled -- the range itself is not
  re-checked per id (Known Gaps 5).
- The internal user number returned by SGM580 flows &INNBR -> INNUMB and is
  used (BR-03, V2/V5) -- unlike SFC753 where the hand-off was dead.

## 10. Error Messages

| Ref | Text (verbatim from the ERR E-list) | Triggered |
|---|---|---|
| ERR,1 | Yr/Mth cannot be blank. | yes (V8, V11) |
| ERR,2 | Invalid Run at Date entered. | no -- dead (template leftover) |
| ERR,3 | Run at Date cannot be before Current Date. | no -- dead (template leftover) |
| ERR,4 | Run at Time can only be 0 if the Run at Date is blank. | no -- dead (template leftover) |
| ERR,5 | Invalid Run at Time entered. | no -- dead (template leftover) |
| ERR,6 | Year/Month must be in YYYYMM format. | yes (V9, V12) |
| ERR,7 | Year/Month must not be FUTURE month ! | no -- dead (check commented out, 220617) |
| ERR,8 | Satellite Yr/Mth data had already processed, please check ! | yes (V15) |
| ERR,9 | Records for the Year/Month had been created, pls check ! | yes (V16) |
| ERR,10 | TeacherPayroll/Royalty Processing Day not being set up ! | yes (start-up, SGMTRD miss) |
| ERR,11 | Satellite Id From must be entered. | yes (V1) |
| ERR,12 | Satellite Id To must be entered. | yes (V4) |
| ERR,13 | Satellite Id not valid Id. | yes (V3, V6) |
| ERR,14 | You are not authorised to access this Id.Pls check. | yes (V2, V5) |
| ERR,15 | Satellite Id To must >= Satellite Id To. | yes (V7) -- typo in the stored text (both words "To"); the check is To vs From |
| ERR,16 | Item Yr/Mth cannot be > Generation Yr/Mth. | yes (V14) |

The E-list is declared with 20 elements of 60 characters (SFC781.RPG line
20); only elements 01-16 are initialized (staged O-spec lines 328-343). In
the staged copy the two-digit message number sits at the end of each 62-
character line (columns 60-61) instead of columns 1-2 -- a staging layout
artifact; the messages above are the reconstructed standard O-spec texts.
The DAT506 failure adds no ERR,n number: it returns its own 34-character
message ("Year MUST be within {9911} and {9912}.") which the panel passes
through in the ERROR line.

## 11. Known Gaps and Business Risks

1. **SFC751 not staged -- the actual generation is invisible.** The batch
   engine that creates the monthly satellite data (and any prints) is not in
   the staged set; its logic, files and output are "Unable to determine from
   source code." The same program is shared with the licensee twin S672
   (SFC752CL), so any change to SFC751 affects both franchises -- coupling
   that is only visible by reading both CLPs.
2. **Job-queue lookup is dead weight.** MENU16 option 8228 returns a queue
   name into &JOBQ, but the SBMJOB has no JOBQ parameter; the job always
   runs on the default queue. The option value is maintained but has no
   effect in this module.
3. **Staged I-spec is incomplete.** The staged SFC781.RPG defines only the
   YYMM1/INYY1/INMM1 and TEMDAT/TEMMM/TEMDD sub-structures in its I-spec,
   while the C-spec additionally uses ERROR, CURDTE, CURYM, DAY, MTH, PDAY,
   XCENT, XDATE, SCDATE, TTIME, WFRDSC, WTODSC, ERRFDT, XYYMM, ZYYMM and
   XGFNAM. Their definitions are absent from the staged source -- "Unable to
   determine from source code"; behaviour above is inferred from usage.
4. **Five dead messages** (ERR,2-5: "Run at Date/Time" template leftovers
   from an earlier screen design; ERR,7: future month, check switched off in
   June 2017). A maintainer re-enabling ERR,7 would silently undo the
   documented "allow future month" decision.
5. **Range entitlement is only endpoint-checked.** ERR,14 proves the From
   and the To ids are in the user's SFRUAL list, but ids strictly between
   them are never checked; a user entitled to 101 and 199 can request range
   101-199 even if the middle ids belong to other users.
6. **ERR,10 is a dead-end screen.** The SGMTRD processing-day probe runs
   once before the panel loop; when the school record is missing the first
   screen shows ERR,10 and there is no user action that can fix it -- only
   F1 exits.
7. **Staging artifacts in the staged source.** Non-ASCII sequence-area marks
   (34 bytes, 0x9A x31 and 0x98 x3, all column 5), and O-spec lines whose
   message number moved to columns 60-61 (section 10); the listing in
   Appendix B of the functional specification normalizes them.
8. **Vestigial paging aids**: ROLLUP(88)/ROLLDOWN(89) (DSPF lines 9-10) on a
   single KEEP format with nothing to page through.
9. **Batch feedback is indirect.** The interactive session ends right after
   submission; success or failure of SFC751 reaches the user only through the
   MSGJOBQ mechanism and job spool. What MSGJOBQ displays: Unable to
   determine from source code (utility not fully staged).
10. **Five physical file DDS files not staged** (SFCMST, SFRUAL, SGMTRD,
    SFLPRD, SFRDTL): full key structures and record layouts cannot be
    documented; only the keys/factors provable from this program are
    stated.

## 12. Considerations for Modernisation

- Keep the four-value contract (id range, generation month, item month) -- it
  is the whole business interface, and the SFRUAL endpoint entitlement check
  is a good pattern to retain and extend to the whole range.
- Either wire the MENU16 option-8228 queue name into the SBMJOB (JOBQ
  parameter) or delete the lookup; today it is a maintenance trap.
- Record the future-month decision in configuration, not in commented-out
  code; re-adding ERR,7 from the E-list is one careless edit away.
- Recover the missing I-spec definitions and the SFC751/SFRDTL/SFLPRD
  sources before any rebuild: the entire data-creation step is currently
  outside the documented scope.
- Give the user a direct acknowledgement of batch outcome (message or status
  field) instead of relying on MSGJOBQ alone.
- Fix the ERR,15 text (From vs To) and the ERR,14 spacing when the message
  table is next touched.

## 13. Modification History

| Date | Change |
|---|---|
| 11/05/2015 | SFC781 written by TAYLH (program header, SFC781.RPG lines 2-6); CLP header notes 020315 TAYLH "Add parameters Franchise/Licensee id from & to & ITMYM". |
| 200516 (mark as staged) | TAYLH "Add fields in SFLPRD" (SFC781.RPG line 9; consistent with the SETLL/READ range-scan of SFLPRD replacing the commented single CHAIN at lines 281-282). The mark is reproduced exactly as staged. |
| 22/06/2017 | TAYLH "Allow to generate future month" (SFC781.RPG line 10; the YYMM > CURYM / ERR,7 check at lines 226-230 is commented out with marks 22067C*** and |). |
| 08/06/2015 | SFC781FM DSPF compiled stamp: SD 20150608 170619 TAYLH REL-V7R1M0 (SFC781FM.DSPF line 1). |
| 2026-12-20 | Initial reverse-engineered document generated from staged sources (SFC781CL.CLP 72 lines, SFC781.RPG 343 lines, SFC781FM.DSPF 80 lines). |

## 9. User Stories

# Generate Satellite Monthly Data

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Generate
Satellite Monthly Data module (SFC781CL/SFC781) from the perspective of the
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
| Module | Generate Satellite Monthly Data (S684) |
| Primary Program | SFC781 (selection panel) |
| Controller | SFC781CL |
| Batch generation program | SFC751 (submitted via SBMJOB; shared with licensee twin S672) -- source not staged |
| Menu | Licensee/Satellite menu option S684 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Franchise (Satellite) monthly data generation |
| Primary Users | Franchise administration / satellite liaison users (SCH user group) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC781CL.CLP, SFC781.RPG, SFC781FM.DSPF (all staged) |

---

## Story Map Overview

The 9 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Requesting the monthly data generation | US-01, US-02 | Satellite id range and the two months |
| E2 -- Trustworthy input | US-03, US-04, US-05, US-06 | Validation, echoes, guards and defaults |
| E3 -- Trust and safety | US-07 | Authorization gate and per-id entitlement |
| E4 -- Dispatch and way out | US-08, US-09 | Batch submission and clean exit |

---

## Epic E1 -- Requesting the monthly data generation

### US-01 -- Generate the monthly data for a range of satellites and one month

**As a** franchise administration user,
**I want to** enter a Satellite Id From, a Satellite Id To, a Generate
Year/Month (yyyymm) and press F7 (Cmd 07= Accept),
**so that** the monthly data for every satellite in that range is generated
for that month by a background batch job.

**Acceptance criteria**

1. With all values valid, F7 closes the screen and the controller submits a
   batch job named SFC751 carrying the four values (from id, to id,
   generation month, item month) as text parameters.
2. The same accepted request can be run at most once per month per range --
   a second attempt is refused (US-05).
3. The actual data creation happens inside the batch program SFC751, which
   is not staged: which files it writes and whether it prints anything is
   "Unable to determine from source code.".
4. The job is submitted to the system default batch queue: the controller
   looks up a configured queue name (option 8228) but the submission itself
   does not use it (known gap, acknowledged).

### US-02 -- Name an Item month that is not after the Generation month

**As a** franchise administration user,
**I want to** enter a separate "For Item Year/Month" on the same screen,
**so that** the generated month can carry an item month for downstream
processing, without it ever being later than the month being generated.

**Acceptance criteria**

1. The Item Year/Month is mandatory: blank is refused with "Yr/Mth cannot be
   blank." and the Item field highlighted.
2. Item after Generation (e.g. generate 201506 with item 201507) is refused
   with "Item Yr/Mth cannot be > Generation Yr/Mth." and both month fields
   highlighted.
3. Item equal to Generation is accepted.
4. Both months must be real calendar months (e.g. month 13 is refused) and
   their years must lie inside the system-configured year range; violations
   are refused ("Year/Month must be in YYYYMM format." or the configured
   "Year MUST be within ... and ..." message) with the relevant field
   highlighted.

---

## Epic E2 -- Trustworthy input

### US-03 -- Get precise, field-pointing error messages

**As a** user of the screen,
**I want** each input mistake to produce its own red message on the screen
and highlight the offending field,
**so that** I can fix the exact problem instead of guessing.

**Acceptance criteria**

1. From id blank: "Satellite Id From must be entered." (From highlighted);
   To id blank: "Satellite Id To must be entered." (To highlighted).
2. An id I may not use: "You are not authorised to access this Id.Pls
   check."; an id that does not exist in the satellite master: "Satellite Id
   not valid Id." (both with the relevant id highlighted and its name field
   cleared).
3. To smaller than From: "Satellite Id To must >= Satellite Id To." (the
   stored text is a typo -- it says To twice; the check is To against From)
   with both id fields highlighted.
4. After any error the screen redraws keeping everything I typed; error
   messages and highlights clear on the next pass.
5. (Known gap, acknowledged) The "Run at Date/Time" messages in the message
   table are leftovers from an earlier design and can never be shown.

### US-04 -- Know that the satellite ids I typed are real (and which ones they are)

**As a** user,
**I want** the system to check both ids against the satellite master and
echo each outlet's name beside the id,
**so that** I never generate for a wrong or non-existent outlet.

**Acceptance criteria**

1. An id not in the satellite master is rejected with "Satellite Id not
   valid Id." and its name field is blank.
2. A valid id shows the 40-character outlet name beside the id on the next
   screen refresh (From name at row 7, To name at row 9).
3. A range (From..To) is supported -- no multi-select lists, no wildcards.

### US-05 -- Be stopped when the month is already done

**As a** user,
**I want** the system to check that the chosen month has not already been
processed or already had its records created for any satellite in my range,
**so that** I cannot accidentally double-generate a month.

**Acceptance criteria**

1. If any satellite in the From..To range already has processed monthly data
   for the Generation month, the screen refuses with "Satellite Yr/Mth data
   had already processed, please check !" (Generate month highlighted).
2. If any satellite in the range already has royalty detail records for the
   Generation month carrying my Item month, the screen refuses with
   "Records for the Year/Month had been created, pls check !".
3. Both checks run on every key press that gets that far, not only on F7, so
   I see the problem before I accept.

### US-06 -- Get sensible defaults without typing

**As a** user,
**I want** the screen to arrive pre-filled: the month to generate, and my
whole authorized satellite range,
**so that** the normal monthly run takes seconds.

**Acceptance criteria**

1. The Generate Year/Month arrives as the current month -- or the next
   month when today is on or after the school's TeacherPayroll/Royalty
   Processing Day (configured in the school master), so that after the
   processing day the screen already points at the month just completed.
2. If the processing day is not configured for the current month, the screen
   shows "TeacherPayroll/Royalty Processing Day not being set up !" and only
   F1 can leave (known gap, acknowledged).
3. When my user profile has an internal user number, Satellite Id From and
   To arrive as the first and last satellite id in my authorized list, with
   both names echoed; I can still overtype either id.
4. (Known gap, acknowledged) Future months are now allowed on purpose (the
   former "must not be FUTURE month" rule was switched off in June 2017);
   only the configured year range still limits how far ahead I may go.

---

## Epic E3 -- Trust and safety

### US-07 -- Only authorized users may generate, and only their satellites

**As a** security administrator,
**I want** the controller to verify the signed-on user against the school
user authorization data before the screen appears, and the panel to refuse
satellite ids outside the user's authorized list,
**so that** franchise data cannot be generated by unauthorized staff or for
outlets outside their remit.

**Acceptance criteria**

1. The controller calls the standard gate SGM580 with user group 'SCH',
   minimum access level 1 and program name 'SFC781' (exact match with the
   called program -- no cross-naming).
2. If the gate does not return cancel code 'OK', the controller ends -- no
   screen, no batch job, no further processing.
3. Both the From and the To id must exist in the user's satellite
   entitlement list (SFRUAL); otherwise "You are not authorised to access
   this Id.Pls check." is shown and no job can be submitted.
4. (Known gap, acknowledged) Only the two range endpoints are checked
   against the entitlement list; ids strictly between From and To are not
   individually re-checked.

---

## Epic E4 -- Dispatch and way out

### US-08 -- Have the heavy work run as a background job

**As a** user,
**I want** F7 to submit the generation as a detached batch job and return
my terminal to me,
**so that** a long monthly generation does not lock my session.

**Acceptance criteria**

1. F7 with a fully valid screen returns control to the controller, which
   submits the batch job (job name SFC751, command: call SFC751 with the
   four text values) and then announces the job through MSGJOBQ('SFC751');
   the interactive program ends immediately afterwards.
2. No print override is set by this controller; any printing the batch does
   is governed by SFC751 itself (not staged -- "Unable to determine from
   source code.").
3. The interactive screen gives no success/failure confirmation of the
   batch; the outcome is only observable through the job queue mechanism and
   spool files.

### US-09 -- Leave without submitting anything (F1)

**As a** user,
**I want** F1 (screen legend "Cmd 01= Return") to close the screen
immediately,
**so that** I can abandon a mistaken request without producing output or
jobs.

**Acceptance criteria**

1. F1 exits at once -- even if the current screen contents are invalid; the
   controller ends without submitting any job.
2. Plain Enter and other unprogrammed keys never submit: they re-validate
   the screen and redraw it (only CF01/CF07 are enabled on the format, so
   F1 and F7 are the only function keys with meaning).

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-04, BR-15, BR-16 | SFC781.RPG lines 123-323; SFC781CL.CLP lines 45-70 |
| US-02 | BR-09, BR-11, BR-12 | SFC781.RPG lines 186-278 |
| US-03 | BR-06..BR-08, BR-18 | SFC781.RPG lines 133-184, 124-125; SFC781FM.DSPF lines 39-80 |
| US-04 | BR-06, BR-07 | SFC781.RPG lines 133-177; SFC781FM.DSPF lines 63, 69 |
| US-05 | BR-13, BR-14 | SFC781.RPG lines 284-316 |
| US-06 | BR-02, BR-03, BR-10 | SFC781.RPG lines 62-120, 226-230 |
| US-07 | BR-01, BR-06, BR-07 | SFC781CL.CLP lines 7, 13, 37-40; SFC781.RPG lines 139-167 |
| US-08 | BR-16 | SFC781CL.CLP lines 48-70 |
| US-09 | BR-05, BR-15 | SFC781.RPG lines 127-130, 318-320; SFC781CL.CLP line 48 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC781CL_Generate_Satellite_Monthly_Data*

## 9A. Embedded ERD (Business View)

# Generate Satellite Monthly Data

## Entity Relationship Diagram (Business View)

> **Module:** Generate Satellite Monthly Data (SFC781CL / SFC781)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC (staged folder SFC781CL_Generate_Satellite_Monthly_Data)
> **Physical Files:** SGMTRD, SFRUAL, SFCMST, SFLPRD, SFRDTL, MENUCTL (all read); SGM580 reads MENUPRF/SCHUSR/SCHUAL/SCHPAL on the controller's behalf; SFC781FM is a display file (not an entity); the accepted request is handed to the unstaged batch program SFC751 by SBMJOB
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
| SATELLITE_OUTLET | SFCMST (PF; DDS not staged) | 3-digit outlet id (CHAIN factor WFIDFR/WFIDTO 3S0) | Existence check for From/To ids + outlet name SFFRDS shown on the panel |
| SATELLITE_ID_ENTITLEMENT | SFRUAL (PF; DDS not staged) | starts with internal user number (SETLL factor INNUMB 5S0; KFLD pair user number + id) | Per-user authorized satellite ids; From/To pre-fill; "not authorised" guard |
| SCHOOL_MONTHLY_PROCESSING | SGMTRD (PF; DDS not staged) | current YYMM (CHAIN factor CURYM 6S0) | SGMPRD processing day drives the month-roll default |
| SATELLITE_MONTHLY_DATA | SFLPRD (PF; DDS not staged) | begins with year-month YYYYMM (SETLL factor YYMM 6S0) | "Already processed" guard for the generation month and id range |
| SATELLITE_ROYALTY_DETAIL | SFRDTL (PF; DDS not staged) | begins with year-month YYYYMM (SETLL factor YYMM 6S0) | "Records already created" guard (satellite id + item month SFRAYM) |
| MENU_CONTROL | MENUCTL (PF) | Record 1 | Screen header/footer caption text (CTLCTR/CTLSCR) |
| USER_AUTHORIZATION | MENUPRF + SCHUSR + SCHUAL + SCHPAL (read inside SGM580) | User profile / user no / program name | Entry gate: SCH user, min level 1, program SFC781 |
| BATCH_GENERATION_REQUEST | (no physical file -- 4 text parameters handed to SFC751 by SBMJOB) | n/a | The one accepted run |

Note: this module is completely read-only -- it writes no database records.
The accepted request only creates a batch job; all data creation happens
inside the unstaged batch program SFC751.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SATELLITE_OUTLET ||--o{ SATELLITE_ID_ENTITLEMENT : "one row per entitled user and outlet -- inferred, unprovable from staged DDS"
    SATELLITE_OUTLET ||--o{ SATELLITE_MONTHLY_DATA : "processed monthly rows per outlet -- inferred, unprovable from staged DDS"
    SATELLITE_OUTLET ||--o{ SATELLITE_ROYALTY_DETAIL : "royalty detail rows per outlet -- inferred, unprovable from staged DDS"
    SCHOOL_MONTHLY_PROCESSING ||--o| BATCH_GENERATION_REQUEST : "processing day shifts the default generation month"
    USER_AUTHORIZATION ||--o| BATCH_GENERATION_REQUEST : "SGM580 gate must return OK"
    MENU_CONTROL ||--o| BATCH_GENERATION_REQUEST : "caption lines shown on the panel"
    BATCH_GENERATION_REQUEST }o--|| SATELLITE_MONTHLY_DATA : "already-processed guard by month and outlet range"
    BATCH_GENERATION_REQUEST }o--|| SATELLITE_ROYALTY_DETAIL : "records-already-created guard by month and item month"
    BATCH_GENERATION_REQUEST ||--o| SFC751_JOB : "SBMJOB with four text params, job name SFC751"

    SATELLITE_OUTLET {
        numeric SAT_ID "3-digit satellite outlet id"
        string SFFRDS "40-char outlet name shown on panel"
    }

    SATELLITE_ID_ENTITLEMENT {
        numeric USER_NUM "internal JDA user number, leading key part"
        numeric SAT_ID "satellite id SFULID"
    }

    SCHOOL_MONTHLY_PROCESSING {
        numeric YYMM "current year-month, key"
        numeric SGMPRD "TeacherPayroll and Royalty processing day"
    }

    SATELLITE_MONTHLY_DATA {
        numeric YYMM "generation year-month, leading key part"
        numeric SFLLID "satellite id of the processed row"
    }

    SATELLITE_ROYALTY_DETAIL {
        numeric YYMM "generation year-month, leading key part"
        numeric SFRLID "satellite id of the detail row"
        numeric SFRAYM "item year-month carried by the row"
    }

    USER_AUTHORIZATION {
        string USER_PROFILE "signed-on profile from RTVUSRPRF"
        numeric USRSCH "internal JDA user number"
        numeric USRLVL "access level from SCHUAL and SCHPAL"
        string CANCOD "OK or NO"
    }

    BATCH_GENERATION_REQUEST {
        numeric FROM_ID "Satellite Id From, 3 digits"
        numeric TO_ID "Satellite Id To, 3 digits"
        numeric GEN_YM "Generation year-month YYYYMM, 6 digits"
        numeric ITEM_YM "Item year-month YYYYMM, 6 digits"
    }

    SFC751_JOB {
        string JOB_NAME "SFC751"
        string PARAMS "four text values, from to gen item"
        string CONTENT "not staged -- unable to determine from source code"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "header caption"
        string CONTROL_LINE_2 "footer caption"
    }
```

## 3. Entity Definitions

### 3.1 SATELLITE_OUTLET (SFCMST)

The franchise master for satellite outlets: one row per outlet, keyed by the
3-digit id the user types. This module chains it read-only for the From and
To ids (SFC781.RPG lines 116-119, 145-152, 169-176); a hit fills the name
field SFFRDS (40A) shown beside each id on the panel. The full record layout
and file key/DDS are "Unable to determine from source code." (file not
staged; the same file is used across the SFC family, e.g. S678/SFC753).

### 3.2 SATELLITE_ID_ENTITLEMENT (SFRUAL)

Per-user satellite entitlement list: which satellite ids a given internal
user may work with. The panel SETLLs it with the 5-digit user number and
walks it to end-of-file for the From/To pre-fill (lines 104-112), and chains
it with the (user number, id) pair for the From and To authorization checks
(KUAL1/KUAL2, lines 139-143, 162-167). The satellite id field is SFULID.
Full key structure and record layout: "Unable to determine from source
code." (DDS not staged; the SETLL/CHAIN factors indicate the key starts with
the user number).

### 3.3 SCHOOL_MONTHLY_PROCESSING (SGMTRD)

The school's monthly master record, chained once at start-up with the
current YYMM (line 81). Field SGMPRD carries the TeacherPayroll/Royalty
Processing Day (line 82); a missing record shows ERR,10 (lines 83-87).
Layout and remaining fields: "Unable to determine from source code."

### 3.4 SATELLITE_MONTHLY_DATA (SFLPRD)

Monthly satellite data in its processed state. SETLL by the generation
YYYYMM (line 285) proves the key begins with year-month; the scan tests
SFLLID (satellite id) against the From..To range (lines 287-291) to refuse
re-generation (ERR,8). A commented-out earlier CHAIN (lines 281-282) and the
200516 change note "Add fields in SFLPRD" indicate this file was extended
when the range-scan guard was introduced. Remaining layout: "Unable to
determine from source code."

### 3.5 SATELLITE_ROYALTY_DETAIL (SFRDTL)

Royalty detail records per satellite and month. SETLL by the generation
YYYYMM (line 303) proves the key begins with year-month; the scan tests
SFRLID (satellite id) in range and SFRAYM (item year-month) equal to the
entered Item month (lines 307-313) to refuse re-creation (ERR,9). The same
file is the monthly-data existence probe in sibling module S678/SFC753.
Remaining layout: "Unable to determine from source code."

### 3.6 MENU_CONTROL (MENUCTL)

Record 1 supplies CTLCTR/CTLSCR caption lines for the panel (SFC781.RPG line
55; DSPF REFFLD references at lines 20 and 27). Layout maintenance happens
outside this module.

### 3.7 USER_AUTHORIZATION (MENUPRF/SCHUSR/SCHUAL/SCHPAL via SGM580)

The controller's gate: SGM580 resolves the signed-on profile in MENUPRF to
the internal JDA user number, reads SCHUSR/SCHUAL for the user's access
level and SCHPAL for the program access level of 'SFC781', and answers with
cancel code 'OK'/no. The four files are read inside SGM580 (staged), never
by this module directly.

### 3.8 BATCH_GENERATION_REQUEST (logical)

The parameter set handed to SFC751 on F7: Satellite Id From, Satellite Id
To, Generation Year/Month and Item Year/Month, all converted to 3/3/6/6-
character text by the controller (SFC781CL.CLP lines 59-63, 67-68). There is
no persistent request record -- nothing survives the program except the
submitted job.

## 4. Relationship Descriptions

- SATELLITE_OUTLET to SATELLITE_ID_ENTITLEMENT / SATELLITE_MONTHLY_DATA /
  SATELLITE_ROYALTY_DETAIL are INFERRED 1-to-many (entitlement rows,
  processed rows and detail rows each reference an outlet id). They cannot
  be proven from staged DDS because none of the file layouts is staged; the
  panel uses only the id fields SFFRDS/SFULID/SFLLID/SFRLID.
- A BATCH_GENERATION_REQUEST references one SATELLITE_OUTLET at each
  endpoint (validated ids), is conditioned by one
  SCHOOL_MONTHLY_PROCESSING row (the processing-day month roll), and is
  refused if it intersects existing SATELLITE_MONTHLY_DATA or
  SATELLITE_ROYALTY_DETAIL rows for the generation month.
- USER_AUTHORIZATION precedes any BATCH_GENERATION_REQUEST: without cancel
  code 'OK' from SGM580 the panel is never shown, and without SFRUAL rows
  for the endpoints no request can be accepted.
- MENU_CONTROL only decorates the panel.
- On accept the request produces exactly one SFC751_JOB via SBMJOB; what
  that job does to the entities above is "Unable to determine from source
  code." (SFC751 not staged).

## 5. Key Design Notes

1. The module is a pure reader plus one job submission: six input files,
   zero writes; the only side effect is the detached batch job.
2. The two duplicate guards are intentionally decoupled: SFLPRD blocks a
   month already in the processed state, SFRDTL blocks a month whose detail
   records already exist for the item month -- both scanned per satellite id
   across the whole range, not just the endpoints.
3. The generation engine is shared: the same SFC751 job is submitted by the
   licensee twin S672 (SFC752CL) with the identical four-parameter shape,
   so SFC751's contract is the only cross-module coupling in this module.
4. The entitlement entity (SFRUAL) makes this module stricter than its
   sibling S678/SFC753, which has no per-outlet check at all.

## 6. Known Gaps and Migration Notes

- SFC751 and the DDS of SFCMST, SFRUAL, SGMTRD, SFLPRD, SFRDTL are not
  staged: entity attributes beyond the id/name/month fields above, full
  keys and the generation semantics are "Unable to determine from source
  code." Rebuild requirements must recover these from the live system.
- The endpoint-only entitlement check (From and To in SFRUAL, nothing in
  between) is a design gap a migration could close cheaply by validating the
  whole range.
- The staged SFC781.RPG I-spec is missing the definitions of the C-spec
  fields (ERROR, CURYM, DAY, MTH, PDAY, SCDATE, TTIME, WFRDSC, WTODSC,
  ERRFDT, XYYMM, ZYYMM, XCENT, XDATE, CURDTE, XGFNAM); their lengths/types
  are recoverable only from the display file and usage, where stated.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD from staged sources (SFC781CL.CLP 72 lines, SFC781.RPG 343 lines, SFC781FM.DSPF 80 lines). |

## 10. Validation Rules

| # | Field | Test (source) | Failure | Indicator |
|---|---|---|---|---|
| V1 | Satellite Id From | WFIDFR #= 0 | ERR,11 Satellite Id From must be entered. | 22 |
| V2 | Satellite Id From | KUAL1 CHAIN SFRUAL, result indicator 98 must be off | ERR,14 You are not authorised to access this Id.Pls check. | 22 |
| V3 | Satellite Id From | WFIDFR CHAIN SFCMST, result indicator 98 must be off | ERR,13 Satellite Id not valid Id. (name blanked) | 22 |
| V4 | Satellite Id To | WFIDTO #= 0 | ERR,12 Satellite Id To must be entered. | 23 |
| V5 | Satellite Id To | KUAL2 CHAIN SFRUAL, result indicator 98 must be off | ERR,14 You are not authorised to access this Id.Pls check. | 23 |
| V6 | Satellite Id To | WFIDTO CHAIN SFCMST, result indicator 98 must be off | ERR,13 Satellite Id not valid Id. (name blanked) | 23 |
| V7 | To vs From | WFIDTO #< WFIDFR | ERR,15 Satellite Id To must >= Satellite Id To. (typo verbatim) | 21+23 |
| V8 | Generate Yr/Mth | YYMM #= 0 | ERR,1 Yr/Mth cannot be blank. | 21 |
| V9 | Generate Yr/Mth | month part to day-01 DDMMYYYY via DAT507; SGM525 returns 'Y' only if invalid | ERR,6 Year/Month must be in YYYYMM format. | 21 |
| V10 | Generate Yr/Mth | DAT506 year-range check (option keys 9911/9912) | DAT506 message text ("Year MUST be within ...") in ERROR | 21 |
| V11 | Item Yr/Mth | ITMYM #= 0 | ERR,1 Yr/Mth cannot be blank. | 24 |
| V12 | Item Yr/Mth | month part to day-01 DDMMYYYY via DAT507; SGM525 | ERR,6 Year/Month must be in YYYYMM format. | 24 |
| V13 | Item Yr/Mth | DAT506 year-range check | DAT506 message text in ERROR | 24 |
| V14 | Item vs Generation | ITMYM #> YYMM | ERR,16 Item Yr/Mth cannot be > Generation Yr/Mth. | 21+24 |
| V15 | Generate month | SETLL/READ SFLPRD at YYMM; fail if any SFLLID in From..To | ERR,8 Satellite Yr/Mth data had already processed, please check ! | 21 |
| V16 | Generate month | SETLL/READ SFRDTL at YYMM; fail if any SFRLID in From..To with SFRAYM = ITMYM | ERR,9 Records for the Year/Month had been created, pls check ! | 21 |

Notes. (1) The former future-month test (YYMM > CURYM -> ERR,7) is commented
out with marks 22067C*** and | at SFC781.RPG lines 226-230 (change log
"220617 TAYLH Allow to generate future month"); ERR,7 is a dead message.
(2) V15 and V16 run on every key pass that survives V1-V14, not only on
F7, because the `NKG GOTO START` gate (line 318) sits after them. (3) V3/V6
have a side effect on success: the SFCMST name SFFRDS is loaded into the
screen buffer. (4) The ERR E-list is declared with 20 elements but only 16
are initialized; elements 17-20 are blank.

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Satellite monthly generation request | WFIDFR + WFIDTO + YYMM + ITMYM panel fields | the panel is a form for this object |
| Satellite outlet | SFCMST row (id + name SFFRDS) | existence-checked, never stored |
| Satellite entitlement | SFRUAL row (user number + satellite id) | pre-fill and authorization probes |
| School processing day | SGMTRD.SGMPRD for the current YYMM | drives the month-roll default |
| Processed monthly data | SFLPRD rows for the YYMM key | duplicate guard 1 |
| Royalty detail records | SFRDTL rows (YYMM, SFRLID, SFRAYM) | duplicate guard 2 |
| Batch job | SBMJOB of SFC751 with four text params | the only durable effect |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| SGMTRD | PF (DDS not staged) | IF, keyed CHAIN on current YYMM | school monthly master; SGMPRD processing day |
| SFRUAL | PF (DDS not staged) | IF, keyed; SETLL on user number, CHAIN on (user number, id) | per-user satellite entitlement list (SFULID) |
| SFCMST | PF (DDS not staged) | IF, keyed CHAIN on 3-digit id | satellite outlet master; name SFFRDS |
| SFLPRD | PF (DDS not staged) | IF, keyed SETLL/READ on YYMM-leading key | satellite monthly data, processed state (SFLLID) |
| SFRDTL | PF (DDS not staged) | IF, keyed SETLL/READ on YYMM-leading key | satellite royalty detail (SFRLID, SFRAYM) |
| MENUCTL | PF (CTLSRC, staged copy in _SUBPROGRAMS) | IF, CHAIN record 1 | caption lines CTLCTR/CTLSCR |
| SFC781FM | DSPF | EXFMT | screen |
| MENUPRF, SCHUSR, SCHUAL, SCHPAL | PF | indirectly, inside SGM580 | authorization data |

No file is opened for update anywhere in this module.

### 12.2 Key relationships

See section 9A (embedded ERD): SGMTRD is probed by current YYMM, SFRUAL by
(user number, id), SFCMST by outlet id, SFLPRD/SFRDTL by generation
year-month with per-id range scans; the SGM580 gate precedes the panel; the
accepted request is handed to SFC751 by SBMJOB (no files overridden).

### 12.3 Field usage provable from this module

| Field | Declared | Source | Use |
|---|---|---|---|
| WFIDFR | 3Y 0 | SFC781FM line 47 | Satellite Id From input; SFCMST/SFRUAL key; batch param 1 |
| WFIDTO | 3Y 0 | SFC781FM line 64 | Satellite Id To input; SFCMST/SFRUAL key; batch param 2 |
| YYMM | 6Y 0 | SFC781FM line 52 | Generate Year/Month input; SFLPRD/SFRDTL SETLL key; month-date construction; batch param 3 |
| ITMYM | 6Y 0 | SFC781FM line 76 | Item Year/Month input; SFRAYM comparison; month-date construction; batch param 4 |
| WFRDSC | 40A output | SFC781FM line 63 | From-name echo from SFCMST.SFFRDS |
| WTODSC | 40A output | SFC781FM line 69 | To-name echo from SFCMST.SFFRDS |
| ERROR | 60A output | SFC781FM line 41 | in-program message line (red, row 20) |
| SCDATE | 8Y 0 output | SFC781FM line 36 | DAT508 date DD/MM/YYYY |
| TIME | DSPF built-in | SFC781FM line 34 | live clock |
| CTLCTR / CTLSCR | REFFLD MENUCTL | SFC781FM lines 20, 27 | header/footer captions |
| ERR,1..ERR,16 | E-list 60-char elements | SFC781.RPG 20, 328-343 | message texts |
| SGMPRD | (SGMTRD, DDS not staged) | SFC781.RPG line 82 | processing day (PDAY) |
| SFULID | (SFRUAL, DDS not staged) | SFC781.RPG lines 108, 110 | satellite id in entitlement rows |
| SFLLID | (SFLPRD, DDS not staged) | SFC781.RPG lines 287-288 | satellite id in processed rows |
| SFRLID / SFRAYM | (SFRDTL, DDS not staged) | SFC781.RPG lines 307-309 | satellite id / item month in detail rows |

Record layouts of the five physical files: "Unable to determine from source
code." (not staged).

## 13. Data Flow

1. RTVUSRPRF -> signed-on profile -> SGM580 (MENUPRF/SCHUSR/SCHUAL/SCHPAL
   inside) -> cancel code + JDA user number (&INNBR -> INNUMB; used for
   pre-fill and the SFRUAL checks).
2. MENUCTL record 1 -> CTLCTR/CTLSCR caption fields; CTLNAM -> XGFNAM
   (purpose: Unable to determine from source code -- field not defined in
   the staged I-spec).
3. DATGET -> QDATE; DAT508 -> SCDATE header; TIME built-in -> clock;
   DAT507 -> CURDTE (YYYYMMDD) -> CURYM/DAY.
4. SGMTRD (current YYMM) -> SGMPRD -> PDAY; DAY >= PDAY -> month roll into
   the YYMM default.
5. SFRUAL (user number) -> first/last SFULID -> WFIDFR/WFIDTO defaults;
   SFCMST (From/To) -> WFRDSC/WTODSC names.
6. Panel fields -> validation chain V1-V16 (SGM525/DAT506 for both months,
   SFLPRD/SFRDTL scans); F7 -> (From, To, YYMM, ITMYM as text) -> SBMJOB
   SFC751 -> MSGJOBQ('SFC751').

## 14. User Interface Analysis

SCRN1 (24x80 *DS3, KEEP, PRINT, MSGLOC(24), CHGINPDFT, ROLLUP(88)/
ROLLDOWN(89)) is a classic green-screen form:

- Row 1: CTLCTR (reverse image, white). Row 2: 'SFC781' literal (white),
  title "Generate Monthly Data For Satellite" (reverse image, white),
  "Date:" + SCDATE (yellow, highlighted, DD/MM/YYYY edit word), "Time:" +
  TIME (yellow).
- Row 5: "Generate Data For :".
- Row 7: "Satellite Id From..:" + WFIDFR (turquoise, zoned, EDTCDE(Z);
  RI+PC on 22) + WFRDSC name (40A).
- Row 9: "Satellite Id To....:" + WFIDTO (turquoise, EDTCDE(Z); RI+PC on
  23) + WTODSC name (40A).
- Row 12: "Generate Year/Month:" + "(yyyymm)" + YYMM (turquoise, EDTCDE(Z);
  RI+PC on 21).
- Row 14: "For Item Year/Month:" + "(yyyymm)" + ITMYM (turquoise,
  EDTCDE(Z); RI+PC on 24).
- Row 20: ERROR (60A, red). Row 21: CTLSCR control line (underline).
- Row 22: "Cmd 01= Return" (white), "Cmd 07= Accept" (red).
- Legacy note: the screen legend "Cmd 01/07" maps to F1/F7 (*INKA/*INGK);
  only CF01/CF07 are enabled on the format, so there are no unprogrammed
  F2/F3/F5/F9 keys in this module (contrast S678/SFC753).

## 15. Reports

This module prints nothing itself: no print file is referenced, no OVRPRTF
is issued. The accepted request becomes the SFC751 batch job, whose output
(data creation, and any printed reports) is "Unable to determine from
source code." (SFC751 not staged). The DSPF carries the PRINT keyword
(line 8), which only enables the screen print key.

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 | CALL (CLP) | in: 'SCH', profile, min level 1, PRGNM 'SFC781'; out: JDA user no (into &INNBR), access level, CANCOD, special level |
| DATGET | CALL (RPG) | out: system date QDATE (60 chars as declared) |
| DAT508 | CALL (RPG) | out: system date with century (SCDATE, DDMMYYYY) |
| DAT507 | CALL (RPG, 3x) | DMY<->YMD date conversion (start-up DMY->YMD; per-pass YMD->DMY for both months) |
| SGM525 | CALL (RPG, 2x) | in: DDMMYYYY date; out: ERRFDT 'Y' if the date is not a real calendar date |
| DAT506 | CALL (RPG, 2x) | in: DDMMYYYY date; out: error flag 'Y' if the year is outside option keys 9911/9912 + 34-char message |
| MENU16 | CALL (CLP) | in: option key 8228; out: value into &CTLQAL (copied to &JOBQ, never used) |
| SFC751 | SBMJOB (CLP) | CMD CALL PGM(SFC751) PARM(four text values), JOB(SFC751); no JOBQ/INL; return behaviour "Unable to determine from source code." |
| MSGJOBQ | CALL (CLP) | PARM('SFC751') -- announce/track the submitted job |

## 17. Error Handling

- All validation failures place one of ERR,1/6/8/9/11/12/13/14/15/16 in the
  60-character ERROR line (row 20, red) and reverse-image + cursor-position
  the offending field via indicators 21/22/23/24; the panel re-displays
  (GOTO START). DAT506 failures carry no ERR,n number: the utility's own
  34-character message is passed through in the ERROR line (indicators 21
  or 24).
- After every EXFMT the program blanks ERROR and clears indicators 21-27
  (`MOVEA '0000000' *IN,21`, line 124).
- The start-up SGMTRD miss (ERR,10) is the one error the user cannot fix on
  the screen: the probe runs once before the loop; only F1 exits (section
  23.7).
- No message file usage; all texts are the in-program ERR E-list (the
  embedded wiki section 10 lists all 16 with the dead ones marked).
- The CLP has no MONITOR: an authorization denial exits quietly (SGM580
  itself may prompt or message); a failure inside the batch job SFC751
  never surfaces to this interactive job -- the only bridge is
  MSGJOBQ('SFC751').

## 18. Security

- **Entry gate**: SGM580 (class SCH, min access level 1, PRGNM 'SFC781' --
  exactly the program invoked; no cross-naming quirk). Any CANCOD other
  than 'OK' terminates the controller before the panel or the batch
  submission (CLP 37-40).
- SGM580 internals (staged): MENUPRF maps the profile to the internal user
  number; SCHUSR + SCHUAL give the user's access rows; SCHPAL gives the
  program access level.
- **Per-id entitlement**: the panel additionally requires both range
  endpoints to exist in the user's SFRUAL list (ERR,14). Ids strictly
  between the endpoints are not re-checked (section 23.6).
- Directly CALLing SFC781 bypasses the auth gate and the batch submission
  (the panel alone can only validate); the module is correct only through
  SFC781CL.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S684] --> CLP[SFC781CL]
  CLP --> AUTH[SGM580 auth gate]
  AUTH --> AUTHF[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  CLP --> PGM[SFC781]
  PGM --> MCT[(MENUCTL)]
  PGM --> DG[DATGET system date]
  PGM --> D508[DAT508 century date]
  PGM --> D507[DAT507 date conversion]
  PGM --> M1[(SGMTRD processing day)]
  PGM --> M2[(SFRUAL entitlement)]
  PGM --> M3[(SFCMST outlet master)]
  PGM --> V1[SGM525 calendar check]
  PGM --> V2[DAT506 year range]
  V2 --> OPT[(OPTIONX option table 9911 and 9912)]
  PGM --> G1[(SFLPRD already processed)]
  PGM --> G2[(SFRDTL records created)]
  CLP --> M16[MENU16 option 8228]
  CLP -->|after F7| JOB[SBMJOB SFC751 batch engine NOT STAGED]
  CLP --> MQ[MSGJOBQ SFC751]
  JOB -.-> OUT[Data created and printed output UNKNOWN]
```

Figure 3 -- call hierarchy (render separately). DAT506's option-table
dependency (OPTIONX, keys 9911/9912) is shown from the staged DAT506 body.

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S684c [S684 components]
    CLP[SFC781CL]
    PGM[SFC781]
    DSP[SFC781FM]
  end
  PGM --> DSP
  PGM --> MST[(SFCMST)]
  PGM --> UAL[(SFRUAL)]
  PGM --> TRD[(SGMTRD)]
  PGM --> PRD[(SFLPRD)]
  PGM --> RDT[(SFRDTL)]
  PGM --> MCT[(MENUCTL)]
  CLP --> AUTH[SGM580 over MENUPRF SCHUSR SCHUAL SCHPAL]
  CLP --> M16[MENU16 option 8228 result unused]
  CLP --> MQ[MSGJOBQ]
  CLP -->|SBMJOB after F7| DTL[SFC751 NOT STAGED shared with S672]
  PGM --> D525[SGM525]
  PGM --> D506[DAT506]
  PGM --> D507[DAT507 DAT508 DATGET]
```

Figure 2 -- component dependency (render separately).

## 21. Logical Architecture

A two-tier interactive-submission pattern: (1) CLP = security + dispatch --
it owns nothing else; (2) RPG = defaults + a 16-rule validation/dispatch
form that reads six master files to certify the request, then delegates
100 percent of the data creation to SFC751 on a separate batch job. The
coupling to the generation engine is by bare parameter convention (four
text values, no return contract) and is SHARED with the licensee twin S672:
both CLPs submit the identical SFC751 job shape. This module is the
heaviest member of the S681-S690 batch in validation logic but the lightest
in persistence: no writes, no print files, one job.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded wiki repeats it) | mermaid only |

## 23. Technical Observations

### 23.1 Shared batch engine coupling
SFC781CL submits SFC751 -- the same program the licensee twin S672
(SFC752CL) submits with the same four text parameters (from id, to id,
generation yymm, item yymm). SFC751 is not staged anywhere in 01_SOURCE_
FILE, so the entire data-creation step of BOTH franchises sits outside the
documented scope; any SFC751 change silently affects S672 and S684.

### 23.2 Dead job-queue lookup
&CTLQS is set to 8228 and MENU16 returns a value into &CTLQAL, copied to
&JOBQ (CLP lines 52-57) -- but the SBMJOB (line 67-68) carries no JOBQ
parameter. The option-8228 configuration is maintained yet has no effect in
this module; the job always goes to the default queue (QSYSNOMAX).

### 23.3 Commented-out future-month guard
The YYMM > CURYM -> ERR,7 check at lines 226-230 is fully commented (column
7 '*' on each line; marks 22067C*** and |), per the 220617 change "Allow to
generate future month". ERR,7 remains in the E-list as a dead message;
re-enabling the check would be a business change, not a bug fix.

### 23.4 Dead messages ERR,2-5
"Invalid Run at Date entered.", "Run at Date cannot be before Current
Date.", "Run at Time can only be 0 if the Run at Date is blank." and
"Invalid Run at Time entered." are initialized but never MOVELed --
leftovers of an earlier run-at-date/time screen design (compare the
SFC753-era template). No run-at-date field exists on this screen.

### 23.5 Staged I-spec is incomplete
The staged SFC781.RPG I-spec defines only the YYMM1/INYY1/INMM1 and
TEMDAT/TEMMM/TEMDD sub-structures, yet the C-spec uses ERROR, CURDTE,
CURYM, DAY, MTH, PDAY, XCENT, XDATE, SCDATE, TTIME, WFRDSC, WTODSC,
ERRFDT, XYYMM, ZYYMM and XGFNAM. Their definitions are absent from the
staged source -- "Unable to determine from source code." Types/lengths
cited in this document are taken from the display file and from call usage
(where unambiguous). XGFNAM (40A target of two MOVELs, line 57-58) has no
provable purpose.

### 23.6 Endpoint-only entitlement check
V2/V5 chain SFRUAL with (user number, From) and (user number, To) only. A
user entitled to id 101 and 199 can request 101-199; the SFLPRD/SFRDTL
guards scan the whole range, but no entitlement row is required for the
middle ids.

### 23.7 ERR,10 is a dead-end screen
The SGMTRD chain (processing day) runs once, before the panel loop
(line 81). On a miss the panel shows ERR,10 with indicator 21 and GOTOs
START; nothing the user can type changes the SGMTRD record, so the only
exit is F1.

### 23.8 Dead-code inventory
- YYMM1/INYY1/INMM1 (I-spec lines 30-32): defined, never referenced.
- QPROG/QPARMS/QJOBN/QUSER SDS subfields (lines 24-27): defined, never used.
- ERR E-list elements 17-20: declared (20 elements), never initialized.
- TTIME (line 69): built by the TIME instruction, not on the screen, never
  used. XCENT/XDATE (lines 65-66): zeroed and never used -- the staged
  DAT508 call (lines 67-68) carries only the SCDATE parameter.
- CLP &JOBQ (line 17): set, never used (section 23.2).
- Commented-out legacy code: lines 226-230 (future check), 281-282 (old
  SFLPRD CHAIN), 302 (old SFRDTL CHAIN) -- per the project rule, commented-
  out code is recorded here, not ignored.

### 23.9 Message wording artefacts (preserved verbatim)
ERR,15 "Satellite Id To must >= Satellite Id To." (both words "To"; the
check is To vs From); ERR,14 "You are not authorised to access this
Id.Pls check." (missing space before "Pls"); ERR,8/ERR,9 end with "pls
check !"/"please check !" inconsistently; ERR,1 uses "Yr/Mth" while the
screen says "Year/Month".

### 23.10 Column-7 / byte-mark audit
SFC781.RPG (343 lines): 72 column-7 '*' comment lines, 0 column-7 '-'
lines. 34 bytes above 127 exist -- 31 x 0x9A (all on column-7 '*' comment
lines) and 3 x 0x98 on lines 122, 304, 322 (the active START/NXTDTL/END
C-spec TAG lines, sequence-area debug marks). Every active line was treated
as active and no comment as code. Appendix B normalizes those bytes to '?'.
SFC781CL.CLP and SFC781FM.DSPF: 0 non-ASCII bytes.

### 23.11 F-spec name vs staged display file
The F-spec names the screen file SFC781FMCF (10-character name, line 12);
the staged display file is SFC781FM.DSPF. The same family pattern appears
in S678 (SFC753FMCF); the deliverable pair is treated as the module's
screen file.

### 23.12 O-spec staging artifact
In the staged SFC781.RPG the 16 message lines (328-343) are 62 characters
with the two-digit message number at the end (columns 60-61) instead of
columns 1-2, and line 327 is a stray 2-character line "**". This is a
staging layout artifact of the fixed-format O-spec; the reconstructed
standard form (number in columns 1-2, text in columns 5+) is what section
10 of the embedded wiki tabulates. Appendix B reproduces the lines exactly
as staged.

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SFC781CL | CLP | Available (staged folder) | controller |
| SFC781 | RPG | Available (staged folder) | selection panel |
| SFC781FM | DSPF | Available (staged folder) | screen |
| SGM580 | RPG | Available (_SUBPROGRAMS, SAVED; CTLSRC per project rule) | authorization gate |
| SGM580FM | DSPF | Available (_SUBPROGRAMS) | prompts used inside SGM580 |
| DATGET | CLP | Available (_SUBPROGRAMS, SAVED) | system date QDATE |
| DAT507 | RPG | Available (CTLSRC per project rule) | DMY/YMD conversion |
| DAT508 | RPG | Available (_SUBPROGRAMS staged copy; CTLSRC per project rule) | century-inclusive date |
| DAT506 | RPG | Available (_SUBPROGRAMS staged copy) | year-range check (option keys 9911/9912) |
| SGM525 | RPG | Available (_SUBPROGRAMS staged copy) | calendar date validity check |
| MENU16 | RPG | Available (staged in SST930 folder; CTLSRC per project rule) | option value 8228 -> &CTLQAL (result unused) |
| MSGJOBQ | RPG | Available (CTLSRC per project rule) | announce submitted job SFC751 |
| MENUCTL | PF | Available (_SUBPROGRAMS; CTLSRC per project rule) | screen captions |
| MENUPRF | PF | Available (_SUBPROGRAMS) | via SGM580 |
| SCHUSR | PF | Available (_SUBPROGRAMS) | via SGM580 |
| SCHUAL | PF | Available (_SUBPROGRAMS) | via SGM580 |
| SCHPAL | PF | Available (_SUBPROGRAMS) | program access level for SFC781 |
| OPTIONX | PF | **Not found** (no staged copy; read inside DAT506) | year-range bounds 9911/9912 |
| SFC751 | RPG | **Not found** (not staged anywhere; batch engine shared with S672/SFC752CL) | the submitted generation job |
| SFCMST | PF | **Not found** (no staged DDS; used across SFC family) | satellite outlet master |
| SFRUAL | PF | **Not found** (no staged DDS) | per-user satellite entitlement |
| SGMTRD | PF | **Not found** (no staged DDS) | school monthly master / processing day |
| SFLPRD | PF | **Not found** (no staged DDS) | processed monthly data guard |
| SFRDTL | PF | **Not found** (no staged DDS) | royalty detail guard |

No live IBM i search was performed in this offline pass; availability
reflects the staged folders 01_SOURCE_FILE and 01_SOURCE_FILE\_SUBPROGRAMS.
Shared utilities in BIBASSRC/CTLSRC or BIBASSRC/MMSRC are marked Available
per the project classification rule.

## Appendix B: Source Code Listing

Appendix B reproduces the three staged members of
01_SOURCE_FILE\SFC781CL_Generate_Satellite_Monthly_Data exactly as staged,
with two documented normalizations so the listing stays pure ASCII with LF
line endings: (1) the 34 non-ASCII sequence-area bytes in SFC781.RPG (31 x
0x9A and 3 x 0x98) are shown as the character '?'; (2) any CRLF line ending
is rendered as LF. No other character was changed; the fixed-format column
positions are preserved.

### B.1 SFC781CL.CLP (72 lines)

```
/*  Date     Name     Description                                    */
/* 020315    TAYLH    Add parameters Franchise/Licensee id from & to */
/*                    & ITMYM                                        */
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC781')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&ITMYM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&ITMYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FIDFR) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDFRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FIDTO) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDTOC) TYPE(*CHAR) LEN(3)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/
             CALL       PGM(SFC781) PARM(&INNBR &KEY1 &FIDFR &FIDTO +
                         &YYMM &ITMYM)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
             CHGVAR     VAR(&ITMYMC) VALUE(&ITMYM)
             CHGVAR     VAR(&YYMMC) VALUE(&YYMM)
             CHGVAR     VAR(&FIDFRC) VALUE(&FIDFR)
             CHGVAR     VAR(&FIDTOC) VALUE(&FIDTO)

             /** to submit job as batch job **/

             SBMJOB     CMD(CALL PGM(SFC751) PARM(&FIDFRC &FIDTOC +
                        &YYMMC &ITMYMC)) JOB(SFC751)

             CALL       PGM(MSGJOBQ) PARM('SFC751')

 END:        ENDPGM
```

### B.2 SFC781.RPG (343 lines)

Non-ASCII sequence-area bytes appear below as '?'.

```
    ?H*****************************************************************
    ?H* Program Name : SFC781                                         *
    ?H* Written By   : TAYLH                                          *
    ?H* Written Date : 11 May 2015                                    *
    ?H* Description  : Screen to call program for GENERATING Satellite*
    ?H*                data.                                          *
    ?H*---------------------------------------------------------------*
    ?H* Date    Name   Description                                    *
    ?H* 200516  TAYLH  Add fields in SFLPRD                          **
    ?H* 220617  TAYLH  Allow to generate future month                **
    ?H*---------------------------------------------------------------*
     FSFC781FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK
     FSFLPRD  IF  E           K        DISK
     FSGMTRD  IF  E           K        DISK
     FSFRDTL  IF  E           K        DISK
     FSFCMST  IF  E           K        DISK
     FSFRUAL  IF  E           K        DISK
    ?F*******************************************************
     E                    ERR     1  20 60               ERROR MESSAGE
    ?E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
    ?I***** Input Specification ***************************************
     I            DS
     I                                        1   60YYMM1
     I                                        1   40INYY1
     I                                        5   60INMM1
    ?I** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     I*=====================================================================
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C                     PARM           CMDKEY  2
     C                     PARM           WFIDFR  30
     C                     PARM           WFIDTO  30
     C                     PARM           YYMM    60
     C                     PARM           ITMYM   60
     C*
     C           KUAL1     KLIST
     C                     KFLD           INNUMB
     C                     KFLD           WFIDFR
     C*
     C           KUAL2     KLIST
     C                     KFLD           INNUMB
     C                     KFLD           WFIDTO
     C*
     C           1         CHAINMENUCTL              99
     C*
     C                     MOVEL*BLANKS   XGFNAM 40
     C                     MOVELCTLNAM    XGFNAM
     C*
    ?C* Get the screen system date with the century inclusive
    ?C*
     C                     CALL 'DATGET'
     C                     PARM 0         QDATE   60       system date
    ?C*
     C                     Z-ADD0         XCENT   10       system cent
     C                     Z-ADD0         XDATE   60       system date
     C                     CALL 'DAT508'
     C                     PARM           SCDATE           With Century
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
     C                     MOVELINDATE    DAY     20
     C*
     C           CURYM     CHAINSGMTRD               87
     C  N87                Z-ADDSGMPRD    PDAY    20
     C   87                DO
     C                     MOVELERR,10    ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C*
     C                     Z-ADDCURYM     YYMM
     C*
     C           DAY       IFGE PDAY
     C           YYMM      ADD  1         YYMM
     C                     MOVE YYMM      MTH     20
     C           MTH       IFGT 12
     C           YYMM      ADD  88        YYMM
     C                     ENDIF
     C                     ENDIF
     C*
     C                     Z-ADD0         WFIDFR
     C                     Z-ADD0         WFIDTO
     C                     MOVEL*BLANK    WFRDSC
     C                     MOVEL*BLANK    WTODSC
     C           INNUMB    IFNE 0
     C           INNUMB    SETLLSFRUAL
     C           INNUMB    READESFRUAL                   98
     C           *IN98     DOWEQ'0'
     C           WFIDFR    IFEQ 0
     C                     Z-ADDSFULID    WFIDFR
     C                     ENDIF
     C                     Z-ADDSFULID    WFIDTO
     C           INNUMB    READESFRUAL                   98
     C                     ENDDO
     C*
     C                     MOVEL*BLANK    WFRDSC
     C                     MOVEL*BLANK    WTODSC
     C           WFIDFR    CHAINSFCMST               98
     C  N98                MOVELSFFRDS    WFRDSC
     C           WFIDTO    CHAINSFCMST               98
     C  N98                MOVELSFFRDS    WTODSC
     C                     ENDIF                           INNUMB<>0
     C*
    ?C           START     TAG
     C                     EXFMTSCRN1
     C                     MOVEA'0000000' *IN,21
     C                     MOVEL*BLANKS   ERROR
     C*
     C   KA                DO
     C                     MOVE 'KA'      CMDKEY
     C                     GOTO END
     C                     ENDDO                           KA
     C*
    ?C* Validate Frachise/Licensee Id from
     C                     MOVEL*BLANK    WFRDSC
     C           WFIDFR    IFEQ 0
     C                     MOVELERR,11    ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ELSE
     C           KUAL1     CHAINSFRUAL               98
     C   98                DO
     C                     MOVELERR,14    ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDDO
     C           WFIDFR    CHAINSFCMST               98
     C  N98                MOVELSFFRDS    WFRDSC
     C   98                DO
     C                     MOVEL*BLANK    WFRDSC
     C                     MOVELERR,13    ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
    ?C* Validate Frachise/Licensee Id to
     C                     MOVEL*BLANK    WTODSC
     C           WFIDTO    IFEQ 0
     C                     MOVELERR,12    ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ELSE
     C           KUAL2     CHAINSFRUAL               98
     C   98                DO
     C                     MOVELERR,14    ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C*
     C           WFIDTO    CHAINSFCMST               98
     C  N98                MOVELSFFRDS    WTODSC
     C   98                DO
     C                     MOVEL*BLANK    WTODSC
     C                     MOVELERR,13    ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
    ?C* Validate Licensee Id From >= Licensee To
     C           WFIDTO    IFLT WFIDFR
     C                     MOVELERR,15    ERROR
     C                     SETON                     2223
     C                     GOTO START
     C                     ENDIF
    ?C* Validate Generate Yr/Mth
     C           YYMM      IFEQ *ZERO
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDYYMM      TEMMM
     C                     Z-ADD01        TEMDD
     C                     Z-ADDTEMDAT    XYYMM   80        YMD
     C                     Z-ADD0         ZYYMM   80        DMY
     C                     CALL 'DAT507'
     C                     PARM XYYMM     INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           ZYYMM     PARM           OTDATE  80        DMY
     C*
    ?C*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,6     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
    ?C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF                           YYMM >0
     C*
22067C***        YYMM      IFGT CURYM
  |  C*                    MOVELERR,7     ERROR
  |  C*                    SETON                     21
  |  C*                    GOTO START
22067C***                  ENDIF
    ?C*
    ?C* Validate Item  Yr/Mth
     C           ITMYM     IFEQ *ZERO
     C                     MOVELERR,1     ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDITMYM     TEMMM
     C                     Z-ADD01        TEMDD
     C                     Z-ADDTEMDAT    XYYMM   80        YMD
     C                     Z-ADD0         ZYYMM   80        DMY
     C                     CALL 'DAT507'
     C                     PARM XYYMM     INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           ZYYMM     PARM           OTDATE  80        DMY
     C*
    ?C*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,6     ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ENDIF
    ?C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     24
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF                           ITMYM>0
     C*
    ?C* Item yr/mth
     C           ITMYM     IFGT YYMM
     C                     MOVELERR,16    ERROR
     C                     SETON                     2124
     C                     GOTO START
     C                     ENDIF
     C*
     C*
     C****       YYMM      CHAINSFLPRD               98
     C**N98                DO
     C                     SETOF                     11    Rec Found
     C           YYMM      SETLLSFLPRD
     C           YYMM      READESFLPRD                   98
     C           *IN98     DOWEQ'0'
     C           SFLLID    IFGE WFIDFR
     C           SFLLID    ANDLEWFIDTO
     C                     SETON                     11
     C                     LEAVE
     C                     ENDIF
     C           YYMM      READESFLPRD                   98
     C                     ENDDO
     C*
     C* If there is rec found,
     C   11                DO
     C                     MOVELERR,8     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C*
     C***        YYMM      CHAINSFRDTL               96
     C           YYMM      SETLLSFRDTL
    ?C           NXTDTL    TAG
     C           YYMM      READESFRDTL                   96
     C  N96                DO
     C           SFRLID    IFGE WFIDFR
     C           SFRLID    ANDLEWFIDTO
     C           SFRAYM    IFEQ ITMYM
     C                     MOVELERR,9     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C                     GOTO NXTDTL
     C                     ENDDO
    ?C*
     C  NKG                GOTO START
    ?C*
     C                     MOVE 'KG'      CMDKEY
     C*
    ?C           END       TAG
     C                     SETON                     LR
     C*
     O* T A B L E S
     O*=====================================================================
**
   Yr/Mth cannot be blank.                                  01
                Invalid Run at Date entered.                02
         Run at Date cannot be before Current Date.         03
   Run at Time can only be 0 if the Run at Date is blank.   04
               Invalid Run at Time entered.                 05
           Year/Month must be in YYYYMM format.             06
   Year/Month must not be FUTURE month !                    07
 Satellite Yr/Mth data had already processed, please check !08
 Records for the Year/Month had been created, pls check !   09
 TeacherPayroll/Royalty Processing Day not being set up !   10
 Satellite Id From must be entered.                         11
 Satellite Id To must be entered.                           12
 Satellite Id not valid Id.                                 13
 You are not authorised to access this Id.Pls check.        14
 Satellite Id To must >= Satellite Id To.                   15
 Item Yr/Mth cannot be > Generation Yr/Mth.                 16
```

### B.3 SFC781FM.DSPF (80 lines)

```
     A*%%TS  SD  20150608  170619  TAYLH       REL-V7R1M0  5770-WDS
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
     A*%%TS  SD  20150514  082106  TAYLH       REL-V7R1M0  5770-WDS
     A                                      CF07
     A                                      CF01
     A                                      KEEP
     A                                  2  2'SFC781'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 18'   Generate Monthly Data For Satel-
     A                                      lite  '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A            CTLSCR    R        O 21  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                 22  2'Cmd 01= Return'
     A                                      COLOR(WHT)
     A            ERROR         60A  O 20 11COLOR(RED)
     A                                  5  4'Generate Data For :'
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                  7  4'Satellite Id From..:'
     A                                      COLOR(WHT)
     A            WFIDFR         3Y 0B  7 25
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A                                      COLOR(TRQ)
     A            YYMM           6Y 0B 12 25
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A                                      COLOR(TRQ)
     A                                 22 65'Cmd 07= Accept'
     A                                      COLOR(RED)
     A                                 12 33'(yyyymm)'
     A                                      COLOR(WHT)
     A                                 12  4'Generate Year/Month:'
     A                                      COLOR(WHT)
     A            WFRDSC        40A  O  7 33
     A            WFIDTO         3Y 0B  9 25
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A                                      COLOR(TRQ)
     A            WTODSC        40A  O  9 33
     A                                  9  4'Satellite Id To....:'
     A                                      COLOR(WHT)
     A                                 14  4'For Item Year/Month:'
     A                                      COLOR(WHT)
     A                                 14 33'(yyyymm)'
     A                                      COLOR(WHT)
     A            ITMYM          6Y 0B 14 25
     A  24                                  DSPATR(RI)
     A  24                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A                                      COLOR(TRQ)
```

## Appendix C: Prompt Version History

| Version | Date | Prompt basis | Notes |
|---|---|---|---|
| 2.0 | 2026-12-20 | 00_PROMPTS\BUSINESS_VIEW_PROMPT.md (v2 Business View) | Initial reverse-engineered documentation generated offline from the staged sources SFC781CL.CLP (72 lines), SFC781.RPG (343 lines), SFC781FM.DSPF (80 lines). Business Rules Wiki, User Stories and ERD embedded verbatim (sections 8, 9, 9A). Batch engine SFC751 and the DDS of SFCMST/SFRUAL/SGMTRD/SFLPRD/SFRDTL are not staged; their behaviour is marked "Unable to determine from source code." |

## Appendix D: Program Call Matrix

| # | Caller | Called | Mechanism | Parameters (as staged) | Purpose |
|---|---|---|---|---|---|
| 1 | SFC781CL | SGM580 | CALL PGM (lines 38-39) | 'SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL | school-user authorization gate (PRGNM 'SFC781', min level 1) |
| 2 | SFC781CL | SFC781 | CALL PGM (lines 45-46) | &INNBR &KEY1 &FIDFR &FIDTO &YYMM &ITMYM | selection panel |
| 3 | SFC781CL | MENU16 | CALL PGM (lines 54-55) | &CTLQS(8228) &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL | option value lookup; result copied to &JOBQ (line 57) and never used |
| 4 | SFC781CL | SFC751 | SBMJOB CMD(CALL PGM) (lines 67-68) | &FIDFRC &FIDTOC &YYMMC &ITMYMC, JOB(SFC751) | detached batch generation (program not staged) |
| 5 | SFC781CL | MSGJOBQ | CALL PGM (line 70) | 'SFC751' | announce the submitted job |
| 6 | SFC781 | DATGET | CALL (lines 62-63) | 0, QDATE 60 | system date |
| 7 | SFC781 | DAT508 | CALL (lines 67-68) | SCDATE (with century) | century-inclusive date for the header |
| 8 | SFC781 | DAT507 | CALL x3 (lines 71-75; 198-202; 245-249) | startup: SCDATE DMY to OTDATE YMD; per pass: XYYMM YMD to OTDATE(ZYYMM) DMY | date format conversion |
| 9 | SFC781 | SGM525 | CALL x2 (lines 206-208; 253-255) | ZYYMM INDATE 80, flag ERRFDT 1 | calendar validity of the month |
| 10 | SFC781 | DAT506 | CALL x2 (lines 216-219; 263-266) | ZYYMM INDATE 80, flag ERRFDT 1, ERROR 60 | year-range check (option keys 9911/9912) |

---

*Document standard: Business View v2 | Generated 2026-12-20 from staged sources in 01_SOURCE_FILE\SFC781CL_Generate_Satellite_Monthly_Data (SFC781CL.CLP, SFC781.RPG, SFC781FM.DSPF). All behaviour stated here is traced to those sources; anything not traceable is marked "Unable to determine from source code."*

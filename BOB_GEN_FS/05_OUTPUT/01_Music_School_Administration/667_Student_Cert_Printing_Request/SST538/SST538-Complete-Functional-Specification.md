# SST538 -- Student Cert. Printing Request
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 (also BR wiki section 5) |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.7) |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (embedded verbatim)
9. User Stories (embedded verbatim)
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

**Student Cert. Printing Request** (menu S667) is the interactive front end of
the student-certificate printing chain. A single 24x80 panel collects four
criteria -- a one-character **certificate type** (validated against the shared
value table `SGUCTY`, with a `?` pick-list), a single **printing month**
(YYYYMM, calendar- and range-checked), an optional **school/store** (blank =
"ALL SCH", otherwise validated against `TBLSTR`) and an optional **course unit
code** (blank = "ALL CRSE", otherwise validated against the course-unit master
`SGMCCUL1` and cross-checked so that the unit's own certificate type equals
the selected type). F1 ("Cmd 01 = Return") exits; F7 ("Cmd 07 = Accept"), only
after a fully valid pass, hands the criteria to worker program **SST539** as
an eight-parameter CALL and immediately clears the panel for the next
request.

The module itself prints nothing and writes no data: every file access is a
read used for validation or display. What SST539 does with an accepted
request is the module's dominant documentation gap -- SST539 is **not
staged**, and everything behind the hand-off is marked "Unable to determine
from source code."

A prior scan suspected the 280-line RPG of truncation (missing main loop,
"output specs before calculation specs"). The full line-by-line re-read
**disproved** this: the member holds a complete program (see section 1.2 and
Appendix B). The staged trio (CLP 31 lines, RPG 280 lines, DSPF 68 lines) is
internally consistent -- every field the program references exists on the
screen, and the single-month screen matches the single-month validation code.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST538CL.CLP | 31 | Controller: user retrieval, SGM580 authorization ('SCH', level 1, 'SST538'), call to the panel with a 5-digit number (always 0) |
| SST538.RPG | 280 | Request panel: MENUCTL captions, date services, full criteria validation, F1 exit, F7 hand-off to SST539, field reset loop |
| SST538FM.DSPF | 68 | Display file: SCRN1 (single record format), CF01/CF07, error line, MENUCTL caption fields |
| (shared, read-only) SGM580, DATE10, DAT507, SGM525, DAT506, TBLF03, TBLF04, MENUCTL, TBLSTR, TBLFLD, SGMCCUL1 | -- | staged under `01_SOURCE_FILE\_SUBPROGRAMS\`; interfaces documented, behaviour not re-specified |

### 1.2 Scope

In scope: the authorization gate, the panel's field set and display rules, the
complete validation chain, the F1/F7 semantics, and the exact content of the
hand-off to SST539.

Source-completeness verification (truncation check): *ENTRY PLIST at line 31;
`START` tag line 56; `EXFMT SCRN1` line 58; full validation chain lines
62-177; `CALL 'SST539'` lines 179-187; field reset and loop-back lines
189-197; `END` tag line 199 with `SETON LR` (200) and `RETRN` (201); three
balanced subroutines CHKSTR (206-220), GETTYP (224-240), GETDSC (244-264);
the ERR message table at lines 267-279 sits **after** the calculation specs,
as O-specs must; the block "before the calculations" that triggered the false
alarm is the E-spec error-array declaration (line 16), correct normal OPM
ordering. No C-spec continuation column is set anywhere (column-8 audit). The
DSPF defines every field the RPG uses. **Verdict: staged source complete.**

Out of scope / not traceable: SST539 itself (unstaged) and anything it does;
the live contents of the SGUCTY type table and the OPTIONS year range (data);
the SGMCCU physical layout (file not staged). Those points state: "Unable to
determine from source code."

## 2. Program Overview

### 2.1 SST538CL.CLP (CLP, controller, 31 lines)

1. Declare working variables; `&PRGNM` is pre-set to `'SST538'` (line 13) --
   the controller authenticates under its own program name (no name quirk;
   contrast e.g. SGM664CL's 'SWS556').2. `RTVUSRPRF RTNUSRPRF(&ASUSR)` -- signed-on profile (line 20).
3. `CALL PGM(SGM580)` with parameters `'SCH' &ASUSR &MINLVL(=1) &INNBR(=0)
   &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL` -- the standard school-user
   authority check (line 21-22).
4. `IF &CANCOD *NE 'OK' THEN(GOTO END)` -- unauthorized users leave silently
   from the CLP; any refusal text is SGM580's own responsibility (line 23).
5. `CALL PGM(SST538) PARM(&INNBR)` -- the panel receives a 5-digit numeric
   that is always 0 here (line 29). Its downstream purpose (SST539 parameter
   8) is Unable to determine from source code.
6. `END:` `ENDPGM` -- nothing to clean up; no job submission in the
   controller.

Housekeeping observation: `&FLAG`, `&INCNTR`, `&NAME` and `&CMD` are declared
(5, 12, 9) and never used; `&INNBR` is initialized to 0 and never changed.

### 2.2 SST538.RPG (OPM RPG, 280 lines)

| Aspect | Value |
|---|---|
| Files | SST538FM (CF E WORKSTN); MENUCTL (I F E, UC -- record '1' CHAIN at startup); TBLSTR (I F E K); SGMCCUL1 (I F E K); GMCCTL1 -- **commented-out** F-spec, line 10 |
| E-list | ERR: 1 occurrence x 15 elements x 60 chars (line 16); the 10 defined message texts sit in the message-table block at lines 267-279 |
| SDS / DS | QPROG, QPARMS, QJOBN (244-253), QUSER (254-263), lines 18-23; TEMDAT(8)=TEMMM(1-6)+TEMDD(7-8) lines 25-28 |
| *ENTRY PLIST | INNUMB 5 0 (line 31-32) -- the controller's number, passed through to SST539 |
| Start-up | OPEN / CHAIN '1' (ind 99 untested) / CLOSE MENUCTL (34-36); DATE10 -> SYSDAT (40-41); TIME -> TTIME (43); DAT507 DMY->YMD -> CURDTE (45-50); CURYM = first 6 digits of CURDTE, never used later (54) |
| Panel loop | `START` TAG (56); EXFMT SCRN1 (58); MOVEA '000000' clears indicators 21-26 (59); ERROR blanked (60); F1 -> END (64-67); certificate-type checks (71-94); month checks (98-150); school checks (152-167); course-unit check (169-175); F7 gate `NKG GOTO START` (177) |
| Accept | CALL 'SST539' with CTYPE, CYYMM, WTRNUM, WTRNAM, WGUSNM, SGUNUM, WGUDSC, INNUMB (179-187); all criteria fields cleared (189-196); GOTO START (197) |
| Exit | `END` TAG, SETON LR, RETRN (199-201) |
| Subroutines | CHKSTR (206-220) school re-check; GETTYP (224-240) TBLF04 lookup of SGUCTY -> CERTXT; GETDSC (244-264) SGMCCUL1 chain + type match |
| Indicators | 21 school error; 23 course-unit error; 25 type error; 26 month error; 22/24 dormant (field attributes exist but are never set); 29 reset-only; 98/99 CHAIN hit indicators; *INKA = F1, *INGK = F7 |

### 2.3 SST538FM.DSPF (display file, 68 lines)

One record format `SCRN1`, `DSPSIZ(24 80 *DS3)`, `CHGINPDFT(CS)`, `PRINT`
capability (a screen-print facility the program never exercises). Key
enablement: `CF01` + `CF07` only. Layout: program id 'SST538' (1,2); centered
system banner CTLCTR from MENUCTL (1,18, reverse image); 'Date.:' + SYSDAT
8Y0 edited `DD/MM/YYYY` (1,63/70, underlined yellow); title "Student
Certificate Printing Request" (2,18); 'Time.:' + clock field at (2,70) -- the
DDS line 23 codes the field as `2 70TIME` without an explicit type/length
while the RPG fills field TTIME (RPG line 43); the exact clock binding is
Unable to determine from source code (see 23.2). Prompt area: 'Certificate
Type.:' label (5,16), CTYPE 1A input (5,35), red '?' hint (5,37), CERTXT 35A
pink description (5,39); 'Printing YYYYMM..' (7,16) with CYYMM 6Y0 zero-
suppressed (7,35); 'School/Store.....:' (9,16) with WTRNUM 3Y0 (9,35) and
WTRNAM 40A (9,39, underlined); 'Course Unit Code.:' (11,16) with WGUSNM 8A
(11,35) and WGUDSC 40A blue (11,44); SGUNUM 6Y0 zero-suppressed output
(12,35). Bottom: ERROR 60A highlighted+blinking (20,11), CTLSCR control line
from MENUCTL (21,2), legend 'Cmd 01 = Return' (22,2) and 'Cmd 07 = Accept'
(22,64, red).

## 3. Functional Specification

### 3.1 Purpose

Capture a valid, unambiguous student-certificate printing request (what type
of certificate, for which printing month, for which school scope, narrowed to
which course unit if any) and release it to the certificate-printing worker
program SST539 -- repeatedly within one authorized session.

### 3.2 Inputs (panel fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| Certificate Type | CTYPE | 1A ('?' browses SGUCTY) | yes | BR-003/004/005 (V1-V3) |
| Printing YYYYMM | CYYMM | 6Y0 zero-suppressed | yes | BR-006/007/008 (V4-V6) |
| School/Store | WTRNUM (+ WTRNAM display) | 3Y0 zero-suppressed | no (0 = all) | BR-010/011 (V7) |
| Course Unit Code | WGUSNM (+ WGUDSC, SGUNUM display) | 8A | no (blank = all) | BR-012/013 (V8-V9) |

There is deliberately no second ("To") month: the screen carries exactly one
month field and the code validates exactly one (BR-009).

### 3.3 Processing (accept path)

Every Enter or F7 runs the validation chain in fixed order (type -> month ->
school -> course unit); the first failure loads its message into the error
line, protects/prompts the offending field and redisplays. F7 with a clean
pass executes `CALL SST539` with: CTYPE (type code), CYYMM (YYYYMM), WTRNUM,
WTRNAM (name or "ALL SCH "), WGUSNM, SGUNUM (internal unit number), WGUDSC
(description or "ALL CRSE"), INNUMB (controller's 0). The criteria fields are
then cleared and SCRN1 redisplays -- the user can immediately enter the next
request. No confirmation message is produced by this program.

### 3.4 Outputs

- One CALL hand-off per accepted request (parameters only -- no record, no
  spool file, no job submission inside this module).
- Screen feedback: the blinking error line, the type description, the school
  name and the course-unit description/number displays, and the two MENUCTL
  caption lines.
- Printed output: none from this program; whatever SST539 produces is
  "Unable to determine from source code."

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S667 "Student Cert. Printing Request" | entry (exact menu number not confirmed from source) |
| Controller | SST538CL | SGM580 gate + CALL of the panel; no job handling |
| Presentation | SST538FM.SCRN1 | single panel, CF01/CF07 |
| Application logic | SST538.RPG | validation chain + hand-off + field reset |
| Data access | MENUCTL/TBLSTR/SGMCCUL1 (R), TBLFLD via utilities (R) | read-only |
| Services | SGM580, DATE10, DAT507, SGM525, DAT506, TBLF03, TBLF04 | family utilities (staged) |
| Downstream worker | SST539 | **NOT STAGED** -- receives the request |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu option S667 runs `SST538CL`: profile read via RTVUSRPRF; SGM580
   called ('SCH', min level 1, PRGNM 'SST538'); reply code other than 'OK'
   -> immediate exit.
2. `SST538` startup: MENUCTL record '1' read for the banner/control texts;
   DATE10 fetches the system date for the screen; DAT507 normalizes it to
   YMD (CURDTE); the clock field is loaded.
3. Panel loop at `START`: EXFMT SCRN1 clears indicators 21-26 and the error
   line. F1 -> exit (END). Otherwise: blank type -> msg 07; '?' -> SGUCTY
   pick list via TBLF03; TBLF04 validates the code and returns the
   description (invalid -> msg 08); month 0 -> msg 01; first-day-of-month
   calendar check via SGM525 (bad -> msg 04); year-range check via DAT506
   (bad -> utility message) -- and a redundant repeat of the same
   year-range check on the same value; school <> 0 -> TBLSTR chain (missing
   -> msg 06, found -> name) plus the redundant CHKSTR re-check; school 0 ->
   "ALL SCH "; unit blank -> "ALL CRSE" else GETDSC: SGMCCUL1 chain (missing
   -> msg 05, type mismatch -> msg 10, match -> description + number).
4. Without F7 the loop redisplays. With F7 on a clean pass: CALL SST539 with
   the eight parameters, then clear all criteria fields and redisplay.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu S667 Student Cert Printing Request] --> B[Controller SST538CL]
  B --> C{SGM580 reply OK}
  C -->|no| X[Exit without panel]
  C -->|yes| D[Panel SST538 display SCRN1]
  D --> E{Key}
  E -->|F1 return| Z[Exit no request]
  E -->|Enter or F7| F{Certificate type blank}
  F -->|yes| M7[Message 07] --> D
  F -->|no| G{Type equals question mark}
  G -->|yes| H[Browse SGUCTY pick list] --> I
  G -->|no| I{Type valid in SGUCTY}
  I -->|no| M8[Message 08] --> D
  I -->|yes| J{Printing month entered}
  J -->|no| M1[Message 01] --> D
  J -->|yes| K{Real month and year inside range}
  K -->|no| M4[Message 04 or range message] --> D
  K -->|yes| L{School number entered}
  L -->|no| N[Scope ALL SCH]
  L -->|yes| O{School exists in TBLSTR}
  O -->|no| M6[Message 06] --> D
  O -->|yes| P[Show school name]
  N --> Q{Course unit entered}
  P --> Q
  Q -->|no| R[Scope ALL CRSE]
  Q -->|yes| S{Unit exists and type matches}
  S -->|missing unit| M5[Message 05] --> D
  S -->|type mismatch| M10[Message 10] --> D
  S -->|ok| T[Show unit description and number]
  R --> U{F7 accept pressed}
  T --> U
  U -->|no| D
  U -->|yes| V[CALL SST539 with all criteria]
  V --> W[Clear fields] --> D
```

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | CLP: SGM580 CANCOD <> 'OK' | exit before the panel | CLP 21-23 |
| D2 | *INKA (F1) at the panel | GOTO END -> exit | RPG 64-67 |
| D3 | CTYPE blank | ERR,7, indicator 25, redisplay | RPG 71-75 |
| D4 | CTYPE = '?' | TBLF03 browse of table SGUCTY; chosen code or blank | RPG 77-88 |
| D5 | TBLF04 lookup fails (TBLYN <> 'Y') | ERR,8, indicator 25; else CERTXT = description | RPG 89-94, 224-240 |
| D6 | CYYMM = 0 | ERR,1, indicator 26 | RPG 98-101 |
| D7 | first-of-month not a real date (SGM525) | ERR,4, indicator 26 | RPG 102-126 |
| D8 | year outside OPTIONS range (DAT506) | utility message, indicator 26 | RPG 127-136 |
| D9 | (redundant) same DAT506 check on the same value | same outcome as D8 | RPG 142-150 |
| D10 | WTRNUM <> 0, not found in TBLSTR | ERR,6, indicator 21 | RPG 152-159 |
| D11 | WTRNUM <> 0, found | WTRNAM = STRNAM (then redundant CHKSTR repeat) | RPG 154, 166, 206-220 |
| D12 | WTRNUM = 0 | WTRNAM = 'ALL SCH ' | RPG 162-164 |
| D13 | WGUSNM blank | WGUDSC = 'ALL CRSE' | RPG 169-171 |
| D14 | WGUSNM not found in SGMCCUL1 | ERR,5, indicator 23 | RPG 247, 258-262 |
| D15 | found but SGUCTY (unit's type) <> CTYPE | ERR,10, indicator 23 | RPG 249-255 |
| D16 | found and type matches | WGUDSC = SGUDSC | RPG 250 |
| D17 | F7 not pressed (NKG) | redisplay | RPG 177 |
| D18 | F7 pressed with a clean pass | CALL SST539, clear fields, redisplay | RPG 179-197 |

Indicator map: **21** school-error prompt; **22** dormant (protect/no-display
attributes exist on the school fields, never set); **23** course-unit-error
prompt; **24** dormant (same attributes on the unit fields, never set);
**25** type-error prompt; **26** month-error prompt; **29** only ever reset
(CHKSTR line 218); **98/99** CHAIN hit indicators; ***INKA*** = F1,
***INGK*** = F7 ("Cmd 01/07" legend). `MOVEA '000000' *IN,21` (line 59)
clears indicators 21-26 on every screen read. The CHAIN hit indicators follow
this codebase's convention -- *ON = record not found -- consistent with the
shared DAT506 utility (see 23.2).

## 7. State Transitions

No persistent state exists. One authorized session:

`AUTHORIZED -> PANEL(SCRN1)` -> per pass: `REVALIDATED` (any failure: message
+ prompt, back to PANEL) or, on F7 with a clean pass, `REQUEST_RELEASED`
(SST539 called; fields cleared) -> `PANEL`. F1 from any state -> `EXIT`.
Session-level "scope memory" is purely visual: WTRNAM 'ALL SCH ' and WGUDSC
'ALL CRSE' are display sentinels recomputed each pass; indicators 21-26 are
reset at every screen read. After SST539 returns, the program holds no trace
of the released request -- there is no in-session request counter or list
(that would have to live in SST539; Unable to determine from source code.).

## 8. Business Rules

# Student Cert. Printing Request
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S667 | Primary Program: SST538 | Controller: SST538CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Student Cert.
Printing Request** module (menu S667). The module is a single interactive
request panel: the user chooses a certificate type, a printing month
(YYYYMM), optionally one school/store, and optionally one course unit, then
presses F7 to hand the request to the background certificate-printing worker
program **SST539**. The panel itself performs the selection and validation
only -- it prints nothing and updates no data. What SST539 actually does with
the accepted request cannot be documented from source because SST539 is not
among the staged sources ("Unable to determine from source code.").

The content is derived strictly from the staged source:

- `SST538CL.CLP` (controller, 31 lines)
- `SST538.RPG` (request panel, 280 lines)
- `SST538FM.DSPF` (display file, 68 lines, 1 record format: SCRN1)
- shared utility members used through their staged sources: `SGM580`
  (authorization), `DATE10`, `DAT507`, `SGM525`, `DAT506`, `TBLF03`, `TBLF04`
  and the table files `TBLSTR`, `TBLFLD`, `MENUCTL`, `SGMCCUL1`
  (all staged under `01_SOURCE_FILE\_SUBPROGRAMS\`).

**Source completeness:** an earlier scan flagged the 280-line RPG as possibly
truncated (no main loop spotted, "output block before calculation specs").
A full line-by-line re-read disproves this: the member contains a complete
program -- entry parameter list (line 31), screen loop `START`/`EXFMT SCRN1`
(lines 56-58), validation, the call to SST539 (line 179), the exit tag with
`SETON LR`/`RETRN` (lines 199-201), three balanced subroutines (lines
206-220, 224-240, 244-264) and the error-message table after the calculation
specs (lines 267-279). The "block before the calculations" is the error
array declaration (E-spec, line 16), which is normal OPM spec order. The
module is documented as complete.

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

Student completion certificates are produced on request through a small chain
of certificate-printing menu programs. This module is the **request panel**:
it captures *what* should be printed and hands it to a worker program.

The panel collects four criteria:

- **Certificate Type** -- one character, mandatory, must exist in the shared
  value table `SGUCTY`; typing `?` in the field opens a pick list of the
  valid types; the description of a valid type is shown beside the field.
- **Printing YYYYMM** -- the single month the request covers, mandatory,
  must form a real month and fall in the system's configured year range.
- **School/Store** -- optional 3-digit number; blank (zero) means all
  schools; an entered number must exist in the school/store table and its
  name is then shown (blank shows "ALL SCH").
- **Course Unit Code** -- optional 8-character code; blank means all course
  units (shown as "ALL CRSE"); an entered code must exist in the course-unit
  master and its own certificate type must equal the chosen type, otherwise
  the request is rejected.

On F7 (the screen legend prints "Cmd 07 = Accept") the eight values --
type, month, school number and name, course unit code, course-unit internal
number and description, plus the number passed in by the controller -- are
passed to program **SST539**; the panel is then cleared and redisplayed so
another request can be entered in the same session. F1 ("Cmd 01 = Return")
ends the program. The exact certificate-printing behaviour behind SST539 is
"Unable to determine from source code."

## 2. How to Access This Module

The module is reached from the music-school menu as option **S667** with menu
text "Student Cert. Printing Request" (exact menu number and menu file:
Unable to determine from source code.). The menu runs the controller
`SST538CL`, which performs the standard school-user authorization check and
then calls the panel `SST538`.

**Authorization call.** `SST538CL` retrieves the signed-on user profile and
calls `SGM580` (school user authority check) with system code 'SCH', minimum
level 1 and program name 'SST538'; if the reply code is not 'OK' the
controller exits immediately without showing the panel
(SST538CL.CLP lines 20-23). This is the family standard pattern (compare
S651/SPM798), not the GETUSR variant used by the IU-family controllers.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9) and in
`SST538-User-Stories.md`:

- **US-001** As a school administration user, only authorized users should
  reach the certificate-request panel.
- **US-002** As a school administration user, I want to choose a valid
  certificate type, with help picking one and its description shown back.
- **US-003** As a school administration user, I want to give the single
  printing month (YYYYMM) and have bad months rejected.
- **US-004** As a school administration user, I want to cover all schools or
  one school of my choice.
- **US-005** As a school administration user, I want to narrow the request
  to one course unit, and only if that unit belongs to the chosen
  certificate type.
- **US-006** As a school administration user, F7 should release the complete
  request to the printing system and reset the screen for the next request.
- **US-007** As a school administration user, F1 should let me leave without
  raising any request.

## 4. Business Rules

### BR-001 -- Only authorized school users may enter
The controller takes the signed-on profile (`RTVUSRPRF`) and calls `SGM580`
with system code 'SCH', minimum user level 1 and program name 'SST538'. Any
reply code other than 'OK' ends the controller before the panel is shown.
Source: SST538CL.CLP lines 20-23, 29.

### BR-002 -- The panel loops; F1 returns and F7 is the only executing key
The screen redisplay (`START` tag, `EXFMT SCRN1`) repeats after every entry
and after every accepted request. `*INKA` (F1, "Cmd 01 = Return") jumps
straight to the exit; the hand-off to the printing worker is guarded by
"if F7 was not pressed go back to the screen" (`NKG GOTO START`), so F7
("Cmd 07 = Accept", CF07) is the only key that releases a request. No other
function key is enabled (only CF01 and CF07 in the display file).
Source: SST538.RPG lines 56-67, 177-197, 199-201; SST538FM.DSPF lines 9-10,
29-31.

### BR-003 -- The certificate type is mandatory
A blank certificate type is rejected with message 07 "Certificate Type must
not be blank !" and the field is prompted (indicator 25).
Source: SST538.RPG lines 71-75.

### BR-004 -- Typing '?' in the type field opens a pick list
With the type field equal to '?', the shared table-browse utility `TBLF03`
lists the values of table `SGUCTY` and the chosen code is copied into the
field; nothing chosen leaves the field blank (which then fails BR-005). A
red '?' hint is printed on the screen next to the field.
Source: SST538.RPG lines 77-88; SST538FM.DSPF line 65.

### BR-005 -- The certificate type must exist in the SGUCTY table
The type is looked up through `TBLF04` in table `SGUCTY`; a type that is not
in the table is rejected with message 08 "Certificate Type not valid !".
When the type is valid, its 35-character description is fetched into the
pink description field beside the entry. (TBLF04 additionally supplies a
table default when the code is blank, but a blank code never reaches this
step because BR-003 rejects it first.)
Source: SST538.RPG lines 89-94 and subroutine GETTYP lines 224-240.

### BR-006 -- The printing month is required
A zero/blank printing month is rejected with the first message in the table,
whose text reads "Student YYYYMM From must not be blank !" (message 01), and
the field is prompted (indicator 26). The screen labels the field "Printing
YYYYMM" -- the message wording is a leftover from the payroll template this
program was copied from (see section 11).
Source: SST538.RPG lines 98-101; message table lines 267-279;
SST538FM.DSPF lines 36, 41.

### BR-007 -- The printing month must form a real month
The YYYYMM value is turned into the first day of that month (day 01),
converted between internal date formats with `DAT507`, and calendar-checked
with `SGM525` (which validates day-of-month including leap years). A failure
gives message 04 "Year/Month must be in YYYYMM format.".
Source: SST538.RPG lines 102-126.

### BR-008 -- The printing year must be inside the configured year range
`DAT506` compares the year of the converted month with the from-year and
to-year held in the system-options file OPTIONS (control entries 9911/9912);
out-of-range values are rejected with the utility's own message ("Year MUST
be within <from> and <to>."), indicator 26.
Source: SST538.RPG lines 127-136; DAT506.rpg lines 31-64.

### BR-009 -- One month only: there is no "month to" criterion
The screen carries exactly one month field, and the second validation block
(commented "Validate Year and month TOOM") merely re-runs the year-range
check on the same converted from-month value. The messages "Student YYYYMM
To must not be blank !" (02), "Payroll YYYYMM To must not be earlier than
YYYYMM From !" (03) and "Course Unit must not be blank !" (09) are defined
but never triggered, and the payroll wording in message 03 confirms
copy-paste residue rather than missing functionality.
Source: SST538.RPG lines 139-150 and message table lines 267-279;
SST538FM.DSPF line 36 (single month field CYYMM).

### BR-010 -- School/store is optional; zero means all schools
If the school number is zero/blank, the scope is every school: the name area
is filled with the text "ALL SCH". No further school processing happens in
that mode.
Source: SST538.RPG lines 162-164.

### BR-011 -- An entered school must exist in the school/store table
A non-zero school number is chained in `TBLSTR` (the store/school table,
keyed by store number): a hit copies the school name into the display field;
a miss is rejected with message 06 "School Selected does not exist !"
(indicator 21). The acceptance path repeats the same lookup in subroutine
CHKSTR (found -> refresh the name and release the field protection; the
repeat is redundant because the first lookup already stops bad numbers --
and its not-found branch would show the wrong text, message 01; in practice
that branch is unreachable).
Source: SST538.RPG lines 152-160, 165-167 and subroutine CHKSTR lines
206-220.

### BR-012 -- The course unit is optional; blank means all course units
A blank course-unit code sets the description area to the text "ALL CRSE"
and no unit check is performed.
Source: SST538.RPG lines 169-171.

### BR-013 -- An entered course unit must exist and match the certificate type
A non-blank course-unit code is chained in `SGMCCUL1` (a logical over the
course-unit master SGMCCU, keyed by course-unit number): a code that does
not exist is rejected with message 05 "Course Unit selected does not exist !"
(indicator 23); a code that exists must carry the same certificate type as
the one selected on the screen, otherwise message 10 "Course Unit Code not
exist for Certificate Type !" is shown (indicator 23). On a match the
course-unit description is displayed in blue, and the course unit's internal
number appears in the numeric field below (that number is also part of the
request handed to the worker program).
Source: SST538.RPG lines 173-175 and subroutine GETDSC lines 244-264;
SST538FM.DSPF lines 56-68.

### BR-014 -- F7 hands the request to the printing worker and resets the panel
With every check passed and F7 pressed, program `SST539` is called with
eight parameters: certificate type, printing month (YYYYMM), school number,
school name (possibly "ALL SCH"), course-unit code, course-unit internal
number, course-unit description (possibly "ALL CRSE") and the 5-digit number
the controller passed into this program (always 0 as staged -- the controller
never modifies it). The screen fields are then cleared and the panel
redisplays for the next request. No confirmation message is shown by this
program; the worker itself may display something but that cannot be
confirmed from source. What SST539 does with the request -- jobs, spool
files, lists -- is "Unable to determine from source code."
Source: SST538.RPG lines 177-197; SST538CL.CLP lines 8, 29.

### BR-015 -- The module changes no data; F1 leaves nothing behind
All database access in this module is read-only (menu captions from MENUCTL,
school names from TBLSTR, course-unit data from SGMCCUL1, type values through
the table utilities). The program writes no records, submits no jobs and
spools nothing itself; F1 exits with the same zero footprint. The banner and
control lines of the panel come from menu-control record 1 of MENUCTL.
Source: SST538.RPG lines 7-11, 34-36 (file declarations and MENUCTL read),
64-67, 199-201; SST538FM.DSPF lines 13, 28.

## 5. Process Flow

1. Menu option S667 runs `SST538CL`: current user retrieved, `SGM580`
   ('SCH', level 1, 'SST538'); reply not 'OK' -> exit.
2. `SST538` starts: reads the MENUCTL caption record, gets the system date
   (`DATE10`, `DAT507`), starts the clock field, then displays SCRN1.
3. F1 -> exit. Otherwise every entry runs the validation sequence:
   certificate type (blank / '?'-browse / table validity + description),
   printing month (required / real month / year range), school
   (0 = ALL SCH, else must exist in TBLSTR), course unit
   (blank = ALL CRSE, else must exist in SGMCCUL1 and match the type).
   Any failure shows its message and redisplays.
4. F7 with a clean pass -> `CALL SST539` with the eight criterion
   parameters; fields cleared; screen loops back for the next request.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu S667 Student Cert Printing Request] --> B[Controller SST538CL]
  B --> C{SGM580 reply OK}
  C -->|no| X[Exit without panel]
  C -->|yes| D[Panel SST538 display SCRN1]
  D --> E{Key}
  E -->|F1 return| Z[Exit no request]
  E -->|Enter or F7| F{Certificate type blank}
  F -->|yes| M7[Message 07] --> D
  F -->|no| G{Type question mark}
  G -->|yes| H[Browse SGUCTY pick list] --> I
  G -->|no| I{Type valid in SGUCTY}
  I -->|no| M8[Message 08] --> D
  I -->|yes| J{Printing month entered}
  J -->|no| M1[Message 01] --> D
  J -->|yes| K{Real month and year inside range}
  K -->|no| M4[Message 04 or range message] --> D
  K -->|yes| L{School number entered}
  L -->|no| N[Scope ALL SCH]
  L -->|yes| O{School exists in TBLSTR}
  O -->|no| M6[Message 06] --> D
  O -->|yes| P[Show school name]
  N --> Q{Course unit entered}
  P --> Q
  Q -->|no| R[Scope ALL CRSE]
  Q -->|yes| S{Unit exists and type matches}
  S -->|missing unit| M5[Message 05] --> D
  S -->|type mismatch| M10[Message 10] --> D
  S -->|ok| T[Show unit description and number]
  R --> U{F7 accept pressed}
  T --> U
  U -->|no| D
  U -->|yes| V[CALL SST539 with all criteria]
  V --> W[Clear fields] --> D
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | Certificate Type | required | msg 07 / ind 25 |
| V2 | Certificate Type | '?' opens the SGUCTY value list (TBLF03) | -- |
| V3 | Certificate Type | must exist in table SGUCTY (TBLF04) | msg 08 / ind 25 |
| V4 | Printing YYYYMM | required | msg 01 / ind 26 |
| V5 | Printing YYYYMM | must be a real month (SGM525 on the first day) | msg 04 / ind 26 |
| V6 | Printing YYYYMM | year within OPTIONS range (DAT506) | utility message / ind 26 |
| V7 | School/Store | if entered, must exist in TBLSTR | msg 06 / ind 21 |
| V8 | Course Unit Code | if entered, must exist in SGMCCUL1 | msg 05 / ind 23 |
| V9 | Course Unit Code | if entered, its certificate type must equal the selected type | msg 10 / ind 23 |

All validations run on every Enter/F7 pass in the fixed order above; the
first failure stops the pass (the screen is redisplayed with that message).

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Certificate type list | TBLFLD (table 'SGUCTY', via TBLF03/TBLF04) | Valid type codes and their descriptions |
| School/store master | TBLSTR | School number -> school name; validates an entered school |
| Course unit master | SGMCCU read through logical SGMCCUL1 | Unit description and the certificate type each unit carries |
| Menu control | MENUCTL | Screen header/control caption lines (record 1) |
| System options | OPTIONS (read inside DAT506) | Allowed year range for the printing month |
| Screen file | SST538FM | SCRN1 (DSPF) |
| Printing request | (logical) | The eight values handed to SST539 -- no physical file in this module |

Field-level detail is in the functional specification (section 12) and the
ERD document.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Staged |
|---|---|---|
| SGM580 | School user authority check (controller) | yes (_SUBPROGRAMS) |
| DATE10 | System date with century | yes (_SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY/YMD) | yes (_SUBPROGRAMS) |
| SGM525 | Calendar validity of the printing month | yes (_SUBPROGRAMS) |
| DAT506 | Allowed year range (reads OPTIONS) | yes (_SUBPROGRAMS) |
| TBLF03 | Value-table browse ('?' pick list on SGUCTY) | yes (_SUBPROGRAMS) |
| TBLF04 | Value-table lookup (validity + description) | yes (_SUBPROGRAMS) |
| SST539 | Certificate-printing worker -- receives the accepted request | **not staged** |

### Database Files Used

MENUCTL (captions), TBLSTR (school validation/names), SGMCCUL1 -> SGMCCU
(course units), TBLFLD via the table utilities (certificate types), OPTIONS
via DAT506 (year range), SST538FM (screen). Read-only.

## 9. Security and Authorization

- **Entry check:** SGM580 with system code 'SCH', minimum level 1 and
  program name 'SST538'; a non-'OK' reply exits silently from the controller
  (SGM580 itself is responsible for any refusal messaging).
- **Inside the panel:** there is no per-user school filter -- any authorized
  user may name any school that exists in TBLSTR (contrast the S661 panel,
  which checks the user's personal school list). Blank = all schools is
  accepted without further check; enforcement, if any, lives in SST539
  ("Unable to determine from source code.").
- IBM i object authority guards direct calls to SST538/SST538CL.

## 10. Error Messages

| Ref | Text (verbatim from the message table) | Used? |
|---|---|---|
| 01 | Student YYYYMM From must not be blank ! | yes (V4); also in the unreachable CHKSTR branch |
| 02 | Student YYYYMM To must not be blank ! | no -- dead text |
| 03 | Payroll YYYYMM To must not be earlier than YYYYMM From ! | no -- dead text, payroll residue |
| 04 | Year/Month must be in YYYYMM format. | yes (V5) |
| 05 | Course Unit selected does not exist ! | yes (V8) |
| 06 | School Selected does not exist ! | yes (V7) |
| 07 | Certificate Type must not be blank ! | yes (V1) |
| 08 | Certificate Type not valid ! | yes (V3) |
| 09 | Course Unit must not be blank ! | no -- dead text |
| 10 | Course Unit Code not exist for Certificate Type ! | yes (V9) |

`DAT506` may additionally place its own 34-character utility message ("Year
MUST be within <from> and <to>.") in the error line (V6). The error line is
displayed highlighted and blinking at row 20.

## 11. Known Gaps and Business Risks

1. **SST539 not staged (the core gap).** Everything the "printing request"
   actually triggers -- report generation, spool files, per-student
   certificates, any confirmation shown to the user -- is
   "Unable to determine from source code."
2. **Completeness verified.** The earlier "possibly truncated" scan is
   disproved (see About This Document); nothing suggests missing sections in
   the staged RPG/CLP/DSPF trio.
3. **Payroll-template residue.** Messages 02, 03 and 09 are never triggered;
   message 03 literally says "Payroll YYYYMM To ..."; message 01's wording
   ("Student YYYYMM From") does not match the screen label "Printing YYYYMM".
   The redundant second year-range check (BR-009) belongs to the same
   residue. A modern rebuild should either restore a genuine From/To month
   pair or clean the leftovers -- business intent beyond the single month
   is Unable to determine from source code.
4. **Unreachable wrong-message branch.** In CHKSTR the not-found branch
   would show message 01 instead of 06 (BR-011); unreachable today, but a
   maintenance trap if the earlier check is ever removed.
5. **No user-level school filtering and no post-accept confirmation**
   (sections 9 and BR-014) -- users get no on-screen acknowledgement that
   the request was accepted.
6. **Course unit fields inferred.** SGMCCUL1 is a logical over SGMCCU, but
   the SGMCCU physical file is not staged; the course-unit internal number
   shown on screen is inferred to come from the chained record (the RPG
   never assigns it anywhere else).
7. **Table contents not staged.** The actual SGUCTY certificate-type codes
   and the OPTIONS year-range values are data, not source --
   Unable to determine from source code.
8. **Purpose of the passed-in number unknown.** The controller passes a
   5-digit number (always 0) through to SST539; its intended use is
   Unable to determine from source code.
9. TBLSTR is the retail "MMS Store Table" reused as the school master; the
   school-name display (40 characters) is wider than the stored name (30).

## 12. Considerations for Modernisation

- The panel is a clean example of a criteria-collection screen: keep the
  four criteria and their validations, replace the hand-off by a typed
  request record/queue consumed by a printing service (today the hand-off is
  eight positional CALL parameters into an undocumented program).
- Restore an explicit "request accepted" confirmation and, ideally, a
  request-number echo -- both are missing from the interactive contract.
- Clean the payroll-residue messages and either drop the second date check
  or implement the From/To month pair the dead texts hint at (business
  decision; the current code proves single-month scope only).
- The '?' browse + value-table lookup maps directly onto a dropdown backed
  by a code table; TBLF03/TBLF04/TBLFLD can be retired together.
- Year-range validation (DAT506/OPTIONS) can become an application-level
  configuration item.

## 13. Modification History

| Date | Change |
|---|---|
| 2002-06-05 | Program written (header: SST538, "Student Certificate Printing Request", TeeCH); display file last changed 2002-07-23 (TEECH, REL-V4R4M0). |
| 2026-12-20 | Initial reverse-engineered document generated from staged sources (SST538CL.CLP 31 lines, SST538.RPG 280 lines, SST538FM.DSPF 68 lines); truncation concern investigated and disproved; no commented-out active code found (no column-7 '-' lines; one commented-out file declaration, GMCCTL1, at RPG line 10). |

## 9. User Stories

# Student Cert. Printing Request

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Student
Cert. Printing Request module (SST538CL/SST538) from the perspective of the
people who use it. Stories are written in plain business language, grouped
by theme, so that business stakeholders, product owners, and testers can
review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete. Where the staged sources
cannot prove a behaviour (above all: what the background worker program
SST539 does after the request is accepted), the criterion says exactly:
"Unable to determine from source code."

---

## Metadata

| Field | Value |
|---|---|
| Module | Student Cert. Printing Request (S667) |
| Primary Program | SST538 (request panel) |
| Controller | SST538CL |
| Printing worker | SST539 -- receives the accepted request; source not staged |
| Menu | Music-school menu option S667 "Student Cert. Printing Request" (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- student certificate production |
| Primary Users | School administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST538CL.CLP (31 lines), SST538.RPG (280 lines), SST538FM.DSPF (68 lines) -- staged complete; shared utilities staged in _SUBPROGRAMS |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Access | US-001 | Authorized entry only |
| E2 -- Setting the criteria | US-002, US-003, US-004, US-005 | Type, month, school and course unit with validation |
| E3 -- Releasing or dropping the request | US-006, US-007 | F7 accept-and-reset, F1 clean return |

---

## How to Access This Module

From the music-school menu, option **S667** ("Student Cert. Printing
Request") runs the controller `SST538CL`. The controller verifies the
signed-on user against the school-user authority program (system 'SCH',
minimum level 1, program 'SST538'); an unauthorized user never sees the
panel. The panel stays open in a loop: after each accepted request it clears
for the next one, and F1 leaves.

---

## Epic E1 -- Access

### US-001 -- Reach the panel only with school authorization

**As a** Yamaha music school administrator,
**I want** the certificate-printing request panel to accept me only when I am
a registered school user of at least the minimum level,
**so that** certificate production cannot be started by unrelated user
profiles.

**Acceptance criteria**

1. On entry the signed-on user profile is checked by the school authority
   program with program name 'SST538', system 'SCH', minimum level 1.
2. A reply other than 'OK' ends the request immediately -- the panel is not
   displayed and no printing worker is called.
3. A passing check shows the panel with the system name banner and control
   line taken from the shared menu-control file.

---

## Epic E2 -- Setting the criteria

### US-002 -- Choose a valid certificate type, with help

**As a** school administration user,
**I want** to enter the one-character certificate type, or type '?' to pick
one from the maintained list and see its description,
**so that** the request points at a real certificate type and I can see in
plain words which one I chose.

**Acceptance criteria**

1. A blank type is rejected: "Certificate Type must not be blank !" and the
   field is prompted.
2. Typing '?' opens a pick list of the codes of certificate-type table
   SGUCTY; a chosen code is placed in the field; abandoning the list leaves
   the field blank.
3. A code that is not in the table is rejected: "Certificate Type not
   valid !".
4. For a valid code, the table description (up to 35 characters) is shown
   beside the field.

### US-003 -- Give the single printing month

**As a** school administration user,
**I want** to enter the one YYYYMM month the certificate run covers and have
impossible months rejected,
**so that** the printing request filters on a real, allowed month.

**Acceptance criteria**

1. A blank month is rejected (message 01; note: its text still says
   "Student YYYYMM From must not be blank !" -- legacy wording of the
   payroll template this screen was built from).
2. A value that does not form a real calendar month (checked as the first
   day of that month) is rejected: "Year/Month must be in YYYYMM format.".
3. A year outside the system's configured range is rejected with the
   utility message naming the allowed from/to years.
4. There is only one month on the screen -- no "to" month exists in this
   version (the unused messages about a "YYYYMM To" are dead text).

### US-004 -- Cover all schools or exactly one school

**As a** school administration user,
**I want** to leave the school field blank for all schools, or enter one
3-digit school number whose name is displayed back,
**so that** the request scope is unambiguous.

**Acceptance criteria**

1. Blank/zero school: the scope is all schools and the text "ALL SCH" is
   shown in the name area.
2. An entered school must exist in the school/store table; otherwise
   "School Selected does not exist !" is shown.
3. A valid school number displays the school's name beside the field.
4. (Known gap, acknowledged) The panel does not restrict the choice to the
   schools an individual user is responsible for; no further school-scope
   filtering is visible in this module -- downstream behaviour is
   "Unable to determine from source code."

### US-005 -- Narrow to one course unit of the chosen type

**As a** school administration user,
**I want** to leave the course unit blank for all units, or enter a course
unit code that is checked against the certificate type I chose,
**so that** certificates are requested only for units that really belong to
that certificate type.

**Acceptance criteria**

1. Blank course unit: the scope is all course units and the text "ALL CRSE"
   is shown in the description area.
2. A code that does not exist in the course-unit master is rejected:
   "Course Unit selected does not exist !".
3. An existing code whose certificate type differs from the selected type
   is rejected: "Course Unit Code not exist for Certificate Type !".
4. On a match, the unit's description is displayed and the unit's internal
   number appears in the field below, ready to be handed over with the
   request.

---

## Epic E3 -- Releasing or dropping the request

### US-006 -- Release a complete request and continue with the next one

**As a** school administration user,
**I want** F7 ("Cmd 07 = Accept") to pass my complete, validated criteria to
the certificate-printing system and immediately clear the screen,
**so that** I can queue several requests one after another during my
session.

**Acceptance criteria**

1. F7 releases the request only when all validations of US-002 to US-005
   pass; otherwise the failing message is shown and nothing is released.
2. The hand-off carries exactly: certificate type, printing month (YYYYMM),
   school number, school name (or "ALL SCH"), course unit code, course-unit
   internal number, course-unit description (or "ALL CRSE"), and the 5-digit
   number the controller passed in (always 0 as staged).
3. After the hand-off all criteria fields are cleared and the panel is
   redisplayed.
4. The panel itself shows no "request accepted" confirmation (known gap --
   see Known Gaps). What happens behind the hand-off -- jobs, lists, printed
   certificates -- is "Unable to determine from source code." (worker
   program SST539 not staged).

### US-007 -- Leave without releasing anything

**As a** school administration user,
**I want** F1 ("Cmd 01 = Return") to end the panel at any time,
**so that** a half-entered or mistaken request is dropped without trace.

**Acceptance criteria**

1. F1 exits the panel immediately, even with data typed into the fields.
2. No printing worker call is made and nothing is written: the module's
   database use is read-only.
3. Re-entry starts with the stored screen state; this module itself stores
   no request data between sessions.

---

## Known Gaps and Business Risks

1. **The heart of the process is unstaged.** What the accepted request
   becomes (batch jobs, spooled certificates, per-student output) lives in
   SST539 -- "Unable to determine from source code."
2. **No acceptance feedback**: the screen simply clears after F7; a mistyped
   but valid-looking request gives no visible confirmation to catch it.
3. **Legacy wording** (message 01/03 payroll text, unused "YYYYMM To"
   messages) can confuse users and testers; the screen has a single month.
4. **No per-user school restriction** in the panel (US-004 AC4).
5. **Staged sources themselves are complete** -- the earlier suspicion that
   the RPG was truncated was investigated and disproved line by line.

## Considerations for Modernisation

- Replace the positional 8-parameter CALL hand-off with a versioned request
  object (type, period, school scope, unit scope, requester, timestamp) so
  that the certificate service behind today's SST539 can be re-implemented
  independently.
- Add an acknowledgement with a request reference after acceptance.
- Turn the '?' code browse into a searchable dropdown; keep the code table
  (SGUCTY) as the master data.
- Consider a genuine From/To month range only if the business asks for it --
  the current code proves single-month scope; the dead "To" messages alone
  are not a requirement.

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-001 | BR-001 | SST538CL.CLP lines 20-23, 29 |
| US-002 | BR-003, BR-004, BR-005 | SST538.RPG lines 71-94, 224-240 |
| US-003 | BR-006, BR-007, BR-008, BR-009 | SST538.RPG lines 98-150 |
| US-004 | BR-010, BR-011 | SST538.RPG lines 152-167, 206-220 |
| US-005 | BR-012, BR-013 | SST538.RPG lines 169-175, 244-264 |
| US-006 | BR-002, BR-014 | SST538.RPG lines 177-197 |
| US-007 | BR-002, BR-015 | SST538.RPG lines 64-67, 199-201 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SST538CL_Student_Cert_Printing_Request*

## 9A. Embedded ERD (Business View)

# Student Cert. Printing Request

## Entity Relationship Diagram (Business View)

> **Module:** Student Cert. Printing Request (SST538CL / SST538)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (module), BIBASSRC/CTLSRC (shared utilities), _SUBPROGRAMS staged copies
> **Physical Files:** TBLFLD (certificate-type table 'SGUCTY'), TBLSTR, SGMCCU (read via SGMCCUL1), MENUCTL, OPTIONS (read inside DAT506); SST538FM is a display file (not an entity)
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
| USER | (resolved inside SGM580; no file read by this module) | user profile | Authorization gate at entry ('SCH', level 1, program 'SST538') |
| CERTIFICATE_TYPE | TBLFLD (rows with table name 'SGUCTY', read via TBLF03/TBLF04) | table name + value | Valid one-character certificate types and their 35-char descriptions; optional default row |
| SCHOOL_STORE | TBLSTR | store/school number (STRNUM) | Validates an entered school and supplies its name; blank = all schools |
| COURSE_UNIT | SGMCCU via logical SGMCCUL1 | course unit number (SGUSNM) | Validates an entered course unit, supplies its description, internal number and the certificate type it belongs to |
| MENU_CONTROL | MENUCTL | control record '1' | Screen header/control caption lines |
| SYSTEM_OPTION | OPTIONS (read inside DAT506, entries 9911/9912) | option number | From-year / to-year bounds for the printing month |
| CERT_PRINT_REQUEST | (no physical file -- 8-parameter call to SST539) | n/a | The accepted criteria: type, month, school no+name, unit code, unit no, unit description, caller number |

This module **writes nothing**; every access is a read used for validation
or display. The persistent certificate output, if any, is produced by
SST539 (not staged).

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ CERT_PRINT_REQUEST : "raises authorized requests"
    CERTIFICATE_TYPE ||--o{ COURSE_UNIT : "each unit carries one type"
    CERTIFICATE_TYPE ||--o{ CERT_PRINT_REQUEST : "exactly one type per request"
    SCHOOL_STORE |o--o{ CERT_PRINT_REQUEST : "one school or all schools"
    COURSE_UNIT |o--o{ CERT_PRINT_REQUEST : "optional unit narrowing"
    SYSTEM_OPTION ||--o| CERT_PRINT_REQUEST : "bounds the printing year"
    MENU_CONTROL ||--o| CERT_PRINT_REQUEST : "supplies panel captions"

    USER {
        string USER_PROFILE "signed-on profile passed to SGM580"
        numeric USER_LEVEL "level returned by the authority check"
    }

    CERTIFICATE_TYPE {
        string TABLE_NAME "SGUCTY"
        string TYPE_CODE "one character used on screen"
        string TYPE_DESCRIPTION "up to 35 characters shown in pink"
        string DEFAULT_FLAG "Y if this value is the table default"
    }

    SCHOOL_STORE {
        numeric SCHOOL_NO "3-digit store or school number"
        string SCHOOL_NAME "30-character name shown on screen"
    }

    COURSE_UNIT {
        string UNIT_CODE "8-character course unit number"
        string UNIT_DESCRIPTION "description shown in blue"
        string UNIT_CERT_TYPE "certificate type this unit belongs to"
        numeric UNIT_INTERNAL_NO "internal number displayed and forwarded"
    }

    CERT_PRINT_REQUEST {
        string CERT_TYPE "accepted certificate type"
        numeric PRINT_MONTH "single printing YYYYMM"
        numeric SCHOOL_NO "0 means all schools"
        string SCHOOL_TEXT "school name or ALL SCH"
        string UNIT_CODE "blank means all course units"
        numeric UNIT_NO "internal number from the unit master"
        string UNIT_TEXT "unit description or ALL CRSE"
        numeric CALLER_NUMBER "5-digit number passed in, always 0 as staged"
    }

    SYSTEM_OPTION {
        numeric FROM_YEAR "earliest allowed year"
        numeric TO_YEAR "latest allowed year"
    }

    MENU_CONTROL {
        string CENTERED_SYSTEM_NAME "banner line"
        string SCREEN_CONTROL_TEXT "control line above the keys"
    }
```

## 3. Entity Definitions

### 3.1 USER (resolved inside SGM580; no physical file in this module)

The signed-on profile (taken from the CLP with RTVUSRPRF) is passed to the
school authority program with system code 'SCH', minimum level 1 and program
name 'SST538'. The user record layout belongs to SGM580's own files and is
outside this module. A non-'OK' reply prevents the panel from opening.

### 3.2 CERTIFICATE_TYPE (TBLFLD, table 'SGUCTY', via TBLF03 / TBLF04)

A shared value table. Physical layout (staged TBLFLD.pf): unique key
(TBLNAM, TBLVAL), plus TBLDSC (35) and TBLDEF ('Y' if default). Every row
with TBLNAM = 'SGUCTY' is one certificate type code. TBLF03 browses these
rows for the '?' pick list; TBLF04 validates an entered code and returns the
description. The set of codes themselves is data -- "Unable to determine
from source code."

### 3.3 SCHOOL_STORE (TBLSTR)

The retail-era store table (DDS text "MMS Store Table") reused as the school
master. Key STRNUM (3S 0); the module reads STRNAM (30) for display. Any
existing school is acceptable -- there is no per-user restriction here.

### 3.4 COURSE_UNIT (SGMCCU via logical SGMCCUL1)

SGMCCUL1 is a UNIQUE logical over the course-unit master SGMCCU, keyed by
SGUSNM (course unit number); all master fields are available through it.
Fields demonstrably used: SGUDSC (description) and SGUCTY (the certificate
type the unit carries); the internal number SGUNUM shown on the screen and
forwarded to SST539 is inferred to be the same record's field (the RPG never
assigns it elsewhere) -- SGMCCU's physical layout is not staged, so that
detail is "Unable to determine from source code."

### 3.5 MENU_CONTROL (MENUCTL)

Record '1' (chained once at program start) supplies the centered system name
and the control-line text shown at rows 1 and 21 of the panel. The staged PF
member lists no key field although the CHAIN uses '1' -- the physical keying
is "Unable to determine from source code."

### 3.6 SYSTEM_OPTION (OPTIONS via DAT506)

The from/to year pair (entries 9911/9912) read inside the DAT506 utility;
they bound the year of the printing month. The OPTIONS layout belongs to
that shared file.

### 3.7 CERT_PRINT_REQUEST (logical)

The hand-off is a positional CALL to SST539: certificate type, printing
YYYYMM, school number, school name (or "ALL SCH"), course-unit code,
course-unit internal number, course-unit description (or "ALL CRSE"), and
the 5-digit number received from the controller (always 0 as staged). It is
never persisted by this module; SST539's treatment of it is
"Unable to determine from source code."

## 4. Relationship Descriptions

- Every CERT_PRINT_REQUEST names exactly one CERTIFICATE_TYPE (mandatory,
  table-validated).
- A request covers either all schools (school number 0, "ALL SCH") or one
  SCHOOL_STORE row; the SCHOOL_STORE cardinality is therefore 0..1 on the
  request side, "all schools" being a flag rather than a row.
- A request optionally narrows to one COURSE_UNIT (blank = "ALL CRSE"). If
  present, the unit's own certificate type must equal the request's type --
  the COURSE_UNIT-to-CERTIFICATE_TYPE link is enforced interactively
  (message 10).
- CERTIFICATE_TYPE rows (table SGUCTY) are the master data behind both the
  request field and the COURSE_UNIT type check.
- SYSTEM_OPTION bounds the request's printing year; MENU_CONTROL decorates
  the panel that produces the request.
- USER authorizes the whole session (entry gate only; no per-school
  linkage is applied in this module).

## 5. Key Design Notes

1. The request is pure state-in-memory: the entities are read, nothing is
   written, and the only "output" is the CALL parameter set. Rebuilding the
   hand-off as an explicit request record gives auditability for free.
2. Two business "scope" sentinels are string literals, not data: "ALL SCH "
   and "ALL CRSE" (school number 0 / blank unit code are the real signals).
3. The certificate type is the join concept of the whole certificate chain:
   the same SGUCTY table validates the screen entry, and the course-unit
   master carries per-unit types matched against it.
4. COURSE_UNIT validation reads the master through a dedicated logical
   (SGMCCUL1 keyed by unit number); the physical master SGMCCU is shared
   with course administration modules.

## 6. Known Gaps and Migration Notes

- SST539 (unstaged) defines what happens to a CERT_PRINT_REQUEST -- jobs,
  spooled certificate lists, per-student certificates -- "Unable to
  determine from source code."
- SGMCCU physical layout unstaged: SGUNUM/SGUDSC/SGUCTY are proven used,
  their storage proven only for the logical's key.
- The staged MENUCTL member shows no key field although the record is chained
  by '1'.
- TBLFLD holds the certificate types as *data*; the live code list must be
  extracted from the running system, not from source.
- The retail fields of TBLSTR (bank account, tax rates, ...) are irrelevant
  to this module; a modern school master can drop them.
- The single-month scope of the request may need to become a period if the
  dead "YYYYMM To" messages hint at a real requirement (business decision,
  not provable from code).

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD from staged sources (SST538CL.CLP, SST538.RPG, SST538FM.DSPF + staged shared utilities). Source-completeness verified; truncation concern disproved before writing. |

## 10. Validation Rules

| # | Field / condition | Rule | Message / indicator | Source |
|---|---|---|---|---|
| V1 | Certificate Type | required | ERR,7 / 25 | RPG 71-75 |
| V2 | Certificate Type | '?' triggers the SGUCTY pick list (TBLF03); abandon leaves the field blank | -- | RPG 77-88 |
| V3 | Certificate Type | code must exist in table SGUCTY (TBLF04) | ERR,8 / 25 | RPG 89-94, 224-240 |
| V4 | Printing YYYYMM | required | ERR,1 / 26 | RPG 98-101 |
| V5 | Printing YYYYMM | the YYYYMM month, taken as its first day, must be a real date (DAT507 + SGM525 incl. leap-year February) | ERR,4 / 26 | RPG 102-126 |
| V6 | Printing YYYYMM | year must lie in the OPTIONS-configured range (DAT506) | DAT506's own message / 26 | RPG 127-136 |
| V7 | School/Store | if non-zero, must exist in TBLSTR | ERR,6 / 21 | RPG 152-160 |
| V8 | Course Unit Code | if non-blank, must exist in SGMCCUL1 | ERR,5 / 23 | RPG 247, 258-262 |
| V9 | Course Unit Code | if entered, the unit's own certificate type must equal the selected type | ERR,10 / 23 | RPG 249-255 |

Order of execution per pass: V1, V2, V3, V4, V5, V6 (with the redundant
repeat D9), V7, V8, V9; the F7 test comes last (line 177), so F7 on invalid
data behaves exactly like Enter.

## 11. Business Objects

| Business object | Nature | Notes |
|---|---|---|
| Certificate printing request | logical, in-memory | eight criteria values; released once per F7, never persisted here |
| Certificate type | master data (TBLFLD row, table 'SGUCTY') | code + 35-char description + optional default flag |
| School scope | derived | one school (validated) or the sentinel 'ALL SCH ' (number 0) |
| Course unit scope | derived | one unit (validated + type-matched) or the sentinel 'ALL CRSE' (blank code) |
| Printing month | criterion | single YYYYMM, bounded by calendar validity and the OPTIONS year range |
| Error message | in-program message table | 10 texts, referenced ERR,1..ERR,10; 3 texts dead |
| Panel captions | MENUCTL record 1 | centered system name + control line |

## 12. Database Analysis

### 12.1 SST538FM (display file)

Record SCRN1 -- see section 14 for the field-by-field layout. Externally
described; the RPG has no independent field definitions.

### 12.2 MENUCTL (menu control file)

Staged PF record RMENUCTL: CTLNAM/CTLCTR (40, "system name", centered
variant), CTLSHT, CTLSCR (78, "screen name"), CTLUS1-5. The program OPENs,
CHAINs control record '1' (hit indicator 99 not tested -- a miss would leave
the caption fields blank), CLOSEs. CTLCTR/CTLSCR are shared by name with the
screen (rows 1 and 21). The staged member lists no key field although the
PF is CHAINed -- keying: Unable to determine from source code.

### 12.3 TBLSTR (school/store table)

Staged PF "MMS Store Table": key K STRNUM 3S 0; STRNAM 30 plus ~60 retail
fields irrelevant here. CHAIN on the entered school number; found -> the
name fills WTRNAM; missing -> ERR,6. Note the display field WTRNAM is 40
wide while STRNAM holds 30.

### 12.4 TBLFLD (value tables: 'SGUCTY'), via TBLF03 / TBLF04

Staged PF RTBLFLD: UNIQUE key (TBLNAM 6, TBLVAL 6), TBLDSC 35, TBLDEF 1
('Y' if default). Rows with TBLNAM='SGUCTY' are the certificate types.
TBLF04 (lookup) validates the entered code and returns the description;
TBLF03 (search screen) implements the '?' pick list. Live code contents are
data -- Unable to determine from source code.

### 12.5 SGMCCUL1 / SGMCCU (course units)

SGMCCUL1 (staged LF): UNIQUE, PFILE(SGMCCU), key K SGUSNM. Proven-referenced
fields through the logical: SGUDSC (description), SGUCTY (unit's certificate
type -- the cross-check of V9); SGUNUM (internal number shown at row 12 and
forwarded to SST539) is inferred to be the same record's field. The SGMCCU
PF is **not staged** -> its full layout is Unable to determine from source
code.

### 12.6 OPTIONS via DAT506 (year range)

DAT506 chains OPTIONS keys 9911/9912 for the from-year/to-year and returns
'Y' plus the text "Year MUST be within <from> and <to>." for an out-of-range
year (and also for a zero date). OPTIONS itself is a shared system-options
file (staged PF copy present in _SUBPROGRAMS).

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ CERT_PRINT_REQUEST : "raises authorized requests"
    CERTIFICATE_TYPE ||--o{ COURSE_UNIT : "each unit carries one type"
    CERTIFICATE_TYPE ||--o{ CERT_PRINT_REQUEST : "exactly one type per request"
    SCHOOL_STORE |o--o{ CERT_PRINT_REQUEST : "one school or all schools"
    COURSE_UNIT |o--o{ CERT_PRINT_REQUEST : "optional unit narrowing"
    SYSTEM_OPTION ||--o| CERT_PRINT_REQUEST : "bounds the printing year"
    MENU_CONTROL ||--o| CERT_PRINT_REQUEST : "supplies panel captions"

    USER {
        string USER_PROFILE "signed-on profile passed to SGM580"
        numeric USER_LEVEL "level returned by the authority check"
    }

    CERTIFICATE_TYPE {
        string TABLE_NAME "SGUCTY"
        string TYPE_CODE "one character used on screen"
        string TYPE_DESCRIPTION "up to 35 characters shown in pink"
        string DEFAULT_FLAG "Y if this value is the table default"
    }

    SCHOOL_STORE {
        numeric SCHOOL_NO "3-digit store or school number"
        string SCHOOL_NAME "30-character name shown on screen"
    }

    COURSE_UNIT {
        string UNIT_CODE "8-character course unit number"
        string UNIT_DESCRIPTION "description shown in blue"
        string UNIT_CERT_TYPE "certificate type this unit belongs to"
        numeric UNIT_INTERNAL_NO "internal number displayed and forwarded"
    }

    CERT_PRINT_REQUEST {
        string CERT_TYPE "accepted certificate type"
        numeric PRINT_MONTH "single printing YYYYMM"
        numeric SCHOOL_NO "0 means all schools"
        string SCHOOL_TEXT "school name or ALL SCH"
        string UNIT_CODE "blank means all course units"
        numeric UNIT_NO "internal number from the unit master"
        string UNIT_TEXT "unit description or ALL CRSE"
        numeric CALLER_NUMBER "5-digit number passed in, always 0 as staged"
    }

    SYSTEM_OPTION {
        numeric FROM_YEAR "earliest allowed year"
        numeric TO_YEAR "latest allowed year"
    }

    MENU_CONTROL {
        string CENTERED_SYSTEM_NAME "banner line"
        string SCREEN_CONTROL_TEXT "control line above the keys"
    }
```

## 13. Data Flow

In: signed-on user profile (job) -> SGM580 decision. Typed criteria on SCRN1
-> RPG fields. MENUCTL record 1 -> banner/control captions. TBLSTR -> school
name. SGMCCUL1 -> unit description/number/type check. TBLFLD via utilities
-> type description/pick list. OPTIONS via DAT506 -> year bounds message.
Out: one 8-parameter CALL to SST539 per accepted request (type, YYYYMM,
school no, school text, unit code, unit no, unit text, INNUMB=0). Screen-only
otherwise. No file is written by this module; the printed artifact, if any,
originates downstream of SST539 (unstaged).

## 14. User Interface Analysis

Single screen SCRN1 (24x80), business layout:

| Row | Content |
|---|---|
| 1 | 'SST538' id; centered system name (MENUCTL CTLCTR); 'Date.:' + system date DD/MM/YYYY (yellow underlined) |
| 2 | Title 'Student Certificate Printing Request' (reverse image); 'Time.:' + clock |
| 5 | 'Certificate Type.:' | 1-char entry at col 35; red '?' hint; description display (pink) at col 39 |
| 7 | 'Printing YYYYMM..' | 6-digit zero-suppressed entry at col 35 |
| 9 | 'School/Store.....:' | 3-digit zero-suppressed entry at col 35; 40-char school name (underlined) at col 39 |
| 11 | 'Course Unit Code.:' | 8-char entry at col 35; 40-char description (blue) at col 44 |
| 12 | course-unit internal number (zero-suppressed output) at col 35 |
| 20 | ERROR line (highlighted, blinking, 60 chars) |
| 21 | control line (MENUCTL CTLSCR, 78 chars) |
| 22 | 'Cmd 01 = Return' (white); 'Cmd 07 = Accept' (red) |

Field behaviour: error indicators prompt the offending field (25 type, 26
month, 21 school, 23 unit -- reverse image + cursor positioning). Indicators
22/24 carry dormant protect/no-display attributes for the school/unit fields
but are never set, so all fields stay visible and unprotected. The DSPF also
codes `PRINT` (print-this-screen support) and `CHGINPDFT(CS)`, neither
driven by the program. The clock field binding is anomalous in the staged
copy (DSPF line 23 `2 70TIME` without type/length vs RPG filling TTIME, line
43) -- Unable to determine from source code.

## 15. Reports

None. This module produces no print output and submits no jobs; certificate
output, if any, is generated by SST539 (not staged) -- Unable to determine
from source code.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Via | Purpose | Availability |
|---|---|---|---|
| SGM580 | CLP CALL | authority check ('SCH', min 1, 'SST538') | Available (staged _SUBPROGRAMS) |
| SST538 | CLP CALL | the panel itself | Available (this module) |
| DATE10 | RPG CALL 1x | system date with century | Available (staged _SUBPROGRAMS) |
| DAT507 | RPG CALL 2x | date format conversion DMY<->YMD | Available (staged _SUBPROGRAMS) |
| SGM525 | RPG CALL 1x | calendar validity of the month | Available (staged _SUBPROGRAMS) |
| DAT506 | RPG CALL 2x | configured year-range check | Available (staged _SUBPROGRAMS) |
| TBLF03 | RPG CALL 1x | '?' value pick list (SGUCTY) | Available (CTLSRC; staged copy) |
| TBLF04 | RPG CALL 1x | value lookup/description (SGUCTY) | Available (CTLSRC; staged copy) |
| SST539 | RPG CALL 1x | certificate-printing worker (the request hand-off) | **Not found** (not staged) |

### 16.2 Display Files

SST538FM (this module); SGM580FM inside SGM580; TBLF03FM inside TBLF03 (the
pick-list screen). All externally described.

## 17. Error Handling

No message file and no exceptions: the in-program ERR message table (section
10 of the BR wiki; RPG lines 267-279) supplies fixed texts, loaded into the
blinking error line and paired with field prompts. DAT506 contributes its own
34-char message for range failures. Authorization refusal is SGM580's
display; the CLP simply stops. Screen-level failures never abort the program
-- every validation ends in `GOTO START` (redisplay). There is no runtime
error handling beyond the OPM default (an unmonitored exception dumps the
job).

## 18. Security

Entry: SGM580 school-user check -- system code 'SCH', current profile
(RTVUSRPRF), minimum level 1, program name 'SST538'; non-'OK' -> immediate
exit (CLP 20-23). PRGNM matches the program's own name (no family quirk
here). Inside the panel: no per-user school filtering -- any authorized user
may enter any school existing in TBLSTR or request all schools; there is no
user master (MENUPRF) check. Any actual data-scope enforcement would have to
sit in SST539 -- Unable to determine from source code. Direct program calls
outside the menu are constrained only by IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  A[Music school menu option S667] --> B[SST538CL controller]
  B --> C[SGM580 authority check]
  B --> D[SST538 request panel]
  D --> E[DATE10 system date]
  D --> F[DAT507 date format]
  D --> G[SGM525 month validity]
  D --> H[DAT506 year range reads OPTIONS]
  D --> I[TBLF03 pick list reads TBLFLD]
  D --> J[TBLF04 lookup reads TBLFLD]
  D --> K[SST539 printing worker not staged]
```

| Level | Caller | Callee | Kind |
|---|---|---|---|
| 1 | menu (S667) | SST538CL | menu call |
| 2 | SST538CL | SGM580, SST538 | CALL |
| 3 | SST538 | DATE10, DAT507 (x2), SGM525, DAT506 (x2), TBLF03, TBLF04, SST539 | CALL |
| 3 | TBLF03/TBLF04 | TBLFLD, TBLF03FM (TBLF03 only) | file access |
| 3 | DAT506 | OPTIONS | file access |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  subgraph Controller
    CLP[SST538CL]
  end
  subgraph Panel
    RPG[SST538 RPG]
    DSP[SST538FM SCRN1]
  end
  subgraph Read-only data
    MCL[MENUCTL captions]
    TSTR[TBLSTR schools]
    CCUL[SGMCCUL1 over SGMCCU units]
    TFLD[TBLFLD value tables]
    OPTS[OPTIONS year range]
  end
  subgraph Shared services
    SGM[SGM580]
    DTS[DATE10 DAT507 SGM525 DAT506]
    TBF[TBLF03 TBLF04]
  end
  WRK[SST539 printing worker not staged]
  CLP --> SGM
  CLP --> RPG
  RPG --- DSP
  RPG --> MCL
  RPG --> TSTR
  RPG --> CCUL
  RPG --> TBF
  TBF --> TFLD
  RPG --> DTS
  DTS --> OPTS
  RPG --> WRK
```

## 21. Logical Architecture

Classic three-piece OPM module: a thin CLP security wrapper, one OPM RPG
holding all presentation glue and business rules in a single screen loop,
and one DSPF. Master data is reached exclusively through shared read paths
(value-table utilities, keyed logicals); the business transaction itself
(certificates) lives entirely behind the SST539 boundary, which is the
module's seam for any future re-platforming: replace the 8-positional-
parameter CALL with a request message/table and the panel can be rebuilt
independently.

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| Figure 1 | Process Flow | section 5.2 (and BR wiki section 5) |
| Figure 2 | Component Dependency | section 20 |
| Figure 3 | Call Hierarchy | section 19 |
| Figure 4 | ERD | section 9A and 12.7 |

## 23. Technical Observations

### 23.1 Code Complexity

Low: 280 RPG lines, one record format, three small subroutines, linear
validation with the `SETON msg-ind; GOTO START` family convention. The only
non-obvious logic is the CHAIN-indicator convention (23.2) and the
indicator-reset `MOVEA '000000' *IN,21` covering exactly 21-26.

### 23.2 Notable Patterns

1. **CHAIN hit-indicator convention.** Throughout this codebase the CHAIN hit
   indicator is treated as *ON = record NOT found* (e.g. SST538 lines
   153-159: N98 copies the found school name, indicator 98 raises the
   "does not exist" error; identically in the shared DAT506 utility:
   `CHAIN OPTIONX 99` followed by `N99` reading the found values). This
   document follows the code's semantics; every chain here is consistent
   with the convention.
2. **Duplicated school check with a wrong-text branch.** Lines 152-160
   validate the school (ERR,6); CHKSTR (206-220) repeats the identical
   chain, and its not-found branch loads ERR,1 ("Student YYYYMM From must
   not be blank !") -- clearly the wrong message, but unreachable while the
   earlier check exists. Maintenance hazard.
3. **Payroll-template residue.** The "Validate Year and month TOOM" block
   (139-150) re-runs DAT506 on the same from-month value; messages ERR,2,
   ERR,3 ("Payroll YYYYMM To ...") and ERR,9 are never referenced. This
   disproves missing code rather than proving it: the screen has exactly one
   month field, so single-month behaviour is coherent.
4. **Message-table loading.** The ERR array is declared at line 16
   (E-spec, 15 x 60) with ten texts in the trailing block (267-279, numbered
   01-10). In the staged copy those text lines carry no spec-ID character in
   column 6 and the program contains no `OUT` op-code, so the exact
   compile-time mechanism that fills ERR cannot be traced from this copy
   alone; functionally ERR,1..ERR,10 map to texts 01..10 by position and the
   runtime behaviour is as documented.
5. **Sentinel scopes.** 'ALL SCH ' (with trailing blanks) and 'ALL CRSE' are
   display text; the real scope signals are school number 0 and blank unit
   code, forwarded unchanged to SST539.
6. **Inferred course-unit number.** SGUNUM is displayed and forwarded but
   never assigned in the RPG -- it is populated through the externally
   described SGMCCUL1/SGMCCU chain by field-name sharing (inference; the PF
   is not staged).
7. **Clock-field anomaly.** RPG line 43 fills TTIME; DSPF line 23 places a
   field `TIME` at (2,70) with no explicit type/length in the staged member;
   exact binding Unable to determine from source code.
8. Unused artifacts: CURYM (54) computed and never read; MENUCTL CHAIN
   indicator 99 (line 35) untested; DSPF PRINT/CHGINPDFT(CS) unused by the
   program; WTRNAM (40) wider than STRNAM (30); CLP variables &FLAG,
   &INCNTR, &NAME, &CMD declared, never used; indicator 29 only reset.
9. **TBLF04 default nuance.** TBLF04 can return a table default for a blank
   code, but SST538 rejects blank codes before the lookup, so defaults never
   apply here.

### 23.3 Missing Documentation

No modification-history block inside the RPG beyond the 2002 header; no
comments explaining the hand-off contract with SST539; no explanation of
INNUMB's purpose; live contents of SGUCTY/OPTIONS are data-only; SST539
itself unstaged.

### 23.4 Commented-out / removed code

Zero column-7 '-' (deleted-code) lines in the RPG. One commented-out
dependency: line 10 `F*GMCCTL1IF E K DISK` -- a former master file access
(now dead; what it read is Unable to determine from source code). Banner
lines with stray sequence-area bytes (column 6 0x98/0x9A in 33 places,
column 1 '-' at lines 56/199) are change/sequence markers, **not** comments:
line 56 (`START TAG`) and line 199 (`END TAG`) are active code -- the column-7
rule matters most at exactly those two lines.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Use here | Availability |
|---|---|---|
| MENUCTL | captions (CHAIN '1') | Available (staged _SUBPROGRAMS; CTLSRC family) |
| TBLSTR | school validation/names | Available (staged _SUBPROGRAMS) |
| SGMCCUL1 | course-unit access (LF) | Available (staged _SUBPROGRAMS) |
| SGMCCU | base PF behind SGMCCUL1 | Not found (PF not staged; layout unknown) |
| TBLFLD | value tables via TBLF03/TBLF04 | Available (staged _SUBPROGRAMS) |
| OPTIONS | year range via DAT506 | Available (staged _SUBPROGRAMS; indirect) |
| GMCCTL1 | commented-out F-spec only | Not found (unused in active code) |

### A.2 Programs

| Program | Use | Availability |
|---|---|---|
| SST538CL / SST538 | this module | Available (staged, complete) |
| SGM580 | authority check | Available (staged _SUBPROGRAMS) |
| DATE10 | screen date | Available (staged _SUBPROGRAMS) |
| DAT507 | date conversion | Available (staged _SUBPROGRAMS) |
| SGM525 | date validity | Available (staged _SUBPROGRAMS) |
| DAT506 | year range | Available (staged _SUBPROGRAMS) |
| TBLF03 / TBLF04 | value-table browse/lookup | Available (CTLSRC; staged copies) |
| SST539 | certificate-printing worker | **Not found** -- every downstream behaviour: Unable to determine from source code. |

### A.3 Display Files

| File | Availability |
|---|---|
| SST538FM | Available (staged, complete) |
| SGM580FM | Available (staged _SUBPROGRAMS; used inside SGM580) |
| TBLF03FM | Available (CTLSRC; used inside TBLF03, not staged separately) |

### A.4 Printer Files

None in this module.

### A.5 Summary

Staged trio complete + all interactive dependencies staged except the single
-- and decisive -- one: SST539. Missing definitions to chase in a next
source pull: SST539, SGMCCU (PF), MENUCTL keying, TBLF03FM.

## Appendix B: Source Code Listing

Completeness note: all three members are listed in full (appendix B.2-B.4) --
the truncation suspicion was investigated and disproved (section 1.2).
Non-printable EBCDIC-derived sequence-area bytes were normalized to spaces
and trailing blanks trimmed; no other character was altered.

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST538CL.CLP | 31 | 01_SOURCE_FILE\SST538CL_Student_Cert_Printing_Request\SST538CL.CLP |
| SST538.RPG | 280 | 01_SOURCE_FILE\SST538CL_Student_Cert_Printing_Request\SST538.RPG |
| SST538FM.DSPF | 68 | 01_SOURCE_FILE\SST538CL_Student_Cert_Printing_Request\SST538FM.DSPF |

### B.2 SST538CL.CLP (controller, 31 lines)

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
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST538')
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

             CALL       PGM(SST538) PARM(&INNBR)

 END:        ENDPGM

```

### B.3 SST538.RPG (request panel, 280 lines)

```
     H*****************************************************************
     H*  PROGRAM NAME  :  SST538                                      *
     H*  DESCRIPTION   :  Student Certificate Printing Request        *
     H*  DATE WRITTEN  :  05/06/2002                                  *
     H*  WRITTEN BY    :  TeeCH                                       *
     H*****************************************************************
     FSST538FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK                           UC
     FTBLSTR  IF  E           K        DISK
     F*GMCCTL1IF  E           K        DISK
     FSGMCCUL1IF  E           K        DISK
     C*
     F*****************************************************************
     F******Calculation Specifications*********************************
     F*****************************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
     E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
     I** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     I*=====================================================================
     C*
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C*
     C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DATE10'
     C                     PARM           SYSDAT           With Century
     C*
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SYSDAT    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C*
     C*--------------------Current YYYYMM
     C*
     C                     MOVELCURDTE    CURYM   60
     C*
     C           START     TAG
     C*
     C                     EXFMTSCRN1
     C                     MOVEA'000000'  *IN,21
     C                     MOVEL*BLANKS   ERROR  60
     C*
     C*--------------------Cmd 01 = Return
     C*
     C   KA                DO
     C*
     C                     GOTO END
     C                     ENDDO                           KA
     C*
     C*  Validate Certificate Type
     C*
     C           CTYPE     IFEQ *BLANK
     C                     MOVELERR,7     ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ENDIF
     C*
     C           CTYPE     IFEQ '?'
     C                     MOVEL'SGUCTY'  TBLNAM
     C                     MOVEL*BLANKS   TBLVAL
     C                     CALL 'TBLF03'
     C                     PARM           TBLNAM  6
     C                     PARM           TBLVAL  6
     C           TBLVAL    IFNE *BLANK
     C                     MOVELTBLVAL    CTYPE
     C                     ELSE
     C                     MOVEL*BLANK    CTYPE
     C                     ENDIF
     C                     ENDIF
     C                     EXSR GETTYP
     C           TBLYN     IFNE 'Y'
     C                     MOVELERR,8     ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ENDIF
     C*
     C** Validate Year and month FROM
     C*
     C           CYYMM     IFEQ *ZERO
     C                     MOVELERR,1     ERROR
     C                     SETON                     26
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDCYYMM     TEMMM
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
     C*
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,4     ERROR
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
     C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF                           WFRMTH<>0
     C*
     C** Validate Year and month TOOM
     C*  in valid year range
     C*
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
     C*
     C           WTRNUM    IFNE 0
     C           WTRNUM    CHAINTBLSTR               98
     C  N98                MOVELSTRNAM    WTRNAM
     C   98                DO
     C                     MOVELERR,6     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
     C           WTRNUM    IFEQ 0
     C                     MOVEL*BLANKS   WTRNAM
     C                     MOVEL'ALL SCH 'WTRNAM
     C                     ELSE
     C                     EXSR CHKSTR
     C                     ENDIF
     C*
     C           WGUSNM    IFEQ *BLANK
     C                     MOVEL*BLANK    WGUDSC
     C                     MOVEL'ALL CRSE'WGUDSC
     C*
     C                     ELSE
     C                     EXSR GETDSC
     C                     ENDIF
     C*
     C  NKG                GOTO START
     C*
     C                     CALL 'SST539'
     C                     PARM           CTYPE
     C                     PARM           CYYMM
     C                     PARM           WTRNUM
     C                     PARM           WTRNAM
     C                     PARM           WGUSNM
     C                     PARM           SGUNUM
     C                     PARM           WGUDSC
     C                     PARM           INNUMB
     C*
     C                     MOVEL*BLANKS   CTYPE
     C                     MOVEL*BLANKS   CERTXT
     C                     Z-ADD0         CYYMM
     C                     Z-ADD0         WTRNUM
     C                     MOVEL*BLANKS   WTRNAM
     C                     Z-ADD0         SGUNUM
     C                     MOVEL*BLANKS   WGUSNM
     C                     MOVEL*BLANKS   WGUDSC
     C                     GOTO START
     C*                                                                -----
     C           END       TAG
     C                     SETON                     LR
     C                     RETRN
     C*
      *****************************************************************
      * CHKSTR - validates if store number entered exist in TBLSTR
      *****************************************************************
     C           CHKSTR    BEGSR
     C           WTRNUM    IFNE *ZEROS
     C           WTRNUM    CHAINTBLSTR               99
     C           *IN99     IFEQ '1'
     C                     MOVE ERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C                     MOVELSTRNAM    WTRNAM
     C                     SETOF                     21
     C                     ENDIF
     C                     ELSE
     C                     SETOF                     29
     C                     ENDIF
     C                     ENDSR
     C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C** Get Student/payer type description                          **
     C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C           GETTYP    BEGSR
     C                     MOVEL*BLANK    TBLYN
     C                     MOVEL*BLANK    TBLVAL
     C                     MOVEL*BLANK    TBLDSC
     C                     MOVELCTYPE     TBLVAL
     C                     CALL 'TBLF04'
     C                     PARM 'SGUCTY'  TBLNAM
     C                     PARM           TBLVAL
     C                     PARM           TBLDSC 35
     C                     PARM           TBLYN   1
     C*
     C           TBLYN     IFEQ 'Y'
     C                     MOVELTBLDSC    CERTXT
     C                     ELSE
     C                     MOVEL*BLANK    CERTXT
     C                     ENDIF
     C                     ENDSR
     C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C** Get Item Description                                        **
     C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C           GETDSC    BEGSR
     C*
     C                     MOVEL*BLANK    WGUDSC
     C           WGUSNM    CHAINSGMCCUL1             99
     C  N99                DO
     C           SGUCTY    IFEQ CTYPE
     C                     MOVELSGUDSC    WGUDSC
     C                     ELSE
     C                     MOVELERR,10    ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDIF
     C                     ENDDO
     C*
     C   99                DO
     C                     MOVELERR,5     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C*
     C                     ENDSR
     C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C*
     O* T A B L E S
     O*=====================================================================
**
              Student YYYYMM From must not be blank !       01
              Student YYYYMM To must not be blank !         02
   Payroll YYYYMM To must not be earlier than YYYYMM From ! 03
            Year/Month must be in YYYYMM format.            04
           Course Unit selected does not exist !            05
             School Selected does not exist !               06
            Certificate Type must not be blank !            07
            Certificate Type not valid !                    08
               Course Unit must not be blank !              09
     Course Unit Code not exist for Certificate Type !      10
*****************************************************************

```

### B.4 SST538FM.DSPF (display file, 68 lines)

```
     A*%%TS  SD  20020723  165350  TEECH       REL-V4R4M0  5769-PW1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      PRINT
     A*****************************************************************
     A          R SCRN1
     A*%%TS  SD  20020723  165350  TEECH       REL-V4R4M0  5769-PW1
     A                                      CF01
     A                                      CF07
     A                                  1  2'SST538'
     A                                      COLOR(WHT)
     A            CTLCTR        40A  O  1 18DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 63'Date.:'
     A                                      COLOR(WHT)
     A                                  2 18'  Student Certificate Printing Req-
     A                                      uest  '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 63'Time.:'
     A                                      COLOR(WHT)
     A                                  2 70TIME
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A            ERROR         60A  O 20 11DSPATR(HI)
     A                                      DSPATR(BL)
     A            CTLSCR        78A  O 21  2COLOR(WHT)
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 22 64'Cmd 07 = Accept'
     A                                      COLOR(RED)
     A            SYSDAT         8Y 0O  1 70DSPATR(UL)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A            CYYMM          6Y 0B  7 35EDTCDE(Z)
     A  26                                  DSPATR(RI)
     A  26                                  DSPATR(PC)
     A                                  5 16'Certificate Type.:'
     A                                      COLOR(WHT)
     A                                  7 16'Printing YYYYMM..:'
     A                                      COLOR(WHT)
     A                                  9 16'School/Store.....:'
     A                                      COLOR(WHT)
     A                                 11 16'Course Unit Code.:'
     A                                      COLOR(WHT)
     A            WTRNUM         3Y 0B  9 35EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A  22                                  DSPATR(ND)
     A N22                                  DSPATR(UL)
     A  22                                  DSPATR(PR)
     A            CTYPE          1A  B  5 35
     A  25                                  DSPATR(RI)
     A  25                                  DSPATR(PC)
     A            WGUSNM         8A  B 11 35
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A  24                                  DSPATR(ND)
     A N24                                  DSPATR(UL)
     A  24                                  DSPATR(PR)
     A            WTRNAM        40A  O  9 39
     A N22                                  DSPATR(UL)
     A            WGUDSC        40A  O 11 44COLOR(BLU)
     A                                  5 37'?'
     A                                      COLOR(RED)
     A            CERTXT        35A  O  5 39COLOR(PNK)
     A            SGUNUM         6Y 0O 12 35EDTCDE(Z)

```

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) + S401-S450 shared standard (sections 1-8) + S601-S765 batch rules (sections 9-11); markdown-only build (no images, no docx) |

## Appendix D: Program Call Matrix

### D.1 Calls made by SST538CL

| Call target | Type | Purpose | Where staged |
|---|---|---|---|
| RTVUSRPRF | command | read the signed-on user profile | system command |
| SGM580 | CALL | authority check ('SCH', min level 1, PRGNM 'SST538'); CANCOD gate | _SUBPROGRAMS (SGM580.rpg) |
| SST538 | CALL | run the request panel, PARM(&INNBR) (always 0) | this module |

### D.2 Calls made by SST538 (RPG CALLs)

| Call target | Count | Purpose | Where staged |
|---|---|---|---|
| DATE10 | 1 | system date with century for the screen (line 40) | _SUBPROGRAMS |
| DAT507 | 2 | screen date DMY->YMD (45); printing month YMD->DMY (110) | _SUBPROGRAMS |
| SGM525 | 1 | calendar validity of the printing month (119) | _SUBPROGRAMS |
| DAT506 | 2 | year-range check (129) and its redundant repeat (143) | _SUBPROGRAMS |
| TBLF03 | 1 | '?' pick list on value table SGUCTY (80) | CTLSRC / staged copy |
| TBLF04 | 1 | SGUCTY lookup: validity + description (229) | CTLSRC / staged copy |
| SST539 | 1 | release the accepted request, 8 parameters (179) | **Not found** |

### D.3 File access by SST538

| File | Access | Where |
|---|---|---|
| SST538FM | EXFMT SCRN1 (read/write display) | screen loop (58) |
| MENUCTL | OPEN, CHAIN '1' (indicator untested), CLOSE | startup (34-36) |
| TBLSTR | CHAIN by school number (main check 153; CHKSTR 208) | school validation |
| SGMCCUL1 | CHAIN by course-unit code (247) | course-unit validation |

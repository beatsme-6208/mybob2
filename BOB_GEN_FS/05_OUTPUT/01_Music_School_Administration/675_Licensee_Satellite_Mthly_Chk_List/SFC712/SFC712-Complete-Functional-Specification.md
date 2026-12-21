# SFC712 -- Licensee/Satellite Mthly Chk List
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5 (repeated in the embedded wiki, section 8) |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (embedded ERD) |

No images were rendered for this build: every figure exists as mermaid
source inside this document set only.

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (embedded, verbatim)
9. User Stories (embedded, verbatim)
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

**Licensee/Satellite Mthly Chk List** (menu S675) is the request screen for a
monthly control listing over Yamaha's franchise network. The user's own
Licensee/Satellite identities drive the screen: on entry the panel reads the
franchise-authority table for the signed-on user and pre-fills **Id From**
with the first identity the user is entitled to and **Id To** with the last.
The user then enters the **Item Yr/Mth** (YYYYMM) and may tick a single
optional feature, "Receive Report In PDF Format Through E-mail Attachment"
-- which only appears at all when the system confirms that the user has an
e-mail address. Cmd 07 accepts.

The controller `SFC712CL` first runs the standard authorization gate
(`SGM580`, user group 'SCH', minimum access level 1, program name 'SFC712')
and aborts on any cancel code other than 'OK'. After the panel returns with
the accept key, the controller looks up system option **8228** to obtain the
target job queue and submits `CALL PGM(SFC711JQ) PARM(&INNBRC &FIDFRC
&FIDTOC &PYYMMC &ADDFLG)` under job name SFC711JQ, then confirms the
submission with `MSGJOBQ`. Cmd 01 returns 'KA' and the controller ends
without submitting. There is no scheduled-run variant and -- unusually for
this family of report controllers -- no work-file member: the request exists
purely as a parameter list.

The listing itself is produced by the batch program **SFC711JQ**, which is
**not staged**. Its selection logic, columns, print file and its use of the
PDF/e-mail flag are therefore "Unable to determine from source code." This
document covers the request half of the module in full: authorization,
identity-range selection and validation, month validation, the e-mail
eligibility rule, and the submission contract.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SFC712CL.CLP | 71 | Controller: RTVUSRPRF, SGM580 authorization gate, call to the panel, OPTIONS 8228 job-queue lookup, SBMJOB SFC711JQ, MSGJOBQ confirmation |
| SFC712.RPG | 243 | Selection panel: menu-control captions, date services, authority-derived default identity range, identity/month/flag validation, return key KA/KG |
| SFC712FM.DSPF | 68 | Display file: single record format SCRN1 (function keys 1 and 7) |

Supporting sources read for interface accuracy (not documented as part of
this module): SGM580.rpg, SGM670.rpg, DAT508.rpg, DAT506.rpg, SGM525.rpg,
DAT507.rpg, MENU16.rpg (all staged).

### 1.2 Scope

In scope: the authorization pattern and its parameters, the derivation of the
default identity range from the franchise-authority table, every validation
rule and message, the e-mail-eligibility condition, the panel's display
rules, the return-key protocol between panel and controller, and the exact
submission contract to SFC711JQ. Out of scope / not traceable: SFC711JQ
itself (unstaged), the monthly franchise data it reads, the report layout,
and the record layouts of SFCMST, SFRUAL and SYSEMP (no DDS staged). For
those this document states: "Unable to determine from source code."

## 2. Program Overview

### 2.1 SFC712CL (CLP controller, 71 lines)

Purpose (source header, lines 1-4): controller for SFC712; change note
"150415 TAYLH Add ID From and ID to" -- the two identity parameters were
added in April 2015.

Sequence of operations:

1. **Declarations** (lines 7-33). Notable initializations: `&MINLVL` = 1
   (minimum access level), `&INNBR` = 0 (internal user number, filled by
   SGM580), `&PRGNM` = **'SFC712'** (the program name presented to the
   authority check).
2. **Authorization** (lines 37-40): `RTVUSRPRF RTNUSRPRF(&ASUSR)` then
   `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM
   &CANCOD &STRNUM &SPELVL)`. If `&CANCOD` is not 'OK' the program
   branches to `END` -- the panel never appears and no job is submitted.
   `PRGNM` equals the module's own program name, so there is **no
   cross-naming quirk** in this controller (contrast the family pattern
   where a controller authenticates under a different program id).
3. **Panel call** (lines 46-47): `CALL PGM(SFC712) PARM(&INNBR &FIDFR
   &FIDTO &PYYMM &ADDFLG &KEY1)`.
4. **Cancel test** (line 49): `&KEY1 *EQ 'KA'` branches to `END`. Note the
   asymmetry -- the accept key 'KG' is never compared; anything that is not
   'KA' proceeds to submission.
5. **Job-queue lookup** (lines 53-58): `&CTLQS` = 8228,
   `CALL PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL)`,
   then `&JOBQ` = `&CTLQAL` (the option's alphanumeric value).
6. **Numeric-to-character staging** (lines 60-63): `&PYYMMC` (6A) = &PYYMM,
   `&FIDFRC` (3A) = &FIDFR, `&FIDTOC` (3A) = &FIDTO, `&INNBRC` (6A) =
   &INNBR (a 5-digit numeric into a 6-character field, so the result is
   right-justified with a leading blank).
7. **Batch submission** (lines 65-67): `SBMJOB CMD(CALL PGM(SFC711JQ)
   PARM(&INNBRC &FIDFRC &FIDTOC &PYYMMC &ADDFLG)) JOB(SFC711JQ)
   JOBQ(&JOBQ)` -- immediate, with no `SCDDATE`/`SCDTIME` option anywhere in
   this controller.
8. **Confirmation** (line 69): `CALL PGM(MSGJOBQ) PARM('SFC711JQ')`.
9. **End** (line 71): `END: ENDPGM`. There is no monitor, no `DLTOVR`
   (nothing is overridden) and no member cleanup (no member is created).

**Batch job status: YES -- a batch job is submitted.** `SBMJOB` submits
SFC711JQ to the OPTIONS-8228 job queue and `MSGJOBQ` displays the standard
"job submitted" confirmation. No work is done in-job beyond the interactive
panel.

### 2.2 SFC712 (OPM RPG, 243 lines)

Header (lines 1-13): "PROGRAM NAME : SFC712", "DESCRIPTION : Print
Licensee/Satellite Mthly Dtl Chk List", written 25/01/2011 by TeeCH; change
notes 150415 (add franchise id for Licensee & Satellite; look up user access
licensee id by user number), 050615 (change screen/report header and id
display) and 290116 (check the user has an e-mail address; without one the
download option is not allowed).

| Aspect | Value |
|---|---|
| Files (F-specs, lines 14-17) | SFC712FM (CF E WORKSTN -- display file); SFCMST (IF E, keyed, DISK -- franchise master, added by change 15045); SFRUAL (IF E, keyed, DISK -- user franchise authority, added by change 15045); MENUCTL (IF E, DISK, declared UC) -- all externally described |
| E-list (line 22) | ERR: 1 field x 15 entries x 60 characters, caption "ERROR MESSAGE"; only entries 1-9 are populated (lines 234-242) |
| Program data structure (lines 24-29) | QPROG, QPARMS, QJOBN (244-253), QUSER (254-263) declared -- never referenced in any calculation |
| Data structures | lines 31-34: YYMM1 (1-6) / INYY1 (1-4) / INMM1 (5-6) -- never referenced; lines 36-39: TEMDAT (1-8) / TEMMM (1-6) / TEMDD (7-8) -- used to build YYYYMM01 |
| *ENTRY PLIST (lines 42-48) | INNUMB (5 0) internal user number; WFIDFR (3 0) Id From; WFIDTO (3 0) Id To; PYYMM (6 0) Item Yr/Mth; ADD1 (1 char) additional-feature flag; XCMDKY (2 char) return key |
| Key lists (lines 50-56) | KUAL1 = (INNUMB, WFIDFR); KUAL2 = (INNUMB, WFIDTO) -- both used against SFRUAL |
| Start-up (lines 58-60) | OPEN / CHAIN record 1 / CLOSE MENUCTL -> fills the CTLCTR and CTLSCR caption fields; a miss is silent (indicator 99 ignored) |
| Date set-up (lines 64-75) | `CALL 'DAT508'` -> SCDATE (8-digit date with century, displayed); `TIME` -> TTIME (never used); `CALL 'DAT507'` DDMMYYYY -> YYYYMMDD -> CURDTE; MOVEL CURDTE -> CURYM (current YYYYMM, used only by the commented-out future-month test) |
| Identity defaults (lines 77-96) | clear WFIDFR/WFIDTO/WFRDSC/WTODSC; when INNUMB is not zero, SETLL/READE SFRUAL by user: first SFULID becomes WFIDFR, each later SFULID overwrites WFIDTO; CHAIN SFCMST for both endpoints to load WFRDSC/WTODSC |
| E-mail test (lines 98-104) | SETOF 18; `CALL 'SGM670'` -> QDWNYN; 'Y' -> SETON 18 (shows the Additional Feature area on the screen) |
| Panel loop (lines 106-225) | `START` tag; EXFMT SCRN1; reset indicators 21-26 with `MOVEA '000000' *IN,21`; clear ERROR; Cmd 01 (KA) -> XCMDKY 'KA' + GOTO END; validate Id From, Id To, range, month, flag; `NKG GOTO START` (any key other than Cmd 07 re-displays); Cmd 07 -> XCMDKY 'KG' |
| Exit (lines 227-229) | `END` tag, SETON LR, RETRN |
| Message table (lines 231-242) | O* "T A B L E S" comment followed by the 9 ERR E-list texts |
| Writes | none -- no ADD/UPD/DELE anywhere in the program |

### 2.3 SFC712FM.DSPF (68 lines)

File level (lines 3-5): `DSPSIZ(24 80 *DS3)`, `CHGINPDFT(CS)`, `PRINT`.
There is no `KEEP`, no `BLINK`, no `CMP` and no error prompt (`ERRMSG`)
keyword -- the program drives its own message line.

One record format, `SCRN1`, with function keys `CF01` and `CF07` only
(lines 9-10). Fields (all names as coded):

| Screen text / field | Position | Attributes | Notes |
|---|---|---|---|
| 'SFC712' | row 1 col 2 | white constant | program id |
| CTLCTR (40A, output) | row 1 col 18 | reverse image, white | from MENUCTL record 1 |
| 'Date.:' / SCDATE (8Y 0, output) | row 1 col 63 / 1 70 | yellow, underline, `EDTWRD('  /  /    ')` | value supplied by DAT508 |
| 'Licensee/Satellite Mthly Detail Ch-k List' | row 2 col 18 | reverse image, white | module title; the DDS constant is continued on the next line (see 23.12) |
| 'Time.:' / TIME | row 2 col 63 / 2 70 | yellow, underline | the DDS line names TIME only, with no length or I/O attribute; the RPG never assigns it (see 23.3) |
| ERROR (60A, output) | row 20 col 11 | highlight, red | the message line |
| CTLSCR (78A, output) | row 21 col 2 | white | MENUCTL footer caption |
| 'Cmd 01 = Return' | row 22 col 2 | white | F1 |
| 'Cmd 07 = Accept Print' | row 22 col 59 | red | F7 |
| 'Id From.....:' / WFIDFR (3Y 0, both) | row 7 col 18 / 7 32 | turquoise, `EDTCDE(Z)`; reverse image + position cursor under indicator 22 | Id From |
| WFRDSC (40A, output) | row 7 col 36 | -- | franchise description of Id From |
| 'Id To.......:' / WFIDTO (3Y 0, both) | row 9 col 18 / 9 32 | turquoise, `EDTCDE(Z)`; reverse image + position cursor under indicator 23 | Id To |
| WTODSC (40A, output) | row 9 col 36 | -- | franchise description of Id To |
| 'Item Yr/Mth :' / PYYMM (6Y 0, both) | row 11 col 18 / 11 32 | `EDTCDE(Z)`; reverse image + position cursor under indicator 21 | reporting month |
| '( e.g:YYYYMM )' | row 11 col 40 | white | format hint |
| 'Additional Feature' | row 14 col 18 | underline, yellow, **conditioned on indicator 18** | e-mail option heading |
| ADD1 (1A, both) | row 16 col 18 | **conditioned on indicator 18**; underline + turquoise when 18 is on; `DSPATR(PR)` + blue when 18 is off; reverse image + position cursor under indicator 24 | the PDF/e-mail tick box |
| '.Receive Report In PDF Format Through E-mail Attachment' | row 16 col 20 | blue, **conditioned on indicator 18** | caption (DDS-continued constant) |

Function-key mapping used by the program: the record format's `CF01` is the
key tested as KA (Cmd 01 = Return) and `CF07` is the key tested as KG
(Cmd 07 = Accept Print). There is no F2/F3/F5/F12 handling and no `CF12`.

## 3. Functional Specification

### 3.1 What the module does (business language)

- Captures a request for the monthly Licensee/Satellite detail "check" list
  for a contiguous range of franchise identities and one reporting month.
- Pre-fills the identity range from the requesting user's own franchise
  authority, so the default request is the user's whole book of schools.
- Refuses identities that are not the user's, identities that do not exist,
  an inverted range, a blank or impossible month, a year outside the
  configured window, and a malformed additional-feature flag.
- Offers the "Receive Report In PDF Format Through E-mail Attachment" flag
  only to users who have an e-mail address.
- Hands the accepted request to the batch job SFC711JQ and confirms the
  queueing. Changes no business data.

### 3.2 Inputs (panel fields)

| Field | Program field | Format | Required | Rule reference |
|---|---|---|---|---|
| Id From | WFIDFR | 3Y 0, `EDTCDE(Z)` | yes (defaults from authority) | V1, V2, V3 (BR-05, BR-06) |
| Id To | WFIDTO | 3Y 0, `EDTCDE(Z)` | yes (defaults from authority) | V4, V5, V6, V7 (BR-07, BR-08) |
| Item Yr/Mth | PYYMM | 6Y 0, `EDTCDE(Z)` | yes | V8, V9, V10 (BR-09); V11 not enforced (BR-10) |
| Additional Feature | ADD1 | 1A ('X' or blank) | no; field hidden unless the user has e-mail | V12, V13 (BR-11, BR-12) |

Incoming values (from the controller) are discarded for Id From and Id To
(BR-04); INNUMB and the return key are control values, not user input.

### 3.3 Processing (accept path)

The user's entries pass, in order: Id From present -> Id From authorised ->
Id From exists in the franchise master -> Id To present -> Id To authorised
-> Id To exists -> Id To >= Id From -> month present -> month is a real
month -> month's year inside the configured window -> ADD1 blank or 'X'.
Only then does Cmd 07 (F7) end the program with the return key 'KG'. The
controller resolves OPTIONS option 8228 to a job queue and submits SFC711JQ
immediately with the five parameters, then shows the job-queue confirmation.

A failure at any step writes the message into ERROR (red, row 20), sets the
matching prompt indicator (21 month, 22 Id From, 23 Id To, 24 flag -- or 22
and 23 together for the range rule) and re-displays the panel.

### 3.4 Outputs

- No database writes; no spooled output from this program.
- One submitted batch job, SFC711JQ, on the OPTIONS-8228 queue, carrying
  internal user number (6 characters), Id From (3 characters), Id To
  (3 characters), the month (6 characters) and the additional-feature flag.
- One screen confirmation of the submitted job (`MSGJOBQ`).
- On Cmd 01: nothing at all beyond leaving the screen.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S675 (menu number not confirmed from source) | entry point |
| Authorization gate | SGM580 (SCHPAL/SCHUAL/SCHUSR/MENUPRF) | group 'SCH', min level 1, PRGNM 'SFC712' |
| Controller | SFC712CL | gate + panel + job-queue lookup + SBMJOB + MSGJOBQ |
| Presentation | SFC712FM.SCRN1 | single panel, CF01/CF07, PRINT |
| Application logic | SFC712.RPG | authority-derived defaults, validation, return key |
| Data access (read-only) | SFRUAL, SFCMST, MENUCTL | no writes anywhere |
| Services | SGM670, DAT508, DAT507, SGM525, DAT506, MENU16, MSGJOBQ | e-mail check, date suite, option lookup, confirmation |
| Batch consumer | SFC711JQ | **not staged** -- the actual listing |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu invokes `SFC712CL`. `RTVUSRPRF` captures the signed-on profile
   and `SGM580` authenticates it for program 'SFC712' at minimum level 1.
   A cancel code other than 'OK' ends the controller immediately.
2. `SFC712` starts: it chains MENUCTL record 1 for the header/footer
   captions, calls DAT508 for the displayed date, converts it to
   YYYYMMDD (and derives the unused system month), and clears Id From, Id To
   and their descriptions.
3. If the internal user number is not zero, the program walks the user's
   SFRUAL rows: the first identity becomes Id From, the last becomes Id To.
   Both descriptions are then fetched from SFCMST.
4. SGM670 is called once; 'Y' switches indicator 18 on, which reveals the
   Additional Feature / PDF-by-e-mail area of the screen.
5. The panel is displayed (EXFMT SCRN1). On each return from the display
   file the program clears indicators 21-26 and the error line, then:
   Cmd 01 -> return 'KA'; otherwise the full validation chain runs; any key
   other than Cmd 07 returns to step 5; Cmd 07 with a clean pass returns
   'KG'.
6. Back in the controller: 'KA' ends the program. Otherwise MENU16 resolves
   option 8228 to a job queue, the numeric parameters are restaged as
   characters, SFC711JQ is submitted to that queue and MSGJOBQ confirms it.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu S675] --> B[Controller SFC712CL]
  B --> C[RTVUSRPRF and SGM580 auth PRGNM SFC712 min level 1]
  C --> D{Cancel code OK}
  D -->|no| E[End no panel no job]
  D -->|yes| F[Call panel SFC712]
  F --> G[MENUCTL record 1 captions and DAT508 date]
  G --> H{Internal user number not zero}
  H -->|yes| I[Walk SFRUAL rows -- first id to Id From and last id to Id To]
  I --> J[CHAIN SFCMST for both descriptions]
  H -->|no| K[Leave Id From and Id To blank]
  J --> L[SGM670 e-mail check -- Y shows PDF option]
  K --> L
  L --> M[EXFMT SCRN1]
  M --> N{Key pressed}
  N -->|Cmd 01 F1| O[Return key KA]
  O --> P[Controller ends -- no submission]
  N -->|Cmd 07 F7| Q{All validations pass}
  N -->|any other key| M
  Q -->|no| R[Message on error line and prompt the field]
  R --> M
  Q -->|yes| S[Return key KG]
  S --> T[MENU16 option 8228 gives the job queue]
  T --> U[SBMJOB SFC711JQ user ids month flag]
  U --> V[MSGJOBQ confirmation for SFC711JQ]
```

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | SGM580 cancel code <> 'OK' | controller jumps to END; no panel, no job | CLP 38-40 |
| D2 | return key = 'KA' | controller jumps to END; no job | CLP 49, 71 |
| D3 | return key <> 'KA' | job queue lookup and SBMJOB run | CLP 53-67 |
| D4 | MENUCTL record 1 not found | captions left as they are; no message | RPG 59 |
| D5 | INNUMB = 0 | identity defaults skipped; every later authority test fails | RPG 81, 123, 145 |
| D6 | SFRUAL rows exist for the user | Id From = first SFULID (only if still zero), Id To = last SFULID read | RPG 82-90 |
| D7 | SFCMST row missing for a defaulted id | description stays blank; no message at this point | RPG 92-95 |
| D8 | SGM670 returns 'Y' | indicator 18 on -> Additional Feature area displayed | RPG 102-104; DSPF 54-66 |
| D9 | Cmd 01 (KA) | XCMDKY = 'KA', GOTO END (SETON LR) | RPG 112-115, 227-229 |
| D10 | WFIDFR = 0 | ERR,05, indicator 22, GOTO START | RPG 118-121 |
| D11 | KUAL1 not in SFRUAL | ERR,08, indicator 22, GOTO START | RPG 123-128 |
| D12 | WFIDFR not in SFCMST | WFRDSC blanked, ERR,07, indicator 22, GOTO START | RPG 129-136 |
| D13 | WFIDTO = 0 | ERR,06, indicator 23, GOTO START | RPG 140-143 |
| D14 | KUAL2 not in SFRUAL | ERR,08, indicator 23, GOTO START | RPG 145-150 |
| D15 | WFIDTO not in SFCMST | WTODSC blanked, ERR,07, indicator 23, GOTO START | RPG 152-159 |
| D16 | WFIDTO < WFIDFR | ERR,09, indicators 22 and 23, GOTO START | RPG 163-167 |
| D17 | PYYMM = *ZERO | ERR,3, indicator 21, GOTO START | RPG 170-173 |
| D18 | SGM525 flags the built date | ERR,2, indicator 21, GOTO START | RPG 190-197 |
| D19 | DAT506 flags the year | utility message in ERROR, indicator 21, GOTO START | RPG 200-207 |
| D20 | PYYMM > CURYM (future month) | **nothing** -- the block is commented out | RPG 210-214 |
| D21 | ADD1 not blank and not 'X' | ERR,4, indicator 24, GOTO START | RPG 216-221 |
| D22 | Cmd 07 not pressed (NKG) | GOTO START (redisplay) | RPG 223 |
| D23 | Cmd 07 pressed and everything passed | XCMDKY = 'KG', falls through to END | RPG 225-229 |

Indicator map (all `*INxx` values; the display file conditions come from
SFC712FM.DSPF): 18 = Additional Feature area visible (SGM670 answered 'Y');
21 = Item Yr/Mth error prompt; 22 = Id From error prompt; 23 = Id To error
prompt; 24 = Additional Feature error prompt; 98 = file-not-found result of
the SFRUAL/SFCMST chains; 99 = MENUCTL chain result (ignored). Every pass
through the loop resets indicators 21-26 with `MOVEA '000000' *IN,21`
(RPG line 109); indicator 18 is set once, before the first EXFMT. Function
keys: KA = F1 (Cmd 01 = Return), KG = F7 (Cmd 07 = Accept Print).

## 7. State Transitions

The module holds no persistent state. The lifecycle of one invocation is:

`ENTRY -> AUTHENTICATING (SGM580) -> {DENIED | PANEL}`
`PANEL -> VALIDATING -> {RE-PROMPTED with a message | PANEL}`
`PANEL -> CANCELLED (key KA, controller ends)`
`PANEL -> ACCEPTED (key KG) -> JOB QUEUED (SFC711JQ on the 8228 queue) -> CONFIRMED (MSGJOBQ)`

Within the panel the only intra-session state is the indicator set (18,
21-24) plus the description fields WFRDSC/WTODSC, all reset or re-derived on
each pass. Because nothing is written to disk, there is no cleanup state to
manage and no orphan-recovery requirement -- an abnormal end leaves no trace
other than, at most, a job already on the queue. What happens to the request
once SFC711JQ starts is "Unable to determine from source code."

## 8. Business Rules

# Licensee/Satellite Mthly Chk List

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S675 | Primary Program: SFC712 | Controller: SFC712CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the
**Licensee/Satellite Mthly Chk List** module (menu S675). The module is the
request panel for a monthly control ("check") listing for the franchise
network: the user picks a range of Licensee/Satellite identities and one
reporting month, optionally asks for the result to come back as a PDF
e-mail attachment, and presses Cmd 07. The controller then submits the batch
listing job **SFC711JQ** to a system-configured job queue and confirms the
submission to the user. The listing content itself lives entirely in
SFC711JQ, whose source is not staged; what this module governs is the
authorisation gate, the identity-range selection, the month validation, the
e-mail-option rule and the job submission.

The content is derived strictly from the staged source:

- `SFC712CL.CLP` (controller, 71 lines)
- `SFC712.RPG` (selection panel, 243 lines)
- `SFC712FM.DSPF` (display file, 68 lines, 1 record format: SCRN1)

Programs called by this module were read far enough to describe their
interface correctly: `SGM580` (school user authority gate), `SGM670`
(user has an e-mail address?), `DAT508`, `DAT507`, `SGM525`, `DAT506`
(date services), `MENU16` (system-option lookup) and `MSGJOBQ` (job-submitted
confirmation).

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

Yamaha's Licensee and Satellite music schools are franchised operations that
report their monthly class and teaching data back to the franchisor. Before
the monthly cycle is closed, head office needs a control listing that shows,
per Licensee/Satellite identity and per month, whether the monthly detail is
there -- the program header names this output "Print Licensee/Satellite
Mthly Dtl Chk List" and the screen titles it "Licensee/Satellite Mthly
Detail Ch-k List". The precise columns and logic of that listing are
"Unable to determine from source code." because the batch job that produces
it (SFC711JQ) is not staged.

What this module does is get the request properly captured and safely
launched:

- The signed-on person is authenticated as a School user (group 'SCH') at a
  minimum access level of 1 for this program.
- The user's own **Licensee/Satellite identity range** (Id From / Id To) is
  pre-filled from the authority table, so a user can only ever see the
  franchise identities they are entitled to.
- The **Item Yr/Mth** (reporting month, YYYYMM) is required and must be a
  real month inside the system's configured year range.
- Users whose profile has an e-mail address see one extra option, "Receive
  Report In PDF Format Through E-mail Attachment"; users without an e-mail
  address do not see it at all.
- Cmd 07 submits the batch job; Cmd 01 leaves without submitting anything.

The interactive panel shows the program id, the system date and time, the
control-caption lines from the menu-control master, a red error line, and
the three input prompts (Id From, Id To, Item Yr/Mth) with the franchise
descriptions displayed next to the two identity numbers.

## 2. How to Access This Module

The module is reached from the Licensee/Satellite (franchise) section of the
menu as option **S675** (exact menu number and menu file: Unable to
determine from source code.). The menu calls the controller `SFC712CL`,
which runs the authorisation gate and then the panel `SFC712`.

**Authorization call: SGM580 with PRGNM = 'SFC712'.** `SFC712CL` retrieves
the signed-on profile and calls `SGM580` with user group 'SCH' and minimum
access level 1 (SFC712CL.CLP lines 37-39). The program name handed to the
authority check is the same as the controller's own base program, so there
is **no cross-naming quirk** in this module. If the authority check does not
return the cancel code 'OK', the controller ends immediately -- no panel, no
job (line 40). `SGM580` itself displays its own "School User Authorisation
Check" screen when it refuses access.

Unlike many sibling report controllers, this CLP creates **no** work-file
member (no MBRGET/ADDMBR/OVRDBF/ZAPMBR) -- the request travels purely as a
parameter set.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a franchise administration user, I want to request the
  monthly check list for a range of Licensee/Satellite identities and one
  month.
- **US-02** As a franchise administration user, I want my identity range
  pre-filled with exactly the identities I am entitled to.
- **US-03** As a franchise administration user, I want the report month
  checked before a job is created.
- **US-04** As a franchise administration user, I want the option to receive
  the report as a PDF e-mail attachment when I have an e-mail address.
- **US-05** As a franchise administration user, I want confirmation that my
  listing job has been queued.
- **US-06** As a franchise administration user, I want Cmd 01 to abandon the
  request without creating a job.
- **US-07** As an auditor, I want this screen to change no business data.

## 4. Business Rules

### BR-01 -- Access requires a School-user authority pass at level 1

The controller reads the signed-on user profile (`RTVUSRPRF`) and calls
`SGM580` with user group 'SCH', minimum access level 1, and the program name
'SFC712'. SGM580 answers with the internal school-user number, the user's
access level and the cancel code; anything other than 'OK' ends the
controller before the panel is ever shown (SFC712CL.CLP lines 7, 13, 37-40).
Internally SGM580 checks the user master (MENUPRF), the school-user record
(SCHUSR), the user access level (SCHUAL) and the program access level for
'SFC712' (SCHPAL).

Source: SFC712CL.CLP lines 37-40; SGM580.rpg lines 33-41, 62-130.

### BR-02 -- The internal user number is the anchor for the whole run

The internal user number returned by SGM580 is passed into the panel as its
first parameter and is used for every franchise-authority lookup. If SGM580
somehow returns zero, no identity can ever pass the authority checks, so the
user simply cannot launch the report (SFC712CL.CLP lines 8, 38-39, 46-47;
SFC712.RPG lines 43, 123, 145).

Source: SFC712.RPG lines 43, 50-56, 123, 145; SGM580.rpg line 36.

### BR-03 -- The panel returns one two-character key and nothing else

`SFC712` is called with six parameters: internal user number (numeric 5),
Id From (numeric 3), Id To (numeric 3), Item Yr/Mth (numeric 6), the
additional-feature flag (1 character) and a two-character return key
(SFC712.RPG lines 42-48). Cmd 01 returns 'KA'; Cmd 07 returns 'KG'; no
other value is produced by normal processing.

Source: SFC712CL.CLP lines 46-47; SFC712.RPG lines 42-48, 112-115, 223-225.

### BR-04 -- Id From / Id To are re-derived on every entry, never inherited

Whatever values arrive from the caller are wiped at panel start: Id From,
Id To and both description fields are reset to zero/blank before the panel
is first shown (SFC712.RPG lines 77-80). The panel is therefore always a
fresh request; there is no "repeat last run" behaviour.

Source: SFC712.RPG lines 77-80 (change marks 15045 and pipe in columns 1-5,
column 7 blank -- active code).

### BR-05 -- The identity range defaults to the user's own authority span

When the internal user number is not zero, the panel reads every row of the
franchise-authority table (SFRUAL) belonging to that user: the first
identity found becomes the default Id From (only if it is still zero) and
every subsequent identity overwrites the default Id To -- so after the read
Id From is the first and Id To the last identity the user is entitled to, in
authority-table order. The two franchise descriptions are then fetched from
the franchise master (SFCMST) for display; a missing master row leaves the
description blank without an error at this stage (SFC712.RPG lines 81-96).
A user with no authority rows gets a blank range and must type both ids.

Source: SFC712.RPG lines 81-96 (SETLL/READE SFRUAL, CHAIN SFCMST).

### BR-06 -- Id From is mandatory, authorised and must exist

At accept time Id From cannot be zero ("Licensee/Satellite Id From must be
entered.", error line plus reverse-image prompt on the Id From field); the
pair (internal user number, Id From) must exist in the franchise-authority
table -- otherwise "You are not authorised to access this Id.Pls check.";
and Id From must exist in the franchise master -- otherwise "Licensee/
Satellite Id not valid Id." and the description is cleared (SFC712.RPG
lines 118-137).

Source: SFC712.RPG lines 118-137; ERR E-list lines 238, 240-241.

### BR-07 -- Id To is mandatory, authorised and must exist

The identical three-step test is applied to Id To with its own message for
the blank case ("Licensee/Satellite Id To must be entered.") and the same
authority/validity messages, prompting the Id To field instead
(SFC712.RPG lines 140-160).

Source: SFC712.RPG lines 140-160; ERR E-list lines 239-241.

### BR-08 -- The range must be From .. To, never inverted

If Id To is less than Id From the request is rejected with "Licensee/
Satellite Id To must >= Licensee/Satellite Id To." and **both** identity
fields are prompted at once (SFC712.RPG lines 163-167). The comparison
itself is correct (it fires only when To < From); the message text is a
source defect -- it says "Id To must >= ... Id To" where the second term
should be Id From (see section 11).

Source: SFC712.RPG lines 163-167; ERR E-list line 242.

### BR-09 -- Item Yr/Mth is required, must be a real month, and inside the configured year range

A zero month gives "Printing Year / Month must be blank !". Otherwise the
month is turned into the first day of that month (YYYYMM01), converted to
DD/MM/YYYY by `DAT507` and format-checked by `SGM525`; failure gives
"Year/Month must be in YYYYMM format.". `DAT506` then checks the year
against the from-year and to-year held in the system options; on failure
DAT506 writes its own message ("Year MUST be within <from> and <to>.")
straight into the error line and the month field is prompted
(SFC712.RPG lines 170-208).

Source: SFC712.RPG lines 170-208; SGM525.rpg lines 21-48; DAT506.rpg
lines 20-64, 71.

### BR-10 -- A future month is NOT blocked (the guard is commented out)

The original "month must not be later than the system month" rule exists in
the source only as comments (column 7 '*'): it would have shown "Item
Yr/Mth not allow for future month !". Because it is inactive, the system
date and system month are computed (via DAT508 and DAT507) and then used by
nothing; any future month that passes the DAT506 year-range test is
accepted, and message ERR,01 is a dead message (SFC712.RPG lines 64-75,
210-214, 234).

Source: SFC712.RPG lines 64-75, 210-214 (commented-out block), 234.

### BR-11 -- The PDF-by-e-mail option appears only for users with an e-mail address

Before the panel is shown, the panel calls `SGM670`, which looks up the
signed-on profile in the user master to obtain the staff number and then
looks for a non-blank e-mail address for that employee; it answers 'Y' or
'N'. 'Y' switches on the display condition that reveals the "Additional
Feature" heading, the checkbox and the caption ".Receive Report In PDF
Format Through E-mail Attachment"; 'N' hides all three (the checkbox is
additionally protect-and-non-display). The check is made once per panel
invitation, not on every keystroke (SFC712.RPG lines 98-104; SFC712FM.DSPF
lines 54-66). This is the 29/01/2016 change "To check user has email
address, if no email address then not allow to download data".

Source: SFC712.RPG lines 98-104; SGM670.rpg lines 16-39; SFC712FM.DSPF
lines 54-66.

### BR-12 -- The additional-feature checkbox accepts only blank or 'X'

Any other character in the checkbox is rejected with "Please select by 'X'
only." and the field is prompted. The rule is live here (unlike some
sibling panels whose equivalent message is never wired up) and it is tested
with a two-part condition: not blank AND not 'X' (SFC712.RPG lines 216-221).

Source: SFC712.RPG lines 216-221; ERR E-list line 237.

### BR-13 -- Cmd 01 (F1) cancels without creating a job

Cmd 01 ("Cmd 01 = Return") sets the return key to 'KA' and returns; the
controller sees 'KA' and ends without looking up a job queue and without
submitting anything. Nothing is written anywhere on this path
(SFC712.RPG lines 112-115; SFC712CL.CLP line 49; SFC712FM.DSPF lines 9, 29).

Source: SFC712.RPG lines 112-115; SFC712CL.CLP line 49.

### BR-14 -- Cmd 07 (F7) is the only accept key; every other key just re-displays

After validation, a key that is not Cmd 07 sends the program straight back
to the panel, so pressing Enter alone never launches the report -- the
screen legend says "Cmd 07 = Accept Print" and only function keys 1 and 7
are enabled on the record format. Cmd 07 sets the return key to 'KG' and
ends the program (SFC712.RPG lines 223-225; SFC712FM.DSPF lines 9-10, 31).

Source: SFC712.RPG lines 223-225; SFC712FM.DSPF lines 9-10, 31.

### BR-15 -- Accept submits the batch listing job to a configured job queue

On return, unless the key was 'KA', the controller reads system option
**8228** through `MENU16` and uses its alphanumeric value as the target job
queue. It converts the numeric request values to character (user number to
6 characters, Id From and Id To to 3 characters each, month to 6
characters) and submits `CALL PGM(SFC711JQ) PARM(&INNBRC &FIDFRC &FIDTOC
&PYYMMC &ADDFLG)` with job name SFC711JQ. The submission is immediate --
this module has no scheduled-run (SCDDATE/SCDTIME) variant
(SFC712CL.CLP lines 53-67).

Source: SFC712CL.CLP lines 53-67; MENU16.rpg lines 1-10.

### BR-16 -- The user always gets a queued-job confirmation

Immediately after the submission the controller calls `MSGJOBQ` with
'SFC711JQ', which presents the standard "job submitted to job queue"
confirmation for that job name (SFC712CL.CLP line 69).

Source: SFC712CL.CLP line 69.

### BR-17 -- The batch job receives only the request, not the data

SFC711JQ receives user number, the two identity bounds, the month and the
PDF/e-mail flag. Which records it reads, how it decides whether a
Licensee/Satellite's monthly detail is present, how it formats the list and
what it does with the PDF/e-mail flag are all "Unable to determine from
source code." -- SFC711JQ is not among the staged sources
(SFC712CL.CLP lines 65-67).

Source: SFC712CL.CLP lines 65-67.

### BR-18 -- The panel is read-only

The panel reads the menu-control caption record, the franchise-authority
table and the franchise master, and calls date/e-mail services; it adds,
updates or deletes nothing. The menu-control file is even declared
update-capable but is only opened, chained and closed (SFC712.RPG lines
14-17, 58-60, 81-96). No printer file is used by this program: all printed
output belongs to the batch job.

Source: SFC712.RPG lines 14-17, 58-60, 81-96.

### BR-19 -- Screen captions come from the menu-control master

Row 1 (centred system caption) and row 21 (screen caption) are filled from
menu-control record 1 (fields CTLCTR and CTLSCR) which is chained once at
program start; the module's own title "Licensee/Satellite Mthly Detail
Ch-k List" is a constant built into the screen (SFC712.RPG lines 58-60;
SFC712FM.DSPF lines 13, 17-18, 28). Every earlier validation message is
cleared at the top of each panel pass, together with the four field-prompt
indicators, so a corrected entry never keeps the previous complaint
(SFC712.RPG lines 109-110).

Source: SFC712.RPG lines 58-60, 109-110; SFC712FM.DSPF lines 13, 17-18, 28.

## 5. Process Flow

1. Menu option S675 calls `SFC712CL`.
2. `RTVUSRPRF` + `SGM580('SCH', user, min level 1, PRGNM 'SFC712')`;
   cancel code not 'OK' -> end.
3. `SFC712`: chain menu-control record 1 for captions; `DAT508`/`DAT507`
   for the displayed date (and the unused system month); clear Id From/To;
   default the identity range from SFRUAL and fetch descriptions from
   SFCMST; `SGM670` -> show or hide the PDF/e-mail option.
4. Panel loop (SCRN1): Cmd 01 -> return 'KA' -> controller ends.
   Otherwise validate Id From (present / authorised / exists), Id To
   (present / authorised / exists), range (To >= From), month (present /
   real / in year range), checkbox (blank or 'X'). Failures redisplay with
   the message and a prompted field.
5. Cmd 07 -> return 'KG'.
6. Controller: `MENU16` option 8228 -> job queue; `SBMJOB` SFC711JQ with
   the request parameters; `MSGJOBQ` confirmation.

```mermaid
flowchart TD
  A[Menu S675] --> B[Controller SFC712CL]
  B --> C[SGM580 school user auth PRGNM SFC712 min level 1]
  C --> D{Cancel code OK}
  D -->|no| E[End nothing runs]
  D -->|yes| F[Panel SFC712 start up]
  F --> G[Menu control captions and date]
  G --> H[Default Id From and Id To from user authority rows]
  H --> I[SGM670 user has email show PDF email option]
  I --> J[Display panel SCRN1]
  J --> K{Key}
  K -->|Cmd 01| L[Return key KA]
  L --> M[Controller ends no job]
  K -->|Other key| N{All validations pass}
  N -->|no| O[Show message prompt the field]
  O --> J
  N -->|yes| J
  K -->|Cmd 07 and valid| P[Return key KG]
  P --> Q[MENU16 option 8228 resolves job queue]
  Q --> R[SBMJOB SFC711JQ with user ids month flag]
  R --> S[MSGJOBQ confirmation SFC711JQ]
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | Id From | must not be zero | ERR,05 "Licensee/Satellite Id From must be entered." / prompt 22 |
| V2 | Id From | (user number, Id From) must exist in SFRUAL | ERR,08 "You are not authorised to access this Id.Pls check." / 22 |
| V3 | Id From | must exist in SFCMST (description blanked if not) | ERR,07 "Licensee/Satellite Id not valid Id." / 22 |
| V4 | Id To | must not be zero | ERR,06 "Licensee/Satellite Id To must be entered." / prompt 23 |
| V5 | Id To | (user number, Id To) must exist in SFRUAL | ERR,08 / 23 |
| V6 | Id To | must exist in SFCMST | ERR,07 / 23 |
| V7 | Id range | Id To must be >= Id From | ERR,09 (text typo) / 22 and 23 together |
| V8 | Item Yr/Mth | must not be zero | ERR,3 "Printing Year / Month must be blank !" / 21 |
| V9 | Item Yr/Mth | first day of month must be a real date (DAT507 + SGM525) | ERR,2 "Year/Month must be in YYYYMM format." / 21 |
| V10 | Item Yr/Mth | year inside the configured from-year .. to-year (DAT506) | DAT506 text written into the error line / 21 |
| V11 | Item Yr/Mth | not later than the system month | **not enforced** -- rule is commented out; ERR,1 dead |
| V12 | Additional feature | blank or 'X' only | ERR,4 "Please select by 'X' only." / 24 |
| V13 | Additional feature | only offered when the user has an e-mail address | field hidden and protected when SGM670 answers other than 'Y' |

Indicators 21-26 and the 60-character error line are cleared at the top of
every panel pass (SFC712.RPG line 109-110); indicator 18 (e-mail option
visible) is set once, before the panel is first shown.

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| School user authority | MENUPRF, SCHUSR, SCHUAL, SCHPAL (all inside SGM580) | decides whether the person may run the module and supplies the internal user number |
| Franchise (Licensee/Satellite) master | SFCMST | proves an entered identity exists; supplies the 40-character description shown beside Id From / Id To (field SFFRDS) |
| User franchise authority list | SFRUAL | one row per (user number, identity); drives the default range and every authority test (identity field SFULID) |
| Menu control | MENUCTL (record 1) | row 1 and row 21 caption text |
| System date | INVDAT (read by DAT508) | the date shown on the panel and the basis of the (unused) system month |
| Employee contact | SYSEMP (read by SGM670, plus GLCNTL and MENUPRF) | presence of an e-mail address decides whether the PDF option is offered |
| System options | OPTIONS (option 8228, via MENU16) and OPTIONX (from-year/to-year, via DAT506) | target job queue for the submission; permitted year range |
| Report request | no physical file -- parameter set handed to SFC711JQ | user number, Id From, Id To, YYYYMM, PDF/e-mail flag |
| Screen file | SFC712FM | SCRN1 (DSPF) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SGM580 | Out (CALL, via CLP) | School-user authority check, PRGNM 'SFC712', min level 1; returns internal user number and cancel code |
| SFC711JQ | Out (SBMJOB) | the batch listing job itself; **source not staged** |
| SGM670 | Out (CALL) | does the signed-on user have an e-mail address (Y/N) |
| DAT508 | Out (CALL) | system date with century, DD/MM/YYYY basis for the panel date |
| DAT507 | Out (CALL, twice) | date-format conversion (DDMMYYYY to YYYYMMDD; YYYYMMDD to DDMMYYYY) |
| SGM525 | Out (CALL) | DD/MM/YYYY calendar validity of the requested month |
| DAT506 | Out (CALL) | year-range validity plus its own 34-character message |
| MENU16 | Out (CALL, via CLP) | reads OPTIONS option 8228 to name the target job queue |
| MSGJOBQ | Out (CALL, via CLP) | "job submitted" confirmation for SFC711JQ |

## 9. Security and Authorization

- **Entry gate**: `SGM580` with user group 'SCH', minimum access level 1 and
  PRGNM 'SFC712'. The controller aborts on any cancel code other than 'OK'
  (SFC712CL.CLP lines 38-40). Inside SGM580 the user must exist in the user
  master, must have a school-user record, must have a user access level, and
  must meet the program access level recorded for 'SFC712'; otherwise
  SGM580 displays its own refusal screen and the module never appears.
- **Data gate**: every identity that reaches the batch job must have a
  (user number, identity) row in the franchise-authority table SFRUAL, for
  both ends of the range (BR-06, BR-07). The default range is likewise
  derived from that table (BR-05).
- **Residual risk**: authority is tested only on the two **endpoints** of
  the range. The panel does not verify that the user is entitled to every
  identity *between* Id From and Id To, and SFC711JQ (not staged) may or may
  not re-filter -- "Unable to determine from source code." A user entitled
  to identity 001 and 050 therefore requests the range 001-050 (see
  section 11).
- **E-mail option gate**: display-level only -- the checkbox is hidden and
  protected when SGM670 answers other than 'Y'; there is no separate program
  check of the flag at accept time (BR-11).
- **Identity source**: the controller uses `RTVUSRPRF` (the actual
  job's user profile), and SGM670 uses the job's user profile from the RPG
  program data structure; neither can be spoofed from the screen.

## 10. Error Messages

All texts are the in-program error list (E-list ERR, 15 lines x 60
characters defined, 9 populated -- SFC712.RPG lines 22, 231-242). There is
no message file.

| Ref | Text (verbatim from the ERR E-list) | When shown |
|---|---|---|
| ERR,01 | Item Yr/Mth  not allow for future month ! | never -- the rule is commented out (dead message) |
| ERR,02 | Year/Month must be in YYYYMM format. | V9 |
| ERR,03 | Printing Year / Month must not be blank ! | V8 |
| ERR,04 | Please select by 'X' only. | V12 |
| ERR,05 | Licensee/Satellite Id From must be entered. | V1 |
| ERR,06 | Licensee/Satellite Id To must be entered. | V4 |
| ERR,07 | Licensee/Satellite Id not valid Id. | V3, V6 |
| ERR,08 | You are not authorised to access this Id.Pls check. | V2, V5 |
| ERR,09 | Licensee/Satellite Id To must >= Licensee/Satellite Id To. (text typo: the second term should be Id From) | V7 |

`DAT506` may additionally place its own 34-character text ("Year MUST be
within <from-year> and <to-year>.") directly into the error line for the
year-range failure; when the year is acceptable DAT506 blanks the first 34
characters of that line.

## 11. Known Gaps and Business Risks

1. **SFC711JQ not staged.** The listing's columns, selection logic, print
   file, distribution method and its handling of the PDF/e-mail flag are all
   "Unable to determine from source code." This module documents the request
   half only.
2. **No future-month protection.** The check that rejected a month later
   than the system month was commented out; the "system month" value is
   still computed and thrown away. Users can queue a check list for a month
   that has not happened yet, and message ERR,01 is dead
   (SFC712.RPG lines 64-75, 210-214, 234).
3. **Wrong message text for the range rule.** ERR,09 reads "Id To must >=
   Licensee/Satellite Id To", comparing the field with itself in words; the
   logic is right, the message is confusing (SFC712.RPG line 242).
4. **Authority is tested on the range endpoints only** (section 9). An
   inverted or overly wide range is caught only by the two-endpoint and
   To >= From tests.
5. **The e-mail rule is display-enforced only.** "If no email address then
   not allow to download data" is implemented as a screen condition; nothing
   at accept time re-checks the flag, so the guarantee depends entirely on
   field protection (BR-11).
6. **No fallback when option 8228 is missing.** MENU16 leaves its output
   fields untouched when OPTIONS has no 8228 row, so the controller would
   submit with a blank job queue and the CLP has no error handling; the
   result would be an escape message on the user's job.
7. **Unused declarations** (evidence of an earlier design): the program data
   structure fields for program name, parameter count, job name and user
   name, the year/month overlay fields, the clock value from the TIME
   operation, and the time area named on the screen are all defined but
   never used by the panel (SFC712.RPG lines 24-34, 66; SFC712FM.DSPF
   line 23).
8. **The controller does not verify the accept key.** It submits whenever
   the returned key is not 'KA'; the 'KG' value set by the panel is never
   compared (SFC712CL.CLP line 49).

## 12. Considerations for Modernisation

- Keep the three-part identity rule (mandatory, authorised, must exist) and
  the "derive my range from my own authority rows" default -- these are real
  business rules that a rebuild must preserve.
- Restore the future-month rule (or replace it with "not later than the
  current accounting month") and wire message ERR,01 or delete it.
- Fix the ERR,09 wording ("Id To must be greater than or equal to Id From").
- Replace endpoint-only authority with an explicit "every identity in the
  range must be mine" rule, or present the user with a pick-list of their
  own identities instead of a numeric range.
- Enforce the e-mail precondition as a server-side rule rather than a
  display condition, and re-check the flag when the job is created.
- OPTIONS option 8228 and the DAT506 year range are configuration, not code;
  carry them into a settings table with defaults and an error if missing.
- The panel is a pure form; a modern equivalent is a request form plus a job
  scheduler, with SFC711JQ replaced by a report service that also owns the
  PDF/e-mail delivery (currently undefined).

## 13. Modification History

Source-record history, transcribed from the program headers:

| Date | Author | Change (verbatim from source) |
|---|---|---|
| 25/01/2011 | TeeCH | Program written -- "Print Licensee/Satellite Mthly Dtl Chk List" |
| 150415 | TAYLH | RPG: "Add Franchise Id for Licensee & Satellite", "Lookup user access licensee id by user#"; CLP: "Add ID From and ID to" |
| 050615 | TAYLH | "Chg Screen/Rpt Header and id display" |
| 290116 | TAYLH | "To check user has email address, if no email address then not allow to download data" |

| Date | Change |
|---|---|
| 2026-12-20 | Initial reverse-engineered document generated from staged sources (SFC712CL.CLP 71 lines, SFC712.RPG 243 lines, SFC712FM.DSPF 68 lines). Column-7 audit: 63 comment lines marked '*', 0 change-marked '-' lines; all lines with column 7 blank (including the pipe and date marks in columns 1-6) treated as active code. |

## 9. User Stories

# Licensee/Satellite Mthly Chk List

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite Mthly Chk List module (SFC712CL/SFC712) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete. Every criterion is traceable to
the staged source; where a capability depends on the unstaged batch job
SFC711JQ it is marked as a known gap rather than asserted.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Mthly Chk List (S675) |
| Primary Program | SFC712 (selection panel) |
| Controller | SFC712CL |
| Batch listing job | SFC711JQ (job name SFC711JQ) -- source not staged |
| Menu | Licensee/Satellite (franchise) menu option S675 (exact menu number not confirmed from source) |
| Access control | SGM580, user group 'SCH', minimum access level 1, PRGNM 'SFC712' |
| Business Area | Music School Administration -- Licensee/Satellite (franchise) monthly cycle |
| Primary Users | Franchise administration users (Licensee/Satellite support and head-office franchise administration) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC712CL.CLP (71 lines), SFC712.RPG (243 lines), SFC712FM.DSPF (68 lines) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Requesting the monthly check list | US-01, US-02 | Identity range and reporting month |
| E2 -- Working inside my own authority | US-03 | Defaults and entitlements for franchise identities |
| E3 -- Getting the report delivered | US-04, US-05 | Batch submission, PDF by e-mail, confirmation |
| E4 -- Trust and safety | US-06, US-07 | Clean cancel, no data changed |

---

## Epic E1 -- Requesting the monthly check list

### US-01 -- Choose which franchise identities the check list covers

**As a** franchise administration user,
**I want to** enter an "Id From" and an "Id To" Licensee/Satellite identity
number and see the franchise name of each one beside it,
**so that** the monthly check list covers exactly the group of franchise
schools I am working on.

**Acceptance criteria**

1. Both identity numbers are required: a blank start gives "Licensee/
   Satellite Id From must be entered." and a blank end gives "Licensee/
   Satellite Id To must be entered.", each with the offending field
   highlighted and the cursor placed on it.
2. A number that is not one of my authorised identities is rejected with
   "You are not authorised to access this Id.Pls check.".
3. A number that is authorised but has no franchise master record is
   rejected with "Licensee/Satellite Id not valid Id." and its description
   area is cleared.
4. A valid identity shows its 40-character franchise description next to the
   number as soon as the entry passes the checks.
5. A reversed range (Id To lower than Id From) is rejected and both fields
   are highlighted at the same time. (Known wording defect, acknowledged: the
   message text says "Id To must >= Licensee/Satellite Id To" although the
   rule is Id To >= Id From.)
6. Identities in between the two numbers are not individually checked at
   this screen (known gap -- the range endpoints are the only authority
   tests).

### US-02 -- Pick one reporting month

**As a** franchise administration user,
**I want to** enter the Item Yr/Mth as a six-digit year and month,
**so that** the check list reports the monthly cycle I am closing.

**Acceptance criteria**

1. The month is required; leaving it blank is rejected with "Printing Year /
   Month must be blank !".
2. A month that does not form a real calendar month is rejected with
   "Year/Month must be in YYYYMM format." (the day part is always taken as
   the first of the month).
3. A year outside the range configured in the system options is rejected and
   the date utility's own message ("Year MUST be within <from> and <to>.")
   is shown on the error line.
4. The field is prompted with "( e.g:YYYYMM )" on the screen.
5. (Known gap, acknowledged) A month later than the current system month is
   **not** rejected -- that rule is commented out in the program and its
   message is never used.

---

## Epic E2 -- Working inside my own authority

### US-03 -- Only see the franchise identities I am entitled to

**As a** franchise administration user,
**I want** my Id From and Id To to arrive already filled with the first and
last franchise identity I am entitled to,
**so that** I normally only have to press a key to run the list for my whole
book of schools and never see identities that are not mine.

**Acceptance criteria**

1. On entry the range is rebuilt from the franchise-authority list for my
   internal user number: the first identity I am entitled to becomes Id From
   and the last becomes Id To, in the order stored in that list.
2. Any value carried in from a previous caller is discarded -- the screen
   never inherits an old range.
3. If I have no authority rows at all, both fields come up blank and I must
   type them; whatever I then type fails the authority test.
4. The descriptions of the defaulted identities are shown next to the
   numbers.
5. If my internal user number was not supplied by the authority check
   (user number zero), no identity can pass the checks and the report cannot
   be requested.

---

## Epic E3 -- Getting the report delivered

### US-04 -- Send the request to the batch listing job and know it was accepted

**As a** franchise administration user,
**I want** Cmd 07 to hand my request to the system's monthly check list job
and show me a confirmation,
**so that** I can get on with my work while the list is produced.

**Acceptance criteria**

1. Cmd 07 is the only key that launches the report; pressing Enter alone
   re-displays the panel, and Cmd 01 cancels.
2. The job is submitted with my user number, Id From, Id To, the month and
   the additional-feature flag, and carries the job name SFC711JQ.
3. The job goes to the job queue configured as system option 8228.
4. A confirmation naming job SFC711JQ is displayed after submission.
5. Submission happens immediately; this screen offers no scheduled date or
   time.
6. (Known gap, acknowledged) What the job actually prints -- columns,
   selection logic, output queue -- is not determinable from this module's
   source: "Unable to determine from source code."

### US-05 -- Ask for the report as a PDF e-mail attachment when I have e-mail

**As a** franchise administration user with a registered e-mail address,
**I want** to tick "Receive Report In PDF Format Through E-mail Attachment"
before I submit the request,
**so that** the check list reaches me as a PDF without me collecting a
printed copy.

**Acceptance criteria**

1. The "Additional Feature" heading, the tick box and its caption appear
   only when the system confirms that my signed-on user has an e-mail
   address; when it does not, all three are hidden and the field cannot be
   used.
2. The tick box accepts only 'X' or blank -- anything else is rejected with
   "Please select by 'X' only.".
3. Whatever I ticked is passed unchanged to the listing job.
4. The e-mail eligibility check is made once when the screen is entered,
   before I type anything.
5. (Known gap, acknowledged) How the listing job produces and sends the PDF
   is "Unable to determine from source code."; at this screen the rule is
   enforced by hiding the option, not by a second program check at accept
   time.

---

## Epic E4 -- Trust and safety

### US-06 -- Abandon the request cleanly

**As a** franchise administration user,
**I want** Cmd 01 (Return) to leave the screen immediately,
**so that** a mistaken visit does not create a listing job nobody asked for.

**Acceptance criteria**

1. Cmd 01 returns the cancel key 'KA' and the controller ends without
   looking up a job queue and without submitting a job.
2. Nothing is written to any file on the cancel path; no work file or
   work member is created by this module at all.

### US-07 -- Know that asking for a report changes no business data

**As a** franchise administration user or auditor,
**I want** this screen to read reference data only,
**so that** running the check list can never alter franchise, authority or
monthly data.

**Acceptance criteria**

1. The panel only reads the menu-control caption record, the franchise
   authority list and the franchise master; it never adds, updates or
   deletes a record.
2. The panel produces no printed output of its own -- the listing is created
   solely by the batch job.
3. Every error path returns to the same screen with the message cleared on
   the next attempt, so no half-submitted request can linger.

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-06, BR-07, BR-08 | SFC712.RPG lines 118-167; ERR E-list lines 238-242; SFC712FM.DSPF lines 36-47 |
| US-02 | BR-09, BR-10 | SFC712.RPG lines 170-214; SGM525.rpg; DAT506.rpg; SFC712FM.DSPF lines 48-53 |
| US-03 | BR-02, BR-04, BR-05 | SFC712.RPG lines 77-96; SGM580.rpg lines 62-64 |
| US-04 | BR-13, BR-14, BR-15, BR-16, BR-17 | SFC712.RPG lines 112-115, 223-225; SFC712CL.CLP lines 49-69 |
| US-05 | BR-11, BR-12 | SFC712.RPG lines 98-104, 216-221; SGM670.rpg lines 16-39; SFC712FM.DSPF lines 54-66 |
| US-06 | BR-13, BR-18 | SFC712.RPG lines 112-115; SFC712CL.CLP line 49 |
| US-07 | BR-18, BR-19 | SFC712.RPG lines 14-17, 58-60, 109-110 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC712CL_LicenseeSatellite_Mthly_Chk_List*

## 9A. Embedded ERD (Business View)

# Licensee/Satellite Mthly Chk List

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Mthly Chk List (SFC712CL / SFC712)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SFC712CL_LicenseeSatellite_Mthly_Chk_List); shared utilities in BIBASSRC/CTLSRC
> **Physical Files:** SFCMST, SFRUAL, MENUCTL read directly; MENUPRF, SCHUSR, SCHUAL, SCHPAL read by SGM580; INVDAT read by DAT508; GLCNTL, MENUPRF, SYSEMP read by SGM670; OPTIONS (via MENU16) and OPTIONX (via DAT506) read by services; SFC712FM is a display file (not an entity)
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
| SCHOOL_USER | MENUPRF / SCHUSR / SCHUAL / SCHPAL (all accessed inside SGM580) | user profile; internal user number | decides whether the person may run the module and supplies the internal user number that anchors every other lookup |
| LICENSEE_SATELLITE | SFCMST | franchise identity (3-digit numeric, the value held in WFIDFR / WFIDTO) | proves an entered identity exists; supplies the description shown next to Id From and Id To (field SFFRDS) |
| USER_LICENSEE_AUTHORITY | SFRUAL | internal user number + Licensee/Satellite identity (SFULID) | one row per identity a user may act on; source of the default range and of every authority test |
| MENU_CONTROL | MENUCTL (record 1) | control record number (chained on key value 1) | row 1 and row 21 caption text on the panel |
| SYSTEM_DATE | INVDAT (read inside DAT508) | single control record | the date displayed on the panel; basis of the computed-but-unused system month |
| EMPLOYEE_CONTACT | SYSEMP, with GLCNTL (company) and MENUPRF (staff number), all read inside SGM670 | company number + staff number | a non-blank e-mail address decides whether the PDF-by-e-mail option is offered |
| SYSTEM_OPTION | OPTIONS (option 8228, via MENU16) | option number | names the job queue the listing job is submitted to |
| YEAR_RANGE_OPTION | OPTIONX (options 9911 and 9912, via DAT506) | option number | lowest and highest year the reporting month may use |
| REPORT_JOB_REQUEST | no physical file -- parameter set handed to SFC711JQ | n/a | internal user number, Id From, Id To, YYYYMM, additional-feature flag |

Note: this module **writes nothing**. Every entity above is read-only for
SFC712/SFC712CL; the listing job SFC711JQ (not staged) is the entity that
consumes the request and any monthly data it needs.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_USER ||--o{ USER_LICENSEE_AUTHORITY : "identities this user may act on"
    LICENSEE_SATELLITE ||--o{ USER_LICENSEE_AUTHORITY : "identity granted to one or more users"
    SCHOOL_USER ||--o| EMPLOYEE_CONTACT : "staff record holding the e-mail address"
    SCHOOL_USER ||--o{ REPORT_JOB_REQUEST : "raises the request"
    REPORT_JOB_REQUEST }o--|| LICENSEE_SATELLITE : "requests the range from identity to identity"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    YEAR_RANGE_OPTION ||--o| REPORT_JOB_REQUEST : "allowed year window for the month"
    SYSTEM_DATE ||--o| REPORT_JOB_REQUEST : "month and date shown on the panel"
    MENU_CONTROL ||--o| REPORT_JOB_REQUEST : "caption lines shown on the panel"

    SCHOOL_USER {
        string USER_PROFILE "signed-on profile, via RTVUSRPRF and the job data structure"
        numeric INTERNAL_USER_NO "internal school user number from SGM580"
        numeric USER_ACCESS_LEVEL "compared with the program access level"
        numeric PROGRAM_ACCESS_LEVEL "for program SFC712"
    }

    LICENSEE_SATELLITE {
        numeric FRANCHISE_ID "3-digit Licensee or Satellite identity"
        string FRANCHISE_DESCRIPTION "SFFRDS, 40 characters, shown on the panel"
    }

    USER_LICENSEE_AUTHORITY {
        numeric INTERNAL_USER_NO "user the row belongs to"
        numeric LICENSEE_ID "SFULID, one authorised identity"
    }

    EMPLOYEE_CONTACT {
        numeric COMPANY_NO "from GLCNTL"
        numeric STAFF_NO "from MENUPRF"
        string EMAIL_ADDRESS "EMPMAL -- presence switches the PDF option on"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "CTLCTR, centred header caption"
        string CONTROL_LINE_2 "CTLSCR, footer caption"
    }

    SYSTEM_DATE {
        numeric SYSTEM_DATE_DMY "8-digit date with century, via DAT508"
        numeric SYSTEM_MONTH "YYYYMM derived but never used"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO "8228"
        string JOB_QUEUE "CTLQAL -- where SFC711JQ is submitted"
    }

    YEAR_RANGE_OPTION {
        numeric FROM_YEAR "option 9911"
        numeric TO_YEAR "option 9912"
    }

    REPORT_JOB_REQUEST {
        string USER_NO_CHAR "user number as 6 characters"
        string ID_FROM_CHAR "Id From as 3 characters"
        string ID_TO_CHAR "Id To as 3 characters"
        string REPORT_MONTH "YYYYMM as 6 characters"
        string ADDITIONAL_FEATURE_FLAG "blank or X -- PDF by e-mail"
    }
```

## 3. Entity Definitions

### 3.1 SCHOOL_USER (MENUPRF / SCHUSR / SCHUAL / SCHPAL via SGM580)

The person who signs on. The controller takes the job's profile with
`RTVUSRPRF` and hands it to `SGM580` with group 'SCH', minimum access level
1 and program name 'SFC712'. SGM580 resolves the profile to an internal
school user number, reads that user's access level and the program access
level configured for 'SFC712', and answers with the cancel code 'OK' or
'NO'. SFC712 never reads these four files itself -- it receives only the
internal user number as its first parameter (SFC712CL.CLP lines 37-39;
SGM580.rpg lines 21-26, 62-130).

### 3.2 LICENSEE_SATELLITE (SFCMST)

The franchise master: one row per Licensee or Satellite identity. This
module reads it purely to (a) confirm that Id From and Id To are real
identities and (b) display the franchise description (SFFRDS, 40 characters)
next to each number, both at start-up for the defaulted range and again on
each validation pass (SFC712.RPG lines 92-95, 129-136, 152-159). The file is
a shared master -- the same file appears in the file specifications of at
least fourteen other staged SFC/SWS programs -- and its complete record
layout is "Unable to determine from source code." (no DDS staged).

### 3.3 USER_LICENSEE_AUTHORITY (SFRUAL)

The franchise-authority list: one row per (internal user number, authorised
identity SFULID). It is the reason a user sees only their own franchise
book. The panel (a) walks all of the user's rows at start-up to build the
default Id From / Id To, and (b) chains it with the two prepared key lists
KUAL1 and KUAL2 to authorise each entered identity (SFC712.RPG lines 50-56,
81-90, 123, 145). Complete record layout: "Unable to determine from source
code." (no DDS staged); the same file appears in the file specifications of
several other staged SFC programs.

### 3.4 MENU_CONTROL (MENUCTL)

A single shared control record (chained with key value 1) whose CTLCTR
(40 characters, "SYSTEM NAME CENTERED") and CTLSCR (78 characters, "SCREEN
NAME") fields fill the panel's header and footer lines. The file is declared
update-capable in this program but is only opened, chained and closed
(SFC712.RPG lines 17, 58-60; MENUCTL.pf record RMENUCTL).

### 3.5 SYSTEM_DATE (INVDAT, via DAT508)

The system's current control date, converted by DAT508 into an 8-digit date
that includes the century and is displayed on the panel with a
DD/MM/YYYY-style edit word. The panel then converts it to YYYYMMDD and
derives the current YYYYMM, which is used by nothing because the
future-month rule is commented out (SFC712.RPG lines 64-75, 210-214;
DAT508.rpg lines 9-34).

### 3.6 EMPLOYEE_CONTACT (SYSEMP, with GLCNTL and MENUPRF, via SGM670)

The employee record that carries the e-mail address (EMPMAL). SGM670 reads
the company number from GLCNTL, maps the signed-on profile to a staff number
through MENUPRF and chains SYSEMP by (company, staff); a non-blank e-mail
address makes it answer 'Y', which is what makes the "Additional Feature --
Receive Report In PDF Format Through E-mail Attachment" area appear
(SGM670.rpg lines 7-39; SFC712.RPG lines 98-104). SYSEMP's layout is
"Unable to determine from source code." (no DDS staged).

### 3.7 SYSTEM_OPTION (OPTIONS via MENU16)

Option **8228** holds the job-queue name used for the submission; MENU16
chains OPTIONS by option number and returns the option's description,
status, numeric value, edit flag and alphanumeric value -- the controller
uses only the alphanumeric value. When the option row is absent MENU16
leaves the fields untouched and the controller would submit with a blank
job queue (SFC712CL.CLP lines 53-58; MENU16.rpg lines 1-10).

### 3.8 YEAR_RANGE_OPTION (OPTIONX via DAT506)

Options 9911 and 9912 hold the lowest and highest year a date may use.
DAT506 compares the requested month's year with them and, on failure,
returns 'Y' plus a 34-character message ("Year MUST be within <from> and
<to>.") that this module lets it write directly into the screen's error line
(DAT506.rpg lines 20-64, 71; SFC712.RPG lines 199-207).

### 3.9 REPORT_JOB_REQUEST (logical)

The request the controller submits: internal user number converted to 6
characters, Id From and Id To converted to 3 characters each, the month as
6 characters and the 1-character additional-feature flag. There is no
staged work file and no persistent request record -- the parameter list is
the whole contract with SFC711JQ, whose consumption of it is "Unable to
determine from source code." (SFC712CL.CLP lines 60-67).

## 4. Relationship Descriptions

- SCHOOL_USER owns USER_LICENSEE_AUTHORITY rows; the panel derives the
  default identity range from them and refuses any entered identity that is
  not one of them (BR-05, BR-06, BR-07).
- LICENSEE_SATELLITE is referenced by USER_LICENSEE_AUTHORITY (an authority
  row is only meaningful for a real franchise identity) and is independently
  validated for both range endpoints; the panel's error "Licensee/Satellite
  Id not valid Id." is exactly the absence of this link.
- A REPORT_JOB_REQUEST is raised by exactly one SCHOOL_USER and spans one
  contiguous identity range within LICENSEE_SATELLITE; the range is validated
  only at its two endpoints, so identities between them are not individually
  related to the user by this module.
- EMPLOYEE_CONTACT gates an optional attribute of the request: without an
  e-mail address the PDF-by-e-mail flag can never be set from this screen.
- SYSTEM_OPTION supplies the destination queue and YEAR_RANGE_OPTION the
  legal month window for every request; MENU_CONTROL and SYSTEM_DATE supply
  presentation values only.

## 5. Key Design Notes

1. **The internal user number is the only identity that crosses the
   program boundary.** It is produced by the authority gate and then reused
   as the authority-table key twice (validating From and To) and as a
   parameter to the batch job -- nothing else about the person is passed on.
2. **Authority is modelled as a range of contiguous ids, not as a list.**
   The authority table is row-per-identity, but the panel collapses it into
   a first/last pair; that collapse is what makes the endpoint-only check
   possible (and is why mid-range entitlements are not verified here).
3. **No persistence at all.** Unlike the WRKDLC-based report controllers in
   this system, this module has no work file, no member allocation and no
   cleanup step; the request exists only as parameters (SFC712CL.CLP has no
   MBRGET/ADDMBR/OVRDBF/ZAPMBR call).
4. **Configuration is data, not code:** OPTIONS 8228 (job queue) and OPTIONX
   9911/9912 (year window) decide where the job goes and which months are
   legal, and both are read through service programs rather than directly.
5. **SFCMST and SFRUAL are shared franchise masters**, read by a large part
   of the SFC/Licensee-Satellite family; changes to their layouts ripple far
   beyond this module.

## 6. Known Gaps and Migration Notes

- **SFC711JQ is not staged**: the entities the listing itself reads (the
  monthly detail data of each Licensee/Satellite) cannot be named, and the
  way REPORT_JOB_REQUEST is consumed -- including what the
  additional-feature flag does -- is "Unable to determine from source code."
- **No DDS for SFCMST, SFRUAL or SYSEMP**: only the fields this program
  touches (SFFRDS, SFULID, EMPMAL) are provable. A rebuild needs the real
  record descriptions.
- **Authority granularity**: if a rebuild keeps the range form, an explicit
  "all identities in the range must be authorised" rule should be added; the
  AS/400 version checks only the two endpoints.
- **SYSTEM_DATE's derived month is dead weight** in this module and should
  either be used again (to restore the future-month rule) or dropped
  together with message ERR,01.
- **Menu-control and option masters are single-record/shared resources**;
  the modern equivalent is application settings with validation and a
  documented fallback when an option is missing.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD generated from the staged sources of S675 (SFC712CL.CLP, SFC712.RPG, SFC712FM.DSPF) plus the staged sources of the called services (SGM580, SGM670, DAT508, SGM525, DAT506, MENU16). No images rendered. |

## 10. Validation Rules

Tests run in this exact order on every accept pass (the first failure wins:
each one writes the message, sets the prompt indicator(s) and jumps back to
the display).

| # | Field | Test (source) | Failure | Indicator |
|---|---|---|---|---|
| V1 | Id From | `WFIDFR IFEQ 0` (RPG 118) | ERR,05 Licensee/Satellite Id From must be entered. | 22 |
| V2 | Id From | `KUAL1 CHAIN SFRUAL` must find (INNUMB, WFIDFR) (123) | ERR,08 You are not authorised to access this Id.Pls check. | 22 |
| V3 | Id From | `WFIDFR CHAIN SFCMST` must find; WFRDSC blanked on miss (129) | ERR,07 Licensee/Satellite Id not valid Id. | 22 |
| V4 | Id To | `WFIDTO IFEQ 0` (140) | ERR,06 Licensee/Satellite Id To must be entered. | 23 |
| V5 | Id To | `KUAL2 CHAIN SFRUAL` must find (INNUMB, WFIDTO) (145) | ERR,08 (as V2) | 23 |
| V6 | Id To | `WFIDTO CHAIN SFCMST` must find; WTODSC blanked on miss (152) | ERR,07 (as V3) | 23 |
| V7 | Id range | `WFIDTO IFLT WFIDFR` rejected (163) | ERR,09 Licensee/Satellite Id To must >= Licensee/Satellite Id To. (text typo -- the rule is To >= From) | 22 and 23 |
| V8 | Item Yr/Mth | `PYYMM IFEQ *ZERO` (170) | ERR,3 Printing Year / Month must not be blank ! | 21 |
| V9 | Item Yr/Mth | TEMDAT = PYYMM + "01"; DAT507 YYYYMMDD -> DDMMYYYY; `SGM525` flag must be other than 'Y' (178-197) | ERR,2 Year/Month must be in YYYYMM format. | 21 |
| V10 | Item Yr/Mth | `DAT506` flag must be other than 'Y' (199-207) | DAT506's own 34-char text placed in ERROR ("Year MUST be within <from> and <to>.") | 21 |
| V11 | Item Yr/Mth | `PYYMM IFGT CURYM` (future month) | **not enforced** -- the whole block is commented out in the source (210-214); ERR,1 is dead | n/a |
| V12 | Additional Feature | ADD1 not blank AND not 'X' (216-221) | ERR,4 Please select by 'X' only. | 24 |
| V13 | Additional Feature | offered only when SGM670 answered 'Y' (98-104) | display-level only: indicator 18 off hides the field and `DSPATR(PR)` protects it | 18 (display) |

Mixed reference style in the source is reproduced above as coded: the
identity messages are addressed as `ERR,05`..`ERR,09` (two digits) and the
month/flag messages as `ERR,2`, `ERR,3`, `ERR,4` (one digit) -- the E-list
subscript semantics are identical, the difference is cosmetic.

Indicator hygiene: `MOVEA '000000' *IN,21` (109) resets indicators 21-26 at
the top of each pass and `MOVE *BLANKS ERROR` (110) clears the message line;
indicator 18 is deliberately outside that reset range and keeps its value for
the whole invitation.

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Monthly check-list request | the six-parameter call to SFC712 and the five-parameter SBMJOB to SFC711JQ | no persistent record; the parameter list is the whole object |
| Licensee/Satellite (franchise) | SFCMST row (identity + SFFRDS description) | read-only here; identity is 3-digit numeric |
| User franchise entitlement | SFRUAL rows (INNUMB + SFULID) | row-per-identity, collapsed by this panel into a first/last range |
| Reporting month | PYYMM (YYYYMM), materialised as the first day of that month for validation | year window comes from configuration |
| Delivery option | ADD1 ('X' or blank) | "Receive Report In PDF Format Through E-mail Attachment"; meaning to the batch job "Unable to determine from source code." |
| Submission target | OPTIONS option 8228 via MENU16 | job-queue name |
| Listing output | SFC711JQ (not staged) | layout, selection logic and e-mail/PDF handling "Unable to determine from source code." |

## 12. Database Analysis

### 12.1 Files used

| File | Object type | Access | Description |
|---|---|---|---|
| SFC712FM | DSPF (CF E WORKSTN) | `EXFMT SCRN1` | the selection panel; one record format |
| SFCMST | PF (IF E, keyed) | `CHAIN` by franchise identity (3 places) | Licensee/Satellite master; read-only |
| SFRUAL | PF (IF E, keyed) | `SETLL`/`READE` by user number, `CHAIN` by key lists KUAL1/KUAL2 | user franchise-authority list; read-only |
| MENUCTL | PF (IF E, marked UC) | `OPEN` / `CHAIN 1` / `CLOSE` once at start-up | caption lines CTLCTR / CTLSCR |
| OPTIONS | PF | not opened here -- read by MENU16 (called from the CLP) | option 8228 = target job queue |
| OPTIONX | PF | not opened here -- read by DAT506 | from-year / to-year window |
| MENUPRF, SCHUSR, SCHUAL, SCHPAL | PF | not opened here -- read by SGM580 | authorization gate; MENUPRF supplies the internal user number (MENUSR 5S0) |
| INVDAT | PF | not opened here -- read by DAT508 | system control date |
| SYSEMP, GLCNTL | PF | not opened here -- read by SGM670 | e-mail presence for the PDF option |

No printer file and no work file appears in this program, and the CLP
contains no `OVRDBF`, no `CPYOBJ` and no member handling.

### 12.2 Key relationships

See section 9A (embedded ERD). The two key lists prepared by the program are
the whole access design: `KUAL1 = (INNUMB, WFIDFR)` and
`KUAL2 = (INNUMB, WFIDTO)`, both used against SFRUAL; SFCMST is reached by the
bare identity value; MENUCTL by the constant key 1.

### 12.3 Field usage (provable from this program only)

| File | Field referenced | Type/length as used | Use |
|---|---|---|---|
| SFRUAL | SFULID | 3-digit numeric value (moved into WFIDFR/WFIDTO) | the authorised Licensee/Satellite identity |
| SFRUAL | (key field(s) for INNUMB) | 5-digit numeric value | the internal user number; exact field name not referenced by this program -- "Unable to determine from source code." |
| SFCMST | SFFRDS | 40 characters | franchise description displayed in WFRDSC / WTODSC |
| SFCMST | (key field for the identity) | 3-digit numeric value | exact field name not referenced by this program -- "Unable to determine from source code." |
| MENUCTL | CTLCTR | 40A ("SYSTEM NAME CENTERED", staged DDS) | row 1 caption |
| MENUCTL | CTLSCR | 78A ("SCREEN NAME", staged DDS) | row 21 caption |
| MENUPRF | MENPRF / MENUSR | 10A / 5S0 (staged DDS) | profile to internal user number, inside SGM580 |

The complete record layouts of SFCMST, SFRUAL and SYSEMP are "Unable to
determine from source code." -- no DDS for those files is staged. Both are
shared masters used by the wider Licensee/Satellite (SFC) family.

### 12.4 Writes

None. There is no `ADD`, `UPD` or `DELE` operation anywhere in SFC712.RPG, and
the CLP creates no object, member or spool file of its own.

## 13. Data Flow

1. Job's signed-on profile -> `RTVUSRPRF` -> `&ASUSR` -> SGM580 (+ MENUPRF,
   SCHUSR, SCHUAL, SCHPAL) -> `&INNBR` internal user number, `&USRLVL`,
   `&CANCOD`.
2. `&INNBR` -> SFC712 `INNUMB` -> SETLL/READE SFRUAL -> first/last SFULID ->
   `WFIDFR` / `WFIDTO`; each -> CHAIN SFCMST -> SFFRDS -> `WFRDSC` / `WTODSC`.
3. MENUCTL record 1 -> `CTLCTR` (row 1) and `CTLSCR` (row 21).
4. INVDAT via DAT508 -> `SCDATE` (displayed); via DAT507 -> `CURDTE` ->
   `CURYM` (computed, then unused -- see 23.2).
5. Job profile -> SGM670 (+ GLCNTL, MENUPRF, SYSEMP) -> `QDWNYN` -> indicator
   18 -> visibility of the Additional Feature / PDF-by-e-mail area.
6. Screen entries -> the V1..V12 chain -> either back to the panel with a
   message, or out of the program in `XCMDKY`.
7. Accepted request: `INNUMB`, `WFIDFR`, `WFIDTO`, `PYYMM`, `ADD1` -> CLP
   numerics -> `DEC->CHAR` staging -> `SBMJOB` parameters -> SFC711JQ
   (destination of everything from here on is "Unable to determine from
   source code.").
8. OPTIONS option 8228 via MENU16 -> `&CTLQAL` -> `&JOBQ` -> the `JOBQ()`
   operand of the submission.

## 14. User Interface Analysis

Screen `SFC712FM.SCRN1`, 24x80 (`DSPSIZ(24 80 *DS3)`), `CHGINPDFT(CS)`
(cursor control and standard output), `PRINT` enabled. Only `CF01` and `CF07`
are enabled; there is no `CF03`/`CF12`, so F3 and F12 escape to the control
level (the CLP has no monitor -- see 23.6). There is no `KEEP`, so leaving and
re-entering the panel redraws it; there is no `ERRMSG` keyword, the program
owns the message line.

Layout summary (see 2.3 for the full field table): rows 1-2 are the program id
/ system caption / date, and the module title / clock area; rows 7 and 9 are
the identity prompts with their descriptions; row 11 is the reporting month
with the "( e.g:YYYYMM )" hint; rows 14-16 are the conditionally displayed
Additional Feature area; row 20 is the red highlighted 60-character error
line; row 21 the menu-control footer caption; row 22 the key legend
("Cmd 01 = Return", "Cmd 07 = Accept Print").

Key behaviour as the user experiences it:

- The two identity fields already contain the user's own first and last
  authorised franchise identity, with both franchise names shown next to them.
- Typing an identity that is not the user's produces the authority message and
  reverses the field; a reversed range reverses both identity fields at once.
- The month field only accepts a month that exists and whose year is inside the
  configured window; future months are accepted (23.2).
- The PDF/e-mail tick box is simply absent for users with no e-mail address.
- Pressing Enter validates and re-displays; only F7 launches the job and F1
  leaves. The screen legend matches this exactly.
- Because `PRINT` is specified on the record format and no `PRESPOS`/`PMSRCD`
  handling exists, a screen print is possible but produces no designed report.

## 15. Reports

This module produces **no** printed output of its own. The listing itself --
"Print Licensee/Satellite Mthly Dtl Chk List" per the program header, titled
"Licensee/Satellite Mthly Detail Ch-k List" on the screen -- is produced by
the batch job SFC711JQ. Its print file name, column layout, sort order,
heading/detail logic and its treatment of the additional-feature (PDF e-mail)
flag are all "Unable to determine from source code." (source not staged).

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 | CALL (CLP) | in: 'SCH', user profile, min level 1, PRGNM 'SFC712'; out: internal user number, user level, cancel code 'OK'/'NO', store number, special level |
| SFC712 | CALL (CLP) | in/out: INNUMB, WFIDFR, WFIDTO, PYYMM, ADD1; out: XCMDKY ('KA' or 'KG') |
| SFC711JQ | **SBMJOB** (job SFC711JQ, job queue from OPTIONS 8228) | &INNBRC (6 char), &FIDFRC (3 char), &FIDTOC (3 char), &PYYMMC (6 char), &ADDFLG (1 char); immediate, no SCDDATE/SCDTIME |
| SGM670 | CALL (RPG) | in: nothing explicit (reads the job's user profile); out: QDWNYN 'Y' when the user's employee record has an e-mail address |
| DAT508 | CALL (RPG) | out: 8-digit system date including the century (reads INVDAT) |
| DAT507 | CALL (RPG, twice) | date value + from-format + to-format -> converted date |
| SGM525 | CALL (RPG) | 8-char DD/MM/YYYY date -> 'Y' when invalid |
| DAT506 | CALL (RPG) | 8-digit date -> 'Y' plus a 34-character message when the year is outside the OPTIONX window; blanks the message when valid |
| MENU16 | CALL (CLP) | option number 8228 -> description, status, numeric value, edit flag, alphanumeric value (only the last is used) |
| MSGJOBQ | CALL (CLP) | job name 'SFC711JQ' -> the standard "job submitted to job queue" confirmation |

## 17. Error Handling

- Every validation failure is reported in the panel's own 60-character ERROR
  line (row 20, highlighted red) plus reverse-image and cursor positioning on
  the responsible field; processing jumps back to the display, so no partial
  request can escape the panel.
- `DAT506` is the only callee that writes into the caller's message field: the
  program passes `ERROR` as its message parameter, so the utility's own
  34-character text appears verbatim (and is blanked by DAT506 itself when the
  year is acceptable).
- All other texts come from the in-program `ERR` E-list (9 populated entries of
  15). There is no message file, no `SNDPGMMSG` and no `MONMSG` in the panel.
- The authority failure path is not a message at all: SGM580 displays its own
  screen and the CLP simply branches to `ENDPGM`, so the user never sees the
  panel.
- The CLP has no monitor of any kind. A missing OPTIONS 8228 row (23.5), an
  object-authority failure on SFC711JQ, or an operator pressing F3/F12 on a
  panel without those keys all surface as an escape message on the interactive
  job. Nothing is left behind to clean up, because nothing is created before
  the submission.

## 18. Security

- **Program entry** is protected by an explicit authorization call:
  `SGM580('SCH', &ASUSR, min level 1, PRGNM 'SFC712')`; a cancel code other
  than 'OK' ends the controller (CLP 38-40). This module therefore matches the
  documented family standard, and `PRGNM` is its own program name -- there is
  no cross-program authentication quirk here.
- **Data scope** is protected twice over: the identity range defaults from
  SFRUAL, and both endpoints are re-verified against SFRUAL at accept time
  (V2, V5). A zero internal user number (i.e. a caller that bypasses the gate)
  can pass no identity at all.
- **Residual exposure**: entitlement is checked only for the two endpoints, so
  a user authorised for identities 001 and 050 can request 001-050; whether
  SFC711JQ re-filters is "Unable to determine from source code."
- **Delivery scope**: the PDF-by-e-mail option is revealed only to users whose
  employee record carries an e-mail address (SGM670), which keeps the delivery
  address tied to the signed-on profile rather than to anything typed on the
  screen. The enforcement is display-level (23.3).
- **Object authority** remains the underlying control on SFC712CL, SFC712,
  SFC712FM and the masters; calling SFC712 directly bypasses the SGM580 gate
  (it still cannot pass the SFRUAL checks without a valid internal user number,
  but it would bypass the authorization screen and the cancel logic).

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S675] --> CLP[SFC712CL]
  CLP --> A580[SGM580 school user auth]
  CLP --> PGM[SFC712 panel]
  PGM --> D508[DAT508 system date]
  PGM --> D507[DAT507 date format convert]
  PGM --> S670[SGM670 user has email]
  PGM --> S525[SGM525 date validity]
  PGM --> D506[DAT506 year range]
  CLP --> M16[MENU16 reads OPTIONS 8228]
  CLP --> SB[SBMJOB SFC711JQ]
  SB -.-> JQ[batch listing job NOT STAGED]
  CLP --> MSG[MSGJOBQ confirmation]
```

Figure 3 -- call hierarchy. Every call from the panel is a flat `CALL` with an
explicit parameter list (no service programs, no dynamic calls). The date
utilities call further system services internally; those internals are outside
the staged scope for the two utilities not staged (none are called by this
module beyond those listed).

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S675c [S675 components]
    CLP[SFC712CL]
    PGM[SFC712]
    DSP[SFC712FM]
  end
  PGM --> DSP
  PGM --> FRM[SFCMST]
  PGM --> FRA[SFRUAL]
  PGM --> MCT[MENUCTL]
  PGM --> MAIL[SGM670 over SYSEMP]
  PGM --> DATES[DAT508 DAT507 SGM525 DAT506]
  CLP --> AUTH[SGM580 over MENUPRF SCHUSR SCHUAL SCHPAL]
  CLP --> OPT[OPTIONS 8228 via MENU16]
  CLP --> JOB[SFC711JQ via SBMJOB]
  JOB -.-> FRM
```

Figure 2 -- component dependency. The dashed edge is the batch job's use of the
franchise data: which files it actually reads is "Unable to determine from
source code."

## 21. Logical Architecture

A two-artifact "report request" pattern, deliberately thinner than most of its
family: (1) the CLP owns the lifecycle -- authenticate, invite the panel,
interpret the return key, resolve the queue, submit, confirm; (2) the RPG owns
input certification and the derivation of the user's default franchise scope,
and is deliberately stateless. There is no third "work file" layer: unlike the
WRKDLC-based controllers elsewhere in this system, the request is handed to the
batch consumer purely as `SBMJOB` parameters, which removes the member-
allocation and cleanup concerns but also removes any persistent audit trail of
the request. The batch consumer (SFC711JQ) is the report engine and is not
staged. Coupling between the interactive half and the batch half is by
positional parameter convention only -- six parameters in, five parameters out,
with no contract, version or validity check on either side.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 (repeated inside the embedded wiki, section 8) | mermaid only, not rendered in this pass |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded ERD) | mermaid only |

## 23. Technical Observations

### 23.1 SFC711JQ is not staged
The whole business value of the module -- the monthly detail check itself --
lives in an unstaged program. This document can prove what is asked for, not
what is answered. Any rebuild must first recover SFC711JQ (or its replacement)
before the module's behaviour can be specified end to end.

### 23.2 The future-month rule is commented out, and its support code survives
Lines 210-214 (column 7 '*') held `PYYMM IFGT CURYM` -> ERR,1 -> indicator 21.
Because they are comments, `SCDATE` is still fetched from `DAT508`, still
converted by `DAT507` into `CURDTE` and moved into `CURYM` (6 digits of the
YYYYMMDD value) on every invitation -- and `CURYM` is then never read. Message
ERR,1 ("Item Yr/Mth  not allow for future month !") is consequently dead.
Users can therefore queue a check list for a month that has not happened yet.
Also note the derivation itself: `MOVEL CURDTE CURYM` keeps the leading six
digits of a YYYYMMDD value, so the intended "current month" semantics were
correct -- the rule simply is not active.

### 23.3 The e-mail precondition is display-enforced only
Change 290116 ("To check user has email address, if no email address then not
allow to download data") is implemented purely through indicator 18: with 18
off, the ADD1 field and its captions are conditioned off and the field is
`DSPATR(PR)`. No accept-time test re-checks `ADD1` against the user's e-mail
eligibility -- only V12's 'X'/blank syntax test runs. The rule holds as long as
the display file is used as designed; it is not a program-enforced invariant.

### 23.4 Wrong message text on the range rule
`ERR,09` reads "Licensee/Satellite Id To must >= Licensee/Satellite Id To." --
the second term should be Id From. The comparison at line 163
(`WFIDTO IFLT WFIDFR`) is correct, so the only defect is the wording the user
sees when they invert the range.

### 23.5 No fallback for a missing OPTIONS 8228 row
`MENU16` chains OPTIONS by option number and returns its parameters; when the
row is absent it leaves the output fields untouched (staged MENU16 source).
`SFC712CL` then uses `&CTLQAL` as the job queue without testing it and has no
monitor, so an unconfigured system produces an escape message on the user's
interactive job after the request has already been accepted.

### 23.6 No F3/F12 handling and no CLP monitor
The record format enables only CF01 and CF07. An operator who presses F3 or
F12 escapes to the CLP, which has no `MONMSG`, so the interactive job shows the
unmonitored escape. Harmless in effect (nothing was written) but a poor end-
user experience, and the reason the module should not be described as
"cancel-safe" on keys other than F1.

### 23.7 Dead declarations
The program data structure fields `QPROG`, `QPARMS`, `QJOBN` (244-253) and
`QUSER` (254-263) and the `YYMM1`/`INYY1`/`INMM1` overlay are never referenced
in any calculation; the `TIME` operation result `TTIME` is never used; the
screen names a `TIME` field (DSPF line 23) that has no length or I/O attribute
in the staged DDS and is never assigned by the program, so the "Time.:"
caption on row 2 shows nothing meaningful. These are residues of earlier
designs, not evidence of missing documentation.

### 23.8 The controller tests only the cancel key
`IF (&KEY1 *EQ 'KA') THEN(GOTO CMD(END))` is the whole post-panel decision: the
accept value 'KG' is set by the panel but never compared by the controller, so
any unexpected key value would still submit a job. In practice only 'KA' and
'KG' can be returned by normal processing.

### 23.9 Numeric-to-character staging of the job parameters
`&INNBR` (DEC 5 0) is moved into a 6-character `&INNBRC`, so the batch job
receives a right-justified value with a leading blank; the identity values are
staged into 3-character fields (no leading blank, because the destination is
exactly as wide as the source digits) and the month into 6 characters. Any
rebuild of SFC711JQ must keep this positional and width convention or the
parameters will be misread.

### 23.10 Fixed-format parsing audit (project rule)
`SFC712.RPG`: 243 source lines (244 split records including the final empty
segment). Column 7 '*' comment lines: **63**. Column 7 '-' (modified-active)
lines: **0**. Lines whose columns 1-5 carry change marks -- `15045`, `29016`
and the continuation pipe/other byte in column 1 -- but whose column 7 is
blank were treated as **active code**; that is where the franchise master and
authority file additions, the KLIST definitions and the parameter list
additions come from. 29 bytes above 127 occur in the source (0x9A in column 5
of the boxed header rules, 0x98 in column 1 of two continuation-style lines);
they are EBCDIC-derived artefacts, normalised in Appendix B and never treated
as comment markers. `SFC712FM.DSPF`: 68 lines, 4 column-7 '*' comment lines,
0 column-7 '-' lines. `SFC712CL.CLP`: 71 lines, header comments only.

## Appendix A: Dependency Inventory

Availability reflects the staged sets only (`01_SOURCE_FILE\SFC712CL_LicenseeSatellite_Mthly_Chk_List`,
`01_SOURCE_FILE\_SUBPROGRAMS` and other staged module folders). No live IBM i
`read_member` search was performed in this offline pass.

| Dependency | Type | Availability (staged set) | Use in this module |
|---|---|---|---|
| SFC712CL | CLP | Available (staged folder; SCSRC) | controller: auth gate, panel call, OPTIONS 8228 lookup, SBMJOB, MSGJOBQ |
| SFC712 | RPG (OPM) | Available (staged folder; SCSRC) | selection panel and validation |
| SFC712FM | DSPF | Available (staged folder; SCSRC) | panel record format SCRN1 |
| SFC711JQ | RPG batch (expected) | **Not found** (absent from every staged set) | the batch listing job itself -- all its logic "Unable to determine from source code." |
| SGM580 | RPG | Available (_SUBPROGRAMS) | School-user authorization gate (PRGNM 'SFC712', min level 1) |
| SGM580FM | DSPF | Available (_SUBPROGRAMS) | SGM580's own refusal screen |
| SGM670 | RPG | Available (_SUBPROGRAMS) | does the signed-on user have an e-mail address (Y/N) |
| SGM525 | RPG | Available (_SUBPROGRAMS) | DD/MM/YYYY calendar validity of the requested month |
| DAT506 | RPG | Available (_SUBPROGRAMS) | year-range validity + 34-char message written into the error line |
| DAT507 | RPG | Available (_SUBPROGRAMS) | date-format conversion (used twice) |
| DAT508 | RPG | Available (_SUBPROGRAMS) | system date with century for the panel date line |
| MENU16 | RPG | Available (CTLSRC; staged copy under SST930_Print_Student_IU_Transaction) | OPTIONS lookup for option 8228 (job queue) |
| MSGJOBQ | CLP | Available (CTLSRC; staged copy is a 1-byte placeholder, so its internals are Not found) | "job submitted" confirmation for SFC711JQ |
| MENUCTL | PF | Available (_SUBPROGRAMS, DDS staged) | caption record 1 (CTLCTR, CTLSCR) |
| MENUPRF | PF | Available (_SUBPROGRAMS, DDS staged) | user master inside SGM580 (MENPRF, MENUSR) |
| SCHUSR, SCHUAL, SCHPAL | PF | Not found in the staged set (referenced by SGM580; per project classification these school-authority files live with the school masters) | authorization levels and school-user record |
| OPTIONS | PF | Available (_SUBPROGRAMS, DDS staged) | option 8228 = target job queue (read via MENU16) |
| OPTIONX | PF | Available (_SUBPROGRAMS, DDS staged) | from-year / to-year window (read via DAT506) |
| INVDAT | PF | Not found (read by DAT508) | system control date |
| SYSEMP | PF | Not found (read by SGM670) | employee e-mail address (EMPMAL) |
| GLCNTL | PF | Not found (read by SGM670) | default G/L company for the SYSEMP key |
| SFCMST | PF | Not found (no DDS staged; read directly by SFC712) | Licensee/Satellite master (SFFRDS description) |
| SFRUAL | PF | Not found (no DDS staged; read directly by SFC712) | user franchise-authority list (SFULID) |

Note on the two masters: both are used by a large part of the SFC (Licensee/
Satellite) family and are certainly present on the live system in a library
outside the staged set -- "Not found" here means only "absent from the staged
source sets of this repository", which is the classification this document set
uses. Recovering their DDS is a prerequisite for any rebuild.

Nothing in this module uses MBRGET, ADDMBR, ZAPMBR, WRKDLC, DEV500, DLTOVR or
SBMPGM -- the member-based work-file pattern of the sibling report controllers
does not appear here.

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed below as stored, with
non-printable EBCDIC-derived bytes normalised for ASCII output (0x9A in the
sequence area shown as +, 0x98 in column 1 shown as |) and trailing blanks
trimmed. Line numbers are not added: the left margin is the fixed-format
column structure and must stay intact.

### B.1 SFC712CL.CLP (CLP controller, 71 lines)

```
/*===================================================================*/
/* Date    Name    Description                                       */
/* 150415  TAYLH   Add ID From and ID to                             */
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC712')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&PYYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PYYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ADDFLG) TYPE(*CHAR) LEN(1)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&FIDFR) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDFRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FIDTO) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDTOC) TYPE(*CHAR) LEN(3)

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

             CALL       PGM(SFC712) PARM(&INNBR &FIDFR &FIDTO &PYYMM +
                          &ADDFLG &KEY1)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&PYYMMC) VALUE(&PYYMM)
             CHGVAR     VAR(&FIDFRC) VALUE(&FIDFR)
             CHGVAR     VAR(&FIDTOC) VALUE(&FIDTO)
             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)

             SBMJOB     CMD(CALL PGM(SFC711JQ) PARM(&INNBRC &FIDFRC +
                          &FIDTOC &PYYMMC &ADDFLG)) JOB(SFC711JQ) +
                          JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SFC711JQ')

 END:        ENDPGM
```

### B.2 SFC712.RPG (OPM RPG selection panel, 243 lines)

```
    +H*****************************************************************
    +H*  PROGRAM NAME  :  SFC712                                      *
    +H*  DESCRIPTION   :  Print Licensee/Satellite Mthly Dtl Chk List *
    +H*  DATE WRITTEN  :  25/01/2011                                  *
    +H*  WRITTEN BY    :  TeeCH                                       *
    +H*---------------------------------------------------------------*
    +H* Date    Name   Description                                    *
    +H* 150415  TAYLH  Add Franchise Id for Licensee & Satellite      *
    +H*                Lookup user access licensee id by user#        *
    +H* 050615  TAYLH  Chg Screen/Rpt Header and id display           *
    +H* 290116  TAYLH  To check user has email address, if no email   *
    +H*                address then not allow to download data        *
    +H*---------------------------------------------------------------*
     FSFC712FMCF  E                    WORKSTN
15045FSFCMST  IF  E           K        DISK
15045FSFRUAL  IF  E           K        DISK
     FMENUCTL IF  E                    DISK                           UC
     C*
    +F*****************************************************************
    +F******Calculation Specifications*********************************
    +F*****************************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
    +E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
     I*=====================================================================
     I            DS
     I                                        1   60YYMM1
     I                                        1   40INYY1
     I                                        5   60INMM1
    +I** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     I*=====================================================================
     C*
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
15045C                     PARM           WFIDFR  30
15045C                     PARM           WFIDTO  30
     C                     PARM           PYYMM   60
     C                     PARM           ADD1
     C                     PARM           XCMDKY  2
     C*
15045C           KUAL1     KLIST
  |  C                     KFLD           INNUMB
  |  C                     KFLD           WFIDFR
  |  C*
  |  C           KUAL2     KLIST
  |  C                     KFLD           INNUMB
15045C                     KFLD           WFIDTO
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C*
    +C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DAT508'
     C                     PARM           SCDATE  80       With Century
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
15045C                     Z-ADD0         WFIDFR
  |  C                     Z-ADD0         WFIDTO
  |  C                     MOVEL*BLANK    WFRDSC
  |  C                     MOVEL*BLANK    WTODSC
  |  C           INNUMB    IFNE 0
  |  C           INNUMB    SETLLSFRUAL
  |  C           INNUMB    READESFRUAL                   98
  |  C           *IN98     DOWEQ'0'
  |  C           WFIDFR    IFEQ 0
  |  C                     Z-ADDSFULID    WFIDFR
  |  C                     ENDIF
  |  C                     Z-ADDSFULID    WFIDTO
  |  C           INNUMB    READESFRUAL                   98
  |  C                     ENDDO
  |  C*
  |  C           WFIDFR    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WFRDSC
  |  C           WFIDTO    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WTODSC
15045C                     ENDIF                           INNUMB<>0
      *
29016C                     SETOF                     18
29016C                     MOVE *BLANKS   QDWNYN  1
  |  C                     CALL 'SGM670'
  |  C                     PARM           QDWNYN
  |  C           QDWNYN    IFEQ 'Y'
  |  C                     SETON                     18
29016C                     ENDIF
     C*
|    C           START     TAG
     C*
     C                     EXFMTSCRN1
     C                     MOVEA'000000'  *IN,21
     C                     MOVEL*BLANKS   ERROR  60
     C*
     C   KA                DO
     C                     MOVE 'KA'      XCMDKY
     C                     GOTO END
     C                     ENDDO                           KA
     C*
    +C* Validate Frachise/Licensee Id from
15045C           WFIDFR    IFEQ 0
  |  C                     MOVELERR,05    ERROR
  |  C                     SETON                     22
  |  C                     GOTO START
  |  C                     ELSE
  |  C           KUAL1     CHAINSFRUAL               98
  |  C   98                DO
  |  C                     MOVELERR,08    ERROR
  |  C                     SETON                     22
  |  C                     GOTO START
  |  C                     ENDDO
  |  C           WFIDFR    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WFRDSC
  |  C   98                DO
  |  C                     MOVEL*BLANK    WFRDSC
  |  C                     MOVELERR,07    ERROR
  |  C                     SETON                     22
  |  C                     GOTO START
  |  C                     ENDDO
  |  C                     ENDIF
  |  C*
  | +C* Validate Frachise/Licensee Id to
  |  C           WFIDTO    IFEQ 0
  |  C                     MOVELERR,06    ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ELSE
  |  C           KUAL2     CHAINSFRUAL               98
  |  C   98                DO
  |  C                     MOVELERR,08    ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ENDDO
  |  C*
  |  C           WFIDTO    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WTODSC
  |  C   98                DO
  |  C                     MOVEL*BLANK    WTODSC
  |  C                     MOVELERR,07    ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ENDDO
  |  C                     ENDIF
  |  C*
  | +C* Validate Licensee Id From >= Licensee To
  |  C           WFIDTO    IFLT WFIDFR
  |  C                     MOVELERR,09    ERROR
  |  C                     SETON                     2223
  |  C                     GOTO START
15045C                     ENDIF
    +C*
    +C* Validate Generate Yr/Mth
     C           PYYMM     IFEQ *ZERO
     C                     MOVELERR,3     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDPYYMM     TEMMM
     C                     Z-ADD01        TEMDD
     C                     Z-ADDTEMDAT    XYYMM   80        YMD
     C                     Z-ADD0         ZYYMM   80        DMY
     C                     CALL 'DAT507'
     C                     PARM XYYMM     INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           ZYYMM     PARM           OTDATE  80        DMY
     C*
    +C*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
    +C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF                           WFRMTH<>0
     C*
     C*          PYYMM     IFGT CURYM
     C*                    MOVELERR,1     ERROR
     C*                    SETON                     21
     C*                    GOTO START
     C*                    ENDIF
     C*
     C           ADD1      IFNE *BLANK
     C           ADD1      ANDNE'X'
     C                     MOVELERR,4     ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ENDIF
     C*
     C  NKG                GOTO START
     C*                                                                -----
     C                     MOVE 'KG'      XCMDKY
     C*                                                                -----
|    C           END       TAG
     C                     SETON                     LR
     C                     RETRN
     C*
     O* T A B L E S
     O*=====================================================================
**
           Item Yr/Mth  not allow for future month !        01
            Year/Month must be in YYYYMM format.            02
          Printing Year / Month must not be blank !         03
               Please select by 'X' only.                   04
 Licensee/Satellite Id From must be entered.                05
 Licensee/Satellite Id To must be entered.                  06
 Licensee/Satellite Id not valid Id.                        07
 You are not authorised to access this Id.Pls check.        08
 Licensee/Satellite Id To must >= Licensee/Satellite Id To. 09
    + *****************************************************************
```

### B.3 SFC712FM.DSPF (display file, 68 lines, record format SCRN1)

```
     A*%%TS  SD  20150605  101434  TAYLH       REL-V7R1M0  5770-WDS
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      PRINT
    +A*****************************************************************
     A          R SCRN1
     A*%%TS  SD  20150605  101434  TAYLH       REL-V7R1M0  5770-WDS
     A                                      CF01
     A                                      CF07
     A                                  1  2'SFC712'
     A                                      COLOR(WHT)
     A            CTLCTR        40A  O  1 18DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 63'Date.:'
     A                                      COLOR(WHT)
     A                                  2 18'Licensee/Satellite Mthly Detail Ch-
     A                                      k List'
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 63'Time.:'
     A                                      COLOR(WHT)
     A                                  2 70TIME
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A            ERROR         60A  O 20 11DSPATR(HI)
     A                                      COLOR(RED)
     A            CTLSCR        78A  O 21  2COLOR(WHT)
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 22 59'Cmd 07 = Accept Print'
     A                                      COLOR(RED)
     A            SCDATE         8Y 0O  1 70DSPATR(UL)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                  7 18'Id From.....:'
     A                                      COLOR(WHT)
     A            WFIDFR         3Y 0B  7 32COLOR(TRQ)
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A            WFRDSC        40A  O  7 36
     A            WFIDTO         3Y 0B  9 32COLOR(TRQ)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A            WTODSC        40A  O  9 36
     A                                 11 18'Item Yr/Mth :'
     A                                      COLOR(WHT)
     A            PYYMM          6Y 0B 11 32EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                 11 40'( e.g:YYYYMM )'
     A  18                             14 18'Additional Feature'
     A  18                                  DSPATR(UL)
     A                                      COLOR(YLW)
     A  18        ADD1           1A  B 16 18
     A  24                                  DSPATR(RI)
     A  24                                  DSPATR(PC)
     A  18                                  DSPATR(UL)
     A N18                                  DSPATR(PR)
     A N18                                  COLOR(BLU)
     A  18                                  COLOR(TRQ)
     A  18                             16 20'.Receive Report In PDF Format Thro-
     A                                      ugh E-mail Attachment'
     A                                      COLOR(BLU)
     A                                  9 18'Id To.......:'
     A                                      COLOR(WHT)
```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch-8 prompt (col-7 comment rule included) | 2026-12-20 | Generated for S675 from the staged sources SFC712CL.CLP (71 lines), SFC712.RPG (243 lines), SFC712FM.DSPF (68 lines) plus the staged callees SGM580, SGM670, SGM525, DAT506, DAT507, DAT508, MENU16. Markdown only: ASCII-only output, no rendered images, all figures as mermaid fenced blocks. Sections 8, 9 and 9A embed the standalone Business Rules Wiki, User Stories and ERD files verbatim. SFC711JQ is not staged, so every statement about the listing content is marked "Unable to determine from source code." |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu S675 | SFC712CL | CALL | entry |
| SFC712CL | RTVUSRPRF (native command) | command | always, before the authority check |
| SFC712CL | SGM580 | CALL | always; gate on `&CANCOD` = 'OK' |
| SGM580 | MENUPRF, SCHUSR, SCHUAL, SCHPAL | file CHAIN | inside the authority check |
| SGM580 | SGM580FM | EXFMT | only when access is refused |
| SFC712CL | SFC712 | CALL | only after a 'OK' cancel code |
| SFC712 | MENUCTL | OPEN / CHAIN 1 / CLOSE | once at start-up |
| SFC712 | DAT508 | CALL | once at start-up (displayed date) |
| SFC712 | DAT507 | CALL | once at start-up (DMY -> YMD), then once per validated month (YMD -> DMY) |
| SFC712 | SFRUAL | SETLL / READE | once at start-up, only when the internal user number is not zero |
| SFC712 | SFCMST | CHAIN | at start-up for both defaulted identities, and again for each identity during validation |
| SFC712 | SGM670 | CALL | once per panel invitation, before the first EXFMT |
| SFC712 | SGM525 | CALL | each accept attempt with a non-zero month, after SGM525's caller built the first-of-month date |
| SFC712 | DAT506 | CALL | each accept attempt whose month passed SGM525 |
| SFC712 | SFC712FM (SCRN1) | EXFMT | every panel pass |
| SFC712CL | MENU16 | CALL | only when the panel did not return 'KA' |
| MENU16 | OPTIONS | CHAIN | inside the option lookup (option 8228) |
| SFC712CL | SFC711JQ | SBMJOB (job SFC711JQ, JOBQ from OPTIONS 8228) | only when the panel did not return 'KA'; immediate, no SCDDATE/SCDTIME |
| SFC712CL | MSGJOBQ | CALL | immediately after the submission |

There is no cancel-path cleanup call (no ZAPMBR), no scheduled-submission
branch, and no call at all on the F1/'KA' path beyond SGM580 and SFC712.

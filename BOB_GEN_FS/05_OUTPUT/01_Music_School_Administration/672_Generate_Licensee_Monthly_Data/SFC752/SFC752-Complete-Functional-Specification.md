# SFC752 -- Generate Licensee Monthly Data
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | not rendered (markdown-only build) | section 5 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | not rendered (markdown-only build) | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | not rendered (markdown-only build) | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | not rendered (markdown-only build) | section 9A (and 12.2) |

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

**Generate Licensee Monthly Data** (menu S672) is the operator's request panel
for the monthly licensee/satellite data build. The franchisor user supplies a
**Licensee/Satellite Id From**, a **Licensee/Satellite Id To** (1-999) and a
**Generate Year/Month** (yyyymm); the panel proves the ids are real and belong
to the operator's access list, proves the month is real, in range and not in the
future, and proves that nothing has been produced for that month yet for ANY
licensee inside the range. On acceptance with F7 (Cmd 07) the controller
`SFC752CL` submits the batch generation job **SFC751** (job name SFC751) and
confirms the submission with `MSGJOBQ`.

The panel is deliberately empty of business logic: **every file it opens is
input-only** (`IF` file specs, SFC752.RPG lines 13-19) and the program writes
nothing. The monthly data itself -- licensee teacher payroll and royalty figures
-- is created by SFC751, which is **not staged**; neither its inputs, its
outputs, nor the identity of the programs that create the SFLPRD/SFRDTL rows
this panel tests for are traceable from the staged source ("Unable to determine
from source code.").

Two facts dominate any review of this module: the **default month it offers
becomes unacceptable on the payroll processing day** (the offered next-month
default collides with its own "no future month" rule), and the **OPTIONS 8228
job queue the controller looks up is never used** by the SBMJOB. Both are
described in sections 11, 18 and 23.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SFC752CL.CLP | 73 | Controller: SGM580 authorization call, call to the panel, KA test, OPTIONS 8228 lookup (unused), SBMJOB SFC751, MSGJOBQ confirmation |
| SFC752.RPG | 289 | Panel: MENUCTL captions, date/processing-day services, month default, access-list range defaults, endpoint and month validation, two "already produced" scans, accept/cancel key |
| SFC752FM.DSPF | 69 | Display file: SCRN1 (single record format), CF01/CF07, KEEP, PRINT |

Consulted for call/file contracts only (all shared, staged copies): `SGM580.RPG`
(authorization), `DAT506.RPG`, `DAT507.RPG`, `DAT508.RPG`, `SGM525.RPG`
(date services), `MENUCTL.PF`, `SGMTRD.PF` (layouts). The satellite twin
`SFC781CL.CLP` / `SFC781.RPG` (menu S684) was compared for the shared batch
program and the message list; findings are flagged as cross-references in
section 23.

### 1.2 Scope

In scope: the authorization pattern and its parameters, the panel's defaulting
and validation rules, the two duplicate-run scans, the accept/cancel contract
and the submission contract to SFC751. Out of scope / not traceable: SFC751
itself, the physical layouts of SFCMST/SFRUAL/SFLPRD/SFRDTL (DDS not staged),
and the true purpose of OPTIONS option 8228 inside MENU16. Where those matter
this document states: "Unable to determine from source code."

## 2. Program Overview

### 2.1 SFC752CL (CLP, controller, 73 lines)

1. Declares the SGM580 contract variables (`&MINLVL` = 1, `&PRGNM` = 'SFC752',
   `&INNBR`, `&USRLVL`, `&CANCOD`, `&STRNUM`, `&SPELVL`) plus the panel and
   submission variables (lines 7-31).
2. `RTVUSRPRF RTNUSRPRF(&ASUSR)` then `CALL PGM(SGM580) PARM('SCH' &ASUSR
   &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)` -- the
   **authorization gate** (lines 38-40).
3. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- refused users never see
   the panel and nothing is submitted (line 41).
4. `CALL PGM(SFC752) PARM(&INNBR &KEY1 &FIDFR &FIDTO &YYMM)` (lines 46-47).
5. `IF COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))` -- F1/cancel path (line 49).
6. `CHGVAR &CTLQS = 8228`; `CALL PGM(MENU16)`; `CHGVAR &JOBQ VALUE(&CTLQAL)` --
   job-queue lookup, never applied (lines 53-58).
7. Numeric-to-character conversions: `&INNBRC` (never used afterwards),
   `&YYMMC`, `&ACTYMC` (set from `&YYMM`), `&FIDFRC`, `&FIDTOC` (lines 60-64).
8. `SBMJOB CMD(CALL PGM(SFC751) PARM(&FIDFRC &FIDTOC &ACTYMC &YYMMC))
   JOB(SFC751)` -- **batch submission, no JOBQ, no SCDDATE/SCDTIME** (68-69).
9. `CALL PGM(MSGJOBQ) PARM('SFC751')` -- the confirmation message (line 71);
   `END: ENDPGM` (line 73).

**Auth pattern (explicit):** SGM580 with user group `'SCH'`, `MINLVL = 1`,
**`PRGNM = 'SFC752'`** (line 13) -- identical to the panel's own program name,
so there is **no cross-naming quirk** in this controller (unlike SGM664CL, which
passes PRGNM='SWS556', or the GETUSR/EDU family). **Batch job: yes** -- the work
is submitted out-of-job with SBMJOB (job name SFC751) and announced with MSGJOBQ;
nothing is generated in the interactive job.

### 2.2 SFC752 (OPM RPG, 289 lines)

| Aspect | Value |
|---|---|
| Files (lines 13-19) | SFC752FM (CF E WORKSTN); MENUCTL, SFLPRD, SGMTRD, SFRDTL, SFCMST, SFRUAL -- all `IF E` input-only disk files; the last two were added by the 2015 change (sequence-area marks "02035") |
| E-list | ERR: 1 set x 20 fields x 60 chars (line 21); 15 entries supplied (lines 274-289) |
| SDS | QPROG, QPARMS, QJOBN (SDS positions 244-253), QUSER (254-263), lines 23-28 -- declared, never referenced |
| Data structures | YYMM1/INYY1/INMM1 (lines 30-33, never referenced -- dead); TEMDAT/TEMMM/TEMDD (35-38) build YYYYMM01 |
| *ENTRY PLIST | INNUMB 5 0 (internal user no), CMDKEY 2 (KA/KG), WFIDFR 3 0, WFIDTO 3 0, YYMM 6 0 -- the last three are the display-file fields themselves |
| Key lists | KUAL1 = INNUMB + WFIDFR, KUAL2 = INNUMB + WFIDTO (lines 47-53) for the SFRUAL authority chains |
| Start-up | CHAIN MENUCTL rec 1 (ind 99 untested); XGFNAM = CTLNAM (never displayed); CALL DATGET (result discarded); CALL DAT508 -> SCDATE; TIME TTIME (unused); CALL DAT507 -> CURDTE/CURYM/DAY (lines 55-79) |
| Month default | CHAIN SGMTRD for CURYM -> PDAY = SGMPRD (else ERR,10); YYMM = CURYM; if DAY >= PDAY then YYMM + 1 and, when the month part > 12, + 88 (lines 81-97) |
| Range defaults | SETLL/READE SFRUAL for the user: From = first id, To = last id; CHAIN SFCMST for both descriptions (lines 99-118) |
| Panel loop | START TAG / EXFMT SCRN1 / MOVEA reset of indicators 21-27 / ERROR cleared; F1 exit; From, To, range, month validation; SFLPRD and SFRDTL scans; NKG loop; KG accept (lines 120-267) |
| Exit | END TAG SETON LR with CMDKEY = 'KA' or 'KG' (lines 269-270) |

### 2.3 SFC752FM.DSPF (69 lines)

File keywords: `DSPSIZ(24 80 *DS3)`, `CHGINPDFT`, `MSGLOC(24)`, `PRINT`,
`ROLLUP(88)`, `ROLLDOWN(89)`. One record format `SCRN1` with `CF07`, `CF01` and
`KEEP` (lines 13-17).

Layout: "SFC752" (1,2) + `CTLCTR` (1,18, reverse image, REFFLD CTLCTR MENUCTL) +
"Date:" 1,65 + `SCDATE` 8Y 0 output (1,71, highlight/yellow, EDTWRD DD/MM/YYYY);
title literal "     Generate Monthly Licencee Data     " at 2,18 (split across
lines 23-24; note the "Licencee" spelling on screen vs "Licensee" in the menu) +
`CTLSCR` (21,2, underline) + "Time:" 2,65 + field-level `TIME` (2,71);
"Generate Data For :" (5,4, underline); "Licensee/Satellite Id From:" (7,4) +
`WFIDFR` 3Y 0 input (7,32, TRQ, EDTCDE(Z), RI+PC under indicator 22) + `WFRDSC`
40A output (7,36); "Licensee/Satellite Id To.." (9,4) + `WFIDTO` 3Y 0 (9,32,
indicator 23) + `WTODSC` 40A (9,36); "Generate Year/Month.......:" (12,4) +
`YYMM` 6Y 0 (12,32, TRQ, EDTCDE(Z), RI+PC under indicator 21) + "(yyyymm)"
(12,39); `ERROR` 60A output (20,11, red); legends "Cmd 01= Return" (22,2, white)
and "Cmd 07= Accept" (22,65, red).

No subfile, no function keys beyond F1/F7, no schedule fields.

## 3. Functional Specification

### 3.1 What the module does (business language)

- Asks an authorised franchisor user for a block of licensees/satellites and one
  month.
- Defaults that block to exactly what the user's access list covers, and the
  month to where the payroll/royalty cycle currently stands.
- Refuses anything unknown, unauthorised, malformed, future-dated or already
  produced.
- Releases one batch job (SFC751) to do the actual monthly build, and tells the
  user it was submitted.

### 3.2 Inputs (panel fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| Licensee/Satellite Id From | WFIDFR (returned to the CLP as &FIDFR) | 3Y 0, EDTCDE(Z) | yes (V1-V3) | BR-07, BR-08, BR-09 |
| Licensee/Satellite Id To | WFIDTO (returned as &FIDTO) | 3Y 0, EDTCDE(Z) | yes (V4-V7) | BR-08, BR-09 |
| Generate Year/Month | YYMM (returned as &YYMM) | 6Y 0, EDTCDE(Z), "(yyyymm)" | yes (V8-V12) | BR-10, BR-11, BR-12 |
| (display only) descriptions | WFRDSC / WTODSC | 40A output | n/a | BR-08 |
| (display only) date/clock | SCDATE / TIME | 8Y 0 EDTWRD, TIME keyword | n/a | BR-16 |

There is no run-at date, no run-at time, no report selection and no print
option on this panel.

### 3.3 Processing (accept path)

When every validation passes and **F7** is pressed, the program sets
`CMDKEY = 'KG'` and returns with the user-entered `WFIDFR`, `WFIDTO` and `YYMM`
(lines 265-270). The controller converts them to character, adds `&ACTYMC`
(a copy of `&YYMM`), and submits `CALL PGM(SFC751) PARM(&FIDFRC &FIDTOC &ACTYMC
&YYMMC)` as job **SFC751** (lines 60-69), then displays the MSGJOBQ
confirmation (line 71). No override, no work member and no scheduling is
involved.

### 3.4 Outputs

- One submitted batch job, SFC751, carrying four character parameters.
- On-screen: the error line, the licensee descriptions, and the job-submitted
  confirmation.
- **No database writes, no spooled output, no work file, no member** from this
  module. What SFC751 writes is "Unable to determine from source code."

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S672 (menu number not confirmed from source) | entry |
| Controller | SFC752CL | auth gate + submission only |
| Authorization service | SGM580 (MENUPRF/SCHUSR/SCHUAL/SCHPAL) | family standard, PRGNM 'SFC752' |
| Presentation | SFC752FM.SCRN1 | single form, KEEP, PRINT |
| Application logic | SFC752.RPG | defaulting, validation, duplicate scans, accept/cancel key |
| Data access | SFCMST, SFRUAL, SFLPRD, SFRDTL, SGMTRD, MENUCTL | all input-only |
| Services | DAT508, DAT507, SGM525, DAT506, DATGET (unused), MENU16, MSGJOBQ | family utilities |
| Batch consumer | SFC751 (job SFC751) | **NOT STAGED** |

## 5. Process Flow

```mermaid
flowchart TD
  A[Menu S672 calls SFC752CL] --> B[RTVUSRPRF and SGM580 group SCH MINLVL 1 PRGNM SFC752]
  B --> C{Cancel code OK}
  C -->|no| D[End -- no panel, no job]
  C -->|yes| E[SFC752 start-up: MENUCTL, DAT508 date, DAT507 current YYYYMM and day]
  E --> F{SGMTRD record exists for current month}
  F -->|no| G[ERR 10 processing day not set up, day counts as 0]
  F -->|yes| H[PDAY = SGMPRD payroll processing day]
  G --> I[Default month = CURYM, or CURYM plus 1 when day reached PDAY]
  H --> I
  I --> J[SFRUAL defaults From and To, SFCMST fills descriptions]
  J --> K[EXFMT SCRN1]
  K --> L{Key pressed}
  L -->|F1 Cmd 01 Return| M[CMDKEY KA]
  M --> N[Controller ends, nothing submitted]
  L -->|Enter| O{From, To, range, month, SFLPRD and SFRDTL checks}
  O -->|fail: message plus field error indicator| K
  O -->|pass| K
  L -->|F7 Cmd 07 Accept and all checks pass| P[CMDKEY KG]
  P --> Q[MENU16 option 8228 result discarded]
  Q --> R[SBMJOB SFC751 with id from, id to, actym, yymm]
  R --> S[MSGJOBQ confirms job SFC751]
```

Figure 1 -- process flow (not rendered in this markdown-only build).

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | SGM580 returns CANCOD <> 'OK' | controller ends; panel never called | CLP 41 |
| D2 | Returned key = 'KA' | controller ends; nothing submitted | CLP 49 |
| D3 | *INKA (F1) pressed | CMDKEY = 'KA', GOTO END | RPG 125-128 |
| D4 | No SGMTRD record for the current YYYYMM | ERR,10, ind 21 (month field highlighted, cursor placed there); PDAY stays 0 | RPG 81-87 |
| D5 | DAY >= PDAY | default YYMM = CURYM + 1 (+ 88 when the month part > 12) | RPG 91-97 |
| D6 | INNUMB <> 0 | From/To defaulted from SFRUAL (first/last id), descriptions from SFCMST | RPG 103-118 |
| D7 | WFIDFR = 0 | ERR,11, ind 22 | RPG 131-134 |
| D8 | KUAL1 not found in SFRUAL | ERR,14, ind 22 | RPG 136-141 |
| D9 | WFIDFR not found in SFCMST | description cleared, ERR,13, ind 22 | RPG 142-149 |
| D10 | WFIDTO = 0 | ERR,12, ind 23 | RPG 153-156 |
| D11 | KUAL2 not found in SFRUAL | ERR,14, ind 23 | RPG 158-163 |
| D12 | WFIDTO not found in SFCMST | description cleared, ERR,13, ind 23 | RPG 165-172 |
| D13 | WFIDTO < WFIDFR | ERR,15, inds 22 and 23 | RPG 176-180 |
| D14 | YYMM = 0 | ERR,1, ind 21 | RPG 182-185 |
| D15 | SGM525 flags the built first-of-month date | ERR,6, ind 21 | RPG 202-209 |
| D16 | DAT506 flags the year | DAT506's own text in ERROR, ind 21 | RPG 212-219 |
| D17 | YYMM > CURYM | ERR,7, ind 21 | RPG 222-226 |
| D18 | SFLPRD row for YYMM with SFLLID in [From, To] | ERR,8, ind 21 | RPG 230-247 |
| D19 | SFRDTL row for YYMM with SFRLID in range (and SFRAYM = YYMM) | ERR,9, ind 21 | RPG 250-263 |
| D20 | F7 not pressed (NKG) | GOTO START -- redisplay | RPG 265 |
| D21 | F7 pressed | CMDKEY = 'KG', END, LR on | RPG 267-270 |

Indicator map: **11** = "already-processed record found" (SFLPRD scan);
**21** = error attribute for Generate Year/Month (DSPATR(RI)+DSPATR(PC));
**22** = error attribute for Id From; **23** = error attribute for Id To;
**87** = SGMTRD chain result; **96** = SFRDTL read result; **98** = SFRUAL /
SFCMST chain and SFLPRD read result (reused for four different reads); **99** =
MENUCTL chain (never tested); **KA** (i.e. `*INKA`) = F1 (Cmd 01); **KG**
(`*INGK`) = F7 (Cmd 07). There is no Bypass/ERP keyword in the display file, so
21/22/23 highlight the field and place the cursor on it rather than skipping it.
`MOVEA '0000000' *IN,21` (line 122) clears indicators 21-27 after every panel
read; indicators 87/96/98/99 are used only outside the loop.

## 7. State Transitions

The module keeps no persistent state at all -- nothing is written before or
after the panel. The lifecycle of one invocation is: AUTHORISED (or refused at
SGM580) -> PANEL (defaulted, then re-prompted on any failed check) -> CANCELLED
(key 'KA', nothing submitted) or ACCEPTED (key 'KG', job SFC751 submitted,
message shown, controller ends). Intra-session state is limited to the panel
fields, the ERROR line and the indicators, all reset on every pass. The
downstream lifecycle of the generated monthly data (the SFLPRD/SFRDTL rows the
duplicate checks look for) is owned by SFC751 and the later family modules --
"Unable to determine from source code."

## 8. Business Rules

# Generate Licensee Monthly Data
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S672 | Primary Program: SFC752 | Controller: SFC752CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Generate
Licensee Monthly Data** module (menu S672). The module is a request panel: the
authorised user names a range of licensee/satellite identifiers and one
year/month, the system checks that the month has not already been produced for
any licensee in that range, and on acceptance (F7) the controller submits the
batch generation job **SFC751**.

The generation itself lives entirely in SFC751, whose source is **not staged**.
Every physical file this module touches is input-only, so what SFC752 governs is
the selection, the entitlement check, the duplicate ("already processed")
checks and the job-submission contract -- not the data.

Content is derived strictly from the staged source:

- `SFC752CL.CLP` (controller, 73 lines)
- `SFC752.RPG` (selection panel, 289 lines; 60 column-7 comment lines, 0
  column-7 change markers)
- `SFC752FM.DSPF` (display file, 69 lines, 1 record format: SCRN1)
- Staged shared members consulted for call contracts only: `SGM580.RPG`
  (authorisation), `DAT506.RPG`, `DAT507.RPG`, `DAT508.RPG`, `SGM525.RPG`
  (date services), `MENUCTL.PF`, `SGMTRD.PF` (file layouts)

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

Licensee and satellite (franchised) music schools have their monthly teacher
payroll and royalty figures derived centrally from Yamaha's own transaction
data. That derivation is a monthly batch process, and this module is the
operator's front door to it:

- **Who**: a head-office (franchisor) user with an entry in the licensee access
  list -- the same user later runs "Licensee Monthly Data Entry" (S673),
  "Process Licensee Monthly Data" (S674) and the licensee report family.
- **What is asked for**: a **Licensee/Satellite Id From** and **Id To** (1-999,
  zero-suppressed on screen) plus a **Generate Year/Month** (yyyymm).
- **What happens**: the request is validated, checked against the "already
  produced" registers, and then a batch job named **SFC751** is submitted with
  the range and the month. The panel itself writes nothing.
- **What the user sees back**: the standard "job submitted" confirmation
  message naming job SFC751. The produced figures appear later, through the
  entry/process/report modules of the same family.

The panel is a single 24x80 green screen (SCRN1). It shows the application date
and clock, the licensee/satellite descriptions next to the two id fields, and a
red error line. Only two keys exist: **F1 = Return** (cancel) and **F7 =
Accept**; the on-screen legend is the legacy "Cmd 01= Return" / "Cmd 07=
Accept".

The year/month shown when the panel first opens is **not** simply the current
month: it is driven by the **Teacher Payroll/Royalty Processing Day** of the
current month (file SGMTRD) -- before that day the current month is offered, on
or after it the **next** month is offered. That default then collides with the
panel's own "no future month" rule (V11), so from the processing day onwards
the value the system offers is a value the system refuses. See BR-10, BR-12 and
section 11.

## 2. How to Access This Module

The module is reached from the licensee/satellite (franchisor) menu as option
**S672** (exact menu number and menu file: Unable to determine from source
code.). The menu calls the controller `SFC752CL`.

**Authorization call: SGM580 (the family standard).** `SFC752CL` retrieves the
signed-on user profile (`RTVUSRPRF`) and calls

```
CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
```

with `&PRGNM = 'SFC752'` (SFC752CL.CLP line 13) -- the same program id as the
panel itself, so **no cross-naming quirk** exists here (compare SGM664CL, which
passes PRGNM='SWS556'). Other parameters: user group **'SCH'** (school/franchisor
user), minimum access level **1**, and the returned internal user number
`&INNBR`, which is the key the panel uses for the licensee access list. If the
returned cancel code is not 'OK' the controller ends immediately and nothing is
submitted (SFC752CL.CLP lines 38-41); the diagnostic the user sees comes from
SGM580's own screen, not from this module.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a franchisor operations user, I want to start the monthly data
  generation for a block of licensees/satellites for one year/month.
- **US-02** As a franchisor operations user, I want the id range to default to
  exactly the licensees I am responsible for, with their names shown.
- **US-03** As a franchisor operations user, I want the right month to be
  offered automatically based on where we are in the payroll/royalty cycle.
- **US-04** As a finance controller, I want the system to refuse a month that
  has already been generated, so figures are never double-produced.
- **US-05** As an internal auditor, I want the request limited to the licensee
  ids my user is entitled to.
- **US-06** As an operator, I want to leave the panel without starting anything
  if I got it wrong.

## 4. Business Rules

### BR-01 -- Entry is gated by the shared school-user authorisation program

`SFC752CL` calls `SGM580` with user group 'SCH', `MINLVL = 1` and
`PRGNM = 'SFC752'` (SFC752CL.CLP lines 7, 13, 38-40). Inside SGM580 the profile
must exist in the user master (MENUPRF), in the school-user file (SCHUSR), must
have a default access level (SCHUAL) and must meet either the program's access
level (SCHPAL record for 'SFC752') or the minimum level. Any failure returns a
cancel code other than 'OK' and the controller exits at once -- no panel, no
job (line 41).

### BR-02 -- The user number, not the profile, drives the licensee scope

SGM580 returns the internal 5-digit user number in `&INNBR`; that number is the
first parameter handed to the panel (`CALL PGM(SFC752) PARM(&INNBR &KEY1 &FIDFR
&FIDTO &YYMM)`, line 46-47) and becomes `INNUMB` in the RPG. `INNUMB` is the
key into the licensee access list SFRUAL -- it is what ties a screen range to a
person.

### BR-03 -- The panel returns one of exactly two command keys

The RPG returns `CMDKEY` = 'KA' when F1 is pressed (lines 125-128) or 'KG' after
a clean F7 (line 267). The controller only tests for 'KA' and exits on it
(line 49); every other return value (in practice only 'KG') falls through to
the submit block.

### BR-04 -- The real work is an out-of-job batch run

`SBMJOB CMD(CALL PGM(SFC751) PARM(&FIDFRC &FIDTOC &ACTYMC &YYMMC)) JOB(SFC751)`
(SFC752CL.CLP lines 68-69), followed by `CALL PGM(MSGJOBQ) PARM('SFC751')`
(line 71) for the on-screen confirmation. Nothing is scheduled: there is no
SCDDATE/SCDTIME anywhere in this controller, so the job is released as soon as
F7 is accepted. Every file read by the panel is input-only (`IF` file specs,
SFC752.RPG lines 13-19) -- this module creates no data of its own.

### BR-05 -- The job-queue lookup is performed and then ignored

The controller reads control option **8228** through `MENU16` and stores the
returned value in `&JOBQ` (lines 53-58), but the `SBMJOB` command carries no
`JOBQ()` keyword (lines 68-69). The job therefore goes to the submitting job's
own job queue and the 8228 lookup is dead code (see section 11; compare the
report-controller family, e.g. SPM122CL, which does pass `JOBQ(&RUNQ)`).

### BR-06 -- The submitted job carries four character parameters

`&FIDFRC` (id from), `&FIDTOC` (id to), `&ACTYMC` ("actual" year/month) and
`&YYMMC` (generate year/month). `&ACTYMC` is loaded from `&YYMM`, the same value
as `&YYMMC` (lines 61-62): the licensee panel has no separate "actual month"
input, so the third parameter is always a duplicate of the fourth. What SFC751
does with the four parameters is "Unable to determine from source code."
(SFC751 is not staged.)

### BR-07 -- The id range defaults to the user's own access list

At panel start the range is zeroed, then -- if the user number is not 0 -- the
program reads every SFRUAL record for that user (`INNUMB SETLL SFRUAL` /
`READE SFRUAL`, lines 103-112). The **first** row read sets "From"; **every**
row overwrites "To", so after the loop From = the lowest id and To = the
highest id of the user's entitlement. Both descriptions are then fetched from
the licensee master SFCMST (lines 114-117). A user with no SFRUAL rows gets a
blank (zero) range and must type both ids -- which BR-09 will then reject.

### BR-08 -- An id that is unknown to the licensee master is rejected

For each endpoint the program chains SFCMST; a miss clears the description and
shows ERR,13 "Licensee/Satellite Id not valid Id." with the field rolled up
(lines 142-149 for From, 165-172 for To).

### BR-09 -- Each endpoint must be in the user's access list

The keyed list KUAL1 (user number + From) and KUAL2 (user number + To) are
chained against SFRUAL (lines 136, 158); a miss shows ERR,14 "You are not
authorised to access this Id.Pls check." Blank endpoints give ERR,11 / ERR,12
first (lines 131-134, 153-156). Only the two endpoints are checked -- the ids
lying between them are not (see BR-11 and section 11).

### BR-10 -- The month default follows the payroll/royalty processing day

The current date is fetched with century (DAT508 -> SCDATE) and split into the
current `YYYYMM` (`CURYM`) and day-of-month (`DAY`) (lines 67-79). The program
chains SGMTRD for the current `YYYYMM` and takes `SGMPRD`, the **payroll
processing day** (lines 81-82). The default month is then:

- `YYMM = CURYM` (line 89), and
- `YYMM = CURYM` (line 89), and
- if `DAY >= PDAY`: `YYMM = CURYM + 1` (line 92), after which the December case
  is repaired: `MOVE YYMM MTH 2 0` (line 93) keeps only the two low-order
  digits -- `MTH` is the month part -- and when that exceeds 12 (i.e. the
  addition rolled 202612 up to 202613) `+ 88` turns `202613` into `202701`,
  January of the next year (lines 94-96).

The royalty processing day (`SGMRYD`, which the same SGMTRD record holds) is
never read -- only the payroll day drives the default (see section 11).

### BR-11 -- A missing processing-day setup is a warning, not a block

If SGMTRD has no record for the current month, the operator is shown ERR,10
"TeacherPayroll/Royalty Processing Day not being set up !" and the month field
is highlighted with the cursor placed on it (indicator 21) on the next display
(lines 83-87). The run is not blocked: the test is done once, before the panel
loop, and the (still zero) processing day makes `DAY >= PDAY` permanently true,
so the default month always becomes next month -- which V11 then refuses (see
BR-10, BR-12 and section 11 item 2).

### BR-12 -- The year/month must be real and never in the future

The entered `YYMM` is required (ERR,1), is turned into the first day of that
month, converted with `DAT507` and calendar-checked with `SGM525` (else ERR,6
"Year/Month must be in YYYYMM format."), year-range-checked with `DAT506`
(whose own "Year MUST be within yyyy and yyyy." text is written straight into
the error line) and finally compared with the current month: `YYMM > CURYM`
gives ERR,7 "Year/Month must not be for FUTURE month !" (lines 182-226).

### BR-13 -- A month already generated for ANY licensee in the range is refused

Two read-back checks run after the field validations:

1. `SFLPRD` (the licensee year/month register) is scanned from `YYMM`
   (`SETLL`/`READE`); any row whose licensee id `SFLLID` falls inside
   [From, To] sets the "found" flag, and the panel shows ERR,8 "Licensee Yr/Mth
   data had already processed, please check !" (lines 230-247).
2. `SFRDTL` (the generated monthly detail file) is scanned the same way; a row
   with `SFRLID` inside the range (and `SFRAYM = YYMM`) gives ERR,9 "Records for
   the Year/Month had been created, pls check !" (lines 249-263).

Both are all-or-nothing: one hit anywhere in the range rejects the whole
request; there is no "skip the ones already done" option (see section 11).

### BR-14 -- Only F7 releases the job

After every check passes, `NKG GOTO START` (line 265) sends the user back to the
panel unless F7 (Cmd 07) was pressed. Pressing Enter on a fully valid panel
therefore re-displays the same screen and starts nothing; F7 sets the return
key 'KG' (line 267).

### BR-15 -- F1 cancels with nothing to undo

F1 (Cmd 01) sets the key 'KA' and returns (lines 125-128); the controller
exits at line 49 without submitting. Because the panel writes nothing, cancel
leaves no residue -- unlike the WRKDLC-based report controllers of the same
family, there is no work member to clean up here.

### BR-16 -- Screen identity and clock come from shared sources

The header/footer captions are `MENUCTL` record 1 (chained at line 55; CTLCTR
at row 1, CTLSCR at row 21 of SCRN1). The date shown is the application date
with century, returned by `DAT508` into SCDATE (line 67-68); the clock is
printed by the display file's own TIME keyword (SFC752FM.DSPF line 34). The
program's own copies of the system date/time (`QDATE` from DATGET, `XDATE`,
`XCENT`, `TTIME`) are computed and never used.

### BR-17 -- Errors are shown on one line and the cursor is placed on the field

A failing check moves one 60-character ERR E-list text into the red ERROR line
(row 20, col 11) and sets that field's error indicator -- 21 for Generate
Year/Month, 22 for Id From, 23 for Id To (both 22 and 23 for the range rule).
On the display file those indicators only turn on reverse image plus
cursor-position-cancel for the field (DSPATR(RI) + DSPATR(PC), SFC752FM.DSPF
lines 48-49, 52-53, 64-65) -- there is no Bypass/ERP keyword, so the field is
highlighted, not skipped -- then `GOTO START` re-displays (e.g. lines 132-134).
Indicators 21-27 are reset on every pass (`MOVEA '0000000' *IN,21`, line 122).

### BR-18 -- The user's only positive feedback is the job-submitted message

`CALL PGM(MSGJOBQ) PARM('SFC751')` (line 71) displays the standard confirmation
naming the submitted job. MSGJOBQ's source is not staged (it is a shared CTLSRC
utility), so the exact wording is "Unable to determine from source code."; the
panel shows nothing else after acceptance because it has already ended.

### BR-19 -- Only F1 and F7 exist as keys

The display file enables `CF07` and `CF01` only (SFC752FM.DSPF lines 15-16) and
the program tests only *INKA and *INGK. Any other function key is not captured.
The screen legend "Cmd 01= Return" and "Cmd 07= Accept" therefore means F1 and
F7.

## 5. Process Flow

1. Menu option S672 calls `SFC752CL`; `RTVUSRPRF` + `SGM580` (PRGNM 'SFC752',
   MINLVL 1) authorise the user and return the internal user number.
2. `SFC752` reads MENUCTL (captions), DAT508 (date with century), DAT507
   (current YYYYMM and day), SGMTRD (payroll processing day) and computes the
   default year/month.
3. The licensee access list SFRUAL seeds Id From / Id To; SFCMST fills both
   descriptions. Panel SCRN1 is displayed.
4. Each pass validates: Id From (required, entitled, valid), Id To (required,
   entitled, valid), To >= From, year/month (required, real, in range, not
   future), then the two "already produced" scans (SFLPRD, SFRDTL).
5. F1 returns 'KA' -> the controller ends, nothing submitted. Any key other
   than F7 returns to the panel.
6. F7 returns 'KG' -> the controller resolves option 8228 (unused), converts
   the values to character and submits `SFC751` (JOB SFC751), then confirms via
   `MSGJOBQ`.

```mermaid
flowchart TD
  A[Menu S672] --> B[Controller SFC752CL]
  B --> C[SGM580 authorise PRGNM SFC752 group SCH MINLVL 1]
  C --> D{Cancel code OK}
  D -->|no| E[End no panel no job]
  D -->|yes| F[Panel SFC752 MENUCTL date processing day month default]
  F --> G[SFRUAL seeds Id From and Id To SFCMST fills descriptions]
  G --> H[Display SCRN1]
  H --> I{Key}
  I -->|F1 return| J[Return key KA]
  J --> K[Controller ends nothing submitted]
  I -->|Enter| L{Ids range month and duplicate checks pass}
  L -->|no error line plus bypass| H
  L -->|yes| H
  I -->|F7 accept and all checks pass| M[Return key KG]
  M --> N[MENU16 option 8228 result not used]
  N --> O[SBMJOB SFC751 id from id to actym yymm]
  O --> P[MSGJOBQ confirm job SFC751]
```

## 6. Validation Rules

| # | Field / condition | Rule (source) | Message / indicator |
|---|---|---|---|
| V0 | start-up | SGMTRD record must exist for the current YYYYMM | ERR,10 / 21 (once, before the loop) |
| V1 | Id From | must not be 0 | ERR,11 / 22 |
| V2 | Id From | (user no + Id From) must exist in SFRUAL | ERR,14 / 22 |
| V3 | Id From | must exist in SFCMST (else description cleared) | ERR,13 / 22 |
| V4 | Id To | must not be 0 | ERR,12 / 23 |
| V5 | Id To | (user no + Id To) must exist in SFRUAL | ERR,14 / 23 |
| V6 | Id To | must exist in SFCMST | ERR,13 / 23 |
| V7 | range | Id To must be >= Id From | ERR,15 / 22 and 23 |
| V8 | Year/Month | must not be zero | ERR,1 / 21 |
| V9 | Year/Month | YYMM + day 01 must be a real date (DAT507 + SGM525) | ERR,6 / 21 |
| V10 | Year/Month | year inside the OPTIONS-defined range (DAT506) | DAT506 text in ERROR / 21 |
| V11 | Year/Month | must not be later than the current month | ERR,7 / 21 |
| V12 | duplicate | no SFLPRD row for YYMM with SFLLID inside the range | ERR,8 / 21 |
| V13 | duplicate | no SFRDTL row for YYMM with SFRLID inside the range | ERR,9 / 21 |
| V14 | release | only F7 (Cmd 07) leaves the panel on the accept path | n/a |

## 7. Data Entities

| Entity | File | Access here | Role |
|---|---|---|---|
| Licensee/satellite master | SFCMST | read, keyed CHAIN by id | proves the id exists; supplies the 40-char description (SFFRDS) |
| User licensee access list | SFRUAL | read, SETLL/READE and keyed CHAIN | which licensee ids this user number may use |
| Licensee year/month register | SFLPRD | read, SETLL/READE on the year/month | a row for an id + month means "already processed" |
| Generated monthly detail | SFRDTL | read, SETLL/READE on the year/month | generated detail rows for an id + month |
| Payroll/royalty processing dates | SGMTRD | read, CHAIN by YYYYMM | SGMPRD = payroll processing day of month |
| Menu control | MENUCTL | read, CHAIN record 1 | caption lines CTLCTR / CTLSCR |
| System option | OPTIONS (via MENU16) | read via MENU16, option 8228 | intended job queue -- value never applied |
| Screen file | SFC752FM | EXFMT | SCRN1 (display file, not a business entity) |

This module **writes nothing**. Who creates the SFLPRD / SFRDTL rows it checks:
"Unable to determine from source code." (SFC751 is not staged.)

## 8. External Interfaces

| Interface | Mechanism | Purpose |
|---|---|---|
| SFC751 (job SFC751) | SBMJOB from SFC752CL | the monthly-data generation job -- **not staged** |
| SGM580 | CALL (from CLP) | authorisation; returns user number, access level, cancel code |
| MENU16 | CALL (from CLP) | control option 8228 (job queue) -- result unused |
| MSGJOBQ | CALL (from CLP) | "job submitted" confirmation naming SFC751 |
| DAT508 | CALL (RPG) | application date with century (DDMMYYYY) into SCDATE |
| DAT507 | CALL (RPG) | date format conversion DMY <-> YMD |
| SGM525 | CALL (RPG) | day/month/year validity flag for the built date |
| DAT506 | CALL (RPG) | year-range check; supplies its own 34-char message |
| DATGET | CALL (RPG) | system date service -- result discarded (staged copy is a stub) |

## 9. Security and Authorization

- **Entry gate**: SGM580 (group 'SCH', MINLVL 1, PRGNM 'SFC752'). Access level
  is judged against the SCHPAL record for 'SFC752' if one exists, otherwise
  against MINLVL 1; the user must also exist in MENUPRF / SCHUSR and have a
  default access level in SCHUAL. Failing any of this, the run ends before the
  panel is shown.
- **Data gate**: SFRUAL maps the internal user number to licensee/satellite ids.
  It is used both to default the range (BR-07) and to authorise each endpoint
  (BR-09). The internal user number -- not the AS/400 profile -- is the
  join key.
- **Endpoint-only gap**: ids strictly between From and To are never
  authority-checked. A user entitled to ids 100 and 300 only can submit
  100-300, which covers every id in between. Whether SFC751 re-checks each id
  is "Unable to determine from source code." (see section 11).
- **Object authority**: as always, QSYS object authority on SFC752CL, SFC752,
  SFC752FM and the physical files is the underlying enforcement layer.
- **Direct CALL risk**: calling SFC752 without the controller leaves `INNUMB`
  zero, so the access-list defaults and every endpoint check fail with ERR,14
  -- the panel is only usable through SFC752CL.

## 10. Error Messages

E-list ERR: 20 fields x 60 characters; the source table (SFC752.RPG lines
274-289) supplies 15 entries; entries 16-20 are unused. Each entry is stored
left-padded in its 60-character field, which is what centres the text on the
error line; the two-digit numbers in the source margin are the entry labels.

| Ref | Text (trimmed from source) | Where used |
|---|---|---|
| ERR,1 | Licensee Data Yr/Mth cannot be blank ! | YYMM = 0 |
| ERR,2 | Invalid Run at Date entered. | **never referenced (dead)** |
| ERR,3 | Run at Date cannot be before Current Date. | **never referenced (dead)** |
| ERR,4 | Run at Time can only be 0 if the Run at Date is blank. | **never referenced (dead)** |
| ERR,5 | Invalid Run at Time entered. | **never referenced (dead)** |
| ERR,6 | Year/Month must be in YYYYMM format. | SGM525 rejects the built date |
| ERR,7 | Year/Month must not be for FUTURE month ! | YYMM > current month |
| ERR,8 | Licensee Yr/Mth data had already processed, please check ! | SFLPRD scan hit |
| ERR,9 | Records for the Year/Month had been created, pls check ! | SFRDTL scan hit |
| ERR,10 | TeacherPayroll/Royalty Processing Day not being set up ! | SGMTRD has no record for the current month |
| ERR,11 | Licensee/Satellite Id From must be entered. | From = 0 |
| ERR,12 | Licensee/Satellite Id To must be entered. | To = 0 |
| ERR,13 | Licensee/Satellite Id not valid Id. | SFCMST chain miss |
| ERR,14 | You are not authorised to access this Id.Pls check. | SFRUAL chain miss |
| ERR,15 | Licensee/Satellite Id To must >= Licensee/Satellite Id To. | To < From (text typo: the second "To" should read "From") |

`DAT506` may additionally overwrite the error line with its own text ("Year
MUST be within yyyy and yyyy.").

## 11. Known Gaps and Business Risks

1. **SFC751 not staged** -- what the generation job actually builds (which
   files, which figures, whether it re-checks entitlement per id, whether it
   writes the SFLPRD/SFRDTL rows this panel tests) is entirely
   "Unable to determine from source code."
2. **The offered default month is refused by the module's own rule** (BR-10 vs
   BR-12): on or after the payroll processing day the panel fills the field with
   the next month, and V11 rejects any month later than the current one
   ("Year/Month must not be for FUTURE month !"). From the cut-off onwards the
   operator must therefore overtype the default on every run -- or the intent
   was to generate the *previous* month after the cut-off and the `+ 1` is
   mis-signed. Either way the defaulting and the validation contradict each
   other, and when the processing day is missing altogether (BR-11) this
   happens every day of the month.
3. **Job-queue option 8228 is resolved and discarded** (BR-05): licensee batch
   work lands on whatever queue the interactive job is on. A rebuild that
   honours 8228 changes where this workload runs.
4. **Entitlement is endpoint-only** (section 9): a wide range spanning ids the
   user is not entitled to is accepted, because only From and To are checked
   against SFRUAL.
5. **Dead schedule messages ERR,2-5**: this panel has no Run at Date / Run at
   Time fields and cannot schedule, yet the four scheduling texts are still in
   the message table -- copy residue from a scheduling panel (the satellite
   twin SFC781 carries the same four plus a 16th message).
6. **Message 15 text is wrong** ("... Id To must >= ... Id To"), so the
   operator is told to satisfy a tautology when they get the range backwards.
7. **No scheduling at all** -- if the business needs "generate after the
   processing day automatically", it must be done outside this module; the CLP
   has no SCDDATE/SCDTIME.
8. **All-or-nothing duplicate checks** (BR-13): a single already-generated
   licensee inside the range blocks the whole range, with no option to skip it
   or to retry only the missing ids -- operationally this forces the range to
   be split by hand.
9. **Silent start-up reads**: the MENUCTL chain's return indicator is never
   tested (line 55), and the SFCMST chains used for the default descriptions
   (lines 114-117) fail silently -- missing captions or blank descriptions are
   possible with no message.
10. **SGMTRD royalty day ignored**: only SGMPRD (payroll day) is read, although
    the file also carries SGMRYD (royalty day) and the process feeds royalty
    reporting. Whether that is intended is "Unable to determine from source
    code."

## 12. Considerations for Modernisation

- Replace the SGM580/SFRUAL pair with a single entitlement service that returns
  the caller's licensee id list; then derive the range from that list on every
  request and stop trusting typed endpoints (fixes gap 4 by construction).
- Make the default month a policy decision: either "previous month after the
  processing cut-off, current month before it" or a plain date picker with a
  maximum of the current month -- do not ship a default the validator rejects.
- Honour the OPTIONS 8228 job queue (or its modern equivalent: a named work
  queue / scheduler target) instead of dropping it.
- Replace the two SETLL/READE existence scans with one idempotency service that
  returns the already-processed ids inside the range, so the operator can
  "process only the rest" instead of being blocked.
- Fold the two duplicate checks and the year/month checks into one rule set --
  SFLPRD and SFRDTL are checked with near-identical code paths, one of which
  carries a redundant key test.
- Delete ERR,2-5 or add the scheduling feature they belong to; fix the ERR,15
  wording.
- The panel writes nothing, so it is a safe first candidate for a thin API
  (validate + submit) in front of the existing SFC751 batch program.

## 13. Modification History

| Date | Change |
|---|---|
| 17 Oct 2011 | Program written (TeeCH) -- header of SFC752.RPG: "Screen to call program for GENERATING licensee data." |
| 02 Mar 2015 (020315, TAYLH) | Franchise/licensee id From and To parameters and ActYM added; user access to licensee ids by user number introduced (SFCMST and SFRUAL file specs, KUAL1/KUAL2, range defaults and the endpoint checks -- change marks "02035" and the pipe marks in the sequence area). Same change recorded in SFC752CL.CLP lines 2-3. |
| 20 May 2016 (200516, TAYLH) | "Add fields in SFLPRD" recorded in the SFC752.RPG header; no additional SFLPRD field is referenced by the current code. |
| 15 Apr 2015 | Last SEU timestamp on SFC752FM (DSPSIZ/PRINT/ROLLUP era header). |
| 2026-12-20 | This Business View document generated from the staged sources (SFC752CL.CLP 73 lines, SFC752.RPG 289 lines, SFC752FM.DSPF 69 lines) plus staged shared utilities for call contracts. |

## 9. User Stories

# Generate Licensee Monthly Data

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Generate
Licensee Monthly Data module (SFC752CL / SFC752) from the point of view of the
people who use it. Stories are written in plain business language and grouped
by theme so that business stakeholders, product owners and testers can review
them without understanding the underlying AS/400 system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria state what must be true
for the story to be considered complete. Where a criterion describes behaviour
that is a defect or an acknowledged gap, it is labelled as such.

---

## Metadata

| Field | Value |
|---|---|
| Module | Generate Licensee Monthly Data (S672) |
| Primary Program | SFC752 (selection panel) |
| Controller | SFC752CL |
| Batch job started | SFC751 (job name SFC751) -- source not staged |
| Menu | Licensee/satellite (franchisor) menu option S672 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Licensee/satellite monthly payroll and royalty data |
| Primary Users | Franchisor (head office) operations users; licensee/satellite administrators |
| Authorization | SGM580 (group 'SCH', min level 1, PRGNM 'SFC752') + SFRUAL licensee access list |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC752CL.CLP, SFC752.RPG, SFC752FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Starting the monthly generation | US-01, US-02 | Kick off the job for the right block of licensees |
| E2 -- Scope and entitlement | US-03, US-04 | Only my licensees, and the boundary of that rule |
| E3 -- Right month, once only | US-05, US-06 | Month default and double-run protection |
| E4 -- Control and feedback | US-07 | Accept deliberately, cancel cleanly, know it started |

---

## Epic E1 -- Starting the monthly generation

### US-01 -- Start the monthly data generation for a block of licensees

**As a** franchisor operations user,
**I want to** enter a "Licensee/Satellite Id From", a "Licensee/Satellite Id To"
and a "Generate Year/Month" (yyyymm) and press F7,
**so that** the monthly licensee payroll and royalty data for that block of
licensees is produced by the batch job without me touching data directly.

**Acceptance criteria**

1. With a valid, authorised, not-yet-processed selection, F7 releases one batch
   job named SFC751 carrying: id from, id to, an "actual" year/month and the
   generate year/month.
2. The panel itself produces no data and writes no records; the generation is
   done by the batch job (what that job builds is "Unable to determine from
   source code." -- SFC751 is not staged).
3. The job starts immediately: this panel offers no "run later" facility
   (no schedule fields exist on the screen).
4. The two ids are 1-999 whole numbers; the month is a 6-digit yyyymm.

### US-02 -- See clearly what I am about to run for

**As a** franchisor operations user,
**I want to** see the licensee name next to each id I type, plus the application
date and the system clock on the screen,
**so that** I can confirm the scope before a batch job is released.

**Acceptance criteria**

1. When a valid id is entered, its 40-character description from the licensee
   master appears beside the field; an id that is not on the master shows
   "Licensee/Satellite Id not valid Id." and the description stays blank.
2. The date shown is the application date including the century, in DD/MM/YYYY
   form, and is display-only; the time is the clock.
3. The header and the control line come from the shared menu-control table, so
   the screen identifies the system it belongs to.
4. Any rejected entry is explained on one red error line and the cursor is
   placed back on the field at fault.

---

## Epic E2 -- Scope and entitlement

### US-03 -- Have the range default to exactly the licensees I am responsible for

**As a** franchisor operations user,
**I want to** open the panel and find the id range already filled in with the
lowest and highest licensee ids my user is registered for,
**so that** the normal case -- "run my whole book of licensees" -- needs no
typing and cannot accidentally reach outside my area.

**Acceptance criteria**

1. The range is taken from the licensee access list maintained against my user
   number: From = my lowest id, To = my highest id, both descriptions shown.
2. If my user number is 0 (not passed by the authorisation step) no range is
   offered and I must type both ids.
3. Whatever I leave in the fields is re-checked on acceptance: required,
   entitled, valid on the master.

### US-04 -- Be held inside my licensee entitlement

**As a** internal auditor,
**I want to** be sure that an operator cannot generate monthly data for
licensees they are not registered for,
**so that** franchisor financial data stays within the responsible team.

**Acceptance criteria**

1. Both typed ids must exist in the operator's access list -- otherwise "You
   are not authorised to access this Id.Pls check." is shown (BR-09).
2. Both ids must exist on the licensee master -- otherwise "Licensee/Satellite
   Id not valid Id." is shown.
3. Id To must not be lower than Id From -- otherwise the range message is shown
   and both fields are highlighted.
4. (Known gap, acknowledged) Only the two endpoints are entitlement-checked. A
   registered user for ids 100 and 300 may submit 100-300, which includes ids
   they are not registered for; whether the batch job re-checks each id is
   "Unable to determine from source code."
5. (Known gap, acknowledged) An operator with no access-list rows at all can
   reach the panel but can never pass validation -- the diagnostic they get is
   the "not authorised" message, not "you have no licensee access set up".

---

## Epic E3 -- Right month, once only

### US-05 -- Be offered the month that fits where we are in the cycle

**As a** franchisor operations user,
**I want to** have the Generate Year/Month field default according to the
teacher-payroll/royalty processing day of the current month,
**so that** before the cut-off I am generating the current month and from the
cut-off onwards I am generating the following month.

**Acceptance criteria**

1. The default is the current month (yyyyMM) while today's day number is before
   the payroll processing day held for the current month.
2. On or after that day the default rolls forward one month, and from December
   into January of the next year.
3. If no processing day has been set up for the current month, I am told
   "TeacherPayroll/Royalty Processing Day not being set up !" but I can still
   continue by entering a month myself.
4. I can always overtype the default with any valid past or current month.
5. (Known defect, acknowledged) From the processing day onwards the offered
   default is next month, and the panel then refuses any month later than the
   current month -- so the default it offers can never be accepted and has to
   be corrected by hand every time.

### US-06 -- Never produce the same month twice

**As a** finance controller,
**I want to** have the system refuse a request when monthly data has already
been generated for the month -- for any licensee inside the requested range,
**so that** payroll and royalty figures are never double-generated and
reprocessed by mistake.

**Acceptance criteria**

1. If the licensee year/month register already contains a licensee inside the
   range for that month, the request is refused with "Licensee Yr/Mth data had
   already processed, please check !".
2. If the generated monthly detail file already contains a licensee inside the
   range for that month, the request is refused with "Records for the
   Year/Month had been created, pls check !".
3. The month itself must be real (a genuine year/month combination), inside the
   system's permitted year range, and not later than the current month.
4. (Known limitation, acknowledged) The check is all-or-nothing: one processed
   licensee inside the range blocks the whole range, with no "process only the
   remaining ids" option -- the operator must split the range manually.

---

## Epic E4 -- Control and feedback

### US-07 -- Accept deliberately, cancel cleanly, and know it started

**As a** franchisor operations user,
**I want to** release the job only when I press F7 (Cmd 07 = Accept), leave with
F1 (Cmd 01 = Return) without starting anything, and see a confirmation naming
the job,
**so that** a stray Enter never launches a monthly run and I always know the
outcome of my action.

**Acceptance criteria**

1. Only two keys exist: F1 (Cmd 01) = Return, F7 (Cmd 07) = Accept. Enter
   re-validates the data but, when everything is valid, simply redisplays the
   screen and starts nothing.
2. F1 ends the run; nothing is submitted and nothing needs to be undone (the
   panel writes no records).
3. After a successful F7 the controller shows the standard "job submitted"
   confirmation naming job SFC751 (the exact wording comes from the shared
   MSGJOBQ utility; its source is not staged -- "Unable to determine from
   source code.").
4. If the authorisation step rejects me, the run ends before the panel is even
   shown; the message I see belongs to the shared authorisation program.
5. (Known gap, acknowledged) The controller reads the configured job-queue
   option (8228) but does not use it, so the job actually lands on the job
   queue of the interactive session rather than the configured batch queue.

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-03, BR-04, BR-06 | SFC752.RPG line 267; SFC752CL.CLP lines 46-47, 68-69 |
| US-02 | BR-08, BR-16, BR-17 | SFC752.RPG lines 114-117, 142-149, 55, 67-68, 122-123; SFC752FM.DSPF lines 20-41, 62, 67 |
| US-03 | BR-02, BR-07 | SFC752.RPG lines 99-118; SFC752CL.CLP lines 39-40, 46-47 |
| US-04 | BR-01, BR-09, BR-10(range) | SGM580 call SFC752CL.CLP lines 38-41; SFC752.RPG lines 131-180 |
| US-05 | BR-10, BR-11, BR-12 | SFC752.RPG lines 67-97, 81-87, 182-226 |
| US-06 | BR-12, BR-13 | SFC752.RPG lines 182-226, 230-247, 249-263 |
| US-07 | BR-04, BR-05, BR-14, BR-15, BR-18, BR-19 | SFC752.RPG lines 125-128, 265-267; SFC752CL.CLP lines 49, 53-58, 68-71; SFC752FM.DSPF lines 15-16, 39-40, 56 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC752CL_Generate_Licensee_Monthly_Data*

## 9A. Embedded ERD (Business View)

# Generate Licensee Monthly Data

## Entity Relationship Diagram (Business View)

> **Module:** Generate Licensee Monthly Data (SFC752CL / SFC752)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SFC752CL_Generate_Licensee_Monthly_Data)
> **Physical Files:** SFCMST, SFRUAL, SFLPRD, SFRDTL, SGMTRD, MENUCTL (all read-only here); OPTIONS is read by MENU16 on the controller's behalf; SFC752FM is a display file (not an entity)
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
| LICENSEE_OR_SATELLITE | SFCMST | Licensee/satellite id (3 digits) | Proves the typed id exists; supplies the 40-char description SFFRDS |
| USER_LICENSEE_ACCESS | SFRUAL | User number + licensee/satellite id | Which licensee ids the operator's user number may use; seeds and validates the range |
| MONTHLY_PERIOD_REGISTER | SFLPRD | Year/month (first key field, name unknown) + licensee id | A row for an id + month means that month is already processed |
| MONTHLY_DATA_DETAIL | SFRDTL | Year/month (SFRAYM) + licensee id (SFRLID) | The generated monthly detail rows; presence blocks a repeat run |
| PROCESSING_DAY_SETUP | SGMTRD | Processing Yr/Mth SGMYMN | Payroll processing day SGMPRD drives the default month (SGMRYD royalty day is not read) |
| OPERATOR_USER | MENUPRF / SCHUSR / SCHUAL / SCHPAL via SGM580 | User profile / internal user number | Authorization and the internal user number used as the access-list key |
| MENU_CONTROL | MENUCTL (record 1) | Control record 1 | Header and control-line captions on the panel |
| SYSTEM_OPTION | OPTIONS (read via MENU16, option 8228) | Option number | Intended target job queue -- value resolved but never applied |
| GENERATION_JOB_REQUEST | (no physical file -- the four parameters handed to SFC751) | n/a | Id from, id to, "actual" year/month, generate year/month |

This module **writes nothing**: all seven file specifications in SFC752.RPG
(lines 13-19) are input-only. The rows this panel looks for in
MONTHLY_PERIOD_REGISTER and MONTHLY_DATA_DETAIL are created elsewhere --
"Unable to determine from source code." (the batch job SFC751 is not staged).

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD** (mermaid source; no image rendered in this markdown-only build)

```mermaid
erDiagram
    OPERATOR_USER ||--o{ USER_LICENSEE_ACCESS : "access rows registered against the user number"
    LICENSEE_OR_SATELLITE ||--o{ USER_LICENSEE_ACCESS : "id appears in the access list"
    LICENSEE_OR_SATELLITE ||--o{ MONTHLY_PERIOD_REGISTER : "one register row per licensee per month"
    LICENSEE_OR_SATELLITE ||--o{ MONTHLY_DATA_DETAIL : "generated rows per licensee per month"
    MONTHLY_PERIOD_REGISTER ||--o{ MONTHLY_DATA_DETAIL : "same licensee and month means already produced"
    PROCESSING_DAY_SETUP ||--o| GENERATION_JOB_REQUEST : "payroll processing day drives the default month"
    USER_LICENSEE_ACCESS ||--o{ GENERATION_JOB_REQUEST : "endpoints seed and validate the requested range"
    SYSTEM_OPTION ||--o| GENERATION_JOB_REQUEST : "option 8228 names the intended job queue but is not applied"
    MENU_CONTROL ||--o| GENERATION_JOB_REQUEST : "caption lines shown on the request panel"

    OPERATOR_USER {
        numeric INNUMB "internal user number from SGM580"
        string ASUSR "signed-on profile passed to SGM580"
        numeric USRLVL "user access level returned, unused"
    }

    LICENSEE_OR_SATELLITE {
        numeric WFIDFR "requested range start id"
        numeric WFIDTO "requested range end id"
        string SFFRDS "licensee description shown on screen"
    }

    USER_LICENSEE_ACCESS {
        numeric SFULID "licensee id granted to the user"
    }

    MONTHLY_PERIOD_REGISTER {
        numeric SFLLID "licensee id already registered for the month"
    }

    MONTHLY_DATA_DETAIL {
        numeric SFRAYM "year and month of the generated row"
        numeric SFRLID "licensee id of the generated row"
    }

    PROCESSING_DAY_SETUP {
        numeric SGMYMN "processing year and month - key"
        numeric SGMPRD "payroll processing day of month"
        numeric SGMRYD "royalty processing day of month - unused here"
        string SGMDSC "description"
    }

    GENERATION_JOB_REQUEST {
        string ID_FROM "id from as character 3"
        string ID_TO "id to as character 3"
        string ACTYM "actual year month - duplicate of YYMM"
        string YYMM "generate year month yyyymm"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO "8228"
        string JOB_QUEUE "target job queue - resolved but not used"
    }

    MENU_CONTROL {
        string CTLCTR "centred system name caption"
        string CTLSCR "screen caption line"
        string CTLNAM "system name copied to XGFNAM and never shown"
    }
```

## 3. Entity Definitions

### 3.1 LICENSEE_OR_SATELLITE (SFCMST)

The franchise/licensee master: one row per licensee or satellite id, carrying at
least the 40-character description `SFFRDS`. This program chains it for the two
range endpoints (SFC752.RPG lines 114-117 for the defaults, 142 and 165 for the
accepted values). Added to the program by the 2015 change; its DDS is not
staged, so the full layout is "Unable to determine from source code." Other
staged programs of the same family (SFC659, SFC667, SFC742, SFC753, SXM626 and
others) read the same file, which confirms its role as the master.

### 3.2 USER_LICENSEE_ACCESS (SFRUAL)

The entitlement table between an internal user number and the licensee/satellite
ids that user may work with. The program uses it three ways: SETLL/READE for all
rows of the user to derive the default range (lines 103-112), and two keyed
chains -- user number + Id From, user number + Id To -- as the authority check
(lines 136, 158). The only field referenced by name is `SFULID`; the DDS is not
staged.

### 3.3 MONTHLY_PERIOD_REGISTER (SFLPRD)

Read with `SETLL`/`READE` on a 6-digit year/month key, so the first key field of
the file is a year/month (field name unknown -- DDS not staged). Each row
references a licensee id `SFLLID`. A row for an id inside the requested range is
treated as "this licensee's data for that month has already been processed"
(ERR,8). The same file is read by the downstream family members SFC703, SFC707,
SFC776, SFC809 and STC687 (staged), which is consistent with a monthly
licensee-period register; the RPG header's 2016 note "Add fields in SFLPRD"
records field additions that this program does not use.

### 3.4 MONTHLY_DATA_DETAIL (SFRDTL)

The generated monthly detail records: `SFRAYM` (year/month) and `SFRLID`
(licensee id) are the two fields this program reads. Presence for the month and
a licensee inside the range means the records exist already (ERR,9). Written by
the generation job -- "Unable to determine from source code."

### 3.5 PROCESSING_DAY_SETUP (SGMTRD)

"Teacher Payroll/Royalty Processing Dates File" (staged DDS `_SUBPROGRAMS\SGMTRD.pf`):
keyed by `SGMYMN` (processing Yr/Mth) with `SGMPRD` (payroll processing day),
`SGMRYD` (royalty processing day), `SGMDSC` and created/updated audit fields.
SFC752 chains the current month's record once at start-up and uses only
`SGMPRD`; a missing record produces ERR,10 and leaves the processing day at 0.

### 3.6 OPERATOR_USER (MENUPRF / SCHUSR / SCHUAL / SCHPAL via SGM580)

Outside the module: `SFC752CL` hands the signed-on profile to `SGM580`, which
resolves it to an internal user number and decides the access level. The panel
receives only the internal user number (`INNUMB`) and uses it as the SFRUAL key.

### 3.7 MENU_CONTROL (MENUCTL)

Record 1 (chained at line 55, return indicator never tested) supplies `CTLCTR`
(row 1 caption) and `CTLSCR` (row 21 caption) to the screen; `CTLNAM` is copied
into `XGFNAM`, which is never displayed. Staged DDS shows RMENUCTL with CTLNAM,
CTLCTR, CTLSHT, CTLSCR and CTLUS1-5, but no key field, so the CHAIN key itself
is "Unable to determine from source code."

### 3.8 SYSTEM_OPTION (OPTIONS via MENU16)

Option 8228 is read by the controller through MENU16 and is intended to name the
job queue; the SBMJOB that follows does not use it (BR-05 of the wiki).

### 3.9 GENERATION_JOB_REQUEST (logical)

The hand-off to the batch job: four character values -- id from, id to, "actual"
year/month and generate year/month -- submitted as `CALL PGM(SFC751)` with job
name SFC751. No persistent request record exists: if the operator cancels or the
checks fail, there is nothing to clean up.

## 4. Relationship Descriptions

- OPERATOR_USER owns 0..n USER_LICENSEE_ACCESS rows. Zero rows means no default
  range and, in practice, no usable request at all.
- LICENSEE_OR_SATELLITE is referenced by USER_LICENSEE_ACCESS, and is the entity
  the requested range selects: every id between From and To, whether or not the
  user is entitled to it, is inside the request.
- For each licensee there is at most one MONTHLY_PERIOD_REGISTER row and 0..n
  MONTHLY_DATA_DETAIL rows per month; both are used as existence tests only
  ("already produced"), never as data sources.
- PROCESSING_DAY_SETUP influences only the default value of the request's month;
  it is not re-read for the month the operator actually enters.
- GENERATION_JOB_REQUEST is the transient entity that ties the whole request
  together and is consumed by SFC751 (not staged).

## 5. Key Design Notes

1. Two independent "already produced" registers are tested for the same
   condition (SFLPRD and SFRDTL) with near-identical scan code; a hit in either
   one rejects the entire range.
2. Entitlement is modelled as a per-user list of licensee ids, but the request
   is a closed range -- the model and the request shape do not match, which is
   the root of the endpoint-only authorization gap.
3. Nothing is persisted by this module, so the entity links above are all
   read-side; the write-side of MONTHLY_PERIOD_REGISTER and MONTHLY_DATA_DETAIL
   belongs to SFC751.
4. The request carries the month twice ("actual" and "generate"); for the
   licensee variant they are always equal, so one of the two parameters is
   redundant as produced by this module.

## 6. Known Gaps and Migration Notes

- SFC751 (unstaged) owns the creation of MONTHLY_PERIOD_REGISTER /
  MONTHLY_DATA_DETAIL rows and any per-id entitlement re-check -- "Unable to
  determine from source code."
- SFLPRD, SFRDTL, SFCMST and SFRUAL DDSs are not staged; key structures are
  inferred from SETLL/CHAIN/READE usage in this and sibling programs. A rebuild
  should re-derive them from the live system before any schema work.
- MENUCTL's staged DDS shows no key field although the program chains it -- the
  physical key is unknown here.
- SYSTEM_OPTION 8228 can be retired or honoured; today it is documentation only.
- PROCESSING_DAY_SETUP's royalty day (SGMRYD) exists but is unused here; decide
  explicitly whether royalty processing has its own cut-off in a rebuild.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg -- not rendered (markdown-only build) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | First Business View ERD for S672, built from SFC752CL.CLP, SFC752.RPG, SFC752FM.DSPF plus the staged MENUCTL.PF and SGMTRD.PF layouts and the staged SGM580/DAT506/DAT507/DAT508/SGM525 utilities for call contracts. |

## 10. Validation Rules

Order of evaluation is exactly the order in the source; the first failure wins
because every failed test ends with `GOTO START` (re-display).

| # | Field / condition | Test (source) | Failure message | Indicator | Lines |
|---|---|---|---|---|---|
| V0 | start-up (before the loop) | `CURYM CHAIN SGMTRD` must find a record | ERR,10 TeacherPayroll/Royalty Processing Day not being set up ! | 21 | 81-87 |
| V1 | Id From | `WFIDFR IFEQ 0` | ERR,11 Licensee/Satellite Id From must be entered. | 22 | 131-134 |
| V2 | Id From | `KUAL1 CHAIN SFRUAL` (user no + id) must hit | ERR,14 You are not authorised to access this Id.Pls check. | 22 | 136-141 |
| V3 | Id From | `WFIDFR CHAIN SFCMST` must hit | ERR,13 Licensee/Satellite Id not valid Id. (description blanked) | 22 | 142-149 |
| V4 | Id To | `WFIDTO IFEQ 0` | ERR,12 Licensee/Satellite Id To must be entered. | 23 | 153-156 |
| V5 | Id To | `KUAL2 CHAIN SFRUAL` must hit | ERR,14 | 23 | 158-163 |
| V6 | Id To | `WFIDTO CHAIN SFCMST` must hit | ERR,13 (description blanked) | 23 | 165-172 |
| V7 | range | `WFIDTO IFLT WFIDFR` must be false | ERR,15 Licensee/Satellite Id To must >= Licensee/Satellite Id To. (text typo) | 22 + 23 | 176-180 |
| V8 | Year/Month | `YYMM IFEQ *ZERO` | ERR,1 Licensee Data Yr/Mth cannot be blank ! | 21 | 182-185 |
| V9 | Year/Month | build `YYMM` + day 01 (TEMDAT/TEMMM/TEMDD), `DAT507` YMD->DMY, then `SGM525` must not return 'Y' | ERR,6 Year/Month must be in YYYYMM format. | 21 | 187-209 |
| V10 | Year/Month | `DAT506` year-range check on the same DMY date | DAT506's own 34-char text written straight into ERROR ("Year MUST be within yyyy and yyyy.") | 21 | 211-219 |
| V11 | Year/Month | `YYMM IFGT CURYM` must be false | ERR,7 Year/Month must not be for FUTURE month ! | 21 | 222-226 |
| V12 | duplicate | `YYMM SETLL/READE SFLPRD`; no row with `WFIDFR <= SFLLID <= WFIDTO` | ERR,8 Licensee Yr/Mth data had already processed, please check ! | 21 (plus internal flag 11) | 230-247 |
| V13 | duplicate | `YYMM SETLL SFRDTL` then read-loop; no row with `WFIDFR <= SFRLID <= WFIDTO` (and `SFRAYM = YYMM`) | ERR,9 Records for the Year/Month had been created, pls check ! | 21 | 250-263 |
| V14 | release | `NKG GOTO START` -- only F7 (Cmd 07) leaves on the accept path | n/a | KG | 265-267 |

Notes:

- V9 uses day 01, so any valid yyyymm passes; an impossible month (202613)
  fails here before V11 is ever reached.
- V10's message is the utility's own text: line 215 passes the display-field
  `ERROR` (60A) directly to DAT506, which fills its first 34 characters, and
  line 216-218 sets indicator 21 and redisplays without touching ERROR.
- V12/V13 are existence scans only -- nothing is written, so a rejected run
  leaves no trace.
- Indicator 11 ("Rec Found", lines 230/236) is an internal flag, not a screen
  attribute; indicators 21/22/23 are the field error attributes.

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Monthly generation request | `WFIDFR`, `WFIDTO`, `YYMM` in the panel; `&FIDFRC`, `&FIDTOC`, `&ACTYMC`, `&YYMMC` in the CLP | transient -- never persisted; exists only in memory and in the SBMJOB parameter list |
| Licensee / satellite | SFCMST row (id + `SFFRDS`) | endpoint validity + description |
| User licensee entitlement | SFRUAL rows for `INNUMB` | drives defaults and endpoint authority |
| Processed-month register | SFLPRD rows for the month | read-only existence test (ERR,8) |
| Generated monthly detail | SFRDTL rows for the month | read-only existence test (ERR,9) |
| Payroll/royalty processing day | SGMTRD row for the current month | `SGMPRD` only |
| Job submission notice | job name SFC751 + MSGJOBQ screen | the only user-visible confirmation |
| Generated licensee monthly data | produced by SFC751 | "Unable to determine from source code." (not staged) |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access here | Description |
|---|---|---|---|
| SFC752FM | DSPF | `EXFMT SCRN1` (CF01/CF07, KEEP, PRINT) | the request panel |
| SFCMST | PF | `IF E ... K DISK`, CHAIN by licensee id | licensee/satellite master; `SFFRDS` description |
| SFRUAL | PF | `IF E ... K DISK`, SETLL/READE by user no, CHAIN KUAL1/KUAL2 | user -> licensee-id entitlement list |
| SFLPRD | PF | `IF E ... K DISK`, SETLL/READE by year/month | licensee year/month "already processed" register |
| SFRDTL | PF | `IF E ... K DISK`, SETLL + read loop by year/month | generated monthly detail rows |
| SGMTRD | PF (staged DDS) | `IF E ... K DISK`, CHAIN by `SGMYMN` | payroll/royalty processing days |
| MENUCTL | PF (staged DDS) | `IF E ... K DISK`, CHAIN record 1 | caption lines (`CTLCTR`, `CTLSCR`) |
| OPTIONS | PF (staged DDS) | indirectly, through MENU16 on the controller | option 8228 = intended job queue (unused) |
| MENUPRF / SCHUSR / SCHUAL / SCHPAL | PF | indirectly, inside SGM580 | authorization and the internal user number |
| MSGJOBFM | DSPF | indirectly, inside MSGJOBQ | the "job submitted" notice (DDS not staged) |

**No file is opened for update anywhere in this module** -- all seven file
specifications in SFC752.RPG (lines 13-19) are `IF` (input-only), and the
controller contains no update command.

### 12.2 Field usage by file

| File | Fields referenced by SFC752 | How |
|---|---|---|
| SGMTRD | `SGMYMN` (key), `SGMPRD` | `CURYM CHAIN SGMTRD` (81); `Z-ADD SGMPRD PDAY` (82) |
| MENUCTL | `CTLCTR`, `CTLSCR`, `CTLNAM` | `1 CHAIN MENUCTL` (55); CTLNAM -> XGFNAM (58, never displayed); CTLCTR/CTLSCR are display-file output fields |
| SFRUAL | `SFULID` (+ the user-number and id key fields) | `INNUMB SETLL/READE SFRUAL` (104-111); `KUAL1`/`KUAL2` CHAIN (136, 158) |
| SFCMST | `SFFRDS` (+ the id key field) | `WFIDFR`/`WFIDTO` CHAIN (114, 116, 142, 165) |
| SFLPRD | `SFLLID` (+ the leading year/month key field) | `YYMM SETLL SFLPRD` / `READE SFLPRD` (231-239) |
| SFRDTL | `SFRAYM`, `SFRLID` (+ the leading year/month key field) | `YYMM SETLL SFRDTL` (250), `READE SFRDTL` in the NXTDTL loop (252-262) |
| SFC752FM | `WFIDFR`, `WFIDTO`, `YYMM`, `WFRDSC`, `WTODSC`, `SCDATE`, `ERROR`, `CTLCTR`, `CTLSCR` | EXFMT SCRN1 |

Key structures of SFCMST/SFRUAL/SFLPRD/SFRDTL cannot be listed: their DDS is not
staged. The inferred access patterns are: SFRUAL keyed by (user number,
licensee id) -- proven by KUAL1/KUAL2; SFLPRD and SFRDTL keyed with the
year/month as the leading field -- proven by `YYMM SETLL`; SFCMST keyed by
licensee id -- proven by the id CHAINs. Full layouts: "Unable to determine from
source code."

### 12.3 SGMTRD layout (staged DDS, `_SUBPROGRAMS\SGMTRD.pf`)

| Field | Len | Type | Heading | Use here |
|---|---|---|---|---|
| SGMYMN | 6S0 | num | Processing Yr/Mth | KEY -- chained with the current YYYYMM |
| SGMPRD | 2S0 | num | Payroll Processing Day | the only field read (PDAY) |
| SGMRYD | 2S0 | num | Royalty Processing Day | not read (see 23.9) |
| SGMDSC | 60 | char | Description | not read |
| SGMCDT / SGMCTI / SGMCID | 8S0 / 6S0 / 5S0 | num | Creation date/time/by | not read |
| SGMUDT / SGMUTI / SGMUID | 8S0 / 6S0 / 5S0 | num | Updated date/time/by | not read |

### 12.4 Other staged layouts (abridged)

- MENUCTL (`RMENUCTL`): CTLNAM(40), CTLCTR(40), CTLSHT(10), CTLSCR(78),
  CTLUS1-5(10 each) -- **no key field is defined in the staged DDS**, although
  the program chains it with `1 CHAIN MENUCTL`; the physical key therefore
  remains "Unable to determine from source code." (the file is used across the
  whole family as a single control record).
- OPTIONS (read by MENU16): MENU16 chains it with the 4-digit option number and
  returns descriptor(60A), status(1), numeric(10S3), edited flag(1) and
  alphanumeric value(10A); option 8228 supplies the job-queue name.
- SGM580 (staged): resolves the profile in MENUPRF -> internal user number
  (`MENUSR`), checks SCHUSR / SCHUAL / SCHPAL for user group 'SCH' and the
  program name, and returns `CANCOD` 'OK' or 'NO' plus `USRLVL`/`SPELVL`.
- SFCMST, SFRUAL, SFLPRD, SFRDTL, MSGJOBFM, SFC751: **not staged**.

## 13. Data Flow

1. Job's signed-on profile -> `RTVUSRPRF` -> SGM580 -> internal user number
   `&INNBR` (+ USRLVL, STRNUM, SPELVL, CANCOD).
2. `INNUMB` -> SFRUAL scan -> default `WFIDFR` (lowest id) and `WFIDTO`
   (highest id) -> SFCMST -> `WFRDSC` / `WTODSC`.
3. INVDAT (via DAT508) -> `SCDATE` (DDMMYYYY) -> DAT507 -> `CURDTE` / `CURYM` /
   `DAY` -> SGMTRD -> `PDAY` -> default `YYMM`.
4. MENUCTL -> `CTLCTR` / `CTLSCR` caption lines on the panel.
5. Panel fields -> V1..V13; failures stay on the panel with a message.
6. Accept: (`WFIDFR`, `WFIDTO`, `YYMM`) -> CLP -> character copies -> SBMJOB
   `CALL PGM(SFC751)` with (id from, id to, actym, yymm) -> MSGJOBQ notice.
7. Cancel (F1): return 'KA' -> controller ends; nothing else happens.

## 14. User Interface Analysis

SCRN1 (display file SFC752FM, DSPSIZ(24 80 *DS3), CHGINPDFT, MSGLOC(24), PRINT,
ROLLUP(88), ROLLDOWN(89), record keywords CF07 + CF01 + KEEP):

| Row/col | Element | Attributes |
|---|---|---|
| 1,2 | literal "SFC752" | white (program id printed on the screen) |
| 1,18 | `CTLCTR` (MENUCTL, REFFLD) | reverse image, white |
| 1,65 / 1,71 | "Date:" + `SCDATE` 8Y 0 | highlight, yellow, `EDTWRD('  /  /    ')` = DD/MM/YYYY |
| 2,18 | title literal "     Generate Monthly Licencee Data     " | reverse image, white; note the on-screen spelling "Licencee" vs the menu name "Licensee"; the literal is split across DSPF lines 23-24 |
| 2,65 / 2,71 | "Time:" + field-level `TIME` | yellow (clock printed by the display file) |
| 5,4 | "Generate Data For :" | white, underline |
| 7,4 / 7,32 | "Licensee/Satellite Id From:" + `WFIDFR` 3Y 0 | turquoise, `EDTCDE(Z)`; DSPATR(RI)+DSPATR(PC) under indicator 22 |
| 7,36 | `WFRDSC` 40A | output description |
| 9,4 / 9,32 | "Licensee/Satellite Id To..:" + `WFIDTO` 3Y 0 | turquoise, `EDTCDE(Z)`; RI+PC under indicator 23 |
| 9,36 | `WTODSC` 40A | output description |
| 12,4 / 12,32 / 12,39 | "Generate Year/Month.......:" + `YYMM` 6Y 0 + "(yyyymm)" | turquoise, `EDTCDE(Z)`; RI+PC under indicator 21 |
| 20,11 | `ERROR` 60A | red |
| 21,2 | `CTLSCR` (MENUCTL, REFFLD) | underline, white |
| 22,2 / 22,65 | "Cmd 01= Return" (white) / "Cmd 07= Accept" (red) | the only two keys |

Screen-behaviour notes:

- The legend is the legacy "Cmd nn" wording: Cmd 01 = F1, Cmd 07 = F7. There is
  no F2/F3/F5/F12, no subfile and no help text.
- `KEEP` means the panel is not re-drawn from scratch on every EXFMT, so a
  previous ERROR line can remain visible until the program blanks it (line 123
  does blank it on every pass).
- Error presentation = one red 60-character line plus reverse image/cursor
  placement on the offending field. Nothing is blink, nothing is protected, so
  all three fields are always typeable -- the "no data on this screen" comment
  in the DSPF history lines refers to the date/time fields only.
- `PRINT` allows the operator to screen-copy the panel.

## 15. Reports

None. This module prints nothing (the DSPF `PRINT` keyword is an operator
screen-copy facility). Any report or listing produced from the monthly data is
generated elsewhere in the licensee family; the output of SFC751 is "Unable to
determine from source code."

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SFC751 (job SFC751) | `SBMJOB` from SFC752CL (no JOBQ, no SCDDATE/SCDTIME) | 4 char parms: id from(3), id to(3), actual yyyymm(6), generate yyyymm(6). **Not staged** |
| SGM580 | CALL (CLP) | in: 'SCH', profile, MINLVL 1, PRGNM 'SFC752'; out: internal user no, USRLVL, CANCOD, STRNUM, SPELVL |
| MENU16 | CALL (CLP) | option 8228 -> OPTIONS row values; the alphanumeric value is taken as the job queue and then discarded |
| MSGJOBQ | CALL (CLP) | job name 'SFC751'; displays the MSGJOBFM notice (after calling DATE10 and MENU13) and waits for a key |
| DAT508 | CALL (RPG 67-68) | out: SCDATE = INVDAT date with century (DDMMYYYY) |
| DAT507 | CALL (RPG 71-75, 194-198) | date + INDFMT + OUTFMT -> converted date (used DMY->YMD and YMD->DMY) |
| SGM525 | CALL (RPG 202-204) | DDMMYYYY date -> error flag 'Y' when the date is not a real calendar date |
| DAT506 | CALL (RPG 212-215) | DDMMYYYY date -> error flag + its own 34-char message written into `ERROR` |
| DATGET | CALL (RPG 62-63) | system date service -- the returned `QDATE` is never used; the staged copy is a placeholder, internals "Unable to determine from source code." |
| INVDAT, OPTIONS, MENUPRF, SCHUSR, SCHUAL, SCHPAL, MSGJOBFM | indirectly (DAT508, MENU16, SGM580, MSGJOBQ) | see 12.1 |

## 17. Error Handling

- There is **no message file**: all texts are the in-program `ERR` E-list
  (section 10 of the embedded wiki lists all 15, including the 4 dead
  scheduling messages). DAT506 contributes one extra text at runtime.
- Every failure path is the same three statements: move the ERR text into
  `ERROR`, set the field's error indicator, `GOTO START`. The user cannot
  dismiss a message and continue -- the request simply re-prompts.
- Indicators 21-27 are cleared after each panel read (`MOVEA '0000000' *IN,21`,
  line 122) and `ERROR` is blanked (line 123).
- Program-level failures: none are handled. There is no `*INZSR`-style error
  path, no monitor in the CLP, and no test of QUSEC/escape conditions. A failed
  SBMJOB (for example SFC751 not present, or the queue full) escapes to the
  interactive job and the user sees the CPF message instead of a business
  message -- and `MSGJOBQ` is then never reached.
- Silent failures worth noting: `1 CHAIN MENUCTL` (ind 99 untested), the two
  SFCMST chains during defaulting (lines 114-117), the DATGET call whose result
  is discarded, and `*IN98` reused for four unrelated reads (see 23.7).

## 18. Security

| Layer | Mechanism | Effect |
|---|---|---|
| Menu presentation | option S672 in the franchisor menu | first (weak) gate; the menu number itself is not proven by staged source |
| Program entry | SGM580, group 'SCH', MINLVL 1, PRGNM 'SFC752' (CLP 39-40) | user must exist in MENUPRF + SCHUSR, have a SCHUAL default level and meet the SCHPAL level for 'SFC752' or MINLVL 1; CANCOD <> 'OK' ends the run before the panel (CLP 41) |
| Data scope | SFRUAL keyed by the internal user number | defaults the range and authorises the two endpoints (V2/V5) |
| Existence | SFCMST CHAIN | rejects unknown ids (V3/V6) |
| Object authority | QSYS authorities on SFC752CL / SFC752 / SFC752FM / the five input files and on SFC751 | the real enforcement layer |
| Submission | SBMJOB runs under the submitting (interactive) user profile | the batch job has exactly the operator's own object authorities |

Gaps: only the two endpoints are authority-checked (an id inside the range that
the user is not entitled to is never tested -- see section 11 of the embedded
wiki), and the `USRLVL`/`SPELVL` returned by SGM580 are never used by this
module, so no level-based restriction beyond MINLVL 1 is applied.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S672] --> CLP[SFC752CL]
  CLP --> S580[SGM580 authorise group SCH PRGNM SFC752]
  S580 --> AUTHF[MENUPRF SCHUSR SCHUAL SCHPAL files]
  CLP --> PGM[SFC752 panel]
  PGM --> DSP[SFC752FM SCRN1 file]
  PGM --> MCT[MENUCTL file]
  PGM --> D508[DAT508]
  D508 --> INVDAT[INVDAT file]
  PGM --> D507[DAT507]
  PGM --> S525[SGM525]
  PGM --> D506[DAT506]
  PGM --> DG[DATGET result unused]
  PGM --> TRD[SGMTRD file]
  PGM --> RUA[SFRUAL file]
  PGM --> CMST[SFCMST file]
  PGM --> LPRD[SFLPRD file]
  PGM --> RDTL[SFRDTL file]
  CLP --> M16[MENU16 reads OPTIONS 8228]
  CLP --> SBM[SBMJOB job SFC751]
  SBM -.-> J751[SFC751 NOT STAGED]
  CLP --> MSG[MSGJOBQ]
  MSG --> MFM[MSGJOBFM file]
```

Figure 3 -- call hierarchy (mermaid source only; no image rendered in this
markdown-only build). DAT508 and DAT506 call further shared date services
(DATCHG, DAT505, OPTIONS lookups); those transitive internals are outside the
staged scope of this module.

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S672c [S672 components]
    CLP[SFC752CL]
    PGM[SFC752]
    DSP[SFC752FM]
  end
  PGM --> DSP
  PGM --> TRD[SGMTRD file]
  PGM --> RUA[SFRUAL file]
  PGM --> CMST[SFCMST file]
  PGM --> LPRD[SFLPRD file]
  PGM --> RDTL[SFRDTL file]
  PGM --> MCT[MENUCTL file]
  PGM --> DATE[DAT506 DAT507 DAT508 SGM525 DATGET]
  CLP --> AUTH[SGM580 over MENUPRF SCHUSR SCHUAL SCHPAL]
  CLP --> OPT[OPTIONS file via MENU16 8228 unused]
  CLP --> JOB[SFC751 batch job NOT STAGED]
  CLP --> NOTE[MSGJOBQ over MSGJOBFM]
  JOB -.-> LPRD
  JOB -.-> RDTL
```

Figure 2 -- component dependency. The dotted edges from the batch job are
inferred from the duplicate checks this panel performs (the rows it looks for
must be created by something) and are **not** provable from staged source.

## 21. Logical Architecture

Two-tier OPM pattern, deliberately thin: (1) **SFC752CL** owns the security
gate, the interpretation of the return key and the batch submission; (2)
**SFC752** is a pure request form -- defaulting, validation and two
already-processed scans, with no persistence of any kind. The third tier is the
batch engine **SFC751**, reached only by a four-parameter convention with no
contract, no acknowledgement and no logging on the submitting side. Shared
services are family-wide: SGM580 (security), the DAT/SGM525 date suite,
MENU16/MSGJOBQ (options and job notice) and the MENUCTL caption record. Because
the request is never stored, an accepted run is unrecoverable from the
interactive side -- the only evidence that the operator did anything is the
batch job entry in the job log.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 (repeated inside the embedded wiki section 5) | mermaid source only, not rendered |
| Figure 2 | Component dependency | 20 | mermaid source only, not rendered |
| Figure 3 | Call hierarchy | 19 | mermaid source only, not rendered |
| Figure 4 | ERD | 9A (embedded ERD, section 2 of it) | mermaid source only, not rendered |

## 23. Technical Observations

### 23.1 The default month collides with the future-month rule
`YYMM` is defaulted to `CURYM + 1` on and after the payroll processing day
(lines 91-97) and V11 (line 222) rejects any `YYMM > CURYM`. From the cut-off
onwards the panel's own default is therefore always refused, and because a
missing SGMTRD record sets `PDAY` to 0 (BR-11), that happens on **every** day of
a month that has no processing-day setup. The December rollover itself is coded
correctly: `MOVE YYMM MTH 2 0` keeps the two low-order digits (OPM `MOVE`
truncates the high-order digits), so `MTH` really is the month part and `+ 88`
turns `202613` into `202701`.

### 23.2 OPTIONS 8228 is read and thrown away
`&JOBQ` receives the option value (line 58) and is never referenced again; the
`SBMJOB` (68-69) has no `JOBQ()` keyword, so the job enters the *INITL job queue
of the submitting job. Other controllers of the same family (for example
SPM122CL, S661) do pass the resolved queue. Any rebuild that honours 8228
changes where this workload runs.

### 23.3 Unused CLP variables
`&INNBRC` (60, converted but never passed), `&OPT` (26) and the SGM580 outputs
`&USRLVL`/`&SPELVL` are dead. `&ACTYMC` is not dead but is a copy of `&YYMMC`
(61-62), so SFC751 always receives the same month twice; the satellite twin
SFC781CL passes its own ITMYM in that position, which suggests the third
parameter was meant to be a different month.

### 23.4 Dead E-list messages and a wrong message text
ERR,2-5 are the "Run at Date"/"Run at Time" scheduling texts; this screen has no
schedule fields and nothing references them -- residue from a scheduling panel
(the satellite twin SFC781 keeps the same four). ERR,15 reads "Licensee/
Satellite Id To must >= Licensee/Satellite Id To.", a tautology: the second
"To." should read "From.". An operator who enters the range backwards is told to
satisfy something that is already true.

### 23.5 Superseded CHAIN logic left commented in place
Line 228 (`YYMM CHAIN SFLPRD 98`) and its `N98 DO` on 229, and line 249
(`YYMM CHAIN SFRDTL 96`) are commented out and replaced by the SETLL/READE range
scans below them. The single-record CHAIN could only ever prove that *some*
licensee had been processed for the month, not that it was one of the requested
ids -- the change is correct, but the commented code stays in the listing and
the 2016 header note "Add fields in SFLPRD" is the only trace of why.

### 23.6 Redundant test and a hand-written loop in the SFRDTL scan
`YYMM SETLL SFRDTL` already positions on the year/month, so the extra
`SFRAYM IFEQ YYMM` inside the loop (256) is always true; and the loop is
implemented with `TAG NXTDTL` + `GOTO NXTDTL` (251, 262) inside a `DO`/`ENDDO`
rather than `READE` in a `DOWEQ`, unlike the SFLPRD scan immediately above it.
Two near-identical checks, two different coding styles -- a maintenance smell.
Note also `SETOF 11` (230) sits outside the commented CHAIN, so indicator 11 is
now cleared on every pass instead of marking a CHAIN hit.

### 23.7 Silent and reused indicators
`1 CHAIN MENUCTL` sets `*IN99`, never tested; the two SFCMST chains used for the
default descriptions (114-117) fail silently and leave the description blank;
`*IN98` is used for the SFRUAL scan, both SFRUAL CHAINs, both SFCMST CHAINs and
the SFLPRD read, so it cannot be used for debugging without reading the whole
program. `DAY` is derived with `MOVEL INDATE DAY 2 0` (79) -- here left-justified
is exactly right, because `INDATE` still holds `SCDATE` (DDMMYYYY) and the two
leftmost digits are the day.

### 23.8 Dead declarations
`YYMM1`/`INYY1`/`INMM1` (30-33), the SDS subfields `QPROG`/`QPARMS`/`QJOBN`/
`QUSER` (23-28), `XCENT`/`XDATE` (65-66), `TTIME` (69), the DATGET result
`QDATE` (63) and `XGFNAM` (57-58) are all declared/assigned and never used.
The stale comment on line 220 ("WFRMTH<>0") names a field that no longer exists.

### 23.9 The royalty processing day is ignored
SGMTRD carries `SGMPRD` (payroll day) and `SGMRYD` (royalty day); this panel
reads only `SGMPRD` although the data being generated is royalty data. Whether
that is intended depends on SFC751: "Unable to determine from source code."

### 23.10 Endpoint-only entitlement
`KUAL1`/`KUAL2` prove that From and To belong to the user; nothing proves the
same for the ids in between, so a user registered for ids 100 and 300 can submit
the whole 100-300 block. The only possible compensating control is inside
SFC751, which is not staged.

### 23.11 Column-7 and change-marker audit
SFC752.RPG (289 lines): 60 lines have `*` in column 7 (comments) and **0** lines
have `-` in column 7 (no active change markers). The `02035` marks in columns
1-6 (lines 18-19, 43-44, 47, 53, 99, 118, 131, 149, 153, 173, 176, 180, 254-255,
261) and the `|` marks (lines 48-52, 100-117, 132-148, 154-171, 177-179) sit in
the **sequence-number area with column 7 blank, so every one of those lines is
ACTIVE code** -- they are the 02 Mar 2015 (TAYLH) licensee-id change. Lines 228
and 249 are the real commented-out code (column 7 = `*` inside `****` marks).
The staged RPG also contains 29 non-ASCII bytes (values X'9A'/X'98') in the
sequence area; Appendix B shows them as `?` because the deliverables must be
ASCII-only. SFC752CL.CLP (73 lines) and SFC752FM.DSPF (69 lines) are pure ASCII;
the DSPF's column-7 `-` markers (lines 23-24 region is a continuation, not a
marker) do not occur -- its comment lines are the `A*` history lines 1-3, 11-12.

## Appendix A: Dependency Inventory

Availability reflects the staged folders `01_SOURCE_FILE` and
`01_SOURCE_FILE\_SUBPROGRAMS` (offline pass; no live IBM i search was needed
because all three module members and every shared program called by name are
staged, except the ones marked Not found).

| Dependency | Type | Availability | Use |
|---|---|---|---|
| SFC752CL | CLP | Available (staged folder, SCSRC) | controller |
| SFC752 | RPG | Available (staged folder, SCSRC) | request panel |
| SFC752FM | DSPF | Available (staged folder, SCSRC) | screen SCRN1 |
| SFC751 | RPG (batch) | **Not found** (not staged; also called by SFC781CL) | the monthly generation job |
| SGM580 | RPG | Available (_SUBPROGRAMS; also CTLSRC family standard) | authorization, internal user number |
| SGM580FM | DSPF | Available (_SUBPROGRAMS) | SGM580's own diagnostics |
| MENUPRF | PF | Available (_SUBPROGRAMS) | user master (via SGM580) |
| SCHUSR | PF | Available (_SUBPROGRAMS) | school-user rows (via SGM580) |
| SCHUAL | PF | Available (_SUBPROGRAMS) | default access level (via SGM580) |
| SCHPAL | PF | Available (_SUBPROGRAMS) | per-program access level for 'SFC752' (via SGM580) |
| MENU16 | RPG | Available (staged copy, SST930 folder) | OPTIONS lookup for option 8228 |
| OPTIONS | PF | Available (_SUBPROGRAMS) | option values (job queue -- unused here) |
| MSGJOBQ | CLP | Available (_SUBPROGRAMS; CTLSRC utility) | "job submitted" notice |
| MSGJOBFM | DSPF | **Not found** (used by MSGJOBQ) | the notice screen |
| MENU13 | RPG/CLP | **Not found** (used by MSGJOBQ) | caption lines for the notice |
| DATE10 | RPG | Available (_SUBPROGRAMS; CTLSRC) | system date with century (used by MSGJOBQ) |
| DAT508 | RPG | Available (_SUBPROGRAMS) | application date with century (INVDAT + DATCHG) |
| DAT507 | RPG | Available (_SUBPROGRAMS) | date format conversion |
| DAT506 | RPG | Available (_SUBPROGRAMS) | year-range check + message text |
| SGM525 | RPG | Available (_SUBPROGRAMS) | calendar-date validity flag |
| DATGET | CLP | Staged placeholder only -> contents **Not found** | system date (result discarded) |
| INVDAT | PF | **Not found** (used by DAT508) | application-date control record |
| DATCHG | RPG | **Not found** (used by DAT508) | date format conversion inside DAT508 |
| SGMTRD | PF | Available (_SUBPROGRAMS, DDS) | payroll/royalty processing days |
| MENUCTL | PF | Available (_SUBPROGRAMS, DDS) | caption lines |
| SFCMST | PF | **Not found** (DDS not staged) | licensee/satellite master |
| SFRUAL | PF | **Not found** (DDS not staged) | user -> licensee entitlement list |
| SFLPRD | PF | **Not found** (DDS not staged) | licensee year/month register |
| SFRDTL | PF | **Not found** (DDS not staged) | generated monthly detail |
| SFC781 / SFC781CL / SFC781FM | RPG/CLP/DSPF | Available (staged, S684 satellite twin) | cross-reference only, not called |

## Appendix B: Source Code Listing

The three staged members are listed verbatim. Normalisation applied, as required
for ASCII-only deliverables: CR removed, trailing blanks trimmed, and the 29
non-ASCII bytes of SFC752.RPG (EBCDIC-derived change marks in the
sequence-number area, columns 1-6, values X'9A' / X'98') shown as `?`. No other
character was changed; the `02035` and `|` marks in columns 1-6 therefore remain
visible and still mean ACTIVE code.

### B.1 SFC752CL.CLP (controller, 73 lines)

```n/*  Date     Name     Description                                    */
/* 020315    TAYLH    Add parameters Franchise/Licensee id from & to */
/*                    & ActYM                                        */
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC752')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ACTYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&FIDFR) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDFRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FIDTO) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDTOC) TYPE(*CHAR) LEN(3)

             DCL        VAR(&OPT) TYPE(*CHAR) LEN(1)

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
             CALL       PGM(SFC752) PARM(&INNBR &KEY1 &FIDFR &FIDTO +
                         &YYMM)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
             CHGVAR     VAR(&YYMMC)  VALUE(&YYMM)
             CHGVAR     VAR(&ACTYMC) VALUE(&YYMM)
             CHGVAR     VAR(&FIDFRC) VALUE(&FIDFR)
             CHGVAR     VAR(&FIDTOC) VALUE(&FIDTO)

             /** to submit job as batch job **/

             SBMJOB     CMD(CALL PGM(SFC751) PARM(&FIDFRC &FIDTOC +
                        &ACTYMC &YYMMC)) JOB(SFC751)

             CALL       PGM(MSGJOBQ) PARM('SFC751')

 END:        ENDPGM
```n
### B.2 SFC752.RPG (request panel, 289 lines)

```n    ?H*****************************************************************
    ?H* Program Name : SFC752                                         *
    ?H* Written By   : TeeCH                                          *
    ?H* Written Date : 17 Oct 2011                                    *
    ?H* Description  : Screen to call program for GENERATING licensee *
    ?H*                data.                                          *
    ?H*---------------------------------------------------------------*
    ?H* Date    Name   Description                                    *
    ?H* 020315  TAYLH  Add Franchise Id for Licensee & Satellite      *
    ?H*                Lookup user access licensee id by user#        *
    ?H* 200516  TAYLH  Add fields in SFLPRD                           *
    ?H*---------------------------------------------------------------*
     FSFC752FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK
     FSFLPRD  IF  E           K        DISK
     FSGMTRD  IF  E           K        DISK
     FSFRDTL  IF  E           K        DISK
02035FSFCMST  IF  E           K        DISK
02035FSFRUAL  IF  E           K        DISK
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
02035C                     PARM           WFIDFR  30
02035C                     PARM           WFIDTO  30
     C                     PARM           YYMM    60
     C*
02035C           KUAL1     KLIST
  |  C                     KFLD           INNUMB
  |  C                     KFLD           WFIDFR
  |  C*
  |  C           KUAL2     KLIST
  |  C                     KFLD           INNUMB
02035C                     KFLD           WFIDTO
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
02035C                     Z-ADD0         WFIDFR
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
02035C                     ENDIF                           INNUMB<>0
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
02035C           WFIDFR    IFEQ 0
  |  C                     MOVELERR,11    ERROR
  |  C                     SETON                     22
  |  C                     GOTO START
  |  C                     ELSE
  |  C           KUAL1     CHAINSFRUAL               98
  |  C   98                DO
  |  C                     MOVELERR,14    ERROR
  |  C                     SETON                     22
  |  C                     GOTO START
  |  C                     ENDDO
  |  C           WFIDFR    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WFRDSC
  |  C   98                DO
  |  C                     MOVEL*BLANK    WFRDSC
  |  C                     MOVELERR,13    ERROR
  |  C                     SETON                     22
  |  C                     GOTO START
02035C                     ENDDO
  |  C                     ENDIF
  |  C*
  | ?C* Validate Frachise/Licensee Id to
02035C           WFIDTO    IFEQ 0
  |  C                     MOVELERR,12    ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ELSE
  |  C           KUAL2     CHAINSFRUAL               98
  |  C   98                DO
  |  C                     MOVELERR,14    ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ENDDO
  |  C*
  |  C           WFIDTO    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WTODSC
  |  C   98                DO
  |  C                     MOVEL*BLANK    WTODSC
  |  C                     MOVELERR,13    ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ENDDO
02035C                     ENDIF
     C*
    ?C* Validate Licensee Id From >= Licensee To
02035C           WFIDTO    IFLT WFIDFR
  |  C                     MOVELERR,15    ERROR
  |  C                     SETON                     2223
  |  C                     GOTO START
02035C                     ENDIF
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
     C                     ENDIF                           WFRMTH<>0
     C*
     C           YYMM      IFGT CURYM
     C                     MOVELERR,7     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
    ?C*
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
     C           NXTDTL    TAG
     C           YYMM      READESFRDTL                   96
     C  N96                DO
02035C           SFRLID    IFGE WFIDFR
02035C           SFRLID    ANDLEWFIDTO
     C           SFRAYM    IFEQ YYMM
     C                     MOVELERR,9     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
02035C                     ENDIF
     C                     GOTO NXTDTL
     C                     ENDDO
    ?C*
     C  NKG                GOTO START
    ?C*
     C                     MOVE 'KG'      CMDKEY
     C*
     C           END       TAG
     C                     SETON                     LR
     C*
     O* T A B L E S
     O*=====================================================================
**
     Licensee Data Yr/Mth cannot be blank !                 01
                Invalid Run at Date entered.                02
         Run at Date cannot be before Current Date.         03
   Run at Time can only be 0 if the Run at Date is blank.   04
               Invalid Run at Time entered.                 05
           Year/Month must be in YYYYMM format.             06
   Year/Month must not be for FUTURE month !                07
  Licensee Yr/Mth data had already processed, please check !08
 Records for the Year/Month had been created, pls check !   09
 TeacherPayroll/Royalty Processing Day not being set up !   10
 Licensee/Satellite Id From must be entered.                11
 Licensee/Satellite Id To must be entered.                  12
 Licensee/Satellite Id not valid Id.                        13
 You are not authorised to access this Id.Pls check.        14
 Licensee/Satellite Id To must >= Licensee/Satellite Id To. 15
```n
### B.3 SFC752FM.DSPF (screen, 69 lines)

```n     A*%%TS  SD  20150415  163104  TAYLH       REL-V7R1M0  5770-WDS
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
     A*%%TS  SD  20150415  163104  TAYLH       REL-V7R1M0  5770-WDS
     A                                      CF07
     A                                      CF01
     A                                      KEEP
     A                                  2  2'SFC752'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 18'     Generate Monthly Licencee Dat-
     A                                      a     '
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
     A                                  7  4'Licensee/Satellite Id From:'
     A                                      COLOR(WHT)
     A            WFIDFR         3Y 0B  7 32COLOR(TRQ)
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A            YYMM           6Y 0B 12 32
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A                                      EDTCDE(Z)
     A                                 22 65'Cmd 07= Accept'
     A                                      COLOR(RED)
     A                                 12 39'(yyyymm)'
     A                                      COLOR(WHT)
     A                                 12  4'Generate Year/Month.......:'
     A                                      COLOR(WHT)
     A            WFRDSC        40A  O  7 36
     A            WFIDTO         3Y 0B  9 32COLOR(TRQ)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A            WTODSC        40A  O  9 36
     A                                  9  4'Licensee/Satellite Id To..:'
     A                                      COLOR(WHT)
```n


## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch-8 prompt (col-7 comment rule, markdown-only build) | 2026-12-20 | Generated for S672 from the staged SFC752CL.CLP / SFC752.RPG / SFC752FM.DSPF plus staged shared utilities for call contracts. ASCII only, no rendered images, mermaid fenced blocks for all figures. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu S672 (franchisor menu) | SFC752CL | CALL | entry |
| SFC752CL | RTVUSRPRF | CL command | always, before authorization |
| SFC752CL | SGM580 | CALL | always |
| SGM580 | MENUPRF, SCHUSR, SCHUAL, SCHPAL | file CHAIN | inside SGM580 |
| SFC752CL | SFC752 | CALL | always (CANCOD = 'OK') |
| SFC752 | MENUCTL | CHAIN record 1 | start-up |
| SFC752 | DATGET | CALL | start-up (result discarded) |
| SFC752 | DAT508 | CALL | start-up |
| SFC752 | DAT507 | CALL | start-up and month validation |
| SFC752 | SGMTRD | CHAIN | start-up |
| SFC752 | SFRUAL | SETLL/READE | start-up, INNUMB <> 0 |
| SFC752 | SFCMST | CHAIN | start-up defaulting and each accepted endpoint |
| SFC752 | SGM525 | CALL | month entered |
| SFC752 | DAT506 | CALL | month entered and valid |
| SFC752 | SFLPRD | SETLL/READE | month validated |
| SFC752 | SFRDTL | SETLL + read loop | no SFLPRD hit |
| SFC752 | SFC752FM | EXFMT SCRN1 | every panel pass |
| SFC752CL | MENU16 | CALL | accept path only (result discarded) |
| SFC752CL | OPTIONS | via MENU16 | accept path only |
| SFC752CL | SFC751 | SBMJOB (job SFC751) | accept path only (return key 'KG') |
| SFC752CL | MSGJOBQ | CALL | immediately after SBMJOB |
| MSGJOBQ | DATE10, MENU13, MSGJOBFM | CALL / DCLF | inside the notice utility |
| SFC781CL (S684, sibling) | SFC751 | SBMJOB (job SFC751) | cross-reference: the same batch job, parameter order differs |

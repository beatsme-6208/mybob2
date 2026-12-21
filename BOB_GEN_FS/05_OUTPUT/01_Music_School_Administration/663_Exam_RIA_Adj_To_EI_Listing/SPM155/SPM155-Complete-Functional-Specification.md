# SPM155 -- Exam RIA Adj To EI Listing
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 (repeated in the embedded wiki, section 8) |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (repeated in section 12.5) |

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

---

## 1. Executive Summary

**Exam RIA Adj To EI Listing** (menu option S663) is the request panel for a pair
of examination receipting reports: *1. Details by School,Student Number* and
*2. Summary By School*. The user enters the report month (YYYYMM, never later
than the current month), ticks one or both reports, chooses the school scope --
blank for all authorised schools, one school number, or a set picked with F2 --
and may book the run for a later date and time. On acceptance (F7) the
controller `SPM155CL` submits the batch report job `SPM156JQ` under job name
`RIAEI_EI` to the job queue named by OPTIONS option 8228, immediately or at the
scheduled date/time, and then shows the standard "job submitted" panel.

The school scope is persisted as records in a private, freshly created member of
the pending-jobs work file `WRKDLC` (member name from `MBRGET`, created by
`ADDMBR`, overridden with `OVRDBF` for the job step). That member name, plus
five value parameters, is the entire hand-off to the batch job. Cancelling (F1)
returns code 'KA' and the controller deletes the member again with `ZAPMBR`.

The module has **no authorization call at all** -- not SGM580, not GETUSR, and no
program-name/user-group/minimum-level parameters -- which is a deviation from the
documented family standard (compare S651/SPM798CL, which calls SGM580).

The listing content, the files read by the report, and the meaning of the screen
abbreviations "RIA" and "EI" live inside `SPM156JQ`, which is **not staged**;
those aspects are marked "Unable to determine from source code."

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM155CL.CLP | 72 | Controller: work-member allocate/create/override, call to the panel, job-queue lookup from option 8228, SBMJOB of SPM156JQ (immediate or scheduled), job confirmation, cancel cleanup |
| SPM155.RPG | 360 | Selection panel: user lookup, three school-scope modes, month/report/schedule validation, WRKDLC registration, accept/cancel code |
| SPM155FM.DSPF | 105 | Display file: one record format (SCRN1), CF01/CF02/CF07 |
| SST632.RPG | 232 | Shared multi-school picker used on the F2 path (staged in _SUBPROGRAMS; read for the interface and the WRKDLC write behaviour) |
| SGM527.rpg | -- | Shared school-authority service (staged in _SUBPROGRAMS; read for the interface) |

None of the three module files contains a column-7 `-` modification comment.
SPM155.RPG has 82 column-7 `*` full-comment lines; SPM155FM.DSPF has 7 column-7
`*` comment lines.

### 1.2 Scope

In scope: the work-member lifecycle, every panel validation, the three school-
scope modes and the picker interaction, the scheduling rules, and the complete
submission contract to `SPM156JQ` (parameters, job name, job queue, schedule
attributes).

Out of scope / not traceable: `SPM156JQ` itself (not staged) -- therefore the
report content and layout, the underlying exam receipt and exam income files,
any school filtering inside the job, and the deletion of the work member after a
successful run. Every statement that would need those internals says exactly:
"Unable to determine from source code."

---

## 2. Program Overview

### 2.1 SPM155CL (CLP controller, 72 lines)

Header: "PROGRAM NAME: SPM155CL / WRITTEN ON: 20 Sep 2016 / PROGRAMMER: Janice
Tay / NOTES: CL for SPM155" with an empty change table.

1. Declares the parameter-less working set: `&CANCOD` (char 2), `&REPYM` (dec
   6 0), `&REPYMC` (char 6), `&REP1`/`&REP2` (char 1), `&MTRNUM` (char 1),
   `&MBR1` (char 8), `&XRUNDT`/`&XRUNTM` (dec 6 0), `&XSCHDT`/`&XSCHTM` (char 6),
   `&RUNQ` (char 8) and the five MENU16 receiver variables (lines 10-29).
2. `CALL PGM(MBRGET) PARM(&MBR1)` -- next member name; `CALL PGM(ADDMBR)
   PARM('WRKDLC' &MBR1)` -- create it; `OVRDBF FILE(WRKDLC) MBR(&MBR1)` -- bind
   the job step to it (lines 31-33).
3. `CALL PGM(SPM155) PARM(&REPYM &REP1 &REP2 &MTRNUM &XRUNDT &XRUNTM &CANCOD)`
   -- the whole panel contract (lines 35-36).
4. `IF COND(&CANCOD = 'KA') THEN GOTO END1` -- cancel branch (lines 38-40).
5. A commented-out `/* GOTO INTERACT */` (line 42) records an alternative
   interactive path that is not active (see section 23.6).
6. Accept branch: `CHGVAR &CTLQS 8228` + `CALL PGM(MENU16)` to resolve the job
   queue; `&RUNQ = &CTLQAL`; `&REPYMC = &REPYM` (numeric to text) (lines 46-51).
7. When `&XRUNDT = 0` the flow goes to label SCREEN1: `SBMJOB CMD(CALL PGM(SPM156JQ) PARM(&REPYMC
   &REP1 &REP2 &MTRNUM &MBR1)) JOB(RIAEI_EI) JOBQ(&RUNQ)` -- run now. Otherwise
   the same command with `SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)` -- run later
   (lines 53-68).
8. Both paths call `MSGJOBQ PARM('RIAEI_EI')` to show the job-submitted panel.
9. `END1:` `CALL PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)`; `END:` `DLTOVR FILE(*ALL)`
   (lines 70-72). There is no `MONMSG` anywhere: an escape after the member is
   created leaves the member behind.

**No authorization call** -- no SGM580, no GETUSR, no PRGNM/USRGRP/MINLVL
parameters (section 18).

### 2.2 SPM155 (OPM RPG selection panel, 360 lines)

| Aspect | Value |
|---|---|
| Header | SPM155, written 20 Sep 2016, programmer Janice Tay (lines 1-7, column-7 `*` comments; column 5 carries non-printable change marks) |
| Files (all externally described) | SPM155FM (C F, WORKSTN); MENUCTL (I F, UC); TBLSTR (I F, keyed); MENUPRF (I F, keyed); WRKDLC (U F, keyed, add-file) |
| E/D lists | DSC 3 entries x 45 (school captions; entry 1 unused), ERR 13 entries x 60 (11 populated -- lines 344-360). There is **no** TTL list: the panel title is fixed text in the display file |
| I-specs | SDS USERID at 254-263; an 8-digit work field TEMDAT overlaid by TEMMM (1-6) and TEMDD (7-8) to build the first day of the report month |
| *ENTRY PLIST (lines 25-32) | WREPYM 6 0 (report month); WREP1 1; WREP2 1; MTRNUM 1 (school-scope mode); WRUNDT 6 0 (run-at date, 6-digit); WRUNTM (no length on the PARM line -- the field is defined by the display-file record format as 6 0 and doubles as the screen time field); CANCOD 2 |
| Start-up (34-42) | OPEN / CHAIN record 1 / CLOSE MENUCTL (control lines); CHAIN MENUPRF by USERID -> INUSR#, or 0 when not found; EXSR INIT |
| INIT (310-343) | school number 0, school name blank + DSC,2 caption, mode 'N'; DATGET -> system date; DATCHG -> XDATE/XCENT (system date with century); DATE10 -> SCDATE (screen date); DAT507 DMY->YMD -> SYSDAT; WSYSYM = SYSDAT / 100 (current YYYYMM) |
| Panel loop (43-246) | EXFMT SCRN1; clear error text; reset field flags; *INKA cancel; *INKB picker; school validation (unless write-protected); month checks; report-flag check; schedule checks; SKIP tag; *INGK accept otherwise loop |
| WRTDTA (255-271) | single-school mode only: mode 'Y' + WSTORE = school, CHAIN WRKDLC and WRITE when absent; school 0 -> mode 'N' |
| CHKSTR (275-306) | school 0 -> caption DSC,2; otherwise CHAIN TBLSTR (miss -> ERR,1); then SGM527 (not 'Y' -> ERR,2); success shows STRNAM |
| Exit (248-250) | ENDPGM tag, SETON LR, RETRN |

### 2.3 SPM155FM.DSPF (105 lines)

One record format `SCRN1`: system control line (CTLCTR, row 1) + program id
'SPM155' + date/time; fixed title 'RIA EI Adj To EI Listing' (row 2 col 20);
School (WTRNAM display + WTRNUM 3Y 0 EDTCDE(Z)); Report Month (WREPYM 6Y 0
EDTCDE(4) + "(YYYYMM)"); "Report(s) Include" / "(X)" with WREP1 and WREP2 and
the green texts "1. Details by School,Student Number" / "2. Summary By School";
Run at Date (WWRUND 8Y 0, EDTWRD DD/MM/YYYY) and Run at Time (WRUNTM 6Y 0,
EDTWRD HH:MM:SS); ERROR (60A, row 21, blink/high intensity); CTLSCR (row 22);
footer "Cmd 01 = Return", "Cmd 02 = Multi School", "Cmd 07 = Accept Selections"
(row 23). File keywords: DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24), PRINT,
CF01, CF02, CF07; record keywords KEEP, BLINK and a leftover record text
"Event performance reporting selection screen" (section 23.5).

---

## 3. Functional Specification

### 3.1 What the module does (business language)

- Requests one or both monthly exam receipt-in-advance adjustment reports for a
  single month.
- Offers three school scopes: all authorised schools / one school / a picked set.
- Validates month, reports, school and schedule before anything is submitted.
- Registers the chosen school(s) in a private work member and hands the member
  name to the batch job `SPM156JQ` (now, or at the booked time).
- Deletes the member again if the user cancels.

### 3.2 Inputs (panel fields)

| Field on screen | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| School | WTRNUM (number) / WTRNAM (name or caption) | 3Y 0 EDTCDE(Z) + 40A display | no | BR-08, BR-09 (V1-V2) |
| Report Month | WREPYM | 6Y 0 EDTCDE(4), hint "(YYYYMM)" | yes | BR-12 to BR-15 (V3-V6) |
| Report 1 / Report 2 | WREP1 / WREP2 | 1A tick box ("X") | at least one | BR-16 (V7) |
| Run at Date | WWRUND | 8Y 0, DD/MM/YYYY | no | BR-18, BR-19 (V8-V9) |
| Run at Time | WRUNTM | 6Y 0, HH:MM:SS | required with a date | BR-20, BR-21 (V10-V12) |

Read-only display items: the program reference, the fixed title, the current
date (SCDATE) and time (TIME), the two control lines (CTLCTR, CTLSCR) and the
error line (ERROR).

### 3.3 Processing (accept path)

On F7 with a clean pass, `WRTDTA` registers the single-school choice (mode 'Y',
`WRKDLC` record written when the school is not already there) or sets mode 'N'
for all-schools; in picker mode the member was already filled by `SST632`. The
return code becomes 'OK'. The controller then resolves the queue (`MENU16`
option 8228), converts the month to text and submits `SPM156JQ` as job
`RIAEI_EI` -- scheduled when a run-at date was given, immediate otherwise --
and finishes with the `MSGJOBQ` confirmation followed by `DLTOVR FILE(*ALL)`.

### 3.4 Outputs

- One `WRKDLC` member holding zero or more school records (or its deletion on
  cancel).
- One submitted batch job `SPM156JQ` (job name `RIAEI_EI`) carrying: the month
  as text, the two report flags, the scope mode, the member name, and optionally
  the scheduled start date and time.
- One confirmation panel naming the submitted job.
- No printed output from this program; both listings come from the batch job.

---

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | "Exam RIA Adj To EI Listing" (S No 663; menu number not in source) | entry |
| Controller | SPM155CL | member lifecycle, option lookup, SBMJOB, cancel cleanup |
| Presentation | SPM155FM.SCRN1 | single panel, KEEP/BLINK, three function keys |
| Application logic | SPM155.RPG | validation + scope registration + return code |
| Shared picker | SST632 (+ SST632FM, not staged) | multi-school selection; clears and fills the member |
| Data access | WRKDLC (write), TBLSTR / MENUPRF / MENUCTL (read) | nothing else is written |
| Services | SGM527, SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE, MENU16, MSGJOBQ, MBRGET, ADDMBR, ZAPMBR | family-wide utilities |
| Configuration | OPTIONS option 8228 (via MENU16) | target batch job queue |
| Batch consumer | SPM156JQ (job name RIAEI_EI) | **NOT STAGED** |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls `SPM155CL`, which gets a member name from `MBRGET`, creates it
   in `WRKDLC` with `ADDMBR` and overrides the file to it.
2. `SPM155` opens the control file for the screen captions, resolves the signed-
   on profile to an internal user number in `MENUPRF`, and runs INIT (defaults,
   system date with century, current system month).
3. The panel loops on `SCRN1`. F1 sets 'KA' and returns. F2 calls `SST632`; when
   schools were selected the school field is write-protected and shows "Multi-
   selected", otherwise the field is released and the mode is reset. Enter runs
   the validation chain -- school (unless write-protected), report month, report
   flags, schedule date and time -- and re-displays on the first failure with one
   message in the error line.
4. F7 runs `WRTDTA` (single-school registration in the member), sets 'OK' and
   returns.
5. The controller either deletes the member (cancel) or resolves the job queue
   from OPTIONS option 8228 and submits `SPM156JQ` as `RIAEI_EI`, scheduled or
   immediate, then shows the confirmation panel and releases the overrides.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu option S663] --> B[SPM155CL controller starts]
  B --> C[MBRGET ADDMBR OVRDBF private WRKDLC member created]
  C --> D[SPM155 MENUCTL captions MENUPRF user INIT]
  D --> E[EXFMT SCRN1]
  E --> F{Key pressed}
  F -->|F1| G[return code KA]
  G --> H[ZAPMBR deletes member DLTOVR no job]
  F -->|F2| I[SST632 picker clears member then writes chosen schools]
  I --> E
  F -->|Enter| J{School month reports schedule all valid}
  J -->|no one message shown| E
  J -->|yes| E
  F -->|F7| K[WRTDTA registers school return code OK]
  K --> L[MENU16 option 8228 resolves job queue]
  L --> M{Run at date returned}
  M -->|zero| N[SBMJOB SPM156JQ RIAEI_EI released now]
  M -->|non zero| O[SBMJOB SPM156JQ with SCDDATE and SCDTIME]
  N --> P[MSGJOBQ confirms RIAEI_EI then DLTOVR FILE ALL]
  O --> P
```

---

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | *INKA (F1) pressed | CANCOD = 'KA', branch to ENDPGM | RPG 49-52 |
| D2 | *INKB (F2) pressed | CALL SST632 (mode flag returned) | RPG 57-59 |
| D3 | picker returned 'Y' | school number zeroed, field write-protected, caption "Multi-selected" | RPG 61-65 |
| D4 | picker returned other than 'Y' | field released, caption "(Blank = all authorised schools)", mode 'N' | RPG 66-70 |
| D5 | school field write-protected | school validation skipped | RPG 74 |
| D6 | school = 0 | caption DSC,2 shown, no existence check | RPG 281-283 |
| D7 | school not found in TBLSTR | ERR,1, flag school field, re-display | RPG 285-289 |
| D8 | SGM527 answer not 'Y' | ERR,2, flag school field, re-display | RPG 295-303 |
| D9 | report month = 0 | ERR,9, flag month, re-display | RPG 78-82 |
| D10 | first-of-month date invalid (SGM525) | ERR,10, flag month, re-display | RPG 97-105 |
| D11 | year outside range (DAT506) | utility message in error line, flag month, re-display | RPG 107-115 |
| D12 | report month > current month | ERR,11, flag month, re-display | RPG 117-121 |
| D13 | neither report flagged 'X' | ERR,3, flag report-1 field, re-display | RPG 123-128 |
| D14 | run-at date and time both zero | skip all schedule checks | RPG 133-138, 239 |
| D15 | time given but date zero | ERR,5, flag date, re-display | RPG 142-145 |
| D16 | date not a real calendar date (DAT505 + IDATE) | ERR,5, flag date, re-display | RPG 148-162 |
| D17 | date year outside range (DAT506) | utility message, flag date, re-display | RPG 166-174 |
| D18 | scheduled date earlier than today | ERR,6, flag date, re-display | RPG 187-198 |
| D19 | date given and time zero | ERR,7, flag time, re-display | RPG 202-206 |
| D20 | time below 0 or above 235959 | ERR,8, flag time, re-display | RPG 208-213 |
| D21 | minutes or seconds above 59 | ERR,8, flag time, re-display | RPG 215-228 |
| D22 | scheduled today and time earlier than now | ERR,8, flag time, re-display | RPG 230-237 |
| D23 | *INGK (F7) | EXSR WRTDTA, CANCOD = 'OK', return | RPG 242-246 |
| D24 | any other key | loop back to EXFMT | RPG 241 |
| D25 | returned CANCOD = 'KA' | controller ZAPMBRs the member, exits | CLP 38-40, 70 |
| D26 | returned run-at date = 0 | controller submits immediately (label SCREEN1) | CLP 53, 63-68 |
| D27 | returned run-at date not 0 | controller submits with SCDDATE/SCDTIME | CLP 54-58 |

Indicator map (program indicators, technical only): 21 school error (report 1
prompting is on 27, see 23.3), 22 multi-school write-protect, 23 report-month
error, 27 report-selection error, 31 run-at-date error, 32 run-at-time error, 97
MENUPRF not found, 99 chain not found. At the top of every pass indicators 21 and
23 are reset by `SETOF 2123` and indicators 25-32 are reset by
`MOVEA '00000000' *IN,25`; indicator 22 deliberately persists across passes.
Function keys: *INKA = F1, *INKB = F2, *INGK = F7 (the screen legend "Cmd 01 /
02 / 07" is the legacy notation for F1 / F2 / F7).

---

## 7. State Transitions

The module keeps no persistent business state. The lifecycle of one invocation
is:

`MEMBER_ALLOCATED` (MBRGET/ADDMBR/OVRDBF) -> `PANEL` (loop: re-prompted on any
failed rule, member optionally filled by the picker) -> either `CANCELLED`
(return code 'KA' -> member `DELETED`, no job) or `ACCEPTED` (member filled in
single-school mode, return code 'OK' -> `JOB_SUBMITTED_IMMEDIATE` or
`JOB_SCHEDULED`, confirmation shown, overrides released).

After acceptance the member is left in place; its end state is decided by the
batch job, and the state after the batch job runs is "Unable to determine from
source code." Indicators are the only intra-session state and are reset every
pass except the multi-school write-protect flag.

## 8. Business Rules

# Exam RIA Adj To EI Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S663 | Primary Program: SPM155 | Controller: SPM155CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Exam RIA Adj
To EI Listing** module (menu option S663). The module is the request panel for a
pair of examination receipting reports: the user chooses the report month, which
of the two reports to produce, which schools the run should cover, and
(optionally) a future run date and time. On acceptance the controller
`SPM155CL` submits the batch report job **SPM156JQ** (job name `RIAEI_EI`) --
immediately, or booked for the scheduled date and time.

The listing content itself is produced inside SPM156JQ, whose source is **not
staged**: for that half of the module this document states "Unable to determine
from source code." What this module does govern, and what is documented here in
full, is the selection behaviour, the validation rules, the school-scope
registration, and the job-submission contract.

Source abbreviations: the module name and the on-screen title use "RIA" and
"EI". The staged source never expands either abbreviation. Given that the
sibling module S652 is named "Exam Receipt In Advance Listing" and submits its
batch job under the job name EXM_RIA, "RIA" is read in this document as an
abbreviation for receipt in advance -- stated as an inference, not a source
fact. "EI" is not established anywhere in the staged source: Unable to
determine from source code.

Content is derived strictly from the staged source:

- `SPM155CL.CLP` (controller, 72 lines)
- `SPM155.RPG` (selection panel, 360 lines)
- `SPM155FM.DSPF` (display file, 105 lines, one record format: SCRN1)
- `SST632.RPG` (staged shared multi-school picker, used on the F2 path)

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

Examination fees are receipted in advance and later adjusted into the examin-
ation income line; this module is how a user asks the system to produce the
listings that support that adjustment for one month. Two report variants are
offered, both selectable on one screen (source: panel labels, DSPF lines 73-77):

- **Report 1 -- Details by School,Student Number**: the individual adjustment
  lines, one per school and student number.
- **Report 2 -- Summary By School**: the per-school summary.

Both variants are produced by a single batch job: `SPM156JQ`, submitted under
job name `RIAEI_EI`. That job receives the report month, the two report flags,
the school-scope mode flag and the name of a work member that lists the chosen
schools. The exact content, sort order, totals and print layout of either
report: Unable to determine from source code (SPM156JQ is not staged).

The interactive panel is a single green-screen form (title "RIA EI Adj To EI
Listing", DSPF line 102). It shows the signed-on user's school field (blank =
all authorised schools, a 3-digit school number, or a multi-selection opened
with F2), the report month in YYYYMM form (never in the future), the two report
checkboxes, and the schedule fields (Run at Date DD/MM/YYYY, Run at Time
HH:MM:SS). F1 returns without doing anything, F2 opens the shared multi-school
picker, F7 accepts the selection and releases the job.

## 2. How to Access This Module

The module is the menu entry "Exam RIA Adj To EI Listing" (S No 663 in the
module reference; the menu number and menu file are not carried in the program
source -- Unable to determine from source code.). The menu calls the controller
`SPM155CL`, which first prepares a fresh, private member of the pending-jobs
work file `WRKDLC` and then runs the selection panel `SPM155`.

**No authorization call at all.** `SPM155CL` contains no call to `SGM580`, no
call to `GETUSR`, and no program-name (PRGNM) / user-group (USRGRP) / minimum-
level (MINLVL) authorization parameters of any kind. This is a deviation from
the family standard (compare S651/SPM798, whose controller calls SGM580 with
user group SCH and minimum level 1). Entry is therefore guarded only by menu
presentation and IBM i object authority; school-level control happens inside
the panel (section 9).

## 3. User Stories

Summarised here; the full stories with acceptance criteria are in the User
Stories document and are embedded verbatim in the Complete Functional
Specification (section 9):

- **US-01** As a finance/exam administration user, I want to request the
  monthly exam receipt-in-advance adjustment listing for one month.
- **US-02** As a finance/exam administration user, I want to choose whether the
  job produces the detail listing, the by-school summary, or both.
- **US-03** As a finance/exam administration user, I want to choose which
  schools the listing covers: one school, a picked set, or all schools I am
  authorised for.
- **US-04** As a finance/exam administration user, I want to run the job now or
  book it for a specific future date and time.
- **US-05** As a school administrator, I must not be able to request listings
  for schools I am not authorised to see.
- **US-06** As any user, if I change my mind I want to cancel and leave nothing
  behind.
- **US-07** As a finance/exam administration user, I want confirmation that my
  job has actually been queued, and to know which job it is.

## 4. Business Rules

### BR-01 -- Every invocation gets its own private work member
Before the panel is even opened, the controller obtains a new member name
(`MBRGET`), creates that member in the pending-jobs file `WRKDLC` (`ADDMBR`)
and overrides `WRKDLC` to that member for the whole job step, so the panel and
the school picker read and write only that member
(SPM155CL.CLP lines 31-33).

### BR-02 -- The panel parameter set is the whole hand-off
`SPM155` is called with exactly seven parameters: report month (6-digit
numeric, YYYYMM), report-1 flag, report-2 flag, the multi-school flag, run-at
date (6-digit numeric), run-at time, and a cancel/accept code that comes back as
'KA' (cancelled), 'OK' (accepted) or blanks (SPM155CL.CLP lines 35-36; SPM155.RPG
*ENTRY PLIST lines 25-32).

### BR-03 -- The controller performs no authorization check
There is no `SGM580` call, no `GETUSR` call and no program-name/user-group/
minimum-level check anywhere in `SPM155CL` (whole file, lines 9-72). The
controller's only gatekeeping is that it must be the program that creates the
work member before the panel runs (SPM155CL.CLP lines 31-33).

### BR-04 -- The panel never writes anything unless it is accepted
Every validation failure returns to the screen without writing a school record
and without submitting a job; only the F7 accept path reaches the write
subroutine and the 'OK' return code (SPM155.RPG lines 78-237 for the failure
exits, 241-246 for the accept path).

### BR-05 -- F1 cancels; the controller then deletes the member
F1 (Cmd 01) sets the cancel code 'KA' and returns immediately; the controller
sees 'KA', jumps straight to its cleanup label and calls `ZAPMBR` to remove the
member, then releases the file override. No job is submitted (SPM155.RPG lines
49-52; SPM155CL.CLP lines 38-40, 70-72).

### BR-06 -- F7 accepts, registers the chosen school and releases the job
On F7 (Cmd 07) the panel runs its registration step: in single-school mode a
non-zero school number sets the multi-school flag to 'Y', copies the school into
the work-record store field and writes a `WRKDLC` record only when that school
is not already registered in the member; a zero (blank) school sets the flag to
'N'. The return code becomes 'OK' and the program ends. In multi-school mode the
records were already written by the picker, so the panel writes nothing
(SPM155.RPG lines 241-246, 255-271).

### BR-07 -- The signed-on user must exist in the user master, and a miss is silent
The panel looks the signed-on user profile (taken from the job) up in the user
master `MENUPRF` and keeps the internal user number; if the user is not
registered the number silently becomes 0 -- no message is issued. Because the
school-authority service is called with that number, an unregistered user can
never pass a school check and only ever sees the "does not exist" / "not
authorised" texts (SPM155.RPG lines 18-19, 38-40; see section 11).

### BR-08 -- School scope has exactly three modes
(a) **Blank school** -- all schools the user is authorised for; the screen shows
the caption "(Blank = all authorised schools)" and the accepted run carries mode
'N' (SPM155.RPG INIT lines 311-315, CHKSTR line 282-283, WRTDTA lines 267-269).
(b) **A 3-digit school number** -- validated by BR-09.
(c) **A multi-selection** -- F2 (Cmd 02) opens the shared picker `SST632`; when
at least one school was selected the school field is write-protected and shows
the caption "Multi-selected"; when nothing was selected the field is released
again and the mode is reset to 'N' (SPM155.RPG lines 57-71).

### BR-09 -- A typed school must exist in the school table and must be authorised
When a school number is typed (and the panel is not in multi-school mode), the
number is looked up in the school table `TBLSTR`; a miss gives the error
"School selected does not exist." A hit then calls the shared authority service
`SGM527` with (internal user number, school number), and any answer other than
'Y' gives "You are not authorised to access this school." In both cases the
school field is flagged and the panel re-displays. On success the school name is
shown next to the number (SPM155.RPG CHKSTR, lines 275-306).

### BR-10 -- The multi-school picker owns the member contents
`SST632` lists the schools the user may select, checks each candidate with the
same authority service, clears the work member when the picker is entered and
then writes one record per selected school. Re-entering the picker therefore
resets any earlier selection (SST632.RPG CLRFLE and WRTFLE sections; SPM155.RPG
lines 57-60).

### BR-11 -- School scope is not re-checked in multi-school mode
While the picker mode is active the panel skips its own school validation
entirely -- the validation step is conditional on the school field not being
write-protected. All school control in that mode comes from what the picker
wrote into the member (SPM155.RPG line 74).

### BR-12 -- Report month is mandatory
A zero (blank) report month is rejected with "Report month must not be blank !"
and the month field is flagged (SPM155.RPG lines 78-82).

### BR-13 -- Report month must describe a real month
The YYYYMM value is turned into the first day of that month (day 01 is
supplied), converted to day-month-year form and handed to the shared date
validity service; a bad month (for example month 13) is rejected with
"Report month must be in YYYYMM format." (SPM155.RPG lines 83-105).

### BR-14 -- Report month must be within the supported year range
The same date is then range-checked by the shared year-range service, which
supplies its own message text that is displayed verbatim in the error line
(SPM155.RPG lines 107-115).

### BR-15 -- Report month can never be in the future
The current system year/month is derived once at start-up; a report month
greater than it is rejected with "Report month must be <= system month." The
current month itself is allowed (the test is strictly greater than)
(SPM155.RPG lines 117-121; system month built in INIT, lines 335-342).

### BR-16 -- At least one of the two reports must be ticked
Neither Report 1 nor Report 2 ticked with 'X' is rejected with "At least one
report must be selected." Both may be ticked together; the source imposes no
restriction on the combination. Note: the test only requires that at least one
box contains 'X', so a stray letter in the other box is not challenged and is
forwarded to the batch job as a report flag -- the message "Please use 'X'
only" that exists in the message list can never appear (SPM155.RPG lines
123-128; message list lines 349-360).

### BR-17 -- Scheduling is optional and both fields blank means run now
When both Run at Date and Run at Time are zero, all schedule validation is
skipped and the controller submits the job immediately; anything else is
validated first (SPM155.RPG lines 130-138, 239; SPM155CL.CLP lines 53, 63-68).

### BR-18 -- Run at date must be a real, supported date
If a time was entered but the date is zero, the date is rejected as "Invalid
Run at Date entered." Otherwise the 8-digit screen date (DD/MM/YYYY) is split
into century and date by the shared service, calendar-checked (else the same
"Invalid Run at Date entered." message) and year-range-checked by the year-range
service, whose message text is displayed verbatim (SPM155.RPG lines 142-174).

### BR-19 -- Run at date cannot be in the past
The converted scheduled date is compared with today (derived once at start-up):
an earlier date -- including an earlier century -- is rejected with "Run at Date
cannot be before Current Date." Today itself is accepted (strict less-than)
(SPM155.RPG lines 176-199).

### BR-20 -- Run at time is required whenever a date was given
A zero time together with a date is rejected with "Run at Time can only be 0 if
the Run at Date is blank." (SPM155.RPG lines 202-206).

### BR-21 -- Run at time must be a real clock time, and not already past
A time below zero or above 235959, or with a minute or second component above
59, is rejected with "Invalid Run at Time entered." When the scheduled date is
today, a time earlier than the current system time is rejected with the same
message; a time equal to "now" is accepted (SPM155.RPG lines 208-237).

### BR-22 -- The accepted run becomes one batch job on the configured job queue
After a clean accept the controller reads system option 8228 through the shared
option-lookup service to obtain the target job queue name, converts the report
month to character, and submits `CALL PGM(SPM156JQ)` with (month as character,
report-1 flag, report-2 flag, mode flag, member name) under job name
`RIAEI_EI` on that queue (SPM155CL.CLP lines 44-58, 63-66). What the option-8228
value means beyond "the job queue used by this family of listing controllers"
is maintained outside this module's source (the same option number is used by
the great majority of the staged listing controllers).

### BR-23 -- Scheduled runs use the job scheduler; unscheduled runs start at once
If the panel returned a run-at date the controller submits the same job with
`SCDDATE`/`SCDTIME` set from that date and time; if the run-at date is zero it
submits without schedule attributes, so the job is released for immediate
processing. Both paths end with the shared job-queue confirmation panel
(SPM155CL.CLP lines 53-61 and 63-68).

### BR-24 -- The batch job receives the member name, not the school data
`SPM156JQ` is passed only the member name; it is expected to read the `WRKDLC`
member itself for the selected schools. Whether and how it filters by the
requesting user's authority: Unable to determine from source code
(SPM155CL.CLP lines 56-58, 63-66).

### BR-25 -- Only a cancelled run cleans the member up
The member is created before the panel runs and is deleted only on the cancel
('KA') return. An accepted run leaves the member in place for the batch job;
cleanup after the job runs is not performed by any staged source for this
module (SPM155CL.CLP lines 31-33, 70).

### BR-26 -- Screen identity comes from shared tables, the title is fixed text
The two control lines at the top and bottom of the panel are filled from the
single control record of `MENUCTL`; the school captions come from the panel's
own caption list (DSC,2 "(Blank = all authorised schools)" and DSC,3 "Multi-
selected"); the panel title "RIA EI Adj To EI Listing" and the program
reference "SPM155" are fixed text in the screen definition
(SPM155.RPG lines 34-36, 65, 68, 283, 313; SPM155FM.DSPF lines 16-20, 102-105).

### BR-27 -- Function keys are exactly F1, F2 and F7
The screen enables only CF01, CF02 and CF07 and the panel tests only those three
function-key indicators. The legacy "Cmd 01 / 02 / 07" legend printed at the
bottom of the screen maps to F1 = Return, F2 = Multi School, F7 = Accept
Selections (Cmd nn = Fn, no letter O) (SPM155FM.DSPF lines 9-11, 35-38, 63;
SPM155.RPG lines 48-52, 54-57, 241-246).

### BR-28 -- Errors are shown one at a time on a single error line
Each failed check writes one message into the 60-character error line at row 21
(blinking, high intensity), flags the offending field for prompting, and returns
to the screen; at the top of every pass the field-flagging for the school, the
month and indicators 25-32 is cleared, so only the current failure is shown.
The multi-school write-protect flag deliberately survives across passes
(SPM155.RPG lines 45-47; SPM155FM.DSPF lines 32-33, 46-99).

## 5. Process Flow

1. Menu option S663 calls `SPM155CL`: a new `WRKDLC` member is obtained from
   `MBRGET`, created by `ADDMBR`, and overridden for the job step.
2. `SPM155` starts: control lines read from `MENUCTL`, internal user number from
   `MENUPRF`, then INIT (defaults, system date, current system month).
3. Panel loop on SCRN1: F1 cancels; F2 opens the `SST632` picker; Enter
   validates the school (school table plus authority service), the report month
   (mandatory, real, in range, not future), the report checkboxes and the
   schedule fields; F7 accepts.
4. Accept: register the single school in the member (single-school mode only),
   return code 'OK'.
5. Controller: 'KA' -> delete member and exit; otherwise resolve the job queue
   from option 8228 and submit `SPM156JQ` as job `RIAEI_EI` -- immediately, or
   with the scheduled start date/time -- then show the job-queue confirmation.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu S663 Exam RIA Adj To EI Listing] --> B[Controller SPM155CL]
  B --> C[MBRGET and ADDMBR create private WRKDLC member]
  C --> D[Selection panel SPM155]
  D --> E{Key pressed}
  E -->|F1 return| F[Return code KA]
  F --> G[ZAPMBR deletes member no job submitted]
  E -->|F2 multi school| H[SST632 picker clears then writes chosen schools to member]
  H --> D
  E -->|Enter| I{School month reports and schedule valid}
  I -->|no show one message| D
  I -->|yes re-display| D
  E -->|F7 accept| J[Register school in WRKDLC return code OK]
  J --> K[Read option 8228 to get target job queue]
  K --> L{Run at date entered}
  L -->|no| M[Submit SPM156JQ immediately]
  L -->|yes| N[Submit SPM156JQ scheduled with date and time]
  M --> O[Confirm job RIAEI_EI queued then release overrides]
  N --> O
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / field flagged |
|---|---|---|---|
| V1 | School number | must exist in the school table | ERR,1 / school field |
| V2 | School number | authority service must answer Y | ERR,2 / school field |
| V3 | Report month | required | ERR,9 / month field |
| V4 | Report month | must form a real month (day 01 assumed) | ERR,10 / month field |
| V5 | Report month | year must be within the supported range | utility message / month field |
| V6 | Report month | must not be later than the current month | ERR,11 / month field |
| V7 | Reports | at least one of the two ticked with X | ERR,3 / report field 1 only (see 11.4) |
| V8 | Run at date | required if a time was entered; must be a real, supported date | ERR,5 or utility message / date field |
| V9 | Run at date | must not be before today (today allowed) | ERR,6 / date field |
| V10 | Run at time | required when a date was entered | ERR,7 / time field |
| V11 | Run at time | between 000001 and 235959; minutes and seconds at most 59 | ERR,8 / time field |
| V12 | Run at time today | must not be earlier than the current system time | ERR,8 / time field |

All twelve rules are enforced before the accept path can be reached; none of
them is enforced again when the job actually runs.

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Pending-job work file | WRKDLC (multi-member) | One private member per invocation; one record per selected school (only the store/school number is set) |
| School master / user-school list | TBLSTR | Existence check and school name display; the staged record format is keyed on school number alone |
| School access authority | SCHUAL (through the authority service SGM527) | Y/N answer for "may this user see this school" |
| User master | MENUPRF | Internal user number for the signed-on profile |
| Menu control | MENUCTL | Screen header and footer control lines (single record) |
| System options | OPTIONS (read through MENU16) | Option 8228 names the target job queue |
| Member-name sequence | MBRROLL (through MBRGET) | Hands out the next work-member name |
| Report job request | no physical file -- parameter set | Month, two report flags, mode flag, member name, schedule |
| Screen file | SPM155FM | SCRN1 |
| Exam receipt / exam income data | Unable to determine from source code | Read and listed by the batch job SPM156JQ (not staged) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SPM156JQ (job name RIAEI_EI) | Out (SBMJOB) | The batch report job; source not staged |
| SST632 | Out (CALL, F2) | Multi-school picker; clears and fills the work member |
| SGM527 | Out (CALL) | School-authority check, returns Y/N |
| SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE | Out (CALL) | Date format, calendar and year-range services |
| MBRGET, ADDMBR, ZAPMBR | Out (CALL, via controller) | Work-member allocate / create / delete |
| MENU16 (OPTIONS option 8228) | Out (CALL, via controller) | Resolve the target job queue |
| MSGJOBQ | Out (CALL, via controller) | Show the "job submitted" confirmation for RIAEI_EI |

## 9. Security and Authorization

- **No entry-level check.** The controller calls neither `SGM580` nor `GETUSR`,
  and passes no program name, user group or minimum access level anywhere
  (BR-03). The effective gate for opening the module is menu presentation plus
  IBM i object authority on the controller, the panel, the screen file and
  `WRKDLC`.
- **School-level control is inside the panel.** A typed school must exist in the
  school table and must be answered 'Y' by the shared authority service `SGM527`
  for the caller's internal user number (BR-09). In picker mode `SST632` applies
  the same authority service before any school can be selected.
- **All-schools mode is not filtered here.** A blank school (mode 'N') is passed
  straight to the batch job; no per-school filtering happens in this module.
  Whether `SPM156JQ` restricts the listing to the requester's authorised
  schools: Unable to determine from source code.
- **Identity depends on a user-master row.** An unregistered profile silently
  gets internal user number 0, which cannot pass any school check (BR-07).
- **Calling the panel directly is unsafe by design.** `SPM155` relies on the
  controller having created and overridden the `WRKDLC` member; calling it
  without `SPM155CL` leaves it writing into the default member of `WRKDLC`.

## 10. Error Messages

Eleven messages are defined in the panel's message list (source lines 349-360);
the list is declared for 13 entries, so positions 12 and 13 are blank.

| Ref | Text (verbatim) |
|---|---|
| ERR,1 | School selected does not exist. |
| ERR,2 | You are not authorised to access this school. |
| ERR,3 | At least one report must be selected. |
| ERR,4 | Please use 'X' only (defined, never triggered -- see 11.4) |
| ERR,5 | Invalid Run at Date entered. |
| ERR,6 | Run at Date cannot be before Current Date. |
| ERR,7 | Run at Time can only be 0 if the Run at Date is blank. |
| ERR,8 | Invalid Run at Time entered. |
| ERR,9 | Report month must not be blank ! |
| ERR,10 | Report month must be in YYYYMM format. |
| ERR,11 | Report month must be <= system month. |

Two shared services place their own text in the same error line: the year-range
service (`DAT506`, 34-character message) for both the report month and the run-
at date. Captions used next to the school field: "(Blank = all)" (defined but
never used) and "(Blank = all authorised schools)" / "Multi-selected".

## 11. Known Gaps and Business Risks

1. **SPM156JQ is not staged.** Report content, layout, totals, the underlying
   exam receipt/income files, and any school filtering inside the job cannot be
   documented: Unable to determine from source code. This is the single largest
   gap for this module.
2. **No entry authorization call** (BR-03): anyone who can reach the menu, or
   who can call `SPM155CL` directly, can queue the listing job.
3. **Unregistered user is misdiagnosed** (BR-07): a missing `MENUPRF` row
   produces "School selected does not exist." rather than a user-registration
   message.
4. **Checkbox domain is not enforced** (BR-16): the test only fails when
   neither box contains 'X', so a stray letter in one box is accepted as long as
   the other box holds 'X', and that letter is forwarded to the batch job as a
   report flag; the ERR,4 "use 'X' only" text is dead.
5. **The key list declared for the school check is not used.** The panel defines
   a two-field key list (internal user number + school number) but the actual
   look-up passes only the school number, and the staged `TBLSTR` record format
   is keyed on school number alone. "Does the school exist" and "may this user
   see it" are therefore two separate checks, the second one entirely dependent
   on `SGM527` (SPM155.RPG lines 277-279 vs line 285).
6. **Second report checkbox never highlights.** The screen prompts report 1 on
   one field flag and report 2 on a different flag, but the panel only ever sets
   the first one, so a missing report selection highlights only Report 1
   (SPM155.RPG line 125; SPM155FM.DSPF lines 65-68, 78-81).
7. **Accepted runs leave the member behind** (BR-25). Nothing in the staged
   source deletes an accepted run's member, so orphan members accumulate unless
   the (unstaged) batch job cleans them up.
8. **No monitor in the controller.** If `SBMJOB` or any step after member
   creation fails, the controller escapes without deleting the member.
9. **Job-queue name is truncated.** The option value is a 10-character field but
   the controller stores it in an 8-character variable before using it as the
   job queue name (SPM155CL.CLP lines 23, 50).
10. **Copy-paste residue on the screen**: the record text still says "Event
    performance reporting selection screen", which does not describe this
    module (SPM155FM.DSPF lines 16-17).
11. **The abbreviation "EI" is not defined in the source**; the business
    definition of what is being adjusted into "EI" must come from the business
    owners (see About This Document).

## 12. Considerations for Modernisation

- Replace the `WRKDLC` member-as-handoff (plus `MBRGET`/`ADDMBR`/`ZAPMBR` and
  the name-sequence file) with a parameter table or a direct request record
  keyed by request id; the school list is the only payload that needs
  persisting.
- Add a real entry authorization step (SGM580-equivalent) and a distinct
  "user not registered in the user master" message (BR-03, BR-07).
- Enforce the checkbox domain ('X' or blank) and wire ERR,4 or delete it; align
  the report-2 prompting flag so both checkboxes behave the same way (11.4,
  11.6).
- Move the twelve validation rules to a shared schedule/request validator: they
  are the same rule set used by the sibling listing controllers of this family
  (the corresponding block in SPM122 is identical line for line), which makes
  them a single reusable component rather than roughly a hundred copied lines
  in every controller.
- Map scheduling 1:1 onto a modern job scheduler (submit-now vs cron-style
  one-off), and replace the option-8228 job-queue lookup with configuration.
- Recover or rewrite `SPM156JQ` first: without it the module has no documented
  output, and the RIA-to-EI business rule set is unverifiable.

## 13. Modification History

| Date | Change |
|---|---|
| 2026-12-20 | Initial reverse-engineered document generated from staged sources: SPM155CL.CLP (72 lines), SPM155.RPG (360 lines: 82 column-7 full-comment lines, 0 column-7 modification-comment lines), SPM155FM.DSPF (105 lines), plus staged SST632.RPG / SGM527.rpg / TBLSTR.pf / WRKDLC.pf / MENUPRF.pf / MENUCTL.pf. Header comment lines 1-7 and 17 of SPM155.RPG carry non-printable bytes in the sequence area (column 5); those lines are column-7 '*' comments and every line with a blank column 7 was parsed as active code. |

---

## 9. User Stories

# Exam RIA Adj To EI Listing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes what the **Exam RIA Adj To EI Listing** module (menu
option S663, controller SPM155CL, panel SPM155) delivers for the people who use
it. Stories are written in plain business language and grouped by theme so that
business owners, testers and receiving analysts can review them without reading
AS/400 source.

Every story follows the pattern: As a [role], I want to [do something], so that
[business outcome]. Acceptance criteria state what must be observably true, and
every criterion is traceable to the staged source. Where the staged source
cannot prove a behaviour -- in particular anything about the batch report job
SPM156JQ, which is not staged -- the criterion says exactly: "Unable to
determine from source code."

Roles used in this document:

- **finance/exam administration user** -- the user who prepares the month-end
  examination receipting paperwork and requests the listings;
- **school administrator** -- a user whose view is limited to the schools they
  are authorised for.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam RIA Adj To EI Listing (S663) |
| Menu text | Exam RIA Adj To EI Listing |
| Primary Program | SPM155 (OPM RPG selection panel) |
| Controller | SPM155CL (CLP, 72 lines) |
| Screen file | SPM155FM (record format SCRN1) |
| Batch report job | SPM156JQ, submitted as job name RIAEI_EI -- **source not staged** |
| Menu | Music School Administration (menu number not carried in source) |
| Business Area | Examinations -- receipt in advance adjusted to examination income |
| Access control at entry | None in program source (no SGM580 / GETUSR call) -- menu and object authority only |
| Document Standard | Business View v2 |
| Version | 2.0 (December 2026) |
| Source Files | SPM155CL.CLP, SPM155.RPG, SPM155FM.DSPF (staged); SST632.RPG, SGM527.rpg (shared, staged) |

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Requesting the listing | US-01, US-02 | Month and report choice |
| E2 -- School scope | US-03 | One school, a picked set, or all authorised schools |
| E3 -- Scheduling | US-04 | Run now or book the batch job for later |
| E4 -- Trust and safety | US-05, US-06 | Authority boundaries and a clean cancel |
| E5 -- Hand-off to the batch job | US-07 | The job is queued, announced and handed the selection |

---

## How to Access This Module

The module is reached as the menu entry "Exam RIA Adj To EI Listing" (S No 663;
the menu number and menu file are not carried in the program source). The menu
calls the controller `SPM155CL`.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Exam RIA Adj To EI Listing (S663; option number not confirmed from source) | SPM155CL |

There is **no program-level authorization check** on the way in: the controller
calls neither the school-user check (SGM580) nor the group/user check (GETUSR).
Access therefore depends on the menu presenting the option and on IBM i object
authority.

---

## Epic E1 -- Requesting the listing

---

### US-01 -- Request the monthly exam RIA-adjustment listing

**As a** finance/exam administration user,
**I want to** open the "RIA EI Adj To EI Listing" panel and give it the month
the listing should cover,
**so that** I can prepare the month-end examination receipt-in-advance
adjustment paperwork for exactly one period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module, then a fresh private work area (a member of the
  pending-jobs file) is created for my request before the panel appears, and my
  request never reads another user's pending request (BR-01).
- Given the panel appears, then it shows the program reference "SPM155", the
  title "RIA EI Adj To EI Listing", today's date and the current time, an empty
  School field captioned "(Blank = all authorised schools)", an empty Report
  Month field with the format hint "(YYYYMM)", the two unticked report options,
  and empty Run at Date / Run at Time fields (BR-26).
- Given I leave Report Month empty, then "Report month must not be blank !" is
  shown and the month field is flagged; nothing is submitted (BR-12).
- Given I enter a month that is not a real month (for example 202413), then
  "Report month must be in YYYYMM format." is shown (BR-13).
- Given I enter a year outside the range the year-range service accepts, then
  the service's own message is shown in the error line (BR-14).
- Given I enter a month later than the current month, then "Report month must be
  <= system month." is shown; the current month itself is accepted (BR-15).
- Given the month is valid and I accept, then the month travels to the batch job
  as the reporting period and nothing else about the period is recalculated by
  the job from this module's side (BR-22).

**Business Rules Covered:** BR-01, BR-12, BR-13, BR-14, BR-15, BR-26

#### User Interface

Panel row 5 "School........:" with the school number and name; row 7 "Report
Month..:" with "(YYYYMM)"; rows 10-12 "Report(s) Include" with "(X)"; rows 15
and 17 the schedule fields; row 21 the single error line; row 22 the system
control line; row 23 the command legend.

---

### US-02 -- Choose which reports the job produces

**As a** finance/exam administration user,
**I want to** tick the detail listing, the by-school summary, or both,
**so that** one request produces exactly the paperwork I need.

**Priority:** P0 -- Must Have | **Confidence:** High (what each report actually
contains is not verifiable -- see US-07)

#### Acceptance Criteria

- Given the panel offers exactly two options -- "1. Details by School,Student
  Number" and "2. Summary By School" -- then each is a one-character tick box
  next to an "(X)" heading (BR-26).
- Given I tick neither box and accept, then "At least one report must be
  selected." is shown and I stay on the panel (BR-16).
- Given I tick one box, then the request carries that report flag and the other
  flag unchanged (BR-02).
- Given I tick both boxes, then both flags are sent; the source imposes no
  restriction on combining them (BR-16).
- Given I type a stray character (for example 'Q') in one box while the other
  box holds 'X', then the request is still accepted and that character is
  forwarded to the batch job as a report flag -- the defined message "Please use
  'X' only" is never shown (BR-16, known gap 11.4).
- Given the job runs and produces the two listings, then the content, sort
  order, totals and layout of "Details by School,Student Number" and "Summary By
  School": Unable to determine from source code (SPM156JQ is not staged).

**Business Rules Covered:** BR-02, BR-16, BR-22

---

## Epic E2 -- School scope

---

### US-03 -- Decide which schools the listing covers

**As a** finance/exam administration user,
**I want to** point the listing at one school, at a set of schools I pick from a
list, or at every school I am authorised for,
**so that** the run matches the way my month-end paperwork is organised.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the School field empty, then the field is captioned "(Blank =
  all authorised schools)" and the accepted request is marked as the all-schools
  mode; no school record is written for me (BR-08a, BR-06).
- Given I type a 3-digit school number that is not in the school table, then
  "School selected does not exist." is shown and the field is flagged (BR-09).
- Given I type a school that exists but that I am not authorised for, then "You
  are not authorised to access this school." is shown and the field is flagged
  (BR-09).
- Given I type a school I am authorised for, then its name appears beside the
  number and, on accept, one record for that school is written into my private
  work area -- once only, even if I accept twice in the same session (BR-06,
  BR-09).
- Given I press F2 (Cmd 02), then the shared multi-school picker opens; when I
  come back having selected at least one school, the School field is locked and
  reads "Multi-selected" and the school entries in my work area are the ones the
  picker wrote (BR-08c, BR-10).
- Given I press F2 but select nothing, then the School field is released again
  and the request reverts to the all-schools/typed-school behaviour (BR-08c).
- Given I re-enter the picker, then my earlier picks are cleared and replaced by
  the new selection (BR-10).
- Given the picker mode is active, then the panel does not re-check the School
  field on Enter -- school control comes only from what the picker wrote
  (BR-11).
- Given the accepted request is the all-schools mode, then whether the batch job
  limits the listing to the schools I am authorised for: Unable to determine
  from source code.

**Business Rules Covered:** BR-06, BR-08, BR-09, BR-10, BR-11

#### User Interface

Row 5: "School........:" with a 3-digit zero-suppressed number field, a 40-
character school name/caption beside it (pink, underlined when editable, hidden
and protected in picker mode), and the command legend "Cmd 02 = Multi School" at
row 23.

---

## Epic E3 -- Scheduling

---

### US-04 -- Run now or book the job for later

**As a** finance/exam administration user,
**I want to** either release the listing job immediately or book it for a chosen
date and time,
**so that** the run happens when it suits the month-end close and not when I
happen to fill in the panel.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time empty, then no schedule
  validation runs and, on accept, the job is released to the queue for immediate
  processing (BR-17).
- Given I give a time but no date, then "Invalid Run at Date entered." is shown
  and the date field is flagged (BR-18).
- Given I give a date that is not a real calendar date, then "Invalid Run at
  Date entered." is shown; given the year is outside the supported range, then
  the year-range service's own message is shown (BR-18).
- Given I give today's date, then it is accepted; given I give any earlier date,
  then "Run at Date cannot be before Current Date." is shown (BR-19).
- Given I give a date but leave the time at zero, then "Run at Time can only be
  0 if the Run at Date is blank." is shown and the time field is flagged
  (BR-20).
- Given I give a time above 23:59:59, or with a minute or second above 59, then
  "Invalid Run at Time entered." is shown (BR-21).
- Given the date is today and the time is earlier than the current system time,
  then "Invalid Run at Time entered." is shown; a time equal to now is accepted
  (BR-21).
- Given a valid date and time and I accept, then the job is booked with that
  start date and start time instead of running at once (BR-23).

**Business Rules Covered:** BR-17, BR-18, BR-19, BR-20, BR-21, BR-23

#### User Interface

Row 15 "Run at Date.......:" with an 8-digit DD/MM/YYYY field and the format
hint "(DD/MM/YYYY)"; row 17 "Run at Time.......:" with a 6-digit HH:MM:SS field
and the hint "(HH:MM:SS)". Both fields are blank on entry -- unlike some
siblings in this family the date is not pre-filled with today.

---

## Epic E4 -- Trust and safety

---

### US-05 -- Stay inside my school authority

**As a** school administrator,
**I want to** be unable to request a listing for a school I am not responsible
for,
**so that** financial listings for other schools are not produced on my user
profile.

**Priority:** P0 -- Must Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I type a school number, then my internal user number (taken from my
  sign-on through the user master) is sent with the school number to the shared
  school-authority service, and anything other than an explicit approval is
  rejected with "You are not authorised to access this school." (BR-09).
- Given I pick schools in the multi-school picker, then the picker applies the
  same authority service to every candidate school before it can be selected
  (BR-10).
- Given my user profile is not registered in the user master, then my internal
  user number silently becomes zero, no school can ever pass, and the message I
  see blames the school instead of my registration (BR-07, known gap 11.3).
- Given the listing is requested for all authorised schools, then this module
  applies no per-school filter; any filtering inside the batch job: Unable to
  determine from source code (BR-24).
- Given there is no entry authorization call in this module's controller, then
  opening the panel itself is controlled only by menu presentation and object
  authority (BR-03, known gap 11.2).

**Business Rules Covered:** BR-03, BR-07, BR-09, BR-10, BR-24

---

### US-06 -- Cancel cleanly

**As a** user of this module,
**I want to** press the return key and abandon my request,
**so that** a change of mind leaves no job queued and no leftover request
behind.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press F1 (Cmd 01) at any time on the panel, then the panel closes
  immediately, the request is marked cancelled, and no report job is submitted
  (BR-05).
- Given I cancel, then the private work area created for me when I opened the
  module is deleted again, and the file override for the session is released
  (BR-05).
- Given I press F2 and then F1, then the picker's own rules decide what is in
  the member at that moment, but the member is deleted on the cancel path in any
  case (BR-05, BR-10).
- Given the panel was left by an error/escape rather than by F1 or F7, then the
  member is not deleted by this module -- no monitor exists on that path (known
  gap 11.8).

**Business Rules Covered:** BR-01, BR-05, BR-25

---

## Epic E5 -- Hand-off to the batch job

---

### US-07 -- See the job queued and know what happens next

**As a** finance/exam administration user,
**I want to** be told that my accepted request became a real batch job,
**so that** I know the listing is coming and which job name to look for on the
queue.

**Priority:** P0 -- Must Have | **Confidence:** Low -- the report program
SPM156JQ is not staged, so nothing about the report output is verifiable

#### Acceptance Criteria

- Given the panel returned an accepted request, then the controller looks up the
  configured job queue from system option 8228 through the shared option service
  and submits the listing program `SPM156JQ` on that queue under the job name
  `RIAEI_EI` (BR-22).
- Given the job is submitted, then the shared job-queue confirmation panel is
  shown naming job `RIAEI_EI`, and the session's file overrides are released
  (BR-23).
- Given the job is submitted, then it carries the month (as text), the two
  report flags, the school-scope mode flag and the name of my private work
  member -- it does not carry the school list itself (BR-02, BR-24).
- Given I scheduled the run, then the job is booked with my start date and start
  time; given I did not, then it is released immediately (BR-23).
- Given the job runs, then the listing content, the files it reads, its layout
  and its print output: Unable to determine from source code.
- Given the job completes, then the private work member is not deleted by this
  module; whether the batch job removes it: Unable to determine from source
  code (BR-25, known gap 11.7).

**Business Rules Covered:** BR-02, BR-22, BR-23, BR-24, BR-25

---

## Traceability

| Story | Business Rules | Source evidence |
|---|---|---|
| US-01 | BR-01, BR-12 to BR-15, BR-26 | SPM155CL.CLP 31-36; SPM155.RPG 34-36, 78-121, 311-315, 335-342; SPM155FM.DSPF 54-62 |
| US-02 | BR-02, BR-16, BR-22 | SPM155.RPG 123-128, 349-360; SPM155FM.DSPF 44-45, 65-82; SPM155CL.CLP 56-58 |
| US-03 | BR-06, BR-08 to BR-11 | SPM155.RPG 57-74, 241-246, 255-271, 275-306, 311-315; SST632.RPG CLRFLE/WRTFLE |
| US-04 | BR-17 to BR-21, BR-23 | SPM155.RPG 130-239; SPM155CL.CLP 53-68 |
| US-05 | BR-03, BR-07, BR-09, BR-10, BR-24 | SPM155.RPG 38-40, 275-306; SGM527 interface; SPM155CL.CLP (absence of any auth call) |
| US-06 | BR-01, BR-05, BR-25 | SPM155.RPG 49-52; SPM155CL.CLP 31-33, 38-40, 70-72 |
| US-07 | BR-02, BR-22 to BR-25 | SPM155CL.CLP 44-68, 70-72 |

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch report job not staged | SPM156JQ is not in the staged source set. The listing content, layout, files read, and whether the output is restricted to the requester's authorised schools cannot be documented. | US-02, US-03, US-05, US-07 |
| No entry authorization | The controller makes no authorization call at all (neither the school-user check nor the group/user check); the module relies on menu presentation and object authority. | US-01, US-05 |
| Unregistered user is misdiagnosed | A user missing from the user master gets internal number 0 and then only ever sees school-related errors. | US-05 |
| Tick-box domain not enforced | Any non-blank character is accepted in a report box as long as the other box holds X; the "use X only" message is dead code. | US-02 |
| Second report box never highlights | The screen prompts report 2 on a flag the program never sets, so a missing selection only ever highlights report 1. | US-02 |
| Members are not cleaned after accept | Accepted requests leave their work member in WRKDLC; nothing staged removes it. | US-06, US-07 |
| No failure handling in the controller | A failing submit leaves the member behind and surfaces a raw escape to the user. | US-06, US-07 |
| Option 8228 semantics | The target job queue comes from a shared option-table entry used by most listing controllers; its maintenance is outside this module. | US-07 |
| Job queue name truncation | The queue name read from the option table is 10 characters but is held in an 8-character variable. | US-07 |
| "EI" undefined | Neither "RIA" nor "EI" is expanded anywhere in source; the business definition of the adjustment must come from business owners. | US-01, US-02 |

---

## Considerations for Modernisation

1. **Recover or rewrite SPM156JQ first.** Without the report program the module
   has no documented output and the RIA-to-EI business rules cannot be verified.
2. **Replace the work-member hand-off** (member-per-request in a multi-member
   work file plus allocate/create/delete utilities) with a request/parameter
   table keyed by request id.
3. **Add an entry authorization gate** and a distinct "user not registered"
   message; do not let a user-master miss look like a bad school number.
4. **Enforce the tick-box domain** and align the two report fields so both
   prompt identically when nothing is chosen.
5. **Extract the twelve validation rules** (month and schedule) into one shared
   service -- the family duplicates them in every listing controller.
6. **Replace scheduling and the option-8228 queue lookup** with a job scheduler
   and a configuration entry; replace the queue-name confirmation panel with a
   normal submission receipt.

---

*Document standard: Business View v2 | Generated December 2026*
*Screen references confirmed from 01_SOURCE_FILE\SPM155CL_Exam_RIA_Adj_To_EI_Listing\SPM155FM.DSPF*

---

## 9A. Embedded ERD (Business View)

# Exam RIA Adj To EI Listing

## Entity Relationship Diagram (Business View)

> **Module:** Exam RIA Adj To EI Listing (SPM155CL / SPM155)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (module), BIBASSRC/CTLSRC and BIBASSRC/MMSRC (shared utilities and work files, as applicable)
> **Physical Files:** WRKDLC, TBLSTR, SCHUAL (via SGM527), MENUPRF, MENUCTL, OPTIONS (via MENU16), MBRROLL (via MBRGET), SPM155FM (display file, not an entity)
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

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| USER | MENUPRF | User profile | Signed-on profile resolved to an internal user number; drives the school-authority question |
| USER_SCHOOL_LIST | TBLSTR | School number | School master used to prove the typed school exists and to display its name |
| SCHOOL_AUTHORITY | SCHUAL (read by SGM527) | User number + school number | Answers whether the user may access a school (Y/N) |
| PENDING_JOB_MEMBER | WRKDLC (multi-member, unique) | School number + department number | Private per-request member; one record per selected school, only the school number is set here |
| MEMBER_NAME_SEQUENCE | MBRROLL (read by MBRGET) | Fixed single record | Hands out the next work-member name for the request |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Single record read at start; supplies the two screen control lines |
| SYSTEM_OPTION | OPTIONS (read by MENU16) | Option number | Option 8228 supplies the target job queue name |
| REPORT_JOB_REQUEST | no physical file (parameter set) | n/a | The accepted selection handed to the batch job, plus schedule attributes |
| EXAM_RECEIPT_IN_ADVANCE | Unable to determine from source code | Unable to determine from source code | Source records the batch job adjusts from (SPM156JQ not staged) |
| EXAM_INCOME_LEDGER | Unable to determine from source code | Unable to determine from source code | Destination of the adjustment listed by the batch job (SPM156JQ not staged) |

This module updates exactly one file: `WRKDLC` (add-only, in the member created
for the request). Everything else it touches is read-only.

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| MENU_CONTROL : "control lines read once at panel start"
    USER ||--o{ USER_SCHOOL_LIST : "typed school proved to exist here"
    USER ||--o{ SCHOOL_AUTHORITY : "one authority row per user and school"
    USER_SCHOOL_LIST ||--o{ SCHOOL_AUTHORITY : "school referenced by the authority row"
    USER ||--o{ REPORT_JOB_REQUEST : "one request per accepted panel run"
    MEMBER_NAME_SEQUENCE ||--o{ PENDING_JOB_MEMBER : "supplies the member name"
    PENDING_JOB_MEMBER ||--o{ REPORT_JOB_REQUEST : "member name is the school-scope payload"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    REPORT_JOB_REQUEST ||--o{ EXAM_RECEIPT_IN_ADVANCE : "month and school scope select the records to list"
    EXAM_RECEIPT_IN_ADVANCE }o--o{ EXAM_INCOME_LEDGER : "adjustment pairing performed by the unstaged batch job"

    USER {
        string USER_PROFILE "PK MENPRF - signed-on profile"
        numeric INTERNAL_USER_NO "MENUSR - used by every school check"
        string DEFAULT_MENU "MENDEF - not used here"
    }

    USER_SCHOOL_LIST {
        numeric SCHOOL_NO "PK STRNUM - 3 digit"
        string SCHOOL_NAME "STRNAM - shown beside the school field"
    }

    SCHOOL_AUTHORITY {
        numeric INTERNAL_USER_NO "PK SCHNUM"
        numeric SCHOOL_NO "PK STRNUM"
        numeric ACCESS_LEVEL "SCHALN"
        string DEFAULT_FLAG "SCHDFS"
    }

    PENDING_JOB_MEMBER {
        string MEMBER_NAME "member created by ADDMBR"
        numeric SCHOOL_NO "WSTORE - the only field this module sets"
        numeric DEPT_NO "WDEPT - part of the key, left zero here"
    }

    MEMBER_NAME_SEQUENCE {
        numeric NEXT_SEQUENCE "counter behind the member name"
    }

    MENU_CONTROL {
        string CONTROL_LINE_CENTERED "CTLCTR - row 1"
        string CONTROL_LINE_SCREEN "CTLSCR - row 22"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO "PK 8228"
        string OPTION_VALUE "CTLQAL - job queue name"
    }

    REPORT_JOB_REQUEST {
        string REPORT_MONTH "YYYYMM as text"
        string REPORT_1_FLAG "details by school and student number"
        string REPORT_2_FLAG "summary by school"
        string SCHOOL_SCOPE_MODE "Y selected schools, N all authorised"
        string WORK_MEMBER_NAME "pointer to the school rows"
        string RUN_AT_DATE "schedule start date"
        string RUN_AT_TIME "schedule start time"
        string JOB_QUEUE "from option 8228"
    }

    EXAM_RECEIPT_IN_ADVANCE {
        string RECORD_LAYOUT "not staged"
    }

    EXAM_INCOME_LEDGER {
        string RECORD_LAYOUT "not staged"
    }
```

The single attribute shown for EXAM_RECEIPT_IN_ADVANCE and EXAM_INCOME_LEDGER is
a placeholder: the batch job that reads them (SPM156JQ) is not staged, so no
file name or field name is claimed for either entity.

---

## 3. Entity Definitions

### 3.1 USER (MENUPRF)

The signed-on AS/400 profile, resolved to the internal user number that every
school-authority call in this module uses. The profile id comes from the job
description (program status data, positions 254-263). A profile that is not in
this file is **not reported as an error**: the internal user number simply
becomes 0 (SPM155.RPG lines 18-19, 38-40).

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | char 10 | User profile -- key |
| MENUSR | numeric 5 0 | Internal user number; passed to the school-authority service and used for the school look-up |
| MENDEF / MENJBD / MENPRQ / MENUJQ | char | Default menu, job description, override output queue, user job queue -- present in the file, not used by this module |
| MENCMP | numeric 3 0 | Default general-ledger company -- not used by this module |

### 3.2 USER_SCHOOL_LIST (TBLSTR)

The school master ("MMS Store Table"). In this module it answers one question --
does the typed school number exist -- and supplies the school name for display.
The staged record format is keyed on school number alone; the panel does declare
a two-field key list (user number + school number) but no operation in the panel
names it, so no user filter is applied through this file
(SPM155.RPG lines 277-285; TBLSTR.pf key line).

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | numeric 3 0 | School (store) number -- key |
| STRNAM | char 30 | School name, shown beside the school field on acceptance |
| (other fields) | as staged | The staged file carries the full store master (address, commission, service centre and related attributes); none is referenced by this module |

### 3.3 SCHOOL_AUTHORITY (SCHUAL, reached through SGM527)

User access-level control: one row per user and school. This module never reads
the file directly; it calls the shared service `SGM527` with (internal user
number, school number) and takes a Y/N answer, where anything other than 'Y' is
reported as "You are not authorised to access this school." The service itself
also consults the extended school table and a sales-team/staff table, neither of
which is staged.

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | numeric 5 0 | Internal user number -- part of key |
| STRNUM | numeric 3 0 | School number -- part of key |
| SCHALN | numeric 1 0 | User access level for that school |
| SCHDFS | char 1 | Default-school flag |

### 3.4 PENDING_JOB_MEMBER (WRKDLC)

A multi-member, unique-keyed work file used across the system as the "pending
job" hand-off. For this module the controller allocates one brand-new member per
invocation, overrides the file to it for the whole job step, and only that
member is ever read or written. The panel writes at most one record per school
(single-school mode) and the multi-school picker writes one per selected school.
Only the school number is set by this module; the charge-summary fields exist in
the record format but are left at their default values
(SPM155.RPG lines 255-271; WRKDLC.pf).

| Field | Type | Business meaning |
|---|---|---|
| WSTORE | numeric 3 0 | Billing store / school number -- first key field; the only field this module populates |
| WDEPT | numeric 3 0 | Billing department -- second key field; not set by this module |
| WCHARG | numeric 9 2 | Total charges -- unrelated legacy use of the same record format |
| WCAMTD / WCAMTT / WCAMTO | numeric 9 2 | Type D / T / O charge amounts -- unrelated legacy use |
| (member name) | char 8 | Supplied by MBRGET, created by ADDMBR, deleted by ZAPMBR on cancel |

### 3.5 MEMBER_NAME_SEQUENCE (MBRROLL, reached through MBRGET)

A single-record counter file used by `MBRGET` to hand out the next work-member
name (an 'M' plus a sequence number). The file itself is not staged; its
behaviour is inferred from the MBRGET source, which chains the record, adds one
and either writes or updates it.

| Field | Type | Business meaning |
|---|---|---|
| (counter record) | Unable to determine from source code | Sequence behind the generated member name |

### 3.6 MENU_CONTROL (MENUCTL)

The menu/system control record. The panel opens the file, chains one record, and
closes it again; the two same-named fields fill the two screen control lines. No
key field is visible in the source, so the key used for the chain is "Unable to
determine from source code."

| Field | Type | Business meaning |
|---|---|---|
| CTLCTR | char 40 | Centred system/control name -- screen row 1, reverse image |
| CTLSCR | char 78 | Screen control/footer line -- screen row 22 |
| CTLNAM / CTLSHT / CTLUS1-5 | char | System name, short name, fastpaths -- present, not used here |

### 3.7 SYSTEM_OPTION (OPTIONS, reached through MENU16)

The system options table, read through the shared lookup program `MENU16`, which
chains the option number and returns its description, status, numeric value,
edit flag and alpha value. This module uses option **8228** and takes the alpha
value as the batch job queue name; the controller holds it in an 8-character
variable although the table field is 10 characters long.

| Field | Type | Business meaning |
|---|---|---|
| CTLQS# | numeric 4 0 | Option number -- key; 8228 = the job queue used by this family of listing controllers |
| CTLQDS | char 60 | Option description (not used here) |
| CTLQST | char 1 | Option status (not used here) |
| CTLQNV | numeric 10 3 | Numeric option value (not used here) |
| CTLQED | char 1 | Edit-code flag (not used here) |
| CTLQAL | char 10 | Alpha option value -- the job queue name handed to SBMJOB |

### 3.8 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection handed from the controller to `SPM156JQ`. Nothing is
written to disk by this module apart from the school rows in the work member; the
rest of the request travels as job parameters plus job schedule attributes.

| Field | Type | Business meaning |
|---|---|---|
| REPORT_MONTH | char 6 (from a 6-digit number) | Reporting month in YYYYMM form, never later than the current month |
| REPORT_1_FLAG | char 1 | "1. Details by School,Student Number" requested |
| REPORT_2_FLAG | char 1 | "2. Summary By School" requested |
| SCHOOL_SCOPE_MODE | char 1 | 'Y' = specific schools are registered in the member, 'N' = all authorised schools |
| WORK_MEMBER_NAME | char 8 | The private member holding the selected school rows |
| RUN_AT_DATE | numeric 6 0 | Scheduled start date; zero means run immediately |
| RUN_AT_TIME | numeric 6 0 | Scheduled start time; only meaningful with a date |
| JOB_QUEUE | char 8 | Queue resolved from option 8228 (job name is RIAEI_EI) |

### 3.9 EXAM_RECEIPT_IN_ADVANCE and EXAM_INCOME_LEDGER (both unstaged)

The two business record sets the reports are about: examination receipts held in
advance, and the income line the receipts are adjusted into. Both names are
business labels chosen for this document; **no physical file name, layout or
relationship between them can be established from the staged source**, because
the only program that touches them (SPM156JQ) is not staged. They are included
so that the diagram shows where the request lands, with one placeholder
attribute each.

---

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- MENU_CONTROL | Read-once, no enforced key | One control record is chained at panel start to fill the two screen control lines |
| USER -- USER_SCHOOL_LIST | Existence check | A typed school number must exist in the school table; the name is then displayed. The user is not part of the key that is actually used |
| USER -- SCHOOL_AUTHORITY | One-to-many, via SGM527 | The authority service answers Y/N for this user and school; only 'Y' is accepted |
| USER_SCHOOL_LIST -- SCHOOL_AUTHORITY | Reference | The authority row is per school; there is no referential integrity between the files |
| USER -- REPORT_JOB_REQUEST | One-to-many | Every accepted panel run creates one request for that user |
| MEMBER_NAME_SEQUENCE -- PENDING_JOB_MEMBER | Allocation | Each invocation gets one freshly created member; only a cancelled run's member is deleted again |
| PENDING_JOB_MEMBER -- REPORT_JOB_REQUEST | One-to-one by name | The request carries the member name; the member carries the school rows |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | Configuration | Option 8228 supplies the queue onto which every request is submitted |
| REPORT_JOB_REQUEST -- EXAM_RECEIPT_IN_ADVANCE | Selection | The month and the school scope select which receipt records the batch job lists; unverifiable (job not staged) |
| EXAM_RECEIPT_IN_ADVANCE -- EXAM_INCOME_LEDGER | Adjustment pairing | The business pairing implied by the module name and screen title; unverifiable from staged source |

---

## 5. Key Design Notes

1. **The work member is the interface.** There is no request table and no log:
   the persistent output of this module is a member of `WRKDLC` containing up to
   one record per selected school, plus a submitted job whose only pointer to
   that data is the member name.
2. **A generic work file is being reused.** `WRKDLC`'s record format is a
   delivery-charge layout (store, department, charge amounts). This module uses
   only the store field; the department field is part of the unique key but is
   never set, so the key is effectively school number with department 0.
3. **Authorisation is split across two files.** "Does the school exist" is
   answered by `TBLSTR`; "may this user see it" is answered by `SGM527` over
   `SCHUAL` (plus two unstaged tables). The panel's declared user+school key list
   is never used, so nothing in the school look-up itself is user-scoped.
4. **All money data lives elsewhere.** Neither exam receipts nor exam income are
   touched here; the module's only data-level job is to certify and persist a
   scope.
5. **Nothing is enforced after acceptance.** Validation happens once, in the
   panel. By the time the batch job runs, the month, flags and school list are
   taken as given.

---

## 6. Known Gaps and Migration Notes

- **SPM156JQ not staged.** The report's source files, layout, sorting, totals
  and cleanup of the work member cannot be documented; the two entities in 3.9
  are placeholders -- "Unable to determine from source code."
- **MBRROLL not staged.** The member-name counter file's record format is unknown
  even though the utility that uses it is staged.
- **TBLSTX and MKTSLP not staged.** Both are read by the shared authority/picker
  services, so the full authority rule (active-school flag, sales-team/staff
  access) is only partially verifiable.
- **DATGET and DATCHG are staged only as 3-line placeholders** and are therefore
  treated as "Not found" for this build: the system-date fetch and format
  conversion they perform are inferred from their call signatures, not proven.
- **MENUCTL chain key unknown.** The file is externally described and chained
  without a visible key field: "Unable to determine from source code."
- **Migration.** `WRKDLC` + MBRGET/ADDMBR/ZAPMBR + the member-name sequence file
  collapse into one request table with a request id; `MENUPRF`/`SCHUAL` become an
  application role/scope model; `OPTIONS` option 8228 becomes a queue/worker
  configuration entry; the two placeholder entities become real facts only when
  the report program is recovered.

---

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |
| Figure 1 -- Process flow | diagrams/fig1_process_flow.jpg (to be rendered separately) | section 5 of the Business Rules Wiki and section 5 of the functional specification |
| Figure 2 -- Component dependency | diagrams/fig2_component_graph.jpg (to be rendered separately) | section 20 of the functional specification |
| Figure 3 -- Call hierarchy | diagrams/fig3_call_hierarchy.jpg (to be rendered separately) | section 19 of the functional specification |

No rendered images are produced for this module (markdown-only build).

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM155CL_Exam_RIA_Adj_To_EI_Listing plus _SUBPROGRAMS); Business View v2 standard; entity names are business terms in UPPER_SNAKE, physical file names shown only in the metadata block, entity overview and entity definition headings. |

---

## 10. Validation Rules

All twelve rules run in the panel, in this order, on every Enter; the first
failure ends the pass. None of them is re-checked when the batch job runs.

| # | Field / condition | Test as coded | Failure message | Flag | Source |
|---|---|---|---|---|---|
| V1 | School | CHAIN TBLSTR by school number must hit | ERR,1 "School selected does not exist." | 21 | RPG 285-289 |
| V2 | School | SGM527(user, school) must return 'Y' | ERR,2 "You are not authorised to access this school." | 21 | RPG 295-303 |
| V3 | Report month | not zero | ERR,9 "Report month must not be blank !" | 23 | RPG 78-82 |
| V4 | Report month | YYYYMM + day 01 must form a real date (DAT507 then SGM525) | ERR,10 "Report month must be in YYYYMM format." | 23 | RPG 83-105 |
| V5 | Report month | DAT506 year-range check | DAT506's own message text | 23 | RPG 107-115 |
| V6 | Report month | not greater than the current system month | ERR,11 "Report month must be <= system month." | 23 | RPG 117-121 |
| V7 | Reports | WREP1 = 'X' or WREP2 = 'X' | ERR,3 "At least one report must be selected." | 27 | RPG 123-128 |
| V8 | Run at date | required when a time is given; must survive DAT505 + IDATE | ERR,5 "Invalid Run at Date entered." | 31 | RPG 142-162 |
| V9 | Run at date | DAT506 year-range check | DAT506's own message text | 31 | RPG 166-174 |
| V10 | Run at date | not earlier than today (today allowed) | ERR,6 "Run at Date cannot be before Current Date." | 31 | RPG 176-198 |
| V11 | Run at time | required when a date is given | ERR,7 "Run at Time can only be 0 if the Run at Date is blank." | 32 | RPG 202-206 |
| V12 | Run at time | 0 < time <= 235959, minutes <= 59, seconds <= 59, and not earlier than "now" when the date is today | ERR,8 "Invalid Run at Time entered." | 32 | RPG 208-237 |

Schedule checks as a group are skipped when both run-at fields are zero
(RPG 133-138 with the SKIP tag at 239), which is the "run now" path.

---

## 11. Business Objects

| Business object | Realisation in this module | Notes |
|---|---|---|
| Listing request | Parameter set plus a `WRKDLC` member | no request table, no audit record |
| Report variant | Two one-character tick boxes | "1. Details by School,Student Number", "2. Summary By School" |
| Reporting period | 6-digit YYYYMM month | day component supplied by the program (01) only for validation |
| School scope | Blank / one school / picked set, plus member records | mode flag 'Y' or 'N' travels with the request |
| School | School number + name from the school master | authority answered by SGM527 |
| User | Profile -> internal user number | a missing user-master row yields user number 0 |
| Scheduled run | Job schedule attributes on the submitted job | date and time; no recurrence |
| Printed listing | Produced by SPM156JQ | Unable to determine from source code |

---

## 12. Database Analysis

### 12.1 Files used

| File | Type | Access | Use |
|---|---|---|---|
| WRKDLC | Physical, multi-member, unique key | Update, keyed, add-file | private member per request; one record per selected school |
| TBLSTR | Physical, keyed | Input | school existence and name |
| MENUPRF | Physical, keyed | Input | profile to internal user number |
| MENUCTL | Physical | Input (open/chain record 1/close) | screen control lines |
| OPTIONS | Physical | read via MENU16 (controller) | option 8228 -> job queue |
| MBRROLL | Physical | read/update via MBRGET (controller) | member-name sequence |
| SCHUAL | Physical, key user + school | read via SGM527 | school access authority |
| SPM155FM | Display file | EXFMT SCRN1 | the panel |

### 12.2 Key relationships

- `WRKDLC` member name -> the only link between this module and `SPM156JQ`.
- `WRKDLC` key is (WSTORE, WDEPT); this module sets WSTORE only, so every record
  it writes has department 0.
- `MENUPRF.MENUSR` -> the user number used by the `TBLSTR` work and by `SGM527`.
- `TBLSTR.STRNUM` -> school existence; `SCHUAL` (user, school) -> authority.
- `OPTIONS.CTLQS# = 8228` -> `CTLQAL` -> job queue name.

### 12.3 WRKDLC record layout (staged DDS, RWRKDLC)

| Field | Type | Column heading | Set by this module |
|---|---|---|---|
| WSTORE | 3S 0 EDTCDE(Z) | Billing Store | yes (the school number) |
| WDEPT | 3S 0 EDTCDE(Z) | Billing Dept | no (stays zero, part of the unique key) |
| WCHARG | 9S 2 | Total Charges | no |
| WCAMTD | 9S 2 | Type D Charges | no |
| WCAMTT | 9S 2 | Type T Charges | no |
| WCAMTO | 9S 2 | Type O Charges | no |

File keywords: UNIQUE; keys WSTORE, WDEPT. The record format is a delivery-
charge layout reused by this module purely as a school list (section 23.2).

### 12.4 Other key layouts (abridged, staged DDS)

| File | Fields actually relevant here |
|---|---|
| MENUPRF | MENPRF 10A (profile, key), MENUSR 5S 0 (internal user number) |
| TBLSTR | STRNUM 3S 0 (key), STRNAM 30A (name); the staged file is keyed on STRNUM alone |
| MENUCTL | CTLCTR 40A, CTLSCR 78A (the two control lines), plus CTLNAM, CTLSHT, CTLUS1-5 unused |
| OPTIONS | CTLQS# 4S 0 (key), CTLQDS 60A, CTLQST 1A, CTLQNV 10S 3, CTLQED 1A, CTLQAL 10A (alpha value = job queue) |
| SCHUAL | SCHNUM 5S 0, STRNUM 3S 0 (key pair), SCHALN 1S 0, SCHDFS 1A |

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| MENU_CONTROL : "control lines read once at panel start"
    USER ||--o{ USER_SCHOOL_LIST : "typed school proved to exist here"
    USER ||--o{ SCHOOL_AUTHORITY : "one authority row per user and school"
    USER_SCHOOL_LIST ||--o{ SCHOOL_AUTHORITY : "school referenced by the authority row"
    USER ||--o{ REPORT_JOB_REQUEST : "one request per accepted panel run"
    MEMBER_NAME_SEQUENCE ||--o{ PENDING_JOB_MEMBER : "supplies the member name"
    PENDING_JOB_MEMBER ||--o{ REPORT_JOB_REQUEST : "member name is the school-scope payload"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    REPORT_JOB_REQUEST ||--o{ EXAM_RECEIPT_IN_ADVANCE : "month and school scope select the records to list"
    EXAM_RECEIPT_IN_ADVANCE }o--o{ EXAM_INCOME_LEDGER : "adjustment pairing performed by the unstaged batch job"

    USER {
        string USER_PROFILE "PK MENPRF - signed-on profile"
        numeric INTERNAL_USER_NO "MENUSR - used by every school check"
        string DEFAULT_MENU "MENDEF - not used here"
    }

    USER_SCHOOL_LIST {
        numeric SCHOOL_NO "PK STRNUM - 3 digit"
        string SCHOOL_NAME "STRNAM - shown beside the school field"
    }

    SCHOOL_AUTHORITY {
        numeric INTERNAL_USER_NO "PK SCHNUM"
        numeric SCHOOL_NO "PK STRNUM"
        numeric ACCESS_LEVEL "SCHALN"
        string DEFAULT_FLAG "SCHDFS"
    }

    PENDING_JOB_MEMBER {
        string MEMBER_NAME "member created by ADDMBR"
        numeric SCHOOL_NO "WSTORE - the only field this module sets"
        numeric DEPT_NO "WDEPT - part of the key, left zero here"
    }

    MEMBER_NAME_SEQUENCE {
        numeric NEXT_SEQUENCE "counter behind the member name"
    }

    MENU_CONTROL {
        string CONTROL_LINE_CENTERED "CTLCTR - row 1"
        string CONTROL_LINE_SCREEN "CTLSCR - row 22"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO "PK 8228"
        string OPTION_VALUE "CTLQAL - job queue name"
    }

    REPORT_JOB_REQUEST {
        string REPORT_MONTH "YYYYMM as text"
        string REPORT_1_FLAG "details by school and student number"
        string REPORT_2_FLAG "summary by school"
        string SCHOOL_SCOPE_MODE "Y selected schools, N all authorised"
        string WORK_MEMBER_NAME "pointer to the school rows"
        string RUN_AT_DATE "schedule start date"
        string RUN_AT_TIME "schedule start time"
        string JOB_QUEUE "from option 8228"
    }

    EXAM_RECEIPT_IN_ADVANCE {
        string RECORD_LAYOUT "not staged"
    }

    EXAM_INCOME_LEDGER {
        string RECORD_LAYOUT "not staged"
    }
```

The full ERD document (entity definitions, relationships, design notes, gaps) is
embedded verbatim as section 9A.

---

## 13. Data Flow

1. Job SDS (positions 254-263) -> USERID -> `MENUPRF` -> internal user number
   (0 when the profile is not registered).
2. `MENUCTL` record 1 -> CTLCTR / CTLSCR screen control lines.
3. `DATGET` + `DATCHG` + `DATE10` + `DAT507` -> today's date with century
   (XDATE/XCENT), the screen date (SCDATE) and the current month (WSYSYM).
4. Panel fields -> validation chain V1-V12; every failure ends the pass with one
   message in the 60-character error line.
5. `TBLSTR` -> school existence + name; `SGM527` -> Y/N authority; `SST632` ->
   member rows in picker mode.
6. Accept: school -> `WSTORE` -> `WRKDLC` member (single-school mode), return
   code 'OK'.
7. Controller: `OPTIONS` option 8228 via `MENU16` -> job queue; `SBMJOB` of
   `SPM156JQ` with (month text, flag, flag, mode, member name) and optional
   SCDDATE/SCDTIME -> `MSGJOBQ` confirmation.
8. Cancel: `ZAPMBR` deletes the member; `DLTOVR FILE(*ALL)` always runs at the
   end.

---

## 14. User Interface Analysis

`SCRN1` (24 x 80 *DS3, KEEP, BLINK, MSGLOC(24), PRINT) is a single-page green-
screen form; `DSPATR` attributes as staged:

- Row 1: 'SPM155' at column 3 (white); CTLCTR at column 20 (white, reverse
  image); 'Date:' at column 65; SCDATE (8 digits, edit word DD/MM/YYYY with
  century) at column 71 (yellow, highlight, underline).
- Row 2: 'Time:' at column 65; the work-station TIME field at column 71 (yellow,
  highlight, underline); the fixed title 'RIA EI Adj To EI Listing' at column 20
  (white, reverse image).
- Row 5: 'School........:' at column 10; WTRNUM (3 digits, EDTCDE(Z), turquoise,
  underlined; hidden and protected under indicator 22; reverse image + position
  cursor under indicator 21) at column 28; WTRNAM (40A, pink, underlined when
  editable) at column 35.
- Row 7: 'Report Month..:' at column 10; WREPYM (6 digits, EDTCDE(4), turquoise,
  underlined, reverse image + position cursor under indicator 23) at column 28;
  the hint '(YYYYMM)' at column 35.
- Row 10: 'Report(s) Include' at column 10; the '(X)' hint at column 28.
- Row 11: WREP1 (1A, turquoise, prompted under indicator 27) at column 30 with
  the green text "1. Details by School,Student Number" at column 33.
- Row 12: WREP2 (1A, turquoise, prompted under indicator 28) at column 30 with
  the green text "2. Summary By School" at column 33. Indicator 28 is never set
  by the program (section 23.3).
- Row 15: 'Run at Date.......:' at column 10; WWRUND (8 digits, edit word
  DD/MM/YYYY, prompted under indicator 31) at column 30; hint '(DD/MM/YYYY)' at
  column 42.
- Row 17: 'Run at Time.......:' at column 10; WRUNTM (6 digits, edit word
  HH:MM:SS, prompted under indicator 32) at column 30; hint '(HH:MM:SS)' at
  column 42.
- Row 21: ERROR (60A, blink, high intensity) at column 10.
- Row 22: CTLSCR (78A, white) at column 2 -- the MENUCTL footer line.
- Row 23: 'Cmd 01 = Return' (column 2), 'Cmd 02 = Multi School' (column 26),
  'Cmd 07 = Accept Selections' (column 54).
- Function keys: CF01, CF02, CF07 only. Cmd nn = Fn (KA = 1 ... KN = 14, KP = 15
  ... KY = 24, no letter O), so the legend is exactly F1 / F2 / F7. There is no
  CF03 (cancel) and no CF12: F1 is the only escape key.
- `CHGINPDFT(CS)` means unchanged fields are not resent; `KEEP` holds the format
  on the screen; `BLINK` flashes the unprotected fields; `PRINT` allows an
  operator screen copy.
- Both schedule fields start empty: this panel does **not** pre-fill today's
  date (some siblings in the family do).

---

## 15. Reports

This program produces no report and has no output specification. The two
business reports are produced by the batch job:

| Report | Requested by | Producer | Layout / print file |
|---|---|---|---|
| 1. Details by School,Student Number | WREP1 = 'X' | SPM156JQ (job RIAEI_EI) | Unable to determine from source code |
| 2. Summary By School | WREP2 = 'X' | SPM156JQ (job RIAEI_EI) | Unable to determine from source code |

Neither a PRTF nor a print RPG member for this module is staged (the staged
folder holds exactly three members: CLP, RPG, DSPF).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Mechanism | Parameters / return | Notes |
|---|---|---|---|
| SPM156JQ | SBMJOB (job name RIAEI_EI) | month as char 6, report flags x2, scope mode, member name; optional SCDDATE/SCDTIME | the report engine; **not staged** |
| SST632 | CALL | in/out single character: 'Y' when schools were selected | clears and refills the member |
| SGM527 | CALL | user number, school number -> 'Y'/'N' | school authority |
| SGM525 | CALL | 8-digit date (DMY) -> error flag | date validity |
| DAT505 | CALL | 8-digit date -> century + 6-digit date | century split |
| DAT506 | CALL | date -> error flag + 34-char message | year range |
| DAT507 | CALL | date, from format, to format -> converted date | format conversion |
| IDATE | CALL | 6-digit date + 'SYS' -> error flag | calendar validity |
| DATE10 | CALL | -> system date with century | screen date |
| DATGET | CALL | -> system date (SYS format) | staged copy is a placeholder |
| DATCHG | CALL | date + in format + out format -> date, century | staged copy is a placeholder |
| MENU16 | CALL (controller) | option 8228 -> description, status, numeric value, edit flag, alpha value | OPTIONS lookup |
| MSGJOBQ | CALL (controller) | job name 'RIAEI_EI' | displays the submitted-job panel (it calls MENU13 and uses display file MSGJOBFM) |
| MBRGET / ADDMBR / ZAPMBR | CALL (controller) | member name in/out | allocate / create / delete the member |

### 16.2 Display Files

| Display file | Record | Used by |
|---|---|---|
| SPM155FM | SCRN1 | SPM155 (EXFMT) |
| SST632FM | (picker screens) | SST632 -- not staged |
| MSGJOBFM | SCRN1 | MSGJOBQ -- not staged |

---

## 17. Error Handling

- Validation failures never escape: each one places one message in the 60-
  character ERROR line (row 21, blink/high intensity), sets the field-prompting
  indicator, and branches back to the panel.
- Message texts are the in-program ERR list (11 populated entries of 13); there
  is no message file. Two utility messages (from DAT506, 34 characters) are
  copied verbatim into the same line.
- Indicator hygiene at the top of each pass: `SETOF 2123` clears the school and
  month prompts, `MOVEA '00000000' *IN,25` clears indicators 25-32 (which
  includes 27, 31 and 32). Indicator 22 (multi-school write-protect) is not
  cleared and is managed only by the F2 handler.
- A MENUPRF miss is not treated as an error at all (indicator 97 simply selects
  user number 0).
- The controller has no `MONMSG`. If `ADDMBR`, `MENU16`, `SBMJOB` or `MSGJOBQ`
  escapes, the controller ends abnormally and the newly created `WRKDLC` member
  is left behind (section 23.4).
- `ZAPMBR` itself tolerates a missing member (it retries and finally ignores
  CPF9815); `ADDMBR` retries up to eight times on a busy file.

---

## 18. Security

- **Entry:** no program-level authorization call exists in `SPM155CL` -- no
  SGM580, no GETUSR, no PRGNM/USRGRP/MINLVL values. This is recorded as a
  deviation from the family standard (S651/SPM798CL calls SGM580 with user group
  SCH, minimum level 1). The effective control is menu presentation plus IBM i
  object authority on SPM155CL, SPM155, SPM155FM and WRKDLC.
- **No PRGNM quirk to report,** because no program name is passed to any
  authorization or logging service by this module. The module also does not call
  DEV500.
- **School level:** every typed school must exist in `TBLSTR` and be answered
  'Y' by `SGM527` (which reads `SCHUAL`, plus two unstaged tables); the picker
  `SST632` applies the same service to every candidate before it can be ticked.
- **All-schools mode is unfiltered here:** mode 'N' is passed straight to the
  batch job; whether the job restricts output to the requester's authorised
  schools is "Unable to determine from source code."
- **Identity:** taken from the job's program status data area; a profile missing
  from `MENUPRF` is not reported (user number 0).
- **Structural risk:** `SPM155` only behaves correctly when called through
  `SPM155CL`, because the controller creates and overrides the `WRKDLC` member.
  Calling the RPG directly would point it at the default member of the file.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  M[Menu option S663] --> CLP[SPM155CL]
  CLP --> MBR[MBRGET]
  CLP --> ADDM[ADDMBR]
  CLP --> PGM[SPM155]
  PGM --> SST[SST632 multi school picker]
  SST --> S27b[SGM527]
  PGM --> SGM[SGM527]
  PGM --> S525[SGM525]
  PGM --> D505[DAT505]
  PGM --> IDT[IDATE]
  PGM --> D506[DAT506]
  PGM --> D507[DAT507]
  PGM --> DG[DATGET]
  PGM --> DC[DATCHG]
  PGM --> D10[DATE10]
  CLP --> M16[MENU16 reads OPTIONS option 8228]
  CLP --> SB[SBMJOB SPM156JQ job RIAEI_EI]
  SB -.-> JQ[batch report job NOT STAGED]
  CLP --> MSG[MSGJOBQ]
  MSG --> M13[MENU13]
  CLP --> ZAP[ZAPMBR cancel path only]
```

Hierarchy table:

| Level | Caller | Callee | Condition |
|---|---|---|---|
| 0 | Menu | SPM155CL | always (module entry) |
| 1 | SPM155CL | MBRGET, ADDMBR | always, before the panel |
| 1 | SPM155CL | SPM155 | always |
| 1 | SPM155CL | MENU16, SBMJOB SPM156JQ, MSGJOBQ | accept path only |
| 1 | SPM155CL | ZAPMBR | cancel path only |
| 2 | SPM155 | SST632 | F2 only |
| 2 | SPM155 | SGM527, SGM525, DAT505, DAT506, DAT507, IDATE, DATE10, DATGET, DATCHG | validation and INIT |
| 2 | SST632 | SGM527 | once per candidate school |
| 2 | MSGJOBQ | MENU13 | displays the confirmation panel |
| 3 | SPM156JQ | (unknown) | not staged -- Unable to determine from source code |

The date utilities call further date services internally; those transitive
internals are outside the staged scope.

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
  subgraph S663c [S663 module components]
    CLP[SPM155CL]
    PGM[SPM155]
    DSP[SPM155FM]
  end
  PGM --> DSP
  PGM --> WRK[(WRKDLC)]
  PGM --> TBS[(TBLSTR)]
  PGM --> MPR[(MENUPRF)]
  PGM --> MCT[(MENUCTL)]
  CLP --> MBRU[MBRGET ADDMBR ZAPMBR]
  MBRU --> ROL[(MBRROLL not staged)]
  MBRU --> WRK
  PGM --> AUTH[SGM527 over SCHUAL]
  PGM --> PICK[SST632]
  PICK --> WRK
  PICK --> TBS
  CLP --> OPT[(OPTIONS via MENU16)]
  CLP --> JOB[SPM156JQ job RIAEI_EI not staged]
  JOB -.-> WRK
  PGM --> DTS[DAT suite and IDATE]
```

The dashed edge is the intended but unverifiable read of the work member by the
batch job.

---

## 21. Logical Architecture

The three-part pattern of the "menu report controller" family:

1. **Controller (CLP)** -- owns the lifecycle: allocate and create the work
   member, override it, invoke the UI, interpret the two-character return code,
   resolve the queue from configuration, submit the batch job (immediately or
   scheduled), confirm, and undo the override. It contains no business rules.
2. **Panel (OPM RPG)** -- a certification layer. It reads three reference files,
   calls one authority service and a suite of date utilities, writes only the
   school scope into the work member, and returns one of two codes. It knows
   nothing about exam receipts or income.
3. **Batch consumer (`SPM156JQ`)** -- the report engine, not staged.

Coupling between parts 1/2 and part 3 is by convention only: five positional
parameters plus a member name, with no contract, no version tag and no
acknowledgement. Shared services (`SGM527`, the DAT/IDATE suite, the MBR* member
suite, `MENU16`/`MSGJOBQ`) are family-wide, which is why the module's own source
is only 432 lines across three members while the rule set is unusually complete.

---

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5.2 (also in the embedded wiki) | mermaid only, not rendered in this build |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 12.5 and 9A (full ERD document) | mermaid only |

---

## 23. Technical Observations

### 23.1 Dead message ERR,4
The ERR list defines "Please use 'X' only" (ERR,4) but no calculation ever moves
ERR,4 into the error line. The report test fires only when **both** boxes are not
'X' (RPG 123-128), so a stray letter in one box passes as long as the other box
holds 'X' and is forwarded to the batch job as a report flag. ERR,12 and ERR,13
are declared (the list is sized for 13) but have no text at all.

### 23.2 A delivery-charge file is used as a school list
`WRKDLC`'s record format is a delivery-charge layout (store, department, four
amount fields). This module sets only `WSTORE`; the amount fields are written
with whatever the record buffer holds. The unique key is (WSTORE, WDEPT), so all
rows written here sit at department 0. This is a system-wide reuse pattern, not a
bug, but it means the work file carries no trace of which module created a
member.

### 23.3 The second report checkbox never prompts
The display file prompts `WREP1` under indicator 27 and `WREP2` under indicator
28 (DSPF lines 65-68, 78-81), but the panel sets only indicator 27 (RPG line
125). A missing report selection therefore highlights only Report 1; indicator
28 is dead.

### 23.4 Silent MENUPRF miss
`CHAIN MENUPRF` with the not-found indicator selecting `Z-ADD 0` (RPG 38-40):
an unregistered profile gets internal user number 0, and every subsequent school
attempt fails with a school-flavoured message. There is no diagnostic pointing at
the user master.

### 23.5 Declared key list is never used
`KEYSTR` is declared as a two-field key list (internal user number, school
number) at RPG 277-279, but the actual look-up at line 285 passes only the school
number, and the staged `TBLSTR` record format is keyed on `STRNUM` alone. The
user dimension is applied only through `SGM527`. (The same dead key list appears
in the sibling controllers of this family.)

### 23.6 Commented-out / inactive code (project rule: never ignored)
- `SPM155CL.CLP` line 42: `/* GOTO INTERACT */` -- an alternative interactive
  submission path that is commented out; the active code always submits a batch
  job. The label INTERACT does not exist in the member.
- `SPM155.RPG`: 82 column-7 `*` comment lines, **0** column-7 `-` modification
  comments. Column 5 of 51 lines carries non-printable change marks (0x88, 0x98,
  0x9A) inherited from the EBCDIC download -- including the header (lines 1-7),
  the START tag (line 43), the SKIP tag (line 239) and the ENDPGM tag (line 248).
  All of those lines have a blank column 7 and were parsed as **active** code;
  only lines whose column 7 is `*` were treated as comments. The bytes are
  rendered as spaces in Appendix B.
- `SPM155FM.DSPF`: 7 column-7 `*` comment lines (source-entry stamps); no column-
  7 `-` lines. The `TEXT('Event performance reporting selection screen')` on
  SCRN1 is not a comment but is stale text (23.7).

### 23.7 Copy-paste residue
The record text on the screen still reads "Event performance reporting selection
screen" (DSPF lines 16-17), which has nothing to do with exam receipt listings.
The DSC caption "(Blank = all)" (entry 1) is defined but never referenced -- the
panel always uses entry 2 and entry 3. There is no TTL (title) list at all: the
title "RIA EI Adj To EI Listing" is hard-coded in the display file, so the
screen title cannot be changed without recompiling the file.

### 23.8 Time validation is correctly implemented here
`WRUNTM DIV 100` into a 2-digit field and `Z-ADD WRUNTM` into a 2-digit field
(RPG 215-216) yield the true minute and second components by truncation, so the
minute/second checks are correct as coded. This is recorded deliberately, because
several other modules in this family compute the same two values incorrectly.

### 23.9 Job queue name is truncated
`MENU16` returns a 10-character alpha option value (`CTLQAL`) and the controller
stores it in `&RUNQ` declared as `*CHAR 8` before using it in `JOBQ(&RUNQ)`
(CLP lines 23, 50). A queue name longer than 8 characters would be silently
truncated. Note also that the job name `RIAEI_EI` is 8 characters and is passed
to `MSGJOBQ` as an 8-character literal.

### 23.10 Member cleanup is cancel-only
`ZAPMBR` is reached only on the 'KA' branch (CLP 38-40, 70). Accepted runs leave
their member behind for the batch job, and abnormal termination leaves it behind
as well. No staged source for this module performs stale-member housekeeping.

### 23.11 Parameter length declared implicitly
`WRUNTM` appears on the *ENTRY PLIST with no length (RPG line 31); its attributes
come from the display-file record format (6Y 0), because the same field is both
the screen field and the outgoing parameter. The corresponding screen date field
`WWRUND` (8Y 0, DDMMYYYY) is *not* a parameter: the program converts it to a
6-digit date (`WRUNDT`) through `DAT505` before returning it, while the time is
returned untouched. This asymmetry is worth remembering when the batch job is
eventually recovered.

### 23.12 Menu number and option-8228 semantics
The menu position (S No 663, "Exam RIA Adj To EI Listing") comes from the module
reference table, not from the program source -- nothing in the three members
proves the menu number. Option 8228 is the job-queue option shared by the great
majority of the staged listing controllers (it appears in over 140 of them), so
its value is a site-wide print-batch queue rather than a setting owned by this
module.

---

## Appendix A: Dependency Inventory

| Dependency | Type | Availability | Use in this module |
|---|---|---|---|
| SPM155CL | CLP | Available (SCSRC; staged in the module folder) | controller |
| SPM155 | RPG | Available (SCSRC; staged in the module folder) | selection panel |
| SPM155FM | DSPF | Available (SCSRC; staged in the module folder) | screen file |
| SPM156JQ | RPG (batch) | **Not found** -- referenced only by SPM155CL.CLP | the report job itself |
| SST632 | RPG | Available (_SUBPROGRAMS) | multi-school picker (F2) |
| SST632FM | DSPF | **Not found** | picker screens |
| SGM527 | RPG | Available (_SUBPROGRAMS) | school authority Y/N |
| SGM525 | RPG | Available (_SUBPROGRAMS) | date validity |
| DAT505 | RPG | Available (_SUBPROGRAMS) | century split of the run-at date |
| DAT506 | RPG | Available (_SUBPROGRAMS) | year-range validity + message |
| DAT507 | RPG | Available (_SUBPROGRAMS) | date format conversion |
| IDATE | RPG | Available (_SUBPROGRAMS) | calendar validity |
| DATE10 | RPG | Available (CTLSRC; staged copy) | system date with century |
| DATGET | CLP | **Not found** (staged 3-line placeholder only, BIBASSRC/CTLSRC) | system date |
| DATCHG | RPG | **Not found** (staged 3-line placeholder only, BIBASSRC/CTLSRC) | date format conversion |
| MBRGET | RPG | Available (_SUBPROGRAMS, README: SAVED, JDA/CTLSRC) | next work-member name |
| ADDMBR | CLP | Available (_SUBPROGRAMS, README: SAVED, JDA/CTLSRC) | create work member with retry |
| ZAPMBR | CLP | Available (_SUBPROGRAMS, README: SAVED, JDA/CTLSRC) | delete work member (cancel) |
| MENU16 | RPG | Available (staged copy in the SST930 folder; CTLSRC) | OPTIONS 8228 lookup |
| MSGJOBQ | CLP | Available (_SUBPROGRAMS, staged member) | submitted-job confirmation |
| MENU13 | RPG | **Not found** (called by MSGJOBQ) | supplies the confirmation panel captions |
| WRKDLC | PF | Available (_SUBPROGRAMS; MMSRC per the README) | pending-job work file |
| TBLSTR | PF | Available (_SUBPROGRAMS) | school master / existence + name |
| MENUPRF | PF | Available (_SUBPROGRAMS) | user master |
| MENUCTL | PF | Available (_SUBPROGRAMS; CTLSRC) | screen control lines |
| OPTIONS | PF | Available (_SUBPROGRAMS) | option values (job queue) |
| SCHUAL | PF | Available (_SUBPROGRAMS; used via SGM527) | user/school access levels |
| TBLSTX | PF/LF | **Not found** (used by SST632 and SGM527) | extended school table |
| MKTSLP | PF | **Not found** (used by SGM527) | sales team / staff school access |
| MBRROLL | PF | **Not found** (used by MBRGET) | member-name sequence |
| MSGJOBFM | DSPF | **Not found** (used by MSGJOBQ) | confirmation panel |
| SPM156RP / any PRTF | PRTF | **Not found** | print layout of the two listings |

Availability reflects the staged mirror of BIBASSRC (`01_SOURCE_FILE` and
`01_SOURCE_FILE\_SUBPROGRAMS`); no live IBM i search was performed in this
markdown-only build. Note for the record: earlier project notes classified
MBRGET/ADDMBR/ZAPMBR as "Not found"; they are now staged with real content in
`_SUBPROGRAMS` (657 / 2742 / 822 bytes) and are recorded here as Available, with
the README note "SAVED (JDA/CTLSRC)".

---

## Appendix B: Source Code Listing

The three staged members of this module are reproduced in full below. Non-
printable characters (the EBCDIC-derived change marks in the sequence area of
SPM155.RPG) have been normalised to spaces, and trailing blanks have been
trimmed.

### B.1 SPM155CL.CLP (controller, 72 lines)

``
     /************************************************************* +
        PROGRAM NAME: SPM155CL                                      +
        WRITTEN ON  : 20 Sep 2016                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM155                                 +
                                                                    +
      Date    Name   Description                                    +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2
             DCL        VAR(&REPYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&REPYMC)  TYPE(*CHAR) LEN(6)
             DCL        VAR(&REP1)   TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP2)   TYPE(*CHAR) LEN(1)
             DCL        VAR(&MTRNUM) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)

             CALL       PGM(SPM155) PARM(&REPYM &REP1 &REP2 &MTRNUM +
                          &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'KA') THEN(DO)
             GOTO       END1
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&REPYMC)   VALUE(&REPYM)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SPM156JQ) PARM(&REPYMC &REP1 +
                          &REP2 &MTRNUM &MBR1)) JOB(RIAEI_EI) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       PGM(MSGJOBQ) PARM('RIAEI_EI')

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM156JQ) PARM(&REPYMC  +
                          &REP1 &REP2 &MTRNUM &MBR1))      +
                          JOB(RIAEI_EI) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('RIAEI_EI')
             GOTO  END

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM

``

### B.2 SPM155.RPG (selection panel, 360 lines)

``
      *****************************************************************
      * PROGRAM     : SPM155                                          *
      * WRITTEN ON  : 20 Sep 2016                                     *
      * PROGRAMMER  : Janice Tay
      *             :
      *  Date   Name   Description                                    *
      *****************************************************************
     FSPM155FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK                           UC
     FTBLSTR  IF  E           K        DISK
     FMENUPRF IF  E           K        DISK
     FWRKDLC  UF  E           K        DISK                      A
     E*****************************************************************
     E                    DSC     1   3 45
     E                    ERR     1  13 60                ERROR MESSAGES
     I*****************************************************************
     I** User Id
     I           SDS
     I                                      254 263 USERID
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     C*****************************************************************
     C           *ENTRY    PLIST
     C                     PARM           WREPYM  60       Report YM
     C                     PARM           WREP1   1        Rpt 1
     C                     PARM           WREP2   1        Rpt 2
     C                     PARM           MTRNUM  1        Sel Sch?
     C                     PARM           WRUNDT  60       run at date
     C                     PARM           WRUNTM           run at time
     C                     PARM           CANCOD  2        Cancel/Accep
      *
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C*
     C           USERID    CHAINMENUPRF              97
     C  N97                Z-ADDMENUSR    INUSR#  50
     C   97                Z-ADD0         INUSR#
      *
     C                     EXSR INIT
     C           START     TAG
     C                     EXFMTSCRN1
     C                     MOVE *BLANKS   ERROR
     C                     SETOF                     2123
     C                     MOVEA'00000000'*IN,25
     I* Cmd 01 = Return
     C           *INKA     IFEQ '1'
     C                     MOVE 'KA'      CANCOD
     C                     GOTO ENDPGM
     C                     ENDIF
     I*
     I* Cmd 02 = Select school
      * Multi-Select School
      *   Y will be pass back if a/many store/s selected.
     C           *INKB     IFEQ '1'
     C                     CALL 'SST632'
     C                     PARM *BLANK    MTRNUM  1
      *
     C           MTRNUM    IFEQ 'Y'
     C                     Z-ADD0         WTRNUM
     C                     MOVE *BLANKS   WTRNAM
     C                     SETON                     22    write protect
     C                     MOVELDSC,3     WTRNAM
     C                     ELSE
     C                     SETOF                     22
     C                     MOVELDSC,2     WTRNAM
     C                     MOVE 'N'       MTRNUM
     C                     ENDIF
     C                     ENDIF
     C*
     C* Validate entered data
     C  N22                EXSR CHKSTR                     Sch
     C*
     C*
     C* Validate report month
     C           WREPYM    IFEQ *ZERO
     C                     MOVELERR,9     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDIF
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDWREPYM    TEMMM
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
     C                     MOVELERR,10    ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDIF
     C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     23
     C                     GOTO START
     C                     ENDIF
      * Validate report month <= system month
     C           WREPYM    IFGT WSYSYM
     C                     MOVELERR,11    ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDIF
     C* Validate report(s) selected
     C           WREP1     IFNE 'X'
     C           WREP2     ANDNE'X'
     C                     SETON                     27
     C                     MOVELERR,3     ERROR
     C                     GOTO START
     C                     ENDIF
     C*
     C*--------------------To validate schedule date/time
     C** to skip validation if run at date & time are zero
     C*
     C                     Z-ADD0         WRUNCN  10       run at cent
     C                     Z-ADD0         WRUNDT  60       run at date
     C           WWRUND    IFEQ 0
     C           WRUNTM    ANDEQ0
     C                     GOTO SKIP
     C                     ENDIF                           wwrund=0
     C*
     C** to validate run at date
     C*
     C           WWRUND    IFEQ 0
     C                     SETON                     31
     C                     MOVELERR,5     ERROR
     C                     GOTO START
     C                     ELSE                            wwrund<>0
     C*
     C                     CALL 'DAT505'
     C                     PARM 0         WRUNCN           run at cent
     C                     PARM 0         WRUNDT           run at date
     C                     PARM           WWRUND           run at date
     C*
     C                     CALL 'IDATE'
     C                     PARM           WRUNDT           run at date
     C                     PARM *BLANK    ERRYN   1        error y/n?
     C                     PARM 'SYS'     WNFORM           in format
     C           ERRYN     IFEQ 'Y'
     C                     SETON                     31
     C                     MOVELERR,5     ERROR
     C                     GOTO START
     C                     ENDIF                           erryn='y'
     C                     ENDIF                           WWrund=0
     C*
     C** to validate run at date year
     C*
     C                     CALL 'DAT506'
     C                     PARM           WWRUND           run at date
     C                     PARM *BLANK    XERROR  1        error y/n?
     C                     PARM *BLANK    ERRMSG 34        error msg
     C           XERROR    IFEQ 'Y'
     C                     MOVELERRMSG    ERROR
     C                     SETON                     31
     C                     GOTO START
     C                     ENDIF                           xerror='y'
     C*
     C                     Z-ADD0         SCHCEN  10       run at cent
     C                     Z-ADD0         SCHDAT  60       run at date
     C                     CALL 'DATCHG'
     C                     PARM WRUNDT    WNDATE  60       in date
     C                     PARM 'SYS'     WNFORM  3        in format
     C                     PARM 'YMD'     OTFORX  3        out format
     C           SCHDAT    PARM 0         OTDATX  60       out date
     C           SCHCEN    PARM 0         OTCENT  10       out century
     C*
     C** to validate run at date <= current date
     C*
     C           SCHCEN    IFLT XCENT
     C                     SETON                     31
     C                     MOVELERR,6     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen<xcent
     C*
     C           SCHCEN    IFEQ XCENT
     C           SCHDAT    ANDLTXDATE
     C                     SETON                     31
     C                     MOVELERR,6     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen=xcent
     C*
     C** To validate run at time
     C*
     C           WRUNTM    IFEQ 0
     C                     SETON                     32
     C                     MOVELERR,7     ERROR
     C                     GOTO START
     C                     ENDIF                           wruntm=0
     C*
     C           WRUNTM    IFLT 0
     C           WRUNTM    ORGT 235959
     C                     SETON                     32
     C                     MOVELERR,8     ERROR
     C                     GOTO START
     C                     ENDIF                           wruntm<0
     C*
     C           WRUNTM    DIV  100       XMINUT  20       minutes
     C                     Z-ADDWRUNTM    XSECND  20       seconds
     C*
     C           XMINUT    IFGT 59
     C                     SETON                     32
     C                     MOVELERR,8     ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
     C*
     C           XSECND    IFGT 59
     C                     SETON                     32
     C                     MOVELERR,8     ERROR
     C                     GOTO START
     C                     ENDIF                           xsecnd>59
     C*
     C                     TIME           QTIME   60       system time
     C           SCHCEN    IFEQ XCENT
     C           SCHDAT    ANDEQXDATE
     C           WRUNTM    ANDLTQTIME
     C                     SETON                     32
     C                     MOVELERR,8     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen=xcent
     C*
     C           SKIP      TAG
      *
     C  NKG                GOTO START
     C   KG                DO
     C                     EXSR WRTDTA
     C                     MOVE 'OK'      CANCOD
     C                     GOTO ENDPGM
     C                     ENDDO
      *
     C           ENDPGM    TAG
     C                     SETON                     LR
     C                     RETRN
      *****************************************************************
      * WRTDTA - write selections to their respective workfile if
      *            applicable.
      *****************************************************************
     C           WRTDTA    BEGSR
      * Write selected store to the workfile WRKDLC
     C           *IN22     IFNE '1'
     C           WTRNUM    IFNE 0
     C                     MOVE 'Y'       MTRNUM
     C                     Z-ADDWTRNUM    WSTORE
     C           WTRNUM    CHAINWRKDLC               99
     C           *IN99     IFEQ '1'
     C                     WRITERWRKDLC
     C                     ENDIF
     C                     ENDIF
     C*
     C           WTRNUM    IFEQ 0
     C                     MOVE 'N'       MTRNUM
     C                     ENDIF
     C                     ENDIF                            *IN22
     C                     ENDSR
      *****************************************************************
      * CHKSTR - validates if store number entered exist in TBLSTR
      *****************************************************************
     C           CHKSTR    BEGSR
     C*
     C           KEYSTR    KLIST
     C                     KFLD           INUSR#
     C                     KFLD           STRNUM
     C*
     C           WTRNUM    IFEQ *ZEROS
     C                     MOVEL*BLANK    WTRNAM
     C                     MOVELDSC,2     WTRNAM
     C                     ELSE
     C           WTRNUM    CHAINTBLSTR               99
     C           *IN99     IFEQ '1'
     C                     MOVE ERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C                     MOVEL*BLANK    WTRNAM
     C                     MOVELSTRNAM    WTRNAM
     C*
     C                     MOVEL*BLANK    OUTCDA
     C                     CALL 'SGM527'
     C                     PARM INUSR#    QNUSR#  50        User#
     C                     PARM WTRNUM    QTRNUM  30        SchoolCde
     C                     PARM           OUTCDA  1         Y-OK,N-Err
     C           OUTCDA    IFNE 'Y'
     C                     MOVE ERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C                     ENDIF
     C                     ENDSR
      *****************************************************************
      * INIT - Initialise all variable
      *****************************************************************
     C           INIT      BEGSR
     C                     Z-ADD0         WTRNUM
     C                     MOVE *BLANKS   STRNAM
     C                     MOVELDSC,2     WTRNAM
     C                     MOVE 'N'       MTRNUM
     C*
     C*
     C** to retrieve current system date
     C*
     C                     CALL 'DATGET'
     C                     PARM 0         QDATE   60       system date
     C*
     C                     Z-ADD0         XCENT   10       system cent
     C                     Z-ADD0         XDATE   60       system date
     C*
     C                     CALL 'DATCHG'
     C                     PARM QDATE     XNDATE  60       in date
     C                     PARM 'SYS'     XNFORM  3        in format
     C                     PARM 'YMD'     OTFORX  3        out format
     C           XDATE     PARM 0         OTDATX  60       out date
     C           XCENT     PARM 0         OTCENT  10       out century
     C* Get the screen system date with the century inclusive
     C                     CALL 'DATE10'
     C                     PARM           SCDATE           With Century
     C*
     C                     Z-ADD0         SYSDAT  80
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C           SYSDAT    PARM           OTDATE  80       YYYYMMDD    d
     C                     Z-ADD0         WSYSYM  60
     C           SYSDAT    DIV  100       WSYSYM
     C                     ENDSR
     C*****************************************************************
** DSC
(Blank = all)                                               01
(Blank = all authorised schools)                            02
Multi-selected                                              03
** ERR
                School selected does not exist.             01
   You are not authorised to access this school.            02
       At least one report must be selected.                03
                   Please use 'X' only                      04
                Invalid Run at Date entered.                05
         Run at Date cannot be before Current Date.         06
   Run at Time can only be 0 if the Run at Date is blank.   07
               Invalid Run at Time entered.                 08
   Report month must not be blank !                         09
   Report month must be in YYYYMM format.                   10
   Report month must be <= system month.                    11

``

### B.3 SPM155FM.DSPF (screen, 105 lines)

``
     A*%%TS  SD  20160920  083753  TAYLH       REL-V7R1M0  5770-WDS
     A*  91/07/10  16:28:29    TRACY       REL-R03M00  5728-PW1
     A*            14:23:14    QPGMR       REL-R08M00  5714-UT1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      MSGLOC(24)
     A                                      PRINT
     A                                      CF01
     A                                      CF02
     A                                      CF07
     A*  91/07/10  16:28:29    TRACY       REL-R03M00  5728-PW1
     A*            14:23:14    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1
     A*%%TS  SD  20160920  083753  TAYLH       REL-V7R1M0  5770-WDS
     A                                      TEXT('Event performance reporting s-
     A                                      election screen')
     A                                      KEEP
     A                                      BLINK
     A                                  1  3'SPM155'
     A                                      COLOR(WHT)
     A            CTLCTR        40A  O  1 20DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      DSPATR(UL)
     A            ERROR         60A  O 21 10DSPATR(BL)
     A                                      DSPATR(HI)
     A            CTLSCR        78A  O 22  2COLOR(WHT)
     A                                 23  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 23 54'Cmd 07 = Accept Selections'
     A                                      COLOR(WHT)
     A                                  5 10'School........:'
     A                                      COLOR(WHT)
     A            WTRNAM        40A  O  5 35
     A N22                                  DSPATR(UL)
     A                                      COLOR(PNK)
     A                                 10 28'(X)'
     A                                      COLOR(WHT)
     A            WTRNUM         3Y 0B  5 28
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A  22                                  DSPATR(ND)
     A  22                                  DSPATR(PR)
     A N22                                  DSPATR(UL)
     A                                      COLOR(TRQ)
     A            WREPYM         6Y 0B  7 28EDTCDE(4)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      DSPATR(UL)
     A                                      COLOR(TRQ)
     A                                  7 10'Report Month..:'
     A                                      COLOR(WHT)
     A                                  7 35'(YYYYMM)'
     A                                      COLOR(WHT)
     A                                 23 26'Cmd 02 = Multi School'
     A                                      COLOR(WHT)
     A            WREP1          1A  B 11 30
     A  27                                  DSPATR(RI)
     A  27                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                 11 33'1. Details by School,Student Numbe-
     A                                      r'
     A                                      COLOR(GRN)
     A                                 12 33'2. Summary By School'
     A                                      COLOR(GRN)
     A            WREP2          1A  B 12 30
     A  28                                  DSPATR(RI)
     A  28                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A                                 10 10'Report(s) Include'
     A                                      COLOR(WHT)
     A                                 15 10'Run at Date.......:'
     A                                      COLOR(WHT)
     A                                 17 10'Run at Time.......:'
     A                                      COLOR(WHT)
     A                                 15 42'(DD/MM/YYYY)'
     A                                      COLOR(WHT)
     A            WWRUND         8Y 0B 15 30
     A  31                                  DSPATR(RI)
     A  31                                  DSPATR(UL)
     A  31                                  DSPATR(PC)
     A                                      EDTWRD('  /  /    ')
     A            WRUNTM         6Y 0B 17 30
     A  32                                  DSPATR(RI)
     A  32                                  DSPATR(UL)
     A  32                                  DSPATR(PC)
     A                                      EDTWRD('  :  :  ')
     A                                 17 42'(HH:MM:SS)'
     A                                      COLOR(WHT)
     A                                  2 20'      RIA EI Adj To EI Listing    -
     A                                            '
     A                                      COLOR(WHT)
     A                                      DSPATR(RI)

``

### B.4 Shared members read for interface confirmation (not reproduced)

SST632.RPG, SGM527.rpg, SGM525.rpg, DAT505.rpg, DAT506.rpg, DAT507.rpg,
IDATE.rpg, DATE10.rpg, MBRGET.rpg, ADDMBR.clp, ZAPMBR.clp, MENU16.rpg,
MSGJOBQ.CLP and the DDS members WRKDLC.pf, TBLSTR.pf, MENUPRF.pf, MENUCTL.pf,
OPTIONS.pf, SCHUAL.pf are all staged under `01_SOURCE_FILE\_SUBPROGRAMS\`
(MENU16.rpg from the SST930 folder) and are listed here rather than duplicated;
their interfaces are documented in sections 12, 16 and 19.

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions (batch 7: S661-S670) | 2026-12-20 | Built for S663 from staged sources only. Markdown-only build: no image rendering, no mermaid.ink calls, no .docx, no live AS/400 connection. Column-7 comment rule applied (col 7 `*` = comment, `**`/change marks in cols 1-5 or 6 with a blank column 7 = active code). ASCII-only output, LF line endings, figures as mermaid fenced blocks. Sections 8, 9 and 9A embed the standalone Business Rules Wiki, User Stories and ERD documents verbatim. |

---

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition | Where the callee is staged |
|---|---|---|---|---|
| Menu option S663 | SPM155CL | CALL | module entry | module folder |
| SPM155CL | MBRGET | CALL | always (before the panel) | _SUBPROGRAMS |
| SPM155CL | ADDMBR | CALL | always (member creation) | _SUBPROGRAMS |
| SPM155CL | WRKDLC (OVRDBF) | file override | always | _SUBPROGRAMS (DDS) |
| SPM155CL | SPM155 | CALL | always | module folder |
| SPM155 | MENUCTL | OPEN/CHAIN/CLOSE | start-up | _SUBPROGRAMS (DDS) |
| SPM155 | MENUPRF | CHAIN | start-up | _SUBPROGRAMS (DDS) |
| SPM155 | DATGET, DATCHG, DATE10, DAT507 | CALL | INIT | _SUBPROGRAMS (DATGET/DATCHG placeholders only) |
| SPM155 | SST632 | CALL | F2 only | _SUBPROGRAMS |
| SST632 | TBLSTR, TBLSTX, WRKDLC, SGM527 | file / CALL | inside the picker | _SUBPROGRAMS (TBLSTX not found) |
| SPM155 | TBLSTR | CHAIN | school entered (not in picker mode) | _SUBPROGRAMS (DDS) |
| SPM155 | SGM527 | CALL | school entered (CHKSTR) | _SUBPROGRAMS |
| SPM155 | DAT507, SGM525, DAT506 | CALL | report-month validation | _SUBPROGRAMS |
| SPM155 | DAT505, IDATE, DAT506, DATCHG | CALL | schedule validation | _SUBPROGRAMS |
| SPM155 | WRKDLC | CHAIN / WRITE | F7 accept, single-school mode | _SUBPROGRAMS (DDS) |
| SPM155CL | MENU16 | CALL | accept path | SST930 folder |
| SPM155CL | OPTIONS | read via MENU16 | accept path | _SUBPROGRAMS (DDS) |
| SPM155CL | SPM156JQ | SBMJOB (job RIAEI_EI), immediate or SCDDATE/SCDTIME | accept path | **not staged** |
| SPM155CL | MSGJOBQ | CALL | after submit | _SUBPROGRAMS |
| SPM155CL | ZAPMBR | CALL | cancel ('KA') only | _SUBPROGRAMS |

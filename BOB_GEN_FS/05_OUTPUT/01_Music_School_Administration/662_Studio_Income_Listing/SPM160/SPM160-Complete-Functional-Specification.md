# SPM160 -- Studio Income Listing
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

**Studio Income Listing** (menu S662) is the request panel for a pair of studio
income reports: *Details by School,Student/Payer#* (Report 1) and *Summary By
School* (Report 2). The user enters the report month (YYYYMM, never later than
the current month), ticks one or both reports, chooses the school scope -- blank
for all authorised schools, a single school number, or a multi-selection opened
with F2 -- and may schedule the run. On acceptance (F7) the controller
`SPM160CL` submits the batch report job `SPM161JQ` (job name SPM161JQ) to the job
queue named by OPTIONS option 8228, immediately or at the scheduled date/time.

The school selection is persisted as records in a per-invocation member of the
pending-jobs file `WRKDLC` (member name from MBRGET, created by ADDMBR,
overridden for the job step). That member name plus the parameter set is the
entire hand-off to the batch job. Cancelling (F1) returns code KA and the
controller deletes the member again (ZAPMBR).

The listing content, the definition of "studio income" and every database read of
the report itself live inside SPM161JQ, which is **not staged** -- those aspects
are marked "Unable to determine from source code." No print file (PRTF) for the
listing is staged either.

Two facts distinguish this module from its family siblings: there is **no
authorization call anywhere** in the entry path (no SGM580, no GETUSR, no
DEV500), and the requester's identity is **never passed to the batch job**.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM160CL.CLP | 72 | Controller: work-member lifecycle, call to the panel, job-queue lookup, SBMJOB (immediate or scheduled), cancel cleanup |
| SPM160.RPG | 365 | Selection panel: user lookup, school scope modes, month/report/schedule validation, WRKDLC registration, accept/cancel code |
| SPM160FM.DSPF | 103 | Display file: SCRN1 (single record format, 24 x 80) |
| SST632.RPG | 232 | Shared multi-school picker (F2 path): lists TBLSTR schools, TBLSTX-filters and SGM527-checks them, writes WRKDLC |

Line counts are content lines of the staged files (SPM160.RPG: 365 lines, of
which 82 are full comment lines; no column-7 "-" change-comment lines).

### 1.2 Scope

In scope: work-member lifecycle, panel validation and school-scope logic, the
schedule rules, the submission contract to SPM161JQ, and the behaviour of the
multi-school picker. Out of scope / not traceable: SPM161JQ itself (unstaged) and
the ultimate consumer of the WRKDLC member; where those internals matter this
document states: "Unable to determine from source code."

## 2. Program Overview

### 2.1 SPM160CL (CLP, controller, 72 lines)

1. `CALL MBRGET` -> new member name `&MBR1`; `CALL ADDMBR ('WRKDLC' &MBR1)`;
   `OVRDBF FILE(WRKDLC) MBR(&MBR1)` (lines 31-33).
2. `CALL PGM(SPM160)` with the 7-parameter contract (&REPYM &REP1 &REP2 &MTRNUM
   &XRUNDT &XRUNTM &CANCOD) (lines 35-36).
3. `&CANCOD = 'KA'` -> `GOTO END1`: `CALL ZAPMBR ('WRKDLC  ' &MBR1)`; nothing is
   submitted (lines 38-40, 70).
4. Accept: `MENU16` option 8228 -> job queue name in `&CTLQAL`, copied to `&RUNQ`
   (lines 46-50); the decimal month is converted to character `&REPYMC` (line 51).
5. `&XRUNDT = 0` -> `GOTO SCREEN1`: immediate `SBMJOB CMD(CALL PGM(SPM161JQ)
   PARM(&REPYMC &REP1 &REP2 &MTRNUM &MBR1)) JOB(SPM161JQ) JOBQ(&RUNQ)` (lines 53,
   63-66). Otherwise the same SBMJOB plus `SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)`
   (lines 54-58).
6. Both paths call MSGJOBQ with the job name to confirm the submission (lines 59,
   67); `DLTOVR FILE(*ALL)` ends the step (line 71).
7. A commented-out `/* GOTO INTERACT */` (line 42) shows an alternative
   interactive path that is not active (recorded in Modification History).

**No authorization call** anywhere in the controller (no SGM580/GETUSR/DEV500) --
see section 18.

### 2.2 SPM160 (OPM RPG, 365 lines)

| Aspect | Value |
|---|---|
| Files | SPM160FM (CF E WORKSTN); MENUCTL (I E, UC, record-1 CHAIN); TBLSTR (I E K); MENUPRF (I E K); WRKDLC (U F E K, A) -- all externally described |
| E-lists | TTL 1 line x40 (panel title), DSC 3 lines x45 (school captions), ERR 13 lines x60 (messages; only 11 filled) |
| SDS | USERID extracted from job SDS positions 254-263 |
| *ENTRY PLIST | WREPYM 6 0 report month; WREP1/WREP2 report flags; MTRNUM multi-school flag; WRUNDT 6 0 (DDMMYY) / WRUNTM run-at; CANCOD 2 |
| Start-up | OPEN/CHAIN(rec 1)/CLOSE MENUCTL (captions); CHAIN MENUPRF by USERID -> INUSR# (0 if not found); EXSR INIT |
| INIT | WTRNUM=0, blank name, TITLE = TTL,1, WTRNAM = DSC,2, MTRNUM='N'; DATGET -> system date; DATCHG SYS->YMD (XDATE/XCENT); DATE10 -> SCDATE (screen date); DAT507 DMY->YMD (SYSDAT); WSYSYM = SYSDAT/100 (current YYYYMM) |
| Panel loop | EXFMT SCRN1; *INKA cancel; *INKB -> CALL SST632; `N22 EXSR CHKSTR` (school); month checks (DAT507/SGM525/DAT506/WSYSYM); report-flag check; schedule checks (DAT505/IDATE/DAT506/DATCHG); `NKG GOTO START`, `KG DO` accept |
| Accept | EXSR WRTDTA (register school in WRKDLC); CANCOD = 'OK' |
| Declared but unused | data structure TEMDAT/TEMMM/TEMDD is reused for the YYYYMMDD build in the month check (lines 84-89), so the I-spec is in fact used only there |

### 2.3 SPM160FM.DSPF (103 lines)

One record format `SCRN1`: caption line (CTLCTR from MENUCTL) + program id
'SPM160' + clock (SCDATE/TIME), TITLE, School (WTRNAM display + WTRNUM 3Y 0,
EDTCDE(Z)), Report Month (WREPYM 6Y 0, EDTCDE(4), "(YYYYMM)"), Report(s) Include
(WREP1/WREP2 1A with texts "1. Details by School,Student/Payer#" / "2. Summary By
School"), Run at Date (WWRUND 8Y 0, EDTWRD DD/MM/YYYY), Run at Time (WRUNTM 6Y 0,
EDTWRD HH:MM:SS), ERROR line, CTLSCR line, footer "Cmd 01 = Return / Cmd 02 =
Multi School / Cmd 07 = Accept Selections"; CF01 CF02 CF07; KEEP BLINK;
DSPSIZ(24 80 *DS3); CHGINPDFT(CS); MSGLOC(24); PRINT. The record still carries
the inherited text "Event performance reporting selection screen".

## 3. Functional Specification

### 3.1 What the module does (business language)

- Requests one or both studio income reports for one month.
- Offers three school scopes: all authorised schools / one school / picked set.
- Validates month, reports, school and schedule before any job is submitted.
- Registers the picked schools in a dedicated work member and hands it to the
  batch job SPM161JQ (now or scheduled). Removes it again on cancel.

### 3.2 Inputs (panel fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| School | WTRNUM / WTRNAM | 3Y 0 EDTCDE(Z) + name display | no | BR-08, BR-09, BR-10 (V1-V2) |
| Report Month | WREPYM | 6Y 0 EDTCDE(4) YYYYMM | yes | BR-12..BR-15 (V3-V6) |
| Report 1 / Report 2 | WREP1 / WREP2 | 1A ("X") | at least one | BR-16 (V7) |
| Run at Date | WWRUND | 8Y 0 DD/MM/YYYY | no | BR-17..BR-19 (V8-V11) |
| Run at Time | WRUNTM | 6Y 0 HH:MM:SS | with date | BR-20 (V12-V14) |

There are no output parameters other than the return code: the panel gives the
controller the month, both report flags, the scope flag, the schedule date/time
and CANCOD.

### 3.3 Processing (accept path)

On F7 with a clean pass, WRTDTA registers the single-school choice (MTRNUM='Y',
WRKDLC record written when absent) or sets MTRNUM='N' for all-schools mode; in
multi mode SST632 has already written the member. CANCOD='OK' returns to the
controller, which resolves the job queue (MENU16 option 8228) and submits
SPM161JQ -- scheduled when a date was given, immediate otherwise -- then confirms
the queued job via MSGJOBQ.

### 3.4 Outputs

- One WRKDLC member (0..n school records) -- or its deletion on cancel.
- One submitted batch job SPM161JQ (job name SPM161JQ) carrying: month (char),
  both report flags, the scope flag, the member name, and the schedule.
- No printed output from this program; all listings come from the batch job.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S662 (menu number not confirmed from source) | entry, no authorization call |
| Controller | SPM160CL | member lifecycle + SBMJOB |
| Presentation | SPM160FM.SCRN1 | single panel, KEEP/BLINK |
| Application logic | SPM160.RPG | validation + WRKDLC registration |
| Shared picker | SST632 | multi-school selection, writes the member |
| Data access | WRKDLC (W), TBLSTR/MENUPRF/MENUCTL (R) | read-only elsewhere |
| Services | SGM527, SGM525, DAT505/506/507, DATE10, DATGET, DATCHG, IDATE, MENU16, MSGJOBQ, MBRGET, ADDMBR, ZAPMBR | family utilities |
| Batch consumer | SPM161JQ (job SPM161JQ) | NOT STAGED |

## 5. Process Flow

```mermaid
flowchart TD
  A[Menu option S662] --> B[Controller SPM160CL]
  B --> C[MBRGET and ADDMBR create a fresh WRKDLC member]
  C --> D[Selection panel SPM160]
  D --> E{Command key}
  E -->|F1 return| F[Accept code KA]
  F --> G[ZAPMBR deletes the member and no job is submitted]
  E -->|F2 multi school| H[SST632 picker rewrites the member with the picked schools]
  H --> D
  E -->|Enter or other key| I{School month reports schedule all valid}
  I -->|no| D
  I -->|yes| D
  E -->|F7 accept| J[Register school in WRKDLC once and set accept code OK]
  J --> K[Option 8228 through MENU16 gives the job queue]
  K --> L{Run at date supplied}
  L -->|no| M[Submit SPM161JQ to run now]
  L -->|yes| N[Submit SPM161JQ scheduled with SCDDATE and SCDTIME]
  M --> O[MSGJOBQ confirms the queued job SPM161JQ]
  N --> O
```

Figure 1 -- process flow (render separately). Source: identical to the flowchart
in the embedded Business Rules Wiki, section 5.

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | CANCOD='KA' on return | controller GOTO END1: ZAPMBR the member, exit, nothing submitted | CLP 38-40, 70 |
| D2 | *INKA (F1) | CANCOD='KA', GOTO ENDPGM | RPG 50-53 |
| D3 | *INKB (F2) | CALL SST632; MTRNUM='Y' -> WTRNUM=0, blank name, ind 22 on, caption DSC,3 "Multi-selected"; else ind 22 off, caption DSC,2, MTRNUM='N' | RPG 58-72 |
| D4 | ind 22 off | EXSR CHKSTR (school validation runs only outside multi-school mode) | RPG 75 |
| D5 | school 0 (blank) | WTRNAM = DSC,2 "(Blank = all authorised schools)" | RPG 282-284 |
| D6 | school not in TBLSTR | ERR,1 "School selected does not exist.", ind 21, GOTO START | RPG 286-290 |
| D7 | school found | WTRNAM = STRNAM; CALL SGM527 | RPG 292-299 |
| D8 | SGM527 reply <> 'Y' | ERR,2 "You are not authorised to access this school.", ind 21 | RPG 300-304 |
| D9 | WREPYM = 0 | ERR,9, ind 23 | RPG 79-83 |
| D10 | month not a real month (DAT507 YMD->DMY then SGM525) | ERR,10, ind 23 | RPG 84-106 |
| D11 | month year outside option range (DAT506) | DAT506 34-char text written straight into ERROR, ind 23 | RPG 108-116 |
| D12 | WREPYM > WSYSYM | ERR,11, ind 23 | RPG 117-122 |
| D13 | WREP1 <> 'X' and WREP2 <> 'X' | ERR,3, ind 27 | RPG 124-129 |
| D14 | WWRUND = 0 and WRUNTM = 0 | GOTO SKIP -- all schedule checks bypassed, WRUNDT stays 0 (immediate run) | RPG 134-139, 240 |
| D15 | date 0 with time set | ERR,5, ind 31 | RPG 143-146 |
| D16 | date split by DAT505 then IDATE says invalid | ERR,5, ind 31 | RPG 149-162 |
| D17 | date year outside option range (DAT506) | DAT506 text into ERROR, ind 31 | RPG 167-175 |
| D18 | DATCHG SYS->YMD then century < system century, or same century and date < system date | ERR,6, ind 31 (today allowed) | RPG 177-199 |
| D19 | WRUNTM = 0 with a date present | ERR,7, ind 32 | RPG 203-207 |
| D20 | WRUNTM < 0 or > 235959 | ERR,8, ind 32 | RPG 209-214 |
| D21 | minutes > 59 or seconds > 59 | ERR,8, ind 32 | RPG 216-229 |
| D22 | scheduled day = today and WRUNTM < system TIME | ERR,8, ind 32 (equal is allowed) | RPG 231-238 |
| D23 | not F7 | GOTO START (panel redisplayed) | RPG 242 |
| D24 | F7 | EXSR WRTDTA, CANCOD='OK', GOTO ENDPGM | RPG 243-246 |
| D25 | WRTDTA, ind 22 off and WTRNUM <> 0 | MTRNUM='Y'; WSTORE=WTRNUM; CHAIN WRKDLC, write when the school is not present | RPG 258-265 |
| D26 | WRTDTA, WTRNUM = 0 | MTRNUM='N' (no member rows) | RPG 268-270 |
| D27 | CLP: &XRUNDT = 0 | GOTO SCREEN1 -> SBMJOB without SCDDATE/SCDTIME | CLP 53, 63-66 |
| D28 | CLP: &XRUNDT <> 0 | SBMJOB with SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) | CLP 54-58 |

Indicator map: 21 school error (relaxes WTRNUM), 22 multi-selected (WTRNUM hidden
and protected, WTRNAM underline off, CHKSTR skipped), 23 report-month error, 27
report-flag error on WREP1, **28 report-flag attribute on WREP2 -- never set by
the program**, 31 schedule-date error, 32 schedule-time error; *INKA/*INKB/*INGK =
F1/F2/F7. After every EXFMT the program clears ERROR, resets 21 and 23 and clears
25-32 (`MOVEA '00000000' *IN,25`, line 48); 22, 27, 31 and 32 persist until their
own path changes them.

## 7. State Transitions

The module keeps no persistent state beyond the WRKDLC member. Lifecycle of one
invocation: MEMBER_CREATED -> PANEL (loop: validated / re-prompted / multi-select
fill) -> CANCELLED (member DELETED) or ACCEPTED (member FILLED, JOB SUBMITTED
immediately or SCHEDULED; member later consumed by SPM161JQ -- exact post-
submission state "Unable to determine from source code."). Indicators are the
only intra-session state; the error indicators are reset on every panel pass.

## 8. Business Rules

# Studio Income Listing

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S662 | Primary Program: SPM160 | Controller: SPM160CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Studio Income
Listing** module (menu S662). The module is the selection panel for a pair of
studio income reports: the user chooses the report month, which of the two
reports to produce, which schools the listing covers, and (optionally) a future
run date and time. On acceptance the controller submits the batch report job
**SPM161JQ** -- immediately, or scheduled to the chosen date and time. The
report generation itself lives entirely inside SPM161JQ, whose source is not
staged; what this module governs is the selection, validation, school
registration and job-submission behaviour.

The content is derived strictly from the staged source:

- `SPM160CL.CLP` (controller, 72 lines)
- `SPM160.RPG` (selection panel, 365 lines; 82 lines are full comments, no
  modification-history comment lines)
- `SPM160FM.DSPF` (display file, 103 lines, one record format: SCRN1)
- `SST632.RPG` (staged shared multi-school picker, 232 lines, used by the F2
  path)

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

Studio income (studio booking and lesson revenue) is reported monthly at two
levels of detail. This module is the request point for both:

- **Report 1 -- Details by School, Student/Payer#**: the individual income
  lines, broken down by school and by the student or payer reference.
- **Report 2 -- Summary By School**: the per-school summary.

Both reports are produced by one batch job, **SPM161JQ**, which receives the
report month, the two report flags, a school-scope flag and the name of a work
member that lists the selected schools. What the job actually prints is
"Unable to determine from source code." -- SPM161JQ is not among the staged
sources and no report writer member (PRTF) is staged for it either.

The interactive panel offers: a school field (blank = all schools, a 3-digit
school number, or a multi-selection opened with F2), the report month (YYYYMM,
never in the future), the two report check-boxes, and the schedule fields
(Run at Date DD/MM/YYYY, Run at Time HH:MM:SS). The command legend printed at
the bottom of the screen -- "Cmd 01 = Return", "Cmd 02 = Multi School",
"Cmd 07 = Accept Selections" -- means **F1, F2 and F7** (Cmd 01 = F1, Cmd 02 =
F2, Cmd 07 = F7); those are the only three command keys the screen accepts.

## 2. How to Access This Module

The module is reached from the finance/studio menu as option **S662** (the
exact menu number and menu file are: Unable to determine from source code.).
The menu calls the controller `SPM160CL`, which creates a fresh work member in
the pending-job file `WRKDLC` and then runs the panel `SPM160`.

**No authorization call.** `SPM160CL` contains no call to `SGM580`, `GETUSR` or
`DEV500` -- the whole controller (72 lines) goes straight from the work-member
setup to the panel call (SPM160CL.CLP lines 31-36). Entry is therefore guarded
only by the calling menu and by IBM i object authority; school-level checking
happens inside the panel (section 9). This matches the closest sibling modules
S661/SPM122 and differs from, for example, S651/SPM798, whose controller does
call SGM580.

## 3. User Stories

Summarised here; the full stories with acceptance criteria are in
`SPM160-User-Stories.md` (and embedded verbatim in the Complete Functional
Specification, section 9):

- **US-01** Request the monthly studio income listing (detail and/or summary).
- **US-02** Choose which of the two reports the run produces.
- **US-03** Decide the school scope: all schools, one school, or a picked set.
- **US-04** Run now, or book the job for a later date and time.
- **US-05** Stay inside my school authority when naming a school.
- **US-06** Cancel cleanly, leaving nothing behind.
- **US-07** Have the accepted request turned into a queued batch job and be
  told that it was queued.

## 4. Business Rules

### BR-01 -- Every invocation gets its own fresh work member

The controller calls `MBRGET` for a new member name, `ADDMBR` to create that
member in the pending-job file `WRKDLC`, and `OVRDBF FILE(WRKDLC) MBR(&MBR1)`
so the panel and the school picker read and write only that member
(SPM160CL.CLP lines 31-33). `MBRGET` builds the name as "M" plus a rolling
number kept in its own control file (MBRGET.RPG lines 5-11).

### BR-02 -- The panel parameters are the whole hand-off

`SPM160` is called with seven parameters: the report month (&REPYM, 6-digit
YYYYMM), the Report 1 and Report 2 check-box flags, the multi-school flag
(&MTRNUM), the run-at date, the run-at time, and the cancel/accept code
(&CANCOD), which comes back as 'KA' (cancelled), 'OK' (accepted) or blanks
(SPM160CL.CLP lines 10-16, 35-36; SPM160.RPG *ENTRY PLIST lines 26-33).

### BR-03 -- No authorization check at entry

Neither `SPM160CL` nor `SPM160` calls an authorization program (no `SGM580`, no
`GETUSR`, no `DEV500`). Access control is the menu itself plus IBM i object
authority, and the school-level checks of BR-09/BR-10 (SPM160CL.CLP whole
file; SPM160.RPG whole file).

### BR-04 -- Cancel deletes the work member; accept leaves it in place

If the panel returns 'KA' the controller jumps to END1 and calls `ZAPMBR` to
delete the work member; nothing is submitted. An accepted run leaves the member
so the batch job can read it; the module never deletes an accepted member
(SPM160CL.CLP lines 38-40, 56-58, 63-66, 70).

### BR-05 -- Accept submits SPM161JQ to the configured job queue

After an accept the controller reads system option **8228** through `MENU16`
and uses the returned alpha value as the target job queue; it then submits
`CALL PGM(SPM161JQ) PARM(&REPYMC &REP1 &REP2 &MTRNUM &MBR1)` under the job name
`SPM161JQ`. A scheduled run adds `SCDDATE`/`SCDTIME`; a run with no schedule
date is released to the queue immediately (SPM160CL.CLP lines 46-58, 63-66).
The report month is converted to character before submission, so the batch job
receives the month as text.

### BR-06 -- The submission is announced to the user

Both submission paths call `MSGJOBQ` with the job name 'SPM161JQ' to display
the "job submitted" confirmation screen before the controller ends
(SPM160CL.CLP lines 59, 67; MSGJOBQ.CLP displays the job name with menu
captions from `MENU13`).

### BR-07 -- The signed-on user must exist in the user master MENUPRF

The panel chains the user master `MENUPRF` by the signed-on user profile (read
from the job) and takes the internal user number `MENUSR`; when the profile is
not found the number silently becomes 0 (SPM160.RPG lines 19-20, 39-41). With
user number 0 the authority check of BR-10 can never succeed (SGM527 returns
nothing for user 0), so the failure message blames the school rather than the
missing user record -- see section 11.

### BR-08 -- School scope has exactly three modes

(a) **School left blank** -- the screen shows the caption "(Blank = all
authorised schools)" and an accepted run sets the multi-school flag to 'N', so
the batch job is not given a school list (SPM160.RPG INIT line 317, CHKSTR
lines 282-285, WRTDTA lines 268-270).
(b) **A 3-digit school number typed** -- validated by BR-09 and BR-10, and
registered in the work member on accept (BR-21).
(c) **F2 multi-selection** -- opens the shared picker `SST632`; if at least one
school was picked, the school number field is write-protected and replaced by
the caption "Multi-selected" (SPM160.RPG lines 58-72).

Note the two "(blank)" captions in the message lists: the list also holds an
unused entry "(Blank = all)" which the program never displays (SPM160.RPG line
351; the program uses only DSC,2 and DSC,3).

### BR-09 -- A typed school must exist in the school master

The school validation runs only when the panel is not in multi-school mode (the
routine is invoked with the multi-select write-protect indicator off, SPM160.RPG
line 75). The school number is looked up in the school master `TBLSTR`; a miss
gives "School selected does not exist." and locks the school field. A hit
displays the school's name next to the number (SPM160.RPG CHKSTR lines 286-293,
307; ERR list line 355; DSC/TTL lists lines 348-353). The lookup is by school
number alone -- the two-field key list the program also defines (user number +
school number) is not the operand of the chain and has no effect (SPM160.RPG
lines 278-280 vs 286; TBLSTR is keyed on STRNUM only, TBLSTR.pf line 99).

### BR-10 -- A typed school must also be authorised for this user

After the master lookup succeeds the panel calls `SGM527` with (internal user
number, school number). Any reply other than 'Y' gives "You are not authorised
to access this school." and locks the school field (SPM160.RPG lines 295-304).
`SGM527` answers 'Y' when the user has a direct school-authority row in
`SCHUAL` for that school, or a sales-team profile of type 'C' whose school
passes the `TBLSTX` status test (SGM527.RPG lines 44-82).

### BR-11 -- The multi-school picker replaces the member contents and answers yes or no

F2 calls `SST632` (SPM160.RPG lines 58-60). The picker lists the schools from
`TBLSTR`, keeps only those whose `TBLSTX` status indicator is 'Y', asks the
same `SGM527` authority question for each, and on accept writes one `WRKDLC`
record per ticked school -- deleting records that were unticked (SST632.RPG
GETDTA lines 109-144, WRTFLE lines 212-231). Returning out of the picker with
F1 **deletes every record** from the member and answers 'N' (SST632.RPG
CLRFLE lines 181-188, main line 59-63). The panel then re-displays either
"Multi-selected" (answer 'Y') or the blank-equals-all caption with the flag set
to 'N' (SPM160.RPG lines 62-70).

### BR-12 -- The report month is mandatory

A zero report month gives "Report month must not be blank !" and locks the
month field (SPM160.RPG lines 79-83; ERR list line 363).

### BR-13 -- The report month must be a real calendar month

The YYYYMM value is expanded to the first day of that month and converted by
`DAT507`; the converted date is format-checked by `SGM525`. A format failure
gives "Report month must be in YYYYMM format." and locks the field (SPM160.RPG
lines 84-106; DAT505-style conversion utilities DAT507.RPG, SGM525.RPG).

### BR-14 -- The report month year must lie inside the configured year range

`DAT506` checks the year against the from-year and to-year held in the system
option table (options 9911 and 9912); when it fails, the utility's own 34-
character message is shown on the error line and the month field is locked
(SPM160.RPG lines 108-116; DAT506.RPG lines 20-45).

### BR-15 -- The report month may never be in the future

The entered month is compared with the current system month (derived at panel
start from the system date, `DATE10` + `DAT507`, divided by 100 to YYYYMM); a
month greater than the current month gives "Report month must be <= system
month." (SPM160.RPG lines 117-122, 334-345; ERR list line 365). The current
month itself is allowed.

### BR-16 -- At least one report must be marked with X

If neither Report 1 nor Report 2 contains 'X', the panel shows "At least one
report must be selected." and flags the check-boxes (SPM160.RPG lines 124-129;
ERR list line 357). Note: any character that is not 'X' still satisfies "not
blank", so a stray character such as 'Y' or '1' in a check-box passes this
test and is passed on to the batch job; the message "Please use 'X' only"
exists in the message list but is never triggered (SPM160.RPG line 358 -- dead
message, section 11).

### BR-17 -- No schedule means run now

When both Run at Date and Run at Time are zero all schedule validation is
skipped; the panel accepts straight away and the controller submits the job to
the queue without `SCDDATE`/`SCDTIME`, i.e. as soon as the queue releases it
(SPM160.RPG lines 131-139; SPM160CL.CLP lines 53, 63-66). The screen starts
with both schedule fields empty -- there is no pre-filled date on this panel.

### BR-18 -- A scheduled date must be complete, real and inside the year range

Once a schedule value is present: a zero Run at Date with a time entered gives
"Invalid Run at Date entered."; the DD/MM/YYYY value is split into century and
short date by `DAT505` and calendar-checked by `IDATE` (failure gives the same
message); the year is then range-checked by `DAT506`, which supplies its own
message (SPM160.RPG lines 141-175).

### BR-19 -- A scheduled date cannot be in the past

The scheduled date is converted by `DATCHG` to the internal year-month-day
form and compared with the system date obtained the same way at panel start.
An earlier date -- century first, then date -- gives "Run at Date cannot be
before Current Date."; today is allowed (SPM160.RPG lines 177-199, 322-333).

### BR-20 -- A scheduled time is required with a date, must be a real clock time, and must still lie in the future today

Zero Run at Time with a date present gives "Run at Time can only be 0 if the
Run at Date is blank."; a time below 0 or above 235959, or with a minute or
second part above 59, gives "Invalid Run at Time entered."; and when the
scheduled day is today, a time earlier than the current system time is also
rejected with "Invalid Run at Time entered." (a time equal to "now" is
accepted) (SPM160.RPG lines 201-238).

### BR-21 -- Accepting registers the named school once and releases the job

On F7 (Cmd 07) the panel registers the typed school: the multi-school flag is
set to 'Y', the school is placed in the work-record store field, and a
`WRKDLC` record is written **only if that school is not already registered**
in the member -- so repeated accepts do not duplicate rows. A zero school
number sets the flag to 'N' instead. The school field is not touched in
multi-school mode, because `SST632` already wrote the member. The accept code
becomes 'OK' and the program returns to the controller (SPM160.RPG lines
240-247, 256-272). Only the school number is stored; the remaining fields of
the work record (department and charge amounts) are left at zero (WRKDLC.pf
lines 3-10; SST632.RPG lines 156-157).

### BR-22 -- Screen identity, captions and messages come from shared sources

The two control lines come from the menu control file `MENUCTL` (chained once
at start); the screen title is the message-list entry "Studio Income Listing";
the school captions are "(Blank = all authorised schools)" and
"Multi-selected"; the date and time are shown in the header (SPM160.RPG lines
35-37, 313-317, 348-353; SPM160FM.DSPF lines 20-44).

### BR-23 -- Exactly three command keys are recognised

The display file enables command function keys 01, 02 and 07 only, and the
program tests the matching indicators F1, F2 and F7. The screen legend
"Cmd 01 / Cmd 02 / Cmd 07" therefore means **F1 = Return, F2 = Multi School,
F7 = Accept Selections** (SPM160FM.DSPF lines 9-11, 35-38, 65; SPM160.RPG
lines 47-48, 50, 58, 242-247). No other command key is enabled on the screen,
so any other key simply redisplays the panel; the panel's own error and control
indicators (21, 23 and 25-32) are reset at the top of every pass (SPM160.RPG
lines 47-48).

## 5. Process Flow

1. Menu option S662 calls `SPM160CL`: new `WRKDLC` member via `MBRGET` +
   `ADDMBR`, `OVRDBF` to it (no authorization call).
2. `SPM160`: `MENUCTL` captions, `MENUPRF` user-number lookup, INIT (defaults,
   system date, current YYYYMM).
3. Panel loop on SCRN1: F1 cancels; F2 opens the `SST632` picker; Enter (or any
   other key) re-validates and re-displays; F7 accepts.
4. Validation order on every pass: school (school master + `SGM527`
   authority), report month (real month, year range, not in the future),
   report check-boxes, schedule date and time.
5. F7 accept: register the single school in the work member (single-school
   mode), accept code 'OK'.
6. Controller: cancel -> `ZAPMBR` and exit; accept -> resolve the job queue
   from option 8228 via `MENU16`, submit `SPM161JQ` immediately or scheduled,
   announce it with `MSGJOBQ`, then `DLTOVR FILE(*ALL)`.

```mermaid
flowchart TD
  A[Menu option S662] --> B[Controller SPM160CL]
  B --> C[MBRGET and ADDMBR create a fresh WRKDLC member]
  C --> D[Selection panel SPM160]
  D --> E{Command key}
  E -->|F1 return| F[Accept code KA]
  F --> G[ZAPMBR deletes the member and no job is submitted]
  E -->|F2 multi school| H[SST632 picker rewrites the member with the picked schools]
  H --> D
  E -->|Enter or other key| I{School month reports schedule all valid}
  I -->|no| D
  I -->|yes| D
  E -->|F7 accept| J[Register school in WRKDLC once and set accept code OK]
  J --> K[Option 8228 through MENU16 gives the job queue]
  K --> L{Run at date supplied}
  L -->|no| M[Submit SPM161JQ to run now]
  L -->|yes| N[Submit SPM161JQ scheduled with SCDDATE and SCDTIME]
  M --> O[MSGJOBQ confirms the queued job SPM161JQ]
  N --> O
```

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`
> Mermaid source: the flowchart TD block above (also section 5 of the Complete
> Functional Specification).

## 6. Validation Rules

| # | Field / condition | Rule | Message / screen effect | Source |
|---|---|---|---|---|
| V1 | School number | must exist in the school master TBLSTR | ERR,1 "School selected does not exist." | RPG 286-291 |
| V2 | School number | SGM527 must answer Y for this user | ERR,2 "You are not authorised to access this school." | RPG 295-304 |
| V3 | Report month | required (not zero) | ERR,9 "Report month must not be blank !" | RPG 79-83 |
| V4 | Report month | must be a real month (DAT507 + SGM525) | ERR,10 "Report month must be in YYYYMM format." | RPG 84-106 |
| V5 | Report month | year inside the configured range (DAT506) | utility's own message | RPG 108-116 |
| V6 | Report month | not later than the current month | ERR,11 "Report month must be <= system month." | RPG 117-122 |
| V7 | Reports | at least one marked with X | ERR,3 "At least one report must be selected." | RPG 124-129 |
| V8 | Run at date | required when a time was entered | ERR,5 "Invalid Run at Date entered." | RPG 143-146 |
| V9 | Run at date | must be a real calendar date (DAT505 + IDATE) | ERR,5 | RPG 149-163 |
| V10 | Run at date | year inside the configured range (DAT506) | utility's own message | RPG 167-175 |
| V11 | Run at date | not before today (today allowed) | ERR,6 "Run at Date cannot be before Current Date." | RPG 188-199 |
| V12 | Run at time | required when a date was entered | ERR,7 "Run at Time can only be 0 if the Run at Date is blank." | RPG 203-207 |
| V13 | Run at time | 0 to 235959 with minutes and seconds at most 59 | ERR,8 "Invalid Run at Time entered." | RPG 209-229 |
| V14 | Run at time today | must be later than the current system time | ERR,8 | RPG 231-238 |
| V15 | Schedule pair | both blank means no schedule at all and an immediate run | none | RPG 136-139; CLP 53 |

## 7. Data Entities

| Entity | Physical file | Role in this module |
|---|---|---|
| Pending-job work file | WRKDLC (multi-member) | One member per invocation; one record per selected school (school number only) |
| School master | TBLSTR | School existence check and school-name display |
| School authority | SCHUAL | Direct user-to-school authority rows, read inside SGM527 |
| School status | TBLSTX | Status filter applied inside SGM527 and the SST632 picker (not staged) |
| User master | MENUPRF | Internal user number for the signed-on profile |
| Menu control | MENUCTL | Screen header and footer caption lines |
| System options | OPTIONS | Option 8228 names the target job queue (read via MENU16) |
| Member-roll control | MBRROLL | Sequence source for the work member name (used inside MBRGET; not staged) |
| Screen file | SPM160FM | One record format SCRN1 (display file, not a data entity) |
| Studio income detail | Unable to determine from source code | The income records the batch job SPM161JQ lists (job not staged) |

Field-level detail is in the Complete Functional Specification, sections 12 and
9A, and in `SPM160-ERD.md`.

## 8. External Interfaces

### Programs Called by This Module

| Program | Direction | When | Purpose |
|---|---|---|---|
| SPM161JQ | Out (SBMJOB, job name SPM161JQ) | after accept | the batch report job; **source not staged** |
| SST632 | Out (CALL) | F2 | multi-school picker; rewrites the work member |
| SGM527 | Out (CALL) | school typed; also inside SST632 | school authority Y/N answer |
| SGM525 | Out (CALL) | report month check | date format validity |
| DAT507 | Out (CALL) | INIT and month check | date format conversion |
| DAT506 | Out (CALL) | month and schedule date | year-range validity plus message |
| DAT505 | Out (CALL) | schedule date | DDMMYYYY split into century and short date |
| IDATE | Out (CALL) | schedule date | calendar validity |
| DATCHG | Out (CALL) | INIT and schedule date | date format conversion (staged stub only) |
| DATGET | Out (CALL) | INIT | retrieve the system date (staged stub only) |
| DATE10 | Out (CALL) | INIT | current date with century for the header |
| MBRGET | Out (CALL, via CLP) | start | next work member name |
| ADDMBR | Out (CALL, via CLP) | start | create the work member |
| ZAPMBR | Out (CALL, via CLP) | cancel only | delete the work member |
| MENU16 | Out (CALL, via CLP) | after accept | OPTIONS option 8228 lookup (job queue name) |
| MSGJOBQ | Out (CALL, via CLP) | after submit | "job submitted" confirmation screen |

### Database Files Used

| File | Access | Notes |
|---|---|---|
| WRKDLC | overwrite to one member; add records | the school list handed to the batch job |
| TBLSTR | read (chain) | school master (name, existence) |
| MENUPRF | read (chain) | internal user number |
| MENUCTL | read (chain record 1, update-capable but never updated) | caption lines |
| OPTIONS | read via MENU16 | option 8228 |
| SCHUAL, TBLSTX, MBRROLL, OPTIONX | read indirectly, inside SGM527 / SST632 / MBRGET / DAT506 | not all staged |

## 9. Security and Authorization

- **No entry-level authorization call** at all (no SGM580, no GETUSR, no
  DEV500): a user who can call SPM160 directly bypasses any menu gate -- the
  only remaining control is IBM i object authority.
- **School-level control is inside the panel**: existence in the school master
  (BR-09) plus the SGM527 authority answer (BR-10). In multi-school mode the
  picker applies the same SGM527 check before a school can be ticked
  (SST632.RPG lines 118-141).
- **All-schools mode performs no per-school filtering in this module**: a blank
  school field sets the scope flag to 'N' and no school rows are written, so
  the meaning of "all" is decided by SPM161JQ -- "Unable to determine from
  source code."
- **The user's identity is not passed to the batch job.** The submitted command
  carries only the month, the two report flags, the scope flag and the member
  name (SPM160CL.CLP lines 56-58, 63-66); the internal user number never leaves
  the panel. Whether SPM161JQ applies any school restriction of its own is
  "Unable to determine from source code."
- An unregistered profile (not in MENUPRF) is not reported: user number 0 is
  used and every school entry then fails with the "does not exist" / "not
  authorised" messages (BR-07).

## 10. Error Messages

| Ref | Text (verbatim from the panel message list) |
|---|---|
| ERR,1 | School selected does not exist. |
| ERR,2 | You are not authorised to access this school. |
| ERR,3 | At least one report must be selected. |
| ERR,4 | Please use 'X' only (defined, never triggered) |
| ERR,5 | Invalid Run at Date entered. |
| ERR,6 | Run at Date cannot be before Current Date. |
| ERR,7 | Run at Time can only be 0 if the Run at Date is blank. |
| ERR,8 | Invalid Run at Time entered. |
| ERR,9 | Report month must not be blank ! |
| ERR,10 | Report month must be in YYYYMM format. |
| ERR,11 | Report month must be <= system month. |
| ERR,12 | (message list reserves 13 entries; entries 12 and 13 are blank) |
| ERR,13 | (blank) |

In addition, `DAT506` places its own 34-character year-range message on the
error line (report month and run-at date), and `SGM527` failures are reported
through ERR,2 rather than by the authority program itself.

## 11. Known Gaps and Business Risks

1. **SPM161JQ is not staged.** The report contents, layout, file selection and
   any school scoping inside the job cannot be documented -- "Unable to
   determine from source code." No PRTF for it is staged either.
2. **No entry authorization call** in the controller (section 9); this is a
   documented deviation from other listing modules such as S651/SPM798.
3. **The internal user number is never handed to the batch job**, so the
   listing scope cannot be tied to the requester from the submitted parameters
   alone (BR-05, section 9).
4. **MENUPRF misses are silent** (user number 0, BR-07): the message the user
   sees blames the school, not the missing user record.
5. **Check-box values other than 'X' pass validation** (BR-16). The ERR,4
   message "Please use 'X' only" is dead text; whatever character was typed is
   forwarded to SPM161JQ.
6. **A dead two-field key list** (user number + school number) sits in the
   school-validation routine (BR-09). Readers of the source may wrongly believe
   the school check is user-specific when it is a plain school-master lookup.
7. **Accepted work members are never cleaned up by this module** (BR-04). If
   SPM161JQ does not delete them, obsolete members accumulate in WRKDLC.
8. **The scheduled run passes a 6-digit DDMMYY date to SCDDATE**
   (SPM160CL.CLP lines 53-58) while the panel's internal date handling relies
   on the shared `DATCHG`/`DATGET` utilities, which are staged only as 3-line
   placeholders. Whether the scheduled date is interpreted with the same field
   order as the panel produced it: "Unable to determine from source code."
9. **The job-queue variable is 8 characters** while the option value read from
   OPTIONS is 10 (SPM160CL.CLP lines 23, 29, 50): a queue name longer than 8
   characters would be truncated at run time.
10. **Screen debris**: the panel carries a leftover record description
    "Event performance reporting selection screen", a declared but unused print
    portion, an unused caption "(Blank = all)", an unused screen indicator on
    the Report 2 check-box, and two blank message slots (SPM160FM.DSPF lines
    8, 16-17, 81-83; SPM160.RPG lines 16, 351, 355-365).

## 12. Considerations for Modernisation

1. Keep the three school-scope modes and the "member as hand-off" only until a
   parameter table or direct export replaces the work file; then retire
   WRKDLC together with MBRGET/ADDMBR/ZAPMBR and the MBRROLL counter.
2. Add a real entry authorization gate (the family-standard SGM580 call), and a
   distinct "user not registered" message instead of the silent user number 0.
3. Enforce the check-box domain ('X' or blank) and either wire ERR,4 or delete
   it; pass typed report selections as explicit booleans to the report service.
4. Pass the requester's identity to the report job so that a "all authorised
   schools" run can be scoped and audited.
5. Scheduling maps directly onto a modern job scheduler: the SCDDATE/SCDTIME
   pair plus the MSGJOBQ confirmation becomes a submit-and-confirm service with
   a typed date/time value instead of DDMMYY digits.
6. Replace the shared date utilities (DATGET, DATCHG, DATE10, DAT505, DAT506,
   DAT507, SGM525, IDATE) with native date/time handling, and replace the
   OPTIONS option-8228 job-queue lookup with configuration.
7. Recover or rebuild SPM161JQ first: the module cannot be re-platformed
   end-to-end while the report generator is unknown.

## 13. Modification History

| Date | Change |
|---|---|
| 1991-07-10 / 1994-era markers | The display file still carries pre-existing source markers (TRACY REL-R03M00, QPGMR REL-R08M00) inherited from a recycled screen source; the record description "Event performance reporting selection screen" is a leftover of that origin (SPM160FM.DSPF lines 2-3, 12-13, 16-17). |
| 2016-12-29 | SPM160 and SPM160CL written by Janice Tay (source headers; DSPF record timestamp 20161229). |
| 2017-01-05 | Last recorded save of SPM160FM.DSPF (%%TS header, TAYLH). |
| (none since) | The modification-history header block of both the RPG and the CLP is present but empty -- no changes are documented in the source. No column-7 modification-comment lines exist in the RPG (0 of 365 lines). |
| 2026-12-20 | This reverse-engineered document generated from the staged sources (SPM160CL.CLP 72 lines, SPM160.RPG 365 lines, SPM160FM.DSPF 103 lines, SST632.RPG 232 lines). |

## 9. User Stories

# Studio Income Listing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document states what the **Studio Income Listing** module (SPM160CL /
SPM160, menu option S662) does for the people who use it. Each story is written
in plain business language in the form "As a [role], I want to [do something],
so that [business outcome]", followed by acceptance criteria that can be tested
against the shipped behaviour.

Every statement is traceable to the staged source of this module
(`SPM160CL.CLP`, `SPM160.RPG`, `SPM160FM.DSPF`) and, for the shared pieces it
relies on, to the staged sources of the multi-school picker and the shared
utilities. Where the source cannot prove something the document says exactly:
"Unable to determine from source code." The batch report job **SPM161JQ** is
not staged, so everything about the printed listing itself is out of scope.

---

## Metadata

| Field | Value |
|---|---|
| Module | Studio Income Listing (S662) |
| Primary Program | SPM160 (OPM RPG selection panel, 365 lines) |
| Controller | SPM160CL (CLP, 72 lines) |
| Batch report job | SPM161JQ, submitted as job name SPM161JQ (source not staged) |
| Screen | SPM160FM, record format SCRN1 (24 x 80) |
| Menu | Music School Administration -- studio/finance section; exact menu number Unable to determine from source code |
| Business area | Music School Administration -- Studio income / finance reporting |
| Primary users | Finance and school administration users who run studio income reports |
| Entry authorization | None in the staged entry path (no SGM580, no GETUSR, no DEV500) |
| Data written | One work member in WRKDLC (one record per selected school) |
| Document version | 2.0 (Business View) |
| Generated | December 2026 |
| Source files | SPM160CL.CLP, SPM160.RPG, SPM160FM.DSPF (staged); SST632.RPG (shared picker) |

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic E1 -- Requesting the listing | US-01, US-02 | Open the panel, choose the month, choose the report(s) |
| Epic E2 -- School scope | US-03, US-04 | All schools / one school / picked set, inside my school authority |
| Epic E3 -- Scheduling | US-05 | Run now or book the job for a later date and time |
| Epic E4 -- Control of the request | US-06 | Accept once, or cancel without leaving anything behind |
| Epic E5 -- Getting the job under way | US-07 | Automatic submission to the print job queue plus confirmation |

---

## How to Access This Module

The module is opened from the studio/finance section of the Music School
Administration menu as option **S662 "Studio Income Listing"** (exact menu
number: Unable to determine from source code.). The menu runs the controller
`SPM160CL`, which prepares a private work member and then displays the panel
SCRN1.

| Menu | Option | Called program |
|---|---|---|
| Music School Administration (studio/finance section) | S662 (menu number not confirmed from source) | SPM160CL |

**Access check:** the staged entry path performs no authorization call -- the
controller goes directly from work-member setup to the panel call
(SPM160CL.CLP lines 31-36). Entry therefore depends on the menu being
presentation-restricted and on IBM i object authority for SPM160CL / SPM160;
school-level control is enforced later, on the panel (US-04).

**Command keys on every screen:** Cmd 01 = F1 (Return), Cmd 02 = F2 (Multi
School), Cmd 07 = F7 (Accept Selections). No other command key is enabled.

---

## Epic E1 -- Requesting the Listing

---

### US-01 | Request the monthly studio income listing

**As a** finance or school administration user,
**I want to** open the Studio Income Listing screen and choose the report month,
**so that** the studio income of a specific month can be listed for review or
month-end close.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module, then the screen appears with the title "Studio Income
  Listing", the program reference 'SPM160', the current date (DD/MM/YYYY) and
  the current time, the school field showing the caption "(Blank = all
  authorised schools)", an empty report month, both report check-boxes empty,
  and both schedule fields empty -- nothing is pre-filled and nothing is run
  until I press Cmd 07.
- Given I leave the report month empty and press Cmd 07, then the message
  "Report month must not be blank !" appears and the month field is highlighted
  and positioned for input.
- Given I enter a value that cannot be a real calendar month (for example month
  13, or a stray non-numeric value), then the message "Report month must be in
  YYYYMM format." appears and the month field is locked for correction.
- Given I enter a year outside the range configured in the system option table,
  then the standard year-range message is shown on the error line and the month
  field is flagged.
- Given I enter a month later than the current month, then the message "Report
  month must be <= system month." appears; the current month itself is
  accepted.
- Given I enter a valid, non-future month, then it is accepted and passed to the
  report job as the reporting period when I accept.

**Business rules covered:** BR-12, BR-13, BR-14, BR-15, BR-22
(Business Rules Wiki, section 4)

#### User Interface

**Screen:** Studio Income Listing -- selection panel (record SCRN1, 24 rows x 80
columns). "Report Month..:" label at row 7 column 10, the month field at row 7
column 28 (6-digit numeric, zero-suppressed edit) and the format hint
"(YYYYMM)" at row 7 column 35. The blinking error line is at row 21; the caption
line at row 22; the key legend at row 23.

---

### US-02 | Choose which reports the run produces

**As a** finance user,
**I want to** tick the detail listing, the summary listing, or both,
**so that** the run produces exactly the reports I need and no more.

**Priority:** P0 -- Must Have | **Confidence:** High (the meaning of each report
is visible on the screen; what the batch job prints is not staged)

#### Acceptance Criteria

- Given I tick nothing and press Cmd 07, then "At least one report must be
  selected." appears and the Report 1 check-box is highlighted and positioned.
- Given I tick option "1. Details by School,Student/Payer#" only, then the run
  requests the detail listing only.
- Given I tick option "2. Summary By School" only, then the run requests the
  summary listing only.
- Given I tick both options, then both are requested -- the source imposes no
  restriction on combining them.
- Given I type a character other than 'X' in a check-box, then the current
  validation still passes (any non-blank, non-'X' character is accepted) and the
  character is passed unchanged to the report job; the message "Please use 'X'
  only" exists on the panel but is never shown -- as-coded behaviour, recorded
  as a gap.

**Business rules covered:** BR-16 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Studio Income Listing -- selection panel. "Report(s) Include" heading
at row 10 column 10 with the "(X)" hint at row 10 column 28; the Report 1
check-box at row 11 column 30 next to the green text " 1. Details by
School,Student/Payer#" (row 11 column 32); the Report 2 check-box at row 12
column 30 next to "2. Summary By School" (row 12 column 33).

---

## Epic E2 -- School Scope

---

### US-03 | Decide which schools the listing covers

**As a** finance user,
**I want to** run the listing for all schools, for one named school, or for a
set of schools I pick myself,
**so that** one request covers exactly the schools I am reporting on.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the school field empty, then the caption "(Blank = all
  authorised schools)" is shown, no school record is registered, and the
  accepted request carries the scope flag 'N' (no school list). How the report
  job interprets "all" is Unable to determine from source code (SPM161JQ is not
  staged).
- Given I type a 3-digit school number that exists, then the school's name is
  displayed next to the number and, when I accept, that school is registered in
  my request with the scope flag 'Y'.
- Given I accept twice (or press Cmd 07 repeatedly) with the same school, then
  the school is registered only once -- an existing registration is not written
  again.
- Given I press Cmd 02 (F2), then the shared multi-school picker opens; after I
  tick at least one school and accept there, the school number field is
  write-protected and replaced by the caption "Multi-selected" and the accepted
  request carries the scope flag 'Y' with one work record per picked school.
- Given I press Cmd 02 and then return out of the picker with Cmd 01, then every
  school record is removed from the request and the school field returns to the
  "blank = all" state (picker scope flag 'N').
- Given I have picked schools with Cmd 02 and then accept with Cmd 07, then this
  module adds no further school records -- the picker already wrote them.

**Business rules covered:** BR-08, BR-09, BR-11, BR-21 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Studio Income Listing -- selection panel. "School........:" label at
row 5 column 10; the school number field at row 5 column 28 (3-digit numeric,
zero-suppressed) and the school caption/name field at row 5 column 35 (40
characters, pink; underlined when editable and hidden/protected in
multi-selection mode). Key legend at row 23: "Cmd 02 = Multi School" at column
26.

---

### US-04 | Stay inside my school authority

**As a** school administrator,
**I want to** be blocked from naming a school I am not entitled to see,
**so that** studio income data stays inside my area of responsibility.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a school number that is not in the school master, then "School
  selected does not exist." is shown, the school field is highlighted and
  positioned, and the panel does not accept the request.
- Given I type a school number that exists but the shared school-authority check
  does not answer 'Y' for me, then "You are not authorised to access this
  school." is shown and the school field is flagged.
- Given I use the multi-school picker, then only schools that pass the same
  authority check are offered for selection (picker behaviour).
- Given my signed-on profile is not registered in the user master, then no
  school can pass the authority check (the internal user number becomes 0) and I
  see the school messages above rather than a clear "user not registered"
  message -- a documented usability gap.
- Given I leave the school field empty, then this panel applies no per-school
  filtering at all; whether the report restricts itself to my schools is Unable
  to determine from source code.
- Given I can call SPM160 without the menu, then no entry-level authorization
  check stops me (none exists in the staged entry path); IBM i object authority
  is the only remaining control.

**Business rules covered:** BR-03, BR-07, BR-09, BR-10, BR-11 (Business Rules
Wiki, sections 4 and 9)

#### User Interface

**Screen:** Studio Income Listing -- selection panel; the school field (row 5,
column 28) is highlighted and cursor-positioned on failure; the blinking red
error line is at row 21 column 10.

---

## Epic E3 -- Scheduling

---

### US-05 | Run now, or book the job for later

**As a** finance user,
**I want to** either release the listing immediately or schedule it for a chosen
date and time,
**so that** the report runs at a sensible point in the month-end cycle instead
of adding load during office hours.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given both Run at Date and Run at Time are empty, then no schedule validation
  runs and, on accept, the job is submitted to the print job queue for immediate
  processing (no scheduled start).
- Given I fill in Run at Time but leave Run at Date empty, then "Invalid Run at
  Date entered." is shown and the date field is flagged.
- Given I enter a date that is not a real calendar date, then "Invalid Run at
  Date entered." is shown; given the year is outside the configured range, the
  standard year-range message is shown instead.
- Given I enter a date earlier than today, then "Run at Date cannot be before
  Current Date." is shown; today is accepted.
- Given I enter a Run at Date but leave the Run at Time at zero, then "Run at
  Time can only be 0 if the Run at Date is blank." is shown and the time field
  is flagged.
- Given I enter a time above 23:59:59, or a minute or second part greater than
  59, then "Invalid Run at Time entered." is shown.
- Given the Run at Date is today and the Run at Time is earlier than the current
  system time, then "Invalid Run at Time entered." is shown; a time equal to the
  current time is accepted.
- Given I accept with a valid date and time, then the job is submitted with a
  scheduled start date and time rather than being released at once.

**Business rules covered:** BR-17, BR-18, BR-19, BR-20, BR-05 (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** Studio Income Listing -- selection panel. "Run at Date.......:" at
row 15 column 10, the date field at row 15 column 30 (8-digit numeric with the
edit word DD/MM/YYYY) and the hint "(DD/MM/YYYY)" at row 15 column 42; "Run at
Time.......:" at row 17 column 10, the time field at row 17 column 30 (6-digit
numeric with the edit word HH:MM:SS) and the hint "(HH:MM:SS)" at row 17 column
42. Both fields start empty; affected fields are shown reverse-video, underlined
and cursor-positioned on error.

---

## Epic E4 -- Control of the Request

---

### US-06 | Accept once, or cancel without leaving anything behind

**As a** finance user,
**I want to** accept my selection with one key, or return out of the screen and
discard everything,
**so that** only deliberate requests reach the batch queue and abandoned
requests leave no trace.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation passes and I press Cmd 07 (F7, "Accept Selections"),
  then the screen closes, the request is marked accepted and control returns to
  the controller for job submission.
- Given any validation is failing, then Cmd 07 does not accept: the relevant
  message is shown, the offending field is flagged, and the panel stays open.
- Given I press Cmd 01 (F1, "Return") at any time, then the request is marked
  cancelled, no job is submitted, and the private work member created for this
  session is deleted -- no data is left behind.
- Given I press Cmd 02 (F2) instead, then the multi-school picker opens; after
  the picker returns, the month / report / schedule checks still run, so a
  partially completed request can show a validation message immediately after
  the picker closes.
- Given I press any other key, then the panel simply redisplays (no other
  command key is enabled).
- Given the panel ends abnormally (for example the session is ended while the
  panel is open), then the work member is not deleted by this module; the
  cleanup afterwards is Unable to determine from source code.

**Business rules covered:** BR-04, BR-11, BR-21, BR-23 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Studio Income Listing -- selection panel; key legend on row 23:
"Cmd 01 = Return" at column 2, "Cmd 02 = Multi School" at column 26, "Cmd 07 =
Accept Selections" at column 54 (F1, F2 and F7 respectively).

---

## Epic E5 -- Getting the Job Under Way

---

### US-07 | Have the accepted request queued and confirmed automatically

**As a** finance user,
**I want to** the accepted selection to become a queued batch job without any
further steps, and to be shown that it was queued,
**so that** I can leave the reporting to the batch system with proof that the
request was registered.

**Priority:** P0 -- Must Have | **Confidence:** Low for the report content (the
report generator SPM161JQ is not staged); High for the submission behaviour

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured job queue from system option 8228 and submits the batch report
  program **SPM161JQ** under the job name SPM161JQ onto that queue, passing the
  report month (as text), the two report flags, the school-scope flag and the
  name of the work member holding my selected schools.
- Given I supplied a schedule, then the job is submitted with that scheduled
  start date and time; given I did not, then the job is released to the queue
  immediately.
- Given the job is submitted, then a confirmation screen naming the submitted
  job is shown before I return to the menu.
- Given the scope flag is 'Y', then the job receives the work member that
  contains my school rows; given the scope flag is 'N' (blank school), then no
  school rows exist for it and the requester's identity is not part of the
  submitted parameters either -- so how "all schools" is scoped is Unable to
  determine from source code.
- Given the job runs, then it produces the requested detail and/or summary
  studio income listing; the report content, layout, and the files it reads are
  Unable to determine from source code (SPM161JQ is not staged).
- Given the job completes, then whether it deletes the work member is Unable to
  determine from source code; this module never deletes an accepted member.

**Business rules covered:** BR-01, BR-02, BR-04, BR-05, BR-06 (Business Rules
Wiki, sections 4 and 8)

#### User Interface

None beyond the job-queue confirmation screen; the listing itself is a batch
output produced by SPM161JQ.

---

## Known Gaps and Business Risks

| Area of risk | What business needs to know | Affected story |
|---|---|---|
| Report program not staged | SPM161JQ (the listing generator) has no staged source: report content, layout, source files and any school scoping cannot be documented. | US-01, US-02, US-03, US-07 |
| No entry authorization call | Nothing in the staged entry path checks the user (no SGM580/GETUSR); calling SPM160 directly bypasses the menu gate. | US-04 |
| Requester identity not passed to the job | The submitted command carries the month, two report flags, the scope flag and the member name only -- no user number, so "all schools" cannot be tied to the requester from the parameters. | US-03, US-04, US-07 |
| Silent user-master miss | A profile missing from MENUPRF gets internal user number 0 and sees school-related error messages instead of a clear "user not registered" message. | US-04 |
| Check-box values other than X pass | The panel accepts any non-blank character and forwards it to the batch job; the "Please use 'X' only" message is never triggered. | US-02, US-07 |
| Work member left behind on accepted runs | An accepted request's member is left for the batch job to consume; if the job does not clean up, obsolete members accumulate. | US-06, US-07 |
| Scheduling relies on unstaged date services | DATGET and DATCHG are staged only as placeholder stubs, so the exact internal date field order behind the scheduled start cannot be verified. | US-05 |
| Job-queue name length | The job-queue variable in the controller holds 8 characters while the configured option value is 10; a longer queue name would be truncated. | US-07 |
| Picker return clears the member | Returning from the multi-school picker with F1 deletes every school row, so a picker visit always replaces earlier choices. | US-03 |
| Screen debris | The record description still reads "Event performance reporting selection screen", an unused print portion is declared, and one screen indicator on the Report 2 check-box is never set. | US-01, US-02 |

---

## Considerations for Modernisation

1. **Recover or rebuild SPM161JQ first.** Until the listing generator exists,
   the module cannot be re-platformed or tested end-to-end.
2. **Add an entry authorization gate** (the family-standard school-user check)
   and a distinct message when the signed-on profile is not registered as a
   system user.
3. **Pass the requester's identity** to the report job, or store it with the
   request, so that an "all schools" run is scoped and auditable.
4. **Replace the work-file hand-off** (WRKDLC member + MBRGET/ADDMBR/ZAPMBR +
   MBRROLL counter) with a request/parameter record or a direct API call, and
   make cleanup explicit instead of relying on the batch job.
5. **Tighten the check-box domain** ('X' or blank) and pass typed report
   selections as boolean choices rather than characters.
6. **Use native date/time and a real scheduler** for the run-at date and time;
   retire DATGET, DATCHG, DATE10, DAT505, DAT506, DAT507, SGM525 and IDATE.
7. **Move the job-queue choice** from system option 8228 to ordinary
   configuration, sized for real queue names.
8. **Clean the screen definition**: remove the inherited record description and
   print portion, use the unused caption or delete it, and wire or delete the
   unused Report 2 indicator.

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-12, BR-13, BR-14, BR-15, BR-22 | SPM160.RPG lines 79-122, 334-345, 348-353; SPM160FM.DSPF lines 56-64 |
| US-02 | BR-16 | SPM160.RPG lines 124-129, 358; SPM160FM.DSPF lines 67-84 |
| US-03 | BR-08, BR-09, BR-11, BR-21 | SPM160.RPG lines 58-72, 256-272, 282-293; SST632.RPG lines 59-79, 181-188, 212-231 |
| US-04 | BR-03, BR-07, BR-09, BR-10, BR-11 | SPM160CL.CLP lines 31-36; SPM160.RPG lines 39-41, 286-304; SGM527.RPG lines 44-82 |
| US-05 | BR-05, BR-17, BR-18, BR-19, BR-20 | SPM160.RPG lines 131-238; SPM160CL.CLP lines 53-66 |
| US-06 | BR-04, BR-11, BR-21, BR-23 | SPM160.RPG lines 47-53, 240-247, 256-272; SPM160CL.CLP lines 38-40, 70; SPM160FM.DSPF lines 9-11, 35-38 |
| US-07 | BR-01, BR-02, BR-04, BR-05, BR-06 | SPM160CL.CLP lines 31-36, 46-59, 63-67; MENU16.rpg; MSGJOBQ.CLP |

---

*Document standard: Business View v2 | Generated from staged sources in
01_SOURCE_FILE\SPM160CL_Studio_Income_Listing (SPM160CL.CLP 72 lines, SPM160.RPG
365 lines, SPM160FM.DSPF 103 lines) with SST632.RPG and the shared utilities
from 01_SOURCE_FILE\_SUBPROGRAMS*

## 9A. Embedded ERD (Business View)

# Studio Income Listing

## Entity Relationship Diagram (Business View)

> **Module:** Studio Income Listing (SPM160CL / SPM160)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), Music School Administration
> **Source Libraries:** BIBASSRC/SCSRC (module), BIBASSRC/CTLSRC and BIBASSRC/MMSRC (shared utilities and work files)
> **Physical Files:** WRKDLC, TBLSTR, MENUPRF, MENUCTL, OPTIONS (read via MENU16), OPTIONX (read via DAT506), SCHUAL and TBLSTX (read via SGM527 / SST632), MBRROLL (read via MBRGET); SPM160FM is a display file, not an entity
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
| USER | MENUPRF | User profile | Supplies the internal user number used for the school-authority check (silent 0 when the profile is not registered) |
| SCHOOL | TBLSTR | School number | School master: existence test and school-name display |
| SCHOOL_AUTHORITY | SCHUAL | User number + school number | Direct school entitlement, evaluated inside SGM527 (also via a sales-team profile in MKTSLP) |
| SCHOOL_STATUS | TBLSTX (not staged) | Unable to determine from source code | School status indicator applied inside SGM527 and the multi-school picker |
| REPORT_SCHOOL_SELECTION | WRKDLC (multi-member, per-invocation member) | School number + department | The school list handed to the batch report job; one record per selected school |
| MEMBER_NAME_SEQUENCE | MBRROLL (not staged) | Unable to determine from source code | Rolling counter that produces the name of the per-invocation work member |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Control record chained at start; its two caption lines fill the screen |
| SYSTEM_OPTION | OPTIONS | Option number | Option 8228 names the target job queue (read via MENU16) |
| SYSTEM_OPTION (year range) | OPTIONX (not staged) | Options 9911 and 9912 | From-year / to-year limits used by the DAT506 year-range check |
| REPORT_JOB_REQUEST | none -- logical parameter set | n/a | The accepted selection handed to the batch job: month, two report flags, scope flag, member name, schedule |
| STUDIO_INCOME | Unable to determine from source code | Unable to determine from source code | The studio income records listed by the batch job SPM161JQ (job not staged) |

This module writes exactly one physical thing: the `WRKDLC` records in its own
work member. Nothing else is updated; the batch job owns all data reading.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ REPORT_JOB_REQUEST : "submits one request per accepted run"
    USER ||--o{ SCHOOL_AUTHORITY : "holds school entitlements"
    SCHOOL ||--o{ SCHOOL_AUTHORITY : "is granted to users"
    SCHOOL ||--o| SCHOOL_STATUS : "carries a status indicator"
    REPORT_JOB_REQUEST ||--o{ REPORT_SCHOOL_SELECTION : "carries zero or more school rows"
    SCHOOL ||--o{ REPORT_SCHOOL_SELECTION : "is registered in the request"
    MEMBER_NAME_SEQUENCE ||--o| REPORT_JOB_REQUEST : "supplies the work member name"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    REPORT_JOB_REQUEST ||--o{ STUDIO_INCOME : "month and school scope select the records listed"
    USER ||--o| MENU_CONTROL : "caption record read once at panel start"

    USER {
        string USER_PROFILE "signed-on profile, key of MENUPRF"
        numeric INTERNAL_USER_NUMBER "MENUSR; 0 when not registered"
        string DEFAULT_MENU
        numeric DEFAULT_COMPANY
    }

    SCHOOL {
        numeric SCHOOL_NUMBER PK
        string SCHOOL_NAME
        numeric REGION_NUMBER
        numeric DISTRICT_NUMBER
        string STORE_TYPE
        char   GL_ACTIVE_FLAG
    }

    SCHOOL_AUTHORITY {
        numeric USER_NUMBER PK
        numeric SCHOOL_NUMBER PK
        numeric USER_ACCESS_LEVEL
        char    DEFAULT_FLAG
    }

    SCHOOL_STATUS {
        numeric SCHOOL_NUMBER PK
        char    STATUS_INDICATOR "must be Y before a school can be offered"
    }

    REPORT_SCHOOL_SELECTION {
        numeric SCHOOL_NUMBER PK "WSTORE, set from the picked school"
        numeric DEPARTMENT PK "WDEPT, left at zero by this module"
        numeric TOTAL_CHARGES "unused by this module"
        numeric TYPE_D_CHARGES "unused by this module"
        numeric TYPE_T_CHARGES "unused by this module"
        numeric TYPE_O_CHARGES "unused by this module"
    }

    MEMBER_NAME_SEQUENCE {
        numeric ROLLING_NUMBER "member name is M plus this number"
    }

    MENU_CONTROL {
        string SYSTEM_NAME
        string SYSTEM_NAME_CENTERED "top screen caption"
        string SCREEN_NAME "bottom screen caption"
    }

    SYSTEM_OPTION {
        numeric OPTION_NUMBER PK "8228 for the print job queue"
        string DESCRIPTION
        string ALPHA_VALUE "job queue name"
        numeric NUMERIC_VALUE
    }

    REPORT_JOB_REQUEST {
        string REPORT_MONTH "YYYYMM as text"
        string REPORT_1_FLAG "detail listing"
        string REPORT_2_FLAG "summary listing"
        string SCHOOL_SCOPE_FLAG "Y = use the member list, N = all"
        string WORK_MEMBER_NAME
        string SCHEDULE_DATE "only for a scheduled run"
        string SCHEDULE_TIME "only for a scheduled run"
        string JOB_QUEUE
    }

    STUDIO_INCOME {
        string RECORD_LAYOUT "placeholder -- file and layout not staged"
    }
```

The single attribute of STUDIO_INCOME is a placeholder: the physical file and
its layout are not staged, so no field names are claimed (section 6). The
SCHOOL_STATUS and MEMBER_NAME_SEQUENCE rows come from programs this module
calls indirectly (SGM527 / SST632 and MBRGET); their file definitions are not
staged.

## 3. Entity Definitions

### 3.1 USER (MENUPRF)

User master, chained by the signed-on profile read from the job. The panel
takes only the internal user number; when the profile is missing the number is
set to zero with no message (SPM160.RPG lines 19-20, 39-41).

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | char 10 | User profile (key) |
| MENUSR | numeric 5 0 | Internal user number -- the identity used for school authority |
| MENDEF | char 6 | Default menu (not used here) |
| MENJBD | char 10 | Default job description (not used here) |
| MENPRQ | char 10 | Override output queue (not used here) |
| MENUJQ | char 10 | User's override job queue (not used here; the job queue comes from option 8228) |
| MENCMP | numeric 3 0 | Default general-ledger company (not used here) |

### 3.2 SCHOOL (TBLSTR)

School master (labelled "MMS Store Table" in the file description). Chained by
school number inside the school-validation routine; the school name is
displayed next to the entered number (SPM160.RPG lines 286-293). The file is
keyed on the school number only (TBLSTR.pf line 99) -- the two-field key list
defined in the program is not used by the chain.

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | numeric 3 0 | School number (key) |
| STRNAM | char 30 | School name (displayed on the panel) |
| REGNUM / STRDST | numeric 3 0 | Region / district of the school |
| STRTYP / STRHDO | char | School type; store or office |
| STARYN / STGLYN / STAPYN | char | Active on receivables / general ledger / payables |
| (remaining fields) | as staged | Retail-oriented attributes inherited from the source product; not referenced by this module |

### 3.3 SCHOOL_AUTHORITY (SCHUAL, reached through SGM527)

"User Access Level Control". SGM527 chains it by (internal user number, school
number); a hit answers 'Y' (SGM527.RPG lines 55-59). When there is no direct
row, SGM527 looks for a sales-team profile of type 'C' for the user whose
school passes the TBLSTX status test (SGM527.RPG lines 61-82).

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | numeric 5 0 | User number (key part 1) |
| STRNUM | numeric 3 0 | School number (key part 2) |
| SCHALN | numeric 1 0 | User access level for that school (not evaluated by this module) |
| SCHDFS | char 1 | Default school flag (not used here) |

### 3.4 SCHOOL_STATUS (TBLSTX -- file not staged)

Extended school table used only as a status filter: a school counts as
selectable when its status indicator is 'Y' (SGM527.RPG lines 72-78;
SST632.RPG lines 118-121). Field names and file layout: Unable to determine
from source code.

### 3.5 REPORT_SCHOOL_SELECTION (WRKDLC, one member per invocation)

Multi-member work file ("Delivery Charge Work File" in the file description,
keyed school + department). The controller creates a private member for every
invocation and overrides the file to it; the panel writes one record per
selected school, using only the school field (SPM160.RPG lines 256-272;
SPM160CL.CLP lines 31-33).

| Field | Type | Business meaning |
|---|---|---|
| WSTORE | numeric 3 0 | School number -- the only field this module sets |
| WDEPT | numeric 3 0 | Billing department; left at zero, but part of the unique key |
| WCHARG | numeric 9 2 | Total charges -- unused by this module |
| WCAMTD | numeric 9 2 | Type D charges -- unused |
| WCAMTT | numeric 9 2 | Type T charges -- unused |
| WCAMTO | numeric 9 2 | Type O charges -- unused |

Lifecycle: created by `ADDMBR` with a name from `MBRGET`; deleted by `ZAPMBR`
only when the request is cancelled; left in place after an accepted run for the
batch job to consume.

### 3.6 MEMBER_NAME_SEQUENCE (MBRROLL -- file not staged)

The counter file behind `MBRGET`: the program reads a rolling number, adds one
and returns the member name "M" plus that number (MBRGET.RPG lines 2-12). File
layout: Unable to determine from source code.

### 3.7 MENU_CONTROL (MENUCTL)

Menu control file, opened, chained once (record 1), and closed at panel start.
Its caption fields are merged with the same-named display fields and fill the
two screen control lines; nothing else in the file is referenced
(SPM160.RPG lines 35-37; MENUCTL.pf lines 2-10).

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | char 40 | System name (not displayed here) |
| CTLCTR | char 40 | System name, centred -- top control line |
| CTLSCR | char 78 | Screen line caption -- bottom control line |
| CTLUS1-CTLUS5 | char 10 each | Fast-path keys (not used here) |

### 3.8 SYSTEM_OPTION (OPTIONS, through MENU16)

System options table. The controller asks `MENU16` for option **8228** and uses
the alpha value as the job queue for the report job (SPM160CL.CLP lines 46-50;
MENU16.rpg chains OPTIONS by option number).

| Field | Type | Business meaning |
|---|---|---|
| CTLQS# | numeric 4 0 | Option number (key); 8228 = print job queue for this listing |
| CTLQDS | char 60 | Option description (returned but unused) |
| CTLQST | char 1 | Option status (returned but unused) |
| CTLQNV | numeric 10 3 | Numeric value (returned but unused) |
| CTLQED | char 1 | Edit code (returned but unused) |
| CTLQAL | char 10 | Alpha value -- the job queue name (placed into an 8-character controller variable) |

The year-range limits used by `DAT506` live in a sibling option file, OPTIONX
(options 9911 and 9912), which is not staged.

### 3.9 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection travels as job parameters plus the job schedule
attributes; nothing is written to disk.

| Field | Type | Business meaning |
|---|---|---|
| REPYMC | char 6 | Report month, as text (YYYYMM) |
| REP1 | char 1 | Report 1 (Details by School, Student/Payer#) requested |
| REP2 | char 1 | Report 2 (Summary By School) requested |
| MTRNUM | char 1 | School scope: 'Y' = the member's school list applies, 'N' = blank school (all) |
| MBR1 | char 8 | Work member name that holds the school rows |
| XSCHDT / XSCHTM | char 6 | Scheduled start date and time (only for a scheduled run) |
| RUNQ | char 8 | Target job queue (from option 8228) |

Notably absent: the requester's internal user number (section 5, note 4).

### 3.10 STUDIO_INCOME (physical file Unable to determine from source code)

The studio income records that the batch job SPM161JQ reads and lists for the
requested month and school scope. The only evidence of this entity is the
submission of the job; its file name, layout and access paths are not staged,
so the single diagram attribute is a placeholder, not a field claim.

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- REPORT_JOB_REQUEST | One-to-many | Every accepted run by a user produces one report job request carrying that user's selections (but not the user's number) |
| USER -- SCHOOL_AUTHORITY | One-to-many | A user may hold a row per school; SGM527 answers 'Y' only when such a row (or a qualifying sales-team profile) exists |
| SCHOOL -- SCHOOL_AUTHORITY | One-to-many | Each school can be granted to many users |
| SCHOOL -- SCHOOL_STATUS | One-to-one | A school is selectable only while its status indicator is 'Y' (checked inside SGM527 and the picker) |
| REPORT_JOB_REQUEST -- REPORT_SCHOOL_SELECTION | One-to-many (zero or more) | The request's work member holds one row per selected school; blank-scope requests carry none |
| SCHOOL -- REPORT_SCHOOL_SELECTION | One-to-many | The same school can appear in many concurrent requests, each in its own member |
| MEMBER_NAME_SEQUENCE -- REPORT_JOB_REQUEST | One-to-one | MBRGET mints the member name before the panel opens |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | One configured option (8228) names the queue onto which every request is submitted |
| REPORT_JOB_REQUEST -- STUDIO_INCOME | One-to-many | The month and school scope of the request select the income records the batch job lists (job not staged) |
| USER -- MENU_CONTROL | One-to-one (at start) | The caption record is chained once per panel run and populates the screen control lines |

## 5. Key Design Notes

1. **The work member is the data model.** This module's only persisted artefact
   is a private `WRKDLC` member whose rows are the selected schools. The rest of
   the hand-off is parameter text. Cancelling deletes the member; accepting
   leaves it for the batch job.
2. **The member key is wider than the module needs.** WRKDLC is keyed school +
   department and carries four charge-amount fields inherited from its original
   delivery-charge purpose; this module writes the school number and leaves the
   rest at zero. Duplicate protection is a chain on the school number, so a
   school is registered once.
3. **The school check is two independent steps.** Existence is a plain school
   master lookup (school number only); entitlement is a separate SGM527 call.
   The dead two-field key list inside the panel can mislead a reader into
   thinking the master lookup is user-specific (SPM160.RPG lines 278-280 vs
   286).
4. **No user identity reaches the report.** The submitted parameters are month,
   two report flags, scope flag and member name. A "blank = all authorised
   schools" request therefore has no user context in the job; the actual meaning
   of "all" is defined inside SPM161JQ and is Unable to determine from source
   code.
5. **Everything else is a read-only lookup.** MENUPRF, TBLSTR, MENUCTL, OPTIONS
   and (transitively) SCHUAL, TBLSTX, MKTSLP, OPTIONX and MBRROLL are read-only
   from this module's point of view, and none of the lookups is enforced by any
   referential integrity.
6. **No transactional entity is touched here.** The studio income data itself is
   only touched by the unstaged report job, which is why the ERD shows
   STUDIO_INCOME as a consumer of the request rather than as a table this module
   reads.

## 6. Known Gaps and Migration Notes

- **SPM161JQ is not staged**, so STUDIO_INCOME remains a placeholder entity:
  physical file name, key and layout are Unable to determine from source code.
- **Unstaged file definitions** (referenced by called programs): TBLSTX (school
  status), MKTSLP (sales-team profiles, inside SGM527), MBRROLL (member counter,
  inside MBRGET), OPTIONX (year-range options, inside DAT506), MSGJOBFM (the
  job-queue confirmation screen). Their business role is described from the
  calling code; their layouts are not.
- **DATGET and DATCHG are staged only as placeholder stubs**, so the internal
  date field order behind the schedule date cannot be confirmed from source.
- **Menu control key:** MENUCTL is chained with a constant record selector and
  no visible key field; the exact selection mechanism is Unable to determine
  from source code.
- **Migration notes:** on a modern platform the persistent model collapses to a
  single report-request record (month, report flags, school list as child rows,
  schedule, requester) plus a scheduler entry. WRKDLC, MBRROLL and the
  OPTIONS/OPTIONX lookups become a request table, a sequence and configuration
  respectively; the SCHUAL/TBLSTX authority pair remains the natural source for
  a school-scoped authorisation service.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document (also section 9A of the Complete Functional Specification) |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM160CL_Studio_Income_Listing plus the shared utilities in 01_SOURCE_FILE\_SUBPROGRAMS); Business View v2 standard |

## 10. Validation Rules

| # | Field | Test (source) | Failure | Indicator |
|---|---|---|---|---|
| V1 | School | CHAIN TBLSTR by WTRNUM (skipped when multi-school mode, ind 22) | ERR,1 School selected does not exist. | 21 |
| V2 | School | CALL SGM527 (INUSR#, WTRNUM) returns 'Y' | ERR,2 You are not authorised to access this school. | 21 |
| V3 | Report month | not zero | ERR,9 Report month must not be blank ! | 23 |
| V4 | Report month | build YYYYMM01 in TEMDAT/TEMMM/TEMDD, DAT507 YMD->DMY, then SGM525 DMY validity | ERR,10 Report month must be in YYYYMM format. | 23 |
| V5 | Report month | DAT506 year-range on the DMY value (utility text written straight into ERROR) | DAT506 message text in ERROR line | 23 |
| V6 | Report month | WREPYM <= WSYSYM (system YYYYMM, from DATE10 + DAT507 + DIV 100) | ERR,11 Report month must be <= system month. | 23 |
| V7 | Reports | WREP1 = 'X' or WREP2 = 'X' | ERR,3 At least one report must be selected. | 27 |
| V8 | Run-at date | both schedule fields 0 -> GOTO SKIP (V8..V14 all bypassed); date 0 with time set -> error | ERR,5 Invalid Run at Date entered. | 31 |
| V9 | Run-at date | DAT505 splits WWRUND into century + DDMMYY; IDATE calendar check | ERR,5 Invalid Run at Date entered. | 31 |
| V10 | Run-at date | DAT506 year check on WWRUND (text moved from ERRMSG into ERROR) | DAT506 message text | 31 |
| V11 | Run-at date | DATCHG SYS->YMD; century then date compared with XCENT/XDATE | ERR,6 Run at Date cannot be before Current Date. (today allowed) | 31 |
| V12 | Run-at time | date supplied and time 0 | ERR,7 Run at Time can only be 0 if the Run at Date is blank. | 32 |
| V13 | Run-at time | not < 0 and not > 235959; minutes (DIV 100 into 2S0) <= 59; seconds (Z-ADD into 2S0) <= 59 | ERR,8 Invalid Run at Time entered. | 32 |
| V14 | Run-at time | scheduled day = today: WRUNTM >= system TIME (strictly lower rejected, equal accepted) | ERR,8 Invalid Run at Time entered. | 32 |

Note on V13: the minute and second extracts rely on OPM right-justified storage --
`WRUNTM DIV 100 XMINUT 2 0` keeps the MM digits of HHMMSS and `Z-ADD WRUNTM
XSECND 2 0` keeps the SS digits. As in the S661 sibling, the check is functionally
correct as coded (no size-error indicator is checked, which is why the truncation
is silent).

Note on V5/V10: DAT506 reads the configured from-year/to-year from the OPTIONS-
family file OPTIONX (options 9911/9912 in the staged source of that utility); that
file is not staged, so the actual limits are "Unable to determine from source
code."

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Report request | WREPYM/WREP1/WREP2/MTRNUM + member | the panel is a form for this object |
| Selected school | WRKDLC record (WSTORE) | 0 rows in all-schools mode |
| School entitlement | TBLSTR existence + SGM527 (SCHUAL / sales-team profile) | existence AND authority, as two separate steps |
| Schedule | WWRUND/WRUNTM | optional; maps to SCDDATE/SCDTIME |
| Studio income listing | produced by SPM161JQ | out of staged scope |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| WRKDLC | PF (multi-member, UNIQUE key WSTORE+WDEPT) | OVRDBF + UF (add, keyed) | pending-job school records; layout in 12.3 |
| TBLSTR | PF (staged, UNIQUE key STRNUM) | IF, keyed CHAIN by school number (SST632 reads it full) | school master: existence + name |
| MENUPRF | PF (staged, key MENPRF) | IF, keyed CHAIN by user profile | user master (internal no MENUSR) |
| MENUCTL | PF (staged, no key fields in the DDS) | IF, CHAIN rec 1 (UC mark) | caption lines CTLCTR/CTLSCR |
| OPTIONS | PF (staged, key CTLQS#) | via MENU16 only | option 8228 job queue |
| SCHUAL | PF (staged, key SCHNUM+STRNUM) | indirectly, inside SGM527 | school authority rows |
| OPTIONX | not staged | indirectly, inside DAT506 | year-range limits (options 9911/9912) |
| TBLSTX | not staged | indirectly, inside SGM527 and SST632 | school status filter |
| MBRROLL | not staged | indirectly, inside MBRGET | member-name counter |
| SPM160FM | DSPF | EXFMT | screen |

### 12.2 Key relationships

See section 9A (embedded ERD): MENUPRF.MENUSR drives the school-authority check;
the WRKDLC member name links this program to SPM161JQ; OPTIONS(8228) supplies the
job queue. The program also builds a two-field KLIST KEYSTR (INUSR# + STRNUM,
lines 278-280) that is never the operand of a CHAIN -- the school CHAIN at line 286
uses WTRNUM alone. That key list is dead code (see 23.6).

### 12.3 WRKDLC record layout (staged DDS)

| Field | Len | Type | Column heading | Use here |
|---|---|---|---|---|
| WSTORE | 3 0 | num | Billing Store | THE field in use: selected school number (WTRNUM copied in, RPG 261; SST632 220) |
| WDEPT | 3 0 | num | Billing Dept | left at 0 (SST632 156) but part of the UNIQUE key |
| WCHARG | 9 2 | num | Total Charges | unused |
| WCAMTD | 9 2 | num | Type D Charges | unused |
| WCAMTT | 9 2 | num | Type T Charges | unused |
| WCAMTO | 9 2 | num | Type O Charges | unused |

Key: WSTORE + WDEPT (file attribute UNIQUE). Record RWRKDLC is described in the
DDS as "Delivery Charge Work File" -- the file is shared by a family of report
controllers and only the store field is meaningful here (the same note appears in
SST632.RPG lines 209-211: "WRKDLC - only store field is used. Don't bother with
others."). Which other modules use the remaining fields: "Unable to determine from
source code."

### 12.4 Other key layouts (abridged, staged DDS)

- TBLSTR ("MMS Store Table", UNIQUE, key STRNUM only): STRNUM(3S0), STRNAM(30),
  STADD1-3(30), STZIP(9), STPHON(20), STSHRT(8), REGNUM(3 0), STMNGR(20),
  STSCEN/STSDAT, STRETL, STPOLL, STDIAL, STTAX, STHOCH, STSNDY, STRHDO(1),
  STBACT, STRWHS, STRDST(3S0), STRCMP, STRTYP(1), STOUTQ, tax codes, STMODM,
  STCNCT, STPROT, STTMZN, STCOMP, STCNTR, STGLYN(1), STAPYN(1), STARYN(1),
  STLCN#, ZONNUM, STAVGC, STSCLK, STMSTK, STAYES, STAFCT, RPLZN, STPRMS, STCOMM,
  STCEC, STOVRD, STCALC, STSERV, STSER1, STSER2, STOUTL, STHOLD, STWILL, STRPON.
  Only STRNUM (key) and STRNAM (displayed) are read by this module.
- MENUPRF (UNIQUE, key MENPRF): MENPRF(10), MENDEF(6), MENJBD(10), MENPRQ(10),
  MENUJQ(10), MENCMP(3S0), MENUSR(5 0) -- MENUSR is the internal user number. The
  user's own override job queue MENUJQ is NOT used here; the queue comes from
  OPTIONS 8228.
- MENUCTL: CTLNAM(40), CTLCTR(40), CTLSHT(10), CTLSCR(78), CTLUS1-CTLUS5(10).
  Record "1" fills the CTLCTR/CTLSCR screen captions; no key field is declared in
  the staged DDS.
- OPTIONS (UNIQUE, key CTLQS#): CTLQS#(4S0), CTLQDS(60), CTLQST(1), CTLQNV(10S3),
  CTLQED(1), CTLQAL(10), ADDCEN/CTLADD/CHGCEN/CTLCHG, OPTSYS(referenced) --
  option 8228's CTLQAL is the job queue.
- SCHUAL (UNIQUE, key SCHNUM+STRNUM): SCHNUM(5 0 user no), STRNUM(3 0 school no),
  SCHALN(1 0 access level), SCHDFS(1 default flag) -- read inside SGM527 only.

## 13. Data Flow

1. Job SDS USERID -> MENUPRF -> INUSR# (internal user number; 0 if not found).
2. MENUCTL rec 1 -> CTLCTR/CTLSCR caption lines.
3. Panel fields -> validation chain (BR-08..BR-20); failures stay on the panel.
4. TBLSTR (chain by school number, or full read in SST632 filtered by TBLSTX) ->
   school candidates; SGM527 -> Y/N; picked schools -> WRKDLC member (WSTORE).
5. Accept: (month, flags, scope, member name) -> SBMJOB SPM161JQ with optional
   SCDDATE/SCDTIME; queue from OPTIONS 8228 via MENU16; MSGJOBQ confirmation.
6. Cancel: ZAPMBR deletes the member.

## 14. User Interface Analysis

SCRN1 (24x80 *DS3, KEEP, BLINK, MSGLOC(24), PRINT, CHGINPDFT(CS)) is a classic
green-screen form:

- Row 1: 'SPM160' (col 3, white), caption CTLCTR (col 20, RI, white), 'Date:'
  (col 65) + SCDATE (col 71, 8Y 0, EDTWRD('  /  /    '), HI/UL/YLW -- date with
  century); row 2 'Time:' + TIME (col 71, HI/UL/YLW).
- Row 2 col 20: TITLE = TTL,1 "Studio Income Listing" (RI, white).
- Row 5: "School........:" (col 10); WTRNUM (3Y 0, col 28, EDTCDE(Z), TRQ, UL
  when N22, hidden and protected under 22, RI+PC under 21) + WTRNAM (40A, col 35,
  PNK, UL when N22 -- carries the school name or the caption text).
- Row 7: "Report Month..:" (col 10), WREPYM (6Y 0, col 28, EDTCDE(4), TRQ, UL,
  RI+PC under 23) and the hint "(YYYYMM)" (col 35).
- Rows 10-12: "Report(s) Include" (col 10) + "(X)" (col 28): WREP1 (col 30, row
  11) with green text " 1. Details by School,Student/Payer#" and WREP2 (col 30,
  row 12) with "2. Summary By School". WREP1 carries RI+PC under 27; WREP2 carries
  RI+PC under **28, an indicator the program never sets**.
- Rows 15/17: Run at Date WWRUND (8Y 0, col 30, EDTWRD('  /  /    ')) + label
  "Run at Date......." and hint "(DD/MM/YYYY)" (col 42); Run at Time WRUNTM (6Y 0,
  col 30, EDTWRD('  :  :  ')) + label and hint "(HH:MM:SS)". Both start empty.
- Row 21: ERROR (60A, blink, HI). Row 22: CTLSCR footer (MENUCTL, col 2).
- Row 23: "Cmd 01 = Return" (col 2), "Cmd 02 = Multi School" (col 26), "Cmd 07 =
  Accept Selections" (col 54) -- i.e. **F1, F2, F7**.
- CF01, CF02, CF07 enabled only (no CF03/CF12 keys defined: F1 is the only exit
  key). PRINT allows an operator screen copy.
- Error prompting: guarded fields carry DSPATR(RI)+DSPATR(PC) (and UL on the two
  schedule fields) under their error indicators (21/23/27/31/32); the cursor
  position-cancels on the failed field.
- Leftover record text "Event performance reporting selection screen" and
  pre-existing source markers from a recycled screen (see 23.5).

## 15. Reports

This program produces no direct report. The two business reports ("Details by
School,Student/Payer#" and "Summary By School") are produced by SPM161JQ; its
source, print-file names and layouts are "Unable to determine from source code."
(the DSPF's PRINT keyword relates to screen copy/print of the panel, not to the
listing).

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SPM161JQ (job SPM161JQ) | SBMJOB | month char(6), report flags x2, scope flag, member name; schedule optional. **Program not staged** |
| SST632 | CALL | in/out MTRNUM ('Y' when any school selected); clears + fills the WRKDLC member |
| SGM527 | CALL | INUSR#, school no -> OUTCDA 'Y'/'N' |
| SGM525 | CALL | date (8, DMY) -> error flag 'Y' if invalid |
| DAT505 | CALL | 8-digit date -> century + 6-digit date |
| IDATE | CALL | 6-digit date + format 'SYS' -> error flag |
| DAT506 | CALL | date -> error flag + 34-char message |
| DAT507 | CALL | date + from/to format -> converted date |
| DATGET / DATCHG / DATE10 | CALL | system-date services (the staged DATGET and DATCHG copies are 3-line placeholders: internals "Unable to determine from source code.") |
| MENU16 | CALL (CLP) | option 8228 -> values incl. job-queue name (CTLQAL) |
| MSGJOBQ | CALL (CLP) | job-submitted confirmation for SPM161JQ (display file MSGJOBFM, not staged) |
| MBRGET / ADDMBR / ZAPMBR | CALL (CLP) | member allocate / add / delete |

## 17. Error Handling

- All validation failures place a message in the 60-char ERROR line (row 21,
  blinking) and highlight/position-cursor the offending field (ind 21/23/27/31/
  32); the panel re-displays (GOTO START). ERROR is cleared and indicators 21/23
  plus 25-32 reset after every EXFMT (lines 46-48).
- Utility texts (DAT506's 34-char message) appear verbatim in ERROR: in the month
  check DAT506 writes directly into ERROR (line 112); in the schedule check it
  writes into ERRMSG and the program moves it (lines 170-172).
- No message file is used; all texts are the in-program ERR E-list (13 declared,
  11 filled -- entries 12 and 13 are blank; ERR,4 is dead).
- The staged CLP has no monitor: an SBMJOB failure or any escape after member
  creation surfaces on the controller job and can leave an orphan WRKDLC member
  (no cleanup on that path -- see 23.4).
- A panel that ends without setting CANCOD (escape) leaves CANCOD blank, which is
  not 'KA', so the controller would fall through to the submit path; only a normal
  return of 'KA' protects the member. Reached in practice only through an abnormal
  end (see 23.4).

## 18. Security

- Entry: **no program-level authorization call at all** (no SGM580, no GETUSR, no
  DEV500) -- a deviation from the documented family standard (compare S651/SPM798,
  whose controller calls SGM580; the SGM672/SGM67x family uses GETUSR with
  USRGRP=EDU). Effective gate = menu presentation + object authority on
  SPM160CL/SPM160/SPM160FM/WRKDLC.
- There is no PRGNM passed to any authorization program, because no authorization
  program is called (so the "PRGNM mismatch" quirk seen in some siblings, e.g.
  SGM664CL passing 'SWS556', cannot occur here).
- School level: TBLSTR existence + SGM527 'Y'/'N' for every entered school; the
  F2 picker applies the same SGM527 check (plus the TBLSTX status filter) before a
  school can be ticked.
- All-schools mode (blank school) performs no per-record filtering in this program
  -- that duty moves to SPM161JQ (unstaged, unverifiable).
- Identity: USERID from the job SDS; a MENUPRF miss is not reported (user number
  silently 0; see 23.2). The internal user number is never passed to the batch
  job, so the listing scope cannot be tied to the requester from the submitted
  parameters.
- Direct CALL of SPM160 without its controller bypasses the member override -- the
  module is only correct when invoked through SPM160CL.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S662] --> CLP[SPM160CL]
  CLP --> MBR[MBRGET]
  CLP --> ADDM[ADDMBR]
  CLP --> PGM[SPM160]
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
  CLP --> M16[MENU16 reads OPTIONS 8228]
  CLP --> SB[SBMJOB SPM161JQ job SPM161JQ]
  SB -.-> JQ[batch report job NOT STAGED]
  CLP --> MSG[MSGJOBQ]
  CLP --> ZAP[ZAPMBR cancel path only]
```

Figure 3 -- call hierarchy (render separately). No authorization program appears
in this graph: SGM580, GETUSR and DEV500 are never called by this module. The
DAT-suite members call further date services of their own (DATGET/DATCHG pattern);
those transitive internals are outside the staged scope.

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S662c [S662 components]
    CLP[SPM160CL]
    PGM[SPM160]
    DSP[SPM160FM]
  end
  PGM --> DSP
  PGM --> WRK[(WRKDLC)]
  PGM --> TBS[(TBLSTR)]
  PGM --> MPR[(MENUPRF)]
  PGM --> MCT[(MENUCTL)]
  CLP --> MBRU[MBRGET ADDMBR ZAPMBR]
  MBRU --> WRK
  PGM --> AUTH[SGM527 over SCHUAL and TBLSTX]
  PGM --> PICK[SST632]
  PICK --> WRK
  PICK --> TBS
  CLP --> OPT[(OPTIONS via MENU16)]
  CLP --> JOB[SPM161JQ]
  JOB -.-> WRK
```

Figure 2 -- component dependency (render separately). The dashed edge is the
unstaged batch job reading the work member named in its parameters.

## 21. Logical Architecture

Three-tier OPM pattern of the "menu report controller" family: (1) CLP lifecycle
owner -- allocates the work member, invokes the UI, interprets the return code,
submits the batch job; (2) RPG validation/registration layer -- deliberately dumb
about business data, its job is to certify inputs and persist the school scope;
(3) batch consumer (SPM161JQ, unstaged) -- the actual report engine. Shared
services (SGM527 authority, the DAT/IDATE date suite, the MBR* member suite,
MENU16/MSGJOBQ) are family-wide. Coupling to the batch layer is by convention
only: member name + flag characters, no contract, no checks, and -- unusually for
the family -- no entry authorization step.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded ERD document repeats it) | mermaid only |

## 23. Technical Observations

### 23.1 Dead message ERR,4
The ERR E-list defines "Please use 'X' only" (line 358), but no calculation ever
moves ERR,4 into ERROR: the report test at lines 124-129 only fires when BOTH
check-boxes are not 'X'. A stray character (e.g. 'Y' or '1') therefore passes as
if it were a report flag and is forwarded to SPM161JQ unchanged.

### 23.2 Silent MENUPRF miss
`CHAIN MENUPRF` with *IN97 fallback `Z-ADD 0 INUSR#` (lines 39-41): an
unregistered profile gets user number 0 and then only ever sees "School selected
does not exist." / "You are not authorised to access this school." for any school
-- a misleading diagnostic for a user-registration problem.

### 23.3 School registration is guarded against duplicates
WRTDTA chains WRKDLC for the school before writing (262-265), and SST632 WRTFLE
chains before write/delete (218-226) -- no duplicate school rows. SST632 CLRFLE
wipes every record in the member whenever the picker is left with F1 (59-63), so a
picker visit always replaces earlier choices.

### 23.4 Orphan members on abnormal ends; blank CANCOD falls through
ZAPMBR runs only on the explicit 'KA' return (CLP 38-40, 70). An escape after
member creation leaves an empty or partly filled member in WRKDLC; the staged CLP
has no monitor and no stale-member cleanup exists in any staged source for this
module. Related: CANCOD is only ever set to 'KA' or 'OK' by a normal return, but
the controller tests only for 'KA' -- any value other than 'KA' (including
blanks) proceeds to the submit path.

### 23.5 Copy-paste residue and screen debris
SCRN1 TEXT says "Event performance reporting selection screen" (DSPF lines 16-17)
-- inherited from another module. The DSPF also carries pre-existing source
markers dated 91/07/10 (TRACY REL-R03M00 5728-PW1, QPGMR REL-R08M00 5714-UT1)
beside its own 2016/2017 save stamps. Debris list: DSC,1 "(Blank = all)" is
defined but never referenced (the program uses DSC,2 and DSC,3 only); the ERR list
declares 13 entries and fills 11 (12 and 13 blank); WREP2 carries error attributes
under indicator 28 which the program never sets; the file-level PRINT keyword is
unused by the panel logic.

### 23.6 Dead KEYSTR key list in CHKSTR
CHKSTR builds `KEYSTR KLIST` from INUSR# + STRNUM (lines 278-280), suggesting a
user-filtered school lookup; the actual CHAIN (line 286) uses WTRNUM alone and
TBLSTR is keyed on STRNUM only (TBLSTR.pf line 99). The key list is dead code. A
reader could wrongly conclude the existence test is user-specific; user
entitlement is entirely the separate SGM527 call (lines 296-304).

### 23.7 Schedule time extraction is correct here (family contrast)
The minute/second extracts (DIV 100 and Z-ADD into 2-digit result fields, lines
216-217) rely on OPM right-justified storage and do yield the true MM and SS
values, so the V13 check works as written. Documented so the S652/S656-style
minute-check defect is not mis-attributed to this module.

### 23.8 Job-queue length and SCDDATE field order
`&RUNQ` is CHAR(8) while OPTIONS' CTLQAL is CHAR(10) (CLP lines 23, 29, 50): a
queue name longer than 8 characters is silently truncated at CHGVAR. The scheduled
path passes `SCDDATE(&XSCHDT)` a 6-character DDMMYY value built from the panel's
short date; whether that is read correctly depends on the submitting job's date
format (*MDY/*JUL/DATFMT), which is not defined in any staged source -- "Unable to
determine from source code."

### 23.9 MSGJOBQ is invoked two different ways
The scheduled path uses `CALL MSGJOBQ 'SPM161JQ '` (line 59, positional CALL, job
name with a trailing space) while the immediate path uses `CALL PGM(MSGJOBQ)
PARM('SPM161JQ')` (line 67). Same effect, inconsistent style; the trailing-space
literal relies on CL parameter padding.

### 23.10 Column-7 and change-marker audit
SPM160.RPG: 365 content lines, 82 full comment lines (column 7 = `*`), 0 column-7
`-` change-comment lines, and no modification-history entries (the header block is
present but empty). The file contains 62 bytes above 127 -- all of them in the
sequence-number area (columns 1-6: EBCDIC-derived marks at column 5 on the banner
comment lines 1-7 and 308-310/318/347, at column 2 on lines 56, 57, 61, 241, 248,
249) -- they are change marks, NOT column-7 comments. Lines 44 (`START TAG`),
240 (`SKIP TAG`) and 249 (`ENDPGM TAG`) have a blank column 7 and are ACTIVE: the
whole control flow (GOTO START / GOTO SKIP / GOTO ENDPGM) depends on them, so they
were parsed as code. SPM160CL.CLP and SPM160FM.DSPF are pure ASCII; the DSPF
comment lines are column-7 `*` (lines 1-4, 12-13, 15). The staged sources use
CRLF line endings; all non-printable bytes are normalised to spaces in Appendix B.

### 23.11 Menu number and OPTIONS 8228 semantics
The menu option number S662 and the module title come from the module reference
list, not from the staged code -- nothing in the module proves the menu position or
that the option is presentation-restricted. The job queue for submission is
whatever OPTIONS option 8228 holds at run time; OPTIONS' description field is read
by MENU16 but discarded, so the module never verifies that 8228 is a job queue.

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SPM160CL | CLP | Available (SCSRC, staged folder) | controller |
| SPM160 | RPG | Available (SCSRC, staged folder) | selection panel |
| SPM160FM | DSPF | Available (SCSRC, staged folder) | screen |
| SPM161JQ | RPG batch (job SPM161JQ) | **Not found** (searched all of 01_SOURCE_FILE) | the report job itself |
| SST632 | RPG | Available (_SUBPROGRAMS) | multi-school picker |
| SST632FM | DSPF | Available (_SUBPROGRAMS) | picker screens |
| SGM527 | RPG | Available (_SUBPROGRAMS) | school authority Y/N |
| SGM525 | RPG | Available (_SUBPROGRAMS) | date format validity |
| DAT505 | RPG | Available (_SUBPROGRAMS) | date century split |
| DAT506 | RPG | Available (_SUBPROGRAMS) | year-range validity + message |
| DAT507 | RPG | Available (_SUBPROGRAMS) | date format conversion |
| IDATE | RPG | Available (_SUBPROGRAMS) | calendar validity |
| DATE10 | RPG | Available (CTLSRC, staged copy) | system date with century |
| DATGET | CLP | Staged 3-line stub -> Not found | system date |
| DATCHG | RPG | Staged 3-line stub -> Not found | date format conversion |
| MBRGET | RPG | Available (_SUBPROGRAMS) | next member name |
| ADDMBR | CLP | Available (_SUBPROGRAMS) | add work member |
| ZAPMBR | CLP | Available (_SUBPROGRAMS) | delete work member (cancel) |
| MENU16 | RPG | Available (staged copy, SST930 folder) | OPTIONS lookup (8228) |
| MSGJOBQ | CLP | Available (_SUBPROGRAMS/MSGJOBQ) | submitted-job confirmation |
| MSGJOBFM | DSPF | Not found (used by MSGJOBQ) | confirmation screen |
| WRKDLC | PF | Available (_SUBPROGRAMS) | pending-job work file |
| TBLSTR | PF | Available (_SUBPROGRAMS) | school master |
| MENUPRF | PF | Available (_SUBPROGRAMS) | user master |
| MENUCTL | PF | Available (_SUBPROGRAMS) | menu caption lines |
| OPTIONS | PF | Available (_SUBPROGRAMS) | option values (job queue) |
| SCHUAL | PF | Available (_SUBPROGRAMS; used via SGM527) | authority rows |
| TBLSTX | PF/LF | Not found (used by SGM527 and SST632) | school status filter |
| MKTSLP | PF | Not found (used by SGM527) | sales-team profile fallback |
| OPTIONX | PF | Not found (used by DAT506) | year-range options 9911/9912 |
| MBRROLL | PF | Not found (used by MBRGET) | member-name counter |
| SGM580 | RPG | Available (CTLSRC, staged copy) | NOT called by this module (family standard auth check; listed for reference) |
| DEV500 | RPG | Available (CTLSRC, staged copy) | NOT called by this module (listed for family reference) |
| GETUSR | CLP | Not found | NOT called by this module (the SGM67x family uses it) |

Availability classes follow the project rule: Available = source confirmed among
the staged sources (SCSRC origin); Available (CTLSRC) / Available (MMSRC) = shared
utility confirmed in that source file; Not found = searched all staged folders.
No live IBM i search was performed in this offline pass; availability reflects
01_SOURCE_FILE and 01_SOURCE_FILE\_SUBPROGRAMS.

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed verbatim below. Non-printable
bytes (EBCDIC-derived change marks in the sequence-number area of SPM160.RPG) are
normalised to spaces and trailing blanks are trimmed; line counts are unchanged
(72 / 365 / 103 lines) and the column alignment of the fixed-format source is
preserved. The staged files use CRLF line endings.

### B.1 SPM160CL.CLP (controller, 72 lines)

```
     /************************************************************* +
        PROGRAM NAME: SPM160CL                                      +
        WRITTEN ON  : 29 Dec 2016                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       :                                               +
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

             CALL       PGM(SPM160) PARM(&REPYM &REP1 &REP2 &MTRNUM +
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
             SBMJOB     CMD(CALL PGM(SPM161JQ) PARM(&REPYMC &REP1 +
                          &REP2 &MTRNUM &MBR1)) JOB(SPM161JQ) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'SPM161JQ '

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM161JQ) PARM(&REPYMC  +
                          &REP1 &REP2 &MTRNUM &MBR1))      +
                          JOB(SPM161JQ)   +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SPM161JQ')
             GOTO  END

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
```

### B.2 SPM160.RPG (selection panel, 365 content lines)

```
      *****************************************************************
      * PROGRAM     : SPM160
      * WRITTEN ON  : 29 Dec 2016
      * PROGRAMMER  : Janice Tay
      *             :
      *  Date   Name   Description                                    *
      *****************************************************************
     FSPM160FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK                           UC
     FTBLSTR  IF  E           K        DISK
     FMENUPRF IF  E           K        DISK
     FWRKDLC  UF  E           K        DISK                      A
     E*****************************************************************
     E                    TTL     1   1 40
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
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C*
     C           USERID    CHAINMENUPRF              97
     C  N97                Z-ADDMENUSR    INUSR#  50
     C   97                Z-ADD0         INUSR#
     C*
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
     C                     MOVE *BLANKS   TITLE
     C                     MOVE TTL,1     TITLE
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
** TTL
          Studio Income Listing                             01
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
```

### B.3 SPM160FM.DSPF (screen, 103 lines)

```
     A*%%TS  SD  20170105  082218  TAYLH       REL-V7R1M0  5770-WDS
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
     A*%%TS  SD  20161229  115933  TAYLH       REL-V7R1M0  5770-WDS
     A                                      TEXT('Event performance reporting s-
     A                                      election screen')
     A                                      KEEP
     A                                      BLINK
     A                                  1  3'SPM160'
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
     A            TITLE         40A  O  2 20DSPATR(RI)
     A                                      COLOR(WHT)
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
     A                                 11 32' 1. Details by School,Student/Paye-
     A                                      r#'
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
```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch-7 prompt (col-7 comment rule included) | 2026-12-20 | Generated for S662 from staged sources; markdown only (no .docx, no rendered images); mermaid fenced blocks for all figures; ASCII only, LF line endings; sections 8, 9 and 9A embed the standalone Business Rules Wiki, User Stories and ERD documents verbatim. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu S662 | SPM160CL | CALL | entry (no authorization call in the controller) |
| SPM160CL | MBRGET, ADDMBR | CALL | always (member setup, lines 31-32) |
| SPM160CL | SPM160 | CALL | always (lines 35-36) |
| SPM160 | MENUCTL, MENUPRF | file CHAIN | start-up (lines 35-41) |
| SPM160 | SST632 | CALL | F2 only (line 59) |
| SST632 | SGM527 | CALL | each candidate school (lines 124-127) |
| SST632 | TBLSTR, TBLSTX, WRKDLC | file access | lists schools, filters status, rewrites the member |
| SPM160 | SGM527 | CALL | school entered and found in TBLSTR (CHKSTR, line 296) |
| SPM160 | DAT507, SGM525, DAT506 | CALL | report-month validation (91-116) |
| SPM160 | DAT505, IDATE, DAT506, DATCHG | CALL | schedule validation (149-184) |
| SPM160 | DATGET, DATCHG, DATE10, DAT507 | CALL | INIT (322-345) |
| SPM160 | WRKDLC | file CHAIN/WRITE | accept, single-school mode (262-264) |
| SPM160CL | MENU16 | CALL | after accept (47-48) |
| SPM160CL | SPM161JQ | SBMJOB (job SPM161JQ) | after accept, immediate (63-66) or SCDDATE/SCDTIME (56-58) |
| SPM160CL | MSGJOBQ | CALL | after submit (59, 67) |
| SPM160CL | ZAPMBR | CALL | cancel (KA) only (70) |

---

*Document standard: Business View v2 | Module S662 Studio Income Listing |
Generated 2026-12-20 from staged sources in
01_SOURCE_FILE\SPM160CL_Studio_Income_Listing (SPM160CL.CLP 72 lines, SPM160.RPG
365 lines, SPM160FM.DSPF 103 lines) with SST632.RPG and the shared utilities from
01_SOURCE_FILE\_SUBPROGRAMS. Companion documents: SPM160-Business-Rules-Wiki.md,
SPM160-User-Stories.md, SPM160-ERD.md.*

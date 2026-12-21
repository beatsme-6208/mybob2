# STC788 -- Tchr Estimate Class Commission Rpt
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5 (and section 8 of this document) |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (embedded ERD) |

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

**Tchr Estimate Class Commission Rpt** (inventory S No 665) is a report-request
module for the teacher estimated class commission payable listing. The user
enters a **payment date from** and a **payment date to** that must fall inside a
single calendar month, optionally books the run with a **Schedule Run Date** and
**Schedule Run Time**, and presses Cmd 07 (Accept). The screen program `STC788`
only collects and validates that request; it prints nothing.

On accept, the controller `STC788CL` resolves the target print job queue from
system option **8228** (`MENU16`), converts both dates to `YYYYMMDD` character
form and submits the batch report program **`STC789JQ`** to that queue --
immediately when no schedule date was returned, or with `SCDDATE`/`SCDTIME` when
a booking was made -- then shows the standard queued-job confirmation
(`MSGJOBQ`). Cancel (Cmd 01) returns `CANCEL` and the controller ends without
submitting anything.

Notable deviations from the family pattern documented for sibling modules:

- **No authorization call**: `STC788CL` calls neither `SGM580` (school user
  check) nor `GETUSR` (user-group/level check). There is also no `PRGNM`
  program-name parameter anywhere in the module, so the "PRGNM passed for a
  different program id" quirk seen in some CLPs does not apply here.
- **No work file**: unlike the S661/SPM122 pattern there is no `MBRGET` /
  `ADDMBR` / `WRKDLC` hand-off; the whole request travels as two job parameters.

The listing itself -- its selection of teacher/class/commission records, its
layout, its subtotals and its school scope -- lives in `STC789JQ`, which is
**not staged**: those aspects are "Unable to determine from source code."

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| STC788CL.CLP | 68 | Controller: call the screen program, resolve the job queue (MENU16 option 8228), submit STC789JQ immediately or scheduled, announce the submission (MSGJOBQ) |
| STC788.RPG | 346 | Screen program: MENUCTL caption read, MENUPRF user read, payment-period validation, schedule validation, accept/cancel code |
| STC788FM.DSPF | 79 | Display file: single record SCRN1 (24 x 80 *DS3), CF01 and CF07 only |
| STC789JQ | not staged | Batch report generator -- out of scope (see Appendix A) |

Shared members read for interface accuracy (not part of this module):
MENUPRF.pf, MENUCTL.pf, OPTIONS.pf, MENU16.rpg, MSGJOBQ.clp, DAT505.rpg,
DAT506.rpg, DAT507.rpg, DATE10.rpg, IDATE.rpg, SGM525.rpg.

### 1.2 Scope

In scope: the request screen, every validation behind Cmd 07, the schedule
rules, the cancel path, and the submission contract to `STC789JQ`. Out of scope
/ not traceable: `STC789JQ` itself (unstaged), the display file `MSGJOBFM` and
`MENU13` used by the confirmation utility, and the `OPTIONX` control file read
by `DAT506`. Where those internals matter this document states exactly:
"Unable to determine from source code."

## 2. Program Overview

### 2.1 STC788CL (CLP, controller, 68 lines)

1. Declares the parameters: `&CANCOD` char 8, `&XRUNDT`/`&XRUNTM` dec(6 0),
   `&XSCHDT`/`&XSCHTM` char 6, `&REPFR`/`&REPTO` dec(8 0) with char(8)
   mirrors, plus the six `&CTLQ*` option fields (lines 10-26).
2. `CALL PGM(STC788) PARM(&REPFR &REPTO &XRUNDT &XRUNTM &CANCOD)` -- the first
   executable statement of the program; **no** user/authority check precedes it
   (lines 28-30).
3. `&CANCOD = 'CANCEL  '` -> `GOTO END`; nothing is submitted (32-34).
4. A commented-out `/* GOTO INTERACT */` sits on line 36 (dead branch,
   recorded in Modification History / section 23).
5. `CHGVAR &CTLQS 8228` + `CALL MENU16` -> `&CTLQAL`; `&RUNQ = &CTLQAL`
   (40-44). Comment on line 38: "RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF
   THE JOBQ".
6. `&REPFRC`/`&REPTOC` = numeric-to-character copies of the two dates (46-47).
7. `&XRUNDT = 0` -> `GOTO SCREEN1` (immediate submit). Otherwise
   `&XSCHDT`/`&XSCHTM` are taken from the returned run-at values and the job is
   submitted scheduled: `SBMJOB CMD(CALL PGM(STC789JQ) PARM(&REPFRC &REPTOC))
   JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)`; then
   `CALL MSGJOBQ 'STC789JQ '`; `GOTO END` (49-58).
8. `SCREEN1:` the same `SBMJOB` with `JOBQ(&RUNQ)` only (no schedule), then
   `CALL PGM(MSGJOBQ) PARM('STC789JQ  ')`; `GOTO END` (61-65).
9. `DLTOVR FILE(*ALL)` on line 67 sits after the last `GOTO END` and can never
   execute; the program sets no overrides at all. `END: ENDPGM` (68).

### 2.2 STC788 (OPM RPG, 346 lines)

| Aspect | Value |
|---|---|
| Header | "PROGRAM: STC788 / WRITTEN ON: 04 Mar 2016 / PROGRAMMER: Janice Tay / NOTES: Teacher Estimate Unpaid List By Period"; change line "291024 TAYLH Allow to input future date and <= schedule date" (lines 1-9) |
| Files | STC788FM (CF E WORKSTN); MENUCTL (IF E, UC mark); MENUPRF (IF E K) -- all externally described; no output (print) file at all |
| E-lists | ERR: 1 line x 15 records x 60 chars ("ERROR MESSAGES"), items 01-12, all referenced (lines 14, 334-346) |
| I-specs | SDS field USERID at positions 254-263; unused work DS TEMDAT (1-80) / TEMMM (1-60) / TEMDD (7-80) |
| *ENTRY PLIST | ZFRDT "Report From" (packed 8 0, self-defined at line 56), ZTODT "Report To" (packed 8 0, line 92), WRUNDT 6 0 (run at date), WRUNTM (packed 6 0 -- the STC788FM field), CANCOD char 8 |
| Start-up | OPEN / CHAIN record 1 (ind 99, untested) / CLOSE MENUCTL -> CTLCTR and CTLSCR captions; CHAIN MENUPRF by SDS USERID (ind 97) -> INUSR# = MENUSR or 0, never used again; EXSR INIT (31-39) |
| INIT | DATGET -> QDATE; DATCHG SYS -> XDATE + XCENT; DATE10 -> SCDATE (screen date, with century); DAT507 DMY -> SYSDAT (YYYYMMDD) and WSYSYM = SYSDAT/100; clears ZTODT/WTODT/WTOYM/TEMDAT/TEMMM/TEMDD/ZFRDT/WFRDT/WFRYM/OTDATE (293-332) |
| Screen loop | EXFMT SCRN1; clear ERROR; SETOF 21 23; MOVEA '00000000' *IN,25 (clears 25-32); MOVEA '000' *IN,40 (clears 40-42); Z-ADD 0 ZCHDAT; Cmd 01 handler; payment-period checks; schedule checks; booked-period check; `NKG GOTO START`; Cmd 07 accept (41-289) |
| Accept | `CANCOD = 'ACCEPT  '`, SETON LR, RETRN (285-289) |
| Return to controller | ZFRDT/ZTODT as YYYYMMDD (written by DAT507), WRUNDT/WRUNTM as the run-at values, CANCOD |

### 2.3 STC788FM.DSPF (79 lines)

One record format `SCRN1`; file keywords `DSPSIZ(24 80 *DS3)`,
`CHGINPDFT(CS)`, `MSGLOC(24)`, `PRINT`. Record TEXT is
'Event performance reporting selection screen' (copy-paste residue from another
module). Keys: `CF01`, `CF07`, `KEEP`, `BLINK`. Field map: see section 14.

## 3. Functional Specification

### 3.1 What the module does (business language)

- Requests the estimated class commission payable report for one payment period
  (a from-date and a to-date inside the same calendar month).
- Offers an optional booking: run later, at a chosen date and time.
- Validates everything before any job exists: presence, calendar validity,
  maintained year range, forward direction, single month, period ends before
  today (immediate run) or before the booked date (booked run), and a valid,
  non-past booking.
- Submits the batch job to the configured print queue and confirms the queueing
  to the user. Nothing is printed and nothing is written to a data file by the
  interactive part.

### 3.2 Inputs (screen fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| Payment Date From | WFRDT | 8Y 0, EDTWRD dd/mm/yyyy | yes | BR-003, BR-004, BR-005 (V1-V3) |
| Payment Date To | WTODT | 8Y 0, EDTWRD dd/mm/yyyy | yes | BR-003..BR-008 (V4-V9) |
| Schedule Run Date | WWRUND | 8Y 0, EDTWRD dd/mm/yyyy | no | BR-009..BR-012, BR-016 (V10-V13, V17) |
| Schedule Run Time | WRUNTM | 6Y 0, EDTWRD hh:mm:ss | with date | BR-013, BR-014, BR-015 (V14-V16) |

There are no other input fields: `TIME` (row 2 column 71) is a display-file
field that the program never reads or writes.

### 3.3 Processing (accept path)

Cmd 07 is honoured only on a pass in which every check succeeded (`NKG GOTO
START` at line 284 loops back when neither Cmd 01 nor Cmd 07 was pressed). On
accept the program returns `ACCEPT` with both dates already converted to
`YYYYMMDD` by `DAT507`; the controller converts them to character, resolves the
job queue through `MENU16` (option 8228) and submits
`CALL PGM(STC789JQ) PARM(&REPFRC &REPTOC)` to `JOBQ(&RUNQ)` -- with
`SCDDATE`/`SCDTIME` when `&XRUNDT` is non-zero, immediately otherwise -- then
calls `MSGJOBQ`.

### 3.4 Outputs

- One submitted batch job (`STC789JQ`) carrying exactly two parameters: the
  payment date from and the payment date to, both `YYYYMMDD` character.
- Job attributes: target queue from option 8228; scheduled start date/time when
  a booking was made.
- No spooled output, no data-file update, no member creation, no working file.
  The report content itself: Unable to determine from source code.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | inventory S No 665 "Tchr Estimate Class Commission Rpt" (menu number not populated in the inventory CSV) | entry |
| Controller | STC788CL | option lookup + SBMJOB + MSGJOBQ; no authorization call |
| Presentation | STC788FM.SCRN1 | one screen, KEEP/BLINK, CF01 + CF07 |
| Application logic | STC788.RPG | request validation only -- no data access beyond captions/user profile |
| Data access | MENUCTL (R, 1 record), MENUPRF (R, keyed), OPTIONS (R via MENU16), OPTIONX (R via DAT506) | all reads |
| Services | DATGET, DATCHG, DATE10, DAT505, DAT506, DAT507, IDATE, SGM525, MENU16, MSGJOBQ | family date/option/message suite |
| Batch consumer | STC789JQ | **Not found** (not staged) |

## 5. Process Flow

```mermaid
flowchart TD
    A["Menu option: Tchr Estimate Class Commission Rpt"] --> B["Controller STC788CL starts"]
    B --> C["No access check in the controller: no SGM580 and no GETUSR call"]
    C --> D["Selection screen: payment date from and to, schedule run date and time blank"]
    D --> E{"Cmd 01 Return pressed"}
    E -- "yes" --> F["End: no job submitted"]
    E -- "no" --> G{"Cmd 07 Accept pressed"}
    G -- "no" --> H["Screen re-displayed"]
    H --> D
    G -- "yes" --> I{"Both payment dates present, real, in range, same month, from not after to"}
    I -- "no" --> J["Message shown, affected field locked"]
    J --> H
    I -- "yes" --> K{"Schedule fields both blank"}
    K -- "yes" --> L{"Period ends before today"}
    L -- "no" --> J
    L -- "yes" --> M["Accept returned to controller"]
    K -- "no" --> N{"Schedule date and time valid, not in the past, period ends before the booked date"}
    N -- "no" --> J
    N -- "yes" --> M
    M --> O["Print job queue read from system option 8228"]
    O --> P{"Schedule run date returned as non-zero"}
    P -- "yes" --> Q["Submit job STC789JQ with booked start date and time"]
    P -- "no" --> R["Submit job STC789JQ immediately"]
    Q --> S["Job-queued confirmation shown by MSGJOBQ"]
    R --> S
    S --> T["End; batch job STC789JQ produces the report"]
```

Figure 1 -- process flow (render separately as diagrams/fig1_process_flow.jpg).

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | After EXFMT: ERROR cleared, ind 21/23 off, ind 25-32 and 40-42 cleared, ZCHDAT zeroed | clean pass each time round | RPG 43-47 |
| D2 | *INKA (Cmd 01) | CANCOD = 'CANCEL  ', GOTO ENDPGM | RPG 50-53 |
| D3 | WFRDT zero | ERR,05, ind 25, GOTO START | RPG 56-61 |
| D4 | (always) DAT507 WFRDT DMY -> YMD into ZFRDT; ZFRYM = ZFRDT/100 | internal from-date + year/month | RPG 62-68 |
| D5 | SGM525 flags WFRDT | ERR,06, ind 25 | RPG 71-79 |
| D6 | DAT506 flags WFRDT | utility message into ERROR, ind 25 | RPG 81-89 |
| D7 | WTODT zero | ERR,07, ind 26 | RPG 92-97 |
| D8 | (always) DAT507 WTODT DMY -> YMD into ZTODT; ZTOYM = ZTODT/100 | internal to-date + year/month | RPG 98-104 |
| D9 | SGM525 flags WTODT | ERR,08, ind 26 | RPG 107-115 |
| D10 | DAT506 flags WTODT | utility message into ERROR, ind 26 | RPG 117-125 |
| D11 | ZTODT >= SYSDAT and WWRUND = 0 and WRUNTM = 0 | ERR,10, ind 26 | RPG 128-135 (128 is a column-7 comment; 129-131 are the active change) |
| D12 | ZTODT < ZFRDT | ERR,09, ind 25 + 26 | RPG 138-142 |
| D13 | ZFRYM <> ZTOYM | ERR,11, ind 25 + 26 | RPG 145-149 |
| D14 | WWRUND = 0 and WRUNTM = 0 | GOTO SKIP -- all schedule checks skipped | RPG 153-156 |
| D15 | WWRUND = 0 (so WRUNTM <> 0) | ind 41, ERR,1 | RPG 160-163 |
| D16 | DAT505 split then IDATE flags the short schedule date | ind 41, ERR,1 | RPG 164-182 |
| D17 | DAT506 flags WWRUND (year range) | utility message into ERROR, ind 41 | RPG 186-194 |
| D18 | (always) DATCHG WRUNDT SYS -> YMD into SCHDAT + SCHCEN | booking expressed like the system date | RPG 196-203 |
| D19 | SCHCEN < XCENT, or SCHCEN = XCENT and SCHDAT < XDATE | ERR,2, ind 41 | RPG 207-218 |
| D20 | WRUNTM = 0 (so a date was given) | ERR,3, ind 42 | RPG 222-226 |
| D21 | WRUNTM < 0 or WRUNTM > 235959 | ERR,4, ind 42 | RPG 228-233 |
| D22 | XMINUT > 59 or XSECND > 59 | ERR,4, ind 42 | RPG 235-248 |
| D23 | Same-day booking and WRUNTM < QTIME (system time) | ERR,4, ind 42 | RPG 250-257 |
| D24 | Booked path: ZTODT >= ZCHDAT (schedule date converted to YMD) | ERR,12, ind 26 | RPG 259, 267-280 |
| D25 | (unreachable) WWRUND = 0 inside the booked block and ZTODT >= SYSDAT | ERR,10, ind 26 | RPG 260-266 -- see 23.2 |
| D26 | Neither Cmd 01 nor Cmd 07 (NKG) | GOTO START | RPG 284 |
| D27 | otherwise (Cmd 07, clean pass) | CANCOD = 'ACCEPT  ' | RPG 285 |
| D28 | CLP: &CANCOD = 'CANCEL  ' | GOTO END, no submit | CLP 32-34 |
| D29 | CLP: &XRUNDT = 0 | SCREEN1: submit immediately to JOBQ(&RUNQ) | CLP 49, 61-65 |
| D30 | CLP: &XRUNDT <> 0 | submit with SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) | CLP 50-58 |

Indicator map: **25** Payment Date From error (reverse video + position cancel),
**26** Payment Date To error, **41** Schedule Run Date error, **42** Schedule Run
Time error, **97** MENUPRF chain not found, **99** MENUCTL chain not found
(never tested), **K** = Cmd 01, **G** = Cmd 07, **LR** = last run. Every pass
`SETOF 21 23` is executed (no screen field uses 21 or 23 -- template residue) and
`MOVEA '00000000' *IN,25` / `MOVEA '000' *IN,40` clear 25-32 and 40-42.

## 7. State Transitions

The module is stateless. One invocation moves through:
ENTRY -> SCREEN (loop: blank / partly filled / in error / valid) -> CANCELLED
(Cmd 01, nothing created) or ACCEPTED (Cmd 07 -> job request QUEUED, either
immediate or SCHEDULED) -> END. Nothing survives the run: no data file is
written, no member is created, no override is left in force, and the job request
exists only as job parameters and job attributes. After the job leaves the queue
its lifecycle belongs to the scheduler and to `STC789JQ`: Unable to determine
from source code.

---

## 8. Business Rules

# Tchr Estimate Class Commission Rpt

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the "Tchr Estimate Class Commission Rpt"
module (menu S665: controller program STC788CL, interactive program STC788,
batch report job STC789JQ) in plain business language. It is one of four
module documents; the companion documents are the User Stories, the ERD, and
the Complete Functional Specification (which embeds this wiki in full).

The module lets an authorized music-school user request the teacher estimated
class commission payable report for a payment date range: the user enters a
"payment date from" and a "payment date to" that must fall inside one calendar
month, optionally books the run for a later date and time, and accepts. The
screen only collects and validates the request; the report itself is produced
by a batch job that the controller submits to the configured print job queue.

The screen itself is titled "Tchr Estimate Class Commission Payable" and the
program's own header describes it as "Teacher Estimate Unpaid List By Period",
so the module is the period-based (by payment date range) estimate of class
commission payable to teachers. What the printed report actually contains is
Unable to determine from source code, because the batch job STC789JQ is not in
staging.

Source basis: staged members STC788CL.CLP (68 lines), STC788.RPG (346 lines),
STC788FM.DSPF (79 lines) in
01_SOURCE_FILE\STC788CL_Tchr_Estimate_Class_Commission_Rpt. Shared members
read for interface accuracy: MENUPRF.pf, MENUCTL.pf, OPTIONS.pf, DAT505,
DAT506, DAT507, DATE10, IDATE, SGM525, MENU16, MSGJOBQ. No live system access
was used; wherever the staged source cannot prove a behaviour, the statement
reads exactly "Unable to determine from source code."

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

The module is a report request screen. The user chooses a payment date range
(from and to, inside one calendar month) for which class commission payable to
teachers is to be estimated, decides whether the report should run now or at a
booked date and time, and accepts. The controller then submits the batch
report job to the school print job queue and tells the user the job has been
queued. Nothing is printed by the screen itself, and nothing is written to any
master or working file by this module.

| Program | Type | Purpose |
|---|---|---|
| STC788CL | CL controller | Run the selection program; resolve the print job queue from system option 8228; submit or schedule the batch report job STC789JQ; announce the submission (MSGJOBQ). It contains no access-check call |
| STC788 | Interactive RPG | One selection screen: collect and validate the payment date range and the optional schedule date/time; return accept or cancel to the controller |
| STC788FM | Display file | The selection screen (green-screen title: "Tchr Estimate Class Commission Payable"); command keys Cmd 01 (Return) and Cmd 07 (Accept) |
| STC789JQ | Batch report job | Produces the actual teacher commission report as spooled output. Source not staged: content, layout, files read and school scope are Unable to determine from source code |

## 2. How to Access This Module

This module is offered as menu option "Tchr Estimate Class Commission Rpt"
(S No 665) in the Music School Administration menu. Unlike most listing
modules in the same menu family, the staged controller contains no call to a
shared access-check program: there is no SGM580 call and no GETUSR call
anywhere in STC788CL. Entry is therefore protected only by the calling menu
itself and by IBM i object authority on the programs and files.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 665) | (option number not confirmed from source) | STC788CL |

## 3. User Stories

Full stories (with acceptance criteria) are in STC788-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Teacher Estimate Class Commission Request Screen | P0 | BR-001, BR-002 |
| US-002 | Choose the Payment Date Range the Report Covers | P0 | BR-003 to BR-008 |
| US-003 | Run Now or Book the Report for a Later Date and Time | P1 | BR-009 to BR-016 |
| US-004 | Accept the Request or Return Without Reporting | P0 | BR-017, BR-018 |
| US-005 | Have the Report Job Submitted and Announced Automatically | P0 | BR-018 to BR-020 |

## 4. Business Rules

### BR-001: There is no access check inside this module

The controller starts the selection program immediately: it does not retrieve
the signed-in user for an authority check and it calls neither the school-user
check (SGM580) nor the group/user check (GETUSR). Access to the module is
therefore enforced only by the calling menu and by IBM i object authority on
STC788CL, STC788 and the files it uses.

Source: STC788CL.CLP lines 9-30 -- PGM begins by declaring variables and
calls STC788 as its first executable statement; no CALL SGM580 / GETUSR and no
RTVUSRPRF appear anywhere in the 68-line member.

### BR-002: The request screen is the only screen, with two command keys

The user is shown one 24 x 80 screen titled "Tchr Estimate Class Commission
Payable" carrying the program reference 'STC788', the current date, the two
payment date fields, the two schedule fields, the control lines, and an error
line. Only two command keys are enabled: Cmd 01 (Return) and Cmd 07 (Accept).
The time shown beside the "Time:" label is never filled in by this program.

Source: STC788FM.DSPF record SCRN1 -- CF01 and CF07 only (no Cmd 03 / Cmd 12),
title text at row 2, 'Cmd 01 = Return' and 'Cmd 07 = Accept' at row 23; the
Time field (row 2, column 71) has no matching program field, and the only TIME
operation in STC788.RPG (line 250) writes a work field used for schedule
validation.

### BR-003: Both payment dates are mandatory

A report cannot be requested without a "payment date from" and a "payment date
to". A blank from-date is refused with "Date from must not be blank !"; a
blank to-date is refused with "Date from must not be blank !" (the message
text repeats the from-date wording), and the affected field is locked until it
is corrected.

Source: STC788.RPG lines 56-61 (zero test on the from-date, message 05, field
lock 25) and lines 92-97 (zero test on the to-date, message 07, field lock 26).

### BR-004: Each payment date must be a real calendar date

Each entered payment date is read in day/month/year form and checked as a real
calendar date by the shared date-format checker (SGM525). An impossible date
(for example 31 02 2024) is refused -- "Date from must be in YYYYMM format."
for the from-date and the same wording for the to-date -- and the field is
locked. The wording is misleading: the fields are entered and checked as
day/month/year, not as a year-month value.

Source: STC788.RPG lines 71-79 (SGM525 on the from-date, message 06, lock 25)
and lines 106-115 (SGM525 on the to-date, message 08, lock 26); the screen
edit words for both fields are day/month/year.

### BR-005: Each payment date must fall inside the maintained valid year range

Both dates are also passed to the shared year-range validator (DAT506), which
reads the from-year and to-year limits from the system control table and, when
the date is outside them, supplies its own message text; that text is shown on
the error line and the field is locked.

Source: STC788.RPG lines 80-89 (from-date, utility message written straight to
the error line, lock 25) and lines 116-125 (to-date, lock 26); DAT506 chains
the two year-limit rows and returns its 34-character message.

### BR-006: The payment date range must run forwards

If the to-date is earlier than the from-date, the request is refused with
"Date from must be <= date to." and both date fields are locked.

Source: STC788.RPG lines 137-142 (converted to-date less than converted
from-date, message 09, locks 25 and 26).

### BR-007: The payment date range must stay inside one calendar month

The from-date and the to-date must have the same year and month. A range that
crosses a month boundary is refused with "From Date Yr/Mth <> To Date
Yr/Mth." and both date fields are locked. This is what makes the report a
single-period report.

Source: STC788.RPG lines 144-149 (year-and-month part of the from-date
compared with the year-and-month part of the to-date, message 11, locks 25 and
26); the year-month values are derived at lines 67-68 and 103-104.

### BR-008: Without a booked run, the period may not include today or later

When the user asks for an immediate run (both schedule fields blank), the
payment to-date must be strictly earlier than the current system date;
otherwise "Date to must be <  system date." is shown and the to-date field is
locked. This rule is switched off as soon as a schedule date or time is
entered, which is what allows a future period to be booked (see BR-016).

Source: STC788.RPG lines 126-135 (to-date greater than or equal to the system
date and both schedule fields zero, message 10, lock 26); the system date is
built once at start-up from the date services (lines 310-319).

### BR-009: No schedule requested means run now

When both the schedule run date and the schedule run time are blank, all
schedule validation is skipped and, on accept, the job is submitted for
immediate processing.

Source: STC788.RPG lines 151-156 (both-zero test branches straight to the end
of validation); STC788CL.CLP lines 49 and 61-64 (when the returned run date is
zero the job is submitted with no schedule attributes).

### BR-010: A schedule time without a schedule date is invalid

If a schedule time is entered while the schedule date is blank, the request is
refused with "Invalid Run at Date entered." and the date field is locked.

Source: STC788.RPG lines 153-163 (the zero test on the schedule date is
reached only when the schedule time is non-zero; message 01, lock 41).

### BR-011: The schedule date must be a real date inside the valid year range

The schedule date is converted to a short system date and checked as a real
calendar date; an invalid date is refused with "Invalid Run at Date entered."
It is then checked against the maintained year range, and a year outside the
range is refused with the validator's own message text. In both cases the
schedule date field is locked.

Source: STC788.RPG lines 164-194 (conversion, calendar check, message 01, lock
41; year-range check with the validator's message copied to the error line,
lock 41).

### BR-012: The schedule date cannot be in the past

A schedule date earlier than the current date is refused with "Run at Date
cannot be before Current Date." (century first, then date), and the schedule
date field is locked. Today is accepted.

Source: STC788.RPG lines 196-218 (schedule century compared with the system
century, then schedule date compared with the system date, message 02, lock
41).

### BR-013: A booked date must carry a time

If the schedule date is filled in but the schedule time is 0, the request is
refused with "Run at Time can only be 0 if the Run at Date is blank." and the
time field is locked.

Source: STC788.RPG lines 220-226 (schedule time zero test, message 03, lock
42).

### BR-014: The schedule time must be a valid clock time

The schedule time must lie between 0 and 235959, and its minute and second
parts must each be 59 or less; otherwise "Invalid Run at Time entered." is
shown and the time field is locked.

Source: STC788.RPG lines 228-248 (range test below 0 or above 235959, minutes
derived by dividing the value by 100, seconds from the same value, message 04,
lock 42).

### BR-015: A same-day booking must be in the future

If the schedule date is today, the schedule time must be later than the
current system time; a time that has already passed is refused with "Invalid
Run at Time entered." and the time field is locked.

Source: STC788.RPG lines 250-257 (system time taken, then schedule century
equal to the system century, schedule date equal to the system date and
schedule time less than the system time, message 04, lock 42).

### BR-016: When the run is booked, the period must end before the booked date

This is the 2024 enhancement ("Allow to input future date and <= schedule
date"). When a schedule date is present, the payment to-date must be strictly
earlier than the schedule date; otherwise "Date to must be <  schedule date."
is shown and the to-date field is locked. The conversion of the schedule date
and the comparison are the active part of the change; the parallel
"must be < system date" test inside the same block can no longer be reached
(see BR-008 and Known Gaps).

Source: STC788.RPG lines 258-280 (schedule date converted to the same internal
form as the payment dates, then to-date greater than or equal to the converted
schedule date, message 12, lock 26); change marks '29104' and change bars in
the sequence-number area of lines 47, 128-131 and 258-280.

### BR-017: Return discards the request

Cmd 01 (Return) at any time ends the module. The selection program returns the
cancel outcome to the controller, which ends immediately; no job is submitted.
The module keeps no temporary data: no working file is created, and no file
override is left behind.

Source: STC788.RPG lines 49-53 (Cmd 01 handler sets the outcome to 'CANCEL'
and returns); STC788CL.CLP lines 32-34 (cancel outcome branches to the end of
the program).

### BR-018: Accept hands the period to the batch report job

On Cmd 07 (Accept) with every validation passed, the selection program returns
the accept outcome together with the from-date and to-date in year-month-day
form. The controller looks up the configured print job queue from system
option 8228 (via the shared option-lookup program MENU16) and submits the
report program STC789JQ to that queue, passing the two dates as
year-month-day character values.

Source: STC788.RPG lines 282-288 (accept outcome when Cmd 07 is set);
STC788CL.CLP lines 40-47 (option 8228 lookup, job queue taken from the option
alpha value, dates converted to character) and lines 53-55 / 61-63
(SBMJOB CMD(CALL PGM(STC789JQ) PARM(&REPFRC &REPTOC))).

### BR-019: A booked run starts later, an unbooked run starts at once

The controller schedules the job only when the returned schedule date is
non-zero: it then submits with the booked start date and start time; otherwise
it submits the same call to the job queue for immediate processing. The
decision tests the date only, not the time. The schedule values themselves are
not passed to the report program; they are used only as job scheduling
attributes.

Source: STC788CL.CLP lines 49-65 (IF &XRUNDT *EQ 0 branches to the unscheduled
submit; otherwise SBMJOB ... SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)); the JQ
parameter list carries only the two report dates.

### BR-020: The queued job is announced to the user

After submitting -- immediately or scheduled -- the controller calls the shared
job-queue message program (MSGJOBQ) with the job reference 'STC789JQ', so the
user is shown the queued-job confirmation screen before returning to the menu.

Source: STC788CL.CLP line 56 (CALL MSGJOBQ 'STC789JQ ' on the scheduled path)
and line 64 (CALL PGM(MSGJOBQ) PARM('STC789JQ  ') on the immediate path); the
staged MSGJOBQ member displays its message record and waits for a keypress.

### BR-021: The report itself belongs to the batch job

The interactive part of the module produces no output list. Everything the
teacher commission report actually contains -- selection of teacher, class and
commission records, school scope, ordering, subtotals and layout -- happens in
STC789JQ, which is not staged: Unable to determine from source code.

Source: no output (print) specification exists in STC788.RPG; the display file
carries an unused print keyword; the report job is submitted by STC788CL.CLP
lines 53-55 / 61-63.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Tchr Estimate Class Commission Rpt" from the menu; the
   controller STC788CL starts. There is no access-check call, so the screen is
   shown straight away.
2. The selection program reads the menu control record (for the two screen
   control lines) and the signed-in user's row in the user profile table (the
   internal user number is read but not used further), and prepares the
   screen: both payment dates and both schedule fields are blank, and the
   header date shows today.
3. The user enters the payment date from and to (same calendar month), and
   either leaves both schedule fields blank for a run now or fills in a
   schedule date and time for a booked run.
4. On Cmd 07 (Accept) the screen validates: dates present, real, inside the
   valid year range, from not after to, one calendar month, period ends before
   today (immediate run) or before the booked date (booked run), and the
   booked date/time itself valid and not in the past. Any failure shows the
   message, locks the affected field and re-displays the screen.
5. On Cmd 01 (Return) the module ends and nothing is submitted.
6. On a fully passing accept, the controller reads system option 8228 for the
   print job queue name and submits the report job STC789JQ -- immediately, or
   scheduled at the booked date and time -- passing only the two payment dates.
7. The controller displays the job-queued confirmation (MSGJOBQ) and ends.
8. The batch job STC789JQ later produces the teacher commission report as
   spooled output (content and layout: Unable to determine from source code --
   STC789JQ not staged).

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Tchr Estimate Class Commission Rpt"] --> B["Controller STC788CL starts"]
    B --> C["No access check in the controller: no SGM580 and no GETUSR call"]
    C --> D["Selection screen: payment date from and to, schedule run date and time blank"]
    D --> E{"Cmd 01 Return pressed"}
    E -- "yes" --> F["End: no job submitted"]
    E -- "no" --> G{"Cmd 07 Accept pressed"}
    G -- "no" --> H["Screen re-displayed"]
    H --> D
    G -- "yes" --> I{"Both payment dates present, real, in range, same month, from not after to"}
    I -- "no" --> J["Message shown, affected field locked"]
    J --> H
    I -- "yes" --> K{"Schedule fields both blank"}
    K -- "yes" --> L{"Period ends before today"}
    L -- "no" --> J
    L -- "yes" --> M["Accept returned to controller"]
    K -- "no" --> N{"Schedule date and time valid, not in the past, period ends before the booked date"}
    N -- "no" --> J
    N -- "yes" --> M
    M --> O["Print job queue read from system option 8228"]
    O --> P{"Schedule run date returned as non-zero"}
    P -- "yes" --> Q["Submit job STC789JQ with booked start date and time"]
    P -- "no" --> R["Submit job STC789JQ immediately"]
    Q --> S["Job-queued confirmation shown by MSGJOBQ"]
    R --> S
    S --> T["End; batch job STC789JQ produces the report"]
```

## 6. Validation Rules

All validations run in the interactive program on every pass of the screen. A
failure loads the message onto the error line (row 21), locks the affected
field(s), and re-displays the screen. Accept (Cmd 07) is honoured only after a
pass in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Payment date from must be entered | Payment date from (blank) | "Date from must not be blank !"; from-date locked |
| V2 | Payment date from must be a real day/month/year date | Payment date from | "Date from must be in YYYYMM format."; from-date locked |
| V3 | Payment date from within the maintained year range | Payment date from | message supplied by the shared year-range program; from-date locked |
| V4 | Payment date to must be entered | Payment date to (blank) | "Date from must not be blank !"; to-date locked |
| V5 | Payment date to must be a real day/month/year date | Payment date to | "Date from must be in YYYYMM format."; to-date locked |
| V6 | Payment date to within the maintained year range | Payment date to | message supplied by the shared year-range program; to-date locked |
| V7 | To-date not earlier than from-date | converted to-date < converted from-date | "Date from must be <= date to."; both date fields locked |
| V8 | From and to in the same calendar month | from year-month <> to year-month | "From Date Yr/Mth <> To Date Yr/Mth."; both date fields locked |
| V9 | Immediate run: period must end before today | to-date >= system date and both schedule fields blank | "Date to must be <  system date."; to-date locked |
| V10 | Schedule time requires a schedule date | Schedule date blank, schedule time entered | "Invalid Run at Date entered."; schedule date locked |
| V11 | Schedule date is a real calendar date | Schedule date | "Invalid Run at Date entered."; schedule date locked |
| V12 | Schedule date within the maintained year range | Schedule date | message supplied by the shared year-range program; schedule date locked |
| V13 | Schedule date not before today | schedule century/date < system century/date | "Run at Date cannot be before Current Date."; schedule date locked |
| V14 | Schedule time required when a schedule date is present | Schedule time 0 with schedule date present | "Run at Time can only be 0 if the Run at Date is blank."; schedule time locked |
| V15 | Schedule time is a valid clock time | below 0, above 235959, minute part above 59, or second part above 59 | "Invalid Run at Time entered."; schedule time locked |
| V16 | Same-day schedule time must be in the future | schedule date = today and schedule time <= system time | "Invalid Run at Time entered."; schedule time locked |
| V17 | Booked run: the period must end before the booked date | to-date >= schedule date (schedule date present) | "Date to must be <  schedule date."; to-date locked |

Note: checks V10 to V17 are skipped entirely when both schedule fields are
blank (run-now path), except that V9 applies only on that path.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| USER PROFILE (MENUPRF) | The signed-in user's profile row, chained by user ID at start-up; carries the default menu, default job description, override output queue and job queue, default company and internal user number | BR-002; the internal user number read here is not used further and is not passed to the report job |
| MENU CONTROL (MENUCTL) | Control record read once at start-up; supplies the two control lines shown on the screen | BR-002; its broader contribution is Unable to determine from source code |
| SYSTEM OPTION (OPTIONS, read via MENU16) | Option 8228 names the print job queue the report job is submitted to | BR-018 |
| REPORT JOB REQUEST (no physical file -- parameter set) | The accepted request: payment date from, payment date to (both year-month-day), schedule date/time as job attributes, target job queue | BR-018, BR-019; nothing is written to disk by this module |
| TEACHER CLASS COMMISSION ESTIMATE (physical file Unable to determine from source code) | The teacher/class/commission records the batch job lists for the requested payment date range | read only, by STC789JQ (source not staged) |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| STC788 | STC788CL | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | STC788CL | System option 8228 lookup (returns description, status, numeric value, edit code and alpha value; the alpha value is used as the job queue) | Available (CTLSRC); staged with real content in the SST930 module folder |
| STC789JQ | STC788CL (SBMJOB) | Batch teacher commission report job | Not found |
| MSGJOBQ | STC788CL | Queued-job confirmation screen | Available (CTLSRC); staged in _SUBPROGRAMS |
| DATGET | STC788 | Retrieve the system date | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATCHG | STC788 (twice) | Date format conversion (system form to year-month-day) | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATE10 | STC788 | System date with century for the screen header | Available (CTLSRC); staged with real content |
| DAT507 | STC788 (five times) | Convert a day/month/year date to year/month/day | Available (CTLSRC); staged with real content |
| SGM525 | STC788 (twice) | Calendar date validity of a day/month/year date | Available (staged with real content in _SUBPROGRAMS) |
| DAT506 | STC788 (three times) | Year-range validation; supplies its own message text | Available (staged with real content) |
| DAT505 | STC788 | Convert the 8-digit schedule date to century plus short date | Available (staged with real content) |
| IDATE | STC788 | Calendar validity of the short schedule date | Available (staged with real content) |

No access-check program (SGM580, GETUSR) is called by this module.

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| STC788FM | STC788 | The selection screen (single record format; declares an unused print keyword) | Available (SCSRC) -- staged with this module |
| MENUPRF | STC788 | User profile row chained by signed-in user ID; the internal user number is read and not used | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | STC788 | Control record read once at start-up; the two same-named control lines fill the screen control lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| OPTIONS | MENU16 (called by STC788CL) | Option 8228 = print job queue name | Available (CTLSRC); file definition staged (OPTIONS.pf in _SUBPROGRAMS) |
| OPTIONX | DAT506 (called by STC788) | Valid from-year and to-year used by the year-range validator | File definition not staged (Not found); the closely related OPTIONS.pf is staged |
| Report source files | STC789JQ (not staged) | Teacher, class and commission records behind the report | Unable to determine from source code |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | No in-program check: no SGM580 and no GETUSR call exists in the staged controller | Access depends on the calling menu and on IBM i object authority for STC788CL / STC788 / STC788FM |
| Read a user profile row | MENUPRF read authority | If the signed-in user has no MENUPRF row, the internal user number is simply set to zero and the screen is displayed anyway (no message) |
| Accept the run | No additional in-program check | The internal user number is never used, and no school-scope parameter is passed to the report job |
| See the report | Batch job authority | Whether the report is limited to the schools the requester is authorized for is Unable to determine from source code (STC789JQ not staged) |

Risk note: the report covers teacher pay (commission) data for the whole
school network. Nothing in the staged source restricts the requester, and the
request that reaches the batch job carries only two dates -- no user number,
no school. Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). All twelve entries are reached by active code:

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Invalid Run at Date entered. | Schedule time entered with the schedule date blank, or the schedule date is not a real calendar date |
| 02 | Run at Date cannot be before Current Date. | Schedule date earlier than today |
| 03 | Run at Time can only be 0 if the Run at Date is blank. | Schedule date present but schedule time 0 |
| 04 | Invalid Run at Time entered. | Schedule time out of range, minute or second part above 59, or (for a same-day booking) not after the current time |
| 05 | Date from must not be blank ! | Payment date from left blank |
| 06 | Date from must be in YYYYMM format. | Payment date from is not a real day/month/year date |
| 07 | Date from must not be blank ! | Payment date to left blank (the message repeats the from-date wording) |
| 08 | Date from must be in YYYYMM format. | Payment date to is not a real day/month/year date (the message repeats the from-date wording) |
| 09 | Date from must be <= date to. | Payment date to is earlier than the payment date from |
| 10 | Date to must be <  system date. | Immediate run requested with a period that includes today or a future date |
| 11 | From Date Yr/Mth <> To Date Yr/Mth. | The payment date range crosses a calendar month |
| 12 | Date to must be <  schedule date. | Booked run requested with a period that does not end before the booked date |

In addition, the shared year-range validator (DAT506) supplies its own message
text (including the maintained from-year and to-year); that text is displayed
verbatim on the error line when it flags a date.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| No access check in the module | STC788CL contains no SGM580 or GETUSR call, unlike sibling listing modules. Any user who can reach the menu option and execute the program can request this teacher-pay report. | BR-001; US-001, US-005 |
| Batch report program not staged | STC789JQ is not in staging: the report's content, layout, school scope, and whether commission figures are restricted to the requester's schools cannot be documented. The request itself carries only the two dates -- no user number and no school list. | BR-018, BR-019, BR-021; US-005 |
| Payment period is one month only | The from and to dates must be in the same calendar month, so a term or multi-month review needs several runs. As-coded behaviour. | BR-007; US-002 |
| Confusing date messages | The "must be in YYYYMM format" and "Date from must not be blank !" messages are shown against the to-date and against day/month/year fields; the wording does not match what the user typed. | BR-003, BR-004; US-002 |
| Unreachable variant of the period rule | Inside the post-schedule-validation block, the branch that re-applies "Date to must be < system date" can never be reached (a blank schedule date with a schedule time already fails earlier, and both fields blank skip the block). The reachable rule is the booked-date comparison. | BR-008, BR-016; US-003 |
| A cleared booking can stay sticky | The schedule date returned to the controller is only re-set when a schedule date is entered and validated; if a user books a run, then clears the schedule fields and accepts, the schedule date may still be returned as non-zero, and the controller schedules on the date alone (it does not test the time). As-coded behaviour; would need a live test to confirm in practice. | BR-019; US-003, US-005 |
| Unused data from the user profile | The internal user number from the user profile table is read at start-up and never used; a user missing from that table is not reported. | BR-002; US-001 |
| Screen time never shown | The "Time:" value on the header is never written by the program, so the clock field stays blank. | BR-002; US-001 |
| Only two command keys | Cmd 03 and Cmd 12 are not enabled on the record; the only way to leave without reporting is Cmd 01 (Return). Pressing another function key is not handled by the program. | BR-002, BR-017; US-004 |
| Unreachable cleanup in the controller | The controller's "remove all file overrides" statement sits after the last branch label path and can never run; the module sets no overrides anyway. | BR-017, BR-020 |
| Date services are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable from staged source. | BR-008, BR-011, BR-012 |

## 12. Considerations for Modernisation

1. **Recover or rebuild STC789JQ** (the batch report generator) so the report
   content, layout and school scoping of teacher commission payable are known
   and can be carried across.
2. **Add an explicit authorization step**: the module currently relies on menu
   and object authority only. A modern equivalent should check the requester
   (school user group and access level) and scope the report to the schools the
   requester may see, passing that scope to the report job.
3. **Relax or explain the single-month rule**: multi-month commission reviews
   currently need one run per month.
4. **Fix the message wording**: use "Payment date to ..." wording and
   day/month/year format hints instead of the copied from-date and YYYYMM text.
5. **Remove dead logic**: the unreachable "before system date" branch inside
   the booked-run block, the unused internal user number, the unused
   year-month work value, the unused date work area, the unused field-lock
   group, the screen time field that is never filled, the unused print keyword
   on the display file, and the unreachable override cleanup in the controller.
6. **Make an unbooking explicit**: clearing the schedule fields should reset
   the returned schedule date to zero, and the controller should require both
   a date and a time before scheduling.
7. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) with native date/time handling, and replace
   the option-8228 job-queue lookup with a configuration setting.

## 13. Modification History

From the source headers and the sequence-area change marks in the staged
members:

| Date | Author | Change |
|---|---|---|
| 04 Mar 2016 | Janice Tay | STC788 ("Teacher Estimate Unpaid List By Period") and STC788CL ("CL for STC788") written |
| 291024 (29 Oct 2024) | TAYLH | "Allow to input future date and <= schedule date": the old hard rule that the payment to-date be below the system date is commented out (line 128, column 7 '*') and replaced by (a) the same rule applied only when no schedule is requested (lines 129-131) and (b) a new rule that the payment to-date be earlier than the booked schedule date (lines 258-280, message 12) |
| display file, header comment | TRACY / QPGMR (1991/1994 tool stamps) and A*%%TS stamp 20160309 TAYLH | STC788FM last saved 09 Mar 2016 by TAYLH; the record text still reads 'Event performance reporting selection screen', a copy-paste residue from another module |

No line in STC788.RPG carries '-' in column 7 (no commented-out code block);
the one commented-out statement removed by the 2024 change is marked with '*'
in column 7 and is listed above and in the Functional Specification section 23.

---

## 9. User Stories

# Tchr Estimate Class Commission Rpt

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the "Tchr
Estimate Class Commission Rpt" module (STC788CL / STC788, batch report job
STC789JQ) from the point of view of the people who use it. Stories are written
in plain business language and grouped by theme, so business stakeholders,
product owners and testers can review them without understanding the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete, and every criterion is traceable
to the staged source.

---

## Metadata

| Field | Value |
|---|---|
| Module | Tchr Estimate Class Commission Rpt (S665) |
| Primary Program | STC788 |
| Controller | STC788CL |
| Batch report generator | STC789JQ (submitted to the job queue named in system option 8228) |
| Display file | STC788FM (screen title "Tchr Estimate Class Commission Payable") |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher pay / class commission |
| Primary Users | Music school administration and education-department payroll users |
| Access Level | No in-program check: no SGM580 or GETUSR call in the controller; access rests on the menu and IBM i object authority |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC788CL.CLP (68 lines), STC788.RPG (346 lines), STC788FM.DSPF (79 lines) -- staged |

---

## Story Map Overview

The 5 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Screen | US-001 | Opening the request screen (note: no access-check call in this module) |
| Epic 2: Choosing the Period | US-002 | Payment date range inside one calendar month |
| Epic 3: Scheduling | US-003 | Run now, or book the report for a later date and time |
| Epic 4: Requesting the Report | US-004, US-005 | Accept or return; automatic job submission, announcement and downstream report |

---

## How to Access This Module

This module is reached from the Music School Administration menu as option
"Tchr Estimate Class Commission Rpt" (S No 665; option number not confirmed
from source). The staged controller does not run an access check, so entry is
gated only by the menu and by IBM i object authority on the programs and files.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | STC788CL |

---

## Epic 1: Access and Screen

---

### US-001 | Open the Teacher Estimate Class Commission Request Screen

**As a** music school administration user,
**I want to** open the "Tchr Estimate Class Commission Payable" request
screen,
**so that** I can ask for the estimated class commission payable report for a
chosen payment period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I reach the menu option, then the request screen is displayed
  immediately: the staged controller contains no call to a school-user or
  group/user access check, so no in-program authority decision is made (the
  only gates are the menu and IBM i object authority).
- Given the screen opens, then it shows the program reference 'STC788', the
  title "Tchr Estimate Class Commission Payable", today's date in the header,
  the two control lines, the payment date pair "Payment Date From.: [ ] To
  [ ]" in day/month/year form, the "Schedule Run Date.:" and "Schedule Run
  Time.:" fields with the format hints (DD/MM/YYYY) and (HH:MM:SS), the red
  error line, and the command help "Cmd 01 = Return" and "Cmd 07 = Accept".
- Given the screen opens, then all four entry fields are blank -- neither the
  payment dates nor the schedule fields are pre-filled, so nothing can be
  accepted until I have typed the period.
- Given the screen opens, then the "Time:" value in the header is blank: this
  program never fills the time display (as-coded behaviour).
- Given I am on the screen, then only Cmd 01 (Return) and Cmd 07 (Accept) are
  enabled; Cmd 03 and Cmd 12 are not offered and nothing in the program acts
  on any other function key.
- Given my user profile is not registered in the user profile table, then I am
  still allowed on to the screen -- the internal user number is simply read as
  zero and is not used anywhere in this module (no message is raised).

**Business Rules Covered:** BR-001 (no access check), BR-002 (screen and
command keys) -- Business Rules Wiki section 4

#### User Interface

**Screen:** Tchr Estimate Class Commission Rpt -- request screen (record
SCRN1, 24 rows x 80 columns, green-screen title "Tchr Estimate Class
Commission Payable"). Row 1: 'STC788' at column 3, the control line at column
20 (reverse video), "Date:" at column 65 and today's date at column 71. Row 2:
the title at column 20 (reverse video), "Time:" at column 65 and the (unused)
time value at column 71. Row 8: "Payment Date From.:" at column 9, the from
date at column 30, "To" at column 41 and the to date at column 44, all
day/month/year. Row 14: "Schedule Run Date.:" at column 9, the field at column
30, "(DD/MM/YYYY)" at column 42. Row 16: "Schedule Run Time.:" at column 9, the
field at column 30, "(HH:MM:SS)" at column 42. Row 21: red error line. Row 22:
second control line. Row 23: 'Cmd 01 = Return' (column 2) and 'Cmd 07 =
Accept' (column 30).

---

## Epic 2: Choosing the Period

---

### US-002 | Choose the Payment Date Range the Report Covers

**As a** music school administration user,
**I want to** enter a payment date from and to that define the commission
period,
**so that** the report estimates class commission payable for exactly the
payments I am reviewing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the payment date from blank and press Cmd 07 (Accept), then
  "Date from must not be blank !" is shown and that field is locked until I
  enter a date.
- Given I leave the payment date to blank and press Cmd 07, then "Date from
  must not be blank !" is shown and the to-date field is locked (the message
  repeats the from-date wording -- reported as found).
- Given either payment date is not a real calendar date in day/month/year form
  (for example 31 02 2024), then "Date from must be in YYYYMM format." is
  shown against that field and the field is locked, even though the field is
  entered as day/month/year (as-coded wording; reported as found).
- Given either payment date falls outside the maintained valid year range,
  then the message supplied by the shared year-range program is shown and that
  field is locked.
- Given the payment date to is earlier than the payment date from, then "Date
  from must be <= date to." is shown and both date fields are locked.
- Given the two dates fall in different calendar months, then "From Date
  Yr/Mth <> To Date Yr/Mth." is shown and both date fields are locked: a
  request always covers one calendar month only.
- Given I ask for an immediate run (both schedule fields blank) and my period
  includes today or a future date, then "Date to must be <  system date." is
  shown and the to-date field is locked.
- Given all period checks pass, then the two dates are handed to the report
  job in year-month-day form on Accept.

**Business Rules Covered:** BR-003 to BR-008 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Tchr Estimate Class Commission Payable (green-screen title).
"Payment Date From.:" at row 8, column 9; the from-date field at row 8, column
30 (8-digit numeric displayed as dd/mm/yyyy, reverse video, underlined,
protected when in error); "To" at row 8, column 41; the to-date field at row 8,
column 44 (same display, own lock indicator). No format hint is printed for
the pair, unlike the schedule fields.

---

## Epic 3: Scheduling

---

### US-003 | Run Now or Book the Report for a Later Date and Time

**As a** music school administration user,
**I want to** either run the report straight away or book it for a chosen date
and time,
**so that** the commission estimate is produced when the month-end process
needs it.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both the Schedule Run Date and the Schedule Run Time blank,
  then no schedule validation runs and, on Accept, the job is submitted for
  immediate processing.
- Given I enter a Schedule Run Time but leave the date blank, then "Invalid
  Run at Date entered." is shown and the date field is locked.
- Given I enter a Schedule Run Date that is not a real calendar date, then
  "Invalid Run at Date entered." is shown and the field is locked; given the
  date is outside the maintained year range, then the message supplied by the
  shared year-range program is shown and the field is locked.
- Given I enter a Schedule Run Date earlier than today, then "Run at Date
  cannot be before Current Date." is shown and the field is locked; today and
  later dates are accepted.
- Given I enter a Schedule Run Date but leave the Schedule Run Time at 0, then
  "Run at Time can only be 0 if the Run at Date is blank." is shown and the
  time field is locked.
- Given I enter a Schedule Run Time below 00:00:00 or above 23:59:59, or with a
  minute or second part above 59, then "Invalid Run at Time entered." is shown
  and the time field is locked.
- Given my Schedule Run Date is today and the Schedule Run Time has already
  passed, then "Invalid Run at Time entered." is shown and the time field is
  locked.
- Given I book a run, then the payment period no longer has to end before
  today, but it must end strictly before the booked date: otherwise "Date to
  must be <  schedule date." is shown and the to-date field is locked (this is
  the 29 Oct 2024 enhancement that allows a future period to be booked).
- Given I book a run and Accept, then the job is submitted with the booked
  start date and start time; the booked time is not passed to the report
  program itself.

**Business Rules Covered:** BR-009 to BR-016 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Tchr Estimate Class Commission Payable (green-screen title).
"Schedule Run Date.:" at row 14, column 9 with the field at row 14, column 30
(8-digit numeric, dd/mm/yyyy display) and "(DD/MM/YYYY)" at column 42;
"Schedule Run Time.:" at row 16, column 9 with the field at row 16, column 30
(6-digit numeric, hh:mm:ss display) and "(HH:MM:SS)" at column 42. Both fields
start blank and are shown in reverse video and underlined; each has its own
lock indicator when a schedule error is reported.

---

## Epic 4: Requesting the Report

---

### US-004 | Accept the Request or Return Without Reporting

**As a** music school administration user,
**I want to** accept a fully valid request, or return to the menu without
reporting,
**so that** I stay in control of whether and when a teacher-pay report job is
created.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation has passed and I press Cmd 07 (Accept), then the
  screen closes, the accept outcome and the two payment dates are returned to
  the controller, and the report job request is created.
- Given I press Cmd 07 while any check is failing, then the relevant message
  is shown with the affected field(s) locked and the screen is re-displayed;
  Accept is honoured only after a pass in which every check succeeds.
- Given I press Cmd 01 (Return) at any point, then the module ends, no job is
  submitted, and nothing is left behind: the module creates no working file and
  sets no file overrides.
- Given I press any other function key, then nothing is defined for it -- Cmd
  03 and Cmd 12 are not enabled on the screen and the program acts only on Cmd
  01 and Cmd 07; the effect of another key is Unable to determine from source
  code.

**Business Rules Covered:** BR-002, BR-017, BR-018 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Tchr Estimate Class Commission Payable (green-screen title).
Command help at row 23: 'Cmd 01 = Return' at column 2 and 'Cmd 07 = Accept' at
column 30 (green). The error line (60 characters, red, high intensity) is at
row 21; fields in error are shown in reverse video and locked until corrected.

---

### US-005 | Have the Report Job Submitted and Announced Automatically

**As a** music school administration user,
**I want to** the accepted request turned into a batch report job
automatically, with a confirmation I can see,
**so that** I have no further steps to take and I know the job is queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program
STC789JQ is not staged, so the report content, layout and school scope cannot
be documented)

#### Acceptance Criteria

- Given the module accepted my request, then the controller looks up system
  option 8228 through the shared option-lookup program to obtain the print job
  queue name, and submits the batch report program STC789JQ to that queue with
  the payment date from and to (year-month-day character values) as its only
  parameters.
- Given I booked a run (the returned schedule date is not zero), then the job
  is submitted with the booked start date and start time; given I did not book
  (schedule date returned as zero), then the job goes to the queue for
  immediate processing. The controller decides on the date alone and does not
  test the time.
- Given my request reaches the job, then that request carries only the two
  dates -- no user number, no school list and no other identity -- because the
  internal user number read at start-up is not passed on.
- Given the job is submitted, then the queued-job confirmation is displayed to
  me (shared job-queue message program, message source 'STC789JQ') before I
  return to the menu.
- Given the job runs, then it produces the estimated class commission payable
  report for the requested payment period; the report's content, layout, files
  read and school scope are Unable to determine from source code (STC789JQ not
  staged).
- Given the report covers teacher pay data, then whether it is restricted to
  the schools I am authorized for is Unable to determine from source code: no
  access check exists in the staged entry path and the batch program is not
  staged.

**Business Rules Covered:** BR-018, BR-019, BR-020, BR-021 (Business Rules
Wiki, section 4)

#### User Interface

None -- submission happens after the screen closes; the user returns to the
menu after acknowledging the job-queued confirmation.

---

## Traceability

| Story | Business Rules | Main source evidence |
|---|---|---|
| US-001 | BR-001, BR-002 | STC788CL.CLP lines 9-30; STC788.RPG lines 10-40, 293-332; STC788FM.DSPF record SCRN1 |
| US-002 | BR-003, BR-004, BR-005, BR-006, BR-007, BR-008 | STC788.RPG lines 54-149, 313-319 |
| US-003 | BR-009, BR-010, BR-011, BR-012, BR-013, BR-014, BR-015, BR-016 | STC788.RPG lines 151-280 |
| US-004 | BR-002, BR-017, BR-018 | STC788.RPG lines 41-53, 282-289; STC788CL.CLP lines 32-34 |
| US-005 | BR-018, BR-019, BR-020, BR-021 | STC788CL.CLP lines 40-65 |

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No access check in the module | STC788CL calls neither the school-user check nor the group/user check; anyone able to run the program can request a teacher-pay report. | US-001, US-005 |
| Report program not staged | STC789JQ is not in staging: report content, layout, files, and school scoping cannot be documented. | US-005 |
| Request carries no user or school scope | The accepted request passes only the two payment dates, so any per-school restriction must live inside the (unstaged) batch job. | US-005 |
| One-month periods only | Payment from and to must share a calendar month, so multi-month reviews need one run per month. | US-002 |
| Misleading message wording | The to-date and format errors reuse the from-date wording and refer to a YYYYMM format that the screen does not ask for. | US-002 |
| Sticky booking edge case | Clearing the schedule fields after a booking may still leave a non-zero schedule date in the returned request; the controller schedules on the date alone. As-coded behaviour. | US-003, US-005 |
| Screen time never shown; only two keys | The header time value is never filled, and Cmd 03 / Cmd 12 are not enabled, so Cmd 01 is the only way out without reporting. | US-001, US-004 |
| Date services are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their behaviour is inferred, not verifiable. | US-001, US-003 |
| Option 8228 undocumented | The print job queue comes from system option 8228; the option's description is not part of this module's staged source. | US-005 |

---

## Considerations for Modernisation

1. **Recover or rebuild STC789JQ** so the end-to-end report behaviour,
   including school scoping of teacher commission data, is known.
2. **Introduce a real access check and a data scope** for this module: verify
   the requester (user group, access level) and pass an explicit school scope
   to the report job.
3. **Support multi-month periods** or make the single-month rule explicit on
   the screen.
4. **Correct the message wording** for the payment date to field and the
   date-format messages.
5. **Make unbooking explicit**: reset the returned schedule date when the
   schedule fields are cleared, and require both a date and a time before
   scheduling the job.
6. **Clean up dead code and unused screen artefacts**: the unreachable
   system-date branch in the booked-run block, the unused internal user number
   and year-month work value, the unused date work area, the unused lock group,
   the unfilled time display, the unused print keyword, and the unreachable
   override cleanup.
7. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505,
   DAT506, DAT507, SGM525, IDATE) and the option-8228 job-queue lookup with
   platform-native equivalents and configuration.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC788CL_Tchr_Estimate_Class_Commission_Rpt\STC788FM.DSPF*

---

## 9A. Embedded ERD (Business View)

# Tchr Estimate Class Commission Rpt

## Entity Relationship Diagram (Business View)

> **Module:** Tchr Estimate Class Commission Rpt (STC788CL / STC788)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MENUPRF, MENUCTL, OPTIONS (read via MENU16), OPTIONX (read by the year-range validator DAT506); STC788FM is a display file, not an entity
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
| USER | MENUPRF | User profile (MENPRF, char 10) | The signed-in user's profile row, chained at start-up; the internal user number is read and never used, and the profile row's job queue / output queue values are not used by this controller |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Control record read once at start-up; the two same-named control lines fill the screen control lines |
| SYSTEM_OPTION | OPTIONS (via MENU16) | Question number (CTLQS#) | Option 8228 supplies the print job queue the report job is submitted to |
| VALID_YEAR_RANGE | OPTIONX (read by DAT506, which this module calls) | Two control rows (from-year, to-year) | Bounds the years accepted for the payment dates and the schedule date |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to the batch job) | n/a | The accepted request: payment date from, payment date to, plus job schedule attributes and the target job queue |
| TEACHER_CLASS_COMMISSION | Unable to determine from source code | Unable to determine from source code | The teacher / class / commission records the batch job STC789JQ lists for the requested payment date range |

Note: this module writes no data file. The only "record" it creates is the
parameter set (REPORT_JOB_REQUEST) handed to the batch job, together with the
job's schedule attributes and target queue.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| MENU_CONTROL : "control record read once when the screen starts"
    USER ||--o{ REPORT_JOB_REQUEST : "submits one request per accepted run"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    VALID_YEAR_RANGE ||--o{ REPORT_JOB_REQUEST : "bounds the payment and schedule years accepted"
    REPORT_JOB_REQUEST ||--o{ TEACHER_CLASS_COMMISSION : "payment date range scopes the commission records read"

    USER {
        string USER_PROFILE PK "user profile id"
        string DEFAULT_MENU
        string DEFAULT_JOB_DESCRIPTION
        string OVERRIDE_OUTPUT_QUEUE
        string USER_OVERRIDE_JOB_QUEUE
        numeric DEFAULT_GL_COMPANY
        numeric INTERNAL_USER_NO
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "centred system name"
        string CONTROL_LINE_2 "screen name line"
        string SHORT_NAME
    }

    SYSTEM_OPTION {
        numeric QUESTION_NO PK
        string DESCRIPTION
        numeric NUMERIC_VALUE
        string ALPHA_VALUE "job queue name for option 8228"
    }

    VALID_YEAR_RANGE {
        numeric FROM_YEAR
        numeric TO_YEAR
    }

    REPORT_JOB_REQUEST {
        string PAYMENT_DATE_FROM "YYYYMMDD"
        string PAYMENT_DATE_TO "YYYYMMDD"
        string SCHEDULE_DATE "job start date, only when booked"
        string SCHEDULE_TIME "job start time, only when booked"
        string JOB_QUEUE
    }

    TEACHER_CLASS_COMMISSION {
        string RECORD_LAYOUT "placeholder - file not staged"
    }
```

The single attribute of TEACHER_CLASS_COMMISSION is a placeholder: the physical
file and its layout are not staged, so no field names are claimed (see section
6). VALID_YEAR_RANGE is drawn from the behaviour of the year-range validator
this module calls; the physical definition of OPTIONX is not staged.

## 3. Entity Definitions

### 3.1 USER (MENUPRF)

User profile table. The screen program reads the signed-in AS/400 user ID from
the job's system data area fields and chains this keyed file with it at
start-up; a hit copies the internal user number, a miss sets it to zero. The
value is not used again, and the row's own job-queue and output-queue settings
are not consulted by this controller (which takes the queue from system option
8228 instead). Available (CTLSRC); file definition staged (MENUPRF.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| USER_PROFILE (MENPRF) | char 10 (key) | The user profile id being looked up |
| DEFAULT_MENU (MENDEF) | char 6 | The user's default menu (not used by this module) |
| DEFAULT_JOB_DESCRIPTION (MENJBD) | char 10 | The user's default job description (not used here) |
| OVERRIDE_OUTPUT_QUEUE (MENPRQ) | char 10 | The user's override output queue (not used here) |
| USER_OVERRIDE_JOB_QUEUE (MENUJQ) | char 10 | The user's override job queue (not used here; option 8228 wins) |
| DEFAULT_GL_COMPANY (MENCMP) | packed 3 0 | The user's default G/L company (not used here) |
| INTERNAL_USER_NO (MENUSR) | packed 5 0 | The internal user number; read into the program and never referenced again |

### 3.2 MENU_CONTROL (MENUCTL)

Menu control file. Opened, chained once (conditionally, with an untested
failure indicator) and closed at program start-up; the record's two same-named
control lines (CTLCTR, CTLSCR) merge with the display-file fields of the same
names and fill the two screen control lines. No other field is referenced by
this module, and the chain key is not visible in the staged definition.
Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| CONTROL_LINE_1 (CTLCTR) | char 40 | First screen control line (row 1, reverse video) |
| CONTROL_LINE_2 (CTLSCR) | char 78 | Second screen control line (row 22) |
| SYSTEM_NAME (CTLNAM) | char 40 | Present in the staged definition; not referenced by this module |
| SHORT_NAME (CTLSHT) | char 10 | Present in the staged definition; not referenced by this module |
| FASTPATH_USER_1..5 (CTLUS1-5) | char 10 each | Present in the staged definition; not referenced by this module |

### 3.3 SYSTEM_OPTION (OPTIONS, read via MENU16)

System options table, read by the shared option-lookup program MENU16 that the
controller calls with question number 8228. MENU16 chains OPTIONS on the
question number and returns description, status, numeric value, edit code and
alpha value; the controller uses the alpha value as the job queue name. File
definition staged (OPTIONS.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| QUESTION_NO (CTLQS#) | packed 4 0 (key) | Question number; 8228 = the job queue used for this report job (per the controller comment "RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ") |
| DESCRIPTION (CTLQDS) | char 60 | Option description (returned, not used) |
| STATUS (CTLQST) | char 1 | Option status (returned, not used) |
| NUMERIC_VALUE (CTLQNV) | packed 10 3 | Numeric option value (returned, not used) |
| EDIT_CODE (CTLQED) | char 1 | Edit code (returned, not used) |
| ALPHA_VALUE (CTLQAL) | char 10 | The option's alpha value: the print job queue name the report job is submitted to |

The business meaning and maintenance of option 8228 sit outside this module's
source.

### 3.4 VALID_YEAR_RANGE (OPTIONX, read by the called validator DAT506)

The control table from which the shared year-range validator reads the earliest
and latest year the system accepts. Every date entered on this screen (payment
date from, payment date to, schedule run date) is checked against it, and the
validator's own message (naming the accepted range) is displayed on failure.
The physical definition of OPTIONX is not staged: file details are Unable to
determine from source code; the closely related OPTIONS.pf is staged.

| Field | Type | Business meaning |
|---|---|---|
| FROM_YEAR | numeric 4 | Earliest accepted year (read by the validator) |
| TO_YEAR | numeric 4 | Latest accepted year (read by the validator) |

### 3.5 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted request handed from the controller to the batch job STC789JQ. No
record is written to any file: the values travel as job parameters plus the job
attributes (queue, start date, start time).

| Field | Type | Business meaning |
|---|---|---|
| PAYMENT_DATE_FROM | char 8 | Payment date from, converted to YYYYMMDD by the screen program and passed to the job as an 8-character value |
| PAYMENT_DATE_TO | char 8 | Payment date to, YYYYMMDD, in the same calendar month as the from-date |
| SCHEDULE_DATE | char 6 | Job start date (YYYYMM), only used when a schedule date was entered |
| SCHEDULE_TIME | char 6 | Job start time (HHMMSS), only used when a schedule date was entered |
| JOB_QUEUE | char 10 | Target print job queue (the alpha value of system option 8228) |

Deliberately absent from the request: the requester's internal user number, any
school list, and the booked time as data (it is a job attribute only).

### 3.6 TEACHER_CLASS_COMMISSION (physical file Unable to determine from source code)

The teacher / class / commission records that the batch job STC789JQ reads and
lists as the estimated class commission payable for the requested payment date
range. The file is referenced only by a program whose source is not staged, so
its name, key, layout and the commission calculation behind the report are
Unable to determine from source code. The single diagram attribute
RECORD_LAYOUT is a placeholder, not a field claim.

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- MENU_CONTROL | One-to-one (at start-up) | When the screen program starts it reads the menu control record once; its two same-named control lines populate the screen control lines. There is no data relationship between the two files |
| USER -- REPORT_JOB_REQUEST | One-to-many | Each accepted run by a user creates one report job request; the request itself does not identify the user, because the internal user number is not passed to the job |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | Option 8228 (one configured row) names the job queue onto which every request is submitted |
| VALID_YEAR_RANGE -- REPORT_JOB_REQUEST | One-to-many | The maintained from-year and to-year bound the years a request may carry (payment dates and schedule date) |
| REPORT_JOB_REQUEST -- TEACHER_CLASS_COMMISSION | One-to-many | The payment date range (from and to, one calendar month) scopes the commission records the batch job reads and prints |

## 5. Key Design Notes

1. **Pure request-and-submit module.** Nothing is written: no master update, no
   working file, no scratch member, no file overrides actually in force (the
   controller's override cleanup statement can never be reached). The only
   output of the interactive part is the job request.
2. **The batch job owns the data access.** Every read of teacher, class and
   commission data happens inside STC789JQ, which is not staged; the
   TEACHER_CLASS_COMMISSION entity is therefore a logical placeholder.
3. **A period, not a month code.** Unlike sibling listing modules that take a
   single year/month code, this module takes an explicit from/to payment date
   pair that must stay inside one calendar month; both dates are converted to
   YYYYMMDD before being passed to the job, so the job receives a date range.
4. **The job request is anonymous.** The internal user number is read from the
   user profile table at start-up and discarded, and no school scope travels
   with the request. Any restriction of the report to the requester's schools
   would have to be inside the unstaged batch job.
5. **Job queue target is external configuration.** The queue comes from system
   option 8228 (via MENU16). The user's own override job queue in the profile
   row is not used by this controller.
6. **No key or referential integrity is enforced anywhere.** The user profile
   chain, the control-record chain, the option lookup and the year-range lookup
   are all unenforced reads; all validation in the module is user-input
   validation on the screen.

## 6. Known Gaps and Migration Notes

- **STC789JQ is not staged.** The physical file(s) behind the report, their
  layouts, the commission calculation and the school scope of the listing
  cannot be documented; TEACHER_CLASS_COMMISSION is therefore a placeholder
  (Unable to determine from source code).
- **OPTIONX (year-range control table) is not staged** -- file details are
  Unable to determine from source code; only the behaviour visible through the
  staged validator DAT506 is documented.
- **DATGET and DATCHG are staged as 3-line placeholders** (treated as Not found
  for this build); the system-date fetch/conversion behaviour they provide is
  inferred from standard usage, not verifiable from staged source.
- **Staged file definitions:** MENUPRF.pf, MENUCTL.pf and OPTIONS.pf are staged
  in _SUBPROGRAMS; STC788FM.DSPF is staged with this module. No other file
  definitions are involved in the staged source.
- **Menu control key:** MENUCTL is read as an externally described file and
  chained once; the staged definition shows no key field, so the key used for
  the chain is Unable to determine from source code.
- **Migration notes:** on a modern platform this module becomes a thin request
  form plus a scheduled batch submission. The user profile read, the option
  lookup and the year-range lookup map to configuration and reference data; the
  shared date utilities (DATGET, DATCHG, DATE10, DAT505, DAT506, DAT507,
  SGM525, IDATE) map directly to native date/time handling.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\STC788CL_Tchr_Estimate_Class_Commission_Rpt plus shared members in _SUBPROGRAMS); Business View v2 standard |

---

## 10. Validation Rules

All checks run inside the screen loop, in source order, on every pass after
`EXFMT SCRN1` (they are not deferred to Cmd 07 -- Cmd 07 is simply ignored while
any check is failing, because a failing check returns to `START` first).

| # | Field | Test (source) | Failure | Indicator |
|---|---|---|---|---|
| V1 | Payment Date From | WFRDT not zero (56-57) | ERR,05 "Date from must not be blank !" | 25 |
| V2 | Payment Date From | DAT507 DMY->YMD then SGM525 calendar validity of the day/month/year value (62-75) | ERR,06 "Date from must be in YYYYMM format." | 25 |
| V3 | Payment Date From | DAT506 year range against the maintained from-year and to-year (82-86) | the 34-character message built by DAT506, verbatim in ERROR | 25 |
| V4 | Payment Date To | WTODT not zero (92-93) | ERR,07 "Date from must not be blank !" (from-date wording) | 26 |
| V5 | Payment Date To | SGM525 calendar validity (98-111) | ERR,08 "Date from must be in YYYYMM format." (from-date wording) | 26 |
| V6 | Payment Date To | DAT506 year range (117-122) | DAT506 message text in ERROR | 26 |
| V7 | period direction | ZTODT < ZFRDT, both as YYYYMMDD (138) | ERR,09 "Date from must be <= date to." | 25 + 26 |
| V8 | one calendar month | ZFRYM <> ZTOYM, both = YYYYMMDD/100 (145) | ERR,11 "From Date Yr/Mth <> To Date Yr/Mth." | 25 + 26 |
| V9 | immediate run only | ZTODT >= SYSDAT and WWRUND = 0 and WRUNTM = 0 (129-131) | ERR,10 "Date to must be <  system date." | 26 |
| V10 | Schedule Run Date | schedule time entered with the date blank (160) | ERR,1 "Invalid Run at Date entered." | 41 |
| V11 | Schedule Run Date | DAT505 split (8-digit DMY -> century + short date) then IDATE 'SYS' calendar validity (168-177) | ERR,1 "Invalid Run at Date entered." | 41 |
| V12 | Schedule Run Date | DAT506 year range on WWRUND (186-190) | DAT506 message text in ERROR | 41 |
| V13 | Schedule Run Date | SCHCEN < XCENT, or SCHCEN = XCENT and SCHDAT < XDATE (207-214) | ERR,2 "Run at Date cannot be before Current Date." (today allowed) | 41 |
| V14 | Schedule Run Time | WRUNTM = 0 while a date is present (222) | ERR,3 "Run at Time can only be 0 if the Run at Date is blank." | 42 |
| V15 | Schedule Run Time | not (WRUNTM < 0 or > 235959); minutes (WRUNTM/100 truncated to 2 digits) <= 59; seconds (low 2 digits of WRUNTM) <= 59 (228-248) | ERR,4 "Invalid Run at Time entered." | 42 |
| V16 | Schedule Run Time | same-day booking: WRUNTM >= QTIME (system time), a strictly earlier time fails (250-253) | ERR,4 "Invalid Run at Time entered." | 42 |
| V17 | booked run only | ZTODT >= ZCHDAT, where ZCHDAT = DAT507(WWRUND, DMY->YMD) (268-275) | ERR,12 "Date to must be <  schedule date." | 26 |

Notes:

- V10 to V17 are skipped entirely when both schedule fields are zero (153-156
  `GOTO SKIP`); V9 applies only on that immediate-run path.
- V15 is functionally correct as coded: dividing `HHMMSS` by 100 into a 2-digit
  packed field keeps the low-order two digits (the minutes) and `Z-ADD` of the
  same value into a 2-digit field keeps the seconds -- the same pattern that is
  correct in the sibling module SPM122.
- V3/V6/V12 do not use the in-program ERR table: DAT506 returns its own text
  ("Year MUST be within      and     .") which is copied into the 60-character
  ERROR line unchanged.

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Report request | ZFRDT + ZTODT (+ WRUNDT/WRUNTM as booking attributes) | lives only in program storage and job parameters |
| Payment period | WFRDT / WTODT -> ZFRDT / ZTODT (YYYYMMDD) | must be one calendar month |
| Booking | WWRUND / WRUNTM -> &XSCHDT / &XSCHTM | becomes SCDDATE / SCDTIME, never a job parameter |
| Print destination | OPTIONS option 8228 -> &RUNQ | configuration, not data owned by this module |
| Teacher class commission estimate | not represented in staged source | produced inside STC789JQ -- Unable to determine from source code |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| STC788FM | DSPF | CF E WORKSTN, EXFMT SCRN1 | the request screen; single record format; no print record |
| MENUCTL | PF | IF E, UC mark; OPEN / CHAIN record 1 (ind 99 untested) / CLOSE at start-up | caption lines CTLCTR (row 1) and CTLSCR (row 22) |
| MENUPRF | PF | IF E K; CHAIN by SDS USERID (ind 97) | user profile row; MENUSR copied to INUSR# and never used |
| OPTIONS | PF | read by MENU16, which the controller CALLs | option 8228: alpha value = print job queue |
| OPTIONX | PF | read by DAT506 (chained at records 9911 and 9912, field CTLQNV) | maintained from-year / to-year bounds |
| report source files | - | - | read by STC789JQ only: Unable to determine from source code |

No file is opened for update by this module; there is no output file in the RPG
at all (no O-spec, no printer file).

### 12.2 Key relationships

See section 9A (embedded ERD). In short: `MENUPRF` is keyed on the user profile
(MENPRF) and is chained with the job's user id; `MENUCTL` is chained as record 1
(the staged definition has no key field, so the access path used is Unable to
determine from source code); `OPTIONS` is keyed on the question number (8228);
`OPTIONX` supplies the two year-bound rows read by DAT506.

### 12.3 MENUPRF record layout (staged DDS: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf)

| Field | Len | Type | Use in this module |
|---|---|---|---|
| MENPRF (key) | 10 | char | chain key -- the signed-in user profile |
| MENDEF | 6 | char | not used (default menu) |
| MENJBD | 10 | char | not used (default job description) |
| MENPRQ | 10 | char | not used (override output queue) |
| MENUJQ | 10 | char | not used (user override job queue -- the controller takes the queue from OPTIONS 8228 instead) |
| MENCMP | 3S 0 | num | not used (default G/L company) |
| MENUSR | 5 0 | packed | copied to INUSR# (lines 36-37) and never read again |

### 12.4 Other key layouts (staged DDS)

- MENUCTL (MENUCTL.pf): CTLNAM(40), CTLCTR(40, "SYSTEM NAME CENTERED"),
  CTLSHT(10), CTLSCR(78, "SCREEN NAME"), CTLUS1..CTLUS5(10 each, fastpaths).
  This module reads CTLCTR and CTLSCR only, and reads the file once, before the
  first screen display; because the file is closed again immediately, a caption
  change is not picked up mid-session.
- OPTIONS (OPTIONS.pf): CTLQS#(4S 0, "Question No."), CTLQDS(60), CTLQST(1),
  CTLQNV(10S 3), CTLQED(1), CTLQAL(10) plus date-added fields. MENU16 returns
  all six main fields; only CTLQAL is used by this controller.
- OPTIONX: definition **not staged** (Not found). Its shape is only visible
  through DAT506, which chains records 9911 and 9912 and reads CTLQNV as the
  from-year and to-year -- i.e. it behaves like an OPTIONS-style control table.
  Full layout: Unable to determine from source code.

## 13. Data Flow

1. Job SDS positions 254-263 -> USERID -> CHAIN MENUPRF -> INUSR# (dead value).
2. MENUCTL record 1 -> CTLCTR / CTLSCR -> screen caption lines (rows 1 and 22).
3. DATGET -> DATCHG -> DATE10 -> DAT507 at start-up -> XDATE / XCENT (system
   date for the booking checks), SCDATE (header date), SYSDAT (YYYYMMDD for the
   period check).
4. Screen: WFRDT -> DAT507 -> ZFRDT (YYYYMMDD) -> ZFRYM; WTODT -> DAT507 ->
   ZTODT -> ZTOYM; each raw date also through SGM525 and DAT506.
5. WWRUND -> DAT505 -> WRUNDT (+ ignored century) -> IDATE; WWRUND -> DAT506;
   WRUNDT -> DATCHG -> SCHDAT / SCHCEN for the not-in-past and same-day checks;
   WWRUND -> DAT507 -> ZCHDAT for the booked-period check.
6. Accept: ZFRDT / ZTODT (YYYYMMDD) + WRUNDT / WRUNTM + 'ACCEPT' -> controller ->
   numeric-to-character dates -> SBMJOB STC789JQ on JOBQ(OPTIONS 8228),
   optionally SCDDATE/SCDTIME -> MSGJOBQ confirmation.
7. STC789JQ reads the teacher/commission data: Unable to determine from source
   code (program not staged).

## 14. User Interface Analysis

SCRN1 is a single 24 x 80 *DS3 form (KEEP, BLINK, MSGLOC(24), file-level PRINT
keyword, CHGINPDFT(CS)). There is no subfile and no error message file.

| Row | Column | Content | Attributes |
|---|---|---|---|
| 1 | 3 | 'STC788' | white, blink |
| 1 | 20 | CTLCTR (40A, MENUCTL caption) | white, reverse video |
| 1 | 65 / 71 | 'Date:' + SCDATE 8Y 0, EDTWRD dd/mm/yyyy | label white; value yellow, high intensity, underline |
| 2 | 20 | ' Tchr Estimate Class Commission Payable ' | white, reverse video (the green-screen title) |
| 2 | 65 / 71 | 'Time:' + TIME field | label white; field yellow/high/underline -- the program never writes it, so it stays blank |
| 8 | 9 | 'Payment Date From.:' | white |
| 8 | 30 | WFRDT 8Y 0 input, EDTWRD dd/mm/yyyy | turquoise, underline; reverse video + position-cancel under indicator 25 |
| 8 | 41 / 44 | 'To' + WTODT 8Y 0 input, EDTWRD dd/mm/yyyy | turquoise, underline; reverse video + position-cancel under indicator 26 |
| 14 | 9 / 30 / 42 | 'Schedule Run Date.:' + WWRUND 8Y 0 input (dd/mm/yyyy) + '(DD/MM/YYYY)' | field attributes reverse video, underline, position-cancel under indicator 41 |
| 16 | 9 / 30 / 42 | 'Schedule Run Time.:' + WRUNTM 6Y 0 input (hh:mm:ss) + '(HH:MM:SS)' | same pattern under indicator 42 |
| 21 | 10 | ERROR (60A, the in-program ERR E-list text) | red, high intensity, blinking (BLINK at record level) |
| 22 | 2 | CTLSCR (78A, MENUCTL caption) | white |
| 23 | 2 / 30 | 'Cmd 01 = Return' / 'Cmd 07 = Accept' | green |

Behavioural notes:

- Only CF01 and CF07 are enabled; there is no CF03 or CF12, so Cmd 01 is the
  only key that leaves the module without reporting. The effect of any other
  function key: Unable to determine from source code (the record does not define
  it and the program tests nothing else).
- Error prompting is by indicator: the offending field gets reverse video and
  position-cancels back to itself, and stays that way until the next pass clears
  indicators 25/26/41/42 (MOVEA at lines 45-46).
- The pair "Payment Date From.: ... To ..." carries no format hint on screen,
  unlike the schedule fields, even though the values must be entered as
  day/month/year -- while messages ERR,06 / ERR,08 talk about "YYYYMM format".
- Record TEXT still reads 'Event performance reporting selection screen' (line
  13), a copy-paste residue; the A*%%TS header stamps show the member last saved
  09 Mar 2016 by TAYLH, with 1991/1994 tool stamps above it.

## 15. Reports

This module's interactive part produces **no report**: STC788.RPG has no output
specifications and no printer file, and STC788FM.DSPF has no print record (only
an unused file-level `PRINT` keyword). The teacher estimated class commission
payable listing is produced by the batch job `STC789JQ`, whose source is not
staged. Its print file name, page layout, column set, ordering, subtotals and
any school/company headers are therefore **Unable to determine from source
code.** No PRTF is staged for this module.

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| STC789JQ | SBMJOB from STC788CL (JOBQ = OPTIONS 8228; optional SCDDATE/SCDTIME) | in: payment date from (char 8, YYYYMMDD), payment date to (char 8, YYYYMMDD); out: spooled report -- content Unable to determine from source code |
| MENU16 | CALL (CLP) | in: option number 8228; out: description, status, numeric value, edit code, alpha value (alpha value used as the job queue) |
| MSGJOBQ | CALL (CLP) | in: 'STC789JQ' (the utility declares the job-name parameter but never references it); effect: displays the standard queued-job screen (MSGJOBFM/SCRN1, not staged) and waits for a keypress |
| SGM525 | CALL | in: 8-digit day/month/year date; out: 'Y' when the date is not a real calendar date |
| DAT505 | CALL | in: 8-digit day/month/year date; out: century (1 0, value ignored by this program) + 6-digit short date |
| DAT506 | CALL | in: 8-digit day/month/year date; out: 'Y'/'N' flag + 34-character message naming the maintained year range (reads OPTIONX records 9911/9912) |
| DAT507 | CALL (5 sites) | in: date + input format + output format; out: converted date (DMY <-> YMD here) |
| IDATE | CALL | in: 6-digit date + format 'SYS'; out: 'Y' when the date is not a real calendar date (converts via DATCHG first) |
| DATGET | CALL | out: system date in 6-digit internal form (staged copy is a 3-line placeholder -- internals Unable to determine from source code) |
| DATCHG | CALL (2 sites) | in: 6-digit date + formats; out: converted date + century (staged copy is a 3-line placeholder -- internals Unable to determine from source code) |
| DATE10 | CALL | out: system date with century, formatted for the screen header |
| MENUPRF / MENUCTL / OPTIONS / OPTIONX | file reads (OPTIONS and OPTIONX only via the called utilities) | see section 12 |

## 17. Error Handling

- Every validation failure writes a message into the 60-character ERROR line
  (row 21, red, high intensity, blinking), sets the field's error indicator and
  `GOTO START` to re-display the screen with the cursor on the failed field.
- All on-screen texts live in the in-program `ERR` E-list (12 items, section 10
  of the embedded wiki lists each one and when it fires). No message file (SNDPGMMSG
  / *MSGF) is used for validation.
- DAT506 supplies its own text; the program copies it straight into ERROR
  (lines 85, 121, 191), so the year-range wording is not part of this module.
- Cmd 01 is the only handled escape; there is no indicator-based *IN3/*IN12
  handling and no *PSSR cleanup.
- The controller has no monitor message: if `MENU16` returns no value (option
  8228 missing) or `SBMJOB` fails, the escape escapes to the interactive job --
  no message is produced by STC788CL itself and nothing needs to be rolled back,
  because no object was created.
- The RPG has no *PSSR, no error data structure and no exception handling: a
  failing `OPEN`/`CHAIN` of MENUCTL or MENUPRF is simply ignored (indicator 99 /
  97 not tested for 99; a MENUPRF miss leaves INUSR# at zero, which is unused).

## 18. Security

- **Entry**: no program-level authorization check exists. `STC788CL` calls
  neither `SGM580` (school user / access level) nor `GETUSR` (user group +
  minimum level), and no `PRGNM` program-name check is passed anywhere -- the
  module is gated only by the menu presentation and by IBM i object authority on
  STC788CL, STC788, STC788FM and the read-only files. This is a documented
  deviation from the family standard used by most sibling listing controllers.
- **Identity**: USERID comes from the job's system data structure (254-263) and
  is used only to look up MENUPRF; the internal user number (MENUSR -> INUSR#)
  is never used, and a missing profile row is not reported.
- **Data scope**: the submitted request carries only two dates. No user number,
  school list or company is passed, so any restriction of the commission report
  to the requester's schools would have to be inside `STC789JQ` (unstaged) --
  Unable to determine from source code.
- **Sensitivity**: the report concerns teacher pay (class commission). Combined
  with the absence of an entry check this is the module's principal control gap
  (also listed in the embedded wiki, Known Gaps).

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S No 665] --> CLP[STC788CL controller]
  CLP --> PGM[STC788 screen program]
  PGM --> D507[DAT507 date conversion]
  PGM --> S525[SGM525 calendar validity]
  PGM --> D506[DAT506 year range]
  PGM --> D505[DAT505 century split]
  PGM --> IDT[IDATE short date validity]
  PGM --> DG[DATGET system date]
  PGM --> DC[DATCHG date conversion]
  PGM --> D10[DATE10 date with century]
  CLP --> M16[MENU16 reads OPTIONS option 8228]
  CLP --> SB[SBMJOB submits STC789JQ]
  SB -.-> JQ[batch report job STC789JQ NOT STAGED]
  CLP --> MSG[MSGJOBQ queued-job confirmation]
  MSG -.-> M13[MENU13 and MSGJOBFM not staged]
```

Figure 3 -- call hierarchy (render separately as diagrams/fig3_call_hierarchy.jpg).
The date utilities call one another internally (IDATE calls DATCHG, MSGJOBQ calls
DATE10 and MENU13); those transitive internals are shown only where the staged
source proves them.

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S665c [S665 components]
    CLP[STC788CL]
    PGM[STC788]
    DSP[STC788FM]
  end
  PGM --> DSP
  PGM --> MCT[MENUCTL captions]
  PGM --> MPR[MENUPRF user profile]
  CLP --> OPT[OPTIONS option 8228 via MENU16]
  PGM --> OPTX[OPTIONX year bounds via DAT506]
  CLP --> JOB[STC789JQ batch report job]
  JOB -.-> DATA[teacher commission data files not staged]
```

Figure 2 -- component dependency (render separately as
diagrams/fig2_component_graph.jpg). Every arrow into a data file is a read; the
only write this module performs is creating the batch job itself.

## 21. Logical Architecture

A two-tier "request and submit" OPM pattern, deliberately thinner than the
work-file variant used by the S661/SPM122 family:

1. **CLP controller (STC788CL)** -- owns the submission: invokes the UI, reads
   the return code, resolves the queue from configuration, submits the job
   immediately or scheduled, and hands control to the standard confirmation
   utility.
2. **RPG validation layer (STC788)** -- a form plus a rule set. It knows nothing
   about commission data: its only job is to certify the payment period and the
   booking and to hand two `YYYYMMDD` values over.
3. **Batch consumer (STC789JQ, unstaged)** -- the actual report engine.

Coupling between layers 2/3 is by convention only: two positional parameters,
no contract, no validation inside the job (unverifiable), and no identity or
school scope in the payload. Shared services (the DAT/IDATE/SGM525 date suite,
MENU16/MSGJOBQ) are family-wide, which is why the module is only 346 + 68 lines.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 (repeated in the embedded wiki, section 5) | mermaid only (not rendered in this markdown-only build) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded ERD) | mermaid only |

## 23. Technical Observations

### 23.1 No authorization call at all (family deviation)
`STC788CL`'s first executable statement is the call to `STC788` (line 28). There
is no `SGM580`, no `GETUSR`, no `RTVUSRPRF` and no `PRGNM` parameter anywhere in
the 68 lines, so unlike the documented family pattern (and unlike the S665
neighbours that use `GETUSR` with `USRGRP(EDU)`) anyone who can execute the
program can request a teacher-pay report. Because no program name is passed to
an authority routine, the "wrong PRGNM passed to SGM580" quirk found in some
sibling CLPs cannot occur here -- there is nothing to mis-specify.

### 23.2 Unreachable branch inside the 2024 change, plus dead code
At line 260 the test `WWRUND IFEQ 0` can never be true: line 153-156 already
exited to `SKIP` when both schedule fields are zero, and line 160-163 already
returned an error when the schedule date is zero with a time present. So the
re-application of "Date to must be < system date" at lines 262-266 (message 10,
indicator 26) is unreachable; the reachable rule in that block is the new
"to-date < schedule date" (message 12). Other dead artefacts:

- `WRUNCN` (166, 169): the century returned by DAT505 is written and never read.
- `WSYSYM` (319): the system YYYYMM is computed and never used (this screen
  takes a date range, not a month code).
- `WFRYM` (330), `WTOYM` (323): only ever zeroed in INIT; the real year-month
  values are `ZFRYM`/`ZTOYM`.
- `TEMDAT`/`TEMMM`/`TEMDD` (20-22, zeroed at 324-326): unused overlay work area.
  Line 327 (`Z-ADD TEMDAT ZFRDT`) is immediately overwritten by line 328
  (`Z-ADD 0 ZFRDT`).
- `INUSR#` (36-37): set from MENUSR, never read -- so the request is anonymous.
- `SETOF 21 23` (44): indicators 21 and 23 are not attached to any field of this
  display file (template residue); `MOVEA '000' *IN,40` (46) also clears
  indicator 40, which nothing uses.
- Screen field `TIME` (DSPF line 28) is never read or written by the program, so
  the header clock stays blank.
- `PRINT` on the display file (line 8) with no print record format.
- `DLTOVR FILE(*ALL)` (CLP 67) is after the last `GOTO END` and unreachable --
  and no override is ever set.
- `/* GOTO INTERACT */` (CLP 36) -- a dead branch left in the source.

### 23.3 A cleared booking can stay sticky
`WRUNDT` (the run-at date returned to the controller) is re-zeroed only at line
167, inside the `WWRUND <> 0` branch. If a user books a run, then clears both
schedule fields and accepts, the `GOTO SKIP` at line 155 leaves the previous
non-zero `WRUNDT`/`WRUNTM` values in place, and the controller schedules purely
on `&XRUNDT *EQ 0` (CLP 49) without re-testing the time. The stale booking would
then be used as `SCDDATE`/`SCDTIME`. As-coded behaviour; confirming it in
practice needs a live test.

### 23.4 Message wording versus reality
`ERR,07` / `ERR,08` repeat the from-date wording ("Date from must not be blank
!", "Date from must be in YYYYMM format.") against the **to**-date, and the
"YYYYMM format" text is shown against fields that the screen edits as
day/month/year (and that SGM525 checks as day/month/year). `ERR,09`
("Date from must be <= date to.") fires when the to-date is strictly less than
the from-date, so its wording is consistent, but it names the wrong field as the
problem when the to-date is the one that is wrong. Reported as found.

### 23.5 One-digit century fields
`XCENT` (300), `SCHCEN` (196) and `OTCENT` (203, 308) are packed(1,0), and
DAT505's century parameter is also packed(1,0). The numeric form of "century"
that the (unstaged) `DATCHG` returns therefore cannot be verified from staged
source; the comparisons at lines 207-218 and 251-257 are correct only if
`DATCHG`'s century is consistently scaled. Marked: Unable to determine from
source code.

### 23.6 Job-queue lookup is unvalidated and truncated to 8 characters
`&RUNQ` is declared `CHAR(8)` (CLP line 20) while the OPTIONS alpha value is
`CHAR(10)`; `CHGVAR &RUNQ VALUE(&CTLQAL)` (line 44) therefore silently truncates
any queue name longer than 8 characters. `MENU16` is called without checking
that option 8228 exists, so a missing option leaves `&RUNQ` blank and `SBMJOB`
would fail with no message from this program (no monitor message in the CLP).

### 23.7 MSGJOBQ ignores its parameter
The staged `MSGJOBQ` declares `&JOBNAM` and never references it: it calls DATE10
and MENU13, displays MSGJOBFM/SCRN1 and waits for a keypress. Both call sites in
the controller pass the job reference with different padding (`'STC789JQ '` on
line 56, `'STC789JQ  '` on line 64) -- harmless, and cosmetic evidence that the
two paths were written separately. `MSGJOBFM` and `MENU13` are not staged, so the
exact confirmation text: Unable to determine from source code.

### 23.8 Shared-utility behaviour that affects this screen
- `DAT506` also rejects a zero date and builds its message from OPTIONX records
  9911 (from-year) and 9912 (to-year); if either chain fails, the year values it
  compares against are not initialised by the staged code.
- `IDATE` (JDA-era utility) contains a commented-out term
  (`C*** YEAR ANDNE 0`, column 7 '*') in its leap-year test, so every year
  divisible by 4 is treated as a leap year -- 2100 would be accepted as having
  29 February. It also converts the passed date via `DATCHG` before testing.
- `DAT507` is called five times in this module with `DMY` in and `YMD` out, so
  every internal comparison is done in `YYYYMMDD`.

### 23.9 Copy-paste and header residue
The screen's record text is 'Event performance reporting selection screen'
(STC788FM line 13) although the visible title is ' Tchr Estimate Class Commission
Payable '; the RPG header note still says "Teacher Estimate Unpaid List By
Period", which is the only statement in the staged source that names the report's
business content. Neither proves what `STC789JQ` prints.

### 23.10 Column-7 / change-marker audit (project rule)
STC788.RPG (346 lines, 15,925 bytes): **79** lines have '*' in column 7 (comments
-- including line 128, the commented-out original `ZTODT IFGT SYSDAT`); **0**
lines have '-' in column 7 (no commented-out change bars). The 2024 change is
marked in the sequence-number area only: change code `29104` on lines 47, 128,
131, 258, 262, 266, 280 and change bars '|' on lines 129, 130, 259, 260, 263,
264, 265, 268, 271, 272. Those columns are **not** comment markers, so every such
line was treated as ACTIVE code. Separately, 71 lines carry exactly one
unconverted EBCDIC byte in the sequence-number area -- 0x88 in column 2 (lines
16, 30, 38, 40, 41, 283, 286, 287, 333), 0x9A in column 5 (57 lines) and 0x98 in
column 5 (lines 1, 13, 15, 23, 282). None of them is in column 7, so no line's
active/comment status depends on them; they are normalized to spaces in
Appendix B so this document stays ASCII-only. STC788CL.CLP (68 lines) has one
comment-only CL marker (`/* GOTO INTERACT */`, line 36) and the header banner;
STC788FM.DSPF (79 lines) uses column-7 '*' comments only (the A*%%TS / tool-stamp
lines 1-4, 9-10, 12).

### 23.11 Menu number and option 8228 semantics
"S665" is the inventory sequence number in `Menu and Programs - 16122026
SCH_Fritz.csv` (row: S No 665, Menu Text "Tchr Estimate Class Commission Rpt",
Called Program STC788CL, Staged Y); the CSV's "Menu #" column is empty for this
row and nothing in the staged source proves the menu or option number. Likewise
the business meaning of OPTIONS option 8228 beyond "the job queue used for this
report" (the controller's own comment) is outside this module's source.

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| STC788CL | CLP | Available (SCSRC, staged folder) | controller |
| STC788 | RPG | Available (SCSRC, staged folder) | request screen program |
| STC788FM | DSPF | Available (SCSRC, staged folder) | screen SCRN1 |
| STC789JQ | RPG batch (job) | **Not found** -- not staged anywhere in 01_SOURCE_FILE | the report itself: content, layout, files, scope all Unable to determine from source code |
| MENU16 | RPG | Available (CTLSRC); staged copy in 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\MENU16.rpg | OPTIONS lookup (option 8228 -> job queue) |
| MSGJOBQ | CLP | Available (CTLSRC); staged in _SUBPROGRAMS\MSGJOBQ | queued-job confirmation screen |
| MSGJOBFM | DSPF | Not found (referenced by MSGJOBQ) | confirmation screen layout |
| MENU13 | RPG | Not found (called by MSGJOBQ) | refreshes the CTLCTR/CTLSCR captions on that screen |
| MENU16's OPTIONS | PF | Available; definition staged (_SUBPROGRAMS\OPTIONS.pf) | option 8228 value |
| OPTIONX | PF | **Not found** (definition and data read by DAT506) | maintained year-range bounds |
| MENUPRF | PF | Available (CTLSRC); definition staged (_SUBPROGRAMS\MENUPRF.pf) | user profile row; MENUSR unused |
| MENUCTL | PF | Available (CTLSRC); definition staged (_SUBPROGRAMS\MENUCTL.pf) | screen caption lines |
| SGM525 | RPG | Available; staged with real content (_SUBPROGRAMS) | calendar-date validity of the 8-digit dates |
| DAT505 | RPG | Available (CTLSRC); staged with real content | 8-digit date -> century + short date |
| DAT506 | RPG | Available; staged with real content | year-range validation + message text |
| DAT507 | RPG | Available (CTLSRC); staged with real content | date format conversion (DMY -> YMD), 5 call sites |
| IDATE | RPG | Available; staged with real content | calendar validity of the short schedule date |
| DATE10 | RPG | Available (CTLSRC); staged with real content | system date with century for the header |
| DATGET | CLP | Staged 3-line placeholder -> **Not found** | system date (behaviour inferred, not verifiable) |
| DATCHG | RPG | Staged 3-line placeholder -> **Not found** | date format conversion / century split (behaviour inferred, not verifiable) |
| SGM580 / GETUSR | RPG | Not called by this module | would be the family authorization entry point |
| MBRGET / ADDMBR / ZAPMBR | CLP/RPG | Not used by this module | no work member pattern here (unlike S661) |

`DATGET` and `DATCHG` are listed as "SAVED" in `01_SOURCE_FILE\_SUBPROGRAMS\README.md`,
but the staged files contain only the 3-line "SOURCE PLACEHOLDER" text; they are
therefore treated as Not found in this build (logged in the build log). No live
IBM i search was performed in this offline pass: availability reflects the
staged folders `01_SOURCE_FILE` and `01_SOURCE_FILE\_SUBPROGRAMS` only.

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed verbatim below. Non-ASCII
(EBCDIC-derived) bytes in the sequence-number area of STC788.RPG have been
normalized to spaces and trailing blanks trimmed; no other character was
changed, and no line was removed or reordered.

### B.1 STC788CL.CLP (controller, 68 lines)

```
     /************************************************************* +
        PROGRAM NAME: STC788CL                                      +
        WRITTEN ON  : 04 Mar 2016                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for STC788                                 +
                                                                    +
      Date    Name   Description                                    +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)
             DCL        VAR(&REPFR)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&REPFRC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&REPTO)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&REPTOC) TYPE(*CHAR) LEN(8)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       PGM(STC788) PARM( +
                        &REPFR &REPTO  +
                          &XRUNDT &XRUNTM &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             GOTO       END
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&REPFRC)  VALUE(&REPFR)
             CHGVAR     VAR(&REPTOC)  VALUE(&REPTO)

             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

             SBMJOB     CMD(CALL PGM(STC789JQ) PARM( +
                          &REPFRC &REPTOC)) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'STC789JQ '

             GOTO       CMDLBL(END)


 SCREEN1:    SBMJOB     CMD(CALL PGM(STC789JQ) PARM( +
                          &REPFRC &REPTOC)) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('STC789JQ  ')
             GOTO  END

             DLTOVR     FILE(*ALL)
 END:        ENDPGM
```

### B.2 STC788.RPG (request screen program, 346 lines)

```
      *****************************************************************
     H* PROGRAM     : STC788                                          `
     H* WRITTEN ON  : 04 Mar 2016
     H* PROGRAMMER  : Janice Tay
     H* NOTES       : Teacher Estimate Unpaid List By Period
     H*                                                               *
     H*  Date   Name   Description                                    *
     H* 291024  TAYLH  Allow to input future date and <= schedule date*
      *****************************************************************
     FSTC788FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK                           UC
     FMENUPRF IF  E           K        DISK
     E*****************************************************************
     E                    ERR     1  15 60                ERROR MESSAGES
     I*****************************************************************
     I** User ID
     I           SDS
     I                                      254 263 USERID
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     C*****************************************************************
     C           *ENTRY    PLIST
     C                     PARM           ZFRDT            Report From
     C                     PARM           ZTODT            Report To
     C                     PARM           WRUNDT  60       run at date
     C                     PARM           WRUNTM           run at time
     C                     PARM           CANCOD  8        Cancel/Accep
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
      *
     C           START     TAG
     C                     EXFMTSCRN1
     C                     MOVE *BLANKS   ERROR
     C                     SETOF                     2123
     C                     MOVEA'00000000'*IN,25
     C                     MOVEA'000'     *IN,40
29104C                     Z-ADD0         ZCHDAT  80
      *
      * Cmd 01 = Return
     C           *INKA     IFEQ '1'
     C                     MOVE 'CANCEL  'CANCOD
     C                     GOTO ENDPGM
     C                     ENDIF
     C*
     C* Validate txn date from
     C                     Z-ADD0         ZFRDT   80
     C           WFRDT     IFEQ *ZERO
     C                     MOVELERR,05    ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ENDIF
     C                     CALL 'DAT507'
     C                     PARM WFRDT     INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C           ZFRDT     PARM           OTDATE  80        DMY
     C                     Z-ADD0         ZFRYM   60
     C           ZFRDT     DIV  100       ZFRYM
     C*
     C*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM WFRDT     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,06    ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ENDIF
     C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM WFRDT     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     25
     C                     GOTO START
     C                     ENDIF
     C*
     C* Validate txn date to
     C                     Z-ADD0         ZTODT   80
     C           WTODT     IFEQ *ZERO
     C                     MOVELERR,07    ERROR
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
     C                     CALL 'DAT507'
     C                     PARM WTODT     INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C           ZTODT     PARM           OTDATE  80        DMY
     C                     Z-ADD0         ZTOYM   60
     C           ZTODT     DIV  100       ZTOYM
     C*
     C*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM WTODT     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,08    ERROR
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
     C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM WTODT     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
     C*
     C* Validate Date To  <= System Date
29104C***        ZTODT     IFGT SYSDAT
  |  C           ZTODT     IFGE SYSDAT
  |  C           WWRUND    ANDEQ0
29104C           WRUNTM    ANDEQ0
     C                     MOVELERR,10    ERROR
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
     C*
     C* Validate txn date from < date to
     C           ZTODT     IFLT ZFRDT
     C                     MOVELERR,09    ERROR
     C                     SETON                     2526
     C                     GOTO START
     C                     ENDIF
     C*
     C* Validate From YM   = To YM
     C           ZFRYM     IFNE ZTOYM
     C                     MOVELERR,11    ERROR
     C                     SETON                     2526
     C                     GOTO START
     C                     ENDIF
     C*
     C** to skip validation if run at date & time are zero
     C*
     C           WWRUND    IFEQ 0
     C           WRUNTM    ANDEQ0
     C                     GOTO SKIP
     C                     ENDIF                           wwrund=0
     C*
     C** to validate run at date
     C*
     C           WWRUND    IFEQ 0
     C                     SETON                     41
     C                     MOVELERR,1     ERROR
     C                     GOTO START
     C                     ELSE                            wwrund<>0
     C*
     C                     Z-ADD0         WRUNCN  10       run at cent
     C                     Z-ADD0         WRUNDT  60       run at date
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
     C                     SETON                     41
     C                     MOVELERR,1     ERROR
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
     C                     SETON                     41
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
     C                     SETON                     41
     C                     MOVELERR,2     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen<xcent
     C*
     C           SCHCEN    IFEQ XCENT
     C           SCHDAT    ANDLTXDATE
     C                     SETON                     41
     C                     MOVELERR,2     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen=xcent
     C*
     C** To validate run at time
     C*
     C           WRUNTM    IFEQ 0
     C                     SETON                     42
     C                     MOVELERR,3     ERROR
     C                     GOTO START
     C                     ENDIF                           wruntm=0
     C*
     C           WRUNTM    IFLT 0
     C           WRUNTM    ORGT 235959
     C                     SETON                     42
     C                     MOVELERR,4     ERROR
     C                     GOTO START
     C                     ENDIF                           wruntm<0
     C*
     C           WRUNTM    DIV  100       XMINUT  20       minutes
     C                     Z-ADDWRUNTM    XSECND  20       seconds
     C*
     C           XMINUT    IFGT 59
     C                     SETON                     42
     C                     MOVELERR,4     ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
     C*
     C           XSECND    IFGT 59
     C                     SETON                     42
     C                     MOVELERR,4     ERROR
     C                     GOTO START
     C                     ENDIF                           xsecnd>59
     C*
     C                     TIME           QTIME   60       system time
     C           SCHCEN    IFEQ XCENT
     C           SCHDAT    ANDEQXDATE
     C           WRUNTM    ANDLTQTIME
     C                     SETON                     42
     C                     MOVELERR,4     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen=xcent
29104C*
  |  C                     Z-ADD0         ZCHDAT  80
  |  C           WWRUND    IFEQ 0
     C* Validate Date To  <= System Date
29104C           ZTODT     IFGE SYSDAT
  |  C                     MOVELERR,10    ERROR
  |  C                     SETON                     26
  |  C                     GOTO START
29104C                     ENDIF
     C                     ELSE
  |  C                     CALL 'DAT507'
     C                     PARM WWRUND    INDATE  80
     C                     PARM 'DMY'     INFORM  3
  |  C                     PARM 'YMD'     OTFORM  3
  |  C           ZCHDAT    PARM           OTDATE  80
     C*
     C* Validate Date To  <= System Date
     C           ZTODT     IFGE ZCHDAT
     C                     MOVELERR,12    ERROR
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
29104C                     ENDIF
     C*
     C           SKIP      TAG
      *
     C  NKG                GOTO START
     C                     MOVE 'ACCEPT  'CANCOD
      *
     C           ENDPGM    TAG
     C                     SETON                     LR
     C                     RETRN
      *****************************************************************
      * INIT - Initialise all variable
      *****************************************************************
     C           INIT      BEGSR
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
     C           SYSDAT    DIV  100       WSYSYM  60       System YM
     C*
     C                     Z-ADD0         ZTODT
     C                     Z-ADD0         WTODT
     C                     Z-ADD0         WTOYM   60
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDTEMDAT    ZFRDT
     C                     Z-ADD0         ZFRDT
     C                     Z-ADD0         WFRDT
     C                     Z-ADD0         WFRYM   60
     C                     Z-ADD0         OTDATE
     C                     ENDSR
     C*****************************************************************
** ERR
                Invalid Run at Date entered.                01
         Run at Date cannot be before Current Date.         02
   Run at Time can only be 0 if the Run at Date is blank.   03
               Invalid Run at Time entered.                 04
   Date from must not be blank !                            05
   Date from must be in YYYYMM format.                      06
   Date from must not be blank !                            07
   Date from must be in YYYYMM format.                      08
   Date from must be <= date to.                            09
   Date to must be <  system date.                          10
   From Date Yr/Mth <> To Date Yr/Mth.                      11
   Date to must be <  schedule date.                        12
```

### B.3 STC788FM.DSPF (screen, 79 lines)

```
     A*%%TS  SD  20160309  162152  TAYLH       REL-V7R1M0  5770-WDS
     A*  91/07/10  16:28:29    TRACY       REL-R03M00  5728-PW1
     A*            14:23:14    QPGMR       REL-R08M00  5714-UT1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      MSGLOC(24)
     A                                      PRINT
     A*  91/07/10  16:28:29    TRACY       REL-R03M00  5728-PW1
     A*            14:23:14    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1
     A*%%TS  SD  20160309  162152  TAYLH       REL-V7R1M0  5770-WDS
     A                                      TEXT('Event performance reporting s-
     A                                      election screen')
     A                                      CF01
     A                                      CF07
     A                                      KEEP
     A                                      BLINK
     A                                  1  3'STC788'
     A                                      COLOR(WHT)
     A                                      DSPATR(BL)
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
     A            ERROR         60A  O 21 10DSPATR(HI)
     A                                      COLOR(RED)
     A            CTLSCR        78A  O 22  2COLOR(WHT)
     A                                 23  2'Cmd 01 = Return'
     A                                      COLOR(GRN)
     A                                 23 30'Cmd 07 = Accept'
     A                                      COLOR(GRN)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A            WFRDT          8Y 0B  8 30EDTWRD('  /  /    ')
     A  25                                  DSPATR(RI)
     A  25                                  DSPATR(PC)
     A                                      DSPATR(UL)
     A                                      COLOR(TRQ)
     A                                  8 41'To'
     A                                      COLOR(WHT)
     A            WTODT          8Y 0B  8 44
     A  26                                  DSPATR(RI)
     A  26                                  DSPATR(PC)
     A                                      DSPATR(UL)
     A                                      EDTWRD('  /  /    ')
     A                                      COLOR(TRQ)
     A                                  8  9'Payment Date From.:'
     A                                      COLOR(WHT)
     A                                 14  9'Schedule Run Date.:'
     A                                      COLOR(WHT)
     A                                 14 42'(DD/MM/YYYY)'
     A                                      COLOR(WHT)
     A            WWRUND         8Y 0B 14 30
     A  41                                  DSPATR(RI)
     A  41                                  DSPATR(UL)
     A  41                                  DSPATR(PC)
     A                                      EDTWRD('  /  /    ')
     A            WRUNTM         6Y 0B 16 30
     A  42                                  DSPATR(RI)
     A  42                                  DSPATR(UL)
     A  42                                  DSPATR(PC)
     A                                      EDTWRD('  :  :  ')
     A                                 16 42'(HH:MM:SS)'
     A                                      COLOR(WHT)
     A                                 16  9'Schedule Run Time.:'
     A                                      COLOR(WHT)
     A                                  2 20' Tchr Estimate Class Commission Pa-
     A                                      yable '
     A                                      COLOR(WHT)
     A                                      DSPATR(RI)
```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch-7 prompt (col-7 comment rule, per-module column-7 counts supplied) | 2026-12-20 | Generated for S665 from staged sources only (STC788CL.CLP 68 lines, STC788.RPG 346 lines, STC788FM.DSPF 79 lines plus shared members in _SUBPROGRAMS). ASCII only, LF line endings, no rendered images; all figures carried as mermaid fenced blocks. Column-7 audit cross-checked against the batch ground truth (346 lines / 79 column-7 stars / 0 dashes). |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu (inventory S No 665) | STC788CL | CALL | entry |
| STC788CL | STC788 | CALL (5 parameters) | always -- first executable statement, no authorization check first |
| STC788 | MENUCTL | OPEN / CHAIN record 1 / CLOSE | start-up, once |
| STC788 | MENUPRF | keyed CHAIN (job USERID) | start-up, once |
| STC788 | DATGET, DATCHG, DATE10, DAT507 | CALL | INIT (system date, header date, SYSDAT) |
| STC788 | DAT507 | CALL | each payment date entered; and the schedule date in the booked path |
| STC788 | SGM525 | CALL | each payment date entered |
| STC788 | DAT506 | CALL | each payment date entered, and again for the schedule date |
| STC788 | DAT505, IDATE | CALL | schedule date entered (skipped when both schedule fields blank) |
| STC788 | DATCHG | CALL | schedule date entered (SYS -> YMD + century) |
| STC788CL | MENU16 | CALL | after accept only (option 8228 -> job queue) |
| STC788CL | OPTIONS | file read via MENU16 | after accept only |
| STC788CL | STC789JQ | SBMJOB CMD(CALL PGM(STC789JQ) PARM(dates)) JOBQ(&RUNQ) | after accept; SCDDATE/SCDTIME added when &XRUNDT <> 0 |
| STC788CL | MSGJOBQ | CALL ('STC789JQ') | after either submit path |
| STC788CL | (none) | - | cancel path: Cmd 01 returns 'CANCEL' and the controller goes straight to END |
| MSGJOBQ | DATE10, MENU13 | CALL | inside the confirmation utility (MENU13 not staged) |
| IDATE | DATCHG | CALL | inside the calendar-check utility when a format is passed |

No `SGM580`, `GETUSR`, `MBRGET`, `ADDMBR` or `ZAPMBR` call exists anywhere in
this module.

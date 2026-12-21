# SPM122 -- Studio UI To SI Adjustment Listing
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

**Studio UI To SI Adjustment Listing** (menu S661) is the request panel for a pair
of studio revenue-adjustment reports: *Details by School, Student/Payer#* (Report 1)
and *Summary By School* (Report 2). The user enters the report month (YYYYMM, never
in the future), ticks one or both reports, chooses the school scope -- blank for all
authorised schools, a single school number, or a multi-selection opened with F2 --
and may schedule the run. On acceptance (F7) the controller `SPM122CL` submits the
batch report job `SPM123JQ` (job name SDO_UICI) to the job queue named by OPTIONS
option 8228, immediately or at the scheduled date/time.

The school selection is persisted as records in a per-invocation member of the
pending-jobs file `WRKDLC` (member name from MBRGET, created by ADDMBR, overridden
for the job step). That member name plus the parameter set is the entire hand-off
to the batch job. Cancelling (F1) returns code KA and the controller deletes the
member again (ZAPMBR).

The listing content, the precise meaning of the UI/SI categories and all database
reads of the report itself live inside SPM123JQ, which is **not staged** -- those
aspects are marked "Unable to determine from source code."

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM122CL.CLP | 75 | Controller: work-member lifecycle, call to the panel, job-queue lookup, SBMJOB (immediate or scheduled), cancel cleanup |
| SPM122.RPG | 366 | Selection panel: user lookup, school scope modes, month/report/schedule validation, WRKDLC registration, accept/cancel code |
| SPM122FM.DSPF | 184 | Display file: SCRN1 (single record format) |
| SST632.RPG | 232 | Shared multi-school picker (F2 path): lists TBLSTR schools, SGM527-checks them, writes WRKDLC |

### 1.2 Scope

In scope: work-member lifecycle, panel validation and school-scope logic, the
schedule rules, the submission contract to SPM123JQ, and the behaviour of the
multi-school picker. Out of scope / not traceable: SPM123JQ itself (unstaged) and
the ultimate consumer of WRKDLC; where those internals matter this document
states: "Unable to determine from source code."

## 2. Program Overview

### 2.1 SPM122CL (CLP, controller, 75 lines)

1. `CALL MBRGET` -> new member name `&MBR1`; `CALL ADDMBR ('WRKDLC' &MBR1)`;
   `OVRDBF FILE(WRKDLC) MBR(&MBR1)` (lines 31-33).
2. `CALL PGM(SPM122)` with the 7-parameter contract (&REPYM &REP1 &REP2 &MTRNUM
   &XRUNDT &XRUNTM &CANCOD) (lines 35-36).
3. `&CANCOD = 'KA'` -> `GOTO END1`: `CALL ZAPMBR ('WRKDLC' &MBR1)`; nothing is
   submitted (lines 38-40, 70).
4. Accept: `MENU16` option 8228 -> job queue name in `&RUNQ` (lines 46-50).
5. `&XRUNDT = 0` -> immediate `SBMJOB CMD(CALL PGM(SPM123JQ) PARM(&REPYMC &REP1
   &REP2 &MTRNUM &MBR1)) JOB(SDO_UICI) JOBQ(&RUNQ)`; otherwise the same SBMJOB
   with `SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)` (lines 53-68).
6. `CALL MSGJOBQ ('SDO_UICI  ')` confirms the submission; `DLTOVR FILE(*ALL)`
   ends the step.
7. A commented-out `/* GOTO INTERACT */` (line 42) shows an alternative
   interactive path that is not active (recorded in Modification History).

**No authorization call** anywhere in the controller (no SGM580/GETUSR) -- see
section 18.

### 2.2 SPM122 (OPM RPG, 366 lines)

| Aspect | Value |
|---|---|
| Files | SPM122FM (CF E WORKSTN); MENUCTL (I E, UC, record-1 CHAIN); TBLSTR (I E K); MENUPRF (I E K); WRKDLC (U F E K, A) -- all externally described |
| E-lists | TTL 1 line x40 (panel title), DSC 3 lines x45 (school captions), ERR 13 lines x60 (messages) |
| SDS | USERID extracted from job SDS positions 254-263 |
| *ENTRY PLIST | WREPYM 6 0 report month; WREP1/WREP2 report flags; MTRNUM multi-school flag; WRUNDT 6 0 / WRUNTM run-at; CANCOD 2 |
| Start-up | OPEN/CHAIN(rec 1)/CLOSE MENUCTL (captions); CHAIN MENUPRF by USERID -> INUSR# (0 if not found); EXSR INIT |
| INIT | defaults; DATGET -> system date; DATCHG to YMD (XDATE/XCENT); DATE10 -> SCDATE; DAT507 -> SYSDAT; WSYSYM = SYSDAT/100 (current YYYYMM) |
| Panel loop | EXFMT SCRN1; *INKA cancel; *INKB -> CALL SST632; EXSR CHKSTR (school); month checks (SGM525/DAT506/WSYSYM); report-flag check; schedule checks (DAT505/IDATE/DAT506/DATCHG); *INGK accept |
| Accept | EXSR WRTDTA (register school in WRKDLC); CANCOD = 'OK' |

### 2.3 SPM122FM.DSPF (184 lines)

One record format `SCRN1`: caption line (CTLCTR from MENUCTL) + program id + clock
(SCDATE/TIME), TITLE, School (WTRNAM display + WTRNUM 3S 0 input, EDTCDE Z),
Report Month (WREPYM 6S 0, EDTCDE 4, "(YYYYMM)"), Report(s) Include (WREP1/WREP2
1A with texts "1. Details by School,Student/Payer#" / "2. Summary By School"),
Run at Date (WWRUND 8S 0, DD/MM/YYYY), Run at Time (WRUNTM 6S 0, HH:MM:SS),
ERROR line, CTLSCR line, footer "Cmd 01 = Return / Cmd 02 = Multi School /
Cmd 07 = Accept Selections"; CF01 CF02 CF07; KEEP BLINK; DSPSIZ(24 80 *DS3).

## 3. Functional Specification

### 3.1 What the module does (business language)

- Requests one or both studio UI-to-SI adjustment reports for one month.
- Offers three school scopes: all authorised schools / one school / picked set.
- Validates month, reports, school and schedule before any job is submitted.
- Registers the picked schools in a dedicated work member and hands it to the
  batch job SPM123JQ (now or scheduled). Removes it again on cancel.

### 3.2 Inputs (panel fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| School | WTRNUM / WTRNAM | 3S 0 EDTCDE(Z) + name display | no | BR-05, BR-06 (V1-V2) |
| Report Month | WREPYM | 6S 0 EDTCDE(4) YYYYMM | yes | BR-07 (V3-V6) |
| Report 1 / Report 2 | WREP1 / WREP2 | 1A ("X") | >= 1 ticked | BR-08 (V7) |
| Run at Date | WWRUND | 8S 0 DD/MM/YYYY | no | BR-09 (V8-V9) |
| Run at Time | WRUNTM | 6S 0 HH:MM:SS | with date | BR-10 (V10-V12) |

### 3.3 Processing (accept path)

On F7 with a clean pass, WRTDTA registers the single-school choice (MTRNUM=Y,
WRKDLC record written when absent) or sets MTRNUM=N for all-schools mode; in
multi mode SST632 has already written the member. CANCOD=OK returns to the
controller, which resolves the job queue (MENU16 8228) and submits SPM123JQ --
scheduled when a date was given, immediate otherwise -- then confirms via MSGJOBQ.

### 3.4 Outputs

- One WRKDLC member (0..n school records) -- or its deletion on cancel.
- One submitted batch job SPM123JQ (job name SDO_UICI) carrying: month (char),
  both report flags, the mode flag, the member name, and the schedule.
- No printed output from this program; all listings come from the batch job.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S661 (menu number not confirmed from source) | entry |
| Controller | SPM122CL | member lifecycle + SBMJOB |
| Presentation | SPM122FM.SCRN1 | single panel, KEEP/BLINK |
| Application logic | SPM122.RPG | validation + WRKDLC registration |
| Shared picker | SST632 | multi-school selection, writes the member |
| Data access | WRKDLC (W), TBLSTR/MENUPRF/MENUCTL (R) | read-only elsewhere |
| Services | SGM527, SGM525, DAT505/506/507, DATE10, DATGET, DATCHG, IDATE, MENU16, MSGJOBQ, MBRGET, ADDMBR, ZAPMBR | family utilities |
| Batch consumer | SPM123JQ (job SDO_UICI) | NOT STAGED |

## 5. Process Flow

```mermaid
flowchart TD
  A[Menu S661] --> B[SPM122CL MBRGET ADDMBR OVRDBF new member]
  B --> C[SPM122 MENUCTL captions MENUPRF user INIT]
  C --> D[EXFMT SCRN1]
  D --> E{Key pressed}
  E -->|F1| F[CANCOD KA]
  F --> G[ZAPMBR member deleted no job]
  E -->|F2| H[SST632 multi-school picker clears and fills member]
  H --> D
  E -->|Enter| I{School month reports schedule valid}
  I -->|no shows message| D
  I -->|yes| D
  E -->|F7| J[WRTDTA registers school CANCOD OK]
  J --> K[MENU16 8228 resolves job queue]
  K --> L{Run at date given}
  L -->|no| M[SBMJOB SPM123JQ SDO_UICI now]
  L -->|yes| N[SBMJOB SPM123JQ with SCDDATE SCDTIME]
  M --> O[MSGJOBQ confirmation DLTOVR]
  N --> O
```

Figure 1 -- process flow (render separately).

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | CANCOD=KA on return | controller ZAPMBRs the member, exits | CLP 38-40,70 |
| D2 | *INKA (F1) | CANCOD=KA, return | RPG 50-53 |
| D3 | *INKB (F2) | CALL SST632; MTRNUM=Y -> protect school, caption "Multi-selected" | RPG 58-71 |
| D4 | school 0 (blank) | caption "(Blank = all authorised schools)" | RPG 283-285 |
| D5 | school not in TBLSTR(user) | ERR,1, ind 21 | RPG 287-291 |
| D6 | SGM527 <> Y | ERR,2, ind 21 | RPG 297-305 |
| D7 | month blank / bad / > now | ERR,9 / ERR,10 or DAT506 msg / ERR,11 | RPG 79-122 |
| D8 | both report flags <> X | ERR,3, ind 27 | RPG 124-129 |
| D9 | date=0 and time=0 | skip all schedule checks | RPG 136-139 |
| D10 | date invalid/missing with time | ERR,5 or DAT506 msg, ind 31 | RPG 143-175 |
| D11 | date before today | ERR,6, ind 31 | RPG 188-199 |
| D12 | time 0 with date | ERR,7, ind 32 | RPG 203-207 |
| D13 | time out of range or today-past | ERR,8, ind 32 | RPG 209-238 |
| D14 | *INGK (F7) | EXSR WRTDTA, CANCOD=OK | RPG 242-247 |
| D15 | else | loop back to panel | RPG 242 |

Indicator map: 21 school error (RLS school field), 22 multi-selected write-protect,
23 month error, 27 report-flag error, 31 schedule-date error, 32 schedule-time
error; 25-32 reset by `MOVEA '00000000' *IN,25` each pass; *INKA/*INKB/*INGK = F1/F2/F7.

## 7. State Transitions

The module keeps no persistent state beyond the WRKDLC member. Lifecycle of one
invocation: MEMBER_CREATED -> PANEL (loop: validated / re-prompted / multi-select
fill) -> CANCELLED (member DELETED) or ACCEPTED (member FILLED, JOB SUBMITTED
immediately or SCHEDULED; member later consumed by SPM123JQ -- exact post-
submission state "Unable to determine from source code."). Indicators are the
only intra-session state and are reset every panel pass.

## 8. Business Rules

# Studio UI To SI Adjustment Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S661 | Primary Program: SPM122 | Controller: SPM122CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Studio UI To SI
Adjustment Listing** module (menu S661). The module is the selection panel for a
pair of studio revenue-adjustment reports: the user picks the report month, which
of the two reports to produce, which schools to cover, and (optionally) a future
run date/time. On acceptance the controller submits the batch report job
**SPM123JQ** -- immediately or at the scheduled time. The actual report generation
lives entirely in SPM123JQ, whose source is not staged; what this module governs is
the selection, validation, school-registration and job-submission behaviour.

The content is derived strictly from the staged source:

- `SPM122CL.CLP` (controller, 75 lines)
- `SPM122.RPG` (selection panel, 366 lines)
- `SPM122FM.DSPF` (display file, 184 lines, 1 record format: SCRN1)
- `SST632.RPG` (staged shared "multi-school select" utility, 232 lines, for the
  multi-school path)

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

Studio income is posted under revenue categories; two of them are the source
("UI") and destination ("SI") of a periodic adjustment. This module lets a user
request the listings that support that adjustment:

- **Report 1 -- Details by School, Student/Payer#**: the individual adjustment
  lines.
- **Report 2 -- Summary By School**: the per-school summary.

Both reports are produced by one batch job (SPM123JQ, job name SDO_UICI) that
receives the month, the two report flags, the school-scope mode, and the name of
a work member listing the selected schools. The listing content itself is
"Unable to determine from source code." -- SPM123JQ is not among the staged
sources.

The interactive panel: shows the user's identity context (internal user number
from the user master), a school field (blank = all authorised schools, a
3-digit school number, or a multi-selection via F2), the report month
(YYYYMM, never in the future), the two report checkboxes, and the schedule
fields (Run at Date DD/MM/YYYY, Run at Time HH:MM:SS). F1 returns (cancel),
F7 accepts and submits.

## 2. How to Access This Module

The module is reached from the studio/finance menu as option **S661** (exact
menu number and menu file: Unable to determine from source code.). The menu
calls the controller `SPM122CL`, which prepares a fresh work member in the
pending-jobs file WRKDLC and runs the panel `SPM122`.

**No authorization call.** `SPM122CL` contains no call to `SGM580` or `GETUSR`
(deviation from the family standard -- compare S651/SPM798 whose controller
calls SGM580). Entry is therefore guarded only by the calling menu and IBM i
object authority; school-level checks happen inside the panel (section 9).

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a finance user, I want to request the studio UI-to-SI detail
  and/or summary listing for one month.
- **US-02** As a finance user, I want to choose which schools the listing
  covers -- one school, a chosen set of schools, or all schools I am
  authorised for.
- **US-03** As a finance user, I want to run the job immediately or book it
  for a future date and time.
- **US-04** As a school administrator, I must not be able to request listings
  for schools I am not authorised to see.
- **US-05** As a finance user, if I change my mind I want to cancel without
  leaving anything behind.

## 4. Business Rules

### BR-01 -- Every invocation gets its own fresh work member
The controller calls `MBRGET` to obtain a new member name, `ADDMBR` to create
it in the pending-jobs file `WRKDLC`, and `OVRDBF FILE(WRKDLC) MBR(&MBR1)` so
the panel and the school-picker write into that member only
(SPM122CL.CLP lines 31-33).

### BR-02 -- Panel parameters are the whole hand-off
`SPM122` is called with: report month (&REPYM, 6-digit YYYYMM), report-1 and
report-2 checkbox flags, the multi-school flag (&MTRNUM), run-at date and
time, and a cancel/accept code (&CANCOD) returned as 'KA' (cancel), 'OK'
(accepted) or blanks (SPM122CL.CLP lines 35-36; SPM122.RPG *ENTRY PLIST).

### BR-03 -- Accept submits SPM123JQ; cancel deletes the work member
If the panel returns 'KA' the controller calls `ZAPMBR` to delete the work
member and exits without submitting. Otherwise it submits
`CALL PGM(SPM123JQ) PARM(&REPYMC &REP1 &REP2 &MTRNUM &MBR1)` with job name
SDO_UICI to the job queue returned by `MENU16` for control option 8228
(OPTIONS-file driven); a scheduled run adds `SCDDATE`/`SCDTIME`, an
unscheduled run is submitted immediately. Either way `MSGJOBQ` displays the
"job submitted" confirmation for SDO_UICI (SPM122CL.CLP lines 38-68).

### BR-04 -- The user must exist in the user master MENUPRF
The panel chains `MENUPRF` by the signed-on user profile (from the job) and
takes the internal user number `MENUSR`; if the user is not found the number
silently becomes 0 (SPM122.RPG lines 39-41). With user number 0 no school can
ever pass the store-list check BR-06, so every school entry fails with
"School selected does not exist." -- an unhelpful message for a missing-user
problem (see section 11).

### BR-05 -- School scope has exactly three modes
(a) School number blank: all schools the user is authorised for; the screen
shows "(Blank = all authorised schools)" and the accepted run sets the
multi-school flag to 'N' (SPM122.RPG INIT, CHKSTR, WRTDTA).
(b) A 3-digit school number entered: validated by BR-06.
(c) F2 (Cmd 02) opens the shared multi-school picker `SST632`; if schools were
selected the school field is write-protected and shows "Multi-selected"
(SPM122.RPG lines 58-71). The picker itself clears the work member and writes
one WRKDLC record per selected school, checking every candidate school with
`SGM527` (SST632.RPG CLRFLE/WRTFLE sections).

### BR-06 -- An entered school must be in the user's school list and authorised
The school number is chained in `TBLSTR` keyed by (internal user number,
school number): a miss gives ERR,1 "School selected does not exist." (the
list of a school's entries is per user). A hit then calls `SGM527` with
(user number, school number); any reply other than 'Y' gives ERR,2 "You are
not authorised to access this school." (SPM122.RPG CHKSTR, lines 277-308).

### BR-07 -- Report month: required, real, and never in the future
Blank month gives ERR,9 "Report month must not be blank !". The YYYYMM value
is turned into the first day of that month, converted via `DAT507`, format-
checked via `SGM525` (else ERR,10 "Report month must be in YYYYMM format.")
and range-checked via `DAT506` (which supplies its own message text). Finally
a month greater than the system year/month gives ERR,11 "Report month must be
<= system month." (SPM122.RPG lines 79-122; WSYSYM is built in INIT from the
system date).

### BR-08 -- At least one report must be ticked
Neither Report 1 nor Report 2 ticked with 'X' gives ERR,3 "At least one
report must be selected." (SPM122.RPG lines 124-129). Note: any non-blank,
non-'X' character in a checkbox passes this test -- the ERR,4 text "Please
use 'X' only" exists in the message list but is never triggered (dead
message, see section 11).

### BR-09 -- Schedule validation (skipped entirely when both fields blank)
When both Run at Date and Run at Time are zero all schedule checks are
skipped and the run submits immediately. Otherwise: date zero with a time
given gives ERR,5 "Invalid Run at Date entered."; the date is split by
`DAT505` and calendar-checked by `IDATE` (else ERR,5); the year is range-
checked by `DAT506` (utility's own message); a scheduled date earlier than
today gives ERR,6 "Run at Date cannot be before Current Date." -- today is
allowed (strict less-than test). (SPM122.RPG lines 131-199.)

### BR-10 -- Schedule time: required when a date was given, and a real clock time
With a date present, zero time gives ERR,7 "Run at Time can only be 0 if the
Run at Date is blank." A time outside 000001-235959, or with minutes or
seconds above 59, gives ERR,8 "Invalid Run at Time entered." On the current
day a time earlier than the system time is rejected with ERR,8 (a time equal
to "now" is accepted). (SPM122.RPG lines 201-238; the minutes/seconds
extracts land in 2-digit fields, which yields the true minute/second parts.)

### BR-11 -- Accepting registers the chosen school and releases the job
F7 (Cmd 07) accepts: in single-school mode a non-zero school number sets the
multi-school flag to 'Y', copies the school into the work-record store field
and writes a `WRKDLC` record when that school is not already registered in
the member; a zero school (all authorised schools) sets the flag to 'N'. The
cancel code becomes 'OK' and the program returns
(SPM122.RPG SKIP/ENDPGM/WRTDTA, lines 240-273). In multi-school mode the
records were already written by SST632 (BR-05c).

### BR-12 -- Cancelling leaves nothing behind
F1 (Cmd 01) sets the cancel code 'KA' and returns; the controller deletes the
work member (BR-03). No job is submitted.

### BR-13 -- Screen identity and captions come from shared tables
The control/title lines come from `MENUCTL` record 1 (chained once at start
into CTLCTR/CTLSCR); the panel title is the E-list entry TTL,1 "Studio UI Adj
To SI Listings"; the school captions are DSC,2 "(Blank = all authorised
schools)" and DSC,3 "Multi-selected" (SPM122.RPG lines 35-37, 312-317, 349-
354).

### BR-14 -- The submitted job carries only the member name, not the data
SPM123JQ receives the report month (as character), the two checkbox flags,
the multi-school flag and the member name; it is expected to read WRKDLC
member &MBR1 for the selected schools. The exact use is "Unable to determine
from source code." (SPM122CL.CLP lines 56-58, 63-66.)

### BR-15 -- One member per invocation; the member survives an accepted run
The member is created before the panel runs and is deleted only on cancel. An
accepted run's member is left in place for the batch job to read; cleanup is
the batch job's responsibility (SPM122CL.CLP lines 31-33, 70-71).

### BR-16 -- Function keys are exactly F1 (return), F2 (multi school), F7 (accept)
The display file enables CF01, CF02 and CF07 only; the program tests the
function-key indicators *INKA (F1), *INKB (F2) and *INGK (F7). The legacy
"Cmd 01/02/07" legend is printed at the bottom of the screen; the program
resets indicators 21/23 and 25-32 on every pass
(SPM122.RPG lines 46-48, 50, 58, 242-247; SPM122FM.DSPF lines 9-11).

### BR-17 -- Field display rules
School number: display-only when write-protected (indicator 22), highlight/
position-cursor on error (21); report month: reverse-image prompt on error
(23), EDTCDE(4); checkboxes error prompt on 27; run-at date/time prompts on
31/32 with DD/MM/YYYY and HH:MM:SS edit words. The panel is KEEP+BLINK with
its own error line (ERROR, blinking, line 21) and a control line (CTLSCR,
line 22) (SPM122FM.DSPF).

## 5. Process Flow

1. Menu option S661 calls `SPM122CL`: fresh WRKDLC member via MBRGET/ADDMBR,
   OVRDBF to it.
2. `SPM122`: MENUCTL caption, MENUPRF user lookup, INIT (defaults, system
   date, WSYSYM).
3. Panel loop (SCRN1): F1 cancel; F2 multi-school picker (SST632); Enter
   validates school (TBLSTR + SGM527), report month (SGM525/DAT506/<=system
   month), report checkboxes, schedule (DAT505/IDATE/DAT506/date/time rules).
4. F7 accept: WRKDLC school registration (single-school mode), CANCOD='OK'.
5. Controller: cancel -> ZAPMBR and exit; accept -> read job queue via MENU16
   option 8228, submit SPM123JQ (immediately, or SCDDATE/SCDTIME scheduled),
   confirm via MSGJOBQ.

```mermaid
flowchart TD
  A[Menu S661] --> B[Controller SPM122CL]
  B --> C[MBRGET and ADDMBR new WRKDLC member]
  C --> D[Selection panel SPM122]
  D --> E{Key}
  E -->|F1 return| F[CANCOD KA]
  E -->|F2 multi school| G[SST632 picker writes schools to member]
  G --> D
  E -->|Enter| H{School month reports schedule valid}
  H -->|no| D
  H -->|yes| D
  E -->|F7 accept| I[Register school in WRKDLC CANCOD OK]
  F --> J[ZAPMBR delete member exit no job]
  I --> K[Submit SPM123JQ to job queue from option 8228]
  K --> L{Schedule entered}
  L -->|no| M[Run now]
  L -->|yes| N[Run at date and time]
  M --> O[MSGJOBQ confirm SDO_UICI]
  N --> O
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | School number | 3-digit; must exist in TBLSTR for this user | ERR,1 / 21 |
| V2 | School number | SGM527 must return Y | ERR,2 / 21 |
| V3 | Report month | required | ERR,9 / 23 |
| V4 | Report month | real YYYYMM date (SGM525/DAT507) | ERR,10 / 23 |
| V5 | Report month | valid year range (DAT506) | utility message / 23 |
| V6 | Report month | not later than system month | ERR,11 / 23 |
| V7 | Reports | at least one X | ERR,3 / 27 |
| V8 | Run at date | required if a time was entered; calendar-valid | ERR,5 / 31 |
| V9 | Run at date | not before today (today allowed) | ERR,6 / 31 |
| V10 | Run at time | required if a date was entered | ERR,7 / 32 |
| V11 | Run at time | 000001..235959, minutes/seconds <= 59 | ERR,8 / 32 |
| V12 | Run at time today | not earlier than system time | ERR,8 / 32 |

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Pending-job work file | WRKDLC (multi-member) | One member per invocation; one record per selected school |
| User-school list | TBLSTR | Schools belonging to / allowed for the user (per-user rows) |
| School authority | SCHUAL | Used inside SGM527 (and referenced by SST632's change history) |
| User master | MENUPRF | Internal user number for the current profile |
| Menu control | MENUCTL | Screen header/footer caption lines (record 1) |
| System options | OPTIONS | Option 8228: target job queue (read via MENU16) |
| Screen file | SPM122FM | SCRN1 (DSPF) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SPM123JQ (job SDO_UICI) | Out (SBMJOB) | The batch report job; source not staged |
| SST632 | Out (CALL) | Multi-school picker; writes WRKDLC member |
| SGM527 | Out (CALL) | School-authority check, returns Y/N |
| SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE | Out (CALL) | Date format/validity services |
| MBRGET, ADDMBR, ZAPMBR | Out (CALL, via CLP) | Work-member lifecycle |
| MENU16 (OPTIONS option 8228) | Out (CALL, via CLP) | Resolve the target job queue |
| MSGJOBQ | Out (CALL, via CLP) | Display "job submitted" confirmation |

## 9. Security and Authorization

- **No controller-level check** (no SGM580/GETUSR): entry is guarded by menu
  presentation and object authority only -- documented deviation from the
  family standard.
- **School-level control** is in the panel: TBLSTR membership (per-user school
  list) plus `SGM527` Y/N authority (BR-06). In multi-school mode SST632
  applies the same SGM527 check before a school can be selected.
- In all-schools mode (blank school) the panel itself performs **no**
  per-school check; the filtering responsibility moves into SPM123JQ, whose
  logic is not staged -- "Unable to determine from source code."
- The user must exist in MENUPRF; otherwise user number 0 makes every school
  fail as "does not exist" (BR-04).

## 10. Error Messages

| Ref | Text (verbatim from the ERR E-list) |
|---|---|
| ERR,1 | School selected does not exist. |
| ERR,2 | You are not authorised to access this school. |
| ERR,3 | At least one report must be selected. |
| ERR,4 | Please use 'X' only (defined but never triggered) |
| ERR,5 | Invalid Run at Date entered. |
| ERR,6 | Run at Date cannot be before Current Date. |
| ERR,7 | Run at Time can only be 0 if the Run at Date is blank. |
| ERR,8 | Invalid Run at Time entered. |
| ERR,9 | Report month must not be blank ! |
| ERR,10 | Report month must be in YYYYMM format. |
| ERR,11 | Report month must be <= system month. |

`DAT506` may additionally place its own 34-character utility message in the
error line (run-at date year check).

## 11. Known Gaps and Business Risks

1. **SPM123JQ not staged**: the listing logic, the RA/UI/SI category semantics
   and the WRKDLC cleanup after a successful run cannot be documented from
   source.
2. **No entry-level authorization call** (section 9) -- a user calling SPM122
   directly bypasses any menu gate.
3. **MENUPRF miss is silent** (user number 0, BR-04): the resulting message
   blames the school, not the missing user record.
4. **Checkbox values other than X pass** (BR-08): the ERR,4 "use X only"
   message is dead code; odd characters are handed to the batch job.
5. The DSPF carries a leftover TEXT('Event performance reporting selection
   screen') that does not describe this module.
6. Accepted runs never delete their WRKDLC member from this module -- orphan
   members accumulate unless SPM123JQ (unstaged) cleans them.

## 12. Considerations for Modernisation

- Keep the three-mode school scope (blank/single/multi) and the
  member-as-handoff only until the work file is replaced by a parameter
  table or direct export; then retire WRKDLC/MBRGET/ZAPMBR entirely.
- Enforce the checkbox domain ('X' or blank) properly and wire ERR,4 or drop
  it.
- Add a real authorization gate at entry (SGM580-equivalent) and a distinct
  "user not registered" message (BR-04).
- Scheduling maps 1:1 onto a scheduler/job-scheduler today; SCDDATE/SCDTIME +
  MSGJOBQ can become a submit-and-confirm service.

## 13. Modification History

| Date | Change |
|---|---|
| 2026-12-20 | Initial reverse-engineered document generated from staged sources (SPM122CL.CLP 75 lines, SPM122.RPG 366 lines, SPM122FM.DSPF 184 lines, SST632.RPG 232 lines). First draft of this document misdescribed the module (register-scan semantics); it was rewritten in full the same day after complete re-read of the source. |


## 9. User Stories

# Studio UI To SI Adjustment Listing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Studio UI To
SI Adjustment Listing module (SPM122CL/SPM122) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story is considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Studio UI To SI Adjustment Listing (S661) |
| Primary Program | SPM122 (selection panel) |
| Controller | SPM122CL |
| Batch report job | SPM123JQ (job name SDO_UICI) -- source not staged |
| Menu | Studio/finance menu option S661 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Studio income / revenue-category adjustment |
| Primary Users | Finance and school administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM122CL.CLP, SPM122.RPG, SPM122FM.DSPF (staged); SST632.RPG (shared picker, staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Requesting the adjustment listings | US-01, US-02 | Month and report choice |
| E2 -- School scope | US-03 | One, many, or all authorised schools |
| E3 -- Scheduling | US-04 | Run now or book the batch job |
| E4 -- Trust and safety | US-05, US-06 | Authority boundaries and clean cancel |

---

## Epic E1 -- Requesting the adjustment listings

### US-01 -- Request the monthly studio adjustment listing

**As a** finance user,
**I want to** enter the report month (YYYYMM) for the studio UI-to-SI
adjustment,
**so that** the listing covers exactly the month I am reconciling.

**Acceptance criteria**

1. The month is required; leaving it blank is rejected with
   "Report month must not be blank !".
2. A month that is not a real year/month combination is rejected
   ("Report month must be in YYYYMM format." or the date utility's message).
3. A month later than the current system month is rejected
   ("Report month must be <= system month.").

### US-02 -- Choose which reports the job produces

**As a** finance user,
**I want to** tick Report 1 (Details by School, Student/Payer#), Report 2
(Summary By School), or both,
**so that** the batch job produces exactly the output I need.

**Acceptance criteria**

1. Ticking neither report is rejected with "At least one report must be
   selected.".
2. The ticked flags are passed to the submitted batch job unchanged.
3. (Known gap, acknowledged) Values other than 'X' are not rejected at the
   panel -- the "Please use 'X' only" message is never triggered; any
   non-blank character reaches the batch job.

---

## Epic E2 -- School scope

### US-03 -- Decide which schools the listing covers

**As a** school administration user,
**I want to** leave the school blank (all schools I am authorised for), enter
one school number, or press F2 to pick several schools,
**so that** the listing scope matches my task and my entitlement.

**Acceptance criteria**

1. Blank school: the screen shows "(Blank = all authorised schools)" and the
   job runs with the all-schools mode flag ('N').
2. An entered school number must be one of my schools (school-list check) --
   otherwise "School selected does not exist." is shown.
3. An entered school must also pass the authority check -- otherwise "You are
   not authorised to access this school." is shown.
4. F2 opens the multi-school picker; only schools I pass the authority check
   for can be selected; after a selection the school field is locked and
   shows "Multi-selected".
5. The schools chosen in single or multi mode are recorded in the run's
   pending-job work member that the batch job will read.

---

## Epic E3 -- Scheduling

### US-04 -- Run now or book the job for later

**As a** finance user,
**I want to** either run the job immediately or give a Run at Date and Run at
Time,
**so that** heavy listings run after hours without me staying at the screen.

**Acceptance criteria**

1. Both schedule fields blank: the job is submitted to the configured job
   queue immediately after acceptance.
2. A date must be a valid calendar date not earlier than today (today is
   allowed); violations show the date message.
3. If a date is given, a time is also required
   ("Run at Time can only be 0 if the Run at Date is blank.").
4. The time must be a real clock time; on today's date it may not be earlier
   than the current time.
5. A valid schedule submits the job with that date and time
   (SCDDATE/SCDTIME); the screen confirms via the job-queue message for job
   SDO_UICI either way.

---

## Epic E4 -- Trust and safety

### US-05 -- Stay inside my school authority

**As a** school administration user,
**I want** every school I choose -- singly or in the picker -- to be checked
against my authority,
**so that** I cannot obtain financial listings for schools I do not manage.

**Acceptance criteria**

1. Single school: both the school-list membership and the authority check
   must pass (BR-06 of the wiki).
2. Multi-school picker: candidate schools I am not authorised for are not
   selectable.
3. (Known gap, acknowledged) In all-schools mode the panel performs no
   per-school check; the filtering duty passes to the batch job
   (source not staged -- unprovable from code here).
4. (Known gap, acknowledged) The controller makes no entry-level security
   call; only menu presentation and object authority guard the panel.

### US-06 -- Cancel cleanly

**As a** finance user,
**I want** F1 (Return) to abandon my request without trace,
**so that** mistakes do not leave half-ready jobs or work-file clutter.

**Acceptance criteria**

1. Cancel returns a 'KA' code; the controller deletes the freshly created
   work member (ZAPMBR) and submits nothing.
2. Accepted runs leave their work member for the batch job (cleanup is the
   batch job's job).

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-07 | SPM122.RPG lines 79-122 |
| US-02 | BR-08 | SPM122.RPG lines 124-129; ERR list lines 355-366 |
| US-03 | BR-05, BR-06, BR-11 | SPM122.RPG lines 58-71, 277-308, 256-273; SST632.RPG |
| US-04 | BR-09, BR-10, BR-03 | SPM122.RPG lines 131-238; SPM122CL.CLP lines 44-68 |
| US-05 | BR-06, BR-04 | SPM122.RPG CHKSTR; SST632 SGM527 calls |
| US-06 | BR-12, BR-01, BR-15 | SPM122.RPG lines 50-53; SPM122CL.CLP lines 31-40, 70 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SPM122CL_Studio_UI_To_SI_Adjustment_Listing*

## 9A. Embedded ERD (Business View)

# Studio UI To SI Adjustment Listing

## Entity Relationship Diagram (Business View)

> **Module:** Studio UI To SI Adjustment Listing (SPM122CL / SPM122)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SPM122CL_Studio_UI_To_SI_Adjustment_Listing)
> **Physical Files:** WRKDLC, TBLSTR, MENUPRF, MENUCTL, OPTIONS (via MENU16); SGM527 reads SCHUAL on the panel's behalf; SPM122FM is a display file (not an entity)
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
| USER | MENUPRF | User profile | Supplies the internal user number (MENUSR); silent 0 when the profile is not registered |
| USER_SCHOOL_LIST | TBLSTR | Internal user no + school no | The schools this user belongs to / may select |
| SCHOOL_AUTHORITY | SCHUAL (checked inside SGM527) | User no + school no | Y/N authority decision for an entered or picked school |
| PENDING_JOB_MEMBER | WRKDLC (member &MBR1 created per invocation) | School number | One record per selected school; the hand-off to the batch job |
| MENU_CONTROL | MENUCTL (record 1) | Control record no | Screen header/footer caption text |
| SYSTEM_OPTION | OPTIONS (read via MENU16, option 8228) | Option number | Names the job queue the report job is submitted to |
| REPORT_JOB_REQUEST | (no physical file -- parameter set + member name handed to SPM123JQ) | n/a | Month, report flags, school-mode flag, member name, schedule |

Note: this module writes only WRKDLC (the school records of the run's member).
The listing itself is produced by SPM123JQ, whose data access is not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ USER_SCHOOL_LIST : "school list rows for this user"
    USER ||--o{ SCHOOL_AUTHORITY : "authority decisions Y or N"
    USER_SCHOOL_LIST ||--o| SCHOOL_AUTHORITY : "school no checked by SGM527"
    USER ||--o{ PENDING_JOB_MEMBER : "registers picked schools per run"
    REPORT_JOB_REQUEST ||--o{ PENDING_JOB_MEMBER : "batch job reads the member named in the request"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    MENU_CONTROL ||--o| REPORT_JOB_REQUEST : "caption lines shown on the selection panel"

    USER {
        string USER_PROFILE "signed-on profile (SDS)"
        numeric MENUSR "internal user number"
    }

    USER_SCHOOL_LIST {
        numeric INUSR "internal user number"
        numeric STRNUM "school number"
        string STRNAM "school name"
    }

    SCHOOL_AUTHORITY {
        numeric QNUSR "internal user number"
        numeric QTRNUM "school number"
        string OUTCDA "Y ok N error"
    }

    PENDING_JOB_MEMBER {
        string MEMBER_NAME "member name from MBRGET"
        numeric STRNUM "selected school number"
    }

    REPORT_JOB_REQUEST {
        string REPORT_MONTH "YYYYMM as character"
        string REPORT_1_FLAG "detail report"
        string REPORT_2_FLAG "summary report"
        string MULTI_FLAG "Y picked schools N all authorised"
        string SCHEDULE_DATE "6-digit system format"
        string SCHEDULE_TIME "HHMMSS"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO "8228"
        string JOB_QUEUE "target job queue"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "header caption"
        string CONTROL_LINE_2 "footer caption"
    }
```

## 3. Entity Definitions

### 3.1 USER (MENUPRF)

The signed-on profile, chained at program start (SPM122.RPG lines 39-41). The
internal user number MENUSR drives every school check. Not-found is handled by
setting user number 0 rather than by an error message (see Known Gaps).

### 3.2 USER_SCHOOL_LIST (TBLSTR)

Keyed by (internal user number, school number); each row means "this school is
selectable by this user" and carries the school name (STRNAM) used for the
screen. Single-school validation chains here (BR-06); the SST632 picker lists
these rows as its candidates.

### 3.3 SCHOOL_AUTHORITY (SCHUAL via SGM527)

The authority decision table. This module never reads SCHUAL directly; SGM527
returns 'Y'/'N' for (user number, school number). (In the staged copy of
SST632 the direct SCHUAL chain is superseded by the SGM527 call -- change
marks 12012/18022-18023.)

### 3.4 PENDING_JOB_MEMBER (WRKDLC)

A multi-member work file. The controller creates member &MBR1 (MBRGET/ADDMBR)
and overrides WRKDLC to it; SST632 and SPM122 write one record per selected
school (the record layout carries many legacy report-flag areas, but only the
school number is maintained here -- SST632 comment: "only store field is
used"). Cancel deletes the member (ZAPMBR); accept leaves it for SPM123JQ.

### 3.5 MENU_CONTROL (MENUCTL)

Record 1 supplies CTLCTR/CTLSCR caption lines for the panel (BR-13). Layout
maintenance happens outside this module.

### 3.6 SYSTEM_OPTION (OPTIONS via MENU16)

Option 8228 resolves to the job-queue name used for SBMJOB. The option's
storage semantics belong to MENU16/OPTIONS, not to this module.

### 3.7 REPORT_JOB_REQUEST (logical)

The parameter set SPM122CL submits with SPM123JQ: month (character), two
report flags, the school-mode flag, the member name, plus the schedule
(SCDDATE/SCDTIME) when one was entered.

## 4. Relationship Descriptions

- USER owns USER_SCHOOL_LIST rows; an entered school must match one of them
  and must also pass SCHOOL_AUTHORITY.
- A REPORT_JOB_REQUEST is bound to exactly one WRKDLC member; in single and
  multi mode that member contains the picked schools (1..n
  PENDING_JOB_MEMBER rows); in all-schools mode the member is empty and the
  mode flag is 'N'.
- SYSTEM_OPTION supplies the queue for every submission; MENU_CONTROL supplies
  the panel captions.

## 5. Key Design Notes

1. The member name is the join key between this module and SPM123JQ -- no
   other state passes between them.
2. The module writes school rows only; it never touches the business files
   behind the listing itself.
3. WRKDLC's record layout is shared by a whole family of menu-driven report
   controllers; SPM122/SST632 only maintain the school number (see file
   layout in the functional specification, section 12).

## 6. Known Gaps and Migration Notes

- SPM123JQ (unstaged) defines how PENDING_JOB_MEMBER and the flags are
  consumed and when the member is finally deleted -- "Unable to determine
  from source code."
- MENUPRF-not-found silently yields user number 0; in a rebuild this should
  be a hard error (BR-04).
- The legacy report-flag areas of WRKDLC are dead space for this module and
  can be dropped when the work file is retired.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD from staged sources; first draft (register-scan semantics) discarded and rebuilt after full source re-read the same day. |

## 10. Validation Rules

| # | Field | Test (source) | Failure | Indicator |
|---|---|---|---|---|
| V1 | School | chain TBLSTR key (INUSR#, school) | ERR,1 School selected does not exist. | 21 |
| V2 | School | CALL SGM527 returns Y | ERR,2 You are not authorised to access this school. | 21 |
| V3 | Report month | not zero | ERR,9 Report month must not be blank ! | 23 |
| V4 | Report month | DAT507 build YYYYMMDD (day 01) then SGM525 DMY validity | ERR,10 Report month must be in YYYYMM format. | 23 |
| V5 | Report month | DAT506 year-range (utility text) | DAT506 message text in ERROR line | 23 |
| V6 | Report month | WREPYM <= WSYSYM (system YYYYMM) | ERR,11 Report month must be <= system month. | 23 |
| V7 | Reports | WREP1 or WREP2 = X | ERR,3 At least one report must be selected. | 27 |
| V8 | Run-at date | both schedule fields 0 skips all (V8..V12); date 0 with time set -> error; DAT505 split; IDATE validity | ERR,5 Invalid Run at Date entered. | 31 |
| V9 | Run-at date | DAT506 year check, then DATCHG to YMD; century/date compared with system | ERR,6 Run at Date cannot be before Current Date. (today allowed) | 31 |
| V10 | Run-at time | date supplied and time 0 | ERR,7 Run at Time can only be 0 if the Run at Date is blank. | 32 |
| V11 | Run-at time | 0 < HHMMSS <= 235959; minutes <= 59; seconds <= 59 | ERR,8 Invalid Run at Time entered. | 32 |
| V12 | Run-at time | scheduled day = today: WRUNTM >= system time (TIME QTIME; strictly-lower rejected, equal accepted) | ERR,8 Invalid Run at Time entered. | 32 |

Note on V11: the minute/second extracts (DIV 100 and Z-ADD into 2-digit fields)
yield the true minute and second components of HHMMSS in fixed-format OPM
arithmetic; unlike some sibling modules this validation is functionally correct
as coded.

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Report request | WREPYM/WREP1/WREP2/MTRNUM + member | the panel is a form for this object |
| Selected school | WRKDLC record (store number) | 0 rows in all-schools mode |
| User school entitlement | TBLSTR rows + SGM527 | membership AND authority |
| Schedule | WWRUND/WRUNTM | optional; maps to SCDDATE/SCDTIME |
| Adjustment listing | produced by SPM123JQ | out of staged scope |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| WRKDLC | PF (multi-member, keyed by store no) | OVRDBF + UF (add, keyed) | pending-job school records; layout in 12.3 |
| TBLSTR | PF (staged; family user-school candidate list) | IF, keyed CHAIN (SST632 reads full) | school rows with names |
| MENUPRF | PF | IF, keyed CHAIN by user id | user master (internal no MENUSR) |
| MENUCTL | PF | IF, CHAIN rec 1 (UC mark) | caption lines CTLCTR/CTLSCR |
| OPTIONS | PF | via MENU16 only | option 8228 job queue |
| SCHUAL | PF | indirectly (SGM527; direct chain in SST632 is change-marked out) | school authority |
| SPM122FM | DSPF | EXFMT | screen |

### 12.2 Key relationships

See section 9A (embedded ERD): MENUPRF.MENUSR drives the school checks; the
WRKDLC member name links this program to SPM123JQ; OPTIONS(8228) supplies the
job queue.

### 12.3 WRKDLC record layout (staged DDS)

| Field | Pos | Len | Type | Use here |
|---|---|---|---|---|
| WTCO | 1 | 2 | char | company (unused by this module) |
| WTYRP | 3 | 1 | char | report flag area (legacy; unused) |
| WTRTP | 4 | 4 | char | report type (unused) |
| WTTYP | 8 | 5 | char | type (unused) |
| WTHDP | 13 | 1 | char | heading flag (unused) |
| WTSHP | 14 | 1 | char | ship flag (unused) |
| WTSTYP | 15 | 1 | char | statement type (unused) |
| WTCLS | 16 | 6 | char | class group (unused) |
| WTSRC | 22 | 1 | char | source flag (unused) |
| WTTTL | 23 | 1 | char | title flag (unused) |
| WTCLS2 | 24 | 6 | char | class group 2 (unused) |
| WTCTRF | 30 | 1 | char | control flag (unused) |
| WTINS | 31 | 1 | char | insurance flag (unused) |
| WTQPA | 32 | 1 | char | QPA flag (unused) |
| WTTPRL | 33 | 1 | char | price-level flag (unused) |
| WTHKNO | 34 | 8 | num | work key (unused) |
| WTSTRN | 42 | 10 | char | store name (unused here) |
| WTREMP | 52 | 1 | char | employee flag (unused) |
| WTQPA2 | 53 | 1 | char | QPA2 flag (unused) |
| WTCLAS | 54 | 1 | char | class flag (unused) |
| WTCLSC | 55 | 2 | char | class scope (unused) |
| WTAGEG | 57 | 1 | char | agent flag (unused) |
| WTGVTY | 58 | 1 | char | gravity flag (unused) |
| WTSCHS | 59 | 1 | char | school-scope flag (unused) |
| WTSCLP | 60 | 1 | char | school flag (unused) |
| WTSHNO | 61 | 1 | char | show-no flag (unused) |
| WTREMI | 62 | 1 | char | remit flag (unused) |
| WTBAN | 63 | 1 | char | banner flag (unused) |
| WTSHFL | 64 | 1 | char | shell flag (unused) |
| WTSHSL | 65 | 1 | char | shell-select flag (unused) |
| WTRENT | 66 | 1 | char | rent flag (unused) |
| WTPRT | 67 | 1 | char | print flag (unused) |
| WTTRN | 68 | 1 | char | transfer flag (unused) |
| WTTR2 | 69 | 1 | char | transfer2 flag (unused) |
| WTSCHL | 70 | 1 | char | school flag (unused) |
| WTCLAS2 | 71 | 1 | char | class flag 2 (unused) |
| STRNUM | 72 | 3 | num | THE field in use: selected school number |
| STRDES | 75 | 40 | char | school description (family pattern) |

Only STRNUM is maintained by SPM122/SST632 in this module; the remaining fields
exist because WRKDLC is shared by a family of report controllers (source
comment in SST632: "WRKDLC - only store field is used. Don
others. STRDES is for some modules" -- which modules is "Unable to determine
from source code." here).

### 12.4 Other key layouts (abridged, staged DDS)

- TBLSTR: TBCO(2), STRNUM(3S0), STRDES(40), STOWNM(30), CTRY(3), RGHF(2),
  SCHTRN(1), FAXNO(20), TAXINV(1), SCHTBL(1), PRFTP(1), SCDATE(8S0), SCSTYP(1),
  SSTAXD(10). Note: SPM122 chains it keyed by (INUSR#, STRNUM) while SST632
  reads it full and chains TBLSTX -- the user-filtering mechanism for the
  single-school path is not visible in the staged DDS; "Unable to determine
  from source code." (likely an SQL view / rotation outside this module).
- MENUPRF: MENUSE(10), MENUID(10), MENUNM(60), MENULG(1), MENUSM(1), MENEML(50),
  MENUSR(5S0) -- MENUSR is the internal user number.
- MENUCTL: CTLTYP(1), CTOPT(10S0), CTTTL1(40), CTTTL2(40) -- record 1 fills the
  CTLCTR/CTLSCR screen captions.

## 13. Data Flow

1. Job SDS USERID -> MENUPRF -> INUSR# (internal user number).
2. MENUCTL rec 1 -> CTLCTR/CTLSCR caption lines.
3. Panel fields -> validation chain (BR-05..BR-10); failures stay on the panel.
4. TBLSTR (key INUSR#+school, or full read in SST632) -> school candidates;
   SGM527 -> Y/N; picked schools -> WRKDLC member (store number).
5. Accept: (month, flags, mode, member name) -> SBMJOB SPM123JQ with optional
   SCDDATE/SCDTIME; queue from OPTIONS 8228 via MENU16.
6. Cancel: ZAPMBR deletes the member.

## 14. User Interface Analysis

SCRN1 (24x80 *DS3, KEEP, BLINK, MSGLOC(24), PRINT keyword) is a classic green-
screen form:

- Row 1: "SPM122", caption CTLCTR (RI, white), Date: + SCDATE (with century,
  EDTWRD); row 2 clock TIME.
- Row 2 col 20: TITLE = TTL,1 "Studio UI Adj To SI Listings" (RI).
- Row 5: "School........:" WTRNUM (3S0, EDTCDE(Z), TRQ, UL when not
  multi-selected; hidden and protected under indicator 22) + WTRNAM (PNK,
  underline attribute N22).
- Row 7: "Report Month..:" WREPYM (6S0, TRQ, UL, EDTCDE(4)) + "(YYYYMM)". The
  on-screen unit matches the ERR,9/ERR,10 messages (the DSC/INIT caption text
  "(YYYYYY)" seen in the E-list DSC line 352 is superseded for this field by
  the literal on the form).
- Rows 10-12: "Report(s) Include" + "(X)": WREP1 / WREP2 with green texts
  "1. Details by School,Student/Payer#" and "2. Summary By School".
- Rows 15/17: Run at Date WWRUND (8S0, EDTWRD DD/MM/YYYY) and Run at Time
  WRUNTM (6S0, EDTWRD HH:MM:SS) with unit captions.
- Row 21: ERROR (60A, blink, HI). Row 22: CTLSCR footer (MENUCTL).
- Row 23: Cmd 01 = Return, Cmd 02 = Multi School, Cmd 07 = Accept Selections.
- CF01, CF02, CF07 enabled (no CF03/CF12: F1 is the only exit key). PRINT
  keyword allows operator screen-copy; CHGINPDFT(CS).
- Error prompting: guarded fields carry DSPATR(RI)+DSPATR(PC) under their error
  indicators (21/22/23/27/31/32); the cursor position-cancels on the failed
  field.
- Leftover record text "Event performance reporting selection screen" (see 23.5).

## 15. Reports

This program produces no direct report. The two business reports ("Details by
School,Student/Payer#" and "Summary By School") are produced by SPM123JQ; their
print-file names and layouts are "Unable to determine from source code."

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SPM123JQ (job SDO_UICI) | SBMJOB | month char(6), report flags x2, mode flag, member name; schedule optional |
| SST632 | CALL | in/out STRSEL (Y when any selection); clears + fills the WRKDLC member |
| SGM527 | CALL | INUSR#, school no -> OUTCDA Y/N |
| SGM525 | CALL | date (8, DMY) -> error flag |
| DAT505 | CALL | 8-digit date -> century + 6-digit date |
| IDATE | CALL | 6-digit date + format -> error flag |
| DAT506 | CALL | date -> error flag + 34-char message |
| DAT507 | CALL | date + from/to format -> converted date |
| DATGET / DATCHG / DATE10 | CALL | system-date services (DATGET/DATCHG staged copies are stubs: internals "Unable to determine from source code.") |
| MENU16 | CALL (CLP) | option 8228 -> values incl. job-queue name |
| MSGJOBQ | CALL (CLP) | job-submitted confirmation for SDO_UICI |
| MBRGET / ADDMBR / ZAPMBR | CALL (CLP) | member allocate / add / delete |

## 17. Error Handling

- All validation failures place a message in the 60-char ERROR line (row 21,
  blinking) and highlight/position-cursor the offending field (ind 21/23/27/31/
  32); the panel re-displays (GOTO START). Indicators 21/23 and 25-32 reset
  every pass (MOVEA trick); 22 and 27 persist until their path changes them.
- Utility texts (DAT506 34-char message) are copied into ERROR verbatim.
- No message-file usage; all texts are the in-program ERR E-list (section 10 of
  the embedded wiki lists all 11 plus the dead ERR,4).
- The staged CLP has no monitor: an SBMJOB failure or any escape after member
  creation surfaces on the controller job and can leave an orphan WRKDLC member
  (no cleanup on that path -- see 23.4).

## 18. Security

- Entry: no program-level authorization call (no SGM580/GETUSR) -- deviation
  from the documented family standard (compare S651/SPM798). Effective gate =
  menu presentation + object authority on SPM122/SPM122CL/SPM122FM/WRKDLC.
- School level: TBLSTR membership + SGM527 Y/N for every entered or picked
  school; SST632 applies the same SGM527 check before a school can be picked.
- All-schools mode (blank) performs no per-record filtering in this program --
  that duty moves to SPM123JQ (unstaged, unverifiable).
- Identity: USERID from the job SDS; a MENUPRF miss is not reported (user
  number silently 0; see 23.2).
- Direct CALL of SPM122 without its controller bypasses the member override --
  the module is only correct when invoked through SPM122CL.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S661] --> CLP[SPM122CL]
  CLP --> MBR[MBRGET]
  CLP --> ADDM[ADDMBR]
  CLP --> PGM[SPM122]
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
  CLP --> SB[SBMJOB SPM123JQ job SDO_UICI]
  SB -.-> JQ[batch report job NOT STAGED]
  CLP --> MSG[MSGJOBQ]
  CLP --> ZAP[ZAPMBR cancel path only]
```

Figure 3 -- call hierarchy (render separately). The DAT-suite members themselves
call further date utilities (DATGET/DATCHG pattern); those transitive internals
are outside the staged scope.

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S661c [S661 components]
    CLP[SPM122CL]
    PGM[SPM122]
    DSP[SPM122FM]
  end
  PGM --> DSP
  PGM --> WRK[(WRKDLC)]
  PGM --> TBS[(TBLSTR)]
  PGM --> MPR[(MENUPRF)]
  PGM --> MCT[(MENUCTL)]
  CLP --> MBRU[MBRGET ADDMBR ZAPMBR]
  MBRU --> WRK
  PGM --> AUTH[SGM527 over SCHUAL]
  PGM --> PICK[SST632]
  PICK --> WRK
  PICK --> TBS
  CLP --> OPT[(OPTIONS via MENU16)]
  CLP --> JOB[SPM123JQ SDO_UICI]
  JOB -.-> WRK
```

Figure 2 -- component dependency (render separately).

## 21. Logical Architecture

Three-tier OPM pattern of the "menu report controller" family: (1) CLP lifecycle
owner -- allocates the work member, invokes the UI, interprets the return code,
submits the batch job; (2) RPG validation/registration layer -- deliberately
dumb about business data, its job is to certify inputs and persist the school
scope; (3) batch consumer (SPM123JQ, unstaged) -- the actual report engine.
Shared services (SGM527 authority, the DAT/IDATE date suite, the MBR* member
suite, MENU16/MSGJOBQ) are family-wide. Coupling to the batch layer is by
convention only: member name + flag characters, no contract or checks.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded wiki repeats it) | mermaid only |

## 23. Technical Observations

### 23.1 Dead message ERR,4
The ERR E-list defines "Please use X only" (ERR,4), but no calculation ever
moves ERR,4 into ERROR; the V7 test only fires when BOTH checkboxes are not X
(lines 124-129), so a stray character (e.g. Q) passes as if it were a report
flag. Dead message; odd flags reach SPM123JQ unchanged.

### 23.2 Silent MENUPRF miss
CHAIN MENUPRF with *IN97 fallback Z-ADD 0 INUSR# (lines 39-41): unregistered
users get user number 0 and then only ever see "School selected does not exist."
for any school -- a misleading diagnostic for a user-registration problem.

### 23.3 School registration is guarded against duplicates
WRTDTA chains WRKDLC for the school before writing (262-265), and SST632 WRTFLE
chains before write/delete -- no duplicate school rows. CLRFLE in SST632 wipes
the member whenever the picker starts with no prior selection, so re-entering
the picker resets prior picks (BR-05c).

### 23.4 Orphan members on abnormal ends
ZAPMBR runs only on the explicit KA return. An escape after member creation
leaves an empty or partly filled member in WRKDLC; the staged CLP has no
monitor; no stale-member cleanup exists in any staged source for this module.

### 23.5 Copy-paste residue
SCRN1 TEXT says "Event performance reporting selection screen" (DSPF line 16)
-- leftover from another module; harmless, a maintenance smell.

### 23.6 Schedule validation is correct here (family contrast)
Unlike the S652/S656 minute-check defects, SPM122 extracts minutes/seconds via
DIV 100 / Z-ADD into 2-digit fields, which truncates to the true MM/SS values
-- this validation is correct as coded (documented so the family-wide bug
pattern is not mis-attributed here).

### 23.7 Column-7 / change-marker audit
SPM122.RPG (366 lines): 0 column-7 "-" change markers; the "?" characters in
the sequence area (cols 1-6, e.g. lines 1-7, 34, 44, 49...) are IBM change-
marks, NOT column-7 comments -- all lines with a blank column 7 were treated as
ACTIVE code (this is where INIT/CHKSTR/WRTDTA structure came out right after
the initial misread). SPM122FM.DSPF: 184 lines, comment lines are column-7 "*"
or column-7 "-" DDS change markers (lines 12-13, 40, 68, 84 carry "-"/"*" --
the "-" ones are modified-active DDS history, noted here per the project rule).

### 23.8 Menu number and OPTIONS 8228 semantics
The menu option number S661 comes from the module reference, not from the
staged code; nothing in the module proves the menu position. The job queue for
submission is whatever OPTIONS option 8228 holds at runtime.

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SPM122CL | CLP | Available (SCSRC, staged folder) | controller |
| SPM122 | RPG | Available (SCSRC, staged folder) | selection panel |
| SPM122FM | DSPF | Available (SCSRC, staged folder) | screen |
| SPM123JQ | RPG batch | **Not found** (not in staged set) | the report job itself |
| SST632 | RPG | Available (_SUBPROGRAMS) | multi-school picker |
| SST632FM | DSPF | Not found (referenced by SST632) | picker screens |
| SGM527 | RPG | Available (_SUBPROGRAMS) | school authority Y/N |
| SGM525 | RPG | Available (_SUBPROGRAMS) | date format validity |
| DAT505 | RPG | Available (_SUBPROGRAMS) | date century split |
| DAT506 | RPG | Available (_SUBPROGRAMS) | year-range validity + message |
| DAT507 | RPG | Available (_SUBPROGRAMS) | date format conversion |
| IDATE | RPG | Available (_SUBPROGRAMS) | calendar validity |
| DATE10 | RPG | Available (CTLSRC, staged copy) | system date with century |
| DATGET | CLP | Staged 3-line stub -> Not found | system date |
| DATCHG | RPG | Staged stub -> Not found | date conversion |
| MBRGET | RPG | Available (_SUBPROGRAMS) | next member name |
| ADDMBR | CLP | Available (_SUBPROGRAMS) | add work member |
| ZAPMBR | CLP | Available (_SUBPROGRAMS) | delete work member (cancel) |
| MENU16 | RPG | Available (staged copy) | OPTIONS lookup (8228) |
| MSGJOBQ | CLP | Available (_SUBPROGRAMS/MSGJOBQ) | submitted-job confirmation |
| WRKDLC | PF | Available (_SUBPROGRAMS) | pending-job work file |
| TBLSTR | PF | Available (_SUBPROGRAMS) | user-school candidate list |
| MENUPRF | PF | Available (_SUBPROGRAMS) | user master |
| MENUCTL | PF | Available (_SUBPROGRAMS) | menu caption lines |
| OPTIONS | PF | Available (_SUBPROGRAMS) | option values (job queue) |
| SCHUAL | PF | Available (_SUBPROGRAMS; used via SGM527) | authority rows |
| TBLSTX | PF/LF | Not found (referenced by SST632) | extended school table |
| DEV500 | RPG | Available (CTLSRC, staged copy) | not called by this module (listed for family reference) |

No live IBM i search was performed in this offline pass; availability reflects
the staged folders 01_SOURCE_FILE and 01_SOURCE_FILE\_SUBPROGRAMS.

## Appendix B: Source Code Listing

The four staged artifacts of this module are listed verbatim below (non-
printable EBCDIC-derived characters normalized to spaces; trailing blanks
trimmed).

### B.1 SPM122CL.CLP (controller, 75 lines)

```
     /************************************************************* +
        PROGRAM NAME: SPM122CL                                      +
        WRITTEN ON  : 15 Mar 2013                                   +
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

             CALL       PGM(SPM122) PARM(&REPYM &REP1 &REP2 &MTRNUM +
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
             SBMJOB     CMD(CALL PGM(SPM123JQ) PARM(&REPYMC &REP1 +
                          &REP2 &MTRNUM &MBR1)) JOB(SDO_UICI) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       PGM(MSGJOBQ) PARM('SDO_UICI  ')

             GOTO       CMDLBL(END)

 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM123JQ) PARM(&REPYMC  +
                          &REP1 &REP2 &MTRNUM &MBR1))      +
                          JOB(SDO_UICI)   +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SDO_UICI  ')
             GOTO  END

END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
```

### B.2 SPM122.RPG (selection panel, 366 lines)

```
      *****************************************************************
      * PROGRAM     : SPM122
      * WRITTEN ON  : 15 Mar 2013
      * PROGRAMMER  : Janice Tay
      *             :
      *  Date   Name   Description                                    *
      *****************************************************************
     FSPM122FMCF  E                    WORKSTN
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
     C*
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
   Studio UI Adj To SI Listings                             01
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

### B.3 SPM122FM.DSPF (screen, 184 lines)

```
     A*%%TS  SD  20130315  110144  TAYLH       REL-V6R1M0  5761-WDS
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
     A*%%TS  SD  20130315  110144  TAYLH       REL-V6R1M0  5761-WDS
     A                                      TEXT('Event performance reporting s-
     A                                      election screen')
     A                                      KEEP
     A                                      BLINK
     A                                  1  3'SPM122'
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
| Business View v2 + S601-S765 build instructions, batch-7 prompt (col-7 comment rule included) | 2026-12-20 | Generated for S661 from staged sources; ASCII only, no rendered images; mermaid fenced blocks for all figures. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu S661 | SPM122CL | CALL | entry |
| SPM122CL | MBRGET, ADDMBR | CALL | always (member setup) |
| SPM122CL | SPM122 | CALL | always |
| SPM122 | MENUCTL, MENUPRF | file CHAIN | start-up |
| SPM122 | SST632 | CALL | F2 only |
| SST632 | SGM527 | CALL | each candidate school |
| SPM122 | SGM527 | CALL | school entered (CHKSTR) |
| SPM122 | DAT507, SGM525, DAT506 | CALL | report-month validation |
| SPM122 | DAT505, IDATE, DAT506, DATCHG | CALL | schedule validation |
| SPM122 | DATGET, DATE10 | CALL | INIT |
| SPM122CL | MENU16 | CALL | after accept |
| SPM122CL | SPM123JQ | SBMJOB (job SDO_UICI) | after accept, immediate or SCDDATE/SCDTIME |
| SPM122CL | MSGJOBQ | CALL | after submit |
| SPM122CL | ZAPMBR | CALL | cancel (KA) only |


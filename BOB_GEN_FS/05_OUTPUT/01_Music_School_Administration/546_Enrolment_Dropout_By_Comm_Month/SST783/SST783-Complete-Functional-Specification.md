# SST783 -- Enrolment & Dropout By Comm. Month
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | To be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | To be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | To be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.8 |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The Enrolment & Dropout By Comm. Month module (SST783) lets an authorised user select a
commencement-month period (from / to / as-at month), a teacher, school base(s), and
course unit(s), choose up to two reports, and submit a background print job. The batch
driver filters the class master to classes that actually started inside the period,
extracts the class set, counts active and dropout students month by month per teacher
and class, and prints the selected reports.

| Property | Value |
|---|---|
| Module Name | Enrolment & Dropout By Comm. Month |
| Primary Program | SST783 |
| Controller | SST783CL |
| Screen File | SST783FM (SCRN1) |
| Batch Driver | SST784JQ |
| Batch Aggregation | SST784 |
| Batch Job Name | RET_DRP |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

### 1.1 Source Files Analyzed

| File | Lines (staged) | Staged Path |
|---|---|---|
| SST783CL.CLP | 103 | 01_SOURCE_FILE\SST783_Enrolment_Dropout_By_Comm_Month\SST783CL.CLP |
| SST783.RPG | 602 | 01_SOURCE_FILE\SST783_Enrolment_Dropout_By_Comm_Month\SST783.RPG |
| SST783FM.DSPF | 140 | 01_SOURCE_FILE\SST783_Enrolment_Dropout_By_Comm_Month\SST783FM.DSPF |
| SST784.RPG | 456 | 01_SOURCE_FILE\SST783_Enrolment_Dropout_By_Comm_Month\SST784.RPG |
| SST784JQ.CLP | 112 | 01_SOURCE_FILE\SST783_Enrolment_Dropout_By_Comm_Month\SST784JQ.CLP |

Not staged (referenced by the above): SST791 (class extraction), SST785, SST786 (print
programs), SST785RP, SST785R2, SST786RP (printer files).

### 1.2 Scope

**In scope:** the selection screen and its validations; the controller's member
allocation and job submission; the batch driver's filtering, extraction call,
aggregation, printing, and cleanup; the monthly counting rules of SST784.

**Out of scope:** the report layouts (SST785/SST786 not staged); the extraction detail
(SST791 not staged); maintenance of the underlying master data; the related modules
Enrolment & Dropout By Active Month (SST787) and Dropout Report (SST972).

---

## 2. Program Overview

### 2.1 SST783CL -- CL Controller

OPM CL program, 103 lines staged. Responsibilities:

- No authentication call (no SGM580/GETUSR in the staged source).
- Obtain a work-file member name (MBRGET) and create members in WRKDPT and WRKDLC
  (ADDMBR); override both files to the member.
- Call SST783, passing the member name; receive a cancel code (CANCOD).
- On "CANCEL": zero the two members (ZAPMBR) and remove overrides (DLTOVR *ALL), end.
- On "ACCEPT": look up menu control option 9322 (CTLQS + MENU16) to obtain the print
  job queue (&RUNQ); SBMJOB CALL SST784JQ under job name RET_DRP, optionally scheduled
  with the run-at date/time; raise a job message via MSGJOBQ ("Ret_Drp"); remove
  overrides and end.

### 2.2 SST783 -- Selection Screen RPG

OPM fixed-format RPG, 602 lines staged. Single display file record SCRN1 (24 x 80,
MSGLOC 24). Responsibilities:

- Resolve the signed-in user profile to an internal user number (MENUPRF); read the
  system control record (MENUCTL) for header/footer; default the Report Month As At to
  the current month.
- Command keys: Cmd01 Return (cancel), Cmd02 Multi School (SST632), Cmd04 Multi Course
  Unit (SST633), Cmd07 Accept Selections.
- Validation chain on Enter (school, course unit, teacher, three months, report
  boxes, optional run-at date/time).
- On success write the selection sets to WRKDLC (schools) and WRKDPT (course units)
  and return "ACCEPT".

### 2.3 SST783FM -- Display File

One record format (SCRN1): header, six search fields (school base, course unit,
teacher #, commencement month from/to, report month as at), two report checkboxes,
optional run-at date/time, one error line (row 21, red), command-key help lines
(23/24). See section 14.

### 2.4 SST784 -- Batch Aggregation RPG

OPM fixed-format RPG, 456 lines staged. Reads the extracted class set (WRKDBT) and,
for each class and each month from the From month through the As At month, counts
active students (enrolment span covering the month) and dropout students (enrolment
ending in the previous month's window), attributes each month to a teacher from
SGMCLJL1 effective dates, and writes one row per school/class/teacher into WRKSSN
(monthly active counts in columns 1-15, monthly dropout counts in columns 21-35).
Subroutines include GETCLS (class fetch), GETCL2 (second class pass), WRTSSN (count
row write), STREND (window computation), MOVVAL (column placement by month index).

### 2.5 SST784JQ -- Batch Job Driver

OPM CL program, 112 lines staged. Responsibilities:

- Convert the three YYYYMM months to date windows (From = YYYYMM01, To = YYYYMM31,
  As At = YYYYMM31).
- Override SGMCLS and OPNQRYF with a selection on the class actual start date
  (SCLASD between the From and To dates).
- Create the batch members (WRKDBT, WRKSSN, WRKSSNL2 logical) via MBRGET/ADDMBR/
  ADDLFMBR and override them.
- Clear WRKDBT (CLRPFM) and call SST791 with the teacher number to extract the class
  set; remove the SGMCLS override and close files.
- If report 1 selected: OPNQRYF sorted view of WRKSSN (school, teacher, commencement
  month, course name, course unit name, store, class number), OVRPRTF SST785RP and
  SST785R2 (180 lines, 12 CPI), CALL SST785.
- If report 2 selected: OPNQRYF sorted view (school, teacher, course base, course
  name -- course name key listed twice), OVRPRTF SST786RP (180 lines, 12 CPI), CALL
  SST786.
- End: DLTOVR *ALL and ZAPMBR on all five work members.

---

## 3. Functional Specification

### 3.1 SST783CL -- Member Allocation and Program Launch

1. PGM begins; no authentication step.
2. MBRGET returns a work-file member name (&MBR1).
3. ADDMBR creates &MBR1 in WRKDPT and in WRKDLC; OVRDBF overrides both files to the
   member.
4. CALL SST783 with &MBR1; SST783 returns a two-character cancel code (&CANCOD).

### 3.2 SST783 -- Mainline Initialisation

1. OPEN/CHAIN MENUCTL (key 1): load header (CTLCTR) and footer (CTLSCR) text.
2. CHAIN MENUPRF by the signed-in user profile; not found -> internal user number 0.
3. DATE10/DATGET give the current date; the Report Month As At (WASYM) defaults to
   the current YYYYMM.
4. DSPF SCRN1 opens in a KEEP/BLINK work-station loop.

### 3.3 SST783 -- SCRN1 Command Key Routing

| Key | Action |
|---|---|
| Cmd01 (Return) | Set cancel code "CANCEL", end (controller path 3.1 cleanup) |
| Cmd02 (Multi School) | CALL SST632; on multi-select return, clear the single school field, show "Multi-selected", write-protect (indicators 22/24) |
| Cmd04 (Multi Course Unit) | CALL SST633; same pattern for the course unit field |
| Cmd07 (Accept Selections) | After the full validation chain passes: run the selection write (WRTDTA), set cancel code "ACCEPT", end |
| Enter | Full validation chain; on failure redisplay with error + highlight; on success with Cmd07 not pressed, redisplay |

### 3.4 SST783 -- Enter Validation Chain

Executed in order; first failure aborts to the error line:

1. School Base: if not multi-selected and entered, CHAIN TBLSTR; not found -> ERR,1,
   highlight indicator 21. (The per-school authority check SGM527/SCHUAL is present
   but commented out -- see section 23.)
2. Course Unit: if not multi-selected and entered, CHAIN SGMCCUL1 by the 8-character
   name; not found -> ERR,2, indicator 23; found -> description resolved (WGUDSC).
3. Teacher #: if entered, CHAIN STCMST; not found -> ERR,20, indicator 29; found ->
   CALL ARR004 to build the full name (WTCNAM).
4. Commencement Month From: blank -> ERR,9; convert first day with DAT507; SGM525
   calendar check -> ERR,10; DAT506 year range (its own message).
5. Commencement Month To: blank -> ERR,16; SGM525 -> ERR,17; DAT506; To < From ->
   ERR,18.
6. Report Month As At: blank -> ERR,11; SGM525 -> ERR,12; DAT506; As At <= From ->
   ERR,13; As At < To -> ERR,19; (As At - From) > 12 -> ERR,14 (message text reads
   "13 months").
7. Report boxes: neither WREP1 nor WREP2 is 'X' -> ERR,3, indicator 28 on both.
8. Run at Date/Time (when either is present): date validity (DAT505/IDATE/DAT506),
   not later than today (ERR,6), time range 00:00:00..23:59:59 and not before now
   when date is today (ERR,7/ERR,8). DSPF indicators 31/32 couple the two fields.

### 3.5 SST783 -- Selection Write (WRTDTA) and Accept

On a fully valid Cmd07:

- School set into WRKDLC: the single keyed school; or, when no school is keyed, the
  looped School Master set (the authority gate inside that loop is commented out --
  see section 23).
- Course unit set into WRKDPT: the single keyed course unit (resolved through the
  course unit master); or, when blank, every record of the course unit file.
- Cancel code "ACCEPT" returned; GOTO ENDPGM.

### 3.6 SST783CL -- Job Submission Chain (on "ACCEPT")

1. CTLQS against menu control option 9322; MENU16 resolves the print job queue name
   into &RUNQ.
2. SBMJOB: CALL SST784JQ, JOB(RET_DRP), JOBQ(&RUNQ). If a run-at date/time was keyed:
   SCDDATE/SCDTIME schedule the job; otherwise it starts immediately.
3. MSGJOBQ raises a message for the job with display text "Ret_Drp".
4. DLTOVR *ALL; PGM ENDPGM.

### 3.7 SST784JQ -- Batch Driver Mainline

1. Convert &FRYM/&TOYM/&ASAT to &FRDATE (YYYYMM01), &TODATE (YYYYMM31),
   &ASDATE (YYYYMM31); build &SELCON:
   `(SCLASD *GE &FRDATE) *AND (SCLASD *LE &TODATE)`.
2. OVRDBF SGMCLS; OPNQRYF on the filtered file.
3. MBRGET/ADDMBR/ADDLFMBR create &MBR1 in WRKDBT, WRKSSN, and the logical WRKSSNL2;
   override all.
4. CLRPFM WRKDBT; CALL SST791 PARM(&TCHNC) (teacher number); DLTOVR SGMCLS; CLOF the
   query file.
5. If &REP1 = 'X': OPNQRYF over WRKSSN KEYFLD(SSNSCT)(SSNTCH)(SSNCMM)(SSNCSM)
   (SSNUSM)(SSNSTR)(SSNCLN); OVRPRTF SST785RP and SST785R2, PAGESIZE(*N 180),
   CPI(12); CALL SST785 with the three months.
6. If &REP2 = 'X': OPNQRYF KEYFLD(SSNSCT)(SSNTCH)(SSNBNM)(SSNCSM)(SSNCSM); OVRPRTF
   SST786RP (180 lines, 12 CPI); CALL SST786.
7. END: DLTOVR *ALL; ZAPMBR WRKSSNL2, WRKSSN, WRKDBT, WRKDLC, WRKDPT.

### 3.8 SST784 -- Monthly Aggregation

For each class in WRKDBT:

1. GETCLS fetches the class; a class whose actual end month is before the From month
   is skipped; open-ended classes (end month 0) are included.
2. For month N from the From month through the As At month:
   - active window: day 1..day 31 of month N;
   - dropout window: day 1..day 15 of month N-1 (the From month uses a window derived
     from the class end month);
   - read SSTMTML2 by class number; a student record counts as DROPOUT for month N
     when its end month falls in the dropout window and its start is non-zero and on
     or after the class start; it counts as ACTIVE for month N when its
     start..end span covers the active window (zero end treated as 99999999);
     records where start equals end are skipped;
   - teacher attribution: GETCL2 resolves the SGMCLJL1 assignment effective around
     the 15th of month N; the teacher-number filter and the school filter (WRKDLC)
     apply;
   - MOVVAL places the active count in WRKSSN column N and the dropout count in
     column 10+N (active SSN001..SSN015, dropout SSN011..SSN025 pattern per the
     staged column logic -- 15 fixed columns);
   - WRTSSN writes the row (school, class, teacher, commencement month, course name,
     course unit name, store + count columns) into WRKSSN.

The exact column mapping and window edge behaviour are as staged in SST784.RPG
(lines 44-148 main loop, 359-387 STREND, 156-195 GETCLS, 199-236 GETCL2, 240-288
WRTSSN, 392-454 MOVVAL).

---

## 4. Logical Application Structure

```
SST783CL (CL controller)
 |-- MBRGET             Work-file member name
 |-- ADDMBR             Create WRKDPT / WRKDLC members
 |-- OVRDBF             Override WRKDPT / WRKDLC to the member
 |-- SST783             Selection screen (returns cancel code + member name)
 |-- [only on ACCEPT]
 |    |-- CTLQS / MENU16   Resolve print job queue (option 9322)
 |    |-- SBMJOB           Submit SST784JQ as job RET_DRP (optionally scheduled)
 |    |-- MSGJOBQ          Job message "Ret_Drp"
 |-- [on CANCEL]
 |    |-- ZAPMBR WRKDLC / WRKDPT
 |-- END: DLTOVR *ALL

SST784JQ (batch driver, submitted job)
 |-- OVRDBF / OPNQRYF   Filter SGMCLS by class actual start date window
 |-- MBRGET / ADDMBR / ADDLFMBR   Create WRKDBT / WRKSSN / WRKSSNL2 members
 |-- CLRPFM WRKDBT
 |-- SST791             Extract class set into WRKDBT (teacher parm)   [Not staged]
 |-- [REP1] OPNQRYF sort view; OVRPRTF SST785RP + SST785R2; CALL SST785  [Not staged]
 |-- [REP2] OPNQRYF sort view; OVRPRTF SST786RP; CALL SST786            [Not staged]
 |-- END: DLTOVR *ALL; ZAPMBR x5

SST783 internals
 |-- SCRN1              Selection screen (single record, KEEP/BLINK)
 |-- Cmd01              Cancel
 |-- Cmd02              Multi school (SST632)
 |-- Cmd04              Multi course unit (SST633)
 |-- Cmd07              Accept -> WRTDTA -> "ACCEPT"
 |-- Enter              Validation chain
 |-- Validation references
 |    |-- TBLSTR        School master (existence)
 |    |-- SGMCCUL1      Course unit lookup (existence + description)
 |    |-- STCMST        Teacher master (existence + name parts)
 |    |-- ARR004        Teacher full name
 |    |-- SGM525 / DAT506 / DAT507   Month validity / year range / conversion
 |    |-- DATE10 / DATGET / DATCHG   Current date handling
 |    |-- DAT505 / IDATE             Run-at date validity
 |    |-- SGM527 / SCHUAL            School authority (COMMENTED OUT)
 |-- WRTDTA             Write school set (WRKDLC) and course set (WRKDPT)

SST784 internals
 |-- WRKDBT             Extracted classes (input)
 |-- SSTMTML2           Student class movement (counts)
 |-- SGMCLJL1           Class-teacher assignment (attribution)
 |-- SGMCCU / SGMCCT    Course unit / course code (row fields)
 |-- WRKSSN             Aggregation output
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects the module; SST783CL allocates per-run members (WRKDPT, WRKDLC)
   and opens the selection screen.
2. The user narrows the selection (school via Cmd02 or single value, course unit via
   Cmd04 or single value, teacher #, three months, report checkboxes, optional
   run-at date-time). Every Enter re-runs the full validation chain.
3. Cmd07 (Accept) writes the selection sets to WRKDLC/WRKDPT and returns "ACCEPT";
   the controller resolves the job queue (menu option 9322) and submits SST784JQ as
   RET_DRP (immediately or scheduled).
4. In batch, the driver filters the class master by commencement month window,
   extracts the class set (SST791), aggregates monthly active/dropout counts per
   teacher and class (SST784), prints the selected reports, and cleans up all
   members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Enrolment and Dropout By Comm. Month] --> B[SST783CL: obtain member name, create WRKDPT/WRKDLC members, override, call SST783]
    B --> C[SST783: resolve user number, default As At month to current month, open SCRN1]
    C --> D{User action}
    D -- Cmd01 Return --> E[Cancel: controller zeroes members, removes overrides, ends]
    D -- Cmd02 Multi School --> F[SST632 multi-school selection] --> C
    D -- Cmd04 Multi Course Unit --> G[SST633 multi-course selection] --> C
    D -- Enter or Cmd07 --> H{School exists, course unit exists, teacher valid?}
    H -- no --> I[Error line shown, field highlighted, redisplay] --> C
    H -- yes --> J{Months valid, ordered, span within limit?}
    J -- no --> I
    J -- yes --> K{At least one report marked X?}
    K -- no --> I
    K -- yes --> L{Run at date/time valid, not in future?}
    L -- no --> I
    L -- yes --> M[Write selections to WRKDLC and WRKDPT, return ACCEPT]
    M --> N[Controller: look up job queue via MENU16 option 9322]
    N --> O{Run at date entered?}
    O -- yes --> P[SBMJOB SST784JQ scheduled at given date/time]
    O -- no --> Q[SBMJOB SST784JQ immediately, job name RET_DRP]
    P --> R[SST784JQ: create batch members, filter SGMCLS by commencement month window]
    Q --> R
    R --> S[CALL SST791 to extract classes to WRKDBT]
    S --> T[CALL SST784: count active and dropout per month per teacher/class into WRKSSN]
    T --> U{Report 1 selected?}
    U -- yes --> V[Print SST785 via SST785RP/SST785R2, 180 lines, 12 CPI]
    U -- no --> W{Report 2 selected?}
    V --> W
    W -- yes --> X[Print SST786 via SST786RP, 180 lines, 12 CPI]
    W -- no --> Y[Cleanup: remove overrides, zero all work members]
    X --> Y
```

---

## 6. Decision Logic

### 6.1 Single vs Multi Selection

Each of school base and course unit has two modes: a single keyed value (validated
and used directly) or a multi-selection via SST632/SST633 (field cleared, shown as
"Multi-selected", write-protected; the set lives in the per-run work files). The
multi-selection flag gates both the validation and the WRTDTA write branch.

### 6.2 All-Schools vs Keyed-School

When no school is keyed at all, WRTDTA loops the School Master instead of writing one
record. The intended per-school authority gate in that loop (SCHUAL chain + SGM527)
is commented out; the surviving output-flag test (OUTCDA = 'Y') is no longer set by
any active code, so the effective school set of an all-schools run is Unable to
determine from source code.

### 6.3 Month Span Decision

Three months interact: From <= To, As At > From, As At >= To, and (As At - From)
<= 12. The on-screen message for the last reads "13 months" while the enforced limit
is a difference greater than 12 -- a text/behaviour mismatch (see section 23).

### 6.4 Report Mix

Report printing is independent per checkbox: report 1 and report 2 can each be
skipped, run alone, or run together. Both read the same WRKSSN member through
different sorted views of WRKSSNL2.

### 6.5 Immediate vs Scheduled Submission

The presence of a Run at Date (with its time) switches SBMJOB from immediate to
SCDDATE/SCDTIME-scheduled. Both paths use the same job name (RET_DRP) and queue.

### 6.6 Batch Counting Windows

Per class per month N: active = enrolment span covering day 1..31 of month N (open
end = 99999999); dropout = enrolment ending in day 1..15 of month N-1, with a
non-zero start on/after the class start. The From month's dropout window is derived
from the class end month. Classes ending before the From month are excluded.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Screen open | SCRN1 displayed, As At defaulted | Program start | Any user action |
| Multi-school mode | School field write-protected, set in work file | SST632 returns multi-select | Return to menu |
| Multi-course mode | Course unit field write-protected, set in work file | SST633 returns multi-select | Return to menu |
| Validation failure | Error line set, field highlighted | Any failed Enter check | Next user action |
| Selection written | WRKDLC/WRKDPT populated, status "ACCEPT" | Valid Cmd07 | Controller submission |
| Cancelled | Status "CANCEL", no job | Cmd01 | Controller cleanup |
| Job running (batch) | RET_DRP executing SST784JQ | SBMJOB | Job completion + cleanup |

---

## 8. Business Rules

The full Business Rules content of the companion document
(SST783-Business-Rules-Wiki.md, section "4. Business Rules") is embedded below.
Rules are numbered BR-001 through BR-021; each carries its Source evidence line.
## 4. Business Rules

### BR-001: No CLP-level Authorization Program Is Called

**Rule:** The staged controller (SST783CL) performs no SGM580 or GETUSR authorization
call. Access to the module is enforced by the calling menu and IBM i object authority.
The screen program additionally resolves the signed-in user profile to an internal user
number (MENUPRF) used for school/course authority checks, and reads the system control
record (MENUCTL) for the screen header/footer.

Source: SST783CL.CLP (no RTVUSRPRF/SGM580/GETUSR statements); SST783.RPG lines 45-52
(OPEN/CHAIN MENUCTL, CHAIN MENUPRF by USERID, not found -> internal user number 0).

### BR-002: A Per-Run Work-File Member Is Allocated Upfront

**Rule:** Before the screen opens, the controller obtains a member name (MBRGET) and
creates members in the work files WRKDPT and WRKDLC, then overrides both files to that
member. The same member name is passed to the batch driver, which additionally creates
members in WRKDBT, WRKSSN, and WRKSSNL2 (logical over WRKSSN) for its own extraction.
On cancel (Cmd01 path), the controller zeroes the WRKDLC/WRKDPT members; on any exit,
all file overrides are removed. The batch driver zeroes its own members at the end.

Source: SST783CL.CLP lines 52-56, 99-102; SST784JQ.CLP lines 41-48, 105-110.

### BR-003: Multi-School and Multi-Course-Unit Selection Are Supported

**Rule:** Cmd02 (Multi School) opens the school multi-selection program SST632; Cmd04
(Multi Course Unit) opens the course unit multi-selection program SST633. When either
returns "multi-selected" (flag 'Y'), the single-value field is cleared and shown as
write-protected with a "Multi-selected" indication; the selections are held by those
programs in the per-run work files. If the user returns without a multi-selection, the
screen keeps a single school number / single course unit name (or blank = all).

Source: SST783.RPG lines 67-96 (Cmd02/Cmd04 handlers, DSC,3 "Multi-selected" display,
SETON 22/24 write-protect); SST632/SST633 staged in 01_SOURCE_FILE\_SUBPROGRAMS.

### BR-004: Single School Entered Must Exist

**Rule:** When a single school base number is entered (not multi-selected), it must exist
in the School Master (TBLSTR); the school name is then displayed. If it does not exist,
"School base selected does not exist." is shown and the field is highlighted. The
per-school authority sub-check (SGM527 / SCHUAL) that would reject a school the user is
not authorised for is present in the source but COMMENTED OUT (see BR-006).

Source: SST783.RPG subroutine CHKSTR lines 480-514 (WTRNUM CHAIN TBLSTR; not found ->
ERR,1, indicator 21; SGM527 block commented out with '-').

### BR-005: Single Course Unit Entered Must Exist

**Rule:** When a single course unit is entered (not multi-selected), it must exist in the
course unit lookup (SGMCCUL1 keyed by the 8-character course unit name); the display
string is then filled from the master. If it does not exist, "Course unit selected does
not exist." is shown and the field is highlighted.

Source: SST783.RPG subroutine CHKCRU lines 518-532 (WGUSNM CHAIN SGMCCUL1; not found ->
ERR,2, indicator 23; found -> WGUDSC = SGUDSC).

### BR-006: School Authority Filtering for "All Schools" Is Commented Out

**Rule:** When no school is keyed (run for all schools), the program loops the School
Master and is supposed to write only the schools the signed-in user is authorised for
(into WRKDLC). In the staged source the authority check (SCHUAL chain and SGM527 call,
added 24 Feb 2012 per the change header) is commented out; the remaining code tests an
output flag (OUTCDA = 'Y') that is no longer set by any active code, so the actual set of
schools written for an all-schools run cannot be proven from the staged source.

**Business Impact:** The effective school scope of an all-schools run in production
depends on data/initialisation behaviour that the staged source does not establish.
Unable to determine from source code.

Source: SST783.RPG subroutine WRTDTA lines 401-437 (SETLL/READ TBLSTR loop; CHAIN
SCHUAL and CALL SGM527 lines commented out; OUTCDA IFEQ 'Y' gate on the write); change
header lines 9-10 (240212 "Include check for sales team/staff file for user access
stores"); F-spec line 17 (*SCHUAL file spec commented out).

### BR-007: Teacher # Is Optional but Must Exist in the Teacher Master

**Rule:** When a teacher number is entered, it must exist in the Teacher Master
(STCMST); the teacher's full name is then resolved (ARR004) and displayed. If it does
not exist, "Teacher # is not valid." is shown and the field is highlighted. When no
teacher is entered, the reports cover all teachers.

Source: SST783.RPG lines 101-116 (WTCNUM CHAIN STCMST; not found -> ERR,20, indicator
29; found -> CALL ARR004 with STFNAM/STLNAM/STONAM into WTCNAM).

### BR-008: Commencement Month From Is Mandatory and Validated

**Rule:** The Commencement Month From field (YYYYMM) must not be blank. Its first day is
converted to a full date and validated as a real calendar month (SGM525: "must be in
YYYYMM format") and as a year inside the allowed range (DAT506: its own message).
Failures highlight the From field.

Source: SST783.RPG lines 118-155 (WFRYM IFEQ *ZERO -> ERR,9; DAT507 YMD->DMY; SGM525 ->
ERR,10; DAT506 -> indicator 25).

### BR-009: Commencement Month To Is Mandatory, Validated, and Must Be >= From

**Rule:** The Commencement Month To field (YYYYMM) must not be blank, must be a valid
calendar month in the allowed year range (same utilities as From), and must be greater
than or equal to the From month ("Commencement month to must be >=Commencement month
from.").

Source: SST783.RPG lines 157-200 (WTOYM IFEQ *ZERO -> ERR,16; SGM525 -> ERR,17; DAT506;
WTOYM IFLT WFRYM -> ERR,18).

### BR-010: Report Month As At Is Mandatory and Bounded by the Period

**Rule:** The Report Month As At field (YYYYMM, defaulted to the current month at
initialisation) must not be blank, must be a valid calendar month in the allowed year
range, must be strictly greater than the From month, must be greater than or equal to
the To month, and the difference between As At and From must not be greater than 12
(the on-screen message reads "Months difference must not be greater than 13 months.").

Source: SST783.RPG INIT lines 566-572 (SCDATE -> SYSDAT/100 -> WASYM default);
validation lines 202-261 (WASYM checks: ERR,11/12 format, ERR,13 vs From, ERR,19 vs To,
WMDIFF > 12 -> ERR,14).

### BR-011: At Least One Report Must Be Selected and Only 'X' Is a Valid Mark

**Rule:** Report checkboxes 1 and 2 each accept only 'X' (selected) or blank. At least
one must be 'X'; otherwise "At least one report must be selected. Please use 'X' only"
is shown and both boxes are highlighted.

Source: SST783.RPG lines 264-272 (WREP1 IFNE 'X' AND WREP2 ANDNE 'X' -> SETON 28,
ERROR = ERR,3); DSPF WREP1/WREP2 fields with indicator 28 highlight.

### BR-012: Optional Run-at Date and Time Validate as a Past-or-Now Instant

**Rule:** The Run at Date (DD/MM/YYYY, 8-digit) and Run at Time (HH:MM:SS, 6-digit) are
both optional but must be given together. When given: the date must be a valid system
date (DAT505 century handling, IDATE format check, DAT506 year-range check) and must not
be later than the current system date; the time must be non-zero, within 00:00:00..
23:59:59, with minutes and seconds not above 59; and if the date is today, the time
must not be earlier than the current system time. The DSPF only allows a zero Run at
Time when the Run at Date is blank (and vice versa) via its error messages 7/8.

Source: SST783.RPG lines 279-385 (run date/time validation block, tags SKIP and
indicators 31/32); DSPF WWRUND/WRUNTM indicators 31/32.

### BR-013: Accepting Writes the Selections to the Per-Run Work Files

**Rule:** When all validations pass and the user presses Cmd07 (Accept Selections), the
program writes the selection set to the work files and returns "ACCEPT" to the
controller. School set: the single keyed school, or (all-schools case) the looped
School Master records as described in BR-006. Course unit set: the single keyed course
unit (resolved through the course unit master), or (blank case) every record of the
course unit file. The controller then proceeds only on "ACCEPT".

Source: SST783.RPG lines 387-392 (KG DO -> EXSR WRTDTA, CANCOD 'ACCEPT', GOTO ENDPGM)
and WRTDTA lines 401-476; SST783CL.CLP line 63 (IF &CANCOD = 'CANCEL' THEN GOTO END1).

### BR-014: Cmd01 (Return) Cancels and Cleans Up

**Rule:** Pressing Cmd01 (Return) at any time sets the cancel code and returns to the
controller, which zeroes the WRKDLC and WRKDPT members allocated for the run, removes all
file overrides, and ends without submitting any job.

Source: SST783.RPG lines 61-64 (KA -> CANCOD 'CANCEL', GOTO ENDPGM); SST783CL.CLP lines
63-65, 100-102 (END1: ZAPMBR 'WRKDLC', ZAPMBR 'WRKDPT'; END: DLTOVR *ALL).

### BR-015: The Batch Job Runs in a Named Job Queue from Menu Option 9322

**Rule:** The controller looks up menu control option 9322 (via MENU16) to obtain the
print job queue name, then submits SBMJOB CALL SST784JQ under job name RET_DRP. When a
Run at Date/Time was entered, the job is scheduled with that date/time (SCDDATE/
SCDTIME); otherwise it is submitted immediately. A message is raised for the job via
MSGJOBQ with display text "Ret_Drp".

Source: SST783CL.CLP lines 71-98 (CTLQS 9322, MENU16, SBMJOB JOB(RET_DRP) JOBQ(&RUNQ),
optional SCDDATE/SCDTIME, MSGJOBQ 'Ret_Drp  ' / 'Ret_Drp   ').

### BR-016: The Batch Driver Filters the Class Master by Commencement Month

**Rule:** In batch, SST784JQ converts the three selected months to date windows (From =
YYYYMM01, To = YYYYMM31, As At = YYYYMM31), then opens the class master (SGMCLS) with a
query restricting the CLASS ACTUAL START DATE (SCLASD) to the From..To window. Only
classes whose actual start month falls inside the selected commencement period feed the
report.

Source: SST784JQ.CLP lines 59-73 (FRDATE/TODATE/ASDATE, SELCON '(SCLASD *GE ...) *AND
(SCLASD *LE ...)', OVRDBF SGMCLS, OPNQRYF).

### BR-017: Class Master Records Are Extracted to a Per-Run Work File

**Rule:** After clearing the per-run class work file (WRKDBT), the batch driver calls
SST791 with the teacher number to extract the (already filtered) class master records
into WRKDBT, respecting the school work file (WRKDLC) and course unit work file
(WRKDPT) selections. SST791 is not staged; its exact selection behaviour is Unable to
determine from source code, though its purpose and parameters are proven by the call.

Source: SST784JQ.CLP lines 76-79 (CLRPFM WRKDBT; CALL SST791 PARM(&TCHN); DLTOVR
SGMCLS; CLOF).

### BR-018: The Aggregation Program Counts Active and Dropout per Month per Teacher/Class

**Rule:** SST784 processes each extracted class (WRKDBT) month by month from the From
month through the As At month. For each month it:
- builds an "active window" (day 1 to day 31 of that month) and a "previous-month
  dropout window" (day 1 to day 15 of the previous month);
- reads the student class movement records for the class (SSTMTML2 keyed by class
  number);
- counts a DROPOUT for a student record whose end month falls inside the previous-
  month window and whose start is not zero and is on or after the class start;
- counts an ACTIVE for a student record whose start..end span covers the active window
  (a zero end date is treated as open-ended, 99999999);
- resolves the teacher for each window from the class-teacher assignment file
  (SGMCLJL1 effective dates around the 15th of the month), with the teacher number
  filter and the school filter (WRKDLC) applied;
- stores one row per school/class/teacher, with the 15 monthly active counts in fields
  1-15 and the 15 monthly dropout counts in fields 21-35 of the work file WRKSSN.

A class whose actual end month is before the From month, or where the student record's
start equals its end, is skipped. The first (From) month has a dropout window computed
from the class's end month; classes with end month 0 (open-ended) are included.

Source: SST784.RPG lines 44-148 (main loop), 359-387 (STREND window computation), 156-195
(GETCLS), 199-236 (GETCL2), 240-288 (WRTSSN), 392-454 (MOVVAL: N-th month active ->
SSN00N, dropout -> SSN02N).

### BR-019: Report 1 Prints "Active & Dropout Count By Teacher"

**Rule:** When report 1 is selected, the batch driver creates a sorted view of the
aggregation work file (WRKSSN) ordered by school, teacher, commencement month, course
name, course unit name, store, and class number; overrides two printer files
(SST785RP, SST785R2) to 180-line pages at 12 CPI; and runs the print program SST785
passing the three selected months. The report layout itself is Unable to determine from
source code (SST785 and the PRTF members are not staged).

Source: SST784JQ.CLP lines 84-93 (REP1 block: OPNQRYF KEYFLD(SSNSCT)(SSNTCH)(SSNCMM)
(SSNCSM)(SSNUSM)(SSNSTR)(SSNCLN), OVRPRTF x2 PAGESIZE(*N 180) CPI(12), CALL SST785).

### BR-020: Report 2 Prints "Summary Of Dropout By Teacher, Course"

**Rule:** When report 2 is selected, the batch driver creates a sorted view of WRKSSN
ordered by school, teacher, course base number, and course name (note: the course name
key is listed twice in the staged source -- a likely transcription of course name and
course unit name), overrides printer file SST786RP to 180 lines at 12 CPI, and runs
print program SST786 with the three months. Layout: Unable to determine from source
code (SST786/SST786RP not staged).

Source: SST784JQ.CLP lines 96-103 (REP2 block: OPNQRYF KEYFLD(SSNSCT)(SSNTCH)(SSNBNM)
(SSNCSM)(SSNCSM) [duplicate key], OVRPRTF SST786RP, CALL SST786).

### BR-021: Batch Cleanup Removes All Per-Run Members

**Rule:** At the end of the batch driver (success or not), all file overrides are
removed and the members in WRKSSNL2, WRKSSN, WRKDBT, WRKDL C, and WRKDPT are zeroed
(ZAPMBR).

Source: SST784JQ.CLP lines 105-110 (END: DLTOVR *ALL; ZAPMBR x5).

---


---

## 9. User Stories

The full content of the companion document (SST783-User-Stories.md) is embedded below.


**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Enrolment & Dropout
By Comm. Month module (SST783CL/SST783/SST784/SST784JQ) from the perspective of the
people who use it. Stories are written in plain business language, grouped by theme,
so that business stakeholders, product owners, and testers can review them without
needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Enrolment & Dropout By Comm. Month |
| Primary Program | SST783 |
| Controller | SST783CL |
| Screen File | SST783FM (SCRN1) |
| Batch Driver | SST784JQ |
| Batch Aggregation | SST784 |
| Menu | Music School Administration (exact option number not confirmed from source) |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

---

## Table of Contents

1. [Roles](#1-roles)
2. [Theme A -- Making the Selection](#2-theme-a--making-the-selection)
3. [Theme B -- Validation and Errors](#3-theme-b--validation-and-errors)
4. [Theme C -- Job Submission](#4-theme-c--job-submission)
5. [Theme D -- Report Production (Batch)](#5-theme-d--report-production-batch)
6. [Theme E -- Cancellation and Cleanup](#6-theme-e--cancellation-and-cleanup)
7. [Out of Scope](#7-out-of-scope)

---

## 1. Roles

| Role | Description |
|---|---|
| Reporter | An authorised staff user who runs enrolment/dropout performance reports for management review |
| System (batch) | The unattended batch job that extracts, counts, and prints the selected reports |

---

## 2. Theme A -- Making the Selection

### US-001: Select the commencement-month period and as-at month

**As a** Reporter, **I want to** key a commencement-month From and To period plus a
"month as at" reference month, **so that** the report covers exactly the student
cohort I need and the counts run up to a consistent reference point.

**Acceptance Criteria:**
- From, To and As At are six-digit YYYYMM months.
- The As At field is pre-filled with the current month when the screen opens.
- To must be on or after From; As At must be after From, on/after To, and no more than
  12 months after From (the screen message reads "greater than 13 months" -- see
  US-006 note).
- Each Enter re-validates the whole selection set.

### US-002: Narrow the run to a teacher

**As a** Reporter, **I want to** enter a teacher number (optionally), **so that** the
counts are restricted to that teacher's classes when I need a single-teacher view.

**Acceptance Criteria:**
- Teacher # is optional; blank means all teachers.
- When entered, the teacher must exist in the Teacher Master; otherwise
  "Teacher # is not valid." is shown and the field is highlighted.
- The teacher's full name is resolved and displayed once the number is validated.

### US-003: Narrow the run to school base(s)

**As a** Reporter, **I want to** either key a single school base number or open the
multi-school selection, **so that** the report covers one school or any combination
of schools I need.

**Acceptance Criteria:**
- A single keyed school number must exist in the School Master; otherwise
  "School base selected does not exist."
- Cmd02 opens the multi-school selection program (SST632); on return the field shows
  "Multi-selected" and is write-protected.
- When no school is selected at all, the run is intended to cover all schools
  (the per-user school authority check for this case is disabled in the current
  source -- see US-008).

### US-004: Narrow the run to course unit(s)

**As a** Reporter, **I want to** either key a single course unit or open the
multi-course-unit selection, **so that** the report covers specific course units or
all of them.

**Acceptance Criteria:**
- A single keyed course unit must exist; otherwise "Course unit selected does not
  exist."
- Cmd04 opens the multi-course-unit selection program (SST633); on return the field
  shows "Multi-selected" and is write-protected.
- Blank means all course units are included.

### US-005: Choose which reports to produce

**As a** Reporter, **I want to** tick report 1 (Active & Dropout Count By Teacher),
report 2 (Summary Of Dropout By Teacher, Course), or both, **so that** I only pay
print cost for what I need.

**Acceptance Criteria:**
- Each report box accepts 'X' (selected) or blank.
- At least one report must be marked; otherwise "At least one report must be
  selected. Please use 'X' only" is shown and both boxes are highlighted.
- In batch, only the marked reports are printed.

---

## 3. Theme B -- Validation and Errors

### US-006: Get clear, field-level error feedback

**As a** Reporter, **I want to** see a specific error message on the error line and
the offending field highlighted, **so that** I can correct the selection quickly
without guessing which value is wrong.

**Acceptance Criteria:**
- Each rule (blank month, bad YYYYMM, ordering, span, report selection, run date/time)
  has its own message; the full list is in the Business Rules Wiki section 10.
- Note: the span-limit message reads "Months difference must not be greater than 13
  months." although the enforced limit is a difference greater than 12 months.
- The year-range message for a month value is supplied by the shared utility (DAT506)
  rather than a fixed text.
- Errors do not discard other valid entries; the screen is redisplayed for correction.

### US-007: Schedule the run for a later date and time

**As a** Reporter, **I want to** optionally give a run-at date and time, **so that**
the report is produced off-peak or before a meeting without me staying at the
terminal.

**Acceptance Criteria:**
- Date (DD/MM/YYYY) and time (HH:MM:SS) are both optional but must be given
  together.
- The date must be a valid, allowed year range date, not in the future.
- The time must be within 00:00:00..23:59:59; if the date is today the time must not
  be earlier than the current time.
- If a schedule was given, the job is submitted with that schedule instead of running
  immediately.

### US-008: See only the schools I am authorised for

**As a** Reporter, **I want to** have my school scope restricted by my user profile
authorisation, **so that** I cannot extract data for schools outside my area of
responsibility.

**Acceptance Criteria:**
- The source contains a per-school authority check (user profile, sales team/staff
  scope) that is present but disabled (commented out) in the current code version.
- Therefore this story is currently NOT satisfied for the all-schools and
  single-school cases; behaviour in production cannot be confirmed from staged source
  ("Unable to determine from source code").
- Flag for business: confirm whether the restriction is enforced elsewhere (menu
  level) or has been intentionally removed.

---

## 4. Theme C -- Job Submission

### US-009: Submit the report job to the print queue

**As a** Reporter, **I want to** press Accept Selections and have the report job
submitted to the department print job queue, **so that** I get confirmation and can
continue working while it runs.

**Acceptance Criteria:**
- Accept (Cmd07) is only honoured after the full validation chain passes.
- The job queue is taken from the system menu configuration (menu option 9322), not
  hard-coded.
- The submitted job is named RET_DRP.
- A job-queue message with display text "Ret_Drp" is raised for the submitted job.

---

## 5. Theme D -- Report Production (Batch)

### US-010: Produce the Active & Dropout Count By Teacher report (report 1)

**As a** Reporter, **I want** the batch job to count, for every month from the From
month to the As At month, how many students are active and how many dropped out, per
teacher and class, **so that** I can see cohort retention trend month by month.

**Acceptance Criteria:**
- Only classes whose actual start date falls inside the From..To month window are
  included.
- An "active" count for a month includes a student record whose enrolment span covers
  that month (an open-ended record with no end date is treated as active to 9999).
- A "dropout" count for a month is based on records ending in the previous month's
  window.
- Teacher attribution uses the class-teacher assignment effective dates around the
  middle of each month; the teacher filter and school filter are applied.
- Output is a 180-line, 12 CPI print via printer file SST785RP/SST785R2 (exact
  columns: Unable to determine from source code -- print program not staged).

### US-011: Produce the Summary Of Dropout By Teacher, Course report (report 2)

**As a** Reporter, **I want** the batch job to summarise dropouts by teacher and
course, **so that** I can see which courses lose students most.

**Acceptance Criteria:**
- The report is built from the same per-month aggregation as report 1.
- Rows are grouped/ordered by school, teacher, course base and course name.
- Output is a 180-line, 12 CPI print via printer file SST786RP (exact columns:
  Unable to determine from source code -- print program not staged).
- Known defect to verify: the staged sort key lists the course name twice; the
  intended second key is probably the course unit name.

### US-012: Leave no temporary data behind after the batch run

**As a** Reporter, **I want** the batch job to clean up all of its temporary work
files after finishing, **so that** leftover data from a failed or abandoned run can
not contaminate a later run.

**Acceptance Criteria:**
- On completion, all file overrides are removed and the temporary members (class
  extraction, aggregation and its view, school set, course set) are zeroed.
- The controller similarly zeroes its members if the user cancels.

---

## 6. Theme E -- Cancellation and Cleanup

### US-013: Cancel without side effects

**As a** Reporter, **I want to** press Return (Cmd01) at any point and be returned to
the menu with no job submitted, **so that** a changed mind has no consequence.

**Acceptance Criteria:**
- No report job is submitted.
- The temporary work-file members allocated for this run are zeroed and file
  overrides removed.

---

## 7. Out of Scope

The following are intentionally not covered by this module:

- Maintenance of students, classes, teachers, or schools (separate administration
  modules).
- The report layouts themselves (owned by the unstaged print programs SST785/SST786
  and their printer files).
- Class-set extraction detail (owned by the unstaged program SST791).
- Enrolment/dropout reporting by ACTIVE month -- that is a different module
  (SST787), which uses a different dropout rule (no dropout counted in the first
  month; prior-month active minus current-month active, with end-month alignment for
  transfer/termination transactions).

---

*End of SST783 User Stories (Business View v2.0)*
*Stories traced to local staged source: SST783CL.CLP, SST783.RPG, SST783FM.DSPF, SST784.RPG, SST784JQ.CLP*
*Document standard: Business View v2 | December 2026*

---

## 9A. Embedded ERD (Business View)

The full content of the companion document (SST783-ERD.md) is embedded below.


> **Module:** Enrolment & Dropout By Comm. Month (SST783CL / SST783 / SST784 / SST784JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** SGMCLS, SSTMTML2, SGMCLJL1, TBLSTR, STCMST, SGMCCU, SGMCCUL1, SGMCCT, MENUPRF, MENUCTL, WRKDLC, WRKDPT, WRKDBT, WRKSSN, WRKSSNL2
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagram](#2-erd-diagram)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

Eleven persistent files and four per-run work files are accessed by the SST783 module.
The central entities are the **Class Master** (SGMCLS) and the **Student Class
Movement** (SSTMTML2): the report counts students per class month by month. The
**Class Teacher Assignment** (SGMCLJL1) attributes each class to a teacher per month.
Reference entities (School, Teacher, Course Unit, Course Code) supply names,
validation, and grouping. The per-run work files (WRKDLC, WRKDPT, WRKDBT, WRKSSN,
WRKSSNL2) carry the selection and the aggregated counts between the screen program,
the batch driver, and the print programs.

| Business Entity | Physical File | Access | Role in Module |
|---|---|---|---|
| Class Master | SGMCLS | Read (behind query, batch) | Source of classes; actual start date defines the cohort, actual end date bounds counting |
| Student Class Movement | SSTMTML2 | Read (by class number, batch) | Per-student enrolment spans used for active/dropout counts |
| Class Teacher Assignment | SGMCLJL1 | Read (by class number, batch) | Teacher per class per period |
| School Master | TBLSTR | Read | Validate single school; build all-schools set |
| Teacher Master | STCMST | Read | Validate teacher number; name resolution |
| Course Unit | SGMCCU | Read (batch) | Course unit name/description for output rows |
| Course Unit Lookup | SGMCCUL1 | Read | Validate keyed course unit; all-unit loop |
| Course Code | SGMCCT | Read (batch) | Course name, base number for summary rows |
| User Profile Preference | MENUPRF | Read | Signed-in user profile to internal user number |
| System Control | MENUCTL | Read | Screen header/footer text |
| School Selection | WRKDLC | Read-write (per-run member) | Selected schools for the batch run |
| Course Selection | WRKDPT | Read-write (per-run member) | Selected course units for the batch run |
| Class Extraction | WRKDBT | Read-write (per-run member) | Extracted class set for the batch run |
| Aggregation Count | WRKSSN | Read-write (per-run member) | Per-school/class/teacher monthly active and dropout counts |
| Aggregation View | WRKSSNL2 | Read (per-run member, logical) | Sorted views of WRKSSN consumed by the print programs |

---

## 2. ERD Diagram

> **Figure -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    TEACHER_MASTER ||--o{ CLASS_TEACHER_ASSIGNMENT : "assigned via"
    CLASS_MASTER ||--o{ CLASS_TEACHER_ASSIGNMENT : "has assignments for"
    CLASS_MASTER ||--o{ STUDENT_CLASS_MOVEMENT : "contains student records"
    COURSE_UNIT ||--o| COURSE_UNIT_LOOKUP : "looked up by"
    COURSE_UNIT ||--o{ CLASS_MASTER : "offered by"
    COURSE_CODE ||--o{ CLASS_MASTER : "codes the course"
    CLASS_MASTER ||--o{ CLASS_EXTRACTION : "extracted into"
    CLASS_EXTRACTION ||--o{ AGGREGATION_COUNT : "counts stored per"
    AGGREGATION_COUNT ||--o{ AGGREGATION_VIEW : "viewed sorted as"
    SCHOOL_SELECTION }o--o{ SCHOOL_MASTER : "references"
    COURSE_SELECTION }o--o{ COURSE_UNIT : "references"
    USER_PROFILE_PREFERENCE }o--|| SYSTEM_CONTROL : "controls screen"
```

Attribute details are in the Entity Definitions below; only attributes proven by
usage in the staged source are shown.

---

## 3. Entity Definitions

### CLASS_MASTER (physical file SGMCLS)

**Business Purpose:** Register of classes, each with the course it delivers, the
school it runs in, and the period during which it actually met.

**Attributes proven by staged usage:**

| Attribute | Meaning in This Module |
|---|---|
| SCLNUM | Class number; key for student movement and teacher assignment reads |
| SCLASD | Class actual start date; used as the cohort filter (must fall in the From..To month window) |
| SCLAED | Class actual end date; bounds the monthly counting loop |
| SGUNUM | Course unit number; joins to Course Unit |

Full layout: Unable to determine from source code (file source not staged).

### STUDENT_CLASS_MOVEMENT (physical file SSTMTML2)

**Business Purpose:** One record per student per class, recording the month the
student started (and ended, if applicable) the class.

**Attributes proven by staged usage:**

| Attribute | Meaning in This Module |
|---|---|
| Class number (key) | Used to retrieve all student records of a class |
| SSMCSD | Student start month (YYYYMM); zero start means excluded |
| SSMCED | Student end month (YYYYMM); zero means still active (treated as 99999999) |

Movement-type and other fields: Unable to determine from source code (file source
not staged).

### CLASS_TEACHER_ASSIGNMENT (physical file SGMCLJL1)

**Business Purpose:** Records which teacher was assigned to a class and over what
date range, so counts can be attributed to the teacher in charge for a given month.

**Attributes proven by staged usage:**

| Attribute | Meaning in This Module |
|---|---|
| Class number (key) | Links the assignment to a class |
| SCJSDT | Effective start date of the assignment |
| SCJEDT | Effective end date of the assignment |
| Teacher number | Resolved against Teacher Master and used as the count dimension |

Full layout: Unable to determine from source code (file source not staged).

### SCHOOL_MASTER (physical file TBLSTR)

**Business Purpose:** Register of schools/stores.

**Attributes proven by staged usage:** STRNUM (school/store number), STRNAM (school
name). Full layout: Unable to determine from source code.

### TEACHER_MASTER (physical file STCMST)

**Business Purpose:** Register of teachers.

**Attributes proven by staged usage:** Teacher number (key), STFNAM/STLNAM/STONAM
(name parts used to build the display name), STCSTR (teacher's school), STQDAT
(quit date). Full layout: Unable to determine from source code.

### COURSE_UNIT (physical file SGMCCU)

**Business Purpose:** Course unit master.

**Attributes proven by staged usage:** SGUNUM (course unit number, key), SGUSNM
(course unit name), SGUDSC (description), SGCNUM (course code). Full layout:
Unable to determine from source code.

### COURSE_UNIT_LOOKUP (physical file SGMCCUL1)

**Business Purpose:** Lookup keyed by the 8-character course unit name; used for
keyed-value validation and for the all-unit loop.

**Attributes proven by staged usage:** 8-character course unit name (key), SGUDSC
(display string). Full layout: Unable to determine from source code.

### COURSE_CODE (physical file SGMCCT)

**Business Purpose:** Register of course codes used by the summary report grouping.

**Attributes proven by staged usage:** SGCNUM (course code, key), SGBNUM (base
number), SGBSBS (sub-base), SGBCAT (category), SGCSNM (course name). Full layout:
Unable to determine from source code.

### USER_PROFILE_PREFERENCE (physical file MENUPRF)

**Business Purpose:** Maps the signed-in user profile to an internal user number
used for authority-related processing (largely disabled in this module).

**Attributes proven by staged usage:** User profile (key), MENUSR (internal user
number). Full layout: Unable to determine from source code.

### SYSTEM_CONTROL (physical file MENUCTL)

**Business Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text.

### SCHOOL_SELECTION (physical file WRKDLC)

**Business Purpose:** Per-run temporary member holding the selected schools (single
keyed value, multi-selected set, or the all-schools loop set). Layout: Unable to
determine from source code.

### COURSE_SELECTION (physical file WRKDPT)

**Business Purpose:** Per-run temporary member holding the selected course units.
Layout: Unable to determine from source code.

### CLASS_EXTRACTION (physical file WRKDBT)

**Business Purpose:** Per-run temporary member holding the extracted class set
(written by SST791 from the date-filtered Class Master). Layout: Unable to
determine from source code.

### AGGREGATION_COUNT (physical file WRKSSN)

**Business Purpose:** One row per school/class/teacher with the monthly count
columns: fields 1-15 hold monthly active counts and fields 21-35 hold monthly
dropout counts (15 fixed month columns). Key proven by usage: school, class number,
teacher, commencement month, course name, course unit name, store.

### AGGREGATION_VIEW (physical file WRKSSNL2)

**Business Purpose:** Logical file over WRKSSN providing the sorted views consumed
by the print programs (report 1 order: school, teacher, commencement month, course
name, course unit name, store, class number; report 2 order: school, teacher, course
base number, course name -- key listed twice in staged source).

---

## 4. Relationship Descriptions

| Relationship | Cardinality | Basis in Source |
|---|---|---|
| School Master -- Class Master | One school hosts many classes | Class carries SGUNUM and school context; class rows filtered per school set |
| Course Unit -- Class Master | One course unit offered by many classes | Class carries course unit number (SGUNUM) |
| Course Code -- Class Master | One course code codes many classes | Course unit resolves to course code (SGCNUM -> SGMCCT) |
| Class Master -- Student Class Movement | One class contains many student records | SSTMTML2 read by class number in batch |
| Class Master -- Class Teacher Assignment | One class has one or more teacher assignments | SGMCLJL1 read by class number, effective-date windows |
| Teacher Master -- Class Teacher Assignment | One teacher appears in many assignments | Teacher number resolved against STCMST |
| Course Unit -- Course Unit Lookup | One course unit has a lookup entry | SGMCCUL1 keyed by 8-character course unit name |
| Class Master -- Class Extraction | Extracted classes are a per-run subset | SST791 copies the date-filtered SGMCLS set into WRKDBT |
| Class Extraction -- Aggregation Count | One extracted class contributes at most one count row | SST784 writes one WRKSSN row per school/class/teacher |
| Aggregation Count -- Aggregation View | View is a sorted read of the same member | WRKSSNL2 is a logical over WRKSSN (per-run member) |
| School Selection / Course Selection -- Masters | Temporary selections reference master data | WRKDLC/WRKDPT populated from TBLSTR / SGMCCUL1 in the screen program |

Cardinalities beyond what the staged code demonstrates (for example whether a class
can change course unit during its life) are Unable to determine from source code.

---

## 5. Key Design Notes

1. **Per-run member architecture.** Every work file (WRKDLC, WRKDPT, WRKDBT, WRKSSN,
   WRKSSNL2) is a multi-member file; a member name is obtained at start
   (MBRGET), created (ADDMBR), and zeroed at end (ZAPMBR). All programs run with
   file overrides pointing at that member.
2. **Count columns are fixed.** WRKSSN holds exactly 15 active and 15 dropout month
   columns (SSN001..SSN015, SSN021..SSN035). The layout predates any need for
   longer spans; validation currently caps the span at 13 months (as at minus from
   not greater than 12).
3. **The cohort is defined by the class, not the student.** Only classes whose
   ACTUAL START DATE falls inside the From..To month window enter the report;
   students inside those classes are then counted month by month up to the As At
   month.
4. **Two sorted views, one data set.** Both reports read the same WRKSSN member
   through WRKSSNL2 with different sort orders, created in the batch driver by
   OPNQRYF immediately before each print call.

---

## 6. Known Gaps and Migration Notes

| Gap / Risk | Detail |
|---|---|
| File definitions not staged | SGMCLS, SSTMTML2, SGMCLJL1, WRKDLC, WRKDPT, WRKDBT, WRKSSN, WRKSSNL2 layouts are inferred from field usage only |
| Print programs not staged | SST785, SST786 and printer files SST785RP, SST785R2, SST786RP absent; report columns cannot be modelled |
| Extraction program not staged | SST791 absent; the exact WRKDBT population rules beyond its call signature are not provable |
| Duplicate sort key | Report 2 view lists the course name key twice in the staged driver; intended second key probably the course unit name |
| 15-column fixed layout | Cannot extend beyond 15 months without redefining WRKSSN |
| Authority file commented out | The SCHUAL (sales team/staff store scope) relationship that would gate SCHOOL_SELECTION scope is present but disabled in the staged source |

---

*End of SST783 ERD (Business View v2.0)*
*Entities and attributes traced to local staged source: SST783CL.CLP, SST783.RPG, SST783FM.DSPF, SST784.RPG, SST784JQ.CLP*
*Document standard: Business View v2 | December 2026*

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | School Base (single value) | Must exist in the School Master (TBLSTR) | "School base selected does not exist." |
| V-002 | Course Unit (single value) | Must exist in the course unit lookup (SGMCCUL1) | "Course unit selected does not exist." |
| V-003 | Teacher # (when entered) | Must exist in the Teacher Master (STCMST) | "Teacher # is not valid." |
| V-004 | Commencement Month From | Must not be blank | "Commencement month start from must not be blank !" |
| V-005 | Commencement Month From | Valid YYYYMM calendar month (SGM525) | "Commencement month must be in YYYYMM format." |
| V-006 | Commencement Month From | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-007 | Commencement Month To | Must not be blank | "Commencement month to must not be blank !" |
| V-008 | Commencement Month To | Valid YYYYMM calendar month (SGM525) | "Commencement month to must be in YYYYMM format." |
| V-009 | Commencement Month To | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-010 | Month To vs Month From | To must be >= From | "Commencement month to must be >=Commencement month from." |
| V-011 | Report Month As At | Must not be blank | "Month as at must not be blank !" |
| V-012 | Report Month As At | Valid YYYYMM calendar month (SGM525) | "Month as at must be in YYYYMM format." |
| V-013 | Report Month As At | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-014 | As At vs From | As At must be > From | "Month as at must be greater than commencement month." |
| V-015 | As At vs To | As At must be >= To | "Month as at must be >= commencement month to." |
| V-016 | As At - From | Difference must not be greater than 12 | "Months difference must not be greater than 13 months." (text/behaviour mismatch) |
| V-017 | Report checkboxes | At least one must be 'X' | "At least one report must be selected." / "Please use 'X' only" |
| V-018 | Run at Date (when either given) | Valid date, allowed year range, not later than today | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-019 | Run at Time (when either given) | Non-zero, 00:00:00..23:59:59, not before now when date is today | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Search Criteria | School base(s), course unit(s), teacher #, three months, report mix, optional run-at date/time | Entered on the screen; drives the batch run |
| Per-Run Member | The member name obtained from MBRGET and created in the work files | Allocated at CLP start; zeroed at end/cancel |
| School Set | The WRKDLC member contents (single school, multi-set, or all-schools loop) | Written on Accept; read by SST791/SST784 in batch |
| Course Set | The WRKDPT member contents (single unit, multi-set, or all units) | Written on Accept; read by SST791 in batch |
| Class Set | The WRKDBT member contents written by SST791 | Created in batch; consumed by SST784 |
| Aggregation Row | One WRKSSN row: school/class/teacher + 15 monthly active + 15 monthly dropout counts | Created in batch; read by the print programs |
| Job Submission | SBMJOB of SST784JQ as RET_DRP (immediate or scheduled) | Created on Accept; runs in the print job queue |

---

## 12. Database Analysis

### 12.1 SGMCLS -- Class Master

Staged definition (SGMCLS.pf): SCLNUM class number (unique key), STRNUM store,
SGUNUM course unit number, SCLSSD/SCLSED schedule start/end dates, SCLASD/SCLAED
actual start/end dates (YYYYMMDD), SCLLST last bill month, SCTCHC fee term code,
SCLMAX/SCLMIN/SCLCUR/SCLRES/SCLACC size fields, SCLREL release-for-booking flag,
SCLPEK hour status flag, SGAGCD age group, SCLSTS class status, and audit
date/time/id fields.

Used in this module: OPNQRYF filter on SCLASD (cohort window) in SST784JQ; SST784
reads SCLAED to bound the counting loop; the record set is carried into WRKDBT by
SST791.

### 12.2 SSTMTML2 -- Student Class Movement (logical over SSTMTM)

Staged definitions (SSTMTML2.lf keyed by SSMCCL, SSNUMB, SSMCSD over SSTMTM.pf).
SSTMTM (Student Movmnt Txn Master) fields: SSNUMB student number, SSMOCL original
class, SSMCCL current class, SSMCSD current start date, SSMCED current end date,
SMTETX entry txn code, SMTXTX exit txn code, SMTRSN exit reason, SSMLPM last paid
month, SSMLOG movement log, plus audit fields.

Used in this module: read by class number in SST784; SSMCSD/SSMCED provide the
per-student start/end months for the active/dropout counting. The exit-reason and
txn-code fields are carried but not used for counting in this module (the Dropout
Report module S547 uses the reason dimension).

### 12.3 SGMCLJL1 -- Class Teacher Assignment (logical over SGMCLJ)

Staged definition (SGMCLJL1.lf): keyed by SCLNUM, SCJEDT descending, SCJSDT
descending. Base SGMCLJ not staged; fields used: class number, teacher number,
effective start (SCJSDT) and end (SCJEDT) dates.

Used in this module: SST784 GETCL2 resolves the teacher in charge around the 15th
of each counted month.

### 12.4 TBLSTR -- School Master

Staged definition (TBLSTR.pf). Used: chain by store number for single-school
validation and name (STRNAM); sequential loop for the all-schools selection set.

### 12.5 STCMST -- Teacher Master

Definition not staged. Used: chain by teacher number; name parts (STFNAM/STLNAM/
STONAM) resolved via ARR004; STCSTR (teacher's school) and STQDAT (quit date)
referenced in the aggregation path.

### 12.6 SGMCCU / SGMCCUL1 -- Course Unit and Lookup

Staged definitions (SGMCCU.pf, SGMCCUL1.lf). Used: keyed-unit validation and
description (SGUDSC) via SGMCCUL1; SGUNUM/SGUSNM/SGCNUM resolution for the
aggregation rows in batch.

### 12.7 SGMCCT -- Course Code

Staged definition (SGMCCT.pf). Used in batch for the report 2 summary rows:
SGCNUM key, SGBNUM base number, SGBSBS sub-base, SGBCAT category, SGCSNM course
name.

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CLASS_MASTER {
        numeric ClassNumber PK
        numeric StoreNumber FK
        numeric CourseUnitNumber FK
        numeric ActualStartDate
        numeric ActualEndDate
        numeric ClassStatus
    }
    STUDENT_CLASS_MOVEMENT {
        numeric StudentNumber
        numeric CurrentClass PK
        numeric StartDate PK
        numeric EndDate
        string EntryTxnCode
        string ExitTxnCode
        numeric ExitReason
    }
    CLASS_TEACHER_ASSIGNMENT {
        numeric ClassNumber PK
        numeric TeacherNumber
        numeric EffectiveStartDate
        numeric EffectiveEndDate
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string Name
        numeric TeacherSchool
        numeric QuitDate
    }
    COURSE_UNIT {
        numeric CourseUnitNumber PK
        string CourseUnitName
        string Description
    }
    AGGREGATION_COUNT {
        numeric School
        numeric ClassNumber
        numeric Teacher
        string CommencementMonth
        string CourseName
        string CourseUnitName
        string Store
        string MonthlyActive15
        string MonthlyDropout15
    }
    CLASS_MASTER ||--o{ STUDENT_CLASS_MOVEMENT : "contains students"
    CLASS_MASTER ||--o{ CLASS_TEACHER_ASSIGNMENT : "has assignments"
    TEACHER_MASTER ||--o{ CLASS_TEACHER_ASSIGNMENT : "assigned via"
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    COURSE_UNIT ||--o{ CLASS_MASTER : "offered by"
    CLASS_MASTER ||--o{ AGGREGATION_COUNT : "counted per month"
```

The full entity overview, per-entity definitions, and relationship descriptions are
in section 9A (Embedded ERD).

---

## 13. Data Flow

```
User entry (SCRN1)
  |  School Base, Course Unit, Teacher #, Comm. Month From/To, Month As At,
  |  Report 1/2 checkboxes, optional Run at Date/Time
  v
SST783 validation chain
  |-- read: MENUPRF (user profile -> internal user number)
  |-- read: MENUCTL (header/footer)
  |-- call: DATE10 / DATGET (current date; As At default)
  |-- read: TBLSTR (school validation)          [SGM527/SCHUAL gate: commented out]
  |-- read: SGMCCUL1 (course unit validation)
  |-- read: STCMST + call ARR004 (teacher validation + name)
  |-- call: SGM525 / DAT506 / DAT507 (month validity, year range, conversion)
  |-- call: DAT505 / IDATE / DAT506 (run-at date validity)
  v
Cmd07 Accept
  |-- WRTDTA: write school set to WRKDLC, course set to WRKDPT
  |-- return "ACCEPT"
  v
SST783CL
  |-- CTLQS/MENU16 option 9322 -> print job queue
  |-- SBMJOB SST784JQ as RET_DRP (immediate or SCDDATE/SCDTIME)
  |-- MSGJOBQ "Ret_Drp"
  v
SST784JQ (batch)
  |-- OVRDBF/OPNQRYF SGMCLS where SCLASD in From..To window
  |-- MBRGET/ADDMBR/ADDLFMBR: WRKDBT, WRKSSN, WRKSSNL2 members; overrides
  |-- CLRPFM WRKDBT; CALL SST791 (teacher #)  [not staged]
  |-- CALL SST784
  |      |-- read WRKDBT (classes)
  |      |-- read SSTMTML2 by class (student spans)
  |      |-- read SGMCLJL1 by class (teacher per month)
  |      |-- read SGMCCU/SGMCCT (course fields)
  |      |-- read WRKDLC (school filter)
  |      |-- write WRKSSN (aggregation rows)
  |-- [REP1] OPNQRYF sort view; OVRPRTF SST785RP + SST785R2; CALL SST785  [not staged]
  |-- [REP2] OPNQRYF sort view; OVRPRTF SST786RP; CALL SST786             [not staged]
  |-- END: DLTOVR *ALL; ZAPMBR WRKSSNL2, WRKSSN, WRKDBT, WRKDLC, WRKDPT
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection Screen (SST783FM)

Display file: 24 x 80, *DS3, CHGINPDFT(CS), MSGLOC(24), KEEP, BLINK, PRINT.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,3 | 'SST783' | Text | Program id |
| 1,20 | CTLCTR (40A, reverse) | Output | Centred system name (System Control) |
| 1,65-71 | 'Date:' + SCDATE (8Y, underlined yellow, DD/MM/YYYY) | Output | Today's date with century |
| 2,65-71 | 'Time:' + TIME (colon edit, underlined yellow) | Output | Current time |
| 2,20 | TITLE (40A, reverse) | Output | Screen title (DDS TEXT: "Event performance reporting selection screen") |
| 4,3 | 'School Base:' label | Text | School prompt |
| 4,16 | WTRNUM (3Y 0, Z edit) | Input | Single school base number; highlight/protect indicators 21/22; write-protected (N22) when multi-selected |
| 4,21 | WTRNAM (40A, pink) | Output | Resolved school name |
| 6,3 | 'Course Unit:' label | Text | Course unit prompt |
| 6,16 | WGUSNM (8A) | Input | Single course unit name; highlight/protect indicators 23/24; write-protected (N24) when multi-selected |
| 6,26 | WGUDSC (40A, yellow) | Output | Resolved course unit description |
| 8,3 | 'Teacher #..:' label | Text | Teacher prompt |
| 8,16 | WTCNUM (5Y 0, EDT4) | Input | Optional teacher number; highlight/protect indicator 29 |
| 8,26 | WTCNAM (40A, blue) | Output | Resolved teacher full name |
| 10,3 | 'Commencement Month From :' label | Text | Period prompt |
| 10,29 | WFRYM (6Y 0, EDT4) | Input | From month YYYYMM; highlight/protect indicator 25 |
| 10,36 | 'To' label | Text | -- |
| 10,39 | WTOYM (6Y 0, EDT4) | Input | To month YYYYMM; highlight/protect indicator 27 |
| 10,47 | '(YYYYMM)' | Text | Format hint |
| 12,3 | 'Report Month As At............:' label | Text | As-at prompt |
| 12,35 | WASYM (6Y 0, EDT4) | Input | As-at month YYYYMM (default current month); highlight/protect indicator 26 |
| 12,43 | '(YYYYMM)' | Text | Format hint |
| 14,6 | 'Report(s) Include' label | Text | Report section heading |
| 14,25 | '(X)' | Text | Mark hint |
| 14,30 | WREP1 (1A) | Input | Report 1 box; highlight/protect indicator 28 |
| 14,33 | '1. Active & Dropout Count By Teacher' (green) | Text | Report 1 label |
| 15,30 | WREP2 (1A) | Input | Report 2 box; highlight/protect indicator 28 |
| 15,33 | '2. Summary Of Dropout By Teacher, Course' (green) | Text | Report 2 label |
| 18,10 | 'Run at Date.......:' label | Text | Schedule prompt |
| 18,30 | WWRUND (8Y 0, '  /  /    ') | Input | Run-at date DD/MM/YYYY; highlight/protect indicator 31 |
| 18,42 | '(DD/MM/YYYY)' | Text | Format hint |
| 19,10 | 'Run at Time.......:' label | Text | Schedule prompt |
| 19,30 | WRUNTM (6Y 0, '  :  :  ') | Input | Run-at time HH:MM:SS; highlight/protect indicator 32 |
| 19,42 | '(HH:MM:SS)' | Text | Format hint |
| 21,10 | ERROR (60A, red, high intensity) | Output | Validation error message |
| 22,2 | CTLSCR (78A) | Output | Screen footer (System Control) |
| 23,2 | 'Cmd 01 = Return' | Text | Exit |
| 23,26 | 'Cmd 02 = Multi School' | Text | Multi-school selection |
| 23,54 | 'Cmd 07 = Accept Selections' | Text | Accept |
| 24,26 | 'Cmd 04 = Multi Course Unit' | Text | Multi-course selection |

Field highlighting on error: school (21), school-multi (22), course unit (23),
course-unit-multi (24), From month (25), As At month (26), To month (27), report
boxes (28), teacher (29), run-at date (31), run-at time (32) -- reverse video with
protection.

---

## 15. Reports

| Report | Trigger | Delivery | Contents |
|---|---|---|---|
| 1. Active & Dropout Count By Teacher | WREP1 = 'X' | SST785 print program via SST785RP + SST785R2, 180 lines, 12 CPI, from the batch job | Monthly active/dropout counts per teacher and class for the selected cohort; sorted by school, teacher, commencement month, course name, course unit name, store, class number. Exact layout: Unable to determine from source code (SST785 not staged) |
| 2. Summary Of Dropout By Teacher, Course | WREP2 = 'X' | SST786 print program via SST786RP, 180 lines, 12 CPI, from the batch job | Dropout summary by teacher and course; sorted by school, teacher, course base number, course name (key listed twice in staged driver). Exact layout: Unable to determine from source code (SST786 not staged) |

---

## 16. External Interfaces

### 16.1 Program Calls

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| MBRGET | SST783CL, SST784JQ | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | SST783CL, SST784JQ | Create work-file members | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | SST784JQ | Create logical work-file member (WRKSSNL2) | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | SST783CL, SST784JQ | Zero work-file members (cleanup) | Available (staged in _SUBPROGRAMS) |
| SST783 | SST783CL | Selection screen program | This module |
| MENU16 | SST783CL | Resolve print job queue from control option 9322 | Available (staged in _SUBPROGRAMS; also in SST930 staging folder) |
| MSGJOBQ | SST783CL | Job message for the submitted job | Available (staged in _SUBPROGRAMS) |
| SST632 | SST783 (Cmd02) | Multi-school selection | Available (staged in _SUBPROGRAMS) |
| SST633 | SST783 (Cmd04) | Multi-course unit selection | Available (staged in _SUBPROGRAMS) |
| ARR004 | SST783 | Teacher full-name resolution | Available (staged in _SUBPROGRAMS) |
| SGM525 | SST783 | Calendar month validation (YYYYMM) | Available (staged in _SUBPROGRAMS) |
| DAT506 | SST783 | Year-range validation (writes own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | SST783 | Date format conversion (YMD/DMY) | Available (staged in _SUBPROGRAMS) |
| DATE10 | SST783 | Current date with century | Available (staged in _SUBPROGRAMS) |
| DATGET | SST783 | Retrieve system date | Available (staged in _SUBPROGRAMS) |
| DATCHG | SST783 | Date format conversion with century | Available (staged in _SUBPROGRAMS) |
| DAT505 | SST783 | Run-at date century handling | Available (staged in _SUBPROGRAMS) |
| IDATE | SST783 | Run-at date validity check | Available (staged in _SUBPROGRAMS) |
| SGM527 | SST783 | School access authority check (COMMENTED OUT) | Available (staged in _SUBPROGRAMS) |
| SST791 | SST784JQ | Extract class set into WRKDBT | Not found |
| SST784 | SST784JQ | Monthly active/dropout aggregation | This module |
| SST785 | SST784JQ | Report 1 print program | Not found |
| SST786 | SST784JQ | Report 2 print program | Not found |

IBM i commands used (not programs): CTLQS, SBMJOB, OVRDBF, CLRPFM, OPNQRYF,
OVRPRTF, CLOF, DLTOVR.

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SST783FM | SCRN1 | Selection screen (fields, checkboxes, schedule, error line) |

---

## 17. Error Handling

Errors are handled with a compile-time message table (ERR, 20 elements, 60
characters each, shown on DSPF line 21 in red) and per-field highlight indicators.
No errors are raised to the operating system; the user corrects and retries.

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "School base selected does not exist." | Single school not in TBLSTR | WTRNUM (21) |
| ERR,2 | "Course unit selected does not exist." | Single course unit not in SGMCCUL1 | WGUSNM (23) |
| ERR,3 | "At least one report must be selected." / "Please use 'X' only" | No report box marked 'X' | WREP1/WREP2 (28) |
| ERR,5 | "Invalid Run at Date entered." | Run-at date missing or invalid | WWRUND (31) |
| ERR,6 | "Run at Date cannot be before Current Date." | Run-at date in the future | WWRUND (31) |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Date/time pairing violated | WRUNTM (32) / WWRUND (31) |
| ERR,8 | "Invalid Run at Time entered." | Time out of range or before now | WRUNTM (32) |
| ERR,9 | "Commencement month start from must not be blank !" | From month blank | WFRYM (25) |
| ERR,10 | "Commencement month must be in YYYYMM format." | SGM525 rejects From month | WFRYM (25) |
| ERR,11 | "Month as at must not be blank !" | As At blank | WASYM (26) |
| ERR,12 | "Month as at must be in YYYYMM format." | SGM525 rejects As At | WASYM (26) |
| ERR,13 | "Month as at must be greater than commencement month." | As At <= From | WASYM (26) |
| ERR,14 | "Months difference must not be greater than 13 months." | (As At - From) > 12 | WASYM (26) |
| ERR,15 | "You are not authorised to access this school." | Declared only; the sole use is in commented-out code (see section 23) | -- |
| ERR,16 | "Commencement month to must not be blank !" | To month blank | WTOYM (27) |
| ERR,17 | "Commencement month to must be in YYYYMM format." | SGM525 rejects To month | WTOYM (27) |
| ERR,18 | "Commencement month to must be >=Commencement month from." | To < From | WTOYM (27) |
| ERR,19 | "Month as at must be >= commencement month to." | As At < To | WASYM (26) |
| ERR,20 | "Teacher # is not valid." | Teacher not in STCMST | WTCNUM (29) |

The DAT506 year-range message is written by DAT506 itself into the error line.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged CLP -- no SGM580/GETUSR call; access enforced by the calling menu and IBM i object authority |
| User resolution | MENUPRF chain by user profile at startup; internal user number 0 when the profile is unknown |
| Per-school authority | Intended check (SCHUAL + SGM527, added 240212) is present in the source but commented out; effective school scope for all-schools runs is Unable to determine from source code |
| Write authority | Screen program writes only to the per-run work-file members (WRKDLC, WRKDPT); batch programs write only to WRKDBT/WRKSSN and print |
| Failure behaviour | Cancel (Cmd01) zeroes the allocated members and removes overrides; no error screen |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SST783CL]
    CLP --> MBRGET[MBRGET member name]
    CLP --> ADDMBR[ADDMBR add members]
    CLP --> MAIN[SST783 main program]
    CLP --> MENU16[MENU16 job queue lookup]
    CLP --> MSGJOBQ[MSGJOBQ job message]
    CLP --> ZAPMBR[ZAPMBR zero members]
    CLP --> JQ[SST784JQ batch driver, job RET_DRP]
    JQ --> SST791[SST791 class extraction, not staged]
    JQ --> SST784[SST784 aggregation]
    JQ --> SST785[SST785 report 1 print, not staged]
    JQ --> SST786[SST786 report 2 print, not staged]
    MAIN --> SST632[SST632 multi-school]
    MAIN --> SST633[SST633 multi-course]
    MAIN --> UTILS[ARR004, SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE]
    MAIN -. commented out .-> AUTH[SGM527 + SCHUAL]
    SST784 --> FILES[(SGMCLS, SSTMTML2, SGMCLJL1, SGMCCU, SGMCCT, WRKDBT, WRKSSN, WRKDLC)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | SST783CL | 1 |
| 2 | MBRGET, ADDMBR, SST783, MENU16, MSGJOBQ, ZAPMBR, SST784JQ | 2 |
| 3 | SST632, SST633, ARR004, SGM525, DAT505-DAT507, DATE10, DATGET, DATCHG, IDATE, SST791, SST784, SST785, SST786 | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SST783FM screen file] --> RPG[SST783]
    CLP[SST783CL] --> RPG
    CLP --> CHAIN1[MBRGET, ADDMBR, MENU16, MSGJOBQ, ZAPMBR]
    RPG --> TBLSTR[(TBLSTR)]
    RPG --> SGMCCUL1[(SGMCCUL1)]
    RPG --> STCMST[(STCMST)]
    RPG --> MENUPRF[(MENUPRF)]
    RPG --> MENUCTL[(MENUCTL)]
    RPG --> WRKS[(WRKDLC, WRKDPT)]
    RPG --> SST632[SST632]
    RPG --> SST633[SST633]
    RPG --> UTILS[ARR004, SGM525, DAT505, DAT506, DAT507, DATE10, DATGET, DATCHG, IDATE]
    CLP --> JQ[SST784JQ]
    JQ --> ADDLFMBR[ADDLFMBR]
    JQ --> SST791[SST791 not staged]
    JQ --> SST784[SST784]
    JQ --> PRT[SST785/SST786 + PRTF, not staged]
    JQ --> WRKB[(WRKDBT, WRKSSN, WRKSSNL2)]
    SST784 --> FILES[(SGMCLS, SSTMTML2, SGMCLJL1, SGMCCU, SGMCCT)]
```

Not staged: SST791, SST785, SST786, printer files SST785RP/SST785R2/SST786RP, work
file definitions WRKSSN/WRKSSNL2. All other dependencies are staged.

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III and OPM
  CL. Programs reference database files and other programs by simple name without
  library qualification, consistent with OPM binding.
- **Screen processing:** classic work-station display file, single record (SCRN1),
  KEEP/BLINK, command-key routing (Cmd01/02/04/07), per-field highlight indicators
  21-29 and 31/32.
- **Data access:** keyed chains for reference lookups; sequential SETLL/READ loop for
  the all-schools selection; batch reads by class number.
- **Controller pattern:** two-phase controller (member allocation + interactive ->
  job submission). No authentication phase in the staged source.
- **Batch pattern:** per-run multi-member work files (MBRGET/ADDMBR/ADDLFMBR/
  ZAPMBR lifecycle), OPNQRYF filtered views, OVRPRTF page overrides, independent
  print programs per report.
- **Error model:** screen-level compile-time message table with field highlighting;
  DAT506 writes its own message text into the error line.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including validation chain, submission, and batch chain |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu through controller to batch and leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A / 12.8 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: one screen program with a long validation chain and a selection-write
  subroutine (WRTDTA); two batch components (CL driver + aggregation RPG with
  subroutines GETCLS, GETCL2, WRTSSN, STREND, MOVVAL).
- Control flow is tag/goto based, typical of OPM RPG III.

### 23.2 Notable Patterns

- No authentication gate in the controller (no SGM580/GETUSR); consistent with the
  report-family pattern of menu-level access control.
- Per-run member lifecycle (MBRGET -> ADDMBR/ADDLFMBR -> overrides -> ZAPMBR) shared
  between controller and batch driver; the same member name travels as a parameter.
- Job queue resolved dynamically via CTLQS/MENU16 option 9322 rather than hard-coded.
- Fixed 15-month column layout in WRKSSN (active columns 1-15, dropout columns
  21-35 region per MOVVAL) predates the current 12-month validation limit.
- Two date representations in play: YYYYMM months on screen and YYYYMMDD dates in
  the class master, converted via the shared date utilities.

### 23.3 Missing Documentation

- SST791 (class extraction) not staged: its exact handling of the WRKDLC/WRKDPT
  selections and the WRKDBT record layout it writes are Unable to determine from
  source code.
- SST785/SST786 and printer files SST785RP/SST785R2/SST786RP not staged: report
  column layouts cannot be documented.
- WRKSSN/WRKSSNL2 definitions not staged: count-column layout inferred from usage.
- STCMST and base SGMCLJ definitions not staged.

### 23.4 Commented-out / Removed Code

- **School authority check disabled:** in SST783.RPG the per-school authority block
  (CHAIN SCHUAL + CALL SGM527, change dated 240212 "Include check for sales
  team/staff file for user access stores") is commented out in both the single-school
  validation (CHKSTR) and the all-schools loop (WRTDTA). The F-spec for SCHUAL is
  likewise commented. The surviving OUTCDA = 'Y' test in WRTDTA is set by no active
  code, so the effective school set for an all-schools run is Unable to determine
  from source code.
- **Unreachable error:** ERR,15 ("You are not authorised to access this school.")
  is declared but its only use is in the commented-out block.
- **Message/behaviour mismatch:** ERR,14 reads "13 months" while the enforced span
  limit is a difference greater than 12 months.
- **Duplicate sort key:** the report 2 OPNQRYF lists the course name key (SSNCSM)
  twice; the intended second key is probably the course unit name (SSNUSM).
- **Screen TEXT label:** the DSPF record TEXT reads "Event performance reporting
  selection screen" -- a label carried over from a related report; the module is
  the Enrolment & Dropout By Comm. Month selection screen.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SGMCLS | Read (OPNQRYF filter, batch) | Available | Staged in _SUBPROGRAMS\SGMCLS.pf |
| SSTMTML2 | Read (by class, batch) | Available | Staged in _SUBPROGRAMS\SSTMTML2.lf over SSTMTM.pf |
| SSTMTM | (base of SSTMTML2) | Available | Staged in _SUBPROGRAMS\SSTMTM.pf |
| SGMCLJL1 | Read (by class, batch) | Available | Staged in _SUBPROGRAMS\SGMCLJL1.lf; base SGMCLJ not staged |
| TBLSTR | Read | Available | Staged in _SUBPROGRAMS\TBLSTR.pf |
| STCMST | Read | Not found | Definition not staged |
| SGMCCU | Read (batch) | Available | Staged in _SUBPROGRAMS\SGMCCU.pf |
| SGMCCUL1 | Read | Available | Staged in _SUBPROGRAMS\SGMCCUL1.lf |
| SGMCCT | Read (batch) | Available | Staged in _SUBPROGRAMS\SGMCCT.pf |
| MENUPRF | Read | Available | Staged in _SUBPROGRAMS\MENUPRF.pf |
| MENUCTL | Read | Available | Staged in _SUBPROGRAMS\MENUCTL.pf |
| SCHUAL | (commented-out use) | Available | Staged in _SUBPROGRAMS\SCHUAL.pf |
| WRKDLC / WRKDPT | Read-write (per-run member) | Available | Staged in _SUBPROGRAMS (.pf) |
| WRKDBT | Read-write (per-run member) | Available | Staged in _SUBPROGRAMS\WRKDBT.pf (shared multi-member file; header "School Debtor Trx File") |
| WRKSSN / WRKSSNL2 | Read-write (per-run member) | Not found | Definitions not staged |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SST783 / SST784 / SST784JQ | This module | This module |
| MBRGET | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Add work-file member | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | Add logical work-file member | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Zero work-file member | Available (staged in _SUBPROGRAMS) |
| MENU16 | Job queue lookup (option 9322) | Available (staged in _SUBPROGRAMS; also SST930 folder) |
| MSGJOBQ | Job message | Available (staged in _SUBPROGRAMS) |
| SST632 | Multi-school selection | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course unit selection | Available (staged in _SUBPROGRAMS) |
| ARR004 | Teacher full name | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar month validation | Available (staged in _SUBPROGRAMS) |
| SGM527 | School authority (commented out) | Available (staged in _SUBPROGRAMS) |
| DAT505 / DAT506 / DAT507 | Date handling | Available (staged in _SUBPROGRAMS) |
| DATE10 / DATGET / DATCHG | Date handling | Available (staged in _SUBPROGRAMS) |
| IDATE | Run-date validity | Available (staged in _SUBPROGRAMS) |
| SST791 | Class extraction | Not found |
| SST785 | Report 1 print | Not found |
| SST786 | Report 2 print | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST783FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| SST785RP / SST785R2 / SST786RP | Not found (not staged) |

### A.5 Summary

16 database/work files (12 available: SGMCLS, SSTMTML2, SSTMTM, SGMCLJL1, TBLSTR,
SGMCCU, SGMCCUL1, SGMCCT, MENUPRF, MENUCTL, SCHUAL, WRKDLC/WRKDPT/WRKDBT counted
individually; 3 not found: STCMST, WRKSSN, WRKSSNL2). 23 programs in the call map
(16 available, 3 not found: SST791, SST785, SST786, plus the 4 IBM i command groups
not counted). 1 display file (staged). 3 printer files not staged.

---

## Appendix B: Source Code Listing

| File | Lines (staged) | Staged Path |
|---|---|---|
| SST783CL.CLP | 103 | 01_SOURCE_FILE\SST783_Enrolment_Dropout_By_Comm_Month\SST783CL.CLP |
| SST783.RPG | 602 | 01_SOURCE_FILE\SST783_Enrolment_Dropout_By_Comm_Month\SST783.RPG |
| SST783FM.DSPF | 140 | 01_SOURCE_FILE\SST783_Enrolment_Dropout_By_Comm_Month\SST783FM.DSPF |
| SST784.RPG | 456 | 01_SOURCE_FILE\SST783_Enrolment_Dropout_By_Comm_Month\SST784.RPG |
| SST784JQ.CLP | 112 | 01_SOURCE_FILE\SST783_Enrolment_Dropout_By_Comm_Month\SST784JQ.CLP |

Full text of every file is in the staged source folder; line references in this
document point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SST783CL (7 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | Work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Create WRKDPT/WRKDLC members | Available (staged in _SUBPROGRAMS) |
| SST783 | Selection screen (returns cancel code + member) | This module |
| MENU16 | Resolve print job queue (option 9322) | Available (staged) |
| MSGJOBQ | Job message "Ret_Drp" | Available (staged) |
| ZAPMBR | Zero members on cancel | Available (staged in _SUBPROGRAMS) |
| (SBMJOB) | Submit SST784JQ as RET_DRP | IBM i command |

### D.2 SST783 (8 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SST632 | Multi-school selection (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course unit selection (Cmd04) | Available (staged in _SUBPROGRAMS) |
| ARR004 | Teacher full name | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar month validation | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year range (own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | YMD/DMY conversion | Available (staged in _SUBPROGRAMS) |
| DATE10 / DATGET / DATCHG | Current date handling | Available (staged in _SUBPROGRAMS) |
| DAT505 / IDATE | Run-at date validity | Available (staged in _SUBPROGRAMS) |
| SGM527 | School authority (COMMENTED OUT) | Available (staged in _SUBPROGRAMS) |

### D.3 SST784JQ (5 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET / ADDMBR / ADDLFMBR | Create WRKDBT/WRKSSN/WRKSSNL2 members | Available (staged in _SUBPROGRAMS) |
| SST791 | Extract class set into WRKDBT | Not found |
| SST784 | Aggregation into WRKSSN | This module |
| SST785 | Report 1 print | Not found |
| SST786 | Report 2 print | Not found |
| ZAPMBR | Zero members at end | Available (staged in _SUBPROGRAMS) |

*End of SST783 Complete Functional Specification (Business View v2.0)*

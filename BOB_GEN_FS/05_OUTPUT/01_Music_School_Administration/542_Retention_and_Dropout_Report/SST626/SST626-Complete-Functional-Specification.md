# SST626 -- Retention and Dropout Report
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 9A / 12.15 |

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

The Retention and Dropout Report module (S542, primary program SST626) lets a school
administration user request retention and dropout statistics for a period defined by a
Start From Commencement Month and a Report Month As At (the As-At month must be later
and the gap must not exceed 12 months). The user may restrict the reports to one
school (or multi-select schools) and to one course unit (or multi-select course
units); a blank selection means "all". The user marks one or more of five reports
with X: (1) Active Students Count By Course Unit, (2) Active Students Count By Course
Unit (Termly), (3) Active Students Count By Teacher Number, (4) Dropout By Course Unit
(Last 3 months), (5) Dropout By Teacher Number (Last 3 months). On Accept, the
selection is stored in per-request working-file members and one batch job (RET_RPT)
is submitted -- immediately or scheduled. The batch job converts the period into a
class commencement date window on the class master, expands blank selections
(all schools / all course units, the latter driven by the user's base access),
extracts the matching class records into a working file, and runs the selected report
programs in a fixed sequence. The report programs themselves are not staged (Not
found); their internal logic is Unable to determine from source code.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST626CL.CLP | 88 | CL entry wrapper: allocates working-file members, runs the panel, submits the batch job, cleans up |
| SST626.RPG | 586 | Panel program: entry authorisation gate, selection, validation, working-list write |
| SST626FM.DSPF | 146 | Selection screen (record format SCRN1) |
| SST627.RPG | 172 | Batch extractor: expands all-schools/all-course-units, loads class records to WRKDBT |
| SST627JQ.CLP | 133 | Batch job wrapper: builds the date window, dispatches the selected reports, releases members |

### 1.2 Scope

In scope: the interactive-to-batch chain (SST626CL, SST626, SST627JQ, SST627) and its
documented behaviour, including the report dispatch sequence. Out of scope: the multi-
selection sub-screens SST632/SST633 (staged separately) and the report/extraction
programs SST634/635/636/637/629/630/631/748 (not staged).

## 2. Program Overview

### 2.1 SST626CL.CLP (entry wrapper)

Allocates one working-file member name (MBRGET) and adds it to the working course-unit
list (WRKDPT) and working school list (WRKDLC), overriding both files. Calls the panel
SST626 with the multi-school flag, multi-course-unit flag, commencement month, As-At
month, the five report flags, the run-at date/time and a cancel/accept code. On CANCEL
it deletes the two list members and removes all overrides. Otherwise it resolves the
batch run queue (MENU16, option value 9322), submits job RET_RPT with the period, the
selection flags and the member name (SCDDATE/SCDTIME when a run-at date was entered,
immediately otherwise), and announces the job (MSGJOBQ 'Ret_Rpt'). The wrapper
performs no authorization call.

### 2.2 SST626.RPG (panel program)

Chains MENUCTL (chain key 1) and MENUPRF (user id) to obtain the menu user number.
INIT performs the entry authorisation gate (SCHUCT chain; SGM580 call for listed
users, program 'SST626', group 'SCH', minimum level 9, followed by panel exit; for
unlisted users an internal flag from the subscription level A/S), sets the screen
title and system date, and defaults the As-At month to the current system year-month
(DATE10 + DAT507). The screen loop: Cmd01 cancels; Cmd02 calls SST632 (multi-school);
Cmd04 calls SST633 (multi-course-unit); Cmd07 runs the validations (CHKSTR, CHKCRU,
commencement month, As-At month, month difference, report selection, run-at
date/time), writes the single selections to the working lists (WRTDTA) and returns
ACCEPT. Subroutines: INIT, WRTDTA, CHKSTR, CHKCRU. Source modification history
includes 080705 (report 5, school subtotals), 290506/140906 (base access check),
090312 (sales team/staff access check -- related code commented out).

### 2.3 SST626FM.DSPF (screen)

24x80 screen, message line at row 24. Record format SCRN1 carries: system name, title
("School Retention Report"), school number (3 digits) with name, course unit (8
alphanumeric) with description, Start From Commencement Month (YYYYMM), Report Month
As At (YYYYMM), five report X-flag fields with their report labels, Run at Date
(DD/MM/YYYY), Run at Time (HH:MM:SS), system date/time, error message line and the
command line (Cmd01 Return, Cmd02 Multi School, Cmd04 Multi Course Unit, Cmd07 Accept
Selections). Labels confirm "(Blank = all)" (course unit) and "(Blank = all
authorised schools)" (school).

### 2.4 SST627.RPG (batch extractor)

Receives the multi-school and multi-course-unit flags (N = blank at the panel =
all). Clears the working class list member (WRKDBT). Chains MENUPRF for the menu user
number. If the school flag is N, loops the school master (TBLSTR) and writes every
school passing the authorisation-flag gate (the SGM527 call is commented out) to
WRKDLC. If the course unit flag is N, builds the working course-unit list from the
user's authorised bases (SCHUCT subscription level A or S; SGMBSE base loop with major
base non-zero; SCHCPD skip for level S; SGMCCTL3 courses by base; SGMCCUL2 course
units by course). Finally reads the class master (opened as a date-windowed query
file by the job wrapper) and writes one WRKDBT row (school number, class number,
commencement date, course unit number) per class whose course unit and school are on
the working lists.

### 2.5 SST627JQ.CLP (batch job wrapper)

Receives the period, selection flags and member name. Creates working members
(ADDMBR) for WRKDBT and WRKSCN and LF members (ADDLFMBR) for WRKSCNL1/WRKSCNL2;
overrides all working files to the member. Computes the window: first day of the
commencement month (YYYYMM*100+01) and day 31 of the As-At month (YYYYMM*100+31);
opens the class master through OPNQRYF with the commencement date in that window
(SHARE *YES). Clears WRKDBT and calls the extractor SST627. Then dispatches the
selected reports: REP1 or REP2 -> CLRPFM WRKSCN + SST635, then SST634 (REP1) or
SST748 (REP2); REP3 -> CLRPFM WRKSCN + SST637 + SST636; REP4 or REP5 -> CLRPFM
WRKSCN + SST629 (As-At period), then SST630 (REP4) or SST631 (REP5). On completion
removes all overrides and deletes the six working members (ZAPMBR).

### 2.6 Report/extraction programs (not staged)

SST634, SST635, SST636, SST637, SST629, SST630, SST631 and SST748 are called by
SST627JQ but are absent from staging. Their behaviour (extraction logic, report
layouts, printer files) is Unable to determine from source code; only their report
titles (screen labels and CLP comments) are known.

## 3. Functional Specification

### 3.1 Selection screen

The screen shows: School (blank = all authorised schools; a single school is
validated against the school master and its name displayed), Course Unit (blank =
all; validated against the course unit master, with the base-access and course-control
checks), Start From Commencement Month (mandatory, no default), Report Month As At
(defaults to the current system year-month), five report X-flags, Run at Date and Run
at Time (both optional). Error messages appear on the message line with the screen
re-displayed.

### 3.2 Entry authorisation gate

At initialisation the menu user number is chained on SCHUCT. If the user is on the
list, SGM580 is called (program 'SST626', user group 'SCH', minimum level 9) and the
panel then exits without displaying the screen (the cancel/accept code stays at its
initial CANCEL value). Users not on the list proceed to the screen; for them an
internal flag (off when the subscription level is A) enables the per-base course-unit
access check.

### 3.3 Multi-selection commands

Cmd02 opens the multi-school selection screen (SST632): on selection the single-school
field is cleared, the school name shows "Multi-selected" and the field becomes
write-protected. Cmd04 opens the multi-course-unit selection screen (SST633) with the
same multi-selected/write-protect behaviour for the course-unit fields. Both sub-
screens write their selections to the working lists.

### 3.4 Accept processing and validation

On Cmd07, in order: the entered school must exist (ERR01); the entered course unit
must exist (ERR02), its course code must not appear on the SGMCCT list (ERR18), and
the base-access check applies (ERR16) for flagged users; the commencement month must
be non-blank and a valid year-month (ERR09/ERR10, plus the shared year-range
validator); the As-At month must be non-blank and valid (ERR11/ERR12); the As-At month
must be later (ERR13) and the gap at most 12 months (ERR14); at least one report flag
must be X (ERR03); the run-at date/time pair is validated (ERR05-ERR08). On success
the single selections are written to the working lists (blank selections leave the
flags at N so the batch extractor expands "all") and the panel returns ACCEPT.

### 3.5 Batch job and report dispatch

The CL wrapper resolves the run queue (menu control option 9322) and submits job
RET_RPT (immediate or scheduled), announcing it with a job queue message. The job
builds the class commencement date window, expands blank selections, extracts the
matching class records to WRKDBT, and runs the selected reports in the fixed
sequence: reports 1/2 (with SST635 extraction first), report 3 (SST637 then SST636),
reports 4/5 (SST629 extraction first). The job then releases all working members.
There is no on-screen completion confirmation.

## 4. Logical Application Structure

| Component | Type | Responsibility |
|---|---|---|
| SST626CL | CL program | Entry point; member allocation; job submission; cleanup |
| SST626 | RPG panel | Entry gate, screen, validation, selection capture |
| SST632 / SST633 | RPG sub-screens (external) | Multi-school / multi-course-unit selection |
| SST627JQ | CL job wrapper | Date window, working members, report dispatch, cleanup |
| SST627 | RPG batch extractor | All-selection expansion, class record extraction |
| SST634/635/636/637/629/630/631/748 | RPG (Not found) | The five reports and their extractions |
| WRKDLC / WRKDPT | Working files | Per-request school / course-unit selection lists |
| WRKDBT | Working file | Extracted class records |
| WRKSCN / WRKSCNL1 / WRKSCNL2 | Working files (+ LF) | Prepared for the report programs |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user selects the menu. The CL wrapper allocates a working member and opens the
panel. The panel runs the entry authorisation gate; for users who pass, the selection
screen is shown with the As-At month defaulted. The user may multi-select schools
(Cmd02) and/or course units (Cmd04), marks the required reports, then Accept (Cmd07).
The panel validates all entries; on any failure the error is shown and the screen
re-displays. On success the single selections are written to the working lists and
the panel returns ACCEPT. The CL wrapper resolves the run queue and submits RET_RPT
(immediate or scheduled) and announces it. The batch job opens the class master with
the period window, runs the extractor (which expands blank selections and loads
WRKDBT), then dispatches the selected reports in the fixed sequence. The job releases
all working members. If the user pressed Return, the wrapper deletes the list members
and exits without submitting.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[User selects menu Retention and Dropout Report] --> B[CL wrapper allocates working file members]
  B --> C[Panel entry authorisation check SCHUCT and SGM580]
  C --> D[Panel shows school, course unit, months, report flags]
  D --> E{User accepts Cmd07}
  E -->|Cmd01 Return| F[CL wrapper releases members]
  E -->|No| D
  E -->|Yes| G[Validate school ERR01 and course unit ERR02/ERR16/ERR18]
  G -->|invalid| H[Show error, re-display]
  H --> D
  G -->|valid| I[Validate months ERR09 to ERR14 and report selection ERR03]
  I -->|invalid| H
  I -->|valid| J[Validate run at date/time ERR05 to ERR08]
  J -->|invalid| H
  J -->|valid| K[Write single selections to working lists]
  K --> L[Submit batch job RET_RPT immediate or scheduled]
  L --> M[Batch job builds date window on class master]
  M --> N[Extractor expands all schools and all course units]
  N --> O[Extractor loads matching class records to WRKDBT]
  O --> P[Run selected report programs in fixed sequence]
  P --> Q[Release all working members, spool reports]
```

## 6. Decision Logic

| ID | Decision | Outcomes |
|---|---|---|
| D-01 | Entry gate: user on SCHUCT? | Yes = SGM580 call then panel exit; No = proceed, flag from subscription level |
| D-02 | Panel command key | Return = cancel; Multi School / Multi Course Unit = open sub-screen; Accept = validate and submit |
| D-03 | Sub-screen returned a selection (Y/N) | Y = mark multi-selected and write-protect; N = restore single-entry mode |
| D-04 | Entered school exists in the school master | Yes = load name; No = ERR01 |
| D-05 | Entered course unit exists in the course unit master | Yes = load description, continue; No = ERR02 |
| D-06 | Course unit's course code found on SGMCCT | Yes = ERR18; No = continue |
| D-07 | Base-access flag raised and base not held (SCHCPD) | Yes = ERR16; No = continue |
| D-08 | Commencement month blank / invalid | ERR09 / ERR10 (or DAT506 text) |
| D-09 | As-At month blank / invalid | ERR11 / ERR12 (or DAT506 text) |
| D-10 | As-At month not later than commencement month | ERR13 |
| D-11 | Month difference (mod 88) greater than 12 | ERR14 |
| D-12 | No report flag is X | ERR03 |
| D-13 | Run-at date/time validation | Both zero = skip; otherwise ERR05-ERR08 per BR-011/BR-012 |
| D-14 | Run-at date present in CL wrapper | Yes = scheduled submission; No = immediate |
| D-15 | Extractor: school flag N (blank school) | Yes = all-schools TBLSTR loop into WRKDLC |
| D-16 | Extractor: course unit flag N (blank course unit) | Yes = user-base-driven expansion into WRKDPT |
| D-17 | Extractor: class row course unit on list and school on list | Yes = write WRKDBT row; No = skip |
| D-18 | Job: which reports selected | REP1/2 -> SST635 + SST634/SST748; REP3 -> SST637 + SST636; REP4/5 -> SST629 + SST630/SST631 |

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| Panel initialisation | User on SCHUCT | SGM580 call, then panel exit (CANCEL) |
| Panel open, single school mode | Cmd02 returns a selection | Panel open, multi-school mode (write-protected) |
| Panel open, multi-school mode | Cmd02 returns no selection | Panel open, single school mode |
| Panel open, single course unit mode | Cmd04 returns a selection | Panel open, multi-course-unit mode (write-protected) |
| Panel open, multi-course-unit mode | Cmd04 returns no selection | Panel open, single course unit mode |
| Panel open, valid input | Cmd07 | Working lists written; job submitted; panel exits |
| Panel open, invalid input | Cmd07 | Error shown; panel re-displays |
| Panel open | Cmd01 | Members released; no job submitted |
| Job in queue | Job runs | Extraction + reports; members deleted |

## 8. Business Rules

### BR-001: Start From Commencement Month is mandatory and must be a valid year-month
The field is user-entered (no default). A blank value stops processing with
"Commencement month start from must not be blank !" (ERR09). A value that is not a
valid year-month is rejected with "Commencement month must be in YYYYMM format."
(ERR10); the shared year-range validator (DAT506) can reject it with its own text.
Source: SST626.RPG (WFRYM validation, ERR,9/ERR,10 moves, CALL SGM525/DAT506); error
table lines 577-578.

### BR-002: Report Month As At is mandatory, must be a valid year-month, and defaults to the current system year-month
The field is pre-filled with the current system year-month (DATE10 + DAT507 in INIT).
A blank value gives "Month as at must not be blank !" (ERR11); a bad format gives
"Month as at must be in YYYYMM format." (ERR12); the year-range validator (DAT506)
can reject it with its own text.
Source: SST626.RPG (WASYM validation, INIT default); error table lines 579-580.

### BR-003: Month As At must be later than the commencement month
A Month As At that is not greater than the commencement month is rejected with
"Month as at must be greater than commencement month." (ERR13).
Source: SST626.RPG (WASYM IFLT WFRYM check); error table line 581.

### BR-004: The period must not exceed 12 months
The month difference (As-At minus commencement, reduced by whole 88-month cycles)
must not be greater than 12; otherwise "Months difference must not be greater than 12
months." (ERR14).
Source: SST626.RPG (WMDIFF SUB/DOWGT 88/IFGT 12 block); error table line 582.

### BR-005: At least one report must be selected
If none of the five report flags is X, processing stops with "At least one report
must be selected." (ERR03). Flags must be X or blank.
Source: SST626.RPG (WREP1..WREP5 all-not-X check); error table line 571.

### BR-006: The entered school must exist; blank means all schools
When a single school is entered it is checked against the school master (TBLSTR); a
school that does not exist is rejected with "School selected does not exist." (ERR01).
A blank school means all authorised schools (expanded by the batch extractor, see
BR-013).
Source: SST626.RPG (CHKSTR); error table line 569; SST627.RPG (all-schools loop).

### BR-007: The entered course unit must exist; blank means all course units
When a single course unit is entered it is matched against the course unit master
(SGMCCUL1) by course unit number; a course unit that does not exist is rejected with
"Course unit selected does not exist." (ERR02). A blank course unit means all (see
BR-013 for the batch expansion).
Source: SST626.RPG (CHKCRU); error table line 570; SST627.RPG (all-course-units loop).

### BR-008: The selected course unit must not carry a course code on the blocked list
When a course unit exists, the course code derived from it is looked up in the course
control table (SGMCCT); if a record is found the selection is rejected with "Course
code does not exist for course unit selected." (ERR18). (The business meaning of the
SGMCCT table is not documented in the staged source.)
Source: SST626.RPG (CHKCRU, SGCNUM CHAINSGMCCT 91 -> ERR,18); error table line 586.

### BR-009: Base access to the selected course unit is checked
For users who are not on the school user control list (SCHUCT) and whose subscription
level is not A, the user must have base access to the course unit's base -- otherwise
"You are not authorised to access this course unit." (ERR16) is shown. Users found on
SCHUCT with subscription level A skip this check.
Source: SST626.RPG (INIT SCHUCT chain, indicator 51 from SUSBSL; CHKCRU KEYS2
CHAINSCHCPD -> ERR,16); error table line 584.

### BR-010: School-level authorisation (ERR15) is defined but its check is commented out
The error table carries "You are not authorised to access this school." (ERR15) and
the 220212 change added a sales-team/staff access check, but the SGM527 call and the
SCHUAL chain that would raise ERR15 are commented out in the staged source (both in
the panel CHKSTR and in the batch all-schools loop), while the active OUTCDA gate is
never set. The live enforcement cannot be traced from the staged files (see Known
Gaps).
Source: SST626.RPG / SST627.RPG (commented SGM527/OUTCDA blocks); error table line 583.

### BR-011: Run at Date must be valid and not in the past
A run-at date is optional. When entered, it is validated as a calendar date (DAT505 +
IDATE; failure gives "Invalid Run at Date entered." ERR05), checked by the year-range
validator (DAT506), converted (DATCHG) and compared with the current date -- a run-at
date earlier than the current date is rejected with "Run at Date cannot be before
Current Date." (ERR06). A blank run-at date with a non-zero run-at time also fails
with ERR05. Scheduling a later (future) date is allowed.
Source: SST626.RPG (run-at date validation, ERR,5/ERR,6); error table lines 573-574.

### BR-012: Run at Time rules
When a run-at date is entered, the time must be non-zero (zero time gives "Run at
Time can only be 0 if the Run at Date is blank." ERR07); the time is range-checked as
HHMMSS (ERR08 "Invalid Run at Time entered.", including minutes/seconds above 59) and
a time earlier than the current time on the same day is rejected with ERR08. When the
run-at date is blank, the time must be zero (a non-zero time fails with ERR05).
Source: SST626.RPG (run-at time validation, ERR,7/ERR,8); error table lines 575-576.

### BR-013: Batch expansion of "all schools" and "all course units"
In the batch job, when the school flag is N (blank school at the panel), the
extractor loops the school master (TBLSTR) and writes every school that passes the
authorisation-flag gate (see BR-010) to the working school list. When the course unit
flag is N (blank course unit), the extractor builds the working course-unit list from
the user's authorised bases: it reads the user's school user control record
(subscription level A or S), loops the bases, skips bases the user does not hold
(subscription S requires a base access record in SCHCPD; major base number non-zero
is required), and writes one working row per course unit found under those bases'
courses.
Source: SST627.RPG (MTRNUM 'N' TBLSTR loop; MCRSCD 'N' SCHUCT/SGMBSE/SCHCPD/
SGMCCTL3/SGMCCUL2 loops).

### BR-014: The report period is applied as a class commencement date window
The batch wrapper converts the commencement month to its first day (YYYYMM*100+01)
and the As-At month to its 31st (YYYYMM*100+31) and opens the class master (SGMCLS)
through a query file that keeps only classes whose commencement date falls inside
that window.
Source: SST627JQ.CLP (FRDATE/ASDATE, OPNQRYF on SGMCLS, SCLASD *GE/*LE).

### BR-015: Class records are extracted to a working file for the selected scope
The extractor reads the (date-windowed) class master and writes one working record per
class whose course unit is on the working course-unit list and whose school is on the
working school list (school number, class number, commencement date, course unit
number).
Source: SST627.RPG (SGMCLS read loop, WRKDPT/WRKDLC chains, WRITERWRKDBT).

### BR-016: One batch job per accepted request
On Accept the CL wrapper submits a single job named RET_RPT carrying the period, the
selection flags and the working member name; if a run-at date was entered the job is
scheduled with SCDDATE/SCDTIME, otherwise it runs immediately. The run queue comes
from the menu control utility (MENU16, option value 9322) and the submission is
announced with a job queue message (MSGJOBQ, job 'Ret_Rpt').
Source: SST626CL.CLP (MENU16 9322, SBMJOB RET_RPT, SCDDATE/SCDTIME, MSGJOBQ).

### BR-017: The selected reports are produced in a fixed sequence
Within the batch job: if report 1 or 2 is selected, a first extraction (SST635) runs
and then report 1 (SST634, by course unit, commencement month, school) or report 2
(SST748, termly variant); if report 3 is selected, SST637 then SST636 run (by teacher
number, course unit, school); if report 4 or 5 is selected, a second extraction
(SST629, student class records for the As-At period) runs and then report 4 (SST630,
by course unit, commencement month, school) or report 5 (SST631, by teacher number,
course unit, school, commencement month, class number). The report programs
themselves are not staged; their internal logic is Unable to determine from source
code.
Source: SST627JQ.CLP (REP1..REP5 IF blocks and CALLs).

### BR-018: Entry authorisation via SGM580 for users on the school user control list
At panel initialisation the user's menu user number is looked up in the school user
control file (SCHUCT). If the user is on the list, the shared school-user authority
program (SGM580) is called with program name 'SST626', user group 'SCH' and minimum
level 9, after which the panel exits without displaying the screen. Users not on the
list proceed to the screen (with the base-access rule of BR-009 applying when their
subscription level is not A). The business intent of the SCHUCT gate (why the panel
exits after SGM580 for listed users) is Unable to determine from source code.
Source: SST626.RPG (INIT: CHAINSCHUCT, CALL SGM580 PARM 'SCH'/9/'SST626', GOTO END).

### BR-019: Working members are created and released at both ends
The CL wrapper allocates the member (MBRGET) and adds it to the working course-unit
and school lists (ADDMBR); the batch job additionally creates members (and LF
members) for the working class, scan and scan-list files. On cancel the panel path
deletes the two list members; the batch job always deletes all six members and
removes overrides on completion.
Source: SST626CL.CLP (MBRGET/ADDMBR/ZAPMBR); SST627JQ.CLP (ADDMBR/ADDLFMBR/ZAPMBR).

## 9. User Stories

### Epic 1: Request the retention/dropout reports

#### US-001 | Request retention/dropout reports for a period with school and course unit scope

As a school administration user,
I want to define a period (Start From Commencement Month and Report Month As At) and
optionally restrict the reports to a school and a course unit, and accept,
So that the retention/dropout statistics are produced for exactly that scope and
period.

Acceptance Criteria:
- The Report Month As At defaults to the current system year-month; both months must
  be non-blank, valid YYYYMM values (ERR09-ERR12).
- The As-At month must be later than the commencement month (ERR13) and the period
  must not exceed 12 months (ERR14).
- A school that does not exist is rejected with "School selected does not exist."
  and a course unit that does not exist with "Course unit selected does not exist."
  (ERR01, ERR02).
- The selected course unit's course code must not appear on the course control list
  (ERR18), and the user must have base access to the course unit's base unless the
  user's subscription level is A (ERR16).
- A blank school means all authorised schools and a blank course unit means all
  (BR-006, BR-007); the batch job expands blank selections (BR-013).

#### US-002 | Multi-select schools or course units

As a school administration user,
I want to pick several schools or several course units instead of typing one,
So that the reports cover exactly the schools/course units I choose.

Acceptance Criteria:
- Cmd02 opens the multi-school selection screen (SST632) and Cmd04 opens the
  multi-course-unit selection screen (SST633); both write their selections to the
  working lists used by the batch job.
- After selection the panel shows the multi-selected state and the corresponding
  single-entry field is write-protected.

#### US-003 | Choose which of the five reports to produce

As a school administration user,
I want to mark one or more of the five reports with X,
So that only the reports I need are produced.

Acceptance Criteria:
- The five reports are: 1. Active Students Count By Course Unit; 2. Active Students
  Count By Course Unit (Termly); 3. Active Students Count By Teacher Number; 4.
  Dropout By Course Unit (Last 3 months); 5. Dropout By Teacher Number (Last 3
  months).
- At least one report flag must be X -- otherwise "At least one report must be
  selected." (ERR03).
- The batch job produces the selected reports in the fixed sequence defined by the
  job wrapper (retention reports 1/2 first, then report 3, then dropout reports 4/5)
  (BR-017).

#### US-004 | Schedule the reports for a later run date and time

As a school administration user,
I want to enter a run-at date and time,
So that the report job runs when I schedule it rather than immediately.

Acceptance Criteria:
- Run at Date and Run at Time are both optional. When a date is entered it must be a
  valid calendar date and not earlier than the current date (ERR05, ERR06) and the
  time must be a valid HH:MM:SS, non-zero, and not earlier than the current time on
  the same day (ERR07, ERR08).
- When a valid run-at date/time is present the CL wrapper schedules the job with
  SCDDATE/SCDTIME; otherwise the job runs immediately (BR-016).

### Epic 2: Batch submission and output

#### US-005 | Receive the reports as a batch job without tying up the workstation

As a school administration user,
I want the reports computed and printed in the background,
So that my workstation is released as soon as I accept.

Acceptance Criteria:
- The CL wrapper submits a single job (RET_RPT) to the run queue resolved from the
  menu control utility (queue reference 9322) and announces it with a job-queue
  message (BR-016).
- The batch job applies the period as a class commencement date window on the class
  master and extracts the matching class records for the selected scope before
  running the reports (BR-014, BR-015).
- The panel returns to the menu immediately after submission; no on-screen
  completion confirmation exists (Known Gaps).
- All working-file members are released by the batch job on completion (BR-019).

## 9A. Embedded ERD (Business View)

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### 9A.0 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| School Master | TBLSTR | SCSRC | School number (inferred) | School existence check; all-schools loop source |
| Course Unit Master | SGMCCUL1 | SCSRC | Course unit number (inferred) | Panel course unit existence check |
| Course Unit by Course | SGMCCUL2 | SCSRC | Course code (inferred) | Batch all-course-unit expansion |
| Course by Base | SGMCCTL3 | SCSRC | Base number (inferred) | Batch all-course-unit expansion |
| Base Master | SGMBSE | SCSRC | Base number (inferred) | Base loop in batch expansion (major base filter) |
| Course Control Table | SGMCCT | SCSRC | Course code (inferred) | Blocked-list check on selected course unit's course code (ERR18) |
| Class Master | SGMCLS | SCSRC | (query-file selection on commencement date) | Date-windowed source of extracted class records |
| School User Control | SCHUCT | SCSRC | User number (inferred) | Entry authorisation gate (SGM580) and subscription level A/S |
| Base Access | SCHCPD | SCSRC | User number + base number (inferred) | Per-base user access check (ERR16) |
| Working School List | WRKDLC | SCSRC (working) | School number | Carries selected schools from panel to batch job |
| Working Course Unit List | WRKDPT | SCSRC (working) | Course unit number | Carries selected course units from panel to batch job |
| Working Class List | WRKDBT | SCSRC (working) | (inferred) | Extracted class records for the reports |
| Working Scan Files | WRKSCN (+ LF WRKSCNL1/WRKSCNL2) | SCSRC (working) | (inferred) | Prepared by the batch job for the report programs |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen text; run-queue resolution (queue ref 9322) |
| Menu Preference | MENUPRF | SCSRC | User id (inferred) | User's menu user number |

### Figure 4 -- Core Structure: Class, Masters, Authorisation, and Working Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolName
    }
    COURSE_UNIT_MASTER {
        string CourseUnitNumber PK
        string CourseCode
        string CourseUnitDescription
    }
    COURSE_UNIT_BY_COURSE {
        string CourseUnitNumber PK
        string CourseCode
    }
    COURSE_BY_BASE {
        string CourseCode PK
        numeric BaseNumber
    }
    BASE_MASTER {
        numeric BaseNumber PK
        numeric MajorBaseNumber
    }
    COURSE_CONTROL {
        string CourseCode PK
    }
    CLASS_MASTER {
        numeric ClassNumber
        numeric SchoolNumber
        string CourseUnitNumber
        numeric ClassCommencementDate
    }
    SCHOOL_USER_CONTROL {
        numeric UserNumber PK
        string SubscriptionLevel
    }
    BASE_ACCESS {
        numeric UserNumber
        numeric BaseNumber
    }
    WORKING_SCHOOL_LIST {
        numeric SchoolNumber
    }
    WORKING_COURSE_UNIT_LIST {
        string CourseUnitNumber
    }
    WORKING_CLASS_LIST {
        numeric SchoolNumber
        numeric ClassNumber
        numeric ClassCommencementDate
        string CourseUnitNumber
    }
    WORKING_SCAN_FILE {
        string ScanLines
    }
    CLASS_MASTER }o--|| SCHOOL_MASTER : "class belongs to school"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "class of course unit"
    COURSE_UNIT_MASTER }o--|| COURSE_CONTROL : "course code checked against"
    COURSE_BY_BASE }o--|| BASE_MASTER : "course under base"
    COURSE_UNIT_BY_COURSE }o--|| COURSE_BY_BASE : "unit of course"
    BASE_ACCESS }o--|| BASE_MASTER : "user base access"
    SCHOOL_USER_CONTROL ||--o{ BASE_ACCESS : "user holds base access"
    WORKING_SCHOOL_LIST }o--|| SCHOOL_MASTER : "selected school"
    WORKING_COURSE_UNIT_LIST }o--|| COURSE_UNIT_MASTER : "selected course unit"
    WORKING_CLASS_LIST }o--|| CLASS_MASTER : "extracted rows"
    WORKING_CLASS_LIST ||--o{ WORKING_SCAN_FILE : "feeds reports"
```

> **Rendering note:** relationships are application-level reads inside SST626 (panel)
> and SST627 (batch extractor); join keys are inferred from RPG chain/read usage
> because the file definitions are not staged.

### 9A.1 School Master (TBLSTR)

**Purpose:** Register of schools. Used for the school existence check and for the
all-schools loop in the batch extractor.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field, inferred) | Numeric (inferred) | PK (inferred) | 3-digit school field on the panel; written to the working school list |
| School Name | (inferred) | Character (inferred) | -- | Displayed on the panel after a valid single-school entry |

### 9A.2 Course Unit Master (SGMCCUL1)

**Purpose:** Register of course units. Used for the panel course-unit existence check
and to derive the course code and description.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | (course unit key, inferred) | Character 8 (inferred) | PK (inferred) | Panel course unit field; written to the working course-unit list |
| Course Code | (inferred) | Character (inferred) | -- | Derived from the selected course unit; checked against SGMCCT |
| Course Unit Description | (inferred) | Character 40 (inferred) | -- | Displayed on the panel |

### 9A.3 Course Unit by Course (SGMCCUL2)

**Purpose:** Course units addressed by course code; used in the batch all-course-unit
expansion.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Code | (inferred) | Character (inferred) | Position key | SETLL position from the course-by-base loop |
| Course Unit Number | (inferred) | Character (inferred) | PK (inferred) | Written to the working course-unit list |

### 9A.4 Course by Base (SGMCCTL3)

**Purpose:** Courses addressed by base number; used in the batch all-course-unit
expansion.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Base Number | (inferred) | Numeric (inferred) | Position key | SETLL position from the base loop |
| Course Code | (inferred) | Character (inferred) | -- | Positions the course-unit-by-course loop |

### 9A.5 Base Master (SGMBSE)

**Purpose:** Register of bases; the batch expansion loops bases and keeps those whose
major base number is non-zero.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Base Number | (inferred) | Numeric (inferred) | PK (inferred) | Positions the course-by-base loop |
| Major Base Number | (inferred) | Numeric (inferred) | -- | Zero major bases are skipped in the expansion |

### 9A.6 Course Control Table (SGMCCT)

**Purpose:** List of course codes; a selected course unit whose course code appears on
this list is rejected (ERR18). The business meaning of the list (blocked/retired
codes) is Unable to determine from source code.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Code | (inferred) | Character (inferred) | PK (inferred) | Chain key from the selected course unit's course code |

### 9A.7 Class Master (SGMCLS)

**Purpose:** Class records; the report source. Opened by the batch job through a query
file that keeps only records whose class commencement date falls in the period
window.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Commencement Date | (inferred, SCLASD on the query) | Numeric 8 (inferred) | Query filter | *GE first day of commencement month, *LE day 31 of As-At month |
| Course Unit Number | (inferred) | Character (inferred) | -- | Matched against the working course-unit list |
| School Number | (inferred) | Numeric (inferred) | -- | Matched against the working school list |
| Class Number | (inferred) | Numeric (inferred) | -- | Carried to the working class list |

### 9A.8 School User Control (SCHUCT)

**Purpose:** List of users subject to the entry authorisation gate; carries the
subscription level (A or S) used by the base-access and batch-expansion rules.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | (inferred) | Numeric 5 (inferred) | PK (inferred) | Chained by the menu user number (MENUPRF) |
| Subscription Level | (inferred, SUSBSL) | Character 1 (inferred) | -- | A = skip base checks; S = base access required |

### 9A.9 Base Access (SCHCPD)

**Purpose:** Per-user, per-base access records. Required for the course-unit base
check (ERR16) and to skip unheld bases during the all-course-unit expansion (for
subscription level S).

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | (inferred) | Numeric 5 (inferred) | Key part 1 | Menu user number |
| Base Number | (inferred) | Numeric (inferred) | Key part 2 | Base of the selected course unit / base loop |

### 9A.10 Working Lists and Working Files (WRKDLC, WRKDPT, WRKDBT, WRKSCN)

**Purpose:** Per-request working-file members carrying the selection and extracted
data from the panel job to the batch job and the report programs.

> **Gap:** file sources not staged.

| Business Entity | Physical File | Provable usage |
|---|---|---|
| Working School List | WRKDLC | Panel writes the single selected school (multi selections written by SST632); batch extractor adds all-schools rows; extractor reads the list |
| Working Course Unit List | WRKDPT | Panel writes the single selected course unit (multi selections written by SST633); batch extractor adds all-course-unit rows; extractor reads the list |
| Working Class List | WRKDBT | Extractor writes one row per matching class (school, class number, commencement date, course unit) |
| Working Scan Files | WRKSCN (+ LF WRKSCNL1/WRKSCNL2) | Created/cleared by the batch job before report 1/2 and 3, and before report 4/5 extraction; contents written by the (not staged) report/extraction programs |

### 9A.11 System Control (MENUCTL) and Menu Preference (MENUPRF)

**Purpose:** MENUCTL provides screen text and the run-queue reference (9322).
MENUPRF maps the user id to the menu user number used by the authorisation checks.

> **Gap:** MENUPRF source not staged.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | (control text, inferred) | Character 40 | Screen header |
| Run Queue Reference | (queue reference 9322) | -- | Batch job run queue resolved via MENU16 |
| Menu User Number | (inferred, MENUSR) | Numeric/char 50 (inferred) | Used as the authorisation key (SCHUCT/SCHCPD) |

### 9A.12 Retention/Dropout Report Output

**Purpose:** Spooled output of the five selectable reports. The printer files are not
staged and the report programs are not staged; the report layouts are Unable to
determine from source code. Only the report titles are known (screen labels / CLP
comments).

### 9A.13 Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Class Master | School Master | SGMCLS -> TBLSTR | Many-to-one, read-only | Confirmed | Class records carry the school; the panel and extractor use the working school list derived from TBLSTR. |
| R-002 | Class Master | Course Unit Master | SGMCLS -> SGMCCUL1 | Many-to-one, read-only | Confirmed | Class records carry the course unit number matched against the working course-unit list. |
| R-003 | Course Unit Master | Course Control Table | SGMCCUL1 -> SGMCCT | Many-to-one, read-only | Confirmed | The selected course unit's course code is checked against SGMCCT (ERR18 when found). |
| R-004 | Course by Base | Base Master | SGMCCTL3 -> SGMBSE | Many-to-one, read-only | Confirmed | The all-course-unit expansion loops bases then courses under each base. |
| R-005 | Course Unit by Course | Course by Base | SGMCCUL2 -> SGMCCTL3 | Many-to-one, read-only | Confirmed | The expansion reads course units under each course. |
| R-006 | Base Access | Base Master | SCHCPD -> SGMBSE | Many-to-one, read-only | Confirmed | User base access restricts the course-unit selection (ERR16) and the expansion (subscription S). |
| R-007 | School User Control | Base Access | SCHUCT -> SCHCPD | One-to-many, read-only | Confirmed | A user's record (subscription level) drives whether base access is required. |
| R-008 | Working School List | School Master | WRKDLC -> TBLSTR | Many-to-one, control flow | Confirmed | Panel/extractor write selected/all schools; extractor iterates the list. |
| R-009 | Working Course Unit List | Course Unit Master | WRKDPT -> SGMCCUL1 | Many-to-one, control flow | Confirmed | Panel/extractor write selected/all course units; extractor iterates the list. |
| R-010 | Working Class List | Class Master | WRKDBT -> SGMCLS | Many-to-one, extraction | Confirmed | Date-windowed class rows matching the selection are copied to WRKDBT. |
| R-011 | Working Class List | Working Scan Files | WRKDBT -> WRKSCN | One-to-many, control flow | Confirmed | The (not staged) report/extraction programs consume the working files. |

### 9A.14 Key Design Notes

| Note | Detail |
|---|---|
| Blank means all | Blank school / course unit = all; the expansion is done by the batch extractor, not the panel. |
| Selection via working members | The selection travels as per-request members of WRKDLC/WRKDPT allocated by MBRGET/ADDMBR and released by ZAPMBR. |
| Date window via query file | The period is enforced as an OPNQRYF window on the class master's commencement date (first day of commencement month to day 31 of As-At month). |
| Authorisation-driven expansion | The all-course-unit expansion is built from the user's SCHUCT subscription level (A = all major bases; S = bases with a SCHCPD access record). |
| Fixed report dispatch order | Reports are produced in the fixed sequence of the job wrapper (1/2, then 3, then 4/5), each with its own extraction step. |

## 10. Validation Rules

| ID | Rule | On Failure |
|---|---|---|
| V-01 | Entered school must exist in the school master | ERR01, screen re-displayed |
| V-02 | Entered course unit must exist in the course unit master | ERR02, screen re-displayed |
| V-03 | Run at Date, when entered, must be a valid calendar date (blank date with non-zero time also fails here) | ERR05, screen re-displayed |
| V-04 | Run at Date must not be earlier than the current date | ERR06, screen re-displayed |
| V-05 | Run at Time must be non-zero when a Run at Date is entered (and zero when the date is blank) | ERR07, screen re-displayed |
| V-06 | Run at Time must be a valid HH:MM:SS value and not earlier than the current time on the same day | ERR08, screen re-displayed |
| V-07 | Start From Commencement Month must not be blank | ERR09, screen re-displayed |
| V-08 | Start From Commencement Month must be a valid YYYYMM year-month (format and year range) | ERR10, screen re-displayed |
| V-09 | Report Month As At must not be blank | ERR11, screen re-displayed |
| V-10 | Report Month As At must be a valid YYYYMM year-month (format and year range) | ERR12, screen re-displayed |
| V-11 | Month As At must be greater than the commencement month | ERR13, screen re-displayed |
| V-12 | Month difference must not exceed 12 months (within an 88-month window) | ERR14, screen re-displayed |
| V-13 | At least one of the five report flags must be X | ERR03, screen re-displayed |
| V-14 | Selected course unit's course code must not be found on the SGMCCT list | ERR18, screen re-displayed |
| V-15 | User must have base access to the course unit's base (unless SCHUCT level A) | ERR16, screen re-displayed |
| V-16 | User must be authorised to access the selected school(s) | ERR15 (defined in error table; upstream check commented in staged source) |

## 11. Business Objects

| Business object | Carried by | Life cycle |
|---|---|---|
| Selection request (school, course unit, period, report flags, run-at date/time) | Panel screen fields + CLP parameters | Created on screen entry; consumed on Accept |
| Working school list | WRKDLC member | Allocated by CL wrapper; written by panel/extractor; read by extractor; deleted by both ends |
| Working course-unit list | WRKDPT member | Allocated by CL wrapper; written by panel/extractor; read by extractor; deleted by both ends |
| Extracted class records | WRKDBT member | Created/cleared by the batch job; written by the extractor; consumed by the report programs; deleted by the job |
| Scan working files | WRKSCN (+ LF) members | Created/cleared by the job per report group; consumed by the report programs; deleted by the job |
| Report output | (printer files not staged) | Created by the (not staged) report programs |

## 12. Database Analysis

### 12.1 SST626FM (display file)
Workstation file for the panel; record format SCRN1; message line at row 24.

### 12.2 TBLSTR (school master)
Keyed read by the panel (existence check) and the batch extractor (all-schools loop).
File definition not staged.

### 12.3 SGMCCUL1 (course unit master)
Keyed read by the panel on course unit number (existence check, description, course
code derivation). File definition not staged.

### 12.4 SGMCCT (course control table)
Keyed read by the panel on the selected course unit's course code (ERR18 when found).
File definition not staged.

### 12.5 SCHUCT (school user control)
Keyed read by the panel (entry gate, subscription level) and the extractor
(all-course-unit expansion). File definition not staged.

### 12.6 SCHCPD (base access)
Keyed read by the panel (ERR16 base check) and the extractor (base skip for
subscription S). File definition not staged.

### 12.7 SGMBSE (base master) / 12.8 SGMCCTL3 (course by base) / 12.9 SGMCCUL2 (course unit by course)
Read in the batch all-course-unit expansion (base loop, courses by base, course units
by course). File definitions not staged.

### 12.10 SGMCLS (class master)
Read through the OPNQRYF query file (commencement date window) by the extractor.
File definition not staged.

### 12.11 WRKDLC / 12.12 WRKDPT (working selection lists)
Update files in the panel, read/update in the extractor; per-request members created
by ADDMBR and deleted by ZAPMBR. File definitions not staged.

### 12.13 WRKDBT (working class list)
Update file in the extractor; created/cleared by the job wrapper; carries the
extracted class records. File definition not staged.

### 12.14 WRKSCN / WRKSCNL1 / WRKSCNL2 (working scan files)
Working file plus two LF members created by the job wrapper and cleared before each
report group; consumed by the (not staged) report/extraction programs. File
definitions not staged.

### 12.15 MENUCTL (system control) / MENUPRF (menu preference)
Chained at panel and extractor startup (control text, run-queue reference 9322, menu
user number). MENUCTL Available (CTLSRC); MENUPRF definition not staged.

### 12.16 ERD Diagram

See the Figure 4 mermaid block in Section 9A (rendered image `diagrams/fig4_erd.jpg`,
to be rendered separately).

## 13. Data Flow

```mermaid
flowchart TD
  A[Selection screen input] --> B[Validation against SCHOOL MASTER and COURSE UNIT MASTER]
  B -->|valid| C[Working school list WRKDLC member]
  B -->|valid| D[Working course unit list WRKDPT member]
  C --> E[Batch job RET_RPT]
  D --> E
  E --> F[Date windowed query file on CLASS MASTER]
  F --> G[Extractor SST627]
  G -->|expand blank| C
  G -->|expand blank| D
  G -->|extract matching rows| H[Working class list WRKDBT]
  H --> I[Report programs SST634/635/636/637/629/630/631/748 - not staged]
  I --> J[Spooled reports]
```

## 14. User Interface Analysis

### Screen: Selection (record format SCRN1)

| Field (business) | Position | Attributes | Notes |
|---|---|---|---|
| System name | Row 1 | 40 chars, read-only | From system control |
| Date / Time | Row 1-2, right | Read-only | System date (with century) and time |
| Title | Row 2 | 40 chars, read-only | "School Retention Report" |
| School | Row 4 | 3 digits, input | Blank = all authorised schools; write-protected in multi-school mode |
| School name | Row 4 | 40 chars, read-only | Loaded from school master, or "Multi-selected" |
| Course Unit | Row 6 | 8 alphanum, input | Blank = all; write-protected in multi-course-unit mode |
| Course unit description | Row 6 | 40 chars, read-only | Loaded from course unit master, or "Multi-selected" |
| Start From Commencement Month | Row 8 | 6 digits YYYYMM, input | Mandatory; no default |
| Report Month As At | Row 10 | 6 digits YYYYMM, input | Defaults to current system year-month |
| Report flags 1-5 | Rows 12-16 | 1 char X-field each, input | (X) marker next to each report label |
| Run at Date | Row 18 | DD/MM/YYYY, input | Optional |
| Run at Time | Row 19 | HH:MM:SS, input | Optional; zero when date blank |
| Error message | Row 21 | 60 chars, read-only | ERR01-ERR18 text |
| Command line | Row 23-24 | Read-only | Cmd01 Return, Cmd02 Multi School, Cmd04 Multi Course Unit, Cmd07 Accept Selections |

Report labels (screen): 1. Active Students Count By Course-Unit; 2. Active Students
Count By Course Unit (Termly); 3. Active Students Count By Teacher #; 4. Dropout By
Course Unit (Last -3 months); 5. Dropout By Teacher # (Last -3 months).

## 15. Reports

| No. | Report (screen label) | Producer (not staged) | Extraction (not staged) | Content |
|---|---|---|---|---|
| 1 | Active Students Count By Course Unit | SST634 | SST635 | By course unit, commencement month, school |
| 2 | Active Students Count By Course Unit (Termly) | SST748 | SST635 (shared with report 1) | Termly variant of report 1 |
| 3 | Active Students Count By Teacher # | SST636 | SST637 | By teacher number, course unit, school |
| 4 | Dropout By Course Unit (Last 3 months) | SST630 | SST629 | By course unit, commencement month, school |
| 5 | Dropout By Teacher # (Last 3 months) | SST631 | SST629 (shared with report 4) | By teacher number, course unit, school, commencement month, class number |

Printer files and report layouts: Unable to determine from source code (report
programs and printer files not staged).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Purpose | Availability |
|---|---|---|
| SST626 | Panel program (gate, validation, selection) | Available (staged) |
| SST626CL | CL entry wrapper | Available (staged) |
| SST627 | Batch extractor | Available (staged) |
| SST627JQ | Batch job wrapper | Available (staged) |
| SST632 | Multi-school selection sub-screen | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course-unit selection sub-screen | Available (staged in _SUBPROGRAMS) |
| SST635 | Report 1/2 extraction | Not found |
| SST634 | Report 1 print | Not found |
| SST748 | Report 2 print (termly) | Not found |
| SST637 | Report 3 extraction | Not found |
| SST636 | Report 3 print | Not found |
| SST629 | Report 4/5 extraction | Not found |
| SST630 | Report 4 print | Not found |
| SST631 | Report 5 print | Not found |
| SGM580 | School user authority check (entry gate) | Available (SCSRC) |
| SGM527 | School authorisation check | Available (staged in _SUBPROGRAMS); call commented out in staged source |
| MBRGET | Working-file member allocation | Not found |
| ADDMBR | Working-file member creation | Not found |
| ZAPMBR | Working-file member deletion | Not found |
| ADDLFMBR | Working LF member creation | Not found |
| MENU16 | Run-queue resolution (option 9322) | Available (CTLSRC) |
| MSGJOBQ | Job queue announcement message | Available (CTLSRC) |
| SGM525 | Date format validator | Available (staged in _SUBPROGRAMS) |
| DAT505 | Date conversion (run-at date) | Available (staged in _SUBPROGRAMS) |
| IDATE | Date reformat / calendar check | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range date validator | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format change | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DATGET | System date retrieval | Available (CTLSRC) |
| DATE10 | Screen date with century | Available (CTLSRC) |

### 16.2 Display Files

| Display file | Used by | Formats |
|---|---|---|
| SST626FM | SST626 | SCRN1 |
| SST632FM (external) | SST632 | Multi-school selection (outside module) |
| SST633FM (external) | SST633 | Multi-course-unit selection (outside module) |

## 17. Error Handling

Error messages (exact, from the SST626.RPG error table) are shown on the screen
message line with the screen re-displayed; none of them aborts the program:

| No. | Message |
|---|---|
| 01 | School selected does not exist. |
| 02 | Course unit selected does not exist. |
| 03 | At least one report must be selected. |
| 04 | Please use 'X' only |
| 05 | Invalid Run at Date entered. |
| 06 | Run at Date cannot be before Current Date. |
| 07 | Run at Time can only be 0 if the Run at Date is blank. |
| 08 | Invalid Run at Time entered. |
| 09 | Commencement month start from must not be blank ! |
| 10 | Commencement month must be in YYYYMM format. |
| 11 | Month as at must not be blank ! |
| 12 | Month as at must be in YYYYMM format. |
| 13 | Month as at must be greater than commencement month. |
| 14 | Months difference must not be greater than 12 months. |
| 15 | You are not authorised to access this school. |
| 16 | You are not authorised to access this course unit. |
| 17 | You are not authorised to access course base. |
| 18 | Course code does not exist for course unit selected. |

ERR04 and ERR17 are defined in the error table but are not referenced by the staged
code paths documented here. ERR15's trigger (SGM527/SCHUAL) is commented out. The
batch chain has no user-visible error handling; abnormal termination produces only the
spool/job log.

## 18. Security

- **Entry gate:** the panel chains SCHUCT by the menu user number at initialisation.
  Listed users trigger SGM580 (program 'SST626', user group 'SCH', minimum level 9)
  and then the panel exits without displaying the screen; unlisted users proceed. The
  business intent of the gate is Unable to determine from source code.
- **Base access:** for unlisted users whose subscription level is not A, the selected
  course unit's base must be held (SCHCPD), else ERR16.
- **School authorisation (ERR15):** the SGM527/SCHUAL check (220212 change) is
  commented out in the panel and the batch extractor, while the active OUTCDA gate is
  never set; whether users are restricted to authorised schools cannot be determined
  from the staged files.
- The CL wrapper performs no SGM580/GETUSR call; menu-level access is enforced by the
  calling menu and IBM i object authority. The batch chain performs no further
  re-check beyond the extractor's authorisation-driven all-course-unit expansion.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  A[Menu system] --> B[SST626CL]
  B --> C[MBRGET / ADDMBR / ZAPMBR]
  B --> D[SST626 panel]
  D --> E[SGM580 entry gate]
  D --> F[SST632 multi-school]
  D --> G[SST633 multi-course-unit]
  D --> H[SGM525 / DAT505 / IDATE / DAT506 / DATCHG / DAT507 / DATGET / DATE10]
  D -.->|commented| I[SGM527 school authorisation]
  B --> J[MENU16]
  B --> K[SBMJOB job RET_RPT]
  K --> L[MSGJOBQ]
  K --> M[SST627JQ]
  M --> N[SST627 extractor]
  M --> O[SST635 / SST634 / SST748 - reports 1/2]
  M --> P[SST637 / SST636 - report 3]
  M --> Q[SST629 / SST630 / SST631 - reports 4/5]
```

| Level | Program | Called by |
|---|---|---|
| 0 | SST626CL | Menu |
| 1 | SST626, MBRGET, ADDMBR, MENU16, MSGJOBQ, ZAPMBR | SST626CL |
| 1 | SST627JQ (batch job) | SBMJOB from SST626CL |
| 2 | SGM580, SST632, SST633, SGM525, DAT505, IDATE, DAT506, DATCHG, DAT507, DATGET, DATE10 | SST626 |
| 2 | SST627, SST635, SST634, SST748, SST637, SST636, SST629, SST630, SST631, ADDMBR, ADDLFMBR, ZAPMBR, MENU16 | SST627JQ |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  A[SST626CL wrapper] --> B[SST626 panel]
  A --> C[WRKDLC working school list]
  A --> D[WRKDPT working course unit list]
  B --> E[TBLSTR school master]
  B --> F[SGMCCUL1 course unit master]
  B --> G[SGMCCT course control]
  B --> H[SCHUCT / SCHCPD authorisation]
  B --> I[SST632 / SST633 multi-select]
  B --> C
  B --> D
  A --> J[MENU16 + MSGJOBQ job submission]
  J --> K[SST627JQ job wrapper]
  K --> C
  K --> D
  K --> L[SGMCLS class master via query file]
  K --> M[SST627 extractor]
  M --> E
  M --> H
  M --> N[SGMBSE / SGMCCTL3 / SGMCCUL2 expansion]
  M --> C
  M --> D
  M --> O[WRKDBT working class list]
  K --> P[WRKSCN working scan files]
  O --> Q[Report programs - not staged]
  P --> Q
```

## 21. Logical Architecture

Interactive tier: CL wrapper (SST626CL) + panel (SST626) on the user workstation,
validating against the school/course-unit masters and the authorisation files and
persisting single selections in per-request working-file members. Batch tier:
scheduled/immediate job (SST627JQ) that creates the additional working files, opens
the class master with the period window, runs the extractor (SST627) to expand blank
selections and load WRKDBT, and dispatches the selected report programs (not staged)
which consume WRKDBT/WRKSCN and spool the reports. The interactive and batch tiers
communicate strictly through the working-file members.

## 22. Diagram Index

| Figure | Topic | Section |
|---|---|---|
| 1 | Process flow | 5.2 |
| 2 | Component dependency | 20 |
| 3 | Call hierarchy | 19 |
| 4 | ERD | 9A |
| 5 | Data flow (inline) | 13 |

## 23. Technical Observations

### 23.1 Code Complexity
- The panel carries 18 error messages and roughly a dozen validation blocks; the
  run-at date/time block is duplicated almost verbatim across the SST report family.
- The extractor's all-course-unit expansion is a 4-level nested loop (SCHUCT ->
  SGMBSE -> SGMCCTL3 -> SGMCCUL2) with per-base SCHCPD skips.

### 23.2 Notable Patterns
- Per-request working-file members (MBRGET/ADDMBR/ZAPMBR/ADDLFMBR) as the parameter
  object between interactive and batch jobs.
- OPNQRYF query-file pattern to window the class master by commencement date.
- Fixed report dispatch sequence with per-group CLRPFM resets of the scan working
  file.
- Authorisation-driven "all" expansion: the user's own base access defines what
  "all course units" means in the batch job.

### 23.3 Missing Documentation
- Report/extraction programs SST634/635/636/637/629/630/631/748 and their printer
  files are not staged; report content is Unable to determine from source code.
- Physical file definitions (SGMCCUL1/2, SGMCCTL3, SGMBSE, SGMCCT, SGMCLS, SCHUCT,
  SCHCPD, WRKDBT, WRKSCN, WRKDLC, WRKDPT, MENUPRF) are not staged; field names and
  keys are inferred from RPG usage and marked "inferred".
- The business meaning of the SGMCCT list (blocked/retired course codes?) is
  undocumented.

### 23.4 Commented-out / removed code
- **SGM527/SCHUAL school-authorisation block (SST626.RPG CHKSTR and WRTDTA; SST627.RPG
  all-schools loop, dated 090312/22022):** the SCHUAL file spec is present, but the
  chain and the SGM527 call that would set OUTCDA (and raise ERR15) are commented out
  while the active OUTCDA gate remains. The flag is never set in the staged source.
- **Panel all-schools/all-course-unit loops (SST626.RPG WRTDTA):** the loops that
  would have expanded blank selections at the panel are commented out (C****** /
  C***** prefixes); expansion moved to the batch extractor (SST627).
- **GOTO INTERACT (SST626CL.CLP):** a commented-out branch that would have continued
  interactively instead of submitting the batch job.
- **Dead error messages:** ERR04 ("Please use 'X' only") and ERR17 ("You are not
  authorised to access course base.") are defined but not referenced in the staged
  code.
- **Staged copy artifacts:** several lines carry tool annotation prefixes (e.g.
  "tlh--", "09032", "01066", "22022", "05046", "-----"); the staged SST627.RPG copy
  shows the MENUPRF file spec dash-prefixed while the CHAINMENUPRF operation is
  active, and the staged RPG copies contain no D-spec section. These are treated as
  staging/annotation artifacts; the corresponding logic is documented as active.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mode | Used by | Availability |
|---|---|---|---|
| SST626FM | Workstation | SST626 | Available (staged) |
| TBLSTR | Keyed read | SST626, SST627 | Available (CTLSRC) |
| SGMCCUL1 | Keyed read | SST626 | Not found (definition not staged) |
| SGMCCUL2 | Keyed read | SST627 | Not found (definition not staged) |
| SGMCCTL3 | Keyed read | SST627 | Not found (definition not staged) |
| SGMBSE | Sequential read | SST627 | Not found (definition not staged) |
| SGMCCT | Keyed read | SST626 | Not found (definition not staged) |
| SGMCLS | Read (query file) | SST627 (opened by SST627JQ) | Not found (definition not staged) |
| SCHUCT | Keyed read | SST626, SST627 | Not found (definition not staged) |
| SCHCPD | Keyed read | SST626, SST627 | Not found (definition not staged) |
| WRKDLC | Update / read (working member) | SST626, SST627, SST627JQ | Not found (definition not staged) |
| WRKDPT | Update / read (working member) | SST626, SST627, SST627JQ | Not found (definition not staged) |
| WRKDBT | Update / read (working member) | SST627, SST627JQ | Not found (definition not staged) |
| WRKSCN / WRKSCNL1 / WRKSCNL2 | Working member (+ LF) | SST627JQ (for report programs) | Not found (definition not staged) |
| MENUCTL | Read (chain) | SST626 | Available (CTLSRC) |
| MENUPRF | Read (chain) | SST626, SST627 | Not found (definition not staged) |
| SCHUAL | (spec present, usage commented) | SST626, SST627 (commented) | Not found (definition not staged) |

### A.2 Programs

| Program | Availability |
|---|---|
| SST626 / SST626CL / SST627 / SST627JQ | Available (staged) |
| SST632 / SST633 | Available (staged in _SUBPROGRAMS) |
| SST634, SST635, SST636, SST637, SST629, SST630, SST631, SST748 | Not found |
| SGM580 | Available (SCSRC) |
| SGM527 | Available (staged in _SUBPROGRAMS; call commented out) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| DAT505, DAT506, DAT507, DAT508 | Available (DAT505/DAT506 staged in _SUBPROGRAMS; DAT507 CTLSRC; DAT508 staged in _SUBPROGRAMS, not called here) |
| IDATE | Available (staged in _SUBPROGRAMS) |
| DATCHG, DATGET, DATE10 | Available (CTLSRC) |
| MENU16, MSGJOBQ | Available (CTLSRC) |
| MBRGET, ADDMBR, ZAPMBR, ADDLFMBR | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST626FM | Available (staged) |
| SST632FM | Available (staged in _SUBPROGRAMS, external module) |
| SST633FM | Available (staged in _SUBPROGRAMS, external module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (report printer files) | Not found (report programs not staged) |

### A.5 Summary

17 database files (2 available definitions: TBLSTR, MENUCTL; 15 not staged), 27
program references (19 available, 12 not found: the 8 report/extraction programs,
MBRGET, ADDMBR, ZAPMBR, ADDLFMBR, SGM527 not counted as live due to commented
call), 3 display files, 0 staged printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST626CL.CLP | 88 | 01_SOURCE_FILE\SST626_Retention_and_Dropout_Report\SST626CL.CLP |
| SST626.RPG | 586 | 01_SOURCE_FILE\SST626_Retention_and_Dropout_Report\SST626.RPG |
| SST626FM.DSPF | 146 | 01_SOURCE_FILE\SST626_Retention_and_Dropout_Report\SST626FM.DSPF |
| SST627.RPG | 172 | 01_SOURCE_FILE\SST626_Retention_and_Dropout_Report\SST627.RPG |
| SST627JQ.CLP | 133 | 01_SOURCE_FILE\SST626_Retention_and_Dropout_Report\SST627JQ.CLP |

Full text in the staged source folder; not reproduced here.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS for SST626 (module S542) from staged source |
| 2.0 | December 2026 | Business View v2: embedded BR (sec 8), US (sec 9), full ERD (sec 9A); UPPER_SNAKE erDiagram entities; ASCII only |

## Appendix D: Program Call Matrix

### SST626CL.CLP

| CALL / command | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | MBRGET | Allocate working member name | Not found |
| CALL | ADDMBR (x2) | Create members in WRKDPT, WRKDLC | Not found |
| CALL | SST626 | Run the panel | Staged (this folder) |
| CALL | MENU16 | Resolve run queue (option 9322) | CTLSRC |
| SBMJOB | SST627JQ | Submit job RET_RPT (immediate or scheduled) | Staged (this folder) |
| CALL | MSGJOBQ | Announce job 'Ret_Rpt' | CTLSRC |
| CALL | ZAPMBR (x2) | Delete working members (cancel path) | Not found |

### SST626.RPG

| CALL | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | SGM580 | Entry gate: school user authority check (PRGNM 'SST626', group 'SCH', min level 9) | SCSRC |
| CALL | SST632 | Multi-school selection | _SUBPROGRAMS |
| CALL | SST633 | Multi-course-unit selection | _SUBPROGRAMS |
| CALL | SGM525 (x2) | Year-month format check (commencement, As-At) | _SUBPROGRAMS |
| CALL | DAT506 (x4) | Year-range check (both months, run-at date) | _SUBPROGRAMS |
| CALL | DAT505 | Run-at date conversion | _SUBPROGRAMS |
| CALL | IDATE | Run-at date calendar check | _SUBPROGRAMS |
| CALL | DATCHG (x2) | Date format change (SYS to YMD) | CTLSRC |
| CALL | DATGET | System date | CTLSRC |
| CALL | DATE10 | Screen date with century | CTLSRC |
| CALL | DAT507 | DMY to YMD for default As-At month | CTLSRC |
| CALL (commented) | SGM527 | School authorisation check | _SUBPROGRAMS (call commented out) |

### SST627.RPG

| CALL | Target | Purpose | Where staged |
|---|---|---|---|
| CALL (commented) | SGM527 | School authorisation check in all-schools loop | _SUBPROGRAMS (call commented out) |

### SST627JQ.CLP

| CALL / command | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | MENU16 | Resolve run queue (option 9322) | CTLSRC |
| CALL | ADDMBR (x2) / ADDLFMBR (x2) | Create working members (WRKDBT, WRKSCN, LF WRKSCNL1/L2) | Not found |
| CALL | SST627 | Run the extractor | Staged (this folder) |
| CALL | SST635 | Report 1/2 extraction | Not found |
| CALL | SST634 | Report 1 print | Not found |
| CALL | SST748 | Report 2 print (termly) | Not found |
| CALL | SST637 / SST636 | Report 3 extraction / print | Not found |
| CALL | SST629 | Report 4/5 extraction | Not found |
| CALL | SST630 / SST631 | Report 4 / 5 print | Not found |
| CALL | ZAPMBR (x6) | Release all working members | Not found |

---

*End of SST626 Complete Functional Specification -- Business View v2.0, module S542.*

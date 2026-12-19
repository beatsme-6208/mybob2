# SST693 -- Student Retention to Extension Courses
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
| Figure 4 | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 9A |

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

The Student Retention to Extension Courses module (S543, primary program
SST693) lets a school administration user measure how many students, after
completing a class in a Commencement Month, go on to take an "extension"
(advancement) course class by a later Student End Month (default: the current
system year-month; must be later, within 12 months). The user may restrict the
reports to one school (or multi-select schools), to one course unit (or
multi-select course units), and to one Teacher number; blank selections mean
"all". The user marks one or more of four reports with X: (1) Details report,
(2) Summary report by school and teachers, (3) Summary report by teacher, (4)
Summary report by course unit to school. On Accept, one batch job (SST694JQ) is
submitted -- immediately or scheduled. The batch job windows the class master
on the Commencement Month, runs the shared first-stage extractor (SST627, also
used by module S542) to expand blank selections and copy the matching class
records, then runs the second-stage program (SST694) which, for each extracted
class, finds the students whose enrolment ended in the Student End Month,
records the class's teacher (filtering to the requested teacher when entered),
builds a course-unit-advance lookup from the selected course units, and records
up to three advancement matches (next class, next course unit, next teacher)
per student. The four report programs (SST695-699) are not staged (Not found);
their internal logic is Unable to determine from source code.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST693CL.CLP | 89 | CL entry wrapper: allocates working-file members, runs the panel, submits the batch job, cleans up |
| SST693.RPG | 603 | Panel program: entry authorisation gate, selection, validation, working-list write |
| SST693FM.DSPF | 148 | Selection screen (record format SCRN1) |
| SST694.RPG | 355 | Second-stage batch extractor: retained students, advance lookup, advancement matches |
| SST694JQ.CLP | 155 | Batch job wrapper: date window, working members, report dispatch, cleanup |

(Shared with module S542: SST627.RPG -- first-stage extractor; staged in
01_SOURCE_FILE\SST626_Retention_and_Dropout_Report\.)

### 1.2 Scope

In scope: the interactive-to-batch chain (SST693CL, SST693, SST694JQ, SST694)
and the shared extractor SST627 (documented in detail in the S542
specification), including the report dispatch sequence. Out of scope: the multi-
selection sub-screens SST632/SST633 (staged separately) and the report/summary
programs SST695/696/697/698/699 (not staged).

## 2. Program Overview

### 2.1 SST693CL.CLP (entry wrapper)

Allocates one working-file member name (MBRGET) and adds it to the working
course-unit list (WRKDPT) and working school list (WRKDLC), overriding both
files. Calls the panel SST693 with the multi-school flag, multi-course-unit
flag, Commencement Month, Student End Month, teacher number, the four report
flags, the run-at date/time and a cancel/accept code. On CANCEL it deletes the
two list members and removes all overrides. Otherwise it resolves the batch run
queue (MENU16, option value 8228), submits job SST694JQ with the period, the
teacher, the selection flags and the member name (SCDDATE/SCDTIME when a run-at
date was entered, immediately otherwise), and announces the job (MSGJOBQ). The
wrapper performs no authorization call.

### 2.2 SST693.RPG (panel program)

Chains MENUCTL (chain key 1) and MENUPRF (user id) to obtain the menu user
number. INIT performs the entry authorisation gate (SCHUCT chain; SGM580 call
for listed users, group 'SCH', minimum level 9, program 'SST693', followed by
panel exit; for unlisted users an internal flag from the subscription level
A/S), sets the screen title ("Student Retention to Extension Courses") and
system date, and defaults the Student End Month to the current system
year-month (DATE10 + DAT507 + divide-by-100). The screen loop: Cmd01 cancels;
Cmd02 calls SST632 (multi-school); Cmd04 calls SST633 (multi-course-unit);
Cmd07 runs the validations (CHKSTR, CHKCRU, teacher number, commencement
month, student end month, month difference, report selection, run-at date/time)
and, on success, writes the single selections to the working lists (WRTDTA)
and returns ACCEPT. Subroutines: INIT, WRTDTA, CHKSTR, CHKCRU. Source
modification history includes 290506 (base access check) and 220212 (sales
team/staff access check -- related code commented out).

### 2.3 SST693FM.DSPF (screen)

24x80 screen, message line at row 24. Record format SCRN1 carries: system name,
title, school number (3 digits) with name, course unit (8 alphanumeric) with
description, Teacher # (5 digits) with name, Commencement Month (YYYYMM),
Student End Month (YYYYMM), four report X-flag fields with their report labels,
Run at Date (DD/MM/YYYY), Run at Time (HH:MM:SS), system date/time, error
message line and the command line (Cmd01 Return, Cmd02 Multi School, Cmd04
Multi Course Unit, Cmd06 Search Teacher#, Cmd07 Accept Selections). Labels
confirm "(Blank = all)" (course unit), "(Blank = all authorised schools)"
(school) and "(Blank = all teachers)" (teacher).

### 2.4 SST694JQ.CLP (batch job wrapper)

Receives the multi flags, the period, the teacher, the selection flags and the
member name. Creates working members (ADDMBR) for WRKDBT, WRKDBA, WRKSSN and
WRKPST and overrides them (plus WRKDLC/WRKDPT from the wrapper; WRKSSN also
with SHARE *YES). Computes the class window from the Commencement Month only:
first day (YYYYMM*100+01) and day 31 (YYYYMM*100+31), both derived from the
Commencement Month parameter; opens the class master through OPNQRYF with the
commencement date in that window (SHARE *YES). Clears WRKDBT, WRKDBA and
WRKSSN and calls the shared first-stage extractor SST627 (MTRNUM/MCRSEU), then
closes the query file. Calls the second stage SST694 with the Student End Month
and teacher. Then dispatches the selected reports: REP1 -> OPNQRYF view of
WRKSSN sorted by school, course unit, commencement month, teacher, class
(WRKSSN1) + SST695 (Student End Month parameter); REP2/3/4 -> clear WRKDBT,
create LF members WRKDBTL3 and WRKPSTL1, OPNQRYF view of WRKSSN sorted by
school, course unit, commencement month, teacher, class, course unit
(WRKSSN2) + summary build SST697, then SST696 (REP2, WRKDBT view sorted by
school, unit, month, teacher, class, number), SST698 (REP3, sorted by unit,
month, teacher, school, class, number) or SST699 (REP4, sorted by unit, month,
school, number). On completion removes all overrides and deletes the eight
working members (ZAPMBR).

### 2.5 SST694.RPG (second-stage extractor)

Receives the Student End Month and the teacher number. Computes the student
window (first and 31st day of the Student End Month). Deletes any pre-existing
WRKSSN rows, then iterates the working class list (WRKDBT, written by SST627):
for each class it searches the class schedule file (SGMCLJL1) for an entry
covering the student window to obtain the class start date/time, day of week
and teacher (skipping the class entirely when a teacher was requested and the
found teacher differs); it then reads the student class records for that class
(SSTMTML2) and, for every enrolment ending inside the student window, writes a
WRKSSN row (school, completed class, commencement month, start/end dates,
course unit number/name/code from SGMCCU, base/subscription/category/school/
course detail from SGMCCT when the course control record exists, student
number, enrolment extension/next/reason codes). After the class loop it builds
the advance lookup (WRKDBA) from the working course-unit list: every SGMCCV
conversion record addressed by each selected unit, plus the unit itself (SGMCU
chain); a 06083 block that would have added SGMCUA advance-detail records is
commented out. Finally, for each WRKSSN row it reads the student's class
records (SSTMTML1) starting after the completed class end date; a candidate
counts as an advancement match when the next class exists in the class master
(SGMCLS), the next course unit differs from the completed one, and the
(original unit, next unit) pair is found in WRKDBA; the first three matches
are stored on the row (month, class, unit and the next class's teacher from its
schedule) and the row is updated.

### 2.6 SST627.RPG (shared first-stage extractor, staged with S542)

Expands blank selections (all schools from TBLSTR; all course units from the
user's authorised bases) and copies the windowed class records to WRKDBT. Full
documentation in the S542 Business Rules Wiki (BR-013/BR-015) and Functional
Specification.

### 2.7 Report/summary programs (not staged)

SST695, SST696, SST697, SST698 and SST699 are called by SST694JQ but are absent
from staging. Their behaviour (summary build logic, report layouts, printer
files) is Unable to determine from source code; only their report titles (screen
labels and CLP comments) are known.

## 3. Functional Specification

### 3.1 Selection screen

The screen shows: School (blank = all authorised schools; a single school is
validated against the school master and its name displayed), Course Unit (blank
= all; validated against the course unit master, with the base-access and
course-control checks), Teacher # (blank = all teachers; a valid entry displays
the teacher name), Commencement Month (mandatory, no default), Student End
Month (defaults to the current system year-month), four report X-flags, Run at
Date and Run at Time (both optional). Error messages appear on the message line
with the screen re-displayed.

### 3.2 Entry authorisation gate

At initialisation the menu user number is chained on SCHUCT. If the user is on
the list, SGM580 is called (group 'SCH', minimum level 9, program 'SST693') and
the panel then exits without displaying the screen (the cancel/accept code
stays at its initial CANCEL value). Users not on the list proceed to the
screen; for them an internal flag (off when the subscription level is A)
enables the per-base course-unit access check.

### 3.3 Multi-selection commands

Cmd02 opens the multi-school selection screen (SST632): on selection the
single-school field is cleared, the school name shows "Multi-selected" and the
field becomes write-protected. Cmd04 opens the multi-course-unit selection
screen (SST633) with the same behaviour for the course-unit fields. Both sub-
screens write their selections to the working lists. Cmd06 (Search Teacher #)
is displayed on the screen but has no visible handler in the staged RPG.

### 3.4 Accept processing and validation

On Cmd07, in order: the entered school must exist (ERR01); the entered course
unit must exist (ERR02), its course code must not appear on the SGMCCT list
(ERR18), and the base-access check applies (ERR19) for flagged users; the
entered Teacher # (when non-zero) must exist (ERR16) and its name is assembled
via ARR004; the Commencement Month must be non-blank and a valid year-month
(ERR09/ERR10, plus the shared year-range validator); the Student End Month must
be non-blank and valid (ERR11/ERR12); the Student End Month must be later
(ERR13) and the gap at most 12 months (ERR14); at least one report flag must be
X (ERR03); the run-at date/time pair is validated (ERR05-ERR08). On success the
single selections are written to the working lists (blank selections leave the
flags at N so the batch extractor expands "all") and the panel returns ACCEPT.

### 3.5 Batch job and report dispatch

The CL wrapper resolves the run queue (menu control option 8228) and submits
job SST694JQ (immediate or scheduled), announcing it with a job queue message.
The job opens the class master with the Commencement Month window, runs the
shared extractor (blank-selection expansion, WRKDBT load) and the second stage
(student collection, advance lookup, advancement matches), then dispatches the
selected reports in the fixed sequence: report 1 (details, SST695), then the
summary build (SST697) with reports 2/3/4 (SST696/SST698/SST699). The job then
releases all eight working members. There is no on-screen completion
confirmation.

## 4. Logical Application Structure

| Component | Type | Responsibility |
|---|---|---|
| SST693CL | CL program | Entry point; member allocation; job submission; cleanup |
| SST693 | RPG panel | Entry gate, screen, validation, selection capture |
| SST632 / SST633 | RPG sub-screens (external) | Multi-school / multi-course-unit selection |
| SST694JQ | CL job wrapper | Date window, working members, report dispatch, cleanup |
| SST627 | RPG batch extractor (shared with S542) | All-selection expansion, class record extraction |
| SST694 | RPG second-stage extractor | Student collection, teacher, advance lookup, matches |
| SST695/696/697/698/699 | RPG (Not found) | The four reports and the summary build |
| WRKDLC / WRKDPT | Working files | Per-request school / course-unit selection lists |
| WRKDBT | Working file | Extracted class records |
| WRKDBA / WRKSSN / WRKPST | Working files | Advance lookup / retained students / post-processing |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user selects the menu. The CL wrapper allocates a working member and opens
the panel. The panel runs the entry authorisation gate; for users who pass, the
selection screen is shown with the Student End Month defaulted. The user may
multi-select schools (Cmd02) and/or course units (Cmd04), optionally enter a
teacher, marks the required reports, then Accept (Cmd07). The panel validates
all entries; on any failure the error is shown and the screen re-displays. On
success the single selections are written to the working lists and the panel
returns ACCEPT. The CL wrapper resolves the run queue and submits SST694JQ
(immediate or scheduled) and announces it. The batch job opens the class master
with the Commencement Month window, runs the shared extractor (WRKDBT load and
blank-selection expansion) and the second stage (retained students, advance
lookup, up to three advancement matches per student), then dispatches the
selected reports in the fixed sequence. The job releases all working members.
If the user pressed Return, the wrapper deletes the list members and exits
without submitting.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[User selects menu Student Retention to Extension Courses] --> B[CL wrapper allocates working file members]
  B --> C[Panel entry authorisation check SCHUCT and SGM580]
  C --> D[Panel shows school, course unit, teacher, months, report flags]
  D --> E{User accepts Cmd07}
  E -->|Cmd01 Return| F[CL wrapper releases members]
  E -->|No| D
  E -->|Yes| G[Validate school ERR01, course unit ERR02/ERR18/ERR19, teacher ERR16]
  G -->|invalid| H[Show error, re-display]
  H --> D
  G -->|valid| I[Validate months ERR09 to ERR14 and report selection ERR03]
  I -->|invalid| H
  I -->|valid| J[Validate run at date/time ERR05 to ERR08]
  J -->|invalid| H
  J -->|valid| K[Write single selections to working lists]
  K --> L[Submit batch job SST694JQ immediate or scheduled]
  L --> M[Batch job opens class master windowed on commencement month]
  M --> N[Shared extractor expands all schools and all course units, loads class records]
  N --> O[Second stage collects students ending in end month, records teacher]
  O --> P[Build course unit advance lookup, match up to 3 advancement records per student]
  P --> Q[Run selected report programs in fixed sequence]
  Q --> R[Release all working members, spool reports]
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
| D-07 | Base-access flag raised and base not held (SCHCPD) | Yes = ERR19; No = continue |
| D-08 | Entered teacher number found in the teacher master | Yes = name via ARR004; No = ERR16 |
| D-09 | Commencement Month zero / invalid | ERR09 / ERR10 (or DAT506 text) |
| D-10 | Student End Month zero / invalid | ERR11 / ERR12 (or DAT506 text) |
| D-11 | Student End Month not later than Commencement Month | ERR13 |
| D-12 | Month difference (mod 88) greater than 12 | ERR14 |
| D-13 | No report flag is X | ERR03 |
| D-14 | Run-at date/time validation | Both zero = skip; otherwise ERR05-ERR08 per BR-011 family rules |
| D-15 | Run-at date present in CL wrapper | Yes = scheduled submission; No = immediate |
| D-16 | Extractor (SST627): school / course unit flag N | All-schools TBLSTR loop / user-base-driven expansion |
| D-17 | Extractor: class row course unit on list and school on list | Yes = write WRKDBT row; No = skip |
| D-18 | Second stage: schedule entry covers the student window | First match = teacher/start info; none = class teacher zero |
| D-19 | Second stage: teacher requested and found teacher differs | Yes = skip class entirely |
| D-20 | Second stage: enrolment end date inside the student window (and non-empty) | Yes = write WRKSSN row; No = skip |
| D-21 | Second stage: candidate next class exists in SGMCLS, unit differs, pair in WRKDBA | Yes = store as match (up to 3); No = ignore |
| D-22 | Job: which reports selected | REP1 -> WRKSSN1 + SST695; REP2/3/4 -> WRKSSN2 + SST697 + SST696/SST698/SST699 |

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
| Job in queue | Job runs | Two-stage extraction + reports; members deleted |

## 8. Business Rules

### BR-001: Commencement Month is mandatory and must be a valid year-month
The field is user-entered (no default). A zero/blank value stops processing with
"Commencement month start from must not be blank !" (ERR09). A value that is not
a valid year-month is rejected with "Commencement month must be in YYYYMM
format." (ERR10); the shared year-range validator (DAT506) can reject it with
its own text.
Source: SST693.RPG (WFRYM validation, ERR,9/ERR,10 moves, CALL SGM525/DAT506);
error table lines 593-594.

### BR-002: Student End Month is mandatory, must be a valid year-month, and defaults to the current system year-month
The field is pre-filled with the current system year-month (DATE10 + DAT507 in
INIT: system date DMY-to-YMD, divided by 100). A zero/blank value gives
"Student end month must not be blank !" (ERR11); a bad format gives "Student
end month must be in YYYYMM format." (ERR12); the year-range validator (DAT506)
can reject it with its own text.
Source: SST693.RPG (WENYM validation, INIT default); error table lines 595-596.

### BR-003: Student End Month must be later than the Commencement Month
A Student End Month that is not greater than the Commencement Month is rejected
with "Student end month must be > commencement month." (ERR13).
Source: SST693.RPG (WENYM IFLT WFRYM check); error table line 597.

### BR-004: The period must not exceed 12 months
The month difference (Student End Month minus Commencement Month, reduced by
whole 88-month cycles) must not be greater than 12; otherwise "Months difference
must not be greater than 12 months." (ERR14).
Source: SST693.RPG (WMDIFF SUB/DOWGT 88/IFGT 12 block); error table line 598.

### BR-005: At least one report must be selected
If none of the four report flags is X, processing stops with "At least one
report must be selected." (ERR03).
Source: SST693.RPG (WREP1..WREP4 all-not-X check); error table line 587.

### BR-006: The entered school must exist; blank means all schools
When a single school is entered it is checked against the school master
(TBLSTR); a school that does not exist is rejected with "School selected does
not exist." (ERR01) and its name is not displayed. A blank school means all
authorised schools (expanded by the shared batch extractor, see BR-012).
Source: SST693.RPG (CHKSTR); error table line 585; SST627.RPG (all-schools
loop, shared extractor staged in the S542 folder).

### BR-007: The entered course unit must exist; blank means all course units
When a single course unit is entered it is matched against the course unit
master (SGMCCUL1) by course unit number; a course unit that does not exist is
rejected with "Course unit selected does not exist." (ERR02) and its
description is not displayed. A blank course unit means all (see BR-012 for the
batch expansion).
Source: SST693.RPG (CHKCRU); error table line 586; SST627.RPG (all-course-units
loop).

### BR-008: The selected course unit must not carry a course code on the blocked list
When a course unit exists, the course code derived from it is looked up in the
course control table (SGMCCT); if a record is found the selection is rejected
with "Course code does not exist for course unit selected." (ERR18). (The
business meaning of the SGMCCT table is not documented in the staged source.)
Source: SST693.RPG (CHKCRU, SGCNUM CHAINSGMCCT 91 -> ERR,18); error table line
602.

### BR-009: Base access to the selected course unit is checked
For users who are not on the school user control list (SCHUCT) and whose
subscription level is not A, the user must have base access to the course
unit's base -- otherwise "You are not authorised to access this course unit."
(ERR19) is shown. Users found on SCHUCT with subscription level A skip this
check.
Source: SST693.RPG (INIT SCHUCT chain, indicator 51 from SUSBSL; CHKCRU KEYS2
CHAINSCHCPD -> ERR,19); error table line 603.

### BR-010: Teacher # must be valid when entered; blank means all teachers
The Teacher number is optional. When entered (non-zero) it is chained against
the teacher master (STCMST); a teacher that does not exist is rejected with
"Teacher # is not valid." (ERR16) and the teacher name field is blanked. When
valid, the shared name-assembly utility (ARR004) fills the teacher name display
(first, last, other name parts). In the batch stage, when a teacher was
entered, only classes whose schedule carries that teacher are processed (other
classes are skipped).
Source: SST693.RPG (WTCNUM CHAINSTCMST -> ERR,16; CALL ARR004); error table
line 600; SST694.RPG (SCJTCH ANDNE WTCHN skip).

### BR-011: School-level authorisation (ERR15) is defined but its check is commented out
The error table carries "You are not authorised to access this school." (ERR15)
and the 220212 change added a sales-team/staff access check, but the SGM527
call and the SCHUAL chain that would raise ERR15 are commented out in the
staged source (both in the panel CHKSTR and in the shared batch all-schools
loop), while the active OUTCDA gate is never set. The live enforcement cannot
be traced from the staged files (see Known Gaps).
Source: SST693.RPG / SST627.RPG (commented SGM527/OUTCDA blocks); error table
line 599.

### BR-012: Batch expansion of "all schools" and "all course units" (shared extractor)
In the batch job, when the school flag is N (blank school at the panel), the
shared extractor (SST627, staged with the S542 module) loops the school master
(TBLSTR) and writes every school that passes the authorisation-flag gate (see
BR-011) to the working school list. When the course unit flag is N (blank
course unit), the extractor builds the working course-unit list from the user's
authorised bases (SCHUCT subscription level A or S; base loop; SCHCPD skip for
level S; courses by base; course units by course). Full logic is documented in
the S542 Business Rules Wiki (BR-013).
Source: SST694JQ.CLP (CALL SST627 PARM(&MTRNUM &MCRSEU)); SST627.RPG.

### BR-013: Classes are extracted by commencement date in the Commencement Month
The batch job converts the Commencement Month to its first day (YYYYMM*100+01)
and its 31st (YYYYMM*100+31) and opens the class master (SGMCLS) through a
query file that keeps only classes whose commencement date falls inside that
window; the extractor then copies the matching classes (school, class number,
commencement date, course unit) into the working class list for the selected
scope. Note: the window is built from the Commencement Month only (the Student
End Month is not part of this window; see BR-014 and the Technical note in
Section 23).
Source: SST694JQ.CLP (FRDATE/ENDATE from &FRYM, OPNQRYF on SGMCLS); SST627.RPG.

### BR-014: Student records ending in the Student End Month are collected per extracted class
The second-stage program (SST694) converts the Student End Month to its first
day and 31st. For each extracted class it reads the student class records for
that class (SSTMTML2) and keeps records whose class end date falls inside the
Student End Month window (records with an empty end date are skipped). Each
kept record becomes a working row (WRKSSN) carrying: school number, the
completed class number, its commencement month, its commencement and end dates,
the course unit (number, name, code) of the class, the student's base details
(base, subscription, category, school, course name) from the course control
table when available, and the student number.
Source: SST694.RPG (STREND window; SSTMTML2 loop, SSMCED *GE WSTRD *AND *LE
WENDD; WRITERWRKSSN).

### BR-015: The teacher of the completed class is recorded, filtered when a teacher was requested
For each extracted class, the class schedule file (SGMCLJL1) is searched for a
schedule entry covering the Student End Month window; the first match provides
the class's start date, start time, day of week and teacher number for the
working row. If a Teacher number was entered at the panel and the found teacher
differs from it, the class is skipped entirely (no students collected for it).
Source: SST694.RPG (SGMCLJL1 loop, SCJEDT/SCJSDT window test, WTCHN filter).

### BR-016: Up to three advancement matches are recorded per retained student
For each collected student, the program reads all of that student's class
records (SSTMTML1) whose class start date is after the end date of the
completed class. A record is counted as an "advancement match" when: the next
class exists in the class master (SGMCLS); the next course unit is not the same
as the completed one; and the pair (original course unit, next course unit) is
found in the course-unit-advance lookup file (WRKDBA). Up to the first three
matches are stored on the student's working row (next commencement month, next
class, next course unit, and the teacher of the next class from its schedule).
A student with no match keeps zero advancement fields.
Source: SST694.RPG (SSTMTML1 loop, SSMCSD ANDGT SSNCED, SGMCLS chain, CSECVN
CHAINWRKDBA, SSN001-SSN012 storage, UPDATRWRKSSN).

### BR-017: The course-unit-advance lookup is built from the selected course units
Before matching, the program builds the advance lookup file (WRKDBA) from the
working course-unit list: for every selected course unit it adds every
course-unit conversion/advance record found in the advance-conversion file
(SGMCCV) addressed by the course unit, plus the course unit itself (from the
course unit master SGMCCU). A commented-out block (06083) would additionally
have added records from a course-unit-advance detail file (SGMCUA); that source
is present as a file spec but the loop is commented out, so the contribution of
SGMCUA is Unable to determine from source code (see Known Gaps).
Source: SST694.RPG (WRKDPT loops, SGMCCV/SGMCCU reads into WRKDBA, commented
SGMCUA block).

### BR-018: One batch job per accepted request
On Accept the CL wrapper submits a single job named SST694JQ carrying the
selection flags, the period, the teacher and the working member name; if a
run-at date was entered the job is scheduled with SCDDATE/SCDTIME, otherwise it
runs immediately. The run queue comes from the menu control utility (MENU16,
option value 8228) and the submission is announced with a job queue message
(MSGJOBQ, job 'SST694JQ' or 'SST694').
Source: SST693CL.CLP (MENU16 8228, SBMJOB SST694JQ, SCDDATE/SCDTIME, MSGJOBQ).

### BR-019: The selected reports are produced in a fixed sequence
Within the batch job, after both extraction stages: if report 1 is selected,
the student working file is opened sorted by school, course unit, commencement
month, teacher and class, and the details report program (SST695) runs; if
report 2, 3 or 4 is selected, a summary build program (SST697) runs first (with
the student file opened sorted by school, course unit, commencement month,
teacher, class and course unit), and then report 2 (SST696, summary by
school/teachers), report 3 (SST698, summary by teacher) or report 4 (SST699,
summary by course unit to school) prints, each with its own sorted view of the
working class list. The report programs themselves are not staged; their
internal logic is Unable to determine from source code.
Source: SST694JQ.CLP (REP1/REP2/REP3/REP4 IF blocks, OPNQRYF views, CALLs).

### BR-020: Entry authorisation via SGM580 for users on the school user control list
At panel initialisation the user's menu user number is looked up in the school
user control file (SCHUCT). If the user is on the list, the shared school-user
authority program (SGM580) is called with user group 'SCH', minimum level 9 and
program name 'SST693', after which the panel exits without displaying the
screen. Users not on the list proceed to the screen (with the base-access rule
of BR-009 applying when their subscription level is not A). The business intent
of the SCHUCT gate (why the panel exits after SGM580 for listed users) is
Unable to determine from source code.
Source: SST693.RPG (INIT: CHAINSCHUCT, CALL SGM580 PARM 'SCH'/9/'SST693', GOTO END).

### BR-021: Working members are created and released at both ends
The CL wrapper allocates the member (MBRGET) and adds it to the working
course-unit and school lists (ADDMBR); the batch job additionally creates
members (and LF members) for the working class list, advance lookup, student
list and post-processing files. On cancel the panel path deletes the two list
members; the batch job always deletes all eight members and removes overrides
on completion.
Source: SST693CL.CLP (MBRGET/ADDMBR/ZAPMBR); SST694JQ.CLP (ADDMBR/ADDLFMBR/
ZAPMBR x8).

## 9. User Stories

### Epic 1: Request the retention-to-extension reports

#### US-001 | Request retention-to-extension reports for a period with scope

As a school administration user,
I want to define a Commencement Month and a Student End Month and optionally
restrict the reports to a school and a course unit, and accept,
So that the reports show how many students completing classes in that period go
on to take extension (advancement) courses.

Acceptance Criteria:
- The Student End Month defaults to the current system year-month; both months
  must be non-blank, valid YYYYMM values (ERR09-ERR12).
- The Student End Month must be later than the Commencement Month (ERR13) and
  the period must not exceed 12 months (ERR14).
- A school that does not exist is rejected with "School selected does not
  exist." and a course unit that does not exist with "Course unit selected does
  not exist." (ERR01, ERR02).
- The selected course unit's course code must not appear on the course control
  list (ERR18), and the user must have base access to the course unit's base
  unless the user's subscription level is A (ERR19).
- A blank school means all authorised schools and a blank course unit means all
  (BR-006, BR-007); the batch job expands blank selections (BR-012).

#### US-002 | Multi-select schools or course units

As a school administration user,
I want to pick several schools or several course units instead of typing one,
So that the reports cover exactly the schools/course units I choose.

Acceptance Criteria:
- Cmd02 opens the multi-school selection screen (SST632) and Cmd04 opens the
  multi-course-unit selection screen (SST633); both write their selections to
  the working lists used by the batch job.
- After selection the panel shows the multi-selected state and the
  corresponding single-entry field is write-protected.

#### US-003 | Restrict the reports to one teacher

As a school administration user,
I want to enter a Teacher # to limit the analysis,
So that the reports cover only that teacher's classes.

Acceptance Criteria:
- The Teacher # is optional (blank = all teachers). When entered it must exist
  in the teacher master -- otherwise "Teacher # is not valid." (ERR16) is shown.
- When valid, the teacher's name is displayed beside the number.
- In the batch job, classes whose schedule shows a different teacher are
  excluded when a Teacher # was entered (BR-015).

#### US-004 | Choose which of the four reports to produce

As a school administration user,
I want to mark one or more of the four reports with X,
So that only the reports I need are produced.

Acceptance Criteria:
- The four reports are: 1. Details report; 2. Summary report by school,
  teachers; 3. Summary report by teacher; 4. Summary report by course unit to,
  School.
- At least one report flag must be X -- otherwise "At least one report must be
  selected." (ERR03).
- The batch job produces the selected reports in the fixed sequence defined by
  the job wrapper (report 1 details first, then the summary build and reports
  2/3/4) (BR-019).

### Epic 2: Batch submission and output

#### US-005 | Schedule the reports for a later run date and time

As a school administration user,
I want to enter a run-at date and time,
So that the report job runs when I schedule it rather than immediately.

Acceptance Criteria:
- Run at Date and Run at Time are both optional. When a date is entered it must
  be a valid calendar date and not earlier than the current date (ERR05, ERR06)
  and the time must be a valid HH:MM:SS, non-zero, and not earlier than the
  current time on the same day (ERR07, ERR08).
- When a valid run-at date/time is present the CL wrapper schedules the job
  with SCDDATE/SCDTIME; otherwise the job runs immediately (BR-018).

#### US-006 | Receive the reports as a batch job without tying up the workstation

As a school administration user,
I want the reports computed and printed in the background,
So that my workstation is released as soon as I accept.

Acceptance Criteria:
- The CL wrapper submits a single job (SST694JQ) to the run queue resolved from
  the menu control utility (queue reference 8228) and announces it with a
  job-queue message (BR-018).
- The batch job extracts the classes commencing in the Commencement Month,
  collects the students whose enrolment ended in the Student End Month, and
  records up to three advancement matches per student before running the
  reports (BR-013, BR-014, BR-016).
- The panel returns to the menu immediately after submission; no on-screen
  completion confirmation exists (Known Gaps).
- All working-file members are released by the batch job on completion (BR-021).

## 9A. Embedded ERD (Business View)

> **Note:** The Mermaid source below uses business-friendly entity names in
> UPPER_SNAKE (never the physical file names). Physical file names appear only
> in the metadata block, the Entity Overview table, and the Entity Definitions
> headings.

### 9A.0 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| School Master | TBLSTR | SCSRC | School number (inferred) | School existence check; all-schools loop source |
| Course Unit Master | SGMCCUL1 | SCSRC | Course unit number (inferred) | Panel course unit existence check |
| Course Unit Master 2 | SGMCCU | SCSRC | Course unit number (inferred) | Second-stage enrichment; self-match in advance lookup |
| Course Control Table | SGMCCT | SCSRC | Course code (inferred) | Blocked-list check (ERR18); base detail enrichment in second stage |
| Teacher Master | STCMST | SCSRC | Teacher number (inferred) | Teacher # existence check and name assembly (ARR004) |
| Class Master | SGMCLS | SCSRC | (query-file selection on commencement date) | Date-windowed class extraction; next-class existence check |
| Class Schedule | SGMCLJL1 | SCSRC | Class number (inferred) | Teacher, start date/time and day of week of a class |
| Student Class Records (per class) | SSTMTML2 | SCSRC | Class number (inferred) | Students per class; end-date windowing |
| Student Class Records (per student) | SSTMTML1 | SCSRC | Student number (inferred) | Advancement search per student |
| Course Unit Conversion | SGMCCV | SCSRC | Course unit number (inferred) | Advance lookup: course units a selected unit converts to |
| Course Unit Advance (commented) | SGMCUA | SCSRC | (inferred) | File spec present; population loop commented out |
| School User Control | SCHUCT | SCSRC | User number (inferred) | Entry authorisation gate (SGM580) and subscription level A/S |
| Base Access | SCHCPD | SCSRC | User number + base number (inferred) | Per-base user access check (ERR19) |
| Working School List | WRKDLC | SCSRC (working) | School number | Carries selected schools from panel to batch job |
| Working Course Unit List | WRKDPT | SCSRC (working) | Course unit number | Carries selected course units; drives advance lookup build |
| Working Class List | WRKDBT | SCSRC (working) | (inferred) | Extracted class records (shared extractor SST627) |
| Working Advance Lookup | WRKDBA | SCSRC (working) | Original unit + candidate unit (inferred) | Pairs matching advancements |
| Working Student List | WRKSSN | SCSRC (working) | (inferred) | Retained students with teacher and up to 3 matches |
| Working Post Files | WRKPST (+ LF WRKPSTL1), WRKDBTL3 | SCSRC (working) | (inferred) | Prepared by the batch job for the report programs |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen text; run-queue resolution (queue ref 8228) |
| Menu Preference | MENUPRF | SCSRC | User id (inferred) | User's menu user number |

### Figure 4 -- Core Structure: Students, Classes, Course Units, Advance, and Working Files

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
    COURSE_CONTROL {
        string CourseCode PK
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string TeacherName
    }
    CLASS_MASTER {
        numeric ClassNumber
        numeric SchoolNumber
        string CourseUnitNumber
        numeric ClassCommencementDate
    }
    CLASS_SCHEDULE {
        numeric ClassNumber
        numeric TeacherNumber
        numeric ScheduleStartDate
        numeric ScheduleEndDate
        string DayOfWeek
    }
    STUDENT_CLASS_PER_CLASS {
        numeric StudentNumber
        numeric ClassNumber
        numeric ClassStartDate
        numeric ClassEndDate
    }
    STUDENT_CLASS_PER_STUDENT {
        numeric StudentNumber PK
        numeric ClassNumber
        numeric ClassStartDate
    }
    COURSE_UNIT_CONVERSION {
        string OriginalUnit
        string TargetUnit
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
    WORKING_ADVANCE_LOOKUP {
        string OriginalUnit
        string CandidateUnit
    }
    WORKING_STUDENT_LIST {
        numeric StudentNumber
        numeric SchoolNumber
        numeric CompletedClass
        string CourseUnit
        numeric Teacher
        numeric Match1Class
        numeric Match2Class
        numeric Match3Class
    }
    CLASS_MASTER }o--|| SCHOOL_MASTER : "class belongs to school"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "class of course unit"
    CLASS_SCHEDULE }o--|| CLASS_MASTER : "schedule of class"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "taught by teacher"
    STUDENT_CLASS_PER_CLASS }o--|| CLASS_MASTER : "enrolment in class"
    STUDENT_CLASS_PER_STUDENT }o--|| STUDENT_CLASS_PER_CLASS : "same student record"
    COURSE_UNIT_MASTER }o--|| COURSE_CONTROL : "course code checked against"
    COURSE_UNIT_CONVERSION }o--|| COURSE_UNIT_MASTER : "conversion of unit"
    BASE_ACCESS }o--|| SCHOOL_USER_CONTROL : "user holds base access"
    WORKING_SCHOOL_LIST }o--|| SCHOOL_MASTER : "selected school"
    WORKING_COURSE_UNIT_LIST }o--|| COURSE_UNIT_MASTER : "selected course unit"
    WORKING_CLASS_LIST }o--|| CLASS_MASTER : "extracted rows"
    WORKING_ADVANCE_LOOKUP }o--|| COURSE_UNIT_CONVERSION : "built from conversion"
    WORKING_STUDENT_LIST }o--|| STUDENT_CLASS_PER_CLASS : "completed enrolment"
    WORKING_STUDENT_LIST }o--o| WORKING_ADVANCE_LOOKUP : "advancement matched"
```

> **Rendering note:** relationships are application-level reads inside SST693
> (panel), SST627 (shared extractor) and SST694 (second stage); join keys are
> inferred from RPG chain/read usage because the file definitions are not
> staged.

### 9A.1 School Master (TBLSTR)

**Purpose:** Register of schools. Used for the school existence check and for
the all-schools loop in the shared batch extractor.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field, inferred) | Numeric (inferred) | PK (inferred) | 3-digit school field on the panel; written to the working school list |
| School Name | (inferred) | Character (inferred) | -- | Displayed on the panel after a valid single-school entry |

### 9A.2 Course Unit Master (SGMCCUL1)

**Purpose:** Register of course units. Used for the panel course-unit existence
check and to derive the course code and description.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | (course unit key, inferred) | Character 8 (inferred) | PK (inferred) | Panel course unit field; written to the working course-unit list |
| Course Code | (inferred) | Character (inferred) | -- | Derived from the selected course unit; checked against SGMCCT |
| Course Unit Description | (inferred) | Character 40 (inferred) | -- | Displayed on the panel |

### 9A.3 Course Unit Master 2 (SGMCU)

**Purpose:** Course unit register used by the second stage to enrich the working
rows (unit name, course code) and to add each selected unit to its own advance
lookup.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | (inferred) | Character (inferred) | PK (inferred) | Chained from the extracted class's course unit; SETLL in the self-match loop |
| Course Name | (inferred) | Character (inferred) | -- | Carried to the working student list |
| Base Number / Subscription / Category / School | (inferred) | (inferred) | -- | Copied into the working student list via the course control chain |

### 9A.4 Course Control Table (SGMCCT)

**Purpose:** List of course codes. A selected course unit whose course code
appears on this list is rejected at the panel (ERR18). In the second stage it is
chained to carry base-related detail onto the working student rows. The
business meaning of the list is Unable to determine from source code.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Code | (inferred) | Character (inferred) | PK (inferred) | Panel chain (ERR18) and second-stage chain |
| Base Number | (inferred) | Numeric (inferred) | -- | Enrichment only, in the second stage |
| Course Name | (inferred) | Character (inferred) | -- | Enrichment only, in the second stage |

### 9A.5 Teacher Master (STCMST)

**Purpose:** Register of teachers. The panel chains a user-entered Teacher #
against it (ERR16 when absent) and, when valid, calls ARR004 with the name
fields to display the teacher name.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (inferred) | Numeric 5 (inferred) | PK (inferred) | Panel teacher field |
| First / Last / Other Name | STFNAM / STLNAM / STONAM (inferred) | Character (inferred) | -- | Passed to ARR004 for the display name |

### 9A.6 Class Master (SGMCLS)

**Purpose:** Class records; the report source. Opened by the batch job through
a query file that keeps only records whose class commencement date falls in the
Commencement Month window; also chained in the second stage to verify a
candidate next class exists.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Commencement Date | (inferred, SCLASD on the query) | Numeric 8 (inferred) | Query filter | *GE first day, *LE day 31 of the Commencement Month |
| Course Unit Number | (inferred) | Character (inferred) | -- | Matched against the working course-unit list |
| School Number | (inferred) | Numeric (inferred) | -- | Matched against the working school list |
| Class Number | (inferred) | Numeric (inferred) | -- | Carried to the working class list; keyed in the second stage |

### 9A.7 Class Schedule (SGMCLJL1)

**Purpose:** Per-class schedule entries. The second stage reads the entries for
a class to find the one covering the Student End Month window; the first match
provides start date, start time, day of week and teacher number.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (inferred) | Numeric (inferred) | SETLL key | Positions the schedule loop |
| Teacher Number | SCJTCH (inferred) | Numeric (inferred) | -- | Carried to the working student list; compared to the requested teacher |
| Schedule Start/End Date | SCJSDT / SCJEDT (inferred) | Numeric (inferred) | -- | Window test against the Student End Month |
| Start Time / Day of Week | SCJSTI / SCJDAY (inferred) | (inferred) | -- | Carried to the working student list |

### 9A.8 Student Class Records (SSTMTML2 per class; SSTMTML1 per student)

**Purpose:** Student enrolment records. SSTMTML2 is read per extracted class to
find students whose enrolment ended in the Student End Month (working row
source). SSTMTML1 is read per retained student to find later class records
(advancement search).

> **Gap:** file sources not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | SSMCCL (inferred) | Numeric (inferred) | SSTMTML2 SETLL | Completed class |
| Student Number | SSNSNM / SSMCSN (inferred) | Numeric (inferred) | SSTMTML1 SETLL | Student identity |
| Class Start Date | SSMCSD (inferred) | Numeric (inferred) | -- | Must be after the completed class end (advancement search) |
| Class End Date | SSMCED (inferred) | Numeric (inferred) | -- | Must fall in the Student End Month window (collection) |
| Course Unit Number | (inferred) | Character (inferred) | -- | Compared against the selected/converted units |

### 9A.9 Course Unit Conversion (SGMCCV) and Course Unit Advance (SGMCUA, commented)

**Purpose:** SGMCCV lists, per course unit, the units it converts to; these
pairs feed the advance lookup. SGMCUA (added 06083) was to add advance-detail
records; its loop is commented out in the staged source.

> **Gap:** file sources not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Original Course Unit | ASNUM key (inferred) | Character (inferred) | SETLL/CHAIN key | The selected course unit |
| Target Course Unit | SGUNCX / SGUNUM (inferred) | Character (inferred) | -- | Written to the working advance lookup |

### 9A.10 School User Control (SCHUCT) and Base Access (SCHCPD)

**Purpose:** SCHUCT lists users subject to the entry gate and carries the
subscription level (A or S). SCHCPD holds per-user base access; required for
the course-unit base check (ERR19) and by the shared all-course-unit expansion
for subscription S.

> **Gap:** file sources not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | (inferred) | Numeric 5 (inferred) | PK (inferred) | Chained by the menu user number (MENUPRF) |
| Subscription Level | (inferred, SUSBSL) | Character 1 (inferred) | -- | A = skip base checks; S = base access required |
| Base Number | (inferred) | Numeric (inferred) | Key part 2 (SCHCPD) | Base of the selected course unit |

### 9A.11 Working Files (WRKDLC, WRKDPT, WRKDBT, WRKDBA, WRKSSN, WRKPST)

**Purpose:** Per-request working-file members carrying the selection and
extracted data from the panel job through the two batch extraction stages to
the report programs.

> **Gap:** file sources not staged.

| Business Entity | Physical File | Provable usage |
|---|---|---|
| Working School List | WRKDLC | Panel writes the single selected school (multi selections written by SST632); shared extractor adds all-schools rows |
| Working Course Unit List | WRKDPT | Panel writes the single selected course unit (multi selections written by SST633); shared extractor adds all-course-unit rows; second stage iterates it to build the advance lookup |
| Working Class List | WRKDBT | Shared extractor writes one row per matching class; second stage reads it; job wrapper clears/recreates it before the summary stage |
| Working Advance Lookup | WRKDBA | Second stage writes (original unit, candidate unit) pairs from SGMCCV and SGMCCU; chained for advancement matching |
| Working Student List | WRKSSN | Second stage writes one row per retained student (school, completed class, commencement month, dates, course unit, student base detail, teacher) and updates it with up to three matches (month, class, unit, teacher each) |
| Working Post Files | WRKPST (+ LF WRKPSTL1), WRKDBTL3 | Created/overridden/cleared by the batch job for the (not staged) report/summary programs |

### 9A.12 System Control (MENUCTL) and Menu Preference (MENUPRF)

**Purpose:** MENUCTL provides screen text and the run-queue reference (8228).
MENUPRF maps the user id to the menu user number used by the authorisation
checks.

> **Gap:** MENUPRF source not staged.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | (control text, inferred) | Character 40 | Screen header |
| Run Queue Reference | (queue reference 8228) | -- | Batch job run queue resolved via MENU16 |
| Menu User Number | (inferred, MENUSR) | Numeric/char 50 (inferred) | Used as the authorisation key (SCHUCT/SCHCPD) |

### 9A.13 Retention-to-Extension Report Output

**Purpose:** Spooled output of the four selectable reports. The printer files
are not staged and the report programs are not staged; the report layouts are
Unable to determine from source code. Only the report titles are known (screen
labels / CLP comments).

### 9A.14 Relationship Descriptions

All relationships are application-enforced only (no database referential
integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Class Master | School Master | SGMCLS -> TBLSTR | Many-to-one, read-only | Confirmed | Class records carry the school; the working school list is derived from TBLSTR. |
| R-002 | Class Master | Course Unit Master | SGMCLS -> SGMCCUL1 | Many-to-one, read-only | Confirmed | Class records carry the course unit number matched against the working course-unit list. |
| R-003 | Course Unit Master | Course Control Table | SGMCCUL1 -> SGMCCT | Many-to-one, read-only | Confirmed | The selected course unit's course code is checked against SGMCCT (ERR18 when found). |
| R-004 | Class Schedule | Class Master | SGMCLJL1 -> SGMCLS | Many-to-one, read-only | Confirmed | Schedule entries are positioned by class number. |
| R-005 | Class Schedule | Teacher Master | SGMCLJL1 -> STCMST | Many-to-one, read-only | Confirmed | The schedule's teacher is displayed/compared; the panel also validates a user-entered teacher against STCMST. |
| R-006 | Student Class Records | Class Master | SSTMTML1/2 -> SGMCLS | Many-to-one, read-only | Confirmed | Enrolments reference classes; the second stage verifies candidate next classes exist. |
| R-007 | Course Unit Conversion | Course Unit Master | SGMCCV -> SGMCCU | Many-to-one, read-only | Confirmed | Conversion pairs are addressed by the original (selected) course unit. |
| R-008 | Base Access | School User Control | SCHCPD -> SCHUCT | Many-to-one, read-only | Confirmed | A user's subscription level drives whether base access is required. |
| R-009 | Working School List | School Master | WRKDLC -> TBLSTR | Many-to-one, control flow | Confirmed | Panel/extractor write selected/all schools; extractor iterates the list. |
| R-010 | Working Course Unit List | Course Unit Master | WRKDPT -> SGMCCUL1 | Many-to-one, control flow | Confirmed | Panel/extractor write selected/all course units; second stage iterates it to build the advance lookup. |
| R-011 | Working Class List | Class Master | WRKDBT -> SGMCLS | Many-to-one, extraction | Confirmed | Commencement-month-windowed class rows matching the selection are copied to WRKDBT. |
| R-012 | Working Advance Lookup | Course Unit Conversion | WRKDBA -> SGMCCV/SGMCCU | One-to-many, build | Confirmed | Pairs (original unit, candidate unit) are built from SGMCCV conversions plus each unit itself (SGMCUA contribution commented out). |
| R-013 | Working Student List | Student Class Records | WRKSSN -> SSTMTML2/1 | Many-to-one, extraction | Confirmed | One row per retained student; advancement matches come from the student's later class records. |
| R-014 | Working Student List | Working Advance Lookup | WRKSSN -> WRKDBA | Control flow | Confirmed | A candidate next class is counted only when the (original, next) unit pair is in the lookup. |

### 9A.15 Key Design Notes

| Note | Detail |
|---|---|
| Blank means all | Blank school / course unit / teacher = all; the school and course-unit expansion is done by the shared batch extractor, the teacher filter in the second stage. |
| Two-stage extraction | Stage 1 (SST627, shared with S542) copies the windowed class records; stage 2 (SST694) attaches students, teachers and advancement matches. |
| Two date windows | The class extraction window is the Commencement Month; the student collection window is the Student End Month. |
| Selection via working members | The selection travels as per-request members of WRKDLC/WRKDPT allocated by MBRGET/ADDMBR and released by ZAPMBR. |
| Date window via query file | The Commencement Month window is enforced as an OPNQRYF window on the class master's commencement date. |
| Authorisation-driven expansion | The all-course-unit expansion is built from the user's SCHUCT subscription level (A = all major bases; S = bases with a SCHCPD access record). |
| Fixed report dispatch order | Reports are produced in the fixed sequence of the job wrapper (report 1 details, then summary build + reports 2/3/4). |

## 10. Validation Rules

| ID | Rule | On Failure |
|---|---|---|
| V-01 | Entered school must exist in the school master | ERR01, screen re-displayed |
| V-02 | Entered course unit must exist in the course unit master | ERR02, screen re-displayed |
| V-03 | Entered Teacher # must exist in the teacher master (when non-zero) | ERR16, screen re-displayed |
| V-04 | Run at Date, when entered, must be a valid calendar date (blank date with non-zero time also fails here) | ERR05, screen re-displayed |
| V-05 | Run at Date must not be earlier than the current date | ERR06, screen re-displayed |
| V-06 | Run at Time must be non-zero when a Run at Date is entered (and zero when the date is blank) | ERR07, screen re-displayed |
| V-07 | Run at Time must be a valid HH:MM:SS value and not earlier than the current time on the same day | ERR08, screen re-displayed |
| V-08 | Commencement Month must not be blank/zero | ERR09, screen re-displayed |
| V-09 | Commencement Month must be a valid YYYYMM year-month (format and year range) | ERR10, screen re-displayed |
| V-10 | Student End Month must not be blank/zero | ERR11, screen re-displayed |
| V-11 | Student End Month must be a valid YYYYMM year-month (format and year range) | ERR12, screen re-displayed |
| V-12 | Student End Month must be greater than the Commencement Month | ERR13, screen re-displayed |
| V-13 | Month difference must not exceed 12 months (within an 88-month window) | ERR14, screen re-displayed |
| V-14 | At least one of the four report flags must be X | ERR03, screen re-displayed |
| V-15 | Selected course unit's course code must not be found on the SGMCCT list | ERR18, screen re-displayed |
| V-16 | User must have base access to the course unit's base (unless SCHUCT level A) | ERR19, screen re-displayed |
| V-17 | User must be authorised to access the selected school(s) | ERR15 (defined in error table; upstream check commented in staged source) |

## 11. Business Objects

| Business object | Carried by | Life cycle |
|---|---|---|
| Selection request (school, course unit, teacher, months, report flags, run-at date/time) | Panel screen fields + CLP parameters | Created on screen entry; consumed on Accept |
| Working school list | WRKDLC member | Allocated by CL wrapper; written by panel/extractor; read by extractor; deleted by both ends |
| Working course-unit list | WRKDPT member | Allocated by CL wrapper; written by panel/extractor; read by extractor and second stage; deleted by both ends |
| Extracted class records | WRKDBT member | Created/cleared by the batch job; written by the shared extractor; consumed by the second stage; deleted by the job |
| Advance lookup pairs | WRKDBA member | Created/cleared by the job; written by the second stage; consumed by the match step; deleted by the job |
| Retained student rows with matches | WRKSSN member | Created/cleared by the job; written/updated by the second stage; consumed by the report programs; deleted by the job |
| Post-processing files | WRKPST (+ LF), WRKDBTL3 members | Created/overridden by the job for the report programs; deleted by the job |
| Report output | (printer files not staged) | Created by the (not staged) report programs |

## 12. Database Analysis

### 12.1 SST693FM (display file)
Workstation file for the panel; record format SCRN1; message line at row 24.

### 12.2 TBLSTR (school master)
Keyed read by the panel (existence check) and the shared extractor (all-schools
loop). File definition not staged.

### 12.3 SGMCCUL1 (course unit master)
Keyed read by the panel on course unit number (existence check, description,
course code derivation). File definition not staged.

### 12.4 SGMCCT (course control table)
Keyed read by the panel on the selected course unit's course code (ERR18 when
found) and by the second stage for base-related enrichment. File definition not
staged.

### 12.5 STCMST (teacher master)
Keyed read by the panel on teacher number (ERR16 when absent); name fields
passed to ARR004. File definition not staged.

### 12.6 SCHUCT (school user control)
Keyed read by the panel (entry gate, subscription level) and the shared
extractor (all-course-unit expansion). File definition not staged.

### 12.7 SCHCPD (base access)
Keyed read by the panel (ERR19 base check) and the extractor (base skip for
subscription S). File definition not staged.

### 12.8 SGMCLS (class master)
Read through the OPNQRYF query file (Commencement Month window) by the shared
extractor; keyed read by the second stage (next-class existence). File
definition not staged.

### 12.9 SGMCLJL1 (class schedule)
Keyed read (class number) by the second stage for the teacher/start info of a
class. File definition not staged.

### 12.10 SSTMTML1 / SSTMTML2 (student class records)
SSTMTML2 keyed read (class number) by the second stage for per-class students;
SSTMTML1 keyed read (student number) for the per-student advancement search.
File definitions not staged.

### 12.11 SGMCCU / SGMCCV / SGMCUA (course unit files)
SGMCU keyed read (course unit) for enrichment and the self-match; SGMCCV
keyed/set-ll read (course unit) for conversions; SGMCUA spec present with its
loop commented out. File definitions not staged.

### 12.12 WRKDLC / 12.13 WRKDPT (working selection lists)
Update files in the panel, read in the extractor/second stage; per-request
members created by ADDMBR and deleted by ZAPMBR. File definitions not staged.

### 12.14 WRKDBT (working class list)
Written by the shared extractor, read by the second stage, cleared and
re-created (plus LF WRKDBTL3) by the job wrapper for the summary stage. File
definition not staged.

### 12.15 WRKDBA (working advance lookup)
Update file in the second stage; created/cleared by the job wrapper. File
definition not staged.

### 12.16 WRKSSN (working student list)
Update file in the second stage (write + update); created/cleared by the job
wrapper, also opened with SHARE *YES and through OPNQRYF views for the reports.
File definition not staged.

### 12.17 WRKPST / WRKPSTL1 (working post files)
Working file plus LF member created/overridden by the job wrapper for the
(not staged) summary/report programs. File definitions not staged.

### 12.18 MENUCTL (system control) / MENUPRF (menu preference)
Chained at panel and extractor startup (control text, run-queue reference 8228,
menu user number). MENUCTL Available (CTLSRC); MENUPRF definition not staged.

### 12.19 ERD Diagram

See the Figure 4 mermaid block in Section 9A (rendered image
`diagrams/fig4_erd.jpg`, to be rendered separately).

## 13. Data Flow

```mermaid
flowchart TD
  A[Selection screen input] --> B[Validation against SCHOOL, COURSE UNIT, TEACHER masters]
  B -->|valid| C[Working school list WRKDLC member]
  B -->|valid| D[Working course unit list WRKDPT member]
  C --> E[Batch job SST694JQ]
  D --> E
  E --> F[Commencement-month windowed query file on CLASS MASTER]
  F --> G[Shared extractor SST627]
  G -->|expand blank| C
  G -->|expand blank| D
  G -->|extract matching rows| H[Working class list WRKDBT]
  H --> I[Second stage SST694]
  D --> I
  I -->|student rows + teacher| J[Working student list WRKSSN]
  I -->|unit pairs| K[Working advance lookup WRKDBA]
  J -->|advancement search| L[STUDENT CLASS RECORDS per student]
  K -->|match test| J
  J --> M[Report programs SST695/696/697/698/699 - not staged]
  H --> M
  M --> N[Spooled reports]
```

## 14. User Interface Analysis

### Screen: Selection (record format SCRN1)

| Field (business) | Position | Attributes | Notes |
|---|---|---|---|
| System name | Row 1 | 40 chars, read-only | From system control |
| Date / Time | Rows 1-2, right | Read-only | System date (with century) and time |
| Title | Row 2 | 40 chars, read-only | "Student Retention to Extension Courses" |
| School | Row 4 | 3 digits, input | Blank = all authorised schools; write-protected in multi-school mode |
| School name | Row 4 | 40 chars, read-only | Loaded from school master, or "Multi-selected" |
| Course Unit | Row 6 | 8 alphanum, input | Blank = all; write-protected in multi-course-unit mode |
| Course unit description | Row 6 | 40 chars, read-only | Loaded from course unit master, or "Multi-selected" |
| Teacher # | Row 8 | 5 digits, input | Blank = all teachers; write-protected after invalid entry |
| Teacher name | Row 8 | 40 chars, read-only | Assembled by ARR004 when a valid teacher is entered |
| Commencement Month | Row 10 | 6 digits YYYYMM, input | Mandatory; no default |
| Student End Month | Row 11 | 6 digits YYYYMM, input | Defaults to current system year-month |
| Report flags 1-4 | Rows 13-16 | 1 char X-field each, input | (X) marker next to each report label |
| Run at Date | Row 18 | DD/MM/YYYY, input | Optional |
| Run at Time | Row 19 | HH:MM:SS, input | Optional; zero when date blank |
| Error message | Row 21 | 60 chars, read-only | ERR01-ERR19 text |
| Command line | Rows 23-24 | Read-only | Cmd01 Return, Cmd02 Multi School, Cmd04 Multi Course Unit, Cmd06 Search Teacher#, Cmd07 Accept Selections |

Report labels (screen): 1. Details report; 2. Summary report by school,
teachers; 3. Summary report by teacher; 4. Summary report by course unit to,
School.

## 15. Reports

| No. | Report (screen label) | Producer (not staged) | Input view | Content |
|---|---|---|---|---|
| 1 | Details report | SST695 | WRKSSN sorted by school, course unit, commencement month, teacher, class | One row per retained student with match detail (layout: Unable to determine from source code) |
| 2 | Summary report by school, teachers | SST696 (after SST697 build) | WRKDBT sorted by school, unit, month, teacher, class, number | Summary by school and teachers |
| 3 | Summary report by teacher | SST698 (after SST697 build) | WRKDBT sorted by unit, month, teacher, school, class, number | Summary by teacher |
| 4 | Summary report by course unit to, School | SST699 (after SST697 build) | WRKDBT sorted by unit, month, school, number | Summary by course unit to school |

Printer files and report layouts: Unable to determine from source code (report
programs and printer files not staged).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Purpose | Availability |
|---|---|---|
| SST693 | Panel program (gate, validation, selection) | Available (staged) |
| SST693CL | CL entry wrapper | Available (staged) |
| SST694 | Second-stage batch extractor | Available (staged) |
| SST694JQ | Batch job wrapper | Available (staged) |
| SST627 | Shared first-stage extractor (module S542) | Available (staged in the S542 module folder) |
| SST632 | Multi-school selection sub-screen | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course-unit selection sub-screen | Available (staged in _SUBPROGRAMS) |
| SST695 | Report 1 print (details) | Not found |
| SST697 | Summary build (reports 2/3/4) | Not found |
| SST696 | Report 2 print (summary by school, teachers) | Not found |
| SST698 | Report 3 print (summary by teacher) | Not found |
| SST699 | Report 4 print (summary by course unit to school) | Not found |
| SGM580 | School user authority check (entry gate) | Available (SCSRC) |
| SGM527 | School authorisation check | Available (staged in _SUBPROGRAMS); call commented out in staged source |
| ARR004 | Teacher name assembly | Available (staged in _SUBPROGRAMS, FASRC) |
| MBRGET | Working-file member allocation | Not found |
| ADDMBR | Working-file member creation | Not found |
| ZAPMBR | Working-file member deletion | Not found |
| ADDLFMBR | Working LF member creation | Not found |
| MENU16 | Run-queue resolution (option 8228) | Available (CTLSRC) |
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
| SST693FM | SST693 | SCRN1 |
| SST632FM (external) | SST632 | Multi-school selection (outside module) |
| SST633FM (external) | SST633 | Multi-course-unit selection (outside module) |

## 17. Error Handling

Error messages (exact, from the SST693.RPG error table) are shown on the screen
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
| 11 | Student end month must not be blank ! |
| 12 | Student end month must be in YYYYMM format. |
| 13 | Student end month must be > commencement month. |
| 14 | Months difference must not be greater than 12 months. |
| 15 | You are not authorised to access this school. |
| 16 | Teacher # is not valid. |
| 17 | You are not authorised to access course base. |
| 18 | Course code does not exist for course unit selected. |
| 19 | You are not authorised to access this course unit. |

ERR04, ERR15 and ERR17 are defined in the error table but are not referenced by
the staged code paths documented here (ERR15's trigger is commented out). The
batch chain has no user-visible error handling; abnormal termination produces
only the spool/job log.

## 18. Security

- **Entry gate:** the panel chains SCHUCT by the menu user number at
  initialisation. Listed users trigger SGM580 (group 'SCH', minimum level 9,
  program 'SST693') and then the panel exits without displaying the screen;
  unlisted users proceed. The business intent of the gate is Unable to
  determine from source code.
- **Base access:** for unlisted users whose subscription level is not A, the
  selected course unit's base must be held (SCHCPD), else ERR19.
- **School authorisation (ERR15):** the SGM527/SCHUAL check (220212 change) is
  commented out in the panel and in the shared batch extractor, while the active
  OUTCDA gate is never set; whether users are restricted to authorised schools
  cannot be determined from the staged files.
- The CL wrapper performs no SGM580/GETUSR call; menu-level access is enforced
  by the calling menu and IBM i object authority. The batch chain performs no
  further re-check beyond the shared extractor's authorisation-driven
  all-course-unit expansion.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  A[Menu system] --> B[SST693CL]
  B --> C[MBRGET / ADDMBR / ZAPMBR]
  B --> D[SST693 panel]
  D --> E[SGM580 entry gate]
  D --> F[SST632 multi-school]
  D --> G[SST633 multi-course-unit]
  D --> H[ARR004 teacher name]
  D --> I[SGM525 / DAT505 / IDATE / DAT506 / DATCHG / DAT507 / DATGET / DATE10]
  D -.->|commented| J[SGM527 school authorisation]
  B --> K[MENU16]
  B --> L[SBMJOB job SST694JQ]
  L --> M[MSGJOBQ]
  L --> N[SST694JQ]
  N --> O[SST627 shared extractor]
  N --> P[SST694 second stage]
  N --> Q[SST695 - report 1]
  N --> R[SST697 - summary build]
  R --> S[SST696 / SST698 / SST699 - reports 2/3/4]
```

| Level | Program | Called by |
|---|---|---|
| 0 | SST693CL | Menu |
| 1 | SST693, MBRGET, ADDMBR, MENU16, MSGJOBQ, ZAPMBR | SST693CL |
| 1 | SST694JQ (batch job) | SBMJOB from SST693CL |
| 2 | SGM580, SST632, SST633, ARR004, SGM525, DAT505, IDATE, DAT506, DATCHG, DAT507, DATGET, DATE10 | SST693 |
| 2 | SST627, SST694, SST695, SST697, SST696, SST698, SST699, ADDMBR, ADDLFMBR, ZAPMBR, MENU16 | SST694JQ |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  A[SST693CL wrapper] --> B[SST693 panel]
  A --> C[WRKDLC working school list]
  A --> D[WRKDPT working course unit list]
  B --> E[TBLSTR school master]
  B --> F[SGMCCUL1 course unit master]
  B --> G[SGMCCT course control]
  B --> H[STCMST teacher master]
  B --> I[SCHUCT / SCHCPD authorisation]
  B --> J[SST632 / SST633 multi-select]
  B --> C
  B --> D
  A --> K[MENU16 + MSGJOBQ job submission]
  K --> L[SST694JQ job wrapper]
  L --> C
  L --> D
  L --> M[SGMCLS class master via query file]
  L --> N[SST627 shared extractor]
  N --> E
  N --> I
  N --> O[SGMBSE / SGMCCTL3 / SGMCCUL2 expansion]
  N --> C
  N --> D
  N --> P[WRKDBT working class list]
  L --> Q[SST694 second stage]
  Q --> P
  Q --> R[SGMCLJL1 schedule / SSTMTML1 / SSTMTML2 students / SGMCCU / SGMCCT]
  Q --> S[WRKSSN working student list]
  Q --> T[WRKDBA advance lookup]
  Q --> U[SGMCCV conversions]
  L --> V[WRKPST working post files]
  S --> W[Report programs SST695-699 - not staged]
  P --> W
```

## 21. Logical Architecture

Interactive tier: CL wrapper (SST693CL) + panel (SST693) on the user
workstation, validating against the school/course-unit/teacher masters and the
authorisation files and persisting single selections in per-request working-file
members. Batch tier: scheduled/immediate job (SST694JQ) that creates the
additional working files, opens the class master with the Commencement Month
window, runs the shared extractor (SST627) to expand blank selections and load
WRKDBT, runs the second stage (SST694) to attach retained students, teachers
and advancement matches (WRKSSN, WRKDBA), and dispatches the selected report
programs (not staged) which consume the sorted views and spool the reports. The
interactive and batch tiers communicate strictly through the working-file
members.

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
- The panel carries 19 error messages and roughly a dozen validation blocks;
  the run-at date/time block is duplicated almost verbatim across the SST report
  family (S541/S542/S543/S545 share it).
- The second stage (SST694) is the most complex program in this module: nested
  class/schedule/student loops, a two-pass advance lookup build, and per-student
  match storage in three parallel field groups (SSN001-012).

### 23.2 Notable Patterns
- Two-stage batch extraction: shared class-level extractor (SST627, also used
  by S542) followed by module-specific student-level program (SST694).
- Per-request working-file members (MBRGET/ADDMBR/ZAPMBR/ADDLFMBR) as the
  parameter object between interactive and batch jobs; LF members (WRKPSTL1,
  WRKDBTL3) created for report-side copies.
- OPNQRYF used both for the class master window and for per-report sorted views
  (WRKSSN1/2, WRKDBT2/3/4).
- Authorisation-driven "all" expansion: the user's own base access defines what
  "all course units" means in the batch job.
- Run queue differs per module (8228 here vs 9322 in S542) -- both resolved via
  MENU16.

### 23.3 Missing Documentation
- Report/summary programs SST695/696/697/698/699 and their printer files are
  not staged; report content is Unable to determine from source code.
- Physical file definitions (SGMCU, SGMCCT, STCMST, SGMCLS, SGMCLJL1, SSTMTML1/
  2, SGMCCV, SGMCUA, SCHUCT, SCHCPD, WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKDLC,
  WRKDPT, MENUPRF) are not staged; field names and keys are inferred from RPG
  usage and marked "inferred".
- The business meaning of the SGMCCT list (blocked/retired course codes?) is
  undocumented, as is the exact meaning of the SGMCCV conversion relationship
  used for the advancement test.
- The class window is built from the Commencement Month only (both bounds from
  &FRYM in SST694JQ); the intent (classes commencing in that month) is the only
  consistent reading but is not documented in the source.

### 23.4 Commented-out / removed code
- **SGM527/SCHUAL school-authorisation block (SST693.RPG CHKSTR; SST627.RPG
  all-schools loop, dated 220212/090312):** the SCHUAL file spec is present, but
  the chain and the SGM527 call that would set OUTCDA (and raise ERR15) are
  commented out while the active OUTCDA gate remains. The flag is never set in
  the staged source.
- **Panel all-schools/all-course-unit loops (SST693.RPG WRTDTA):** the loops
  that would have expanded blank selections at the panel are commented out
  (C****** prefix); expansion moved to the shared batch extractor (SST627).
- **SGMCUA advance-detail loop (SST694.RPG, dated 06083):** the file spec and
  key list are active but the WRKDBA population loop is commented out; the
  intended contribution is unknown.
- **GOTO INTERACT (SST693CL.CLP):** a commented-out branch that would have
  continued interactively instead of submitting the batch job.
- **Dead error messages:** ERR04 ("Please use 'X' only") and ERR17 ("You are
  not authorised to access course base.") are defined but not referenced in the
  staged code.
- **Cmd06 handler:** the screen shows Cmd06 Search Teacher# (CF06) but no
  matching *INKF handler appears in the staged C-spec.
- **Staged copy artifacts:** several lines carry tool annotation prefixes (e.g.
  "tlh--", "01066", "22022", "06083"); the staged RPG copies contain no D-spec
  section. These are treated as staging/annotation artifacts; the
  corresponding logic is documented as active.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mode | Used by | Availability |
|---|---|---|---|
| SST693FM | Workstation | SST693 | Available (staged) |
| TBLSTR | Keyed read | SST693, SST627 | Available (CTLSRC) |
| SGMCCUL1 | Keyed read | SST693 | Not found (definition not staged) |
| SGMCCU | Keyed read | SST694 | Not found (definition not staged) |
| SGMCCT | Keyed read | SST693, SST694 | Not found (definition not staged) |
| STCMST | Keyed read | SST693 | Not found (definition not staged) |
| SGMCLS | Read (query file) / keyed read | SST627 (window), SST694 | Not found (definition not staged) |
| SGMCLJL1 | Keyed read | SST694 | Not found (definition not staged) |
| SSTMTML1 | Keyed read | SST694 | Not found (definition not staged) |
| SSTMTML2 | Keyed read | SST694 | Not found (definition not staged) |
| SGMCCV | Keyed / set-ll read | SST694 | Not found (definition not staged) |
| SGMCUA | (spec present, usage commented) | SST694 (commented) | Not found (definition not staged) |
| SCHUCT | Keyed read | SST693, SST627 | Not found (definition not staged) |
| SCHCPD | Keyed read | SST693, SST627 | Not found (definition not staged) |
| WRKDLC | Update / read (working member) | SST693, SST627, SST694JQ | Not found (definition not staged) |
| WRKDPT | Update / read (working member) | SST693, SST627, SST694, SST694JQ | Not found (definition not staged) |
| WRKDBT | Read / clear (working member) | SST627, SST694, SST694JQ | Not found (definition not staged) |
| WRKDBA | Update / read (working member) | SST694, SST694JQ | Not found (definition not staged) |
| WRKSSN | Update / read (working member) | SST694, SST694JQ | Not found (definition not staged) |
| WRKPST / WRKPSTL1 / WRKDBTL3 | Working member (+ LF) | SST694JQ (for report programs) | Not found (definition not staged) |
| MENUCTL | Read (chain) | SST693 | Available (CTLSRC) |
| MENUPRF | Read (chain) | SST693, SST627 | Not found (definition not staged) |
| SCHUAL | (spec present, usage commented) | SST693, SST627 (commented) | Not found (definition not staged) |
| SGMBSE / SGMCCTL3 / SGMCCUL2 | Read | SST627 (shared expansion) | Not found (definitions not staged) |

### A.2 Programs

| Program | Availability |
|---|---|
| SST693 / SST693CL / SST694 / SST694JQ | Available (staged) |
| SST627 | Available (staged in the S542 module folder) |
| SST632 / SST633 | Available (staged in _SUBPROGRAMS) |
| SST695, SST696, SST697, SST698, SST699 | Not found |
| SGM580 | Available (SCSRC) |
| SGM527 | Available (staged in _SUBPROGRAMS; call commented out) |
| ARR004 | Available (staged in _SUBPROGRAMS, FASRC) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| DAT505, DAT506 | Available (staged in _SUBPROGRAMS) |
| IDATE | Available (staged in _SUBPROGRAMS) |
| DATCHG, DATGET, DATE10, DAT507 | Available (CTLSRC) |
| MENU16, MSGJOBQ | Available (CTLSRC) |
| MBRGET, ADDMBR, ZAPMBR, ADDLFMBR | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST693FM | Available (staged) |
| SST632FM | Available (staged in _SUBPROGRAMS, external module) |
| SST633FM | Available (staged in _SUBPROGRAMS, external module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (report printer files) | Not found (report programs not staged) |

### A.5 Summary

24 database files (2 available definitions: TBLSTR, MENUCTL; 22 not staged),
28 program references (19 available, 9 not found: the 5 report/summary programs
plus MBRGET/ADDMBR/ZAPMBR/ADDLFMBR; SGM527 not counted as live due to commented
call), 3 display files, 0 staged printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST693CL.CLP | 89 | 01_SOURCE_FILE\SST693_Retention_To_Extension_Crses\SST693CL.CLP |
| SST693.RPG | 603 | 01_SOURCE_FILE\SST693_Retention_To_Extension_Crses\SST693.RPG |
| SST693FM.DSPF | 148 | 01_SOURCE_FILE\SST693_Retention_To_Extension_Crses\SST693FM.DSPF |
| SST694.RPG | 355 | 01_SOURCE_FILE\SST693_Retention_To_Extension_Crses\SST694.RPG |
| SST694JQ.CLP | 155 | 01_SOURCE_FILE\SST693_Retention_To_Extension_Crses\SST694JQ.CLP |
| SST627.RPG (shared) | 172 | 01_SOURCE_FILE\SST626_Retention_and_Dropout_Report\SST627.RPG (documented in S542) |

Full text in the staged source folders; not reproduced here.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS for SST693 (module S543) from staged source |
| 2.0 | December 2026 | Business View v2: embedded BR (sec 8), US (sec 9), full ERD (sec 9A); UPPER_SNAKE erDiagram entities; ASCII only |

## Appendix D: Program Call Matrix

### SST693CL.CLP

| CALL / command | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | MBRGET | Allocate working member name | Not found |
| CALL | ADDMBR (x2) | Create members in WRKDPT, WRKDLC | Not found |
| CALL | SST693 | Run the panel | Staged (this folder) |
| CALL | MENU16 | Resolve run queue (option 8228) | CTLSRC |
| SBMJOB | SST694JQ | Submit job (immediate or scheduled) | Staged (this folder) |
| CALL | MSGJOBQ | Announce job 'SST694JQ' / 'SST694' | CTLSRC |
| CALL | ZAPMBR (x2) | Delete working members (cancel path) | Not found |

### SST693.RPG

| CALL | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | SGM580 | Entry gate: school user authority check (group 'SCH', min level 9, PRGNM 'SST693') | SCSRC |
| CALL | SST632 | Multi-school selection | _SUBPROGRAMS |
| CALL | SST633 | Multi-course-unit selection | _SUBPROGRAMS |
| CALL | ARR004 | Assemble teacher display name | _SUBPROGRAMS (FASRC) |
| CALL | SGM525 (x2) | Year-month format check (commencement, end) | _SUBPROGRAMS |
| CALL | DAT506 (x3) | Year-range check (both months, run-at date) | _SUBPROGRAMS |
| CALL | DAT507 (x3) | YMD/DMY conversions (both months, screen date) | CTLSRC |
| CALL | DAT505 | Run-at date conversion | _SUBPROGRAMS |
| CALL | IDATE | Run-at date calendar check | _SUBPROGRAMS |
| CALL | DATCHG (x2) | Date format change (SYS to YMD) | CTLSRC |
| CALL | DATGET | System date | CTLSRC |
| CALL | DATE10 | Screen date with century | CTLSRC |
| CALL (commented) | SGM527 | School authorisation check | _SUBPROGRAMS (call commented out) |

### SST694.RPG

| CALL | Target | Purpose | Where staged |
|---|---|---|---|
| (none) | -- | Pure file-logic program | -- |

### SST694JQ.CLP

| CALL / command | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | MENU16 | Resolve run queue (option 8228) | CTLSRC |
| CALL | ADDMBR (x4) / ADDLFMBR (x2) | Create working members (WRKDBT, WRKDBA, WRKSSN, WRKPST, LF WRKPSTL1, WRKDBTL3) | Not found |
| CALL | SST627 | Shared first-stage extractor (expand selections, load WRKDBT) | S542 module folder |
| CALL | SST694 | Second-stage extractor (students, advance lookup, matches) | Staged (this folder) |
| CALL | SST695 | Report 1 print (details) | Not found |
| CALL | SST697 | Summary build (reports 2/3/4) | Not found |
| CALL | SST696 / SST698 / SST699 | Report 2 / 3 / 4 print | Not found |
| CALL | ZAPMBR (x8) | Release all working members | Not found |

---

*End of SST693 Complete Functional Specification -- Business View v2.0, module S543.*

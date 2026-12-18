# STC833 -- Extract Teaching Day/Course/AvgHrs
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.x |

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
- Appendix A: Dependency Inventory
- Appendix B: Source Code Listing
- Appendix C: Prompt Version History
- Appendix D: Program Call Matrix

## 1. Executive Summary

STC833 is the selection module for the Teaching Day/Course/Average-Hours
extraction. A school administration user picks the report month, an optional
school (or multi-selected schools), an optional course base (or multi-selected
course bases) and a teaching group, and optionally schedules a run-at date and
time. On acceptance, the controller submits the background job STC834JQ which
performs the actual extraction.

### 1.1 Source Files Analyzed

| File | Role | Staged path |
|---|---|---|
| STC833CL.CLP (96 lines) | CL controller: auth, work files, job submission | 01_SOURCE_FILE\STC833_Extract_Teaching_Day_Course_AvgHrs\ |
| STC833.RPG (503 lines) | Selection screen program | 01_SOURCE_FILE\STC833_Extract_Teaching_Day_Course_AvgHrs\ |
| STC833FM.DSPF (106 lines) | Selection screen display file | 01_SOURCE_FILE\STC833_Extract_Teaching_Day_Course_AvgHrs\ |

### 1.2 Scope

In scope: the selection screen, its validation, the temporary work-file
preparation, and the job submission logic. Out of scope (source not staged):
the batch extraction job STC834JQ and the course base multi-selection subfile
SST681 -- both are marked Not found and their behaviour is not documented here
beyond the interface the controller exposes to them.

## 2. Program Overview

### 2.1 STC833CL (CL controller)

Sequence:
1. Retrieve the IBM i user profile; call SGM580 with group SCH, minimum level
   1, program name STC833. If the result is not OK, end.
2. Call MBRGET for a private member roll name; call ADDMBR to create that
   member in WRKDPT and WRKDLC; OVRDBF both files to that member.
3. CALL STC833 passing (report month, school flag, course base flag, group,
   run at date, run at time, cancel/accept code).
4. If the result is CANCEL, zap both work-file members and end.
5. Otherwise: clear all file overrides (DLTOVR *ALL); read system option 9322
   via MENU16 to get the job queue name; if the run at date is zero, submit
   STC834JQ immediately, else schedule it with SCDDATE/SCDTIME; post the
   "job submitted" message via MSGJOBQ.

### 2.2 STC833 (RPG selection program)

One screen (SCRN1). Opens MENUCTL (record 1) for control text, retrieves the
century-inclusive system date, resolves the education user from MENUPRF, and
initialises defaults (report month = current YYYYMM, flags N, run at date/time
blank). The main loop handles Cmd01 (cancel), Cmd03 (multi school via SST632),
Cmd04 (multi course base via SST681), then validates and either loops back on
error or writes selections (subroutine WRTDTA) and returns ACCEPT.

Subroutines: WRTDTA (write selections), CHKSTR (validate school), CHKBSE
(validate course base), INIT (initialise).

### 2.3 STC833FM (display file)

One record format SCRN1 with fields: control centre text, system date/time,
error line, school base number and name, course base number and description,
title, report month as at, run at date, run at time, group code and group
description, and the command-key line. Write-protect indicators 21/22/23/24/
27/31/32 control field display attributes. A fixed note line reads "Skip rec
if Teacher Letter Of Appointment effectve mth > as at mth".

## 3. Functional Specification

### 3.1 Selection screen (SCRN1)

The user sees the current system date and time, an error line, and the
following input fields:

- **School Base** -- 3-digit number; blank means all authorised schools.
  The name/description line shows the resolved name, "Blank = all authorised
  schools", or "Multi-selected".
- **Course Base** -- 3-digit number; blank means all course bases. The
  description line shows the resolved description or "Multi-selected".
- **Group** -- up to 6 characters; '?' selects the table default; the
  description is displayed in red.
- **Report Month As At** -- 6 digits YYYYMM; defaults to the current month.
- **Run at Date** -- 8 digits DD/MM/YYYY; optional.
- **Run at Time** -- 6 digits HH:MM:SS; optional.

Command keys: Cmd01 Return (cancel), Cmd03 Multi School, Cmd04 Multi Course
Base, Cmd07 Accept Selections.

### 3.2 Multi-school selection (Cmd03)

Calls SST632. If a school set is returned, the school number is cleared, the
description shows "Multi-selected" and the field is write-protected. If
nothing is selected, the field reverts to "all".

### 3.3 Multi-course-base selection (Cmd04)

Calls SST681 with the same write-protect/"Multi-selected" pattern for the
course base field. (SST681 source is Not found; interface only.)

### 3.4 Acceptance (Cmd07)

Validation order: school (CHKSTR) -> course base (CHKBSE) -> group table
lookup -> report month (blank / format / year range / not future-month) ->
run at date (valid / year range / not future) -> run at time (required-with-
date / range / minutes / seconds / not-past-today). On success the WRTDTA
subroutine writes selections and the program returns ACCEPT to the controller.

## 4. Logical Application Structure

```
STC833CL (CL)
  |-- SGM580            authority check
  |-- MBRGET            private member roll name
  |-- ADDMBR            create work-file members (x2)
  |-- STC833 (RPG)      selection screen
  |     |-- SST632      school multi-selection
  |     |-- SST681      course base multi-selection (Not found)
  |     |-- SGM525 / DAT506 / IDATE / DAT505 / DATCHG / DATGET / DATE10 / DAT507 / DAT508
  |     |                date validation/conversion
  |     |-- TBLF03 / TBLF04   group code table lookups
  |     |-- (SGM527 commented out)
  |-- MENU16            option 9322 -> job queue
  |-- SBMJOB -> STC834JQ (Not found)
  |-- MSGJOBQ           user notification
  |-- ZAPMBR            cancel cleanup (x2)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller authenticates the user (SGM580, SCH group, level 1). It then
creates a private member in each selection work file and overrides the files
to it. The selection screen opens with the current month pre-filled. The user
may multi-select schools or course bases via subfiles. On acceptance the
program validates every field; any failure shows an error and returns to the
screen. On success the chosen school (if any) is written to the WRKDLC member
and the chosen course base (if any) to the WRKDPT member. Control returns to
the controller, which resolves the job queue from option 9322 and submits
STC834JQ immediately or at the scheduled date/time, then posts a message to
the user. On cancel the private members are removed.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC833CL starts] --> B[SGM580 SCH level 1 check]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[MBRGET + ADDMBR + OVRDBF work files]
    D --> E[STC833 selection screen]
    E --> F{Cmd}
    F -- 03 --> G[SST632 multi school]
    G --> E
    F -- 04 --> H[SST681 multi course base]
    H --> E
    F -- 01 --> I[CANCEL -> ZAPMBR x2 -> End]
    F -- 07 --> J[Validate all fields]
    J -- Error --> E
    J -- OK --> K[WRTDTA write selections]
    K --> L[Return ACCEPT to CL]
    L --> M[DLTOVR + MENU16 option 9322]
    M --> N{Run at date zero}
    N -- Yes --> O[SBMJOB STC834JQ immediate]
    N -- No --> P[SBMJOB STC834JQ scheduled]
    O --> Q[MSGJOBQ notify]
    P --> Q
    Q --> Z
```

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Auth result not OK | SGM580 returns not OK | End program |
| Multi-school selected | SST632 returns Y | Write-protect field, label Multi-selected |
| Multi-school not selected | SST632 returns N | Field = all |
| School entered but not found | TBLSTR chain miss | Error 1 |
| Course base entered but not found | SGMBSE chain miss | Error 9 |
| Report month blank | WASYM = 0 | Error 6 |
| Report month bad format | SGM525 flag Y | Error 7 |
| Report month future | WASYM > current YYYYMM | Error 8 |
| Run at date invalid | IDATE error Y | Error 2 |
| Run at date future | date > current date | Error 3 |
| Run at time 0 with date | WRUNTM = 0 and date set | Error 4 |
| Run at time out of range | <0 or >235959 or min/sec >59 | Error 5 |
| Run at time past (today) | same day and time < QTIME | Error 5 |
| Accept result | CANCOD = ACCEPT | Controller submits job |
| Cancel result | CANCOD = CANCEL | Controller zaps members |

## 7. State Transitions

- **Screen state**: ENTER -> (error) -> ENTER; ENTER -> (accept) -> WRITTEN.
- **Work-file member**: CREATED (ADDMBR) -> POPULATED (WRTDTA on accept) or
  REMOVED (ZAPMBR on cancel).
- **Job**: NOT_SUBMITTED -> SUBMITTED (immediate or scheduled) -> (background,
  out of scope).

## 8. Business Rules

Full list embedded from the Business Rules Wiki.

- **BR-001 School User Authentication Required** -- The controller verifies
  the calling user against the School (SCH) user group before anything else.
  Source: STC833CL lines 39-47.
- **BR-002 Minimum Access Level of 1** -- SGM580 called with MINLVL 1, program
  STC833. Source: STC833CL lines 33, 44.
- **BR-003 Report Month Defaults to Current Month** -- WASYM = system date /
  100. Source: STC833.RPG INIT lines 473-483.
- **BR-004 Report Month Mandatory and Bounded** -- not blank, valid YYYYMM,
  not later than current month. Source: STC833.RPG lines 145-188.
- **BR-005 Blank School Means All** -- MTRNUM set to N when no school.
  Source: WRTDTA lines 329-331.
- **BR-006 Entered School Must Exist** -- TBLSTR chain, error 1. Source:
  CHKSTR lines 394-427.
- **BR-007 School Authorisation Disabled** -- SGM527 commented (06032),
  OUTCDA forced Y; error 10 unreachable. Source: CHKSTR lines 411-424.
- **BR-008 Blank Course Base Means All** -- MCRBSE N when none; legacy block
  commented. Source: WRTDTA lines 368-388.
- **BR-009 Entered Course Base Must Exist** -- SGMBSE chain, error 9. Source:
  CHKBSE lines 431-446.
- **BR-010 Multi-School via Cmd03** -- SST632; write-protect; label. Source:
  lines 85-99.
- **BR-011 Multi-Course-Base via Cmd04** -- SST681; write-protect; label.
  Source: lines 101-116.
- **BR-012 Group Validated Against Code Table** -- STCGRP; '?' default.
  Source: lines 121-142.
- **BR-013 Run at Date/Time Optional** -- immediate when blank. Source: CLP
  lines 79-92.
- **BR-014 Run at Date Valid and Not Future** -- IDATE/DAT506/date compare.
  Source: lines 201-259.
- **BR-015 Run at Time Rules** -- required with date, range, not past. Source:
  lines 263-298.
- **BR-016 Private Temporary Member** -- MBRGET/ADDMBR/OVRDBF; ZAPMBR on
  cancel. Source: CLP lines 52-56, 94-95.
- **BR-017 Job Submitted to Configured Queue** -- option 9322; SBMJOB;
  MSGJOBQ. Source: CLP lines 67-92.
- **BR-018 Teachers Beyond Appointment Start Skipped** -- screen note; skip
  in batch job (Not found). Source: STC833FM lines 104-106.

## 9. User Stories

Full list embedded from the User Stories document.

- **US-001 Secure Access** -- As a school administration user, I want to be
  checked against the School group before use, so that only authorised users
  can submit extraction jobs. Acceptance: SGM580 SCH level 1 called first;
  non-OK terminates before the screen. Covers BR-001, BR-002.
- **US-002 Define Report Selections** -- As a school administration user, I
  want to choose month, school, course base and group, so the extraction
  covers the period and scope I need. Acceptance: month defaults to current
  YYYYMM; blank school = all; blank course base = all; group '?' = default;
  group must exist in STCGRP. Covers BR-003..005, BR-008, BR-012.
- **US-003 Multi-Select Schools or Course Bases** -- As a school
  administration user, I want to pick several schools (Cmd03) or course bases
  (Cmd04) via subfile, so one job covers many. Acceptance: fields write-
  protected and labelled Multi-selected after selection; fallback to all when
  none picked; chosen items written to the private work-file member. Covers
  BR-010, BR-011, BR-016.
- **US-004 Validate Selections** -- As a school administration user, I want
  immediate feedback on invalid values, so I never submit a failing job.
  Acceptance: each invalid field shows its specific error and returns to the
  screen. Covers BR-004, BR-006, BR-009, BR-014, BR-015.
- **US-005 Schedule Job for Later** -- As a school administration user, I
  want to optionally enter run-at date/time, so the extraction runs when I
  want. Acceptance: blank = immediate; valid date/time = scheduled; job
  carries month, flags, group, member name; confirmation message posted.
  Covers BR-013..BR-017.
- **US-006 Cancel Safely** -- As a school administration user, I want to
  cancel, so no stale selections remain. Acceptance: Cmd01 ends with cancel;
  both work-file members zapped; no job submitted. Covers BR-016.

## 10. Validation Rules

See Business Rules Wiki section 6 and the table in section 6 (Decision Logic)
above. All date validations delegate to the shared date utility programs
(DAT505/506/507, DATCHG, DATE10, DATGET, IDATE, SGM525).

## 11. Business Objects

- **ReportSelection** -- month, school flag, course base flag, group, run at
  date/time (in-program; passed to job as parameters).
- **SchoolSelectionRow** -- WRKDLC row for a selected school.
- **CourseBaseSelectionRow** -- WRKDPT row for a selected course base.
- **JobSubmission** -- job name, job queue, optional schedule date/time.

## 12. Database Analysis

### 12.1 TBLSTR (School)
Read-only keyed lookup; validates the entered school base and returns its
name.

### 12.2 SGMBSE (Course Base)
Read-only keyed lookup; validates the entered course base and returns its
description.

### 12.3 MENUPRF (User Menu Preference)
Keyed by signed-on user profile; returns the education user number.

### 12.4 WRKDLC (School Selection work file)
Update file; private member per run; rows written for the selected school(s).

### 12.5 WRKDPT (Course Base Selection work file)
Update file; private member per run; rows written for the selected course
base(s).

### 12.6 MENUCTL (Menu Control)
One-record control file for titles; opened, chained, closed.

### 12.7 TBLFLD (Code Table)
Partitioned code table; STCGRP partition used for the teaching group.

### 12.8 OPTIONS (System Option)
Read via MENU16; question 9322 gives the job queue alpha value.

### 12.x ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL ||--o{ SCHOOL_SELECTION : "selected into"
    COURSE_BASE ||--o{ COURSE_BASE_SELECTION : "selected into"
    CODE_TABLE ||--o{ REPORT_SELECTION : "validates group in"
    SYSTEM_OPTION ||--o| BATCH_JOB_SUBMISSION : "routes job to"

    SCHOOL {
        number SchoolNumber
        string SchoolName
    }
    COURSE_BASE {
        number CourseBaseNumber
        string Description
    }
    SCHOOL_SELECTION {
        number School
        number Department
    }
    COURSE_BASE_SELECTION {
        number CourseBase
        number Department
    }
    CODE_TABLE {
        string PartitionName
        string CodeValue
        string Description
    }
    SYSTEM_OPTION {
        number OptionNumber
        string AlphaValue
    }
    REPORT_SELECTION {
        number ReportMonth
        string Group
    }
    BATCH_JOB_SUBMISSION {
        string JobName
        string JobQueue
    }
```

## 13. Data Flow

1. User profile -> SGM580 -> access result (controller).
2. System date (DAT508/DAT507/DATE10) -> default report month and current-
   month boundary.
3. User input (screen) -> validation utilities -> error or clean values.
4. Clean selections -> WRKDLC / WRKDPT private member (WRTDTA).
5. Parameters (month, flags, group, run at date/time, member name) ->
   STC834JQ via SBMJOB.
6. Option 9322 (MENU16) -> job queue name -> SBMJOB.

## 14. User Interface Analysis

Single screen SCRN1 (24x80). Fields in business terms:

| Field | Type | Edit | Note |
|---|---|---|---|
| School Base | 3-digit number | blank = all | name/desc line resolves |
| Course Base | 3-digit number | blank = all | desc line resolves |
| Group | 6-char | ? = default | desc shown in red |
| Report Month As At | 6-digit YYYYMM | default current | (YYYYMM) hint |
| Run at Date | 8-digit DD/MM/YYYY | optional | |
| Run at Time | 6-digit HH:MM:SS | optional | |

Command keys: Cmd01 Return, Cmd03 Multi School, Cmd04 Multi Course Base,
Cmd07 Accept Selections. Error line at row 21; control text at rows 1-2.

## 15. Reports

The module itself produces no report. It submits the background job
STC834JQ, which generates the Teaching Day/Course/Average-Hours output. The
job's source is Not found, so the report layout cannot be documented from
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

See Appendix A (A.2) and Appendix D for the full inventory. Key callees:
SGM580, MBRGET, ADDMBR, ZAPMBR, SST632, SST681 (Not found), MENU16, MSGJOBQ,
STC834JQ (Not found), and the date/table utility set.

### 16.2 Display Files

STC833FM (single format SCRN1). The multi-selection subfiles use their own
display files owned by SST632 / SST681.

## 17. Error Handling

Errors are surfaced on the screen error line (row 21) using a numbered error
table (10 messages). Each validation failure sets the relevant write-protect
indicator and loops back to the screen. Authority failure ends the program
silently (no screen). Work-file member cleanup is guaranteed on cancel by
ZAPMBR.

## 18. Security

- SGM580 SCH-group, level-1, program STC833 gate (controller).
- Private work-file member per run isolates concurrent users.
- The per-school authorisation check (SGM527) is commented out (revision
  06032), so any level-1 user can currently select any school -- flagged as a
  known risk.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CL[STC833CL] --> A580[SGM580]
    CL --> MGET[MBRGET]
    CL --> AMBR[ADDMBR]
    CL --> ZMBR[ZAPMBR]
    CL --> RPG[STC833]
    CL --> M16[MENU16]
    CL --> JQ[STC834JQ - Not found]
    CL --> MJQ[MSGJOBQ]
    RPG --> S632[SST632]
    RPG --> S681[SST681 - Not found]
    RPG --> D525[SGM525]
    RPG --> D506[DAT506]
    RPG --> IDT[IDATE]
    RPG --> D505[DAT505]
    RPG --> DCHG[DATCHG]
    RPG --> DGET[DATGET]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> D508[DAT508]
    RPG --> T03[TBLF03]
    RPG --> T04[TBLF04]
```

| Caller | Callee | Purpose |
|---|---|---|
| STC833CL | SGM580 | authority check |
| STC833CL | MBRGET/ADDMBR/ZAPMBR | private member lifecycle |
| STC833CL | STC833 | selection screen |
| STC833CL | MENU16 | job queue option |
| STC833CL | STC834JQ | batch job (Not found) |
| STC833CL | MSGJOBQ | user notification |
| STC833 | SST632 / SST681 | multi-selection |
| STC833 | date/table utilities | validation/lookup |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    UI[STC833FM screen] --> STC833[STC833 RPG]
    STC833 --> WLC[WRKDLC]
    STC833 --> WPT[WRKDPT]
    STC833 --> TBL[TBLSTR]
    STC833 --> BSE[SGMBSE]
    STC833 --> PRF[MENUPRF]
    STC833 --> CTL[MENUCTL]
    STC833 --> TFL[TBLFLD STCGRP]
    CL[STC833CL] --> STC833
    CL --> WLC
    CL --> WPT
    CL --> OPT[OPTIONS 9322]
    CL --> JOB[STC834JQ - Not found]
```

## 21. Logical Architecture

A thin CL controller handles cross-cutting concerns (auth, private resources,
job submission, notification) while a single RPG program owns the
user-facing selection and validation. Selections cross the interactive/batch
boundary through two mechanisms: CALL parameters and private work-file
members. This keeps the interactive program free of batch logic.

## 22. Diagram Index

| # | Name | Section |
|---|---|---|
| 1 | Process Flow | 5.2 |
| 2 | Component Dependency | 20 |
| 3 | Call Hierarchy | 19 |
| 4 | ERD | 12.x |

## 23. Technical Observations

### 23.1 Code Complexity
The RPG is a single long main loop with inline validation; complexity is
moderate but the validation sequence is deeply nested (date/time branches).
Subroutines isolate the write and the two master-data validations.

### 23.2 Notable Patterns
- Private member + OVRDBF pattern for per-run isolation of shared work files.
- Flag parameters (Y/N) alongside work-file rows to convey "all".
- Reuse of generic work files (WRKDPT/WRKDLC) for an unrelated selection
  purpose.
- Date handling spread across many shared utilities (DAT505/506/507/508,
  DATCHG, DATE10, DATGET, IDATE, SGM525).

### 23.3 Missing Documentation
- STC834JQ and SST681 are Not found in staging; the batch report and the
  course-base multi-selection UI are undocumented.
- No menu mapping is present in the staged source for this module.

### 23.4 Commented-out / removed code
- SGM527 school-authorisation call commented out (06032); OUTCDA forced 'Y'.
- All-schools (lines 333-348) and all-course-bases (lines 372-388) write
  blocks in WRTDTA commented out.
- Revision 24076 changed the "all" flag value handling (WTRNUM=0 -> N,
  WGBNUM=0 -> N).
- CLP line 65: commented `GOTO INTERACT`.

## Appendix A: Dependency Inventory

### A.1 Database Files
| File | Availability |
|---|---|
| STC833FM | Available |
| TBLSTR | Available |
| SGMBSE | Available |
| MENUPRF | Available |
| WRKDPT | Available |
| WRKDLC | Available |
| MENUCTL | Available (CTLSRC) |
| TBLFLD | Available |
| OPTIONS | Available |

### A.2 Programs
| Program | Availability |
|---|---|
| STC833CL / STC833 | Available |
| SGM580 | Available |
| MBRGET / ADDMBR / ZAPMBR | Available (CTLSRC) |
| SST632 | Available |
| SST681 | Not found |
| MENU16 | Available (CTLSRC) |
| MSGJOBQ | Available (CTLSRC) |
| STC834JQ | Not found |
| DAT505 / DAT506 / DAT507 / DAT508 | Available |
| DATCHG / DATGET / DATE10 | Available (CTLSRC) |
| IDATE | Available |
| SGM525 | Available |
| SGM527 | Available (not called) |
| TBLF03 / TBLF04 | Available (MMSRC) |

### A.3 Display Files
| File | Availability |
|---|---|
| STC833FM | Available |

### A.4 Printer Files
None.

### A.5 Summary
- Available: 21 of 23 tracked dependencies.
- Not found: 2 (SST681, STC834JQ).

## Appendix B: Source Code Listing

### B.1 Source File Index
| File | Lines | Staged path |
|---|---|---|
| STC833CL.CLP | 96 | 01_SOURCE_FILE\STC833_Extract_Teaching_Day_Course_AvgHrs\ |
| STC833.RPG | 503 | 01_SOURCE_FILE\STC833_Extract_Teaching_Day_Course_AvgHrs\ |
| STC833FM.DSPF | 106 | 01_SOURCE_FILE\STC833_Extract_Teaching_Day_Course_AvgHrs\ |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 functional specification |

## Appendix D: Program Call Matrix

| Calling file | CALL target | Purpose | Where staged |
|---|---|---|---|
| STC833CL.CLP | SGM580 | auth | _SUBPROGRAMS |
| STC833CL.CLP | MBRGET / ADDMBR / ZAPMBR | member mgmt | _SUBPROGRAMS |
| STC833CL.CLP | STC833 | screen | module folder |
| STC833CL.CLP | MENU16 | option 9322 | CTLSRC (staged SST930) |
| STC833CL.CLP | STC834JQ | batch job | Not found |
| STC833CL.CLP | MSGJOBQ | notify | CTLSRC |
| STC833.RPG | SST632 | multi school | _SUBPROGRAMS |
| STC833.RPG | SST681 | multi course base | Not found |
| STC833.RPG | SGM525 / DAT506 / IDATE / DAT505 / DATCHG / DATGET / DATE10 / DAT507 / DAT508 | date utils | _SUBPROGRAMS / CTLSRC |
| STC833.RPG | TBLF03 / TBLF04 | group table | MMSRC |
| STC833.RPG | SGM527 (commented) | school auth | _SUBPROGRAMS |

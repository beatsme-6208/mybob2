# SST761 -- Student Cnt By Age Grp/Lvl/Cls Typ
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
| Figure 4 | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 9A / 12.10 |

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

The Student Cnt By Age Grp/Lvl/Cls Typ module (S541, primary program SST761) lets a
school administration user request a count of students by age group, level and class
type for a given report month (year-month). The user may restrict the report to one
school (or multi-select schools) and to one course code (or multi-select course codes);
a blank selection means "all". On Accept, the selection is stored in per-request working
file members and one batch job is submitted -- immediately, or scheduled for a later
date/time. The batch job resolves the report month (defaulting to the current system
year-month when blank) and runs report program SST762, which reads the student enrolment
file for the report month and spools a report titled "Student Count By Age Group/
Level/Class Type": one section per enrolment status, with counts per course code
bucketed by age group (Children / Teenager / Adult), class type (Individual / Group) and
level (00-08, levels 09 and above rolled into 09), plus per-level totals CT/TT/AT.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST761CL.CLP | 71 | CL entry wrapper: allocates working-file members, runs the panel, submits the batch job, cleans up |
| SST761.RPG | 458 | Panel program: selection, validation, working-list write |
| SST761FM.DSPF | 98 | Selection screen (record format SCRN1) |
| SST762JQ.CLP | 37 | Batch job wrapper: resolves report month, calls the report program, releases members |
| SST762.RPG | 629 | Batch report program: reads enrolments, buckets counts, writes spooled report |
| SST762RP.PRTF | 410 | Printer file: record formats HDR, HDR2, HDR3, BRK01, DET01, FOOTER; PAGESIZE(*N 132) |

### 1.2 Scope

In scope: the full interactive-to-batch chain (SST761CL, SST761, SST762JQ, SST762,
SST762RP) and its documented behaviour. Out of scope: the multi-selection sub-screens
SST632/SST640 (staged separately as sub-programs; their internal selection semantics are
not documented here) and the physical file definitions (not staged).

## 2. Program Overview

### 2.1 SST761CL.CLP (entry wrapper)

Allocates one working-file member name (MBRGET) and adds it to the working course list
(WRKDPT) and working school list (WRKDLC), overriding both files to that member. Calls
the panel program SST761 with the report month, run-at date, run-at time and a
cancel/accept code. If the panel returns CANCEL, it removes all file overrides and
deletes the working members (ZAPMBR). Otherwise it resolves the batch run queue via the
menu control utility (MENU16, option value 8228), submits job SST762JQ with the report
month and member name as parameters (SCDDATE/SCDTIME when a run-at date was entered,
immediately otherwise), and announces the job with the job queue message program
(MSGJOBQ, job 'SST762JQ'). The wrapper performs no authorization call.

### 2.2 SST761.RPG (panel program)

Opens and chains the menu control file (MENUCTL, chain key 1), then chains the menu
preference file (MENUPRF) by user id to obtain the user's menu user number (zero when
the user has no preference record). Initializes the screen (title, system date, default
report month = current system year-month via DATE10 + DAT507). Displays record format
SCRN1 in a loop: Cmd01 (Return) cancels; Cmd02 (Multi School) calls SST632; Cmd04
(Multi Course Code) calls SST640; Cmd07 (Accept) runs the validations (school existence,
course existence, report month, run-at date/time), writes the selection to the working
lists (WRTDTA) and returns ACCEPT. Subroutines: INIT, WRTDTA, CHKSTR, CHKCSE.
Source modification history: 11/10/2011 (screen header rename), 24/02/2012 (check for
sales team/staff file SCHUAL for user access stores -- the related call code is
commented out in the staged source).

### 2.3 SST761FM.DSPF (screen)

24x80 screen, message line at row 24. Record format SCRN1 carries: system name, title,
school number (3 digits) with school name, course code (8 alphanumeric) with course
description, report month (YYYYMM, pre-filled), run-at date (DD/MM/YYYY), run-at time
(HH:MM:SS), system date/time, error message line and the command line (Cmd01 Return,
Cmd02 Multi School, Cmd04 Multi Course Code, Cmd07 Accept Selections). Field labels
"(Blank = all)" (course) and "(Blank = all authorised schools)" (school) confirm the
blank-means-all semantics.

### 2.4 SST762JQ.CLP (batch job wrapper)

Receives the report month (character) and the working member name. Overrides WRKDLC and
WRKDPT to that member. Determines the system year-month from the next inventory day
(DAT508 returns the date, DAT507 reformats DMY to YMD, divide by 100 gives year-month).
Uses the system year-month as the report month only when the passed month is blank;
otherwise the entered month is used. Calls report program SST762 with the resolved month
and finally deletes the two working-file members (ZAPMBR).

### 2.5 SST762.RPG (batch report program)

Receives the report year-month. Resolves the month name (DAT509) for the "For
<month> <year>" header. Subroutines: INIT (menu control chain, screen date, page
overflow flag), PRTDTA (nested loops: working school list -> enrolment status table
'table SFESTS' -> course master -> enrolment detail; applies the counting filters and
buckets counts), GETSTR (school name lookup), WRTD01 (per-level CT/TT/AT totals and
detail line write), INTDTL (bucket reset), OVRFLW (page overflow header re-write).
Main routine order: INIT, INTDTL, PRTDTA, final WRTD01, OVRFLW, footer write. The
header/footer/break line write subroutines (WRITEHDR, WRITEHDR2, WRITEHDR3, WRITEBRK01,
WRITEFOOTER) are referenced but their definitions are not present in the staged copy
(see 23.4).

### 2.6 SST762RP.PRTF (printer file)

Printer file with record formats HDR (report title "Student Count By Age Group/Level/
Class Type"), HDR2, HDR3 (header continuation), BRK01 (school/status/course break line),
DET01 (per-course count line with level columns) and FOOTER ("**** END OF REPORT ****").
PAGESIZE(*N 132) (unlimited page size, 132 columns) appears in the source only; the
effective print attributes are set at build time and Unable to determine from source
code. The file's old TEXT entry ("Active Student Count By Age Group/Class Type")
reflects the pre-11/10/2011 report name.

## 3. Functional Specification

### 3.1 Selection screen

The screen shows: Report Month (defaults to the current system year-month; blank is not
allowed), School (blank = all authorised schools; a 3-digit number selects one school,
which is validated against the school master and its name is displayed), Course Code
(blank = all; validated against the course master and its description is displayed),
Run at Date (optional, DD/MM/YYYY), Run at Time (optional, HH:MM:SS), plus the command
line. Error messages appear on the message line and the screen is re-displayed.

### 3.2 Multi-selection commands

Cmd02 opens the multi-school selection screen (SST632). When one or more schools are
selected, the single-school field is cleared, the school-name field shows
"Multi-selected" and the school field becomes write-protected. Cmd04 opens the
multi-course-code selection screen (SST640); when one or more course codes are selected,
the course-description field shows "Multi-selected" and the course-code field becomes
write-protected. Both sub-screens write their selections to the working lists used by
the batch job.

### 3.3 Accept processing and validation

On Cmd07 (Accept), in order: the entered school (if any) must exist in the school master
(ERR01); the entered course code (if any) must exist in the course master (ERR02); the
report month must not be blank (ERR07) and must be a valid year-month (format check via
SGM525 giving ERR08, then the shared year-range validator DAT506 with its own error
text); the run-at date/time pair is validated as described in BR-006/BR-07 (ERR03-ERR06).
When all checks pass, the selection is written to the working lists (a single school
row or, for a blank school, the schools that pass the authorisation flag -- see BR-005;
a single course row or, for a blank course, all courses) and the panel returns ACCEPT.

### 3.4 Batch job submission

The CL wrapper resolves the run queue (menu control option 8228) and submits one job
named SST762JQ carrying the report month and the working member name. With a run-at
date the job is scheduled (SCDDATE/SCDTIME); without one it runs immediately. The
submission is announced by a job queue message. There is no on-screen completion
confirmation.

### 3.5 Batch report generation

The batch wrapper overrides the working files to the passed member, resolves the report
month (entered month, or the current system year-month when blank), and calls the report
program. The report iterates, for each school on the working school list, each enrolment
status in the status table (table 'SFESTS') and each course in the course master;
courses not on the working course list are skipped. Enrolment rows for the report month
matching the school/region/destination/course context are read from the enrolment file;
rows without an age group are skipped; in-movement rows are counted only for statuses
NWI, RJN, ACT and COV, while out-movement rows are counted for every status (an earlier
out-movement status exclusion was removed on 11/10/2011). A row contributes to the
current section only when its status equals the section status. Detail lines are
written on change of school, status or course; each line carries the per-level counts
for the Children/Teenager/Adult columns. The report ends with the footer line
"**** END OF REPORT ****".

## 4. Logical Application Structure

| Component | Type | Responsibility |
|---|---|---|
| SST761CL | CL program | Entry point; member allocation; job submission; cleanup |
| SST761 | RPG panel | Screen, validation, selection capture |
| SST632 / SST640 | RPG sub-screens (external) | Multi-school / multi-course-code selection |
| SST762JQ | CL job wrapper | Report-month resolution; report invocation; member release |
| SST762 | RPG batch report | Counting logic and spooled report |
| SST762RP | Printer file | Report output layout (132 columns) |
| WRKDLC / WRKDPT | Working files | Per-request school / course selection lists |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user selects the menu. The CL wrapper allocates a working member and opens the
panel. The panel shows the selection screen with the report month defaulted. The user
may multi-select schools (Cmd02) and/or course codes (Cmd04), then Accept (Cmd07). The
panel validates all entries; on any failure the error message is shown and the screen
re-displays. On success the selection is written to the working lists and the panel
returns. The CL wrapper resolves the run queue and submits job SST762JQ (immediately or
scheduled), announces it, and exits. The batch job re-attaches to the working member,
resolves the report month, runs SST762, and releases the member. SST762 spools the
report. If the user instead pressed Return, the wrapper releases the overrides and
deletes the members and exits without submitting.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[User selects menu Student Cnt By Age Grp/Lvl/Cls Typ] --> B[CL wrapper allocates working file members]
  B --> C[Panel shows report month defaulting to current YM]
  C --> D{User accepts Cmd07}
  D -->|Cmd01 Return| E[CL wrapper removes overrides and releases members]
  D -->|No| C
  D -->|Yes| F[Validate report month]
  F -->|blank or invalid| G[Show error message ERR07 or ERR08]
  G --> C
  F -->|valid| H[Validate run at date and time]
  H -->|invalid| I[Show error message ERR03 to ERR06]
  I --> C
  H -->|valid| J[Validate school ERR01 and course ERR02]
  J -->|invalid| K[Show error message]
  K --> C
  J -->|valid| L[Write school selection to working school list]
  L --> M[Write course selection to working course list]
  M --> N[Submit batch job SST762JQ immediate or scheduled]
  N --> O[Batch job resolves report month]
  O --> P[Report program reads enrolments for report month]
  P --> Q[Count rows by age group, class type, level per status]
  Q --> R[Spool report on printer file SST762RP]
```

## 6. Decision Logic

| ID | Decision | Outcomes |
|---|---|---|
| D-01 | Panel command key | Return = cancel; Multi School / Multi Course Code = open sub-screen; Accept = validate and submit |
| D-02 | Sub-screen returned a selection (Y/N) | Y = mark multi-selected and write-protect the field; N = restore single-entry mode |
| D-03 | Entered school exists in school master | Yes = load school name; No = ERR01 |
| D-04 | Entered course code exists in course master | Yes = load description; No = ERR02 |
| D-05 | Report month blank | Yes = ERR07 |
| D-06 | Report month format / year range valid (SGM525, DAT506) | No = ERR08 or DAT506 text |
| D-07 | Run-at date and time both zero | Yes = skip run-at validation; otherwise validate per BR-006/BR-007 |
| D-08 | School field blank on Accept | Yes = all-schools loop (authorisation-flag gated, see BR-005); No = single school row |
| D-09 | Course code blank on Accept | Yes = all-courses loop; No = single course row |
| D-10 | Run-at date present in CL wrapper | Yes = scheduled submission (SCDDATE/SCDTIME); No = immediate submission |
| D-11 | Batch: passed report month blank | Yes = current system year-month from next inventory day; No = entered month |
| D-12 | Report: enrolment row age group blank | Yes = skip row |
| D-13 | Report: row is in-movement ('I') | Counted only for statuses NWI, RJN, ACT, COV; out-movement counted for all statuses |
| D-14 | Report: row status equals current section status | Yes = bucket the count; No = ignore for this section |
| D-15 | Report: change of school / status / course | Write detail totals (WRTD01) and start new section |
| D-16 | Report: page overflow flag set | Re-write report headers, clear flag |

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| Panel open, single school mode | Cmd02 returns a selection | Panel open, multi-school mode (school field write-protected) |
| Panel open, multi-school mode | Cmd02 returns no selection | Panel open, single school mode |
| Panel open, single course mode | Cmd04 returns a selection | Panel open, multi-course mode (course field write-protected) |
| Panel open, multi-course mode | Cmd04 returns no selection | Panel open, single course mode |
| Panel open, valid input | Cmd07 | Working lists written; job submitted; panel exits |
| Panel open, invalid input | Cmd07 | Error shown; panel re-displays (same state) |
| Panel open | Cmd01 | Members released; no job submitted |
| Job in queue (immediate or scheduled) | Job runs | SST762 executes; report spools; members deleted |

## 8. Business Rules

### BR-001: Report month is mandatory and must be in year-month format
The report month field is pre-filled with the current system year-month but may be
changed. A blank report month stops processing with "Report month must not be blank !"
(ERR07). An entry that is not a valid year-month is rejected with "Report month must be
in YYYYMM format." (ERR08).
Source: SST761.RPG (report-month validation, ERR,7 and ERR,8 moves); SST761.RPG error
table (lines 456-457).

### BR-002: Report month is validated by shared date utilities
After the format check, the report month is converted to a date and passed to the
shared format validator (SGM525, ERR08 on failure) and the year-range validator (DAT506,
its own error text returned on failure).
Source: SST761.RPG (CALL 'SGM525', CALL 'DAT506' in report-month validation).

### BR-003: The entered school must exist
When a single school is entered, it is checked against the school master (TBLSTR). A
school that does not exist is rejected with "School selected does not exist." (ERR01).
Source: SST761.RPG (CHKSTR subroutine); error table line 450.

### BR-004: The entered course code must exist
When a single course code is entered, it is matched against the course master
(SGMCCTL1) by course code. A course code that does not exist is rejected with
"Course code selected does not exist." (ERR02).
Source: SST761.RPG (CHKCSE subroutine); error table line 451.

### BR-005: Access to the selected school is checked
The panel carries an authorisation rule ERR09 -- "You are not authorised to access this
school." The staged source implements the gate as an active indicator check
(OUTCDA = 'Y') whose upstream authorisation call (SGM527) is commented out, and the
flag variable is never set in the staged source. The intended behaviour is therefore
"the user must be authorised for the school(s) reported", but the live enforcement
mechanism cannot be traced from the staged files (see Known Gaps / 23.4).
Source: SST761.RPG (commented CALL 'SGM527', active OUTCDA gate, error table line 458).

### BR-006: Run at Date must be valid and not in the past
A run-at date is optional. When entered, it is validated as a calendar date (DAT505 +
IDATE; failure gives "Invalid Run at Date entered." ERR03), checked by the year-range
validator (DAT506), converted to the standard date format (DATCHG), and compared with
the current date -- a run-at date earlier than the current date is rejected with
"Run at Date cannot be before Current Date." (ERR04). A blank run-at date with a
non-zero run-at time also fails with ERR03. Scheduling a later (future) date is
allowed -- that is the purpose of the scheduled batch submission.
Source: SST761.RPG (run-at date validation, ERR,3 and ERR,4); error table lines 452-453.

### BR-007: Run at Time rules
When a run-at date is entered, the time must be non-zero -- a zero time is rejected
with "Run at Time can only be 0 if the Run at Date is blank." (ERR05). The time is
range-checked as HHMMSS (minutes or seconds above 59 give "Invalid Run at Time
entered." ERR06) and a time earlier than the current time on the same day is rejected
with ERR06. When the run-at date is blank, the time must be zero; a non-zero time with
a blank date fails with ERR03.
Source: SST761.RPG (run-at time validation, ERR,5 and ERR,6); error table lines 454-455.

### BR-008: Blank school means all schools
When the school field is blank, the working school list is populated by looping over
the school master (TBLSTR) -- all schools are reported, gated by the authorisation
flag of BR-005. (The screen description says "all authorised schools"; the per-school
authorisation filter in this loop is the commented SGM527/OUTCDA pattern.)
Source: SST761.RPG (WRTDTA all-schools loop over TBLSTR).

### BR-009: Blank course means all courses
When the course code field is blank, all rows of the course master (SGMCCTL1) are
written to the working course list and every course is reported.
Source: SST761.RPG (WRTDTA all-course loop over SGMCCTL1).

### BR-010: One batch job per accepted request
On Accept the CL wrapper submits a single job (SST762JQ) carrying the report month and
the working-file member name; if a run-at date was entered the job is scheduled with
SCDDATE/SCDTIME, otherwise it runs immediately. The job name is announced with a job
queue message (MSGJOBQ, job 'SST762JQ').
Source: SST761CL.CLP (SBMJOB CALL SST762JQ, SCDDATE/SCDTIME, MSGJOBQ).

### BR-011: In the batch job the report month defaults to the current system year-month
The batch wrapper determines the system year-month from the next inventory day (DAT508
to get the date, DAT507 to reformat to year-month-day) and uses it as the report month
only when the passed report month is blank; otherwise the entered report month is used.
Source: SST762JQ.CLP (DAT508, DAT507, blank-parameter check, CALL SST762).

### BR-012: The report reads enrolment records for the report month only
Report program SST762 positions the student enrolment file (SENENR) on the report
year-month and reads the enrolment detail records for the schools and course codes on
the working lists.
Source: SST762.RPG (keyed read of SENENR on report year-month, PRTDTA).

### BR-013: Only enrolment rows with an age group are counted
Enrolment rows whose age-group field (SFEAGC) is blank are skipped; the report is a
count by age group, so rows without an age group carry no bucket.
Source: SST762.RPG (SFEAGC not-blank filter).

### BR-014: In-movement rows are counted only for four active statuses; out-movement rows are all counted
Enrolment rows carry an in/out movement indicator (SFESIO). In-movement rows ('I') are
counted only for enrolment statuses NWI, RJN, ACT and COV. Out-movement rows ('O') are
counted for every status -- an earlier exclusion of statuses ADV, CMP, GRD, TFR and TRM
is commented out in source (change dated 11/10/11) and no longer applies.
Source: SST762.RPG (SFESIO filter block, commented status exclusion).

### BR-015: One report section per enrolment status
The status list driving the report is read from the status table (TBLFLD, table name
'SFESTS'); the report produces one section per status, and a counted row contributes
only when its status equals the status of the current section.
Source: SST762.RPG (TBLFLD 'SFESTS' loop, status equality filter).

### BR-016: Counts are bucketed by age group x class type x level
Each counted row increments a bucket defined by:
- Age group: C = Children, T = Teenager, any other value = Adult;
- Class type: I = Individual, G = Group;
- Level: 00 through 08, with levels 09 and above rolled into level 09.
Per course code the report shows the bucket counts and level totals for the
Children-Type, Teenager-Type and Adult-Type columns (CT / TT / AT).
Source: SST762.RPG (bucket classification and WRTD01 detail write, CT/TT/AT totals).

### BR-017: Report header and page structure
The report title is "Student Count By Age Group/Level/Class Type". The header line
shows "For <month name> <year>" with the month name resolved by the date-name utility
(DAT509). Detail pages break on change of school, status or course, and the report ends
with the footer line "**** END OF REPORT ****". The printer file uses an unlimited page
size of 132 columns.
Source: SST762.RPG (header/footer/BRK01/DET01 controls); SST762RP.PRTF (record formats
HDR, HDR2, HDR3, BRK01, DET01, FOOTER; PAGESIZE(*N 132)).

## 9. User Stories

### Epic 1: Request the student count report

#### US-001 | Request a student count report by age group, level and class type

As a school administration user,
I want to enter a report month and optionally restrict the report to a school and a
course code, and accept,
So that the student count by age group, level and class type is produced for exactly
that scope.

Acceptance Criteria:
- The report month defaults to the current system year-month and can be changed; a blank
  month is rejected with "Report month must not be blank !" and a bad format with
  "Report month must be in YYYYMM format." (BR-001, BR-002).
- A school that does not exist is rejected with "School selected does not exist." and a
  course code that does not exist with "Course code selected does not exist." (BR-003,
  BR-004).
- A blank school means all schools (BR-008) and a blank course code means all courses
  (BR-009); the selected schools and courses are stored to the working lists before the
  job is submitted.
- On Accept, one batch job is submitted carrying the report month and the working-file
  member (BR-010).

#### US-002 | Multi-select schools or course codes

As a school administration user,
I want to pick several schools or several course codes instead of typing one,
So that the report covers exactly the schools/courses I choose.

Acceptance Criteria:
- Cmd02 opens the multi-school selection screen (SST632) and Cmd04 opens the
  multi-course-code selection screen (SST640); both write their selections to the
  working lists used by the batch job.
- After selection the panel shows the multi-selected state and Accept reports the
  selected schools/courses (BR-008, BR-009).

#### US-003 | Schedule the report for a later run date and time

As a school administration user,
I want to enter a run-at date and time,
So that the report job runs when I schedule it rather than immediately.

Acceptance Criteria:
- Run at Date and Run at Time are both optional. When a date is entered it must be a
  valid calendar date and not earlier than the current date (ERR03, ERR04) and the
  time must be a valid HH:MM:SS, non-zero, and not earlier than the current time on
  the same day (ERR05, ERR06).
- When a valid run-at date/time is present the CL wrapper schedules the job with
  SCDDATE/SCDTIME; otherwise the job runs immediately (BR-010).
- If no run-at date is given, the run-at time must be zero; otherwise the run-at
  validation fails (BR-006, BR-007).

### Epic 2: Batch submission and output

#### US-004 | Receive the report as a batch job without tying up the workstation

As a school administration user,
I want the count computed and printed in the background,
So that my workstation is released as soon as I accept.

Acceptance Criteria:
- The CL wrapper submits a single job (SST762JQ) to the run queue resolved from the
  menu control utility (queue reference 8228) and announces it with a job-queue message
  (BR-010).
- The panel returns to the menu immediately after submission; no on-screen print
  confirmation exists (Known Gaps).

#### US-005 | Get a correct count by age group, level and class type

As a school administration user,
I want the report to count students correctly,
So that the figures I print are reliable.

Acceptance Criteria:
- The batch job uses the entered report month, or the current system year-month when
  the month was blank (BR-011).
- Only enrolment rows that carry an age group are counted (BR-013); in-movement rows
  are counted only for statuses NWI, RJN, ACT and COV, while out-movement rows are
  counted for every status (BR-014).
- The report prints one section per enrolment status and, per course code, buckets the
  counts by age group (Children/Teenager/Adult), class type (Individual/Group) and
  level (00-08, with 09 and above rolled into 09), with level totals CT/TT/AT
  (BR-015, BR-016).
- The report header reads "For <month name> <year>" and the report ends with
  "**** END OF REPORT ****" (BR-017).

## 9A. Embedded ERD (Business View)

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### 9A.0 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| School Master | TBLSTR | SCSRC | Store/school number (inferred) | School existence check; source of the all-schools loop |
| Course Master | SGMCCTL1 | SCSRC | Course code (inferred) | Course existence check; source of the all-courses loop |
| Student Enrolment | SENENR | SCSRC | Report YM + enrolment id + school/base/course (inferred) | Source rows counted by the report |
| Enrolment Status Table | TBLFLD | SCSRC | Table name + status value (inferred) | Status list driving the one-section-per-status report (table 'SFESTS') |
| Working School List | WRKDLC | SCSRC (working) | School number | Carries the selected/all schools from panel to batch job |
| Working Course List | WRKDPT | SCSRC (working) | Course number | Carries the selected/all courses from panel to batch job |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Run-queue resolution (queue reference 8228) |
| Student Count Report (printer) | SST762RP | -- | -- | Spooled output, page size *N 132 |

### Figure 4 -- Core Structure: Enrolment, School, Course, and Working Selection Lists

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolName
    }
    COURSE_MASTER {
        string CourseCode PK
        numeric CourseNumber
    }
    STUDENT_ENROLMENT {
        numeric ReportYearMonth
        numeric EnrolmentId
        numeric SchoolNumber
        string CourseCode
        string AgeGroup
        string ClassType
        string Level
        string EnrolmentStatus
        string InOutMovement
    }
    ENROLMENT_STATUS_TABLE {
        string TableName
        string StatusValue
    }
    WORKING_SCHOOL_LIST {
        numeric SchoolNumber
    }
    WORKING_COURSE_LIST {
        numeric CourseNumber
    }
    STUDENT_COUNT_REPORT {
        string ReportLines
    }
    STUDENT_ENROLMENT }o--|| SCHOOL_MASTER : "enrolled at school"
    STUDENT_ENROLMENT }o--|| COURSE_MASTER : "enrolled in course"
    STUDENT_ENROLMENT }o--|| ENROLMENT_STATUS_TABLE : "carries a status value"
    WORKING_SCHOOL_LIST }o--|| SCHOOL_MASTER : "selected school"
    WORKING_COURSE_LIST }o--|| COURSE_MASTER : "selected course"
    STUDENT_ENROLMENT ||--o{ STUDENT_COUNT_REPORT : "counted rows drive report"
```

> **Rendering note:** relationships are application-level reads inside SST761 (panel)
> and SST762 (batch); join keys are inferred from RPG chain/read usage because the file
> definitions are not staged.

### 9A.1 School Master (TBLSTR)

**Purpose:** Register of schools/stores. Used for the school existence check and for
the all-schools loop when the school field is blank.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field, inferred) | Numeric (inferred) | PK (inferred) | 3-digit school field on the panel; written to the working school list |
| School Name | (inferred) | Character (inferred) | -- | Report header per school section |

### 9A.2 Course Master (SGMCCTL1)

**Purpose:** Register of courses. Used for the course-code existence check (chained by
course code) and for the all-courses loop.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Code | (course code key, inferred) | Character 8 (inferred) | PK (inferred) | Panel course field; chain key for the existence check |
| Course Number | (course number, inferred) | Numeric (inferred) | -- | Written to the working course list |
| Course Name / Base fields | (inferred) | Character/numeric (inferred) | -- | Report section heading and enrolment key context per course |

### 9A.3 Student Enrolment (SENENR)

**Purpose:** Student enrolment detail; the rows the report counts.

> **Gap:** file source not staged. Full record layout: Unable to determine from source
> code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Report Year-Month | (year-month key, inferred) | Numeric 6,0 (inferred) | Key part 1 | Keyed read positioned at the report YM |
| Enrolment Id | (enrolment id, inferred) | Character 30 (inferred) | Key part | Unique enrolment record identifier |
| Registration / Destination | (inferred) | (inferred) | Key parts | Part of the keyed read (filled from the school master region/destination) |
| Base / Sub-Base / Category | (inferred) | (inferred) | Key parts | Part of the keyed read (filled from the course master) |
| School | (school key, inferred) | (inferred) | Key part | Matched against the working school list |
| Course | (course key, inferred) | Character 8 (inferred) | Key part | Matched against the working course list |
| Age Group | (age group, inferred) | Character (inferred) | -- | Blank rows are skipped; C = Children, T = Teenager, other = Adult |
| Class Type | (inferred) | Character (inferred) | -- | I = Individual, G = Group |
| Level | (inferred) | Character/numeric (inferred) | -- | 00-08 kept, 09 and above rolled into 09 |
| Enrolment Status | (inferred) | Character (inferred) | -- | Must equal the current status-table section status; in-movement counted only for NWI/RJN/ACT/COV |
| In/Out Movement | (inferred) | Character 1 (inferred) | -- | 'I' in-movement, 'O' out-movement |
| Student Count | (inferred) | Numeric (inferred) | -- | Added into the current bucket |

### 9A.4 Enrolment Status Table (TBLFLD, table 'SFESTS')

**Purpose:** Table-driven list of enrolment statuses; the report produces one section
per status row.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | (inferred) | Character (inferred) | Key part 1 | Value 'SFESTS' selects this module's status list |
| Status Value | (inferred) | Character (inferred) | Key part 2 | One report section per row (e.g. NWI, RJN, ACT, COV, ...) |
| Status Description | (inferred) | Character (inferred) | -- | Printed with the section header |

### 9A.5 Working Selection Lists (WRKDLC, WRKDPT)

**Purpose:** Per-request working-file members carrying the selection from the panel job
to the batch job.

> **Gap:** file source not staged.

| Business Entity | Physical File | Provable usage |
|---|---|---|
| Working School List | WRKDLC | SST761 writes one row per selected (or all) school; SST762 reads the list in its outer loop |
| Working Course List | WRKDPT | SST761 writes one row per selected (or all) course (course number plus zeroed class-context fields); SST762 chains the list in its course loop |

### 9A.6 System Control (MENUCTL)

**Purpose:** Run-queue resolution for the batch job (queue reference 8228) and screen
control text. Read at program startup.
Source: shared control file, Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | (control text, inferred) | Character 40 | Screen header |
| Run Queue Reference | (queue reference 8228) | -- | Batch job run queue resolved via MENU16 |

### 9A.7 Student Count Report (SST762RP)

**Purpose:** Spooled output of the batch report. Record formats HDR (title "Student
Count By Age Group/Level/Class Type"), HDR2/HDR3 (header continuation), BRK01 (school/
status/course break), DET01 (per-course count line) and FOOTER ("**** END OF REPORT
****"); PAGESIZE(*N 132) in source. Field-level report content beyond the record
formats: Unable to determine from source code.

### 9A.8 Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Student Enrolment | School Master | SENENR -> TBLSTR | Many-to-one, read-only | Confirmed | Enrolment rows carry the school; the panel loops TBLSTR for the all-schools case. |
| R-002 | Student Enrolment | Course Master | SENENR -> SGMCCTL1 | Many-to-one, read-only | Confirmed | Enrolment rows carry the course code; the panel chains SGMCCTL1 for the existence check. |
| R-003 | Student Enrolment | Enrolment Status Table | SENENR -> TBLFLD | Many-to-one, read-only | Confirmed | Each counted row's status must equal the current TBLFLD 'SFESTS' section status. |
| R-004 | Working School List | School Master | WRKDLC -> TBLSTR | Many-to-one, control flow | Confirmed | Panel writes selected/all schools; batch job iterates the list as its outer loop. |
| R-005 | Working Course List | Course Master | WRKDPT -> SGMCCTL1 | Many-to-one, control flow | Confirmed | Panel writes one row per selected/all course; batch job iterates the list as its course loop. |
| R-006 | Student Enrolment | Student Count Report | SENENR -> SST762RP | Many-to-one, aggregation | Confirmed | Counted rows are bucketed and written to the spooled report. |

### 9A.9 Key Design Notes

| Note | Detail |
|---|---|
| Blank means all | Blank school = all schools (TBLSTR loop, authorisation-flag gated); blank course = all courses (SGMCCTL1 loop). |
| Selection via working members | The selection travels as per-request members of WRKDLC/WRKDPT allocated by MBRGET/ADDMBR and released by ZAPMBR. |
| Status-driven report shape | The TBLFLD table 'SFESTS' decides how many report sections exist; adding a status row adds a report section. |
| Movement-aware counting | In-movement rows count only for statuses NWI/RJN/ACT/COV; out-movement rows count for all statuses (the 111011 amendment removed the out-movement status exclusion). |
| Bucket roll-up | Levels 09 and above are rolled into level 09; age groups map C = Children, T = Teenager, other = Adult. |

## 10. Validation Rules

| ID | Rule | On Failure |
|---|---|---|
| V-01 | Entered school must exist in the school master | ERR01, screen re-displayed |
| V-02 | Entered course code must exist in the course master | ERR02, screen re-displayed |
| V-03 | Run at Date, when entered, must be a valid calendar date (blank date with non-zero time also fails here) | ERR03, screen re-displayed |
| V-04 | Run at Date must not be earlier than the current date | ERR04, screen re-displayed |
| V-05 | Run at Time must be non-zero when a Run at Date is entered (and zero when the date is blank) | ERR05, screen re-displayed |
| V-06 | Run at Time must be a valid HH:MM:SS value and not earlier than the current time on the same day | ERR06, screen re-displayed |
| V-07 | Report Month must not be blank | ERR07, screen re-displayed |
| V-08 | Report Month must be a valid YYYYMM year-month (format and year range) | ERR08, screen re-displayed |
| V-09 | User must be authorised to access the selected school(s) | ERR09 (gate present in error table; upstream authorisation call commented in staged source) |

## 11. Business Objects

| Business object | Carried by | Life cycle |
|---|---|---|
| Selection request (report month, school selection, course selection, run-at date/time) | Panel screen fields + CLP parameters | Created on screen entry; consumed on Accept |
| Working school list | WRKDLC member | Allocated by CL wrapper; written by panel; read by batch report; deleted by both ends |
| Working course list | WRKDPT member | Allocated by CL wrapper; written by panel; read by batch report; deleted by both ends |
| Report month (resolved) | SST762JQ parameter | Entered month, or system year-month when blank |
| Report output | SST762RP spool | Created by batch report; consumed by the spool reader |

## 12. Database Analysis

### 12.1 SST761FM (display file)
Workstation file for the panel; record format SCRN1; message line at row 24.

### 12.2 TBLSTR (school master)
Keyed read by the panel (existence check, all-schools loop) and the batch report
(school name, region/destination for the enrolment key context). File definition not
staged.

### 12.3 SGMCCTL1 (course master)
Keyed read by the panel (existence check, all-courses loop) and the batch report
(course code, course number, base context for the enrolment key). File definition not
staged.

### 12.4 WRKDLC / 12.5 WRKDPT (working selection lists)
Update files (UF) in the panel, IF in the batch report; per-request members created by
ADDMBR and deleted by ZAPMBR. File definitions not staged.

### 12.6 SENENR (student enrolment detail)
Keyed read in the batch report on the report year-month plus enrolment context key.
File definition not staged.

### 12.7 TBLFLD (table field lookup)
Keyed read on table name 'SFESTS' for the enrolment status list. File definition not
staged.

### 12.8 MENUCTL (system control)
Chained at panel and report startup; source of screen text and the run-queue reference.
Available (CTLSRC).

### 12.9 MENUPRF (menu preference)
Chained by user id in the panel to obtain the user's menu user number (used by the
commented-out authorisation block). File definition not staged.

### 12.10 SCHUAL (sales team/staff user access stores)
File spec present (24022 addition) but all usage is commented out in the staged source;
no live use is provable. File definition not staged.

### 12.11 SST762RP (printer file)
Record formats HDR, HDR2, HDR3, BRK01, DET01, FOOTER; PAGESIZE(*N 132).

### 12.12 ERD Diagram

See the Figure 4 mermaid block in Section 9A (rendered image `diagrams/fig4_erd.jpg`,
to be rendered separately).

## 13. Data Flow

```mermaid
flowchart TD
  A[Selection screen input] --> B[Validation against SCHOOL MASTER and COURSE MASTER]
  B -->|valid| C[Working school list WRKDLC member]
  B -->|valid| D[Working course list WRKDPT member]
  C --> E[Batch job SST762JQ]
  D --> E
  E --> F[Report program SST762]
  F -->|keyed read| G[STUDENT ENROLMENT SENENR]
  F -->|status list| H[ENROLMENT STATUS TABLE TBLFLD SFESTS]
  G --> I[Bucket counters age group x class type x level]
  H --> I
  I --> J[SPS report lines DET01/BRK01/HDR/FOOTER on SST762RP spool]
```

## 14. User Interface Analysis

### Screen: Selection (record format SCRN1)

| Field (business) | Position | Attributes | Notes |
|---|---|---|---|
| System name | Row 1 | 40 chars, read-only | From system control |
| Date / Time | Row 1-2, right | Read-only | System date (with century) and time |
| Title | Row 2 | 40 chars, read-only | "Student Count By Age Group/Lvl/Cls Type" |
| School | Row 5 | 3 digits, input | Blank = all authorised schools; write-protected in multi-school mode |
| School name | Row 5 | 40 chars, read-only | Loaded from school master, or "Multi-selected" |
| Course Code | Row 7 | 8 alphanum, input | Blank = all; write-protected in multi-course mode |
| Course description | Row 7 | 40 chars, read-only | Loaded from course master, or "Multi-selected" |
| Report Month | Row 9 | 6 digits YYYYMM, input | Defaults to current system year-month |
| Run at Date | Row 14 | DD/MM/YYYY, input | Optional |
| Run at Time | Row 16 | HH:MM:SS, input | Optional; zero when date blank |
| Error message | Row 21 | 60 chars, read-only | ERR01-ERR09 text |
| Command line | Row 23-24 | Read-only | Cmd01 Return, Cmd02 Multi School, Cmd04 Multi Course Code, Cmd07 Accept Selections |

## 15. Reports

| Report | Printer file | Record formats | Content |
|---|---|---|---|
| Student Count By Age Group/Level/Class Type | SST762RP | HDR, HDR2, HDR3, BRK01, DET01, FOOTER | Title; "For <month name> <year>" header; one section per enrolment status (school/status/course break lines BRK01); per-course detail line DET01 with per-level counts and CT/TT/AT totals; footer "**** END OF REPORT ****". Page size *N 132 in source. |

Column-level layout of HDR/HDR2/HDR3/BRK01/DET01 detail lines: Unable to determine
from source code beyond the staged record-format names (the write subroutines for these
lines are not in the staged report program copy; see 23.4).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Purpose | Availability |
|---|---|---|
| SST761 | Panel program (validation, selection, submit) | Available (staged) |
| SST762JQ | Batch job wrapper (system YM, calls SST762) | Available (staged) |
| SST762 | Batch report program (counts and prints) | Available (staged) |
| SST632 | Multi-school selection sub-screen | Available (staged in _SUBPROGRAMS) |
| SST640 | Multi-course-code selection sub-screen | Available (staged in _SUBPROGRAMS) |
| MBRGET | Working-file member allocation | Not found |
| ADDMBR | Working-file member creation | Not found |
| ZAPMBR | Working-file member deletion | Not found |
| MENU16 | Run-queue resolution (option 8228) | Available (CTLSRC) |
| MSGJOBQ | Job queue announcement message | Available (CTLSRC) |
| SGM525 | Year-month format validator | Available (staged in _SUBPROGRAMS) |
| DAT505 | Date conversion (run-at date) | Available (staged in _SUBPROGRAMS) |
| IDATE | Date reformat / calendar check | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range date validator | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format change | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DATGET | System date retrieval | Available (CTLSRC) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT508 | Next inventory day | Available (staged in _SUBPROGRAMS) |
| DAT509 | Month-name resolution for report header | Not found |
| SGM527 | School authorisation check | Available (staged in _SUBPROGRAMS); call commented out in staged source |

### 16.2 Display Files

| Display file | Used by | Formats |
|---|---|---|
| SST761FM | SST761 | SCRN1 |
| SST632FM (external) | SST632 | Multi-school selection (outside module) |
| SST640FM (external) | SST640 | Multi-course-code selection (outside module) |

## 17. Error Handling

Error messages (exact, from the SST761.RPG error table) are shown on the screen message
line with the screen re-displayed; none of them aborts the program:

| No. | Message |
|---|---|
| 01 | School selected does not exist. |
| 02 | Course code selected does not exist. |
| 03 | Invalid Run at Date entered. |
| 04 | Run at Date cannot be before Current Date. |
| 05 | Run at Time can only be 0 if the Run at Date is blank. |
| 06 | Invalid Run at Time entered. |
| 07 | Report month must not be blank ! |
| 08 | Report month must be in YYYYMM format. |
| 09 | You are not authorised to access this school. |

ERR09 is defined in the error table, but its only trigger (the SGM527 authorisation
call) is commented out in the staged source, so the message cannot currently be raised
from the staged code (see 18). The batch chain has no user-visible error handling;
abnormal termination produces only the spool/job log.

## 18. Security

- The CL wrapper performs **no SGM580 / GETUSR call**; access control for the menu
  itself is enforced by the calling menu system and IBM i object authority.
- The panel chains MENUPRF by user id to obtain the user's menu user number, which the
  (commented-out) 24/02/2012 authorisation block would pass to the SCHUAL lookup and
  the SGM527 school-authorisation check. In the staged source that block is commented
  out while the OUTCDA gate remains active and the flag is never set; the intended rule
  -- "the user must be authorised for the schools reported" (ERR09) -- is confirmed by
  the error table and the screen description "(Blank = all authorised schools)", but the
  live enforcement point is not traceable from the staged files.
- The batch chain (SST762JQ, SST762) performs no re-check of authorisation; it reports
  exactly the schools stored on the working list.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  A[Menu system] --> B[SST761CL]
  B --> C[MBRGET / ADDMBR / ZAPMBR]
  B --> D[SST761 panel]
  D --> E[SST632 multi-school]
  D --> F[SST640 multi-course]
  D --> G[SGM525 / DAT505 / IDATE / DAT506 / DATCHG / DAT507 / DATGET / DATE10]
  D -.->|commented| H[SGM527 authorisation]
  B --> I[MENU16]
  B --> J[SBMJOB job SST762JQ]
  J --> K[MSGJOBQ]
  J --> L[SST762JQ]
  L --> M[DAT508 / DAT507]
  L --> N[SST762 report]
  N --> O[DAT509 / DATE10]
  N --> P[printer file SST762RP]
```

| Level | Program | Called by |
|---|---|---|
| 0 | SST761CL | Menu |
| 1 | SST761, MBRGET, ADDMBR, MENU16, MSGJOBQ, ZAPMBR | SST761CL |
| 1 | SST762JQ (batch job) | SBMJOB from SST761CL |
| 2 | SST632, SST640, SGM525, DAT505, IDATE, DAT506, DATCHG, DAT507, DATGET, DATE10 | SST761 |
| 2 | DAT508, DAT507, SST762, ZAPMBR | SST762JQ |
| 3 | DAT509, DATE10, SST762RP (write) | SST762 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  A[SST761CL wrapper] --> B[SST761 panel]
  A --> C[WRKDLC working school list]
  A --> D[WRKDPT working course list]
  B --> E[TBLSTR school master]
  B --> F[SGMCCTL1 course master]
  B --> C
  B --> D
  B --> G[SST632 / SST640 multi-select]
  A --> H[MENU16 + MSGJOBQ job submission]
  H --> I[SST762JQ job wrapper]
  I --> C
  I --> D
  I --> J[SST762 batch report]
  J --> E
  J --> F
  J --> K[SENENR enrolment detail]
  J --> L[TBLFLD status table]
  J --> M[SST762RP printer spool]
```

## 21. Logical Architecture

Interactive tier: CL wrapper (SST761CL) + panel (SST761) on the user workstation,
validating against the school and course masters and persisting the selection in
per-request working-file members. Batch tier: scheduled/immediate job (SST762JQ) that
re-attaches to the same members, resolves the report month, and executes the report
program (SST762), which aggregates the enrolment detail into the spooled report
(SST762RP). The separation of interactive and batch tiers happens strictly through the
working-file members; no direct data exchange between the two jobs.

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
- SST762.RPG contains 54 near-identical bucket ADD statements (3 age groups x 2 class
  types x 9-10 levels) plus 90 lines of bucket initialisation (INTDTL); a table-driven
  or data-structure approach would reduce the code by ~90%.
- The PRTDTA nested loop (school x status x course x enrolment rows) chains the course
  master against the working course list inside the loop (skip when found), which is
  O(schools x statuses x courses) chains.

### 23.2 Notable Patterns
- Per-request working-file members (MBRGET/ADDMBR/ZAPMBR) as the parameter object
  between interactive and batch jobs.
- Table-driven report shape via TBLFLD table 'SFESTS'.
- Scheduled batch submission via SCDDATE/SCDTIME with run-queue resolution from
  MENUCTL option 8228.

### 23.3 Missing Documentation
- Physical file definitions (TBLSTR, SGMCCTL1, SENENR, TBLFLD, WRKDLC, WRKDPT,
  MENUPRF, SCHUAL) are not staged; field names and key structures in this document are
  inferred from RPG usage and marked "inferred" where so.
- DAT509 (month-name resolution) is called but not staged; its exact output format is
  Unable to determine from source code.

### 23.4 Commented-out / removed code
- **SGM527/SCHUAL authorisation block (SST761.RPG, dated 240212/24022):** the file
  spec for SCHUAL (sales team/staff user access stores) is present, but the chain to
  SCHUAL and the CALL to SGM527 (which would set the OUTCDA flag) are commented out in
  both the CHKSTR subroutine and the all-schools loop, while the active OUTCDA gate and
  the ERR09 message remain. The OUTCDA flag is never set in the staged source; whether
  the all-schools loop actually writes any rows at present is Unable to determine from
  source code.
- **Out-movement status exclusion (SST762.RPG, dated 111011):** the exclusion of
  statuses ADV, CMP, GRD, TFR, TRM for out-movement rows, and a TBLF04 lookup that
  would decorate the status description, are commented out; out-movement rows are now
  counted for all statuses.
- **GOTO INTERACT (SST761CL.CLP):** a commented-out branch that would have continued
  interactively instead of submitting the batch job.
- **Staged copy gaps:** the staged copies of SST761.RPG and SST762.RPG contain no D-spec
  section (staging artifact), and SST762.RPG references the subroutines WRITEHDR,
  WRITEHDR2, WRITEHDR3, WRITEBRK01 and WRITEFOOTER whose definitions are absent from the
  staged copy; the exact layout of the header/break/footer lines is therefore Unable to
  determine from source code beyond the PRTF record formats.
- **Report month default in the panel vs the batch job:** the panel pre-fills the
  current system year-month, yet SST762JQ still defaults a blank month to the system
  year-month derived from the next inventory day (DAT508/DAT507); the two paths may
  disagree around month boundaries.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mode | Used by | Availability |
|---|---|---|---|
| SST761FM | Workstation | SST761 | Available (staged) |
| TBLSTR | Keyed read | SST761, SST762 | Available (CTLSRC) |
| SGMCCTL1 | Keyed read | SST761, SST762 | Not found (definition not staged) |
| WRKDLC | Update / read (working member) | SST761, SST762 | Not found (definition not staged) |
| WRKDPT | Update / read (working member) | SST761, SST762 | Not found (definition not staged) |
| SENENR | Keyed read | SST762 | Not found (definition not staged) |
| TBLFLD | Keyed read | SST762 | Available (CTLSRC) |
| MENUCTL | Read (chain) | SST761, SST762, SST762JQ (indirect) | Available (CTLSRC) |
| MENUPRF | Read (chain) | SST761 | Not found (definition not staged) |
| SCHUAL | (spec present, usage commented) | SST761 (commented) | Not found (definition not staged) |

### A.2 Programs

| Program | Availability |
|---|---|
| SST761 | Available (staged) |
| SST762 | Available (staged) |
| SST761CL | Available (staged) |
| SST762JQ | Available (staged) |
| SST632 | Available (staged in _SUBPROGRAMS) |
| SST640 | Available (staged in _SUBPROGRAMS) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| SGM527 | Available (staged in _SUBPROGRAMS; call commented out) |
| DAT505 | Available (staged in _SUBPROGRAMS) |
| DAT506 | Available (staged in _SUBPROGRAMS) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (staged in _SUBPROGRAMS) |
| DAT509 | Not found |
| IDATE | Available (staged in _SUBPROGRAMS) |
| DATCHG | Available (CTLSRC) |
| DATGET | Available (CTLSRC) |
| DATE10 | Available (CTLSRC) |
| MENU16 | Available (CTLSRC) |
| MSGJOBQ | Available (CTLSRC) |
| MBRGET | Not found |
| ADDMBR | Not found |
| ZAPMBR | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST761FM | Available (staged) |
| SST632FM | Available (staged in _SUBPROGRAMS, external module) |
| SST640FM | Available (staged in _SUBPROGRAMS, external module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| SST762RP | Available (staged) |

### A.5 Summary

10 database files (3 available definitions, 7 not staged), 22 programs (18 available,
4 not found: DAT509, MBRGET, ADDMBR, ZAPMBR), 3 display files, 1 printer file.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST761CL.CLP | 71 | 01_SOURCE_FILE\SST761_Student_Cnt_By_Age_Grp_Lvl_Cls\SST761CL.CLP |
| SST761.RPG | 458 | 01_SOURCE_FILE\SST761_Student_Cnt_By_Age_Grp_Lvl_Cls\SST761.RPG |
| SST761FM.DSPF | 98 | 01_SOURCE_FILE\SST761_Student_Cnt_By_Age_Grp_Lvl_Cls\SST761FM.DSPF |
| SST762JQ.CLP | 37 | 01_SOURCE_FILE\SST761_Student_Cnt_By_Age_Grp_Lvl_Cls\SST762JQ.CLP |
| SST762.RPG | 629 | 01_SOURCE_FILE\SST761_Student_Cnt_By_Age_Grp_Lvl_Cls\SST762.RPG |
| SST762RP.PRTF | 410 | 01_SOURCE_FILE\SST761_Student_Cnt_By_Age_Grp_Lvl_Cls\SST762RP.PRTF |

Full text in the staged source folder; not reproduced here.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS for SST761 (module S541) from staged source |
| 2.0 | December 2026 | Business View v2: embedded BR (sec 8), US (sec 9), full ERD (sec 9A); UPPER_SNAKE erDiagram entities; ASCII only |
| 2.1 | December 2026 | Errata: run-at date/time direction corrected (staged checks reject past dates/times, not future); staged-copy gaps noted (missing D-specs and header/footer subroutines in SST762.RPG copy) |

## Appendix D: Program Call Matrix

### SST761CL.CLP

| CALL / command | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | MBRGET | Allocate working member name | Not found |
| CALL | ADDMBR (x2) | Create members in WRKDPT, WRKDLC | Not found |
| CALL | SST761 | Run the panel | Staged (this folder) |
| CALL | MENU16 | Resolve run queue (option 8228) | CTLSRC |
| SBMJOB | SST762JQ | Submit the batch job (immediate or scheduled) | Staged (this folder) |
| CALL | MSGJOBQ | Announce job 'SST762JQ' | CTLSRC |
| CALL | ZAPMBR (x2) | Delete working members (cancel path) | Not found |

### SST761.RPG

| CALL | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | SST632 | Multi-school selection | _SUBPROGRAMS |
| CALL | SST640 | Multi-course-code selection | _SUBPROGRAMS |
| CALL | SGM525 | Year-month format check | _SUBPROGRAMS |
| CALL | DAT505 | Run-at date conversion | _SUBPROGRAMS |
| CALL | IDATE | Run-at date calendar check | _SUBPROGRAMS |
| CALL | DAT506 (x2) | Year-range check (report month, run-at date) | _SUBPROGRAMS |
| CALL | DATCHG (x2) | Date format change (SYS to YMD) | CTLSRC |
| CALL | DATGET | System date | CTLSRC |
| CALL | DATE10 | Screen date with century | CTLSRC |
| CALL | DAT507 | DMY to YMD for default report month | CTLSRC |
| CALL (commented) | SGM527 | School authorisation check | _SUBPROGRAMS (call commented out) |

### SST762JQ.CLP

| CALL | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | DAT508 | Next inventory day | _SUBPROGRAMS |
| CALL | DAT507 | DMY to YMD reformat | CTLSRC |
| CALL | SST762 | Run the report | Staged (this folder) |
| CALL | ZAPMBR (x2) | Release working members | Not found |

### SST762.RPG

| CALL | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | DAT509 | Month name for report header | Not found |
| CALL | DATE10 | Screen date with century | CTLSRC |
| CALL (commented) | TBLF04 | Status description decoration | CTLSRC (call commented out) |

---

*End of SST761 Complete Functional Specification -- Business View v2.0, module S541.*

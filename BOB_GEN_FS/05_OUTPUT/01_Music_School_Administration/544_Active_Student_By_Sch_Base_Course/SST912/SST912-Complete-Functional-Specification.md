# SST912 -- Active Student By Sch/Base/Course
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

The Active Student By Sch/Base/Course module (S544, primary program SST912)
produces a single spooled report of active student counts for a chosen
Year/Month, organised by school, base and course. The panel (SST912) collects
the report Year/Month (defaults to the current system year-month; must be a
valid YYYYMM and must not be later than the current system year-month) and an
optional run-at date/time. On Accept, the CL wrapper (SST912CL) submits one
batch job (SST913JQ) -- immediately or scheduled. The job builds a query view
of the enrolment inventory file (SENENR) restricted to the requested month
(active status, blank age/agency code, non-negative counts) sorted by base,
course, level, type and school, allocates a working school-list member and
populates it via SST914 (not staged), overrides the two printer files to wide
format, and runs the report program (SST913). SST913 processes the view once
per school (only schools on the working list, and only the bases the user is
authorised for when their subscription is not full), accumulates the per-record
count measure per course, and prints course detail rows with one count column
per school, base breaks with base descriptions, base subtotals and a grand
total. When more than 16 schools are involved, a second set of columns
(17-32) is printed from a second printer file (added 16/10/2020). Note: the
staged SST913.RPG copy is truncated before its O-spec, so the exact line
layout of the detail/subtotal/total records is only partially verifiable (the
two printer file definitions are staged).

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST912CL.CLP | 64 | CL entry wrapper: runs the panel, submits the batch job |
| SST912.RPG | 266 | Panel program: validation of Year/Month and run-at date/time |
| SST912FM.DSPF | 64 | Selection screen (record format SCRN1) |
| SST913.RPG | 778 (staged copy truncated) | Report program: accumulation, totals, printing |
| SST913JQ.CLP | 75 | Batch job wrapper: query view, working member, printer overrides, dispatch |
| SST913RP.PRTF | staged | Printer file: main columns 1-16 |
| SST913R2.PRTF | staged | Printer file: extended columns 17-32 |

### 1.2 Scope

In scope: the interactive-to-batch chain (SST912CL, SST912, SST913JQ, SST913)
including the staged printer definitions. Out of scope: SST914 (school-list
population; not staged) and the missing O-spec record formats of SST913.

## 2. Program Overview

### 2.1 SST912CL.CLP (entry wrapper)

Calls the panel SST912 with a command-key, the Year/Month and the run-at
date/time. If the key is KA (Return) the wrapper ends without submitting.
Otherwise it resolves the batch run queue (MENU16, option value 8228),
converts the Year/Month to character, and submits job SST913JQ with the
year-month (SCDDATE/SCDTIME when both run-at date and time are non-zero,
immediately otherwise), announcing the job with MSGJOBQ 'SST913JQ'. The
wrapper performs no authorization call and allocates no working-file members.

### 2.2 SST912.RPG (panel program)

Chains MENUCTL (chain key 1) for the centre text. Initialisation retrieves the
system date (DATGET + DATCHG), the screen date with century (DATE10), converts
it (DAT507) and defaults the Year/Month field to the current system
year-month. The screen loop: Cmd01 returns (key KA). On any other path the
validations run: the Year/Month must be non-zero (ERR01), a valid year-month
(SGM525 format -> ERR06; DAT506 year range -> its own text), and not greater
than the current system year-month (ERR07). The run-at date/time pair is
validated (both zero = skip; otherwise ERR02-ERR05 per the standard pattern).
Cmd07 sets the key KG and returns. No authorisation file is chained in this
program. Subroutines: none (single-routine with tags START/SKIP/END).

### 2.3 SST912FM.DSPF (screen)

24x80 screen. Record format SCRN1 carries: centre text, title "Active Student
Count By Sch/Base/Course", Date/Time, "To Print Report For: Year / Month"
(YYYYMM, editable, defaults to the current system year-month), Run at Date
(DD/MM/YYYY) and Run at Time (HH:MM:SS) (both editable, default zero), an
error message line (row 20), the command line (Cmd01 Return, Cmd07 Accept
Print) and the screen system date (with century).

### 2.4 SST913JQ.CLP (batch job wrapper)

Receives the year-month (character). Calls DAT508 for the inventory date and
DAT507 to convert it; if the received year-month is blank it substitutes the
current system year-month. Converts the year-month to numeric. Overrides
SENENR (SHARE *YES). Allocates one working member (MBRGET), adds it to the
working school list (ADDMBR) and overrides WRKDLC to the member. Builds the
selection string (enrolment YM = requested YM, status = ACT, age/agency code
= blank, both count fields >= 0) and opens SENENR as a query view sorted by
base, course, level, type, school (OPNID SENENR1). Calls SST914 (populates
the working school list; not staged) and closes the view. Re-opens the same
view (OPNID SENENR2), overrides both printer files (PAGESIZE *N 240, CPI 15 --
03/02/2012 change), and calls the report program SST913 with the numeric
year-month. Closes the view, removes the override and deletes the member.

### 2.5 SST913.RPG (report program)

Receives the numeric year-month. Computes the previous month (unused in the
visible flow) and builds the period display (month name via DAT509 + year).
INIT chains MENUCTL, retrieves the screen date with century (DATE10), chains
MENUPRF for the menu user number, chains SCHUCT: for users not on the list
with subscription level other than A an internal restriction (indicator 61)
is set; zeroes the per-school counters (16 named + 16 extended, 32 total).
Main: reads the working school list into a school array (up to 32). PRTDTA
then reads the (SENENR2) view: a record is kept only if its school is on the
working list (chain WRKDLC) and, for restricted users, only if a base access
record (SCHCPD) exists for the user and the record's base. On base change the
open course is closed (course total row) and a base break plus base subtotal
is printed (base description from SGMBSE); on course change the course name is
fetched (SGMCCTL1). For the record's school, the count measure (SFESCN) is
added to that school's column for the current course. WRCTOT prints the course
detail row (per-school columns and row total); WRBTOT prints the base
subtotal; WRGTOT prints the grand total. When the school count exceeds 16,
matching _2x records are printed on the second printer file. OVRFLW/OVRFL2
handle page overflow (headers on both files). The staged copy ends at the
O-spec header; the output record operations are not in the staged file.

### 2.6 SST914 (school-list population, not staged)

Called by the job wrapper with no parameters after the query view is opened;
it populates the working school list member. Its logic (all schools present in
the selection, or an authorisation-filtered subset) is Unable to determine
from source code.

### 2.7 SST913RP.PRTF / SST913R2.PRTF (printer files)

SST913RP (revised 03/02/2012): record formats HDR (centre text, user id,
system date, title "Active Student By School/Base/Course", "For The Period" +
period, time, page), HDR2 (course header with school columns 1-16), BRK01
(BASE: number and description); DET01/SUM01/SUM02 are referenced from the
program's (missing) O-spec. SST913R2 (revised 16/10/2020): HDR21/HDR22 (same
headers, school columns 17-32), BRK21; DET21/SUM21/SUM22 referenced from the
missing O-spec.

## 3. Functional Specification

### 3.1 Selection screen

The screen shows "To Print Report For: Year / Month" (defaults to the current
system year-month), Run at Date and Run at Time (both optional, default
blank/zero). Error messages appear on the message line (row 20) with the
screen re-displayed.

### 3.2 Validation

On any command other than Return, in order: the Year/Month must be non-zero
(ERR01), a valid YYYYMM (ERR06 / DAT506 text) and not greater than the current
system year-month (ERR07); the run-at date/time pair is validated (both zero =
skip; otherwise ERR02-ERR05). On success the panel returns the KG key with
the entered values.

### 3.3 Batch job and report

The job builds the SENENR query view (month, active status, blank age/agency
code, non-negative counts; sorted by base, course, level, type, school),
populates the working school list (SST914), overrides the printers, and runs
the report. The report header carries the centre text, user id, system date,
title, period (month name + year), time and page number. The report body is
processed per school pass: course detail rows (course code, description, one
count column per school, row total), base breaks (BASE: number, description),
base subtotals and a grand total. Schools 17-32 (when more than 16 schools
apply) print from the extended printer file. There is no on-screen completion
confirmation.

## 4. Logical Application Structure

| Component | Type | Responsibility |
|---|---|---|
| SST912CL | CL program | Entry point; job submission |
| SST912 | RPG panel | Year/Month and run-at validation |
| SST913JQ | CL job wrapper | Query view, working member, printer overrides, dispatch |
| SST914 | RPG (Not found) | Working school list population |
| SST913 | RPG report program | Accumulation, base/course grouping, totals, printing |
| WRKDLC | Working file | Per-request school list |
| SST913RP / SST913R2 | Printer files | Main (1-16) / extended (17-32) columns |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user selects the menu. The CL wrapper opens the panel with the Year/Month
defaulted to the current system year-month. The user may adjust the month and
enter a run-at date/time, then Accept (Cmd07). The panel validates the inputs;
on any failure the error is shown and the screen re-displays. On success the
panel returns and the wrapper resolves the run queue and submits SST913JQ
(immediate or scheduled), announcing it. The job opens the SENENR query view
for the month, allocates and populates the working school list, overrides the
printers, and runs the report. The report iterates the schools on the working
list, accumulating the counts per course and printing detail rows, base
breaks, subtotals and the grand total (plus the extended columns when more
than 16 schools). The job then releases the working member. If the user
pressed Return, nothing is submitted.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[User selects menu Active Student By Sch/Base/Course] --> B[CL wrapper calls panel SST912]
  B --> C[Panel shows Year/Month defaulting to current, run at date/time]
  C --> D{User accepts Cmd07}
  D -->|Cmd01 Return| E[Panel returns, no job]
  D -->|No| C
  D -->|Yes| F[Validate Year/Month ERR01/ERR06/ERR07 and run at date/time ERR02 to ERR05]
  F -->|invalid| G[Show error, re-display]
  G --> C
  F -->|valid| H[Submit batch job SST913JQ immediate or scheduled]
  H --> I[Job builds active enrolment query view for the month, sorted by base/course/level/type/school]
  I --> J[Job allocates working school list, SST914 populates it]
  J --> K[Report program opens view, header written]
  K --> L[For each school on the list, read view, keep authorised records, accumulate course counts]
  L --> M[Print course detail rows with per-school columns]
  M --> N[Print base breaks, base subtotals, grand total; second column set when more than 16 schools]
  N --> O[Release working member, spool report]
```

## 6. Decision Logic

| ID | Decision | Outcomes |
|---|---|---|
| D-01 | Panel command key | Return = no job; any other key = validate, then submit on success |
| D-02 | Year/Month zero | ERR01 |
| D-03 | Year/Month invalid format / year range | ERR06 (or DAT506 text) |
| D-04 | Year/Month greater than system YM | ERR07 |
| D-05 | Run-at date/time validation | Both zero = skip; otherwise ERR02-ERR05 |
| D-06 | CL wrapper: run-at date and time both non-zero | Yes = scheduled submission; No = immediate |
| D-07 | Job: received year-month blank | Substitute current system year-month |
| D-08 | Record school on the working school list | Yes = continue; No = skip record |
| D-09 | User restricted (not on SCHUCT, subscription not A) and base access record missing | Skip record |
| D-10 | Base changed (within school pass) | Close open course; print base break + base subtotal |
| D-11 | Course changed (within school pass) | Print course detail row for the previous course |
| D-12 | School count greater than 16 | Also print the _2x records on the extended printer file |
| D-13 | Page overflow indicator set | Print headers on the affected printer file(s) |

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| Panel open | Cmd01 | Panel returns (KA); no job |
| Panel open, valid input | Cmd07 | Panel returns (KG); job submitted |
| Panel open, invalid input | Any command | Error shown; panel re-displays |
| Job in queue | Job runs | View + report; member deleted |
| Report: course open | Next record of a different course | Course detail row printed; new course opened |
| Report: base open | Next record of a different base | Course closed; base subtotal + break printed |
| Report: last record | End of view | Grand total printed; job ends |

## 8. Business Rules

### BR-001: Report Year/Month is mandatory and must be a valid year-month
The field is pre-filled with the current system year-month. A zero/blank value
stops processing with "Printing Year / Month must not be blank !" (ERR01). A
value that is not a valid year-month is rejected with "Report Year/Month must
be in YYYYMM format." (ERR06); the shared year-range validator (DAT506) can
reject it with its own text.
Source: SST912.RPG (YYMM validation, ERR,1/ERR,6 moves, CALL SGM525/DAT506);
error table lines 259-264.

### BR-002: Report Year/Month must not be later than the current system year-month
A Year/Month greater than the current system year-month is rejected with
"Report Year/Month must not greater than system YM." (ERR07). Historical
periods are allowed.
Source: SST912.RPG (YYMM IFGT SYSYM check); error table line 265.

### BR-003: Blank Year/Month at the batch stage falls back to the current system year-month
If the batch job receives a blank year-month character value, it substitutes
the current system year-month derived from the inventory date utility (DAT508
converted via DAT507).
Source: SST913JQ.CLP (DAT508/DAT507, &YYMMC blank check).

### BR-004: Run at Date must be valid and not in the past
A run-at date is optional. When entered, it is validated as a calendar date
(DAT505 + IDATE; failure gives "Invalid Run at Date entered." ERR02), checked
by the year-range validator (DAT506), converted (DATCHG) and compared with the
current date -- a run-at date earlier than the current date is rejected with
"Run at Date cannot be before Current Date." (ERR03). A blank run-at date with
a non-zero run-at time also fails with ERR02. Scheduling a later (future) date
is allowed.
Source: SST912.RPG (run-at date validation, ERR,2/ERR,3); error table lines
260-261.

### BR-005: Run at Time rules
When a run-at date is entered, the time must be non-zero (zero time gives
"Run at Time can only be 0 if the Run at Date is blank." ERR04); the time is
range-checked as HHMMSS (ERR05 "Invalid Run at Time entered.", including
minutes/seconds above 59) and a time earlier than the current time on the same
day is rejected with ERR05. When the run-at date is blank, the time must be
zero (a non-zero time fails with ERR02).
Source: SST912.RPG (run-at time validation, ERR,4/ERR,5); error table lines
262-263.

### BR-006: One batch job per accepted request
On Accept the CL wrapper submits a single job named SST913JQ carrying the
year-month; if both a run-at date and time are non-zero the job is scheduled
with SCDDATE/SCDTIME, otherwise it runs immediately. The run queue comes from
the menu control utility (MENU16, option value 8228) and the submission is
announced with a job queue message (MSGJOBQ, job 'SST913JQ').
Source: SST912CL.CLP (MENU16 8228, SBMJOB SST913JQ, SCDDATE/SCDTIME, MSGJOBQ).

### BR-007: The report population is the active enrolment inventory for the requested month
The batch job opens the enrolment inventory file (SENENR) through a query view
that keeps only records where: the enrolment year-month equals the requested
year-month, the enrolment status is ACT (active), the age/agency code field is
blank, and both count fields (class count and course count, inferred) are
greater than or equal to zero. The view is sorted by base, course, level, type
and school.
Source: SST913JQ.CLP (OPNQRYF QRYSLT on SENENR, SFEYMN/SFESTS/SFEAGC/SFESCN/
SFECCN; KEYFLD list).

### BR-008: Only schools on the working school list appear in the report
The report program processes each record only if the record's school is found
on the working school list (WRKDLC). The working list member is allocated by
the batch job and populated by the school-list program SST914, which is not
staged; the exact population logic (all schools in the selection, or an
authorisation-filtered subset) is Unable to determine from source code.
Source: SST913JQ.CLP (MBRGET/ADDMBR/OVRDBF WRKDLC, CALL SST914); SST913.RPG
(PRTDTA: SFELID CHAINWRKDLC, skip when absent).

### BR-009: Base access restriction for users without full subscription
At report initialisation the user's menu user number is looked up in the
school user control file (SCHUCT). For users NOT on the list, if the
subscription level is not A an internal restriction is set: each record must
then also have a base access record (SCHCPD) for the user and the record's
base, otherwise the record is excluded from the counts. Users on the list (or
with subscription level A) are not base-restricted by this check.
Source: SST913.RPG (INIT: CHAINMENUPRF, CHAINSCHUCT, indicator 61 from SUSBSL;
PRTDTA: KEYS2 CHAINSCHCPD skip).

### BR-010: Counts are accumulated per course and printed as per-school columns
For each school (outer pass over the working list), the report program reads
the entire (sorted) view and, for records of that school only, adds the
per-record count measure (SFESCN; inferred to be the active student count of
the enrolment) to that school's column for the current course. When the course
changes, the accumulated course total row is printed (course code, description
from the course master SGMCCTL1, one count column per school, row total). The
count measure's precise business meaning rests on the SFESCN field name and
usage; the file definition is not staged.
Source: SST913.RPG (PRTDTA school loop ADD SFESCN CNT,Z; GETCSE; WRCTOT).

### BR-011: Base breaks, base subtotals and grand total
When the base changes (within a school pass), the open course is closed first,
then a base break is printed with the base number and base description from
the base master (SGMBSE), and a base subtotal row is printed (per-school base
counts and running totals per school). After all schools are processed, a
grand total row is printed. When more than 16 schools are involved, the
17th-32nd columns are printed on a second printer file (SST913R2) with
matching detail, subtotal and total rows.
Source: SST913.RPG (GETBSE, WRBTOT, WRGTOT, Y IFGT 16 branches, WRITEBRK01/
WRITESUM01/WRITESUM02 and the _2x variants).

### BR-012: Report header carries the period and page information
The printer headers carry the system control centre text, the user id, the
screen system date (with century), the time, the title "Active Student By
School/Base/Course", the period (month name and year, built from the month-name
utility DAT509 plus the year), and the page number. The month name utility
(DAT509) is not staged.
Source: SST913.RPG (INIT DATE10; WDATED build with CALL DAT509); SST913RP.PRTF
(HDR/HDR2 formats).

### BR-013: Printer format overrides for wide pages
Before printing, the batch job overrides both printer files to 240 lines with
a CPI of 15 (changed 03/02/2012 from 210 lines / CPI 13.3).
Source: SST913JQ.CLP (OVRPRTF FILE(SST913RP/SST913R2) PAGESIZE(*N 240) CPI(15)).

### BR-014: Working members are created and released by the batch job only
The batch job allocates one working member (MBRGET) and adds it to the working
school list (ADDMBR), overrides the file to the member, and on completion
removes the override and deletes the member (ZAPMBR). The CL wrapper performs
no member allocation.
Source: SST913JQ.CLP (MBRGET/ADDMBR/OVRDBF/DLTOVR/ZAPMBR).

## 9. User Stories

### Epic 1: Request the report

#### US-001 | Request the active student count report for a year-month

As a school administration user,
I want to choose a Year/Month (or accept the current one) and print,
So that I get the active student counts for that month organised by school,
base and course.

Acceptance Criteria:
- The Year/Month field defaults to the current system year-month.
- A blank Year/Month is rejected with "Printing Year / Month must not be
  blank !" (ERR01); an invalid format with "Report Year/Month must be in
  YYYYMM format." (ERR06).
- A Year/Month later than the current system year-month is rejected with
  "Report Year/Month must not greater than system YM." (ERR07).
- The report covers the enrolment inventory records for that month with
  active status (BR-007).
- Only schools on the working school list appear in the report (BR-008); for
  users without full subscription, only their authorised bases are counted
  (BR-009).
- The report shows, per school, per base and per course, the counts with base
  subtotals and a grand total (BR-010, BR-011).

#### US-002 | Schedule the report for a later run date and time

As a school administration user,
I want to enter a run-at date and time,
So that the report job runs when I schedule it rather than immediately.

Acceptance Criteria:
- Run at Date and Run at Time are both optional. When a date is entered it
  must be a valid calendar date and not earlier than the current date (ERR02,
  ERR03) and the time must be a valid HH:MM:SS, non-zero, and not earlier than
  the current time on the same day (ERR04, ERR05).
- When a valid run-at date/time pair is present the CL wrapper schedules the
  job with SCDDATE/SCDTIME; otherwise the job runs immediately (BR-006).

### Epic 2: Batch submission and output

#### US-003 | Receive the report as a batch spool without tying up the workstation

As a school administration user,
I want the report computed and printed in the background,
So that my workstation is released as soon as I accept.

Acceptance Criteria:
- The CL wrapper submits a single job (SST913JQ) to the run queue resolved
  from the menu control utility (queue reference 8228) and announces it with
  a job-queue message (BR-006).
- The report header carries the period (month name and year), the user id,
  the system date and the page number (BR-012).
- When more than 16 schools are involved the report continues with a second
  set of school columns (17-32) on the extended printer file (BR-011, BR-013).
- The panel returns to the menu immediately after submission; no on-screen
  completion confirmation exists (Known Gaps).
- The working-file member is released by the batch job on completion (BR-014).

## 9A. Embedded ERD (Business View)

> **Note:** The Mermaid source below uses business-friendly entity names in
> UPPER_SNAKE (never the physical file names). Physical file names appear only
> in the metadata block, the Entity Overview table, and the Entity Definitions
> headings.

### 9A.0 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Enrolment Inventory | SENENR | SCSRC | (query-view selection on enrolment year-month) | Source records: month, status, base, course, level, type, school, counts |
| School Master | TBLSTR | SCSRC | School number (inferred) | School short name (header builder, currently not called) |
| Base Master | SGMBSE | SCSRC | Base number (inferred) | Base description on base breaks |
| Course Master | SGMCCTL1 | SCSRC | Course number (inferred) | Course description on detail rows |
| School User Control | SCHUCT | SCSRC | User number (inferred) | Base-restriction gate (subscription level A/S) |
| Base Access | SCHCPD | SCSRC | User number + base number (inferred) | Per-base record filter for restricted users |
| Working School List | WRKDLC | SCSRC (working) | School number | Per-request list of schools in the report (populated by SST914) |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Centre text; run-queue resolution (queue ref 8228) |
| Menu Preference | MENUPRF | SCSRC | User id (inferred) | User's menu user number |
| Report Output (main) | SST913RP | SCSRC (printer) | -- | Printer file, columns 1-16 |
| Report Output (extended) | SST913R2 | SCSRC (printer) | -- | Printer file, columns 17-32 |

### Figure 4 -- Core Structure: Enrolment Inventory, Masters, Authorisation, and Working Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ENROLMENT_INVENTORY {
        numeric EnrolmentYearMonth
        string Status
        string AgeAgencyCode
        numeric BaseNumber
        string CourseNumber
        numeric Level
        numeric Type
        numeric SchoolNumber
        numeric ClassCount
        numeric CourseCount
    }
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolShortName
    }
    BASE_MASTER {
        numeric BaseNumber PK
        string BaseDescription
    }
    COURSE_MASTER {
        string CourseNumber PK
        string CourseDescription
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
    REPORT_OUTPUT_MAIN {
        string CourseCode
        string CourseDescription
        string SchoolColumns
        numeric RowTotal
    }
    ENROLMENT_INVENTORY }o--|| SCHOOL_MASTER : "record school"
    ENROLMENT_INVENTORY }o--|| BASE_MASTER : "record base"
    ENROLMENT_INVENTORY }o--|| COURSE_MASTER : "record course"
    BASE_ACCESS }o--|| BASE_MASTER : "user base access"
    SCHOOL_USER_CONTROL ||--o{ BASE_ACCESS : "user holds base access"
    WORKING_SCHOOL_LIST }o--|| SCHOOL_MASTER : "selected school"
    WORKING_SCHOOL_LIST }o--|| ENROLMENT_INVENTORY : "filters records"
    ENROLMENT_INVENTORY ||--o{ REPORT_OUTPUT_MAIN : "accumulated into"
```

> **Rendering note:** relationships are application-level reads inside SST913
> (report program); join keys are inferred from RPG chain/read usage because
> the file definitions are not staged.

### 9A.1 Enrolment Inventory (SENENR)

**Purpose:** The enrolment inventory records; the report source. Opened by the
batch job through a query view that keeps only records for the requested
year-month with active status, a blank age/agency code and non-negative class
and course counts, sorted by base, course, level, type and school.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Enrolment Year/Month | SFEYMN (inferred) | Numeric 6 (inferred) | Query filter | *EQ the requested YYYYMM |
| Enrolment Status | SFESTS (inferred) | Character (inferred) | Query filter | *EQ ACT (active) |
| Age/Agency Code | SFEAGC (inferred) | Character (inferred) | Query filter | *EQ blank |
| Class Count | SFESCN (inferred) | Numeric (inferred) | Query filter + measure | *GE 0; the count summed into the report columns |
| Course Count | SFECCN (inferred) | Numeric (inferred) | Query filter | *GE 0 |
| Base Number | SFEBSE (inferred) | Numeric (inferred) | Sort key 1 | Grouped into base breaks |
| Course Number | SFECSN (inferred) | Character (inferred) | Sort key 2 | Grouped into course detail rows |
| Level / Type | SFELVL / SFETYP (inferred) | Numeric (inferred) | Sort keys 3-4 | Sorting only |
| School Number | SFELID (inferred) | Numeric (inferred) | Sort key 5 | Filtered against the working school list |

### 9A.2 School Master (TBLSTR)

**Purpose:** Register of schools. The (currently not called) header builder
chains it for the school short names of the report header.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field, inferred) | Numeric (inferred) | PK (inferred) | Chained from the working school list (PRTSCH) |
| School Short Name | STSHRT (inferred) | Character 8 (inferred) | -- | Printed in the header column titles |

### 9A.3 Base Master (SGMBSE)

**Purpose:** Register of bases; the report chains it on base change to print
the base description on the base break.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Base Number | (inferred) | Numeric 3 (inferred) | PK (inferred) | Chain key from the record's base |
| Base Description | SGBBSD (inferred) | Character 40 (inferred) | -- | Printed on the base break line |

### 9A.4 Course Master (SGMCCTL1)

**Purpose:** Courses addressed by course number; the report chains it on
course change to print the course description on the detail row.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Number | (inferred) | Character (inferred) | PK (inferred) | Chain key from the record's course |
| Course Description | SGCDSC (inferred) | Character (inferred) | -- | Printed on the course detail row |

### 9A.5 School User Control (SCHUCT) and Base Access (SCHCPD)

**Purpose:** SCHUCT lists users subject to the base-restriction gate and
carries the subscription level (A or S). SCHCPD holds per-user base access;
for restricted users (not on SCHUCT, subscription level other than A) a record
is counted only when a base access record exists for the user and the
record's base.

> **Gap:** file sources not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | (inferred) | Numeric 5 (inferred) | PK (inferred) | Menu user number (MENUPRF) |
| Subscription Level | (inferred, SUSBSL) | Character 1 (inferred) | -- | A = no restriction; otherwise restricted |
| Base Number | (inferred) | Numeric (inferred) | Key part 2 (SCHCPD) | The record's base |

### 9A.6 Working School List (WRKDLC)

**Purpose:** Per-request working-file member carrying the list of schools
included in the report. Allocated by the batch job (MBRGET/ADDMBR/OVRDBF) and
populated by SST914 (not staged); the report program chains each record's
school against it and counts only matching schools.

> **Gap:** file source not staged; population logic not staged (SST914).

### 9A.7 System Control (MENUCTL) and Menu Preference (MENUPRF)

**Purpose:** MENUCTL provides the centre text and the run-queue reference
(8228). MENUPRF maps the user id to the menu user number used by the
authorisation checks in the report program.

> **Gap:** MENUPRF source not staged.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Centre Text | CTLCTR (inferred) | Character 40 | Report header line 1 |
| Run Queue Reference | (queue reference 8228) | -- | Batch job run queue resolved via MENU16 |
| Menu User Number | (inferred, MENUSR) | Numeric/char 50 (inferred) | Authorisation key (SCHUCT/SCHCPD) |

### 9A.8 Report Output (SST913RP and SST913R2)

**Purpose:** The two printer files of the report. SST913RP carries the main
layout (header, course header with school columns 1-16, base break, detail,
base subtotal, grand total). SST913R2 (added 16/10/2020) carries the extended
school columns 17-32 with matching header/break/detail/subtotal/total
formats, printed when more than 16 schools are involved.

Staged formats (from the printer file sources): HDR (title, user, date, time,
period, page), HDR2 (course columns 1-16 header), BRK01 (BASE: number and
description); HDR21/HDR22/BRK21 on SST913R2. The remaining record formats
(DET01, SUM01, SUM02 and the _2x variants) are defined in the program's
O-spec, which is missing from the staged copy.

### 9A.9 Relationship Descriptions

All relationships are application-enforced only (no database referential
integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Enrolment Inventory | School Master | SENENR -> TBLSTR | Many-to-one, read-only | Confirmed | Records carry the school; used for the working-list filter and (currently not called) the header short names. |
| R-002 | Enrolment Inventory | Base Master | SENENR -> SGMBSE | Many-to-one, read-only | Confirmed | Base change triggers a break with the base description. |
| R-003 | Enrolment Inventory | Course Master | SENENR -> SGMCCTL1 | Many-to-one, read-only | Confirmed | Course change triggers the detail row with the course description. |
| R-004 | Base Access | Base Master | SCHCPD -> SGMBSE | Many-to-one, read-only | Confirmed | Restricts counted records for users without full subscription. |
| R-005 | School User Control | Base Access | SCHUCT -> SCHCPD | One-to-many, read-only | Confirmed | The user's subscription level decides whether the base filter applies. |
| R-006 | Working School List | School Master | WRKDLC -> TBLSTR | Many-to-one, control flow | Confirmed | Populated by SST914 (not staged); iterated as the report's school passes. |
| R-007 | Working School List | Enrolment Inventory | WRKDLC -> SENENR | Control flow (filter) | Confirmed | Records whose school is not on the list are excluded. |
| R-008 | Enrolment Inventory | Report Output | SENENR -> SST913RP/R2 | Aggregation | Confirmed | Per-record counts accumulate into course detail rows, base subtotals and the grand total. |

### 9A.10 Key Design Notes

| Note | Detail |
|---|---|
| Single report, no selection options | The only parameter is the report Year/Month (plus run-at date/time); schools are determined by the batch stage, not the user. |
| Query view as the selection mechanism | The month/status/count filter is enforced with OPNQRYF on SENENR; the same view is re-opened twice (before and after the school-list population). |
| Selection via working member | The working school list is a per-request member allocated by the batch job itself. |
| Two-pass per-school accumulation | The view is re-read once per school; each pass adds only that school's records to its column. |
| Fixed 32-school layout | Up to 16 school columns per page on the main printer file; schools 17-32 on the extended printer file (added 16/10/2020). |
| Printer override | Both printer files are overridden to 240 lines / CPI 15 before printing (03/02/2012 change). |

## 10. Validation Rules

| ID | Rule | On Failure |
|---|---|---|
| V-01 | Report Year/Month must not be blank/zero | ERR01, screen re-displayed |
| V-02 | Report Year/Month must be a valid YYYYMM year-month (format and year range) | ERR06 (or DAT506 text), screen re-displayed |
| V-03 | Report Year/Month must not be greater than the current system year-month | ERR07, screen re-displayed |
| V-04 | Run at Date, when entered, must be a valid calendar date (blank date with non-zero time also fails here) | ERR02, screen re-displayed |
| V-05 | Run at Date must not be earlier than the current date | ERR03, screen re-displayed |
| V-06 | Run at Time must be non-zero when a Run at Date is entered (and zero when the date is blank) | ERR04, screen re-displayed |
| V-07 | Run at Time must be a valid HH:MM:SS value and not earlier than the current time on the same day | ERR05, screen re-displayed |
| V-08 | Record's school must be on the working school list (batch stage) | Record excluded from the report (silent) |
| V-09 | For restricted users, record's base must have a base access record (batch stage) | Record excluded from the report (silent) |

## 11. Business Objects

| Business object | Carried by | Life cycle |
|---|---|---|
| Report request (year-month, run-at date/time) | Panel screen fields + CLP parameters | Created on screen entry; consumed on Accept |
| Working school list | WRKDLC member | Allocated/populated by the batch job; read by the report; deleted by the job |
| Enrolment query view | SENENR1/SENENR2 (query files) | Opened and closed by the batch job |
| Report output | SST913RP / SST913R2 spools | Created by the report program |

## 12. Database Analysis

### 12.1 SST912FM (display file)
Workstation file for the panel; record format SCRN1.

### 12.2 SENENR (enrolment inventory)
Read through the OPNQRYF query views (SENENR1 before, SENENR2 after the
school-list population); the same selection, sorted by base, course, level,
type, school. File definition not staged.

### 12.3 TBLSTR (school master)
Keyed read by the report's (currently not called) header builder PRTSCH for
school short names. File definition not staged.

### 12.4 SGMBSE (base master)
Keyed read by the report on base change (base description). File definition
not staged.

### 12.5 SGMCCTL1 (course master by course number)
Keyed read by the report on course change (course description). File
definition not staged.

### 12.6 SCHUCT (school user control)
Keyed read by the report (restriction gate, subscription level). File
definition not staged.

### 12.7 SCHCPD (base access)
Keyed read by the report (record base filter for restricted users). File
definition not staged.

### 12.8 WRKDLC (working school list)
Read by the report; per-request member allocated and populated by the batch
job. File definition not staged.

### 12.9 MENUCTL (system control) / MENUPRF (menu preference)
Chained at panel and report startup (centre text, run-queue reference 8228,
menu user number). MENUCTL Available (CTLSRC); MENUPRF definition not staged.

### 12.10 SST913RP / 12.11 SST913R2 (printer files)
Printer files for the main (columns 1-16) and extended (columns 17-32) report
layouts; both staged. Overridden to 240 lines / CPI 15 by the batch job.

### 12.12 ERD Diagram

See the Figure 4 mermaid block in Section 9A (rendered image
`diagrams/fig4_erd.jpg`, to be rendered separately).

## 13. Data Flow

```mermaid
flowchart TD
  A[Panel input: Year/Month, run at date/time] --> B[Validation ERR01 to ERR07]
  B -->|valid| C[CL wrapper submits SST913JQ]
  C --> D[Query view on ENROLMENT INVENTORY: month, active, non-negative counts]
  D --> E[Working school list WRKDLC populated by SST914 - not staged]
  E --> F[Report program SST913]
  D --> F
  F -->|school filter| E
  F -->|base filter for restricted users| G[SCHUCT / SCHCPD]
  F -->|base descriptions| H[BASE MASTER]
  F -->|course descriptions| I[COURSE MASTER]
  F --> J[Spoold report: detail rows, base subtotals, grand total]
```

## 14. User Interface Analysis

### Screen: Selection (record format SCRN1)

| Field (business) | Position | Attributes | Notes |
|---|---|---|---|
| System centre text | Row 1 | 40 chars, read-only | From system control |
| Date / Time | Rows 1-2, right | Read-only | System date (with century) and time |
| Title | Row 2 | Read-only | "Active Student Count By Sch/Base/Course" |
| To Print Report For | Row 5 | Label | -- |
| Year / Month | Row 7 | 6 digits YYYYMM, input | Defaults to current system year-month; not later than current |
| Run at Date | Row 11 | DD/MM/YYYY, input | Optional; default zero |
| Run at Time | Row 12 | HH:MM:SS, input | Optional; zero when date blank |
| Error message | Row 20 | 60 chars, read-only | ERR01-ERR07 text |
| Command line | Row 22 | Read-only | Cmd01 Return, Cmd07 Accept Print |

## 15. Reports

| Report | Producer | Printer files | Content |
|---|---|---|---|
| Active Student By School/Base/Course | SST913 | SST913RP (columns 1-16), SST913R2 (columns 17-32, when more than 16 schools) | Header (centre text, user, date/time, title, period, page); course header; base breaks (BASE: number, description); course detail rows (course code, description, one count column per school, row total); base subtotals; grand total. Detail/subtotal record layouts: defined in the program O-spec, which is missing from the staged copy -- Unable to determine from source code beyond the staged printer formats. |

Printer page setup: 240 lines, CPI 15 (OVRPRTF in the batch job).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Purpose | Availability |
|---|---|---|
| SST912 | Panel program (validation) | Available (staged) |
| SST912CL | CL entry wrapper | Available (staged) |
| SST913 | Report program | Available (staged; O-spec missing from staged copy) |
| SST913JQ | Batch job wrapper | Available (staged) |
| SST914 | School-list population | Not found |
| DAT508 | Inventory date retrieval | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| DAT509 | Month name retrieval | Not found |
| SGM525 | Date format validator | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range date validator | Available (staged in _SUBPROGRAMS) |
| DAT505 | Date conversion (run-at date) | Available (staged in _SUBPROGRAMS) |
| IDATE | Date reformat / calendar check | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format change | Available (CTLSRC) |
| DATGET | System date retrieval | Available (CTLSRC) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| MBRGET | Working-file member allocation | Not found |
| ADDMBR | Working-file member creation | Not found |
| ZAPMBR | Working-file member deletion | Not found |
| MENU16 | Run-queue resolution (option 8228) | Available (CTLSRC) |
| MSGJOBQ | Job queue announcement message | Available (CTLSRC) |

### 16.2 Display Files

| Display file | Used by | Formats |
|---|---|---|
| SST912FM | SST912 | SCRN1 |

### 16.3 Printer Files

| Printer file | Used by | Formats (staged) |
|---|---|---|
| SST913RP | SST913 | HDR, HDR2, BRK01 (+ DET01/SUM01/SUM02 in missing O-spec) |
| SST913R2 | SST913 | HDR21, HDR22, BRK21 (+ DET21/SUM21/SUM22 in missing O-spec) |

## 17. Error Handling

Error messages (exact, from the SST912.RPG error table) are shown on the
screen message line with the screen re-displayed; none of them aborts the
program:

| No. | Message |
|---|---|
| 01 | Printing Year / Month must not be blank ! |
| 02 | Invalid Run at Date entered. |
| 03 | Run at Date cannot be before Current Date. |
| 04 | Run at Time can only be 0 if the Run at Date is blank. |
| 05 | Invalid Run at Time entered. |
| 06 | Report Year/Month must be in YYYYMM format. |
| 07 | Report Year/Month must not greater than system YM. |

The batch chain has no user-visible error handling; abnormal termination
produces only the spool/job log.

## 18. Security

- **No panel/CL entry gate:** neither SST912 nor SST912CL performs an SGM580
  or GETUSR call; access is controlled at menu level and by IBM i object
  authority.
- **Base restriction in the report:** the report program chains MENUPRF for
  the menu user number and then SCHUCT; for users not on the list with a
  subscription level other than A, each record is filtered by a base access
  record (SCHCPD) for the user and the record's base (BR-009).
- **School inclusion via working list:** the report only includes schools
  present on the working list produced by SST914 (not staged); whether SST914
  applies its own authorisation filtering is Unable to determine from source
  code.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  A[Menu system] --> B[SST912CL]
  B --> C[SST912 panel]
  C --> D[SGM525 / DAT506 / DAT505 / IDATE / DATCHG / DAT507 / DATGET / DATE10]
  B --> E[MENU16]
  B --> F[SBMJOB job SST913JQ]
  F --> G[MSGJOBQ]
  F --> H[SST913JQ]
  H --> I[DAT508 / DAT507]
  H --> J[MBRGET / ADDMBR / ZAPMBR]
  H --> K[SST914 school list - not staged]
  H --> L[SST913 report]
  L --> M[MENUPRF / SCHUCT / SCHCPD / WRKDLC / TBLSTR / SGMBSE / SGMCCTL1]
  L --> N[SST913RP / SST913R2 printers]
  L --> O[DAT509 month name - not staged]
```

| Level | Program | Called by |
|---|---|---|
| 0 | SST912CL | Menu |
| 1 | SST912, MENU16, MSGJOBQ | SST912CL |
| 1 | SST913JQ (batch job) | SBMJOB from SST912CL |
| 2 | SGM525, DAT506, DAT505, IDATE, DATCHG, DAT507, DATGET, DATE10 | SST912 |
| 2 | DAT508, DAT507, MBRGET, ADDMBR, ZAPMBR, SST914, SST913 | SST913JQ |
| 3 | DAT509 | SST913 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  A[SST912CL wrapper] --> B[SST912 panel]
  A --> C[MENU16 + MSGJOBQ job submission]
  C --> D[SST913JQ job wrapper]
  D --> E[SENENR enrolment inventory via query view]
  D --> F[WRKDLC working school list]
  D --> G[SST914 - not staged]
  G --> F
  D --> H[SST913 report]
  E --> H
  F --> H
  H --> I[TBLSTR school master - header, not called]
  H --> J[SGMBSE base master]
  H --> K[SGMCCTL1 course master]
  H --> L[SCHUCT / SCHCPD base restriction]
  H --> M[SST913RP / SST913R2 printers]
```

## 21. Logical Architecture

Interactive tier: CL wrapper (SST912CL) + panel (SST912) on the user
workstation, validating the report month and run-at date/time. Batch tier:
scheduled/immediate job (SST913JQ) that opens the enrolment inventory through
a month/status query view, allocates and populates the working school list
(SST914), overrides the printer files, and runs the report program (SST913)
which reads the view per school, applies the working-school and base-access
filters, accumulates the counts per course, and spools the report on the two
printer files. The interactive and batch tiers communicate strictly through
the CLP parameters; the batch tier communicates with the report through the
overridden query view and working member.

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
- The panel is simple (7 error messages, standard month/run-at validation).
- The report program is layout-heavy: 32 per-school counter fields
  (16 named + 16 extended, 03/02/12 and 16/10/20 changes), duplicated
  if-branch ladders mapping school columns to counters, and two printer files
  with parallel record formats.

### 23.2 Notable Patterns
- OPNQRYF query view as the report selection mechanism, opened twice (before
  and after the school-list population).
- Working member allocated by the batch job itself (the CL wrapper allocates
  nothing) -- the working school list is the only parameter object.
- Per-school re-read of the whole view to build one count column per school.
- Printer overrides (PAGESIZE *N 240, CPI 15) for wide output.
- Run queue 8228 via MENU16 (same as S543).

### 23.3 Missing Documentation
- SST914 (school-list population) and DAT509 (month name) are not staged.
- SENENR definition not staged; the business meaning of SFEAGC (blank
  filter), SFESCN and SFECCN rests on field names and usage only.
- The staged SST913.RPG copy is truncated at the O-spec header; the output
  record definitions (WRITEHDR/WRITEHDR2/WRITEBRK01/WRITEDET01/WRITESUM01/
  WRITESUM02 and the _2x variants) are absent, so the exact printed layout of
  detail/subtotal/total records is only partially verifiable from the staged
  printer files.
- The previous-month computation (WPREYM) is performed but its use is not
  visible in the staged (truncated) code.

### 23.4 Commented-out / removed code
- **PRTSCH call sites (SST913.RPG main, dated 16100):** the two EXSR PRTSCH
  calls that populate the school short-name header fields (SCH01-32 from
  TBLSTR) are commented out; the subroutine definition remains. The active
  mechanism for the header school names is Unable to determine from source
  code.
- **Extended column branches (dated 16100):** many per-column branches for
  schools 17-32 in the first 16-column section are commented out and replaced
  by the Y IFGT 16 second-file branches.
- **OVRPRTF 210/CPI 13.3 (dated 3/2/12):** the earlier printer override is
  commented out, replaced by 240/CPI 15.
- **Staged copy artifacts:** several lines carry tool annotation prefixes
  (e.g. "16100", "16010", "03022", "|"); the staged SST913.RPG copy contains
  no D-spec section and ends at the O-spec header. These are treated as
  staging/annotation artifacts.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mode | Used by | Availability |
|---|---|---|---|
| SST912FM | Workstation | SST912 | Available (staged) |
| SENENR | Read (query views SENENR1/2) | SST913JQ, SST913 | Not found (definition not staged) |
| TBLSTR | Keyed read | SST913 (PRTSCH, not called) | Available (CTLSRC) |
| SGMBSE | Keyed read | SST913 | Not found (definition not staged) |
| SGMCCTL1 | Keyed read | SST913 | Not found (definition not staged) |
| SCHUCT | Keyed read | SST913 | Not found (definition not staged) |
| SCHCPD | Keyed read | SST913 | Not found (definition not staged) |
| WRKDLC | Read (working member) | SST913JQ, SST913 | Not found (definition not staged) |
| MENUCTL | Read (chain) | SST912, SST913 | Available (CTLSRC) |
| MENUPRF | Read (chain) | SST913 | Not found (definition not staged) |
| SST913RP | Printer | SST913 | Available (staged) |
| SST913R2 | Printer | SST913 | Available (staged) |

### A.2 Programs

| Program | Availability |
|---|---|
| SST912 / SST912CL / SST913 / SST913JQ | Available (staged) |
| SST914 | Not found |
| DAT505, DAT506, DAT508 | Available (staged in _SUBPROGRAMS) |
| DAT509 | Not found |
| IDATE | Available (staged in _SUBPROGRAMS) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| DATCHG, DATGET, DATE10, DAT507 | Available (CTLSRC) |
| MENU16, MSGJOBQ | Available (CTLSRC) |
| MBRGET, ADDMBR, ZAPMBR | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST912FM | Available (staged) |

### A.4 Printer Files

| File | Availability |
|---|---|
| SST913RP | Available (staged) |
| SST913R2 | Available (staged) |

### A.5 Summary

12 database files (4 available definitions: SST912FM, TBLSTR, MENUCTL and the
2 printer files counted under A.4; 8 not staged), 20 program references (16
available, 4 not found: SST914, DAT509, MBRGET, ADDMBR, ZAPMBR -- 5 not
found in total, one count corrected: SST914, DAT509, MBRGET, ADDMBR, ZAPMBR),
1 display file, 2 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST912CL.CLP | 64 | 01_SOURCE_FILE\SST912_Active_Student_By_Sch_Base_Course\SST912CL.CLP |
| SST912.RPG | 266 | 01_SOURCE_FILE\SST912_Active_Student_By_Sch_Base_Course\SST912.RPG |
| SST912FM.DSPF | 64 | 01_SOURCE_FILE\SST912_Active_Student_By_Sch_Base_Course\SST912FM.DSPF |
| SST913.RPG | 778 (staged copy truncated at O-spec header) | 01_SOURCE_FILE\SST912_Active_Student_By_Sch_Base_Course\SST913.RPG |
| SST913JQ.CLP | 75 | 01_SOURCE_FILE\SST912_Active_Student_By_Sch_Base_Course\SST913JQ.CLP |
| SST913RP.PRTF | staged | 01_SOURCE_FILE\SST912_Active_Student_By_Sch_Base_Course\SST913RP.PRTF |
| SST913R2.PRTF | staged | 01_SOURCE_FILE\SST912_Active_Student_By_Sch_Base_Course\SST913R2.PRTF |

Full text in the staged source folder; not reproduced here.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS for SST912 (module S544) from staged source |
| 2.0 | December 2026 | Business View v2: embedded BR (sec 8), US (sec 9), full ERD (sec 9A); UPPER_SNAKE erDiagram entities; ASCII only |

## Appendix D: Program Call Matrix

### SST912CL.CLP

| CALL / command | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | SST912 | Run the panel | Staged (this folder) |
| CALL | MENU16 | Resolve run queue (option 8228) | CTLSRC |
| SBMJOB | SST913JQ | Submit job (immediate or scheduled) | Staged (this folder) |
| CALL | MSGJOBQ | Announce job 'SST913JQ' | CTLSRC |

### SST912.RPG

| CALL | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | DATGET | System date | CTLSRC |
| CALL | DATCHG (x2) | Date format change (SYS to YMD) | CTLSRC |
| CALL | DATE10 | Screen date with century | CTLSRC |
| CALL | DAT507 (x2) | DMY to YMD / YMD to DMY conversions | CTLSRC |
| CALL | SGM525 | Year-month format check | _SUBPROGRAMS |
| CALL | DAT506 (x2) | Year-range check (month, run-at date) | _SUBPROGRAMS |
| CALL | DAT505 | Run-at date conversion | _SUBPROGRAMS |
| CALL | IDATE | Run-at date calendar check | _SUBPROGRAMS |

### SST913.RPG

| CALL | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | DATE10 | Screen date with century (report header) | CTLSRC |
| CALL | DAT509 | Month name for the report period | Not found |

### SST913JQ.CLP

| CALL / command | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | DAT508 | Inventory date (current date fallback) | _SUBPROGRAMS |
| CALL | DAT507 | DMY to YMD conversion | CTLSRC |
| CALL | MBRGET | Allocate working member name | Not found |
| CALL | ADDMBR | Create member in WRKDLC | Not found |
| CALL | SST914 | Populate the working school list | Not found |
| CALL | SST913 | Run the report | Staged (this folder) |
| CALL | ZAPMBR | Delete the working member | Not found |

---

*End of SST912 Complete Functional Specification -- Business View v2.0, module S544.*

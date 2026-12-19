# SST996 -- New Term Course Enrolement Download
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**

| Metadata | Value |
|---|---|
| Module | S534 -- Term Course Enrolment Download |
| Primary Program | SST996 (RPG, OPM) |
| Controller | SST996CL (CLP) |
| Batch Job | SST998JQ (CLP) -> SST999 (not staged) -> SST998 (RPG, OPM) |
| Screen | SST996FM (SCRN1) |
| Screen title (source) | "New Term Course Enrolement Download" (TTL,1; spelling as in source) |
| Source library | BIBASSRC/SCSRC |
| Document standard | v2 Business View (md) |
| Version | 2.0 | December 2026 |

---

## Diagram Files

All diagrams in this document are embedded as Mermaid source blocks so the
document is self-contained in Markdown. A rendered image set
(`diagrams/fig1_process_flow.jpg`, `fig2_component_graph.jpg`,
`fig3_call_hierarchy.jpg`, `fig4_erd.jpg`) is produced separately by the
rendering step and is referenced by the [Diagram Index](#22-diagram-index).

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

### 1.1 Source Files Analyzed

| File | Type | Lines (approx) | Role |
|---|---|---|---|
| SST996CL.CLP | CLP | 73 | Controller: member setup, screen call, job submission, cleanup |
| SST996.RPG | RPG (OPM) | 456 | Selection screen program |
| SST996FM.DSPF | DDS | 98 | Selection display format (SCRN1) |
| SST998JQ.CLP | CLP | 118 | Background job driver |
| SST998.RPG | RPG (OPM) | 267 | Report writer (WORKF999) |
| SST999 | (RPG) | -- | Course build list (WRKDBT); source Not found |
| SST997 | (RPG) | -- | Multi-course-code selection; source Not found |

### 1.2 Scope

In scope: the interactive selection screen and its validation (including the
blank-scope expansions); the CL controller that allocates work files and
submits one background job; the background job driver (SST998JQ) that builds
the course list, runs the report writer, exports the CSV and emails the result;
and the report writer (SST998) that joins each course row to school, base and
course-unit references.

Out of scope: SST999 (course build list; source not found); SST997
(multi-course-code selection; source not found); the shared multi-school
program (SST632); the shared email/FTP utilities (DEV567/DEV568/DEV584/
SMLFTPC1).

---

## 2. Program Overview

### 2.1 SST996CL (Controller, CLP)

Obtains a unique work-file member via MBRGET, creates WRKDPT and WRKDLC
members (ADDMBR) and overrides both (OVRDBF). Calls SST996 passing report
month, multi-school, multi-course-code, run-at date/time and cancel code. On
CANCEL it removes the work-file members (ZAPMBR) and ends. On ACCEPT it reads
the background job queue name from menu option 8228 (MENU16), converts the
report month to text, and either schedules the job (SCDDATE/SCDTIME) or
submits it immediately (SCREEN1 label). Both paths submit
`CALL PGM(SST998JQ) PARM(&RPYMC &MTRNUM &MCRSCD &MBR1)` as JOB(SST998JQ) and
display a job-submitted message via MSGJOBQ.

### 2.2 SST996 (RPG -- selection screen)

Interactive selection program. Resolves the user (MENUPRF), displays the
report-month-prefilled screen, and on each FMT handles: Cmd 01 (return/cancel),
Cmd 02 (multi-school via SST632), Cmd 04 (multi-course-code via SST997),
single-value validation (CHKSTR / CHKCSE), report-month validation (SGM525,
DAT506), run-at date/time validation (DAT505, IDATE, DAT506, DATCHG), and
Cmd 07 (accept -> WRTDTA). WRTDTA expands a blank school to the authorised
schools (SGM527 per school in TBLSTR) and a blank course to all course codes
(SGMCCTL1). Returns the cancel/accept code and flags to the controller.

### 2.3 SST998JQ (Background job, CLP)

Overrides WRKDLC/WRKDPT to the run's member, creates and clears WRKDBT
(CLRPFM) and creates WORKF999, opening both as share. Calls SST999 to build the
course list, then SST998 to write the report. Calls DEV567 to prepare the CSV,
DEV584 for email parameters, DEV568 twice to resolve the message file name
(option 36) and the CSV attachment name (option 37). Copies WORKF999 to the
message file (CRLF) and again to the CSV attachment (PC-ASCII, LF). Reads mail
and attachment targets from menu options 200 and 214 (MENU55) and calls
SMLFTPC1 to deliver. Cleans up all members and overrides on exit (or on
CPF2817).

### 2.4 SST998 (RPG -- report writer)

Reads the course build list (WRKDBT) in sequence. For each row it writes one
output record to WORKF999 carrying: school short name (TBLSTR), school number,
course base name (SGMBSE chain on the base key), course (WSTELH), level and
group/individual type (SGMCCU on WITEMN), peak classification text (peak /
non-peak / Sat-Sun from flag P/N/S), max students (WCJTCH), active students
(WITAMT), class number (WCLNUM), actual start date (WSMCSD), actual end date
(WSMCED). It first writes a title row (report month + "New Intake Term Course
Enrolment Progress Report") and a column-header row, then the detail rows.

### 2.5 SST996FM (Display File)

Single display record SCRN1: system date/time (output), "New Term Course
Enrolement Download" title (from TTL,1), School (name output + number input),
Course Code (description output + code input), Report Month (input, YYYYMM),
Run at Date, Run at Time, error message line, and command-key text (01 Return,
02 Multi School, 04 Multi Course Code, 07 Accept Selections). The header TEXT
carries the copy-artifact "Event performance reporting selection screen".

### 2.6 SST999 / SST997 (NOT STAGED)

- SST999 (course build list, WRKDBT): called by SST998JQ with report month and
  multi flags. Source not found. Its build rules are: Unable to determine from
  source code.
- SST997 (multi-course-code selection): called from the screen on Cmd 04.
  Source not found. Its selection behaviour is: Unable to determine from source
  code.

---

## 3. Functional Specification

### 3.1 Start-up (SST996)

- Controller obtains a unique member, creates WRKDPT/WRKDLC members, overrides
  them, then calls SST996.
- SST996 chains MENUCTL for the header and MENUPRF to resolve the user to an
  internal user number (0 if not found).
- INIT blanks the work variables, sets multi flags to 'N', takes the screen
  title from TTL,1, and pre-fills the report month with the current system
  year-month (DATE10 + DAT507, SYSDAT/100).

### 3.2 Multi-selection

- Cmd 02 (Multi School) calls SST632. If it returns 'Y' the school name is set
  to "Multi-selected", the number field write-protected (*IN22), and the
  selection is expected already in WRKDLC. If 'N', re-enabled and MTRNUM='N'.
- Cmd 04 (Multi Course Code) calls SST997. If it returns 'Y' the course
  description is set to "Multi-selected" and the code field write-protected
  (*IN24). If 'N', re-enabled and MCRSCD='N'.

### 3.3 Single-value validation

- CHKSTR (when not multi): if no school number, name = "blank = all authorised
  schools". If a number is given, chain TBLSTR; if not found show ERR,1
  "School selected does not exist." and lock the field. If found, display the
  school name. The SGM527 authorization block (ERR,9) is commented out (24022).
- CHKCSE (when not multi): if a course code is given, chain SGMCCTL1; if not
  found show ERR,2 "Course code selected does not exist." and lock. If found,
  display the course description (SGCDSC) and unlock.

### 3.4 Report month and schedule validation

- Report month: required (zero -> ERR,7). Converted to a first-day date and
  validated as a real date (SGM525 -> ERR,8) and within supported year range
  (DAT506).
- Run at Date/Time: if both zero, skip. If only one entered, ERR,3 (date) or
  ERR,5 (time). Otherwise validate the date (DAT505 century, IDATE validity ->
  ERR,3; DAT506 year -> ERRMSG; must not be before current date -> ERR,4) and
  the time (must not be zero when a date is present -> ERR,5; range
  000000-235959, minutes<=59, seconds<=59 -> ERR,6; if same day, must not be
  before current time -> ERR,6).

### 3.5 Accept and submit (WRTDTA + SST996CL)

- Cmd 07 triggers WRTDTA:
  - School: if single, write the school row to WRKDLC (flag 'Y'). If blank and
    not multi, walk all TBLSTR schools, keep those where SGM527 returns 'Y'
    for the user, and write each to WRKDLC (flag 'Y').
  - Course: if single (verified in SGMCCTL1), write the course row to WRKDPT
    (flag 'Y'). If blank and not multi, walk all SGMCCTL1 courses and write
    each to WRKDPT (flag 'Y').
- CANCOD set to ACCEPT. Controller reads job queue (option 8228) and submits
  SST998JQ scheduled (if a run-at date/time) or immediately.

### 3.6 Batch build and report (SST998JQ + SST999 + SST998)

- SST998JQ sets up work files, clears WRKDBT, calls SST999 to build the course
  list, calls SST998 to write WORKF999, exports message + CSV from WORKF999,
  and emails via SMLFTPC1. See section 2.3 and 2.4.

---

## 4. Logical Application Structure

```
SST996CL (controller)
  |
  |-- MBRGET / ADDMBR / OVRDBF        (work-file member setup)
  |-- SST996 (selection screen RPG)
  |     |-- SST632  (multi-school)
  |     |-- SST997  (multi-course-code)  [NOT STAGED]
  |     |-- SGM525  (date validity)
  |     |-- SGM527  (authorized-school expansion, WRTDTA)
  |     |-- DAT505 / IDATE / DAT506 / DATCHG / DAT507 / DATE10 / DATGET
  |
  |-- MENU16  (job queue lookup, option 8228)
  |-- SBMJOB -> SST998JQ (background job)
  |     |-- CLRPFM WRKDBT
  |     |-- SST999  (course build list)     [NOT STAGED]
  |     |-- SST998  (report writer)
  |     |     |-- TBLSTR / SGMBSE / SGMCCU
  |     |-- DEV567 / DEV584 / DEV568  (export + email setup)
  |     |-- CPYTOIMPF (message + CSV from WORKF999)
  |     |-- MENU55  (mail/attachment targets, options 200/214)
  |     |-- SMLFTPC1 (FTP delivery)
  |     |-- ZAPMBR  (cleanup)
  |
  |-- MSGJOBQ (submission message)
  |-- ZAPMBR  (cleanup on cancel)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. User opens the New Term Course Enrolement Download screen. The report month
   is pre-filled with the current year-month.
2. User optionally selects a single school (validated for existence) or invokes
   the multi-school screen; and a single course code (validated) or the
   multi-course-code screen.
3. User confirms or edits the report month and optionally a Run at Date/Time.
4. On Cmd 07 (Accept) the scopes are written/expanded: single school or all
   authorised schools to WRKDLC; single course or all course codes to WRKDPT.
5. The controller looks up the job queue (option 8228) and submits one
   background job, either now or at the scheduled time, then shows a
   job-submitted message.
6. In the background job: WRKDBT is created and cleared; SST999 builds the
   per-course list for the month and scope; SST998 writes one detail row per
   course per school (base, level, type, peak, counts, class, dates).
7. WORKF999 is exported as the message file and the CSV attachment and emailed
   to the configured targets. All temporary members and overrides are removed.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open selection screen] --> B[Select school or multi-school]
    B --> C[Select course code or multi-course]
    C --> D[Enter report month and optional run-at]
    D --> E{Validate school, course, month, schedule}
    E -->|invalid| F[Show error and re-enter]
    F --> E
    E -->|valid| G{Cmd 01 Return?}
    G -->|yes| H[Cancel and remove work files]
    G -->|no, Cmd 07 Accept| I[Expand scopes to work files]
    I --> J[Look up job queue option 8228]
    J --> K{Run at date time present?}
    K -->|yes| L[Schedule background job]
    K -->|no| M[Submit background job now]
    L --> N[SST999 builds course build list WRKDBT]
    M --> N
    N --> O[SST998 writes report rows to WORKF999]
    O --> P[Export message and CSV from WORKF999]
    P --> Q[Email via SMLFTPC1 to targets 200 and 214]
    Q --> R[Cleanup members and overrides]
```

---

## 6. Decision Logic

| ID | Condition | Outcome | Source |
|---|---|---|---|
| D-01 | Cmd 01 pressed | CANCOD=CANCEL, return to controller (no job) | *INKA |
| D-02 | Cmd 02 and SST632 returns 'Y' | Multi-school: name "Multi-selected", *IN22 on | *INKB |
| D-03 | Cmd 02 and SST632 returns 'N' | Re-enable single school field, MTRNUM='N' | *INKB |
| D-04 | Cmd 04 and SST997 returns 'Y' | Multi-course: name "Multi-selected", *IN24 on | *INKD |
| D-05 | Cmd 04 and SST997 returns 'N' | Re-enable single course field, MCRSCD='N' | *INKD |
| D-06 | Single school not in TBLSTR | ERR,1, lock field | CHKSTR |
| D-07 | Single course not in SGMCCTL1 | ERR,2, lock field | CHKCSE |
| D-08 | Report month zero | ERR,7, lock | month validation |
| D-09 | Report month invalid / out of year range | ERR,8 / DAT506 message | SGM525 / DAT506 |
| D-10 | Run-at date or time only | ERR,3 / ERR,5 | schedule validation |
| D-11 | Run-at date invalid / before today | ERR,3 / ERR,4 | IDATE / DATCHG |
| D-12 | Run-at time out of range or earlier today | ERR,6 | schedule validation |
| D-13 | Cmd 07, single school | Write school to WRKDLC, flag 'Y' | WRTDTA |
| D-14 | Cmd 07, blank school, not multi | Walk TBLSTR, SGM527 per school, write authorised to WRKDLC | WRTDTA |
| D-15 | Cmd 07, single course | Write course to WRKDPT, flag 'Y' | WRTDTA |
| D-16 | Cmd 07, blank course, not multi | Walk SGMCCTL1, write all courses to WRKDPT | WRTDTA |
| D-17 | Controller sees ACCEPT | Submit SST998JQ (scheduled or now) | SST996CL |
| D-18 | Peak flag P / N / S | Peak / Non Peak / Sat-Sun text | SST998 GETDTA |
| D-19 | CPF2817 on attachment path | Skip delivery, go to cleanup | SST998JQ MONMSG |

---

## 7. State Transitions

| From | Event | To |
|---|---|---|
| Screen open | User edits fields | Validating |
| Validating | Error raised | Screen open (field locked) |
| Validating | Cmd 01 | Cancelled (work files removed) |
| Validating | Cmd 07, valid | Accepted (scopes written/expanded) |
| Accepted | No run-at | Job submitted immediately |
| Accepted | Run-at present | Job scheduled |
| Job running | SST999 done | Report writing (SST998) |
| Report writing | WORKF999 complete | Exporting files |
| Exporting | SMLFTPC1 done | Cleanup |
| Any job state | CPF2817 | Cleanup (delivery skipped) |

---

## 8. Business Rules

### 8.1 Screen Inputs and Validation Rules

| No | Rule | Source basis |
|---|---|---|
| BR-01 | School is optional. If a single code is entered, it must exist in the school master (TBLSTR); otherwise "School selected does not exist." (ERR,1). The authorization rejection (ERR,9) is commented out and not enforced on the screen. | CHKSTR |
| BR-02 | Course code is optional. If entered, it must exist in the course control (SGMCCTL1); otherwise "Course code selected does not exist." (ERR,2). If found, the course description is displayed. | CHKCSE |
| BR-03 | Report Month (WRPYM, YYYYMM) is required; blank is rejected (ERR,7 "Report month must not be blank !"). | SST996.RPG |
| BR-04 | The report month must form a valid date (first day, SGM525; ERR,8 "Report month must be in YYYYMM format.") and be within the supported year range (DAT506). | SST996.RPG |
| BR-05 | The Report Month field is pre-filled with the current system year-month when the screen opens. | INIT |
| BR-06 | Cmd 02 (Multi School) opens the shared multi-school selection (SST632); Cmd 04 (Multi Course Code) opens the shared multi-course selection (SST997). If a selection is returned ("Y") the name field shows "Multi-selected" and the code field is write-protected. | SST996.RPG Cmd 02/04 |
| BR-07 | Run at Date / Run at Time are optional. If either is entered, both must be entered (ERR,3 / ERR,5 pattern). The date must be valid, in a supported year, and not before the current date (ERR,3 / ERR,4). The time must be a valid HHMMSS value (ERR,6) -- minutes and seconds must be 59 or less, and if the Run at Date is today the time must not be earlier than the current time. | SST996.RPG schedule validation |
| BR-08 | Cmd 07 (Accept Selections) writes the school scope to WRKDLC and the course scope to WRKDPT (see BR-09/BR-10) and returns to the controller with ACCEPT. | WRTDTA |
| BR-09 | School scope on accept: if a single school was chosen it is written to WRKDLC (flag 'Y'). If no school was chosen (and not multi), the controller walks ALL schools in TBLSTR and writes each school the user is authorised for (SGM527) to WRKDLC (flag 'Y'). Multi selections are already in the work file. | WRTDTA |
| BR-10 | Course scope on accept: if a single course was chosen (verified against SGMCCTL1) it is written to WRKDPT (flag 'Y'). If no course was chosen (and not multi), ALL course codes in SGMCCTL1 are written to WRKDPT (flag 'Y'). | WRTDTA |
| BR-11 | Cmd 01 (Return) cancels: the controller removes the WRKDLC and WRKDPT work-file members and submits no batch job. | SST996CL |

### 8.2 Batch Processing Rules (SST996CL / SST998JQ / SST999 / SST998)

| No | Rule | Source basis |
|---|---|---|
| BR-12 | On accept, the controller queries menu option 8228 (MENU16) for the background job queue name and submits one background job (SST998JQ) with the report month, multi-school flag, multi-course flag and member ID. If a Run at Date/Time was entered the job is scheduled (SCDDATE/SCDTIME); otherwise it is submitted immediately. A job-submitted message is displayed via MSGJOBQ. | SST996CL |
| BR-13 | The background job overrides WRKDLC/WRKDPT to the run's member, creates and clears the course build file (WRKDBT) and creates the output file member (WORKF999), opening both as share. | SST998JQ |
| BR-14 | SST999 (called with report month, multi flags) builds the course build list (WRKDBT). SST999 source was not found in any searched library; its selection/build rules are: Unable to determine from source code. | SST998JQ |
| BR-15 | SST998 reads WRKDBT in sequence and writes one output row per course per school: school short name (TBLSTR), course base name (SGMBSE chain by base key), course (WSTELH), level and group/individual type (SGMCCU), peak classification (peak / non-peak / Sat-Sun from flag P/N/S), max students, active students, class number, actual start date, actual end date. | SST998 GETDTA |
| BR-16 | Output layout: a title row ("YYMM, New Intake, Term Course, Enrolment, Progress, Report"), a column header row, then detail rows in WORKF999 (999-column fixed record). | SST998 O specs |
| BR-17 | Both the message file and the CSV attachment are exported from the same WORKF999 member: message file with CRLF line endings (DEV568 option 36) and CSV with PC-ASCII, LF line endings (DEV568 option 37). DEV567 prepares the CSV export; DEV584 sets up the email parameters (email/message values passed are blank -- see O-04). | SST998JQ |
| BR-18 | Delivery via SMLFTPC1: message file and CSV attachment sent to the mail and attachment targets configured in menu options 200 and 214 (MENU55). If the attachment file path is unavailable (CPF2817) the job skips delivery and goes straight to cleanup. | SST998JQ |
| BR-19 | Cleanup removes all overrides and the WORKF999, WRKDBT, WRKDLC and WRKDPT work-file members at the end of the job. | SST998JQ END |

### 8.3 Output

- Email with a message file and a CSV attachment (both exported from
  WORKF999): title row "YYMM, New Intake, Term Course, Enrolment, Progress,
  Report", header row (School Name, School, Course Base, Course, Level,
  Group/Individual, Peak/No Peak/Sat/Sun, Max No Of Students, Active Students,
  Class#, Actual Start Date, Actual End Date), then one row per course per
  school for the report month.

---

## 9. User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

### US-001 | Pick Schools and Course Codes for the Extract

**As a** student administration user,
**I want to** restrict the term-course enrolment extract to specific schools
and specific course codes (or select many at once),
**so that** the extract only covers the part of the business I am responsible
for.

**Acceptance criteria**
- I can enter one school code; if the code does not exist I am told the school
  selected does not exist and the entry is not accepted.
- I can pick several schools in one multi-select screen and the selection is
  confirmed on the main screen.
- I can enter one course code; if the code does not exist I am told the course
  code selected does not exist and the entry is not accepted.
- I can pick several course codes in one multi-select screen.
- If I enter no school, the run later covers every school I am authorised for.
- If I enter no course code, the run later covers every course code.
- Pressing Return (Cmd 01) leaves the screen without submitting a run and
  removes my temporary selection data.

### US-002 | Pick the Report Month

**As a** student administration user,
**I want to** choose the report month for the term-course enrolment extract,
**so that** the extract reflects the new-intake enrolment position for the
month I am reviewing.

**Acceptance criteria**
- The report month field is pre-filled with the current year-month when the
  screen opens.
- The report month is required; a blank month is rejected with an error
  message.
- The report month must be in YYYYMM form; a badly formed month is rejected
  with an error message.
- A month in an unsupported year range is rejected with an error message.

### US-003 | Run the Extract Now or Schedule It

**As a** student administration user,
**I want to** either let the extract run straight away or schedule it for a
future date and time,
**so that** I can time the email delivery to my working day.

**Acceptance criteria**
- If I leave both Run at Date and Run at Time blank, the run is submitted
  immediately and I see a message that the batch job has been submitted.
- I can enter a future Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS); the
  job is scheduled for that time on the batch queue.
- Entering only the date, or only the time, is rejected.
- An invalid date, a date in an unsupported year, or a date before the current
  date is rejected with an error message.
- An invalid time (for example minutes or seconds above 59, or an earlier time
  on the current date) is rejected with an error message.
- Accepting the screen (Cmd 07) saves the selections and hands over to the
  submission step.

### US-004 | Receive the Term-Course Enrolment Extract by Email

**As a** student administration user,
**I want to** receive the term-course enrolment result as a CSV attachment by
email,
**so that** I can analyse it in my own spreadsheet tools.

**Acceptance criteria**
- The background run builds a per-course list for the report month within my
  school / course-code scope.
- Each course row shows the school name and school code.
- Each course row shows the course base, the course, the level, and whether it
  is a group or individual course.
- Each course row shows the peak classification (peak, non-peak, or Sat/Sun).
- Each course row shows the maximum number of students and the current active
  student count.
- Each course row shows the class number and the actual start and end dates.
- The result is prefixed by a title row for the report month and a column
  header row.
- The result is emailed as a CSV file plus a message file to the configured
  mail target.
- If the email attachment cannot be prepared, the run finishes without
  delivering the email and leaves no temporary files behind.

---

## 9A. Embedded ERD (Business View)

> **Module:** Term Course Enrolment Download (SST996CL / SST996 / SST998JQ / SST999 / SST998)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | STRNUM | Validate selected school; expand blank to authorised schools; short name |
| Course Control | SGMCCTL1 | SGCNUM | Validate selected course code; expand blank to all course codes |
| Selected Schools (work) | WRKDLC | WSTORE | Single / multi / authorised-schools list |
| Selected Course Codes (work) | WRKDPT | ASNUM | Single / multi / all course-code list |
| Course Build List (work) | WRKDBT | (member) | Per-course-per-school rows for the report month, built by SST999 (source not found) |
| Course Base | SGMBSE | (base key) | Course base name per row |
| Course Unit | SGMCCU | WITEMN | Level and group/individual type per row |
| Report Output (work) | WORKF999 | (member) | Final detail rows (999 columns); source of message + CSV |
| User Preference | MENUPRF | USERID | Resolve logged-in user to internal user number |
| System Control | MENUCTL | (chained on key 1) | Screen header text |

### 9A.2 Entity Definitions

- **SCHOOL_MASTER** (TBLSTR): One row per school/store. Validated when a single
  school is typed (existence check only); read in sequence when no school is
  selected so the user's authorised schools can be expanded (via SGM527); read
  in SST998 to supply the school short name.
- **COURSE_CONTROL** (SGMCCTL1): One row per course code with its description.
  Validated when a single course is typed; read in sequence when no course is
  selected so all course codes can be expanded.
- **SELECTED_SCHOOLS / SELECTED_COURSE_CODES** (WRKDLC / WRKDPT): Multi-member
  work files holding the user's current selection, the authorised-schools
  expansion, or the all-course-codes expansion.
- **COURSE_BUILD_LIST** (WRKDBT): The per-run list of course rows per school for
  the report month, built by SST999 (source not found). Fields observed in use:
  school number, base key fields, course unit item number, course (WSTELH),
  peak flag (WSTELF: P/N/S), max students (WCJTCH), active students (WITAMT),
  class number (WCLNUM), actual start date (WSMCSD), actual end date (WSMCED).
- **COURSE_BASE** (SGMBSE): One row per course base; supplies the base name for
  each output row.
- **COURSE_UNIT** (SGMCCU): One row per course unit item; supplies the level and
  the group/individual type for each output row.
- **REPORT_OUTPUT** (WORKF999): 999-column fixed detail rows written by SST998
  (title row, header row, one row per course per school). Exported as both the
  message file and the CSV attachment.
- **USER_PREFERENCE** (MENUPRF): Resolves the logged-in user ID to the internal
  user number (used by the SGM527 authorization expansion).
- **SYSTEM_CONTROL** (MENUCTL): Screen header text.

### 9A.3 Relationship Descriptions

- A school **has** course rows in the report month (COURSE_BUILD_LIST.school
  number references SCHOOL_MASTER).
- A course code from the course control **scopes** a course build row.
- The user **selects** schools and course codes into the two multi-member work
  files; a blank school expands to the authorised schools and a blank course
  expands to all course codes.
- A course build row **references** its course base (COURSE_BASE) for the base
  name and its course unit (COURSE_UNIT) for level and group/individual type.
- The course build list **writes** one REPORT_OUTPUT row per course per school.

### 9A.4 Key Design Notes

- The module is a selection-and-schedule front end for a single-month batch
  extraction. No permanent master file is written; all intermediates are
  multi-member work files created and zapped within one run.
- "Blank = all" is the default scope, but with authorization: a blank school
  expands to the user's authorised schools (SGM527 active in the accept step),
  while a blank course expands to all course codes.
- The report is per course per school (not per student or per class enrolment
  event); counts (max/active) are carried on the build rows produced by
  SST999.
- The message file and the CSV attachment are two formatted exports of the same
  output member (WORKF999).

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        int school_number PK
        string school_name
        string short_name
    }
    COURSE_CONTROL {
        int course_code PK
        string course_description
        int base_number
    }
    SELECTED_SCHOOLS {
        int school_number
    }
    SELECTED_COURSE_CODES {
        int course_code
    }
    COURSE_BUILD_LIST {
        int school_number FK
        int base_key
        int course_unit_item FK
        string course
        int peak_flag
        int max_students
        int active_students
        int class_number
        int actual_start_date
        int actual_end_date
    }
    COURSE_BASE {
        int base_key PK
        string base_name
    }
    COURSE_UNIT {
        int unit_item PK
        int level
        string group_individual_type
    }
    REPORT_OUTPUT {
        int school_number
        string course
        int level
        int max_students
        int active_students
        int class_number
        int actual_start_date
        int actual_end_date
    }

    SCHOOL_MASTER ||--o{ SELECTED_SCHOOLS : "user selects or authorised expansion"
    COURSE_CONTROL ||--o{ SELECTED_COURSE_CODES : "user selects or all expansion"
    SCHOOL_MASTER ||--o{ COURSE_BUILD_LIST : "has courses in month"
    COURSE_CONTROL ||--o{ COURSE_BUILD_LIST : "scoped course"
    COURSE_BUILD_LIST ||--o| COURSE_BASE : "references base name"
    COURSE_BUILD_LIST ||--o| COURSE_UNIT : "level and type"
    COURSE_BUILD_LIST ||--o{ REPORT_OUTPUT : "writes detail row"
```

---

## 10. Validation Rules

| Field | Rule | Error |
|---|---|---|
| School (single) | Must exist in TBLSTR | ERR,1 |
| Course code (single) | Must exist in SGMCCTL1 | ERR,2 |
| Report Month | Required (not zero) | ERR,7 |
| Report Month | Valid date as first day (SGM525) | ERR,8 |
| Report Month | Within supported year (DAT506) | DAT506 message |
| Run at Date | Both or neither with time | ERR,3 / ERR,5 |
| Run at Date | Valid date (IDATE), supported year (DAT506) | ERR,3 / ERRMSG |
| Run at Date | Not before current date | ERR,4 |
| Run at Time | Range 000000-235959, min<=59, sec<=59 | ERR,6 |
| Run at Time | If today, not before current time | ERR,6 |

---

## 11. Business Objects

| Business Object | Carried By | Description |
|---|---|---|
| Selected school(s) | WRKDLC | Single, multi or authorised-all scope |
| Selected course code(s) | WRKDPT | Single, multi or all scope |
| Report month | WRPYM (YYYYMM) | The report reference month |
| Run-at schedule | WRUNDT / WRUNTM | Optional schedule |
| Course build row | WRKDBT | Per-course-per-school row (built by SST999) |
| Peak classification | WSTELF flag | Peak / Non Peak / Sat-Sun |
| Student counts | WCJTCH / WITAMT | Max and active students |
| Report row | WORKF999 | Final detail row per course per school |

---

## 12. Database Analysis

### 12.1 Reference and Work Files

| File | Type | Access | Used By | Purpose |
|---|---|---|---|---|
| TBLSTR | Disk (ref) | CHAIN / READ | SST996, SST998 | School master; authorised expansion; short name |
| SGMCCTL1 | Disk (ref) | CHAIN / READ | SST996 | Course code validation and all-courses expansion |
| SGMBSE | Disk (ref) | CHAIN | SST998 | Course base name |
| SGMCCU | Disk (ref) | CHAIN | SST998 | Level and group/individual type |
| MENUCTL | Disk (ref) | CHAIN | SST996 | Header text |
| MENUPRF | Disk (ref) | CHAIN | SST996 | User resolution |
| WRKDLC | Work (A) | CHAIN/WRITE | SST996, CL | Selected / authorised schools |
| WRKDPT | Work (A) | CHAIN/WRITE | SST996, CL | Selected / all course codes |
| WRKDBT | Work | READ | SST998JQ, SST999, SST998 | Course build list |
| WORKF999 | Work (O) | WRITE | SST998, CL | Report detail rows (msg + CSV source) |

---

## 13. Data Flow

```
User input (school, course, report month, run-at)
   |
   v
SST996 --validate + expand--> WRKDLC (schools) + WRKDPT (courses) + WRPYM (month)
   |
   v
SST996CL --submit--> SST998JQ (month, flags, member)
   |
   v
SST999 --> WRKDBT (course build list)
   |
   v
SST998 joins TBLSTR, SGMBSE, SGMCCU
   |
   v
WORKF999 (title + header + detail rows)
   |
   v
CPYTOIMPF --> IFS (message file + CSV, both from WORKF999) --> SMLFTPC1 --> email
```

---

## 14. User Interface Analysis

### 14.1 Screen 1 -- Selection (SCRN1)

| Position | Field | I/O | Description |
|---|---|---|---|
| 1,20 | CTLCTR | O | Screen control |
| 1,71 | SCDATE | O | System date (DD/MM/YYYY) |
| 2,20 | TITLE | O | "New Term Course Enrolement Download" (TTL,1) |
| 2,71 | TIME | O | Current time |
| 5,26 | WTRNUM | B | School number (input) |
| 5,31 | WTRNAM | O | School name / "Multi-selected" |
| 7,26 | WGCSNM | B | Course code (input) |
| 7,36 | WGCDSC | O | Course description / "Multi-selected" |
| 9,26 | WRPYM | B | Report Month (YYYYMM) |
| 15,30 | WWRUND | B | Run at Date (DD/MM/YYYY) |
| 17,30 | WRUNTM | B | Run at Time (HH:MM:SS) |
| 21,10 | ERROR | O | Error message line |
| 22,2 | CTLSCR | O | Screen control |

Command keys: 01 Return (cancel), 02 Multi School, 04 Multi Course Code,
07 Accept Selections.

---

## 15. Reports

- Single CSV report: "YYMM, New Intake, Term Course, Enrolment, Progress,
  Report". One row per course per school for the report month (school name,
  school, course base, course, level, group/individual, peak classification,
  max students, active students, class number, actual start/end dates).
  Delivered by email with a message file (same source file). No on-screen or
  spooled report is produced by the staged programs.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Purpose |
|---|---|---|
| SST996CL | MBRGET | Unique work-file member |
| SST996CL | ADDMBR | Create WRKDPT/WRKDLC members |
| SST996CL | SST996 | Selection screen |
| SST996CL | MENU16 | Job queue lookup (8228) |
| SST996CL | MSGJOBQ | Submission message |
| SST996CL | ZAPMBR | Cleanup |
| SST996 | SST632 | Multi-school selection |
| SST996 | SST997 | Multi-course-code selection (not staged) |
| SST996 | SGM525 | Date validity |
| SST996 | SGM527 | Authorized-school expansion (WRTDTA) |
| SST996 | DAT505 / IDATE / DAT506 / DATCHG / DAT507 / DATE10 / DATGET | Date handling |
| SST998JQ | ADDMBR / OVRDBF / CLRPFM | Work-file setup |
| SST998JQ | SST999 | Course build list (not staged) |
| SST998JQ | SST998 | Report writer |
| SST998JQ | DEV567 / DEV584 / DEV568 | Export + email setup |
| SST998JQ | CPYTOIMPF | IFS export |
| SST998JQ | MENU55 | Mail/attachment targets (200/214) |
| SST998JQ | SMLFTPC1 | FTP delivery |
| SST998 | DATE10 / DAT507 | System date handling |

### 16.2 Display Files

| Display File | Record | Used By |
|---|---|---|
| SST996FM | SCRN1 | SST996 |

---

## 17. Error Handling

- Screen: field-level validation with specific ERR messages and field locking
  (DSPATR RI/PC); the error line (21,10) displays the message.
- Controller: CANCEL returns remove work-file members; no job is submitted.
- Job: CPF2817 (attachment path unavailable) is monitored and skips delivery;
  cleanup (DLTOVR + ZAPMBR) runs on all exit paths.

---

## 18. Security

- No in-module SGM580 call. Access is menu + IBM i object authority.
- The on-screen school-authorization check (SGM527, ERR,9) is commented out;
  only school existence is enforced on the screen.
- The blank-school expansion in WRTDTA is authorized: SGM527 is called per
  school and only 'Y' schools are written to the scope.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CL[SST996CL] --> MBR[MBRGET]
    CL --> ADD1[ADDMBR]
    CL --> S996[SST996]
    CL --> M16[MENU16]
    CL --> MSG[MSGJOBQ]
    CL --> ZAP1[ZAPMBR]
    S996 --> S632[SST632]
    S996 --> S997[SST997 not staged]
    S996 --> D525[SGM525]
    S996 --> D527[SGM527]
    S996 --> DATES[DAT505/IDATE/DAT506/DATCHG/DAT507/DATE10/DATGET]
    CL --> JQ[SST998JQ]
    JQ --> S999[SST999 not staged]
    JQ --> S998[SST998]
    JQ --> D567[DEV567/DEV584/DEV568]
    JQ --> M55[MENU55]
    JQ --> FTP[SMLFTPC1]
    JQ --> ZAP2[ZAPMBR]
```

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    U[User] --> SCR[SST996 Screen]
    SCR --> W1[WRKDLC schools]
    SCR --> W2[WRKDPT courses]
    SCR --> CTRL[SST996CL]
    CTRL --> JOBQ[Job Queue 8228]
    JOBQ --> BG[SST998JQ]
    BG --> BUILD[SST999 build]
    BUILD --> LIST[WRKDBT]
    BG --> RPT[SST998 report]
    RPT --> OUT[WORKF999]
    OUT --> MAIL[SMLFTPC1 email]
```

---

## 21. Logical Architecture

- Interactive layer: SST996 (selection, validation, scope expansion) driven by
  SST996CL.
- Scheduling layer: MENU16 job-queue lookup (option 8228); SBMJOB immediate or
  scheduled.
- Batch layer: SST998JQ orchestrates build (SST999), report (SST998), export
  (DEV567/568/584, CPYTOIMPF) and delivery (SMLFTPC1).
- Data layer: reference files (TBLSTR, SGMCCTL1, SGMBSE, SGMCCU, MENUCTL,
  MENUPRF) and multi-member work files (WRKDLC, WRKDPT, WRKDBT, WORKF999).

---

## 22. Diagram Index

| Figure | Name | Location |
|---|---|---|
| Fig 1 | Process Flow | Section 5.2 |
| Fig 2 | Component Graph | Section 20 |
| Fig 3 | Call Hierarchy | Section 19 |
| Fig 4 | ERD | Section 9A.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

- SST996 is medium complexity with well-separated subroutines (INIT, CHKSTR,
  CHKCSE, WRTDTA) and indicator-driven field locking.
- SST998 is low complexity: a single GETDTA loop over WRKDBT with three
  reference chains and three output record formats.

### 23.2 Notable Patterns

- Multi-member work-file pattern (MBRGET/ADDMBR/OVRDBF + ZAPMBR) for per-run
  isolation.
- "Blank = all" default scoping with an authorized-schools expansion (SGM527)
  performed in the accept step rather than on the screen.
- Single output member (WORKF999) reused as both the message file and the CSV
  attachment source.

### 23.3 Missing Documentation

- SST999 (course build list) and SST997 (multi-course-code selection) source is
  not available; their rules are undocumented here (Unable to determine from
  source code).
- DEV567/DEV568/DEV584 and SMLFTPC1 are shared utilities not staged; internals
  out of scope.
- MBRGET/ADDMBR/ZAPMBR source not found in searched libraries.

### 23.4 Commented-out / removed code

- CHKSTR: the SGM527 school-authorization block and ERR,9 handling are
  commented out with 24022 markers; only school existence is enforced on the
  screen. The active SGM527 usage is in WRTDTA (authorized-schools expansion).
- SST996CL: the scheduled-path MSGJOBQ call has no PARM (the immediate path
  passes 'SST998JQ'); the submission confirmation may not display for
  scheduled runs.
- SST998JQ: &TITLE, &EMAIL, &MSGTX1 and &MSGTX2 are never assigned; blank
  values are passed to SST998 and DEV584.
- Title wording: the on-file title row is built from literals ("New Intake
  Term Course Enrolment Progress Report") while MSG,1 reads "New Term Course
  Enrolment For The Month"; the two wordings differ.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role |
|---|---|
| TBLSTR | School master |
| SGMCCTL1 | Course control (course codes) |
| SGMBSE | Course base |
| SGMCCU | Course unit (level, type) |
| MENUCTL | System control |
| MENUPRF | User preference |
| WRKDLC | Selected / authorised schools (work) |
| WRKDPT | Selected / all course codes (work) |
| WRKDBT | Course build list (work) |
| WORKF999 | Report output (work) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| SST996CL / SST996 / SST996FM | Screen and wrapper | Available |
| SST998JQ | Background job driver | Available |
| SST998 | Report writer (WORKF999) | Available |
| SST999 | Course build list (WRKDBT) build (batch) | Not found |
| SST997 | Multi-course-code selection | Not found |
| SST632 | Multi-school selection | Available |
| SGM525 / SGM527 | Date validity / school authorization | Available |
| DATE10, DAT505, DAT506, DAT507, DATCHG, DATGET, IDATE | Date handling | Available |
| MENU16, MENU55, MSGJOBQ | Menu/option lookups, job message | Available |
| MBRGET, ADDMBR, ZAPMBR | Work-file member management | Not found |
| DEV567, DEV568, DEV584 | Output path / email setup | Not found |
| SMLFTPC1 | FTP file transfer to email server | Not found |

### A.3 Display Files

| Display File | Used By |
|---|---|
| SST996FM | SST996 |

### A.4 Printer Files

None.

### A.5 Summary

- 5 staged source files (SST996CL, SST996, SST996FM, SST998JQ, SST998).
- 2 referenced programs not found (SST999 batch build, SST997 multi-select).
- Shared utilities (MBRGET/ADDMBR/ZAPMBR, DEV567/568/584, SMLFTPC1, menu
  programs) are environment/CTLSRC utilities.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Path |
|---|---|
| SST996CL.CLP | 01_SOURCE_FILE/SST996_Term_Course_Enrolment_Download/SST996CL.CLP |
| SST996.RPG | 01_SOURCE_FILE/SST996_Term_Course_Enrolment_Download/SST996.RPG |
| SST996FM.DSPF | 01_SOURCE_FILE/SST996_Term_Course_Enrolment_Download/SST996FM.DSPF |
| SST998JQ.CLP | 01_SOURCE_FILE/SST996_Term_Course_Enrolment_Download/SST998JQ.CLP |
| SST998.RPG | 01_SOURCE_FILE/SST996_Term_Course_Enrolment_Download/SST998.RPG |

(No source text is reproduced; the staged files above are authoritative.)

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View standard; Markdown only; full embedded BR/US/ERD |

---

## Appendix D: Program Call Matrix

### SST996CL.CLP

| Calls | Called With |
|---|---|
| MBRGET | member id |
| ADDMBR | WRKDPT, WRKDLC + member |
| SST996 | month, flags, run-at, cancel code |
| MENU16 | option 8228 -> job queue |
| SBMJOB | CALL SST998JQ (scheduled or now) |
| MSGJOBQ | 'SST998JQ' (immediate path only) |
| ZAPMBR | WRKDLC, WRKDPT |

### SST996.RPG

| Calls | Called With |
|---|---|
| SST632 | multi-school flag |
| SST997 | multi-course-code flag |
| SGM525 | report month validity |
| SGM527 | authorized-school expansion (WRTDTA) |
| DAT505 | run-at century |
| IDATE | run-at date validity |
| DAT506 | month / run-at year range |
| DATCHG | format conversion |
| DAT507 | DMY/YMD conversion |
| DATE10 / DATGET | system date |

### SST998JQ.CLP

| Calls | Called With |
|---|---|
| OVRDBF | WRKDLC, WRKDPT, WRKDBT, WORKF999 |
| ADDMBR / CLRPFM | WRKDBT, WORKF999 |
| SST999 | month, flags (build WRKDBT) |
| SST998 | month, title (blank) |
| DEV567 | CSV export setup |
| DEV584 | email setup (blank params) |
| DEV568 | message name (36) / CSV name (37) |
| CPYTOIMPF | message + CSV from WORKF999 |
| MENU55 | options 200 / 214 |
| SMLFTPC1 | message + attachment delivery |
| ZAPMBR | cleanup |

### SST998.RPG

| Calls | Called With |
|---|---|
| DATE10 / DAT507 | system date handling |

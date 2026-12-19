# SST985 -- Act Student Cls & Initial Cls Download
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**

| Metadata | Value |
|---|---|
| Module | S533 -- Act Student Exist / Init Cls Download |
| Primary Program | SST985 (RPG, OPM) |
| Controller | SST985CL (CLP) |
| Batch Job | SST986JQ (CLP) -> SST987 (not staged) -> SST986 (RPG, OPM) |
| Screen | SST985FM (SCRN1) |
| Screen title (source) | "Act Student Cls & Initial Cls Download" |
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
| SST985CL.CLP | CLP | 76 | Controller: member setup, screen call, job submission, cleanup |
| SST985.RPG | RPG (OPM) | 426 | Selection screen program |
| SST985FM.DSPF | DDS | 102 | Selection display format (SCRN1) |
| SST986JQ.CLP | CLP | 128 | Background job driver |
| SST986.RPG | RPG (OPM) | 527 | Student detail + As-At fee/GST writer |
| SST987 | (RPG) | -- | Student-active list build; source Not found |

### 1.2 Scope

In scope: the interactive selection screen and its validation; the CL
controller that allocates work files and submits one background job; the
background job driver (SST986JQ) that builds the student-active list, runs the
report writer, exports CSV and emails the result; and the report writer (SST986)
that joins each student to their As-At class, initial class, fee and GST.

Out of scope: SST987 (student-active list build; source not found); the shared
multi-select programs (SST632/SST633); the shared email/FTP utilities
(DEV567/DEV568/DEV584/SMLFTPC1); the GST rate program (GETGST) internals; and
the discount program (SST609, referenced only in commented-out code).

---

## 2. Program Overview

### 2.1 SST985CL (Controller, CLP)

Obtains a unique work-file member via MBRGET, creates WRKDPT and WRKDLC
members (ADDMBR) and overrides both (OVRDBF). Calls SST985 passing
multi-school, multi-course-unit, As-At date, run-at date/time and cancel code.
On CANCEL it removes the work-file members (ZAPMBR) and ends. On ACCEPT it
reads the background job queue name from menu option 9322 (MENU16), then either
schedules the job (SCDDATE/SCDTIME) or submits it immediately (SCREEN1 label).
Both paths submit `CALL PGM(SST986JQ) PARM(&RPDTC &MSTR &MCRSEU &MBR1)` as
JOB(SST986JQ) and display a job-submitted message via MSGJOBQ.

### 2.2 SST985 (RPG -- selection screen)

Interactive selection program. Resolves the user (MENUPRF), displays the
As-At-prefilled screen, and on each FMT handles: Cmd 01 (return/cancel),
Cmd 02 (multi-school via SST632), Cmd 04 (multi-course-unit via SST633),
single-value validation (CHKSTR / CHKCRU), As-At date validation (SGM525,
DAT506), run-at date/time validation (DAT505, IDATE, DAT506, DATCHG), and
Cmd 07 (accept -> WRTDTA). Returns the cancel/accept code and the selections to
the controller.

### 2.3 SST986JQ (Background job, CLP)

Allocates and overrides SGPOST1, WORKFILE, WRKSSN (share) plus WRKDPT/WRKDLC to
the run member. Converts the As-At date to numeric. Calls SST987 to build the
student-active list. Reopens WRKSSN via OPNQRYF (ordered by student number,
class day, SSNTX2, SSNTX1) and calls SST986 to write detail rows. Calls DEV567
to prepare the CSV, DEV584 for email parameters, DEV568 twice to resolve the
message file name (option 36) and the CSV attachment name (option 37). Copies
SGPOST1 to the message file (CRLF) and WORKFILE to the CSV attachment
(PC-ASCII, LF). Reads mail and attachment targets from menu options 200 and 214
(MENU55) and calls SMLFTPC1 to deliver. Cleans up all members and overrides on
exit (or on CPF2817).

### 2.4 SST986 (RPG -- student detail + fee/GST writer)

Reads each row of the student-active list (WRKSSN). For each student it writes
one output record to WORKFILE carrying: student number, student name (SSTMSX),
school short name (TBLSTR), As-At class number, As-At course unit + description
(SGMCCU), As-At class start/end; and the initial class block (initial school,
initial class number, initial course unit + description, initial start/end)
from SSTMTML1 and SGMCLS. It computes the As-At course fee (SGMCUF effective
window, school-specific then all-store) and the GST amount (GETGST on the As-At
date). It first writes a title row and a column-header row, then the detail
rows.

### 2.5 SST985FM (Display File)

Single display record SCRN1: system date/time (output), "Act Student Cls &
Initial Cls Download" title, School (name output + number input), Course Unit
(description output + number input), Student Active As At (date input), Run at
Date, Run at Time, error message line, and command-key text (01 Return, 02
Multi School, 04 Multi Course Unit, 07 Accept Selections). The header TEXT
carries the copy-artifact "Event performance reporting selection screen".

### 2.6 SST987 (RPG -- student-active list build, NOT STAGED)

Called by SST986JQ with the multi flags and the As-At date to populate WRKSSN.
Source not found in any searched library. Its selection rules are: Unable to
determine from source code.

---

## 3. Functional Specification

### 3.1 Start-up (SST985)

- Controller obtains a unique member, creates WRKDPT/WRKDLC members, overrides
  them, then calls SST985.
- SST985 chains MENUCTL for the header and MENUPRF to resolve the user to an
  internal user number (0 if not found).
- INIT blanks the work variables, sets multi flags to 'N', sets the As-At field
  to the current system date (DAT508), and converts the system date to YMD.

### 3.2 Multi-selection

- Cmd 02 (Multi School) calls SST632. If it returns 'Y' the school name is set
  to "Multi-selected", the number field write-protected (*IN22), and the
  selection is expected already in WRKDLC. If 'N', the field is re-enabled and
  MTRNUM set to 'N'.
- Cmd 04 (Multi Course Unit) calls SST633. If it returns 'Y' the course-unit
  name is set to "Multi-selected" and the number field write-protected
  (*IN24). If 'N', re-enabled and MCRSEU set to 'N'.

### 3.3 Single-value validation

- CHKSTR (when not multi): if no school number, name = "blank = all". If a
  number is given, chain TBLSTR; if not found show ERR,1 "School code does not
  exist." and lock the field. If found, display the school name. The
  SGM527 authorization block (ERR,16) is commented out and not enforced.
- CHKCRU (when not multi): if no course unit, name = "blank = all". If a unit
  is given, chain SGMCCUL1; if not found show ERR,2 "Course unit does not
  exist." and lock. If found, display the unit description and chain SGMCCT
  on the course code; the found path drives ERR,17 (see 23.4).

### 3.4 As-At date and schedule validation

- As-At date: required (zero -> ERR,9). Converted DMY->YMD (DAT507). Validated
  as a real date (SGM525 -> ERR,10) and within supported year range (DAT506).
- Run at Date/Time: if both zero, skip. If only one entered, ERR,5 (date) or
  ERR,7 (time). Otherwise validate the date (DAT505 century, IDATE validity ->
  ERR,5; DAT506 year -> ERRMSG; must not be before current date -> ERR,6) and
  the time (must not be zero when a date is present -> ERR,7; range
  000000-235959, minutes<=59, seconds<=59 -> ERR,8; if same day, must not be
  before current time -> ERR,8).

### 3.5 Accept and submit (WRTDTA + SST985CL)

- Cmd 07 triggers WRTDTA: if a single school was chosen, chain WRKDLC and, if
  the member exists, write the school row; if none, MTRNUM='N'. If a single
  course unit was chosen, chain SGMCCUL1 to get the unit number and write a
  WRKDPT row (unit number with zeroed department/sub-department/class fields);
  if none, MCRSEU='N'. CANCOD set to ACCEPT.
- Controller reads job queue (option 9322), converts As-At to text, and submits
  SST986JQ scheduled (if a run-at date/time) or immediately.

### 3.6 Batch build and report (SST986JQ + SST986)

- SST986JQ sets up work files, calls SST987 to build WRKSSN, reorders WRKSSN
  via OPNQRYF, calls SST986 to write WORKFILE, exports CSV and message file,
  and emails via SMLFTPC1. See section 2.3 and 2.4.

---

## 4. Logical Application Structure

```
SST985CL (controller)
  |
  |-- MBRGET / ADDMBR / OVRDBF        (work-file member setup)
  |-- SST985 (selection screen RPG)
  |     |-- SST632  (multi-school)
  |     |-- SST633  (multi-course-unit)
  |     |-- SGM525  (date validity)
  |     |-- DAT505 / IDATE / DAT506 / DATCHG / DAT507 / DAT508 / DATGET
  |     |-- SGM527  (authorization -- commented out)
  |
  |-- MENU16  (job queue lookup, option 9322)
  |-- SBMJOB -> SST986JQ (background job)
  |     |-- SST987  (student-active list build)  [NOT STAGED]
  |     |-- OPNQRYF (reorder WRKSSN)
  |     |-- SST986  (detail + fee/GST writer)
  |     |     |-- SSTMSX / TBLSTR / SGMCCU / SSTMTML1 / SGMCLS / SGMCUF
  |     |     |-- GETGST  (GST rate, MMSRC)
  |     |-- DEV567 / DEV584 / DEV568  (export + email setup)
  |     |-- CPYTOIMPF (message + CSV to IFS)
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

1. User opens the Act Student Cls & Initial Cls Download screen. The As-At date
   is pre-filled with today.
2. User optionally selects a single school (validated for existence) or invokes
   the multi-school screen; and a single course unit (validated) or the
   multi-course-unit screen.
3. User confirms or edits the As-At date and optionally a Run at Date/Time.
4. On Cmd 07 (Accept) the single selections are written to the work files and
   control returns to the controller.
5. The controller looks up the job queue and submits one background job,
   either now or at the scheduled time, then shows a job-submitted message.
6. In the background job: work files are allocated; SST987 builds the
   student-active list; the list is reordered; SST986 writes one detail row per
   student (As-At class, initial class, As-At fee, GST).
7. The CSV and message file are exported to IFS and emailed to the configured
   targets. All temporary members and overrides are removed.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open selection screen] --> B[Select school or multi-school]
    B --> C[Select course unit or multi-course-unit]
    C --> D[Enter As-At date and optional run-at]
    D --> E{Validate school, unit, As-At, schedule}
    E -->|invalid| F[Show error and re-enter]
    F --> E
    E -->|valid| G{Cmd 01 Return?}
    G -->|yes| H[Cancel and remove work files]
    G -->|no, Cmd 07 Accept| I[Write selections to work files]
    I --> J[Look up job queue option 9322]
    J --> K{Run at date time present?}
    K -->|yes| L[Schedule background job]
    K -->|no| M[Submit background job now]
    L --> N[Background job builds student-active list]
    M --> N
    N --> O[Reorder student list via OPNQRYF]
    O --> P[SST986 writes detail rows with fee and GST]
    P --> Q[Export CSV and message file to IFS]
    Q --> R[Email via SMLFTPC1 to targets 200 and 214]
    R --> S[Cleanup members and overrides]
```

---

## 6. Decision Logic

| ID | Condition | Outcome | Source |
|---|---|---|---|
| D-01 | Cmd 01 pressed | CANCOD=CANCEL, return to controller (no job) | *INKA |
| D-02 | Cmd 02 and SST632 returns 'Y' | Multi-school: name "Multi-selected", *IN22 on | *INKB |
| D-03 | Cmd 02 and SST632 returns 'N' | Re-enable single school field, MTRNUM='N' | *INKB |
| D-04 | Cmd 04 and SST633 returns 'Y' | Multi-unit: name "Multi-selected", *IN24 on | *INKD |
| D-05 | Cmd 04 and SST633 returns 'N' | Re-enable single unit field, MCRSEU='N' | *INKD |
| D-06 | Single school not in TBLSTR | ERR,1, lock field | CHKSTR |
| D-07 | Single unit not in SGMCCUL1 | ERR,2, lock field | CHKCRU |
| D-08 | Unit found and course-code chain outcome | ERR,17 path (see 23.4) | CHKCRU |
| D-09 | As-At date zero | ERR,9, lock | date validation |
| D-10 | As-At not a valid date / out of year range | ERR,10 / DAT506 message | SGM525 / DAT506 |
| D-11 | Run-at date or time only | ERR,5 / ERR,7 | schedule validation |
| D-12 | Run-at date invalid / before today | ERR,5 / ERR,6 | IDATE / DATCHG |
| D-13 | Run-at time out of range or earlier today | ERR,8 | schedule validation |
| D-14 | Cmd 07 Accept | WRTDTA, CANCOD=ACCEPT | KG |
| D-15 | Controller sees ACCEPT | Submit SST986JQ (scheduled or now) | SST985CL |
| D-16 | Fee row found at student school | Use it for As-At fee | SST986 GETFEE |
| D-17 | Fee row not found at school | Retry at all-store (school=0) | SST986 GETFEE |
| D-18 | GST code invalid on As-At date | GST rate 0 | SST986 GETRAT |
| D-19 | CPF2817 on attachment path | Skip delivery, go to cleanup | SST986JQ MONMSG |

---

## 7. State Transitions

| From | Event | To |
|---|---|---|
| Screen open | User edits fields | Validating |
| Validating | Error raised | Screen open (field locked) |
| Validating | Cmd 01 | Cancelled (work files removed) |
| Validating | Cmd 07, valid | Accepted (selections written) |
| Accepted | No run-at | Job submitted immediately |
| Accepted | Run-at present | Job scheduled |
| Job running | SST987 done | Reordering list |
| Reordering | SST986 done | Exporting files |
| Exporting | SMLFTPC1 done | Cleanup |
| Any job state | CPF2817 | Cleanup (delivery skipped) |

---

## 8. Business Rules

### 8.1 Screen Inputs and Validation Rules

| No | Rule | Source basis |
|---|---|---|
| BR-01 | School is optional. If a single code is entered, it must exist in the school master (TBLSTR); otherwise "School code does not exist." (ERR,1). The authorization check (ERR,16) is commented out and not enforced. | CHKSTR |
| BR-02 | Course unit is optional. If entered, it must exist in the course unit reference (SGMCCUL1); otherwise "Course unit does not exist." (ERR,2). If found, a chain into the course code file (SGMCCT) is performed and the error path (ERR,17) is entered when a course code is found -- see O-05. | CHKCRU |
| BR-03 | The "Student Active As At" date (DD/MM/YYYY) is required; a zero/blank value is rejected. The ERR,9 text reads "Report month must not be blank !" -- wording/field mismatch, see O-02. | SST985.RPG |
| BR-04 | The As At date must be a valid calendar date (SGM525; ERR,10 text "Report month must be in YYYYMM format" -- mismatch) and within the supported year range (DAT506). | SST985.RPG |
| BR-05 | The As At date field is pre-filled with the current system date (DAT508) when the screen opens, and converted from DMY to YMD before submission. | INIT / validation |
| BR-06 | Cmd 02 (Multi School) opens the shared multi-school selection (SST632); Cmd 04 (Multi Course Unit) opens the shared multi-course-unit selection (SST633). If a selection is returned ("Y") the name field shows "Multi-selected" and the code field is write-protected; the multi selections are written to the school work file (WRKDLC) and course-unit work file (WRKDPT). | SST985.RPG Cmd 02/04 |
| BR-07 | Run at Date / Run at Time are optional. If either is entered, both must be entered (ERR,5 / ERR,7 pattern). The date must be valid, in a supported year, and not before the current date (ERR,5 / ERR,6). The time must be a valid HHMMSS value (ERR,8) -- minutes and seconds must be 59 or less, and if the Run at Date is today the time must not be earlier than the current time. | SST985.RPG schedule validation |
| BR-08 | Cmd 07 (Accept Selections) writes a single selected school to WRKDLC and a single selected course unit (unit number row with department, sub-department and class fields zeroed) to WRKDPT, then returns to the controller with ACCEPT. Multi selections are already in the work files. | WRTDTA |
| BR-09 | Cmd 01 (Return) cancels: the controller removes the WRKDLC and WRKDPT work-file members and submits no batch job. | SST985CL |

### 8.2 Batch Processing Rules (SST985CL / SST986JQ / SST986)

| No | Rule | Source basis |
|---|---|---|
| BR-10 | On accept, the controller obtains a unique work-file member (MBRGET), queries menu option 9322 (MENU16) for the background job queue name, and submits one background job (SST986JQ) with the As At date, multi-school flag, multi-course-unit flag and member ID. If a Run at Date/Time was entered the job is scheduled (SCDDATE/SCDTIME); otherwise it is submitted immediately. A job-submitted message is displayed via MSGJOBQ. | SST985CL |
| BR-11 | The background job creates its own work-file members (SGPOST1 message file, WORKFILE output, WRKSSN student-active list opened as share) and overrides all of them plus the WRKDPT/WRKDLC selection files to the run's member. | SST986JQ |
| BR-12 | SST987 (called with the multi flags and the As At date) builds the student-active list (WRKSSN). SST987 source was not found in any searched library; its selection rules are: Unable to determine from source code. | SST986JQ |
| BR-13 | The student-active list is re-opened with OPNQRYF, ordered by student number, class day, SSNTX2 and SSNTX1, before the report program reads it. | SST986JQ |
| BR-14 | SST986 reads each student row and outputs, per student: student number and name (student master SSTMSX), school short name (TBLSTR), As-At class number, course unit and unit description (SGMCCU), class start/end dates; then the initial class block from the student initial class record (SSTMTML1) and the class master (SGMCLS): initial school, initial class number, initial course unit and description, initial class start/end dates. | SST986 GETDTA |
| BR-15 | The As-At course fee is looked up in the course unit fee table (SGMCUF) by course unit + school + class day, taking the record whose effective-from/effective-to window covers the As At date; if none exists for the student's school the lookup is retried at the all-store level (school = zero). Fee = tuition + faculty + miscellaneous + assistant fees. | SST986 GETFEE |
| BR-16 | Mid-month proration (fee halved when the class started or ended mid-month) and the discount computation (SST609 call) exist only as commented-out code; the run therefore writes the full As-At fee with a zero discount amount. | SST986 GETFEE |
| BR-17 | The GST rate is obtained from the GST code stored in OPTIONS (key 7503) via GETGST, effective as of the As At date (not the system date). GST amount = (fee - discount) x rate / 100; if the code is not valid the rate is 0. | SST986 GETRAT / GETFEE |
| BR-18 | Output layout: a title row ("Active Student Class and initial Class Details As At DD/MM/YYYY"), a column header row, then one detail row per student (512-column fixed record) in the WORKFILE; the message file is written to SGPOST1 with CRLF line endings and the CSV with PC-ASCII, LF line endings. | SST986 O specs / SST986JQ CPYTOIMPF |
| BR-19 | Delivery: DEV567 prepares the CSV export, DEV568 resolves the message and attachment file names (options 36/37), DEV584 sets up the email parameters (values passed are blank -- see O-07), and SMLFTPC1 transfers the message file and CSV attachment to the mail and attachment targets configured in menu options 200 and 214. | SST986JQ |
| BR-20 | If the attachment file path is unavailable (CPF2817) the job skips delivery and goes straight to cleanup. Cleanup removes all overrides and the SGPOST1, WORKFILE, WRKSSN, WRKDPT and WRKDLC work-file members. | SST986JQ MONMSG / END |

### 8.3 Output

- Email with a message file (SGPOST1 export) and a CSV attachment: one row per
  active student -- Student#, Student Name, School, Class#, Course Unit,
  Description, Start Date, End Date, Initial School, Initial Class#, Course
  Unit, Description, Init Class Str Date, Init Class End Date, As at Mth Course
  Fee, As at Mth GST Amt -- prefixed by a title row and a column header row.

---

## 9. User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

### US-001 | Pick Schools and Course Units for the Extract

**As a** student administration user,
**I want to** restrict the active-student extract to specific schools and
specific course units (or select many at once),
**so that** the extract only covers the part of the business I am responsible
for.

**Acceptance criteria**
- I can enter one school code; if the code does not exist I am told the school
  code does not exist and the entry is not accepted.
- I can pick several schools in one multi-select screen and the selection is
  confirmed on the main screen.
- I can enter one course unit; if the unit does not exist I am told the course
  unit does not exist and the entry is not accepted.
- I can pick several course units in one multi-select screen.
- If I enter nothing, the run covers the default scope (all).
- Pressing Return (Cmd 01) leaves the screen without submitting a run and
  removes my temporary selection data.

### US-002 | Pick the As-At Date

**As a** student administration user,
**I want to** choose the date the extract is taken "as at",
**so that** the extract lists the students and classes that were active on the
exact date I am reviewing, rather than on a calendar-month basis.

**Acceptance criteria**
- The As-At date field is pre-filled with today's date when the screen opens.
- The As-At date is required; a blank value is rejected with an error message.
- An invalid date or a date in an unsupported year range is rejected with an
  error message.
- The extract is date-based (DD/MM/YYYY); there is no report-month or From/To
  range selection.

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

### US-004 | Receive the Active-Student Extract by Email

**As a** student administration user,
**I want to** receive the active-student result as a CSV attachment by email,
**so that** I can analyse it in my own spreadsheet tools.

**Acceptance criteria**
- The background run builds the list of students active as at the chosen date,
  within my school / course-unit scope.
- Each student row shows the student number and name, the school, the As-At
  class number, course unit and description, and the class start and end dates.
- Each student row also shows the initial class block: initial school, initial
  class number, initial course unit and description, and the initial class
  start and end dates.
- Each student row shows the As-At course fee (tuition, faculty, miscellaneous
  and assistant components combined, looked up as at the chosen date) and the
  GST amount computed with the GST rate effective on that date.
- Students are listed in a stable order (student number first).
- The result is emailed as a CSV file plus a message file to the configured
  mail target.
- If the email attachment cannot be prepared, the run finishes without
  delivering the email and leaves no temporary files behind.

---

## 9A. Embedded ERD (Business View)

> **Module:** Act Student Cls & Initial Cls Download (SST985CL / SST985 / SST986JQ / SST986)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | STRNUM | Validate selected school; supply school short name |
| Course Unit Reference | SGMCCUL1 | SGUNUM | Validate selected course unit; supply unit description |
| Course Code Reference | SGMCCT | SGCNUM | Existence check under the selected course unit (ERR,17 path) |
| Selected Schools (work) | WRKDLC | WSTORE | Multi-selected / single school list |
| Selected Course Units (work) | WRKDPT | ASNUM | Multi-selected / single course-unit list |
| Student-Active List (work) | WRKSSN | (member) | Students active as at the date, built by SST987 (source not found) |
| Student Master | SSTMSX | SSNSNM | Student name per student row |
| Student Initial Class | SSTMTML1 | SSNSNM | Initial class number / dates per student |
| Class Master | SGMCLS | SSMCCL | Initial class school and course unit |
| Course Unit | SGMCCU | SGUNUM | Unit name and description for As-At and initial classes |
| Course Unit Fee | SGMCUF | (unit, school, day) | As-At fee lookup by effective window |
| Options Table | OPTIONS | key 7503 | GST code source for the rate lookup |
| Report Output (work) | WORKFILE | (member) | Final CSV detail rows (512 columns) |
| Message File (work) | SGPOST1 | (member) | Message file exported for the email |
| User Preference | MENUPRF | USERID | Resolve logged-in user to internal user number |
| System Control | MENUCTL | (chained on key 1) | Screen header text |

### 9A.2 Entity Definitions

- **SCHOOL_MASTER** (TBLSTR): One row per school/store. Validated when a single
  school is typed (existence check only); read to supply the school short name
  on each detail row.
- **COURSE_UNIT** (SGMCCUL1): One row per course unit. Validated when a single
  unit is typed; also read in SST986 to supply unit name/description.
- **COURSE_CODE** (SGMCCT): One row per course code under a unit. Chained in
  CHKCRU; the found/not-found outcome drives the ERR,17 path.
- **SELECTED_SCHOOLS / SELECTED_COURSE_UNITS** (WRKDLC / WRKDPT): Multi-member
  work files holding the user's current selection (or "blank = all").
- **STUDENT_ACTIVE_LIST** (WRKSSN): The per-run list of students active as at
  the chosen date within the scope. Built by SST987 (source not found); fields
  observed in use: student number, student name, school, class number, course
  unit, class day, class start/end dates, sort fields SSNTX1/SSNTX2.
- **STUDENT_MASTER** (SSTMSX): One row per student; supplies the student name.
- **STUDENT_INITIAL_CLASS** (SSTMTML1): One row per student carrying the
  initial (first) class number and the initial class start/end dates.
- **CLASS_MASTER** (SGMCLS): One row per class; supplies the initial class's
  school and course unit.
- **COURSE_UNIT_FEE** (SGMCUF): Fee rows per course unit, school and class day
  with an effective-from/effective-to window and the four fee components
  (tuition, faculty, miscellaneous, assistant). Looked up with the As-At date.
- **OPTIONS_FILE** (OPTIONS): Option key 7503 holds the GST code; GETGST
  resolves the rate effective as at the chosen date.
- **REPORT_OUTPUT** (WORKFILE): 512-column fixed detail rows written by SST986
  (title row, header row, one row per student).
- **MESSAGE_FILE** (SGPOST1): The message file exported for the email.
- **USER_PREFERENCE** (MENUPRF): Resolves the logged-in user ID to the internal
  user number (currently used only by the commented-out authority check).
- **SYSTEM_CONTROL** (MENUCTL): Screen header text.

### 9A.3 Relationship Descriptions

- A school **has** active students as at a date (STUDENT_ACTIVE_LIST.school
  number references SCHOOL_MASTER).
- A course unit is **assigned to** a student's As-At class row.
- A course unit **has** course codes (COURSE_CODE); the check under a selected
  unit drives the ERR,17 error path.
- The user **selects** schools and course units into the two multi-member work
  files; blank means the default (all) scope.
- A student **has** an initial class record (STUDENT_INITIAL_CLASS) that
  **references** a class (CLASS_MASTER) for its school and course unit.
- The student-active list **writes** one REPORT_OUTPUT row per student.
- A course unit fee row **supplies** the As-At fee when its effective window
  covers the As-At date (school-specific row first, then all-store row).
- The options file **supplies** the GST rate used on the fee.

### 9A.4 Key Design Notes

- The module is a selection-and-schedule front end for a date-based batch
  extraction. No permanent master file is written; all intermediates are
  multi-member work files created and zapped within one run.
- The scope is date-based (As-At DD/MM/YYYY) rather than month-based, which
  distinguishes this module from the S531/S532 extract family.
- "Blank = all" is the default scope for both school and course unit.
- Fee and GST are computed as at the chosen date, not the system date.
- The student-active list (WRKSSN) is the single coupling point between the
  unstaged selection program (SST987) and the staged report program (SST986).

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
    COURSE_UNIT {
        int unit_number PK
        string unit_description
    }
    COURSE_CODE {
        int course_code PK
        int unit_number FK
    }
    SELECTED_SCHOOLS {
        int school_number
    }
    SELECTED_COURSE_UNITS {
        int unit_number
    }
    STUDENT_ACTIVE_LIST {
        int student_number
        string student_name
        int school_number FK
        int class_number
        int course_unit FK
        int class_start_date
        int class_end_date
    }
    STUDENT_MASTER {
        int student_number PK
        string student_name
    }
    STUDENT_INITIAL_CLASS {
        int student_number PK
        int initial_class_number FK
        int initial_start_date
        int initial_end_date
    }
    CLASS_MASTER {
        int class_number PK
        int school_number FK
        int course_unit FK
    }
    COURSE_UNIT_FEE {
        int unit_number FK
        int school_number
        int class_day
        int effective_from
        int effective_to
        int tuition_fee
        int faculty_fee
        int miscellaneous_fee
        int assistant_fee
    }
    OPTIONS_FILE {
        int option_key PK
        string gst_code
    }
    REPORT_OUTPUT {
        int student_number
        int class_number
        int initial_class_number
        int as_at_fee
        int as_at_gst
    }

    SCHOOL_MASTER ||--o{ STUDENT_ACTIVE_LIST : "has active students as at date"
    COURSE_UNIT ||--o{ STUDENT_ACTIVE_LIST : "assigned to"
    SCHOOL_MASTER ||--o{ SELECTED_SCHOOLS : "user selects"
    COURSE_UNIT ||--o{ SELECTED_COURSE_UNITS : "user selects"
    COURSE_UNIT ||--o{ COURSE_CODE : "has course codes"
    STUDENT_MASTER ||--o| STUDENT_INITIAL_CLASS : "has initial class record"
    STUDENT_MASTER ||--o{ STUDENT_ACTIVE_LIST : "listed by batch (SST987 not staged)"
    CLASS_MASTER ||--o| STUDENT_INITIAL_CLASS : "referenced as initial class"
    COURSE_UNIT ||--o{ COURSE_UNIT_FEE : "has fee by school and day"
    STUDENT_ACTIVE_LIST ||--o{ REPORT_OUTPUT : "writes detail row"
    COURSE_UNIT_FEE ||--o| REPORT_OUTPUT : "supplies as-at fee"
    OPTIONS_FILE ||--o| REPORT_OUTPUT : "supplies GST rate"
```

---

## 10. Validation Rules

| Field | Rule | Error |
|---|---|---|
| School (single) | Must exist in TBLSTR | ERR,1 |
| Course unit (single) | Must exist in SGMCCUL1 | ERR,2 |
| Course code under unit | Chain outcome gates error path | ERR,17 |
| Student Active As At | Required (not zero) | ERR,9 |
| Student Active As At | Valid date (SGM525) | ERR,10 |
| Student Active As At | Within supported year (DAT506) | DAT506 message |
| Run at Date | Both or neither with time | ERR,5 / ERR,7 |
| Run at Date | Valid date (IDATE), supported year (DAT506) | ERR,5 / ERRMSG |
| Run at Date | Not before current date | ERR,6 |
| Run at Time | Range 000000-235959, min<=59, sec<=59 | ERR,8 |
| Run at Time | If today, not before current time | ERR,8 |

---

## 11. Business Objects

| Business Object | Carried By | Description |
|---|---|---|
| Selected school(s) | WRKDLC | Single or multi-school scope |
| Selected course unit(s) | WRKDPT | Single or multi-unit scope |
| As-At date | WRPASD (YMD) | The "as at" reference date |
| Run-at schedule | WRUNDT / WRUNTM | Optional schedule |
| Student-active list | WRKSSN | Per-run student rows (built by SST987) |
| As-At class record | WRKSSN row | Class/unit/school/dates for the student |
| Initial class record | SSTMTML1 + SGMCLS | First class block per student |
| As-At fee | SGMCUF + computation | Combined fee components |
| As-At GST | GETGST + fee | GST amount on the fee |
| Report row | WORKFILE | Final detail row per student |

---

## 12. Database Analysis

### 12.1 Reference and Work Files

| File | Type | Access | Used By | Purpose |
|---|---|---|---|---|
| TBLSTR | Disk (ref) | CHAIN / READ | SST985, SST986 | School master; short name |
| SGMCCUL1 | Disk (ref) | CHAIN | SST985 | Course unit validation |
| SGMCCT | Disk (ref) | CHAIN | SST985 | Course code under unit |
| SGMCCU | Disk (ref) | CHAIN | SST986 | Unit name/description |
| SSTMSX | Disk (ref) | CHAIN | SST986 | Student name |
| SSTMTML1 | Disk (ref) | CHAIN | SST986 | Student initial class |
| SGMCLS | Disk (ref) | CHAIN | SST986 | Initial class school/unit |
| SGMCUF | Disk (ref) | SETLL/READE | SST986 | As-At fee lookup |
| OPTIONS | Disk (ref) | CHAIN | SST986 | GST code (key 7503) |
| MENUCTL | Disk (ref) | CHAIN | SST985, SST986 | Header text |
| MENUPRF | Disk (ref) | CHAIN | SST985 | User resolution |
| WRKDLC | Work (A) | CHAIN/WRITE | SST985, CL | Selected schools |
| WRKDPT | Work (A) | CHAIN/WRITE | SST985, CL | Selected course units |
| WRKSSN | Work | READ | SST986JQ, SST986 | Student-active list |
| WORKFILE | Work (O) | WRITE | SST986, CL | Report detail rows |
| SGPOST1 | Work | WRITE/COPY | SST986JQ | Message file |

---

## 13. Data Flow

```
User input (school, unit, As-At, run-at)
   |
   v
SST985 --validate--> WRKDLC (schools) + WRKDPT (units) + WRPASD (as-at)
   |
   v
SST985CL --submit--> SST986JQ (as-at, flags, member)
   |
   v
SST987 --> WRKSSN (student-active list)
   |
   v
OPNQRYF (reorder) --> SST986
   |
   v
SST986 joins SSTMSX, TBLSTR, SGMCCU, SSTMTML1, SGMCLS, SGMCUF, OPTIONS
   |
   v
WORKFILE (detail rows) + SGPOST1 (message)
   |
   v
CPYTOIMPF --> IFS (message file + CSV) --> SMLFTPC1 --> email
```

---

## 14. User Interface Analysis

### 14.1 Screen 1 -- Selection (SCRN1)

| Position | Field | I/O | Description |
|---|---|---|---|
| 1,20 | CTLCTR | O | Screen control |
| 1,71 | SCDATE | O | System date (DD/MM/YYYY) |
| 2,20 | (literal) | -- | "Act Student Cls & Initial Cls Download" |
| 2,71 | TIME | O | Current time |
| 4,26 | WTRNUM | B | School number (input) |
| 4,31 | WTRNAM | O | School name / "Multi-selected" |
| 6,26 | WGUSNM | B | Course unit number (input) |
| 6,36 | WGUDSC | O | Course unit description |
| 8,26 | VRPASD | B | Student Active As At (DD/MM/YYYY) |
| 11,3 | (literal) | -- | "Note: Receive Data in CSV format thru email" |
| 17,23 | WWRUND | B | Run at Date (DD/MM/YYYY) |
| 18,23 | WRUNTM | B | Run at Time (HH:MM:SS) |
| 21,10 | ERROR | O | Error message line (red) |
| 22,2 | CTLSCR | O | Screen control |

Command keys: 01 Return (cancel), 02 Multi School, 04 Multi Course Unit,
07 Accept Selections.

---

## 15. Reports

- Single CSV report: "Active Student Class and initial Class Details As At
  DD/MM/YYYY". One row per active student with As-At class, initial class,
  As-At course fee and As-At GST amount. Delivered by email with a message
  file. No on-screen or spooled report is produced by the staged programs.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Purpose |
|---|---|---|
| SST985CL | MBRGET | Unique work-file member |
| SST985CL | ADDMBR | Create WRKDPT/WRKDLC members |
| SST985CL | SST985 | Selection screen |
| SST985CL | MENU16 | Job queue lookup (9322) |
| SST985CL | MSGJOBQ | Submission message |
| SST985CL | ZAPMBR | Cleanup |
| SST985 | SST632 | Multi-school selection |
| SST985 | SST633 | Multi-course-unit selection |
| SST985 | SGM525 | Date validity |
| SST985 | DAT505 / IDATE / DAT506 / DATCHG / DAT507 / DAT508 / DATGET | Date handling |
| SST985 | SGM527 | Authorization (commented out) |
| SST986JQ | ADDMBR / OVRDBF | Work-file setup |
| SST986JQ | SST987 | Student-active list build (not staged) |
| SST986JQ | OPNQRYF | Reorder WRKSSN |
| SST986JQ | SST986 | Detail + fee/GST writer |
| SST986JQ | DEV567 / DEV584 / DEV568 | Export + email setup |
| SST986JQ | CPYTOIMPF | IFS export |
| SST986JQ | MENU55 | Mail/attachment targets (200/214) |
| SST986JQ | SMLFTPC1 | FTP delivery |
| SST986 | GETGST | GST rate |

### 16.2 Display Files

| Display File | Record | Used By |
|---|---|---|
| SST985FM | SCRN1 | SST985 |

---

## 17. Error Handling

- Screen: field-level validation with specific ERR messages and field locking
  (DSPATR RI/PC); the error line (21,10) displays the message.
- Controller: CANCEL returns remove work-file members; no job is submitted.
- Job: CPF2817 (attachment path unavailable) is monitored and skips delivery;
  cleanup (DLTOVR + ZAPMBR) runs on all exit paths.
- Fee/GST: missing fee row at school falls back to all-store; invalid GST code
  yields rate 0.

---

## 18. Security

- No in-module SGM580 call. Access is menu + IBM i object authority.
- The school-authorization check (SGM527, ERR,16) is commented out; only
  school existence is enforced.
- User resolution (MENUPRF) feeds only the commented-out authority path.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CL[SST985CL] --> MBR[MBRGET]
    CL --> ADD1[ADDMBR]
    CL --> S985[SST985]
    CL --> M16[MENU16]
    CL --> MSG[MSGJOBQ]
    CL --> ZAP1[ZAPMBR]
    S985 --> S632[SST632]
    S985 --> S633[SST633]
    S985 --> D525[SGM525]
    S985 --> D507[DAT505/IDATE/DAT506/DATCHG/DAT507/DAT508/DATGET]
    CL --> JQ[SST986JQ]
    JQ --> S987[SST987 not staged]
    JQ --> S986[SST986]
    JQ --> D567[DEV567/DEV584/DEV568]
    JQ --> M55[MENU55]
    JQ --> FTP[SMLFTPC1]
    JQ --> ZAP2[ZAPMBR]
    S986 --> GST[GETGST]
```

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    U[User] --> SCR[SST985 Screen]
    SCR --> W1[WRKDLC schools]
    SCR --> W2[WRKDPT units]
    SCR --> CTRL[SST985CL]
    CTRL --> JOBQ[Job Queue 9322]
    JOBQ --> BG[SST986JQ]
    BG --> SEL[SST987 selection]
    SEL --> LIST[WRKSSN]
    BG --> RPT[SST986 report]
    RPT --> OUT[WORKFILE + SGPOST1]
    OUT --> MAIL[SMLFTPC1 email]
```

---

## 21. Logical Architecture

- Interactive layer: SST985 (selection + validation) driven by SST985CL.
- Scheduling layer: MENU16 job-queue lookup; SBMJOB immediate or scheduled.
- Batch layer: SST986JQ orchestrates selection (SST987), report (SST986),
  export (DEV567/568/584, CPYTOIMPF) and delivery (SMLFTPC1).
- Data layer: reference files (TBLSTR, SGMCCUL1, SGMCCT, SGMCCU, SSTMSX,
  SSTMTML1, SGMCLS, SGMCUF, OPTIONS, MENUCTL, MENUPRF) and multi-member work
  files (WRKDLC, WRKDPT, WRKSSN, WORKFILE, SGPOST1).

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

- SST985 is medium complexity with well-separated subroutines (INIT, CHKSTR,
  CHKCRU, WRTDTA) and indicator-driven field locking.
- SST986 is medium complexity (GETDTA, INTDTL, GETRAT, GETFEE) with nested
  loops over the student-active list and its initial-class chain.

### 23.2 Notable Patterns

- Multi-member work-file pattern (MBRGET/ADDMBR/OVRDBF + ZAPMBR) for per-run
  isolation.
- "Blank = all" default scoping for school and course unit.
- As-At date semantics: fee and GST are both evaluated on the chosen date, not
  the system date.
- OPNQRYF reordering of the built list before report read for stable output.

### 23.3 Missing Documentation

- SST987 (student-active list build) source is not available; its rules are
  undocumented here (Unable to determine from source code).
- DEV567/DEV568/DEV584 and SMLFTPC1 are shared utilities not staged; internals
  out of scope.
- MBRGET/ADDMBR/ZAPMBR source not found in searched libraries.

### 23.4 Commented-out / removed code

- CHKSTR: the SGM527 school-authorization block and ERR,16 handling are
  commented out (29022 marker); only school existence is enforced.
- GETFEE: half-month proration blocks (fee halved for mid-month start/end) and
  the SST609 discount call are commented out; only the full As-At fee and GST
  are produced (matches the 150322 change note).
- CHKCRU: the course-code chain (SGMCCT) enters the ERR,17 error path when a
  course code IS found for the unit and clears the lock when it is not found;
  the condition/message relationship is not clear from source and is documented
  as observed.
- SST985CL: the scheduled-path MSGJOBQ call has no PARM (immediate path passes
  'SST986JQ  '); the submission confirmation may not display for scheduled runs.
- SST986JQ: &TITLE, &EMAIL, &MSGTX1 and &MSGTX2 are never assigned; blank
  values are passed to SST986 and DEV584.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role |
|---|---|
| TBLSTR | School master |
| SGMCCUL1 | Course unit reference |
| SGMCCT | Course code reference |
| SGMCCU | Course unit (name/description) |
| SSTMSX | Student master |
| SSTMTML1 | Student initial class |
| SGMCLS | Class master |
| SGMCUF | Course unit fee |
| OPTIONS | Option table (GST code) |
| MENUCTL | System control |
| MENUPRF | User preference |
| WRKDLC | Selected schools (work) |
| WRKDPT | Selected course units (work) |
| WRKSSN | Student-active list (work) |
| WORKFILE | Report output (work) |
| SGPOST1 | Message file (work) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| SST985CL / SST985 / SST985FM | Screen and wrapper | Available |
| SST986JQ | Background job driver | Available |
| SST986 | Student detail + fee/GST writer | Available |
| SST987 | Student-active list build (batch) | Not found |
| SST632 / SST633 | Multi-school / multi-course-unit selection | Available |
| SGM525 / SGM527 | Date validity / school authorization (commented out) | Available |
| DATE10, DAT505, DAT506, DAT507, DAT508, DATCHG, DATGET, IDATE | Date handling | Available |
| GETGST | GST rate lookup | Available (MMSRC) |
| MENU16, MENU55, MSGJOBQ | Menu/option lookups, job message | Available |
| MBRGET, ADDMBR, ZAPMBR | Work-file member management | Not found |
| DEV567, DEV568, DEV584 | Output path / email setup | Not found |
| SMLFTPC1 | FTP file transfer to email server | Not found |
| SST609 | Discount lookup (commented out) | Unable to determine from source code |

### A.3 Display Files

| Display File | Used By |
|---|---|
| SST985FM | SST985 |

### A.4 Printer Files

None.

### A.5 Summary

- 5 staged source files (SST985CL, SST985, SST985FM, SST986JQ, SST986).
- 1 referenced batch program not found (SST987).
- Shared utilities (MBRGET/ADDMBR/ZAPMBR, DEV567/568/584, SMLFTPC1, GETGST,
  menu programs) are environment/CTLSRC/MMSRC utilities.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Path |
|---|---|
| SST985CL.CLP | 01_SOURCE_FILE/SST985_Act_Student_Exist_Init_Cls_DwnLoad/SST985CL.CLP |
| SST985.RPG | 01_SOURCE_FILE/SST985_Act_Student_Exist_Init_Cls_DwnLoad/SST985.RPG |
| SST985FM.DSPF | 01_SOURCE_FILE/SST985_Act_Student_Exist_Init_Cls_DwnLoad/SST985FM.DSPF |
| SST986JQ.CLP | 01_SOURCE_FILE/SST985_Act_Student_Exist_Init_Cls_DwnLoad/SST986JQ.CLP |
| SST986.RPG | 01_SOURCE_FILE/SST985_Act_Student_Exist_Init_Cls_DwnLoad/SST986.RPG |

(No source text is reproduced; the staged files above are authoritative.)

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View standard; Markdown only; full embedded BR/US/ERD |

---

## Appendix D: Program Call Matrix

### SST985CL.CLP

| Calls | Called With |
|---|---|
| MBRGET | member id |
| ADDMBR | WRKDPT, WRKDLC + member |
| SST985 | flags, As-At, run-at, cancel code |
| MENU16 | option 9322 -> job queue |
| SBMJOB | CALL SST986JQ (scheduled or now) |
| MSGJOBQ | 'SST986JQ' (immediate path only) |
| ZAPMBR | WRKDLC, WRKDPT |

### SST985.RPG

| Calls | Called With |
|---|---|
| SST632 | multi-school flag |
| SST633 | multi-course-unit flag |
| SGM525 | As-At date validity |
| DAT505 | run-at century |
| IDATE | run-at date validity |
| DAT506 | As-At / run-at year range |
| DATCHG | format conversion |
| DAT507 | DMY->YMD |
| DAT508 / DATGET | system date |
| SGM527 | school authorization (commented out) |

### SST986JQ.CLP

| Calls | Called With |
|---|---|
| ADDMBR | SGPOST1, WORKFILE, WRKSSN + member |
| OVRDBF | SGPOST1, WORKFILE, WRKSSN, WRKDPT, WRKDLC |
| SST987 | multi flags, As-At (numeric) |
| OPNQRYF | reorder WRKSSN |
| SST986 | As-At, title (blank) |
| DEV567 | CSV export setup |
| DEV584 | email setup (blank params) |
| DEV568 | message name (36) / CSV name (37) |
| CPYTOIMPF | message + CSV to IFS |
| MENU55 | options 200 / 214 |
| SMLFTPC1 | message + attachment delivery |
| ZAPMBR | cleanup |

### SST986.RPG

| Calls | Called With |
|---|---|
| GETGST | GST code, century, As-At date |

# SST100 -- Extract TRM Students With Exit Rsn
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** 1 -- Music School Administration | **Module:** Student (Terminated Data)
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400
> **Generated:** December 2026

---

## Diagram Files

The following diagrams are provided in this document as Mermaid source blocks plus
placeholders showing exactly where the rendered image should be inserted. Images are to be
created separately.

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5 |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 16 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 15 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 9A |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [Business Rules](#7-business-rules)
8. [Business Rules -- Full Embedded Reference](#8-business-rules---full-embedded-reference)
9. [User Stories -- Full Embedded Reference](#9-user-stories---full-embedded-reference)
9A. [Embedded ERD -- Business View](#9a-embedded-erd---business-view)
10. [Validation Rules](#10-validation-rules)
11. [Database Analysis](#11-database-analysis)
12. [Data Flow](#12-data-flow)
13. [User Interface Analysis](#13-user-interface-analysis)
14. [Error Handling and Security](#14-error-handling-and-security)
15. [Program Call Hierarchy](#15-program-call-hierarchy)
16. [Component Dependency Diagram](#16-component-dependency-diagram)
17. [Technical Observations](#17-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)

---

## 1. Executive Summary

SST100CL/SST100/SST101JQ is the Extract TRM Students With Exit Rsn module for the Yamaha
Music (Asia) AS/400 School Administration System. It is a selection-and-schedule front
end for a batch extraction. The interactive program (SST100) presents a single screen
(SCRN1) where the user selects the school(s), course code(s), exit reason(s), and a
termination month window (From month and To month, maximum 12 months). The user may
schedule the run at a future date and time, or submit it immediately.

After validation, the CL controller (SST100CL) writes the selections to three multi-member
work files (WRKDLC = schools, WRKDPT = courses, WRKDBS = exit reasons), resolves the batch
job queue from system option 9322, and submits the batch job (SST101JQ). SST101JQ builds
the school/class overlap list (SST101), then calls SST102, SST103 and SST104 to build and
deliver the terminated-student report by email (CSV). The four report-building programs
SST102/SST103/SST104 and the multi exit-reason selector SGM713 were **not found** in any
searched source library; their internal behaviour is Unable to determine from source code.

There is no in-module SGM580 program authority check. Access is enforced by the calling
menu and IBM i object authority, with an additional per-school authorization check (SGM527)
applied to single-school entry and to the "all schools" expansion.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SST100CL | CLP | 86 | BIBASSRC/SCSRC | CL controller -- launch SST100, submit SST101JQ |
| SST100 | RPG OPM | 559 | BIBASSRC/SCSRC | Selection and validation screen |
| SST100FM | DDS DSPF | 118 | BIBASSRC/SCSRC | Display file (SCRN1 selection) |
| SST101 | RPG OPM | 155 | BIBASSRC/SCSRC | Batch build of school/class overlap list (WRKDBT) |
| SST101JQ | CLP | 156 | BIBASSRC/SCSRC | Batch driver -- calls SST101, SST102, SST103, SST104 |
| SST102 | (batch) | (n/a) | -- | Exit-reason and month filter -- NOT FOUND |
| SST103 | (batch) | (n/a) | -- | Termination summary build -- NOT FOUND |
| SST104 | (batch) | (n/a) | -- | Final report body build -- NOT FOUND |
| SGM713 | (select) | (n/a) | -- | Multi exit-reason selection -- NOT FOUND |

### 1.2 Scope

This document covers the staged source members for the SST100 family (SST100CL, SST100,
SST100FM, SST101, SST101JQ) and the documented call tree. SST102/SST103/SST104/SGM713 are
referenced but were not found; their behaviour is marked "Unable to determine from source
code." Shared utilities (SST632, SST640, SGM527, MENU16, MENU55, MSGJOBQ, the date
utilities, and the work-file member utilities) are catalogued in Appendix A.

---

## 2. Program Overview

### 2.1 SST100CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SST100CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 86 |
| Purpose | Launch SST100 selection; on accept, resolve job queue from option 9322 and submit SST101JQ (immediately or at a schedule); notify via MSGJOBQ |
| Entry Parameters | None |
| Work Files | WRKDPT, WRKDLC, WRKDBS (ADDMBR / OVRDBF / ZAPMBR) |
| External Calls | SST100, MENU16, SBMJOB SST101JQ, MSGJOBQ, ADDMBR, ZAPMBR |
| Auth Check | None -- SST100CL does NOT call SGM580 or any school-user authority gate |

### 2.2 SST100 -- Selection RPG

| Attribute | Value |
|---|---|
| Program Name | SST100 |
| Program Type | RPG (OPM) |
| Lines | 559 |
| Files | SST100FM, TBLSTR, MENUCTL, MENUPRF, SGMCCTL1, SGMRSN, WRKDPT, WRKDLC, WRKDBS |
| Screen | SCRN1 (selection) |
| Commands | Cmd 01 Return, Cmd 02 Multi School (SST632), Cmd 03 Multi Exit Reason (SGM713), Cmd 04 Multi Course (SST640), Cmd 07 Accept |
| Purpose | Collect and validate the extraction scope and schedule; write selections to work files |

### 2.3 SST101 -- Batch List Builder

| Attribute | Value |
|---|---|
| Program Name | SST101 |
| Program Type | RPG (OPM) |
| Lines | 155 |
| Files | MENUPRF, TBLSTR, SGMBSE, SGMCCTL3, SGMCCU, SGMCLSL1, WRKDLC, WRKDPT, WRKDBT |
| Parameters | MTRNUM, MCRSCD, WFRYM, WTOYM |
| Purpose | Build the school/class overlap list (WRKDBT) for the termination window |
| Header Note | Header names a different program (SST973); body is consistent with this module (copy artifact) |

### 2.4 SST101JQ -- Batch Driver

| Attribute | Value |
|---|---|
| Program Name | SST101JQ |
| Program Type | CL (Control Language) |
| Lines | 156 |
| Work Files | WRKDBT, WRKSCN, WRKSST, WORKF999 (+ overrides for WRKDLC/WRKDPT) |
| Calls | SST101, SST102, SST103, SST104, DEV567, DEV568, DEV584, MENU55, SMLFTPC1 |
| Job Queue | Option 9322 |
| Purpose | Orchestrate the batch: build list, build report, produce CSV, deliver by email, cleanup |

---

## 3. Functional Specification

The user opens the Extract TRM Students With Exit Rsn screen and is presented with a
selection panel. The user may:

- Enter a single school code (validated for existence and authorization) or leave blank
  for all authorised schools.
- Open the multi-school selector (Cmd 02) to choose several schools at once.
- Enter a single course code (validated) or leave blank for all standard courses.
- Open the multi-course selector (Cmd 04) to choose several course codes by base.
- Enter an exit reason (validated) or open the multi exit-reason selector (Cmd 03).
- Enter a Termination Month From and To (YYYYMM), maximum 12-month span.
- Optionally enter a Run at Date and Run at Time to schedule the run; leaving both blank
  submits immediately.
- Accept the selections (Cmd 07) to submit the batch run, or Return (Cmd 01) to cancel.

On accept, the selections are written to the multi-member work files, the job queue is
resolved, and the batch job SST101JQ is submitted. A confirmation message is raised that
the batch job has been submitted.

---

## 4. Logical Application Structure

- **Interactive layer:** SST100CL -> SST100 (selection) + SST632/SST640/SGM713
  (multi-select helpers).
- **Validation layer (in SST100):** CHKSTR (school), CHKCSE (course), CHKRSN (exit
  reason), month-window validation, schedule validation, WRTDTA (write work files).
- **Batch layer:** SST101JQ -> SST101 (list build) -> SST102/SST103/SST104 (report build)
  -> DEV567/DEV568/DEV584 (output) -> SMLFTPC1 (delivery).
- **Shared utilities:** MENU16 (job queue), MSGJOBQ (notification), MENU55 (mail targets),
  date utilities, work-file member utilities (MBRGET/ADDMBR/ZAPMBR).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open SST100 screen] --> B[Enter school, course, exit reason, month window]
    B --> C{Multi-select needed}
    C -->|Yes| D[Cmd 02/03/04 selector]
    D --> B
    C -->|No| E[Cmd 07 Accept]
    E --> F{School valid and authorised}
    F -->|No| G[Show school error, re-entry]
    G --> B
    F -->|Yes| H{Course valid}
    H -->|No| I[Show course error, re-entry]
    I --> B
    H -->|Yes| J{Exit reason valid}
    J -->|No| K[Show exit reason error, re-entry]
    K --> B
    J -->|Yes| L{Month window valid, span 12 max}
    L -->|No| M[Show month error, re-entry]
    M --> B
    L -->|Yes| N{Schedule valid}
    N -->|No| O[Show schedule error, re-entry]
    O --> B
    N -->|Yes| P[Write selections to WRKDLC, WRKDPT, WRKDBS]
    P --> Q[Resolve job queue, option 9322]
    Q --> R{Run at date entered}
    R -->|Yes| S[SBMJOB SST101JQ scheduled]
    R -->|No| T[SBMJOB SST101JQ immediate]
    S --> U[MSGJOBQ notification]
    T --> U
    U --> V[Batch builds list, report, CSV, emails result]
    W[Cmd 01 Return] --> X[ZAP work file members, no job]
```

---

## 6. Decision Logic

- **School:** blank -> all authorised schools; entered -> must exist (TBLSTR) and be
  authorised (SGM527); multi -> SST632 result.
- **Course:** blank -> all standard courses (base expansion, major flag non-zero);
  entered -> must exist (SGMCCTL1); multi -> SST640 result.
- **Exit reason:** blank -> all; entered -> must exist (SGMRSN); multi -> SGM713 result
  (not found).
- **Month window:** From and To required; both YYYYMM; To minus From span maximum 12
  months.
- **Schedule:** both date and time, or both blank; date valid and not in the past; time
  valid HHMMSS; if date is today, time must be later than now.
- **Overlap (batch, SST101):** a class is included when class end date >= From-month
  day-1, class start date <= To-month day-31, course unit exists, and course code is in
  the selected set.

---

## 7. Business Rules

The module's business rules are captured in full in Section 8 below (embedded reference).
A summary index:

| No | Theme |
|---|---|
| BR-01 to BR-04 | School / course / exit-reason validity and authorization |
| BR-05 to BR-07 | Multi-select behaviour (school, course, exit reason) |
| BR-08 to BR-09 | Termination month window format and 12-month span limit |
| BR-10 | Schedule date/time validation and immediate vs scheduled run |
| BR-11 to BR-12 | Accept writes work files; Return cancels and cleans up |
| BR-13 to BR-21 | Batch build, overlap filter, report, email delivery, cleanup |

---

## 8. Business Rules -- Full Embedded Reference

# Extract TRM Students With Exit Rsn -- Business Rules Wiki

## 1. Purpose

Extracts students who terminated (dropped out / exited) within a selected
termination month range and exit reason, for the selected school(s) and
course code(s). The result is built in batch as CSV files and delivered by
email to the requesting user.

## 2. Access and Authorization

- No in-module call to SGM580 was found in SST100CL. Access is controlled by
  menu access plus IBM i object authority.
- Single-school selection is validated against the school master (TBLSTR) for
  existence. A per-school authorization check (SGM527) is active in the
  single-school check (CHKSTR): a user who enters a school they are not
  authorised for receives the "not authorised" error. When no school is
  entered, only schools the user is authorised for (checked via SGM527 per
  school) are included in the batch run.
- Course codes are validated against the course control table (SGMCCTL1).
- Exit reasons are validated against the exit reason master (SGMRSN).

## 3. Screen Inputs and Validation Rules

| No | Rule | Source basis |
|---|---|---|
| BR-01 | School is optional. If entered, it must exist in the school master; otherwise "School code does not exist" (ERR,1). | CHKSTR |
| BR-02 | A school entered must be one the user is authorised for; otherwise "not authorised to access this school" error. | CHKSTR + SGM527 |
| BR-03 | Course code is optional. If entered, it must exist; otherwise "Course code does not exist" (ERR,2). | CHKCSE |
| BR-04 | Exit reason is optional. If entered, it must exist in the exit reason master; on failure the screen shows a course-code style error text (see Observation O-03). | CHKRSN |
| BR-05 | Multi-school selection (Cmd 02) is provided by the shared school multi-select program (SST632); selections are written to a school work file. If nothing is selected, the user is restricted to their authorised schools at batch time. | SST100.RPG Cmd 02 |
| BR-06 | Multi-course selection (Cmd 04) is provided by the shared course multi-select program (SST640); selections are written to a course work file. | SST100.RPG Cmd 04 |
| BR-07 | Multi exit-reason selection (Cmd 03) calls program SGM713, which was not found in any searched source library. Behaviour is: Unable to determine from source code. | SST100.RPG Cmd 03 |
| BR-08 | Termination Month From and Month To are required and must be valid YYYYMM months (ERR,9 to ERR,12 pattern for blank/format violations). | SST100.RPG |
| BR-09 | The termination month range must span a maximum of 12 months; a wider range is rejected (ERR,13/ERR,14 pattern). | SST100.RPG |
| BR-10 | Run at Date / Run at Time are optional. If either is entered both must be entered; date must be a valid date in an allowed year range, not before the current date; time must be a valid HHMMSS and, if it is the current date, not before the current time (ERR,5 to ERR,8 pattern). When left blank the job is submitted immediately. | SST100.RPG schedule validation |
| BR-11 | Cmd 07 (Accept Selections) writes the selections to three work files (schools, courses, run parameters) and returns to the CL wrapper. | WRTDTA |
| BR-12 | Cmd 01 (Return) cancels: the CL wrapper removes the temporary work-file members created for this request and does not submit a batch job. | SST100CL END1 |

## 4. Batch Processing Rules (SST101 / SST101JQ)

| No | Rule | Source basis |
|---|---|---|
| BR-13 | The batch job (SST101JQ) runs on the job queue held in menu option 9322. | SST101JQ |
| BR-14 | The job allocates its own work-file members (student list, scan, termination detail, output), clears the student list, then calls SST101 to build the list of school-class pairs that overlap the termination month window. | SST101JQ |
| BR-15 | If no school was selected on screen, the batch fills the school list with every school the user is authorised for (SGM527 check per school). | SST101 |
| BR-16 | If no course was selected on screen, the batch fills the course list from course bases where the major flag is non-zero, then all course codes under those bases. | SST101 |
| BR-17 | A class is included in the extraction only if its class end date is not before the first day of the From month, its class start date is not after the last day of the To month, its course unit exists, and its course code is in the selected course list. | SST101 |
| BR-18 | The batch then produces the report files (SST102 applies the exit-reason and month filter, SST103 builds termination summary data, SST104 builds the final report body). SST102, SST103 and SST104 were not found in any searched source library; their internal rules are: Unable to determine from source code. | SST101JQ |
| BR-19 | Output is written to a shared output file as CSV. A message file and a CSV attachment are produced (DEV567/DEV568) and transferred to the email server by the FTP program (SMLFTPC1) using mail/attachment targets from menu options 200 and 214. | SST101JQ |
| BR-20 | If the mail attachment file path is missing (CPF2817) the job skips delivery and goes straight to cleanup. | SST101JQ MONMSG |
| BR-21 | Cleanup removes all temporary work-file members and overrides created for the run. | SST101JQ END |

## 5. Output

- Email with a message file and CSV attachment describing terminated students in
  the selected window, by exit reason, school and course code. (Detailed report
  column layout is produced by SST104, source not found -- Unable to determine
  from source code.)

## 6. Dependencies and Availability

| Program | Role | Availability |
|---|---|---|
| SST100CL / SST100 / SST100FM | Screen and wrapper | Available |
| SST101 / SST101JQ | List build and batch driver | Available |
| SST632 | School multi-select | Available (CTLSRC family) |
| SST640 | Course code multi-select by base | Available (CTLSRC family) |
| SGM527 | Per-school authorization check | Available |
| SGM525, DATE10, DAT505, DAT506, DATCHG, IDATE | Date/month validation | Available |
| MENU16, MENU55, MENUCTL, MENUPRF, MSGJOBQ | Menu/option lookups, job message | Available |
| MBRGET, ADDMBR, ZAPMBR | Work-file member management | Available (CTLSRC) |
| SGM713 | Multi exit-reason selection | Not found |
| SST102, SST103, SST104 | Report building (batch) | Not found |
| DEV567, DEV568, DEV584 | Output path / email setup | Not found |
| SMLFTPC1 | FTP file transfer to email server | Not found |

## 7. Observations (source hygiene)

- O-01: The display format carries the title text "Event performance reporting
  selection screen", which does not match this menu. Copy artifact from another program.
- O-02: Error messages ERR,3 and ERR,4 are defined in the message list but are never
  referenced by any validation in SST100.RPG. Copy artifacts.
- O-03: The exit-reason check (CHKRSN) reuses the course-code error text (ERR,2
  pattern) on failure, so an invalid exit reason is reported with the wrong message.
- O-04: SST101.RPG carries a header comment naming a different program ("SST973 -- For
  print School Dropout Reports"). Copy artifact; the program body is consistent with this
  module.
- O-05: SST100CL contains a commented-out "GOTO INTERACT" line (interactive run path
  disabled; only batch submission is active).
- O-06: In SST101JQ the DEV584 call receives email/message-text parameters that are never
  assigned a value in the CLP (blank values passed).
- O-07: In later sibling copies the SGM527 authorization check inside CHKSTR is
  commented out; in SST100 the check is active (see BR-02).

---

## 9. User Stories -- Full Embedded Reference

# Extract TRM Students With Exit Rsn -- User Stories (Business View)

The 5 user stories are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Selecting the Extraction Scope | US-001, US-002 | Choosing schools, courses, exit reasons and the termination month window |
| Epic 2: Scheduling and Submitting the Run | US-003 | Running the extraction now or at a future date and time |
| Epic 3: Receiving the Result | US-004 | Getting the termination extract by email in CSV format |
| Epic 4: Safe Cancellation | US-005 | Leaving the screen without leaving temporary data behind |

### US-001 | Pick Schools and Courses for the Extract

**As a** student administration user,
**I want to** restrict the terminated-student extract to specific schools and specific
course codes (or select many at once),
**so that** the extract only covers the part of the business I am responsible for.

**Acceptance criteria**
- I can enter one school code; if the code does not exist I am told the school code
  does not exist and the entry is not accepted.
- I can enter a school I am not authorised for; I am told I am not authorised and the
  entry is not accepted.
- I can pick several schools in one multi-select screen and the selection is confirmed
  on the main screen.
- I can enter one course code; if the code does not exist I am told the course code
  does not exist.
- I can pick several course codes in one multi-select screen by course base.
- If I enter nothing, the run later covers all my authorised schools and all standard
  courses.

### US-002 | Pick the Exit Reason and the Termination Month Window

**As a** student administration user,
**I want to** choose an exit reason and a termination month range (From month and To
month),
**so that** the extract lists exactly the students who left in my window and for the
reason I am investigating.

**Acceptance criteria**
- I can enter an exit reason code; a code that does not exist is rejected with an
  error message.
- I can pick several exit reasons in one multi-select screen.
- Both From month and To month must be entered in YYYYMM format; blank or badly
  formatted months are rejected with an error message.
- A window wider than 12 months is rejected with an error message.

### US-003 | Run the Extract Now or Schedule It

**As a** student administration user,
**I want to** either let the extract run straight away or schedule it for a future
date and time,
**so that** I can time the email delivery to my working day.

**Acceptance criteria**
- If I leave both Run at Date and Run at Time blank, the run is submitted immediately
  and I see a message that the batch job has been submitted.
- I can enter a future Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS); the job is
  scheduled for that time on the batch queue and I see a submission confirmation.
- Entering only the date, or only the time, is rejected.
- An invalid date, a date in an unsupported year, or a date before the current date is
  rejected with an error message.
- An invalid time (for example seconds above 59, or an earlier time on the current
  date) is rejected with an error message.
- Accepting the screen (Cmd 07) saves the selections and hands over to the submission
  step.

### US-004 | Receive the Termination Extract by Email

**As a** student administration user,
**I want to** receive the terminated-students result as a CSV attachment by email,
**so that** I can analyse it in my own spreadsheet tools.

**Acceptance criteria**
- The batch run builds the list of school and class combinations whose class period
  overlaps the termination month window.
- Only classes whose course exists and whose course code is within my selection are
  included.
- The result is emailed as a CSV file plus a message file to the configured mail
  target.
- If the email attachment cannot be prepared, the run finishes without delivering the
  email (no partial files are left on the shared folder).

### US-005 | Cancel Without Leaving Temporary Data

**As a** student administration user,
**I want to** press Return (Cmd 01) to leave the screen at any time,
**so that** no partial selection is run and no temporary work data is left behind.

**Acceptance criteria**
- Pressing Return ends the request without submitting any batch job.
- The temporary selection files created for my request are removed.
- I am returned to the calling menu.

**Out of scope / not determinable:** the exact report layout (SST102-SST104 not found)
and the multi exit-reason selector (SGM713 not found) are Unable to determine from
source code.

---

## 9A. Embedded ERD -- Business View

# Extract TRM Students With Exit Rsn -- ERD (Business View)

The interactive SST100 program opens the school master (TBLSTR), the course unit
reference (SGMCCU), the course-by-base reference (SGMCCTL3), the class schedule list
(SGMCLSL1), the exit reason master (SGMRSN), and three multi-select work files
(WRKDLC = selected schools, WRKDPT = selected courses, WRKDBS = selected exit
reasons). It also opens MENUCTL (screen header) and MENUPRF (user resolution).

The batch program SST101 reuses those references plus the work files and writes output
rows into the terminated-data work file (WRKDBT) with school number, class number,
student course code and item number. The downstream programs SST102/SST103/SST104 read
that file and write the scan (WRKSCN), summary (WRKSST) and output (WORKF999) files;
their own reference files are Unable to determine from source code.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | STRNUM | Validate selected school; expand to all authorised schools |
| Course Unit Reference | SGMCCU | SGUNUM | Existence check of a class's course unit before include |
| Course By Base | SGMCCTL3 | SGBNUM | Expand base to its course codes when no course selected |
| Course Control | SGMCCTL1 | SGCNUM | Validate selected course code |
| Class Schedule List | SGMCLSL1 | (WSTORE, class) | Source of the classes that overlap the termination window |
| Exit Reason Master | SGMRSN | (reason code) | Validate selected exit reason(s) |
| Selected Schools (work) | WRKDLC | WSTORE | Multi-selected / single school list |
| Selected Courses (work) | WRKDPT | ASNUM | Multi-selected / single course list |
| Selected Exit Reasons (work) | WRKDBS | (member) | Multi-selected exit reason list |
| Terminated Data (work) | WRKDBT | WTRNUM | Batch-built list of school/class rows to report on |
| Scan File (work) | WRKSCN | (member) | Intermediate scan list (SST102; source not staged) |
| Summary File (work) | WRKSST | (member) | Intermediate summary list (SST103; source not staged) |
| Output File (work) | WORKF999 | (member) | Final CSV output rows |
| User Preference | MENUPRF | USERID | Resolve logged-in user to internal user number |
| System Control | MENUCTL | (chained on key 1) | Screen header text |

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
    }
    COURSE_BY_BASE {
        int base_number
        int course_code FK
        int major_flag
    }
    CLASS_SCHEDULE {
        int school_number FK
        int class_number
        int course_unit FK
        int course_code FK
        int class_start_date
        int class_end_date
    }
    EXIT_REASON_MASTER {
        string reason_code PK
        string reason_description
    }
    SELECTED_SCHOOLS {
        int school_number
    }
    SELECTED_COURSES {
        int course_code
    }
    SELECTED_EXIT_REASONS {
        string reason_code
    }
    TERMINATED_DATA {
        int school_number
        int class_number
        int student_course_code
        int item_number
    }
    TERMINATED_STUDENT_DETAIL {
        int school_number
        int class_number
        string student_number
        string exit_reason
    }

    SCHOOL_MASTER ||--o{ CLASS_SCHEDULE : "has classes in"
    COURSE_CONTROL ||--o{ CLASS_SCHEDULE : "assigned to"
    COURSE_BY_BASE ||--o{ COURSE_CONTROL : "expands base to"
    SCHOOL_MASTER ||--o{ SELECTED_SCHOOLS : "user selects"
    COURSE_CONTROL ||--o{ SELECTED_COURSES : "user selects"
    EXIT_REASON_MASTER ||--o{ SELECTED_EXIT_REASONS : "user selects"
    CLASS_SCHEDULE ||--o{ TERMINATED_DATA : "overlaps window builds"
    TERMINATED_DATA ||--o{ TERMINATED_STUDENT_DETAIL : "reported by (not staged)"
```

---

## 10. Validation Rules

| Rule | Trigger | Message (pattern) |
|---|---|---|
| School exists | School entered, not in TBLSTR | ERR,1 "School code does not exist" |
| School authorised | School entered, SGM527 returns N | "not authorised to access this school" |
| Course exists | Course entered, not in SGMCCTL1 | ERR,2 "Course code does not exist" |
| Exit reason exists | Exit reason entered, not in SGMRSN | course-code style text (O-03) |
| Month From/To required | Blank | ERR,9/ERR,10 pattern |
| Month format | Not valid YYYYMM | ERR,11/ERR,12 pattern |
| Month span | To - From > 12 months | ERR,13/ERR,14 pattern |
| Schedule date required | Date or time only | ERR,5 pattern |
| Schedule date invalid/past | Bad date or before today | ERR,5/ERR,6 pattern |
| Schedule time invalid | Bad HHMMSS or earlier than now (today) | ERR,7/ERR,8 pattern |

---

## 11. Database Analysis

See Section 9A for the full entity reference list. No permanent master file is written
by this module; all intermediates are multi-member work files created and zapped within
one run. The only reference data consumed are TBLSTR, SGMCCU, SGMCCTL3, SGMCCTL1,
SGMCLSL1, SGMRSN, MENUCTL and MENUPRF.

---

## 12. Data Flow

Screen selections -> work files WRKDLC/WRKDPT/WRKDBS -> SST101JQ batch -> SST101 builds
WRKDBT (school/class overlap) -> SST102/SST103/SST104 build WRKSCN/WRKSST/WORKF999 ->
DEV567/DEV568 format -> SMLFTPC1 delivers by email -> work files zapped.

---

## 13. User Interface Analysis

Single screen SCRN1 (24 x 80, CHGINPDFT CS). Command keys: CF01 (Return), CF02 (Multi
School), CF03 (Multi Exit Reason), CF04 (Multi Course), CF07 (Accept). Fields: school,
course code, exit reason, termination month From/To (YYYYMM), run at date (DD/MM/YYYY),
run at time (HH:MM:SS), and an error display line. Multi-select screens are provided by
the shared programs SST632, SST640 and SGM713.

---

## 14. Error Handling and Security

- Screen errors are displayed on the error line and the screen is redisplayed for
  re-entry (GOTO START). No screen error aborts the program.
- Batch: if the mail attachment path is missing (CPF2817) delivery is skipped and the
  job goes to cleanup. A MONMSG CPF0818 guard surrounds the numeric-to-character
  conversions in the batch.
- Security: no in-module SGM580 gate; menu + IBM i object authority control access.
  Per-school authorization is enforced via SGM527 for single-school entry and for the
  "all schools" expansion.

---

## 15. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu] --> CL[SST100CL]
    CL --> S100[SST100]
    S100 --> S632[SST632 Multi School]
    S100 --> S713[SGM713 Multi Exit Reason - not found]
    S100 --> S640[SST640 Multi Course]
    S100 --> S527[SGM527 school auth]
    CL --> M16[MENU16 job queue]
    CL --> SUB[SBMJOB SST101JQ]
    CL --> MJS[MSGJOBQ notify]
    SUB --> J[SST101JQ]
    J --> S101[SST101 list build]
    S101 --> S527B[SGM527 school auth]
    J --> S102[SST102 - not found]
    J --> S103[SST103 - not found]
    J --> S104[SST104 - not found]
    J --> D567[DEV567]
    J --> D568[DEV568]
    J --> D584[DEV584]
    J --> M55[MENU55 mail targets]
    J --> FTP[SMLFTPC1 deliver]
```

---

## 16. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    S100CL[SST100CL] --> S100[SST100]
    S100 --> SST632
    S100 --> SGM713
    S100 --> SST640
    S100 --> SGM527
    S100CL --> MENU16
    S100CL --> SST101JQ
    S100CL --> MSGJOBQ
    SST101JQ --> SST101
    SST101JQ --> SST102
    SST101JQ --> SST103
    SST101JQ --> SST104
    SST101JQ --> DEV567
    SST101JQ --> DEV568
    SST101JQ --> DEV584
    SST101JQ --> MENU55
    SST101JQ --> SMLFTPC1
    SST101 --> SGM527
    SST101 --> TBLSTR
    SST101 --> SGMCLSL1
```

---

## 17. Technical Observations

- O-01 DSPF title text is a copy artifact ("Event performance reporting selection
  screen").
- O-02 ERR,3 and ERR,4 are defined but unused in SST100.RPG.
- O-03 CHKRSN reuses the course-code error text on exit-reason failure.
- O-04 SST101.RPG header names a different program (SST973); body is consistent.
- O-05 SST100CL has a commented-out GOTO INTERACT (only batch path active).
- O-06 DEV584 in SST101JQ receives email/message parameters that are never assigned.
- O-07 In later sibling copies the SGM527 check in CHKSTR is commented out; in SST100 it
  is active.

---

## Appendix A: Dependency Inventory

| Dependency | Type | Availability | Used By |
|---|---|---|---|
| SST100CL | CLP | Available | -- |
| SST100 | RPG | Available | SST100CL |
| SST100FM | DSPF | Available | SST100 |
| SST101 | RPG | Available | SST101JQ |
| SST101JQ | CLP | Available | SST100CL (SBMJOB) |
| SST102 | RPG | Not found | SST101JQ |
| SST103 | RPG | Not found | SST101JQ |
| SST104 | RPG | Not found | SST101JQ |
| SGM713 | RPG | Not found | SST100 (Cmd 03) |
| SST632 | RPG | Available (CTLSRC) | SST100 (Cmd 02) |
| SST640 | RPG | Available (CTLSRC) | SST100 (Cmd 04) |
| SGM527 | RPG | Available | SST100, SST101 |
| SGM525 | RPG | Available | SST100 (month format) |
| DATE10, DAT505, DAT506, DATCHG, IDATE | RPG | Available | SST100 (schedule) |
| MENU16 | RPG | Available | SST100CL, SST101JQ |
| MENU55 | RPG | Available | SST101JQ (mail targets) |
| MENUCTL | PF | Available | SST100 |
| MENUPRF | PF | Available | SST100, SST101 |
| MSGJOBQ | CLP | Available | SST100CL, SST101JQ |
| MBRGET, ADDMBR, ZAPMBR | CLP | Available (CTLSRC) | SST100CL, SST101JQ |
| DEV567, DEV568, DEV584 | RPG | Not found | SST101JQ |
| SMLFTPC1 | CLP | Not found | SST101JQ |

---

## Appendix B: Source Code Listing

Staged members (live `read_member` from BIBASSRC/SCSRC; staging copies in
`01_SOURCE_FILE/SST100_Extract_TRM_Students_With_Exit_Rsn/`): SST100CL.CLP (86 lines),
SST100.RPG (559 lines), SST100FM.DSPF (118 lines), SST101.RPG (155 lines),
SST101JQ.CLP (156 lines). Full listings are retained in the staging folder; this
specification documents their behaviour rather than reproducing the source.

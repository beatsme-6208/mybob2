# SGM737 -- Print LMS Course Unit Book List
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** 01 -- Music School Administration | **Module:** LMS (S605)
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400
> **Generated:** December 2026

---

## Diagram Files

The following diagrams are defined in this document as mermaid source blocks. Rendered
images are to be created separately.

| Figure | File | Section | Description | Mermaid source location |
|---|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | Main process flow | Section 5.2 of this document |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency | Section 20 of this document |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Call hierarchy | Section 19 of this document |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.5 / 9A | Entity relationship | Section 9A of this document |

Status of all figures: to be rendered separately.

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

SGM737 is the Print LMS Course Unit Book List report for the Yamaha Music (Asia) AS/400
School Administration System. It produces a printed listing of the **entire** LMS Course
Unit Book register (read via the keyed report file SLMCCBL1): no selection screen, no
filter, every record printed in ascending LMS Course Unit ID order with six attributes per
line (LMS Course Unit ID, resolved course unit description, start month, book number,
blueprint, status). The description is resolved by chaining the LMS Course Unit register
(SLMCCT) per record; a failed lookup prints a blank description.

The report has no interactive screens. The S605 menu option calls SGM737 directly in the
submitting user's job. (The related S585 menu option instead calls the shared batch print
driver SBMPGM naming SGM737 as the program to run; that driver resolves the submitting
user's job name, job queue, job description, and output queue (with optional
user-data-area overrides) and then runs SGM737 either synchronously (INTERACT job
description) or as a background batch job, afterwards displaying the standard background
job message screen. The report's selection and processing logic is identical under both
entry points.) This S605 document set was copied+adapted from the S585 set.

No CL wrapper for this module is staged, and no authentication program call exists in the
staged entry point; access is enforced by the calling menu and IBM i object authority.

SGM737 is a separately staged program from SGM734 (Print LMS Course Unit List, S584):
different data source (SLMCCBL1 vs SLMCCT), different fields (book fields plus a
description lookup vs unit fields only), and a different printer file (SGM737RP vs
SGM734RP).

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SGM737 | RPG OPM | 64 | BIBASSRC/SCSRC | Report program (header + full book register extract + footer) |
| SBMPGM | CLP (template) | 52 | BIBASSRC/CTLSRC | Shared batch print driver (S585 menu entry point, Parameter 1 = SGM737; not in the S605 entry path) |
| SGM737RP | DDS PRINTER | -- | -- | Printer file -- referenced, definition not staged |

### 1.2 Scope

This document covers the staged report program SGM737 and the staged driver template
SBMPGM. The report's output specification section (header/detail/footer field positions)
and the SGM737RP and SLMCCBL1 definitions are not staged; the printed layout and the
exact report-file population are "Unable to determine from source code." No CL wrapper
exists for this module (the S605 menu invokes SGM737 directly; the S585 menu invokes the
driver).

---

## 2. Program Overview

### 2.1 SGM737 -- Report RPG

| Attribute | Value |
|---|---|
| Program Name | SGM737 |
| Program Type | OPM RPG (fixed format) |
| Library | BIBASSRC/SCSRC |
| Lines | 64 |
| Purpose | Print the complete LMS Course Unit Book register to printer file SGM737RP |
| Entry Parameters | None |
| Subroutines | INIT (header text, date, user id), OVRFLW (page overflow), PRTDTA (data extract) |
| Files Accessed | MENUCTL (R, chain), SLMCCT (R, keyed chain), SLMCCBL1 (R, keyed), SGM737RP (O, printer, entry 01) |
| External Calls | DATE10 (current date with century) |
| Created | 13/08/2026 by Janice Tay (per RPG header comment) |

### 2.2 SBMPGM -- Batch Print Driver (staged template, S585 entry path)

| Attribute | Value |
|---|---|
| Program Name | SBMPGM |
| Program Type | CL (Control Language), staged as the source template |
| Library | BIBASSRC/CTLSRC |
| Lines | 52 |
| Purpose | Resolve the user's print environment and run or submit the named report program (&NAME; here SGM737) |
| Entry Parameters | &NAME (program to run; SGM737 for this module), &QUE (output queue context) |
| External Calls | GETQJ (resolve job queue / job description / output queue), MSGJOBQ (job message screen) |
| Auth Check | None in the driver source |

### 2.3 CL Wrapper

None. No CLP is staged for this module; the S605 menu invokes SGM737 directly and the
S585 menu invokes the shared driver (S601-S765 instruction 10.4 -- no-CLP-wrapper rule).

---

## 3. Functional Specification

### 3.1 Menu Entry -- Dispatch (S605 direct call; S585 via SBMPGM)

| Field | Description |
|---|---|
| Function Name | S605: menu option calls SGM737 directly. S585: SBMPGM (Parameter 1 = SGM737) |
| Description | S605: the report runs in the submitting user's job; no driver dispatch occurs. S585: the driver resolves the submitting user's print environment and dispatches the report |
| Trigger | Menu option selection (Print LMS Course Unit Book List) |
| Processing (S605) | The menu calls SGM737; the report initialises and prints as described in 3.2 to 3.5, and the output goes to the user's output queue. |
| Processing (S585 path only) | 1. Read the job name from the user data area (*LDA positions 501-510); when absent, use the program name (SGM737). 2. Read an optional job-queue override (*LDA positions 511-520). 3. Call GETQJ to resolve the user's job queue, job description, and output queue; apply the override queue when present. 4. If the resolved job description is INTERACT, CALL PGM(SGM737) in the current job. 5. Otherwise SBMJOB with request data 'CALL SGM737', the resolved job description, job queue, and output queue, library list *JOBD, and message queue *WRKSTN. 6. CALL MSGJOBQ with the resolved job name. |
| Programs Called | SGM737 (S605 direct); S585 path: GETQJ, SGM737 (direct or via SBMJOB), MSGJOBQ |
| Error Conditions | No explicit error handling in the staged driver source (S585 path) |

### 3.2 SGM737 -- Initialisation (INIT)

| Field | Description |
|---|---|
| Function Name | INIT |
| Description | Prepares the report header data |
| Processing | 1. Open MENUCTL, chain key 1 (error 99 on failure), close it -- loads the header text areas. 2. Call DATE10 to fetch the current system date with century into SCDATE (8 digits). The submitting user ID is read from the system display data structure (positions 254-263) via the declared display data structure USERID. |
| Files Used | MENUCTL (chain) |
| Programs Called | DATE10 |

### 3.3 SGM737 -- Data Extract (PRTDTA)

| Field | Description |
|---|---|
| Function Name | PRTDTA |
| Description | Prints every record in the LMS Course Unit Book report file |
| Processing | 1. WRITEHEADER (report header). 2. SETLL SLMCCBL1 *LOVAL (position at the first record). 3. READ SLMCCBL1; loop while not at file end (indicator 55): run OVRFLW; blank the working fields (WLBUSM, WLCDSC, WLBMTH, WLBBKN, WLBBPD, WLBSTS); copy the record's LMS Course Unit ID into WLBUSM; CHAIN SLMCCT by SLBUSM and, on success (not error 99), copy the description into WLCDSC; copy start month into WLBMTH, book number into WLBBKN, blueprint into WLBBPD, and status into WLBSTS; WRITEDETAIL; READ the next record. |
| Files Used | SLMCCBL1 (positioned + sequential read), SLMCCT (chain), SGM737RP (write) |

### 3.4 SGM737 -- Page Overflow (OVRFLW)

| Field | Description |
|---|---|
| Function Name | OVRFLW |
| Description | Handles page breaks |
| Processing | If the page-overflow indicator (01) is set, write the report header again and reset the indicator. Called before every detail line. |
| Files Used | SGM737RP (write) |

### 3.5 SGM737 -- Footer

| Field | Description |
|---|---|
| Function Name | Mainline tail |
| Description | After PRTDTA, WRITEFOOTER is called once, then the program returns. |
| Files Used | SGM737RP (write) |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Batch Driver (SBMPGM) -- S585 entry only | Resolve print environment; run or submit the report | Menu selection, user data areas | Report job + confirmation screen | GETQJ, MSGJOBQ |
| Initialisation (INIT) | Load header text, date, user id | -- | Ready report header | MENUCTL, DATE10 |
| Data Extract (PRTDTA) | Read the full book report file; resolve descriptions; emit detail lines | SLMCCBL1 records, SLMCCT | Detail lines on SGM737RP | SLMCCBL1, SLMCCT, SGM737RP |
| Page Overflow (OVRFLW) | Re-write the header on new pages | Page indicator | Header re-write | SGM737RP |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects Print LMS Course Unit Book List. The S605 menu calls SGM737 directly
   in the submitting user's job.
   (S585 entry: the menu calls SBMPGM with SGM737 as the named program. SBMPGM reads the
   job name and job-queue override from the user data area (defaults to the program
   name), resolves the user's output queue, job description, and job queue via GETQJ, and
   applies any override. If the resolved job description is INTERACT, SBMPGM runs SGM737
   directly in the current job; otherwise it submits 'CALL SGM737' as a background job
   with the resolved environment, then shows the job message screen for the resolved job
   name.)
2. SGM737 runs INIT: chains MENUCTL (key 1) for the header text, calls DATE10 for the
   current date with century, and reads the submitting user ID.
3. PRTDTA writes the report header, positions SLMCCBL1 at the first record, and loops to
   the end of file: for each record it checks page overflow (re-writing the header on a
   new page), resolves the course unit description from SLMCCT (blank if not found),
   copies the book fields into the working fields, and writes one detail line.
4. WRITEFOOTER is called once after the loop and the program returns. The printed list
   lands on the user's output queue.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu option Print LMS Course Unit Book List selected] --> B[S605 menu calls SGM737 directly]
  B -.-> S[S585 entry: menu calls SBMPGM driver naming SGM737]
  S --> C[Read job name and job queue override from user data area]
  C --> D[Resolve user output queue, job description, job queue via GETQJ]
  D --> E{Job description is INTERACT}
  E -- Yes --> F[Run SGM737 synchronously in the current job]
  E -- No --> G[Submit CALL SGM737 as background job to the resolved job queue]
  G --> H[Show background job message screen]
  B --> I[SGM737 initialises: menu header text, current date, user ID]
  F --> I
  G --> I
  I --> J[Write report header]
  J --> K[Position LMS Course Unit Book report file at first record]
  K --> L[Read next book record]
  L --> M{More records}
  M -- Yes --> N[Resolve course unit description from LMS Course Unit register]
  N --> O[Write detail line, check page overflow, re-write header on new page]
  O --> L
  M -- No --> P[Write report footer and end]
```

---

## 6. Decision Logic

### 6.1 S585 Driver Dispatch (not in the S605 entry path)

On the S605 entry the menu calls SGM737 directly and none of the conditions below apply.

| Condition | Action |
|---|---|
| Resolved job description = INTERACT | CALL SGM737 directly in the current job |
| Resolved job description is any batch description | SBMJOB 'CALL SGM737' with resolved environment |
| Job-queue override present in user data area (positions 511-520) | Override queue used instead of the GETQJ-resolved queue |
| Job name override absent (positions 501-510) | Program name SGM737 used as the job name |
| After the background dispatch path | MSGJOBQ shown for the resolved job name |

### 6.2 Report Loop

| Condition | Action |
|---|---|
| Page indicator 01 set | Header re-written, indicator reset (OVRFLW) |
| Record read successfully | Description resolved (chain SLMCCT; blank if error 99); book fields copied to working fields; detail line written |
| SLMCCT chain fails (error 99) | Description left blank; line still written |
| File end (indicator 55) | Loop ends; footer written; program returns |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Menu (S605) | Option selected | Report running in the submitting user's job |
| Menu (S585) | Option selected | Driver resolving environment |
| Driver (S585) | INTERACT job description | Report running in current job |
| Driver (S585) | Batch job description | Report submitted as background job; confirmation screen |
| Report INIT | Program start | Report data extract |
| Report PRTDTA | Each record | Detail line written; page header re-written on overflow |
| Report end | File end | Footer written; program returns; user at menu |

---

## 8. Business Rules

The full business rules for this module (embedded verbatim from
`SGM737-Business-Rules-Wiki.md`, section 4):

### BR-001: No CLP Wrapper and No In-Module Authentication Call

**Rule:** The staged entry point for this module contains no CL wrapper and no call to an
authorisation program. The S605 menu calls SGM737 directly (the S585 menu used the shared
driver SBMPGM, which in turn ran SGM737); no staged program performs a school user or
group check. Access is enforced by the calling menu and by IBM i object authority over
SGM737 (and over the driver for the S585 entry).

Source: staged SGM737_Print_LMS_Course_Unit_Book_List folder contains SGM737.rpg only (no CLP); SGM737.rpg contains no CALL to any auth program; S601-S765 instructions section 10.4.

### BR-002: The Listing Covers the Entire Book Register, Unfiltered

**Rule:** The report lists every record in the LMS Course Unit Book report source
(SLMCCBL1), in ascending order, with no selection screen and no status filter. The report
program positions the file at the lowest value (SETLL *LOVAL) and reads sequentially to
the end of file, printing one detail line per record.

Source: SGM737.rpg lines 44-62.

### BR-003: Each Detail Line Carries Six Book Attributes

**Rule:** Each printed line shows the LMS Course Unit ID, the course unit description, the
start month, the book number, the blueprint, and the status, taken from the book record
with the description resolved from the LMS Course Unit register. The status and book codes
are printed as stored; no code-to-text translation is applied. The exact column layout is
defined by the report's output specification, which is not staged (see BR-007).

Source: SGM737.rpg lines 48-60.

### BR-004: The Description Is Resolved From the LMS Course Unit Register

**Rule:** For each book record, the report chains the LMS Course Unit register (SLMCCT)
with the book's LMS Course Unit ID to obtain the unit description for the line. A failed
lookup leaves the description area of that line blank while the rest of the line prints.

Source: SGM737.rpg lines 55-56 (CHAIN SLMCCT by SLBUSM; load SLCDSC into WLCDSC only when not error 99).

### BR-005: The Report Header Is Written Before the Lines and on Every New Page

**Rule:** A report header is written before the first detail line and again at the top of
every subsequent page (page-overflow re-write, indicator 01).

Source: SGM737.rpg line 43 (WRITEHEADER in PRTDTA), lines 35-39 (OVRFLW).

### BR-006: A Report Footer Is Written at the End

**Rule:** A report footer is written once after the last detail line.

Source: SGM737.rpg line 21.

### BR-007: The Report Layout Is Defined by the Printer File, Not Staged Here

**Rule:** The actual printed layout (header captions, column positions, footer text) is
defined by the output specifications of the report and the printer file SGM737RP. The
staged RPG references the output names WRITEHEADER, WRITEDETAIL, and WRITEFOOTER, but the
output specification section and the printer file definition are not staged. The six
detail values are provable (BR-003); the visual layout is "Unable to determine from
source code."

Source: SGM737.rpg references WRITEHEADER/WRITEDETAIL/WRITEFOOTER (lines 21, 37, 43, 61)
with no O-spec section in the staged file; printer file SGM737RP not staged.

### BR-008: The Report Carries the Current Date and the User ID

**Rule:** Initialisation fetches the current system date with century (DATE10 into
SCDATE, 8 digits) and the program reads the submitting user's ID from the system display
data structure (positions 254-263) for use in the report.

Source: SGM737.rpg lines 12-14, lines 31-32.

### BR-009: The Report Header Text Is Loaded From the Menu Control File

**Rule:** At initialisation the report chains the shared menu control file (key 1, error
99 on failure) to obtain the header text (school name / screen title) for the report
header area.

Source: SGM737.rpg lines 28-30.

**Entry-point scope note:** BR-010 to BR-013 describe the SBMPGM driver used by the S585
menu entry (Parameter 1 = SGM737). The S605 menu calls SGM737 directly, so these driver
steps do not occur on the S605 path; the rules are retained because the same report
program is invoked through the driver from menu S585.

### BR-010: The Driver Runs the Report Synchronously When the Job Description Is INTERACT (S585 entry)

**Rule:** When the submitting user's resolved job description is 'INTERACT', the driver
calls the report program directly in the current (interactive) job instead of submitting a
batch job.

Source: SBMPGM.CLP (IF &JOBD *EQ 'INTERACT' CALL PGM(&NAME); &NAME = SGM737 for this module).

### BR-011: The Driver Submits a Background Job Otherwise

**Rule:** Otherwise, the driver submits the report as a background job: it builds the
request data 'CALL SGM737' and submits it with the resolved job description, job queue,
and output queue, library list from the job description, and message queue set to the
workstation.

Source: SBMPGM.CLP (SBMJOB ... RQSDTA('CALL SGM737') INLLIBL(*JOBD) MSGQ(*WRKSTN)).

### BR-012: The Driver Resolves the Print Environment From the User's Setup

**Rule:** Before submitting, the driver reads the job name (positions 501-510) and the
optional job-queue override (positions 511-520) from the user data area (*LDA), and
resolves the user's job queue, job description, and output queue via GETQJ. When the job
name is absent, the program name (SGM737) is used.

Source: SBMPGM.CLP (RTVDTAARA *LDA 501-10 and 511-10; CALL GETQJ; override logic).

### BR-013: Job Confirmation Is Shown After Submission

**Rule:** After submitting the background job, the driver displays the standard
background-job message screen for the resolved job name.

Source: SBMPGM.CLP (CALL MSGJOBQ with the resolved job name).

### BR-014: The Report Uses a Book Report File, Not the Interactive Register Directly

**Rule:** The report reads the book data from the keyed report source SLMCCBL1, not from
the physical register SLMCCB used by the interactive enquiry module (SGM735). The "L1"
naming indicates a keyed (likely logical) file over the book register; whether it applies
any selection or ordering beyond the base register is "Unable to determine from source
code" (the file definition is not staged).

Source: SGM737.rpg line 9 (FSLMCCBL1 IF E K DISK); SLMCCBL1 definition not staged.

---

## 9. User Stories

The full user stories for this module (embedded verbatim from
`SGM737-User-Stories.md`):

### US-001 | Print the Full LMS Course Unit Book List

**As a** LMS administrator,
**I want to** produce a printed listing of the entire LMS Course Unit Book register from
the menu,
**so that** I (or management) can review the complete set of course unit books on paper.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**
- Given I select the menu option, when the report starts, then no selection screen is
  shown and the report runs immediately.
- Given the book register contains N book records, when the report completes, then the
  printed list contains one line for every record, in ascending LMS Course Unit ID order.
- Given a book record belongs to an LMS Course Unit, when it is printed, then the line
  shows the resolved course unit description alongside the book's start month, book
  number, blueprint, and status.
- Given a book's LMS Course Unit has no record in the course unit register, when it is
  printed, then the line's description area is blank while the rest of the line prints.
- Given a record has a status code, when it is printed, then the code is shown exactly as
  stored (no text translation is applied).
- Given the list spans more than one page, when a page breaks, then the report header is
  repeated at the top of the new page and a footer appears after the final line.
- Given I select the menu option, when the report runs, then no register is modified in
  any way.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005, BR-006

**Scope note:** US-002 and US-003 describe the SBMPGM driver used by the S585 menu entry;
the S605 menu calls SGM737 directly, so these routing and confirmation steps do not occur
on the S605 path.

### US-002 | Have the Print Job Routed to My Standard Print Environment

**As a** LMS administrator,
**I want** the print job to go to my normal printer/job queue settings,
**so that** I do not have to configure anything per print and the list lands where I
expect it.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**
- Given I select the menu option, when the driver resolves my print environment, then my
  standard output queue, job description, and job queue are used for the report.
- Given my resolved job description is INTERACT, when the driver starts the report, then
  it runs in my current session job (synchronously) rather than as a batch job.
- Given my resolved job description is a batch description, when the driver submits the
  report, then it runs as a background job with my job queue, output queue, and library
  list from the job description.
- Given an administrator has set a job-queue override in my user data area, when the
  driver resolves the environment, then the override queue is used instead of my standard
  queue.
- Given no job name override is set, when the driver names the job, then the report
  program name (SGM737) is used as the job name.

**Business Rules Covered:** BR-010, BR-011, BR-012

### US-003 | See the Job Confirmation After Submission

**As a** LMS administrator,
**I want to** see a confirmation screen after my print job is submitted,
**so that** I know the job was accepted and can track it if it is a background job.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria:**
- Given the report was submitted as a background job, when the driver displays the job
  message screen, then it identifies the submitted job (by its resolved job name) and its
  queue status.
- Given the report ran synchronously (INTERACT job description), when it completes, then
  I return to the menu with the print output available on my output queue.

**Business Rules Covered:** BR-013

---

## 9A. Embedded ERD (Business View)

The full ERD content of `SGM737-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

This is a print-only module. The report data source is the LMS Course Unit Book register
in its keyed report form (SLMCCBL1), read in full and unfiltered. The LMS Course Unit
register (SLMCCT) is chained per record to resolve the description. The menu control file
supplies the report header text. The output goes to the printer file SGM737RP, whose
definition is not staged.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS Course Unit Book | SLMCCBL1 | LMS Course Unit ID (+ report file key) | Report data source -- entire population read in ID order |
| LMS Course Unit | SLMCCT | LMS Course Unit ID | Reference -- description for each printed line |
| System Control | MENUCTL | Control Key (1) | Report header text (school name / screen title) |
| Report Output | SGM737RP | (printer file) | Printed list; definition not staged |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LMS_COURSE_UNIT {
        char LmsCourseUnitId PK
        char Description
    }
    LMS_COURSE_UNIT_BOOK {
        char LmsCourseUnitId PK
        num StartMonth
        char BookNumber
        char Blueprint
        char Status
    }
    SYSTEM_CONTROL {
        num ControlKey PK
        char ScreenTitle
    }
    LMS_COURSE_UNIT ||--o{ LMS_COURSE_UNIT_BOOK : "has book records"
    LMS_COURSE_UNIT_BOOK }o--o| LMS_COURSE_UNIT : "description resolved from"
    SYSTEM_CONTROL ||--o{ LMS_COURSE_UNIT_BOOK : "labels the report header"
```

### 9A.3 Entity Definitions

#### 9A.3.1 LMS Course Unit Book (SLMCCBL1)

**Purpose:** The keyed report source for the LMS Course Unit Book register. Each record
carries a book number, a blueprint description, a start month, and a status. The report
prints every record. Field types are inferred from the staged RPG; the definition is not
staged. The "L1" naming indicates a keyed (likely logical) file over the book register;
whether it applies any selection or ordering beyond the base register is "Unable to
determine from source code."

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 | Identifies the LMS course unit the book belongs to; the report is listed in this order |
| Start Month | Numeric 2,0 | Month the book applies from |
| Book Number | Character 2 | Short book identifier |
| Blueprint | Character 40 | Free-text description of the book material |
| Status | Character 1 | Status code, printed as stored (no translation) |

#### 9A.3.2 LMS Course Unit (SLMCCT)

**Purpose:** The register of LMS course units; chained read-only by each book record's
LMS Course Unit ID to resolve the Description on the printed line. A failed lookup leaves
the description blank.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 | Key used for the description lookup |
| Description | Character 33 | Description shown on the printed line |

#### 9A.3.3 System Control (MENUCTL)

**Purpose:** Shared screen header store; chained once at report start (key 1, error 99)
to fill the report header text areas.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | Numeric 1,0 | Fixed value 1 for this chain |
| Screen Title / School Name | Character 40+78 | Header text shown on the report header |

#### 9A.3.4 Report Output (SGM737RP)

**Purpose:** Printer file receiving the report (F-spec entry 01). The six values placed
on each detail line are provable from the staged RPG (LMS Course Unit ID, description,
start month, book number, blueprint, status); column positions, headings, and captions
are "Unable to determine from source code" (definition not staged).

### 9A.4 Relationship Descriptions

| From | To | Relationship | How it is used |
|---|---|---|---|
| LMS Course Unit | LMS Course Unit Book | One-to-many | Each LMS Course Unit can have several book records (different start month / book number combinations). The report prints book records and resolves each line's description from its parent unit. |
| LMS Course Unit Book | LMS Course Unit | Many-to-one (optional lookup) | Chained per record; a missing unit record leaves the printed description blank. |
| LMS Course Unit Book | Report Output | One-to-many (read) | Every book record produces exactly one detail line, in ID order. |
| System Control | Report Output | Display-only | Chained at report start; supplies the header text. Not a data relationship. |

### 9A.5 Key Design Notes

1. **Report-file source, not the physical register.** Unlike the interactive enquiry
   (SGM735 on SLMCCB), this report reads SLMCCBL1, a keyed report file. The two modules
   can therefore show different populations if the report file applies selection or
   ordering.
2. **Read-only module.** All three input files are read only; the report writes to the
   printer file exclusively.
3. **Unfiltered full extract.** The report is a complete dump of whatever SLMCCBL1
   exposes, including inactive records; the status code is printed as-is.
4. **Code-to-text translation is absent.** The report does not call the table lookup
   utility; codes are printed exactly as stored.
5. **Optional description lookup.** The SLMCCT chain is non-mandatory: a missing match
   prints a blank description rather than an error.

### 9A.6 Known Gaps and Migration Notes

- The definitions of SLMCCBL1, SLMCCT, and MENUCTL are not staged in this module folder;
  field types are inferred from the staged RPG usage.
- Whether SLMCCBL1 is a logical file over SLMCCB, and whether it filters or re-orders
  records, is "Unable to determine from source code." Migration must stage the file
  definition to confirm the printed population.
- The report's output specification section and the SGM737RP printer file definition are
  not staged; the printed layout is "Unable to determine from source code."

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| -- | (none) | No interactive input exists | This module has no screens and performs no input validation | -- |

---

## 11. Business Objects

| Business Object | Backing File | Lifecycle in this module | Notes |
|---|---|---|---|
| LMS Course Unit Book record | SLMCCBL1 | Read-only | The report subject; never modified |
| LMS Course Unit | SLMCCT | Read-only | Reference for the line description |
| Menu Control | MENUCTL | Read-only | Report header text |
| Report Line | SGM737RP | Output artifact | Six book attributes per line |

---

## 12. Database Analysis

### 12.1 SLMCCBL1 -- LMS Course Unit Book Report File

- **Access:** Keyed file (F-spec K); SETLL *LOVAL, then sequential READ to file end.
- **Filter:** None -- the entire file population is read.
- Fields used: LMS Course Unit ID, start month, book number, blueprint, status.
- Definition not staged; the full key structure and whether it filters/orders relative to
  SLMCCB are "Unable to determine from source code."

### 12.2 SLMCCT -- LMS Course Unit Register

- **Access:** Chained by LMS Course Unit ID per book record (error 99 tolerated -- blank
  description).
- Field used: description. PF not staged.

### 12.3 MENUCTL -- Menu Control

- **Access:** OPEN, CHAIN key 1 (error 99), CLOSE -- once at report start.
- Fields used: header text areas. PF not staged.

### 12.4 SGM737RP -- Printer File

- **Access:** Output (F-spec O, entry 01).
- Definitions not staged; layout not provable.

### 12.5 ERD Diagram

See section 9A.2 (Figure 4).

---

## 13. Data Flow

1. **Menu -- SGM737:** direct call (S605 entry).
   (S585 entry: **Menu -- SBMPGM** the driver parameter naming SGM737 (and output queue
   context); **User data area (*LDA) -- SBMPGM** job name (positions 501-510) and
   job-queue override (positions 511-520); **GETQJ -- SBMPGM** resolved job queue, job
   description, output queue; **SBMPGM -- SGM737** direct call (INTERACT) or submitted
   'CALL SGM737' (batch).)
2. **MENUCTL -- SGM737:** header text at INIT.
3. **DATE10 -- SGM737:** current date with century (SCDATE).
4. **SDS -- SGM737:** submitting user ID (positions 254-263).
5. **SLMCCBL1 -- SGM737:** full record stream in ID order, one detail line per record.
6. **SLMCCT -- SGM737:** description per record (blank on failed chain).
7. **SGM737 -- SGM737RP:** header, detail lines, footer.
8. **SBMPGM -- MSGJOBQ** (S585 entry, batch path only): confirmation screen for the resolved job name.

---

## 14. User Interface Analysis

This module has **no interactive screens**. The user action is a single menu selection;
on the S585 driver path the only screen presented is the background job message screen
(batch path only).

---

## 15. Reports

| Report | Vehicle | Notes |
|---|---|---|
| LMS Course Unit Book List | SGM737 to SGM737RP | Full book register extract in ID order; six attributes per line (ID, resolved description, start month, book number, blueprint, status); header on every page; footer at end; current date and user ID carried by the report. Printed column layout: "Unable to determine from source code" (O-spec, printer file, and SLMCCBL1 not staged). |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| SBMPGM | Menu (S585 entry) | Batch print driver (Parameter 1 = SGM737) | Available (CTLSRC; staged template) |
| GETQJ | SBMPGM (S585 entry) | Resolve job queue / job description / output queue | Available (CTLSRC) |
| SGM737 | Menu (S605 direct); SBMPGM (S585, direct or SBMJOB) | Report program | Available (staged) |
| MSGJOBQ | SBMPGM (S585 entry) | Background job message screen | Available (CTLSRC) |
| DATE10 | SGM737 | Current date with century | Available (CTLSRC) |

### 16.2 Display / Printer Files

| File | Type | Used By |
|---|---|---|
| SGM737RP | Printer file | SGM737 (definition not staged) |

---

## 17. Error Handling

| Situation | Handling |
|---|---|
| MENUCTL chain fails | Error 99 set at CHAIN (no further action visible in staged source) |
| SLMCCT chain fails for a book's LMS Course Unit ID | Description left blank; the line is still written |
| SLMCCBL1 read fails / empty file | Loop not entered (file-end indicator 55); header and footer still written -- an empty report with no lines |
| Background job failure (S585 driver path) | Reported through the job log and the driver's MSGJOBQ screen; specific handling "Unable to determine from source code" beyond the driver's confirmation |

No user-facing error messages are defined in the staged SGM737 source.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None. No CLP wrapper is staged and no SGM580/GETUSR call exists in SGM737 or the staged driver logic (S585 entry) |
| Access control | Enforced by the calling menu and IBM i object authority over SGM737 (and over the driver for the S585 entry) |
| Data access | Read-only on SLMCCBL1, SLMCCT, and MENUCTL; the report writes only to the printer file |
| Job environment | S605: the report runs in the submitting user's job. S585: the background job runs under the submitting user's profile, job description, job queue, and output queue resolved by the driver |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  M[Music School Administration menu] --> P[SGM737]
  M -.-> D[SBMPGM batch print driver, S585 entry]
  D --> G[GETQJ]
  D -.-> P
  D --> MJ[MSGJOBQ]
  P --> D10[DATE10]
```

| Level | Program | Called By | Notes |
|---|---|---|---|
| 0 | Menu | -- | Entry point |
| 1 | SGM737 | Menu (S605) | Direct call (S585: via SBMPGM, direct or submitted batch job) |
| 2 | DATE10 | SGM737 | Current date with century |
| 1 | SBMPGM | Menu (S585) | Shared batch print driver, Parameter 1 = SGM737 (not in the S605 path) |
| 2 | GETQJ, MSGJOBQ | SBMPGM | Environment resolution, job message (S585 path only) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  M[Menu S605 direct call] --> P[SGM737]
  M -.-> D[SBMPGM, S585 entry]
  D --> G[GETQJ]
  D --> MJ[MSGJOBQ]
  P --> F1[SLMCCBL1]
  P --> F2[SLMCCT]
  P --> F3[MENUCTL]
  P --> F4[SGM737RP printer file]
  P --> D10[DATE10]
```

---

## 21. Logical Architecture

| Layer | Components | Notes |
|---|---|---|
| Presentation | None (S585 driver path: job message screen, batch path only) | Print module |
| Application | SGM737 (INIT / OVRFLW / PRTDTA) | Single OPM report program |
| Control | None for S605 (menu calls SGM737 directly); SBMPGM for the S585 entry | S585: environment resolution + dispatch |
| Data | SLMCCBL1 (source), SLMCCT, MENUCTL (references) | All read-only |
| Output | SGM737RP | Printer file, not staged |
| Shared services | DATE10, GETQJ, MSGJOBQ | CTLSRC utilities |

---

## 22. Diagram Index

| Figure | Topic | Section | Rendered image |
|---|---|---|---|
| Figure 1 | Process flow | 5.2 | `diagrams/fig1_process_flow.jpg` (to be rendered separately) |
| Figure 2 | Component dependency | 20 | `diagrams/fig2_component_graph.jpg` (to be rendered separately) |
| Figure 3 | Call hierarchy | 19 | `diagrams/fig3_call_hierarchy.jpg` (to be rendered separately) |
| Figure 4 | ERD | 9A.2 / 12.5 | `diagrams/fig4_erd.jpg` (to be rendered separately) |

---

## 23. Technical Observations

### 23.1 Code Complexity

Very low. Three small subroutines (INIT, OVRFLW, PRTDTA) and a single linear loop with
one chain lookup per record; no validation, no code translation.

### 23.2 Notable Patterns

- **SETLL *LOVAL full-scan extract** -- the idiomatic pattern for a complete register
  dump report in this codebase (same as SGM734).
- **Per-record chain with tolerant error (99)** -- the SLMCCT chain feeds the description
  column; a miss blanks the field instead of erroring.
- **Header re-write on page overflow** via the printer-file overflow indicator (01).
- **Working-field copy before WRITEDETAIL** -- register fields are copied positionally
  into working fields (WLBUSM, WLCDSC, WLBMTH, WLBBKN, WLBBPD, WLBSTS), implying the
  O-spec references the working fields.
- **Entry-point variants** -- no per-module CLP; the S605 menu calls SGM737 directly,
  while the S585 menu drives SBMPGM with the program name as a parameter.

### 23.3 Missing Documentation

- The report's output specification section (WRITEHEADER / WRITEDETAIL / WRITEFOOTER
  definitions) is not present in the staged 64-line member; the printed layout is
  "Unable to determine from source code."
- The SGM737RP printer file definition and the SLMCCBL1 file definition are not staged;
  the exact report population and layout cannot be confirmed.
- The PF definition of SLMCCT is not staged in this folder.
- The menu option number for this module is not present in the staged source.
- The staged SBMPGM member is the template (with &NAME/&QUE parameters); the per-option
  generated driver is the compiled form -- its behaviour for the S585 entry (Parameter 1
  = SGM737) is exactly as documented in section 3.1 and section 8 (BR-010 to BR-013).
  The S605 entry does not use the driver.

### 23.4 Commented-out / removed code

- No commented-out (column-7 '- ') code lines were found in the staged SGM737 source.
- RPG header: "Created On 13/08/2026", "Created By Janice Tay", "Yamaha Req: Printing of
  LMS Course Unit Book List".
- Relationship note (observation, not a defect): SGM737 and SGM734 (S584) are near-
  sibling report programs created a day apart, but SGM737 adds the SLMCCT description
  chain and reads SLMCCBL1 rather than SLMCCT; they must be maintained and migrated as
  separate programs.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SLMCCBL1 | Read (SETLL *LOVAL, sequential) | Not found (definition not staged; usage confirmed in SGM737) |
| SLMCCT | Read (chain) | Available (SCSRC; PF not staged, usage confirmed in SGM737) |
| MENUCTL | Read (chain) | Available (CTLSRC) |
| SGM737RP | Write (printer) | Not found (printer file definition not staged) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SBMPGM | Batch print driver (S585 entry only) | Available (CTLSRC; staged template) |
| SGM737 | Report program | Available (staged) |
| GETQJ | Job environment resolution | Available (CTLSRC) |
| MSGJOBQ | Job message screen | Available (CTLSRC) |
| DATE10 | Current date with century | Available (CTLSRC) |
| SGM580 | (NOT called by this module) | Available (SCSRC) -- listed for contrast |

### A.3 Display Files

None (print module; the driver's MSGJOBQ screen belongs to the shared utility).

### A.4 Printer Files

| Printer File | Availability |
|---|---|
| SGM737RP | Not found (referenced, definition not staged) |

### A.5 Summary

1 staged report source for the module; 1 staged driver template (SBMPGM, S585 entry
only) with 3 shared utilities on that path; 3 input database files (read-only); 2
not-found dependencies (SLMCCBL1 definition, SGM737RP definition). No CLP wrapper exists
for this module (S605 entry: menu calls SGM737 directly).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM737.rpg | 64 | 01_SOURCE_FILE\SGM737_Print_LMS_Course_Unit_Book_List\SGM737.rpg |
| SBMPGM.CLP | 52 | 01_SOURCE_FILE\_SUBPROGRAMS\SBMPGM\SBMPGM.CLP (shared template, S585 entry only) |

Full text remains in the staged source folder; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Standard | Notes |
|---|---|---|---|
| 2.0 | December 2026 | Business View v2 (S501-S600 batch) | Generated from staged OPM source; markdown only; mermaid source blocks in-document |
| 2.1 | December 2026 | Business View v2 (S601-S765 batch) | Copied+adapted from S585 set (585_Print_LMS_Course_Unit_Book_List\SGM737); S-No metadata updated to S605; entry-point difference documented (S605 menu calls SGM737 directly; S585 menu used the SBMPGM driver, Parameter 1 = SGM737); report logic unchanged |

---

## Appendix D: Program Call Matrix

### D.1 SBMPGM (S585 entry: Parameter 1 = SGM737; not in the S605 entry path)

| Target | Purpose | Where Staged |
|---|---|---|
| GETQJ | Environment resolution | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| SGM737 | Report program | 01_SOURCE_FILE\SGM737_Print_LMS_Course_Unit_Book_List\ |
| MSGJOBQ | Job message screen | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### D.2 SGM737 (1 external call)

| Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Current date with century | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### D.3 Summary Statistics

- Total programs in the S605 call tree: 2 (SGM737, DATE10); the S585 driver path adds
  SBMPGM, GETQJ, MSGJOBQ (5 in total)
- Total display files: 0 module screens
- Total database files: 3 input (read-only) + 1 printer output
- Not found: SGM737RP (printer file definition), SLMCCBL1 (file definition)

---

*End of SGM737 Complete Functional Specification (Business View v2.1) | December 2026*

# SGM734 -- Print LMS Course Unit List
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** 01 -- Music School Administration | **Module:** LMS (S604)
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

SGM734 is the Print LMS Course Unit List report for the Yamaha Music (Asia) AS/400
School Administration System. It produces a printed listing of the **entire** LMS Course
Unit register (SLMCCT): no selection screen, no filter, every record printed in ascending
ID order with six attributes per line (ID, description, abbreviation, course unit
reference, LMS class type, status).

The report has no interactive screens. The S604 menu option calls SGM734 directly in the
calling job. The same report is also reachable under S584, where the menu invokes the
shared batch print driver SBMPGM naming SGM734 as the program to run (Parameter 1 =
SGM734); the driver resolves the submitting user's job name, job queue, job description,
and output queue (with optional user-data-area overrides) and then runs SGM734 either
synchronously (INTERACT job description) or as a background batch job, afterwards
displaying the standard background job message screen. The selection and report logic is
identical in both entries.

No CL wrapper for this module is staged, and no authentication program call exists in the
staged entry point; access is enforced by the calling menu and IBM i object authority.

**Provenance:** This S604 set was copied+adapted from the S584 set
(584_Print_LMS_Course_Unit_List); S-No metadata and entry-point notes updated for S604.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SGM734 | RPG OPM | 62 | BIBASSRC/SCSRC | Report program (header + full register extract + footer) |
| SBMPGM | CLP (template) | 52 | BIBASSRC/CTLSRC | Shared batch print driver -- S584 entry only (Parameter 1 = SGM734); not in the S604 entry path |
| SGM734RP | DDS PRINTER | -- | -- | Printer file -- referenced, definition not staged |

### 1.2 Scope

This document covers the staged report program SGM734 and the staged driver template
SBMPGM (S584 entry). The report's output specification section (header/detail/footer field
positions) and the SGM734RP printer file definition are not staged; the printed layout is
"Unable to determine from source code." No CL wrapper exists for this module (the S604
menu invokes SGM734 directly; the S584 menu invokes the shared driver).

---

## 2. Program Overview

### 2.1 SGM734 -- Report RPG

| Attribute | Value |
|---|---|
| Program Name | SGM734 |
| Program Type | OPM RPG (fixed format) |
| Library | BIBASSRC/SCSRC |
| Lines | 62 |
| Purpose | Print the complete LMS Course Unit register to printer file SGM734RP |
| Entry Parameters | None |
| Subroutines | INIT (header text, date, user id), OVRFLW (page overflow), PRTDTA (data extract) |
| Files Accessed | MENUCTL (R, chain), SLMCCT (R, keyed), SGM734RP (O, printer, entry 01) |
| External Calls | DATE10 (current date with century) |
| Created | 12/08/2026 by Janice Tay (per RPG header comment) |

### 2.2 SBMPGM -- Batch Print Driver (staged template, S584 entry only)

| Attribute | Value |
|---|---|
| Program Name | SBMPGM |
| Program Type | CL (Control Language), staged as the source template |
| Library | BIBASSRC/CTLSRC |
| Lines | 52 |
| Purpose | Resolve the user's print environment and run or submit the named report program (&NAME; here SGM734). Used by the S584 menu entry; the S604 menu entry calls SGM734 directly |
| Entry Parameters | &NAME (program to run; SGM734 for this module), &QUE (output queue context) |
| External Calls | GETQJ (resolve job queue / job description / output queue), MSGJOBQ (job message screen) |
| Auth Check | None in the driver source |

### 2.3 CL Wrapper

None. No CLP is staged for this module; the S604 menu invokes SGM734 directly (the S584
menu invokes the shared driver SBMPGM) (S601-S765 instruction 10.4 -- no-CLP-wrapper rule).

---

## 3. Functional Specification

### 3.1 Menu Entry -- Direct Call (S604) and SBMPGM Driver Path (S584)

| Field | Description |
|---|---|
| Function Name | S604: menu calls SGM734 directly. S584: SBMPGM (Parameter 1 = SGM734) |
| Description | S604 entry: SGM734 starts in the calling job with no environment resolution. S584 entry (documented below): the driver resolves the submitting user's print environment and dispatches the report |
| Trigger | Menu option selection (Print LMS Course Unit List) |
| Processing | 1. Read the job name from the user data area (*LDA positions 501-510); when absent, use the program name (SGM734). 2. Read an optional job-queue override (*LDA positions 511-520). 3. Call GETQJ to resolve the user's job queue, job description, and output queue; apply the override queue when present. 4. If the resolved job description is INTERACT, CALL PGM(SGM734) in the current job. 5. Otherwise SBMJOB with request data 'CALL SGM734', the resolved job description, job queue, and output queue, library list *JOBD, and message queue *WRKSTN. 6. CALL MSGJOBQ with the resolved job name. |
| Programs Called | GETQJ, SGM734 (direct or via SBMJOB), MSGJOBQ |
| Error Conditions | No explicit error handling in the staged driver source |

### 3.2 SGM734 -- Initialisation (INIT)

| Field | Description |
|---|---|
| Function Name | INIT |
| Description | Prepares the report header data |
| Processing | 1. Open MENUCTL, chain key 1 (error 99 on failure), close it -- loads the header text areas. 2. Call DATE10 to fetch the current system date with century into SCDATE (8 digits). The submitting user ID is read from the system display data structure (positions 254-263) via the declared display data structure USERID. |
| Files Used | MENUCTL (chain) |
| Programs Called | DATE10 |

### 3.3 SGM734 -- Data Extract (PRTDTA)

| Field | Description |
|---|---|
| Function Name | PRTDTA |
| Description | Prints every record in the LMS Course Unit register |
| Processing | 1. WRITEHEADER (report header). 2. SETLL SLMCCT *LOVAL (position at the first record). 3. READ SLMCCT; loop while not at file end (indicator 55): run OVRFLW; blank the six working fields then copy the record's LMS Course Unit ID, description, abbreviation, course unit reference, LMS class type, and status into them (WLCNID, WLCDSC, WLCABM, WLCUSM, WLCCTY, WLMSTS); WRITEDETAIL; READ the next record. |
| Files Used | SLMCCT (positioned + sequential read), SGM734RP (write) |

### 3.4 SGM734 -- Page Overflow (OVRFLW)

| Field | Description |
|---|---|
| Function Name | OVRFLW |
| Description | Handles page breaks |
| Processing | If the page-overflow indicator (01) is set, write the report header again and reset the indicator. Called before every detail line. |
| Files Used | SGM734RP (write) |

### 3.5 SGM734 -- Footer

| Field | Description |
|---|---|
| Function Name | Mainline tail |
| Description | After PRTDTA, WRITEFOOTER is called once, then the program returns. |
| Files Used | SGM734RP (write) |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Batch Driver (SBMPGM, S584 entry only) | Resolve print environment; run or submit the report | Menu selection, user data areas | Report job + confirmation screen | GETQJ, MSGJOBQ |
| Initialisation (INIT) | Load header text, date, user id | -- | Ready report header | MENUCTL, DATE10 |
| Data Extract (PRTDTA) | Read the full register; emit detail lines | SLMCCT records | Detail lines on SGM734RP | SLMCCT, SGM734RP |
| Page Overflow (OVRFLW) | Re-write the header on new pages | Page indicator | Header re-write | SGM734RP |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects Print LMS Course Unit List. The S604 menu option calls SGM734
   directly in the calling job. (S584 entry: the menu calls SBMPGM, which reads the job
   name and job-queue override from the user data area (defaults to the program name),
   resolves the user's output queue, job description, and job queue via GETQJ, applies
   any override, and then either runs SGM734 directly in the current job (INTERACT job
   description) or submits 'CALL SGM734' as a background job with the resolved
   environment, then shows the job message screen for the resolved job name.)
2. SGM734 runs INIT: chains MENUCTL (key 1) for the header text, calls DATE10 for the
   current date with century, and reads the submitting user ID.
3. PRTDTA writes the report header, positions SLMCCT at the first record, and loops to
   the end of file: for each record it checks page overflow (re-writing the header on a
   new page), copies the six unit fields into the working fields, and writes one detail
   line.
4. WRITEFOOTER is called once after the loop and the program returns. The printed list
   lands on the user's output queue.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu option Print LMS Course Unit List selected] --> B[Menu calls SGM734 directly in the calling job]
  B --> I[SGM734 initialises: menu header text, current date, user ID]
  I --> J[Write report header]
  J --> K[Position LMS Course Unit register at first record]
  K --> L[Read next record]
  L --> M{More records}
  M -- Yes --> N[Write detail line, check page overflow, re-write header on new page]
  N --> L
  M -- No --> O[Write report footer and end]
```

> Note: for the S584 entry the flow between the menu and SGM734 is instead the SBMPGM
> driver path (user data area override, GETQJ resolution, INTERACT run or background
> submission, job message screen) as documented in BR-009 to BR-012.

---

## 6. Decision Logic

### 6.1 Driver Dispatch (S584 SBMPGM entry)

The S604 entry has no dispatch decision: the menu calls SGM734 directly in the calling
job. The table below documents the S584 driver path.

| Condition | Action |
|---|---|
| Resolved job description = INTERACT | CALL SGM734 directly in the current job |
| Resolved job description is any batch description | SBMJOB 'CALL SGM734' with resolved environment |
| Job-queue override present in user data area (positions 511-520) | Override queue used instead of the GETQJ-resolved queue |
| Job name override absent (positions 501-510) | Program name SGM734 used as the job name |
| After either dispatch path (background path) | MSGJOBQ shown for the resolved job name |

### 6.2 Report Loop

| Condition | Action |
|---|---|
| Page indicator 01 set | Header re-written, indicator reset (OVRFLW) |
| Record read successfully | Six fields copied to working fields; detail line written |
| File end (indicator 55) | Loop ends; footer written; program returns |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Menu (S604) | Option selected | SGM734 running in the calling job |
| Menu (S584) | Option selected | Driver resolving environment |
| Driver (S584) | INTERACT job description | Report running in current job |
| Driver (S584) | Batch job description | Report submitted as background job; confirmation screen |
| Report INIT | Program start | Report data extract |
| Report PRTDTA | Each record | Detail line written; page header re-written on overflow |
| Report end | File end | Footer written; program returns; user at menu |

---

## 8. Business Rules

The full business rules for this module (embedded verbatim from
`SGM734-Business-Rules-Wiki.md`, section 4):

### BR-001: No CLP Wrapper and No In-Module Authentication Call

**Rule:** The staged entry point for this module contains no CL wrapper and no call to an
authorisation program. The S604 menu calls SGM734 directly and the report performs no
school user or group check. Access is enforced by the calling menu and by IBM i object
authority over SGM734. (Under the S584 driver entry, the staged driver template SBMPGM
also performs no authorisation check.)

Source: staged SGM734_Print_LMS_Course_Unit_List folder contains SGM734.rpg only (no CLP); SGM734.rpg contains no CALL to any auth program; S601-S765 instructions section 10.4.

### BR-002: The Listing Covers the Entire Register, Unfiltered

**Rule:** The report lists every record in the LMS Course Unit register, in ascending ID
order, with no selection screen and no status filter. The report program positions the
file at the lowest value (SETLL *LOVAL) and reads sequentially to the end of file,
printing one detail line per record.

Source: SGM734.rpg lines 43-61.

### BR-003: Each Detail Line Carries Six Unit Attributes

**Rule:** Each printed line shows the LMS Course Unit ID, its description, its
abbreviation, its course unit reference, its LMS class type, and its status, taken
directly from the register record. No code-to-text translation is applied: class type and
status are printed as stored codes. The exact column layout is defined by the report's
output specification, which is not staged (see BR-006).

Source: SGM734.rpg lines 47-59.

### BR-004: The Report Header Is Written Before the Lines and on Every New Page

**Rule:** A report header is written before the first detail line and again at the top of
every subsequent page (page-overflow re-write, indicator 01).

Source: SGM734.rpg line 42 (WRITEHEADER in PRTDTA), lines 34-39 (OVRFLW).

### BR-005: A Report Footer Is Written at the End

**Rule:** A report footer is written once after the last detail line.

Source: SGM734.rpg line 20.

### BR-006: The Report Layout Is Defined by the Printer File, Not Staged Here

**Rule:** The actual printed layout (header captions, column positions, footer text) is
defined by the output specifications of the report and the printer file SGM734RP. The
staged RPG references the output names WRITEHEADER, WRITEDETAIL, and WRITEFOOTER, but the
output specification section and the printer file definition are not staged. The six
detail values are provable (BR-003); the visual layout is "Unable to determine from
source code."

Source: SGM734.rpg references WRITEHEADER/WRITEDETAIL/WRITEFOOTER (lines 20, 36, 42, 59)
with no O-spec section in the staged file; printer file SGM734RP not staged.

### BR-007: The Report Carries the Current Date and the User ID

**Rule:** Initialisation fetches the current system date with century (DATE10 into
SCDATE, 8 digits) and the program reads the submitting user's ID from the system display
data structure (positions 254-263) for use in the report.

Source: SGM734.rpg lines 12-13 (USERID from SDS), lines 30-31 (CALL DATE10).

### BR-008: The Report Header Text Is Loaded From the Menu Control File

**Rule:** At initialisation the report chains the shared menu control file (key 1, error
99 on failure) to obtain the header text (school name / screen title) for the report
header area.

Source: SGM734.rpg lines 27-29.

> **Entry-path note (S604):** The S604 menu option calls SGM734 directly, so the
> following driver rules (BR-009 to BR-012) describe the SBMPGM batch print driver path
> used by the S584 entry for the same report. They are retained for completeness; for the
> S604 direct entry the report runs in the menu's calling job and no background submission
> or driver confirmation occurs.

### BR-009: The Driver Runs the Report Synchronously When the Job Description Is INTERACT

**Rule:** When the submitting user's resolved job description is 'INTERACT', the driver
calls the report program directly in the current (interactive) job instead of submitting
a batch job.

Source: SBMPGM.CLP (IF &JOBD *EQ 'INTERACT' CALL PGM(&NAME)).

### BR-010: The Driver Submits a Background Job Otherwise

**Rule:** Otherwise, the driver submits the report as a background job: it builds the
request data 'CALL SGM734' and submits it with the resolved job description, job queue,
and output queue, library list from the job description, and message queue set to the
workstation.

Source: SBMPGM.CLP (SBMJOB ... RQSDTA('CALL SGM734') INLLIBL(*JOBD) MSGQ(*WRKSTN)).

### BR-011: The Driver Resolves the Print Environment From the User's Setup

**Rule:** Before dispatching, the driver reads the job name (positions 501-510) and the
optional job-queue override (positions 511-520) from the user data area (*LDA), and
resolves the user's job queue, job description, and output queue via GETQJ. When the job
name is absent, the program name (SGM734) is used.

Source: SBMPGM.CLP (RTVDTAARA *LDA 501-10 and 511-10; CALL GETQJ; override logic).

### BR-012: Job Confirmation Is Shown After Submission

**Rule:** After submitting the background job, the driver displays the standard
background-job message screen for the resolved job name.

Source: SBMPGM.CLP (CALL MSGJOBQ with the resolved job name).

---

## 9. User Stories

The full user stories for this module (embedded verbatim from
`SGM734-User-Stories.md`):

### US-001 | Print the Full LMS Course Unit List

**As a** LMS administrator,
**I want to** produce a printed listing of the entire LMS Course Unit register from the
menu,
**so that** I (or management) can review the complete set of LMS course units on paper.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**
- Given I select the menu option, when the report starts, then no selection
  screen is shown and the report runs immediately.
- Given the register contains N LMS Course Unit records, when the report completes, then
  the printed list contains one line for every record, in ascending LMS Course Unit ID
  order.
- Given a record has class type or status codes, when it is printed, then the codes are
  shown exactly as stored (no text translation is applied).
- Given the list spans more than one page, when a page breaks, then the report header is
  repeated at the top of the new page and a footer appears after the final line.
- Given I select the menu option, when the report runs, then the register is not modified
  in any way.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005

> **Entry-path note (S604):** US-002 and US-003 describe the SBMPGM driver path used by
> the S584 entry for the same report. For the S604 direct entry the report runs in the
> menu's calling job and no separate job submission or driver confirmation occurs.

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
  program name (SGM734) is used as the job name.

**Business Rules Covered:** BR-009, BR-010, BR-011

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

**Business Rules Covered:** BR-012

---

## 9A. Embedded ERD (Business View)

The full ERD content of `SGM734-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

This is a print-only module with a single business data source: the LMS Course Unit
register (SLMCCT), read in full and unfiltered. The menu control file supplies the report
header text. The output goes to the printer file SGM734RP, whose definition is not staged.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS Course Unit | SLMCCT | LMS Course Unit ID | Sole report data source -- entire register read in ID order |
| System Control | MENUCTL | Control Key (1) | Report header text (school name / screen title) |
| Report Output | SGM734RP | (printer file) | Printed list; definition not staged |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LMS_COURSE_UNIT {
        char LmsCourseUnitId PK
        char Description
        char Abbreviation
        char CourseUnitReference
        char LmsClassType
        char Status
    }
    SYSTEM_CONTROL {
        num ControlKey PK
        char ScreenTitle
    }
    SYSTEM_CONTROL ||--o{ LMS_COURSE_UNIT : "labels the report header"
```

### 9A.3 Entity Definitions

#### 9A.3.1 LMS Course Unit (SLMCCT)

**Purpose:** The register of LMS course units. Each record carries the unit identifier,
its description, its abbreviation, its parent course unit reference, its LMS class type,
and its status. The report prints every record. Field types are inferred from the staged
RPG; the PF is not staged.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 | Unique unit identifier; the report is listed in this order |
| Description | Character 33 | Description of the unit |
| Abbreviation | Character 8 | Abbreviation of the unit |
| Course Unit Reference | Character 8 | Abbreviation of the parent course unit |
| LMS Class Type | Character 10 | Class type code, printed as stored (no translation) |
| Status | Character 1 | Status code, printed as stored (no translation) |

#### 9A.3.2 System Control (MENUCTL)

**Purpose:** Shared screen header store; chained once at report start (key 1, error 99)
to fill the report header text areas.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | Numeric 1,0 | Fixed value 1 for this chain |
| Screen Title / School Name | Character 40+78 | Header text shown on the report header |

#### 9A.3.3 Report Output (SGM734RP)

**Purpose:** Printer file receiving the report (F-spec entry 01). The six values placed
on each detail line are provable from the staged RPG (ID, description, abbreviation,
course unit reference, LMS class type, status); column positions, headings, and captions
are "Unable to determine from source code" (definition not staged).

### 9A.4 Relationship Descriptions

| From | To | Relationship | How it is used |
|---|---|---|---|
| LMS Course Unit | Report Output | One-to-many (read) | Every register record produces exactly one detail line on the report, in ID order. |
| System Control | Report Output | Display-only | Chained at report start; supplies the header text. Not a data relationship. |

### 9A.5 Key Design Notes

1. **Single-source report.** All printed data comes from one register; no joins or
   lookups in the report program.
2. **Read-only module.** SLMCCT is positioned and read only.
3. **Unfiltered full extract.** The report is a complete data dump of the register,
   including inactive records; the status code is printed as-is.
4. **Code-to-text translation is absent.** The report does not call the table lookup
   utility; codes are printed exactly as stored.

### 9A.6 Known Gaps and Migration Notes

- The PF definition for SLMCCT is not staged; field types are inferred from staged RPG
  usage. The full key structure and any additional fields are "Unable to determine from
  source code."
- The report's output specification section and the SGM734RP printer file definition are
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
| LMS Course Unit record | SLMCCT | Read-only | The report subject; never modified |
| Menu Control | MENUCTL | Read-only | Report header text |
| Report Line | SGM734RP | Output artifact | Six unit attributes per line |

---

## 12. Database Analysis

### 12.1 SLMCCT -- LMS Course Unit Register

- **Access:** Keyed file (F-spec K); SETLL *LOVAL, then sequential READ to file end.
- **Filter:** None -- the entire register is read.
- Fields used: LMS Course Unit ID, description, abbreviation, course unit reference, LMS
  class type, status. PF not staged; full layout is "Unable to determine from source
  code."

### 12.2 MENUCTL -- Menu Control

- **Access:** OPEN, CHAIN key 1 (error 99), CLOSE -- once at report start.
- Fields used: header text areas. PF not staged.

### 12.3 SGM734RP -- Printer File

- **Access:** Output (F-spec O, entry 01).
- Definitions not staged; layout not provable.

### 12.4 ERD Diagram

See section 9A.2 (Figure 4).

---

## 13. Data Flow

Items 1 to 4 below apply to the S584 driver path only; for the S604 entry the menu passes
nothing to SGM734 (no entry parameters).

1. **Menu -- SBMPGM (S584):** the driver parameter naming SGM734 (and output queue context).
2. **User data area (*LDA) -- SBMPGM (S584):** job name (positions 501-510), job-queue
   override (positions 511-520).
3. **GETQJ -- SBMPGM (S584):** resolved job queue, job description, output queue.
4. **SBMPGM -- SGM734 (S584):** direct call (INTERACT) or submitted 'CALL SGM734' (batch).
5. **MENUCTL -- SGM734:** header text at INIT.
6. **DATE10 -- SGM734:** current date with century (SCDATE).
7. **SDS -- SGM734:** submitting user ID (positions 254-263).
8. **SLMCCT -- SGM734:** full record stream in ID order, one detail line per record.
9. **SGM734 -- SGM734RP:** header, detail lines, footer.
10. **SBMPGM -- MSGJOBQ (S584, batch path):** confirmation screen for the resolved job name.

---

## 14. User Interface Analysis

This module has **no interactive screens**. The user action is a single menu selection;
for the S604 direct entry no screen is presented at all. For the S584 driver entry, the
only screen presented is the driver's background job message screen (batch path only).

---

## 15. Reports

| Report | Vehicle | Notes |
|---|---|---|
| LMS Course Unit List | SGM734 to SGM734RP | Full register extract, ID order, six attributes per line; header on every page; footer at end; current date and user ID carried by the report. Printed column layout: "Unable to determine from source code" (O-spec and printer file not staged). |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| SBMPGM | Menu (S584 entry only) | Batch print driver (Parameter 1 = SGM734) | Available (CTLSRC; staged template) |
| GETQJ | SBMPGM (S584) | Resolve job queue / job description / output queue | Available (CTLSRC) |
| SGM734 | Menu (S604 direct); SBMPGM direct or SBMJOB (S584) | Report program | Available (staged) |
| MSGJOBQ | SBMPGM (S584) | Background job message screen | Available (CTLSRC) |
| DATE10 | SGM734 | Current date with century | Available (CTLSRC) |

### 16.2 Display / Printer Files

| File | Type | Used By |
|---|---|---|
| SGM734RP | Printer file | SGM734 (definition not staged) |

---

## 17. Error Handling

| Situation | Handling |
|---|---|
| MENUCTL chain fails | Error 99 set at CHAIN (no further action visible in staged source) |
| SLMCCT read fails / empty register | Loop not entered (file-end indicator 55); header and footer still written -- an empty report with no lines |
| Background job failure (S584 driver path) | Reported through the job log and the driver's MSGJOBQ screen; specific handling "Unable to determine from source code" beyond the driver's confirmation |
| Calling job failure (S604 direct path) | Reported through the calling job log; specific handling "Unable to determine from source code" |

No user-facing error messages are defined in the staged SGM734 source.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None. No CLP wrapper is staged and no SGM580/GETUSR call exists in SGM734 (nor in the staged driver template used by the S584 entry) |
| Access control | Enforced by the calling menu and IBM i object authority over SGM734 |
| Data access | Read-only on SLMCCT and MENUCTL; the report writes only to the printer file |
| Job environment | S604: the report runs in the menu's calling job. S584 entry: the background job runs under the submitting user's profile, job description, job queue, and output queue resolved by the driver |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  M1[Menu S604] --> P[SGM734]
  M2[Menu S584] --> D[SBMPGM batch print driver]
  D --> G[GETQJ]
  D --> P2[SGM734 direct call or via SBMJOB]
  D --> MJ[MSGJOBQ]
  P --> D10[DATE10]
```

| Level | Program | Called By | Notes |
|---|---|---|---|
| 0 | Menu | -- | Entry point (S604 direct; S584 via SBMPGM) |
| 1 | SGM734 | Menu (S604) | Direct call in the calling job |
| 1 | SBMPGM | Menu (S584) | Shared batch print driver, Parameter 1 = SGM734 |
| 2 | GETQJ, MSGJOBQ | SBMPGM (S584) | Environment resolution, job message |
| 2 | SGM734 | SBMPGM (S584) | Direct call (INTERACT) or submitted batch job |
| 3 | DATE10 | SGM734 | Current date with century |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  M1[Menu S604] --> P[SGM734]
  M2[Menu S584] --> D[SBMPGM]
  D --> P
  D --> G[GETQJ]
  D --> MJ[MSGJOBQ]
  P --> F1[SLMCCT]
  P --> F2[MENUCTL]
  P --> F3[SGM734RP printer file]
  P --> D10[DATE10]
```

---

## 21. Logical Architecture

| Layer | Components | Notes |
|---|---|---|
| Presentation | None (S584 driver job message screen only, batch path) | Print module |
| Application | SGM734 (INIT / OVRFLW / PRTDTA) | Single OPM report program |
| Control | S604: none (menu calls SGM734 directly, no per-module CLP). S584: SBMPGM (shared driver) | S584: environment resolution + dispatch |
| Data | SLMCCT (source), MENUCTL (reference) | All read-only |
| Output | SGM734RP | Printer file, not staged |
| Shared services | DATE10, GETQJ, MSGJOBQ | CTLSRC utilities |

---

## 22. Diagram Index

| Figure | Topic | Section | Rendered image |
|---|---|---|---|
| Figure 1 | Process flow | 5.2 | `diagrams/fig1_process_flow.jpg` (to be rendered separately) |
| Figure 2 | Component dependency | 20 | `diagrams/fig2_component_graph.jpg` (to be rendered separately) |
| Figure 3 | Call hierarchy | 19 | `diagrams/fig3_call_hierarchy.jpg` (to be rendered separately) |
| Figure 4 | ERD | 9A.2 / 12.4 | `diagrams/fig4_erd.jpg` (to be rendered separately) |

---

## 23. Technical Observations

### 23.1 Code Complexity

Very low. Three small subroutines (INIT, OVRFLW, PRTDTA) and a single linear loop; no
validation, no lookups beyond the header chain.

### 23.2 Notable Patterns

- **SETLL *LOVAL full-scan extract** -- the idiomatic pattern for a complete register
  dump report in this codebase.
- **Header re-write on page overflow** via the printer-file overflow indicator (01).
- **Working-field copy before WRITEDETAIL** -- the six register fields are copied
  positionally into working fields (WLCNID, WLCDSC, WLCABM, WLCUSM, WLCCTY, WLMSTS),
  implying the O-spec references the working fields.
- **Dual entry for one report** -- no per-module CLP; the S604 menu drives SGM734
  directly while the S584 menu drives the shared SBMPGM with the program name as a
  parameter.

### 23.3 Missing Documentation

- The report's output specification section (WRITEHEADER / WRITEDETAIL / WRITEFOOTER
  definitions) is not present in the staged 62-line member; the printed layout is
  "Unable to determine from source code."
- The SGM734RP printer file definition is not staged.
- The PF definition of SLMCCT is not staged in this folder.
- The menu option number for this module is not present in the staged source.
- The staged SBMPGM member is the template (with &NAME/&QUE parameters); the per-option
  generated driver is the compiled form -- its behaviour for the S584 entry is exactly as
  documented in sections 3.1 and 8 (BR-009 to BR-012). The S604 entry does not use the
  driver.

### 23.4 Commented-out / removed code

- No commented-out (column-7 '- ') code lines were found in the staged SGM734 source.
- RPG header: "Created On 12/08/2026", "Created By Janice Tay", "Yamaha Req: Printing of
  LMS Course Unit List".

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SLMCCT | Read (SETLL *LOVAL, sequential) | Available (SCSRC; PF not staged, usage confirmed in SGM734) |
| MENUCTL | Read (chain) | Available (CTLSRC) |
| SGM734RP | Write (printer) | Not found (printer file definition not staged) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SBMPGM | Batch print driver (S584 entry only) | Available (CTLSRC; staged template) |
| SGM734 | Report program | Available (staged) |
| GETQJ | Job environment resolution | Available (CTLSRC) |
| MSGJOBQ | Job message screen | Available (CTLSRC) |
| DATE10 | Current date with century | Available (CTLSRC) |
| SGM580 | (NOT called by this module) | Available (SCSRC) -- listed for contrast |

### A.3 Display Files

None (print module; the driver's MSGJOBQ screen belongs to the shared utility).

### A.4 Printer Files

| Printer File | Availability |
|---|---|
| SGM734RP | Not found (referenced, definition not staged) |

### A.5 Summary

1 staged report source for the module + 1 staged driver template; 3 shared utilities;
2 input database files (read-only); 1 not-found dependency (SGM734RP definition). No CLP
wrapper exists for this module.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM734.rpg | 62 | 01_SOURCE_FILE\SGM734_Print_LMS_Course_Unit_List\SGM734.rpg |
| SBMPGM.CLP | 52 | 01_SOURCE_FILE\_SUBPROGRAMS\SBMPGM\SBMPGM.CLP (shared template) |

Full text remains in the staged source folder; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Standard | Notes |
|---|---|---|---|
| 2.0 | December 2026 | Business View v2 (S501-S600 batch) | Generated for S584 from staged OPM source; markdown only; mermaid source blocks in-document |
| 2.0 | December 2026 | Business View v2 (S601-S765 batch) | Copied+adapted from S584 set for S604: S-No metadata S584 to S604; entry-point notes (S604 direct menu call vs S584 SBMPGM driver, Parameter 1 = SGM734) |

---

## Appendix D: Program Call Matrix

### D.1 SBMPGM (S584 entry: Parameter 1 = SGM734)

| Target | Purpose | Where Staged |
|---|---|---|
| GETQJ | Environment resolution | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| SGM734 | Report program | 01_SOURCE_FILE\SGM734_Print_LMS_Course_Unit_List\ |
| MSGJOBQ | Job message screen | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### D.2 SGM734 (1 external call)

| Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Current date with century | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### D.3 Summary Statistics

- Total programs in call tree: 5 (SBMPGM, GETQJ, SGM734, MSGJOBQ, DATE10)
- Total display files: 0 module screens
- Total database files: 2 input (read-only) + 1 printer output
- Not found: SGM734RP (printer file definition)

---

*End of SGM734 Complete Functional Specification (Business View v2.0) | December 2026*

# STC801 -- Download Medical Reimbursement Rec
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** 1 -- Music School Administration | **Module:** Teacher (Medical Reimbursement)
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400
> **Generated:** December 2026

---

## Diagram Files

The following diagrams are provided in this document as Mermaid source blocks plus
placeholders showing exactly where the rendered image should be inserted. Images are to be
created separately.

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 12.3 |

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

STC801CL/STC801/STC801JQ is the Download Medical Reimbursement Rec module for the Yamaha
Music (Asia) AS/400 School Administration System. It is a selection and batch-submission
module. The interactive program (STC801) presents a single screen (SCRN1) where the user
chooses a process month, selects one or more of four teacher medical reimbursement record
downloads, and optionally schedules the run at a future date and time. A prerequisite is
that the logged-in user has an email address on file (checked via the shared utility
SGM670); without one, the module refuses to run.

After validation, the CL controller (STC801CL) submits the batch job (STC801JQ) to a
background job queue resolved from system option 8228, and returns to the menu immediately.
STC801JQ is a dispatcher: it calls one sub-batch program per selected download
(STC811JQ, STC814JQ, STC815JQ, STC816JQ). The four sub-batch programs were **not staged**
for this batch; their outputs, destinations, and data sources are Unable to determine from
source code.

The interactive program reads only the screen control file (MENUCTL) and the user profile
file (MENUPRF). It does not read or write any medical reimbursement data file.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC801CL | CLP | 65 | BIBASSRC/SCSRC | CL controller -- launch RPG, then submit batch job STC801JQ |
| STC801 | RPG OPM | 289 | BIBASSRC/SCSRC | Selection and validation screen |
| STC801FM | DDS DSPF | 95 | BIBASSRC/SCSRC | Display file (SCRN1 selection) |
| STC801JQ | CLP | 32 | BIBASSRC/SCSRC | Batch dispatcher -- calls one sub-batch program per selected download |
| STC811JQ | (batch) | (n/a) | -- | Benefit List 1 download -- NOT STAGED |
| STC814JQ | (batch) | (n/a) | -- | Benefit List 2 download -- NOT STAGED |
| STC815JQ | (batch) | (n/a) | -- | Deletion List download -- NOT STAGED |
| STC816JQ | (batch) | (n/a) | -- | Changes List download -- NOT STAGED |

### 1.2 Scope

This document covers all staged source members for the STC801 family (STC801CL, STC801,
STC801FM, STC801JQ) and the documented call tree. The four sub-batch programs
(STC811JQ/STC814JQ/STC815JQ/STC816JQ) are referenced by STC801JQ but were not staged;
their behaviour is marked "Unable to determine from source code." External dependencies
(SGM670, MENU16, MSGJOBQ, and the date utilities) are catalogued in Appendix A.

---

## 2. Program Overview

### 2.1 STC801CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC801CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 65 |
| Purpose | Launches the STC801 selection screen; on OK, resolves the job queue from system option 8228 and submits STC801JQ as a batch job (immediately or at a schedule), then notifies via MSGJOBQ |
| Entry Parameters | None |
| External Calls | STC801 (selection screen), MENU16 (job queue lookup), SBMJOB STC801JQ (batch), MSGJOBQ (notification) |
| Auth Check | None -- STC801CL does NOT call SGM580 or any school-user authority gate |

### 2.2 STC801 -- Selection RPG

| Attribute | Value |
|---|---|
| Program Name | STC801 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 289 |
| Purpose | Displays SCRN1; verifies the user has an email address; validates process month, download selection, and schedule date/time; returns OK/KA to the CLP |
| Entry Parameters | 8 -- WREPYM (process YM), WOPT1..WOPT4 (download flags), WRUNDT (run date), WRUNTM (run time), CANCOD (cancel/accept) |
| Subroutines | INIT (initialise system date and derived values) |
| Files Accessed | MENUCTL (read -- header), MENUPRF (read -- user number) |
| External Calls | SGM670, DATGET, DATCHG, DAT508, DAT507, SGM525, DAT506, DAT505, IDATE |

### 2.3 STC801FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC801FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 95 |
| Record Formats | SCRN1 (selection, 24x80 DS3) |
| Screen Title | 'Download Tchrs Medical Reimbursement Rec' (SCRN1 row 2) |
| Last Modified | 20161207 (TS stamp in STC801FM) |

### 2.4 STC801JQ -- Batch Dispatcher

| Attribute | Value |
|---|---|
| Program Name | STC801JQ |
| Program Type | CL (Control Language, batch) |
| Library | BIBASSRC/SCSRC |
| Lines | 32 |
| Entry Parameters | &OPT1, &OPT2, &OPT3, &OPT4 (char 1), &REPYMC (char 6 process YM) |
| External Calls | STC811JQ (if &OPT1='X'), STC814JQ (if &OPT2='X'), STC815JQ (if &OPT3='X'), STC816JQ (if &OPT4='X') -- each receives &REPYMC |

### 2.5 STC811JQ / STC814JQ / STC815JQ / STC816JQ -- Sub-batch Downloads (NOT STAGED)

| Attribute | Value |
|---|---|
| Program Names | STC811JQ, STC814JQ, STC815JQ, STC816JQ |
| Program Type | batch |
| Purpose | Produce one download each: Benefit List 1, Benefit List 2, Deletion List, Changes List |
| Availability | Not found (not staged). Outputs, destinations, and data sources are Unable to determine from source code. |

---

## 3. Functional Specification

### 3.1 STC801CL -- Launch and Batch Submission

| Field | Description |
|---|---|
| Function Name | STC801CL -- Controller |
| Description | Runs the selection screen, then (on OK) resolves the job queue and submits the batch dispatcher job |
| Trigger | Called from the Teacher menu |
| Inputs | None (user profile available to the job) |
| Processing | 1. CALL STC801 PARM(&REPYM &OPT1..&OPT4 &XRUNDT &XRUNTM &CANCOD). 2. IF &CANCOD = 'KA' GOTO END (no submission). 3. CHGVAR &CTLQS 8228; CALL MENU16 to resolve the job queue name into &CTLQAL; &RUNQ = &CTLQAL; &REPYMC = &REPYM. 4. If &XRUNDT *NE 0: SBMJOB CMD(CALL PGM(STC801JQ) PARM(&OPT1..&OPT4 &REPYMC)) JOB(STC801JQ) JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM). Otherwise the same SBMJOB without SCDDATE/SCDTIME. 5. CALL MSGJOBQ 'STC801    '. |
| Outputs | A background job (STC801JQ) submitted to the resolved job queue |
| Programs Called | STC801, MENU16, SBMJOB STC801JQ, MSGJOBQ |
| Error Conditions | If &CANCOD = 'KA' (user pressed Return), the controller ends without submitting any job |

### 3.2 STC801 -- Mainline (Initial Setup and Email Check)

| Field | Description |
|---|---|
| Function Name | Mainline |
| Description | Opens MENUCTL, resolves the internal user number, initialises system date values, verifies the user has an email address, then enters the SCRN1 loop |
| Trigger | Called by STC801CL |
| Inputs | WREPYM, WOPT1..4, WRUNDT, WRUNTM, CANCOD (in/out) |
| Processing | 1. OPEN/CHAIN MENUCTL key=1 for CTLCTR/CTLSCR; CLOSE. 2. CHAIN MENUPRF with USERID; if found MENUSR -> INUSR#, else INUSR#=0. 3. EXSR INIT (DATGET, DATCHG, DAT508, DAT507 -> SCDATE and WSYSYM). 4. CALL SGM670 -> QDWNYN (user has email address?); if QDWNYN <> 'Y' set ERROR to ERR,9. 5. EXFMT SCRN1. Enter command-key routing. |
| Files Used | MENUCTL (chain), MENUPRF (chain) |
| Programs Called | DATGET, DATCHG, DAT508, DAT507, SGM670 |

### 3.3 STC801 -- SCRN1 Command Key Routing and Validation

| Field | Description |
|---|---|
| Function Name | SCRN1 Key Routing |
| Description | Routes processing based on which key was pressed on SCRN1 and validates inputs |
| Trigger | Each EXFMT SCRN1 return |
| Processing | Cmd01 (*INKA): set CANCOD='KA', GOTO ENDPGM. Then (Cmd07 path): re-verify QDWNYN='Y' (ERR,9); validate process month not zero (ERR,1); build month date and validate with SGM525 (ERR,2) and DAT506 (year range, ERRMSG); validate WREPYM <= WSYSYM (ERR,3); validate at least one download selected (ERR,8, indicators 24/25/26); validate schedule date/time (see 3.4) unless both blank. On success (KG): set CANCOD='OK', GOTO ENDPGM. Any failure: GOTO START (re-display SCRN1 with the error). |
| Programs Called | SGM670, SGM525, DAT506, DAT505, IDATE, DATCHG, DAT507 |

### 3.4 STC801 -- Schedule Date/Time Validation

| Field | Description |
|---|---|
| Function Name | Schedule Validation |
| Description | Validates the optional Run at Date and Run at Time |
| Trigger | Cmd07, after the process month and download checks |
| Processing | If WWRUND=0 and WRUNTM=0: GOTO SKIP (no schedule). If WWRUND=0 but a value exists: ERR,4 (ind 31). Else: DAT505 (convert), IDATE (valid date, ERR,4), DAT506 (year range, ERRMSG), DATCHG (to YMD+century). Check schedule century/date not before current date (ERR,5). Validate time: WRUNTM=0 -> ERR,6; out of range (<0 or >235959) -> ERR,7; minutes>59 -> ERR,7; seconds>59 -> ERR,7; if same day as now and time < QTIME -> ERR,7. |
| Programs Called | DAT505, IDATE, DAT506, DATCHG |

### 3.5 STC801 Subroutine: INIT

| Field | Description |
|---|---|
| Function Name | INIT |
| Description | Retrieves the current system date and derives the screen date and system year/month |
| Trigger | Once, at mainline start |
| Processing | 1. CALL DATGET -> QDATE. 2. DATCHG QDATE SYS->YMD -> XDATE, XCENT. 3. CALL DAT508 -> SCDATE (with century). 4. DAT507 SCDATE DMY->YMD -> SYSDAT. 5. SYSDAT DIV 100 -> WSYSYM (system YM). |
| Programs Called | DATGET, DATCHG, DAT508, DAT507 |

### 3.6 STC801JQ -- Batch Dispatch

| Field | Description |
|---|---|
| Function Name | STC801JQ -- Dispatcher |
| Description | Calls one sub-batch program for each selected download flag |
| Trigger | Submitted by STC801CL as a background job |
| Inputs | &OPT1..&OPT4 (char 1), &REPYMC (char 6 process YM) |
| Processing | IF &OPT1='X' CALL STC811JQ PARM(&REPYMC); IF &OPT2='X' CALL STC814JQ PARM(&REPYMC); IF &OPT3='X' CALL STC815JQ PARM(&REPYMC); IF &OPT4='X' CALL STC816JQ PARM(&REPYMC). Programs run sequentially in that order; each receives the process month. No error handling or logging is present in the dispatcher itself. |
| Programs Called | STC811JQ, STC814JQ, STC815JQ, STC816JQ (all Not found -- not staged) |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Controller (STC801CL) | Launch selection screen; on OK, resolve job queue and submit STC801JQ; notify | User keystrokes (via STC801), option 8228 | Submitted batch job | MENU16, MSGJOBQ, SBMJOB |
| Batch Dispatcher (STC801JQ) | Call each selected download sub-batch program | &OPT1..4, &REPYMC | Four sub-batch invocations (sequential) | STC811JQ, STC814JQ, STC815JQ, STC816JQ |
| Screen Controller (STC801 mainline) | Drive SCRN1; route keys; validate | User keystrokes, indicators | OK/KA, screen display | MENUCTL, MENUPRF, INIT |
| Email Eligibility Check | Verify the user has an email address | IBM i user profile (via SGM670) | Pass / ERR,9 | SGM670 |
| Month Validator | Check process month present, valid YYYYMM, not future | WREPYM | Error / pass | SGM525, DAT506 |
| Download Selector Validator | Check at least one download marked | WOPT1..4 | Error / pass | -- |
| Schedule Validator | Validate optional run date/time | WWRUND, WRUNTM | Error / pass | DAT505, IDATE, DAT506, DATCHG |
| Initialiser (INIT) | Provide system date and derived WSYSYM | (none) | SCDATE, WSYSYM, XCENT, XDATE | DATGET, DATCHG, DAT508, DAT507 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **STC801CL** is invoked from the menu. It calls STC801 to run the selection screen.
2. **STC801** chains MENUCTL for the header, chains MENUPRF to get the internal user
   number, runs INIT to obtain the system date (SCDATE) and system year/month (WSYSYM),
   and calls SGM670 to check whether the user has an email address. If not, the email
   error is shown on SCRN1.
3. SCRN1 is displayed with the process month, four download checkboxes, and schedule
   fields.
4. **Cmd01 (Return):** STC801 sets CANCOD='KA' and returns; the CLP ends without
   submitting any job.
5. **Cmd07 (Accept):** STC801 re-checks the email address, validates the process month
   (present, valid YYYYMM, not in the future), checks that at least one download is
   selected, and (if a run date was entered) validates the schedule date and time. On any
   failure an error is shown and the screen is re-displayed.
6. On success STC801 sets CANCOD='OK' and returns.
7. **STC801CL** resolves the job queue from system option 8228 (MENU16). If a run date was
   supplied it submits STC801JQ scheduled at that date/time; otherwise it submits it to run
   now. It then calls MSGJOBQ to notify the user and ends.
8. **STC801JQ** runs in the background and calls STC811JQ/STC814JQ/STC815JQ/STC816JQ for
   each selected download, passing the process month.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC801CL starts] --> B[CALL STC801 selection screen]
    B --> C[Check user has email via SGM670]
    C --> D{Has email?}
    D -- No --> E[Show email error ERR,9 on SCRN1]
    E --> F[EXFMT SCRN1]
    D -- Yes --> F
    F --> G{Cmd 01 Return?}
    G -- Yes --> H[Set KA and exit CLP]
    G -- No --> I[Re-check email; validate process month and downloads]
    I --> J{Month valid and not future and at least one download?}
    J -- No --> K[Show error on SCRN1 and re-display]
    K --> F
    J -- Yes --> L{Run date and time entered?}
    L -- No --> M[Submit STC801JQ to run now]
    L -- Yes --> N[Validate run date and time]
    N --> O{Schedule valid?}
    O -- No --> K
    O -- Yes --> P[Submit STC801JQ scheduled at date and time]
    M --> Q[Look up job queue from option 8228]
    P --> Q
    Q --> R[CALL MSGJOBQ to confirm submission]
    R --> S[CLP ends, return to menu]
    S --> T[STC801JQ runs in background]
    T --> U[OPT1 = X : CALL STC811JQ]
    T --> V[OPT2 = X : CALL STC814JQ]
    T --> W[OPT3 = X : CALL STC815JQ]
    T --> X[OPT4 = X : CALL STC816JQ]
```

---

## 6. Decision Logic

### 6.1 Email Address Check

| Condition | Action |
|---|---|
| QDWNYN <> 'Y' (no email address) | ERR,9 "You do not have email address in employee master." -- shown at start-up and re-checked on every Cmd07; GOTO START |

### 6.2 Process Month Validation

| Condition | Action |
|---|---|
| WREPYM = 0 | ERR,1 "Process month must not be blank !" (ind 23) -- re-display SCRN1 |
| Month date fails SGM525 (invalid YYYYMM) | ERR,2 "Process month must be in YYYYMM format." (ind 23) -- re-display |
| Month date fails DAT506 (year range) | DAT506-supplied ERRMSG (ind 23) -- re-display |
| WREPYM > WSYSYM | ERR,3 "Process month must be <= system month." (ind 23) -- re-display |

### 6.3 Download Selection

| Condition | Action |
|---|---|
| WOPT1, WOPT2, WOPT3, WOPT4 all != 'X' | ERR,8 "At least one options must be selected." (inds 24/25/26) -- re-display |
| At least one = 'X' | Proceed |

### 6.4 Schedule Validation

| Condition | Action |
|---|---|
| WWRUND = 0 and WRUNTM = 0 | GOTO SKIP (submit immediately) |
| WWRUND = 0, WRUNTM <> 0 | ERR,4 "Invalid Run at Date entered." (ind 31) |
| WWRUND fails IDATE or DAT506 | ERR,4 / DAT506 ERRMSG (ind 31) |
| Schedule century/date < current date | ERR,5 "Run at Date cannot be before Current Date." (ind 31) |
| WRUNTM = 0 (with date) | ERR,6 "Run at Time can only be 0 if the Run at Date is blank." (ind 32) |
| WRUNTM < 0 or > 235959 | ERR,7 "Invalid Run at Time entered." (ind 32) |
| Minutes or seconds > 59 | ERR,7 (ind 32) |
| Same day and WRUNTM < QTIME | ERR,7 (ind 32) |

### 6.5 Accept vs Cancel

| Condition | Action |
|---|---|
| *INKA (Cmd01) | CANCOD='KA', ENDPGM |
| KG (Cmd07) all validations passed | CANCOD='OK', ENDPGM |

### 6.6 STC801JQ Dispatch

| Condition | Action |
|---|---|
| &OPT1 = 'X' | CALL STC811JQ PARM(&REPYMC) |
| &OPT2 = 'X' | CALL STC814JQ PARM(&REPYMC) |
| &OPT3 = 'X' | CALL STC815JQ PARM(&REPYMC) |
| &OPT4 = 'X' | CALL STC816JQ PARM(&REPYMC) |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| SCRN1 entry (initial) | Program start | Waiting for user input on SCRN1 (email error may be pre-filled) |
| Error shown | Any validation failure | Re-display SCRN1 with error field set |
| Accepted | Cmd07 passes all checks | CANCOD='OK'; CLP submits batch job |
| Cancelled | Cmd01 | CANCOD='KA'; CLP ends |
| Batch submitted | CLP after OK | STC801JQ queued; CLP ends and returns to menu |
| Batch running | STC801JQ execution | Sequential calls to selected sub-batch programs; then job ends |

---

## 8. Business Rules

The full business rules for this module (with rule text and source evidence) are embedded
below from the Business Rules Wiki.

| ID | Rule | Source |
|---|---|---|
| BR-001 | The user must have an email address in the employee master; the module is refused otherwise | STC801 -- CALL SGM670; QDWNYN NE 'Y' -> ERR,9 |
| BR-002 | At least one of the four downloads must be marked "X" before the run can be accepted | STC801 -- WOPT1..4 all-NE 'X' -> ERR,8 |
| BR-003 | The Extract Process Month field is mandatory and cannot be blank | STC801 -- WREPYM IFEQ *ZERO -> ERR,1 |
| BR-004 | The process month must be a valid YYYYMM calendar month | STC801 -- SGM525 / DAT506 on the month date |
| BR-005 | The process month must be <= the current system month | STC801 -- WREPYM IFGT WSYSYM -> ERR,3 |
| BR-006 | The schedule (Run at Date/Time) is optional; if both blank the run is immediate | STC801 -- WWRUND=0 and WRUNTM=0 -> GOTO SKIP |
| BR-007 | A Run at Date must be a valid date, within range, and not in the past | STC801 -- IDATE / DAT506 / date comparison -> ERR,4, ERR,5 |
| BR-008 | A Run at Time must be valid; if run date is today the time must be in the future | STC801 -- time range and QTIME checks -> ERR,6, ERR,7 |
| BR-009 | The work runs as a background batch job (STC801JQ); the user is not blocked | STC801CL -- SBMJOB STC801JQ JOBQ(&RUNQ) |
| BR-010 | The batch dispatcher calls one sub-batch program per selected download, in order STC811JQ, STC814JQ, STC815JQ, STC816JQ | STC801JQ -- IF &OPTn='X' CALL ... |
| BR-011 | The target job queue is resolved from system option 8228 via MENU16 | STC801CL -- CHGVAR &CTLQS 8228; CALL MENU16 |
| BR-012 | No school-user authority check is performed in the controller | STC801CL -- no SGM580 call |
| BR-013 | The interactive program does not touch medical reimbursement data; only MENUCTL and MENUPRF are read | STC801 F-spec |

---

## 9. User Stories

The full user stories are embedded below from the User Stories document.

### US-001: Select Downloads and Submit to Batch

**As a** Teacher/HR administration user, **I want to** choose which teacher medical
reimbursement record downloads I need, for a specific process month, and submit them to
run, **so that** I get the benefit, deletion, and changes downloads without running the
work in the foreground.

**Acceptance Criteria:**
- The selection screen shows a blank process month, four blank download checkboxes, and
  blank schedule fields.
- With a valid month and at least one download marked, Accept submits STC801JQ to a
  background queue and returns to the menu without waiting.
- Accepting with no download marked shows "At least one options must be selected."
- Only the marked downloads run in the background (one sub-batch program each).
- Return submits no job and exits.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005, BR-009, BR-010, BR-011

### US-002: Schedule the Download for a Future Run

**As a** Teacher/HR administration user, **I want to** run the downloads immediately or at
a specific future date and time, **so that** I can time the batch run.

**Acceptance Criteria:**
- Blank date/time: the job runs immediately.
- Future date + valid time: the job is scheduled.
- Date with blank time: "Run at Time can only be 0 if the Run at Date is blank."
- Same-day time earlier than now: "Invalid Run at Time entered."

**Business Rules Covered:** BR-006, BR-007, BR-008

### US-003: Be Required to Have an Email Address

**As a** Teacher/HR administration user, **I want to** be told at once if I do not have an
email address on file, **so that** I can get my email details corrected before running the
downloads.

**Acceptance Criteria:**
- Opening the module without an email address shows "You do not have email address in
  employee master." and nothing can be submitted.
- With an email address on file, the module opens normally.

**Business Rules Covered:** BR-001

### US-004: Validate the Selections Before Submission

**As a** Teacher/HR administration user, **I want to** be stopped from submitting an
invalid process month or schedule, **so that** I do not queue a run that cannot produce
meaningful results.

**Acceptance Criteria:**
- Blank month: "Process month must not be blank !"
- Invalid YYYYMM: "Process month must be in YYYYMM format."
- Future month: "Process month must be <= system month."
- Past run date: "Run at Date cannot be before Current Date."

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-007

---

## 10. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | User email address present | QDWNYN <> 'Y' (SGM670) | ERR,9 "You do not have email address in employee master." |
| V-002 | Process month not blank | WREPYM = 0 | ERR,1 "Process month must not be blank !" |
| V-003 | Process month valid YYYYMM | Month date fails SGM525 | ERR,2 "Process month must be in YYYYMM format." |
| V-004 | Process month year range | Month date fails DAT506 | DAT506 ERRMSG |
| V-005 | Process month not future | WREPYM > WSYSYM | ERR,3 "Process month must be <= system month." |
| V-006 | At least one download selected | All WOPT1..4 != 'X' | ERR,8 "At least one options must be selected." |
| V-007 | Run date valid | WWRUND fails IDATE/DAT506 | ERR,4 "Invalid Run at Date entered." / DAT506 ERRMSG |
| V-008 | Run date not past | Schedule < current date | ERR,5 "Run at Date cannot be before Current Date." |
| V-009 | Run time present with date | WWRUND<>0, WRUNTM=0 | ERR,6 "Run at Time can only be 0 if the Run at Date is blank." |
| V-010 | Run time valid | WRUNTM out of range or same-day past | ERR,7 "Invalid Run at Time entered." |

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Download Selection | The user's chosen process month, download set, and schedule | WREPYM, WOPT1..4, WWRUND, WRUNTM | (SCRN1) | Validation; drives STC801JQ parameters |
| System Control | Screen header data | CTLCTR, CTLSCR | MENUCTL | SCRN1 header/footer |
| User Profile | Internal user number of the logged-in user | MENUSR | MENUPRF | Chain to get INUSR# |
| Employee Master (via SGM670) | Source of the user's email address | (Unknown fields) | SYSEMP (via SGM670) | Email eligibility check |
| Batch Dispatcher Job | The background job that fans out to sub-batch programs | &OPT1..4, &REPYMC | (STC801JQ) | Submitted by the CLP |

---

## 12. Database Analysis

### 12.1 MENUCTL -- System Control File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System Name | CTLNAM | Character 40 | -- | Full system name |
| System Name Centred | CTLCTR | Character 40 | -- | Shown at top of SCRN1 |
| Short Name | CTLSHT | Character 10 | -- | Abbreviated name |
| Screen Title | CTLSCR | Character 78 | -- | SCRN1 footer (row 22) |

Accessed by chain on key 1. Read-only. Source: 01_SOURCE_FILE\SGM537_Course_Base_Administration\MENUCTL.pf.

### 12.2 MENUPRF -- User Profile File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | IBM i user profile id |
| Internal User Number | MENUSR | Numeric 5,0 | -- | Resolved for this module; zero if not found |
| Default Menu | MENDEF | Character 6 | -- | (not used by this module) |
| Override Job Queue | MENUJQ | Character 10 | -- | (not used by this module) |

Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

### 12.3 SYSEMP / GLCNTL (via SGM670)

The email-check utility SGM670 (staged) opens MENUPRF, GLCNTL, and SYSEMP. SYSEMP is the
source of the user's email address. The .pf definitions for SYSEMP and GLCNTL are not in
this batch, so their fields are Unable to determine from source code.

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_CONTROL {
        string SystemName
        string SystemNameCentred
        string ScreenTitle
    }
    USER_PROFILE {
        string UserProfile PK
        number InternalUserNumber
    }
    EMPLOYEE_MASTER {
        number EmployeeNumber PK
        string EmailAddress
    }
    SYSTEM_CONTROL ||--o{ USER_PROFILE : "screen header and user lookup"
    USER_PROFILE ||--o| EMPLOYEE_MASTER : "email address check"
```

The medical reimbursement download data model is owned by the unstaged sub-batch programs
STC811JQ/STC814JQ/STC815JQ/STC816JQ and is Unable to determine from source code (see
Section 23 and Appendix A).

---

## 13. Data Flow

### 13.1 Download Selection and Submission Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup | IBM i user profile | MENUCTL chain; MENUPRF chain; INIT (DATGET/DATCHG/DAT508/DAT507); SGM670 | Header text; INUSR#; SCDATE; WSYSYM; QDWNYN (email Y/N) |
| SCRN1 display | (none) | EXFMT SCRN1 | WREPYM, WOPT1..4, WWRUND, WRUNTM from user |
| Validation | WREPYM, WOPT1..4, WWRUND, WRUNTM | Email, month, selection, and schedule checks | Error or OK/KA |
| Submit (CLP) | &REPYM, &OPT1..4, &XRUNDT, &XRUNTM | MENU16 option 8228 -> &RUNQ; SBMJOB STC801JQ | STC801JQ job queued; MSGJOBQ notification |
| Batch dispatch | &OPT1..4, &REPYMC | IF per flag | CALL STC811JQ / STC814JQ / STC815JQ / STC816JQ |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Download Selection (STC801FM, record format: SCRN1)

**Screen identifier:** 'STC801' (row 1, col 3, WHITE)
**Title:** 'Download Tchrs Medical Reimbursement Rec' (row 2, col 20, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'STC801' | Literal | Program identifier |
| 1 | 20 | CTLCTR (40A) | Output | System name centred (Reverse Image) |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date, EDTWRD '  /  /    ', YELLOW |
| 2 | 20 | 'Download Tchrs Medical Reimbursement Rec' | Literal | Title, Reverse Image |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | Current time, YELLOW |
| 7 | 5 | 'Extract Proc Month:' | Literal | WHITE |
| 7 | 26 | WREPYM (6Y,0) | Input/Output | Process month (YYYYMM), EDTCDE(4); indicator 23: RI+PC |
| 7 | 33 | '(YYYYMM)' | Literal | WHITE |
| 10 | 3 | 'Download include (X)' | Literal | WHITE |
| 11 | 3 | WOPT1 (1A) | Input/Output | Benefit List 1; indicator 24 |
| 11 | 6 | 'Benefit List 1 - Existing Teachers- Who Are Eligible Both Round' | Literal | -- |
| 12 | 3 | WOPT2 (1A) | Input/Output | Benefit List 2; indicator 25 |
| 12 | 6 | 'Benefit List 2 - Newly Added This -Round' | Literal | -- |
| 13 | 3 | WOPT3 (1A) | Input/Output | Deletion List; indicator 26 |
| 13 | 6 | 'Deletion List - Exiting Teachers - Who Are Not Eligible This Round/Resigned' | Literal | -- |
| 14 | 3 | WOPT4 (1A) | Input/Output | Changes List; indicator 26 (shared with WOPT3) |
| 14 | 6 | 'Changes List - Exiting Teachers - Who Changed This Round/Newly Added' | Literal | -- |
| 17 | 5 | 'Run at Date.......:' | Literal | WHITE |
| 17 | 25 | WWRUND (8Y,0) | Input/Output | DD/MM/YYYY, EDTWRD '  /  /    '; indicator 31 |
| 17 | 37 | '(DD/MM/YYYY)' | Literal | WHITE |
| 18 | 5 | 'Run at Time.......:' | Literal | WHITE |
| 18 | 25 | WRUNTM (6Y,0) | Input/Output | HH:MM:SS, EDTWRD '  :  :  '; indicator 32 |
| 18 | 37 | '(HH:MM:SS)' | Literal | WHITE |
| 21 | 10 | ERROR (60A) | Output | Error message, BLINK + HIGHLIGHT |
| 22 | 2 | CTLSCR (78A) | Output | Screen footer from MENUCTL |
| 23 | 2 | 'Cmd 01 = Return' | Literal | WHITE |
| 23 | 54 | 'Cmd 07 = Accept Selections' | Literal | WHITE |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Exit (CANCOD='KA') |
| CF07 | KG | Accept selections (run validation, then CANCOD='OK') |

> **Note:** Both WOPT3 and WOPT4 use highlight indicator 26 in the DDS. The RPG sets
> indicators 24, 25 and 26 together when no download is marked, so all four boxes are
> highlighted on that error; the shared indicator is not a functional defect.

---

## 15. Reports

| Download | Program | Trigger | Type | Description |
|---|---|---|---|---|
| Benefit List 1 (Existing Teachers Who Are Eligible Both Round) | STC811JQ | WOPT1 = 'X' | Batch | Selected by the user; produced by STC811JQ (Not staged -- Unable to determine from source code) |
| Benefit List 2 (Newly Added This Round) | STC814JQ | WOPT2 = 'X' | Batch | Produced by STC814JQ (Not staged -- Unable to determine from source code) |
| Deletion List (Exiting Teachers Who Are Not Eligible This Round/Resigned) | STC815JQ | WOPT3 = 'X' | Batch | Produced by STC815JQ (Not staged -- Unable to determine from source code) |
| Changes List (Exiting Teachers Who Changed This Round/Newly Added) | STC816JQ | WOPT4 = 'X' | Batch | Produced by STC816JQ (Not staged -- Unable to determine from source code) |

Each download is produced by its own sub-batch program, called sequentially by the
dispatcher STC801JQ, which passes the process month. The sub-batch programs were not
staged; their output formats, destinations, and data sources are Unable to determine from
source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| STC801 | STC801CL | Selection screen | Available |
| MENU16 | STC801CL | Resolve job queue name from option 8228 | Available (CTLSRC) |
| STC801JQ | STC801CL (SBMJOB) | Batch dispatcher job | Available (staged) |
| STC811JQ | STC801JQ | Benefit List 1 download | Not found (not staged) |
| STC814JQ | STC801JQ | Benefit List 2 download | Not found (not staged) |
| STC815JQ | STC801JQ | Deletion List download | Not found (not staged) |
| STC816JQ | STC801JQ | Changes List download | Not found (not staged) |
| MSGJOBQ | STC801CL | Notify user the job was submitted | Available (CTLSRC) |
| SGM670 | STC801 | Check whether the user has an email address | Available (staged) |
| DATGET | STC801 (INIT) | Retrieve system date | Available (CTLSRC) |
| DATCHG | STC801 (INIT + schedule) | Date format conversion | Available (CTLSRC) |
| DAT508 | STC801 (INIT) | System date with century | Available (staged) |
| DAT507 | STC801 (INIT, month) | Date format YMD<->DMY | Available (CTLSRC) |
| SGM525 | STC801 | Validate a DD/MM/YYYY date | Available (staged) |
| DAT506 | STC801 | Validate a date's year range | Available (staged) |
| DAT505 | STC801 | Convert 6-digit DDMMYY date to 8-digit | Available (staged) |
| IDATE | STC801 | Validate a date | Available (staged) |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC801FM | STC801 | Main display file (SCRN1 selection) |

---

## 17. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Process month must not be blank !" | Process month blank on Cmd07 | SCRN1 row 21 |
| ERR,2 | "Process month must be in YYYYMM format." | Month fails SGM525 | SCRN1 row 21 |
| ERR,3 | "Process month must be <= system month." | Month in the future | SCRN1 row 21 |
| ERR,4 | "Invalid Run at Date entered." | Run date fails IDATE / DAT506, or run time present with blank date | SCRN1 row 21 |
| ERR,5 | "Run at Date cannot be before Current Date." | Run date in the past | SCRN1 row 21 |
| ERR,6 | "Run at Time can only be 0 if the Run at Date is blank." | Run date present but time zero | SCRN1 row 21 |
| ERR,7 | "Invalid Run at Time entered." | Run time out of range or same-day past | SCRN1 row 21 |
| ERR,8 | "At least one options must be selected." | No download marked on Cmd07 | SCRN1 row 21 |
| ERR,9 | "You do not have email address in employee master." | SGM670 reports the user has no email address | SCRN1 row 21 |

Error messages are stored in a compile-time array (ERR, 13 elements, 60 characters each).
ERR,10-13 are declared but blank/unused. ERR,8 contains a grammatical quirk ("one
options") preserved verbatim. Errors set indicator 23 (process month), 24/25/26 (download
boxes), 31 (run date), or 32 (run time), which drive reverse-image and cursor positioning
on the offending fields. The batch dispatcher (STC801JQ) contains no error handling; any
failure in a sub-batch program ends that sub-batch job only.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | No SGM580 call in STC801CL | Access is enforced by the calling menu and IBM i object authority |
| Access level | Not enforced in this module | See BR-012 |
| Email eligibility | SGM670 must report the user has an email address | The only functional "permission" in this module |
| Record locking | Not applicable | No medical data file is opened by the interactive program |
| Batch submission | STC801JQ submitted to a job queue from option 8228 | Job runs independently of the interactive session |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CLP[STC801CL] --> RPG[STC801]
    CLP --> M16[MENU16]
    CLP --> SBM[SBMJOB STC801JQ]
    CLP --> MSJ[MSGJOBQ]
    SBM --> JQ[STC801JQ dispatcher]
    JQ --> J11[STC811JQ]
    JQ --> J14[STC814JQ]
    JQ --> J15[STC815JQ]
    JQ --> J16[STC816JQ]
    RPG --> E670[SGM670]
    RPG --> DGET[DATGET]
    RPG --> DCHG[DATCHG]
    RPG --> D508[DAT508]
    RPG --> D507[DAT507]
    RPG --> S525[SGM525]
    RPG --> D506[DAT506]
    RPG --> D505[DAT505]
    RPG --> IDT[IDATE]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC801CL | STC801 | Selection screen | Program entry |
| STC801CL | MENU16 | Resolve job queue from option 8228 | After OK |
| STC801CL | SBMJOB STC801JQ | Submit the batch dispatcher job | After OK |
| STC801CL | MSGJOBQ | Notify user of submission | After SBMJOB |
| STC801JQ | STC811JQ | Benefit List 1 download | &OPT1='X' |
| STC801JQ | STC814JQ | Benefit List 2 download | &OPT2='X' |
| STC801JQ | STC815JQ | Deletion List download | &OPT3='X' |
| STC801JQ | STC816JQ | Changes List download | &OPT4='X' |
| STC801 | SGM670 | Email address check | Start-up and each Cmd07 |
| STC801 | DATGET | Get system date | INIT |
| STC801 | DATCHG | Date format conversion | INIT and schedule validation |
| STC801 | DAT508 | System date with century | INIT |
| STC801 | DAT507 | Date format conversion | INIT and month build |
| STC801 | SGM525 | Validate month date | Cmd07 month validation |
| STC801 | DAT506 | Validate year range | Cmd07 month and schedule validation |
| STC801 | DAT505 | Convert 6-digit date | Schedule validation |
| STC801 | IDATE | Validate run date | Schedule validation |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC801CL[STC801CL CLP] --> STC801[STC801 RPG]
    STC801 --> STC801FM[STC801FM DSPF]
    STC801 --> MENUCTL[MENUCTL PF]
    STC801 --> MENUPRF[MENUPRF PF]
    STC801 --> SGM670[SGM670]
    SGM670 --> SYSEMP[SYSEMP PF]
    SGM670 --> GLCNTL[GLCNTL PF]
    STC801CL --> STC801JQ[STC801JQ dispatcher CLP]
    STC801JQ --> J11[STC811JQ - Not found]
    STC801JQ --> J14[STC814JQ - Not found]
    STC801JQ --> J15[STC815JQ - Not found]
    STC801JQ --> J16[STC816JQ - Not found]
    STC801CL --> MENU16[MENU16]
    STC801CL --> MSGJOBQ[MSGJOBQ]
    STC801 --> DUTILS[Date utilities DATGET DATCHG DAT505 DAT506 DAT507 DAT508 SGM525 IDATE]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC801CL | CLP | Controller | Available |
| STC801 | RPG OPM | Selection screen | Available |
| STC801FM | DSPF | Display file | Available |
| STC801JQ | CLP (batch) | Dispatcher | Available |
| STC811JQ / STC814JQ / STC815JQ / STC816JQ | batch | Download programs | Not found (not staged) |
| SGM670 | RPG | Email address check | Available (staged) |
| MENU16 | CLP/RPG | Job queue lookup | Available (CTLSRC) |
| MSGJOBQ | CLP/RPG | Job notification | Available (CTLSRC) |
| MENUCTL | PF | System Control | Available |
| MENUPRF | PF | User Profile | Available |
| SYSEMP | PF | Employee Master (via SGM670) | Available (definition not staged) |
| GLCNTL | PF | GL Control (via SGM670) | Available (definition not staged) |
| DATGET, DATCHG, DAT507 | RPG | Date utilities | Available (CTLSRC) |
| DAT505, DAT506, DAT508, SGM525, IDATE | RPG | Date utilities | Available (staged) |

---

## 21. Logical Architecture

STC801CL/STC801 follows the standard two-tier pattern, with a batch dispatcher extension:

**Tier 1 -- Controller (CLP):** STC801CL launches the selection screen, and on OK resolves
the job queue (MENU16) and submits the batch dispatcher job (SBMJOB STC801JQ). It also
sends the submission confirmation (MSGJOBQ). No business validation lives in the CLP.

**Tier 2 -- Selection Program (OPM RPG):** STC801 contains the single screen, all input
validation (email check, month, selection, schedule), and returns OK/KA. It is a
monolithic OPM program with one embedded subroutine (INIT).

**Batch Tier:** STC801JQ (staged) is a thin CL dispatcher; the four sub-batch programs
STC811JQ/STC814JQ/STC815JQ/STC816JQ (not staged) perform the actual data extraction and
download generation. Their architecture is Unable to determine from source code.

**Shared Utilities:** SGM670 (email check) and the date utilities (DATGET, DATCHG,
DAT505, DAT506, DAT507, DAT508, SGM525, IDATE) are shared programs called dynamically.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | Main process flow (including batch dispatch) |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.4 | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| Total RPG source lines | 289 |
| CLP source lines | 65 (STC801CL) + 32 (STC801JQ) |
| Subroutines (RPG) | 1 (INIT) |
| External program calls (RPG) | 9 (SGM670, DATGET, DATCHG, DAT508, DAT507, SGM525, DAT506, DAT505, IDATE) |
| Files accessed (RPG) | 2 (MENUCTL, MENUPRF) |
| Indicators used | *IN21-32 (error field positions), KA, KG, LR |
| Error messages (defined) | 9 (of 13 declared slots) |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| No in-module auth | STC801CL does not call SGM580. Access relies on the menu and object authority; the only functional gate is the email-address check. |
| Selection-only interactive program | STC801 opens no medical data file. All data work is delegated to the batch dispatcher and its sub-batch programs. |
| Thin batch dispatcher | STC801JQ is a pure CL fan-out: four IF/CALL statements and nothing else. No job logging, no per-step error handling. |
| Email check at two points | SGM670 is called once at start-up (error pre-filled on first display) and re-called on every Cmd07, so a change to the employee master is picked up without restarting the session. |
| Underscore/verbatim text | Error messages are preserved verbatim, including "Process month must not be blank !" (with the exclamation mark) and the grammatical quirk "At least one options must be selected." |
| Shared highlight indicator | WOPT3 and WOPT4 both use DDS indicator 26 for highlighting; the RPG sets 24/25/26 together for the "at least one" error, so all four boxes are highlighted. |
| Screen TEXT attribute | The DSPF carries TEXT('Event performance reporting selection screen') -- a description text that does not match the medical reimbursement purpose; appears to be leftover from a copy of another screen. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STC811JQ / STC814JQ / STC815JQ / STC816JQ | Not staged. Their output formats, destinations, and data files are Unknown. |
| SYSEMP / GLCNTL definitions | Not staged; used by SGM670. Fields Unable to determine from source code. |
| MENUCTL / MENUPRF | Shared control files; staged (MENUCTL in SGM537 folder, MENUPRF in _SUBPROGRAMS). |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| STC801.RPG line 51 | `START TAG` is commented out (the loop tag now sits implicitly at the EXFMT; GOTO START references remain in the logic). |
| STC801CL line 38 | `GOTO INTERACT` is commented out (legacy branch point). |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| MENUCTL | BIBASSRC/CTLSRC | PF | System Control (screen header) | Available (CTLSRC) |
| MENUPRF | BIBASSRC | PF | User Profile (internal user number) | Available |
| SYSEMP | BIBASSRC (via SGM670) | PF | Employee Master (email address) | Available (definition not staged) |
| GLCNTL | BIBASSRC (via SGM670) | PF | GL Control | Available (definition not staged) |
| (Download data files) | Unknown | PF | Source data for the four downloads (used by STC81xJQ) | Not found (sub-batch programs not staged) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| STC801CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| STC801 | BIBASSRC/SCSRC | RPG OPM | Selection screen | Available |
| STC801JQ | BIBASSRC/SCSRC | CLP (batch) | Dispatcher | Available |
| STC811JQ | Unknown | batch | Benefit List 1 download | Not found (not staged) |
| STC814JQ | Unknown | batch | Benefit List 2 download | Not found (not staged) |
| STC815JQ | Unknown | batch | Deletion List download | Not found (not staged) |
| STC816JQ | Unknown | batch | Changes List download | Not found (not staged) |
| MENU16 | BIBASSRC/CTLSRC | CLP/RPG | Job queue lookup | Available (CTLSRC) |
| MSGJOBQ | BIBASSRC/CTLSRC | CLP/RPG | Job notification | Available (CTLSRC) |
| SGM670 | BIBASSRC (staged) | RPG | Email address check | Available (staged) |
| DATGET | BIBASSRC/CTLSRC | RPG | Get system date | Available (CTLSRC) |
| DATCHG | BIBASSRC/CTLSRC | RPG | Date format conversion | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | RPG | Date format conversion | Available (CTLSRC) |
| DAT505 | BIBASSRC (staged) | RPG | Date conversion | Available (staged) |
| DAT506 | BIBASSRC (staged) | RPG | Year range validation | Available (staged) |
| DAT508 | BIBASSRC (staged) | RPG | System date with century | Available (staged) |
| SGM525 | BIBASSRC (staged) | RPG | Date validation | Available (staged) |
| IDATE | BIBASSRC (staged) | RPG | Date validation | Available (staged) |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| STC801FM | BIBASSRC/SCSRC | STC801 | Available |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| (Unknown) | -- | STC81xJQ | Not found (sub-batch programs not staged) |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 4 | 1 (download data, unknown) | 5 |
| Programs | 13 | 4 (STC811JQ/STC814JQ/STC815JQ/STC816JQ) | 17 |
| Display Files | 1 | 0 | 1 |
| Printer Files | 0 | 1 (unknown) | 1 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Last Modified | Author | Notes |
|---|---|---|---|---|---|
| STC801CL | CLP | 65 | 28 Oct 2016 | Janice Tay | Controller; submits STC801JQ |
| STC801 | RPG OPM | 289 | 28 Oct 2016 | Janice Tay | Selection screen |
| STC801FM | DDS DSPF | 95 | 20161207 | TAYLH | SCRN1 selection |
| STC801JQ | CLP (batch) | 32 | 28 Oct 2016 | Janice Tay | Dispatcher to STC81xJQ |
| STC811JQ / STC814JQ / STC815JQ / STC816JQ | batch | n/a | -- | -- | NOT STAGED |

Full text is in the staged source folder: 01_SOURCE_FILE\STC801_Download_Medical_Reimbursement_Records\

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source files in STC801_Download_Medical_Reimbursement_Records\ |

---

## Appendix D: Program Call Matrix

### D.1 STC801CL (3 called programs + 1 batch submission)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | STC801 | &REPYM, &OPT1..&OPT4, &XRUNDT, &XRUNTM, &CANCOD | Selection screen |
| 2 | MENU16 | &CTLQS(8228), &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL | Resolve job queue name |
| 3 | SBMJOB STC801JQ | &OPT1..&OPT4, &REPYMC (+SCDDATE/SCDTIME if scheduled) | Submit batch dispatcher job |
| 4 | MSGJOBQ | 'STC801    ' | Notify user of submission |

### D.2 STC801 (9 external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Start-up + Cmd07 | SGM670 | QDWNYN | Email address check |
| INIT | DATGET | QDATE | Get system date |
| INIT | DATCHG | QDATE, 'SYS', 'YMD', XDATE, XCENT | Convert system date to YMD |
| INIT | DAT508 | SCDATE | Get system date with century |
| INIT | DAT507 | SCDATE, 'DMY', 'YMD', SYSDAT | Build screen date |
| Cmd07 | DAT507 | XYYMM, 'YMD', 'DMY', ZYYMM | Build month date |
| Cmd07 | SGM525 | ZYYMM, ERRFDT | Validate month date |
| Cmd07 | DAT506 | ZYYMM, ERRFDT, ERROR | Validate month year range |
| Schedule | DAT505 | 0, 0, WWRUND | Convert run date |
| Schedule | IDATE | WRUNDT, ERRYN, 'SYS' | Validate run date |
| Schedule | DAT506 | WWRUND, XERROR, ERRMSG | Validate run date year |
| Schedule | DATCHG | WRUNDT, 'SYS', 'YMD', SCHDAT, SCHCEN | Convert run date to YMD+century |

### D.3 STC801JQ (4 called programs)

| Step | Called Program | Parameters | Purpose | Trigger |
|---|---|---|---|---|
| 1 | STC811JQ | &REPYMC | Benefit List 1 download | &OPT1='X' |
| 2 | STC814JQ | &REPYMC | Benefit List 2 download | &OPT2='X' |
| 3 | STC815JQ | &REPYMC | Deletion List download | &OPT3='X' |
| 4 | STC816JQ | &REPYMC | Changes List download | &OPT4='X' |

### D.4 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree | 17 (STC801CL, STC801, STC801JQ, STC811JQ, STC814JQ, STC815JQ, STC816JQ, MENU16, MSGJOBQ, SGM670, DATGET, DATCHG, DAT505, DAT506, DAT507, DAT508, SGM525, IDATE) |
| Programs available | 14 of 18 (4 sub-batch programs not found) |
| Total database files (evidenced) | 4 (MENUCTL, MENUPRF, SYSEMP, GLCNTL) |
| Total display files | 1 (STC801FM) |

---

*End of STC801 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC801_Download_Medical_Reimbursement_Records\*
*STC811JQ/STC814JQ/STC815JQ/STC816JQ (sub-batch downloads) were NOT staged -- outputs and data sources are Unable to determine from source code.*
*Document standard: Business View v2 | December 2026*

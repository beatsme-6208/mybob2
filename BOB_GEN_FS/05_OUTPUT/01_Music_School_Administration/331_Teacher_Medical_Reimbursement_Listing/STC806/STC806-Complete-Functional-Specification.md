# STC806 -- Teacher Medical Reimbursement List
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

STC806CL/STC806 is the Teacher Medical Reimbursement List module for the Yamaha Music (Asia)
AS/400 School Administration System. It is a report-selection and batch-submission module.
The interactive program (STC806) presents a single screen (SCRN1) where the user chooses a
report month, selects one or more of four teacher medical reimbursement report types, and
optionally schedules the run at a future date and time. After validation, the CL controller
(STC806CL) submits the actual report job (STC807JQ) to a background job queue resolved from
system option 8228, and returns to the menu immediately.

The interactive program reads only the screen control file (MENUCTL) and the user profile
file (MENUPRF). It does not read or write any medical reimbursement data file. All report
data extraction is performed by the batch program STC807JQ, which was **not staged** for this
batch; the report layouts and their source data files are therefore Unable to determine from
source code.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC806CL | CLP | 69 | BIBASSRC/SCSRC | CL controller -- launch RPG, then submit batch job STC807JQ |
| STC806 | RPG OPM | 281 | BIBASSRC/SCSRC | Report selection and validation screen |
| STC806FM | DDS DSPF | 108 | BIBASSRC/SCSRC | Display file (SCRN1 report selection) |
| STC807JQ | CLP | (n/a) | -- | Batch report job -- NOT STAGED |

### 1.2 Scope

This document covers all staged source members for the STC806 family (STC806CL, STC806,
STC806FM) and the documented call tree. The batch job program STC807JQ is referenced by the
controller but was not staged; its behaviour is marked "Unable to determine from source
code." External dependencies (MENU16, MSGJOBQ, and the date utilities) are catalogued in
Appendix A.

---

## 2. Program Overview

### 2.1 STC806CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC806CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 69 |
| Purpose | Launches the STC806 selection screen; on ACCEPT, resolves the job queue from system option 8228 and submits STC807JQ as a batch job (immediately or at a schedule), then notifies via MSGJOBQ |
| Entry Parameters | None |
| External Calls | STC806 (selection screen), MENU16 (job queue lookup), SBMJOB STC807JQ (batch), MSGJOBQ (notification) |
| Auth Check | None -- STC806CL does NOT call SGM580 or any school-user authority gate |

### 2.2 STC806 -- Report Selection RPG

| Attribute | Value |
|---|---|
| Program Name | STC806 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 281 |
| Purpose | Displays SCRN1; validates report month, report selection, and schedule date/time; returns ACCEPT/CANCEL to the CLP |
| Entry Parameters | 8 -- WREPYM (report YM), WREP1..WREP4 (report flags), WRUNDT (run date), WRUNTM (run time), CANCOD (cancel/accept) |
| Subroutines | INIT (initialise system date and derived values) |
| Files Accessed | MENUCTL (read -- header), MENUPRF (read -- user number) |
| External Calls | DATGET, DATCHG, DAT508, DAT507, SGM525, DAT506, DAT505, IDATE |

### 2.3 STC806FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC806FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 108 |
| Record Formats | SCRN1 (report selection, 24x80 DS3) |
| Screen Title | ' Teachers Medical Reimbursement Listing ' (SCRN1 row 2) |
| Last Modified | 20170615 (TS stamp in STC806FM) |

### 2.4 STC807JQ -- Batch Report Job (NOT STAGED)

| Attribute | Value |
|---|---|
| Program Name | STC807JQ |
| Program Type | CL/RPG (batch) |
| Library | -- |
| Purpose | Produces the selected teacher medical reimbursement reports. Submitted by STC806CL. |
| Availability | Not found (not staged). Report layout and data sources are Unable to determine from source code. |

---

## 3. Functional Specification

### 3.1 STC806CL -- Launch and Batch Submission

| Field | Description |
|---|---|
| Function Name | STC806CL -- Controller |
| Description | Runs the selection screen, then (on ACCEPT) resolves the job queue and submits the batch report job |
| Trigger | Called from the Teacher menu |
| Inputs | None (user profile available to the job) |
| Processing | 1. CALL STC806 PARM(&REPYM &REP1..&REP4 &XRUNDT &XRUNTM &CANCOD). 2. IF &CANCOD = 'CANCEL  ' GOTO END. 3. CHGVAR &CTLQS 8228; CALL MENU16 to resolve the job queue name into &RUNQ. 4. If &XRUNDT <> 0: SBMJOB CMD(CALL PGM(STC807JQ) PARM(&REPYMC &REP1..&REP4)) JOB(STC807JQ) JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM). Otherwise SBMJOB without SCDDATE/SCDTIME. 5. CALL MSGJOBQ 'STC807JQ'. |
| Outputs | A background job (STC807JQ) submitted to the resolved job queue |
| Programs Called | STC806, MENU16, SBMJOB STC807JQ, MSGJOBQ |
| Error Conditions | If &CANCOD = 'CANCEL  ', the controller ends without submitting any job |

### 3.2 STC806 -- Mainline (Initial Setup)

| Field | Description |
|---|---|
| Function Name | Mainline |
| Description | Opens MENUCTL, resolves the internal user number, initialises system date values, then enters the SCRN1 loop |
| Trigger | Called by STC806CL |
| Inputs | WREPYM, WREP1..4, WRUNDT, WRUNTM, CANCOD (in/out) |
| Processing | 1. OPEN/CHAIN MENUCTL key=1 for CTLCTR/CTLSCR; CLOSE. 2. CHAIN MENUPRF with USERID; if found MENUSR -> INUSR#, else INUSR#=0. 3. EXSR INIT (DATGET, DATCHG, DAT508, DAT507 -> SCDATE and WSYSYM). 4. EXFMT SCRN1. Enter command-key routing. |
| Files Used | MENUCTL (chain), MENUPRF (chain) |
| Programs Called | DATGET, DATCHG, DAT508, DAT507 |

### 3.3 STC806 -- SCRN1 Command Key Routing and Validation

| Field | Description |
|---|---|
| Function Name | SCRN1 Key Routing |
| Description | Routes processing based on which key was pressed on SCRN1 and validates inputs |
| Trigger | Each EXFMT SCRN1 return |
| Processing | Cmd01 (*INKA): set CANCOD='CANCEL  ', GOTO ENDPGM. On Cmd07 (NKG path skipped): validate report month not zero (ERR,9); build month date and validate with SGM525 (ERR,10) and DAT506 (year range); validate WREPYM <= WSYSYM (ERR,11); validate at least one report selected (ERR,3); validate schedule date/time (see 3.4) unless both blank. On success (KG): set CANCOD='ACCEPT  ', GOTO ENDPGM. |
| Programs Called | SGM525, DAT506, DAT505, IDATE, DATCHG |

### 3.4 STC806 -- Schedule Date/Time Validation

| Field | Description |
|---|---|
| Function Name | Schedule Validation |
| Description | Validates the optional Run at Date and Run at Time |
| Trigger | Cmd07, only when WWRUND <> 0 (a run date is entered) |
| Processing | If WWRUND=0 and WRUNTM=0: GOTO SKIP (no schedule). If WWRUND=0 but a time exists: ERR,7. Else: DAT505 (convert), IDATE (valid date, ERR,5), DAT506 (year range), DATCHG (to YMD+century). Check schedule century/date not before current date (ERR,6). Validate time: WRUNTM=0 -> ERR,7; out of range (<0 or >235959) -> ERR,8; minutes/seconds >59 -> ERR,8; if same day as now and time < QTIME -> ERR,8. |
| Programs Called | DAT505, IDATE, DAT506, DATCHG |

### 3.5 STC806 Subroutine: INIT

| Field | Description |
|---|---|
| Function Name | INIT |
| Description | Retrieves the current system date and derives the screen date and system year/month |
| Trigger | Once, at mainline start |
| Processing | 1. CALL DATGET -> QDATE. 2. DATCHG QDATE SYS->YMD -> XDATE, XCENT. 3. CALL DAT508 -> SCDATE (with century). 4. DAT507 SCDATE DMY->YMD -> SYSDAT. 5. SYSDAT DIV 100 -> WSYSYM (system YM). |
| Programs Called | DATGET, DATCHG, DAT508, DAT507 |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Controller (STC806CL) | Launch selection screen; on accept, resolve job queue and submit STC807JQ; notify | User keystrokes (via STC806), option 8228 | Submitted batch job | MENU16, MSGJOBQ, SBMJOB |
| Screen Controller (STC806 mainline) | Drive SCRN1; route keys; validate | User keystrokes, indicators | ACCEPT/CANCEL, screen display | MENUCTL, MENUPRF, INIT |
| Month Validator | Check report month present, valid YYYYMM, not future | WREPYM | Error / pass | SGM525, DAT506 |
| Report Selector Validator | Check at least one report marked | WREP1..4 | Error / pass | -- |
| Schedule Validator | Validate optional run date/time | WWRUND, WRUNTM | Error / pass | DAT505, IDATE, DAT506, DATCHG |
| Initialiser (INIT) | Provide system date and derived WSYSYM | (none) | SCDATE, WSYSYM, XCENT, XDATE | DATGET, DATCHG, DAT508, DAT507 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **STC806CL** is invoked from the menu. It calls STC806 to run the selection screen.
2. **STC806** chains MENUCTL for the header, chains MENUPRF to get the internal user number,
   and runs INIT to obtain the system date (SCDATE) and system year/month (WSYSYM).
3. SCRN1 is displayed with the report month, four report checkboxes, and schedule fields.
4. **Cmd01 (Return):** STC806 sets CANCOD='CANCEL  ' and returns; the CLP ends without
   submitting any job.
5. **Cmd07 (Accept):** STC806 validates the report month (present, valid YYYYMM, not in the
   future), checks that at least one report is selected, and (if a run date was entered)
   validates the schedule date and time. On any failure an error is shown and the screen is
   re-displayed.
6. On success STC806 sets CANCOD='ACCEPT  ' and returns.
7. **STC806CL** resolves the job queue from system option 8228 (MENU16). If a run date was
   supplied it submits STC807JQ scheduled at that date/time; otherwise it submits it to run
   now. It then calls MSGJOBQ to notify the user and ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC806CL starts] --> B[CALL STC806 report selection screen]
    B --> C{Cmd 01 Return?}
    C -- Yes --> D[Set CANCEL and exit CLP]
    C -- No --> E[Validate report month and report selection]
    E --> F{Report month valid and not future?}
    F -- No --> G[Show error on SCRN1 and re-display]
    G --> E
    F -- Yes --> H{At least one report selected?}
    H -- No --> G
    H -- Yes --> I{Run date and time entered?}
    I -- No --> J[Submit STC807JQ to run now]
    I -- Yes --> K[Validate run date and time]
    K --> L{Schedule valid?}
    L -- No --> G
    L -- Yes --> M[Submit STC807JQ scheduled at date and time]
    J --> N[Look up job queue from option 8228]
    M --> N
    N --> O[CALL MSGJOBQ to confirm submission]
    O --> P[CLP ends, return to menu]
```

---

## 6. Decision Logic

### 6.1 SCRN1 Report Month Validation

| Condition | Action |
|---|---|
| WREPYM = 0 | ERR,9 "Report month must not be blank !" -- re-display SCRN1 |
| Month date fails SGM525 (invalid YYYYMM) | ERR,10 "Report month must be in YYYYMM format." -- re-display |
| Month date fails DAT506 (year range) | DAT506-supplied message -- re-display |
| WREPYM > WSYSYM | ERR,11 "Report month must be <= system month." -- re-display |

### 6.2 Report Selection

| Condition | Action |
|---|---|
| WREP1, WREP2, WREP3, WREP4 all != 'X' | ERR,3 "At least one report must be selected." -- re-display |
| At least one = 'X' | Proceed |

### 6.3 Schedule Validation

| Condition | Action |
|---|---|
| WWRUND = 0 and WRUNTM = 0 | GOTO SKIP (submit immediately) |
| WWRUND = 0, WRUNTM <> 0 | ERR,7 "Run at Time can only be 0 if the Run at Date is blank." |
| WWRUND fails IDATE or DAT506 | ERR,5 "Invalid Run at Date entered." |
| Schedule century/date < current date | ERR,6 "Run at Date cannot be before Current Date." |
| WRUNTM = 0 (with date) | ERR,7 |
| WRUNTM < 0 or > 235959 | ERR,8 "Invalid Run at Time entered." |
| Minutes or seconds > 59 | ERR,8 |
| Same day and WRUNTM < QTIME | ERR,8 |

### 6.4 Accept vs Cancel

| Condition | Action |
|---|---|
| *INKA (Cmd01) | CANCOD='CANCEL  ', ENDPGM |
| KG (Cmd07) all validations passed | CANCOD='ACCEPT  ', ENDPGM |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| SCRN1 entry (initial) | Program start | Waiting for user input on SCRN1 |
| Error shown | Any validation failure | Re-display SCRN1 with error field set |
| Accepted | Cmd07 passes all checks | CANCOD='ACCEPT  '; CLP submits batch job |
| Cancelled | Cmd01 | CANCOD='CANCEL  '; CLP ends |
| Batch submitted | CLP after ACCEPT | STC807JQ queued; CLP ends and returns to menu |

---

## 8. Business Rules

The full business rules for this module (with rule text and source evidence) are embedded
below from the Business Rules Wiki.

| ID | Rule | Source |
|---|---|---|
| BR-001 | At least one of the four reports must be marked "X" before the run can be accepted | STC806 -- WREP1..4 all-NE 'X' -> ERR,3 |
| BR-002 | The Report Yr/Month field is mandatory and cannot be blank | STC806 -- WREPYM IFEQ *ZERO -> ERR,9 |
| BR-003 | The report month must be a valid YYYYMM calendar month | STC806 -- SGM525 / DAT506 on the month date |
| BR-004 | The report month must be <= the current system month | STC806 -- WREPYM IFGT WSYSYM -> ERR,11 |
| BR-005 | The schedule (Run at Date/Time) is optional; if both blank the run is immediate | STC806 -- WWRUND=0 and WRUNTM=0 -> GOTO SKIP |
| BR-006 | A Run at Date must be a valid date, within range, and not in the past | STC806 -- IDATE / DAT506 / date comparison -> ERR,5, ERR,6 |
| BR-007 | A Run at Time must be valid; if run date is today the time must be in the future | STC806 -- time range and QTIME checks -> ERR,7, ERR,8 |
| BR-008 | The report runs as a background batch job (STC807JQ); the user is not blocked | STC806CL -- SBMJOB STC807JQ JOBQ(&RUNQ) |
| BR-009 | The target job queue is resolved from system option 8228 via MENU16 | STC806CL -- CHGVAR &CTLQS 8228; CALL MENU16 |
| BR-010 | No school-user authority check is performed in the controller | STC806CL -- no SGM580 call |
| BR-011 | The interactive program does not touch medical reimbursement data; only MENUCTL and MENUPRF are read | STC806 F-spec |

---

## 9. User Stories

The full user stories are embedded below from the User Stories document.

### US-001: Select Reports and Submit to Batch

**As a** Teacher/HR administration user, **I want to** choose which teacher medical
reimbursement reports I need, for a specific report month, and submit them to run,
**so that** I get the reimbursement listings I need without running the job in the
foreground.

**Acceptance Criteria:**
- The report selection screen shows a blank month, four blank report checkboxes, and blank
  schedule fields.
- With a valid month and at least one report marked, Accept submits the job to a background
  queue and returns to the menu without waiting.
- Accepting with no report marked shows "At least one report must be selected."
- Return submits no job and exits.

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-004, BR-008, BR-009

### US-002: Schedule the Report for a Future Run

**As a** Teacher/HR administration user, **I want to** run the reports immediately or at a
specific future date and time, **so that** I can time the batch run.

**Acceptance Criteria:**
- Blank date/time: the job runs immediately.
- Future date + valid time: the job is scheduled.
- Date with blank time: "Run at Time can only be 0 if the Run at Date is blank."
- Same-day time earlier than now: "Invalid Run at Time entered."

**Business Rules Covered:** BR-005, BR-006, BR-007

### US-003: Validate the Selections Before Submission

**As a** Teacher/HR administration user, **I want to** be stopped from submitting an
invalid month or schedule, **so that** I do not queue a run that cannot produce meaningful
results.

**Acceptance Criteria:**
- Blank month: "Report month must not be blank !"
- Invalid YYYYMM: "Report month must be in YYYYMM format."
- Future month: "Report month must be <= system month."
- Past run date: "Run at Date cannot be before Current Date."

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-006

---

## 10. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | Report month not blank | WREPYM = 0 | ERR,9 "Report month must not be blank !" |
| V-002 | Report month valid YYYYMM | Month date fails SGM525 | ERR,10 "Report month must be in YYYYMM format." |
| V-003 | Report month year range | Month date fails DAT506 | DAT506 message |
| V-004 | Report month not future | WREPYM > WSYSYM | ERR,11 "Report month must be <= system month." |
| V-005 | At least one report selected | All WREP1..4 != 'X' | ERR,3 "At least one report must be selected." |
| V-006 | Run date valid | WWRUND fails IDATE/DAT506 | ERR,5 "Invalid Run at Date entered." |
| V-007 | Run date not past | Schedule < current date | ERR,6 "Run at Date cannot be before Current Date." |
| V-008 | Run time present with date | WWRUND<>0, WRUNTM=0 | ERR,7 "Run at Time can only be 0 if the Run at Date is blank." |
| V-009 | Run time valid | WRUNTM out of range or same-day past | ERR,8 "Invalid Run at Time entered." |

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Report Selection | The user's chosen report month, report set, and schedule | WREPYM, WREP1..4, WWRUND, WRUNTM | (SCRN1) | Validation; drives STC807JQ parameters |
| System Control | Screen header data | CTLCTR, CTLSCR | MENUCTL | SCRN1 header/footer |
| User Profile | Internal user number of the logged-in user | MENUSR | MENUPRF | Chain to get INUSR# |
| Batch Report Job | The background job producing the reports | &REPYMC, &REP1..4 | (STC807JQ, unstaged) | Submitted by the CLP |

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

### 12.3 ERD Diagram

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
    SYSTEM_CONTROL ||--o{ USER_PROFILE : "screen header and user lookup"
```

The medical reimbursement report data model is owned by the unstaged batch program
STC807JQ and is Unable to determine from source code (see Section 23 and Appendix A).

---

## 13. Data Flow

### 13.1 Report Selection and Submission Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup | IBM i user profile | MENUCTL chain; MENUPRF chain; INIT (DATGET/DATCHG/DAT508/DAT507) | Header text; INUSR#; SCDATE; WSYSYM |
| SCRN1 display | (none) | EXFMT SCRN1 | WREPYM, WREP1..4, WWRUND, WRUNTM from user |
| Validation | WREPYM, WREP1..4, WWRUND, WRUNTM | Month, selection, and schedule checks | Error or ACCEPT/CANCEL |
| Submit (CLP) | &REPYM, &REP1..4, &XRUNDT, &XRUNTM | MENU16 option 8228 -> &RUNQ; SBMJOB STC807JQ | STC807JQ job queued; MSGJOBQ notification |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Report Selection (STC806FM, record format: SCRN1)

**Screen identifier:** 'STC806' (row 1, col 3, WHITE)
**Title:** ' Teachers Medical Reimbursement Listing ' (row 2, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'STC806' | Literal | Program identifier |
| 1 | 20 | CTLCTR (40A) | Output | System name centred (Reverse Image) |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date (YYYYMMDD), YELLOW |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | Current time, YELLOW |
| 2 | 20 | ' Teachers Medical Reimbursement Listing ' | Literal | Title, Reverse Image |
| 6 | 9 | 'Report Yr/Month..:' | Literal | WHITE |
| 6 | 29 | WREPYM (6Y,0) | Input/Output | Report month (YYYYMM); indicator 26: RI+PC |
| 8 | 9 | 'Report(s) Include (X)' | Literal | WHITE |
| 9 | 29 | WREP1 (1A) | Input/Output | 1. Medical Reimbursement List 1; indicator 27 |
| 10 | 29 | WREP2 (1A) | Input/Output | 2. Medical Reimbursement List 2; indicator 28 |
| 11 | 29 | WREP3 (1A) | Input/Output | 3. Medical Reimbursement Deletion List; indicator 29 |
| 12 | 29 | WREP4 (1A) | Input/Output | 4. Medical Reimbursement Change List; indicator 30 |
| 15 | 9 | 'Run at Date......:' | Literal | WHITE |
| 15 | 29 | WWRUND (8Y,0) | Input/Output | DD/MM/YYYY; indicator 31 |
| 16 | 9 | 'Run at Time......:' | Literal | WHITE |
| 16 | 29 | WRUNTM (6Y,0) | Input/Output | HH:MM:SS; indicator 32 |
| 21 | 10 | ERROR (60A) | Output | Error message, BLINK + HIGHLIGHT |
| 22 | 2 | CTLSCR (78A) | Output | Screen footer from MENUCTL |
| 23 | 2 | 'Cmd 01 = Return' | Literal | WHITE |
| 23 | 27 | 'Cmd 07 = Accept Selections' | Literal | WHITE |
| 24 | 27 | 'Cmd 04 = Multi Course Unit' | Literal | WHITE (defined in DSPF; not wired to a CF04 action in the staged RPG) |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Exit (CANCOD='CANCEL  ') |
| CF07 | KG | Accept selections (run validation, then CANCOD='ACCEPT  ') |
| CF04 | KD | 'Multi Course Unit' label present; no CF04 handling found in the staged STC806 RPG |

> **Note:** The DSPF declares CF04 and a 'Cmd 04 = Multi Course Unit' prompt, but the staged
> STC806 RPG contains no `*INKD` handling. The actual role of Cmd04 in this program is
> Unable to determine from source code.

---

## 15. Reports

| Report | Program | Trigger | Type | Description |
|---|---|---|---|---|
| Medical Reimbursement List 1 | STC807JQ | WREP1 = 'X' | Batch print | Selected by the user; content produced by STC807JQ (Not staged -- Unable to determine from source code) |
| Medical Reimbursement List 2 | STC807JQ | WREP2 = 'X' | Batch print | Same as above |
| Medical Reimbursement Deletion List | STC807JQ | WREP3 = 'X' | Batch print | Same as above |
| Medical Reimbursement Change List | STC807JQ | WREP4 = 'X' | Batch print | Same as above |

All four reports are produced by the single batch job STC807JQ, which receives the report
month and the four selection flags. The batch job was not staged; its layouts and data
sources are Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| STC806 | STC806CL | Report selection screen | Available |
| MENU16 | STC806CL | Resolve job queue name from option 8228 | Available (CTLSRC) |
| STC807JQ | STC806CL (SBMJOB) | Batch report job | Not found (not staged) |
| MSGJOBQ | STC806CL | Notify user the job was submitted | Available (CTLSRC) |
| DATGET | STC806 (INIT) | Retrieve system date | Available (CTLSRC) |
| DATCHG | STC806 (INIT + schedule) | Date format conversion | Available (CTLSRC) |
| DAT508 | STC806 (INIT) | System date with century | Available (staged) |
| DAT507 | STC806 (INIT, month) | Date format YMD<->DMY | Available (CTLSRC) |
| SGM525 | STC806 | Validate a DD/MM/YYYY date | Available (staged) |
| DAT506 | STC806 | Validate a date's year range | Available (staged) |
| DAT505 | STC806 | Convert 6-digit DDMMYY to 8-digit | Available (staged) |
| IDATE | STC806 | Validate a date | Available (staged) |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC806FM | STC806 | Main display file (SCRN1 report selection) |

---

## 17. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,3 | "At least one report must be selected." | No report marked on Cmd07 | SCRN1 row 21 |
| ERR,5 | "Invalid Run at Date entered." | Run date fails IDATE / DAT506 | SCRN1 row 21 |
| ERR,6 | "Run at Date cannot be before Current Date." | Run date in the past | SCRN1 row 21 |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Run date present but time zero | SCRN1 row 21 |
| ERR,8 | "Invalid Run at Time entered." | Run time out of range or same-day past | SCRN1 row 21 |
| ERR,9 | "Report month must not be blank !" | Report month blank | SCRN1 row 21 |
| ERR,10 | "Report month must be in YYYYMM format." | Month fails SGM525 | SCRN1 row 21 |
| ERR,11 | "Report month must be <= system month." | Month in the future | SCRN1 row 21 |

Error messages are stored in a compile-time array (ERR, 15 elements, 60 characters each).
ERR,1, ERR,2, ERR,4, and ERR,12-15 are declared but blank/unused. Errors set indicator 26
(month), 27-30 (reports), 31 (run date), or 32 (run time), which drive reverse-image and
cursor positioning on the offending field.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | No SGM580 call in STC806CL | Access is enforced by the calling menu and IBM i object authority |
| Access level | Not enforced in this module | See BR-010 |
| Record locking | Not applicable | No medical data file is opened by the interactive program |
| Batch submission | STC807JQ submitted to a job queue from option 8228 | Job runs independently of the interactive session |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CLP[STC806CL] --> RPG[STC806]
    CLP --> M16[MENU16]
    CLP --> SBM[SBMJOB STC807JQ]
    CLP --> MSJ[MSGJOBQ]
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
| STC806CL | STC806 | Report selection screen | Program entry |
| STC806CL | MENU16 | Resolve job queue from option 8228 | After ACCEPT |
| STC806CL | SBMJOB STC807JQ | Submit the batch report job | After ACCEPT |
| STC806CL | MSGJOBQ | Notify user of submission | After SBMJOB |
| STC806 | DATGET | Get system date | INIT |
| STC806 | DATCHG | Date format conversion | INIT and schedule validation |
| STC806 | DAT508 | System date with century | INIT |
| STC806 | DAT507 | Date format conversion | INIT and month build |
| STC806 | SGM525 | Validate month date | Cmd07 month validation |
| STC806 | DAT506 | Validate year range | Cmd07 month and schedule validation |
| STC806 | DAT505 | Convert 6-digit date | Schedule validation |
| STC806 | IDATE | Validate run date | Schedule validation |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC806CL[STC806CL CLP] --> STC806[STC806 RPG]
    STC806 --> STC806FM[STC806FM DSPF]
    STC806 --> MENUCTL[MENUCTL PF]
    STC806 --> MENUPRF[MENUPRF PF]
    STC806CL --> STC807JQ[STC807JQ batch - Not found]
    STC806CL --> MENU16[MENU16]
    STC806CL --> MSGJOBQ[MSGJOBQ]
    STC806 --> DUTILS[Date utilities DATGET DATCHG DAT505 DAT506 DAT507 DAT508 SGM525 IDATE]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC806CL | CLP | Controller | Available |
| STC806 | RPG OPM | Selection screen | Available |
| STC806FM | DSPF | Display file | Available |
| STC807JQ | batch | Report job | Not found (not staged) |
| MENU16 | CLP/RPG | Job queue lookup | Available (CTLSRC) |
| MSGJOBQ | CLP/RPG | Job notification | Available (CTLSRC) |
| MENUCTL | PF | System Control | Available |
| MENUPRF | PF | User Profile | Available |
| DATGET, DATCHG, DAT507 | RPG | Date utilities | Available (CTLSRC) |
| DAT505, DAT506, DAT508, SGM525, IDATE | RPG | Date utilities | Available (staged) |

---

## 21. Logical Architecture

STC806CL/STC806 follows the standard two-tier pattern, with a batch extension:

**Tier 1 -- Controller (CLP):** STC806CL launches the selection screen, and on acceptance
resolves the job queue (MENU16) and submits the batch report job (SBMJOB STC807JQ). It also
sends the submission confirmation (MSGJOBQ). No business validation lives in the CLP.

**Tier 2 -- Selection Program (OPM RPG):** STC806 contains the single screen, all input
validation (month, selection, schedule), and returns ACCEPT/CANCEL. It is a monolithic OPM
program with one embedded subroutine (INIT).

**Batch Tier:** STC807JQ (not staged) performs the actual data extraction and report
generation. Its architecture is Unable to determine from source code.

**Shared Utilities:** The date utilities (DATGET, DATCHG, DAT505, DAT506, DAT507, DAT508,
SGM525, IDATE) are shared CTLSRC/staged programs called dynamically.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | Main process flow |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.3 | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| Total RPG source lines | 281 |
| CLP source lines | 69 |
| Subroutines (RPG) | 1 (INIT) |
| External program calls (RPG) | 8 (DATGET, DATCHG, DAT508, DAT507, SGM525, DAT506, DAT505, IDATE) |
| Files accessed (RPG) | 2 (MENUCTL, MENUPRF) |
| Indicators used | *IN21-32 (error field positions), KA, KG, LR |
| Error messages (defined) | 8 (of 15 declared slots) |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| No in-module auth | STC806CL does not call SGM580. This differs from most STC maintenance modules; access relies on the menu and object authority. |
| Report-only interactive program | STC806 opens no medical data file. All data work is delegated to the batch job STC807JQ. |
| System date utility swap (191118) | The INIT subroutine previously called DATE10 for the century-inclusive screen date; a 191118 modification (TAYLH, "Chage sys date call program") changed this to DAT508. The old DATE10 call is commented out (line 256). |
| Job queue from option 8228 | The batch job queue is resolved at run time from system option 8228, not hardcoded. |
| Underscore/verbatim text | Error messages are preserved verbatim, including "Report month must not be blank !" (with the exclamation mark) and "At least one report must be selected." |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STC807JQ | The batch report job is not staged. Its source, report layouts, and data files are Unknown. |
| CF04 / 'Multi Course Unit' | The DSPF declares CF04 and a 'Cmd 04 = Multi Course Unit' prompt, but the staged RPG has no CF04 handling. Purpose Unable to determine from source code. |
| MENUCTL / MENUPRF | Shared control files; staged (MENUCTL in SGM537 folder, MENUPRF in _SUBPROGRAMS). |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| STC806.RPG line 256 | `19118C*** CALL 'DATE10'` is commented out and replaced by `CALL 'DAT508'` (line 257) -- part of the 191118 modification that changed the system-date call. |
| STC806.RPG lines 112, 256 | A commented `MOVE *BLANKS ERROR` (line 112) and the DATE10 call (line 256) are preserved as historical notes. |
| STC806CL line 41 | `/* GOTO INTERACT */` is commented out (legacy branch point). |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| MENUCTL | BIBASSRC/CTLSRC | PF | System Control (screen header) | Available (CTLSRC) |
| MENUPRF | BIBASSRC | PF | User Profile (internal user number) | Available |
| (Report data files) | Unknown | PF | Source data for the four reports (used by STC807JQ) | Not found (STC807JQ not staged) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| STC806CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| STC806 | BIBASSRC/SCSRC | RPG OPM | Selection screen | Available |
| STC807JQ | Unknown | batch | Batch report job | Not found (not staged) |
| MENU16 | BIBASSRC/CTLSRC | CLP/RPG | Job queue lookup | Available (CTLSRC) |
| MSGJOBQ | BIBASSRC/CTLSRC | CLP/RPG | Job notification | Available (CTLSRC) |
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
| STC806FM | BIBASSRC/SCSRC | STC806 | Available |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| (Unknown) | -- | STC807JQ | Not found (STC807JQ not staged) |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 2 | 1 (report data, unknown) | 3 |
| Programs | 12 | 1 (STC807JQ) | 13 |
| Display Files | 1 | 0 | 1 |
| Printer Files | 0 | 1 (unknown) | 1 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Last Modified | Author | Notes |
|---|---|---|---|---|---|
| STC806CL | CLP | 69 | 25 Oct 2016 | Janice Tay | Controller; submits STC807JQ |
| STC806 | RPG OPM | 281 | 191118 (TAYLH) | Janice Tay | Selection screen; 191118 changed DATE10 -> DAT508 |
| STC806FM | DDS DSPF | 108 | 20170615 | TAYLH | SCRN1 report selection |
| STC807JQ | batch | n/a | -- | -- | NOT STAGED |

Full text is in the staged source folder: 01_SOURCE_FILE\STC806_Teacher_Medical_Reimbursement_Listing\

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 1.0 | December 2026 | Initial generation from local staged source files in STC806_Teacher_Medical_Reimbursement_Listing\ |

---

## Appendix D: Program Call Matrix

### D.1 STC806CL (3 called programs + 1 batch submission)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | STC806 | &REPYM, &REP1, &REP2, &REP3, &REP4, &XRUNDT, &XRUNTM, &CANCOD | Report selection screen |
| 2 | MENU16 | &CTLQS(8228), &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL | Resolve job queue name |
| 3 | SBMJOB STC807JQ | &REPYMC, &REP1..&REP4 (+SCDDATE/SCDTIME if scheduled) | Submit batch report job |
| 4 | MSGJOBQ | 'STC807JQ' | Notify user of submission |

### D.2 STC806 (8 external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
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

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree | 13 (STC806CL, STC806, STC807JQ, MENU16, MSGJOBQ, DATGET, DATCHG, DAT505, DAT506, DAT507, DAT508, SGM525, IDATE) |
| Programs available | 12 of 13 (STC807JQ not found) |
| Total database files (evidenced) | 2 (MENUCTL, MENUPRF) |
| Total display files | 1 (STC806FM) |

---

*End of STC806 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC806_Teacher_Medical_Reimbursement_Listing\*
*STC807JQ (batch report job) was NOT staged -- report layouts and data sources are Unable to determine from source code.*
*Document standard: Business View v2 | December 2026*

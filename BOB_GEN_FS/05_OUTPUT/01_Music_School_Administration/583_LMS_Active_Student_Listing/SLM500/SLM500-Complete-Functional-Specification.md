# SLM500 -- LMS Active Student Listing
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** 01 -- Music School Administration | **Module:** LMS (S583)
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

SLM500CL/SLM500 is the LMS Active Student Listing module for the Yamaha Music (Asia)
AS/400 School Administration System. It is a one-screen selection and submission module:
an authorised school user (SGM580 check, group 'SCH', minimum level 1, program 'SLM500')
enters a Year/Month (pre-filled with the current month), answers whether the data should be
emailed in Excel format (Y/N), and optionally schedules a deferred run date and time. The
RPG program validates all four inputs against a battery of date utilities; on success the
CL controller resolves the destination job queue from system option 8228 (via MENU16),
submits the report job SLM501JQ (immediately, or deferred to the requested date and time),
and displays the standard background-job message screen for job reference 'LMS_ActLst'.

The report program SLM501JQ is not staged; its selection and output behaviour is
"Unable to determine from source code."

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SLM500CL | CLP | 78 | BIBASSRC/SCSRC | CL controller -- SGM580 auth, SLM500 call, job queue lookup, job submission, job message |
| SLM500 | RPG OPM | 268 | BIBASSRC/SCSRC | Selection screen with full input validation |
| SLM500FM | DDS DSPF | 70 | BIBASSRC/SCSRC | Display file (SCRN1 selection screen) |
| SBMPGM | -- | -- | -- | Not used by this module (uses SBMJOB directly) |

### 1.2 Scope

This document covers all three staged source members of the SLM500 family plus the
documented interfaces of the shared utilities they call (SGM580, DATGET, DATCHG, DAT508,
DAT507, SGM525, DAT506, DAT505, IDATE, MENU16, MSGJOBQ). The submitted report program
SLM501JQ is not staged and is marked Not found.

---

## 2. Program Overview

### 2.1 SLM500CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SLM500CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 78 |
| Purpose | Authenticate the school user, run the selection screen, submit the report job, show the job message |
| Entry Parameters | None (retrieves user profile via RTVUSRPRF) |
| External Calls | SGM580 (auth), SLM500 (selection), MENU16 (option 8228), SLM501JQ (via SBMJOB), MSGJOBQ (job message) |
| Auth Check | SGM580 called with 'SCH', &ASUSR, MINLVL=1, PRGNM='SLM500'; if CANCOD not 'OK', program ends before any screen |

### 2.2 SLM500 -- Selection and Validation RPG

| Attribute | Value |
|---|---|
| Program Name | SLM500 |
| Program Type | OPM RPG (fixed format) |
| Library | BIBASSRC/SCSRC |
| Lines | 268 |
| Purpose | Display the selection screen; validate Year/Month, Excel flag, Run at Date and Time; return command key to the controller |
| Entry Parameters | XREPYM (6, YYYYMM), XYN (1, Excel Y/N), XCMDKY (2, command key returned to CL), XRUNDT (6, run at date dd/mm/yyyy), XRUNTM (6, run at time hhmmss) |
| Files Accessed | SLM500FM (display), MENUCTL (R) |
| External Calls | DATGET, DATCHG, DAT508, DAT507, SGM525, DAT506, DAT505, IDATE |
| Error Messages | ERR array, 7 messages (see section 17) |

### 2.3 SLM500FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SLM500FM |
| File Type | DDS Display File (24 x 80, DS3) |
| Record Formats | SCRN1 (selection: Year/Month, Excel flag, Run at Date, Run at Time, error line) |
| Screen Title | 'LMS Active User Listing' (row 2); field caption row 5 reads 'To Print Adm Fee Listing For' (inherited label -- see Technical Observations) |
| Command Keys | CF01, CF07, CF02 (CF02 has no RPG handler) |
| Last Modified | 05/08/2025 by TAYLH (from TS comments in SLM500FM) |

---

## 3. Functional Specification

### 3.1 SLM500CL -- Authentication

| Field | Description |
|---|---|
| Function Name | SLM500CL -- auth |
| Description | Authenticates the user as a registered School User |
| Trigger | Menu option selection |
| Processing | 1. RTVUSRPRF to get &ASUSR. 2. CALL SGM580 PARM('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'SLM500', &CANCOD, &STRNUM, &SPELVL). 3. IF &CANCOD *NE 'OK' GOTO END. |
| Error Conditions | If CANCOD not 'OK', the program exits silently with no message to the user |

### 3.2 SLM500 -- Selection Screen and Validation

| Field | Description |
|---|---|
| Function Name | SLM500 mainline |
| Description | Displays SCRN1, pre-fills the current month, validates all inputs, returns the command key |
| Trigger | Called by SLM500CL with &RYM (dec 6,0), &YNC (1), &CMDKY (2), &XRUNDT (dec 6,0), &XRUNTM (dec 6,0) |
| Processing | 1. Chain MENUCTL (key 1) for header text. 2. Retrieve system date (DATGET), convert to YYYYMMDD (DATCHG), get screen date with century (DAT508), derive current YYYYMM (CURDTE/100) into the Year/Month field. 3. EXFMT SCRN1. 4. Cmd01 (KA): return command key 'KA' and end. 5. Validate Year/Month: not zero (ERR,1); treat YYYYMM as the 1st of the month; calendar check via SGM525 (ERR,6); year range via DAT506. 6. Validate Excel flag: must be Y or N (ERR,7). 7. If Run at Date and Run at Time are both zero: skip. Otherwise: date not zero (ERR,2); convert via DAT505; calendar check via IDATE (ERR,2); year range via DAT506 (its error text); date not before current (ERR,3); time not zero (ERR,4); time bounds and minutes/seconds <= 59 (ERR,5); if the date is today, time must not be before the current time (ERR,5). 8. On Cmd07 (KG): return command key 'KG' and end. |
| Files Used | MENUCTL (chain) |
| Programs Called | DATGET, DATCHG, DAT508, DAT507, SGM525, DAT506, DAT505, IDATE |

### 3.3 SLM500CL -- Job Submission

| Field | Description |
|---|---|
| Function Name | SLM500CL -- submission |
| Description | Resolves the job queue and submits the report job |
| Trigger | SLM500 returned command key other than 'KA' |
| Processing | 1. CHGVAR &CTLQS VALUE(8228); CALL MENU16 to resolve the option value into &CTLQAL; &RUNQ = &CTLQAL. 2. Convert the numeric Year/Month to a 6-character value (&RYMC). 3. If &XRUNDT is not zero: SBMJOB CMD(CALL PGM(SLM501JQ) PARM(&RYMC &YNC)) JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM); then CALL MSGJOBQ 'LMS_ActLst'. 4. Otherwise (label SCREEN1): SBMJOB ... JOBQ(&RUNQ); then CALL MSGJOBQ PARM('LMS_ActLst'). |
| Programs Called | MENU16, SLM501JQ (submitted), MSGJOBQ |
| Error Conditions | No explicit submission error handling in the staged source |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication (SLM500CL) | Verify school user identity and level | IBM i user profile | Go/no-go | SGM580, SCHUSR (via SGM580) |
| Selection Screen (SLM500) | Collect and pre-fill criteria | User keystrokes | Validated criteria + command key | MENUCTL, date utilities |
| Input Validator (SLM500) | Validate month, flag, deferred date/time | SCRN1 fields | Pass or error message | SGM525, DAT506, DAT505, IDATE, DATCHG |
| Job Submitter (SLM500CL) | Resolve queue, submit SLM501JQ, show confirmation | Validated criteria | Background job + message screen | MENU16, MSGJOBQ, SLM501JQ |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SLM500CL, which retrieves the IBM i user profile and calls SGM580
   (group 'SCH', minimum level 1, program 'SLM500'). On failure the controller ends
   silently.
2. SLM500CL calls SLM500 with blank/default criteria. SLM500 chains MENUCTL, retrieves
   the system date, pre-fills the Year/Month field with the current YYYYMM, and displays
   SCRN1.
3. The user may press Cmd01 (end, nothing submitted) or Cmd07 (accept).
4. On Cmd07, SLM500 validates: Year/Month not blank and a real month within the valid
   year range; Excel flag Y or N; deferred Run at Date/Time either both blank or both
   present, a valid non-past calendar date in range, and a valid time not in the past on
   the current day. Any failure shows the matching error and re-displays SCRN1.
5. On success SLM500 returns command key 'KG'. SLM500CL resolves the job queue from
   system option 8228 via MENU16 and converts the Year/Month to a 6-character value.
6. SLM500CL submits SLM501JQ to that queue -- as a deferred job with SCDDATE/SCDTIME when
   a run-at date/time was supplied, otherwise immediately -- and displays the MSGJOBQ
   confirmation screen for job reference 'LMS_ActLst'.
7. The controller ends and the user returns to the menu.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu option LMS Active Student Listing selected] --> B[SLM500CL retrieves IBM i user profile]
  B --> C[SGM580 school user authority check, minimum level 1, program SLM500]
  C --> D{Check passed}
  D -- No --> E[Exit silently to calling menu]
  D -- Yes --> F[SCRN1 selection screen, Year/Month pre-filled with current YYYYMM]
  F --> G{User action}
  G -- Cmd01 Return --> H[Exit module, nothing submitted]
  G -- Cmd07 Accept --> I[Validate Year/Month, Excel flag, Run at Date and Time]
  I --> J{All validations passed}
  J -- No --> K[Show error message, return to selection screen]
  J -- Yes --> L[Resolve job queue from system option 8228]
  L --> M{Run at Date supplied}
  M -- Yes --> N[Submit SLM501JQ as deferred job with schedule date and time]
  M -- No --> O[Submit SLM501JQ immediately to the job queue]
  N --> P[Show background job message screen for job reference LMS_ActLst]
  O --> P
  P --> Q[Return to menu]
```

---

## 6. Decision Logic

### 6.1 Authentication

| Condition | Action |
|---|---|
| SGM580 returns CANCOD = 'OK' | Continue to SLM500 |
| SGM580 returns CANCOD other than 'OK' | End silently (GOTO END) |

### 6.2 Year/Month Validation

| Condition | Action |
|---|---|
| XREPYM = 0 | ERR,1 "Year / Month must not be blank." |
| YYYYMM+'01' fails SGM525 calendar check | ERR,6 "Year/Month must be in YYYYMM format." |
| Year fails DAT506 range check | DAT506 error text shown |
| All pass | Continue |

### 6.3 Excel Flag Validation

| Condition | Action |
|---|---|
| XYN = 'Y' or 'N' | Continue |
| Any other value | ERR,7 "Please reply 'Y' or 'N' for download to excel file." |

### 6.4 Run at Date/Time Validation

| Condition | Action |
|---|---|
| Both zero | Skip all deferred validation |
| Date = 0 but time set | ERR,2 |
| Date not a valid calendar date (IDATE) | ERR,2 |
| Year out of range (DAT506) | DAT506 error text |
| Date before current system date | ERR,3 |
| Date set, time = 0 | ERR,4 |
| Time out of 000001-235959, or minutes > 59, or seconds > 59 | ERR,5 |
| Date = today and time < current system time | ERR,5 |
| All pass | Convert date to YYYYMMDD for the job schedule |

### 6.5 Job Submission

| Condition | Action |
|---|---|
| XCMDKY = 'KA' | Controller ends without submitting |
| XCMDKY other (KG) and XRUNDT = 0 | SBMJOB SLM501JQ to &RUNQ, no schedule |
| XCMDKY other (KG) and XRUNDT not 0 | SBMJOB SLM501JQ to &RUNQ with SCDDATE/SCDTIME |
| After submission in both cases | CALL MSGJOBQ 'LMS_ActLst' |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Auth (silent) | Menu entry | Selection screen, or silent exit |
| Selection screen | Program start after auth | Waiting for Cmd01/Cmd07 |
| Validation failure | Any failed check on Cmd07 | Selection screen with error message |
| Submission | All validations pass | Job submitted; MSGJOBQ screen |
| Module end | MSGJOBQ returns / Cmd01 | Back at calling menu |

---

## 8. Business Rules

The full business rules for this module (embedded verbatim from
`SLM500-Business-Rules-Wiki.md`, section 4):

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller retrieves the IBM i user profile and calls SGM580 with user group 'SCH', minimum
access level 1, and program name 'SLM500'. If the check returns a cancel code other than
'OK', the controller ends without showing any screen.

Source: SLM500CL.CLP lines 38-42.

### BR-002: Minimum Access Level 1

**Rule:** The minimum access level required to use this module is 1, fixed in the CL
controller.

Source: SLM500CL.CLP line 25.

### BR-003: Year/Month Defaults to the Current Month

**Rule:** When the selection screen opens, the Year/Month field is pre-filled with the
current year and month in YYYYMM format.

Source: SLM500.RPG lines 74-76; SLM500FM.DSPF lines 36-44.

### BR-004: Year/Month Is Mandatory and Must Be a Valid Month

**Rule:** The Year/Month field must not be blank (or zero) and must represent a real
year/month: the system treats the entered YYYYMM as the first day of that month and
validates it as a calendar date, and also checks the year against the system-maintained
valid year range.

Source: SLM500.RPG lines 91-128.

### BR-005: Excel Email Flag Must Be Y or N

**Rule:** The "To receive data in EXCEL format by email" flag must be answered Y or N. Any
other answer is rejected with the message "Please reply 'Y' or 'N' for download to excel
file."

Source: SLM500.RPG lines 133-138; line 267 (ERR,7).

### BR-006: Run-at Date and Time Are Optional, but Must Be Supplied Together

**Rule:** The Run at Date and Run at Time fields are optional. If both are blank (zero),
the report runs immediately. If either is supplied, both are required.

Source: SLM500.RPG lines 142-151, 211-215.

### BR-007: Run-at Date Must Be a Valid Calendar Date Within the Valid Year Range

**Rule:** When a Run at Date is supplied it must be a real calendar date in dd/mm/yyyy
format and its year must fall inside the system-maintained valid year range.

Source: SLM500.RPG lines 155-183.

### BR-008: Run-at Date Cannot Be in the Past

**Rule:** The Run at Date cannot be before the current system date.

Source: SLM500.RPG lines 194-207.

### BR-009: Run-at Time Must Be a Valid Time, and Not in the Past on the Current Day

**Rule:** The Run at Time must be a valid hh:mm:ss with minutes and seconds each at most
59. If the Run at Date is the current date, the time must also be later than the current
system time.

Source: SLM500.RPG lines 217-246.

### BR-010: The Report Runs as a Background Job on a Configured Job Queue

**Rule:** On a successful accept (Cmd07), the CL controller looks up system option 8228 to
obtain the job queue name, and submits the report program SLM501JQ to that job queue as a
background job, receiving the Year/Month as a 6-character value and the Excel Y/N flag. A
validated run-at date/time makes the job a deferred job. The user's session is never
blocked by the report run.

Source: SLM500CL.CLP lines 57-76.

### BR-011: Job Queue Name Comes From System Option 8228

**Rule:** The destination job queue is read at run time from system option number 8228
through the shared menu option lookup utility (MENU16).

Source: SLM500CL.CLP lines 57-61.

### BR-012: Immediate Job Confirmation Is Shown After Submission

**Rule:** After the report job is submitted, the controller displays the standard
background-job message screen for job reference 'LMS_ActLst' before returning to the menu.

Source: SLM500CL.CLP lines 70-76.

### BR-013: Cmd01 Ends Without Submitting Anything

**Rule:** Pressing Cmd01 on the selection screen ends the module immediately; no report
job is submitted.

Source: SLM500.RPG lines 83-87; SLM500CL.CLP lines 50-52.

### BR-014: Validation Errors Return to the Same Screen

**Rule:** Every validation failure leaves the user on the same selection screen with the
error message displayed in the error line.

Source: SLM500.RPG (each failing branch sets the error text, message indicator, and
GOTO START); SLM500FM.DSPF line 27.

---

## 9. User Stories

The full user stories for this module (embedded verbatim from `SLM500-User-Stories.md`):

### US-001 | Secure Access to the LMS Active Student Listing

**As a** school administration user,
**I want to** be sure that only registered school users with sufficient access can request
this listing,
**so that** student-related data is protected from unauthorised use.

**Priority:** P0 -- Must Have

**Acceptance Criteria:**
- Given a staff member opens the module, when the controller checks the user's identity
  against the School User register at minimum access level 1, then only authorised users
  are allowed in.
- Given an authorised user passes the access check, then the selection screen (SCRN1)
  opens with the Year/Month field pre-filled with the current year/month.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001, BR-002

### US-002 | Request the Listing for a Year/Month

**As a** school administration user,
**I want to** request the LMS Active Student Listing for any valid year/month, with the
current month pre-filled,
**so that** I can produce the listing for the period I need without retyping the obvious
default.

**Priority:** P0 -- Must Have

**Acceptance Criteria:**
- Given I open the module, when I read the Year/Month field, then it already contains the
  current year/month in YYYYMM format.
- Given I leave the pre-filled value and press Cmd07, when the validations pass, then the
  report job is submitted for the current month.
- Given I enter a blank or zero Year/Month and press Cmd07, then "Year / Month must not be
  blank." is shown and I stay on the screen.
- Given I enter an impossible month such as 13 or 00, then "Year/Month must be in YYYYMM
  format." is shown.
- Given I enter a year outside the system's valid year range, then the year-range error
  message is shown.
- Given any validation fails, when I correct the field and press Cmd07 again, then the
  other criteria I already entered are still there.

**Business Rules Covered:** BR-003, BR-004, BR-014

### US-003 | Choose to Receive the Listing as an Emailed Excel File

**As a** school administration user,
**I want to** answer Y or N to "To receive data in EXCEL format by email?",
**so that** the listing is delivered in the format I need.

**Priority:** P1 -- Should Have | Confidence: Medium (delivery mechanism is in the not-staged report job)

**Acceptance Criteria:**
- Given I answer Y and press Cmd07, when the job is submitted, then the Excel flag 'Y' is
  passed to the report job.
- Given I answer N and press Cmd07, when the job is submitted, then the Excel flag 'N' is
  passed to the report job.
- Given I leave the flag blank or enter any other character and press Cmd07, then "Please
  reply 'Y' or 'N' for download to excel file." is shown.
- The actual email/Excel production is performed by the report job (SLM501JQ), whose
  source is not staged; the exact delivery behaviour is "Unable to determine from source
  code."

**Business Rules Covered:** BR-005

### US-004 | Defer the Report Run to a Future Date and Time

**As a** school administration user,
**I want to** optionally schedule the report to run at a future date and time,
**so that** the listing is produced exactly when I need it without me having to be at the
terminal.

**Priority:** P1 -- Should Have

**Acceptance Criteria:**
- Given I leave both Run at Date and Run at Time blank and press Cmd07, when the job is
  submitted, then it is scheduled to run immediately on the job queue.
- Given I enter a future Run at Date and Run at Time, when the job is submitted, then it
  is scheduled (deferred) for that date and time.
- Given I enter a Run at Time without a Run at Date, then "Run at Time can only be 0 if
  the Run at Date is blank." is shown.
- Given I enter a Run at Date without a Run at Time, then "Invalid Run at Date entered."
  is shown.
- Given I enter a Run at Date earlier than today, then "Run at Date cannot be before
  Current Date." is shown.
- Given I enter an invalid calendar date, then "Invalid Run at Date entered." is shown.
- Given I enter a Run at Date equal to today but a time earlier than now, then "Invalid
  Run at Time entered." is shown.
- Given I enter minutes or seconds above 59, then "Invalid Run at Time entered." is shown.

**Business Rules Covered:** BR-006, BR-007, BR-008, BR-009

### US-005 | Receive Immediate Confirmation That the Job Was Submitted

**As a** school administration user,
**I want to** see confirmation that my report job was submitted,
**so that** I know the listing is on its way and I can keep working.

**Priority:** P0 -- Must Have

**Acceptance Criteria:**
- Given I press Cmd07 and all validations pass, when the controller submits the report
  job to the configured job queue, then my session is not blocked by the report run.
- Given the job is submitted, when the controller displays the background job message
  screen, then it shows the status of the submitted job (job reference 'LMS_ActLst').
- Given I press Cmd01 on the selection screen instead of Cmd07, when the module ends,
  then no job is submitted and no message screen is shown.
- Given the job queue is taken from system option 8228, when the option is changed by
  administration, then new submissions go to the new queue without any change to this
  module.

**Business Rules Covered:** BR-010, BR-011, BR-012, BR-013

---

## 9A. Embedded ERD (Business View)

The full ERD content of `SLM500-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

The staged SLM500/SLM500CL source is a selection-and-submission module. The only database
files the staged source touches are the screen header store and the option store (the
latter via the year-range utility). The LMS active student data consumed by the report
lives in SLM501JQ, which is not staged.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| System Control | MENUCTL | Control Key (1) | Screen header text on SCRN1 |
| System Option | OPTIONX | Option Number | Valid year range (9911/9912) read by the year range utility; report job queue option 8228 resolved via MENU16 |
| School User | SCHUSR | User Number | Used indirectly by the SGM580 auth gate (chained by SGM580, not by SLM500) |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_CONTROL {
        num ControlKey PK
        char ScreenTitle
    }
    SYSTEM_OPTION {
        num OptionNumber PK
        char OptionValue
    }
    SCHOOL_USER {
        num UserNumber PK
        char UserName
        num AccessLevel
    }
    SYSTEM_OPTION ||--o{ SYSTEM_CONTROL : "configures (year range, job queue)"
    SCHOOL_USER ||--o{ SYSTEM_CONTROL : "access gate (via SGM580)"
```

> **Scope note:** The report data entities (the LMS active student records listed by
> SLM501JQ) are not shown because SLM501JQ is not staged. Any statement about them is
> "Unable to determine from source code."

### 9A.3 Entity Definitions

#### 9A.3.1 System Control (MENUCTL)

**Purpose:** Shared screen header store; chained once by SLM500 with key 1 to fill the
screen title and school name areas on SCRN1.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | Numeric 1,0 | Fixed value 1 for this chain |
| Screen Title / School Name | Character 40+78 | Header text shown on SCRN1 |

#### 9A.3.2 System Option (OPTIONX)

**Purpose:** System configuration store. The staged module reads it in two ways: the
year-range utility (DAT506) chains it for option numbers 9911 (from year) and 9912 (to
year); the CL controller resolves option 8228 (report job queue) through the MENU16
utility.

| Field | Type | Business meaning |
|---|---|---|
| Option Number | Numeric 4,0 | Configuration item identifier (9911, 9912, 8228) |
| Option Value | Character 10 | Configured value (year or job queue name) |

#### 9A.3.3 School User (SCHUSR)

**Purpose:** Register of school users. Not chained by SLM500 itself, but used by the SGM580
authentication gate called from the CL controller.

| Field | Type | Business meaning |
|---|---|---|
| User Number | Numeric 5,0 | Unique school user identifier |
| User Name | Character 30 | Display name |
| Access Level | Numeric 1,0 | Checked against the minimum level (1) for this module |

### 9A.4 Relationship Descriptions

| From | To | Relationship | How it is used |
|---|---|---|---|
| System Option | System Control | Configuration | Option values (year range, job queue) configure how the module validates input and where it sends jobs. |
| School User | System Control | Access gate | The SGM580 gate verifies the caller is a School User with at least access level 1 before any screen appears. |
| Selection criteria | Report job | Data handoff | The validated Year/Month (6 chars) and Excel flag (1 char) are the only data passed from this module to SLM501JQ; the job's own data sources are not provable from staged source. |

### 9A.5 Key Design Notes

1. **Thin interactive layer.** SLM500/SLM500CL intentionally hold no report data.
2. **Configuration-driven behaviour.** The job queue (option 8228) and the valid year
   range (options 9911/9912) are data, not code.
3. **Report job boundary.** SLM501JQ is the point where the actual LMS active student data
   is read; it is outside the staged source for this module.
4. **No writes.** The staged module writes no database records.

### 9A.6 Known Gaps and Migration Notes

- The physical file definitions for MENUCTL and OPTIONX are not staged in this module
  folder; field types are inferred from staged source usage.
- The tables, keys, and selection logic of the report job SLM501JQ are "Unable to
  determine from source code."
- Migration should preserve the option-number configuration items (8228, 9911, 9912) or
  map them to named configuration.

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Year/Month (Cmd07) | Must not be blank/zero | "Year / Month must not be blank." |
| V-002 | SCRN1 | Year/Month (Cmd07) | Must form a real calendar month | "Year/Month must be in YYYYMM format." |
| V-003 | SCRN1 | Year/Month (Cmd07) | Year within system-maintained valid range | Error text from DAT506 |
| V-004 | SCRN1 | Excel email flag (Cmd07) | Must be Y or N | "Please reply 'Y' or 'N' for download to excel file." |
| V-005 | SCRN1 | Run at Date (Cmd07) | Required if Run at Time is set | "Invalid Run at Date entered." |
| V-006 | SCRN1 | Run at Date (Cmd07) | Valid calendar date | "Invalid Run at Date entered." |
| V-007 | SCRN1 | Run at Date (Cmd07) | Year within valid range | Error text from DAT506 |
| V-008 | SCRN1 | Run at Date (Cmd07) | Not before current system date | "Run at Date cannot be before Current Date." |
| V-009 | SCRN1 | Run at Time (Cmd07) | Required if Run at Date is set | "Run at Time can only be 0 if the Run at Date is blank." |
| V-010 | SCRN1 | Run at Time (Cmd07) | Valid hh:mm:ss, minutes and seconds <= 59 | "Invalid Run at Time entered." |
| V-011 | SCRN1 | Run at Time (Cmd07) | Not in the past when the date is today | "Invalid Run at Time entered." |

---

## 11. Business Objects

| Business Object | Backing File / Vehicle | Lifecycle in this module | Notes |
|---|---|---|---|
| Selection Criteria | SCRN1 fields | Collected and validated | Year/Month, Excel flag, run-at date/time |
| Report Job | SLM501JQ (submitted) | Created as a background job | Receives Year/Month (6 chars) and Excel flag |
| Menu Control | MENUCTL | Read-only | Header text |
| System Option | OPTIONX (via DAT506/MENU16) | Read-only | Year range, job queue |

---

## 12. Database Analysis

### 12.1 MENUCTL -- Menu Control

- **Access:** Chain key 1 once at SLM500 start.
- Fields used: header text areas. PF not staged.

### 12.2 OPTIONX -- System Option Store

- **Access:** Chained by DAT506 (keys 9911, 9912) for the valid year range; resolved via
  MENU16 for option 8228 (job queue).
- PF not staged.

### 12.3 SCHUSR -- School User Register

- **Access:** Not chained by SLM500; chained inside SGM580 for the auth gate.
- PF not staged.

### 12.4 Report Data (SLM501JQ)

- The data sources of the report job are "Unable to determine from source code" (program
  not staged).

### 12.5 ERD Diagram

See section 9A.2 (Figure 4).

---

## 13. Data Flow

1. **Menu -- SLM500CL:** no data.
2. **RTVUSRPRF -- SLM500CL:** current IBM i user profile.
3. **SGM580 -- SLM500CL:** cancel code ('OK' or not), school user number, access level.
4. **SLM500CL -- SLM500:** Year/Month (dec 6,0), Excel flag (1), command key (2, out),
   run-at date (dec 6,0), run-at time (dec 6,0).
5. **MENUCTL -- SLM500:** header text.
6. **Date utilities -- SLM500:** system date (DATGET/DAT508), conversions (DATCHG,
   DAT507, DAT505), validation results (SGM525, DAT506, IDATE).
7. **MENU16 -- SLM500CL:** job queue name for option 8228.
8. **SLM500CL -- SLM501JQ (SBMJOB):** Year/Month (6 chars) + Excel flag; optional
   SCDDATE/SCDTIME for deferred runs.
9. **MSGJOBQ -- SLM500CL:** displays the job status screen for 'LMS_ActLst'.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection (SLM500FM, record format: SCRN1)

| Field | Position | Business meaning |
|---|---|---|
| Program ID label | row 1 | 'SLM500' |
| Screen title | row 2 | 'LMS Active User Listing' |
| Header text | rows 1-2 | School name from the menu control file; current date and time |
| Field caption | row 5 | 'To Print Adm Fee Listing For' (inherited label -- see Technical Observations) |
| Year/Month (XREPYM) | row 7 | 6-digit YYYYMM; pre-filled with the current month |
| Excel email flag (XYN) | row 10 | 1 character; question 'To receive data in EXCEL format by email? Y/N' |
| Run at Date (XXRUND) | row 14 | dd/mm/yyyy; optional |
| Run at Time (XRUNTM) | row 16 | hh:mm:ss; optional |
| Error message (ERROR) | row 20 | 60-character error line |
| Command keys | row 22 | Cmd 01 = Return; Cmd 07 = Accept Print |

#### SCRN1 Function Keys

| Key | Action |
|---|---|
| Cmd01 | Return -- end the module, nothing submitted |
| Cmd07 | Accept Print -- validate and submit the report job |
| Cmd02 | Defined in the display file; no handler in the RPG (no observable action) |

#### SCRN1 Indicators

| Indicator | Effect |
|---|---|
| 21 | Inverse/protected display on the Year/Month field (year/month errors) |
| 22 | Inverse display on the Run at Date field (date errors) |
| 23 | Inverse display on the Run at Time field (time errors) |
| 24 | Inverse display on the Excel flag field (flag error) |

---

## 15. Reports

| Report | Vehicle | Notes |
|---|---|---|
| LMS Active Student Listing | SLM501JQ (background job) | Submitted to the job queue from option 8228; receives Year/Month (6 chars) and Excel Y/N flag; optional deferred schedule. Content and layout: "Unable to determine from source code" (SLM501JQ not staged). Excel/email production: "Unable to determine from source code." |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| SGM580 | SLM500CL | School User auth (SCH, MINLVL 1, 'SLM500') | Available (staged) |
| SLM500 | SLM500CL | Selection and validation | Available (staged) |
| MENU16 | SLM500CL | Option 8228 lookup (job queue) | Available (CTLSRC) |
| SLM501JQ | SLM500CL (SBMJOB) | Batch report job | Not found (not staged) |
| MSGJOBQ | SLM500CL | Background job message screen | Available (CTLSRC) |
| DATGET | SLM500 | System date | Available (CTLSRC) |
| DATCHG | SLM500 | Date format conversion | Available (CTLSRC) |
| DAT508 | SLM500 | Screen date with century | Available (CTLSRC) |
| DAT507 | SLM500 | Date format conversion | Available (CTLSRC) |
| SGM525 | SLM500 | Calendar date check | Available (CTLSRC) |
| DAT506 | SLM500 | Valid year range check | Available (CTLSRC) |
| DAT505 | SLM500 | Date conversion | Available (CTLSRC) |
| IDATE | SLM500 | Date validity check | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Formats | Used By |
|---|---|---|
| SLM500FM | SCRN1 | SLM500 |

---

## 17. Error Handling

| Situation | Handling |
|---|---|
| SGM580 auth fails | Silent exit to the calling menu (no message) |
| Year/Month blank | ERR,1 on the error line; stay on SCRN1 |
| Year/Month invalid month | ERR,6; stay on SCRN1 |
| Year out of range | DAT506 error text; stay on SCRN1 |
| Excel flag not Y/N | ERR,7; stay on SCRN1 |
| Run at Date missing/invalid | ERR,2 (or DAT506 text); stay on SCRN1 |
| Run at Date in the past | ERR,3; stay on SCRN1 |
| Run at Time missing | ERR,4; stay on SCRN1 |
| Run at Time invalid or same-day past | ERR,5; stay on SCRN1 |
| Job submission | No explicit error handling in the staged source |

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 from SLM500CL: group 'SCH', &ASUSR, MINLVL=1, PRGNM 'SLM500' |
| Access level | Hardcoded as 1 (&MINLVL) in SLM500CL |
| Failure behaviour | Silent exit when CANCOD is not 'OK' |
| Job submission | Report job runs under the submitting user's authority on the configured queue |
| Data access | No database writes from the staged module |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  M[Music School Administration menu] --> W[SLM500CL]
  W --> A[SGM580 auth gate]
  W --> P[SLM500 selection and validation]
  W --> O[MENU16 option lookup]
  W --> J[SLM501JQ report job via SBMJOB, not staged]
  W --> MJ[MSGJOBQ job message]
  P --> U1[DATGET / DATCHG / DAT508 / DAT507]
  P --> U2[SGM525 / DAT506 / DAT505 / IDATE]
```

| Level | Program | Called By | Notes |
|---|---|---|---|
| 0 | Menu | -- | Entry point |
| 1 | SLM500CL | Menu | Controller |
| 2 | SGM580, SLM500, MENU16, MSGJOBQ | SLM500CL | Auth, selection, option lookup, job message |
| 2 | SLM501JQ | SLM500CL (via SBMJOB) | Report job, not staged |
| 3 | Date utilities (DATGET, DATCHG, DAT508, DAT507, SGM525, DAT506, DAT505, IDATE) | SLM500 | Shared date services |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  W[SLM500CL] --> P[SLM500]
  W --> A[SGM580]
  W --> O[MENU16]
  W --> J[SLM501JQ via SBMJOB]
  W --> MJ[MSGJOBQ]
  P --> F1[SLM500FM display file]
  P --> F2[MENUCTL]
  P --> D1[DATGET]
  P --> D2[DATCHG]
  P --> D3[DAT508]
  P --> D4[DAT507]
  P --> D5[SGM525]
  P --> D6[DAT506]
  P --> D7[DAT505]
  P --> D8[IDATE]
  D6 --> F3[OPTIONX]
  O --> F3
```

---

## 21. Logical Architecture

| Layer | Components | Notes |
|---|---|---|
| Presentation | SLM500FM (SCRN1), MSGJOBQ screen | Single selection screen plus job confirmation |
| Application | SLM500 (validation), SLM500CL (auth + submission) | Thin interactive layer |
| Batch | SLM501JQ | Report job, not staged |
| Data | MENUCTL, OPTIONX (via utilities), SCHUSR (via SGM580) | All read-only |
| Shared services | 8 date utilities, MENU16, MSGJOBQ | CTLSRC |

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

Low-to-moderate. SLM500 is a single flat validation routine with eight date-utility calls;
SLM500CL is a short linear sequence (auth, call, option lookup, SBMJOB, message). No
subroutines, no loops except the EXFMT loop.

### 23.2 Notable Patterns

- **Select-then-submit pattern:** the RPG returns a two-character command key ('KA'/'KG')
  to the CL, which owns job submission -- a common house pattern in the report modules.
- **Deferred job support** via SBMJOB SCDDATE/SCDTIME, driven by validated run-at
  date/time fields.
- **Option-driven job queue** (8228) instead of a hard-coded queue.

### 23.3 Missing Documentation

- SLM501JQ (report job) is not staged; its contents, selection, and Excel/email mechanism
  are "Unable to determine from source code."
- The menu option number for this module is not present in the staged source.
- PF definitions for MENUCTL and OPTIONX are not staged in this folder.

### 23.4 Commented-out / removed code

- **Inherited screen label:** SCRN1 row 5 reads 'To Print Adm Fee Listing For Year /
  Month'. The "Adm Fee Listing" wording does not match this module's purpose and appears
  carried over from another listing module's display file. (Inference, clearly flagged.)
- **Dead command key:** CF02 is defined on SCRN1 in the display file but the RPG has no
  handler for it; Cmd02 does nothing.
- **Duplicate command key line:** the SCRN3-style bottom line in the display file is
  defined only once here (row 22); no anomaly.
- No commented-out (column-7 '- ') code lines were found in the staged SLM500 source.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| MENUCTL | Read (chain) | Available (CTLSRC) |
| OPTIONX | Read (via DAT506 chain, MENU16 resolve) | Available (CTLSRC; used by DAT506) |
| SCHUSR | Read (inside SGM580) | Available (SCSRC) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SLM500CL | CL controller | Available (staged) |
| SLM500 | Selection and validation | Available (staged) |
| SGM580 | Auth gate | Available (SCSRC, staged) |
| MENU16 | Option lookup | Available (CTLSRC) |
| MSGJOBQ | Job message screen | Available (CTLSRC) |
| DATGET | System date | Available (CTLSRC) |
| DATCHG | Date conversion | Available (CTLSRC) |
| DAT508 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| SGM525 | Calendar date check | Available (CTLSRC) |
| DAT506 | Year range check | Available (CTLSRC) |
| DAT505 | Date conversion | Available (CTLSRC) |
| IDATE | Date validity | Available (CTLSRC) |
| SLM501JQ | Batch report job | Not found (not staged) |

### A.3 Display Files

| Display File | Availability |
|---|---|
| SLM500FM | Available (staged) |
| SGM580FM | Available (staged, used by SGM580) |
| MSGJOBFM | Used by MSGJOBQ (shared utility) |

### A.4 Printer Files

None in the staged module source (report output, if any, belongs to SLM501JQ).

### A.5 Summary

3 staged source files for the module; 10 shared utilities; 1 not-found dependency (SLM501JQ).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SLM500CL.CLP | 78 | 01_SOURCE_FILE\SLM500CL_LMS_Active_Student_Listing\SLM500CL.CLP |
| SLM500.RPG | 268 | 01_SOURCE_FILE\SLM500CL_LMS_Active_Student_Listing\SLM500.RPG |
| SLM500FM.DSPF | 70 | 01_SOURCE_FILE\SLM500CL_LMS_Active_Student_Listing\SLM500FM.DSPF |

Full text remains in the staged source folder; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Standard | Notes |
|---|---|---|---|
| 2.0 | December 2026 | Business View v2 (S501-S600 batch) | Generated from staged OPM source; markdown only; mermaid source blocks in-document |

---

## Appendix D: Program Call Matrix

### D.1 SLM500CL (5 called programs)

| Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| SLM500 | Selection and validation | 01_SOURCE_FILE\SLM500CL_LMS_Active_Student_Listing\ |
| MENU16 | Option 8228 lookup | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| SLM501JQ | Report job (SBMJOB) | Not found |
| MSGJOBQ | Job message screen | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### D.2 SLM500 (8 external calls)

| Target | Purpose | Where Staged |
|---|---|---|
| DATGET | System date | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| DATCHG | Date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| DAT508 | Screen date with century | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| DAT507 | Date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| SGM525 | Calendar date check | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| DAT506 | Year range check | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| DAT505 | Date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| IDATE | Date validity | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### D.3 Summary Statistics

- Total programs in call tree: 14 (including SLM501JQ)
- Total display files: 1 module display file (+ shared utility display files)
- Total database files touched by staged source: 3 (all read-only)
- Not found: SLM501JQ

---

*End of SLM500 Complete Functional Specification (Business View v2.0) | December 2026*

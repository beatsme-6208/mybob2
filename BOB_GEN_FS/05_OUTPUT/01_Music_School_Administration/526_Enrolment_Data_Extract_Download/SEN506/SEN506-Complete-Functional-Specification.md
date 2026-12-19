# SEN506 -- Enrolment Data Extract & Download
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

The following diagrams are referenced by file name. In this Markdown-only batch they are NOT
rendered: each figure exists in this document (and the companion .md documents) as a
placeholder plus a Mermaid source block, to be rendered separately.

| Figure | File | Section | Description | Status |
|---|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 (also BR wiki section 5) | SEN506 main process flow | to be rendered separately -- mermaid source in section 5.2 of this doc |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph | to be rendered separately -- mermaid source in section 20 of this doc |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy | to be rendered separately -- mermaid source in section 19 of this doc |
| Figure 4 | `diagrams/fig4_erd.jpg` | 9A and 12.4 | Entity relationship diagram | to be rendered separately -- mermaid source in section 9A of this doc |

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

SEN506CL/SEN506 is the Enrolment Data Extract & Download module for the Yamaha Music (Asia)
AS/400 (JDA) Music School Administration system. It lets an authorised user describe one
enrolment data extract request on a single selection screen (SCRN1): a report month (YYYYMM),
an optional run-at date and time, and up to four extract types to include. The interactive
part performs only collection and validation of that selection. Once the user accepts
(Cmd07), the CL controller looks up the target job queue name from the menu system (MENU16,
option value 8228) and submits ONE background job (SEN506JQ), immediately or scheduled at the
entered date and time. The background job opens two enrolment files with shared-access
overrides and runs, in fixed order, the extract program(s) corresponding to each marked
option, passing the report month to each. A job queue notification (MSGJOBQ) announces the
job to the user.

The extract programs themselves (SEN507C1, SEN507C2, SEN507C3, SEN507C4, SST910JQ) and the
two enrolment files (SENENR, SFEENR) are not staged; the content, output destinations, and
failure behaviour of the actual extracts are Unable to determine from source code.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SEN506CL | CLP | 69 | BIBASSRC/SCSRC | CL controller -- parameter hand-off, job queue lookup, SBMJOB submission, MSGJOBQ |
| SEN506 | RPG OPM | 297 | BIBASSRC/SCSRC | Selection screen program (SCRN1) with full validation |
| SEN506FM | DDS DSPF | 91 | BIBASSRC/SCSRC | Display file (SCRN1 selection screen) |
| SEN506JQ | CLP | 44 | BIBASSRC/SCSRC | Background extract job -- runs the selected extract programs in sequence |

### 1.2 Scope

This document covers all four staged source members of the SEN506 family: the controller, the
selection screen program, the display file, and the background job. Callee extract programs
SEN507C1-C4 and SST910JQ are not staged and are catalogued in Appendix A as "Not found";
their behaviour is documented only as far as the call parameters visible in SEN506JQ prove.
Shared utilities (MENU16, MSGJOBQ, DAT505, DAT506, DAT507, DAT508, DATCHG, DATGET, IDATE,
SGM525, SGM670) are catalogued in Appendix A with their staged/CTLSRC availability.

---

## 2. Program Overview

### 2.1 SEN506CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SEN506CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 69 |
| Purpose | Hands parameters to SEN506, resolves the target job queue name from the menu system, submits the SEN506JQ background job (scheduled or immediate), and sends the MSGJOBQ notification |
| Entry Parameters | None |
| External Calls | SEN506 (selection screen), MENU16 (job queue name lookup, option 8228), SBMJOB SEN506JQ (batch submission), MSGJOBQ (notification) |
| Auth Check | NONE -- the staged controller contains no SGM580 or GETUSR call. Access is enforced by the calling menu and IBM i object authority |
| Modification Notes | 061205 TAYLH: submit ONE job for all extractions instead of one per extract; 250711 TAYLH: add Option 4 (extract enrolment data from student class by School, Course, Day) |

### 2.2 SEN506 -- Selection Screen RPG

| Attribute | Value |
|---|---|
| Program Name | SEN506 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 297 |
| Purpose | Displays SCRN1; validates extract month, extract options, and optional run-at date/time; returns CANCOD 'OK' (accept) or 'KA' (cancel) |
| Entry Parameters | 8 -- report month (6,0), options 1-4 (1 char each), run-at date (6,0), run-at time (6,0), cancel/accept code (2 char) |
| Subroutines | 1 (INIT -- initialise title, system date, system year-month, screen date with century) |
| Files Accessed | SEN506FM (workstation), MENUCTL (read chain, header/footer), MENUPRF (read chain by user profile), *USRID SDS (user profile name) |
| External Calls | DAT507, SGM525, DAT506 (month and date validation); DAT505, IDATE, DATCHG (run-at date build/validate); DATGET, DAT508 (screen date). SGM670 (email check) is called only in COMMENTED-OUT code |

### 2.3 SEN506FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SEN506FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 91 |
| Record Formats | SCRN1 (selection screen, 24x80 DS3) |
| Screen Title | 'Student Enrolment Extract & Download' (from SEN506 TTL,1; displayed in TITLE field) |
| File-level Keywords | DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24), PRINT, CF01, CF07 |
| Last Modified | 20110725 092548 TAYLH (from %%TS stamp in SEN506FM) |

### 2.4 SEN506JQ -- Background Extract Job (CLP)

| Attribute | Value |
|---|---|
| Program Name | SEN506JQ |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 44 |
| Purpose | Batch job body: shared-access overrides on SENENR and SFEENR, then runs each selected extract program in fixed order, then clears all file overrides |
| Entry Parameters | 5 -- OPT1, OPT2, OPT3, OPT4 (1 char each), REPYMC (6 char report month) |
| External Calls | SEN507C1 (option 1), SEN507C2 (option 2), SEN507C3 + SEN507C4 (option 3, back-to-back), SST910JQ (option 4) -- all NOT STAGED |
| Modification Notes | 250711 TAYLH: add Option 4 (extract from student class by School, Course, Day) |

---

## 3. Functional Specification

### 3.1 SEN506CL -- Controller: Selection, Submission, Notification

| Field | Description |
|---|---|
| Function Name | SEN506CL -- Controller |
| Description | Runs the selection screen, and if accepted, submits the background extract job |
| Trigger | Called from menu option (menu option number not confirmed from source) |
| Inputs | None -- all parameters initialised to zero/blank in the controller |
| Processing | 1. CALL SEN506 PARM(&REPYM &OPT1 &OPT2 &OPT3 &OPT4 &XRUNDT &XRUNTM &CANCOD). 2. IF &CANCOD = 'KA' GOTO END (no job). 3. CHGVAR &CTLQS VALUE(8228); CALL MENU16 PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL); &RUNQ = &CTLQAL (job queue name from menu). 4. Convert numeric month to character (&REPYMC). 5. IF &XRUNDT *NE 0: convert date/time to character and SBMJOB SEN506JQ with SCDDATE/SCDTIME (scheduled). ELSE: SBMJOB SEN506JQ immediately on &RUNQ. 6. CALL MSGJOBQ PARM('SEN506    '). 7. END. |
| Outputs | One background job named SEN506JQ on the menu-configured queue; one MSGJOBQ notification |
| Programs Called | SEN506, MENU16, MSGJOBQ; SBMJOB SEN506JQ |
| Error Conditions | None handled in the controller -- validation lives entirely in SEN506. If the menu option value 8228 is missing or empty, the queue resolution behaviour depends on MENU16 -- Unable to determine from source code. |

### 3.2 SEN506 -- Mainline Initialisation

| Field | Description |
|---|---|
| Function Name | Mainline + INIT subroutine |
| Description | Prepare screen header, user context, and system date values before the first display |
| Trigger | Called by SEN506CL |
| Inputs | 8 parameters (PLIST): WREPYM, WOPT1-WOPT4, WRUNDT, WRUNTM, CANCOD |
| Processing | 1. OPEN MENUCTL; CHAIN key 1 (system name centred + screen footer); CLOSE. 2. Read user profile from *USRID SDS (columns 254-263); CHAIN MENUPRF by profile name; if found set the 5-digit user number, if not set it to zero. The retrieved user number is not used further in the staged source. 3. EXSR INIT: copy screen title (TTL,1 'Student Enrolment Extract & Download') to TITLE; DATGET for the 6-digit system date; DATCHG SYS to YMD for century/date; DAT508 for the screen date with century; DAT507 DMY to YMD to build the 8-digit system date; system year-month = 8-digit date DIV 100. 4. A former email-address gate (SGM670, modification 03124) is present but entirely commented out -- an empty test remains (see BR-018). |
| Files Used | MENUCTL (chain), MENUPRF (chain), *USRID (SDS read) |
| Programs Called | DATGET, DATCHG, DAT508, DAT507 |

### 3.3 SEN506 -- SCRN1 Display and Validation Loop

| Field | Description |
|---|---|
| Function Name | SCRN1 Validation |
| Description | Re-displays SCRN1 on every return and validates the entered selection in a fixed order |
| Trigger | Each EXFMT SCRN1 return |
| Inputs | WREPYM (6Y,0 YYYYMM), WOPT1-WOPT4 (1A), WWRUND (8Y,0 DDMMYYYY), WRUNTM (6Y,0 HHMMSS) |
| Processing | On entry to the loop: blank ERROR, clear error highlights (SETOF 21-23), initialise indicators 25 onward. Then, in order: (1) Cmd01 (KA) -> CANCOD 'KA', end. (2) The disabled email test (QDWNYN IFNE 'Y') -- body commented out, always passes. (3) Month: not zero (ERR,1); builds first-day-of-month date and validates as a real month via DAT507 + SGM525 (ERR,2); validates year range via DAT506 (validator's own message); not after the system year-month (ERR,3). (4) Options: all four not 'X' -> ERR,8 with all three highlight positions set; otherwise clears them. (5) Schedule: if run-at date AND time both zero -> skip to acceptance gate; if run-at date zero with a time given -> ERR,4; else build 8-digit date (DAT505), validate calendar date (IDATE, ERR,4), validate year range (DAT506, validator's message), and not before today (century then date comparison, ERR,5); then time: zero with a date given -> ERR,6; outside 000001-235959 -> ERR,7; minutes above 59 -> ERR,7; seconds above 59 -> ERR,7; if the run-at date is today and the time is already past -> ERR,7. Every failure: message in ERROR, offending field highlighted (reverse image + position cursor), GOTO START (screen redisplayed). |
| Error Messages | ERR,1 to ERR,8 (ERR,9 defined but unreachable -- see section 17) |
| Programs Called | DAT507, SGM525, DAT506, DAT505, IDATE, DATCHG |

### 3.4 SEN506 -- Accept / Cancel

| Field | Description |
|---|---|
| Function Name | Acceptance Gate |
| Description | Returns the selection result to the controller |
| Trigger | All validations passed and Cmd07 (KG) pressed; or Cmd01 (KA) pressed at any point |
| Processing | Cmd01 at any point: CANCOD = 'KA', end program (no job). Cmd07 with all validations passed: CANCOD = 'OK', end program. Any non-accepted return (NKG) loops back to the screen. |
| Outputs | CANCOD = 'KA' or 'OK' |

### 3.5 SEN506JQ -- Background Extract Execution

| Field | Description |
|---|---|
| Function Name | SEN506JQ |
| Description | Runs the selected extracts in fixed order inside one background job |
| Trigger | Submitted by SEN506CL via SBMJOB (job name SEN506JQ) |
| Inputs | OPT1-OPT4 ('X' = selected), REPYMC (6 char report month YYYYMM) |
| Processing | 1. OVRDBF SENENR SHARE(*YES); OVRDBF SFEENR SHARE(*YES). 2. IF OPT1 = 'X': set extract code '1', CALL SEN507C1 PARM('1' REPYMC). 3. IF OPT2 = 'X': extract code '2', CALL SEN507C2 PARM('2' REPYMC). 4. IF OPT3 = 'X': extract code '3', CALL SEN507C3 PARM('3' REPYMC); then extract code '4', CALL SEN507C4 PARM('4' REPYMC). 5. IF OPT4 = 'X': CALL SST910JQ PARM(REPYMC). 6. DLTOVR FILE(*ALL). |
| Outputs | The output of each extract program -- where that output goes and what it contains is Unable to determine from source code (extract programs not staged) |
| Programs Called | SEN507C1, SEN507C2, SEN507C3, SEN507C4, SST910JQ (all Not found) |
| Error Conditions | No error handling visible in the staged job body -- if an extract program fails or ends abnormally, the remaining statements after the failed CALL do not run, and the final DLTOVR may not execute. Detailed failure behaviour is Unable to determine from source code. |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Controller (SEN506CL) | Drive selection, resolve job queue, submit job, notify | User selection from SEN506 | One SEN506JQ job on the menu-configured queue; MSGJOBQ message | SEN506, MENU16, MSGJOBQ |
| Screen Initialiser (SEN506 mainline + INIT) | Screen header, user context, system date values | User profile, system clock | Title, date, year-month for SCRN1 | MENUCTL, MENUPRF, *USRID, DATGET, DATCHG, DAT508, DAT507 |
| Month Validator | Check extract month blank/valid/in-range/not-future | WREPYM | Error message + highlight, or pass | SGM525, DAT506, DAT507 |
| Option Validator | Check at least one extract option marked | WOPT1-WOPT4 | Error message + highlight, or pass | -- |
| Schedule Validator | Check run-at date/time pairing, calendar validity, range, not past | WWRUND, WRUNTM | Error message + highlight, or pass | DAT505, IDATE, DAT506, DATCHG |
| Job Submitter (SEN506CL) | SBMJOB SEN506JQ scheduled or immediate | Validated selection | Background job | MENU16 (queue name) |
| Batch Extract Runner (SEN506JQ) | Shared-file overrides; run selected extract programs; clear overrides | Option flags, report month | Extract outputs (Unable to determine from source code) | SEN507C1-C4, SST910JQ, SENENR, SFEENR |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects Enrolment Data Extract & Download from the menu. SEN506CL calls SEN506
   with the selection parameters pre-initialised (month zero, options blank, no run-at date).
2. SEN506 opens the MENUCTL system control record for the screen header, chains the user
   preference record (MENUPRF) for the logged-on user profile (the resulting user number is
   retrieved but not used further in the staged source), and initialises the screen title
   "Student Enrolment Extract & Download", the system date, and the system year-month.
3. SCRN1 is displayed. The user enters the Extract Month (YYYYMM), optionally a Run at Date
   (DD/MM/YYYY) and Run at Time (HH:MM:SS), and marks one or more extract options with "X".
4. On each screen return the system validates (in order): month not blank; month is a valid
   year-month; month within allowed year range; month not after the system month; at least
   one option marked; run-at date/time pairing; run-at date valid and in year range; run-at
   date not before today; run-at time valid and not already past when today.
   - Any failure: the relevant error message is shown and the offending field highlighted;
     the screen is redisplayed.
5. **Cmd01 (Return):** the selection is abandoned (CANCOD = 'KA'); SEN506CL ends without
   submitting anything.
6. **Cmd07 (Accept Selections), all validations passed:** SEN506 returns CANCOD = 'OK'.
7. SEN506CL looks up the target job queue name from menu option value 8228 (MENU16),
   converts the numeric month to character form, then submits ONE background job:
   - Run-at date given: SBMJOB SEN506JQ scheduled at the entered date and time.
   - No run-at date: SBMJOB SEN506JQ immediately.
8. SEN506CL sends the job queue notification (MSGJOBQ, identifier "SEN506") and ends.
9. The background job SEN506JQ opens the two enrolment files shared, then runs the extract
   program(s) for each marked option in fixed order (Option 1, 2, 3a+3b, 4), each receiving
   the report month, and removes all file overrides on completion.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Enrolment Data Extract and Download from menu] --> B[SEN506CL calls SEN506 selection screen SCRN1]
    B --> C[Enter Extract Month, optional Run at Date and Time, mark options X]
    C --> D{Cmd01 Return pressed}
    D -- yes --> E[CANCOD = KA, controller ends, no job submitted]
    D -- no --> F{Month valid: not blank, valid YYYYMM, in year range, not after system month}
    F -- no --> C
    F -- yes --> G{At least one option marked}
    G -- no --> C
    G -- yes --> H{Run at Date and Time valid when provided}
    H -- no --> C
    H -- yes --> I{Cmd07 Accept pressed}
    I -- no --> C
    I -- yes --> J[SEN506CL looks up job queue name from menu option 8228 via MENU16]
    J --> K{Run at Date provided}
    K -- yes --> L[SBMJOB SEN506JQ scheduled at entered date and time]
    K -- no --> M[SBMJOB SEN506JQ runs immediately on job queue]
    L --> N[MSGJOBQ notification SEN506]
    M --> N
    N --> O[Batch SEN506JQ opens SENENR and SFEENR with SHARE override]
    O --> P{Option 1 marked}
    P -- yes --> Q[CALL SEN507C1 with extract code 1]
    P -- no --> R{Option 2 marked}
    Q --> R
    R -- yes --> S[CALL SEN507C2 with extract code 2]
    R -- no --> T{Option 3 marked}
    S --> T
    T -- yes --> U[CALL SEN507C3 with extract code 3 then SEN507C4 with extract code 4]
    T -- no --> V{Option 4 marked}
    U --> V
    V -- yes --> W[CALL SST910JQ with report month]
    V -- no --> X[DLTOVR all file overrides, job ends]
    W --> X
```

---

## 6. Decision Logic

### 6.1 Month Validation Order (SCRN1)

| Step | Condition | Action on Failure |
|---|---|---|
| 1 | WREPYM = 0 (blank) | ERR,1 "Report month must not be blank !"; month highlighted (indicator 23); loop back |
| 2 | Month does not form a real calendar month (built as first-day-of-month via DAT507 YMD to DMY, checked by SGM525) | ERR,2 "Report month must be in YYYYMM format."; month highlighted; loop back |
| 3 | Month outside allowed year range (DAT506) | DAT506's own error message copied to ERROR; month highlighted; loop back |
| 4 | WREPYM greater than system year-month | ERR,3 "Report month must be <= system month."; month highlighted; loop back |

### 6.2 Option Selection

| Condition | Action |
|---|---|
| WOPT1, WOPT2, WOPT3, WOPT4 all not 'X' | ERR,8 "At least one options must be selected."; option highlight positions set (indicators 24, 25, 26); loop back |
| At least one 'X' | Option highlights cleared; continue |

### 6.3 Schedule (Run-at Date / Time) Decision Tree

| Step | Condition | Action on Failure |
|---|---|---|
| 1 | Run-at date = 0 AND run-at time = 0 | No error -- schedule validation skipped entirely (immediate run) |
| 2 | Run-at date = 0 but time not 0 | ERR,4 path at the date check: "Invalid Run at Date entered."; date highlighted |
| 3 | Run-at date given: built via DAT505 (entry + century) and checked by IDATE | ERR,4 "Invalid Run at Date entered."; date highlighted |
| 4 | Run-at date outside year range (DAT506) | Validator message to ERROR; date highlighted |
| 5 | Run-at date century less than system century, OR same century and date before today (DATCHG SYS to YMD of both) | ERR,5 "Run at Date cannot be before Current Date."; date highlighted |
| 6 | Run-at time = 0 while a date was given | ERR,6 "Run at Time can only be 0 if the Run at Date is blank."; time highlighted |
| 7 | Run-at time less than 000001 or greater than 235959 | ERR,7 "Invalid Run at Time entered."; time highlighted |
| 8 | Minutes part above 59 (time DIV 100) | ERR,7; time highlighted |
| 9 | Seconds part above 59 (time minus minutes-part x 100) | ERR,7; time highlighted |
| 10 | Run-at date is today (same century and date as system) AND time earlier than current system time (TIME QTIME) | ERR,7; time highlighted |

### 6.4 Job Submission (SEN506CL)

| Condition | Action |
|---|---|
| CANCOD = 'KA' (Cmd01 in SEN506) | GOTO END -- no job, no notification |
| CANCOD = 'OK' AND run-at date not zero | SBMJOB SEN506JQ on queue from MENU16(8228) with SCDDATE/SCDTIME converted from the entered numeric date/time |
| CANCOD = 'OK' AND run-at date zero | SBMJOB SEN506JQ on the same queue with no schedule (immediate) |

### 6.5 Batch Option Routing (SEN506JQ)

| Option flag | Extract run | Extract code passed |
|---|---|---|
| OPT1 = 'X' | SEN507C1 | '1' |
| OPT2 = 'X' | SEN507C2 | '2' |
| OPT3 = 'X' | SEN507C3 then SEN507C4 | '3' then '4' |
| OPT4 = 'X' | SST910JQ (month only, no code) | -- |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Initialisation | Program start from SEN506CL | MENUCTL/MENUPRF chains complete; INIT runs; SCRN1 first display |
| SCRN1 input | Each EXFMT return | Validation loop; redisplay with highlights on any failure |
| SCRN1 cancelled | Cmd01 (KA) at any point | CANCOD = 'KA'; SEN506 ends; SEN506CL ends; no job |
| SCRN1 accepted | Cmd07 (KG) with all validations passed | CANCOD = 'OK'; SEN506 ends |
| Job submitted (scheduled) | SEN506CL with run-at date not zero | SEN506JQ queued on the menu-configured job queue, starts at the entered date and time |
| Job submitted (immediate) | SEN506CL with run-at date zero | SEN506JQ queued on the menu-configured job queue, starts when the queue runs it |
| Batch running | SEN506JQ invoked | Files overridden shared; extract programs run in option order |
| Batch complete | DLTOVR FILE(*ALL) executed | Job ends; overrides cleared |

---

## 8. Business Rules

The full Business Rules content below is embedded from `SEN506-Business-Rules-Wiki.md`
(section 4). All 18 rules are reproduced in full.

### BR-001: No Program-Level Authentication in the Staged Entry Point

**Rule:** The staged controller (SEN506CL) and main program (SEN506) contain no SGM580
school user authentication call and no GETUSR group check. Access control is enforced by the
calling menu and by IBM i object authority.

**Business Impact:**
- Any user profile who can reach the menu option and has execute authority on SEN506CL can
  use the module.
- There is no minimum access level check and no school user registration requirement inside
  this module.

**Source:** SEN506CL (no SGM580/GETUSR call anywhere in the 69 lines); SEN506 (no auth
calls in F-spec or C-spec).

---

### BR-002: Extract Month Is Mandatory

**Rule:** The Extract Month (year-month) field must not be zero (blank) when the user tries
to accept the selection.

**Business Impact:**
- Fail: "Report month must not be blank !" is shown and the month field is highlighted. The
  user must enter a month before the selection can be accepted.

**Source:** SEN506 lines 73-77 (WREPYM IFEQ *ZERO -> ERR,1, indicator 23, GOTO START).

---

### BR-003: Extract Month Must Be a Valid Year-Month

**Rule:** The entered month must represent a real calendar month in year-month format. The
system builds a full date (first day of the month) and validates it with the shared date
validity check.

**Business Impact:**
- Fail: "Report month must be in YYYYMM format." is shown and the month field is highlighted.

**Source:** SEN506 lines 78-100 (WREPYM -> XYYMM YMD, DAT507 YMD->DMY, SGM525 validity
check -> ERR,2, indicator 23).

---

### BR-004: Extract Month Must Be Within the Allowed Year Range

**Rule:** The entered month must fall within the year range accepted by the shared year
range validator (DAT506). If it fails, the validator's own error message is displayed.

**Business Impact:**
- Fail: The error message produced by the shared validator is shown verbatim on the screen
  (up to 34 characters) and the month field is highlighted.

**Source:** SEN506 lines 101-110 (CALL DAT506 with ZYYMM; ERRFDT 'Y' -> indicator 23,
GOTO START; ERROR text comes back from DAT506).

---

### BR-005: Extract Month Cannot Be in the Future

**Rule:** The extract month must be less than or equal to the current system year-month.
Extracting data for a future month is refused.

**Business Impact:**
- Fail: "Report month must be <= system month." is shown and the month field is highlighted.

**Source:** SEN506 lines 111-116 (WREPYM IFGT WSYSYM -> ERR,3, indicator 23).

---

### BR-006: At Least One Extract Option Must Be Selected

**Rule:** The user must mark at least one of the four extract options with "X". Accepting
the selection with no options marked is refused.

**Business Impact:**
- Fail: "At least one options must be selected." is shown and all three visible option
  indicator positions are highlighted.

**Source:** SEN506 lines 118-128 (WOPT1..WOPT4 all ANDNE 'X' -> indicators 24/25/26,
ERR,8).

---

### BR-007: Run-at Date and Run-at Time Are Pairs

**Rule:** The Run at Date and Run at Time fields are both optional, but if one is given the
other must be given too. A run-at time with a blank run-at date, or a run-at date with a zero
run-at time, is refused.

**Business Impact:**
- Fail (time given, date blank): "Run at Time can only be 0 if the Run at Date is blank."
- Fail (date given, time zero): "Invalid Run at Date entered." (the zero-time condition is
  part of the date validation path)
- Both fields blank: the job runs immediately (no scheduling).

**Source:** SEN506 lines 130-146 (WWRUND=0 AND WRUNTM=0 -> SKIP; WWRUND=0 with time ->
ERR,4 path) and lines 200-206 (WRUNTM=0 -> ERR,6).

---

### BR-008: Run-at Date Must Be a Valid Calendar Date

**Rule:** The entered run-at date (DD/MM/YYYY) must expand to a real calendar date. The
system builds the 8-digit date from the entered day-month-year and century, then checks it
with the shared date validity utility.

**Business Impact:**
- Fail: "Invalid Run at Date entered." is shown and the date field is highlighted.

**Source:** SEN506 lines 147-162 (DAT505 builds WRUNDT, IDATE validates -> ERR,4,
indicator 31).

---

### BR-009: Run-at Date Must Be Within the Allowed Year Range

**Rule:** The run-at date must fall within the year range accepted by the shared year range
validator (DAT506).

**Business Impact:**
- Fail: The validator's error message is displayed verbatim and the date field is
  highlighted.

**Source:** SEN506 lines 164-174 (CALL DAT506 with WWRUND; XERROR 'Y' -> ERRMSG into
ERROR, indicator 31).

---

### BR-010: Run-at Date Cannot Be Before the Current Date

**Rule:** The run-at date must not be earlier than today. A scheduled run in the past is
refused.

**Business Impact:**
- Fail: "Run at Date cannot be before Current Date." is shown and the date field is
  highlighted.

**Source:** SEN506 lines 176-198 (SCHCEN/SCHDAT from DATCHG; comparison against XCENT/XDATE
-> ERR,5, indicator 31).

---

### BR-011: Run-at Time Must Be a Valid, Not-Yet-Passed Time

**Rule:** The run-at time must be a whole value between 000001 and 235959 (hours, minutes,
seconds each valid). If the run-at date is today, the run-at time must also be later than the
current system time.

**Business Impact:**
- Fail (zero time with a date given): "Run at Time can only be 0 if the Run at Date is
  blank."
- Fail (out of range, or minutes or seconds above 59, or same-day time already past):
  "Invalid Run at Time entered."

**Source:** SEN506 lines 200-237 (WRUNTM range 0-235959; XMINUT and XSECND each <= 59;
same-day check WRUNTM ANDLT QTIME -> ERR,6/ERR,7, indicator 32).

---

### BR-012: All Selected Extracts Run in ONE Background Job

**Rule:** Regardless of how many extract options are marked, the controller submits exactly
one background job (SEN506JQ). The job performs each selected extract in sequence. This is a
deliberate design change: the original system submitted one job per extract.

**Business Impact:**
- The user always sees a single job name (SEN506JQ) in the job queue for a given request,
  no matter how many options were selected.

**Source:** SEN506CL lines 53-66 (single SBMJOB CALL PGM(SEN506JQ)); SEN506CL modification
note 061205 "Amend program to submit one job for all extraction instead of one for each
extract".

---

### BR-013: The Job Queue Name Comes from the Menu System, Not from the Source

**Rule:** The background job is submitted to a job queue whose name is looked up at runtime
from the menu system using option value 8228 (via the MENU16 utility). The queue name is not
hardcoded in this module.

**Business Impact:**
- Changing the target job queue is a menu configuration change, not a source change. If the
  menu option value 8228 is missing or empty, the job queue resolution behaviour depends on
  MENU16 -- Unable to determine from source code (MENU16 is a shared utility; its handling
  of a missing value is outside the staged source of this module).

**Source:** SEN506CL lines 46-50 (CHGVAR &CTLQS VALUE(8228); CALL MENU16; &RUNQ = &CTLQAL).

---

### BR-014: Scheduled Runs Use the Entered Date and Time

**Rule:** If a run-at date was entered, the background job is submitted with that date and
time as its scheduled start (SCDDATE/SCDTIME, converted from the numeric entry to
DDMMYYYY/HHMMSS character form). If no date was entered, the job is submitted immediately
with no schedule.

**Business Impact:**
- Scheduled runs will not start until the given date and time; the user can log off
  immediately after accepting.

**Source:** SEN506CL lines 53-66 (IF &XRUNDT *NE 0 -> SBMJOB ... SCDDATE(&XSCHDT)
SCDTIME(&XSCHTM); IF &XRUNDT *EQ 0 -> SBMJOB without schedule).

---

### BR-015: A Job Queue Message Announces Completion

**Rule:** After submitting the background job, the controller sends a job queue notification
message identifying the job as "SEN506" via the shared message utility (MSGJOBQ).

**Business Impact:**
- The user receives a notification on their job queue when the extract job completes.

**Source:** SEN506CL line 67 (CALL PGM(MSGJOBQ) PARM('SEN506    ')).

---

### BR-016: Option-to-Extract Mapping in the Background Job

**Rule:** Inside the background job, each option the user marked triggers its extract
program, in this fixed order: Option 1 (SEN507C1 with extract code 1), Option 2 (SEN507C2
with extract code 2), Option 3 (SEN507C3 with extract code 3, then SEN507C4 with extract
code 4), Option 4 (SST910JQ). Only marked options run. The extract programs receive the
report month as a parameter.

**Business Impact:**
- Dropout Count (Option 3) is actually two extract programs run back-to-back.
- The detailed behaviour of each extract (which fields, which files, output format) is
  Unable to determine from source code -- SEN507C1, SEN507C2, SEN507C3, SEN507C4 and
  SST910JQ are not staged.

**Source:** SEN506JQ lines 23-41.

---

### BR-017: Enrolment Files Are Opened Shared During Extraction

**Rule:** Before running any extract, the background job overrides two enrolment files
(SENENR and SFEENR) to allow shared access, and removes all file overrides when it finishes.
The file definitions are not staged, so the business content of these files is Unable to
determine from source code.

**Business Impact:**
- The shared-access override suggests the extract programs expect concurrent access to these
  files; removing the overrides at the end prevents the setting leaking to other jobs.

**Source:** SEN506JQ line 20-21 (OVRDBF SENENR / SFEENR SHARE(*YES)) and line 43 (DLTOVR
FILE(*ALL)).

---

### BR-018: The Email Address Gate Is Present but Disabled in Current Source

**Rule:** A modification (stamp 03124) added a check that the user has an email address in
the employee master before allowing a download; the call to the email check program (SGM670)
and the associated error handling are now commented out, leaving an empty test. The error
message "You do not have email address in employee master." (ERR,9) is defined but can no
longer be displayed.

**Business Impact:**
- In the current source, users without an email address in the employee master CAN submit
  extracts. If the business still expects this gate, it is not enforced by this module.

**Source:** SEN506 lines 47-53 and 67-70 (SGM670 call and ERR,9 handling commented out
with column-7 `|`); ERR,9 defined at line 297.

---

## 9. User Stories

The full User Stories content below is embedded from `SEN506-User-Stories.md`. All 5 stories
are reproduced in full.

### US-001 | Open the Module Directly from the Menu

**As a** school administration user,
**I want to** open the Enrolment Data Extract & Download module directly from the menu
without an extra sign-in or school user screen,
**so that** I can prepare a data extract with a single menu selection.

**Priority:** P0 -- Must Have

#### Acceptance Criteria

- Given I have a user profile that can reach the Enrolment Data Extract & Download menu
  option, when I select it, then the selection screen opens immediately -- no
  authentication screen, no access-level prompt, no error message for unregistered users.
- Given I have no authority to run the module program, when I select the menu option, then
  access is denied by the menu or by IBM i object authority (the module source performs no
  check of its own).

**Business Rules Covered:** BR-001 (no program-level authentication in staged entry point)

---

### US-002 | Choose a Valid Report Month

**As a** school administration user,
**I want to** enter the month whose enrolment data I want extracted, and have the system
reject impossible months before I submit,
**so that** I never queue a job for a month that cannot produce data.

**Priority:** P0 -- Must Have

#### Acceptance Criteria

- Given I leave the Extract Month blank and press Enter, when the screen validates, then the
  system shows "Report month must not be blank !" and highlights the month field.
- Given I enter a value that is not a real month (for example 202613), when the screen
  validates, then the system shows "Report month must be in YYYYMM format."
- Given I enter a month after the current system month, when the screen validates, then the
  system shows "Report month must be <= system month."
- Given I enter a month outside the allowed year range, when the screen validates, then the
  system shows the range error message and highlights the month field.
- Given I enter a valid past or current month, then no month error is shown.

**Business Rules Covered:** BR-002 (month mandatory), BR-003 (valid year-month), BR-004
(year range), BR-005 (not in the future)

---

### US-003 | Select the Extract Types to Run

**As a** school administration user,
**I want to** mark any combination of the four extract types -- by school/course/level, by
school/course/class type, dropout count, and by school/course/day from student class --
**so that** the background job produces exactly the data I need.

**Priority:** P0 -- Must Have

#### Acceptance Criteria

- Given I mark one or more options with "X" next to each option label, then those extract
  types are included in the background job.
- Given I mark no options and try to continue, when the screen validates, then the system
  shows "At least one options must be selected." and highlights the option positions.
- Given I mark the Dropout Count option, then the background job runs TWO extract programs
  for that option, one after the other.
- Given I mark the "Enrolment Data By School, Course, Day" option, then the background job
  runs the student-class-based extract program for that option.
- Given I press Cmd01 at any point, then no job is submitted and I return to the menu.

**Business Rules Covered:** BR-006 (at least one option), BR-012 (single background job),
BR-016 (option-to-extract mapping)

---

### US-004 | Schedule the Extract for a Later Date and Time

**As a** school administration user,
**I want to** optionally specify a run-at date and time for the extract job, with the
system checking the values are real and in the future,
**so that** I can prepare the request now and have the extract run automatically later.

**Priority:** P1 -- Should Have

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank, then the job is submitted to run
  immediately.
- Given I enter a Run at Date but leave the Run at Time zero, when the screen validates,
  then the system shows "Invalid Run at Date entered."
- Given I enter a Run at Time but leave the Run at Date blank, when the screen validates,
  then the system shows "Run at Time can only be 0 if the Run at Date is blank."
- Given I enter an impossible date (for example 31/02), when the screen validates, then the
  system shows "Invalid Run at Date entered."
- Given I enter a date before today, when the screen validates, then the system shows
  "Run at Date cannot be before Current Date."
- Given I enter a time with minutes or seconds above 59, when the screen validates, then the
  system shows "Invalid Run at Time entered."
- Given I choose today as the run-at date but a time that has already passed, when the
  screen validates, then the system shows "Invalid Run at Time entered."
- Given I enter a valid future date and time, then the background job is scheduled to start
  at that date and time.

**Business Rules Covered:** BR-007 (date/time pairing), BR-008 (valid date), BR-009 (year
range), BR-010 (not before today), BR-011 (valid, not-yet-past time), BR-014 (scheduled
submission)

---

### US-005 | Have the Extract Run in the Background and Be Told When It Finishes

**As a** school administration user,
**I want to** submit my selection as a single background job and receive a message when it
completes,
**so that** I can continue working and know when the extract output is ready.

**Priority:** P0 -- Must Have

#### Acceptance Criteria

- Given I press Cmd07 (Accept Selections) with a valid month, at least one option, and
  either no schedule or a valid future schedule, then ONE background job (named SEN506JQ)
  is submitted regardless of how many options I marked.
- Given I marked three options, then the single job runs the three corresponding extract
  programs in the fixed order option 1, option 2, option 3 (two programs), option 4 --
  skipping any option I did not mark.
- Given the job is submitted, then a job queue notification message identifying the job as
  "SEN506" is sent for me when the job completes.
- Given the target job queue name is maintained in the menu system, then the job is placed
  on that queue without any change to this module.
- The detailed content and output of each extract program is Unable to determine from
  source code (the extract programs are not staged).

**Business Rules Covered:** BR-012 (one job for all extracts), BR-013 (job queue from menu
option 8228), BR-014 (scheduled or immediate), BR-015 (completion notification), BR-016
(option mapping)

---

## 9A. Embedded ERD (Business View)

The full ERD content below is embedded from `SEN506-ERD.md`. It is reproduced in full:
Entity Overview, the Figure 4 mermaid erDiagram, all Entity Definitions, Relationship
Descriptions, and Key Design Notes.

> **Module:** Enrolment Data Extract & Download (SEN506CL / SEN506 / SEN506JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SEN506FM (DSPF), MENUCTL, MENUPRF, SENENR (not staged), SFEENR (not staged)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

The interactive part of this module touches only control/preference files; the business data
itself is handled by the background job and its extract programs, which are not staged.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| System User (IBM i user profile) | *USRID (pseudo file) | user profile name | Identity of the logged-on user; used to chain User Preference |
| User Preference | MENUPRF | IBM i user profile name | Chained read-only at startup; a school user number is retrieved (not used further in staged source) |
| System Control | MENUCTL | control key 1 | Screen header and footer text for SCRN1 |
| Enrolment Extract Source (A) | SENENR | Not found (definition not staged) | Opened with shared-access override by SEN506JQ; content Unable to determine from source code |
| Enrolment Extract Source (B) | SFEENR | Not found (definition not staged) | Opened with shared-access override by SEN506JQ; content Unable to determine from source code |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE.
> Entity attribute details are limited to what the staged source proves; SENENR and SFEENR
> definitions are not staged, so their attributes are marked accordingly.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_USER {
        string UserProfileName PK
    }
    USER_PREFERENCE {
        string UserProfileName PK
        string SchoolUserNumber
    }
    SYSTEM_CONTROL {
        string ControlKey PK
        string SystemNameCentred
        string ScreenTitleFooter
    }
    ENROLMENT_EXTRACT_SOURCE {
        string Note "SENENR definition not staged"
    }
    ENROLMENT_EXTRACT_SOURCE_B {
        string Note "SFEENR definition not staged"
    }
    SYSTEM_USER ||--o| USER_PREFERENCE : "has at most one preference record"
```

> **Rendering note:** No relationships between the two extract source files (SENENR, SFEENR)
> and the preference/control entities are provable from the staged source; they are shown as
> standalone entities.

### 9A.3 Entity Definitions

#### 9A.3.1 System User (IBM i user profile, *USRID)

**Purpose:** The IBM i pseudo file that exposes the logged-on user profile. SEN506 reads the
profile name (SDS columns 254-263) to chain the User Preference record. No business
attributes are stored here.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (SDS 254-263) | Identity of the logged-on IBM i user |

#### 9A.3.2 User Preference (MENUPRF)

**Purpose:** One preference record per IBM i user profile. SEN506 chains it by user profile
name at startup and retrieves a numeric value (5 digits) described in the source as the user
number. The staged source never uses this value after retrieval, so its business meaning in
this module is Unable to determine from source code. File definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (key) | Chain key -- the logged-on user profile |
| School User Number | Numeric 5,0 (from source usage) | Retrieved at startup; no further use visible in staged source |

#### 9A.3.3 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Opened, chained on key 1, and closed during SEN506
startup. Source library: BIBASSRC/CTLSRC. Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | (key 1) | Single control record |
| System Name Centred | Char 40 (CTLCTR) | Top-of-screen system name on SCRN1 |
| Screen Title Footer | Char 78 (CTLSCR) | Bottom-of-screen footer on SCRN1 |

#### 9A.3.4 Enrolment Extract Source (A) (SENENR)

**Purpose:** File overridden to shared access by the background job (SEN506JQ) before the
extract programs run. Definition not staged: fields, keys, and business content are Unable
to determine from source code.

| Field | Type | Business meaning |
|---|---|---|
| (not available) | -- | Definition SENENR not found in staged source |

#### 9A.3.5 Enrolment Extract Source (B) (SFEENR)

**Purpose:** Second file overridden to shared access by SEN506JQ. Definition not staged:
fields, keys, and business content are Unable to determine from source code.

| Field | Type | Business meaning |
|---|---|---|
| (not available) | -- | Definition SFEENR not found in staged source |

### 9A.4 Relationship Descriptions

All relationships in this module are application-enforced only. There are no database-level
foreign key constraints relevant to the staged source.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | System User | User Preference | *USRID -> MENUPRF | One-to-zero-or-one, read-only | Confirmed | SEN506 chains User Preference (MENUPRF) on the logged-on user profile name. If no record exists, the retrieved user number is set to zero (source lines 41-43). |
| R-002 | System Control | (selection screen) | MENUCTL -> SCRN1 | One-to-one, read-only | Confirmed | SEN506 chains the single System Control record and displays its centred name and footer on SCRN1. |
| R-003 | Enrolment Extract Source (A) | (extract programs) | SENENR -> SEN507C1..C4 / SST910JQ | Read (presumed) | Unable to determine | SEN506JQ opens SENENR with a SHARE(*YES) override, implying the extract programs read it. The exact records and keys used are Unable to determine from source code because the extract programs are not staged. |
| R-004 | Enrolment Extract Source (B) | (extract programs) | SFEENR -> SEN507C1..C4 / SST910JQ | Read (presumed) | Unable to determine | Same as R-003 for SFEENR. |
| R-005 | Enrolment Extract Source (A) | Enrolment Extract Source (B) | SENENR <-> SFEENR | -- | Unable to determine | No relationship between the two files is provable from the staged source. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Module is a thin front end | The staged programs contain no business tables of their own: one display file, two control/preference files. All business data handling lives in the (unstaged) extract programs. |
| Shared-access overrides are job-local | SEN506JQ overrides SENENR and SFEENR to SHARE(*YES) at start and issues DLTOVR FILE(*ALL) at end, so the overrides never leak to other jobs. |
| No locking in the interactive part | SEN506 performs no CHAIN/READ with update on any business file; the interactive program cannot conflict with other users. |
| MENUPRF chain result unused | The retrieved 5-digit user number is not referenced anywhere else in the staged SEN506 source. |
| File definitions missing from staging | SENENR, SFEENR, and MENUPRF definitions are not staged; attributes above are limited to what usage in the source proves. |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Extract source files not staged | SENENR and SFEENR definitions are absent from staging, so their keys, fields, and record relationships cannot be documented. | ERD incomplete for the actual extracted data; migration planning requires these definitions |
| Extract programs not staged | SEN507C1-C4 and SST910JQ are absent; no entity they read or write can be confirmed. | ERD cannot show the data the extracts actually consume or produce |
| MENUPRF definition not staged | Only the chain usage (key = user profile; 5-digit number retrieved) is provable. | Field list above is partial by necessity |
| No database-level integrity | As with the rest of this system, any relationships are application-enforced only. | Migration must re-implement any checks in the target |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Extract Month (accept) | Must not be blank (zero) | "Report month must not be blank !" -- month highlighted |
| V-002 | SCRN1 | Extract Month | Must form a valid calendar month (YYYYMM) | "Report month must be in YYYYMM format." -- month highlighted |
| V-003 | SCRN1 | Extract Month | Must be within the allowed year range (shared validator) | Validator's own message shown -- month highlighted |
| V-004 | SCRN1 | Extract Month | Must not be after the current system month | "Report month must be <= system month." -- month highlighted |
| V-005 | SCRN1 | Options 1-4 | At least one option must be marked "X" | "At least one options must be selected." -- option positions highlighted |
| V-006 | SCRN1 | Run at Date / Time pairing | Time given with blank date, or date given with zero time | "Invalid Run at Date entered." / "Run at Time can only be 0 if the Run at Date is blank." |
| V-007 | SCRN1 | Run at Date | Must be a valid calendar date (shared date check) | "Invalid Run at Date entered." -- date highlighted |
| V-008 | SCRN1 | Run at Date | Must be within the allowed year range | Shared validator's message shown -- date highlighted |
| V-009 | SCRN1 | Run at Date | Must not be before the current date | "Run at Date cannot be before Current Date." -- date highlighted |
| V-010 | SCRN1 | Run at Time | Must be 000001-235959 with minutes and seconds each 00-59 | "Invalid Run at Time entered." -- time highlighted |
| V-011 | SCRN1 | Run at Time (same day) | If run-at date is today, time must be after the current system time | "Invalid Run at Time entered." -- time highlighted |

All validations run on every screen return; the screen is redisplayed with highlights until
the user either cancels (Cmd01) or presses Cmd07 with everything valid.

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Extract Selection | The user's request: report month, options, optional schedule | WREPYM, WOPT1-WOPT4, WWRUND, WRUNTM | SEN506FM (SCRN1) | Validated by SEN506; passed to SEN506CL; passed (option flags + month) to SEN506JQ |
| User Preference | Per-profile settings including a user number | 5-digit user number (key = profile) | MENUPRF | Chained at startup; result unused in staged source |
| System Control | Screen header and footer text | CTLCTR, CTLSCR | MENUCTL | Chained at startup; displayed on SCRN1 |
| Enrolment Extract Source (A) | Enrolment file opened shared for the extracts | (not available) | SENENR | Shared override in SEN506JQ; content Unable to determine from source code |
| Enrolment Extract Source (B) | Second enrolment file opened shared for the extracts | (not available) | SFEENR | Shared override in SEN506JQ; content Unable to determine from source code |

---

## 12. Database Analysis

### 12.1 SEN506FM -- Display File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Screen Title | TITLE | Char 40 | -- | 'Student Enrolment Extract & Download'; output only |
| Extract Month | WREPYM | Numeric 6,0 | -- | YYYYMM; input; EDTWRD off (EDTCDE(4)); highlighted when month validation fails |
| System Date (with century) | SCDATE | Numeric 8,0 | -- | Displayed DD/MM/YYYY (EDTWRD) at top right |
| Run at Date | WWRUND | Numeric 8,0 | -- | DDMMYYYY as typed (DD/MM/YYYY EDTWRD); optional |
| Run at Time | WRUNTM | Numeric 6,0 | -- | HHMMSS as typed (HH:MM:SS EDTWRD); optional |
| Option 1 flag | WOPT1 | Char 1 | -- | 'X' = include extract 1 |
| Option 2 flag | WOPT2 | Char 1 | -- | 'X' = include extract 2 |
| Option 3 flag | WOPT3 | Char 1 | -- | 'X' = include dropout count |
| Option 4 flag | WOPT4 | Char 1 | -- | 'X' = include by-school/course/day extract |
| Error Message | ERROR | Char 60 | -- | Blink + highlight; MSGLOC(24) file-level, field at row 21 col 10 |
| System Name Centred | CTLCTR | Char 40 | -- | From MENUCTL |
| Screen Footer | CTLSCR | Char 78 | -- | From MENUCTL |

### 12.2 MENUCTL -- System Control File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System Name Centred | CTLCTR | Char 40 | key 1 (single record) | Screen top-of-page centred name |
| Screen Title Footer | CTLSCR | Char 78 | -- | Screen bottom-of-page footer |

### 12.3 MENUPRF -- User Preference File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile Name | (key) | Char | key 1 | Chain key -- logged-on IBM i user profile |
| School User Number | (5 digits from source usage) | Numeric 5,0 | -- | Retrieved at startup; not used further in staged source. File definition not staged -- field name is inferred from usage only. |

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full ERD (entity overview, definitions, relationships, design notes) is embedded in
section 9A above and reproduced there in full; the mermaid erDiagram source is in section
9A.2.

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Controller start | None | SEN506CL initialises 8 parameters to zero/blank | Parameters to SEN506 |
| SEN506 init | User profile (*USRID), system clock | MENUCTL chain; MENUPRF chain; DATGET/DATCHG/DAT508/DAT507 | Screen title, header/footer, system date, system year-month, screen date |
| SCRN1 display | (none) | EXFMT SCRN1 | User enters month, options, optional schedule |
| Validation | WREPYM, WOPT1-4, WWRUND, WRUNTM | SGM525/DAT506 (month); DAT505/IDATE/DAT506/DATCHG (schedule) | Errors + highlights, or pass |
| Accept | Valid selection | CANCOD = 'OK' | Parameters returned to SEN506CL |
| Queue lookup | Menu option value 8228 | MENU16 | Job queue name (&RUNQ) |
| Job submission | Options, month (char), optional date/time | SBMJOB SEN506JQ (scheduled or immediate) | Background job on the menu queue |
| Notification | Job identifier 'SEN506' | MSGJOBQ | Job queue message to the user |
| Batch run | Option flags, month | OVRDBF SENENR/SFEENR shared; CALL SEN507C1/C2/C3/C4 and/or SST910JQ; DLTOVR | Extract outputs -- Unable to determine from source code |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Enrolment Data Extract Selection (SEN506FM, record format: SCRN1)

**Screen identifier:** `SEN506` (column 3, row 1, WHITE)
**Title:** `Student Enrolment Extract & Download` (row 2, columns 20-59, Reverse Image WHITE;
from SEN506 TTL,1)
**Screen size:** 24 rows x 80 columns, DS3
**File keywords:** CHGINPDFT(CS), MSGLOC(24), PRINT, CF01, CF07
**DDS-level TEXT (stale):** 'Event performance reporting selection screen' -- a carried-over
description; the actual screen is the enrolment extract selection screen.

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 3 | 'SEN506' | Literal | Program identifier, WHITE |
| 1 | 20 | CTLCTR (40A) | Output | System name centred, Reverse Image WHITE |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date with century, EDTWRD('  /  /    '), YELLOW underline |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | Current time, HIGHLIGHT YELLOW underline |
| 2 | 20 | TITLE (40A) | Output | Screen title, Reverse Image WHITE |
| 7 | 10 | 'Extract Month.:' | Literal | WHITE |
| 7 | 28 | WREPYM (6Y,0) | Input/Output | EDTCDE(4), TEAL underline; *IN23: Reverse Image + Position Cursor |
| 7 | 35 | '(YYYYMM)' | Literal | WHITE |
| 10 | 10 | 'Download include (X)' | Literal | WHITE |
| 11 | 10 | WOPT1 (1A) | Input/Output | Underline; *IN24: Reverse Image + Position Cursor |
| 11 | 13 | 'Enrolment Data By School, Course, Level' | Literal | Option 1 label |
| 12 | 10 | WOPT2 (1A) | Input/Output | Underline; *IN25: Reverse Image + Position Cursor |
| 12 | 13 | 'Enrolment Data By School, Course, Class Type' | Literal | Option 2 label |
| 13 | 10 | WOPT3 (1A) | Input/Output | Underline; *IN26: Reverse Image + Position Cursor |
| 13 | 13 | 'Download Dropout Count' | Literal | Option 3 label |
| 14 | 10 | WOPT4 (1A) | Input/Output | Underline; *IN26: Reverse Image + Position Cursor (shares indicator 26 with option 3) |
| 14 | 13 | 'Enrolment Data By School, Course, Day (Extract from Student Class)' | Literal | Option 4 label |
| 17 | 10 | 'Run at Date.......:' | Literal | WHITE |
| 17 | 30 | WWRUND (8Y,0) | Input/Output | EDTWRD('  /  /    '); *IN31: Reverse Image + underline + Position Cursor |
| 17 | 42 | '(DD/MM/YYYY)' | Literal | WHITE |
| 19 | 10 | 'Run at Time.......:' | Literal | WHITE |
| 19 | 30 | WRUNTM (6Y,0) | Input/Output | EDTWRD('  :  :  '); *IN32: Reverse Image + underline + Position Cursor |
| 19 | 42 | '(HH:MM:SS)' | Literal | WHITE |
| 21 | 10 | ERROR (60A) | Output | BLINK + HIGHLIGHT |
| 22 | 2 | CTLSCR (78A) | Output | Screen footer from MENUCTL, WHITE |
| 23 | 2 | 'Cmd 01 = Return' | Literal | WHITE |
| 23 | 54 | 'Cmd 07 = Accept Selections' | Literal | WHITE |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Return to menu -- CANCOD 'KA', no job submitted |
| CF07 | KG | Accept selections -- all validated -> CANCOD 'OK'; job submitted by SEN506CL |

#### SCRN1 Error Highlights

| Indicator | Field Highlighted | Triggered by |
|---|---|---|
| *IN23 | WREPYM (Extract Month) | ERR,1 / ERR,2 / ERR,3 / DAT506 year-range failure for the month |
| *IN24 | WOPT1 | ERR,8 (no options marked) |
| *IN25 | WOPT2 | ERR,8 |
| *IN26 | WOPT3 and WOPT4 (shared) | ERR,8 |
| *IN31 | WWRUND (Run at Date) | ERR,4 / DAT506 year-range failure / ERR,5 |
| *IN32 | WRUNTM (Run at Time) | ERR,6 / ERR,7 |

---

## 15. Reports

| Report | Program | Trigger | Type | Description |
|---|---|---|---|---|
| Extract 1: Enrolment Data By School, Course, Level | SEN507C1 | Option 1 in SEN506JQ | Background extract | Not staged -- content, output destination, and format are Unable to determine from source code |
| Extract 2: Enrolment Data By School, Course, Class Type | SEN507C2 | Option 2 in SEN506JQ | Background extract | Not staged -- Unable to determine from source code |
| Extract 3: Download Dropout Count (part 1) | SEN507C3 | Option 3 in SEN506JQ | Background extract | Not staged -- Unable to determine from source code |
| Extract 3: Download Dropout Count (part 2) | SEN507C4 | Option 3 in SEN506JQ (after SEN507C3) | Background extract | Not staged -- Unable to determine from source code |
| Extract 4: Enrolment Data By School, Course, Day (from Student Class) | SST910JQ | Option 4 in SEN506JQ | Background extract | Not staged -- Unable to determine from source code |

No printer file (PRTF) members are staged for this module; the SEN506FM file-level PRINT
keyword allows spooling of the selection screen, but no report layout can be documented from
staged source.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SEN506 | SEN506CL | Selection screen (8 parameters) | Available (staged in this module folder) |
| SEN506JQ | SEN506CL (SBMJOB) | Background extract job (5 parameters) | Available (staged in this module folder) |
| MENU16 | SEN506CL | Job queue name lookup (option value 8228) | Available (CTLSRC) |
| MSGJOBQ | SEN506CL | Job queue completion notification ('SEN506') | Available (CTLSRC) |
| DAT507 | SEN506 | Date format conversion YMD<->DMY | Available (staged in _SUBPROGRAMS) |
| SGM525 | SEN506 | Date validity check (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | SEN506 | Year range validation (month and run-at date) | Available (staged in _SUBPROGRAMS) |
| DAT505 | SEN506 | Build 8-digit date from day-month-year + century | Available (staged in _SUBPROGRAMS) |
| IDATE | SEN506 | Date validity utility (run-at date) | Available (staged in _SUBPROGRAMS) |
| DATCHG | SEN506 | Date format conversion SYS->YMD (system and run-at dates) | Available (staged in _SUBPROGRAMS) |
| DATGET | SEN506 | Retrieve system date (6-digit) | Available (staged in _SUBPROGRAMS) |
| DAT508 | SEN506 | Retrieve system date with century (screen date) | Available (staged in _SUBPROGRAMS) |
| SGM670 | SEN506 -- call COMMENTED OUT | Email address check (disabled gate, BR-018) | Available (staged in _SUBPROGRAMS) -- not called in current source |
| SEN507C1 | SEN506JQ | Extract option 1 | Not found |
| SEN507C2 | SEN506JQ | Extract option 2 | Not found |
| SEN507C3 | SEN506JQ | Extract option 3, part 1 | Not found |
| SEN507C4 | SEN506JQ | Extract option 3, part 2 | Not found |
| SST910JQ | SEN506JQ | Extract option 4 | Not found |

### 16.2 Display Files

| File | Library | Program | Purpose |
|---|---|---|---|
| SEN506FM | BIBASSRC/SCSRC | SEN506 | SCRN1 selection screen |

---

## 17. Error Handling

All error messages are stored in a compile-time ERR array in SEN506 (9 elements, 60 characters
each, starting at element 1) and displayed in the ERROR field (row 21, columns 10-69, BLINK +
HIGHLIGHT).

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "Report month must not be blank !" | Extract Month is zero when the screen is returned | Extract Month (*IN23) |
| ERR,2 | "Report month must be in YYYYMM format." | Extract Month does not form a valid month | Extract Month (*IN23) |
| ERR,3 | "Report month must be <= system month." | Extract Month is after the current system month | Extract Month (*IN23) |
| ERR,4 | "Invalid Run at Date entered." | Run at Date missing when time given, or date not a valid calendar date | Run at Date (*IN31) |
| ERR,5 | "Run at Date cannot be before Current Date." | Run at Date is earlier than today | Run at Date (*IN31) |
| ERR,6 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Time is zero while a Run at Date was given | Run at Time (*IN32) |
| ERR,7 | "Invalid Run at Time entered." | Run at Time out of range, minutes/seconds above 59, or already past when date is today | Run at Time (*IN32) |
| ERR,8 | "At least one options must be selected." | No extract option is marked "X" | Option indicators (*IN24-26) |
| ERR,9 | "You do not have email address in employee master." | Defined but UNREACHABLE -- the SGM670 check that would display it is commented out | (none) |

> **Note:** ERR,8 contains a grammatical error ("one options"). This is preserved verbatim
> as it appears in the source code.

DAT506 failures (month year range, run-at date year range) do not use the local ERR array:
the validator returns its own message (up to 34 characters) which is copied verbatim into
the ERROR field.

There is no error handling in SEN506CL or SEN506JQ (no MONITOR/BEGMON, no message
inspection). If a CALLED program (for example an extract program) terminates abnormally in
the background job, the remaining statements do not run; detailed failure behaviour is
Unable to determine from source code.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | NONE in staged source -- SEN506CL contains no SGM580 or GETUSR call | Access is enforced by the calling menu and IBM i object authority |
| Access level | No access level check exists in this module | A modernisation should add one (see BR wiki section 12) |
| Email-address gate | Present in design (modification 03124) but disabled in current source | The SGM670 call and ERR,9 handling are commented out -- see BR-018 |
| Record locking | No locking of business records -- the interactive program only displays a selection screen and submits a job | SEN506 chains MENUCTL/MENUPRF read-only |
| File overrides | SEN506JQ overrides SENENR and SFEENR to SHARE(*YES) for the job duration and clears all overrides (DLTOVR FILE(*ALL)) at the end | Job-local; does not leak to other jobs |
| Job queue | Target queue name from menu option value 8228 (MENU16) | Configuration, not code; invisible to the user |

---

## 19. Program Call Hierarchy

### Call Hierarchy Diagram

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CL[SEN506CL controller]
    CL --> SEN[SEN506 selection screen SCRN1]
    CL --> M16[MENU16 job queue lookup option 8228]
    CL --> JOBQ[SBMJOB SEN506JQ to menu-configured job queue]
    CL --> MJ[MSGJOBQ notification SEN506]
    SEN --> D507a[DAT507 date format]
    SEN --> S525[SGM525 month validity]
    SEN --> D506a[DAT506 year range]
    SEN --> D505[DAT505 build run-at date]
    SEN --> IDATE[IDATE date validity]
    SEN --> DCHG[DATCHG date conversion]
    SEN --> DGET[DATGET system date]
    SEN --> D508[DAT508 screen date with century]
    JOBQ --> JQ[SEN506JQ background job]
    JQ --> C1[SEN507C1 extract 1 -- not staged]
    JQ --> C2[SEN507C2 extract 2 -- not staged]
    JQ --> C3[SEN507C3 extract 3 part 1 -- not staged]
    JQ --> C4[SEN507C4 extract 3 part 2 -- not staged]
    JQ --> C5[SST910JQ extract 4 -- not staged]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| (menu) | SEN506CL | Module entry | Menu selection |
| SEN506CL | SEN506 | Selection screen with validation | Program entry |
| SEN506 | DAT507 / SGM525 / DAT506 | Month format, validity, year range | Each SCRN1 return |
| SEN506 | DAT505 / IDATE / DAT506 / DATCHG | Run-at date build, validity, year range, today comparison | Each SCRN1 return (when a date is given) |
| SEN506 | DATGET / DATCHG / DAT508 / DAT507 | System date, screen date, system year-month | INIT subroutine (once) |
| SEN506CL | MENU16 | Job queue name (option 8228) | After CANCOD = 'OK' |
| SEN506CL | SBMJOB SEN506JQ | Background job (scheduled or immediate) | After CANCOD = 'OK' |
| SEN506CL | MSGJOBQ | Completion notification ('SEN506') | After SBMJOB |
| SEN506JQ | SEN507C1 | Extract option 1 | OPT1 = 'X' |
| SEN506JQ | SEN507C2 | Extract option 2 | OPT2 = 'X' |
| SEN506JQ | SEN507C3, then SEN507C4 | Extract option 3 (two programs) | OPT3 = 'X' |
| SEN506JQ | SST910JQ | Extract option 4 | OPT4 = 'X' |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SEN506CL[SEN506CL CLP controller] --> SEN506[SEN506 RPG]
    SEN506 --> SEN506FM[SEN506FM DSPF SCRN1]
    SEN506 --> MENUCTL[MENUCTL system control CTLSRC]
    SEN506 --> MENUPRF[MENUPRF user preference CTLSRC]
    SEN506 --> UTILS[Shared date utilities DATGET DATCHG DAT505 DAT506 DAT507 DAT508 SGM525 IDATE]
    SEN506CL --> MENU16[MENU16 CTLSRC]
    SEN506CL --> MSGJOBQ[MSGJOBQ CTLSRC]
    SEN506CL -. submits job .-> SEN506JQ[SEN506JQ CLP batch job]
    SEN506JQ --> SENENR[SENENR enrolment file not staged]
    SEN506JQ --> SFEENR[SFEENR enrolment file not staged]
    SEN506JQ -. calls .-> EXTRACTS[SEN507C1 SEN507C2 SEN507C3 SEN507C4 SST910JQ not staged]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| SEN506CL | CLP | Controller | Available (staged) |
| SEN506 | RPG OPM | Selection screen | Available (staged) |
| SEN506FM | DSPF | SCRN1 display file | Available (staged) |
| SEN506JQ | CLP | Background extract job | Available (staged) |
| SEN507C1 | RPG OPM (presumed) | Extract option 1 | Not found |
| SEN507C2 | RPG OPM (presumed) | Extract option 2 | Not found |
| SEN507C3 | RPG OPM (presumed) | Extract option 3, part 1 | Not found |
| SEN507C4 | RPG OPM (presumed) | Extract option 3, part 2 | Not found |
| SST910JQ | CLP/RPG (presumed) | Extract option 4 | Not found |
| SENENR | PF | Enrolment file (shared override) | Not found |
| SFEENR | PF | Enrolment file (shared override) | Not found |
| MENU16 | CTLSRC utility | Menu option value lookup | Available (CTLSRC) |
| MSGJOBQ | CTLSRC utility | Job queue notification | Available (CTLSRC) |
| DAT505 | CTLSRC utility | Date build | Available (staged in _SUBPROGRAMS) |
| DAT506 | CTLSRC utility | Year range validation | Available (staged in _SUBPROGRAMS) |
| DAT507 | CTLSRC utility | Date format conversion | Available (staged in _SUBPROGRAMS) |
| DAT508 | CTLSRC utility | System date with century | Available (staged in _SUBPROGRAMS) |
| DATGET | CTLSRC utility | System date (6-digit) | Available (staged in _SUBPROGRAMS) |
| DATCHG | CTLSRC utility | Date format conversion | Available (staged in _SUBPROGRAMS) |
| IDATE | CTLSRC utility | Date validity | Available (staged in _SUBPROGRAMS) |
| SGM525 | utility | Month (DDMMYYYY) validity | Available (staged in _SUBPROGRAMS) |
| SGM670 | utility | Email address check (call commented out) | Available (staged in _SUBPROGRAMS) |
| MENUCTL | PF (CTLSRC) | System control | Available (CTLSRC) |
| MENUPRF | PF (CTLSRC) | User preference | Available (CTLSRC) -- definition not staged |

---

## 21. Logical Architecture

SEN506CL/SEN506 follows the standard JDA two-tier architecture common to the Yamaha Music
(Asia) system, with a third batch tier:

**Tier 1 -- Controller (CLP):** SEN506CL handles parameter hand-off, job queue resolution,
job submission, and notification only. It performs NO authentication and contains no
business logic beyond the submission decision (scheduled vs immediate).

**Tier 2 -- Selection Program (OPM RPG):** SEN506 contains all screen logic and validation.
It is a monolithic OPM RPG program with one subroutine (INIT). It touches no business data
-- only the MENUCTL and MENUPRF control files and the *USRID pseudo file.

**Tier 3 -- Batch Extract Job (CLP):** SEN506JQ is the batch tier. It manages file
overrides and delegates all actual data extraction to the five (unstaged) extract programs,
passing a numeric extract code and the character report month.

**Shared Utilities:** MENU16, MSGJOBQ, and eight shared date utilities (DATGET, DATCHG,
DAT505, DAT506, DAT507, DAT508, IDATE, SGM525) are called dynamically. The SGM670 email
check utility is referenced only in commented-out code.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | SEN506 main process flow (mermaid in 5.2) |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph (mermaid in 20) |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy (mermaid in 19) |
| Figure 4 | `diagrams/fig4_erd.jpg` | 9A.2 | Entity relationship diagram (mermaid in 9A.2) |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| Total SEN506CL lines | 69 (CLP) |
| Total SEN506 lines | 297 (OPM RPG) |
| Total SEN506FM lines | 91 (DSPF) |
| Total SEN506JQ lines | 44 (CLP) |
| Subroutines in SEN506 | 1 (INIT) |
| External program calls in SEN506 | 8 distinct (DATGET, DATCHG x2 call sites, DAT508, DAT507 x2, SGM525, DAT506 x2, DAT505, IDATE) |
| External program calls in SEN506CL | 3 (SEN506, MENU16, MSGJOBQ) + SBMJOB SEN506JQ |
| External program calls in SEN506JQ | up to 5 (SEN507C1, SEN507C2, SEN507C3, SEN507C4, SST910JQ) |
| Files accessed | 4 (SEN506FM, MENUCTL, MENUPRF, *USRID) + 2 overridden in batch (SENENR, SFEENR) |
| Error messages | 9 defined, 8 reachable |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Single-job consolidation (061205) | The controller was deliberately amended to submit ONE job for all selected extracts instead of one per extract. The user's job-queue experience is a single SEN506JQ entry regardless of option count. |
| Runtime queue resolution | The target job queue is a menu configuration value (8228 via MENU16), not hardcoded -- consistent with the batch-print pattern of other JDA modules, but invisible to the user and unvalidated in this source. |
| Two-program option | Option 3 (Dropout Count) runs SEN507C3 and SEN507C4 back-to-back with different extract codes (3 and 4), so the four screen options map to five extract programs. |
| Shared-access overrides bracket the batch | SEN506JQ pairs OVRDBF SHARE(*YES) at the top with DLTOVR FILE(*ALL) at the end. If any extract program ends abnormally, the DLTOVR is skipped and the overrides remain for the duration of the (now-terminated) job -- no practical leakage, but a deviation from clean teardown. |
| Unused user-number retrieval | MENUPRF is chained and a 5-digit user number is retrieved, but never used in the staged source -- likely a leftover from the (now commented-out) email-address gate or an earlier design. |
| Grammatical error in ERR,8 | "At least one options must be selected." -- "one options" should be "one option". Preserved verbatim. |
| Stale DDS TEXT | The DDS-level TEXT of SCRN1 still reads "Event performance reporting selection screen" -- carried over from the screen template's origin. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| SEN507C1, SEN507C2, SEN507C3, SEN507C4 | Not staged -- the actual extract logic, output files/members, and formats cannot be documented. Behaviour: Unable to determine from source code. |
| SST910JQ | Not staged -- same as above for Option 4. |
| SENENR, SFEENR (file definitions) | Not staged -- fields and keys cannot be documented. |
| MENUPRF (file definition) | Not staged -- only chain usage is provable. |
| MENU16 / MSGJOBQ | Available (CTLSRC) per the shared-utility inventory; not staged in this batch's source folder. Handling of a missing menu option value (8228) is Unable to determine from source code. |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| SEN506 lines 47-53 | Modification 03124 email gate: `MOVE *BLANKS QDWNYN` is live, but the `CALL 'SGM670' PARM(QDWNYN)` and the `IFNE 'Y'` body (MOVEL ERR,9 to ERROR) are commented out with column-7 `|`, leaving an empty `ENDIF`. The gate cannot fail in the current source. |
| SEN506 lines 67-70 | The per-screen-return companion of the above (`IFNE QDWNYN 'Y'` with commented MOVEL ERR,9 / GOTO START body) -- same empty test. |
| SEN506CL line 42 | `GOTO INTERACT` commented out -- a legacy branch no longer used. |
| SEN506CL line 8-9 / SEN506JQ line 8-9 | Modification notes 061205 and 250711 documented in the header (single-job consolidation; Option 4 addition) -- both implemented. |
| SEN506FM lines 12-13 | %%TS history stamps from 91/07/10 (TRACY) and 14:23:14 QPGMR -- template provenance of the screen. |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| SEN506FM | BIBASSRC/SCSRC | DSPF | SCRN1 selection screen | Available |
| MENUCTL | BIBASSRC/CTLSRC | PF | System control (screen header/footer) | Available (CTLSRC) |
| MENUPRF | BIBASSRC/CTLSRC | PF | User preference (chained; result unused) | Available (CTLSRC) -- definition not staged |
| SENENR | Not staged | PF (presumed) | Enrolment file; shared override in SEN506JQ | Not found |
| SFEENR | Not staged | PF (presumed) | Enrolment file; shared override in SEN506JQ | Not found |
| *USRID | QSYS | pseudo file | Logged-on user profile | Available (system) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| SEN506CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| SEN506 | BIBASSRC/SCSRC | RPG OPM | Selection screen | Available |
| SEN506JQ | BIBASSRC/SCSRC | CLP | Background extract job | Available |
| SEN507C1 | -- | -- | Extract option 1 | Not found |
| SEN507C2 | -- | -- | Extract option 2 | Not found |
| SEN507C3 | -- | -- | Extract option 3, part 1 | Not found |
| SEN507C4 | -- | -- | Extract option 3, part 2 | Not found |
| SST910JQ | -- | -- | Extract option 4 | Not found |
| MENU16 | BIBASSRC/CTLSRC | CLP/RPG | Menu option value lookup | Available (CTLSRC) |
| MSGJOBQ | BIBASSRC/CTLSRC | CLP/RPG | Job queue notification | Available (CTLSRC) |
| DAT505 | BIBASSRC/CTLSRC | RPG OPM | Date build (YYMMDD/DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | BIBASSRC/CTLSRC | RPG OPM | Year range validation | Available (staged in _SUBPROGRAMS) |
| DAT507 | BIBASSRC/CTLSRC | RPG OPM | Date format conversion | Available (staged in _SUBPROGRAMS) |
| DAT508 | BIBASSRC/CTLSRC | RPG OPM | System date with century | Available (staged in _SUBPROGRAMS) |
| DATGET | BIBASSRC/CTLSRC | CLP | System date (6-digit) | Available (staged in _SUBPROGRAMS) |
| DATCHG | BIBASSRC/CTLSRC | RPG OPM | Date format conversion | Available (staged in _SUBPROGRAMS) |
| IDATE | BIBASSRC/CTLSRC | RPG OPM | Date validity | Available (staged in _SUBPROGRAMS) |
| SGM525 | BIBASSRC | RPG OPM | DDMMYYYY validity | Available (staged in _SUBPROGRAMS) |
| SGM670 | BIBASSRC | RPG OPM | Email address check | Available (staged in _SUBPROGRAMS) -- NOT called (commented out) |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| SEN506FM | BIBASSRC/SCSRC | SEN506 | Available |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| (none staged) | -- | -- | No PRTF members staged for this module; extract outputs are Unable to determine from source code |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 3 (+1 system pseudo) | 2 (SENENR, SFEENR) | 5 |
| Programs | 11 | 5 (SEN507C1-C4, SST910JQ) | 16 |
| Display Files | 1 | 0 | 1 |
| Printer Files | 0 | 0 (none expected in staged scope) | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Last Modified | Author | Notes |
|---|---|---|---|---|---|
| SEN506CL | CLP | 69 | 250711 (note) | TAYLH (Janice Tay) | Controller; original 15 Feb 2005 |
| SEN506 | RPG OPM | 297 | 03124 (email gate, later disabled) | TAYLH (Janice Tay) | Selection screen; original 15 Feb 2005 |
| SEN506FM | DSPF | 91 | 20110725 092548 | TAYLH | SCRN1; %%TS stamp |
| SEN506JQ | CLP | 44 | 250711 (note) | TAYLH (Janice Tay) | Batch job; original 06 Dec 2005 |

Full text of all four members is in the staged source folder:
`01_SOURCE_FILE\SEN506_Enrolment_Data_Extract_Download\`.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 1.0 | December 2026 | Initial generation of the BR wiki, User Stories, and ERD from local staged source files in `01_SOURCE_FILE\SEN506_Enrolment_Data_Extract_Download\` |
| 1.1 | December 2026 | Functional Specification completed by takeover subagent after the original session's interruption; sections 8 (full BR), 9 (full US), and 9A (full ERD) embedded from the companion documents |

---

## Appendix D: Program Call Matrix

### D.1 SEN506CL (3 called programs + 1 SBMJOB)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SEN506 | &REPYM, &OPT1, &OPT2, &OPT3, &OPT4, &XRUNDT, &XRUNTM, &CANCOD | Selection screen with validation |
| 2 | MENU16 | &CTLQS(8228), &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL | Job queue name lookup |
| 3 | SBMJOB SEN506JQ | CALL PGM(SEN506JQ) PARM(&OPT1 &OPT2 &OPT3 &OPT4 &REPYMC); JOB(SEN506JQ); JOBQ(&RUNQ); optional SCDDATE/SCDTIME | Background extract job |
| 4 | MSGJOBQ | 'SEN506    ' | Job queue completion notification |

### D.2 SEN506 (8 external calls, distinct programs)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| INIT | DATGET | QDATE | System date (6-digit) |
| INIT | DATCHG | QDATE, 'SYS', 'YMD', XDATE, XCENT | Century/date of system date |
| INIT | DAT508 | SCDATE | Screen date with century |
| INIT | DAT507 | SCDATE, 'DMY', 'YMD', SYSDAT | 8-digit system date for year-month |
| Validation | DAT507 | XYYMM, 'YMD', 'DMY', ZYYMM | Month to first-day date |
| Validation | SGM525 | ZYYMM, ERRFDT | Month validity |
| Validation | DAT506 | ZYYMM (or WWRUND), ERRFDT/XERROR, ERROR/ERRMSG | Year range (month and run-at date) |
| Validation | DAT505 | 0, 0, WWRUND -> WRUNDT | Build 8-digit run-at date |
| Validation | IDATE | WRUNDT, ERRYN, 'SYS' | Run-at date validity |
| Validation | DATCHG | WRUNDT, 'SYS', 'YMD', SCHDAT, SCHCEN | Run-at date for today comparison |

### D.3 SEN506JQ (up to 5 called programs)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SEN507C1 | '1', &REPYMC | Extract option 1 (when OPT1 = 'X') |
| 2 | SEN507C2 | '2', &REPYMC | Extract option 2 (when OPT2 = 'X') |
| 3 | SEN507C3 | '3', &REPYMC | Extract option 3, part 1 (when OPT3 = 'X') |
| 4 | SEN507C4 | '4', &REPYMC | Extract option 3, part 2 (when OPT3 = 'X') |
| 5 | SST910JQ | &REPYMC | Extract option 4 (when OPT4 = 'X') |

### D.4 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree (staged) | 4 (SEN506CL, SEN506, SEN506JQ + display file) |
| Programs called, available | 11 (utilities + controllers) |
| Programs called, not found | 5 (SEN507C1, SEN507C2, SEN507C3, SEN507C4, SST910JQ) |
| Total database files referenced | 5 (SEN506FM, MENUCTL, MENUPRF, SENENR, SFEENR) + *USRID |
| Total display files | 1 |
| Total printer files | 0 staged |

---

*End of SEN506 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\SEN506_Enrolment_Data_Extract_Download\*
*Document standard: Business View v2 | December 2026*

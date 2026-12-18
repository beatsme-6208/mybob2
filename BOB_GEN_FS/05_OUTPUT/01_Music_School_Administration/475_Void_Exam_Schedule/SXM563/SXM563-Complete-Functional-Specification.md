# SXM563 -- Void Exam Schedule
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 of this doc |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 of this doc |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 of this doc |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A.2 and 12.13 of this doc |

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
9A. [Embedded ERD](#9a-embedded-erd-business-view)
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

The Void Exam Schedule module (S475, program SXM563 under controller SXM563CL) lets an
authorised exam-administration user retrieve an examination schedule batch by its batch
number, review it, and void it. On Cmd07 (Confirm Void) the program performs a four-file
void cascade stamped with the current date, time, and user number: the batch header
status becomes 'V'; every non-'V' schedule detail row becomes 'V'; each linked exam
application's status resets to 'A'; and every linked exam session row has its scheduled
date/time fields zeroed (and its studio/batch fields zeroed when they match the voided
batch). The program then ends.

Five gates guard the void: the batch must exist; no detail row may be in status 'C'; the
user must pass the SGM527 per-school authority check (enforced on every Enter and inside
Cmd03); the header status must be 'S' (only uncompleted schedules); and the exam's
fundamental-flag record must not carry flag value 'N' (the message identifies this as the
fundamental exam). Cmd02 opens the batch search (SXM558, not staged); Cmd03 opens the
display-only detail view via SXM542 (not staged).

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM563CL.CLP | 01_SOURCE_FILE\SXM563CL_Void_Exam_Schedule\SXM563CL.CLP | CL controller (auth + call) |
| SXM563.RPG | 01_SOURCE_FILE\SXM563CL_Void_Exam_Schedule\SXM563.RPG | Main screen program (588 lines, OPM RPG III; written 21 Aug 2003; 7 modification entries through 08 Mar 2012) |
| SXM563FM.DSPF | 01_SOURCE_FILE\SXM563CL_Void_Exam_Schedule\SXM563FM.DSPF | Display file (single record format SCRN1, 135 lines) |

### 1.2 Scope

In scope: the review screen, all five void gates, the four-file void cascade, and the two
external helper calls. Out of scope (not staged): SXM558 (batch search), SXM542 (detail
view), and all physical file layouts of the exam files.

---

## 2. Program Overview

### 2.1 SXM563CL -- CL Controller

Retrieves the IBM i user profile (RTVUSRPRF), calls SGM580 with program type 'SCH',
MINLVL 1, PRGNM 'SXM563'; if the returned code is not 'OK' the program ends. Otherwise it
calls SXM563 passing only the internal user number (INNBR). MINLVL is hardcoded to 1.

### 2.2 SXM563 -- Void Exam Schedule RPG

OPM RPG III full-screen program. Parameter interface: INNUMB (user number; used for
authority and void audit stamps). Structure:

- Initialisation: ES# = 0; ADDFLG blanked (dead); chain MENUCTL; DATE10 + DAT507 for the
  current YMD; current time captured (PTIME).
- Display loop (START tag): EXFMT SCRN1; clear error/indicators; route on last key.
- Command handlers: KB (Cmd02, SXM558 batch search), KC (Cmd03, SGM527 check + SXM542
  display-only view), roll-up/roll-down SXMSDH batch scans.
- Enter: ES# blank -> ERR,1; GETREC retrieval (chain miss -> ERR,2 + clear); SXMECA
  fundamental gate -> ERR,6; SXMSDD 'C'-status scan -> ERR,3; SGM527 check -> ERR,5.
- Cmd07 (KG): header status must be 'S' (ERR,4); void cascade over SXMSDD -> SXMEAP ->
  SXMESJ -> SXMSDH; program ends.
- Cmd01: END (SETON LR).
- Subroutines: GETREC (retrieve and resolve all display data from 8 reference files).

### 2.3 SXM563FM -- Display File

Single record format SCRN1 (24x80), title 'Void Examination Schedule'. All schedule
fields are output-only; the sole input is the Examination Batch# (ES#, row 3 col 31).
Displayed: centre + short name, date, studio, exam code + description, start/end times,
tea-break 1/lunch/tea-break 2 windows, batch status + description, three examiner blocks,
creation/update audit trail. Error line at row 20 col 11 (red). Labels: Cmd01 Return,
Cmd02 Srch Schedule Batch, Cmd03 View Detail, Cmd07 Confirm Void (red).

---

## 3. Functional Specification

### 3.1 SXM563CL -- User Authentication and Program Launch

Silent SGM580 gate (type 'SCH', MINLVL 1, PRGNM 'SXM563'); on failure end silently. On
success, call SXM563 with the resolved user number (single parameter).

### 3.2 SXM563 -- Mainline Initialisation

Chain MENUCTL for header/footer; retrieve the current date with century (DATE10) and
convert to YMD (DAT507); capture the current time (PTIME) for the void stamps; zero the
batch number.

### 3.3 SXM563 -- SCRN1 Command Key Routing

| Key | Handler | Action |
|---|---|---|
| Cmd01 | KA | End program |
| Cmd02 | KB | Zero ES#; CALL SXM558 (batch search); redisplay |
| Cmd03 | KC | SGM527 check (ERR,5); ES# blank (ERR,1); chain SXMSDH: found -> CALL SXM542 display-only (OPT='2'); miss -> ERR,2 |
| Enter | (inline) | ES# check; GETREC; SXMECA gate; SXMSDD 'C' scan; SGM527 check; redisplay |
| Cmd07 | KG | Status 'S' gate; void cascade (4 files); program ends |
| Roll up/down | 88/89 | Guarded SXMSDH scans re-resolve ES# from SXSBCH |

### 3.4 SXM563 -- Enter Validation Chain

1. ES# = 0 -> ERR,1 "Examination Schedule Batch# cannot be blank !".
2. GETREC: chain SXMSDH at ES#. Miss -> clear ALL fields, ERR,2 "Examination Schedule
   Batch# not exist, please check !". Hit -> resolve centre (TBLSTR, blank on miss),
   date (DAT507), studio, exam code/name (SGMEXM, blank on miss), times/breaks, status +
   description (TBLFLD), three examiner slots (SXMENR + type dispatch + SST508), audit
   trail (SCHUSR + DAT507).
3. SXMECA gate: chain SXMECA at EXMNUM; when found and SXEASF = 'N' -> ERR,6
   "Fundamental Exam Schedule is not allowd to 'VOID' !".
4. SXMSDD scan: SETLL/READE per batch; any row with SXDSTS = 'C' -> ERR,3 "Schedule had
   been updated, Void is not allowed !".
5. SGM527 authority for STRNO -> ERR,5 "You are not authorised to access this school."
   if not 'Y'.

### 3.5 SXM563 -- Cmd07 Void Cascade

Only when SXSSTS = 'S' (else ERR,4 "Schedule had been Completed/Voided, Void not
allowed !"):

1. SXMSDD (SETLL/READE per batch): for each row with SXDSTS <> 'V': SXDSTS = 'V';
   SXDUDT = current YMD; SXDUTI = current time; SXDUID = user number; UPDATE.
2. SXMEAP (chain on the row's SXDAP#): when found and SXESTS <> 'A': SXESTS = 'A';
   SXEUDT/SXEUTI/SXEUID stamped; UPDATE.
3. SXMESJ (SETLL/READE on SXDAP#): for each session row: SXSSDT = 0; SXSSSD = 0;
   SXSSED = 0; SXSUDT/SXSUTI/SXSUID stamped; when SXSBT# = ES#: SXSTD# = 0, SXSBT# = 0;
   UPDATE.
4. SXMSDH: SXSSTS = 'V'; SXHUDT/SXHUTI/SXHUID stamped; UPDATE.
5. END: SETON LR (program ends; no redisplay).

---

## 4. Logical Application Structure

```
SXM563CL (CL)
  +-- SGM580            auth gate
  +-- SXM563 (RPG)
        +-- DATE10 / DAT507                date utilities
        +-- SGM527     school authority
        +-- SXM558     Cmd02 batch search  [Not found]
        +-- SXM542     Cmd03 view detail   [Not found]
        +-- SST508     name formatting
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu launch -> SXM563CL -> SGM580 gate -> SXM563.
2. User keys (or Cmd02-searches) a batch number; Enter retrieves and validates the
   batch; Cmd03 optionally opens the display-only detail view.
3. Cmd07 (Confirm Void) passes the five gates, runs the four-file void cascade, and ends
   the program. Cmd01 exits without changes.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Void Examination Schedule] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM563: blank review screen]
    D --> E{User action}
    E -- Cmd01 Return --> F[End program, no changes]
    E -- Cmd02 search --> G[Call SXM558 batch search, redisplay] --> D
    E -- Cmd03 view detail --> H{SGM527 authorised for school?}
    H -- no --> I[Not authorised error] --> D
    H -- yes --> J{Batch keyed and exists?}
    J -- no --> K[Batch error] --> D
    J -- yes --> L[Call SXM542 display only, redisplay] --> D
    E -- Enter --> M{Batch keyed?}
    M -- no --> N[Batch blank error] --> D
    M -- yes --> O{Batch exists?}
    O -- no --> P[Batch not exist error, clear screen] --> D
    O -- yes --> Q[Resolve display data]
    Q --> R{Fundamental flag not N?}
    R -- no --> S[Fundamental exam cannot be voided error] --> D
    R -- yes --> T{Any detail row in status C?}
    T -- yes --> U[Updated schedule, void not allowed error] --> D
    T -- no --> V{SGM527 authorised?}
    V -- no --> I --> D
    V -- yes --> W{Cmd07 pressed?}
    W -- no --> D
    W -- yes --> X{Header status is S?}
    X -- no --> Y[Completed or voided, void not allowed error] --> D
    X -- yes --> Z[Void cascade: details to V, applications to A, sessions zeroed, header to V, all stamped]
    Z --> AA[Program ends]
```

---

## 6. Decision Logic

### 6.1 Five Gates, First Failure Wins
The Enter chain and Cmd07 branch run their gates in fixed order; the first failing gate
shows its message and restarts the screen.

### 6.2 Void Only for Uncompleted Schedules
The header status must be 'S' at Cmd07; 'C'-status detail rows block earlier; already
voided batches fail the status gate.

### 6.3 Idempotent Stamping
Detail rows already 'V' and applications already 'A' are skipped, so a repeated run
cannot double-stamp.

### 6.4 Examiner Type Dispatch (Inverted)
Type '0' -> contract teacher master; any other type -> teacher master. (The create
modules use the opposite convention.)

### 6.5 Void Ends the Program
After the cascade the program exits immediately; there is no confirmation redisplay.

---

## 7. State Transitions

| Entity | State | Meaning | Transition in this module |
|---|---|---|---|
| Exam Schedule Header | 'S' | Scheduled/uncompleted | The only status voidable; becomes 'V' on Confirm Void |
| Exam Schedule Header | 'V' | Void | Skipped as a void target (gate ERR,4) |
| Exam Schedule Header | (other) | Other | Not voidable (gate ERR,4) |
| Exam Schedule Detail row | 'C' | Completed/confirmed | Blocks the void (ERR,3) |
| Exam Schedule Detail row | 'V' | Void | Set by the cascade; pre-existing 'V' rows skipped |
| Exam Schedule Detail row | (other) | Other | Set to 'V' by the cascade |
| Exam Application | (not 'A') | Active/other | Reset to 'A' by the cascade; pre-existing 'A' skipped |
| Exam Session | Scheduled | Has scheduled date/time | Scheduled fields zeroed by the cascade |

---

## 8. Business Rules

(Embedded in full from SXM563-Business-Rules-Wiki.md)

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
(SXM563CL) retrieves the IBM i user profile and calls SGM580 (program type 'SCH',
minimum access level 1, program name 'SXM563') before launching SXM563. If the check
fails, the program ends silently with no message.
Source: SXM563CL.CLP lines 13, 20-23.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.
Source: SXM563CL.CLP line 6 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

### BR-003: User Number Passed to the Screen Program

The controller passes the internal user number resolved by SGM580 to SXM563 as its only
parameter; the screen program uses it for the school-authority check and to stamp the
void audit fields (updated-by user).
Source: SXM563CL.CLP line 29; SXM563.RPG lines 68-69.

### BR-004: Examination Batch Number Is Required

On Cmd03 (View Detail) and on every Enter the Examination Batch# must be keyed
(non-zero). Fail: "Examination Schedule Batch# cannot be blank !".
Source: SXM563.RPG lines 128-132 (Cmd03) and 182-186 (Enter).

### BR-005: Examination Batch Must Exist in the Schedule Header

The batch record is chained in the Exam Schedule Header file (SXMSDH). If the record does
not exist: on Cmd03 the error "Examination Schedule Batch# not exist, please check!" is
shown; on Enter the screen is cleared and the same error is shown.
Source: SXM563.RPG lines 134-153 (Cmd03) and 319-320, 526-576 (GETREC chain-miss branch).

### BR-006: User Must Be Authorised for the Batch's School

The shared authority program SGM527 checks whether the signed-in user's internal user
number is authorised for the batch's school (STRNO). This check runs twice per screen
cycle: inside Cmd03 (View Detail) and again on every Enter before the Cmd07 branch. If
SGM527 does not return 'Y', the action is refused. (The older per-store user-access file
check SCHUAL was commented out in March 2008 in this copy.) Fail: "You are not
authorised to access this school.".
Source: SXM563.RPG lines 113-126 (Cmd03) and 223-240 (Enter).

### BR-007: Fundamental Exams May Not Be Voided

The scheduled exam's record in the Exam Fundamental Flag file (SXMECA) is chained. When
the record is found and its fundamental flag field equals 'N', voiding is refused. The
message text identifies this case as the fundamental exam: "Fundamental Exam Schedule is
not allowd to 'VOID' !". (The business meaning of flag value 'N' is taken from the
message; the source comment copied from the create module is stale.)
Source: SXM563.RPG lines 190-199.

### BR-008: Batches With Completed Detail Rows May Not Be Voided

The program scans the Schedule Detail file (SXMSDD) for all rows of the batch. If ANY
detail row is in status 'C', the void is refused: "Schedule had been updated, Void is not
allowed !".
Source: SXM563.RPG lines 201-221.

### BR-009: Only Uncompleted Schedules (Status 'S') May Be Voided

At Cmd07 (Confirm Void) the batch header status must equal 'S'; otherwise: "Schedule had
been Completed/Voided, Void not allowed !".
Source: SXM563.RPG lines 244-252.

### BR-010: Cmd07 (Confirm Void) Voids the Batch Across Four Files

When all gates pass, Cmd07 performs the void cascade with the current YMD date, current
time, and the user's internal number as audit stamps:

1. Schedule Detail (SXMSDD): every detail row of the batch whose status is not already
   'V' is set to 'V' with void date/time/user stamped, and updated.
2. Exam Application (SXMEAP): for each detail row's application number, if the
   application record exists and its status is not already 'A', it is set to 'A' with
   update date/time/user stamped, and updated.
3. Exam Session (SXMESJ): every session row linked to the application number has its
   scheduled date/time fields zeroed, its update date/time/user stamped, and -- when its
   batch-number field matches the voided batch -- its studio-number and batch-number
   fields also zeroed; each row is updated.
4. Exam Schedule Header (SXMSDH): the batch header status is set to 'V' with update
   date/time/user stamped, and updated.

After the header update the program ends (no redisplay).
Source: SXM563.RPG lines 254-313.

### BR-011: Retrieved Schedule Data Is Displayed with Name and Date Resolution

When the batch record is found on Enter, the module resolves for display: the centre
short name from the School Master (blank on miss); the schedule date from YMD to
DD/MM/YYYY (DAT507); the studio number; the exam code and name from the Exam Master
(SGMEXM) keyed by the schedule's exam number (blank on miss); the start/end times and the
tea-break 1, lunch, and tea-break 2 windows; the batch status character and its
description from the Field Lookup table (TBLFLD, keyed by the literal field name 'SXSSTS'
plus the status value); the three examiner slots (real number and type from the Examiner
Master, name from the Teacher or Contract-Teacher Master via SST508, type '0' = contract
teacher here -- inverted vs the create modules); and the creation/update audit trail
(names from the Schedule User file SCHUSR). Missing master records leave the related
display fields blank without error.
Source: SXM563.RPG GETREC subroutine lines 317-524.

### BR-012: Cmd02 (Search Schedule Batch)

Pressing Cmd02 zeroes the batch number and opens the schedule batch search (SXM558, not
staged), which returns a batch number; the screen redisplays. The roll-up/roll-down keys
also run guarded SXMSDH scans that re-resolve the batch number from the batch field
(SXSBCH); their exact indicator-guarded branch semantics cannot be fully proven from the
staged source: Unable to determine from source code.
Source: SXM563.RPG lines 101-178.

### BR-013: Cmd03 (View Detail) Opens the Schedule in Display-Only Mode

After the SGM527 authority check and the batch existence check, Cmd03 calls SXM542 (not
staged) with the batch number, five output slots (runtime, from-date, to-date, base
number, exam type), and an option flag set to '2' (display only). SXM542's internals:
Unable to determine from source code.
Source: SXM563.RPG lines 111-156.

### BR-014: Cmd01 (Return) Exits

Pressing Cmd01 at any point ends the program; the controller then ends.
Source: SXM563.RPG lines 96, 312-313.

---

## 9. User Stories

(Embedded in full from SXM563-User-Stories.md)

### US-001 | Secure Access to Schedule Voiding

**As a** School administration user, **I want to** be sure that only authorised staff can
open and void schedules, **so that** voids can only happen for schools the user is
authorised for. Priority: P0.

Acceptance criteria: SGM580 gate (type 'SCH', minimum level 1, PRGNM 'SXM563'); silent
exit on failure; SGM527 per-school check inside Cmd03 and on every Enter ("You are not
authorised to access this school.").

Business Rules Covered: BR-001, BR-002, BR-003, BR-006.

### US-002 | Look Up an Existing Schedule by Batch Number

**As a** Exam administration user, **I want to** retrieve one examination schedule batch
by its batch number, **so that** I can review it before voiding. Priority: P0.

Acceptance criteria: batch number required (ERR,1); must exist in the schedule header
(ERR,2, screen cleared on Enter); centre/date/studio/exam/times/breaks/status/examiners/
audit trail resolved and displayed; missing masters leave fields blank without error.

Business Rules Covered: BR-004, BR-005, BR-011.

### US-003 | Search the Schedule Batch Register and View Detail

**As a** Exam administration user, **I want to** pick a batch from a search screen and
optionally open its detail view, **so that** I can confirm I have the right batch before
voiding it. Priority: P1.

Acceptance criteria: Cmd02 opens the schedule batch search (SXM558, not staged); Cmd03
checks authority, verifies the batch exists, then opens SXM542 in display-only mode
(option '2', not staged).

Business Rules Covered: BR-006, BR-012, BR-013.

### US-004 | Guarded Void of an Uncompleted Schedule

**As a** Exam administration user, **I want to** void a schedule batch only when it is
still uncompleted and not fundamental, **so that** completed or fundamental schedules
cannot be destroyed by mistake. Priority: P0.

Acceptance criteria: five gates before any update: batch exists; no detail row in status
'C' (ERR,3); SGM527 authority (ERR,5); header status 'S' (ERR,4); fundamental flag not
'N' (ERR,6). All six messages reachable.

Business Rules Covered: BR-005, BR-006, BR-007, BR-008, BR-009.

### US-005 | Full Void Cascade With Audit Trail

**As a** Exam administration user, **I want to** one void action to void the batch
header, its detail rows, its applications, and its session rows, with date/time/user
stamps, **so that** the whole batch is consistently removed from planning. Priority: P0.

Acceptance criteria: Cmd07 sets detail rows to 'V' (skip already 'V'), application
statuses to 'A', zeroes session scheduled date/time fields (and studio/batch fields when
the session's batch matches), stamps header 'V' -- all with current date, time, and user
number; program then ends.

Business Rules Covered: BR-010.

### US-006 | Exit Without Voiding

**As a** Exam administration user, **I want to** leave the screen without voiding,
**so that** I can review schedules safely. Priority: P1.

Acceptance criteria: Cmd01 ends the program with no file changes.

Business Rules Covered: BR-014.

---

## 9A. Embedded ERD (Business View)

(Embedded in full from SXM563-ERD.md)

### 9A.1 Entity Overview

Thirteen files are live in the SXM563 module. The central entity is the **Exam Schedule
Header** (SXMSDH), the batch record keyed by the Examination Batch#. Unlike the review
modules, this module UPDATES four files on the void path: the header (status 'V'), the
**Exam Schedule Detail** rows (SXMSDD, status 'V'), the **Exam Application** records
(SXMEAP, status 'A'), and the **Exam Session** rows (SXMESJ, scheduled date/time fields
zeroed). The remaining files are read-only references for display resolution and the
fundamental-exam gate.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Header | SXMSDH | SCSRC | Batch number | Retrieved on Enter; status set to 'V' on Confirm Void (UPDATE) |
| Exam Schedule Detail | SXMSDD | SCSRC | Batch number (scan) | 'C'-status scan blocks void; non-'V' rows set to 'V' (UPDATE) |
| Exam Application | SXMEAP | SCSRC | Application number | Status reset to 'A' with audit stamps (UPDATE) |
| Exam Session | SXMESJ | SCSRC | Application number (scan) | Scheduled date/time fields zeroed; batch/studio fields zeroed when batch matches (UPDATE) |
| Exam Fundamental Flag | SXMECA | SCSRC | Exam number | Gate: flag 'N' refuses the void |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam code and name resolution |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | Centre short name (blank on miss) |
| Examiner Master | SXMENR | SCSRC | Examiner number | Examiner real number and type per slot |
| Teacher Master | STCMST | SCSRC | Teacher number | Name source for non-'0' examiner types |
| Contract Teacher Master | SXMTCH | SCSRC | Contract teacher number | Name source for '0' examiner types |
| Schedule User | SCHUSR | SCSRC | User ID | Creation/update user names (audit trail) |
| Field Lookup | TBLFLD | MMSRC | Field name + value | Batch status description (keyed 'SXSSTS' + status) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |
| Store User Access (commented) | SCHUAL | -- | -- | Declared as comment only (08032F); replaced by SGM527 |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_HEADER {
        numeric BatchNumber PK
        numeric SchoolNumber
        numeric ScheduleYMD
        numeric StudioNumber
        numeric ExamNumber
        numeric StartTime
        numeric EndTime
        string ScheduleStatus
        numeric Examiner1
        numeric Examiner2
        numeric Examiner3
        numeric CreatedBy
        numeric UpdatedBy
    }
    EXAM_SCHEDULE_DETAIL {
        numeric BatchNumber
        string DetailStatus
        numeric ApplicationNumber
        numeric VoidDate
        numeric VoidTime
        numeric VoidUser
    }
    EXAM_APPLICATION {
        numeric ApplicationNumber PK
        string ApplicationStatus
        numeric UpdateDate
        numeric UpdateTime
        numeric UpdateUser
    }
    EXAM_SESSION {
        numeric ApplicationNumber
        numeric ScheduledDate
        numeric ScheduledTime
        numeric StudioNumber
        numeric BatchNumber
        numeric UpdateDate
        numeric UpdateTime
        numeric UpdateUser
    }
    EXAM_FUNDAMENTAL_FLAG {
        numeric ExamNumber PK
        string FundamentalFlag
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamCode
        string ExamName
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string ShortName
    }
    EXAMINER_MASTER {
        numeric ExaminerNumber PK
        numeric ExaminerRealNumber
        string ExaminerType
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FamilyName
        string GivenNames
        string OtherNames
    }
    CONTRACT_TEACHER_MASTER {
        numeric ContractTeacherNumber PK
        string FamilyName
        string GivenNames
        string OtherNames
    }
    SCHEDULE_USER {
        string UserID PK
        string UserName
    }
    FIELD_LOOKUP {
        string FieldName
        string FieldValue
        string FieldDescription
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_SCHEDULE_HEADER ||--o{ EXAM_SCHEDULE_DETAIL : "batch has detail rows"
    EXAM_SCHEDULE_HEADER }o--|| EXAM_MASTER : "references exam"
    EXAM_SCHEDULE_HEADER }o--|| SCHOOL_MASTER : "held at centre"
    EXAM_SCHEDULE_HEADER }o--|| FIELD_LOOKUP : "status described by"
    EXAM_SCHEDULE_HEADER }o--|| SCHEDULE_USER : "created by user"
    EXAM_SCHEDULE_HEADER }o--|| SCHEDULE_USER : "updated by user"
    EXAM_SCHEDULE_HEADER }o--|| EXAM_FUNDAMENTAL_FLAG : "fundamental gate"
    EXAM_SCHEDULE_DETAIL }o--|| EXAM_APPLICATION : "links application"
    EXAM_APPLICATION ||--o{ EXAM_SESSION : "application has sessions"
    EXAMINER_MASTER ||--o| TEACHER_MASTER : "non zero type is teacher"
    EXAMINER_MASTER ||--o| CONTRACT_TEACHER_MASTER : "type zero is contract"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_HEADER : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Schedule Header (SXMSDH)

The exam schedule batch records. Chained on the Examination Batch# for retrieval; UPDATED
on Confirm Void (status 'V' + audit stamps). Also scanned in the Cmd02/roll-key
batch-resolution paths.

> **Gap:** the SXMSDH file source is not staged. Fields below are provable from SXM563.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | ES# / SXSBCH | Numeric 8,0 (inferred) | Chain key | The keyed Examination Batch# |
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Used by the SGM527 authority check |
| Schedule Date (YMD) | SXSDTE | Numeric 8,0 (inferred) | -- | Display conversion via DAT507 |
| Studio Number | SXSSTD | Numeric 3,0 (inferred) | -- | -- |
| Exam Number | SXEXMN | Numeric 6,0 (inferred) | -- | Chained to SGMEXM and SXMECA |
| Schedule Start/End Time | SXSSTI / SXSETI | Numeric 4,0 (inferred) | -- | -- |
| Tea Break 1 / Lunch / Tea Break 2 | SXEB1S/E, SXELCS/E, SXEB2S/E | Numeric 4,0 (inferred) | -- | -- |
| Schedule Status | SXSSTS | Character 1 | -- | Must be 'S' to void; set to 'V' by the void |
| Examiner Slots 1-3 | SXEEM1/2/3 | Numeric 8,0 (inferred) | -- | -- |
| Created By/Time/Date | SXHCID / SXHCTI / SXHCDT | Numeric (inferred) | -- | Audit display |
| Updated By/Time/Date | SXHUID / SXHUTI / SXHUDT | Numeric (inferred) | -- | Stamped by the void |

#### 9A.3.2 Exam Schedule Detail (SXMSDD)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | ES# / scan key | Numeric 8,0 (inferred) | Scan key | SETLL/READE per batch |
| Detail Status | SXDSTS | Character 1 (inferred) | -- | 'C' blocks the void; set to 'V' by the void |
| Application Number | SXDAP# | Numeric (inferred) | -- | Links to the Exam Application |
| Void Date / Time / User | SXDUDT / SXDUTI / SXDUID | Numeric (inferred) | -- | Stamped on void |

#### 9A.3.3 Exam Application (SXMEAP)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | SXDAP# / chain field | Numeric (inferred) | PK (inferred) | From the detail row |
| Application Status | SXESTS | Character 1 (inferred) | -- | Reset to 'A' by the void |
| Update Date / Time / User | SXEUDT / SXEUTI / SXEUID | Numeric (inferred) | -- | Stamped on void |

#### 9A.3.4 Exam Session (SXMESJ)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | SXDAP# / scan key | Numeric (inferred) | Scan key | SETLL/READE per application |
| Scheduled Date / Time fields | SXSSDT / SXSSSD / SXSSED | Numeric (inferred) | -- | Zeroed by the void (exact meaning: Unable to determine from source code) |
| Update Date / Time / User | SXSUDT / SXSUTI / SXSUID | Numeric (inferred) | -- | Stamped on void |
| Batch Number | SXSBT# | Numeric (inferred) | -- | Zeroed when it equals the voided batch |
| Studio Number | SXSTD# | Numeric (inferred) | -- | Zeroed when the batch matches |

#### 9A.3.5 Exam Fundamental Flag (SXMECA)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | EXMNUM / chain field | Numeric 6,0 (inferred) | PK (inferred) | The scheduled exam |
| Fundamental Flag | SXEASF | Character 1 (inferred) | -- | 'N' refuses the void (message text: fundamental exam) |

#### 9A.3.6 Exam Master (SGMEXM)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | chain field | Numeric 6,0 (inferred) | PK (inferred) | From the schedule record |
| Exam Code | SXMSNM | Character (inferred) | -- | Displayed as EXAM |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as EXMDSC |

#### 9A.3.7 School Master (TBLSTR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK | The batch's school |
| Short Name | STSHRT | Character 8 | -- | Displayed as the centre name |

#### 9A.3.8 Examiner Master (SXMENR), Teacher Master (STCMST), Contract Teacher Master (SXMTCH)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | chain field | Numeric 8,0 (inferred) | PK (inferred) | From the schedule record |
| Examiner Real Number | SXRTNU | Numeric 5,0 (inferred) | -- | Displayed as EXMN1/2/3 |
| Examiner Type | SXETTY | Character 1 | -- | '0' = contract teacher; else teacher |
| Name parts | STFNAM/STLNAM/STONAM; SXFNAM/SXLNAM/SXONAM | Character 12/16/16 | -- | SST508 inputs; result SNAME (40) |

#### 9A.3.9 Schedule User (SCHUSR) and Field Lookup (TBLFLD)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User ID | chain field | Character/numeric (inferred) | PK (inferred) | SCHUSR |
| User Name | SCHNAM | Character (inferred) | -- | CRENAM / UPDNAM |
| Field Name / Value | FLD1 / FLD2 | Character 6 | PK parts (inferred) | TBLFLD; literal 'SXSSTS' + status |
| Field Description | TBLDSC | Character (inferred) | -- | STSDSC |

#### 9A.3.10 System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line (row 21) |

### 9A.4 Relationship Descriptions

The display relationships are application-enforced read-only resolutions; the void
cascade relationships are live updates. No database-level foreign keys.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Header | Exam Schedule Detail | SXMSDH -> SXMSDD | One-to-many | Confirmed | Detail rows scanned per batch; 'C' rows block void; non-'V' rows voided. |
| R-002 | Exam Schedule Detail | Exam Application | SXMSDD -> SXMEAP | Many-to-one | Confirmed | Each detail row's application number chains the application; status reset to 'A' on void. |
| R-003 | Exam Application | Exam Session | SXMEAP -> SXMESJ | One-to-many | Confirmed | Session rows scanned per application; scheduled fields zeroed on void. |
| R-004 | Exam Schedule Header | Exam Master | SXMSDH -> SGMEXM | Many-to-one, read-only | Confirmed | Exam code/name resolved. |
| R-005 | Exam Schedule Header | Exam Fundamental Flag | SXMSDH -> SXMECA | Many-to-one, read-only | Confirmed | Fundamental gate on the scheduled exam. |
| R-006 | Exam Schedule Header | School Master | SXMSDH -> TBLSTR | Many-to-one, read-only | Confirmed | Centre short name; school drives the SGM527 check. |
| R-007 | Exam Schedule Header | Examiner Master | SXMSDH -> SXMENR | Many-to-many via examiner slots | Confirmed | Slot real numbers/types resolved. |
| R-008 | Examiner Master | Teacher / Contract Teacher Master | SXMENR -> STCMST / SXMTCH | One-to-zero-or-one, read-only | Confirmed | Type '0' = contract teacher; else teacher (inverted test). |
| R-009 | Exam Schedule Header | Field Lookup | SXMSDH -> TBLFLD | Many-to-one, read-only | Confirmed | Status description resolved. |
| R-010 | Exam Schedule Header | Schedule User | SXMSDH -> SCHUSR | Many-to-one, read-only (x2) | Confirmed | Created/updated names resolved. |
| R-011 | System Control | Exam Schedule Header | MENUCTL -> screen | n/a (screen header) | Confirmed | Header/footer text only. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Four-file void cascade | Header 'V', detail 'V', application 'A', session scheduled fields zeroed -- all stamped with current date/time/user. |
| Idempotent detail void | Detail rows already 'V' are skipped; applications already 'A' are skipped. |
| Five void gates | Existence, no 'C' detail, SGM527 authority, header status 'S', fundamental flag not 'N'. |
| Void ends the program | After the cascade the program exits (SETON LR); no confirmation redisplay. |
| Inverted type test | Type '0' = contract teacher here (create modules: type '1' = teacher). |
| No writes elsewhere | All writes occur only inside the Cmd07 branch. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Examination Batch# (Cmd03 and Enter) | Not zero | "Examination Schedule Batch# cannot be blank !" |
| V-003 | SCRN1 | Examination Batch# | Record exists in SXMSDH | "Examination Schedule Batch# not exist, please check!" (Cmd03; Enter also clears screen) |
| V-004 | SCRN1 | Fundamental gate | SXMECA record found with flag not 'N' | "Fundamental Exam Schedule is not allowd to 'VOID' !" |
| V-005 | SCRN1 | Detail scan | No SXMSDD row in status 'C' | "Schedule had been updated, Void is not allowed !" |
| V-006 | SCRN1 | School authority (Cmd03 and every Enter) | SGM527 returns 'Y' | "You are not authorised to access this school." |
| V-007 | SCRN1 | Header status (Cmd07) | Equal to 'S' | "Schedule had been Completed/Voided, Void not allowed!" |

---

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Schedule batch review | Screen transaction | Retrieval and display of one batch by number |
| Retrieval routine (GETREC) | Inline subroutine | Resolves all display data from 8 reference files |
| Void cascade | Inline logic (Cmd07) | Four-file update with audit stamps |
| Batch search helper | External program | SXM558 value picker (not staged) |
| Detail view helper | External program call | SXM542 display-only view (not staged) |

---

## 12. Database Analysis

### 12.1 SXMSDH (Exam Schedule Header) -- UPDATE

Chained on the batch number; scanned in the Cmd02/roll paths. Updated on void: SXSSTS =
'V', SXHUDT/SXHUTI/SXHUID stamped. Definition not staged.

### 12.2 SXMSDD (Exam Schedule Detail) -- UPDATE

Scanned per batch (SETLL/READE). 'C' rows block the void; non-'V' rows updated to 'V'
with SXDUDT/SXDUTI/SXDUID stamps. Definition not staged.

### 12.3 SXMEAP (Exam Application) -- UPDATE

Chained per detail row's application number; non-'A' statuses updated to 'A' with
SXEUDT/SXEUTI/SXEUID stamps. Definition not staged.

### 12.4 SXMESJ (Exam Session) -- UPDATE

Scanned per application number; scheduled date/time fields (SXSSDT/SXSSSD/SXSSED)
zeroed, SXSUDT/SXSUTI/SXSUID stamped, and SXSTD#/SXSBT# zeroed when SXSBT# matches the
voided batch. Definition not staged.

### 12.5 SXMECA (Exam Fundamental Flag)

Chained on the exam number; field touched: SXEASF (fundamental gate). Definition not
staged.

### 12.6 SGMEXM (Exam Master)

Chained on the exam number; fields touched: SXMSNM, SXMNAM. Definition not staged.

### 12.7 TBLSTR (School Master)

Chained on the school; fields touched: STSHRT. Staged copy:
`01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

### 12.8 SXMENR / STCMST / SXMTCH (Examiner, Teacher, Contract Teacher Masters)

Examiner chained per slot; teacher/contract-teacher chained for name parts (SST508).
Type test inverted vs create modules ('0' = contract). Definitions not staged.

### 12.9 SCHUSR (Schedule User)

Chained twice (created-by, updated-by); fields touched: SCHNAM. Definition not staged.

### 12.10 TBLFLD (Field Lookup)

Chained with literal 'SXSSTS' + status value; fields touched: TBLDSC. Available in
MMSRC per project dependency rules.

### 12.11 MENUCTL (System Control)

Chained on key 1 for CTLCTR/CTLSCR. Staged copy:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.12 Commented-Out Files

SCHUAL (08032F) -- per-store user-access file; replaced by SGM527 checks.

### 12.13 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(See section 9A.2 for the full mermaid ERD source.)

---

## 13. Data Flow

1. User profile -> SGM580 -> internal user number -> SXM563 parameter.
2. Keyed batch number -> SXMSDH chain -> display resolution reading TBLSTR, SGMEXM,
   SXMENR, STCMST/SXMTCH, TBLFLD, SCHUSR; SXMECA gate; SXMSDD scan; SGM527 check.
3. Cmd07: SXMSDD -> SXMEAP -> SXMESJ -> SXMSDH update cascade (all stamped with current
   YMD, current time PTIME, user number).
4. Cmd02/Cmd03: SXM558 / SXM542 hand-offs (not staged).
5. MENUCTL -> screen header/footer. DATE10/DAT507 -> current date display.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SXM563FM)

| Screen Field | Row/Col | Type | Notes |
|---|---|---|---|
| Program ID 'SXM563' | 1,2 | Constant | Header |
| System name centred (CTLCTR) | 1,18 | Output | From MENUCTL |
| Title 'Void Examination Schedule' | 2,18 | Constant | Header |
| Date / Time | 1-2,65 | Output | System date (SCDATE) and clock (TIME) |
| Footer title (CTLSCR) | 21,2 | Output | From MENUCTL, underlined |
| ERROR message | 20,11 | Output 60A | Red error line |
| Examination Batch# (ES#) | 3,31 | Input 8Y 0B | THE ONLY INPUT; turquoise |
| Centre (STRNO) / name (CTRNAME) | 4,31/35 | Output | Blank on miss |
| Schedule date (SCHDTE) | 4,44 | Output 8Y 0B | DD/MM/YYYY, pink |
| Examination Studio (STDNO) | 5,31 | Output | -- |
| Examination Code (EXAM) | 6,31 | Output | -- |
| Exam description (EXMDSC) | 6,40 | Output 40A | Pink |
| Schedule Start/End Time (SSTIME/SETIME) | 8,31/64 | Output | Edit '  :  ' |
| Tea Break Start/End 1 (TB1STM/TB1ETM) | 9,31/64 | Output | Yellow |
| Lunch Start/End (LBSTM/LBETM) | 10,31/64 | Output | -- |
| Tea Break Start/End 2 (TB2STM/TB2ETM) | 11,31/64 | Output | Yellow |
| Schedule Batch Status (SCHSTS) | 12,31 | Output 1A | Red |
| Status description (STSDSC) | 12,33 | Output 35A | Blue |
| Examiner blocks EN1-3 / EXMN1-3 / EXMNT1-3 / EXNER1-3 | 13-15,31/40/46/48 | Output | Number/type/name per slot |
| Creation By / name / date / time (CREID/CRENAM/CREDTE/CRETIM) | 16-17 | Output | Audit |
| Updated By / name / date / time (UPDID/UPDNAM/UPDDTE/UPDTIM) | 18-19 | Output | Audit |
| Command labels | 22-23 | Constant | Cmd01 Return, Cmd02 Srch Schedule Batch, Cmd03 View Detail, Cmd07 Confirm Void (red) |

Highlighting: indicator 21 marks the batch number field on error (row-level DSPATR RI/PC
with turquoise color).

---

## 15. Reports

No reports are produced by this module.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| SGM580 | SXM563CL | Auth gate | Available (SCSRC) |
| DATE10 | SXM563 | Current date with century | Available (CTLSRC) |
| DAT507 | SXM563 | Date conversion YMD<->DMY | Available (CTLSRC; staged _SUBPROGRAMS) |
| SGM527 | SXM563 | School authority check | Available (_SUBPROGRAMS) |
| SXM558 | SXM563 (Cmd02) | Schedule batch search | Not found |
| SXM542 | SXM563 (Cmd03) | View schedule detail (display-only) | Not found |
| SST508 | SXM563 | Name formatting | Available (_SUBPROGRAMS) |

### 16.2 Display Files

| File | Record Formats | Used By |
|---|---|---|
| SXM563FM | SCRN1 | SXM563 |

---

## 17. Error Handling

- All validation errors go to the SCRN1 error line (row 20, col 11, red) via the ERR
  compile-time array (6 entries); indicator 21 highlights the batch field; the screen
  redisplays with the input intact (except on GETREC chain miss, where ALL fields are
  cleared).
- The controller fails silently on an auth failure (no message).
- All 6 declared messages are reachable; none are dead.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 (type 'SCH', MINLVL=1, PRGNM 'SXM563') from SXM563CL |
| Access level | Hardcoded 1 in SXM563CL |
| Per-school authority | SGM527 on every Enter and inside Cmd03 (ERR,5) |
| Internal user number | SGM580 output passed as the single parameter INNUMB; used for authority and void stamps |
| Write authority | Four files updated on Cmd07 only (SXMSDD, SXMEAP, SXMESJ, SXMSDH) |
| Failure behaviour | Silent exit on auth failure |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SXM563CL controller]
    CLP --> AUTH[SGM580 auth gate]
    CLP --> RPG[SXM563 screen program]
    RPG --> DT1[DATE10]
    RPG --> DT2[DAT507]
    RPG --> S527[SGM527 authority]
    RPG --> S558[SXM558 batch search - Not found]
    RPG --> S542[SXM542 view detail - Not found]
    RPG --> ST8[SST508 name format]
```

### Hierarchy Table

| Level | Program | Role |
|---|---|---|
| 0 | Menu | Launches SXM563CL |
| 1 | SXM563CL | Auth + call |
| 2 | SXM563 | Screen program |
| 3 | SXM558, SXM542, SGM527, SST508, DATE10, DAT507 | Callee programs |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SXM563CLC[SXM563CL.CLP] --> SXM563R[SXM563.RPG]
    SXM563R --> SXM563FM[SXM563FM.DSPF]
    SXM563R --> MENUCTL[MENUCTL.pf]
    SXM563R --> SXMSDH[SXMSDH update]
    SXM563R --> SXMSDD[SXMSDD update]
    SXM563R --> SXMEAP[SXMEAP update]
    SXM563R --> SXMESJ[SXMESJ update]
    SXM563R --> SXMECA[SXMECA]
    SXM563R --> SGMEXM[SGMEXM]
    SXM563R --> TBLSTR[TBLSTR.pf]
    SXM563R --> SXMENR[SXMENR]
    SXM563R --> STCMST[STCMST]
    SXM563R --> SXMTCH[SXMTCH]
    SXM563R --> SCHUSR[SCHUSR]
    SXM563R --> TBLFLD[TBLFLD]
    SXM563R -.commented.-> SCHUAL[SCHUAL]
```

---

## 21. Logical Architecture

Three layers: (1) CL controller for authentication; (2) OPM RPG III full-screen program
acting as a guarded void front end with one retrieval subroutine (GETREC) and an inline
four-file void cascade; (3) external utility/search/detail programs. This is one of the
few batch-screen modules that performs real updates; every update is audit-stamped and
occurs only inside the Cmd07 branch.

---

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1_process_flow.jpg | Process flow | Section 5.2 |
| fig2_component_graph.jpg | Component dependency | Section 20 |
| fig3_call_hierarchy.jpg | Call hierarchy | Section 19 |
| fig4_erd.jpg | ERD | Sections 9A.2, 12.13 |

---

## 23. Technical Observations

### 23.1 Code Complexity

~588 lines; the GETREC retrieval resolves 8 files with three nearly identical
examiner name-resolution blocks (one contains a copy-paste defect). The void cascade is a
three-level nested scan (details -> applications -> sessions) with inline audit stamping.

### 23.2 Notable Patterns

- Single-input screen: everything derives from the batch record.
- SETLL/READE scans for detail/session rows; chains for applications and masters.
- Audit stamping pattern: current YMD (CURYMD via DATE10/DAT507), current time (PTIME),
  user number (INNUMB) into *UDT/*UTI/*UID triples.
- Inverted examiner type test vs the create modules.
- TBLFLD used as a generic code-description resolver with a literal field-name key.

### 23.3 Missing Documentation

- SXM558, SXM542 not staged -- search and detail-view flows undocumented.
- All file layouts not staged.
- Status-code tables ('C', 'S', 'V', 'A') inferred from usage and message text.

### 23.4 Commented-out / Defective Code

| Location | Code | Note |
|---|---|---|
| Line 56 | SCHUAL file declaration | 08032F: per-store user-access file removed; SGM527 checks remain |
| Line 73 | ADDFLG blanked | Dead initialisation; never used again |
| Line 190 | Comment "if SXEASF='N' ... continue" | Stale comment copied from the create module; the code here REFUSES void when the flag is 'N' |
| Line 437 | EXMNT2='0' branch moves SST508 result to EXNER1 | DEFECT: slot 2 contract-teacher name overwrites slot 1 (slot 3 is correct here, unlike SXM639) |

Additional observations: the Cmd02 handler's roll-up/roll-down SXMSDH scans (lines
158-178) cannot be fully proven from staged source: Unable to determine from source
code. Cmd03 runs the SGM527 check before STRNO is resolved by GETREC, so on a fresh
screen the check uses STRNO = 0.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| MENUCTL | Read | Available (CTLSRC; staged _SUBPROGRAMS) |
| SXMSDH | Read + Update | Not found |
| SXMSDD | Read + Update | Not found |
| SXMEAP | Read + Update | Not found |
| SXMESJ | Read + Update | Not found |
| SXMECA | Read | Not found |
| SGMEXM | Read | Not found |
| TBLSTR | Read | Available (staged _SUBPROGRAMS) |
| SXMENR | Read | Not found |
| STCMST | Read | Not found |
| SXMTCH | Read | Not found |
| SCHUSR | Read | Not found |
| TBLFLD | Read | Available (MMSRC) |
| SCHUAL | Commented out | Not found |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM563CL / SXM563 / SXM563FM | This module (staged) |
| SGM580 | Available (SCSRC) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC; staged _SUBPROGRAMS) |
| SGM527 | Available (staged _SUBPROGRAMS) |
| SST508 | Available (staged _SUBPROGRAMS) |
| SXM558 | Not found |
| SXM542 | Not found |

### A.3 Display Files

| File | Record Formats | Availability |
|---|---|---|
| SXM563FM | SCRN1 | This module (staged) |

### A.4 Printer Files

None.

### A.5 Summary

14 database files referenced (13 live + 1 commented-out), 7 external programs called
(2 Not found), 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM563CL.CLP | 31 | 01_SOURCE_FILE\SXM563CL_Void_Exam_Schedule\SXM563CL.CLP |
| SXM563.RPG | 588 | 01_SOURCE_FILE\SXM563CL_Void_Exam_Schedule\SXM563.RPG |
| SXM563FM.DSPF | 135 | 01_SOURCE_FILE\SXM563CL_Void_Exam_Schedule\SXM563FM.DSPF |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source |
| 2.0 | December 2026 | Business View v2; sections 8/9/9A embed BR wiki, user stories, and full ERD |

---

## Appendix D: Program Call Matrix

### D.1 SXM563CL (2 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate | BIBASSRC/SCSRC |
| SXM563 | Screen program | This folder |

### D.2 SXM563 (5 active external calls)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Current date | CTLSRC |
| DAT507 | Date conversion (x4: current date, schedule date, created date, updated date) | _SUBPROGRAMS\DAT507.rpg |
| SGM527 | Authority check (x2: Cmd03, Enter) | _SUBPROGRAMS\SGM527.rpg |
| SXM558 | Cmd02 batch search | Not found |
| SXM542 | Cmd03 view detail (display-only, OPT='2') | Not found |
| SST508 | Name formatting (x6 blocks: 3 slots x 2 branches) | _SUBPROGRAMS\SST508.rpg |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| External programs called (active) | 6 distinct |
| Not-found dependencies | 2 (SXM558, SXM542) |
| Database files updated on Cmd07 | 4 (SXMSDD, SXMEAP, SXMESJ, SXMSDH) |
| Validation messages (declared) | 6 |
| Validation messages (actually shown) | 6 |

---

*End of SXM563 Complete Functional Specification (Business View v2.0)*
*All statements traced to staged source: SXM563CL.CLP, SXM563.RPG, SXM563FM.DSPF*
*Document standard: Business View v2 | December 2026*
# SXM639 -- Examination Schedule Modification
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A.2 and 12.9 of this doc |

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

The Examination Schedule Modification module (S474, program SXM639 under controller
SXM639CL) lets an authorised exam-administration user retrieve one examination schedule
batch by its batch number and review it. The screen is a read-only review front end: the
batch number is the only keyed field; centre, date, studio, exam code/name, start/end
times, tea-break 1/lunch/tea-break 2 windows, batch status, three examiner slots with
names, and the full creation/update audit trail are all resolved from the schedule header
record and the reference masters and displayed. The batch must exist and must be in
status 'S' or modification is refused. Cmd02 opens the schedule batch search (SXM558,
not staged); Cmd07 ("Accept to View Detail") calls SXM640 (not staged) with the batch
number plus five output slots, then redisplays. SXM639 performs no file writes.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM639CL.CLP | 01_SOURCE_FILE\SXM639CL_Examination_Schedule_Modification\SXM639CL.CLP | CL controller (auth + call; PRGNM anomaly 'SXM541') |
| SXM639.RPG | 01_SOURCE_FILE\SXM639CL_Examination_Schedule_Modification\SXM639.RPG | Main screen program (395 lines, OPM RPG III; modified 17 Aug 2003) |
| SXM639FM.DSPF | 01_SOURCE_FILE\SXM639CL_Examination_Schedule_Modification\SXM639FM.DSPF | Display file (single record format SCRN1, 133 lines) |

### 1.2 Scope

In scope: the review screen, the batch retrieval/status rules, and the two external
hand-offs. Out of scope (not staged): SXM558 (batch search), SXM640 (accept to view
detail), and all physical file layouts of the exam masters.

---

## 2. Program Overview

### 2.1 SXM639CL -- CL Controller

Retrieves the IBM i user profile (RTVUSRPRF), calls SGM580 with program type 'SCH',
MINLVL 1, PRGNM 'SXM541' (source anomaly -- not 'SXM639'); if the returned code is not
'OK' the program ends. Otherwise it calls SXM639 passing only the internal user number
(INNBR). MINLVL is hardcoded to 1.

### 2.2 SXM639 -- Examination Schedule Modification RPG

OPM RPG III full-screen program (modified 17 Aug 2003). Parameter interface: INNUMB
(user number; not used further). Structure:

- Initialisation: ES# = 0; ADDFLG blanked (dead); chain MENUCTL; DATE10 + DAT507 for the
  current YMD.
- Display loop (START tag): EXFMT SCRN1; clear error/indicators; route on last key.
- Command handlers: KB (Cmd02, SXM558 batch search plus guarded SXMSDH scans), KG/Cmd07
  (TAG02: CALL SXM640 with ES# + 5 output slots, then GETREC, redisplay).
- Validation: ES# blank -> ERR,1; GETREC chain miss -> ERR,2 + full screen clear;
  SXSSTS <> 'S' -> ERR,3.
- Cmd01: END (SETON LR).
- Subroutines: GETREC (retrieve and resolve all display data from SXMSDH, TBLSTR,
  SGMEXM, SXMENR, STCMST/SXMTCH + SST508, TBLFLD, SCHUSR, DAT507).

### 2.3 SXM639FM -- Display File

Single record format SCRN1 (24x80), title 'Examination Schedule Modification'. All
schedule fields are output-only; the sole input is the Examination Batch# (ES#, row 3
col 31). Displayed: centre + short name, date (DD/MM/YYYY), studio, exam code +
description, start/end times, tea-break 1/lunch/tea-break 2 windows, batch status +
description, three examiner blocks (number/type/name), creation by/date/time and update
by/date/time. Error line at row 20 col 11 (red). Labels: Cmd01 Return, Cmd02 Srch
Schedule Batch, Cmd07 Accept to View Detail (red).

---

## 3. Functional Specification

### 3.1 SXM639CL -- User Authentication and Program Launch

Silent SGM580 gate (type 'SCH', MINLVL 1, PRGNM 'SXM541'); on failure end silently. On
success, call SXM639 with the resolved user number (single parameter).

### 3.2 SXM639 -- Mainline Initialisation

Chain MENUCTL for header/footer; retrieve the current date with century (DATE10) and
convert to YMD (DAT507); zero the batch number.

### 3.3 SXM639 -- SCRN1 Command Key Routing

| Key | Handler | Action |
|---|---|---|
| Cmd01 | KA | End program |
| Cmd02 | KB | Zero ES#; CALL SXM558 (batch search); guarded SXMSDH scans resolve ES# from SXSBCH; redisplay |
| Enter | (inline) | ES# blank -> ERR,1; GETREC; status 'S' check; redisplay |
| Cmd07 | KG -> TAG02 | CALL SXM640 (ES#, RTIME, FRDTE, TODTE, BASE#, ETYPE); GETREC; redisplay |

### 3.4 SXM639 -- Enter Validation and Retrieval

1. ES# = 0 -> ERR,1 "Examination Schedule Batch# cannot be blank !" (indicator 21).
2. GETREC: chain SXMSDH at ES#.
   - Chain miss: clear ALL display fields, ERR,2 "Examination Schedule Batch# not exist,
     please check !", indicator 21, redisplay.
   - Chain hit: resolve for display:
     a. STRNO = SXSSTR; TBLSTR chain -> CTRNAM = STSHRT, else 'Licencee'.
     b. SCHDTE = DAT507(SXSDTE, YMD -> DMY).
     c. STDNO = SXSSTD; EXMNUM = SXEXMN.
     d. SGMEXM chain on EXMNUM -> EXAM = SXMSNM, EXMDSC = SXMNAM; miss -> blanks.
     e. Times/breaks: SSTIME = SXSSTI, SETIME = SXSETI, TB1STM/TB1ETM = SXEB1S/SXEB1E,
        LBSTM/LBETM = SXELCS/SXELCE, TB2STM/TB2ETM = SXEB2S/SXEB2E.
     f. SCHSTS = SXSSTS; TBLFLD chain ('SXSSTS' + SCHSTS) -> STSDSC = TBLDSC.
     g. Examiners 1-3: EN-n = SXEEMn; SXMENR chain -> EXMNn = SXRTNU, EXMNTn = SXETTY;
        type dispatch: '0' -> SXMTCH names via SST508, else STCMST names via SST508;
        misses leave the name blank.
     h. Audit: CREID/CRETIM = SXHCID/SXHCTI, CREDTE = DAT507(SXHCDT); UPDID/UPDTIM =
        SXHUID/SXHUTI, UPDDTE = DAT507(SXHUDT); CRENAM/UPDNAM from SCHUSR chains.
3. SXSSTS <> 'S' -> ERR,3 "Exam Batch is not in 'S' status, modification not allowed !"
   (indicator 21), redisplay.

### 3.5 SXM639 -- Cmd07 Hand-Off

CALL SXM640 with ES#, RTIME(20), FRDTE(80), TODTE(80), BASE#(30), ETYPE(1); then EXSR
GETREC; redisplay. SXM640 internals: Unable to determine from source code (not staged).

---

## 4. Logical Application Structure

```
SXM639CL (CL)
  +-- SGM580            auth gate (PRGNM 'SXM541')
  +-- SXM639 (RPG)
        +-- DATE10 / DAT507                date utilities
        +-- SXM558     Cmd02 batch search  [Not found]
        +-- SXM640     Cmd07 view detail   [Not found]
        +-- SST508     name formatting
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu launch -> SXM639CL -> SGM580 gate -> SXM639.
2. Blank review screen; user keys (or Cmd02-searches) a batch number.
3. Enter retrieves the batch: must exist and be in status 'S'; all display data is
   resolved; Cmd07 opens the detail view via SXM640; Cmd01 exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Examination Schedule Modification] --> B{SGM580 School User check, type SCH, minimum level 1, program name SXM541}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM639: blank review screen]
    D --> E{User action}
    E -- Cmd01 Return --> F[End program]
    E -- Cmd02 search --> G[Call SXM558 batch search, resolve batch number from schedule header] --> D
    E -- Enter --> H{Batch number keyed?}
    H -- no --> I[Batch blank error] --> D
    H -- yes --> J{Batch exists in schedule header?}
    J -- no --> K[Batch not exist error, clear screen] --> D
    J -- yes --> L[Resolve centre, date, studio, exam, times, breaks, status, examiners, audit trail]
    L --> M{Status is S?}
    M -- no --> N[Not in S status error, modification not allowed] --> D
    M -- yes --> O{Cmd07 pressed?}
    O -- no --> D
    O -- yes --> P[Call SXM640 with batch number and output slots]
    P --> Q[Re-run retrieval, redisplay] --> D
```

---

## 6. Decision Logic

### 6.1 Exit vs Retrieve
Cmd01 ends the program. Enter only retrieves/displays; there is no accept path inside
SXM639 itself.

### 6.2 Status Gate
Only batches in status 'S' pass the modification gate; the screen still displays the
retrieved data, but the error is shown and the flow restarts.

### 6.3 Examiner Type Dispatch (Inverted)
Type '0' -> contract teacher master; any other type -> teacher master. (The create
modules use the opposite convention: type '1' = teacher.)

### 6.4 Graceful Degradation
Every master resolution degrades to blanks (centre degrades to the literal 'Licencee')
without error; only the batch existence and status checks produce messages.

---

## 7. State Transitions

| Entity | State | Meaning | Transition in this module |
|---|---|---|---|
| Exam Schedule batch | 'S' | Scheduled/modifiable | The only status accepted for modification review |
| Exam Schedule batch | (other, incl. 'V' void) | Other | Displayed but refused by the status gate |
| Review screen | Blank -> Keyed -> Retrieved | User session | GETREC on every Enter with a keyed batch |

---

## 8. Business Rules

(Embedded in full from SXM639-Business-Rules-Wiki.md)

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
(SXM639CL) retrieves the IBM i user profile and calls SGM580 (program type 'SCH',
minimum access level 1) before launching SXM639. If the check fails, the program ends
silently with no message. NOTE (source anomaly): the controller passes program name
'SXM541' -- not 'SXM639' -- to SGM580 as the PRGNM parameter. The authority record
therefore keys on SXM541; whether this is intentional or a copy leftover cannot be
determined from source code. Fail: the program exits silently and the user returns to the
calling menu.
Source: SXM639CL.CLP lines 13, 20-23.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.
Source: SXM639CL.CLP line 6 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

### BR-003: User Number Passed to the Screen Program

The controller passes the internal user number resolved by SGM580 to SXM639 as its only
parameter. The screen program itself does not appear to use it further (no SGM527
authority check exists in this module).
Source: SXM639CL.CLP line 29; SXM639.RPG lines 29-30.

### BR-004: Examination Batch Number Is Required

On every Enter the Examination Batch# must be keyed (non-zero). Fail: "Examination
Schedule Batch# cannot be blank !".
Source: SXM639.RPG lines 93-97.

### BR-005: Examination Batch Must Exist in the Schedule Header

The batch record is chained in the Exam Schedule Header file (SXMSDH) on the batch
number. If the record does not exist, the screen is cleared and the error "Examination
Schedule Batch# not exist, please check!" is shown.
Source: SXM639.RPG lines 129-130 and 336-386 (GETREC subroutine, chain-miss branch).

### BR-006: Only Batches in Status 'S' May Be Modified

After a successful chain, the schedule status must equal 'S'; otherwise modification is
refused. Fail: "Exam Batch is not in 'S' status, modification not allowed!".
Source: SXM639.RPG lines 101-105.

### BR-007: Retrieved Schedule Data Is Displayed with Name and Date Resolution

When the batch record is found, the module resolves for display: the centre short name
from the School Master (defaulting to the literal 'Licencee' when the school record is
missing); the schedule date from YMD to DD/MM/YYYY (DAT507); the studio number; the exam
code and name from the Exam Master (SGMEXM) keyed by the schedule's exam number (blank
on miss); the start/end times and the tea-break 1, lunch, and tea-break 2 windows; the
batch status character and its description from the Field Lookup table (TBLFLD, keyed by
the literal field name 'SXSSTS' plus the status value); the three examiner slots (real
number and type from the Examiner Master); and the creation/update audit trail (user IDs,
names from the Schedule User file SCHUSR, dates/time converted for display). Missing
master records leave the related display fields blank without error.
Source: SXM639.RPG GETREC subroutine lines 127-334.

### BR-008: Examiner Names Are Resolved by Examiner Type (Inverted Test)

For each examiner slot the Examiner Master's type field decides the name source. HERE
(the display module) the test is inverted compared with the create modules: type '0'
resolves the name from the Contract Teacher Master (SXMTCH) and any other type from the
Teacher Master (STCMST), via SST508 name formatting. Missing master records leave the
name blank. NOTE (source anomaly): in the contract-teacher branch for examiner slot 2 the
formatted name is moved to the slot-1 name field instead of slot 2, and in the
teacher branch for examiner slot 3 no name is moved at all -- so slot 2 can overwrite
slot 1's name and slot 3's teacher name stays blank. These are source-level defects;
the intended behaviour is clearly one name per slot.
Source: SXM639.RPG lines 196-305 (anomalies at lines 247 and 294-302).

### BR-009: Cmd02 (Search Schedule Batch)

Pressing Cmd02 zeroes the batch number and opens the schedule batch search (SXM558, not
staged), which returns a batch number. The program then resolves the batch number from
the Exam Schedule Header file's batch field via guarded sequential scans (a forward
position/read path and a reverse position/read path); when no record is found the batch
number is zeroed or set to its high value. The exact indicator-guarded branch semantics
of these two scans cannot be fully proven from the staged source: Unable to determine
from source code. The screen then redisplays with the resolved batch number.
Source: SXM639.RPG lines 62-89 (Cmd02 handler and the two guarded scan blocks).

### BR-010: Cmd07 (Accept to View Detail) Calls SXM640

Pressing Cmd07 calls SXM640 (not staged) with the batch number and five output slots
(runtime value, from-date, to-date, base number, exam type). After the call the module
re-runs the retrieval (GETREC) and redisplays. What SXM640 does with these parameters
(the "view detail" action) cannot be determined from source code.
Source: SXM639.RPG lines 107-120.

### BR-011: Cmd01 (Return) Exits

Pressing Cmd01 at any point ends the program; the controller then ends.
Source: SXM639.RPG lines 57, 122-123.

### BR-012: No Schedule Data Is Editable and Nothing Is Written

Every schedule field on the screen is output-only; the sole input is the batch number.
SXM639 contains no WRITE/UPDATE/DELETE operation on any file -- the module is a review
front end; any actual modification must happen inside SXM640's downstream flow (not
staged).
Source: SXM639FM.DSPF (all schedule fields typed O); SXM639.RPG (no write operations).

---

## 9. User Stories

(Embedded in full from SXM639-User-Stories.md)

### US-001 | Secure Access to Schedule Review

**As a** School administration user, **I want to** be sure that only authorised staff can
open the schedule modification screen, **so that** schedule data is only exposed to
registered School Users. Priority: P0.

Acceptance criteria: SGM580 gate (type 'SCH', minimum level 1) in the controller; silent
exit on failure. Note: the controller keys authority on program name 'SXM541' (source
anomaly -- intent Unable to determine from source code).

Business Rules Covered: BR-001, BR-002, BR-003.

### US-002 | Look Up an Existing Schedule by Batch Number

**As a** Exam administration user, **I want to** retrieve one examination schedule batch
by its batch number, **so that** I can review its full content on one screen.
Priority: P0.

Acceptance criteria: batch number required (ERR,1); must exist in the schedule header
(ERR,2 with screen clear); must be in status 'S' or modification is refused (ERR,3);
centre/date/studio/exam/times/breaks/status/examiners/audit trail all resolved and
displayed; missing masters leave fields blank without error.

Business Rules Covered: BR-004, BR-005, BR-006, BR-007.

### US-003 | Search the Schedule Batch Register

**As a** Exam administration user, **I want to** pick a batch number from a search screen
instead of remembering it, **so that** I can open the right schedule quickly.
Priority: P1.

Acceptance criteria: Cmd02 opens the schedule batch search (SXM558, not staged); the
returned value resolves against the schedule header's batch field; screen redisplays.

Business Rules Covered: BR-009.

### US-004 | Review Examiner Assignments with Names

**As a** Exam administration user, **I want to** see all three examiner slots with their
type and full name on the review screen, **so that** I can verify who is staffing the
batch. Priority: P1.

Acceptance criteria: examiner real number and type from the Examiner Master; name
formatted via SST508 from the teacher or contract-teacher master by type (type '0' =
contract teacher here); known source defects: slot 2 contract name can overwrite slot 1,
slot 3 teacher name never displayed.

Business Rules Covered: BR-007, BR-008.

### US-005 | View the Audit Trail

**As a** Exam administration user, **I want to** see who created and last updated the
schedule batch, with dates and times, **so that** I can trace its history before making
changes. Priority: P2.

Acceptance criteria: creation user ID/name and date/time and update user ID/name and
date/time resolved from the schedule header audit fields and the Schedule User file;
dates converted to DD/MM/YYYY.

Business Rules Covered: BR-007.

### US-006 | Accept to View Detail / Proceed with Modification

**As a** Exam administration user, **I want to** accept the retrieved batch so the system
opens its detail view, **so that** I can proceed to actually modify it. Priority: P0.
Confidence: Low (SXM640 not staged).

Acceptance criteria: Cmd07 calls SXM640 with the batch number plus five output slots
(runtime, from-date, to-date, base number, exam type); retrieval re-runs and the screen
redisplays. The detail/modification behaviour itself: Unable to determine from source
code (SXM640 not staged). SXM639 itself writes nothing.

Business Rules Covered: BR-010, BR-011, BR-012.

---

## 9A. Embedded ERD (Business View)

(Embedded in full from SXM639-ERD.md)

### 9A.1 Entity Overview

Nine files are live in the SXM639 module. The central entity is the **Exam Schedule
Header** (SXMSDH): the batch record keyed by the Examination Batch#. Every other file is
a read-only reference used to resolve display data (names, descriptions, audit user
names). Two further declarations (XMEAP, XMSDD) are commented out and never accessed.
The module performs no writes.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Header | SXMSDH | SCSRC | Batch number (SXSBCH field) | The batch record retrieved on Enter; also scanned by the Cmd02 helper path |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | Centre short name (default 'Licencee' on miss) |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam code and name resolution |
| Examiner Master | SXMENR | SCSRC | Examiner number | Examiner real number and type per slot |
| Teacher Master | STCMST | SCSRC | Teacher number | Name source for non-'0' examiner types |
| Contract Teacher Master | SXMTCH | SCSRC | Contract teacher number | Name source for '0' examiner types |
| Schedule User | SCHUSR | SCSRC | User ID | Creation/update user names (audit trail) |
| Field Lookup | TBLFLD | MMSRC | Field name + value | Batch status description (keyed 'SXSSTS' + status) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |
| Exam Applications (commented) | XMEAP | -- | -- | Declared as comment only; never accessed |
| Schedule Detail (commented) | XMSDD | -- | -- | Declared as comment only; never accessed |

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
        numeric TeaBreak1Start
        numeric LunchStart
        numeric TeaBreak2Start
        string ScheduleStatus
        numeric Examiner1
        numeric Examiner2
        numeric Examiner3
        numeric CreatedBy
        numeric CreatedTime
        numeric CreatedDate
        numeric UpdatedBy
        numeric UpdatedTime
        numeric UpdatedDate
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
        string ShortName
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamCode
        string ExamName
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
    EXAM_SCHEDULE_HEADER }o--|| SCHOOL_MASTER : "held at centre"
    EXAM_SCHEDULE_HEADER }o--|| EXAM_MASTER : "references exam"
    EXAM_SCHEDULE_HEADER }o--o{ EXAMINER_MASTER : "staffed by examiners"
    EXAM_SCHEDULE_HEADER }o--|| FIELD_LOOKUP : "status described by"
    EXAM_SCHEDULE_HEADER }o--|| SCHEDULE_USER : "created by user"
    EXAM_SCHEDULE_HEADER }o--|| SCHEDULE_USER : "updated by user"
    EXAMINER_MASTER ||--o| TEACHER_MASTER : "non zero type is teacher"
    EXAMINER_MASTER ||--o| CONTRACT_TEACHER_MASTER : "type zero is contract"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_HEADER : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Schedule Header (SXMSDH)

The exam schedule records. Chained on the Examination Batch# (ES#) to retrieve the batch
record; also positioned/scanned for the batch-number resolution after the Cmd02 search.

> **Gap:** the SXMSDH file source is not staged. Full record layout: Unable to determine
> from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | ES# / SXSBCH | Numeric 8,0 (inferred) | Chain key | The keyed Examination Batch#; SXSBCH read back by the Cmd02 scans |
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Chained to the School Master |
| Schedule Date (YMD) | SXSDTE | Numeric 8,0 (inferred) | -- | Converted to DD/MM/YYYY for display |
| Studio Number | SXSSTD | Numeric 3,0 (inferred) | -- | Displayed as-is |
| Exam Number | SXEXMN | Numeric 6,0 (inferred) | -- | Chained to the Exam Master |
| Schedule Start Time | SXSSTI | Numeric 4,0 (inferred) | -- | Display edit '  :  ' |
| Schedule End Time | SXSETI | Numeric 4,0 (inferred) | -- | -- |
| Tea Break 1 Start / End | SXEB1S / SXEB1E | Numeric 4,0 (inferred) | -- | -- |
| Lunch Start / End | SXELCS / SXELCE | Numeric 4,0 (inferred) | -- | -- |
| Tea Break 2 Start / End | SXEB2S / SXEB2E | Numeric 4,0 (inferred) | -- | -- |
| Schedule Status | SXSSTS | Character 1 | -- | Must be 'S' for modification; described via Field Lookup |
| Examiner Slot 1 | SXEEM1 | Numeric 8,0 (inferred) | -- | Chained to the Examiner Master |
| Examiner Slot 2 | SXEEM2 | Numeric 8,0 (inferred) | -- | -- |
| Examiner Slot 3 | SXEEM3 | Numeric 8,0 (inferred) | -- | -- |
| Created By / Time / Date | SXHCID / SXHCTI / SXHCDT | Numeric (inferred) | -- | Audit trail; names from Schedule User |
| Updated By / Time / Date | SXHUID / SXHUTI / SXHUDT | Numeric (inferred) | -- | Audit trail; names from Schedule User |

#### 9A.3.2 School Master (TBLSTR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK | The schedule's school |
| Store Name | STRNAM | Character 30 | -- | Not displayed |
| Short Name | STSHRT | Character 8 | -- | Displayed as the centre name; 'Licencee' fallback |

#### 9A.3.3 Exam Master (SGMEXM)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | chain field | Numeric 6,0 (inferred) | PK (inferred) | From the schedule record |
| Exam Code | SXMSNM | Character (inferred) | -- | Displayed as EXAM |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as EXMDSC |

#### 9A.3.4 Examiner Master (SXMENR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | chain field | Numeric 8,0 (inferred) | PK (inferred) | From the schedule record |
| Examiner Real Number | SXRTNU | Numeric 5,0 (inferred) | -- | Displayed as EXMN1/2/3 |
| Examiner Type | SXETTY | Character 1 | -- | '0' = contract teacher; any other type = teacher (inverted vs create modules) |

#### 9A.3.5 Teacher Master (STCMST) and Contract Teacher Master (SXMTCH)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | chain field | Numeric 5,0 (inferred) | PK (inferred) | Examiner real number chained |
| Family / Given / Other Names | STFNAM / STLNAM / STONAM | Character 12/16/16 | -- | SST508 inputs; result SNAME (40) |
| Contract teacher names | SXFNAM / SXLNAM / SXONAM | Character 12/16/16 | -- | Same pattern for type '0' examiners |

#### 9A.3.6 Schedule User (SCHUSR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User ID | chain field | Character/numeric (inferred) | PK (inferred) | Created-by / updated-by IDs |
| User Name | SCHNAM | Character (inferred) | -- | Displayed as CRENAM / UPDNAM |

#### 9A.3.7 Field Lookup (TBLFLD)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Field Name | FLD1 | Character 6 | PK part (inferred) | Literal 'SXSSTS' |
| Field Value | FLD2 | Character 6 | PK part (inferred) | The status character |
| Field Description | TBLDSC | Character (inferred) | -- | Displayed as STSDSC |

#### 9A.3.8 System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

#### 9A.3.9 Commented-Out Entities: XMEAP, XMSDD

Declared as comments only (lines 11 and 14 of the RPG source). Never accessed. Layouts:
Unable to determine from source code.

### 9A.4 Relationship Descriptions

All relationships are application-enforced, read-only resolutions; no writes.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Header | School Master | SXMSDH -> TBLSTR | Many-to-one, read-only | Confirmed | Centre short name resolved; 'Licencee' fallback on miss. |
| R-002 | Exam Schedule Header | Exam Master | SXMSDH -> SGMEXM | Many-to-one, read-only | Confirmed | Exam code/name resolved on the schedule's exam number. |
| R-003 | Exam Schedule Header | Examiner Master | SXMSDH -> SXMENR | Many-to-many via examiner slots | Confirmed | Each slot's real number and type resolved. |
| R-004 | Examiner Master | Teacher / Contract Teacher Master | SXMENR -> STCMST / SXMTCH | One-to-zero-or-one, read-only | Confirmed | Type '0' = contract teacher; other types = teacher (inverted test). |
| R-005 | Exam Schedule Header | Field Lookup | SXMSDH -> TBLFLD | Many-to-one, read-only | Confirmed | Status description resolved ('SXSSTS' + status value). |
| R-006 | Exam Schedule Header | Schedule User | SXMSDH -> SCHUSR | Many-to-one, read-only (x2) | Confirmed | Created-by and updated-by names resolved. |
| R-007 | System Control | Exam Schedule Header | MENUCTL -> screen | n/a (screen header) | Confirmed | Header/footer text only. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Read-only front end | The sole input is the batch number; every schedule field is output-only; no write operations exist in the program. |
| Status gate | Only batches in status 'S' pass; all others are refused before modification proceeds. |
| Inverted type test | Type '0' = contract teacher here (create modules treat type '1' = teacher). |
| Licencee fallback | A missing school record shows the literal 'Licencee' rather than an error. |
| Audit display | Creation/update IDs, names, dates, and times are all resolved and shown; dates converted via DAT507. |
| No authority check | Unlike the create modules, this module performs no SGM527 per-school check. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1, PRGNM 'SXM541' | Program ends silently, no screen |
| V-002 | SCRN1 | Examination Batch# (every Enter) | Not zero | "Examination Schedule Batch# cannot be blank !" |
| V-003 | SCRN1 | Examination Batch# | Record exists in SXMSDH | "Examination Schedule Batch# not exist, please check!" + full screen clear |
| V-004 | SCRN1 | Schedule status | Equal to 'S' | "Exam Batch is not in 'S' status, modification not allowed!" |

---

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Schedule batch review | Screen transaction | Retrieval and display of one batch by number |
| Retrieval routine (GETREC) | Inline subroutine | Resolves all display data from 8 reference files |
| Batch search helper | External program | SXM558 value picker (not staged) |
| View-detail hand-off | External program call | SXM640 receives the batch on Cmd07 (not staged) |

---

## 12. Database Analysis

### 12.1 SXMSDH (Exam Schedule Header)

Chained on the batch number for retrieval; also positioned/scanned in the Cmd02 path.
Fields touched: SXSBCH, SXSSTR, SXSDTE, SXSSTD, SXEXMN, SXSSTI, SXSETI, SXEB1S/E,
SXELCS/E, SXEB2S/E, SXSSTS, SXEEM1/2/3, SXHCID/CTI/CDT, SXHUID/UTI/UDT. Definition not
staged.

### 12.2 TBLSTR (School Master)

Chained on the school; fields touched: STSHRT. Staged copy:
`01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

### 12.3 SGMEXM (Exam Master)

Chained on the exam number; fields touched: SXMSNM (exam code), SXMNAM (exam name). Note:
this module uses SGMEXM, not the SGMEXML1 code lookup of the create modules. Definition
not staged.

### 12.4 SXMENR / STCMST / SXMTCH (Examiner, Teacher, Contract Teacher Masters)

Examiner chained per slot for real number/type; teacher/contract-teacher chained for name
parts (SST508). Type test inverted vs create modules ('0' = contract). Definitions not
staged.

### 12.5 SCHUSR (Schedule User)

Chained twice (created-by, updated-by); fields touched: SCHNAM. Definition not staged.

### 12.6 TBLFLD (Field Lookup)

Chained with literal 'SXSSTS' + status value; fields touched: TBLDSC. Available in
MMSRC per project dependency rules.

### 12.7 MENUCTL (System Control)

Chained on key 1 for CTLCTR/CTLSCR. Staged copy:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.8 Commented-Out Files

XMEAP and XMSDD are declared as comments only; never accessed.

### 12.9 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(See section 9A.2 for the full mermaid ERD source.)

---

## 13. Data Flow

1. User profile -> SGM580 -> internal user number -> SXM639 parameter (single, unused
   further).
2. Keyed batch number -> SXMSDH chain -> display resolution reading TBLSTR, SGMEXM,
   SXMENR, STCMST/SXMTCH, TBLFLD, SCHUSR.
3. Cmd02: SXM558 search + SXMSDH scans -> batch number.
4. Cmd07: SXM640 hand-off (ES# + 5 outputs) -> GETREC -> redisplay.
5. No file writes anywhere in SXM639.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SXM639FM)

| Screen Field | Row/Col | Type | Notes |
|---|---|---|---|
| Program ID 'SXM639' | 1,2 | Constant | Header |
| System name centred (CTLCTR) | 1,18 | Output | From MENUCTL |
| Title 'Examination Schedule Modification' | 2,18 | Constant | Header |
| Date / Time | 1-2,65 | Output | System date (SCDATE) and clock (TIME) |
| Footer title (CTLSCR) | 21,2 | Output | From MENUCTL, underlined |
| ERROR message | 20,11 | Output 60A | Red error line |
| Examination Batch# (ES#) | 3,31 | Input 8Y 0B | THE ONLY INPUT; turquoise |
| Centre (STRNO) / name (CTRNAME) | 4,31/35 | Output | 'Licencee' fallback |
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
| Command labels | 22 | Constant | Cmd01 Return, Cmd02 Srch Schedule Batch, Cmd07 Accept to View Detail (red) |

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
| SGM580 | SXM639CL | Auth gate (PRGNM 'SXM541') | Available (SCSRC) |
| DATE10 | SXM639 | Current date with century | Available (CTLSRC) |
| DAT507 | SXM639 | Date conversion YMD<->DMY | Available (CTLSRC; staged _SUBPROGRAMS) |
| SXM558 | SXM639 (Cmd02) | Schedule batch search | Not found |
| SXM640 | SXM639 (Cmd07) | Accept to View Detail | Not found |
| SST508 | SXM639 | Name formatting | Available (_SUBPROGRAMS) |

### 16.2 Display Files

| File | Record Formats | Used By |
|---|---|---|
| SXM639FM | SCRN1 | SXM639 |

---

## 17. Error Handling

- All validation errors go to the SCRN1 error line (row 20, col 11, red) via the ERR
  compile-time array (3 entries); indicator 21 highlights the batch field; the screen
  redisplays with the input intact (except on chain miss, where ALL fields are cleared).
- The controller fails silently on an auth failure (no message).
- All 3 declared messages are reachable; none are dead.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 (type 'SCH', MINLVL=1, PRGNM 'SXM541' -- anomaly) from SXM639CL |
| Access level | Hardcoded 1 in SXM639CL |
| Per-school authority | NONE (no SGM527 check in this module) |
| Write authority | None (read-only module) |
| Failure behaviour | Silent exit on auth failure |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SXM639CL controller]
    CLP --> AUTH[SGM580 auth gate, program name SXM541]
    CLP --> RPG[SXM639 screen program]
    RPG --> DT1[DATE10]
    RPG --> DT2[DAT507]
    RPG --> S558[SXM558 batch search - Not found]
    RPG --> S640[SXM640 view detail - Not found]
    RPG --> ST8[SST508 name format]
```

### Hierarchy Table

| Level | Program | Role |
|---|---|---|
| 0 | Menu | Launches SXM639CL |
| 1 | SXM639CL | Auth + call |
| 2 | SXM639 | Screen program |
| 3 | SXM558, SXM640, SST508, DATE10, DAT507 | Callee programs |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SXM639CLC[SXM639CL.CLP] --> SXM639R[SXM639.RPG]
    SXM639R --> SXM639FM[SXM639FM.DSPF]
    SXM639R --> MENUCTL[MENUCTL.pf]
    SXM639R --> SXMSDH[SXMSDH]
    SXM639R --> TBLSTR[TBLSTR.pf]
    SXM639R --> SGMEXM[SGMEXM]
    SXM639R --> SXMENR[SXMENR]
    SXM639R --> STCMST[STCMST]
    SXM639R --> SXMTCH[SXMTCH]
    SXM639R --> SCHUSR[SCHUSR]
    SXM639R --> TBLFLD[TBLFLD]
    SXM639R -.commented.-> XMEAP[XMEAP]
    SXM639R -.commented.-> XMSDD[XMSDD]
```

---

## 21. Logical Architecture

Three layers: (1) CL controller for authentication; (2) OPM RPG III full-screen program
acting as a read-only review front end with one retrieval subroutine (GETREC); (3)
external utility/search/detail programs. The module writes nothing; any modification
lives downstream of SXM640 (not staged).

---

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1_process_flow.jpg | Process flow | Section 5.2 |
| fig2_component_graph.jpg | Component dependency | Section 20 |
| fig3_call_hierarchy.jpg | Call hierarchy | Section 19 |
| fig4_erd.jpg | ERD | Sections 9A.2, 12.9 |

---

## 23. Technical Observations

### 23.1 Code Complexity

The program is compact (~395 lines) but the GETREC retrieval resolves 8 files with
repeated examiner name-resolution blocks (3 nearly identical 40-line blocks). The
examiner blocks contain two copy-paste defects (see 23.4).

### 23.2 Notable Patterns

- Single-input screen: everything is derived from the batch record.
- Graceful degradation: all master lookups blank out on miss; centre falls back to
  'Licencee'.
- Inverted examiner type test vs the create modules.
- TBLFLD used as a generic code-description resolver with a literal field-name key.

### 23.3 Missing Documentation

- SXM558, SXM640 not staged -- search and detail/modification flows undocumented.
- All file layouts not staged.

### 23.4 Commented-out / Defective Code

| Location | Code | Note |
|---|---|---|
| Lines 11, 14 | XMEAP / XMSDD file declarations | Commented out; never accessed |
| Line 34 | ADDFLG blanked | Dead initialisation; never used again |
| Line 247 | EXMNT2='0' branch moves SST508 result to EXNER1 | DEFECT: slot 2 contract-teacher name overwrites slot 1 |
| Lines 294-302 | EXMNT3 teacher branch chains STCMST and calls SST508 but never moves the result | DEFECT: slot 3 teacher name never displayed |

Additional observation: the Cmd02 handler's indicator-guarded SXMSDH scans (lines 69-89)
cannot be fully proven from staged source: Unable to determine from source code.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| MENUCTL | Read | Available (CTLSRC; staged _SUBPROGRAMS) |
| SXMSDH | Read (chain + scan) | Not found |
| TBLSTR | Read | Available (staged _SUBPROGRAMS) |
| SGMEXM | Read | Not found |
| SXMENR | Read | Not found |
| STCMST | Read | Not found |
| SXMTCH | Read | Not found |
| SCHUSR | Read | Not found |
| TBLFLD | Read | Available (MMSRC) |
| XMEAP | Commented out | Not found |
| XMSDD | Commented out | Not found |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM639CL / SXM639 / SXM639FM | This module (staged) |
| SGM580 | Available (SCSRC) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC; staged _SUBPROGRAMS) |
| SST508 | Available (staged _SUBPROGRAMS) |
| SXM558 | Not found |
| SXM640 | Not found |

### A.3 Display Files

| File | Record Formats | Availability |
|---|---|---|
| SXM639FM | SCRN1 | This module (staged) |

### A.4 Printer Files

None.

### A.5 Summary

11 database files referenced (9 live + 2 commented-out), 6 external programs called
(2 Not found), 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM639CL.CLP | 31 | 01_SOURCE_FILE\SXM639CL_Examination_Schedule_Modification\SXM639CL.CLP |
| SXM639.RPG | 395 | 01_SOURCE_FILE\SXM639CL_Examination_Schedule_Modification\SXM639.RPG |
| SXM639FM.DSPF | 133 | 01_SOURCE_FILE\SXM639CL_Examination_Schedule_Modification\SXM639FM.DSPF |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source |
| 2.0 | December 2026 | Business View v2; sections 8/9/9A embed BR wiki, user stories, and full ERD |

---

## Appendix D: Program Call Matrix

### D.1 SXM639CL (2 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate (PRGNM 'SXM541') | BIBASSRC/SCSRC |
| SXM639 | Screen program | This folder |

### D.2 SXM639 (4 active external calls)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Current date | CTLSRC |
| DAT507 | Date conversion (x4: current date, schedule date, created date, updated date) | _SUBPROGRAMS\DAT507.rpg |
| SXM558 | Cmd02 batch search | Not found |
| SXM640 | Cmd07 view detail | Not found |
| SST508 | Name formatting (x6 blocks: 3 slots x 2 branches) | _SUBPROGRAMS\SST508.rpg |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| External programs called (active) | 5 distinct |
| Not-found dependencies | 2 (SXM558, SXM640) |
| Database files (live references) | 9 |
| Validation messages (declared) | 3 |
| Validation messages (actually shown) | 3 |

---

*End of SXM639 Complete Functional Specification (Business View v2.0)*
*All statements traced to staged source: SXM639CL.CLP, SXM639.RPG, SXM639FM.DSPF*
*Document standard: Business View v2 | December 2026*
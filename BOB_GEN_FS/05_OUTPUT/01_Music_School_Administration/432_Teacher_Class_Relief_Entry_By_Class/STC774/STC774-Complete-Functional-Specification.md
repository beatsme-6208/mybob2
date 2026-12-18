# STC774 -- Teacher Class Relief Entry By Class
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Status | Mermaid source in this doc |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | To be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | To be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | To be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | To be rendered separately | Sections 9A and 12.7 |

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

Teacher Class Relief Entry By Class (STC774, "Update Teacher Relief Information by
Group", created 02/10/2014) lets an authorised user take a teacher leave application,
optionally filtered to one class, review the class-day records waiting for relief
update (detail status 'A'), enter a relief teacher, mark the records with 'X', and
proceed. Each selected record is handed to STC724 with the relief teacher, the
pay-deduction flag derived from the record, and the source-screen identifier '2'. The
module reads six database files and writes none.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC774CL.CLP | CL controller -- authentication and launch | 01_SOURCE_FILE\STC774_Teacher_Class_Relief_Entry_By_Class\ |
| STC774.RPG | Main program -- selection + subfile logic | 01_SOURCE_FILE\STC774_Teacher_Class_Relief_Entry_By_Class\ |
| STC774FM.DSPF | Display file -- SCRN0 + subfile (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\STC774_Teacher_Class_Relief_Entry_By_Class\ |

### 1.2 Scope

In scope: authentication, user-number mapping, application/class validation, subfile
load with school access filtering, relief teacher validation, selection handling,
handoff to STC724. Out of scope (not staged): STC720, STC724 -- "Unable to determine
from source code."

---

## 2. Program Overview

### 2.1 STC774CL -- CL Controller

Same pattern as sibling modules: variables including &PRGNM = 'STC774', &MINLVL = 1;
RTVUSRPRF; CALL SGM580 ('SCH', user, min level 1, teacher-number variable, user level,
'STC774', cancel code, school number, special level); silent exit if not 'OK'; then
CALL STC774 with no parameters.

### 2.2 STC774 -- Teacher Class Relief Entry By Class RPG

Fixed-format RPG with two display loops (SCRN0 selection, SCRN1 subfile overlay) and
three subroutines (NEWOPT -- clear/reload subfile; LDSFLE -- load one page; RTRNAM --
format teacher name via SST508). Files: STC774FM (WORKSTN), MENUCTL, MENUPRF, STCAPL,
STCRELL5, STCMST, STCLVT. Two-page subfile (SFLSIZ 13 / SFLPAG 12) with roll keys and
a CHANGE(02) trigger on field modification.

### 2.3 STC774FM -- Display File

- **SCRN0:** title 'Teacher Class Relief Entry By Class'; Leave Application# input
  (MAPP#), Class# input with "(Blank for all classes)" hint; red ERROR field; Cmd01/02/07
  hints; system date/time.
- **SCRN1 (SFLCTL):** subfile control -- header lines (application number, Teacher On
  Leave number + name, Leave Type code + description), Relief Teacher input (WCRTC#,
  highlighted when required), Class# echo, column headers, subfile control indicators
  (50 clear, 51 display, 55 end-of-file).
- **SCRN2 (detail):** Sel, Class, Course unit (8A), School/branch, Affected date, Day,
  Start/End time, Hours, Std#, Created date, Record status; hidden carry fields
  (course unit hidden, lesson date hidden, status hidden, sequence hidden, deduct-pay
  and relief-pay flags hidden).
- **SCRN3:** footer overlay -- error line, "X = SelectClassToUpdateRelief",
  "Cmd 07 = Proceed", "Roll Keys to Page".

---

## 3. Functional Specification

### 3.1 STC774CL -- Authentication

SGM580 gate; silent exit on failure; no parameters passed to the RPG.

### 3.2 STC774 -- Initialisation

Chain MENUCTL; build the display date (DAT508/DAT507); chain MENUPRF by job user name
to get the internal user number (0 if not found); set the pay-flag default 'Y'.

### 3.3 STC774 -- Selection Screen (SCRN0)

- Cmd01 exits.
- Cmd02 calls STC720 (search) with the application number field; a returned number
  replaces the field; zero result redisplays.
- Validation (Cmd07 or after search): number not blank (ERR 01), exists in STCAPL
  (ERR 02), not VOIDED (ERR 04).
- If Class# filled: chain STCRELL5 on application + class (ERR 09 if absent), then scan
  the class's records for at least one with status 'A' (ERR 03 if none).
- Cmd07 proceeds: load header (teacher on leave number + name via STCMST/SST508; leave
  type + description via STCLVT), then open the subfile.

### 3.4 STC774 -- Subfile Load (NEWOPT / LDSFLE)

Clear the subfile; positioned-read STCRELL5 within the application; skip rows whose
status is not 'A'; skip rows whose class differs from an entered Class#; call SGM527
(user number, school/branch) and skip rows not authorised (flag not 'Y'); map fields to
the row, converting affected and creation dates YMD -> DMY; set record status text
"ToBeR"; pre-select 'X' rows matching an entered class; write the page (12 rows) and
repeat on roll keys.

### 3.5 STC774 -- Subfile Interaction

- Cmd01 returns to SCRN0.
- CHANGE(02) (field changed + Enter) reloads the subfile (NEWOPT).
- Enter with no change: invalid selection values (not blank/'X') are reset; zero 'X'
  rows show ERR 08; otherwise redisplay.
- Cmd07 (Proceed): validate the relief teacher (not blank ERR 05; exists ERR 06; quit
  date zero or future, else ERR 07); re-check the class filter chain (ERR 09/03 as on
  SCRN0, errors on the subfile screen); require at least one 'X' (ERR 08); then for
  each 'X' row call STC724 (see 3.6) and reload the subfile.

### 3.6 STC774 -- Relief Update Handoff

Per selected row: pay flag = 'N' if the row's deduct-pay flag is 'Y', else 'Y'; call
STC724 with internal user number, application number, detail sequence, relief teacher
number, pay flag, and '2'. STC724 internals: Unable to determine from source code.

---

## 4. Logical Application Structure

| Component | Responsibility |
|---|---|
| STC774CL | Authentication gate |
| STC774 | Selection + subfile control; validation; dispatch to STC724 |
| STC720 (not staged) | Application search |
| STC724 (not staged) | Relief update per selected record |
| SGM527 | School access check per row |
| SST508 | Teacher name formatting |
| DAT507 / DAT508 | Date utilities |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user passes the SGM580 gate and picks an application (search or type), optionally
one class. Cmd07 validates everything and opens the subfile of pending class records
(status 'A'), filtered by school authority. The user enters a relief teacher, marks
rows 'X', and presses Cmd07 to proceed: each selected row is passed to STC724, and the
list reloads.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open module SCRN0] --> B{Cmd01 Return}
    B -->|yes| Z[End program]
    B -->|no| C{Cmd02 Search Leave Application}
    C -->|yes| D[Call STC720 search]
    D --> E{Number returned}
    E -->|zero| A
    E -->|returned| F[Validate application and optional class]
    C -->|no| F
    F --> G{Application valid and class ok}
    G -->|no| H[Red message on SCRN0]
    H --> A
    G -->|Enter only| A
    G -->|Cmd07 Accept| I[Load header teacher on leave and leave type]
    I --> J[Open subfile screen with status A rows filtered by school access]
    J --> K{User action on subfile}
    K -->|Cmd01| A
    K -->|change field and Enter| L[Reload subfile]
    L --> J
    K -->|Enter with selection pending| M[Reset invalid selection values]
    M --> J
    K -->|Cmd07 Proceed| N{Relief teacher valid and at least one X selected}
    N -->|no| O[Red message on subfile screen]
    O --> J
    N -->|yes| P[Call STC724 per selected row with user, application, sequence, relief teacher, pay flag, source 2]
    P --> Q[Reload subfile]
    Q --> J
```

---

## 6. Decision Logic

### 6.1 Screen Routing

SCRN0: Cmd01 exit; Cmd02 search; validation shared; only Cmd07 opens the subfile.
SCRN1: Cmd01 back; CHANGE(02) reload; Cmd07 proceed after full validation.

### 6.2 Class Filter

Blank class = all classes. Filled class = chain must hit (ERR 09) and at least one
status-'A' row must exist in that class group (ERR 03).

### 6.3 Pay-Deduction Flag Inversion

Row deduct-pay 'Y' -> flag 'N' to STC724; otherwise flag 'Y'. Semantic meaning inside
STC724: Unable to determine from source code.

### 6.4 Teacher Activity

Quit date (STQDAT) zero or greater than today = active; less than or equal to today
(and not zero) = ERR 07.

---

## 7. State Transitions

STC774 changes no records. Detail relief status 'A' (waiting for relief update) is the
only visible state; post-update transitions are performed by STC724 and are Unable to
determine from source code.

---

## 8. Business Rules

### BR-001: School User Authentication Required

SGM580 check ('SCH', min level 1, 'STC774') in the CLP; silent exit on failure. The
job user is mapped to an internal user number via MENUPRF (0 if not found).
Source: STC774CL.CLP lines 20-29; STC774.RPG lines 69-71.

### BR-002: Leave Application Number Cannot Be Blank

Zero/blank on Cmd07 -> ERR 01 "Leave Application# must not be BLANK."
Source: STC774.RPG lines 108-112; message line 430.

### BR-003: Leave Application Must Exist and Must Not Be VOIDED

ERR 02 (missing) / ERR 04 (status 'V'); the chain re-runs on the searched number too.
Source: STC774.RPG lines 87-126; message lines 431, 433.

### BR-004: Class Filter Is Optional But Validated

Filled class must exist in the batch (ERR 09) and have at least one status-'A' record
(ERR 03).
Source: STC774.RPG lines 130-152; message lines 432, 438.

### BR-005: Only Detail Records With Status 'A' Are Shown

Subfile loader and class-filter scan skip non-'A' rows; loaded rows display "ToBeR".
Source: STC774.RPG lines 143-148, 337-339, 395-396.

### BR-006: Per-School Access Filtering

SGM527(user number, school/branch) flag must be 'Y' or the row is hidden.
Source: STC774.RPG lines 346-354.

### BR-007: Relief Teacher Must Be a Valid, Still-Active Teacher

ERR 05 blank / ERR 06 unknown / ERR 07 quit date not in the future; formatted name via
SST508.
Source: STC774.RPG lines 189-213; message lines 434-436.

### BR-008: At Least One Record Must Be Selected With 'X'

Invalid selection values reset to blank; zero 'X' -> ERR 08.
Source: STC774.RPG lines 259-277; message line 437.

### BR-009: Proceed Delegates the Relief Update to STC724

Per 'X' row: STC724(user, application, sequence, relief teacher, pay flag, '2'); then
subfile reload.
Source: STC774.RPG lines 281-304.

### BR-010: Rows Matching an Entered Class Are Pre-Selected

Class-matching rows load with selection 'X'.
Source: STC774.RPG lines 398-404.

### BR-011: Dates Stored as YYYYMMDD Numeric, Displayed as DD/MM/YYYY

DAT507 conversions for affected and creation dates.
Source: STC774.RPG lines 366-390.

### BR-012: Leave Type Description Comes from the Leave Type Master

Application leave type chained to STCLVT description (07/09/18 change).
Source: STC774.RPG lines 170-173.

---

## 9. User Stories

### US-001 | Secure Access to Teacher Class Relief Entry By Class

**As a** school administration user **I want to** open the module only with a valid
School User account and see only schools I am authorised for **So that** relief
assignment stays within my authority scope.

Acceptance criteria: SGM580 gate with silent exit; MENUPRF user-number mapping; per-row
SGM527 filtering.
Source: STC774CL.CLP lines 20-29; STC774.RPG lines 69-71, 346-354.

### US-002 | Select the Leave Application and Optional Class

**As a** school administration user **I want to** pick an application (search or type)
and optionally one class **So that** I can work on the right application.

Acceptance criteria: Cmd02 search via STC720; validation chain ERR 01/02/04; class
chain ERR 09/03; Cmd07 opens the subfile.
Source: STC774.RPG lines 84-158.

### US-003 | Review the Class Records Waiting for Relief Update

**As a** school administration user **I want to** see the pending class records with
application context **So that** I can decide which classes need coverage.

Acceptance criteria: header shows application, teacher on leave (+name), leave type
(+description); subfile shows status-'A' rows only, 12/page, roll keys; columns as per
screen; unauthorised schools hidden; entered class pre-selects its rows; Cmd01 returns.
Source: STC774.RPG lines 161-173, 313-416; STC774FM.DSPF.

### US-004 | Enter the Relief Teacher and Select Records

**As a** school administration user **I want to** type a relief teacher and mark rows
'X' **So that** the system knows who replaces whom.

Acceptance criteria: ERR 05/06/07 validation; name display; invalid selections reset;
ERR 08 when nothing selected.
Source: STC774.RPG lines 189-213, 259-277.

### US-005 | Proceed the Selection to the Relief Update

**As a** school administration user **I want to** press Cmd07 to apply the relief
**So that** selected records are updated for the relief teacher.

Acceptance criteria: one STC724 call per 'X' row with user, application, sequence,
relief teacher, pay flag, '2'; subfile reload; STC724 internals Unable to determine
from source code.
Source: STC774.RPG lines 281-304.

---

## 9A. Embedded ERD (Business View)

> **Module:** Teacher Class Relief Entry By Class (STC774CL / STC774)
> **Physical Files:** STCAPL, STCREL (via STCRELL5), STCMST, STCLVT, MENUPRF, MENUCTL
> Full standalone copy: STC774-ERD.md

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Leave Application | STCAPL | SCSRC | Application Number | Validate existence / not VOIDED; header teacher + leave type |
| Leave Application Detail | STCREL (via STCRELL5) | SCSRC | Application Number + Class (chain) | Subfile rows with relief status 'A'; selection handed to STC724 |
| Teacher Master | STCMST | SCSRC | Teacher Number | Relief teacher validation and name |
| Leave Type | STCLVT | SCSRC | Leave Type code | Leave type description |
| User Profile | MENUPRF | SCSRC | User name | Internal user number |
| System Control | MENUCTL | CTLSRC | (chained) | Screen control text |

### 9A.2 Figure 4 -- Core Structure: Relief Selection by Class

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        numeric ApplicationNumber PK
        numeric TeacherNumber
        string LeaveType
        string Status
    }
    LEAVE_APPLICATION_DETAIL {
        numeric ApplicationNumber PKFK
        numeric Sequence PK
        numeric ClassNumber
        numeric CourseUnitNumber
        numeric SchoolBranchNumber
        numeric LessonDate
        string DayOfWeek
        numeric StartTime
        numeric EndTime
        numeric ClassHours
        numeric StudentCount
        numeric CreationDate
        string ReliefStatus
        string DeductPayFlag
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string NameParts
        numeric QuitDate
    }
    LEAVE_TYPE {
        string LeaveTypeCode PK
        string Description
    }
    USER_PROFILE {
        string UserName PK
        numeric UserNumber
    }
    SYSTEM_CONTROL {
        string ScreenTitle
        string ControlText
    }
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER_MASTER ||--o{ LEAVE_APPLICATION : "teacher on leave"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    TEACHER_MASTER ||--o{ LEAVE_APPLICATION_DETAIL : "assigned as relief by"
    USER_PROFILE ||--o{ LEAVE_APPLICATION_DETAIL : "access filtered by school"
    SYSTEM_CONTROL ||--o{ LEAVE_APPLICATION : "screen control text for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Leave Application (STCAPL)

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| Application Number | SAPPNO | Numeric 8,0 | Key; chained for validation |
| Teacher Number | SAPTC# | Numeric 5,0 | Teacher on leave (header) |
| Leave Type | SAPLVT | Character 2 | Chained to the Leave Type master |
| Status | SAPSTS | Character 1 | 'V' = VOIDED blocks the module |

Complete layout: Unable to determine from source code (definition not staged).

#### 9A.3.2 Leave Application Detail (STCREL, via STCRELL5)

| Field | Physical Field | Type (inferred) | Business meaning |
|---|---|---|---|
| Application Number | SCAPP# | Numeric 8,0 | Key part 1 |
| Sequence | SCASEQ | Numeric 3,0 | Key part 2; passed to STC724 |
| Class Number | SCCLS# | Numeric 8,0 | Class filter key |
| Course Unit Number | SCCC S# | Numeric 6,0 | Course of the class |
| Course Name | SCCRSC | Character 8 | Row display |
| School / Branch Number | SCCSTR | Numeric 3,0 | Authority check + display |
| Lesson Date | SCLADT | Numeric 8,0 | Affected date (YMD -> DMY) |
| Day of Week | SCCDAY | Character 1 | Row display |
| Start / End Time | SCCSTI / SCCETI | Numeric 4,0 | Lesson times |
| Class Hours | SCCHR# | Numeric 4,2 | Row display |
| Student Count | SCSTDN | Numeric 2,0 | Row display |
| Creation Date | SCPCDT | Numeric 8,0 | "Created" column |
| Relief Status | SCRSTS | Character 1 | 'A' = waiting for relief update |
| Deduct Pay Flag | SCDEPY | Character 1 | Drives STC724 pay flag |
| Relief Pay Flag | SCRPAY | Character 1 | Carried on the row (hidden) |

Complete layout: Unable to determine from source code (definitions not staged).

#### 9A.3.3 Teacher Master (STCMST)

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | Key; relief teacher validation |
| Name parts | STFNAM / STLNAM / STONAM | Character | SST508 name formatting input |
| Quit Date | STQDAT | Numeric 8,0 | Active check |

Complete layout: Unable to determine from source code (definition not staged).

#### 9A.3.4 Leave Type (STCLVT)

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| Leave Type code | (key) | Character 2 | Chained from application |
| Description | SLVDSC | Character 35 | Shown beside the code |

Definition staged: 01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf.

#### 9A.3.5 User Profile (MENUPRF)

| Field | Physical Field | Type | Business meaning |
|---|---|---|---|
| User name | (key) | Character 10 | Signed-on user |
| User Number | MENUSR | Numeric 5,0 | Internal user number |

Definition staged: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

#### 9A.3.6 System Control (MENUCTL)

| Field | Physical Field | Business meaning |
|---|---|---|
| Control (header) | CTLCTR | Screen header/control line |
| Control (footer) | CTLSCR | Screen footer line |

### 9A.4 Relationship Descriptions

| # | Relationship | Files | Cardinality | Evidence |
|---|---|---|---|---|
| R-001 | Leave Application -> Detail | STCAPL -> STCREL | One-to-many | Detail keyed by application + sequence/class |
| R-002 | Teacher -> Leave Application | STCMST -> STCAPL | One-to-many | Application carries teacher on leave |
| R-003 | Leave Type -> Leave Application | STCLVT -> STCAPL | Many-to-one | Type chained to description |
| R-004 | Teacher (relief) -> Detail | STCMST -> STCREL (via STC724) | One-to-many (future) | Relief teacher passed per selected row |
| R-005 | User Profile -> Detail visibility | MENUPRF -> STCREL | Filter | SGM527 per row school |

### 9A.5 Key Design Notes

- STCRELL5 supports chain on application + class and positioned reads within an
  application.
- Only status-'A' rows visible; status rendered "ToBeR".
- Module is read-only; writes delegated to STC724.
- School authority enforced per row at load time.

### 9A.6 Known Gaps and Migration Notes

- STCREL/STCRELL5, STCAPL, STCMST definitions not staged; STC720/STC724 not staged.
- MENUPRF and STCLVT staged in _SUBPROGRAMS.

---

## 10. Validation Rules

| # | Screen | Trigger | Condition | On Failure |
|---|---|---|---|---|
| V-001 | SCRN0 | Cmd07 | Application not blank | ERR 01 |
| V-002 | SCRN0 | Cmd07 / after search | Application exists | ERR 02 |
| V-003 | SCRN0 | Cmd07 / after search | Status not 'V' | ERR 04 |
| V-004 | SCRN0 | Class filled | Class exists in batch | ERR 09 |
| V-005 | SCRN0 | Class filled | >= 1 status-'A' row in class | ERR 03 |
| V-006 | SCRN1 | Cmd07 Proceed | Relief teacher not blank | ERR 05 |
| V-007 | SCRN1 | Cmd07 Proceed | Relief teacher exists | ERR 06 |
| V-008 | SCRN1 | Cmd07 Proceed | Quit date zero or future | ERR 07 |
| V-009 | SCRN1 | Cmd07 Proceed | >= 1 row 'X' | ERR 08 |

---

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Leave Application number (MAPP#) | Screen field | Selection key |
| Class filter (WCCLS#) | Screen field | Optional single-class scope |
| Relief Teacher (WCRTC#) | Screen field | Replacement teacher |
| Selection flag (SEL) | Subfile field | 'X' marks rows to update |
| Pay-deduction flag (GOTLVL) | Derived | Inverted from row's deduct-pay flag |
| Internal user number (INUSR#) | Derived from MENUPRF | Passed to SGM527 / STC724 |

---

## 12. Database Analysis

### 12.1 STCAPL -- Leave Application

Chain by application number; status check; header fields (teacher, leave type). Read-only.

### 12.2 STCREL / STCRELL5 -- Leave Application Detail

Chain on application + class; SETLL/READE positioned reads within the application;
status-'A' filter; fields mapped to the subfile. Read-only here.

### 12.3 STCMST -- Teacher Master

Chain by teacher number for relief teacher validation (existence + quit-date activity)
and name parts for SST508.

### 12.4 STCLVT -- Leave Type

Chain by leave type code for the description (definition staged in _SUBPROGRAMS).

### 12.5 MENUPRF -- User Profile

Chain by job user name for the internal user number (definition staged in _SUBPROGRAMS).

### 12.6 MENUCTL -- System Control

Chain at start-up for screen control text.

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        numeric ApplicationNumber PK
        numeric TeacherNumber
        string LeaveType
        string Status
    }
    LEAVE_APPLICATION_DETAIL {
        numeric ApplicationNumber PKFK
        numeric Sequence PK
        numeric ClassNumber
        numeric CourseUnitNumber
        numeric SchoolBranchNumber
        numeric LessonDate
        string DayOfWeek
        numeric StartTime
        numeric EndTime
        numeric ClassHours
        numeric StudentCount
        numeric CreationDate
        string ReliefStatus
        string DeductPayFlag
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string NameParts
        numeric QuitDate
    }
    LEAVE_TYPE {
        string LeaveTypeCode PK
        string Description
    }
    USER_PROFILE {
        string UserName PK
        numeric UserNumber
    }
    SYSTEM_CONTROL {
        string ScreenTitle
        string ControlText
    }
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER_MASTER ||--o{ LEAVE_APPLICATION : "teacher on leave"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    TEACHER_MASTER ||--o{ LEAVE_APPLICATION_DETAIL : "assigned as relief by"
    USER_PROFILE ||--o{ LEAVE_APPLICATION_DETAIL : "access filtered by school"
    SYSTEM_CONTROL ||--o{ LEAVE_APPLICATION : "screen control text for"
```

---

## 13. Data Flow

User profile -> MENUPRF -> internal user number -> SGM527 / STC724. Application number
(+ optional class) -> STCAPL validation -> STCRELL5 row load -> subfile. Relief teacher
+ selections -> STC724 per row. Header context: STCAPL -> STCMST (name via SST508),
STCAPL -> STCLVT (description). Dates via DAT507. No writes.

---

## 14. User Interface Analysis

### 14.1 SCRN0 -- Selection (STC774FM, record format: SCRN0)

| Area | Field | Business description |
|---|---|---|
| Line 1-2 | Titles | 'STC774-1' / 'Teacher Class Relief Entry By Class' |
| Line 1, col 71 | SCDATE | System date |
| Line 8 | MAPP# | Leave Application number input |
| Line 10 | WCCLS# | Class number input, "(Blank for all classes)" |
| Line 19 | ERROR | Red error area |
| Line 22 | Hints | Cmd01 = Return, Cmd 02 = Search Leave Application, Cmd 07 = Accept |

### 14.2 SCRN1/SCRN2/SCRN3 -- Subfile Screen

| Area | Field | Business description |
|---|---|---|
| Header line 3 | MAPP# | Leave Application number (read-only) |
| Header line 3 | WAPLVT / WAPLVD | Leave type code + description |
| Header line 4 | WCMTC# / WCMTCM | Teacher on leave number + name |
| Header line 5 | WCRTC# / WCRTCM | Relief teacher input + name (required highlight) |
| Header line 6 | WCCLS# | Class filter echo |
| Subfile row | SEL | 'X' selection column |
| Subfile row | YCCLS# / YCCRSC / YCCSTR | Class, course unit, school/branch |
| Subfile row | VCLADT / YCCDAY / YCCSTI / YCCETI / YCCHR# / YCSTDN | Affected date, day, times, hours, student count |
| Subfile row | YCPCDT / RECSTS | Created date, record status ("ToBeR") |
| Footer | Hints | "X = SelectClassToUpdateRelief", "Cmd 07 = Proceed", "Roll Keys to Page" |

Subfile: size 13 / page 12, roll keys (03), CHANGE(02) on modification, clear indicator
50, display indicator 51.

---

## 15. Reports

No reports are produced by this module.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose |
|---|---|---|---|
| STC774CL | SGM580 | 'SCH', user, 1, teacher no., user level, 'STC774', cancel code, school no., special level | Authority check |
| STC774 | STC720 | application number (in/out) | Search |
| STC774 | STC724 | user no., application no., sequence, relief teacher no., pay flag, '2' | Relief update per selected row |
| STC774 | SGM527 | user no., school no., status flag out | School access check |
| STC774 | SST508 | first/last/other name parts, formatted name out (44) | Name formatting |
| STC774 | DAT508 / DAT507 | date fields | Date utilities |

### 16.2 Display Files

STC774FM -- record formats SCRN0, SCRN1 (SFLCTL), SCRN2 (detail), SCRN3 (footer).

---

## 17. Error Handling

Error routine 1 (positions 10-70). Errors move message-table rows into the red ERROR
field and set indicators 21/22 (SCRN0), 25/26 (SCRN1 validation), then redisplay. All
nine messages are reachable.

---

## 18. Security

Layer 1: SGM580 School User check (silent exit). Layer 2: per-row SGM527 school access
check at subfile load. Internal user number from MENUPRF (defaults to 0). No additional
object authority checks in the staged sources.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Calling menu] --> CLP[STC774CL]
    CLP --> AUTH[SGM580 authority check]
    CLP --> RPG[STC774]
    RPG --> D508[DAT508 date]
    RPG --> D507[DAT507 date convert]
    RPG --> S720[STC720 search - not staged]
    RPG --> S724[STC724 relief update - not staged]
    RPG --> G527[SGM527 school access]
    RPG --> SST508[SST508 name format]
```

| Level | Program | Role |
|---|---|---|
| 0 | STC774CL | Controller |
| 1 | STC774 | Selection + subfile |
| 2 | STC720, STC724, SGM527, SST508, DAT507, DAT508 | Search, update, access, names, dates |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[STC774CL] --> RPG[STC774]
    RPG --> DSPF[STC774FM screens]
    RPG --> PL[STCAPL application]
    RPG --> RL[STCRELL5 detail logical]
    RPG --> TM[STCMST teacher master]
    RPG --> LV[STCLVT leave type]
    RPG --> UP[MENUPRF user profile]
    RPG --> MC[MENUCTL system control]
    RPG --> P720[STC720]
    RPG --> P724[STC724]
    RPG --> G527[SGM527]
    RPG --> N8[SST508]
    CLP --> S580[SGM580]
```

---

## 21. Logical Architecture

Two-screen transaction: CL gate -> selection screen (validate) -> subfile screen
(validate, select, dispatch). All persistence read-only; single write path via STC724.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.7 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Moderate: ~428 lines, two display loops, subfile paging, three subroutines. The
duplicated class-validation block (SCRN0 lines 130-152 and SCRN1 lines 217-239) is the
main copy-paste risk.

### 23.2 Notable Patterns

- ERR message table referenced as ERR,n.
- Subfile control indicators: 50 = clear, 51 = has-rows display, 55 = end-of-file.
- CHANGE(02) reload trigger distinguishes "search field changed" from plain Enter.
- Pay-flag inversion when calling STC724.

### 23.3 Missing Documentation

- STC720, STC724, STCREL/STCRELL5, STCAPL, STCMST sources not staged.
- Menu option number not confirmed from source code.

### 23.4 Commented-out / Removed Code

- Lines 54/56: `***` separator comment lines only (no removed code blocks found).
- The program header records a 07/09/18 change adding the leave type table lookup
  (STCLVT) -- the F-spec line carries the change marker.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Availability |
|---|---|---|
| STCAPL | PF | Available (SCSRC library reference; definition not staged locally) |
| STCREL / STCRELL5 | PF / LF | Available (SCSRC library reference; definitions not staged locally) |
| STCMST | PF | Available (SCSRC library reference; definition not staged locally) |
| STCLVT | PF | Available (staged in _SUBPROGRAMS) |
| MENUPRF | PF | Available (staged in _SUBPROGRAMS) |
| MENUCTL | PF | Available (CTLSRC) |

### A.2 Programs

| Program | Availability |
|---|---|
| STC774 / STC774CL | Available (staged) |
| SGM580 | Available (SCSRC) |
| STC720 | Not found |
| STC724 | Not found |
| SGM527 | Available (staged in _SUBPROGRAMS) |
| SST508 | Available (staged in _SUBPROGRAMS) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC774FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

6 physical files read, 1 display file (4 record formats), 7 external programs called,
2 not found (STC720, STC724).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Role | Staged Path |
|---|---|---|
| STC774CL.CLP | Controller | 01_SOURCE_FILE\STC774_Teacher_Class_Relief_Entry_By_Class\STC774CL.CLP |
| STC774.RPG | Main program | 01_SOURCE_FILE\STC774_Teacher_Class_Relief_Entry_By_Class\STC774.RPG |
| STC774FM.DSPF | Display file | 01_SOURCE_FILE\STC774_Teacher_Class_Relief_Entry_By_Class\STC774FM.DSPF |

Full text in the staged source folder above; not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 standard, S401-S450 batch instructions, section 9A embedded ERD added |

---

## Appendix D: Program Call Matrix

### D.1 STC774CL (1 called program)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Authority check | BIBASSRC/SCSRC (Available) |
| STC774 | Launch | Staged in this folder |

### D.2 STC774 (6 distinct callees)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Century-inclusive date | _SUBPROGRAMS |
| DAT507 | Date conversion | CTLSRC |
| STC720 | Application search | Not found |
| STC724 | Relief update | Not found |
| SGM527 | School access check | _SUBPROGRAMS |
| SST508 | Name formatting | _SUBPROGRAMS |

### D.3 Summary Statistics

9 program objects referenced (2 own + 7 distinct callees); 2 callees not found.
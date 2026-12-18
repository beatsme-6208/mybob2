# STC741 -- Void Teacher Leave Application
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Status | Mermaid source |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 12.8 |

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

STC741CL/STC741 is the Void Teacher Leave Application module -- a
SINGLE-PROGRAM module: the controller STC741CL only authenticates the user
(SGM580, group "SCH", minimum level 1, program 'STC741') and calls STC741
with the user number. STC741 itself loads the leave application, runs the
void preconditions, and performs all void writes directly. There is no chain
and no session working files.

The staged program:

1. displays "Void Teacher Leave Applicatio-n" (the title wraps across screen
   rows 2-3);
2. the user enters or searches (Cmd 02 -> STC720) the Leave Application
   number; the screen loads the application's teacher (name via SST508 from
   STCMST), leave type + description (STCLVT since the 07098 amendment),
   period, remarks, and creation stamps (creator name resolved from SCHUSR);
3. gates: the application must exist (ERR,02), must not already be voided
   (ERR,04), the teacher must have a leave entitlement (STCETL) record whose
   period covers the leave START year-month (ERR,06, 08124 amendment), and
   ALL detail records (STCREL) must still be in 'Waiting' status (ERR,03);
4. on Cmd 07 (all gates passed) it voids the application: header status 'V'
   with cancel user/date/time stamps; every detail row status 'V' with
   pay-relief status 'V' (270121 amendment) and update + void user/date/time
   stamps (040914 amendment); and the covering entitlement record's Pending
   hours reduced by the application hours (SAPTHR), floored at zero, with
   update stamps;
5. Cmd 01 ends the module; no writes happen outside the Cmd 07 path.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC741CL | CLP | 31 | BIBASSRC/SCSRC | Controller -- auth + single call to STC741 |
| STC741 | RPG OPM | 345 | BIBASSRC/SCSRC | Load, validate, and void the application (all writes) |
| STC741FM | DDS DSPF | 87 | BIBASSRC/SCSRC | Display file (single format SCRN1) |

### 1.2 Scope

This document covers the staged members of the STC741 family and catalogues
the call tree, including the not-staged externals (STC720 search, STC742
detail view). Their internal behaviour is out of scope by necessity and
flagged in Known Gaps.

---

## 2. Program Overview

### 2.1 STC741CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC741CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 31 |
| Purpose | Authenticate; call STC741 with the user number; end |
| Entry Parameters | None (user profile via RTVUSRPRF) |
| External Calls | SGM580, STC741 |
| Auth Check | SGM580 with MINLVL=1, PRGNM='STC741'; if CANCOD not 'OK', GOTO END |
| Working Files | None -- no MBRGET/ADDMBR/OVRDBF statements |

The controller is minimal: RTVUSRPRF -> SGM580 -> CALL STC741 PARM(&INNBR)
-> END. All business logic lives in STC741.

### 2.2 STC741 -- Main RPG Program

| Attribute | Value |
|---|---|
| Program Name | STC741 |
| Program Type | OPM RPG (fixed format) |
| Library | BIBASSRC/SCSRC |
| Lines | 345 |
| Purpose | Load/validate the leave application; perform the void writes |
| Entry Parameters | INNUMB (5,0 acting-user number) -- the only parameter |
| Subroutines | None |
| Files Accessed | STC741FM (WS); MENUCTL, STCLVT (07098), STCMST, SCHUSR -- input; STCAPL, STCREL, STCETL (08124) -- UPDATE; BLFLD commented out (07098) |
| External Calls | DATE10 (04094, replaces DAT508), DAT507, SST508, STC720, STC742 (TBLF03/TBLF04 commented out) |

Header stamps (verbatim code tags): created 03 July 2013 by TEECH, "Void
Teacher Leave Application"; modified 09 Oct 2013 (TeeCH) "Change display name
from STCMSX to STCMST"; 040914 (TAYLH) "Add fields in STCREL, update voided
date"; 070918 (TAYLH) "Chg screen heading title, read leave type desc from
leave type table"; 270121 (TAYLH) "Update 'Pay relief sts' ==> 'V'". Inline
tags: 08124 (entitlement period scan + pending-hours update), 07098 (STCLVT
description), 04094 (DATE10 call; SCPVID/SCPVDT/SCPVIT void stamps), 27011
(SCRPST 'V').

### 2.3 STC741FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC741FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 87 |
| Record Formats | SCRN1 only |
| Screen Titles | "Void Teacher Leave Applicatio-n" (row 2, wraps to row 3) |
| Function Keys | CF01, CF02, CF03, CF07 |
| Last Modified | 2018-09-07 by TAYLH (%%TS stamp) |

---

## 3. Functional Specification

### 3.1 STC741CL -- Authentication and Call

| Field | Description |
|---|---|
| Function | STC741CL |
| Description | Authenticate the user and invoke STC741 |
| Trigger | Menu option |
| Processing | 1. RTVUSRPRF to &ASUSR. 2. CALL SGM580 ('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'STC741', &CANCOD, &STRNUM, &SPELVL); if &CANCOD not 'OK' -> END. 3. CALL STC741 PARM(&INNBR). 4. END: ENDPGM. |
| Programs Called | SGM580, STC741 |
| Error Conditions | Auth failure: silent exit |

### 3.2 STC741 -- Startup

| Field | Description |
|---|---|
| Function | Mainline startup |
| Processing | 1. CHAIN MENUCTL (family boilerplate line `1 CHAINMENUCTL 99`). 2. (04094) CALL DATE10 -> SCDATE (century-inclusive system date; the DAT508 call is commented out). 3. CALL DAT507 (SCDATE, DMY->YMD) -> CURDTE (system date, database form). 4. TIME -> STIME. |

### 3.3 STC741 -- SCRN1 Loop and Key Routing

| Field | Description |
|---|---|
| Function | Screen processing |
| Processing | START tag: EXFMT SCRN1; MOVEA '0000000' *IN,21; ERROR blanked. KA (CF01): END (SETON LR). KB (CF02): CALL STC720 PARM MAPP# (search leave application; comment "Search Teacher Medical Batch"); if MAPP# non-zero, CHAIN STCAPL: not found -> ERR,02, SETON 21, re-display; found -> load the display fields (3.4), then if SAPSTS = 'V' -> ERR,04, SETON 21, re-display; otherwise re-display. KC (CF03): CALL STC742 PARM INNUMB, MAPP# (comment "View Teacher Medical Batch Detail"), then fall through to the main validation (3.5). NKG: re-display. KG: void path (3.6). |

### 3.4 STC741 -- Application Load (display fields)

| Field | Description |
|---|---|
| Function | Populate the screen from STCAPL |
| Processing | Runs in both the KB block and the main validation. 1. TCHR# = SAPTC#; TNAME blanked; CHAIN STCMST: found -> CALL SST508 (STFNAM, STLNAM, STONAM -> TCHNAX) -> TNAME. 2. REMARK = SAPRMK; LVTYP = SAPLVT. 3. (07098) LVDESC: CHAIN STCLVT: found -> SLVDSC (legacy BLFLD/TBLF03/TBLF04 'TCLEVE' block commented out). 4. FRDTE/TODTE/CRTDTE = SAPSDT/SAPEDT/SAPCDT via DAT507 (YMD->DMY). 5. CRTID = SAPCSM; CRTTIM = SAPCTI; CHAIN SCHUSR: found -> CRTNAM = SCHNAM. |

### 3.5 STC741 -- Main Validation (runs on every refresh)

| Field | Description |
|---|---|
| Function | Void preconditions |
| Processing | 1. MAPP# = 0 -> ERR,01 "Leave Application# must not be BLANK !", SETON 21, re-display. 2. CHAIN STCAPL: not found -> ERR,02, SETON 21, re-display. 3. Load display fields (3.4). 4. SAPSTS = 'V' -> ERR,04, SETON 21, re-display. 5. (08124) Entitlement period scan: WYM = SAPSDT / 100 (year-month of the leave start date); SETLL STCETL on CHKLVL (TCHR# + LVTYP); READE loop looking for a record with STESYM <= WYM <= STEEYM -> WTESYM = STESYM, stop. No covering record -> ERR,06 "Leave entitlement for the period not found.", SETON 21, re-display. 6. Detail-status scan: SETLL STCREL on MAPP#; READE over all detail rows: if any row has SCRSTS <> 'W' -> GOTTRX = 'Y'; OUTREL: GOTTRX = 'Y' -> ERR,03 "DetailRecs are not all in 'Waiting' status,Void Not allowed!", SETON 21, re-display. 7. All pass: wait for key. |

### 3.6 STC741 -- Void Path (Cmd 07)

| Field | Description |
|---|---|
| Function | Perform the void writes |
| Processing | Reached only when KG is pressed and all checks in 3.5 passed. 1. CHAIN STCAPL: found -> SAPSTS = 'V'; SAPCCM = INNUMB (cancel user); SAPCCD = CURDTE (cancel date); SAPCCT = STIME (cancel time); UPDATE STCAPL. 2. SETLL/READE STCREL on MAPP#: for each detail row -> SCRSTS = 'V'; SCRPST = 'V' (pay-relief status, 27011 tag); SCPUID = INNUMB; SCPUDT = CURDTE; SCPUTI = STIME; SCPVID = INNUMB; SCPVDT = CURDTE; SCPVTI = STIME (04094 void stamps); UPDATE STCREL; next row. 3. (08124) UPDETL key (TCHR# + LVTYP + WTESYM): CHAIN STCETL: found -> if STEPST > SAPTHR then STEPST = STEPST - SAPTHR else STEPST = 0 (zero floor); STELUD = CURDTE; STELUT = STIME; STELUB = INNUMB; UPDATE STCETL. 4. END: SETON LR (module ends; no success message is shown). |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Controller (STC741CL) | Auth; single call | Menu call | Authenticated user number | SGM580 |
| Loader (3.4) | Populate screen from STCAPL | MAPP# | Screen fields | STCAPL, STCMST, SST508, STCLVT, SCHUSR, DAT507 |
| Validator (3.5) | Void preconditions | MAPP# | OK or first failing ERR | STCAPL, STCETL, STCREL |
| Void writer (3.6) | Update STCAPL, STCREL, STCETL | MAPP#, INNUMB, CURDTE, STIME | Updated records | STCAPL (UF), STCREL (UF), STCETL (UF) |
| Popups (STC720, STC742) | Search / detail view | -- | -- | Not found |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. STC741CL authenticates (SGM580, SCH, level 1, 'STC741'); failure ends
   silently. No working files are created.
2. STC741 displays SCRN1. The user enters or searches (Cmd 02 -> STC720) the
   Leave Application number.
3. Every refresh: the application header is loaded and validated (existence,
   not already voided), the entitlement period covering the leave start
   year-month is located, and all detail records are scanned for 'Waiting'
   status.
4. Cmd 07 (all gates passed): the header is void-stamped, every detail row is
   void-stamped (status, pay-relief status, update and void user/date/time),
   and the covering entitlement record's Pending hours are reduced by the
   application hours (floored at zero) with update stamps. The module then
   ends.
5. Cmd 01 ends the module; Cmd 03 opens the detail viewer (STC742).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Void Teacher Leave Application] --> B[STC741CL]
    B --> C{SGM580 auth OK}
    C -->|fail| Z[Exit silently]
    C -->|pass| D[STC741 SCRN1]
    D -->|Cmd01| Z
    D -->|Cmd02| D1[STC720 application search] --> D
    D -->|Cmd03| D2[STC742 detail view] --> D
    D -->|refresh| E{Validation chain}
    E -->|fail| D
    E -->|pass, no Cmd07| D
    E -->|pass, Cmd07| F[Update STCAPL: status V + cancel stamps]
    F --> G[Update each STCREL: status V, pay-relief V, void stamps]
    G --> H[Update STCETL: pending reduced by app hours, zero floor]
    H --> Z
```

---

## 6. Decision Logic

### 6.1 Validation order (SCRN1 refresh)

| Step | Condition | Action |
|---|---|---|
| 1 | MAPP# = 0 | ERR,01, *IN21, re-display |
| 2 | STCAPL chain not found | ERR,02, *IN21, re-display |
| 3 | SAPSTS = 'V' | ERR,04, *IN21, re-display |
| 4 | No STCETL period covering SAPSDT/100 | ERR,06, *IN21, re-display |
| 5 | Any STCREL row with SCRSTS <> 'W' | ERR,03, *IN21, re-display |
| 6 | All pass, no Cmd07 | Re-display |
| 7 | All pass, Cmd07 | Void path (3.6); module ends |

### 6.2 Entitlement period selection

| Condition | Result |
|---|---|
| WYM = SAPSDT / 100 (leave start year-month) | scan key input |
| STCETL record with STESYM <= WYM <= STEEYM | WTESYM = STESYM; gate passes |
| No covering record | ERR,06 |

### 6.3 Pending-hours release decision

| Condition | Result |
|---|---|
| STEPST > SAPTHR | STEPST = STEPST - SAPTHR |
| STEPST <= SAPTHR | STEPST = 0 (zero floor) |
| STCETL row not found on UPDETL key | no update (silent skip) |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Unauthenticated | SGM580 not 'OK' | Program end (silent) |
| Entry (SCRN1) | refresh / keys | Validation results; popups; END on Cmd01 |
| Accepted (Cmd 07) | all gates passed | Header + details voided; pending released; module ends |
| After void | subsequent open of same application | ERR,04 "already voided" |

---

## 8. Business Rules

Embedded from `STC741-Business-Rules-Wiki.md` (full list):

| ID | Rule | Source |
|---|---|---|
| BR-001 | Access restricted to School Users, min level 1, via SGM580 program 'STC741'; silent exit on failure | STC741CL lines 20-23 |
| BR-002 | Leave application must be entered/searched and exist; header data (teacher, type, description, period, remarks, creator) loaded for display | STC741 lines 74-151, 161-233 |
| BR-003 | Already-voided ('V') applications rejected (ERR,04) | STC741 lines 141-145, 229-233 |
| BR-004 | Void allowed only when ALL detail records are in 'Waiting' status (ERR,03) | STC741 lines 262-280 |
| BR-005 | Teacher entitlement record must cover the leave start year-month (ERR,06, 08124) | STC741 lines 235-259 |
| BR-006 | Void stamps the header: status 'V' + cancel user/date/time | STC741 lines 284-294 |
| BR-007 | Void stamps every detail row: status 'V', pay-relief 'V' (270121), update + void user/date/time stamps (040914) | STC741 lines 296-313 |
| BR-008 | Void reduces entitlement Pending by SAPTHR, floored at zero, with update stamps (08124) | STC741 lines 315-332 |
| BR-009 | Leave description from STCLVT since 07098 (BLFLD/TBLF03/TBLF04 commented out) | STC741 lines 103-111, 192-199 |
| BR-010 | Single-program module; no chain, no working files; CLP only authenticates and calls | STC741CL (whole file) |
| BR-011 | Century-inclusive date via DATE10 (04094 replaced DAT508); conversions via DAT507 | STC741 lines 47-56 |
| BR-012 | Errors in red row 20; *IN21 highlights the application number; indicators cleared after each display | STC741 lines 65-67; DSPF 45-51 |

---

## 9. User Stories

Embedded from `STC741-User-Stories.md` (full list):

### US-001 | Access the Module as an Authorised School User

**As a** school administrator, **I want to** be sure that only authorised
school staff can open the module, **so that** leave applications cannot be
cancelled by unauthorised users. Acceptance: only School Users with min level
1 for 'STC741' are let in; unauthorised users return silently.

### US-002 | Identify the Leave Application to Void

**As a** school administrator, **I want to** enter or search the leave
application number and see its key facts, **so that** I am sure I am
cancelling the right application. Acceptance: Cmd 02 opens STC720; the screen
shows teacher, type + description, period, remarks, creation stamp; blank /
nonexistent / already-voided applications are rejected with clear messages.

### US-003 | See Why an Application Cannot Be Voided

**As a** school administrator, **I want** the system to refuse the void with
a clear reason when the application is no longer cancellable, **so that** I
do not destroy processed records. Acceptance: non-'Waiting' detail rows
(ERR,03), missing entitlement period (ERR,06) and already-voided (ERR,04) are
all refused with messages; checks re-run on every refresh.

### US-004 | Void the Application and Release the Pending Hours

**As a** school administrator, **I want** Cmd 07 to void the application
completely in one action, **so that** the leave is cancelled and the
teacher's pending hours are returned. Acceptance: header void-stamped (status
'V' + cancel stamps); every detail row void-stamped (status 'V', pay-relief
'V', update + void stamps); Pending reduced by the application hours (zero
floor) with update stamps; the module ends. No confirmation prompt exists.

### US-005 | View the Application Detail Before Voiding

**As a** school administrator, **I want** to open the application's detail
view, **so that** I can see which classes are in the batch. Acceptance: Cmd
03 opens STC742; the viewer's own screens are Unable to determine from source
code.

### US-006 | Exit the Module Cleanly

**As a** school administrator, **I want** Cmd 01 to leave the module without
changing anything, **so that** I can back out safely. Acceptance: all writes
happen only on Cmd 07; the module uses no working files.

---

## 9A. Embedded ERD (Business View)

This section embeds the FULL content of STC741-ERD.md (entity overview,
ERD diagrams, entity definitions with field tables, relationship descriptions,
and key design notes). It is identical in content -- do not summarise.

### 9A.1. Entity Overview

STC741 is a write-through module: it reads the application family and the
entitlement, then updates all three on acceptance. The write side is fully
evidenced in the staged source.

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Leave Application | STCAPL | Application Number | Header load; gates; on void: status 'V' + cancel stamps (UPDATE) |
| Leave Application Detail | STCREL | Application Number | All-'Waiting' scan; on void: status 'V', pay-relief 'V', update + void stamps (UPDATE) |
| Leave Entitlement | STCETL | Teacher Number + Leave Type (+ period) | Period-coverage scan; on void: pending-hours reduction + update stamps (UPDATE) |
| Teacher | STCMST | Teacher Number | Name parts for SST508 assembly (read) |
| School User | SCHUSR | User Number | Creator name resolution (read) |
| Leave Type | STCLVT | Leave Type (2A) | Leave description (read) |
| System Control | MENUCTL | positional | Screen header text (read) |
| BLFLD | (commented out) | -- | Legacy table file, removed by 07098 |

---

### 9A.2. ERD Diagrams

> **Note:** Entity names below are business terms. Physical file names appear
> only in the metadata block, the Entity Overview table, and the Entity
> Definitions headings.

#### Figure 4 -- Void Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        number ApplicationNumber PK
        number TeacherNumber FK
        string LeaveType FK
        number StartDate
        number EndDate
        number Hours
        char Status
        number CancelUserNumber
        number CancelDate
        number CancelTime
    }
    LEAVE_APPLICATION_DETAIL {
        number ApplicationNumber PK
        number SequenceNumber PK
        char Status
        char PayReliefStatus
        number UpdateUserNumber
        number UpdateDate
        number UpdateTime
        number VoidUserNumber
        number VoidDate
        number VoidTime
    }
    LEAVE_ENTITLEMENT {
        number TeacherNumber PK
        string LeaveType PK
        number PeriodFromYM PK
        number PeriodToYM
        number PendingHours
        number UpdateDate
        number UpdateTime
        number UpdateUserNumber
    }
    TEACHER {
        number TeacherNumber PK
        string NameParts
    }
    LEAVE_TYPE {
        string LeaveType PK
        string LeaveDescription
    }
    SCHOOL_USER {
        number UserNumber PK
        string UserName
    }
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER ||--o{ LEAVE_APPLICATION : "applies for"
    TEACHER ||--o{ LEAVE_ENTITLEMENT : "entitled per type"
    LEAVE_TYPE ||--o{ LEAVE_ENTITLEMENT : "categorises"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    SCHOOL_USER ||--o{ LEAVE_APPLICATION : "created by"
```

#### Figure 4b -- Void Write Targets

> **Figure 4b -- ERD (write side)**
> Rendered image (to be created separately): `diagrams/fig4b_erd_void_writes.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION ||--|| VOID_HEADER_STAMP : "status V and cancel stamps"
    LEAVE_APPLICATION_DETAIL ||--|| VOID_DETAIL_STAMP : "status V, pay-relief V, void stamps"
    LEAVE_ENTITLEMENT ||--|| PENDING_HOURS_RELEASE : "pending reduced by application hours"
    ACTING_USER ||--o{ VOID_HEADER_STAMP : "cancel user"
    ACTING_USER ||--o{ VOID_DETAIL_STAMP : "update and void user"
    ACTING_USER ||--o{ PENDING_HOURS_RELEASE : "update user"
    ACTING_USER {
        number UserNumber
    }
    VOID_HEADER_STAMP {
        char Status
        number CancelUserNumber
        number CancelDate
        number CancelTime
    }
    VOID_DETAIL_STAMP {
        char Status
        char PayReliefStatus
        number UpdateUserNumber
        number UpdateDate
        number UpdateTime
        number VoidUserNumber
        number VoidDate
        number VoidTime
    }
    PENDING_HOURS_RELEASE {
        number PendingHoursAfter
        number UpdateDate
        number UpdateTime
        number UpdateUserNumber
    }
```

The void writes three files: the application header (cancel stamps), every
detail row (status/pay-relief/void stamps), and the covering entitlement row
(pending-hours reduction, floored at zero, stamped with the acting user and
current date/time).

---

### 9A.3. Entity Definitions

Field lists below are limited to what the staged program sources prove.

#### 9A.3.1 Leave Application (STCAPL)

Opened UPDATE with key. Chained by Application Number. Fields used: SAPTC#
(teacher), SAPLVT (leave type), SAPSDT/SAPEDT (period), SAPTHR (application
hours), SAPSTS (status: 'V' rejected, set to 'V' on void), SAPRMK (remarks),
SAPCDT/SAPCTI/SAPCSM (creation date/time/user), SAPCCM/SAPCCD/SAPCCT
(cancellation user/date/time -- written on void). Definition not staged --
full layout "Unable to determine from source code".

#### 9A.3.2 Leave Application Detail (STCREL)

Opened UPDATE with key. SETLL/READE by Application Number. Fields used:
SCRSTS (detail status: 'W' Waiting required for the void; set to 'V' on
void), SCRPST (pay-relief status: set to 'V' on void per 270121), SCPUID /
SCPUDT / SCPUTI (update user/date/time -- written on void), SCPVID / SCPVDT /
SCPVIT (void user/date/time -- written on void per 040914). Definition not
staged.

#### 9A.3.3 Leave Entitlement (STCETL)

Opened UPDATE with key. Key list CHKLVL = Teacher Number + Leave Type; scan
key list UPDETL adds the period start year-month (WTESYM). Fields used:
STESYM/STEEYM (period coverage against the leave start year-month), STEPST
(pending hours -- reduced by SAPTHR, floored at zero, on void), STELUD /
STELUT / STELUB (update date/time/user -- written on void). Definition not
staged.

#### 9A.3.4 Teacher (STCMST)

Chained by Teacher Number; fields STFNAM/STLNAM/STONAM feed the SST508 name
assembly. A definition is staged under the SST930 folder.

#### 9A.3.5 School User (SCHUSR)

Chained by the application's creation user number (SAPCSM); field SCHNAM
displayed as creator name. Definition staged: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

#### 9A.3.6 Leave Type (STCLVT)

Chained by leave type; field SLVDSC (description), shown since the 07098
amendment replaced the BLFLD/TBLF03-TBLF04 'TCLEVE' lookup. Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf`.

#### 9A.3.7 System Control (MENUCTL)

Chained at startup for the screen header (family boilerplate
`1 CHAINMENUCTL 99`). Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

---

### 9A.4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign
keys are evidenced.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Leave Application | Leave Application Detail | STCAPL -> STCREL | One-to-many | Confirmed | The all-'Waiting' gate scans every detail row; the void updates every detail row. |
| R-002 | Teacher | Leave Application | STCMST -> STCAPL | One-to-many | Confirmed | The application's teacher drives the name display and the entitlement scan key. |
| R-003 | Teacher | Leave Entitlement | STCMST -> STCETL | One-to-many (per type/period) | Confirmed | CHKLVL scan on teacher + type; a period must cover the leave start year-month; that row's Pending is reduced. |
| R-004 | Leave Type | Leave Application / Entitlement | STCLVT -> STCAPL, STCETL | Reference | Confirmed | Description display; type key part. |
| R-005 | School User | Leave Application | SCHUSR -> STCAPL | Reference | Confirmed | Creator name from SAPCSM. |
| R-006 | Acting User | All three written files | SGM580 output -> STCAPL, STCREL, STCETL | Audit | Confirmed | The acting user number (INNUMB) is stamped on every voided/updated record with the current date and time. |
| R-007 | Leave Application Hours | Leave Entitlement Pending | STCAPL.SAPTHR -> STCETL.STEPST | Computed | Confirmed | Pending is reduced by the application hours, floored at zero. |

---

### 9A.5. Key Design Notes

| Note | Detail |
|---|---|
| Write-through single program | All three updates happen inside STC741 after Cmd 07; no chain, no working files, no rollback evidence in the source. |
| Gate order | Existence -> not-voided -> entitlement period coverage -> all-detail-'Waiting'. A failure at any gate stops the refresh with an error; no writes occur. |
| Entitlement period selection | The leave START year-month (SAPSDT / 100) selects the covering entitlement period -- unlike the add-exceptional module, which derives a July-June year-month from the end date. |
| Zero floor on pending | Pending reduction never goes negative; if Pending < application hours the difference is silently discarded. |
| Full stamp trail | Cancel stamps on the header; update + void stamps on each detail row; update stamps on the entitlement row. |

---


---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Leave Application # | Not blank | ERR,01 (*IN21) |
| V-002 | SCRN1 | Leave Application # | Exists in STCAPL | ERR,02 (*IN21) |
| V-003 | SCRN1 | Application status | Not 'V' | ERR,04 (*IN21) |
| V-004 | SCRN1 | Entitlement period | STCETL period covers leave start year-month | ERR,06 (*IN21) |
| V-005 | SCRN1 | Detail records | All STCREL rows have status 'W' | ERR,03 (*IN21) |

Message 05 is defined but never raised. *IN21 highlights the application
number; indicators 21-27 are cleared after every display.

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Leave Application | The application to void | Number, teacher, type, period, hours (SAPTHR), status, remarks, creation + cancellation stamps | STCAPL | Load; gates; void stamp |
| Leave Application Detail | Batch rows | Status, pay-relief status, update/void stamps | STCREL | All-'Waiting' scan; void stamps |
| Leave Entitlement | Teacher's entitlement position | Period, pending hours, update stamps | STCETL | Period gate; pending release |
| Teacher | Teacher on leave | Name parts | STCMST | Name assembly (SST508) |
| School User | Application creator | User number, name | SCHUSR | Creator display |
| Leave Type | Application's leave type | Type, description | STCLVT | Description display |
| System Control | Screen header | CTLCTR/CTLSCR | MENUCTL | Header |

---

## 12. Database Analysis

Files 12.1-12.7: see `STC741-ERD.md` Section 3 for the full field tables
(STCAPL, STCREL and STCETL definitions are not staged; layouts inferred from
program usage).

### 12.1 STCAPL -- Leave Application (read + UPDATE)
Chained by application number; status gate on SAPSTS; on void: SAPSTS='V',
SAPCCM/SAPCCD/SAPCCT stamps; UPDATE.

### 12.2 STCREL -- Leave Application Detail (read + UPDATE)
SETLL/READE by application number; all-'Waiting' scan; on void: SCRSTS='V',
SCRPST='V', SCPUID/SCPUDT/SCPUTI + SCPVID/SCPVDT/SCPVIT stamps; UPDATE per row.

### 12.3 STCETL -- Leave Entitlement (read + UPDATE)
CHKLVL (teacher + type) period scan; on void: UPDETL (teacher + type +
period start YM) -> STEPST reduced by SAPTHR (zero floor), STELUD/STELUT/
STELUB stamps; UPDATE.

### 12.4 STCMST -- Teacher Master (read)
Name parts STFNAM/STLNAM/STONAM -> SST508 -> TNAME. Definition staged under
the SST930 folder.

### 12.5 SCHUSR -- School User (read)
Chained by SAPCSM; SCHNAM displayed. Staged: `_SUBPROGRAMS\SCHUSR.pf`.

### 12.6 STCLVT -- Leave Type (read)
SLVDSC description (07098). Staged: `_SUBPROGRAMS\STCLVT.pf`.

### 12.7 MENUCTL -- System Control (read)
Screen header. Staged: `_SUBPROGRAMS\MENUCTL.pf`.

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER ||--o{ LEAVE_APPLICATION : "applies for"
    TEACHER ||--o{ LEAVE_ENTITLEMENT : "entitled per type"
    LEAVE_TYPE ||--o{ LEAVE_ENTITLEMENT : "categorises"
    SCHOOL_USER ||--o{ LEAVE_APPLICATION : "created by"
```

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup (CLP) | IBM i user profile | SGM580 auth | &INNBR (sole STC741 parameter) |
| Startup (RPG) | -- | DATE10 / DAT507 / TIME | SCDATE / CURDTE / STIME |
| Application load | MAPP# | STCAPL chain; STCMST + SST508; STCLVT; SCHUSR; DAT507 | TNAME, LVTYP, LVDESC, FRDTE, TODTE, REMARK, CRTDTE/CRTTIM/CRTNAM |
| Validation | MAPP# | STCAPL + STCETL + STCREL scans | OK or first failing ERR |
| Void -- header | MAPP#, INNUMB, CURDTE, STIME | UPDATE STCAPL | Status 'V' + cancel stamps |
| Void -- details | MAPP# | SETLL/READE + UPDATE STCREL per row | Status/pay-relief 'V' + update/void stamps |
| Void -- entitlement | TCHR#, LVTYP, WTESYM, SAPTHR | UPDETL chain + UPDATE STCETL | Pending reduced (zero floor) + update stamps |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry (STC741FM, record format: SCRN1)

**Screen identifier:** `STC741` (row 1, column 2, WHITE)
**Title:** `Void Teacher Leave Applicatio-n` (row 2, column 18, wraps to row
3; Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3; CHGINPDFT, MSGLOC(24), KEEP,
PRINT, ROLLUP(88), ROLLDOWN(89)

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 18 | CTLCTR | Output | Header, Reverse Image WHITE |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | Century-inclusive date, YELLOW, HI, edit word '  /  /    ' |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | Current time, YELLOW |
| 6 | 10 | 'Leave Application#:' | Literal | WHITE |
| 6 | 30 | MAPP# (8Y,0) | Input | EDTCDE(Z); *IN21: Reverse Image + Position Cursor; TURQOISE |
| 8 | 10 | 'Teacher#..........:' | Literal | WHITE |
| 8 | 30 | TCHR# (5Y,0) | Output | EDTCDE(Z); YELLOW, HI, RI |
| 8 | 36 | TNAME (40A) | Output | Teacher name, PINK |
| 10 | 10 | 'Leave Type........:' | Literal | WHITE |
| 10 | 30 | LVTYP (2A) | Output | Leave type |
| 10 | 36 | LVDESC (40A) | Output | Leave description, BLUE |
| 11 | 10 | 'Leave Taken From..:' | Literal | WHITE |
| 11 | 30 | FRDTE (8Y,0) | Output | Edit word '  /  /    ' |
| 11 | 42 | 'To' | Literal | WHITE |
| 11 | 46 | TODTE (8Y,0) | Output | Edit word '  /  /    ' |
| 13 | 10 | 'Leave Remarks.....:' | Literal | WHITE |
| 14 | 1 | REMARK (80A) | Output | Application remarks |
| 17 | 10 | 'Record Created By.:' | Literal | WHITE |
| 17 | 30 | CRTID (5Y,0) | Output | EDTCDE(Z), PINK |
| 17 | 36 | CRTNAM (40A) | Output | Creator name, BLUE |
| 18 | 10 | 'Created Date/Time.:' | Literal | WHITE |
| 18 | 30 | CRTDTE (8Y,0) | Output | PINK; '/' at 41; CRTTIM (6Y,0) at 43, BLUE |
| 20 | 11 | ERROR (60A) | Output | Error message, RED |
| 21 | 2 | CTLSCR (78A) | Output | Screen footer |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | End module |
| CF02 | KB | Search Leave Application (STC720) |
| CF03 | KC | View Detail (STC742) |
| CF07 | KG | Accept -> perform the void |

Footer labels: 'Cmd 01 = Return' (22,2), 'Cmd 02 = Search Leave Application'
(22,21), 'Cmd 07 = Accept' (22,60), 'Cmd 03 = View Detail' (23,21).

---

## 15. Reports

No report is produced by the staged members.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC741CL | School User authentication (MINLVL=1, PRGNM='STC741') | Available |
| STC741 | STC741CL | Main program (this module) | Available |
| STC720 | STC741 (CF02) | Search leave application (fills MAPP#) | Not found |
| STC742 | STC741 (CF03) | View application detail (comment: "Teacher Medical Batch Detail") | Not found |
| SST508 | STC741 | Name assembly | Available (staged copy is a placeholder stub) |
| DATE10 | STC741 | Century-inclusive system date (04094) | Available (CTLSRC) |
| DAT507 | STC741 | Date format conversion | Available (CTLSRC) |
| DAT508 | (commented out, 04094) | Superseded by DATE10 | Not called |
| TBLF03 / TBLF04 | (commented out) | Legacy 'TCLEVE' table lookup | Not used |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC741FM | STC741 | Entry screen (SCRN1) |
| STC720FM / STC742FM | externals | Not staged |

---

## 17. Error Handling

ERR array: 15 elements x 60 characters (declared `E ERR 1 15 60`); 6 message
slots are populated in the O-spec table. *IN21 highlights the application
number. Indicators 21-27 are cleared and ERROR blanked after every display.

| ID | Error Message | Condition | Raised? |
|---|---|---|---|
| 01 | "Leave Application# must not be BLANK !" | MAPP# zero | Yes |
| 02 | "Leave Application# is not exist, please check !" | STCAPL chain not found | Yes |
| 03 | "DetailRecs are not all in 'Waiting' status,Void Not allowed!" | Any detail row SCRSTS <> 'W' | Yes |
| 04 | "Leave Application is Voided, please check !" | SAPSTS = 'V' | Yes |
| 05 | "Pls check who is accessing student before pressing Cmd 05." | Defined only (no Cmd 05) | No |
| 06 | "Leave entitlement for the period not found." | No covering STCETL period | Yes |

File I/O: the three UPDATE files are opened with 'E' (error) on the file
spec; no explicit error-handling routines exist in the source -- a failed
update terminates the job via the standard RPG file-error behaviour. No
rollback evidence: the three UPDATEs are sequential with no explicit
transaction handling.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 in STC741CL, MINLVL=1, PRGNM='STC741' | Silent failure |
| Acting user | &INNBR (sole parameter) stamped on every voided/updated record | Full audit trail of who voided and when |
| Screen data | Only one editable field (application #); everything else output | Application data cannot be tampered with before the void |
| Write sensitivity | Voids records and reduces pending hours | Guarded by the all-'Waiting' and not-already-voided gates |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    A[STC741CL] --> B[SGM580 auth]
    A --> C[STC741]
    C --> D[DATE10 DAT507]
    C --> E[SST508 name assembly]
    C --> F[STC720 search - not staged]
    C --> G[STC742 detail view - not staged]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC741CL | SGM580 | Authentication | Program entry |
| STC741CL | STC741 | Main program (PARM &INNBR) | After auth |
| STC741 | DATE10 / DAT507 | System date / conversions | Startup, display conversions |
| STC741 | SST508 | Name assembly | Application load |
| STC741 | STC720 | Application search | CF02 |
| STC741 | STC742 | Detail view | CF03 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    subgraph Controller
    CLP[STC741CL]
    end
    subgraph Program
    RPG[STC741]
    DSPF[STC741FM SCRN1]
    end
    subgraph Externals
    S720[STC720 not staged]
    S742[STC742 not staged]
    end
    subgraph Shared
    AUTH[SGM580]
    DATEU[DATE10 DAT507]
    N508[SST508]
    end
    subgraph Data
    APP[STCAPL UF]
    DET[STCREL UF]
    ENT[STCETL UF]
    REF[STCMST SCHUSR STCLVT]
    CONF[MENUCTL]
    end
    CLP --> AUTH
    CLP --> RPG
    RPG --> DSPF
    RPG --> S720
    RPG --> S742
    RPG --> DATEU
    RPG --> N508
    RPG --> APP
    RPG --> DET
    RPG --> ENT
    RPG --> REF
    RPG --> CONF
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC741CL | CLP | Controller | Available |
| STC741 | RPG OPM | Main program | Available |
| STC741FM | DSPF | Screen | Available |
| STC720 / STC742 | Unknown | Search / detail view | Not found |
| SGM580 / SST508 / DATE10 / DAT507 | RPG OPM | Auth / naming / dates | Available |
| STCMST, SCHUSR, STCLVT, MENUCTL | PF | Masters, config | Available (definitions staged) |
| STCAPL, STCREL, STCETL | PF | Transactional (UPDATE) | Available (definitions not staged; usage confirmed) |
| BLFLD | PF | Legacy table | Commented out (07098) |

---

## 21. Logical Architecture

Standard JDA two-tier architecture:

**Tier 1 -- Controller (CLP):** STC741CL owns authentication only (31 lines).
No business logic; no working files.

**Tier 2 -- Program (OPM RPG):** STC741 is a 345-line OPM RPG program
implementing load, validation and all void writes, with no subroutines.
Control flow uses GOTO / TAG labels plus the *IN key indicators.

**Shared services:** SGM580 (auth), DATE10/DAT507 (dates), SST508 (naming),
STC720/STC742 (popups, not staged).

**Data tier:** read-only reference masters (STCMST, SCHUSR, STCLVT, MENUCTL)
plus three transactional files opened for update (STCAPL, STCREL, STCETL),
all written only on the Cmd 07 path.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | End-to-end workflow incl. void writes |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.8 | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| STC741CL lines | 31 |
| STC741 lines | 345 |
| STC741 external calls | 7 active (DATE10, 7x DAT507, SST508, STC720, STC742) |
| Error messages | 6 defined; 5 raised (05 unused) |
| Files updated on void | 3 (STCAPL, STCREL, STCETL) |
| Screen formats | 1 (SCRN1, 1 input field) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Single-program write module | Unlike the entry modules, all writes happen inside the main program after Cmd 07. |
| Indicator-as-found convention | CHAIN result indicator ON = not found (family-wide); N-indicator branches take the found path. |
| Full stamp trail | Cancel stamps (header), update + void stamps (details), update stamps (entitlement). |
| Zero-floor arithmetic | Pending reduction: SUB with IFGT guard, else Z-ADD 0. |
| Date-slot message building | Not used here (all messages are static text). |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STC720, STC742 | Not found in staged source |
| STCAPL, STCREL, STCETL definitions | Not found in staged source (program usage only) |
| 270121 amendment | Future-dated stamp ID ("Update 'Pay relief sts' ==> 'V'"); cited as-is |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| Lines 106-111, 194-199 | Legacy BLFLD + TBLF03/TBLF04 'TCLEVE' description lookup replaced by STCLVT chain (07098). |
| Line 24 | BLFLD file spec commented out (07098). |
| Line 47 | CALL 'DAT508' commented out; replaced by CALL 'DATE10' (04094). |
| Line 146 | Stray `GOTO NEXTS` comment. |

### 23.5 Indicator Map (CHGINPDFT screens)

CF01=KA (return/end), CF02=KB (application search), CF03=KC (detail view),
CF07=KG (accept/void). Field highlight: *IN21 application number. Indicators
21-27 cleared after every EXFMT (MOVEA '0000000' *IN,21). Internal: *IN96 /
*IN95 READE end-of-file indicators in the scan loops.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| STCAPL | BIBASSRC/SCSRC | PF | Leave application (UPDATE) | Available (definition not staged) |
| STCREL | BIBASSRC/SCSRC | PF | Application detail (UPDATE) | Available (definition not staged) |
| STCETL | BIBASSRC/SCSRC | PF | Leave entitlement (UPDATE) | Available (definition not staged) |
| STCMST | BIBASSRC/SCSRC | PF | Teacher master | Available (definition staged, SST930 folder) |
| SCHUSR | BIBASSRC/SCSRC | PF | School user | Available (definition staged) |
| STCLVT | BIBASSRC/SCSRC | PF | Leave type | Available (definition staged) |
| MENUCTL | BIBASSRC/CTLSRC | PF | Screen header | Available (CTLSRC; definition staged) |
| BLFLD | -- | PF | Legacy table | Commented out (07098) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| STC741CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| STC741 | BIBASSRC/SCSRC | RPG OPM | Main program | Available |
| STC720 | Unknown | RPG OPM | Application search | Not found |
| STC742 | Unknown | RPG OPM | Detail view | Not found |
| SGM580 | BIBASSRC/SCSRC | RPG OPM | Auth gate | Available |
| SST508 | CTLSRC | RPG OPM | Name assembly | Available (placeholder stub staged) |
| DATE10 / DAT507 | CTLSRC | RPG OPM | Date utilities | Available |
| DAT508 | CTLSRC | RPG OPM | Superseded by DATE10 (04094) | Not called |
| TBLF03 / TBLF04 | CTLSRC | RPG OPM | Legacy table lookup | Commented out (not called) |

> Availability note: batch instruction section 6 lists MBRGET/ADDMBR/ZAPMBR
> as "Not found"; their sources are staged under `01_SOURCE_FILE\_SUBPROGRAMS\`
> (marked CTLSRC in the inventory README). Not used by this module (no
> working files); the discrepancy is flagged for review in the sibling
> modules' documents.

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| STC741FM | BIBASSRC/SCSRC | STC741 | Available |
| STC720FM / STC742FM | Unknown | externals | Not found |

### A.4 Printer Files

None referenced by the staged members.

### A.5 Summary

| Category | Available | Not found | Total |
|---|---|---|---|
| Database Files | 7 | 0 (BLFLD commented out) | 8 |
| Programs | 6 | 2 (STC720, STC742) + 1 not called (DAT508) | 9 |
| Display Files | 1 | 2 (externals) | 3 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC741CL.CLP | 31 | `01_SOURCE_FILE\STC741_Void_Teacher_Leave_Application\STC741CL.CLP` |
| STC741.RPG | 345 | `01_SOURCE_FILE\STC741_Void_Teacher_Leave_Application\STC741.RPG` |
| STC741FM.DSPF | 87 | `01_SOURCE_FILE\STC741_Void_Teacher_Leave_Application\STC741FM.DSPF` |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 generation from local staged source (S401-S450 batch instructions; copy+adapt from S320 original -- S No 429) |

---

## Appendix D: Program Call Matrix

### D.1 STC741CL (2 called programs)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| 21 | SGM580 | 'SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'STC741', &CANCOD, &STRNUM, &SPELVL | Authentication |
| 29 | STC741 | &INNBR | Main program |

### D.2 STC741 (active external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| 48 | DATE10 | SCDATE | Century-inclusive system date (04094) |
| 51, 113, 120, 127, 201, 208, 215 | DAT507 | dates + formats | Format conversions |
| 75 | STC720 | MAPP# | Application search (CF02) |
| 90, 179 | SST508 | STFNAM, STLNAM, STONAM, TCHNAX | Name assembly |
| 156 | STC742 | INNUMB, MAPP# | Detail view (CF03) |
| (47) | DAT508 | -- | Commented out (04094) |
| (106-111, 194-199) | TBLF03 / TBLF04 | 'TCLEVE' ... | Commented out (07098) |

---

*End of STC741 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC741_Void_Teacher_Leave_Application\**
*Document standard: Business View v2 | December 2026*

# STC705 -- Teacher Leave Application (Hour)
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
| Figure 4 | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 12.10 |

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

STC705CL/STC705 is the Teacher Leave Application (Hour) module. The controller STC705CL
authenticates the user (SGM580, minimum level 1) and then drives a five-stage on-screen
workflow: STC705 (teacher + hourly leave type), STC706 (leave period and hours entry),
STC713, STC711, and STC712 (final stage). The controller creates two temporary work files
(WRKTML and WRKREG with their logical views) under unique member names for the session and
removes all members when the workflow completes or is abandoned from stage 2.

STC705 (this document's primary program) is stage 1 only: a single screen where the user
selects the teacher and the leave type. It validates the teacher against the Teacher
Master, the leave type against the Leave Type table (must exist, be active, and be measured
in HOURS), checks that the teacher has entitlement setup (STCEMT) and an entitlement record
for the type (STCETL), and blocks the application when the teacher already has a
pending (status 'W') same-type leave at the signed-in user's default school. It performs
no database writes.

Only STC705CL, STC705 and STC705FM are in the staged source. Stages 2 to 5 (STC706,
STC713, STC711, STC712) and the leave type search (STC841) are "Not found" in staging;
their behaviour is documented only where the controller's parameter list proves it.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC705CL | CLP | 86 | BIBASSRC/SCSRC | Controller -- auth, workflow orchestration, work-file session management |
| STC705 | RPG OPM | 321 | BIBASSRC/SCSRC | Stage 1 -- teacher + leave type selection and validation |
| STC705FM | DDS DSPF | 64 | BIBASSRC/SCSRC | Display file (SCRN1) |

### 1.2 Scope

This document covers the staged members of the STC705 family (CLP, stage-1 RPG, DSPF) and
catalogues the call tree, including the unavailable stage programs STC706/STC713/STC711/
STC712 and the STC841 search. Their internal behaviour is out of scope (source not
staged) and is marked "Unable to determine from source code" where relevant.

---

## 2. Program Overview

### 2.1 STC705CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC705CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 86 |
| Purpose | Authenticate (SGM580, 'STC705', MINLVL=1); drive the five-stage workflow with roll-back; manage session work files WRKTML/WRKTMLL1 and WRKREG/WRKREGL1/WRKREGL5 |
| Entry Parameters | None (user profile via RTVUSRPRF) |
| External Calls | SGM580, STC705, MBRGET, ADDMBR, ADDLFMBR, STC706, STC713, STC711, STC712, ZAPMBR |
| Auth Check | SGM580 with MINLVL=1, PRGNM='STC705'; if CANCOD not 'OK', GOTO END |

Working variables passed between stages: &TCHR# (5,0), &ETYPE (2A), &LUNIT (1A), &LSDTE
(8,0), &LEDTE (8,0), &FTIME (4,0), &RMK (80A), &EFRYM (6,0); per-stage return keys &CMDKEY,
&CMDKEA, &CMDKEB, &CMDKEC.

### 2.2 STC705 -- Stage 1 RPG (Teacher + Leave Type)

| Attribute | Value |
|---|---|
| Program Name | STC705 |
| Program Type | OPM RPG (fixed format) |
| Library | BIBASSRC/SCSRC |
| Lines | 321 |
| Purpose | Select and validate the teacher and the hourly leave type for a new leave application |
| Entry Parameters | 4 -- INNUMB (5,0 school user number), TCHR# (out), ETYPE (out, 2A), CMDKEY (out, 2A) |
| Subroutines | RTRNAM (assemble teacher display name via SST508) |
| Files Accessed | STC705FM (WS), MENUCTL (R), STCEMT (R, K), STCMST (R, K), STCREL (R, K), STCAPLL1 (R, K), STCETL (R, K), STCLVT (R, K), SCHUALL1 (R, K) |
| External Calls | DAT508, DAT507, STC501, STC841, SST508 |

Header stamps: created 23 Jan 2013 (TEECH); 09 Oct 2013 (STCMSX->STCMST); 28 Nov 2013
(pending application block); 110714 (entitlement record check); 030914 (recompile for
STCREL fields); 180618 (hourly-only, leave type table, same-type/default-school pending
check).

### 2.3 STC705FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC705FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 64 |
| Record Formats | SCRN1 (24x80, DS3) |
| Screen Title | 'Teacher Leave Application (Hourly)' |
| Last Modified | 2018-09-07 by TAYLH (%%TS stamp) |

---

## 3. Functional Specification

### 3.1 STC705CL -- Authentication and Workflow Orchestration

| Field | Description |
|---|---|
| Function | STC705CL |
| Description | Authenticate the user and chain the five stage programs with roll-back and work-file cleanup |
| Trigger | Menu option |
| Processing | 1. RTVUSRPRF to &ASUSR. 2. CALL SGM580 ('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'STC705', &CANCOD, &STRNUM, &SPELVL); if &CANCOD not 'OK' -> END. 3. START1: CALL STC705 (&INNBR, &TCHR#, &ETYPE, &CMDKEY); if &CMDKEY='KA' -> END. 4. MBRGET -> &MBR; ADDMBR WRKTML &MBR; OVRDBF WRKTML MBR(&MBR); ADDLFMBR WRKTMLL1; OVRDBF WRKTMLL1. MBRGET -> &MBR1; ADDMBR WRKREG &MBR1; OVRDBF WRKREG; ADDLFMBR WRKREGL1 + OVRDBF; ADDLFMBR WRKREGL5 + OVRDBF (two logical views of the same physical member). 5. START2: CALL STC706 (&INNBR, &TCHR#, &LUNIT, &ETYPE, &LSDTE, &LEDTE, &FTIME, &RMK, &CMDKEA, &EFRYM); if &CMDKEA='KA' -> ZAP all five members, DLTOVR, GOTO START1. 6. START3: CALL STC713 (&INNBR, &TCHR#, &LUNIT, &ETYPE, &LSDTE, &LEDTE, &FTIME, &RMK, &CMDKEB); if 'KA' -> GOTO START2. 7. CALL STC711 (&INNBR, &TCHR#, &LUNIT, &ETYPE, &LSDTE, &LEDTE, &FTIME, &EFRYM, &RMK, &CMDKEC); if 'KA' -> GOTO START3. 8. CALL STC712 (&INNBR, &TCHR#, &LUNIT, &ETYPE, &LSDTE, &LEDTE, &FTIME, &RMK, &EFRYM). 9. CLEARF: ZAP all five members, DLTOVR WRKTML and WRKREG. 10. END. |
| Programs Called | SGM580, STC705, MBRGET, ADDMBR, ADDLFMBR, STC706, STC713, STC711, STC712, ZAPMBR |
| Error Conditions | Auth failure: silent exit |

### 3.2 STC705 -- Initial Setup (Mainline)

| Field | Description |
|---|---|
| Function | Mainline |
| Description | Screen header, system date, and entry into the SCRN1 loop |
| Processing | 1. CHAIN MENUCTL key 1 (CTLCTR, CTLSCR). 2. CALL DAT508 -> SCDATE (system date with century). 3. TIME -> TTIME. 4. CALL DAT507 (SCDATE, 'DMY' -> 'YMD') -> OTDATE -> CURDTE; CURYM = CURDTE. 5. GOTO START. |

### 3.3 STC705 -- SCRN1 Command Key Routing

| Field | Description |
|---|---|
| Function | SCRN1 routing |
| Description | Routes Cmd01 (exit), Cmd02 (teacher search), Cmd03 (leave type search), then runs the acceptance validation |
| Processing | KA: CMDKEY='KA', END (module ends). KB: CALL STC501 with TCHR#; if returned TCHR#=0 re-display; else CHAIN STCMST and (not-found path) EXSR RTRNAM. KC: MOVEL *BLANK EDESC; CALL STC841 PARM '88' XLVLTY; if XLVLTY blank re-display; else ETYPE=XLVLTY; CHAIN STCLVT; not-found: EDESC=SLVDSC. KH (CF08) and KI (CF09) handlers contain only commented-out legacy calls (SFC750 / SFC738) -- the keys do nothing. On any other key (Enter/Cmd07) run validation (3.4). |

### 3.4 STC705 -- Acceptance Validation (Enter/Cmd07)

| Field | Description |
|---|---|
| Function | Validation sequence |
| Processing | In order: 1. TCHR#=0 -> ERR,03, *IN21. 2. CHAIN STCMST: not found -> ERR,01, *IN21; found -> EXSR RTRNAM (SST508 -> TCHNAM). 3. ETYPE blank -> ERR,04, *IN22. 4. CHAIN STCLVT: not found -> ERR,05, EDESC cleared, *IN22; found -> EDESC=SLVDSC; SLVSTS not 'A' -> ERR,10, *IN22; SLVUOM not 'H' -> ERR,09, *IN22. 5. CHAIN STCEMT (TCHR#): not found -> ERR,06, *IN21/*IN22. 6. CHAIN STCETL (key list RTRCDE = TCHR# + ETYPE): not found -> ERR,08, *IN21/*IN22. 7. Pending guard: GOTLV=' '; resolve default school: XCHDFS='Y', CHAIN SCHUALL1 (INNUMB + XCHDFS); not found -> YTRNUM=0. SETLL STCAPLL1 (RTRCDE) loop: skip SAPSTS='V'; for each application, SETLL/READ STCREL: if SCRSTS='W' AND YTRNUM=SCCSTR -> GOTLV='Y', exit loops. GOTLV not blank -> ERR,07, *IN21/*IN22. 8. If Cmd07 not pressed: GOTO START (re-display). 9. CMDKEY='KG'; SETON LR (end program; controller advances to STC706). |

### 3.5 STC705 Subroutine RTRNAM

| Field | Description |
|---|---|
| Function | RTRNAM |
| Description | Build the teacher display name |
| Processing | CALL SST508 PARM (STFNAM, STLNAM, STONAM, TCHNAX 44); TCHNAM = TCHNAX. |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Controller (STC705CL) | Auth; stage chaining; roll-back; work-file session | Menu call | Authenticated user; stage transitions | SGM580, MBRGET/ADDMBR/ADDLFMBR/ZAPMBR, stage programs |
| Stage 1 screen controller (STC705 mainline) | SCRN1 display loop and key routing | Keystrokes | CMDKEY, TCHR#, ETYPE | MENUCTL, DAT508, DAT507 |
| Teacher validator | Teacher blank/existence checks; name assembly | TCHR# | Valid teacher; TCHNAM | STCMST, STC501, SST508 |
| Leave type validator | Type blank/existence/active/hourly checks; description | ETYPE | Valid hourly type; EDESC | STCLVT, STC841 |
| Entitlement gate | Master and per-type entitlement existence | TCHR#, ETYPE | Pass/fail | STCEMT, STCETL |
| Pending-leave guard | No pending same-type leave at user's default school | TCHR#, ETYPE, INNUMB | Pass/fail | STCAPLL1, STCREL, SCHUALL1 |
| Session work-file manager (CLP) | Create/cleanup temporary work-file members | Stage transitions | Isolated per-session work data | WRKTML, WRKREG |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. STC705CL retrieves the user profile and calls SGM580 (SCH, min level 1, program
   'STC705'). Failure ends the program silently.
2. STC705 opens (stage 1): chains MENUCTL, gets the system date (DAT508) and converts it
   to year-month-day (DAT507), displays SCRN1.
3. The user selects the teacher (Cmd02 search or direct entry) and the leave type (Cmd03
   search or direct entry) and presses Cmd07.
4. STC705 runs the nine-point validation (teacher, leave type, entitlements, pending
   guard). Any failure re-displays SCRN1 with the error; Cmd07 success returns CMDKEY='KG'
   to the controller.
5. The controller creates session members of WRKTML/WRKTMLL1 and WRKREG/WRKREGL1/
   WRKREGL5 and calls STC706 (stage 2) with teacher, leave type and the working-data
   variables.
6. Each subsequent stage (STC713, STC711, STC712) is called with the same working data; a
   cancel ('KA') from stage N+1 returns the user to stage N. Stage 5 (STC712) has no
   return key.
7. After STC712, the controller removes all session members (ZAPMBR) and releases the
   file overrides, then ends.

Stages 2 to 5 internals: Unable to determine from source code.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Teacher Leave Application Hour] --> B[STC705CL]
    B --> C{SGM580 auth OK}
    C -->|fail| Z[Exit silently]
    C -->|pass| D[STC705 stage 1 SCRN1]
    D -->|Cmd01| Z
    D -->|Cmd02| D1[STC501 teacher search]
    D1 --> D
    D -->|Cmd03| D2[STC841 leave type search]
    D2 --> D
    D -->|Enter or Cmd07| E{Validation chain}
    E -->|teacher blank| D
    E -->|teacher not found| D
    E -->|type blank| D
    E -->|type not in table| D
    E -->|type not active| D
    E -->|type not hourly| D
    E -->|no entitlement master| D
    E -->|no entitlement record| D
    E -->|pending same-type leave| D
    E -->|pass but no Cmd07| D
    E -->|pass with Cmd07| F[CLP creates WRKTML and WRKREG session members]
    F --> G[STC706 stage 2]
    G -->|cancel| H[ZAP work file members]
    H --> D
    G -->|continue| I[STC713 stage 3]
    I -->|cancel| G
    I -->|continue| J[STC711 stage 4]
    J -->|cancel| I
    J -->|continue| K[STC712 stage 5]
    K --> L[ZAP work file members]
    L --> M[End]
```

---

## 6. Decision Logic

### 6.1 Acceptance validation order (STC705)

| Step | Condition | Action |
|---|---|---|
| 1 | TCHR# = 0 | ERR,03, re-display |
| 2 | CHAIN STCMST not found | ERR,01, re-display |
| 3 | ETYPE blank | ERR,04, re-display |
| 4 | CHAIN STCLVT not found | ERR,05, EDESC cleared, re-display |
| 5 | SLVSTS not 'A' | ERR,10, re-display |
| 6 | SLVUOM not 'H' | ERR,09, re-display |
| 7 | CHAIN STCEMT not found | ERR,06, re-display |
| 8 | CHAIN STCETL not found (teacher + type key) | ERR,08, re-display |
| 9 | Pending 'W' detail of same type at user's default school | ERR,07, re-display |
| 10 | All pass, Cmd07 not pressed | Re-display SCRN1 |
| 11 | All pass, Cmd07 pressed | CMDKEY='KG', program ends |

### 6.2 Default school resolution (pending guard)

| Condition | Action |
|---|---|
| CHAIN SCHUALL1 (user number + 'Y') found | YTRNUM = default store number (SCCSTR comparison value) |
| CHAIN SCHUALL1 not found | YTRNUM = 0 (the pending detail comparison YTRNUM=SCCSTR then only matches a detail stored with school 0) |

### 6.3 Controller roll-back

| Stage return | Controller action |
|---|---|
| STC705 returns 'KA' | End program |
| STC706 returns 'KA' | ZAP members, DLTOVR, restart stage 1 |
| STC713 returns 'KA' | Restart stage 2 |
| STC711 returns 'KA' | Restart stage 3 |
| STC712 returns | Cleanup (CLEARF) and end |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Unauthenticated | SGM580 not 'OK' | Program end (silent) |
| Stage 1 (SCRN1) | Stage programs return / program start | Waiting on SCRN1 |
| Stage 1 validation failed | Any ERR condition | Stage 1 (error shown) |
| Stage 1 accepted | All checks pass + Cmd07 | Work files created; Stage 2 |
| Stage 2 | STC706 runs | Cancel -> Stage 1 (after cleanup); continue -> Stage 3 |
| Stage 3 | STC713 runs | Cancel -> Stage 2; continue -> Stage 4 |
| Stage 4 | STC711 runs | Cancel -> Stage 3; continue -> Stage 5 |
| Stage 5 | STC712 runs | Cleanup; module end |

---

## 8. Business Rules

Embedded from `STC705-Business-Rules-Wiki.md` (full list):

| ID | Rule | Source |
|---|---|---|
| BR-001 | Only registered School Users can open the module; the gate is SGM580 with program 'STC705'; failure ends the program silently | STC705CL lines 36-39 |
| BR-002 | Minimum access level 1, hardcoded in the controller | STC705CL line 7 |
| BR-003 | Five-stage workflow with one-step roll-back on cancel; only stage 1 can end the module | STC705CL START1-START3 |
| BR-004 | Session work files WRKTML/WRKTMLL1/WRKREG/WRKREGL1/WRKREGL5 created per session with unique members; removed on completion and on stage-2 cancel | STC705CL lines 47-65, 71-78, 98-104 |
| BR-005 | Teacher number must not be zero | STC705 lines 165-168 |
| BR-006 | Teacher must exist in the Teacher Master (STCMST) | STC705 lines 170-175 |
| BR-007 | Leave type must not be blank | STC705 lines 190-193 |
| BR-008 | Leave type must exist in the Leave Type table (STCLVT) | STC705 lines 195-201 |
| BR-009 | Leave type must be active (status 'A') | STC705 lines 204-208 |
| BR-010 | Leave type unit of measure must be Hour ('H') -- hourly module only | STC705 lines 209-213; stamp 180618 |
| BR-011 | Teacher must have a Teacher Leave Entitlement Master record (STCEMT) | STC705 lines 235-240 |
| BR-012 | Teacher must have an entitlement record (STCETL) for teacher + leave type | STC705 lines 243-248; stamp 110714 |
| BR-013 | No new application while a pending ('W') same-type leave exists at the user's default school; voided applications ignored | STC705 lines 252-279; stamps 28 Nov 2013, 180618 |
| BR-014 | Teacher display name assembled from Teacher Master via SST508 | STC705 RTRNAM, lines 298-306 |
| BR-015 | System date fetched with century (DAT508) and converted to year-month-day (DAT507) | STC705 lines 65-75 |
| BR-006a | Teacher quit-date ("no longer ACTIVE") check is commented out at this stage; where it now runs is Unable to determine from source code | STC705 lines 178-182 (commented) |

---

## 9. User Stories

Embedded from `STC705-User-Stories.md` (full list):

### US-001 | Secure Access to Teacher Leave Application (Hour)

**As a** school administrator, **I want to** be sure that only authorised school staff can
open the module, **so that** teacher leave records are protected from unauthorised
changes.

Acceptance criteria:
- Only School Users with the required access level (min 1) for 'STC705' are let in.
- Authorised users get the SCRN1 screen; unauthorised users return to the menu silently.

### US-002 | Pick the Teacher for the Leave Application

**As a** school administrator, **I want to** select the teacher by number or search,
**so that** the application is recorded against the right person.

Acceptance criteria:
- Typed number shows the teacher name (assembled from the teacher master).
- Cmd02 opens the teacher search; selection fills number + name; search cancel re-displays.
- Blank number on Cmd07 -> "Teacher# cannot be BLANK."; unknown number -> "Teacher Record
  not exist, please check."

### US-003 | Pick a Valid Hourly Leave Type

**As a** school administrator, **I want to** choose the leave type from the approved list,
**so that** only existing, active, hourly leave types can be applied.

Acceptance criteria:
- Cmd03 opens the leave type search; selection fills type + description.
- Blank type -> "Leave Type must not be BLANK."; unknown type -> "Invalid Entitlement
  Type entered."; inactive -> "Leave type is not active.Not allow to apply."; non-hourly
  -> "Leave type must be HOURLY."

### US-004 | Be Stopped When the Teacher Cannot Apply

**As a** school administrator, **I want to** be stopped at the first screen if the
teacher has no entitlement setup, **so that** I do not waste time on a teacher who cannot
take leave.

Acceptance criteria:
- No entitlement master record -> "Teacher Leave Entitlement Record not SETUP, please
  check."
- No entitlement record for the type -> "Teacher Leave Entitlement Record not exist,
  please check."

### US-005 | Be Stopped When a Same-Type Leave Is Already Pending

**As a** school administrator, **I want to** be prevented from creating a duplicate
pending application, **so that** approvers do not receive overlapping requests.

Acceptance criteria:
- Pending ('W') same-type detail at my default school -> "Teacher has Leave Pending for
  Approval in your school."
- Voided applications do not block; pending at another school does not block.

### US-006 | Continue the Application Through the Later Stages

**As a** school administrator, **I want to** continue from stage 1 into the period/hours
stage and then through the remaining stages, **so that** the application completes in one
session.

Acceptance criteria:
- Cmd07 with all validations passing opens stage 2 (STC706) with teacher, leave type and
  working data (class unit, start/end dates, fee time, remarks, entitlement year-month).
- Stages 3-5 follow in order (STC713, STC711, STC712). Stage internals: Unable to
  determine from source code.

### US-007 | Cancel or Step Back Without Leaving Half-Used Temporary Data

**As a** school administrator, **I want** cancel from a later stage to return one stage
and quit from stage 1 to clean up, **so that** no temporary session data is left behind.

Acceptance criteria:
- Stage 2 cancel -> members removed, back to stage 1. Stage 3 cancel -> stage 2. Stage 4
  cancel -> stage 3. Full completion -> members removed, module ends. Cmd01 on stage 1
  ends the module.

---

## 9A. Embedded ERD (Business View)

Full ERD content embedded from `STC705-ERD.md`.

> **Module:** Teacher Leave Application (Hour) (STC705CL / STC705)
> **Physical Files:** STCAPL, STCREL, STCMST, STCEMT, STCETL, STCLVT, SCHUALL1, MENUCTL, WRKTML, WRKREG

### Entity Overview

Stage 1 of the module reads eight database files. The central transactional entities --
Leave Application (STCAPL) and Leave Application Detail (STCREL) -- are created in later
workflow stages (STC706-STC712, sources not staged); stage 1 only reads them for the
pending-leave guard.

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Teacher | STCMST | Teacher Number | Existence check + display name (read) |
| Leave Type | STCLVT | Leave Type (2A) | Existence / active / hourly checks + description (read) |
| Teacher Leave Entitlement Master | STCEMT | Teacher Number | Setup check -- teacher must have entitlement setup (read) |
| Leave Entitlement | STCETL | Teacher Number + Leave Type | Entitlement record check (read) |
| Leave Application | STCAPL | Application Number (logical STCAPLL1 used by teacher + type) | Pending-leave guard (read) |
| Leave Application Detail | STCREL | Application Number (+ class) | Pending-leave guard; school of relieved class (read) |
| School User | SCHUALL1 | User Number + flag 'Y' | Resolves the signed-in user's default school (read) |
| System Control | MENUCTL | positional (key 1) | Screen header text (read) |
| Session Work File A | WRKTML (+ WRKTMLL1) | member-qualified per session | Temporary data between stages 2-5 (definition not staged) |
| Session Work File B | WRKREG (+ WRKREGL1, WRKREGL5) | member-qualified per session | Temporary data between stages 2-5 (definition not staged) |

---

### ERD Diagrams

> **Note:** Entity names below are business terms. Physical file names appear only in the
> metadata block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Leave Application Core Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER {
        number TeacherNumber PK
        string TeacherName
    }
    LEAVE_TYPE {
        string LeaveType PK
        string LeaveDescription
        char Status
        char UnitOfMeasure
    }
    TEACHER_LEAVE_ENTITLEMENT_MASTER {
        number TeacherNumber PK
    }
    LEAVE_ENTITLEMENT {
        number TeacherNumber PK
        string LeaveType PK
        number PeriodFromYM
        number PeriodToYM
    }
    LEAVE_APPLICATION {
        number ApplicationNumber PK
        number TeacherNumber FK
        string LeaveType FK
        number StartDate
        number EndDate
        char Status
    }
    LEAVE_APPLICATION_DETAIL {
        number ApplicationNumber PK
        string DetailStatus
        number SchoolNumber
    }
    SCHOOL_USER {
        number UserNumber PK
        number DefaultSchoolNumber
    }
    TEACHER ||--o{ LEAVE_APPLICATION : "applies for"
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER ||--o| TEACHER_LEAVE_ENTITLEMENT_MASTER : "has setup"
    TEACHER ||--o{ LEAVE_ENTITLEMENT : "entitled per type"
    LEAVE_TYPE ||--o{ LEAVE_ENTITLEMENT : "categorises"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    SCHOOL_USER }o--o{ LEAVE_APPLICATION_DETAIL : "default school pending check"
```

> **Rendering note:** one figure; keep the base64-encoded URL under ~950 characters when
> rendered separately (split if necessary).

---

### Entity Definitions

Field lists below are limited to what the staged program sources prove. For files whose
definitions are NOT staged (STCAPL, STCREL, STCEMT, STCETL, WRKTML, WRKREG), fields are
those referenced by STC705, STC741 and STC743 source; the full layout is "Unable to
determine from source code".

### 9A.1 Teacher (STCMST)

Chained by Teacher Number. Provides existence and the three name parts used by SST508 to
build the display name.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Primary key |
| Family Name / Last Name / Other Name | Character | Name parts (STFNAM, STLNAM, STONAM) |

Complete layout: Unable to determine from source code (file definition not staged).

### 9A.2 Leave Type (STCLVT)

Chained by Leave Type (2 characters).

| Field | Type | Business meaning |
|---|---|---|
| Leave Type | Character 2 | Key |
| Leave Description | Character 35 (SLVDSC) | Shown on SCRN1 |
| Status | Character 1 (SLVSTS) | 'A' = active |
| Unit of Measure | Character 1 (SLVUOM) | 'H' = hour; only unit accepted by this module |

### 9A.3 Teacher Leave Entitlement Master (STCEMT)

Chained by Teacher Number only in STC705 (existence check). Fields: Unable to determine
from source code (definition not staged).

| Field | Type | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Key (as chained by STC705) |

### 9A.4 Leave Entitlement (STCETL)

Chained by Teacher Number + Leave Type (key list RTRCDE in STC705). Field names
referenced elsewhere in the leave family (STC743): period from/to year-month, forward
adjustment, entitlement, utilisation, pre-allocated, pending, balance.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Key part 1 |
| Leave Type | Character 2 | Key part 2 |
| Period From Year-Month (STESYM) | Numeric 6,0 | Entitlement period start (YYYYMM) |
| Period To Year-Month (STEEYM) | Numeric 6,0 | Entitlement period end (YYYYMM) |
| Forward / Adjustment (STEDFADJ, STEADJ) | Numeric | Adjusted forward entitlement |
| Leave Entitled (STEENT) | Numeric | Entitled amount |
| Utilised (STEUTL) | Numeric | Used amount |
| Pre-allocated (STEPST) | Numeric | Pre-allocated amount |
| Update audit (STELUD/STELUT/STELUB) | -- | Last update date/time/by |

Complete layout: Unable to determine from source code (definition not staged).

### 9A.5 Leave Application (STCAPL)

Header of a leave application. Read by STC705 via the logical view STCAPLL1 (positioned
by teacher number + leave type); written in later workflow stages (and by STC741 for
voiding).

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Application Number (SAPPNO) | Numeric 8,0 | Key |
| Teacher Number (SAPTC#) | Numeric 5,0 | Teacher on leave |
| Leave Type (SAPLVT) | Character 2 | Leave type applied |
| Day/Hour Type Flag (SAPLDH) | Character 1 | 'D' = day type (skip day-type balance logic in STC743) |
| Start Date (SAPSDT) | Numeric 8,0 | YYYYMMDD |
| End Date (SAPEDT) | Numeric 8,0 | YYYYMMDD |
| Status (SAPSTS) | Character 1 | 'W' waiting, 'C' completed, 'V' voided (values seen in STC741/STC743) |
| Remarks (SAPRMK) | Character 80 | Free text |
| Pending Hours (SAPTHR) | Numeric | Referenced in commented-out STC741 code |
| Created By/Date/Time (SAPCSM/SAPCDT/SAPCTI) | -- | Creation audit |
| Cancel By/Date/Time (SAPCCM/SAPCCD/SAPCCT) | -- | Void audit (written by STC741) |

Complete layout: Unable to determine from source code (definition not staged).

### 9A.6 Leave Application Detail (STCREL)

One detail per relieved class/line of an application. Read by STC705 (status 'W' =
pending) and updated by STC741 (void).

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Application Number (SAPPNO) | Numeric 8,0 | Key part 1 (scan key) |
| Class Number | Numeric | Relieved class (second key part implied by STCRELL5 chain on app + class in STC743) |
| Status (SCRSTS) | Character 1 | 'W' waiting, 'V' voided (also 'C'/'A' referenced in commented-out STC743 code) |
| Pay Relief Status (SCRPST) | Character 1 | Set to 'V' by STC741 (270121 amendment) |
| School Number (SCCSTR) | Numeric 3,0 | School of the relieved class |
| Update/void audit (SCPUID/SCPUDT/SCPUTI, SCPVID/SCPVDT/SCPVTI) | -- | Updated by, voided by |

Complete layout: Unable to determine from source code (definition not staged).

### 9A.7 School User (SCHUALL1)

Logical view used to resolve the signed-in user's default school: chain key = user number
+ 'Y'; returns the default store number (YTRNUM). Fields: Unable to determine from source
code beyond this usage.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| User Number | Numeric 5,0 | Key part 1 |
| Flag | Character 1 | 'Y' record holds the default |
| Default School Number | Numeric 3,0 | Used in the pending-leave guard |

### 9A.8 System Control (MENUCTL)

Screen header (centred system name + footer title). Single control record; read at
startup. (CTLSRC utility file.)

### 9A.9 Session Work Files (WRKTML, WRKREG + logicals)

Created per session by the controller with unique member names; business meaning and
layouts: Unable to determine from source code (definitions not staged). WRKREG is the
same physical file name used by an unrelated student module (SST930) in the staged
library; the STC705CL context strongly implies a teacher-relief working register, but
this is not provable from the staged source.

---

### Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign keys are
evidenced.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher | Leave Application | STCMST -> STCAPL | One-to-many | Confirmed (usage) | STC705 chains STCAPLL1 by teacher number + leave type; STC741 loads the teacher from the application header. |
| R-002 | Leave Application | Leave Application Detail | STCAPL -> STCREL | One-to-many | Confirmed (usage) | STC741/STC705 position STCREL by application number. |
| R-003 | Teacher | Teacher Leave Entitlement Master | STCMST -> STCEMT | One-to-one (setup) | Confirmed (usage) | STC705 chains STCEMT by teacher number as a setup gate. |
| R-004 | Teacher | Leave Entitlement | STCMST -> STCETL | One-to-many (per leave type/period) | Confirmed (usage) | STC705 chains STCETL on teacher + leave type. |
| R-005 | Leave Type | Leave Entitlement / Leave Application | STCLVT -> STCETL, STCAPL | One-to-many | Confirmed (usage) | Leave type is the second key part of STCETL and a field on STCAPL; STC705 validates the type against STCLVT. |
| R-006 | School User | Leave Application Detail | SCHUALL1 -> STCREL | Many-to-many (guard) | Inferred (usage) | The pending guard compares the detail's school (SCCSTR) with the user's default school resolved from SCHUALL1. |
| R-007 | System Control | (screens) | MENUCTL | Screen header | Confirmed | Read at program start for the header/footer text. |

---

### Key Design Notes

| Note | Detail |
|---|---|
| No staged definitions for the core transaction files | STCAPL, STCREL, STCEMT, STCETL, WRKTML, WRKREG are referenced but their DDS definitions are not in the staged library. Entity layouts above are inferred from program usage only. |
| Pending guard uses a logical view | STC705 reads STCAPL through STCAPLL1 positioned on teacher + leave type; details are then scanned per application number. |
| Voided applications are excluded from the guard | Only detail records with status 'W' at the user's default school block a new application. |
| Work files are session-scoped by member name | The CLP creates unique members (MBRGET) and overrides the files; logical members (WRKTMLL1, WRKREGL1, WRKREGL5) are added and overridden as well, then all members are removed (ZAPMBR). |
| Read-only stage 1 | STC705 takes no update locks; all of its file opens are read. All writes happen in stages 2-5 (not staged). |
| STCMSX is the older teacher file | The sibling module STC746 still reads the older teacher file STCMSX for the display name; STC705 uses STCMST (amendment 09 Oct 2013). |

---


## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number (accept) | Not zero | ERR,03 |
| V-002 | SCRN1 | Teacher Number (accept) | Exists in STCMST | ERR,01 |
| V-003 | SCRN1 | Leave Type (accept) | Not blank | ERR,04 |
| V-004 | SCRN1 | Leave Type (accept) | Exists in STCLVT | ERR,05 |
| V-005 | SCRN1 | Leave Type (accept) | Status 'A' | ERR,10 |
| V-006 | SCRN1 | Leave Type (accept) | Unit of measure 'H' | ERR,09 |
| V-007 | SCRN1 | Teacher (accept) | STCEMT record exists | ERR,06 |
| V-008 | SCRN1 | Teacher + Leave Type (accept) | STCETL record exists | ERR,08 |
| V-009 | SCRN1 | Teacher + Leave Type (accept) | No 'W' detail of same type at user's default school | ERR,07 |

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Teacher | Staff member who takes leave | Teacher Number, name parts | STCMST | Existence check; name assembly |
| Leave Type | Approved leave classification | Type, description, status, unit | STCLVT | Type validation (active, hourly) |
| Teacher Leave Entitlement Master | Per-teacher setup flag | Teacher Number | STCEMT | Setup gate |
| Leave Entitlement | Entitlement amount per teacher/type/period | Teacher, type, period, amounts | STCETL | Record-existence gate |
| Leave Application | One application header | Number, teacher, type, dates, status, remarks | STCAPL | Pending guard (read) |
| Leave Application Detail | Relieved class lines | Number, class, status, school | STCREL | Pending guard (read) |
| School User | Signed-in school user | User number, default school | SCHUALL1 | Default school resolution |
| Session Work Data | Temporary per-session records | (definition not staged) | WRKTML, WRKREG | Carried between stages 2-5 |

---

## 12. Database Analysis

Files 12.1-12.8: see `STC705-ERD.md` Section 3 for the full field tables (layouts for
STCAPL/STCREL/STCEMT/STCETL/WRKTML/WRKREG are inferred from program usage because their
definitions are not staged).

### 12.1 STCMST -- Teacher Master
Chained by Teacher Number; provides existence and name parts (STFNAM/STLNAM/STONAM).

### 12.2 STCLVT -- Leave Type
Keyed on 2-character leave type; fields used: SLVDSC (description), SLVSTS (status),
SLVUOM (unit of measure).

### 12.3 STCEMT -- Teacher Leave Entitlement Master
Chained by Teacher Number only; layout: Unable to determine from source code.

### 12.4 STCETL -- Leave Entitlement
Chained by Teacher Number + Leave Type (key list RTRCDE); amount/period fields inferred
from STC743 usage (see ERD doc 3.4).

### 12.5 STCAPL -- Leave Application Header
Read via logical STCAPLL1 positioned on teacher + leave type; fields used: SAPSTS,
SAPPNO; full layout via ERD doc 3.5.

### 12.6 STCREL -- Leave Application Detail
Read by application number; fields used: SCRSTS, SCCSTR; full layout via ERD doc 3.6.

### 12.7 SCHUALL1 -- School User (default school)
Chained on user number + 'Y'; returns default store number.

### 12.8 MENUCTL -- System Control
Single control record for screen header/footer.

### 12.9 WRKTML / WRKREG (+ WRKTMLL1, WRKREGL1, WRKREGL5)
Session work files; member-qualified per application; layout: Unable to determine from
source code.

### 12.10 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER ||--o{ LEAVE_APPLICATION : "applies for"
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER ||--o| TEACHER_LEAVE_ENTITLEMENT_MASTER : "has setup"
    TEACHER ||--o{ LEAVE_ENTITLEMENT : "entitled per type"
    LEAVE_TYPE ||--o{ LEAVE_ENTITLEMENT : "categorises"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    SCHOOL_USER }o--o{ LEAVE_APPLICATION_DETAIL : "default school pending check"
```

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup (CLP) | IBM i user profile | SGM580 auth | &INNBR (school user number) |
| Stage 1 start | &INNBR | MENUCTL chain; DAT508; DAT507 | Screen header; current date (YMD) |
| Teacher search | (none) | STC501 popup | TCHR# |
| Leave type search | (none) | STC841 popup, level '88' | ETYPE, EDESC via STCLVT |
| Accept validation | TCHR#, ETYPE | STCMST/STCLVT/STCEMT/STCETL chains; STCAPLL1+STCREL pending scan; SCHUALL1 default school | Pass or error; CMDKEY |
| Work-file creation | -- | MBRGET/ADDMBR/ADDLFMBR/OVRDBF | Session members ready |
| Stage 2 | &INNBR, &TCHR#, &ETYPE | STC706 (not staged) | &LUNIT, &LSDTE, &LEDTE, &FTIME, &RMK, &EFRYM, &CMDKEA |
| Stages 3-5 | same working data | STC713, STC711, STC712 (not staged) | Stage completion |
| Cleanup | -- | ZAPMBR x5; DLTOVR | Session removed |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Teacher + Leave Type (STC705FM, record format: SCRN1)

**Screen identifier:** `STC705` (row 1, column 2, WHITE)
**Title:** `Teacher Leave Application (Hourly)` (row 2, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 2 | 'STC705' | Literal | Program identifier |
| 1 | 18 | CTLCTR (40A) | Output | System name centred (Reverse Image, WHITE) |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date, YELLOW, EDTWRD('  /  /    ') |
| 2 | 18 | 'Teacher Leave Application (Hourly)' | Literal | Reverse Image WHITE |
| 2 | 65 | 'Time:' / 2,71 TIME | Output | Current time, YELLOW |
| 8 | 12 | 'Teacher#...:' | Literal | WHITE |
| 8 | 25 | TCHR# (5Y,0) | Input | *IN21: Reverse Image + Position Cursor; YELLOW |
| 8 | 31 | TCHNAM (40A) | Output | Teacher display name |
| 10 | 12 | 'Leave Type :' | Literal | WHITE |
| 10 | 25 | ETYPE (2A) | Input | *IN22: Reverse Image + Position Cursor; TURQUOISE |
| 10 | 28 | EDESC (35A) | Output | Leave description, BLUE |
| 20 | 12 | ERROR (60A) | Output | Error message, RED |
| 21 | 2 | CTLSCR (78A) | Output | Screen footer (underline) |
| 22 | 2 | 'Cmd 01=Return' | Literal | WHITE |
| 22 | 31 | 'Cmd 02=SrchTeacher' | Literal | WHITE |
| 22 | 67 | 'Cmd 07=Accept' | Literal | RED |
| 23 | 31 | 'Cmd 03=Srch Leave Type' | Literal | WHITE |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | End module (CMDKEY='KA') |
| CF02 | KB | Teacher search (STC501) |
| CF03 | KC | Leave type search (STC841, level '88') |
| CF07 | KG | Accept (run validation; pass -> stage 2) |
| CF09 | KI | Declared in DDS; no handler in RPG -- falls through to the validation path |
| CF08 | KH | Handled in RPG with a commented-out body (legacy SFC750); does nothing |

---

## 15. Reports

No report is produced by the staged members. Stage 5 (STC712) may produce output; Unable
to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC705CL | School User authentication (MINLVL=1, PRGNM='STC705') | Available |
| STC705 | STC705CL | Stage 1 (this module) | Available |
| MBRGET | STC705CL | Next work-file member name | Available (CTLSRC) |
| ADDMBR | STC705CL | Add work-file member | Available (CTLSRC) |
| ADDLFMBR | STC705CL | Add logical work-file member | Available (CTLSRC) |
| ZAPMBR | STC705CL | Remove work-file members | Available (CTLSRC) |
| STC706 | STC705CL | Stage 2 -- leave period/hours entry | Not found |
| STC713 | STC705CL | Stage 3 | Not found |
| STC711 | STC705CL | Stage 4 | Not found |
| STC712 | STC705CL | Stage 5 (final) | Not found |
| DAT508 | STC705 | System date with century | Available |
| DAT507 | STC705 | Date conversion DMY->YMD | Available (CTLSRC) |
| STC501 | STC705 (CF02) | Common teacher search | Available |
| STC841 | STC705 (CF03) | Leave type search, level '88' | Not found |
| SST508 | STC705 (RTRNAM) | Name assembly | Available |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC705FM | STC705 | Stage-1 screen (SCRN1) |
| (stages 2-5 display files) | STC706/STC713/STC711/STC712 | Not staged |

---

## 17. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Teacher Record not exist, please check." | CHAIN STCMST not found | SCRN1 row 20, *IN21 |
| ERR,2 | "Teacher is no longer ACTIVE." | Defined; not used by active code (check commented out) | -- |
| ERR,3 | "Teacher# cannot be BLANK." | TCHR# = 0 on accept | SCRN1 row 20, *IN21 |
| ERR,4 | "Leave Type must not be BLANK." | ETYPE blank on accept | SCRN1 row 20, *IN22 |
| ERR,5 | "Invalid Entitlement Type entered." | CHAIN STCLVT not found | SCRN1 row 20, *IN22 |
| ERR,6 | "Teacher Leave Entitlement Record not SETUP, please check." | CHAIN STCEMT not found | SCRN1 row 20, *IN21/*IN22 |
| ERR,7 | "Teacher has Leave Pending for Approval in your school." | Pending 'W' detail, same type, user's default school | SCRN1 row 20, *IN21/*IN22 |
| ERR,8 | "Teacher Leave Entitlement Record not exist, please check." | CHAIN STCETL not found | SCRN1 row 20, *IN21/*IN22 |
| ERR,9 | "Leave type must be HOURLY." | SLVUOM not 'H' | SCRN1 row 20, *IN22 |
| ERR,10 | "Leave type is not active.Not allow to apply." | SLVSTS not 'A' | SCRN1 row 20, *IN22 |

ERR array: 15 elements x 60 characters. *IN21 drives TCHR# highlight; *IN22 drives ETYPE
highlight (Reverse Image + Position Cursor).

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 in STC705CL, MINLVL=1, PRGNM='STC705' | Silent failure |
| Access level | Hardcoded 1 | Source change required to alter |
| Record locking | None in stage 1 (all reads) | Writes occur in stages 2-5 |
| Duplicate application control | Pending-leave guard, scoped to user's default school | See BR-013 |
| Audit | Not performed in stage 1 | Creation audit fields on STCAPL are written in later stages (STC741 void code shows the pattern) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    A[STC705CL] --> B[SGM580 auth]
    A --> C[STC705 stage 1]
    A --> D[MBRGET]
    A --> E[ADDMBR]
    A --> F[ADDLFMBR]
    A --> G[ZAPMBR]
    A --> H[STC706 stage 2]
    A --> I[STC713 stage 3]
    A --> J[STC711 stage 4]
    A --> K[STC712 stage 5]
    C --> L[DAT508]
    C --> M[DAT507]
    C --> N[STC501 teacher search]
    C --> O[STC841 leave type search]
    C --> P[SST508 name assembly]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC705CL | SGM580 | Authentication | Program entry |
| STC705CL | STC705 | Stage 1 | After auth (and after stage-2 cancel) |
| STC705CL | MBRGET / ADDMBR / ADDLFMBR | Work-file member creation | After stage 1 accept |
| STC705CL | STC706 | Stage 2 | After work files created |
| STC705CL | STC713 | Stage 3 | After stage 2 continues |
| STC705CL | STC711 | Stage 4 | After stage 3 continues |
| STC705CL | STC712 | Stage 5 | After stage 4 continues |
| STC705CL | ZAPMBR | Work-file member removal | Stage-2 cancel and after stage 5 |
| STC705 | DAT508 | System date with century | Mainline |
| STC705 | DAT507 | DMY->YMD conversion | Mainline |
| STC705 | STC501 | Teacher search | CF02 |
| STC705 | STC841 | Leave type search | CF03 |
| STC705 | SST508 | Teacher name assembly | Teacher resolved (RTRNAM) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    subgraph Controller
    CLP[STC705CL]
    end
    subgraph Stages
    S1[STC705 + STC705FM]
    S2[STC706 not staged]
    S3[STC713 not staged]
    S4[STC711 not staged]
    S5[STC712 not staged]
    end
    subgraph Search
    T501[STC501]
    T841[STC841 not staged]
    end
    subgraph Utilities
    AUTH[SGM580]
    D508[DAT508]
    D507[DAT507]
    N508[SST508]
    WF[MBRGET / ADDMBR / ADDLFMBR / ZAPMBR]
    end
    subgraph Data
    F1[STCMST / STCLVT / STCEMT / STCETL]
    F2[STCAPL / STCREL via STCAPLL1]
    F3[SCHUALL1 / MENUCTL]
    F4[WRKTML / WRKREG + logicals]
    end
    CLP --> AUTH
    CLP --> S1
    CLP --> S2
    CLP --> S3
    CLP --> S4
    CLP --> S5
    CLP --> WF
    S1 --> T501
    S1 --> T841
    S1 --> D508
    S1 --> D507
    S1 --> N508
    S1 --> F1
    S1 --> F2
    S1 --> F3
    CLP --> F4
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC705CL | CLP | Controller | Available |
| STC705 | RPG OPM | Stage 1 | Available |
| STC705FM | DSPF | Stage-1 screen | Available |
| STC706 / STC713 / STC711 / STC712 | RPG OPM | Stages 2-5 | Not found |
| STC501 | RPG OPM | Teacher search | Available |
| STC841 | RPG OPM | Leave type search | Not found |
| SGM580 | RPG OPM | Auth gate | Available |
| DAT508 / DAT507 | RPG OPM | Date utilities | Available |
| SST508 | RPG OPM | Name assembly | Available |
| MBRGET/ADDMBR/ADDLFMBR/ZAPMBR | CL/RPG | Work-file management | Available (CTLSRC) |
| STCMST, STCLVT | PF | Teacher, leave type | Available |
| STCEMT, STCETL, STCAPL, STCREL | PF/LF | Entitlement + application | Available (definitions not staged for EM/ETL/APL/REL; program usage confirmed) |
| SCHUALL1, MENUCTL | LF/PF | User default school; header | Available |
| WRKTML, WRKREG (+ L1/L5) | PF/LF | Session work files | Not found (definitions) |

---

## 21. Logical Architecture

Standard JDA two-tier architecture:

**Tier 1 -- Controller (CLP):** STC705CL owns authentication, stage orchestration,
roll-back, and session work-file lifecycle. No business validation lives in the CLP.

**Tier 2 -- Stage programs (OPM RPG):** Each stage is a monolithic OPM RPG program. Stage
1 (STC705) contains all screen logic, file I/O, and validation for the teacher/type
selection. Stages 2-5 are the same style; sources not staged.

**Shared services:** SGM580 (auth), DAT508/DAT507 (dates), STC501/STC841 (searches),
SST508 (naming), MBRGET/ADDMBR/ADDLFMBR/ZAPMBR (work-file session management).

**Data tier:** Reference masters (STCMST, STCLVT, STCEMT, STCETL), transactional files
(STCAPL, STCREL) written in later stages, and CLP-managed session work files.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | Workflow + stage-1 validation flow |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.10 | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| STC705CL lines | 86 |
| STC705 lines | 321 |
| STC705 subroutines | 1 (RTRNAM) |
| STC705 external calls | 5 (DAT508, DAT507, STC501, STC841, SST508) |
| STC705 files | 9 (STC705FM, MENUCTL, STCEMT, STCMST, STCREL, STCAPLL1, STCETL, STCLVT, SCHUALL1) |
| Indicators used | *IN21, *IN22, *IN91, *IN94, *IN95, *IN96, *IN98, KA, KB, KC, KG, KH, KI, LR |
| Error messages | 10 defined (9 used by active code; ERR,2 dead) |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| CLP-owned session work files | Five file members (2 physical, 3 logical) are created, overridden, and torn down by the CLP per application. WRKREGL1 and WRKREGL5 are two logical views of the same WRKREG member. |
| Staged parameter passing | All stage-to-stage data flows through CLP *CHAR/*DEC variables (not work files) for the header data; the work files carry the heavier class/relief detail (layout unknown). |
| Roll-back by GOTO | Cancel semantics are implemented as GOTO to the previous stage label; there is no stack. |
| Enter re-displays | In STC705, passing validation without Cmd07 returns to the screen (NKG GOTO START); only Cmd07 advances. |
| Search-then-validate | Cmd02/Cmd03 popups fill the fields, but the full validation always re-runs on accept. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STC706, STC713, STC711, STC712 | Not found in staged source (mirror of BIBASSRC) |
| STC841 | Not found in staged source |
| WRKTML, WRKREG, WRKTMLL1, WRKREGL1, WRKREGL5 definitions | Not found in staged source |
| STCEMT, STCETL, STCAPL, STCREL, STCAPLL1 definitions | Not found in staged source (program usage only) |
| DSPF for stages 2-5 | Not found in staged source |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| STC705 lines 126-140, 216-228, 231 | Legacy TBLF03/TBLF04 leave-type table calls replaced by STCLVT chain (180618 amendment). |
| STC705 lines 146-149 (KH block) | Cmd08 handler body is entirely commented out (legacy CALL SFC750 "Void Class + All detail"); the key is now a no-op. |
| STC705 lines 156-158 (KI block) | Cmd09 handler body is entirely commented out (legacy CALL SFC738 "Add CLASS RECORD"); the key is now a no-op. |
| STC705 lines 178-182 | Teacher quit-date / "no longer ACTIVE" check (ERR,02) commented out (110714 block area); ERR,02 is a dead message. |
| STC705CL line 4 | Declared variables &FLAG, &CMD, &NAME, &INCNTR are unused (standard family template). |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| STCMST | BIBASSRC/SCSRC | PF | Teacher master | Available |
| STCLVT | BIBASSRC/SCSRC | PF | Leave type table | Available |
| STCEMT | BIBASSRC/SCSRC | PF | Entitlement master | Available (definition not staged) |
| STCETL | BIBASSRC/SCSRC | PF | Leave entitlement | Available (definition not staged) |
| STCAPL | BIBASSRC/SCSRC | PF | Leave application header | Available (definition not staged) |
| STCAPLL1 | BIBASSRC/SCSRC | LF | Application by teacher+type | Available (definition not staged) |
| STCREL | BIBASSRC/SCSRC | PF | Leave application detail | Available (definition not staged) |
| SCHUALL1 | BIBASSRC/SCSRC | LF | School user default school | Available |
| MENUCTL | BIBASSRC/CTLSRC | PF | Screen header | Available (CTLSRC) |
| WRKTML / WRKTMLL1 | Unknown | PF/LF | Session work file | Not found |
| WRKREG / WRKREGL1 / WRKREGL5 | Unknown | PF/LF | Session work file | Not found |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| STC705CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| STC705 | BIBASSRC/SCSRC | RPG OPM | Stage 1 | Available |
| STC706 | Unknown | RPG OPM | Stage 2 | Not found |
| STC713 | Unknown | RPG OPM | Stage 3 | Not found |
| STC711 | Unknown | RPG OPM | Stage 4 | Not found |
| STC712 | Unknown | RPG OPM | Stage 5 | Not found |
| STC841 | Unknown | RPG OPM | Leave type search | Not found |
| STC501 | BIBASSRC/SCSRC | RPG OPM | Teacher search | Available |
| SGM580 | BIBASSRC/SCSRC | RPG OPM | Auth gate | Available |
| DAT508 | CTLSRC | RPG OPM | Date with century | Available (CTLSRC) |
| DAT507 | CTLSRC | RPG OPM | Date conversion | Available (CTLSRC) |
| SST508 | CTLSRC | RPG OPM | Name assembly | Available (CTLSRC) |
| MBRGET | CTLSRC | RPG | Member name | Available (CTLSRC) |
| ADDMBR | CTLSRC | CLP | Add member | Available (CTLSRC) |
| ADDLFMBR | CTLSRC | CLP | Add logical member | Available (CTLSRC) |
| ZAPMBR | CTLSRC | CLP | Remove member | Available (CTLSRC) |

> Availability note: batch instruction section 6 lists MBRGET/ADDMBR/ZAPMBR as "Not
> found"; however their sources are staged under `01_SOURCE_FILE\_SUBPROGRAMS\`
> (MBRGET.rpg, ADDMBR.clp, ADDLFMBR.clp, ZAPMBR.clp, marked CTLSRC in the inventory
> README). The staged evidence is used here; flagging the discrepancy for review.

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| STC705FM | BIBASSRC/SCSRC | STC705 | Available |
| STC501FM | BIBASSRC/SCSRC | STC501 | Available |
| STC706FM..STC712FM | Unknown | Stages 2-5 | Not found |

### A.4 Printer Files

None referenced by the staged members.

### A.5 Summary

| Category | Available | Not found | Total |
|---|---|---|---|
| Database Files | 6 | 5 (WRKTML, WRKTMLL1, WRKREG, WRKREGL1, WRKREGL5; plus 5 definitions only) | 11 |
| Programs | 11 | 5 (STC706, STC713, STC711, STC712, STC841) | 16 |
| Display Files | 2 | 4+ (stages 2-5) | 6 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC705CL.CLP | 86 | `01_SOURCE_FILE\STC705_Teacher_Leave_Application_Hour\STC705CL.CLP` |
| STC705.RPG | 321 | `01_SOURCE_FILE\STC705_Teacher_Leave_Application_Hour\STC705.RPG` |
| STC705FM.DSPF | 64 | `01_SOURCE_FILE\STC705_Teacher_Leave_Application_Hour\STC705FM.DSPF` |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 generation from local staged source (S301-S350 batch instructions) |
| 2.1 | December 2026 | Copy+adapted from S316 into the S401-S450 batch as S425 per S401_S450_DOC_BUILD_INSTRUCTIONS.md section 10.1; added section 9A Embedded ERD |

---

## Appendix D: Program Call Matrix

### D.1 STC705CL (10 called programs)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Line 37 | SGM580 | 'SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'STC705', &CANCOD, &STRNUM, &SPELVL | Authentication |
| START1 (44) | STC705 | &INNBR, &TCHR#, &ETYPE, &CMDKEY | Stage 1 |
| 48/56 | MBRGET | &MBR / &MBR1 | Member names |
| 49/57 | ADDMBR | 'WRKTML' &MBR / 'WRKREG' &MBR1 | Create members |
| 53/60/64 | ADDLFMBR | 'WRKTMLL1' 'WRKTML' &MBR / 'WRKREGL1' 'WRKREG' &MBR1 / 'WRKREGL5' 'WRKREG' &MBR1 | Create logical members |
| START2 (67) | STC706 | &INNBR, &TCHR#, &LUNIT, &ETYPE, &LSDTE, &LEDTE, &FTIME, &RMK, &CMDKEA, &EFRYM | Stage 2 |
| START3 (81) | STC713 | &INNBR, &TCHR#, &LUNIT, &ETYPE, &LSDTE, &LEDTE, &FTIME, &RMK, &CMDKEB | Stage 3 |
| 88 | STC711 | &INNBR, &TCHR#, &LUNIT, &ETYPE, &LSDTE, &LEDTE, &FTIME, &EFRYM, &RMK, &CMDKEC | Stage 4 |
| 95 | STC712 | &INNBR, &TCHR#, &LUNIT, &ETYPE, &LSDTE, &LEDTE, &FTIME, &RMK, &EFRYM | Stage 5 |
| 71-75, 98-102 | ZAPMBR | 5 members | Cleanup |

### D.2 STC705 (5 external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline (65) | DAT508 | SCDATE | System date with century |
| Mainline (70) | DAT507 | SCDATE, 'DMY', 'YMD', OTDATE | Convert to year-month-day |
| CF02 (103) | STC501 | TCHR# | Teacher search |
| CF03 (119) | STC841 | '88', XLVLTY | Leave type search |
| RTRNAM (299) | SST508 | STFNAM, STLNAM, STONAM, TCHNAX | Name assembly |

---

*End of STC705 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC705_Teacher_Leave_Application_Hour\*
*Document standard: Business View v2 | December 2026*

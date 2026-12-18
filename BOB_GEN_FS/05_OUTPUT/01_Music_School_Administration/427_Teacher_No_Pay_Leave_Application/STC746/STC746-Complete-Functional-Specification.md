# STC746 -- Teacher No Pay Leave Application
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

STC746CL/STC746 is the entry stage of the Teacher No Pay Leave Application
module -- a five-stage chain driven by the controller STC746CL:

**STC746 (teacher selection) -> STC747 -> STC748 -> STC749 -> STC750 (final).**

Only STC746CL, STC746 and STC746FM are in the staged source. The four
downstream stages are "Not found"; their internal behaviour is documented only
through the controller's call signatures, and everything beyond teacher
selection is "Unable to determine from source code."

The staged entry stage:

1. authenticates the user (SGM580, group "SCH", minimum level 1, program
   'STC746');
2. displays "Teacher No Pay Leave Entry" with a standing green note stating
   the module's payment model: payment is deducted from the form teacher and
   paid to the relief teacher, both at rates computed from the respective
   teachers' commission rates;
3. fixes the leave type to 'LV' (output-only field; description read from the
   leave type master since the September 2018 amendment, code tag 11098);
4. validates the teacher: not blank, exists in the teacher master (STCMST),
   and has a leave entitlement record (STCEMT); the name is fetched from the
   teacher master's name file (STCMSX); the quit-date check was removed in
   July 2016 (code tag 16074, "move to next prog");
5. on Cmd 07 returns key 'KG' to the controller, which then creates the
   per-session working files (WRKTML/WRKTMLL1 and WRKREG/WRKREGL1/WRKREGL5)
   and calls STC747 with the user number, teacher number, leave type and
   empty unit/dates/time/remark buffers, and continues through the chain to
   STC750 before cleaning up.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| STC746CL | CLP | 105 | BIBASSRC/SCSRC | Controller -- auth, chain orchestration, session working files, cleanup |
| STC746 | RPG OPM | 169 | BIBASSRC/SCSRC | Entry stage -- teacher selection and validation only |
| STC746FM | DDS DSPF | 77 | BIBASSRC/SCSRC | Display file (single format SCRN1) |

### 1.2 Scope

This document covers the staged members of the STC746 family and catalogues
the call tree, including the not-staged downstream stages (STC747, STC748,
STC749, STC750). Their internal processing is out of scope by necessity and
flagged in Known Gaps.

---

## 2. Program Overview

### 2.1 STC746CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | STC746CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 105 |
| Purpose | Authenticate; run the five-stage chain with per-stage return handling; manage session working files |
| Entry Parameters | None (user profile via RTVUSRPRF) |
| External Calls | SGM580, STC746, MBRGET, ADDMBR, ADDLFMBR, STC747, STC748, STC749, STC750, ZAPMBR |
| Auth Check | SGM580 with MINLVL=1, PRGNM='STC746'; if CANCOD not 'OK', GOTO END |

Chain orchestration (as written): START1 calls STC746; 'KA' ends the module.
Otherwise the working-file members are created and START2 calls STC747; 'KA'
from STC747 removes the members and returns to START1 (fresh member creation).
START3 calls STC748; 'KA' from STC748 returns to START2 without cleanup. Then
STC749 is called; 'KA' from STC749 returns to START3 without cleanup. Finally
STC750 is called (no return-key parameter), then CLEARF removes all five
members and overrides, and END ends the program.

### 2.2 STC746 -- Entry-Stage RPG Program

| Attribute | Value |
|---|---|
| Program Name | STC746 |
| Program Type | OPM RPG (fixed format) |
| Library | BIBASSRC/SCSRC |
| Lines | 169 |
| Purpose | Teacher selection, name display, entitlement existence check; hands off via 'KG' |
| Entry Parameters | INNUMB (5,0 acting-user number), TCHR# (5,0 teacher), ETYPE (2 leave type), CMDKEY (2 return key) |
| Subroutines | None |
| Files Accessed | STC746FM (WS), MENUCTL, STCEMT, STCMST, STCMSX, STCLVT -- all read-only |
| External Calls | DAT508, DAT507, STC501 (TBLF03/TBLF04 commented out) |

Header stamps (verbatim code tags): written 24 Jul 2013 by TEECH, "Teacher No
Pay Leave Entry"; 160714 (TAYLH) "Remove check on quit date, move to next
prog"; 110918 (TAYLH) "Get leave type desc from leave type table / Not allow
fixed pay teacher to apply no pay leave - no commission pay to be deducted".
Inline tags 16074 and 11098 mark the same two amendment waves. Note: the
fixed-pay restriction in the 110918 note is NOT implemented in this program;
its enforcement point is Unable to determine from source code.

### 2.3 STC746FM -- Display File

| Attribute | Value |
|---|---|
| File Name | STC746FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 77 |
| Record Formats | SCRN1 only |
| Screen Titles | "Teacher No Pay Leave Entry -" (row 2) |
| Function Keys | CF01, CF02, CF07, CF09 (CF09 declared; no program handler) |
| Last Modified | 2018-09-11 by TAYLH (%%TS stamp) |

---

## 3. Functional Specification

### 3.1 STC746CL -- Authentication and Chain Orchestration

| Field | Description |
|---|---|
| Function | STC746CL |
| Description | Authenticate the user and drive the five-stage no-pay leave chain |
| Trigger | Menu option |
| Processing | 1. RTVUSRPRF to &ASUSR. 2. CALL SGM580 ('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'STC746', &CANCOD, &STRNUM, &SPELVL); if &CANCOD not 'OK' -> END. 3. START1: CALL STC746 PARM(&INNBR &TCHR# &ETYPE &CMDKEY); if &CMDKEY = 'KA' -> END. 4. MBRGET -> &MBR; ADDMBR 'WRKTML' &MBR; OVRDBF WRKTML; ADDLFMBR 'WRKTMLL1' 'WRKTML' &MBR; OVRDBF WRKTMLL1. MBRGET -> &MBR1; ADDMBR 'WRKREG' &MBR1; OVRDBF WRKREG; ADDLFMBR 'WRKREGL1' 'WRKREG' &MBR1; OVRDBF WRKREGL1; OVRDBF WRKREG (duplicate, as written); ADDLFMBR 'WRKREGL5' 'WRKREG' &MBR1; OVRDBF WRKREGL5. 5. START2: CALL STC747 PARM(&INNBR &TCHR# &LUNIT &ETYPE &LSDTE &LEDTE &FTIME &RMK &CMDKEA); if &CMDKEA = 'KA' -> ZAPMBR x5 + DLTOVR x2 + GOTO START1. 6. START3: CALL STC748 PARM(same, &CMDKEB); if &CMDKEB = 'KA' -> GOTO START2 (no cleanup). 7. CALL STC749 PARM(same, &CMDKEC); if &CMDKEC = 'KA' -> GOTO START3 (no cleanup). 8. CALL STC750 PARM(&INNBR &TCHR# &LUNIT &ETYPE &LSDTE &LEDTE &FTIME &RMK) -- no return key. 9. CLEARF: ZAPMBR x5 (WRKREGL1, WRKREGL5, WRKREG, WRKTMLL1, WRKTML); DLTOVR WRKTML, WRKREG. 10. END: ENDPGM. |
| Programs Called | SGM580, STC746, MBRGET, ADDMBR, ADDLFMBR, STC747, STC748, STC749, STC750, ZAPMBR |
| Error Conditions | Auth failure: silent exit |

### 3.2 STC746 -- Startup

| Field | Description |
|---|---|
| Function | Mainline startup |
| Description | Screen header, system date/time, default leave type |
| Processing | 1. MOVEL *BLANKS KEY (return key). 2. CHAIN MENUCTL (family boilerplate line `1 CHAIN MENUCTL 99`). 3. CALL DAT508 -> SCDATE (century-inclusive system date). 4. TIME -> TTIME. 5. CALL DAT507 (SCDATE, DMY->YMD) -> CURDTE; CURYM = first 6 of CURDTE. 6. MOVEL 'LV' ETYPE (fixed leave type); EDESC blank. 7. (11098) CHAIN STCLVT by ETYPE: found -> EDESC = SLVDSC (leave description). |

### 3.3 STC746 -- SCRN1 Loop and Key Routing

| Field | Description |
|---|---|
| Function | Entry screen processing |
| Processing | START tag: EXFMT SCRN1; MOVEA '0000000' to indicators 21-27; ERROR blanked. KA (CF01): KEY = 'KA'; GOTO END (SETON LR; controller exits). KB (CF02, teacher search): CALL STC501 PARM TCHR#; if zero -> re-display; else CHAIN STCMSX: found -> TCHNAM = STASNM; not found -> TCHNAM blank. (KC block -- legacy TBLF03/TBLF04 'TCLEVE' leave-type table search -- fully commented out, 11098; the display file does not define a CF03.) Then the validation chain runs (3.4). NKG (CF07 not pressed) -> re-display. KG (CF07): KEY = 'KG'; END. CF09 (KI) is declared in the display file but has no handler: pressing it simply re-displays the screen. |

### 3.4 STC746 -- Validation Chain (runs on every refresh)

| Field | Description |
|---|---|
| Function | Validation sequence |
| Processing | 1. TCHNAM blanked. 2. TCHR# = 0 -> ERR,03 "Teacher# cannot be BLANK.", SETON 21, re-display. 3. CHAIN STCMST: not found -> ERR,01 "Teacher Record not exist, please check.", SETON 21, re-display. 4. (16074) Quit-date check commented out -- ERR,02 defined but never raised here ("move to next prog"). 5. CHAIN STCMSX: found -> TCHNAM = STASNM (name display). 6. ETYPE blank -> ERR,04 "Entitlement Type must not be BLANK.", SETON 22, re-display (practically unreachable: output-only, defaults to 'LV'). Else EDESC blank; (11098) CHAIN STCLVT -> EDESC = SLVDSC. 7. CHAIN STCEMT by TCHR#: not found -> ERR,06 "Teacher Leave Entitlement Record not SETUP, please check!", SETON 21+22, re-display. 8. All pass: wait for key; CF07 releases 'KG' to the controller. |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Controller (STC746CL) | Auth; chain orchestration; session working files | Menu call | Authenticated user; stage sequencing; cleanup | SGM580, MBRGET/ADDMBR/ADDLFMBR/ZAPMBR |
| Entry stage (STC746) | Teacher selection + validation; fixed leave type 'LV' | Keystrokes; STCMST/STCMSX/STCEMT/STCLVT reads | Validated TCHR#; KEY ('KA' end / 'KG' accept) | MENUCTL, DAT507/508, STC501 |
| Downstream chain (STC747-STC750) | Not staged -- Unable to determine from source code | &INNBR &TCHR# &LUNIT &ETYPE &LSDTE &LEDTE &FTIME &RMK | (unknown) | (unknown) |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. STC746CL authenticates (SGM580, SCH, level 1, 'STC746'); failure ends
   silently.
2. STC746 displays "Teacher No Pay Leave Entry" with the payment-model note
   (deduction from form teacher, payment to relief teacher, commission-based
   rates) and the fixed leave type 'LV' with its master description.
3. The user searches (Cmd 02 -> STC501) or types the teacher number; every
   refresh validates: teacher exists (STCMST), entitlement record exists
   (STCEMT); the name is fetched from STCMSX.
4. Cmd 07 sets KEY='KG' and ends the program; the controller (which only
   proceeds on non-'KA') creates the WRKTML/WRKREG session members and calls
   STC747, then STC748, STC749 and STC750 in sequence, passing the user
   number, teacher number, leave type and the unit/dates/time/remark buffers
   forward. Their internal behaviour is Unable to determine from source code.
5. When STC750 returns, the controller removes the five working-file members
   and the file overrides, and ends. Cmd 01 at any staged point either ends
   the module (entry stage) or steps back one stage (chain stages, with
   cleanup only after STC747).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Teacher No Pay Leave Application] --> B[STC746CL]
    B --> C{SGM580 auth OK}
    C -->|fail| Z[Exit silently]
    C -->|pass| D[STC746 entry screen SCRN1]
    D -->|Cmd01| Z
    D -->|Cmd02| D1[STC501 teacher search] --> D
    D -->|refresh, checks fail| D
    D -->|Cmd07 accept| E[KEY KG]
    E --> F[Controller creates WRKTML and WRKREG members]
    F --> G[STC747 stage 2 - not staged]
    G --> H[STC748 stage 3 - not staged]
    H --> I[STC749 stage 4 - not staged]
    I --> J[STC750 stage 5 final - not staged]
    J --> K[Controller ZAPMBR x5 and DLTOVR] --> Z
    G -->|KA| L[Cleanup members] --> F
    H -->|KA| G
    I -->|KA| H
```

---

## 6. Decision Logic

### 6.1 Validation order (SCRN1 refresh)

| Step | Condition | Action |
|---|---|---|
| 1 | Teacher number zero | ERR,03, SETON 21, re-display |
| 2 | STCMST chain not found | ERR,01, SETON 21, re-display |
| 3 | (Quit-date check disabled -- 16074) | skipped |
| 4 | STCMSX chain | found -> display name; not found -> blank name (no error) |
| 5 | Leave type blank | ERR,04, SETON 22, re-display (unreachable in practice) |
| 6 | STCLVT chain | found -> description shown |
| 7 | STCEMT chain not found | ERR,06, SETON 21+22, re-display |
| 8 | All pass, CF07 not pressed | Re-display SCRN1 |
| 9 | All pass, CF07 pressed | KEY='KG'; program end; controller continues the chain |

### 6.2 Leave type decision

| Condition | Result |
|---|---|
| Program start | ETYPE = 'LV' hard-coded; field output-only on screen |
| STCLVT chain found for 'LV' | EDESC = SLVDSC |
| STCLVT chain not found | EDESC stays blank |

### 6.3 Controller return-key decision

| Returning stage | Key | Controller action |
|---|---|---|
| STC746 | 'KA' | End module (no working files exist yet) |
| STC746 | other ('KG') | Create members; call STC747 |
| STC747 | 'KA' | ZAPMBR x5 + DLTOVR x2; restart at member creation |
| STC747 | other | Call STC748 |
| STC748 | 'KA' | Call STC747 (no cleanup) |
| STC748 | other | Call STC749 |
| STC749 | 'KA' | Call STC748 (no cleanup) |
| STC749 | other | Call STC750 |
| STC750 | (no key parameter) | Cleanup; end |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Unauthenticated | SGM580 not 'OK' | Program end (silent) |
| Entry (SCRN1) | refresh / key handling | Validation result shown; search popup; END on Cmd01 |
| Entry accepted | Cmd07 with checks passing | Controller creates members; STC747 |
| Chain stages | sequential non-'KA' returns | Next stage |
| Chain stages | 'KA' returns | Step back one stage (cleanup only after STC747) |
| Chain complete | STC750 returns | Controller cleanup; program end |

---

## 8. Business Rules

Embedded from `STC746-Business-Rules-Wiki.md` (full list):

| ID | Rule | Source |
|---|---|---|
| BR-001 | Access restricted to School Users, min level 1, via SGM580 program 'STC746'; silent exit on failure | STC746CL lines 35-38 |
| BR-002 | Leave type fixed to 'LV' at entry; field output-only; description from STCLVT | STC746 lines 62-66; DSPF 55-61 |
| BR-003 | Teacher must be entered and must exist in STCMST | STC746 lines 112-122 |
| BR-004 | Teacher name displayed from STCMSX (STASNM); blank when absent, no error | STC746 lines 84-86, 129-131 |
| BR-005 | Quit-date check removed from this stage (16074 "move to next prog"); ERR,02 unused here | STC746 lines 124-128 |
| BR-006 | Teacher must have a STCEMT entitlement record; else ERR,06 with both fields highlighted | STC746 lines 146-151 |
| BR-007 | Leave description from STCLVT since 11098 (replaces hard-coded 'Leave') | STC746 lines 63-66, 140-143 |
| BR-008 | Fixed-pay teachers may not apply for no-pay leave (header 110918); NOT enforced in staged source -- enforcement point Unable to determine from source code | STC746 header lines 9-11 |
| BR-009 | Screen note states the payment model: deduct from form teacher, pay relief teacher, commission-rate based | STC746FM lines 62-77 |
| BR-010 | Cmd 07 hands off to STC747 via 'KG'; downstream stages Unable to determine from source code | STC746 lines 153-158; CLP 43-67 |
| BR-011 | 'KA' semantics per stage: end at entry; cleanup+restart after STC747; step-back without cleanup after STC748/STC749 | STC746CL lines 45, 69-92 |
| BR-012 | Session working files created after entry; removed at chain end (duplicate WRKREG override as written) | STC746CL lines 47-64, 97-103 |
| BR-013 | Errors in red row 20; teacher field *IN21, leave-type field *IN22; indicators cleared after each display | STC746 lines 70-71; DSPF |
| BR-014 | Legacy Cmd 03 leave-type table search (TBLF03/TBLF04 'TCLEVE') removed (11098); CF09 declared but unhandled | STC746 lines 91-109; DSPF 15-18 |

---

## 9. User Stories

Embedded from `STC746-User-Stories.md` (full list):

### US-001 | Access the Module as an Authorised School User

**As a** school administrator, **I want to** be sure that only authorised
school staff can open the module, **so that** unpaid-leave records (which
drive pay deductions) are protected. Acceptance: only School Users with min
level 1 for 'STC746' are let in; unauthorised users return silently.

### US-002 | Select the Teacher on the No-Pay Leave Entry Screen

**As a** school administrator, **I want to** enter or search the teacher for
whom no-pay leave is requested, **so that** the deduction is applied to the
right person. Acceptance: Cmd 02 opens the common teacher search; the name is
fetched from the teacher master; blank/nonexistent teachers and missing
entitlement records are rejected with clear messages; leave type 'LV' is shown
output-only with its master description.

### US-003 | See the Payment Rule for No-Pay Leave Before Entering

**As a** school administrator, **I want** the screen to state how no-pay
leave affects pay, **so that** I apply the leave with the correct financial
expectation. Acceptance: the green note states deduction from the form
teacher, payment to the relief teacher, commission-rate-based amounts. The
fixed-pay restriction from the 2018 amendment is not enforced on this screen
(Unable to determine from source code).

### US-004 | Move Through the No-Pay Leave Workflow Step by Step

**As a** school administrator, **I want** the application to advance through
a sequence of steps after accepting the teacher entry, **so that** the
remaining details are completed in a guided order. Acceptance: Cmd 07 creates
the session working files and calls STC747, then STC748, STC749, STC750 in
sequence with the same buffer set passed forward. Downstream screens/records:
Unable to determine from source code.

### US-005 | Go Back to a Previous Step to Correct an Entry

**As a** school administrator, **I want** to return from a later step,
**so that** I can correct a mistake without restarting. Acceptance: 'KA' from
STC747 cleans up and restarts at member creation; 'KA' from STC748/STC749
steps back one stage without cleanup; 'KA' at entry ends the module.

### US-006 | Exit the Module Cleanly After Accepting or Cancelling

**As a** school administrator, **I want** the module to clean up after itself,
**so that** no session data is left behind. Acceptance: after STC750 the
controller removes all five working-file members and the overrides; cancelling
at entry ends without creating files.

---

## 9A. Embedded ERD (Business View)

This section embeds the FULL content of STC746-ERD.md (entity overview,
ERD diagrams, entity definitions with field tables, relationship descriptions,
and key design notes). It is identical in content -- do not summarise.

### 9A.1. Entity Overview

The staged entry stage (STC746) is READ-ONLY: it validates the selected
teacher against the teacher master, the teacher name file and the teacher
leave entitlement file, and reads the leave type description. The two session
working files are created and removed by the controller for the downstream
chain stages (STC747-STC750), whose file usage is not staged. Any transactional
writes performed by the chain are therefore not evidenced here -- "Unable to
determine from source code."

| Business Entity | Physical File | Key (as used) | Role in this stage |
|---|---|---|---|
| Teacher | STCMST | Teacher Number | Existence check (read) |
| Teacher Name Record | STCMSX | Teacher Number | Name for display, field STASNM (read) |
| Teacher Leave Entitlement | STCEMT | Teacher Number | Entitlement existence check (read) |
| Leave Type | STCLVT | Leave Type (2A) | Description for type 'LV' (read) |
| System Control | MENUCTL | positional | Screen header text (read) |
| Session Leave Calendar | WRKTML (+ WRKTMLL1) | member-qualified per session | Created/removed by controller; usage not staged |
| Session Class-Day Register | WRKREG (+ WRKREGL1, WRKREGL5) | member-qualified per session | Created/removed by controller; usage not staged |

---

### 9A.2. ERD Diagrams

> **Note:** Entity names below are business terms. Physical file names appear
> only in the metadata block, the Entity Overview table, and the Entity
> Definitions headings.

#### Figure 4 -- Entry-Stage Read Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER {
        number TeacherNumber PK
        number QuitDate
    }
    TEACHER_NAME_RECORD {
        number TeacherNumber PK
        string TeacherName
    }
    TEACHER_LEAVE_ENTITLEMENT {
        number TeacherNumber PK
    }
    LEAVE_TYPE {
        string LeaveType PK
        string LeaveDescription
    }
    TEACHER ||--o| TEACHER_NAME_RECORD : "named by"
    TEACHER ||--|> TEACHER_LEAVE_ENTITLEMENT : "must have entitlement"
    LEAVE_TYPE ||--o{ TEACHER_LEAVE_ENTITLEMENT : "categorises"
```

#### Figure 4b -- Session Working Files (controller-managed)

> **Figure 4b -- ERD**
> Rendered image (to be created separately): `diagrams/fig4b_erd_session.jpg`

```mermaid
erDiagram
    SESSION_LEAVE_CALENDAR {
        string MemberKey
    }
    SESSION_CLASS_DAY_REGISTER {
        string MemberKey
    }
    USER_SESSION {
        string SessionId PK
    }
    USER_SESSION ||--o| SESSION_LEAVE_CALENDAR : "one member per session"
    USER_SESSION ||--o| SESSION_CLASS_DAY_REGISTER : "one member per session"
```

The session entities hold no staged fields; their content is written and read
by the un-staged chain stages (Unable to determine from source code).

---

### 9A.3. Entity Definitions

Field lists below are limited to what the staged program sources prove.

#### 9A.3.1 Teacher (STCMST)

Chained by Teacher Number. Fields used by STC746: existence only. The quit
date (STQDAT) is present in the record layout but its check is commented out
at this stage (16074 "move to next prog"). A definition is staged under the
SST930 folder (`01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`).

#### 9A.3.2 Teacher Name Record (STCMSX)

Chained by Teacher Number. Fields used: STASNM (teacher name displayed on the
screen and after Cmd 02 search). Definition not staged -- layout inferred from
usage. (Header amendment 09 Oct 2013 in the sibling family records a display
name change from STCMSX to STCMST; STC746 still chains both files.)

#### 9A.3.3 Teacher Leave Entitlement (STCEMT)

Chained by Teacher Number (single-factor chain on TCHR#). Existence check
only; no fields are read. Definition not staged -- the full layout is
"Unable to determine from source code".

#### 9A.3.4 Leave Type (STCLVT)

Chained by Leave Type (2 characters). Field used: SLVDSC (description shown
beside type 'LV'). Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf`.

#### 9A.3.5 System Control (MENUCTL)

Chained at startup for the screen header text (source line: `1 CHAIN MENUCTL
99`, the family boilerplate shared with STC705/STC772). Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

#### 9A.3.6 Session Leave Calendar (WRKTML, via WRKTMLL1) and Session Class-Day Register (WRKREG, via WRKREGL1 / WRKREGL5)

Created by the controller (MBRGET/ADDMBR/ADDLFMBR + OVRDBF) after the entry
stage succeeds, and removed at chain end (ZAPMBR x5, DLTOVR x2). STC746 itself
does not open these files; their layouts and content are defined by the
un-staged chain stages -- Unable to determine from source code. (A WRKREG.pf
exists in the staged SST930 folder but in a different business context.)

---

### 9A.4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign
keys are evidenced.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher | Teacher Name Record | STCMST -> STCMSX | One-to-zero-or-one | Confirmed | Name lookup after the teacher passes the existence check. |
| R-002 | Teacher | Teacher Leave Entitlement | STCMST -> STCEMT | One-to-many | Confirmed | At least one entitlement record must exist for the teacher, else ERR,06. |
| R-003 | Leave Type | (entry) | STCLVT -> entry screen | Reference | Confirmed | Description for the fixed type 'LV'. |
| R-004 | User Session | Session Leave Calendar / Class-Day Register | WRKTML / WRKREG | One-to-one (per session) | Confirmed (existence only) | Controller-created scratch members for the downstream chain; content not staged. |

---

### 9A.5. Key Design Notes

| Note | Detail |
|---|---|
| The entry stage is read-only | STC746 opens no update files; all persistence (if any) happens in STC747-STC750. |
| Working files are created late | The controller creates WRKTML/WRKREG members only AFTER the entry stage returns a non-'KA' key. |
| Two teacher files are chained | STCMST (existence) and STCMSX (name); the 2013 family amendment records a display-name migration from STCMSX to STCMST, but this program still uses both. |
| Leave type is fixed | 'LV' is hard-coded and the field is output-only; STCLVT supplies only the description. |
| Cleanup asymmetry | 'KA' from the second chain stage triggers full member cleanup; 'KA' from the third/fourth stages does not (controller code as written). |

---


---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher # | Not blank (zero) | ERR,03 (*IN21) |
| V-002 | SCRN1 | Teacher # | Exists in STCMST | ERR,01 (*IN21) |
| V-003 | SCRN1 | Leave Type | Not blank | ERR,04 (*IN22); practically unreachable (output-only, defaults 'LV') |
| V-004 | SCRN1 | Teacher # | STCEMT entitlement record exists | ERR,06 (*IN21+*IN22) |

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Teacher | Staff member on unpaid leave | Number, quit date (check disabled), name via STCMSX | STCMST, STCMSX | Existence check; name display |
| Teacher Leave Entitlement | Per-teacher entitlement existence | Teacher number (key only) | STCEMT | Existence gate |
| Leave Type | No-pay leave classification (fixed 'LV') | Type, description | STCLVT | Description display |
| System Control | Screen header | CTLCTR/CTLSCR | MENUCTL | Header |
| Session Calendar / Register | Per-session working data for downstream stages | Unknown | WRKTML (+L1), WRKREG (+L1/L5) | Created/removed by controller |
| Chain Stages | Downstream processing | &INNBR &TCHR# &LUNIT &ETYPE &LSDTE &LEDTE &FTIME &RMK | (files unknown) | Unable to determine from source code |

---

## 12. Database Analysis

### 12.1 STCMST -- Teacher Master
Chained by teacher number; existence check only at this stage. (Definition
staged under the SST930 folder.)

### 12.2 STCMSX -- Teacher Name Record
Chained by teacher number; field STASNM displayed as the teacher name.
Definition not staged.

### 12.3 STCEMT -- Teacher Leave Entitlement
Chained by teacher number; existence check only; no fields read. Definition
not staged -- full layout Unable to determine from source code.

### 12.4 STCLVT -- Leave Type
Chained by type 'LV'; field SLVDSC (description). Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf`.

### 12.5 MENUCTL -- System Control
Chained at startup for the screen header. Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.6 BLFLD (commented out)
The 07098 amendment commented out the BLFLD file spec and the legacy
TBLF03/TBLF04 'TCLEVE' description lookup; not used.

### 12.7 WRKTML / WRKREG (+ logicals)
Session working files created/removed by the controller only; STC746 never
opens them. Layouts and content defined by the un-staged chain stages:
Unable to determine from source code.

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER ||--o| TEACHER_NAME_RECORD : "named by"
    TEACHER ||--|> TEACHER_LEAVE_ENTITLEMENT : "must have entitlement"
    LEAVE_TYPE ||--o{ TEACHER_LEAVE_ENTITLEMENT : "categorises"
    USER_SESSION ||--o| SESSION_LEAVE_CALENDAR : "one member per session"
    USER_SESSION ||--o| SESSION_CLASS_DAY_REGISTER : "one member per session"
```

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup (CLP) | IBM i user profile | SGM580 auth | &INNBR (acting-user number, passed to all stages) |
| Startup (RPG) | -- | DAT508/DAT507 | SCDATE / CURDTE / CURYM (display only) |
| Type init | -- | hard-code + STCLVT chain | ETYPE='LV', EDESC=SLVDSC |
| Teacher search | -- | STC501 + STCMSX chain | TCHR#, TCHNAM |
| Validation | TCHR# | STCMST + STCEMT chains | OK or first failing ERR |
| Accept | TCHR#, ETYPE, INNUMB | KEY='KG' | Controller continues chain with &INNBR &TCHR# &ETYPE (+ empty &LUNIT &LSDTE &LEDTE &FTIME &RMK) |
| Chain stages 2-5 | forward buffers | Unable to determine from source code | Unknown |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry (STC746FM, record format: SCRN1)

**Screen identifier:** `STC746` (row 1, column 2, WHITE)
**Title:** `Teacher No Pay Leave Entry -` (row 2, column 18, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3; CHGINPDFT, MSGLOC(24), KEEP, PRINT, ROLLUP(88), ROLLDOWN(89)

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 71 | SCDATE (8Y,0) | Output | Century-inclusive date, YELLOW, HI, edit word '  /  /    ' |
| 2 | 71 | TIME | Output | Current time, YELLOW |
| 4-6 | 16 | Note block | Output | GREEN, HI/RI: "This program Deduct Payment from Form Teacher and Payment will be made to Relief Teacher whereby the deduction/payment rate is computed based on the respective teacher commission rate" |
| 10 | 15 | 'Teacher#..:' | Literal | WHITE |
| 10 | 27 | TCHR# (5Y,0) | Input | EDTCDE(Z); *IN21: Reverse Image + Position Cursor; YELLOW |
| 10 | 33 | TCHNAM (40A) | Output | Teacher name |
| 12 | 15 | 'Leave Type:' | Literal | WHITE |
| 12 | 27 | ETYPE (2A) | **Output only** | *IN22: Reverse Image + Position Cursor; PINK |
| 12 | 33 | EDESC (35A) | Output | Leave description, BLUE |
| 20 | 12 | ERROR (60A) | Output | Error message, RED |
| 21 | 2 | CTLSCR (78A) | Output | Screen footer |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | End module |
| CF02 | KB | Search teacher (STC501) |
| CF07 | KG | Accept -> hand off to chain ('KG') |
| CF09 | KI | Declared in DDS; no handler -- re-displays |

Footer labels (row 22): 'Cmd 01=Return' (2,2), 'Cmd 02=SrchTeacher' (22,31),
'Cmd 07=Accept' (22,67, RED).

---

## 15. Reports

No report is produced by the staged members.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC746CL | School User authentication (MINLVL=1, PRGNM='STC746') | Available |
| STC746 | STC746CL | Entry stage (this module) | Available |
| MBRGET | STC746CL | Next working-file member name | Available (CTLSRC) |
| ADDMBR | STC746CL | Add working-file member | Available (CTLSRC) |
| ADDLFMBR | STC746CL | Add logical working-file member | Available (CTLSRC) |
| ZAPMBR | STC746CL | Remove working-file members | Available (CTLSRC) |
| DAT507 / DAT508 | STC746 | Date conversion / century-inclusive system date | Available (CTLSRC) |
| STC501 | STC746 (CF02) | Common teacher search | Available |
| STC747 | STC746CL | Chain stage 2 | Not found |
| STC748 | STC746CL | Chain stage 3 | Not found |
| STC749 | STC746CL | Chain stage 4 | Not found |
| STC750 | STC746CL | Chain stage 5 (final; no return key) | Not found |
| TBLF03 / TBLF04 | (commented out) | Legacy 'TCLEVE' table lookup | Not used |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| STC746FM | STC746 | Entry screen (SCRN1) |
| (stage 2-5 display files) | STC747-STC750 | Not staged |

---

## 17. Error Handling

ERR array: 15 elements x 60 characters (declared `E ERR 1 15 60`); 6 message
slots are populated in the O-spec table. *IN21 highlights the teacher number,
*IN22 the leave-type field. Indicators 21-27 are cleared and ERROR blanked
after every display.

| ID | Error Message | Condition | Raised? |
|---|---|---|---|
| 01 | "Teacher Record not exist, please check!" | CHAIN STCMST not found | Yes |
| 02 | "Teacher is no longer ACTIVE!" | Quit-date check -- commented out (16074) | No |
| 03 | "Teacher# cannot be BLANK!" | Teacher number zero | Yes |
| 04 | "Entitlement Type must not be BLANK!" | ETYPE blank (unreachable in practice) | Guarded |
| 05 | "Invalid Entitlement Type entered!" | Defined only | No |
| 06 | "Teacher Leave Entitlement Record not SETUP, please check!" | CHAIN STCEMT not found | Yes |

No file I/O error handling exists (read-only stage).

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 in STC746CL, MINLVL=1, PRGNM='STC746' | Silent failure |
| Acting user | &INNBR from SGM580 passed as first parameter to every chain stage | Downstream stamping Unable to determine from source code |
| Screen data | Leave type output-only; teacher number with zero-suppress edit code | Cmd 09 declared but unhandled |
| Financial sensitivity | The module drives pay deductions (form teacher) and relief payments | Downstream write controls not staged |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    A[STC746CL] --> B[SGM580 auth]
    A --> C[STC746 entry stage]
    A --> D[MBRGET / ADDMBR / ADDLFMBR]
    A --> E[STC747 not staged]
    A --> F[STC748 not staged]
    A --> G[STC749 not staged]
    A --> H[STC750 not staged]
    A --> I[ZAPMBR cleanup]
    C --> J[DAT508 DAT507]
    C --> K[STC501 teacher search]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| STC746CL | SGM580 | Authentication | Program entry |
| STC746CL | STC746 | Entry stage | After auth |
| STC746CL | MBRGET / ADDMBR / ADDLFMBR | Session member creation | After entry stage returns non-'KA' |
| STC746CL | STC747 | Chain stage 2 | After members created |
| STC746CL | STC748 | Chain stage 3 | After STC747 returns non-'KA' |
| STC746CL | STC749 | Chain stage 4 | After STC748 returns non-'KA' |
| STC746CL | STC750 | Chain stage 5 (final) | After STC749 returns non-'KA' |
| STC746CL | ZAPMBR | Member removal | After STC747 'KA', or after STC750 |
| STC746 | DAT508 / DAT507 | System date | Startup |
| STC746 | STC501 | Teacher search | CF02 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    subgraph Controller
    CLP[STC746CL]
    end
    subgraph Entry
    RPG[STC746]
    DSPF[STC746FM SCRN1]
    end
    subgraph Chain
    S747[STC747 not staged]
    S748[STC748 not staged]
    S749[STC749 not staged]
    S750[STC750 not staged]
    end
    subgraph Shared
    AUTH[SGM580]
    SRCH[STC501]
    DATEU[DAT507 DAT508]
    WF[MBRGET ADDMBR ADDLFMBR ZAPMBR]
    end
    subgraph Data
    MASTERS[STCMST STCMSX STCLVT]
    ENT[STCEMT]
    CONF[MENUCTL]
    WORK[WRKTML WRKREG + logicals]
    end
    CLP --> AUTH
    CLP --> WF
    CLP --> RPG
    CLP --> S747
    S747 --> S748
    S748 --> S749
    S749 --> S750
    RPG --> DSPF
    RPG --> SRCH
    RPG --> DATEU
    RPG --> MASTERS
    RPG --> ENT
    RPG --> CONF
    CLP --> WORK
```

| Component | Type | Role | Availability |
|---|---|---|---|
| STC746CL | CLP | Controller | Available |
| STC746 | RPG OPM | Entry stage | Available |
| STC746FM | DSPF | Entry screen | Available |
| STC747 / STC748 / STC749 / STC750 | Unknown | Chain stages 2-5 | Not found |
| SGM580 / STC501 / DAT507 / DAT508 | RPG OPM | Auth / search / dates | Available |
| MBRGET/ADDMBR/ADDLFMBR/ZAPMBR | CL/RPG | Working-file management | Available (CTLSRC) |
| STCMST, STCLVT, MENUCTL | PF | Masters, config | Available (definitions staged) |
| STCMSX, STCEMT | PF | Name / entitlement | Available (definitions not staged; usage confirmed) |
| WRKTML, WRKREG (+ L1/L5) | PF/LF | Session working files | Not found (definitions) |

---

## 21. Logical Architecture

Standard JDA two-tier architecture:

**Tier 1 -- Controller (CLP):** STC746CL owns authentication, the chain
sequence, the session working-file lifecycle, and cleanup. No business logic
in the CLP.

**Tier 2 -- Program (OPM RPG):** STC746 is a small OPM RPG program (169
lines) implementing entry-screen validation only. The remaining business logic
lives in the un-staged chain stages.

**Shared services:** SGM580 (auth), DAT507/DAT508 (dates), STC501 (teacher
search), MBRGET/ADDMBR/ADDLFMBR/ZAPMBR (working files).

**Data tier:** read-only reference masters at this stage (STCMST, STCMSX,
STCEMT, STCLVT, MENUCTL) plus CLP-managed session working files consumed by
the chain.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | End-to-end workflow incl. chain |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy |
| Figure 4 | `diagrams/fig4_erd.jpg` | 12.8 | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| STC746CL lines | 105 |
| STC746 lines | 169 |
| STC746 external calls | 3 active (DAT508, DAT507, STC501) + 2 commented (TBLF03/TBLF04) |
| Error messages | 6 defined; 4 raised (01, 03, 04, 06); 02 disabled, 05 unused |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Chain-by-CLP | Business flow split across five programs; the CLP is the orchestrator and holds all state in *PARMS buffers. |
| Return-key protocol | Each stage returns a 2-char key; 'KA' = back/end, 'KG' = accept/forward. |
| Fixed business constant | Leave type 'LV' hard-coded at startup; field output-only. |
| Late working-file creation | Members created only after the entry stage accepts. |
| Read-only entry | No update opens; no I/O error handling needed. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| STC747, STC748, STC749, STC750 | Not found in staged source -- the core of the module |
| STCEMT, STCMSX, WRKTML, WRKREG definitions | Not found in staged source (program usage only) |
| Fixed-pay restriction | Referenced in header (110918) but not implemented in staged source |
| Quit-date check | Removed at this stage ("move to next prog"); replacement point unknown |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| STC746.RPG lines 64, 141 | Hard-coded EDESC 'Leave' replaced by STCLVT description (11098). |
| STC746.RPG lines 91-109 | Cmd 03 block (TBLF03/TBLF04 'TCLEVE' leave-type table search) fully commented out (11098). |
| STC746.RPG lines 124-128 | Quit-date check (ERR,02) commented out (16074, "move to next prog"). |
| STC746CL line 62 | Duplicate OVRDBF FILE(WRKREG) (also at line 58) -- harmless redundancy. |
| STC746CL lines 48 (sibling family) | n/a. |

### 23.5 Indicator Map (CHGINPDFT screens)

CF01=KA (return/end), CF02=KB (teacher search), CF07=KG (accept), CF09=KI
(declared, no handler). Field highlight: *IN21 teacher number, *IN22 leave
type. Indicators 21-27 cleared after every EXFMT (MOVEA '0000000' *IN,21).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| STCMST | BIBASSRC/SCSRC | PF | Teacher master | Available (definition staged, SST930 folder) |
| STCMSX | BIBASSRC/SCSRC | PF | Teacher name record | Available (definition not staged) |
| STCEMT | BIBASSRC/SCSRC | PF | Teacher leave entitlement | Available (definition not staged) |
| STCLVT | BIBASSRC/SCSRC | PF | Leave type | Available (definition staged) |
| MENUCTL | BIBASSRC/CTLSRC | PF | Screen header | Available (CTLSRC; definition staged) |
| BLFLD | -- | PF | Legacy table file | Commented out (07098 family pattern) |
| WRKTML / WRKTMLL1 | Unknown | PF/LF | Session calendar | Not found |
| WRKREG / WRKREGL1 / WRKREGL5 | Unknown | PF/LF | Session class-day register | Not found |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| STC746CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| STC746 | BIBASSRC/SCSRC | RPG OPM | Entry stage | Available |
| STC747 / STC748 / STC749 / STC750 | Unknown | Unknown | Chain stages 2-5 | Not found |
| SGM580 | BIBASSRC/SCSRC | RPG OPM | Auth gate | Available |
| STC501 | BIBASSRC/SCSRC | RPG OPM | Teacher search | Available |
| DAT507 / DAT508 | CTLSRC | RPG OPM | Date utilities | Available |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | CTLSRC | CL/RPG | Working-file management | Available (CTLSRC) |
| TBLF03 / TBLF04 | CTLSRC | RPG OPM | Legacy table lookup | Commented out (not called) |

> Availability note: batch instruction section 6 lists MBRGET/ADDMBR/ZAPMBR as
> "Not found"; their sources are staged under `01_SOURCE_FILE\_SUBPROGRAMS\`
> (marked CTLSRC in the inventory README). The staged evidence is used here;
> the discrepancy is flagged for review.

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| STC746FM | BIBASSRC/SCSRC | STC746 | Available |
| (stage 2-5 display files) | Unknown | STC747-STC750 | Not found |

### A.4 Printer Files

None referenced by the staged members.

### A.5 Summary

| Category | Available | Not found | Total |
|---|---|---|---|
| Database Files | 5 | 5 (WRKTML, WRKTMLL1, WRKREG, WRKREGL1, WRKREGL5) | 10 |
| Programs | 9 | 4 (STC747, STC748, STC749, STC750) | 13 |
| Display Files | 1 | 4+ (chain stages) | 5 |
| Printer Files | 0 | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC746CL.CLP | 105 | `01_SOURCE_FILE\STC746_Teacher_No_Pay_Leave_Application\STC746CL.CLP` |
| STC746.RPG | 169 | `01_SOURCE_FILE\STC746_Teacher_No_Pay_Leave_Application\STC746.RPG` |
| STC746FM.DSPF | 77 | `01_SOURCE_FILE\STC746_Teacher_No_Pay_Leave_Application\STC746FM.DSPF` |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 generation from local staged source (S401-S450 batch instructions; copy+adapt from S318 original -- S No 427) |

---

## Appendix D: Program Call Matrix

### D.1 STC746CL (10 called programs)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| 36 | SGM580 | 'SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, 'STC746', &CANCOD, &STRNUM, &SPELVL | Authentication |
| 43 | STC746 | &INNBR, &TCHR#, &ETYPE, &CMDKEY | Entry stage |
| 47 | MBRGET | &MBR | Member name (WRKTML) |
| 48/56 | ADDMBR | 'WRKTML' &MBR / 'WRKREG' &MBR1 | Create members |
| 52/59/63 | ADDLFMBR | 'WRKTMLL1' 'WRKTML' &MBR / 'WRKREGL1' 'WRKREG' &MBR1 / 'WRKREGL5' 'WRKREG' &MBR1 | Logical members |
| 55 | MBRGET | &MBR1 | Member name (WRKREG) |
| 66 | STC747 | &INNBR, &TCHR#, &LUNIT, &ETYPE, &LSDTE, &LEDTE, &FTIME, &RMK, &CMDKEA | Chain stage 2 |
| 80 | STC748 | same shape, &CMDKEB | Chain stage 3 |
| 87 | STC749 | same shape, &CMDKEC | Chain stage 4 |
| 94 | STC750 | &INNBR, &TCHR#, &LUNIT, &ETYPE, &LSDTE, &LEDTE, &FTIME, &RMK | Chain stage 5 (no return key) |
| 70-74, 97-101 | ZAPMBR | 5 members each time | Cleanup |

### D.2 STC746 (3 active external calls)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| 48 | DAT508 | SCDATE | Century-inclusive system date |
| 53 | DAT507 | SCDATE, 'DMY', 'YMD', CURDTE | Date conversion |
| 79 | STC501 | TCHR# | Teacher search (CF02) |
| (94-107) | TBLF03 / TBLF04 | 'TCLEVE' ... | Commented out (11098) |

---

*End of STC746 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC746_Teacher_No_Pay_Leave_Application\*
*Document standard: Business View v2 | December 2026*

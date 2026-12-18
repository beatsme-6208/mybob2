# SXM586 -- Exam Grade Subjects Master Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | To be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | To be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | To be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.5 |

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

**Module:** Exam Grade Subjects Master Maintenance
**Primary Program:** SXM586 (OPM RPG, fixed format)
**Controller:** SXM586CL (CL)
**Screen File:** SXM586FM (record format SCRN1 only, 'SXM586', title "Maintain Grade Subject Master")
**Business Area:** Music School Administration -- Exam

SXM586 is a single-screen, READ-ONLY grade-selection program. The user keys an Exam
Grade Code (SHRTNM, 8 chars); Enter resolves the code against the examination grade
master (SGMGRD, referenced as GRDTBL) and displays the grade number (SXMGNU -> GRDNUM,
6-digit numeric, zero-suppressed) and grade description (SXMGDS -> GRDDSC, 40 chars).
Cmd02 calls companion search program SXM530 (Exam Grade-Subject Search) -- a grade code
found there is loaded and the module hands off DIRECTLY to SXM583; Cmd03 calls companion
SXM508 (Exam Grade Master Search) and loads the header only (with the grade NAME, not
the description); Cmd07 (Accept) hands off to companion program SXM583 (Grade Subject
detail maintenance) passing the grade number and the internal user number; Cmd05 submits
the listing print job SXM531 via SBMPGM; roll keys page through grade records. The
program performs NO file writes -- all grade-subject add/change/delete behaviour lives
in SXM583, whose source is NOT staged.

Authorisation: the controller performs a silent SGM580 School User check (program type
'SCH', minimum level 1, program name 'SXM586') and passes the resolved internal user
number (INNBR) to the program, which forwards it to SXM583 for audit stamping.

---

## 2. Program Overview

### 2.1 Identity

| Property | Value |
|---|---|
| Module name (menu) | Exam Grade Subjects Master Maintenance |
| Primary program | SXM586 |
| Controller | SXM586CL |
| Language | OPM RPG (fixed format), CL |
| Source staged | 01_SOURCE_FILE\SXM586_Exam_Grade_Subjects_Master_Maint\ (SXM586.RPG 198 lines, SXM586CL.CLP 27 lines, SXM586FM.DSPF 64 lines) |
| Program header | "Program Name: SXM586, Written By: TEECH, MODIFIED ON: 25 Sept 2003, NOTE: Grade Subjects Master Maintenance"; DSPF change timestamp 20030925 (TEECH) |

### 2.2 Files Accessed (F-spec)

| File | Type | Access | Open mode | Role |
|---|---|---|---|---|
| SXM586FM | Display | Workstation | EXFMT SCRN1 | The single screen |
| MENUCTL | Database | IF | Chain key 1 | Screen header/footer text |
| SGMGRD | Database | IF/K | Renamed GRDTBL; chain/read/readp/setll/setgt | Examination grade master (read-only lookup) |
| SGMGRDL1 | Database | IF/K | Declared, NEVER referenced | Vestigial (template leftover) |
| (CHUSR) | -- | -- | Commented out (line 12) | Not accessed |

### 2.3 Program Parameters

| Parameter | Type | Description |
|---|---|---|
| INNUMB | Numeric 5,0 | Internal user number (SCHUSR number) resolved by SXM586CL via SGM580; forwarded to SXM583 for audit stamping |

### 2.4 Control Flow Idiom

The module uses the family's letter-key command routing idiom (indicator-driven):
KA (Cmd01) end, KB (Cmd02) grade-subject search (SXM530), KC (Cmd03) grade master search
(SXM508), KE (Cmd05) print, KG (Cmd07) accept/handoff (NEXT block -> SXM583), NKG =
Cmd07 not pressed (Enter resolution only). Roll indicators 88/89 page grade records.
Indicator 21 = error highlight (SHRTNM field). Indicators 14 and 33 are set at startup
but never referenced by the display file (vestigial). Indicators 91/56/99/55 are
chain/read result indicators. There is NO add mode, NO delete, NO save -- the module is
read-only.

---

## 3. Functional Specification

### 3.1 Startup

1. Parameter INNUMB received from controller.
2. SETOF 14; SETOF 33 (both vestigial -- not referenced by the display file).
3. CHAIN MENUCTL 99 (key 1; result indicator 99 unused).
4. CALL 'DATE10' PARM SCDATE (screen date with century); TIME TTIME 60.
5. START: EXFMT SCRN1; MOVEA '0000000' *IN 21; MOVEA '0000000' *IN 28; ERROR blank.

### 3.2 Grade Screen (SCRN1, 'SXM586')

Fields: Exam Grade Code (SHRTNM, input/output, 8 chars, row 8 col 30, turquoise,
indicator 21 RI/PC), Grade Description (GRDDSC, output, 40 chars, row 8 col 39, blue),
Grade Number (GRDNUM, output, 6Y 0, row 9 col 30, EDTCDE(Z) zero-suppressed, pink),
error line (ERROR, row 19 col 11, red), SCDATE (output row 1 col 71, yellow, HI),
TIME (row 2 col 71). Keys: CF01, CF02, CF03, CF05, CF07. Labels: 'Cmd 01 = Return'
(22,2), 'Cmd 02 = Srch Exam Subjects' (22,24), 'Cmd 03 = Srch Exam Grade' (22,56),
'Cmd 05 = Print' (23,2), 'Cmd 07 = Accept' (23,24, red, HI/BL), 'Roll keys To Page'
(23,63, green). Title 'Maintain Grade Subject Master' (2,18).

- KA (Cmd01): GOTO END (SETR LR).
- KB (Cmd02): CALL SXM530 PARM SHRTNM, PARM GRDNUM, PARM SCODE 8 (Exam Grade-Subject
  Search). SHRTNM blank -> GRDDSC blank, GRDNUM zero, GOTO START. ELSE SETOF 91; SHRTNM
  CHAIN GRDTBL 91: found (N91) -> GRDNUM=SXMGNU, GRDDSC=SXMGDS, GOTO NEXT (handoff to
  SXM583); not found (91) -> GRDDSC blank, GRDNUM zero, ERROR=ERR,5 ("Grade Code not
  exist, please check !"), SETON 21, GOTO START. (A residual SETOF 33 / GOTO START tail
  at lines 76-78 after the ENDIF is unreachable -- see 23.5.)
- KC (Cmd03): CALL SXM508 PARM SHRTNM (Exam Grade Master Search). SHRTNM blank ->
  GRDDSC blank, GRDNUM zero, GOTO START. ELSE SHRTNM CHAIN GRDTBL 56: found (N56) ->
  GRDNUM=SXMGNU, GRDDSC=SXMGNM (grade NAME); not found (56) -> GRDNUM zero, GRDDSC
  blank, ERROR=ERR,5, SETON 21; then GOTO START (header redisplay -- NO handoff on this
  path).
- KE (Cmd05): CALL SBMPGM PARM 'SXM531' PGMNAM 10 (batch print submission); GOTO START.
- Roll 88 (up): SETOF 55; READ (grade master) 55; on 55: SHRTNM zero, SETLL, READ 55;
  then SHRTNM=SXMGNM, GRDNUM=SXMGNU, GRDDSC=SXMGDS; GOTO START. NOTE: line 126
  references the file by its original name SGMGRD while the rest uses GRDTBL -- a source
  quirk (23.4).
- Roll 89 (down): SETOF 55; READP 55; on 55: SHRTNM=*HIVAL, SETGT *HIVAL, READP 55;
  same refresh; GOTO START.
- Enter / Cmd07 common path (lines 148-169):
  - SHRTNM blank -> GRDDSC blank, GRDNUM zero, ERROR=ERR,8 ("Grade Code must not be
    blanks !"), SETON 21, GOTO START.
  - SHRTNM non-blank -> CHAIN GRDTBL 99: found (N99) -> GRDDSC=SXMGDS, GRDNUM=SXMGNU;
    not found (99) -> GRDDSC blank, GRDNUM zero, ERROR=ERR,5, SETON 21, GOTO START.
  - NKG (Cmd07 not pressed) -> GOTO START (header redisplays with the resolved
    description and grade number).
- KG (Cmd07) path: falls through to NEXT (line 173): CALL 'SXM583' PARM GRDNUM, PARM
  INNUMB (Grade Subject detail maintenance); then GOTO START. The blank/unknown checks
  above run FIRST, so the handoff only occurs for an existing grade code.

### 3.3 Subroutines

None. The program contains no subroutines (no BEGSR/BEGINSR blocks); all logic is in
the main line. (The NEXT tag at line 173 is the handoff block; END at line 180 sets LR.)

---

## 4. Logical Application Structure

| Section | Responsibility |
|---|---|
| SXM586CL | Retrieve IBM i user profile (RTVUSRPRF), call SGM580 (type 'SCH', MINLVL 1, PRGNM 'SXM586'); on CANCOD <> 'OK' end silently; else CALL SXM586 PARM(INNBR) |
| SXM586 main line | START / NEXT / END tags; SCRN1 exchange via EXFMT; letter-key command routing (KA/KB/KC/KE/KG, NKG, 88/89); grade-code resolution against the grade master |
| Shared utilities | DATE10 (screen date with century), SBMPGM (batch print) |
| Companions | SXM530 (grade-subject search, Cmd02), SXM508 (grade master search, Cmd03), SXM583 (grade-subject maintenance, Cmd07 / Cmd02-found handoff), SXM531 (listing print via SBMPGM) -- none staged |

---

## 5. Process Flow

### 5.1 Narrative

1. Menu selection -> SXM586CL auth gate (SGM580, silent exit on failure).
2. The grade screen opens. The user keys a grade code; Enter resolves and redisplays the
   header; Cmd03 loads the header only (grade name); Cmd02 searches grade-subject
   combinations and hands off to SXM583 when found; Cmd07 with a valid code hands off to
   SXM583; Cmd05 prints; roll keys page.
3. All grade-subject record maintenance happens inside SXM583; when SXM583 ends, control
   returns to the grade screen.

### 5.2 Figure 1 -- Process Flow

> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Exam Grade Subjects Master Maintenance] --> B{SGM580 auth type SCH min level 1}
    B -- not authorised --> C[Silent exit to menu]
    B -- authorised --> D[SCRN1 grade screen]
    D --> E{User action}
    E -- Cmd01 --> F[Program end]
    E -- Cmd02 --> G[Call SXM530 grade-subject search]
    G -- blank --> D
    G -- found --> H[Load grade number and description, hand off to SXM583] --> D
    G -- not found --> I[ERR,5 grade code not exist] --> D
    E -- Cmd03 --> J[Call SXM508 grade master search]
    J -- blank --> D
    J -- found --> K[Load grade number and grade name, redisplay header only] --> D
    J -- not found --> I
    E -- Cmd05 --> L[SBMPGM submit SXM531 print job] --> D
    E -- Roll keys --> M[Page grade records, refresh header] --> D
    E -- Enter or Cmd07 --> N{Grade code blank?}
    N -- yes --> O[ERR,8 grade code blank] --> D
    N -- no --> P{Grade record exists?}
    P -- yes --> Q{Cmd07 pressed?}
    P -- no --> R[ERR,5 grade code not exist] --> D
    Q -- no, Enter only --> S[Load grade number and description, redisplay] --> D
    Q -- yes --> T[Call SXM583 with grade number and user number] --> D
```

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| Auth gate | CANCOD = 'OK' (SGM580) | CALL SXM586 | End silently |
| Cmd02 (KB) | SHRTNM blank (from SXM530) | Clear fields + START | Chain GRDTBL 91 |
| Cmd02 chain | Found (N91) | GRDNUM/GRDDSC loaded, GOTO NEXT (SXM583) | ERR,5 + SETON 21 + START |
| Cmd03 (KC) | SHRTNM blank (from SXM508) | Clear fields + START | Chain GRDTBL 56: found -> GRDNUM + GRDDSC=SXMGNM; not found -> ERR,5; then START |
| Enter/Cmd07 | SHRTNM blank | ERR,8 + SETON 21 + START | Chain GRDTBL 99 |
| Enter/Cmd07 chain | Found (N99) | GRDDSC=SXMGDS, GRDNUM=SXMGNU | ERR,5 + SETON 21 + START |
| After resolution | NKG (Cmd07 not pressed) | GOTO START (redisplay) | Fall through to NEXT: CALL SXM583(GRDNUM, INNUMB), then START |
| Roll 88/89 | Read succeeds (55 off) | Refresh header from record | Re-position (SETLL zero / SETGT *HIVAL) and re-read, then refresh |

---

## 7. State Transitions

| State | Entry | Exit |
|---|---|---|
| Grade screen (SCRN1) | START / after SXM583 returns / after print / after search | Cmd01 end; Cmd02 found -> SXM583; Cmd07 (valid code) -> SXM583 |
| SXM583 maintenance (external) | Cmd07 handoff or Cmd02-found handoff | Returns to grade screen (GOTO START) |

(There is only ONE screen state in this module -- no detail screen, no add mode.)

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).


### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller (SXM586CL) retrieves the IBM i user profile and calls SGM580 (program type
'SCH', minimum access level 1, program name 'SXM586') before launching SXM586. If the
check fails, the program ends silently with no message.

Source: SXM586CL.CLP lines 6, 13, 21-22, 29 (DCL &MINLVL 1; DCL &PRGNM 'SXM586'; CALL
PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR ...); CALL PGM(SXM586) PARM(&INNBR)).

---

### BR-002: Grade Code Entry and Enter Resolution

**Rule:** The user keys an Exam Grade Code (8 characters). On Enter, a blank code shows
"Grade Code must not be blanks !" (ERR,8); the code is then chained against the grade
master (SGMGRD/GRDTBL): when found, the grade number (SXMGNU) and grade description
(SXMGDS) are loaded into the screen fields and the screen redisplays; when not found,
"Grade Code not exist, please check !" (ERR,5) is shown and the screen redisplays.

Source: SXM586.RPG lines 148-167 (SHRTNM IFEQ *BLANK -> ERR,8 + SETON 21 + START;
IFNE *BLANK: CHAIN GRDTBL 99 -- N99: GRDDSC=SXMGDS, GRDNUM=SXMGNU; 99: clear + ERR,5 +
SETON 21 + START); 169 (NKG -> START).

---

### BR-003: Cmd02 -- Exam Grade-Subject Search and Handoff (Companion SXM530)

**Rule:** Cmd02 calls companion program SXM530 (Exam Grade-Subject Search), which
returns a grade code (SHRTNM), a grade number (GRDNUM), and a subject code (SCODE). A
blank return clears the description and grade number and returns to the screen. A
returned grade code is chained against the grade master: when found, the grade number
and description are loaded and the module hands off DIRECTLY to SXM583 (the
grade-subject detail maintenance program) via the NEXT block; when not found, "Grade
Code not exist, please check !" (ERR,5) is shown. The subject code returned by SXM530
is not used anywhere else in this module (SXM583 receives only the grade number and
user number); the purpose of SCODE: Unable to determine from source code.

Source: SXM586.RPG lines 49-80 (KB: CALL 'SXM530' PARM SHRTNM, GRDNUM, SCODE 8; blank
-> reset + START; ELSE SETOF 91, CHAIN GRDTBL 91: N99 -> GRDNUM=SXMGNU, GRDDSC=SXMGDS,
GOTO NEXT; 99 -> ERR,5 + SETON 21 + START). Note: a residual SETOF 33 / GOTO START tail
after the branches is unreachable (see 23.5 of the FS).

---

### BR-004: Cmd03 -- Exam Grade Master Search (Companion SXM508, Header Load Only)

**Rule:** Cmd03 calls companion program SXM508 (Exam Grade Master Search), which returns
a grade code (SHRTNM). A blank return clears the description and grade number and
returns to the screen. A returned code is chained against the grade master: when found,
the grade number (SXMGNU) and grade NAME (SXMGNM -- note: the name, not the description)
are loaded and the screen redisplays WITHOUT handing off to SXM583; when not found,
"Grade Code not exist, please check !" (ERR,5) is shown. SXM508's source is NOT staged
-- its internal behaviour is Unable to determine from source code.

Source: SXM586.RPG lines 85-111 (KC: CALL 'SXM508' PARM SHRTNM; blank -> reset + START;
ELSE CHAIN GRDTBL 56: N56 -> GRDNUM=SXMGNU, GRDDSC=SXMGNM; 56 -> ERR,5 + SETON 21 +
START; then GOTO START).

---

### BR-005: Cmd07 -- Accept Hands Off to Grade-Subject Maintenance (Companion SXM583)

**Rule:** Cmd07 (Accept) proceeds to grade-subject maintenance only when the entered
grade code is present AND exists in the grade master (the same blank/unknown checks as
Enter apply first: ERR,8 / ERR,5). On success, the module calls companion program SXM583
(Grade Subject detail maintenance) passing the grade number (GRDNUM) and the internal
user number (INNUMB), then returns to the grade screen when SXM583 ends. SXM583's source
is NOT staged -- all add/update/delete behaviour for grade-subject records happens there
and is Unable to determine from source code.

Source: SXM586.RPG lines 148-178 (blank/unknown checks run first; KG falls through to
NEXT: CALL 'SXM583' PARM GRDNUM, PARM INNUMB; GOTO START); DSPF 'Cmd 07 = Accept' label
row 23 col 24 (red).

---

### BR-006: Cmd05 -- Print the Listing via Batch Print Utility

**Rule:** Cmd05 calls the shared batch-print utility SBMPGM with program name 'SXM531',
submitting the grade-subject listing as a batch print job. The print program SXM531 is
NOT staged -- its behaviour is Unable to determine from source code.

Source: SXM586.RPG lines 117-121 (KE: CALL 'SBMPGM' PARM 'SXM531' PGMNAM 10; GOTO
START); DSPF label 'Cmd 05 = Print' at row 23, col 2.

---

### BR-007: Roll Keys Page Through Grade Records

**Rule:** The display file's Roll-Up (indicator 88) and Roll-Down (indicator 89) keys
step one grade record at a time against the grade master: Roll-Up reads the NEXT record
after the current position and Roll-Down the PREVIOUS record, refreshing the header
(grade code = SXMGNM, grade number = SXMGNU, grade description = SXMGDS).

Source: SXM586.RPG lines 124-146 (88: READ, SETLL/READ on 55; 89: READP, SETGT *HIVAL,
READP); DSPF ROLLUP(88) ROLLDOWN(89). Note: the roll-up block references the file by
its original name (line 126, READ SGMGRD) while the rest of the program uses the renamed
name GRDTBL -- a source quirk noted in the FS (23.4); the effective file in both cases
is the grade master.

---

### BR-008: The Module Is Read-Only -- All Maintenance Is Delegated

**Rule:** SXM586 never writes, updates, or deletes any database record. It opens the
grade master (SGMGRD) read-only (IF) and the system control file read-only. All
grade-subject add/change/delete behaviour is performed by the companion program SXM583
(Cmd07 handoff and Cmd02-found handoff), whose source is not staged.

Source: F-specs (SXM586.RPG lines 7-12: SXM586FM WORKSTN, MENUCTL IF, SGMGRD IF/K,
SGMGRDL1 IF/K declared but never referenced, CHUSR commented out); no WRIT/UPDAT/DELE
operations exist in the program body.

---

### BR-009: The Internal User Number Is Passed Through for Audit

**Rule:** The internal user number resolved by the controller (parameter INNUMB) is not
used for stamping inside this module; it is passed as the second parameter to SXM583 so
that the grade-subject maintenance program can stamp its own audit fields.

Source: SXM586.RPG lines 23-24 (PARM INNUMB 50), 174-176 (CALL 'SXM583' PARM GRDNUM,
PARM INNUMB).

---

### BR-010: The Error Table Is Inherited and Mostly Unused

**Rule:** Only two of the fourteen defined error messages are reachable in this module:
ERR,5 ("Grade Code not exist, please check !" -- unknown grade code on Enter, Cmd02, or
Cmd03) and ERR,8 ("Grade Code must not be blanks !" -- blank code on Enter/Cmd07). The
other twelve messages (subject-code blank, A/I status, P/W status, DEV500 prompt text,
grade-subject record not exist / already exist, Y/N, M/G, maximum mark/grade, passing
mark/grade) are declared but never referenced -- the table was inherited from a
maintenance template (as in sibling modules). Their meaning here: not applicable.

Source: SXM586.RPG error table lines 184-198; references at lines 71, 103, 151, 163 only.

---


---

## 9. User Stories

Full stories (also in the User Stories document).

### Epic 1: Access and Security

---

### US-001 | Secure Access to the Grade-Subject Maintenance

**As a** School administration user,
**I want to** be sure that only authorised staff can open the grade-subject maintenance,
**so that** exam grade-subject definitions can only be reached by authorised staff.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users with
  a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the controller passes the
  resolved internal user number to the program and the grade screen opens.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given the user proceeds to maintenance (Cmd07 or a found Cmd02 search), then the user's
  internal number is forwarded to the maintenance program (SXM583) for audit stamping.

**Business Rules Covered:** BR-001, BR-009

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (Green-screen title: 'SXM586', "Maintain Grade Subject Master".)

---

### Epic 2: Locating Grades

---

### US-002 | Locate a Grade by Grade Code

**As a** Exam administration user,
**I want to** locate an examination grade by typing its Exam Grade Code,
**so that** I can see the grade's number and description before proceeding.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a grade code and press Enter, then the module chains the grade master:
  when the record exists it loads the grade number (zero-suppressed numeric, row 9 col
  30, pink) and the grade description (40 chars, row 8 col 39, blue) and redisplays;
  when it does not exist, "Grade Code not exist, please check !" is shown.
- Given the grade code is blank and I press Enter or Cmd07, then "Grade Code must not be
  blanks !" is shown and the field is highlighted.
- Given I press Cmd01, then the program ends.

**Business Rules Covered:** BR-002

#### User Interface

Grade screen (SCRN1): 'Exam Grade Code.:' input (8 chars, row 8 col 30, turquoise,
indicator 21 highlight); resolved grade description (row 8 col 39) and grade number (row
9 col 30). Error line at row 19 col 11 (red).

---

### US-004 | Search the Exam Grade Master

**As a** Exam administration user,
**I want to** search for grade codes instead of remembering them,
**so that** I can load the right grade without typing.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd03 on the grade screen, then companion program SXM508 (Exam Grade
  Master Search) is called and returns a grade code; when found in the grade master the
  grade number and grade NAME are loaded and the screen redisplays (header load only --
  no handoff to the maintenance program); when not found, "Grade Code not exist, please
  check !" is shown; a blank return clears the fields and redisplays.
- Given the companion program's internal behaviour: Unable to determine from source code
  (SXM508 is not staged).
- Note: this path fills the description field with the grade NAME (SXMGNM), while the
  Enter and Cmd02 paths fill it with the grade DESCRIPTION (SXMGDS).

**Business Rules Covered:** BR-004

#### User Interface

'Cmd 03 = Srch Exam Grade' (row 22, col 56 on SCRN1).

---

### US-007 | Page Through Grade Records with the Roll Keys

**As a** Exam administration user,
**I want to** page through the grade records with the roll keys,
**so that** I can browse the grades without typing codes.

**Priority:** P2 -- Could Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Roll-Up on the grade screen, then the module reads the next grade record
  and refreshes the header (grade code, grade number, grade description).
- Given I press Roll-Down, then the module reads the previous record with the same
  refresh.

**Business Rules Covered:** BR-007

#### User Interface

'Roll keys To Page' label at row 23, col 63 (green); ROLLUP(88) / ROLLDOWN(89) on the
display file.

---

### Epic 3: Maintaining Grade Subjects

---

### US-003 | Search Exam Grade-Subject Combinations

**As a** Exam administration user,
**I want to** search for grade-subject combinations,
**so that** I can jump straight to the maintenance screen for the right grade.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd02 on the grade screen, then companion program SXM530 (Exam
  Grade-Subject Search) is called and returns a grade code, a grade number, and a subject
  code; when the grade code is found in the grade master the header is loaded and the
  module hands off directly to the maintenance program SXM583; when not found, "Grade
  Code not exist, please check !" is shown; a blank return clears the fields and
  redisplays.
- Given the subject code returned by SXM530: it is not used anywhere else in this module;
  its purpose is Unable to determine from source code.
- Given the companion programs' internal behaviour: Unable to determine from source code
  (SXM530 is not staged).

**Business Rules Covered:** BR-003

#### User Interface

'Cmd 02 = Srch Exam Subjects' (row 22, col 24 on SCRN1).

---

### US-005 | Proceed to Grade-Subject Maintenance

**As a** Exam administration user,
**I want to** move from the grade screen into the grade-subject maintenance for the
selected grade,
**so that** I can maintain the subjects attached to that grade.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I have entered a grade code that exists, when I press Cmd07 (Accept), then the
  module calls the maintenance program SXM583 with the grade number and my internal user
  number, and the grade screen returns when SXM583 ends.
- Given the grade code is blank, then "Grade Code must not be blanks !" is shown and the
  handoff does not happen.
- Given the grade code does not exist, then "Grade Code not exist, please check !" is
  shown and the handoff does not happen.
- Given the add/change/delete behaviour inside SXM583: Unable to determine from source
  code (SXM583 is not staged).

**Business Rules Covered:** BR-002, BR-005, BR-009

#### User Interface

'Cmd 07 = Accept' at row 23, col 24 (red, highlighted).

---

### Epic 4: Printing

---

### US-006 | Print the Grade-Subject Listing

**As a** Exam administration user,
**I want to** print the grade-subject listing,
**so that** I have a paper copy for reference.

**Priority:** P2 -- Could Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd05 on the grade screen, then the batch print utility SBMPGM is called
  with program name 'SXM531' and the listing is submitted as a batch print job.
- Given the print program's layout and content: Unable to determine from source code
  (SXM531 is not staged).

**Business Rules Covered:** BR-006

#### User Interface

'Cmd 05 = Print' at row 23, col 2.

---


---

## 9A. Embedded ERD (Business View)

> Full ERD content, embedded per the document standard (not summarised). Physical file
> names appear only in the Entity Overview table and Entity Definitions headings;
> Mermaid entities use business terms in UPPER_SNAKE.

**Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC

### 9A.1 Entity Overview

The SXM586 module is READ-ONLY: it never writes, updates, or deletes any record. Two
database files are actually accessed. The central entity is the **Examination Grade
Record** (SGMGRD, referenced as GRDTBL -- the same grade master maintained by the sibling
module SXM507); **System Control** (MENUCTL) supplies screen text. A third file
(SGMGRDL1) is declared but never referenced, and the grade-subject records themselves are
owned by the companion maintenance program SXM583 (not staged) -- shown here as a context
entity only.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Grade Record | SGMGRD (GRDTBL) | SCSRC | Grade code (8 chars, chain field) | Read-only lookup: chain / read / readp / setll / setgt |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |
| Grade Subject Detail (context only) | (unknown -- owned by SXM583) | -- | -- | NOT accessed by this module; maintenance happens in SXM583 |
| Exam Grade Subject Link (declared, unused) | SGMGRDL1 | SCSRC | -- | F-spec declared (IF/K) but never referenced -- vestigial |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE {
        string GradeCode PK
        numeric GradeNumber
        string GradeName
        string GradeDescription
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    GRADE_SUBJECT_DETAIL {
        string GradeNumber FK
        string SubjectCode FK
        string DetailAttributes
    }
    EXAM_GRADE ||--o{ GRADE_SUBJECT_DETAIL : "grade selected for subject maintenance"
    SYSTEM_CONTROL ||--o{ EXAM_GRADE : "screen header for"
```

GRADE_SUBJECT_DETAIL is shown for context only -- SXM586 does NOT open it; the companion
program SXM583 (not staged) owns that access. All relationships are application-level
lookups, not stored constraints. Attributes of GRADE_SUBJECT_DETAIL: Unable to determine
from source code.

### 9A.3 Entity Definitions

**Examination Grade Record (SGMGRD, referenced as GRDTBL)** -- the read-only lookup file:
examination grade records, chained by grade code (the screen's SHRTNM field, 8 chars) and
stepped through with READ / READP / SETLL / SETGT for roll-key paging. Opened IF
(read-only) and renamed GRDTBL. Gap: file source not staged; fields below are provable
from SXM586.RPG usage only. Full record layout and key definition: Unable to determine
from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | (chain field -- not directly named) | Character 8 (inferred) | PK (inferred) | The screen's Exam Grade Code (SHRTNM) chains against it |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Loaded into GRDNUM (6Y0, EDTCDE(Z)) |
| Grade Name | SXMGNM | Character (inferred) | -- | Loaded into the description field by the Cmd03 and roll paths |
| Grade Description | SXMGDS | Character 40 (inferred) | -- | Loaded into GRDDSC by the Enter, Cmd02, and roll paths |

**System Control (MENUCTL)** -- centred system name and screen footer; single control
record (chain on key 1); read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`
(staged).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

**Grade Subject Detail (context entity -- owned by SXM583, NOT accessed here)** -- the
grade-subject records that the module's users ultimately maintain are added, changed, and
deleted by the companion program SXM583 (Cmd07 handoff, passing the grade number and the
internal user number). SXM586 opens NO grade-subject file. The file name, layout, and
key: Unable to determine from source code (SXM583 is not staged).

**Exam Grade Subject Link (SGMGRDL1 -- declared, unused)** -- the program declares file
SGMGRDL1 (IF/K, F-spec line 10) but never references it anywhere in the body -- a
leftover from the sibling module template. Its purpose: Unable to determine from source
code.

### 9A.4 Relationship Descriptions

All relationships are application-level only; no database-level foreign key constraints.

| ID | From | To | Type | Description |
|---|---|---|---|---|
| R-001 | Examination Grade Record | Grade Subject Detail (context) | Application-level handoff | The selected grade's number is passed to SXM583, which maintains the subjects attached to that grade. No stored relationship visible from this source. (SXM583 not staged -- inferred.) |
| R-002 | Examination Grade Record | System Control | Screen header | The screen displays the centred system name and footer from System Control. Read at startup. No writes. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | No WRIT / UPDAT / DELE operations exist in SXM586; only the grade master and MENUCTL are read |
| Grade code key | Records are chained by the 8-char grade code (SHRTNM); the grade number (SXMGNU) is a separate attribute displayed as GRDNUM |
| Two description sources | Enter / Cmd02 / roll paths load SXMGDS (description); the Cmd03 path loads SXMGNM (name) into the same field |
| Handoff model | Cmd07 (and Cmd02 when found) calls SXM583(GRDNUM, INNUMB); the grade-subject edit UI lives entirely inside SXM583 |
| User number passthrough | INNUMB is forwarded to SXM583 for audit stamping there; SXM586 does no stamping itself |
| Roll navigation | Roll-Up/Down step one grade record via READ / SETLL+READ and READP / SETGT *HIVAL + READP |
| Rename quirk | The file is renamed GRDTBL; the roll-up block (line 126) references the original name SGMGRD -- a source quirk; the effective file is the same |
| Vestigial items | SGMGRDL1 declared unused; CHUSR commented out; indicators 14/33 set at startup but unreferenced by the DSPF; SCODE and TTIME have no visible declaration (no D-spec section in the staged source) |

---

## 10. Validation Rules

| ID | Screen | Field / Condition | Check | Failure |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', min level 1 | Silent program end |
| V-002 | SCRN1 | Exam Grade Code | Not blank (Enter or Cmd07) | ERR,8 "Grade Code must not be blanks !", indicator 21 |
| V-003 | SCRN1 | Grade record existence | Chain GRDTBL by grade code | ERR,5 "Grade Code not exist, please check !", indicator 21 |
| V-004 | SCRN1 (Cmd02) | Returned grade code | Chain GRDTBL | Blank: clear + redisplay; not found: ERR,5 |
| V-005 | SCRN1 (Cmd03) | Returned grade code | Chain GRDTBL | Blank: clear + redisplay; not found: ERR,5 |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| SHRTNM | Screen field (8A, B) | Exam Grade Code -- input and chain key to the grade master |
| GRDDSC | Screen field (40A, output) | Resolved grade description (Enter/Cmd02/roll: SXMGDS) or grade name (Cmd03: SXMGNM) |
| GRDNUM | Screen field (6Y 0, output, EDTCDE(Z)) | Resolved grade number (SXMGNU); also the parameter passed to SXM583 |
| SCODE | Work field (8) -- NO declaration visible in staged source | Third parameter to SXM530 (subject code); returned but never used elsewhere (23.6) |
| TTIME | Work field -- NO declaration visible in staged source | Target of the TIME operation at startup (23.6) |
| SCDATE / TIME | Screen fields | Date/time display (DATE10 with century; TIME) |
| ERROR | Screen field (60A) | Error message display |
| ERR array | Compile-time array (15 elements declared, 14 defined, 60 chars) | Error messages; only ERR,5 and ERR,8 reachable |
| INNUMB | Program parameter | Internal user number; forwarded to SXM583 |
| Indicator 21 | Indicator | Error highlight (SHRTNM field RI/PC; SETON with errors) |
| Indicators 14 / 33 | Indicators | Set at startup; NOT referenced by the display file (vestigial) |
| Indicators 91 / 56 / 99 / 55 | Indicators | Chain/read result indicators for the KB / KC / Enter / roll blocks |

---

## 12. Database Analysis

### 12.1 SGMGRD / GRDTBL (Examination Grade Master)

Physical file, opened IF (read-only) and keyed -- renamed GRDTBL. Operations observed:
CHAIN by grade code (KB, KC, Enter/Cmd07 resolution), READ / SETLL+READ and
READP / SETGT *HIVAL + READP (roll paging). No write operations. Definition not staged.

### 12.2 MENUCTL (System Control)

Chained on key 1 at startup. Read-only. Staged in _SUBPROGRAMS.

### 12.3 SGMGRDL1 (declared, unused)

F-spec only (IF/K); never referenced. Vestigial.

### 12.4 Grade Subject Files (owned by SXM583)

NOT opened by this program. The grade-subject records maintained by the users are owned
by SXM583 -- file name, layout, and authority model: Unable to determine from source code.

### 12.5 ERD Reference

See Section 9A (embedded ERD) and `diagrams/fig4_erd.jpg` (to be rendered separately).

---

## 13. Data Flow

| Flow | Source | Destination | Content |
|---|---|---|---|
| Auth | SXM586CL (RTVUSRPRF -> SGM580) | SXM586 PARM | Internal user number INNUMB |
| Grade lookup | SGMGRD (GRDTBL) | Screen fields | Grade code / grade number / grade description (or name) |
| Handoff | GRDNUM + INNUMB | SXM583 (CALL) | Grade selection for grade-subject maintenance |
| Search returns | SXM530 / SXM508 | SHRTNM (+ GRDNUM, SCODE from SXM530) | Search results; SCODE unused |
| Print | SBMPGM | SXM531 (batch job) | Grade-subject listing submission |

---

## 14. User Interface Analysis

### 14.1 SCRN1 ('SXM586' -- the single grade screen)

| Row / Col | Field / Label | Attributes |
|---|---|---|
| 1 | CTLCTR (system name) | Output, REFFLD(MENUCTL CTLCTR), reverse image |
| 2 / 2 | 'SXM586' | Reverse image |
| 2 / 18 | 'Maintain Grade Subject Master' title | Reverse image |
| 1 / 65 | 'Date:' label | -- |
| 1 / 71 | SCDATE | Output 8Y 0, HI, yellow, EDTWRD('  /  /    ') |
| 2 / 65 | 'Time:' label | -- |
| 2 / 71 | TIME | Output, yellow |
| 8 / 12 | 'Exam Grade Code.:' label | -- |
| 8 / 30 | Exam Grade Code (SHRTNM) | Input/output 8 chars, turquoise, indicator 21 (RI/PC) |
| 8 / 39 | Grade Description (GRDDSC) | Output 40 chars, blue |
| 9 / 30 | Grade Number (GRDNUM) | Output 6Y 0, EDTCDE(Z), pink |
| 19 / 11 | Error line (ERROR) | Output 60 chars, red |
| 21 | CTLSCR footer | Output, REFFLD(MENUCTL CTLSCR), underline |
| 22 / 2 | 'Cmd 01 = Return' | -- |
| 22 / 24 | 'Cmd 02 = Srch Exam Subjects' | -- |
| 22 / 56 | 'Cmd 03 = Srch Exam Grade' | -- |
| 23 / 2 | 'Cmd 05 = Print' | -- |
| 23 / 24 | 'Cmd 07 = Accept' | Red, HI, BL |
| 23 / 63 | 'Roll keys To Page' | Green |

Keys: CF01, CF02, CF03, CF05, CF07; ROLLUP(88), ROLLDOWN(89) at display-file level.
No CF04, CF09, or CF24 keys exist on this screen.

---

## 15. Reports

The grade-subject listing print is produced by companion program SXM531 submitted via
SBMPGM (Cmd05). SXM531 is NOT staged -- its layout and content: Unable to determine from
source code.

---

## 16. External Interfaces

| Interface | Direction | Notes |
|---|---|---|
| SXM530 (grade-subject search) | Called by Cmd02 (returns SHRTNM, GRDNUM, SCODE) | Source not staged |
| SXM508 (grade master search) | Called by Cmd03 (returns SHRTNM) | Source not staged |
| SXM583 (grade-subject maintenance) | Called by NEXT (Cmd07 / Cmd02-found): PARM GRDNUM, PARM INNUMB | Source not staged -- all editing happens here |
| SBMPGM -> SXM531 (print) | Called by Cmd05 | SBMPGM Available (CTLSRC); SXM531 not staged |
| DATE10 | Called at startup | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SGM580 | Called by controller | Available (SCSRC) |

---

## 17. Error Handling

| Error ID | Message | Trigger | Indicator |
|---|---|---|---|
| ERR,1 | "Subject Code must not be blank !" | Declared; never used | -- |
| ERR,2 | "Please key in A or I only !" | Declared; never used | -- |
| ERR,3 | "Please key in P or W only !" | Declared; never used | -- |
| ERR,4 | "Determine who is using Grade Subject before pressing Cmd 05" | Declared; never used | -- |
| ERR,5 | "Grade Code not exist, please check !" | Unknown grade code on Enter, Cmd02, or Cmd03 | 21 |
| ERR,6 | "Grade Subject Record not exist, please check !" | Declared; never used | -- |
| ERR,7 | "Grade Subject Record already exist,<ADD> not Allowed !" | Declared; never used | -- |
| ERR,8 | "Grade Code must not be blanks !" | Grade code blank on Enter or Cmd07 | 21 |
| ERR,9-14 | Y/N, M/G, maximum mark/grade, passing mark/grade messages | Declared; never used | -- |

Errors display on the error line (SCRN1 row 19, col 11, red) with the grade-code field
highlighted (indicator 21); the program never abends on validation -- it re-displays the
screen. No error display for the auth gate (silent exit).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SXM586CL calls SGM580 (type 'SCH', MINLVL 1, PRGNM 'SXM586') |
| Failure behaviour | Silent program end, no message |
| Audit identity | INNUMB parameter forwarded to SXM583 (no stamping in SXM586 itself) |
| Per-record authority | None -- the module is read-only |
| Write authority | None in this program; all writes happen inside SXM583 (authority model not visible from this source) |

---

## 19. Program Call Hierarchy

> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> CLP[SXM586CL controller]
    CLP --> G580[SGM580 auth gate]
    CLP --> RPG[SXM586 main program]
    RPG --> D10[DATE10 screen date]
    RPG --> C530[SXM530 grade-subject search - Not found]
    RPG --> C508[SXM508 grade master search - Not found]
    RPG --> C583[SXM583 grade-subject maintenance - Not found]
    RPG --> BMP[SBMPGM batch print]
    BMP --> C531[SXM531 listing print - Not found]
```

---

## 20. Component Dependency Diagram

> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    SXM586[SXM586] --> SXM586FM[SXM586FM display file]
    SXM586 --> SGMGRD[(SGMGRD grade master read-only)]
    SXM586 --> MENUCTL[(MENUCTL)]
    SXM586 --> UTIL[Shared utilities DATE10 SBMPGM]
    SXM586 --> COMP[Companions SXM530 SXM508 SXM583 SXM531 - Not found]
```

---

## 21. Logical Architecture

| Layer | Component |
|---|---|
| Presentation | SCRN1 grade screen (SXM586FM -- single format) |
| Control | Letter-key routing; grade-code resolution against the grade master |
| Persistence | SGMGRD grade master (IF, read-only), MENUCTL |
| Shared services | SGM580 auth, DATE10 date, SBMPGM print |
| Companions | SXM530 search, SXM508 search, SXM583 maintenance, SXM531 print (all not staged) |

---

## 22. Diagram Index

| Figure | File | Source in this doc |
|---|---|---|
| Figure 1 -- Process flow | `diagrams/fig1_process_flow.jpg` | Section 5.2 |
| Figure 2 -- Component graph | `diagrams/fig2_component_graph.jpg` | Section 20 |
| Figure 3 -- Call hierarchy | `diagrams/fig3_call_hierarchy.jpg` | Section 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | Section 9A.2 |

---

## 23. Technical Observations

### 23.1 Single-screen, read-only design

SXM586 has ONE display format (SCRN1) and NO write operations. Its purpose is grade
selection + handoff to SXM583. The sibling maintenance modules (SXM526, SXM507, SXM518,
SXM529) are two-screen CRUD programs; SXM586 is the only read-only member of the family.

### 23.2 Rename usage

SGMGRD is opened IF/K and renamed GRDTBL (F-spec line 11, same pattern as SXM507 /
SXM518 / SXM526). Most references use GRDTBL.

### 23.3 Vestigial indicators and file declaration

Indicators 14 and 33 are SETON at startup but never referenced by the display file (the
DSPF has no indicator-14 or indicator-33 keywords). File SGMGRDL1 is declared (IF/K) but
never referenced. The CHUSR F-spec is commented out (line 12). All are leftovers from the
sibling-module template.

### 23.4 Roll-block file-name quirk

The roll-up block references the grade file by its ORIGINAL name (line 126: READ SGMGRD)
while the roll-down block (line 138) and the rest of the program use the RENAMED name
GRDTBL. Under standard RPG rename rules the original name is not valid in calculation
specifications; the staged copy may differ from the live member, or the compiler resolved
it. The effective file in both blocks is the grade master. Flagged for verification
against the live member.

### 23.5 Dead code in the Cmd02 path

After the found branch (GOTO NEXT) and the not-found branch (GOTO START), lines 76-78
(SETOF 33 / GOTO START, after the ENDIF) are unreachable.

### 23.6 Undeclared work fields in the staged source

The staged SXM586.RPG has NO D-spec section. SCODE (line 54, PARM to SXM530) and TTIME
(line 36, TIME operation target) are referenced but their declarations are not visible;
the live member may carry a D-spec the staged copy lacks. All other named fields
(SHRTNM, GRDDSC, GRDNUM, SCDATE, TIME, CTLCTR, CTLSCR, ERROR) are display-file fields.
Flagged for verification against the live member.

### 23.7 SCODE return value unused

SXM530 receives/returns SCODE (8 chars) as its third parameter, but SXM586 never reads
it afterwards -- the SXM583 handoff passes only GRDNUM and INNUMB. The purpose of SCODE
in this flow: Unable to determine from source code.

### 23.8 Cmd03 populates the description with the grade NAME

The KC (Cmd03) found branch moves SXMGNM (grade name) into GRDDSC, while the Enter,
Cmd02, and roll branches move SXMGDS (grade description) into the same field. Users may
see different text in the same field depending on the path. Flagged as possible source
inconsistency or intended behaviour -- Unable to determine from source code.

### 23.9 Sequence-area residue

Leading stray bytes on RPG lines (e.g. value 732 patterns seen in siblings, and the
"04057"-style markers) are columns 1-5 sequence-area residue and are ignored per the
fixed-format parsing rules. The DATE10 call and screen-date display confirm this module
uses DATE10 (not DAT508).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SXM586FM | Workstation (EXFMT) | Available (staged with the module) | SCRN1 only |
| SGMGRD (GRDTBL) | Read (IF/K, chain/read/readp) | Not found | Grade master; definition not staged |
| MENUCTL | Read (IF, chain 1) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |
| SGMGRDL1 | Declared only | -- | Never referenced (vestigial) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM586CL | Controller (SGM580 gate + launch) | This module |
| SXM586 | Main screen program | This module |
| SGM580 | School User authentication (type 'SCH', MINLVL=1) | Available (SCSRC) |
| SXM530 | Exam Grade-Subject Search (Cmd02) | Not found |
| SXM508 | Exam Grade Master Search (Cmd03) | Not found |
| SXM583 | Grade Subject detail maintenance (Cmd07 / Cmd02-found handoff) | Not found |
| SBMPGM | Batch print submission (Cmd05 -> SXM531) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SXM531 | Grade-subject listing print (submitted via SBMPGM) | Not found |
| DATE10 | Screen date with century | Available (CTLSRC; staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM586FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SXM586; SXM531 owns the print output, not staged) | -- |

### A.5 Summary

3 database/display files accessed (SGMGRD not found; MENUCTL and SXM586FM available
staged references) plus 1 declared-unused file (SGMGRDL1). 9 programs in the call map
(2 this module, 3 available shared utilities/callees, 4 not found: SXM530, SXM508,
SXM583, SXM531). 1 display file (staged). No printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM586CL.CLP | 27 | 01_SOURCE_FILE\SXM586_Exam_Grade_Subjects_Master_Maint\SXM586CL.CLP |
| SXM586.RPG | 198 | 01_SOURCE_FILE\SXM586_Exam_Grade_Subjects_Master_Maint\SXM586.RPG |
| SXM586FM.DSPF | 64 | 01_SOURCE_FILE\SXM586_Exam_Grade_Subjects_Master_Maint\SXM586FM.DSPF |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DATE10.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S451_S500_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SXM586CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (type 'SCH', MINLVL=1, PRGNM='SXM586') | Available (SCSRC) |
| SXM586 | Main program (parm: internal user number) | This module |

### D.2 SXM586 (called programs)

| CALL target | Purpose | Call site (line) | Where staged |
|---|---|---|---|
| DATE10 | Screen date with century | 34 | Available (CTLSRC; _SUBPROGRAMS) |
| SXM530 | Exam Grade-Subject Search (Cmd02) | 51 | Not found |
| SXM508 | Exam Grade Master Search (Cmd03) | 87 | Not found |
| SBMPGM | Batch print (Cmd05 -> SXM531) | 118 | Available (CTLSRC; _SUBPROGRAMS) |
| SXM583 | Grade Subject maintenance (Cmd07 / Cmd02-found handoff) | 174 | Not found |

---

*End of SXM586 Functional Specification -- Business View v2.0*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM586_Exam_Grade_Subjects_Master_Maint\SXM586FM.DSPF*
*All rules traced to staged source: SXM586.RPG (198 lines), SXM586CL.CLP (27 lines), SXM586FM.DSPF (64 lines)*
*Document standard: Business View v2 | December 2026*

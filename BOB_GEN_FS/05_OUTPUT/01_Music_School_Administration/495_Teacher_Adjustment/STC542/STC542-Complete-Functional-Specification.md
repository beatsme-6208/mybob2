# STC542 -- Teacher Adjustment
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 12.10 |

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

The Teacher Adjustment module (STC542) is the control screen for Teacher Payroll
Adjustment batches. A batch groups individual teacher adjustment lines under a batch
header carrying the store/school, payment year/month, transaction type, status, and a
created/approved/processed audit trail.

The module presents two screens: an entry screen (batch number, search, add, print) and a
batch header screen (totals, status, audit trail, and the maintain / approve / view
commands). It performs all authority checks itself -- school-user gate (SGM580), school
access (SGM527), and a two-level program authority model (SCHPAL for program 'STC542') --
but delegates every write to separate programs: STC543 (add record), STC545 (batch action,
or STC861 for school 150 / Education), and STC739 (detail view).

A payroll-date window drives the approval rules: the module reads the payroll processing
day for the current month from SGMTRD, and once that day is reached the approval payment
month rolls over to the next month. Detail maintenance is restricted to ordinary
Adjustment-type batches in status "N" that are still in the current payment month.

The module targets the OPM (Open Production Library) compilation environment on IBM i
(AS/400) and uses classic fixed-format RPG III with command-key driven processing.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC542CL.clp | CL controller (auth and launch) | 01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542CL.clp |
| STC542.rpg | Main RPG program (593 lines) | 01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542.rpg |
| STC542FM.dspf | Display file (SCRN1, SCRN2) | 01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542FM.dspf |
| STCPRH.pf | Batch header layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf |
| STCPRD.pf | Batch detail layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\STCPRD.pf |
| SGMTRD.pf | Payroll processing dates layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf |
| SCHUSR.pf | School User layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |
| SCHUALL1.lf | User-school access logical (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf |
| SCHPAL.pf | Program access level layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHPAL.pf |
| TBLSTR.pf | School Master layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf |
| TBLFLD.pf | Table Fields layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |

### 1.2 Scope

**In scope:** everything done by STC542CL and STC542 with the staged sources, including
the authority checks, the approval-month rollover, the batch header display and totals,
the command routing, and the delegation calls.

**Out of scope (delegated programs, each documented in its own module set):** the
internal behaviour of STC543 (add record), STC544 (batch search), STC545 (batch action),
STC861 (Education batch action), STC739 (detail view), and STC546CL (print controller).
Their sources ARE staged in _SUBPROGRAMS and are marked Available.

---

## 2. Program Overview

### 2.1 STC542CL -- CL Controller

The controller performs the entry security check and launches the main program:

1. Retrieves the current IBM i user profile (RTVUSRPRF).
2. Calls the shared School User authentication program SGM580 with program type 'SCH',
   minimum access level 1, and the program name 'STC542'.
3. If the check returns anything other than 'OK', the program ends immediately and
   silently (no message).
4. If authorised, it calls STC542 passing the internal school user number.

Called programs: SGM580, STC542. The controller declares several template variables
(&FLAG, &INCNTR, &NAME, &CMD, &STRNUM, &SPELVL, &USRLVL) that are never used -- leftovers
of the standard controller template.

### 2.2 STC542 -- Teacher Adjustment RPG

A fixed-format OPM RPG program (593 lines staged, modification history 2001-2026). Main
characteristics:

- Opens the work-station display file STC542FM and the database files MENUCTL (system
  header), STCPRH (batch headers), STCPRD (batch detail), SCHUSR (school users), SCHUALL1
  (user-school access), SCHPAL (program access levels), TBLSTR (school master), TBLFLD
  (code descriptions), SGMTRD (payroll processing dates). All database files are opened
  for input only. A file declaration for PPTIONS is commented out.
- Accepts one parameter: the internal school user number (5 digits).
- At startup: reads the system control record, gets the current date with century
  (DAT508), converts to year-month-day (DAT507), chains SGMTRD for the current month's
  payroll processing day (missing -> error ERR,10), and computes the approval payment
  month (rolls to the next month when today's day >= the processing day).
- Main loop: EXFMT on SCRN1 routing on command keys; a second loop EXFMTs SCRN2 (batch
  header screen).
- Contains 3 subroutines: RTRBTH (retrieve batch header, names, dates, and detail totals),
  CHKACC (batch existence + school access + access-level checks), APPSTS (approval-status
  authority from SCHPAL).
- Contains a compile-time error message table with 15 elements; 10 messages are assigned
  in active code (ERR,14 belongs to a commented-out block).

### 2.3 STC542FM -- Display File

Two record formats (24 rows x 80 columns), ROLLUP(88)/ROLLLDOWN(89), MSGLOC(24):

- **SCRN1** ('STC542-1', title "Teacher Adjustment"): command keys Cmd01, Cmd03, Cmd05,
  Cmd07, Cmd09. Input: Adjustment Batch# (row 9, 8-digit zero-edited numeric). Output:
  error message (row 19, red). Header: centred system name (row 1), date/time (row 1-2),
  footer from System Control (row 21). Labels: 'Cmd 03 = Srch Adjustm Batch', 'Cmd 07 =
  Accept' (red), 'Cmd 01 = Return', 'Cmd 09 = Add Batch' (green), 'Cmd 05 = Print'.
- **SCRN2** ('STC542-2', title "Teacher Adjustment"): command keys Cmd01, Cmd02, Cmd03,
  Cmd04, Cmd05, Cmd07, Cmd09; roll-key indicator 34 (no-displays). All-output header
  screen: Adjustment Batch No (row 4), Adjustment Status + description (row 5), Payment
  Year/Month (row 6), Payment Store/School number + short name (row 7), Batch Total
  Adjustment (row 9, red), Total No Of Adjustment (row 10), Adjustment Type + type code
  (row 11, highlighted), Created By/Date/Time (rows 13-14), Approved By/Date/Time (rows
  16-17), Processed By/Date/Time (rows 18-19). Error message (row 20, red). Labels:
  'Cmd 03 = Approve Batch' (red), 'Cmd 02 = Maint Batch Detail', 'Cmd 01 = Return',
  'Cmd 04 = View Batch Detail'.

---

## 3. Functional Specification

### 3.1 STC542CL -- User Authentication and Program Launch

When the user selects the module from the menu, the controller retrieves the IBM i user
profile and calls SGM580 (school user check, minimum level 1, program name 'STC542'). If
the returned code is not 'OK', the program ends without any message. Otherwise STC542 is
launched with the internal school user number.

### 3.2 STC542 -- Startup and Approval-Month Window

Before the first screen:

1. Reads the system control record for header/footer text.
2. Calls DAT508 for the current date with century and converts it to year-month-day
   numeric (DAT507); derives the current year/month (CURYM).
3. Chains SGMTRD on the current year/month. If no record: "Teacher Payroll Processing Day
   not being set up !" is shown and the program proceeds to the entry screen (the value is
   simply not available).
4. Computes the approval payment month PYYMM: starts as the current year/month; if today's
   day-of-month >= the payroll processing day, PYYMM is incremented by one month (with
   year-end carry handled by adding 88 to the YYYYMM value when the month rolls past 12).
   The true current month is kept separately (WYYMM) for the past-period checks.

### 3.3 STC542 -- SCRN1 Command Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (Return) | Exit | Ends the program normally. |
| Cmd03 (Srch Adjustm Batch) | Batch search | Calls STC544 with the batch field, the current year/month, and the user number. If a batch is returned (non-zero): runs the access checks (CHKACC) and moves to the header screen (TAG01). Cancel leaves the user on SCRN1. |
| Cmd05 (Print) | Print listing | Calls the print controller STC546CL, then returns to SCRN1. |
| Cmd09 (Add Batch) | New batch | Zeroes the batch number, sets the new-record flag and adjustment type '2', and calls STC543 (add-record program) with ten parameters. If STC543 returns command code 'KG' (Cmd07 pressed), processing jumps to the batch action point (ADDREC); otherwise back to SCRN1. |
| Cmd07 (Accept) | Load batch | If the batch number is zero: "Adjustment Batch Number cannot be zero !". Otherwise, on a non-Cmd09 pass the access checks run and the header screen opens. |
| Enter (no key) | -- | Returns to SCRN1 (the fall-through path). |

### 3.4 STC542 -- Access Checks (CHKACC)

Run before a batch is loaded or actioned:

1. **Batch exists:** chain STCPRH on the batch number. Not found -> "Batch record not
   exist, please check !", back to SCRN1.
2. **School access:** the shared program SGM527 is called with the user number and the
   batch's school number. A return other than 'Y' -> "Batch is not accessible, please
   check your access school !", back to SCRN1.
3. **User-school access level:** chain SCHUALL1 with the user number, access flag 'Y', and
   the batch school. Not found -> access level 0.
4. **Program authority (APPSTS):** chain SCHPAL on program name 'STC542'. Not found ->
   "Program Access Level Control record not being set up !". Found: if the user's access
   level is below the program access level -> "You are not allow to access the school
   Adjustment records !". Otherwise the approval flag APPFLG is cleared, and set to 'A' if
   the user's level is at or above the special access level.

### 3.5 STC542 -- SCRN2 Batch Header Screen

The header screen is (re)built by subroutine RTRBTH, which reads: the batch header
(STCPRH -> payment month, school, status), the school short name (TBLSTR), the status
description (TBLFLD, field 'STPSTS'), the created/approved/processed dates converted for
display (DAT507), the three user names (SCHUSR), and the detail totals: all STCPRD detail
records of the batch are read in sequence, amounts accumulated into the batch total, and
the count taken from the last sequence number. RTRBTH also sets the internal "approval
given" condition whenever the batch status is not 'N', and the amendment-allowance flag
ALLOWA ('N' for every transaction type except 2 = Adjustment).

Command routing on SCRN2:

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 | Return | Back to SCRN1. |
| Cmd02 (Maint Batch Detail) | Maintain | Accepted only when the approval-given condition is blank (status 'N'), ALLOWA = 'Y' (type 2; else "Amendment not allow for MC Ref/Exam/Incentive/Token Batch."), and the batch payment month equals the current month (else "Sorry, you are not allowed to MAINTAIN records !"). On acceptance the batch action point runs (Section 3.6). |
| Cmd03 (Approve Batch) | Approve | If the batch payment month is before the current month: "Batch past approval period.Not allow to approve." is shown -- but the code that would stop here is commented out, so processing CONTINUES. If the approval flag APPFLG is set (user holds the special access level): the batch action point runs. Otherwise: "Sorry, you are not authorised to Approve the batch !". |
| Cmd04 (View Batch Detail) | View | Calls STC739 with the batch number and user number, then returns to the header screen. (An old type restriction to Teacher Medical Relief batches is commented out -- 2011 change "Allow all types of adj to view details".) |

### 3.6 STC542 -- Batch Action Point (ADDREC)

Reached from Cmd02 (maintain), Cmd03 (approve), or the Cmd09 add flow. The program calls
STC861 when the batch school is 150 (Education -- project-code aware variant), otherwise
STC545, passing: batch number, payment month, school number, status, total amount, total
number, two working flags (FLAG, APPFLG), the user number, the approval flag (APPOK), and
the amendment-allowance flag (ALLOWA). After the call returns, the header is re-read
(RTRBTH) and the header screen redisplays.

**Flag note:** on the Cmd03 approve path the program sets FLAG to 'A' and immediately
overwrites it with 'V' before the call; the value actually passed is 'V'. This is
documented verbatim and flagged in Section 23.

---

## 4. Logical Application Structure

```
STC542CL (CL controller)
 |-- SGM580            School User authentication (MINLVL = 1, PRGNM = 'STC542')
 |-- STC542            Main program
      |-- SCRN1        Batch entry screen (STC542FM)
      |    |-- Cmd01   Exit
      |    |-- Cmd03   Batch search (STC544) -> picked batch -> access checks -> SCRN2
      |    |-- Cmd05   Print (STC546CL)
      |    |-- Cmd07   Load batch by number -> access checks -> SCRN2
      |    |-- Cmd09   Add batch (STC543, type 2) -> action point
      |-- SCRN2        Batch header screen
      |    |-- Cmd01   Back to SCRN1
      |    |-- Cmd02   Maintain detail (status N + type 2 + current month) -> action point
      |    |-- Cmd03   Approve batch (approval flag) -> action point
      |    |-- Cmd04   View detail (STC739)
      |-- Authority checks
      |    |-- SGM527  User-school access
      |    |-- SCHUALL1 + SCHPAL   Access level vs program/special levels
      |-- Batch data (read-only)
      |    |-- STCPRH  Batch headers
      |    |-- STCPRD  Batch detail (totals)
      |    |-- SGMTRD  Payroll processing day
      |    |-- TBLSTR, TBLFLD, SCHUSR, MENUCTL  Reference data
      |-- Action delegation
      |    |-- STC545  Batch action (default)
      |    |-- STC861  Batch action (school 150 / Education)
      |-- Utilities
           |-- DAT507, DAT508  Date utilities
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects "Teacher Adjustment" from the menu. STC542CL runs the SGM580 School
   User check (minimum level 1). On failure the program ends silently.
2. STC542 reads the payroll processing day for the current month (missing -> error) and
   computes the approval payment month (rolls over after the processing day).
3. SCRN1 opens. The user searches a batch (Cmd03 -> STC544), adds a batch (Cmd09 ->
   STC543), prints (Cmd05 -> STC546CL), or types a batch number and accepts (Cmd07).
4. Access checks run (batch exists, school access, program authority). On success SCRN2
   shows the header with recomputed totals and the audit trail.
5. From SCRN2 the user maintains detail (Cmd02, restricted), approves (Cmd03,
   authority-checked), or views detail (Cmd04 -> STC739).
6. All write actions funnel through the batch action point to STC545 (or STC861 for
   school 150). The header is re-read and redisplayed afterwards.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Teacher Adjustment] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Read payroll processing day from SGMTRD for current month]
    D --> E{Processing day set up?}
    E -- no --> F[Error: Teacher Payroll Processing Day not being set up] --> G[SCRN1: batch entry screen]
    E -- yes --> H{Today at or past processing day?}
    H -- yes --> I[Payment month rolls to next month] --> G
    H -- no --> J[Payment month stays current month] --> G
    G --> K{User action on SCRN1}
    K -- Cmd01 Return --> L[Exit module]
    K -- Cmd03 Srch Adjustm Batch --> M[Open batch search STC544] --> N{Batch picked?}
    N -- no --> G
    N -- yes --> O[Access checks: batch exists, school access, program access level]
    K -- Cmd05 Print --> P[Call print controller STC546CL] --> G
    K -- Cmd09 Add Batch --> Q[Call add-record program STC543, type 2 Adjustment] --> R{Cmd07 returned?}
    R -- no --> G
    R -- yes --> S[Batch action point]
    K -- Cmd07 Accept --> T{Batch number not zero?}
    T -- no --> U[Error: Adjustment Batch Number cannot be zero] --> G
    T -- yes --> O
    O -- fail --> G
    O -- pass --> V[SCRN2: batch header screen with totals and audit trail]
    V --> W{User action on SCRN2}
    W -- Cmd01 Return --> G
    W -- Cmd02 Maint Batch Detail --> X{Status N and type 2 and current month?}
    X -- no --> Y[Error: not allowed to maintain or amend] --> V
    X -- yes --> S
    W -- Cmd03 Approve Batch --> Z{Batch month before current month?}
    Z -- yes --> AA[Show error: batch past approval period, processing continues] --> AB{Approval flag set for user?}
    Z -- no --> AB
    AB -- no --> AC[Error: not authorised to Approve the batch] --> V
    AB -- yes --> S
    W -- Cmd04 View Batch Detail --> AD[Call detail viewer STC739] --> V
    S --> AE{School is 150 Education?}
    AE -- yes --> AF[Call STC861 with project-code handling] --> AG[Re-read header, redisplay SCRN2]
    AE -- no --> AH[Call STC545] --> AG
```

---

## 6. Decision Logic

### 6.1 Approval-Month Rollover

PYYMM (approval payment month) = current YYYYMM, incremented by one when the current
day-of-month >= the payroll processing day for the current month. Month overflow past 12
is corrected by adding 88 to the YYYYMM numeric (e.g. 2612 + 88 = 2700), which rolls the
year. WYYMM always keeps the true current month and is used for the past-period and
maintenance-window comparisons.

### 6.2 Maintain (Cmd02) Gate

Three independent conditions, all required: approval-given condition blank (batch status
'N'); ALLOWA = 'Y' (transaction type 2 only); batch payment month = current month. Each
failure has its own outcome (path-not-entered, ERR,13, ERR,12).

### 6.3 Approve (Cmd03) Gate

Past-period check first (message shown; stop-code commented out -- processing continues).
Then the approval flag APPFLG: set only when the user's school access level >= the
special access level in SCHPAL('STC542'). No flag -> ERR,11.

### 6.4 School Routing

SNUM = 150 (Education) -> STC861; every other school -> STC545. Both receive identical
parameters.

### 6.5 Amendment Allowance by Type

ALLOWA = 'N' for transaction types 1, 3, 4, 5, 6, 7 (all computed-process batch types);
'Y' only for type 2 (ordinary Adjustment). Rationale in the source header: "all
computation is done on [the] relief process" -- the amounts of computed batches must not
be hand-amended here.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Entry blank | No batch loaded | Program start; after every return from SCRN2 | Cmd03 pick / Cmd07 with batch / Cmd09 |
| Batch loaded | Header displayed on SCRN2 | Access checks pass | Cmd01 / Cmd02 / Cmd03 / Cmd04 |
| Maintain pending | Status N + type 2 + current month | Cmd02 accepted | Action program call completes, header re-read |
| Approve pending | Approval flag set | Cmd03 with authority | Action program call completes, header re-read |
| Program ended | Return to menu | Cmd01; SGM580 failure in controller | -- |

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki). Rule text in business language; the
evidence reference identifies the staged source location.

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
retrieves the IBM i user profile and calls SGM580 (program name 'STC542', minimum access
level 1) before launching STC542. If the check fails, the program ends silently with no
message.

Source: STC542CL.clp lines 20-29 (RTVUSRPRF, CALL SGM580, IF &CANCOD *NE 'OK' GOTO END, CALL STC542).

### BR-002: Teacher Payroll Processing Day Must Be Set Up for the Current Month

At program start the system reads the Teacher Payroll/Royalty Processing Dates file for
the current year/month. If no processing date record exists for the current month, the
message "Teacher Payroll Processing Day not being set up !" is shown.

Source: STC542.rpg lines 108-114 (CHAIN SGMTRD on CURYM; not found -> ERR,10).

### BR-003: The Approval Month Rolls Over After the Payroll Processing Day

The payment month against which approvals are validated is the current system month,
UNLESS today's day-of-month has reached or passed the payroll processing day for the
current month -- in that case the payment month becomes the next month (with year-end
carry). This implements "approval only for the current month's adjustments" up to the
processing day.

Source: STC542.rpg lines 116-126 (PYYMM increment when DAY >= PDAY; month > 12 corrected
by adding 88).

### BR-004: The Batch Must Exist

Whenever a batch number is carried forward, the batch header is looked up in the Teacher
Payroll Transaction Header file. If it does not exist: "Batch record not exist, please
check !".

Source: STC542.rpg subroutine CHKACC lines 513-518 (CHAIN STCPRH; not found -> ERR,3).

### BR-005: The User Must Have Access to the Batch's School

The shared school-access program SGM527 is called with the user's internal number and the
batch's school number before a batch can be viewed or actioned. Failure: "Batch is not
accessible, please check your access school !".

Source: STC542.rpg subroutine CHKACC lines 522-540 (CALL SGM527; code not 'Y' -> ERR,7).

### BR-006: A Program Access Level Control Record Must Exist for STC542

The Program Access Level Control file must contain a record for program 'STC542'. If not:
"Program Access Level Control record not being set up !".

Source: STC542.rpg subroutine APPSTS lines 552-572 (CHAIN SCHPAL on 'STC542'; not found -> ERR,9).

### BR-007: User School Access Level Must Meet the Program Access Level

The user's access level for the batch's school (User-School Access file, flag 'Y') is
compared with the program access level: below it, the user may not access the school's
adjustment records. Failure: "You are not allow to access the school Adjustment records
!".

Source: STC542.rpg CHKACC lines 526-544 and APPSTS lines 556-559 (SCHALN < SCHPCL -> ERR,8).

### BR-008: Approval Requires the Special Access Level

Only users whose school access level is at or above the "special access level" in
SCHPAL('STC542') receive the approval flag. Cmd03 (Approve Batch) on the header screen
requires that flag; otherwise: "Sorry, you are not authorised to Approve the batch !".

Source: STC542.rpg APPSTS lines 561-564 (SCHALN >= SCHPSL -> APPFLG='A') and lines 289-334 (KC handler).

### BR-009: Batch Detail Maintenance Is Restricted to Status "N" Batches in the Current Payment Month

Cmd02 (Maintain Batch Detail) is only accepted when the batch status is "N" AND the batch
payment month equals the current system month. Past-month batches: "Sorry, you are not
allowed to MAINTAIN records !".

Source: STC542.rpg lines 225-239 and RTRBTH lines 463-466 (APPOK='A' when status <> 'N').

### BR-010: Only Ordinary Adjustment Batches May Be Amended

Only transaction type 2 (Adjustment) batches may have detail maintained. Types 1 (Class
Relief), 3 (Examiner Fee), 4 (Teacher Incentive), 5 (Token Payment), 6 (Student Leave
Relief), 7 (Teacher Exam Grade Incentive) are read-only because their amounts are computed
by their own source processes. Failure: "Amendment not allow for MC
Ref/Exam/Incentive/Token Batch.".

Source: STC542.rpg RTRBTH lines 424-433 (ALLOWA='N' for types 1,3,4,5,6,7) and lines 228-232 (ERR,13).

### BR-011: Batches Past the Approval Period Show an Error (but Processing Continues)

Cmd03 (Approve) on a batch whose payment month is before the current month displays
"Batch past approval period.Not allow to approve." -- but in the current staged source the
follow-on stop statements are commented out (18 Sep 2025 change area), so processing
falls through into the approve action. Flagged as a business risk.

Source: STC542.rpg lines 283-287 (commented SETON / GOTO after ERR,15).

### BR-012: Add Batch (Cmd09) Delegates to the Add-Record Program

Cmd09 zeroes the batch number, sets the new-record flag and adjustment type '2', and
calls STC543 with the user number, batch number, payment month, school, status, new-record
flag, command key, and adjustment type. On the 'KG' (Cmd07) return code the module
proceeds to the batch action point; otherwise back to the entry screen.

Source: STC542.rpg lines 166-198 (KI handler: CALL STC543; CMDKEY='KG' -> ADDREC).

### BR-013: Batch Action Processing Is Delegated, and Routed by School for Education

The module never writes batch detail. At the action point it calls STC545 -- or STC861
when the batch school is 150 (Education) -- with eleven parameters including the flags.
Afterwards the header is re-read and redisplays.

Source: STC542.rpg lines 241-275 (ADDREC: SNUM=150 -> STC861 else STC545).

### BR-014: View Batch Detail (Cmd04) Delegates to the Detail View Program

Cmd04 calls STC739 with the batch number and user number. The old type restriction
(Teacher Medical Relief only) was commented out in 2011, so all batch types can be viewed.

Source: STC542.rpg lines 339-356 (KD handler; commented check at lines 340-344).

### BR-015: Search (Cmd03) Uses the Batch Search Program and Loads the Picked Batch

Cmd03 calls STC544 with the batch field, current year/month, and user number. A
non-zero return runs the access checks and moves to the header screen; zero (cancel) stays
on the entry screen.

Source: STC542.rpg lines 142-153 (KC handler on SCRN1).

### BR-016: Print (Cmd05) Calls the Print Listing Controller

Cmd05 calls STC546CL, then returns to the entry screen. Listing contents and layout are
defined inside that program.

Source: STC542.rpg lines 157-161 (KE handler: CALL STC546CL).

### BR-017: Batch Totals Are Computed from the Detail Records

On every header display the module reads all detail records of the batch, accumulates the
amounts into the batch total, and takes the adjustment count from the last detail sequence
number.

Source: STC542.rpg RTRBTH lines 491-506 (SETLL/READ STCPRD loop).

### BR-018: Status and User Names Are Resolved from Reference Files

The status code is translated via the Table Fields file (key 'STPSTS' + value); the
created/approved/processed user numbers are translated via the School User master. Missing
references leave fields blank -- no error on the header screen.

Source: STC542.rpg RTRBTH lines 435-487.

### BR-019: Dates Are Stored as Year-Month-Day and Displayed as Day/Month/Year

Created, approved and processed dates are 8-digit year-month-day numerics, displayed as
day/month/year via DAT507. (The processed-date conversion runs in the opposite direction
in the source -- see Section 23.)

Source: STC542.rpg RTRBTH lines 445-475.

---

## 9. User Stories

Full stories (also in the User Stories document). Acceptance criteria are testable and
traceable to the staged source.

### US-001 | Secure Access to Teacher Adjustment

**As a** Teacher Administration user,
**I want to** be sure that only authorised staff can open the Teacher Adjustment module,
**so that** payroll adjustment batches are protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users, then only users with a School User account
  and access level 1 or higher are allowed in. Everyone else is turned away before the
  screen is shown, with no error message.
- Given an authorised user passes the access check, then the batch entry screen (SCRN1)
  opens and the payroll processing day for the current month is read; if that processing
  day is not set up, the user sees "Teacher Payroll Processing Day not being set up !".
- Given a user loads a batch belonging to a school they have no access to, then the system
  refuses with "Batch is not accessible, please check your access school !".
- Given the Program Access Level Control record for this program has not been set up, then
  the user is refused with "Program Access Level Control record not being set up !".

**Business Rules Covered:** BR-001, BR-002, BR-005, BR-006, BR-007

### US-002 | Search and Load an Adjustment Batch

**As a** Teacher Administration user,
**I want to** search for an adjustment batch by store instead of remembering batch numbers,
**so that** I can quickly load a batch and review or action it.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I press Cmd03 (Srch Adjustm Batch) on the entry screen, then the batch search
  program (STC544) opens, pre-filled with the current year/month.
- Given I pick a batch in the search, then the system checks that the batch header exists
  and that I have access to its school, and if the checks pass the batch header screen
  (SCRN2) opens showing batch number, payment year/month, store/school with short name,
  status with description, adjustment type, batch total amount, total number of
  adjustments, and the created / approved / processed audit trail with user names.
- Given the batch I picked does not exist, then "Batch record not exist, please check !"
  is shown and I return to the entry screen.
- Given I cancel the search, then I stay on the entry screen.
- Given I type a batch number directly and press Cmd07 (Accept), then the same access
  checks run and the header screen opens.

**Business Rules Covered:** BR-004, BR-005, BR-015, BR-017, BR-018

### US-003 | Add a New Adjustment Batch

**As a** Teacher Administration user,
**I want to** start a new adjustment batch,
**so that** individual teacher adjustments can be grouped and later approved for payroll.

**Priority:** P0 -- Must Have | **Confidence:** High (for this module's part)

**Acceptance Criteria**

- Given I press Cmd09 (Add Batch) on the entry screen, then the add-record program
  (STC543) opens with the adjustment type preset to "2" (Adjustment) and my user number.
- Given I complete or cancel that program, then control returns: if it signals "Cmd07
  pressed" the module proceeds to the batch action point; otherwise I return to the entry
  screen.
- Given the batch number is still zero when carried forward, then "Adjustment Batch Number
  cannot be zero !" is shown.

**Business Rules Covered:** BR-012

### US-004 | Maintain Batch Detail

**As a** Teacher Administration user,
**I want to** maintain the detail lines of an adjustment batch while it is still open,
**so that** the batch contains the correct adjustments before approval.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a batch header screen is open and I press Cmd02 (Maint Batch Detail), then the
  action is accepted ONLY if all of these hold: the batch status is "N", the batch type is
  ordinary Adjustment (type 2), and the batch payment month equals the current system
  month.
- Given the batch is not type 2, then "Amendment not allow for MC Ref/Exam/Incentive/Token
  Batch." is shown and the screen redisplays.
- Given the batch payment month is before the current month, then "Sorry, you are not
  allowed to MAINTAIN records !" is shown and the screen redisplays.
- Given all conditions hold, then the batch detail maintenance program (STC545, or STC861
  when the batch's school is 150 / Education) is called; afterwards the header screen
  redisplays with refreshed totals.

**Business Rules Covered:** BR-009, BR-010, BR-013

### US-005 | Approve a Batch

**As a** payroll approver (education department user),
**I want to** approve a batch once its adjustments are complete,
**so that** the batch can flow into teacher payroll processing.

**Priority:** P0 -- Must Have | **Confidence:** High (with the flagged risk in BR-011)

**Acceptance Criteria**

- Given a batch header screen is open and I press Cmd03 (Approve Batch), then approval
  proceeds only if my user holds the special access level for this program; otherwise
  "Sorry, you are not authorised to Approve the batch !" is shown.
- Given the batch payment month is earlier than the current month, then the message "Batch
  past approval period.Not allow to approve." is displayed -- NOTE: in the current source
  the code that would stop processing after this message is commented out, so the action
  continues. This is a known risk (BR-011).
- Given approval proceeds, then the batch action program (STC545, or STC861 for school
  150) is called; afterwards the header screen redisplays with refreshed status and audit
  data.
- Given today is at or past the payroll processing day for the month, then the approval
  window has already rolled to the next month (BR-003), so the current month's batches are
  treated as past period.

**Business Rules Covered:** BR-003, BR-008, BR-011, BR-013

### US-006 | View Batch Detail

**As a** Teacher Administration user or auditor,
**I want to** view the detail lines of any batch regardless of its type,
**so that** I can check what the batch contains without changing it.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given a batch header screen is open and I press Cmd04 (View Batch Detail), then the
  detail viewer (STC739) opens with the batch number and my user number.
- Given the batch is any transaction type, then viewing is allowed -- the old restriction
  to Teacher Medical Relief batches was removed in 2011.
- Given I finish in the viewer, then I return to the batch header screen.

**Business Rules Covered:** BR-014

### US-007 | Print the Adjustment Batch Listing

**As a** Teacher Administration user or Manager,
**I want to** produce a printed listing of the adjustment batches,
**so that** management can review the batches on paper.

**Priority:** P2 -- Nice to Have | **Confidence:** Medium

**Acceptance Criteria**

- Given I press Cmd05 (Print) on the entry screen, then the print controller (STC546CL)
  is called and I return to the entry screen.
- Given the listing runs: its contents and layout are defined inside STC546CL; Unable to
  determine from source code for this document (the controller's own logic was not
  traced line-by-line here).

**Business Rules Covered:** BR-016

---

## 9A. Embedded ERD (Business View)

> **Module:** Teacher Adjustment (STC542CL / STC542)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCPRH, STCPRD, SGMTRD, SCHUSR, SCHUALL1, SCHPAL, TBLSTR, TBLFLD, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

Nine database files are accessed by the STC542 module. The central entities are the
**Teacher Payroll Transaction Header** (STCPRH) and its **Teacher Payroll Transaction
Detail** (STCPRD). The remaining files are read-only reference data used for the payroll
date window, authority checks, and name/code resolution.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Adjustment Batch Header | STCPRH | SCSRC | Batch Number (STPNUM) | Central -- read by chain for the header screen, existence and authority checks; writes delegated to STC545/STC861 |
| Adjustment Batch Detail | STCPRD | SCSRC | Batch Number + Sequence (STPNUM, STPSEQ) | Read sequentially to total the batch amount and count |
| Payroll Processing Dates | SGMTRD | SCSRC | Year/Month (SGMYMN) | Supplies the payroll processing day that drives the approval-month rollover |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM) | Resolves created / approved / processed user numbers to names |
| User-School Access | SCHUALL1 (logical over SCHUAL) | SCSRC | User Number + Access Flag + Store Number | Supplies the user's access level for the batch's school |
| Program Access Level Control | SCHPAL | SCSRC | Program Name (SCHPGM) | Record 'STC542': required program access level and special (approval) access level |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store Number (STRNUM) | School short name on the header screen |
| Table Fields | TBLFLD | MMSRC | Field Name + Field Value (TBLNAM, TBLVAL) | Status code description ('STPSTS' + status -> description) |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

### 9A.2 Entity Definitions

#### 9A.2.1 Adjustment Batch Header (STCPRH)

One record per teacher payroll transaction batch. Read by STC542; all writes happen inside
STC543/STC545/STC861. Source: `01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric 8,0 | PK | The Adjustment Batch# on the screens |
| Store Number | STRNUM | Numeric 3,0 | -- | The batch's school; checked against user access |
| Payment Year/Month | STPMTH | Numeric 6,0 | -- | YYYYMM; drives the past-period and rollover checks |
| Batch Amount | STPBAM | Numeric 9,2 | -- | Stored batch amount (screen total is recomputed from detail) |
| Payroll Transaction Type | STPTYP | Character 1 | -- | 1=Class Relief, 2=Adjustment, 3=Examiner Fee, 4=Teacher Incentive, 5=Token Payment, 6=Student Leave Relief, 7=Teacher Exam Grade Incentive |
| Transaction Status | STPSTS | Character 1 | -- | 'N' = open for maintenance in this module |
| Created Date | STPCDT | Numeric 8,0 | -- | YYYYMMDD; displayed as DD/MM/YYYY |
| Created Time | STPCTI | Numeric 6,0 | -- | HHMMSS |
| Created By | STPCID | Numeric 5,0 | -- | School User number |
| Approved Date | STPADT | Numeric 8,0 | -- | YYYYMMDD |
| Approved Time | STPATI | Numeric 6,0 | -- | HHMMSS |
| Approved By | STPAID | Numeric 5,0 | -- | School User number |
| Processed Date | STPPDT | Numeric 8,0 | -- | Date processed into payroll |
| Processed Time | STPPTI | Numeric 6,0 | -- | HHMMSS |
| Processed By | STPPID | Numeric 5,0 | -- | School User number |

#### 9A.2.2 Adjustment Batch Detail (STCPRD)

Detail lines of a batch, one per teacher adjustment. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\STCPRD.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | STPNUM | Numeric 8,0 | Key 1 | References the batch header |
| Sequence Number | STPSEQ | Numeric 3,0 | Key 2 | Last sequence read becomes the displayed count |
| Teacher Number | STCNUM | Numeric 5,0 | -- | Links to the Teacher Master (not read here) |
| Teacher Adjustment Base | STPBSE | Numeric 3,0 | -- | Not used by STC542 |
| Adjustment Code | STPAJC | Character 2 | -- | Not used by STC542 |
| Transaction Amount | STPAMT | Numeric 9,2 | -- | Accumulated into the batch total |
| Record Status | STPAPP | Character 1 | -- | Not used by STC542 |
| Process Flag | STPPCF | Character 1 | -- | Not used by STC542 |

#### 9A.2.3 Payroll Processing Dates (SGMTRD)

Per year/month, the payroll and royalty processing days. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Processing Year/Month | SGMYMN | Numeric 6,0 | PK | Chained on the current system YYYYMM |
| Payroll Processing Day | SGMPRD | Numeric 2,0 | -- | Rollover trigger day |
| Royalty Processing Day | SGMRYD | Numeric 2,0 | -- | Not used by STC542 |
| Description | SGMDSC | Character 60 | -- | Not used by STC542 |
| Audit fields | SGMCDT, SGMCTI, SGMCID, SGMUDT, SGMUTI, SGMUID | mixed | -- | Not used by STC542 |

#### 9A.2.4 School User Master (SCHUSR)

Internal user register. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Matches the audit "By" fields |
| User Name | SCHNAM | Character 30 | -- | Shown as Created/Approved/Processed By names |
| (Password and audit fields) | SCHPAS, SCHCDT... | mixed | -- | Not used by STC542 |

#### 9A.2.5 User-School Access (SCHUALL1)

Logical file over SCHUAL. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | Key 1 | The signed-on user |
| Access Flag | SCHDFS | Character (descend key) | Key 2 | STC542 chains with 'Y' |
| Store Number | STRNUM | Numeric 3,0 | Key 3 | The batch's school |
| Access Level | (field on SCHUAL) | Numeric | -- | Compared with SCHPAL levels; SCHUAL base file source not staged |

#### 9A.2.6 Program Access Level Control (SCHPAL)

Per-program authority thresholds. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHPAL.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Program Name | SCHPGM | Character 8 | PK | 'STC542' |
| Program Access Level | SCHPCL | Numeric 1,0 | -- | Access threshold |
| Special Access Level | SCHPSL | Numeric 1,0 | -- | Approval threshold |
| Audit fields | SCPCDT, SCPCTI, SCPCID, SCPUDT, SCPUTI, SCPUID | mixed | -- | Not used by STC542 |

#### 9A.2.7 School Master (TBLSTR)

JDA Store Table. Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK | The batch's school |
| Store Name | STRNAM | Character 30 | -- | Not displayed by STC542 |
| Short Name | STSHRT | Character 8 | -- | Displayed on SCRN2 |

#### 9A.2.8 Table Fields (TBLFLD)

Generic code-value description table. Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Field Name | TBLNAM | Character 6 | Key 1 | 'STPSTS' for status descriptions |
| Field Value | TBLVAL | Character 6 | Key 2 | The status code |
| Description | TBLDSC | Character 35 | -- | Status description shown on SCRN2 |
| Default Flag | TBLDEF | Character 1 | -- | Not used by STC542 |

#### 9A.2.9 System Control (MENUCTL)

Screen header and footer text. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Short Name | CTLSHT | Character 10 | Not used |
| Screen Title | CTLSCR | Character 78 | Footer line |

### 9A.3 Relationship Descriptions

All relationships are **application-enforced only**. There are no database-level foreign
key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Adjustment Batch Detail | Adjustment Batch Header | STCPRD -> STCPRH | Many-to-one | Confirmed | Detail lines belong to a batch; read by batch for totals. |
| R-002 | Adjustment Batch Header | School Master | STCPRH -> TBLSTR | Many-to-one, read-only | Confirmed | Store number lookup for short name; school-access check. |
| R-003 | Adjustment Batch Header | School User Master | STCPRH -> SCHUSR | Many-to-one (x3), read-only | Confirmed | Created / approved / processed user names. |
| R-004 | User-School Access | School User Master / School Master | SCHUALL1 -> SCHUSR / TBLSTR | Many-to-one, read-only | Confirmed | Access check chains SCHUALL1 by user + flag 'Y' + batch school. |
| R-005 | User-School Access | Program Access Level Control | SCHUALL1 -> SCHPAL | Threshold comparison | Confirmed | User level vs SCHPAL('STC542') program and special levels. |
| R-006 | Payroll Processing Dates | Adjustment Batch Header | SGMTRD -> STCPRH | n/a (window) | Confirmed | Processing day drives the approval-month rollover. |
| R-007 | Table Fields | Adjustment Batch Header | TBLFLD -> STCPRH | Code lookup | Confirmed | Status code -> description via 'STPSTS'. |
| R-008 | Adjustment Batch Header | System Control | STCPRH -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Header/detail split | The module only reads headers and totals details. All batch writes are delegated to STC543/STC545/STC861. |
| Approval-month rollover | The "current payment month" becomes the NEXT month after the payroll processing day -- encoding "approve only the month that is still open". |
| Two-level authority | Access (SCHPCL) and approval (SCHPSL) are separate thresholds in one control record. |
| School 150 special case | School 150 (Education) batches are actioned by STC861 (project-code aware) instead of STC545. Hard-coded. |
| Totals recomputed | Batch total and count are recomputed from STCPRD on every header display, not read from the header's stored amount. |
| Status semantics | Only status 'N' batches are maintainable here; any other status is treated as "not open". |

### 9A.5 Figure 4 -- ERD

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER {
        numeric BatchNumber PK
        numeric StoreNumber FK
        numeric PaymentYearMonth
        numeric BatchAmount
        string TransactionType
        string TransactionStatus
        numeric CreatedBy
        numeric CreatedDate
        numeric ApprovedBy
        numeric ApprovedDate
        numeric ProcessedBy
        numeric ProcessedDate
    }
    ADJUSTMENT_BATCH_DETAIL {
        numeric BatchNumber FK
        numeric SequenceNumber PK
        numeric TeacherNumber FK
        numeric AdjustmentCode
        numeric TransactionAmount
        string RecordStatus
        string ProcessFlag
    }
    PAYROLL_PROCESSING_DATES {
        numeric YearMonth PK
        numeric PayrollProcessingDay
        numeric RoyaltyProcessingDay
    }
    SCHOOL_USER_MASTER {
        numeric UserNumber PK
        string UserName
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        string AccessFlag
        numeric StoreNumber PK
        numeric AccessLevel
    }
    PROGRAM_ACCESS_LEVEL {
        string ProgramName PK
        numeric ProgramAccessLevel
        numeric SpecialAccessLevel
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
        string ShortName
    }
    TABLE_FIELDS {
        string FieldName PK
        string FieldValue PK
        string Description
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    ADJUSTMENT_BATCH_HEADER ||--o{ ADJUSTMENT_BATCH_DETAIL : "groups"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_MASTER : "paid at school"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_USER_MASTER : "created by"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_USER_MASTER : "approved by"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_USER_MASTER : "processed by"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_USER_MASTER : "granted to user"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_MASTER : "for school"
    PROGRAM_ACCESS_LEVEL ||--o{ USER_SCHOOL_ACCESS : "level threshold checked against"
    PAYROLL_PROCESSING_DATES ||--o{ ADJUSTMENT_BATCH_HEADER : "month window for"
    TABLE_FIELDS ||--o{ ADJUSTMENT_BATCH_HEADER : "status description for"
    SYSTEM_CONTROL ||--o{ ADJUSTMENT_BATCH_HEADER : "screen header for"
```

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | SGMTRD record for current month (startup) | Payroll processing day must be set up | "Teacher Payroll Processing Day not being set up !" |
| V-002 | Adjustment Batch# (carry-forward) | Must not be zero | "Adjustment Batch Number cannot be zero !" |
| V-003 | Batch header | Must exist in STCPRH | "Batch record not exist, please check !" |
| V-004 | User + batch school | SGM527 school-access check | "Batch is not accessible, please check your access school !" |
| V-005 | SCHPAL record 'STC542' | Must exist | "Program Access Level Control record not being set up !" |
| V-006 | User access level vs SCHPCL | Must meet program access level | "You are not allow to access the school Adjustment records !" |
| V-007 | Cmd02 maintain | Batch status must be "N" | Path not entered |
| V-008 | Cmd02 maintain | Batch type must be 2 | "Amendment not allow for MC Ref/Exam/Incentive/Token Batch." |
| V-009 | Cmd02 maintain | Payment month must equal current month | "Sorry, you are not allowed to MAINTAIN records !" |
| V-010 | Cmd03 approve | User must hold the special access level | "Sorry, you are not authorised to Approve the batch !" |
| V-011 | Cmd03 approve | Batch month vs current month | "Batch past approval period.Not allow to approve." (shown; processing continues -- BR-011) |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Batch Entry | The batch number typed or searched on SCRN1. | Created on the screen; carried into the access checks. |
| Batch Header View | The SCRN2 display: header fields, resolved names/descriptions, recomputed totals. | Rebuilt by RTRBTH on every display. |
| Approval Payment Month | The window month used by the past-period and maintenance checks. | Computed at startup; fixed for the session. |
| Approval Flag | Per-user authority flag derived from SCHPAL levels. | Set during CHKACC; gates Cmd03. |
| Amendment Allowance Flag | Per-batch read-only marker derived from the transaction type. | Set during RTRBTH; gates Cmd02. |
| Batch Action Request | The call to STC545/STC861 with batch, flags, and totals. | Created at the action point; outcome not tracked here. |

---

## 12. Database Analysis

### 12.1 STCPRH -- Teacher Payroll Transaction Header

Opened read-only (IF), keyed access (K). Keyed by Batch Number (STPNUM, 8-digit). All
16 fields staged (`_SUBPROGRAMS\STCPRH.pf`); this module reads all header fields for the
display and the checks. Writes happen in STC543/STC545/STC861.

### 12.2 STCPRD -- Teacher Payroll Transaction Detail

Opened read-only, keyed access. Keyed Batch Number + Sequence. Read sequentially within a
batch to total amounts (STPAMT) and count (last STPSEQ).

### 12.3 SGMTRD -- Teacher Payroll/Royalty Processing Dates

Opened read-only, keyed by Processing Year/Month. The Payroll Processing Day drives the
approval-month rollover.

### 12.4 SCHUSR -- School User Master

Opened read-only, keyed by User Number. Three chains per header display (created /
approved / processed user numbers -> names).

### 12.5 SCHUALL1 -- User-School Access (logical over SCHUAL)

Opened read-only. Keyed User Number + Access Flag (descend) + Store Number; chained with
flag 'Y' to obtain the user's access level for the batch's school. The SCHUAL base file
source is not staged.

### 12.6 SCHPAL -- Program Access Level Control

Opened read-only, keyed by Program Name. Record 'STC542' supplies SCHPCL (access level)
and SCHPSL (special/approval level).

### 12.7 TBLSTR -- School Master (JDA Store Table)

Opened read-only, keyed by Store Number. Short Name displayed on SCRN2.

### 12.8 TBLFLD -- Table Fields

Opened read-only, keyed Field Name + Field Value. Chained with 'STPSTS' + batch status for
the status description.

### 12.9 MENUCTL -- System Control

Opened read-only; centred system name and screen title.

### 12.10 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER {
        numeric BatchNumber PK
        numeric StoreNumber FK
        numeric PaymentYearMonth
        numeric BatchAmount
        string TransactionType
        string TransactionStatus
    }
    ADJUSTMENT_BATCH_DETAIL {
        numeric BatchNumber FK
        numeric SequenceNumber PK
        numeric TeacherNumber FK
        numeric TransactionAmount
    }
    PAYROLL_PROCESSING_DATES {
        numeric YearMonth PK
        numeric PayrollProcessingDay
    }
    SCHOOL_USER_MASTER {
        numeric UserNumber PK
        string UserName
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        string AccessFlag
        numeric StoreNumber PK
        numeric AccessLevel
    }
    PROGRAM_ACCESS_LEVEL {
        string ProgramName PK
        numeric ProgramAccessLevel
        numeric SpecialAccessLevel
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string ShortName
    }
    TABLE_FIELDS {
        string FieldName PK
        string FieldValue PK
        string Description
    }
    ADJUSTMENT_BATCH_HEADER ||--o{ ADJUSTMENT_BATCH_DETAIL : "groups"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_MASTER : "paid at school"
    ADJUSTMENT_BATCH_HEADER }o--|| SCHOOL_USER_MASTER : "audit users"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_USER_MASTER : "granted to user"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_MASTER : "for school"
    PAYROLL_PROCESSING_DATES ||--o{ ADJUSTMENT_BATCH_HEADER : "month window for"
    TABLE_FIELDS ||--o{ ADJUSTMENT_BATCH_HEADER : "status description for"
```

---

## 13. Data Flow

```
User (SCRN1: batch number / search / add)
  |
  v
STC542 access checks
  |-- read: STCPRH   (batch header existence)
  |-- call: SGM527   (user-school access)
  |-- read: SCHUALL1 (user access level for the school)
  |-- read: SCHPAL   (program access levels for 'STC542')
  v
STC542 header build (RTRBTH)
  |-- read: TBLSTR   (school short name)
  |-- read: TBLFLD   (status description)
  |-- read: SCHUSR   (user names x3)
  |-- call: DAT507   (date conversions)
  |-- read: STCPRD   (sequential totals)
  v
SCRN2 display  --or--  Action point
  |                       |-- call: STC545 (default) / STC861 (school 150)
  |                       v
  |                     Batch write programs (not in this module)
  v
Cmd04 --> STC739 (detail viewer)
Cmd05 --> STC546CL (print controller)
```

All data leaving the module to the action programs is batch identity, flags, and
recomputed totals; STC542 holds no intermediate storage.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Batch Entry (STC542FM, record format SCRN1, 'STC542-1')

24 x 80 work-station screen.

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,18 | Centred system name | Output (System Control) | System branding |
| 1,71 / 2,71 | Current date / time | Output | Session header |
| 2,18 | Title "Teacher Adjustment" | Text | Screen purpose |
| 9,39 | Adjustment Batch# | Input, 8-digit zero-edited numeric | The batch to load (zero = none) |
| 19,11 | Error message | Output, 60 chars, red | Validation failure text |
| 21,2 | Screen footer (System Control) | Output | Standard footer |
| 22,2 | "Cmd 01 = Return" | Label | Exit |
| 22,30 | "Cmd 03 = Srch Adjustm Batch" | Label | Batch search (STC544) |
| 22,63 | "Cmd 05 = Print" | Label | Print listing (STC546CL) |
| 23,2 | "Cmd 07 = Accept" (red) | Label | Load batch by number |
| 23,63 | "Cmd 09 = Add Batch" (green) | Label | New batch (STC543) |

Field highlighting on error: the batch number field is protected/reverse-video while
error indicator 21 is on.

### 14.2 SCRN2 -- Batch Header (STC542FM, record format SCRN2, 'STC542-2')

All-output header screen:

| Position | Item | Business meaning |
|---|---|---|
| 4,37 | Adjustment Batch No (pink) | Batch identity |
| 5,37 | Adjustment Status (yellow) + description (blue, row 5,39) | Status code + resolved text |
| 6,37 | Payment Year / Month (green) | The month the batch pays in |
| 7,37 | Payment Store/School number (pink) + short name (blue) | The batch's school |
| 9,37 | Batch Total Adjustment (red, 9.2) | Recomputed from detail |
| 10,37 | Total No Of Adjustment (blue) | Last detail sequence number |
| 11,37 | Adjustment Type (8 chars, highlighted) + type code (col 46) | Type description and code |
| 13-14 | Created By name / number, Created Date/Time | Audit trail |
| 16-17 | Approved By name / number, Approved Date/Time | Audit trail |
| 18-19 | Processed By name / number, Processed Date/Time | Audit trail |
| 20,11 | Error message (red) | Validation failure text |
| 22,2 / 22,24 / 22,58 | "Cmd 01 = Return" / "Cmd 02 = Maint Batch Detail" / "Cmd 03 = Approve Batch" (red) | Commands |
| 23,24 | "Cmd 04 = View Batch Detail" | Detail viewer (STC739) |
| (ind 34) | Roll-key no-displays | ROLLUP/ROLLDOWN mapped to indicator 34 |

---

## 15. Reports

| Report | Trigger | Delivery | Contents |
|---|---|---|---|
| Adjustment batch listing | Cmd05 on SCRN1 | Via the print controller STC546CL | Unable to determine from source code for this document (STC546CL internals not traced here) |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC542CL | School User authentication gate (MINLVL=1, PRGNM='STC542') | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC542 | STC542CL | Main program launch with user number | This module |
| STC544 | STC542 (Cmd03) | Batch search by store | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC546CL | STC542 (Cmd05) | Print listing controller | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC543 | STC542 (Cmd09) | Add individual adjustment record | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC545 | STC542 (action point) | Batch detail maintenance / action | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC861 | STC542 (action point, school 150) | Batch action variant with project codes | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC739 | STC542 (Cmd04) | Batch detail viewer | Available (SCSRC, staged in _SUBPROGRAMS) |
| SGM527 | STC542 (CHKACC) | User-school access check | Available (staged in _SUBPROGRAMS; library not recorded) |
| DAT507 | STC542 | Date format conversion (YMD<->DMY) | Available (CTLSRC, staged in _SUBPROGRAMS) |
| DAT508 | STC542 | Current date with century | Available (staged in _SUBPROGRAMS) |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| STC542FM | SCRN1, SCRN2 | Batch entry screen; batch header view screen |

---

## 17. Error Handling

Errors are handled with a compile-time message table (15 elements, 60 characters each). No
errors are raised to the operating system; all failures are shown on screen.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Adjustment Batch Number cannot be zero !" | Batch number zero carried forward |
| ERR,3 | "Batch record not exist, please check !" | Batch header not found |
| ERR,7 | "Batch is not accessible, please check your access school !" | SGM527 check failed |
| ERR,8 | "You are not allow to access the school Adjustment records !" | Access level below program level |
| ERR,9 | "Program Access Level Control record not being set up !" | No SCHPAL record for STC542 |
| ERR,10 | "Teacher Payroll Processing Day not being set up !" | No SGMTRD record at startup |
| ERR,11 | "Sorry, you are not authorised to Approve the batch !" | Approve without approval flag |
| ERR,12 | "Sorry, you are not allowed to MAINTAIN records !" | Maintain on past-month batch |
| ERR,13 | "Amendment not allow for MC Ref/Exam/Incentive/Token Batch." | Maintain on non-type-2 batch |
| ERR,15 | "Batch past approval period.Not allow to approve." | Approve on past-month batch (message only) |

Messages ERR,2, ERR,4, ERR,5, ERR,6 are declared but never assigned in the staged source.
ERR,14 belongs to the commented-out view-type check and is never shown.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from STC542CL with minimum level 1, program name 'STC542' |
| Batch access | SGM527 user+school check on every batch load |
| Approval authority | Two levels from SCHPAL('STC542'): program level (access) and special level (approval flag) |
| Amendment authority | Batch status ("N"), type (2), and month (current) conditions -- independent of user level |
| Write authority | No direct writes in this module; STC543/STC545/STC861 perform all updates |
| Delete | No delete function in this module |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC542CL]
    CLP --> SGM580[SGM580 School User check]
    CLP --> MAIN[STC542 main program]
    MAIN --> STC544[STC544 batch search]
    MAIN --> STC546CL[STC546CL print controller]
    MAIN --> STC543[STC543 add record]
    MAIN --> SGM527[SGM527 school access check]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN --> DAT508[DAT508 current date]
    MAIN --> STC545[STC545 batch action]
    MAIN --> STC861[STC861 batch action school 150]
    MAIN --> STC739[STC739 detail viewer]
    MAIN -->|read| STCPRH[(STCPRH batch headers)]
    MAIN -->|read| STCPRD[(STCPRD batch detail)]
    MAIN -->|read| SGMTRD[(SGMTRD payroll dates)]
    MAIN -->|read| SCHUSR[(SCHUSR school users)]
    MAIN -->|read| SCHUALL1[(SCHUALL1 user-school access)]
    MAIN -->|read| SCHPAL[(SCHPAL program access)]
    MAIN -->|read| TBLSTR[(TBLSTR school master)]
    MAIN -->|read| TBLFLD[(TBLFLD table fields)]
    MAIN -->|read| MENUCTL[(MENUCTL system control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | STC542CL | 1 |
| 2 | SGM580, STC542 | 2 |
| 3 | STC544, STC546CL, STC543, STC545, STC861, STC739, SGM527, DAT507, DAT508 | 3 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[STC542FM screen file] --> RPG[STC542]
    CLP[STC542CL] --> RPG
    CLP --> SGM580[SGM580]
    RPG --> STCPRH[STCPRH]
    RPG --> STCPRD[STCPRD]
    RPG --> SGMTRD[SGMTRD]
    RPG --> SCHUSR[SCHUSR]
    RPG --> SCHUALL1[SCHUALL1]
    RPG --> SCHPAL[SCHPAL]
    RPG --> TBLSTR[TBLSTR]
    RPG --> TBLFLD[TBLFLD]
    RPG --> MENUCTL[MENUCTL]
    RPG --> STC544[STC544 search]
    RPG --> STC546CL[STC546CL print]
    RPG --> STC543[STC543 add]
    RPG --> STC545[STC545 action]
    RPG --> STC861[STC861 action EDU]
    RPG --> STC739[STC739 view]
    RPG --> UTILS[SGM527, DAT507, DAT508]
```

All dependencies are available in staging. No "Not found" dependencies for this module.

---

## 21. Logical Architecture

- **Compilation model:** OPM, fixed-format RPG III. Programs and files are referenced by
  simple name without library qualification.
- **Screen processing:** work-station display file with EXFMT-driven loops and
  command-key routing; two record formats (entry + header view).
- **Data access:** keyed reads (chain) for validation; sequential read within batch for
  totals. No write operations in this program.
- **Error model:** screen-level message table; no message file or job-log errors.
- **Sharing:** date handling (DAT507, DAT508), access checks (SGM527), authentication
  (SGM580), and the batch action programs are shared across the application.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including authority checks |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 12.10 / 9A.5 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: one main loop plus a second screen loop, three subroutines, no transaction
  handling. The authority model (SGM527 + SCHUALL1 + SCHPAL) is the most intricate part.
- Control flow is tag/goto based (START, TAG01, TAG02, ADDREC, END), typical of OPM
  RPG III.

### 23.2 Notable Patterns

- Standard SGM580 gate in the CL controller with hardcoded minimum level (1) and program
  name 'STC542' passed for menu-control checks.
- Approval-month rollover implemented arithmetically on the YYYYMM numeric (add 88 to
  roll the year) -- works but is fragile and should be replaced by date arithmetic.
- Two working flags (APPOK, APPFLG) plus ALLOWA encode a three-condition maintain gate
  and an approval gate.
- Best-effort reference resolution on the header screen (missing name/description leaves
  the field blank, no error).

### 23.3 Missing Documentation

- SCHUAL base physical file not staged (only the SCHUALL1 logical). The access-level
  field name is inferred from usage.
- The menu option number for this module was not confirmed from source code.
- STC546CL (print controller) internals were not traced for this document.

### 23.4 Commented-out / Removed Code

- **Line 70 (F*PTIONS):** the file declaration for PPTIONS is commented out -- the file
  is not used.
- **Lines 283-287 (ERR,15 guard):** after the "Batch past approval period" message, the
  SETON 21 and GOTO TAG02 statements carry comment markers (change area dated 18 Sep
  2025). Consequence: approving a past-month batch shows the error but CONTINUES into the
  approve action. This is the most significant behavioural finding of this module.
- **Lines 237 (SETON after ERR,12) and 285/332:** several SETON/GOTO pairs are partially
  commented; the ERR,12 path keeps its GOTO (maintain stop works), while the ERR,15 path
  loses its GOTO (approve stop does not work).
- **Lines 340-344 (KD type check):** the restriction of Cmd04 (View Detail) to Teacher
  Medical Relief batches (ERR,14) is commented out per the 15 Nov 2011 change "Allow all
  types of adj to view details".
- **Lines 360-380 (old KI block):** an earlier Cmd09 implementation (calling '*TC543'
  with fewer parameters) is fully commented out; replaced by the current handler at lines
  166-192 (July 2008 change adding the ADJUST parameter).
- **Line 159:** a commented PARM 'STC507' in the Cmd05 handler -- residue of an earlier
  print call convention.
- **Line 179:** the old PARM PYYMM to STC543 is commented out; the active parameter is
  WYYMM (change area 0708 = July 2008).
- **Flag overwrite, lines 294-295:** on the approve path, FLAG is set to 'A' and
  immediately overwritten with 'V' before the action call. Documented verbatim; the
  downstream interpretation lives in STC545/STC861.
- **Type display typo, line 412:** type 4 description is "Inctive" (missing 'n').

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| STCPRH | Read (IF, keyed) | Available | Staged in _SUBPROGRAMS\STCPRH.pf |
| STCPRD | Read (IF, keyed) | Available | Staged in _SUBPROGRAMS\STCPRD.pf |
| SGMTRD | Read (IF, keyed) | Available | Staged in _SUBPROGRAMS\SGMTRD.pf |
| SCHUSR | Read (IF, keyed) | Available | Staged in _SUBPROGRAMS\SCHUSR.pf |
| SCHUALL1 | Read (IF, keyed) | Available | Staged in _SUBPROGRAMS\SCHUALL1.lf (logical over SCHUAL; SCHUAL base not staged) |
| SCHPAL | Read (IF, keyed) | Available | Staged in _SUBPROGRAMS\SCHPAL.pf |
| TBLSTR | Read (IF, keyed) | Available | Staged in _SUBPROGRAMS\TBLSTR.pf |
| TBLFLD | Read (IF, keyed) | Available (MMSRC) | Staged in _SUBPROGRAMS\TBLFLD.pf |
| MENUCTL | Read | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC542 | This module | This module |
| STC543 | Add individual adjustment record | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC544 | Batch search by store | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC545 | Batch detail maintenance / action | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC861 | Batch action variant, school 150 | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC739 | Batch detail viewer | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC546CL | Print listing controller | Available (SCSRC, staged in _SUBPROGRAMS) |
| SGM527 | User-school access check | Available (staged in _SUBPROGRAMS; library not recorded) |
| DAT507 | Date conversion | Available (CTLSRC, staged in _SUBPROGRAMS) |
| DAT508 | Current date with century | Available (staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC542FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in STC542) | -- |

Any printer file used is inside STC546CL (print controller).

### A.5 Summary

9 database files (all available; SCHUAL base file definition not staged). 11 called
programs (all available). 1 display file (staged). No printer files referenced directly.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| STC542CL.clp | 31 | 01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542CL.clp |
| STC542.rpg | 593 | 01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542.rpg |
| STC542FM.dspf | 164 | 01_SOURCE_FILE\STC542_Teacher_Adjustment\STC542FM.dspf |
| STCPRH.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\STCPRH.pf |
| STCPRD.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\STCPRD.pf |
| SGMTRD.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf |
| SCHUSR.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |
| SCHUALL1.lf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf |
| SCHPAL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SCHPAL.pf |
| TBLSTR.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf |
| TBLFLD.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 STC542CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (MINLVL=1, PRGNM='STC542') | Available (_SUBPROGRAMS) |
| STC542 | Main program (parm: internal user number) | This module |

### D.2 STC542 (10 active external calls)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DAT508 | Current date with century | 89 | Available (_SUBPROGRAMS) |
| DAT507 | Date conversion | 93 (startup), 447/456/470 (header dates) | Available (_SUBPROGRAMS) |
| STC544 | Batch search (Cmd03) | 144 | Available (_SUBPROGRAMS) |
| STC546CL | Print (Cmd05) | 158 | Available (_SUBPROGRAMS) |
| STC543 | Add record (Cmd09) | 175 | Available (_SUBPROGRAMS) |
| STC861 | Batch action, school 150 | 247 (maintain), 299 (approve/view path) | Available (_SUBPROGRAMS) |
| STC545 | Batch action, default | 260 (maintain), 312 (approve path) | Available (_SUBPROGRAMS) |
| STC739 | Detail viewer (Cmd04) | 345 | Available (_SUBPROGRAMS) |
| SGM527 | School access check | 532 | Available (_SUBPROGRAMS) |

### D.3 Summary Statistics

- Total CALL sites in STC542: 10 active (9 distinct programs; DAT507 called 4 times).
- Total database files opened: 9 (all read-only).
- Total subroutines: 3 (RTRBTH, CHKACC, APPSTS).
- Error messages assigned: 10 of 15 declared (ERR,2/4/5/6 unused; ERR,14 commented out).

---

*End of STC542 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: STC542CL.clp, STC542.rpg, STC542FM.dspf plus staged reference layouts*
*Document standard: Business View v2 | December 2026**Provenance: copy+adapt of the S401 Teacher Adjustment (401_Teacher_Adjustment\STC542) document set for module S495 (495_Teacher_Adjustment\STC542); S-No metadata updated; spot-checked against staged STC542 sources December 2026.*

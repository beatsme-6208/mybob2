# SXM541 -- Exam Schedule Details Enquiry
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

The Exam Schedule Details Enquiry module (SXM541) is a single-record enquiry screen over
the Examination Schedule Batch Header file. The user enters an Examination Schedule Batch
number (or searches for one with Cmd02 via the SXM558 batch search popup, or steps
through batches with Roll-Up / Roll-Down) and the module loads the batch header and
displays its full detail: centre (number plus short name, or the literal 'Licencee' when
the centre code is unknown), schedule date (day/month/year), exam studio, exam code and
name (from the Exam Master), schedule start/end times, tea break 1 and 2 times, lunch
times, batch status character with its description (from the shared field-description
table TBLFLD), three examiner lines (number, type, and name resolved via the examiner
register plus the teacher/examiner or staff master through the SST508 name utility), and
the creation/update audit trail with resolved user names.

The controller SXM541CL enforces access through the shared school-user authority check
SGM580 (group 'SCH', program 'SXM541', minimum level 1). Cmd09 launches the Create New
Exam Schedule program (SXM544). The module writes nothing to the database.

Two error messages exist: batch number blank ('01') and batch not found ('02'). All
reference lookups are best-effort and blank fields silently on a miss. A Cmd07-labelled
"Display Only" branch calls the schedule view program SXM542, but its entry condition is
not provable from the staged source (no statement sets the gating indicator).

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM541CL.CLP | CL controller (SGM580 authority check + launch) | 01_SOURCE_FILE\SXM541_Exam_Schedule_Details_Enquiry\SXM541CL.CLP |
| SXM541.RPG | Main enquiry program (416 lines staged) | 01_SOURCE_FILE\SXM541_Exam_Schedule_Details_Enquiry\SXM541.RPG |
| SXM541FM.DSPF | Display file (SCRN1) | 01_SOURCE_FILE\SXM541_Exam_Schedule_Details_Enquiry\SXM541FM.DSPF |
| TBLSTR.pf / SCHUSR.pf / TBLFLD.pf / SST508.rpg | Reference files and utility (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### 1.2 Scope

**In scope:** everything done by SXM541CL and SXM541 with the staged sources, including
the authority gate, batch-number validation, batch load and detail resolution, roll-key
stepping, and the launches of SXM558 / SXM544.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical/logical
file definitions of SXMSDH, SGMEXM, SXMENR, SXMTCH, and STCMST; the behaviour of
SXM558, SXM544, and SXM542 (SXM558 and SXM544 are documented in their own modules); and
the internal behaviour of SST508 beyond its call interface.

---

## 2. Program Overview

### 2.1 SXM541CL -- CL Controller

The controller retrieves the running user profile (RTVUSRPRF), calls the shared
authority program SGM580 with 'SCH', the user profile, minimum level 1 (&MINLVL
VALUE(1)), program name 'SXM541' (&PRGNM VALUE('SXM541')), and the result fields; if the
result code &CANCOD is not 'OK' it jumps to END. Otherwise it calls SXM541 with the
5-digit parameter &INNBR (initial value 0 -- the incoming school/centre number slot).

### 2.2 SXM541 -- Schedule Batch Detail Enquiry

A fixed-format OPM RPG program (416 lines staged). Main characteristics:

- Opens the work-station display file SXM541FM and nine database files, all input-only:
  MENUCTL, STCMST, SXMTCH, SGMEXM, SXMSDH, SCHUSR, TBLSTR, SXMENR, TBLFLD. Two further
  file declarations (XMEAP, XMSDD) are commented out in the staged source.
- Accepts one parameter: INNUMB (5-digit numeric), forwarded unchanged to SXM544 on
  Cmd09.
- Main loop (EXFMT on SCRN1, single record -- no subfile) routing on the command keys
  (KA = Cmd01 end, KB = Cmd02 batch search, KI = Cmd09 new schedule) and the roll
  indicators 88/89.
- Validation: batch number zero -> ERR '01'; SXMSDH chain miss -> ERR '02' (with all
  display fields cleared).
- Subroutine GETREC: the whole detail resolution -- centre (TBLSTR, 'Licencee'
  fallback), date conversion (DAT507), exam (SGMEXM), eight time fields, status
  description (TBLFLD key 'SXSSTS' + status), three examiner lines (SXMENR then
  SXMTCH/STCMST by type, names via SST508), audit trail (SCHUSR names, DAT507 dates).
- Error message table: two entries (O-spec, ERR record).

### 2.3 SXM541FM -- Display File

One record format:

- **SCRN1** (control record, KEEP, MSGLOC(24), PRINT): header 'SXM541' (row 1, col 2),
  centred system name from MENUCTL (row 1, col 18), title 'Examination Schedule
  Enquiry-' (row 2), 'Date:' + current date (row 1, col 71), 'Time:' + current time
  (row 2, col 71), footer from MENUCTL (row 21, col 2). Input field "Examination
  Batch#..." (ES#, 8-digit zero-edited, row 3 col 31). Output fields: centre number/name,
  schedule date, studio, exam code + description, schedule/tea-break/lunch times, status
  code + description, three examiner lines, audit trail. Error line ERROR (60 chars, red,
  row 20 col 11). Command keys CF01, CF02, CF03, CF07, CF09; ROLLUP(88), ROLLDOWN(89).
  Labels: 'Cmd 01 = Return' (row 22), 'Cmd 02 = Srch Schedule Batch' (row 22), 'Cmd 07 =
  Accept to View Detl' (row 22, red), 'Cmd 09 = New Schedule' (row 23, pink).

---

## 3. Functional Specification

### 3.1 SXM541CL -- Authority Check and Launch

1. RTVUSRPRF into &ASUSR (running user profile).
2. CALL SGM580 with 'SCH', &ASUSR, &MINLVL (1), &INNBR, &USRLVL, &PRGNM ('SXM541'),
   &CANCOD, &STRNUM, &SPELVL.
3. If &CANCOD <> 'OK': go to END (module never opens).
4. CALL SXM541 PARM(&INNBR) (&INNBR = 5-digit, value 0 from the controller).

### 3.2 SXM541 -- Initialisation

1. ES# (batch number) zeroed; ADDFLG (add flag) blanked.
2. MENUCTL chained (key 1) for header/footer text; DATE10 supplies the screen date
   (SCDATE); TIME supplies TTIME; DAT507 converts the screen date from day/month/year to
   year/month/day into CURYMD.
3. START: EXFMT SCRN1; indicators 21-27 cleared (MOVEA '0000000' to *IN,21); ERROR line
   cleared.

### 3.3 SXM541 -- Key Handling

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (KA) | Return | GOTO END -- program ends. |
| Cmd02 (KB) | Srch Schedule Batch | Zero ES#; CALL SXM558 PARM ES# (batch search popup fills ES#); continue to the batch check. |
| Cmd09 (KI) | New Schedule | ADDFLG = 'A'; CALL SXM544 PARM INNUMB PARM ES#; continue. |
| Roll-Up (88) | Next batch | Read SXMSDH forward from the current position; on end-of-file ES# = 0; otherwise SETLL by ES#, read the next header, ES# = its batch number; GOTO START. |
| Roll-Down (89) | Previous batch | Read SXMSDH backward; on start-of-file ES# = *HIVAL, SETGT, read the last record backward, ES# = its batch number (wrap to last); GOTO START. |

### 3.4 SXM541 -- Batch Check and Detail Load

1. If ES# = 0: ERROR = ERR entry 01 ("Examination Schedule Batch# cannot be blank !"),
   indicator 21 on, GOTO START.
2. EXSR GETREC:
   - CHAIN SXMSDH by ES#. Not found (91): zero/blank every display field, ERROR = ERR
     entry 02 ("Examination Schedule Batch# not exist, please check!"), indicator 21 on,
     GOTO START.
   - Found: centre number -> CHAIN TBLSTR; found -> centre short name; not found ->
     'Licencee'. Schedule date via DAT507 (YMD -> DMY). Studio number. Exam number ->
     CHAIN SGMEXM; found -> exam short code + name; not found -> blanks. Eight time
     fields moved. Status character moved; TBLFLD chain with key ('SXSSTS', status);
     found -> description, else blank.
   - Examiner lines 1-3 (identical pattern): SXMENR chain by header examiner number;
     found -> register number + type; else zero/blank. Type '0' -> CHAIN SXMTCH, found
     -> SST508(first, last, other) -> 40-char name; else type not '0' -> CHAIN STCMST,
     found -> SST508 -> name. Missing master record -> blank name.
   - Audit trail: creator id/date/time and updater id/date/time moved; both dates via
     DAT507; SCHUSR chained by each id for the display names (miss -> blank).
3. Test on indicator KG: if off, GOTO START. If on, fall through to the Display Only
   branch (TAG02): OPT = '2'; CALL SXM542 with ES#, RTIME, FRDTE, TODTE, BASE#, OPT,
   ETYPE; GOTO START. NOTE: no statement in the staged source sets KG -- the condition
   that reaches this branch: Unable to determine from source code (BR-012).

---

## 4. Logical Application Structure

```
SXM541CL (CL controller)
 |-- RTVUSRPRF (running user)
 |-- CALL SGM580 ('SCH', user, min level 1, PRGNM 'SXM541')  -- authority gate
 |-- CALL SXM541 PARM(&INNBR)
 |-- SXM541 internals
      |-- Init: header text (MENUCTL), DATE10, DAT507, clear ES#/ERROR
      |-- SCRN1     Batch number input + full detail form (single record, no subfile)
      |-- Cmd01     Exit
      |-- Cmd02     Zero ES#, CALL SXM558 (batch search popup)
      |-- Cmd09     ADDFLG='A', CALL SXM544 (create new schedule)
      |-- RollUp(88)/RollDown(89)  Step ES# through SXMSDH (wrap only downward)
      |-- Batch check: ES#=0 -> ERR 01; CHAIN SXMSDH miss -> ERR 02 (clear all)
      |-- GETREC    Centre (TBLSTR/'Licencee'), date (DAT507), exam (SGMEXM),
      |             times, status (TBLFLD), examiners x3 (SXMENR -> SXMTCH/STCMST
      |             -> SST508), audit trail (SCHUSR)
      |-- TAG02     Display Only: CALL SXM542 option '2' (entry condition not
      |             provable from staged source -- KG never set)
      |-- Files read
      |    |-- SXMSDH  Schedule batch header (chain + positioned reads)
      |    |-- TBLSTR  Centre table (chain)
      |    |-- SGMEXM  Exam master (chain)
      |    |-- SXMENR  Examiner register (chain)
      |    |-- SXMTCH  Teacher/examiner master (chain, type '0')
      |    |-- STCMST  Staff master (chain, other types)
      |    |-- SCHUSR  School users (chain x2)
      |    |-- TBLFLD  Field descriptions (chain)
      |    |-- MENUCTL System control (chain key 1)
      |-- Utilities
           |-- DATE10  Screen date with century
           |-- DAT507  YMD -> DMY conversion (x3 call sites)
           |-- SST508  Name assembly (up to 3 call sites per load)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu launches SXM541CL, which authority-checks the user through SGM580 and then
   calls SXM541 with the incoming 5-digit parameter.
2. The program reads the system header text and screen date, clears the batch number and
   error line, and displays the enquiry screen.
3. The user keys a batch number, searches with Cmd02 (SXM558 popup), or steps with
   Roll-Up / Roll-Down.
4. A non-zero batch number chains the schedule batch header; a found record fills every
   display field through best-effort lookups; a missing record shows error '02'.
5. Cmd01 ends; Cmd09 launches SXM544; the Cmd07-labelled display-only branch calls
   SXM542 behind an indicator that the staged source never sets (BR-012).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu] --> B[SXM541CL: retrieve user, call SGM580 authority check]
    B --> C{Result OK?}
    C -- no --> D[Controller ends, module never opens]
    C -- yes --> E[Call SXM541 with incoming 5-digit parameter]
    E --> F[Init: header text, screen date, clear batch number and error line]
    F --> G[SCRN1: Examination Schedule Enquiry screen]
    G --> H{User action}
    H -- Cmd01 --> I[End]
    H -- Cmd02 --> J[Zero batch number, call SXM558 batch search popup] --> K
    H -- Cmd09 --> L[Call SXM544 Create New Exam Schedule] --> K
    H -- Roll-Up --> M[Next batch in SXMSDH, blank at end of file] --> K
    H -- Roll-Down --> N[Previous batch in SXMSDH, wrap to last record] --> K
    H -- Cmd07 labelled Accept to View Detl --> O[Display-only branch calls SXM542 view with option 2 -- entry condition not provable from staged source]
    K{Batch number zero?} -- yes --> P[Error 01: Batch number cannot be blank, redisplay] --> G
    K -- no --> Q[Chain SXMSDH by batch number]
    Q -- not found --> R[Clear all fields, error 02: Batch not exist, redisplay] --> G
    Q -- found --> S[Resolve centre, date, studio, exam name, times, status description, three examiner names, audit trail]
    S --> T[Redisplay screen with full detail] --> G
```

---

## 6. Decision Logic

### 6.1 Authority Gate

The controller's only decision: &CANCOD = 'OK' from SGM580 -> launch; anything else ->
end.

### 6.2 Batch Number Check

ES# = 0 after any interaction -> ERR 01 and redisplay. ES# <> 0 -> chain SXMSDH.

### 6.3 Chain Result Branches

SXMSDH miss -> clear all fields, ERR 02. Every reference chain (TBLSTR, SGMEXM, SXMENR,
SXMTCH, STCMST, SCHUSR, TBLFLD) has exactly two outcomes: found -> move resolved value;
not found -> blank (TBLSTR additionally shows the literal 'Licencee'). Examiner type
then selects the name source: '0' -> SXMTCH; otherwise -> STCMST.

### 6.4 Roll-Key Direction

Roll-Up uses forward reads with SETLL positioning (no wrap; end-of-file blanks ES#).
Roll-Down uses backward reads with SETGT positioning (start-of-file wraps to the last
record via *HIVAL).

### 6.5 The KG Gate (Unprovable)

After GETREC the program tests KG: off -> redisplay; on -> Display Only branch (SXM542).
No SETON or other statement in the staged source sets KG; whether the branch is
reachable: Unable to determine from source code.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Screen blank | Batch number zero, error line clear | Program start | Batch number entry/search/roll |
| Error shown | ERR 01 or ERR 02 on the red line, indicators 21-27 set | Blank batch number; SXMSDH chain miss | Any EXFMT cycle start (indicators cleared) |
| Detail loaded | All display fields resolved for the current batch | GETREC found-path | Roll keys, re-entry, exit |
| Program ended | LR on | Cmd01 | -- |

Screen state note: indicators 21-27 are cleared at the top of every EXFMT cycle
(MOVEA '0000000' to *IN,21), so the red-highlight error presentation does not persist
across cycles unless re-set.

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: The Controller Enforces a School-User Authority Check

SXM541CL retrieves the current user profile, then calls SGM580 with the school user group
('SCH'), the user profile, minimum level 1, and program name 'SXM541'. A non-'OK' result
ends the controller before the module opens.

Source: SXM541CL.CLP lines 20-23.

### BR-002: A Batch Number Is Required Before Details Can Load

If the Examination Batch number is zero after any interaction, error '01' ("Examination
Schedule Batch# cannot be blank !") shows and the screen redisplays; no lookup is
attempted.

Source: SXM541.RPG lines 118-122; O-spec line 415.

### BR-003: A Non-Existent Batch Number Raises Error Message '02'

The SXMSDH chain miss clears every display field and shows error '02' ("Examination
Schedule Batch# not exist, please check!").

Source: SXM541.RPG lines 151-152, 358-408; O-spec line 416.

### BR-004: Cmd02 Opens the Schedule Batch Search Popup

Cmd02 zeroes the batch number and calls SXM558 with it; a selected batch then loads
through the normal path, a blank result raises ERR 01.

Source: SXM541.RPG lines 74-81.

### BR-005: Roll-Up / Roll-Down Step the Batch Number with Wrap-Around

Roll-Up reads the next header (end-of-file blanks the number); Roll-Down reads the
previous header (start-of-file wraps to the last record via *HIVAL); both reload the
screen from START.

Source: SXM541.RPG lines 94-103, 105-114.

### BR-006: Centre Display Falls Back to the Literal Text 'Licencee'

Centre not found in TBLSTR displays 'Licencee' (2011 modification per program header).

Source: SXM541.RPG lines 153-158; header comment lines 17-19.

### BR-007: Exam Code and Name Are Resolved Best-Effort from the Exam Master

SGMEXM chain miss leaves exam code and name blank; no error.

Source: SXM541.RPG lines 168, 170-179.

### BR-008: The Batch Status Description Comes from the Shared Field-Description Table

TBLFLD chain with key ('SXSSTS', status character) resolves the description; miss leaves
it blank.

Source: SXM541.RPG lines 189-204.

### BR-009: Each of the Three Examiner Lines Resolves Number, Type, and Name

SXMENR resolves number/type per line; type '0' -> SXMTCH + SST508, otherwise -> STCMST +
SST508; master misses blank the name.

Source: SXM541.RPG lines 206-245, 247-286, 288-327.

### BR-010: Creation and Update Audit Trail Is Displayed with Resolved User Names

Create/update id, date (DAT507 YMD -> DMY), and time are displayed; names resolved by
chaining SCHUSR (miss -> blank).

Source: SXM541.RPG lines 329-355.

### BR-011: Cmd09 Launches Create New Exam Schedule

Cmd09 sets ADDFLG = 'A' and calls SXM544 with the incoming parameter and current batch
number; normal processing resumes after return.

Source: SXM541.RPG lines 84-92.

### BR-012: The Cmd07 "Display Only" Branch Exists but Its Entry Condition Is Not Provable

TAG02 calls SXM542 with option '2', but the staged source never sets the gating
indicator KG: Unable to determine from source code. SXM542 is not staged.

Source: SXM541.RPG lines 126-142; grep finds no KG-setting statement.

### BR-013: The Module Is Read-Only

All files opened input-only; the module only launches other programs.

Source: SXM541.RPG F-specs lines 21-32.

### BR-014: Two File Definitions Are Declared but Commented Out

XMEAP and XMSDD F-specs are commented out -- not live dependencies.

Source: SXM541.RPG lines 25, 28.

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Reach the Schedule Enquiry Through the Menu

**As a** School administration user, **I want to** open the Exam Schedule Details
Enquiry from the menu, **so that** I can inspect examination schedule batches.
P0 | High. Acceptance: SXM541CL authority-checks via SGM580 ('SCH', 'SXM541', min level
1); non-'OK' ends the controller; 'OK' opens the screen. BR-001, BR-013.

### US-002 | Enquire a Schedule Batch by Batch Number

**As a** Exam administration user, **I want to** type a known batch number and see its
details, **so that** I can review one specific exam schedule. P0 | High. Acceptance:
chain SXMSDH fills the detail; blank number -> ERR 01; missing batch -> ERR 02 with all
fields cleared. BR-002, BR-003, BR-007 to BR-010.

### US-003 | Search for a Schedule Batch with the Search Popup

**As a** Exam administration user, **I want to** open a batch search popup instead of
typing, **so that** I can find a batch without knowing its number. P1 | High.
Acceptance: Cmd02 zeroes the number and calls SXM558; the returned number loads through
the normal path; a blank result raises ERR 01. BR-002, BR-004.

### US-004 | Step Through Batches with the Roll Keys

**As a** Exam administration user, **I want to** page forward and backward through
schedule batches, **so that** I can review consecutive batches quickly. P1 | High.
Acceptance: Roll-Up reads the next header (blank at end of file, no wrap); Roll-Down
reads the previous header and wraps to the last record at start-of-file; both reload via
START. BR-005.

### US-005 | Read the Fully Resolved Schedule Detail

**As a** Exam administration user, **I want to** see every schedule attribute in
business terms with resolved names, **so that** I can verify a schedule without decoding
codes. P0 | High. Acceptance: centre short name (or 'Licencee' fallback); day/month/year
date; exam code/name (blank on miss); all eight times; status code + TBLFLD description;
three examiner lines with type-based name resolution via SST508; audit trail with
resolved user names and converted dates. BR-006 to BR-010.

### US-006 | Launch Create New Exam Schedule from the Enquiry

**As a** Exam administration user, **I want to** jump to the create-schedule program,
**so that** I can act on a schedule from here. P1 | High (SXM544 out of scope).
Acceptance: Cmd09 sets the add flag and calls SXM544 with the incoming parameter and the
current batch number; processing resumes after return. BR-011, BR-013.

### US-007 | Exit the Enquiry

**As a** Exam administration user, **I want to** close the enquiry with Cmd01, **so
that** I can return to the menu. P1 | High. Acceptance: the program ends; nothing is
written back. BR-013.

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Schedule Details Enquiry (SXM541CL / SXM541)
> **Physical Files:** SXMSDH, TBLSTR, SGMEXM, SXMENR, SXMTCH, STCMST, SCHUSR, TBLFLD, MENUCTL

### 9A.1 Entity Overview

Nine database files are accessed. The central entity is the **Examination Schedule Batch
Header** (SXMSDH), keyed by batch number. All other files are read-only reference
lookups.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Schedule Batch Header | SXMSDH | SCSRC | Batch number (8-digit) -- keyed logical | Central -- chained by the entered batch number; read sequentially for roll stepping |
| Centre Table | TBLSTR | -- (staged in _SUBPROGRAMS) | Centre/store number | Centre short name; 'Licencee' literal fallback |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam short code and name resolution |
| Examiner Register | SXMENR | SCSRC | Examiner number | Examiner number/type resolution per line |
| Teacher/Examiner Master | SXMTCH | SCSRC | Number | External examiner name source (type '0') |
| Staff Master | STCMST | SCSRC | Number | Internal staff name source (type not '0') |
| School User File | SCHUSR | -- (staged in _SUBPROGRAMS) | User id | Create/update user name resolution |
| Field Description Table | TBLFLD | MMSRC | Field id + value | Batch status description resolution |
| System Control | MENUCTL | CTLSRC | (chain on key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHEDULE_BATCH {
        numeric BatchNumber PK
        numeric CentreNumber
        numeric ScheduleDate
        numeric StudioNumber
        numeric ExamNumber FK
        numeric ScheduleStartTime
        numeric ScheduleEndTime
        numeric TeaBreak1Start
        numeric TeaBreak1End
        numeric LunchStart
        numeric LunchEnd
        numeric TeaBreak2Start
        numeric TeaBreak2End
        string BatchStatus
        numeric Examiner1Number FK
        numeric Examiner2Number FK
        numeric Examiner3Number FK
        numeric CreatedBy
        numeric CreatedDate
        numeric CreatedTime
        numeric UpdatedBy
        numeric UpdatedDate
        numeric UpdatedTime
    }
    CENTRE {
        numeric CentreNumber PK
        string CentreShortName
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortCode
        string ExamName
    }
    EXAMINER_REGISTER {
        numeric ExaminerNumber PK
        numeric RegisterNumber
        string ExaminerType
    }
    TEACHER_MASTER {
        numeric Number PK
        string FirstName
        string LastName
        string OtherName
    }
    STAFF_MASTER {
        numeric Number PK
        string FirstName
        string LastName
        string OtherName
    }
    SCHOOL_USER {
        numeric UserId PK
        string UserName
    }
    FIELD_DESCRIPTION {
        string FieldId
        string FieldValue
        string Description
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SCHEDULE_BATCH }o--|| CENTRE : "held at centre"
    SCHEDULE_BATCH }o--|| EXAM_MASTER : "for exam"
    SCHEDULE_BATCH }o--o| EXAMINER_REGISTER : "examiner 1-3"
    EXAMINER_REGISTER }o--o| TEACHER_MASTER : "external name src"
    EXAMINER_REGISTER }o--o| STAFF_MASTER : "internal name src"
    SCHEDULE_BATCH }o--o| SCHOOL_USER : "created/updated by"
    FIELD_DESCRIPTION }o--|| SCHEDULE_BATCH : "status description for"
    SYSTEM_CONTROL ||--o{ SCHEDULE_BATCH : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Examination Schedule Batch Header (SXMSDH)

One record per examination schedule batch. Read-only; chained by batch number for detail
load and read sequentially (SETLL/SETGT) for roll stepping. Gap: file source not staged;
fields provable from SXM541.RPG usage and the display file only. Full layout: Unable to
determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | SXSBCH | Numeric 8 | PK (inferred) | Chain/SETLL key |
| Centre Number | SXSSTR | Numeric 3 (inferred) | -- | -> Centre Table |
| Schedule Date | SXSDTE | Numeric 8 | -- | YMD -> DMY via DAT507 |
| Studio Number | SXSSTD | Numeric 3 (inferred) | -- | "Examination Studio" |
| Exam Number | SXEXMN | Numeric 6 (inferred) | FK | -> Exam Master |
| Schedule Start/End Time | SXSSTS / SXSETI | Numeric 4 | -- | HHMM colon-edited |
| Tea Break 1 Start/End | SXEB1S / SXEB1E | Numeric 4 | -- | HHMM |
| Lunch Start/End | SXELCS / SXELCE | Numeric 4 | -- | HHMM |
| Tea Break 2 Start/End | SXEB2S / SXEB2E | Numeric 4 | -- | HHMM |
| Batch Status | (status field moved to SCHSTS) | Character 1 | -- | Staged source shares the field name with the start time (line 189 vs 181); exact physical field: Unable to determine from source code |
| Examiner 1/2/3 Number | SXEEM1 / SXEEM2 / SXEEM3 | Numeric 8 (inferred) | FK | -> Examiner Register |
| Create User Id / Date / Time | (creator fields) | Numeric 5 / 8 / 6 | -- | -> School User File; DAT507 |
| Update User Id / Date / Time | (updater fields) | Numeric 5 / 8 / 6 | -- | -> School User File; DAT507 |

#### 9A.3.2 Centre Table (TBLSTR)

Store/centre register. Read-only. Staged at `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Centre/Store Number | (store number key) | Numeric 3 (inferred) | PK (inferred) | Chain key |
| Centre Short Name | STSHRT | Character 8 | -- | Fallback literal 'Licencee' on miss |

#### 9A.3.3 Exam Master (SGMEXM)

Register of exams; read-only, chained by exam number (best effort). Gap: file source not
staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (chain key) | Numeric 6 | PK (inferred) | Chain key |
| Exam Short Code | SXMSNM | Character 8 | -- | "Examination Code" |
| Exam Name | SXMNAM | Character 40 (inferred) | -- | Exam description |

#### 9A.3.4 Examiner Register (SXMENR)

Examiner reference file; read-only, chained by examiner number per line (best effort).
Gap: file source not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | (chain key) | Numeric | PK (inferred) | = header examiner number |
| Register Number | SXRTNU | Numeric 5 (inferred) | -- | Displayed examiner number |
| Examiner Type | SXETTY | Character 1 | -- | '0' = external; else internal |

#### 9A.3.5 Teacher/Examiner Master (SXMTCH)

External examiner name source; read-only, chained when type is '0'. Gap: file source not
staged. Header notes address fields widened 30 -> 40 chars on 18-Feb-2011.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Number | (chain key) | Numeric | PK (inferred) | Chain key |
| First / Last / Other Name | SXFNAM / SXLNAM / SXONAM | Character (inferred) | -- | Fed to SST508 |

#### 9A.3.6 Staff Master (STCMST)

Internal staff name source; read-only, chained when type is not '0'. Gap: file source not
staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Number | (chain key) | Numeric | PK (inferred) | Chain key |
| First / Last / Other Name | STFNAM / STLNAM / STONAM | Character (inferred) | -- | Fed to SST508 |

#### 9A.3.7 School User File (SCHUSR)

User-name directory; read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | (chain key) | Numeric 5 (inferred) | PK (inferred) | = creator/updater id |
| User Name | SCHNAM | Character 40 (inferred) | -- | Audit-trail display name |

#### 9A.3.8 Field Description Table (TBLFLD)

Shared field-description table; read-only. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Field Id | FLD1 (key part) | Character 6 | PK part (inferred) | Literal 'SXSSTS' |
| Field Value | FLD2 (key part) | Character 6 | PK part (inferred) | Status character |
| Description | TBLDSC | Character 35 (inferred) | -- | Blank on miss |

#### 9A.3.9 System Control (MENUCTL)

Screen header/footer source. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer row 21 |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | Examination Schedule Batch Header | Centre Table | SXMSDH -> TBLSTR | Many-to-one, read-only | Centre short name; 'Licencee' fallback on miss |
| R-002 | Examination Schedule Batch Header | Exam Master | SXMSDH -> SGMEXM | Many-to-one, best effort | Exam code/name; blanks on miss |
| R-003 | Examination Schedule Batch Header | Examiner Register | SXMSDH -> SXMENR | Many-to-one x3, best effort | Number/type per examiner line |
| R-004 | Examiner Register | Teacher/Examiner Master | SXMENR -> SXMTCH | Many-to-one, best effort | Type '0' external name via SST508 |
| R-005 | Examiner Register | Staff Master | SXMENR -> STCMST | Many-to-one, best effort | Other types internal name via SST508 |
| R-006 | Examination Schedule Batch Header | School User File | SXMSDH -> SCHUSR | Many-to-one x2, best effort | Audit user names |
| R-007 | Field Description Table | Examination Schedule Batch Header | TBLFLD -> SXMSDH | One-to-one lookup | Status description |
| R-008 | Examination Schedule Batch Header | System Control | SXMSDH -> MENUCTL | n/a (screen header) | Header/footer at startup |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Single-record enquiry | No subfile; one batch in, one detail form out. |
| Dual-role batch file access | Chain for detail; positioned reads for roll stepping; wrap only on Roll-Down. |
| 'Licencee' literal fallback | Hard-coded centre-name fallback when TBLSTR misses. |
| Three-fold examiner resolution | Register lookup, master lookup by type, SST508 name assembly, per line. |
| Best-effort lookups | All reference misses blank the field silently. |
| Runtime date conversion | DAT507 converts stored YMD dates to DMY for display. |
| Commented-out files | XMEAP and XMSDD declarations are commented out -- not live. |

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| ERR-01 | Examination Batch number | Must not be zero/blank after any interaction | "Examination Schedule Batch# cannot be blank !" (red error line, row 20) |
| ERR-02 | Examination Batch number vs SXMSDH | Header record must exist | "Examination Schedule Batch# not exist, please check!" (red error line, row 20) |

No other validation. All reference lookups are best-effort (blank on miss; TBLSTR miss
shows 'Licencee').

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Batch Number (ES#) | The 8-digit schedule batch being enquired | Edited by user, popup, or roll keys; drives every reload |
| Add Flag (ADDFLG) | 'A' when Cmd09 launches SXM544 | Set per key press; consumed by SXM544 call |
| Incoming Parameter (INNUMB) | 5-digit value passed by the controller, forwarded to SXM544 | Fixed for the session |
| Detail Form | The resolved display record (centre, exam, times, status, examiners, audit) | Rebuilt on every successful load; cleared on ERR 02 |
| Error Line (ERROR) | 60-char red message area | Cleared each EXFMT cycle; set by ERR 01/02 |

---

## 12. Database Analysis

### 12.1 SXMSDH -- Examination Schedule Batch Header

Opened read-only (IF, keyed). Chained by batch number for detail load; read with SETLL +
forward READ (Roll-Up) and SETGT + backward READP (Roll-Down). Fields used: batch number
(SXSBCH), centre (SXSSTR), date (SXSDTE), studio (SXSSTD), exam number (SXEXMN), times
(SXSSTS, SXSETI, SXEB1S/E, SXELCS/E, SXEB2S/E), status character, examiner numbers
(SXEEM1/2/3), audit fields. File definition not staged: full layout Unable to determine
from source code.

### 12.2 TBLSTR -- Centre Table

Opened read-only (IF, keyed). Chained by centre number for the short name (STSHRT);
literal 'Licencee' on miss. Staged at `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

### 12.3 SGMEXM -- Exam Master

Opened read-only (IF, keyed). Chained by exam number for exam short code (SXMSNM) and
name (SXMNAM). File definition not staged.

### 12.4 SXMENR -- Examiner Register

Opened read-only (IF, keyed). Chained by examiner number for register number (SXRTNU)
and type (SXETTY), x3 per load. File definition not staged.

### 12.5 SXMTCH / STCMST -- Name Sources

Opened read-only (IF, keyed). SXMTCH chained when examiner type is '0'; STCMST otherwise;
names assembled by SST508. File definitions not staged.

### 12.6 SCHUSR / TBLFLD / MENUCTL -- Reference Files

SCHUSR (chain by user id x2, names), TBLFLD (chain by 'SXSSTS' + status, description),
MENUCTL (chain key 1, header/footer). All staged in `_SUBPROGRAMS`.

### 12.7 No Write Access

No file is opened for update; the module writes nothing to the database.

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHEDULE_BATCH {
        numeric BatchNumber PK
        numeric CentreNumber
        numeric ScheduleDate
        numeric StudioNumber
        numeric ExamNumber FK
        numeric ScheduleStartTime
        numeric ScheduleEndTime
        numeric TeaBreak1Start
        numeric TeaBreak1End
        numeric LunchStart
        numeric LunchEnd
        numeric TeaBreak2Start
        numeric TeaBreak2End
        string BatchStatus
        numeric Examiner1Number FK
        numeric Examiner2Number FK
        numeric Examiner3Number FK
        numeric CreatedBy
        numeric CreatedDate
        numeric CreatedTime
        numeric UpdatedBy
        numeric UpdatedDate
        numeric UpdatedTime
    }
    CENTRE {
        numeric CentreNumber PK
        string CentreShortName
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortCode
        string ExamName
    }
    EXAMINER_REGISTER {
        numeric ExaminerNumber PK
        numeric RegisterNumber
        string ExaminerType
    }
    TEACHER_MASTER {
        numeric Number PK
        string FirstName
        string LastName
        string OtherName
    }
    STAFF_MASTER {
        numeric Number PK
        string FirstName
        string LastName
        string OtherName
    }
    SCHOOL_USER {
        numeric UserId PK
        string UserName
    }
    FIELD_DESCRIPTION {
        string FieldId
        string FieldValue
        string Description
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SCHEDULE_BATCH }o--|| CENTRE : "held at centre"
    SCHEDULE_BATCH }o--|| EXAM_MASTER : "for exam"
    SCHEDULE_BATCH }o--o| EXAMINER_REGISTER : "examiner 1-3"
    EXAMINER_REGISTER }o--o| TEACHER_MASTER : "external name src"
    EXAMINER_REGISTER }o--o| STAFF_MASTER : "internal name src"
    SCHEDULE_BATCH }o--o| SCHOOL_USER : "created/updated by"
    FIELD_DESCRIPTION }o--|| SCHEDULE_BATCH : "status description for"
    SYSTEM_CONTROL ||--o{ SCHEDULE_BATCH : "screen header for"
```

---

## 13. Data Flow

```
Menu -> SXM541CL
  |-- RTVUSRPRF -> &ASUSR
  |-- CALL SGM580 ('SCH', &ASUSR, 1, ..., 'SXM541', &CANCOD)
  |-- CANCOD = 'OK' -> CALL SXM541 PARM(&INNBR)
  v
SXM541 init
  |-- CHAIN MENUCTL (header/footer); CALL DATE10; CALL DAT507 (screen date)
  |-- ES# = 0; ERROR cleared
  v
SCRN1 (EXFMT)
  |-- Cmd01 -> END
  |-- Cmd02 -> ES# = 0; CALL SXM558 PARM ES#
  |-- Cmd09 -> ADDFLG = 'A'; CALL SXM544 PARM INNUMB PARM ES#
  |-- 88 -> READ SXMSDH forward; SETLL/READ; ES# = SXSBCH (EOF -> ES# = 0); START
  |-- 89 -> READP SXMSDH; SETGT/READP; ES# = SXSBCH (SOF -> last record)
  v
Batch check
  |-- ES# = 0 -> ERROR = ERR 01; START
  |-- CHAIN SXMSDH by ES#; miss -> clear all, ERROR = ERR 02; START
  v
GETREC
  |-- CHAIN TBLSTR (found: STSHRT; miss: 'Licencee')
  |-- DAT507 (schedule date YMD -> DMY)
  |-- CHAIN SGMEXM (found: SXMSNM, SXMNAM; miss: blanks)
  |-- times moved; status moved
  |-- CHAIN TBLFLD ('SXSSTS' + status -> TBLDSC; miss: blank)
  |-- x3 examiners: CHAIN SXMENR -> type '0'? CHAIN SXMTCH : CHAIN STCMST -> SST508 name
  |-- audit: DAT507 x2; CHAIN SCHUSR x2 (names)
  v
KG test -> START (KG never set in staged source; TAG02/SXM542 branch unreachable per source)
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SXM541FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,2 | 'SXM541' | Text | Program id |
| 1,18 | Centred system name (MENUCTL CTLCTR) | Output | System branding |
| 1,71 | 'Date:' + current date (yellow, highlighted) | Output (DATE10) | Screen date |
| 2,18 | Title 'Examination Schedule Enquiry-' | Text | Screen purpose |
| 2,65/71 | 'Time:' + current time (yellow) | Output | Current time |
| 3,8/31 | 'Examination Batch#...:' + ES# | Input, 8-digit zero-edited | Batch number to enquire |
| 4,8/31/35/44 | 'Centre / Date...:' + STRNO + CTRNAM + SCHDTE | Output | Centre number, name (or 'Licencee'), schedule date |
| 5,8/31 | 'Examination Studio...:' + STDNO | Output | Studio number |
| 6,8/31/40 | 'Examination Code.....:' + EXAM + EXMDSC | Output | Exam code and description |
| 8-11 | 'Schedule Start/End Time', 'Tea Break ... 1', 'Lunch ...', 'Tea Break ... 2' + times | Output | Eight time fields, colon-edited |
| 12,8/31/33 | 'Schedule Batch Status:' + SCHSTS + STSDSC | Output | Status code and description |
| 13-15 | 'Examiner#/Type/Name..:' + EN1-3 + EXMN1-3 + EXMNT1-3 + EXNER1-3 | Output | Three examiner lines |
| 16-19 | 'Creation By', 'Created Date / Time', 'Updated By', 'Updated Date / Time' + audit fields | Output | Audit trail |
| 20,11 | ERROR (60 chars, red) | Output | Error message line |
| 21,2 | MENUCTL CTLSCR footer | Output | Footer |
| 22,2 / 22,20 / 22,53 / 23,53 | 'Cmd 01 = Return', 'Cmd 02 = Srch Schedule Batch', 'Cmd 07 = Accept to View Detl' (red), 'Cmd 09 = New Schedule' (pink) | Text | Command labels |

Function keys declared: CF01, CF02, CF03, CF07, CF09; ROLLUP(88); ROLLDOWN(89); KEEP;
MSGLOC(24); PRINT.

---

## 15. Reports

None. The module produces no printed or spooled output of its own (the display file
carries the PRINT keyword for printer-file passthrough of the screen image, standard for
this family).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SXM541CL | Menu | Controller (authority + launch) | This module |
| SXM541 | SXM541CL | Main enquiry program | This module |
| SGM580 | SXM541CL | School user authority check | Available |
| SXM558 | SXM541 (Cmd02) | Exam Schedule Batch search popup | Available (staged, module S452) |
| SXM544 | SXM541 (Cmd09) | Create New Exam Schedule | Available (staged, module S471) |
| SXM542 | SXM541 (TAG02 branch) | Schedule view (option '2') | Not found |
| SST508 | SXM541 (GETREC) | Name assembly (first/last/other -> 40-char name) | Available (staged in _SUBPROGRAMS) |
| DATE10 | SXM541 | Screen date with century | Available (CTLSRC) |
| DAT507 | SXM541 | Date conversion (YMD -> DMY) | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SXM541FM | SCRN1 | Batch number input, full detail form, error line, command labels |

---

## 17. Error Handling

Two module-defined messages (ERR table, 60-char red line at row 20): '01' batch number
blank; '02' batch not found. Both are raised by setting the ERROR field from the ERR
table entry and indicator 21, then redisplaying. All reference-lookup misses are silent
(best-effort blanks). File-level or message-queue errors would fall through to operating
system default handling: Unable to determine from source code (no monitoring is coded).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SXM541CL: RTVUSRPRF + CALL SGM580 ('SCH', user, min level 1, PRGNM 'SXM541'); non-'OK' ends the controller |
| Access level | Minimum level 1 (&MINLVL VALUE(1) in the controller) |
| Write authority | None -- the module only reads |
| Delete | No delete function |
| Launched functions | Cmd09 launches SXM544 (create); SXM544's own authority behaviour is out of scope |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SXM541CL controller]
    CLP --> AUTH[SGM580 authority check]
    CLP --> MAIN[SXM541 main program]
    MAIN --> SXM558[SXM558 batch search popup]
    MAIN --> SXM544[SXM544 create new schedule]
    MAIN --> SXM542[SXM542 view -- not staged]
    MAIN --> SST508[SST508 name utility]
    MAIN --> DATE10[DATE10 screen date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN -->|read| SXMSDH[(SXMSDH schedule batch header)]
    MAIN -->|read| REFS[(TBLSTR, SGMEXM, SXMENR, SXMTCH, STCMST, SCHUSR, TBLFLD, MENUCTL)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | SXM541CL -> SGM580, SXM541 | 1 |
| 2 | SXM558, SXM544, SXM542, SST508, DATE10, DAT507 | 2 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SXM541FM screen file] --> RPG[SXM541]
    CLP[SXM541CL] --> RPG
    RPG --> SGM580[SGM580 authority]
    RPG --> SXM558[SXM558 popup]
    RPG --> SXM544[SXM544 create]
    RPG --> SXM542[SXM542 view, not staged]
    RPG --> UTILS[SST508, DATE10, DAT507]
    RPG --> SXMSDH[SXMSDH not staged]
    RPG --> REFFILES[SGMEXM, SXMENR, SXMTCH, STCMST not staged]
    RPG --> STAGEDREFS[TBLSTR, SCHUSR, TBLFLD, MENUCTL staged]
```

Dependencies not available in staging: SXMSDH, SGMEXM, SXMENR, SXMTCH, STCMST file
definitions and the SXM542 program (marked Not found).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III; files and
  programs referenced by simple name without library qualification.
- **Screen processing:** single-record work-station display file with EXFMT-driven main
  loop, command-key routing (KA/KB/KI), roll indicators 88/89, and change-free redisplay.
- **Data access:** one chain per reference per load plus positioned reads for roll
  stepping. No write operations.
- **Controller pattern:** authority-check CLP; all behaviour lives in the RPG.
- **Error model:** two-message ERR table on a red 60-char line; everything else is
  best-effort silent blanks.
- **Indicator hygiene:** indicators 21-27 cleared at each cycle start (MOVEA '0000000'),
  so error presentation resets automatically.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including authority gate, key handling, and batch check |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu through controller to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A.2 / 12.8 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Medium: one screen, one subroutine (GETREC, ~260 lines) with three repeated examiner
  resolution blocks and eight best-effort lookups. The staged RPG is 416 lines.
- Control flow is tag/goto/indicator-block based (START, END, TAG02; KB/KI/88/89
  indicator blocks with DO/ENDDO), typical of OPM RPG III.

### 23.2 Notable Patterns

- Authority gate in the controller with PRGNM matching the program name ('SXM541').
- 'Licencee' literal fallback for missing centres (explicitly documented in the program
  header as a 15-Mar-2011 modification).
- Three-fold repeated examiner resolution (register, master by type, SST508) -- copy-paste
  pattern; a modernisation candidate for a shared subroutine.
- Best-effort name resolution everywhere: no reference miss raises a message.
- Dates converted at runtime with DAT507 (YMD -> DMY); times stay numeric with colon
  edit words.

### 23.3 Missing Documentation

- SXMSDH, SGMEXM, SXMENR, SXMTCH, STCMST file definitions not staged; keys and layouts
  inferred from usage only.
- SXM542 (view program) not staged; only its call interface is documented.
- SXM558 / SXM544 are documented in their own modules (S452 / S471).

### 23.4 Commented-out / Removed Code

- **Commented-out file declarations:** lines 25 and 28 of SXM541.RPG declare XMEAP and
  XMSDD (keyed input) but carry a comment star in column 7 -- they are NOT compiled.
  Noted so migration analysts do not treat them as live dependencies.
- **Dead-ish Cmd07 branch:** the TAG02 "Display Only" block (CALL SXM542) is reached
  only by falling through the `NKG GOTO START` test, and no statement in the staged
  source ever sets KG. Whether the branch is reachable in the live system: Unable to
  determine from source code. The screen still labels Cmd07 = 'Accept to View Detl' and
  declares CF07.
- **Status field naming ambiguity:** line 189 (`MOVELSXSSTS SCHSTS`) uses the same field
  name that line 181 uses as a numeric start time (`Z-ADDSXSSTS SSTIME`). One of the two
  references is likely a different physical field whose name was lost in the staged copy;
  the exact status field: Unable to determine from source code.
- **Sequence-area residue:** several lines carry stray characters in the leading
  sequence-number area (columns 1-5). In OPM fixed-format RPG the sequence area is
  ignored; a line is a comment only when column 7 holds a star or dash.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SXMSDH | Read (IF; chain + positioned reads) | Not found | Central entity; definition not staged |
| TBLSTR | Read (IF, chain) | Available | Staged in _SUBPROGRAMS\TBLSTR.pf |
| SGMEXM | Read (IF, chain) | Not found | Exam master; definition not staged |
| SXMENR | Read (IF, chain) | Not found | Examiner register; definition not staged |
| SXMTCH | Read (IF, chain) | Not found | Teacher/examiner master; definition not staged |
| STCMST | Read (IF, chain) | Not found | Staff master; definition not staged |
| SCHUSR | Read (IF, chain) | Available | Staged in _SUBPROGRAMS\SCHUSR.pf |
| TBLFLD | Read (IF, chain) | Available (MMSRC) | Staged in _SUBPROGRAMS\TBLFLD.pf |
| MENUCTL | Read (IF, chain key 1) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |
| XMEAP | -- (commented out) | Not applicable | F-spec commented in source; not a live dependency |
| XMSDD | -- (commented out) | Not applicable | F-spec commented in source; not a live dependency |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM541CL | Controller (authority + launch) | This module |
| SXM541 | Main enquiry program | This module |
| SGM580 | School user authority check | Available |
| SXM558 | Batch search popup (Cmd02) | Available (staged, module S452) |
| SXM544 | Create New Exam Schedule (Cmd09) | Available (staged, module S471) |
| SXM542 | Schedule view (Cmd07 branch) | Not found |
| SST508 | Name assembly utility | Available (staged in _SUBPROGRAMS) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date conversion (YMD -> DMY) | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM541FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SXM541) | -- |

### A.5 Summary

9 live database files (4 available: TBLSTR, SCHUSR, TBLFLD, MENUCTL; 5 not found: SXMSDH,
SGMEXM, SXMENR, SXMTCH, STCMST) plus 2 commented-out declarations (XMEAP, XMSDD -- not
live). 9 programs in the call map (8 available, 1 not found: SXM542). 1 display file
(staged). No printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM541CL.CLP | 31 | 01_SOURCE_FILE\SXM541_Exam_Schedule_Details_Enquiry\SXM541CL.CLP |
| SXM541.RPG | 416 | 01_SOURCE_FILE\SXM541_Exam_Schedule_Details_Enquiry\SXM541.RPG |
| SXM541FM.DSPF | 136 | 01_SOURCE_FILE\SXM541_Exam_Schedule_Details_Enquiry\SXM541FM.DSPF |
| TBLSTR.pf / SCHUSR.pf / TBLFLD.pf / SST508.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\ |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S451_S500_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SXM541CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority check ('SCH', user, min level 1, 'SXM541') | Available |
| SXM541 | Main enquiry program (parm: &INNBR, 5-digit) | This module |

### D.2 SXM541 (7 distinct called programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| SXM558 | Batch search popup (Cmd02) | 78 | Available (module S452 folder) |
| SXM544 | Create New Exam Schedule (Cmd09) | 88 | Available (module S471 folder) |
| SXM542 | Schedule view, option '2' (TAG02 branch) | 134 | Not found |
| SST508 | Name assembly (per resolved examiner, up to 3) | 223, 236, 264, 277, 305, 318 | Available (_SUBPROGRAMS) |
| DATE10 | Screen date with century | 54 | Available (CTLSRC) |
| DAT507 | Date conversions (screen date; schedule date; create date; update date) | 58, 160, 332, 342 | Available (CTLSRC) |

### D.3 Summary Statistics

- Total CALL sites in SXM541: 6 distinct targets (SXM558, SXM544, SXM542, SST508,
  DATE10, DAT507).
- Total database files opened by SXM541: 9 live (all read-only) + 2 commented-out.
- Total subroutines: 1 (GETREC).
- Error messages: 2 defined (01, 02).

---

*End of SXM541 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: SXM541CL.CLP, SXM541.RPG, SXM541FM.DSPF plus staged reference files in 01_SOURCE_FILE\_SUBPROGRAMS*
*Document standard: Business View v2 | December 2026*
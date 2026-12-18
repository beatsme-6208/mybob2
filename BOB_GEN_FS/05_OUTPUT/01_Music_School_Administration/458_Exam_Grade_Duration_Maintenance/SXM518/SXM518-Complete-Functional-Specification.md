# SXM518 -- Exam Grade Duration Master Maintenance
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.6 |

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

**Module:** Exam Grade Duration Master Maintenance
**Primary Program:** SXM518 (OPM RPG, fixed format)
**Controller:** SXM518CL (CL)
**Screen File:** SXM518FM (record formats SCRN1 'SXM518-1', SCRN2 'SXM518-2')
**Business Area:** Music School Administration -- Exam

SXM518 maintains examination duration records: each record links an examination grade
(by grade number, SXDGNU) to a duration in minutes (SXDDUR, valid range 1-59) and a
record status (SXDSTS, 'A' = Active / 'I' = Inactive), with a free-text duration
description (SXDDTX). The module presents a two-screen pattern: a header screen (SCRN1)
that resolves an Exam Grade Code against the Examination Grade master and, on Cmd07,
opens the detail screen (SCRN2) for the grade's duration record; Cmd02 calls companion
search program SXM520 (duration records), Cmd03 calls SXM508 (grade master), Cmd05
submits the duration listing print job SXM519 via SBMPGM; Cmd07 saves (update existing
or create when the record is missing), Cmd24 deletes, Cmd01 returns without saving.
Roll keys page through duration records.

Authorisation: the controller performs a silent SGM580 School User check (program type
'SCH', minimum level 1, program name 'SXM518') and passes the resolved internal user
number (INNBR) to the program for audit stamping.

---

## 2. Program Overview

### 2.1 Identity

| Property | Value |
|---|---|
| Module name (menu) | Exam Grade Duration Master Maintenance |
| Primary program | SXM518 |
| Controller | SXM518CL |
| Language | OPM RPG (fixed format), CL |
| Source staged | 01_SOURCE_FILE\SXM518_Exam_Grade_Duration_Maintenance\ (SXM518.RPG 354 lines, SXM518CL.CLP 27 lines, SXM518FM.DSPF 157 lines) |
| Program header | "Program Name: SXM518, Written By: TEECH, MODIFIED ON: 13 MAY 2003, NOTE: Examination DURATION Master Maintenance" |

### 2.2 Files Accessed (F-spec)

| File | Type | Access | Open mode | Role |
|---|---|---|---|---|
| SXM518FM | Display | Workstation | EXFMT SCRN1 / SCRN2 | Screens |
| MENUCTL | Database | IF | Chain key 1 | Screen header/footer text |
| SGMGRD | Database | IF/K | Keyed (chain) | Examination grade master (renamed record GRDTBL) -- read-only |
| SGMGRDL1 | Database | IF/K | Keyed | Declared but NEVER used by any operation (dead declaration) |
| SGMDUR | Database | UF/K | Keyed (chain/read/write/update/delete/unlock) | Examination duration records (central file) |
| SGMEXM | Database | IF/K | Keyed (chain) | Examination master -- read-only |
| SCHUSR | Database | IF/K | Keyed (chain) | School user master (audit names) |

### 2.3 Program Parameters

| Parameter | Type | Description |
|---|---|---|
| INNUMB | Numeric 5,0 | Internal user number (SCHUSR number) resolved by SXM518CL via SGM580; used for audit stamping |

### 2.4 Control Flow Idiom

The module uses the family's letter-key command routing idiom (indicator-driven):
KA (Cmd01) end/return, KB (Cmd02) duration search, KC (Cmd03) grade search, KE (Cmd05)
print, KG (Cmd07) accept/save, KY (Cmd24) delete (SCRN2 only), NKG = Cmd07 not pressed.
Roll indicators 88/89 page duration records. Indicator 33 is set/cleared by the program
but is NOT referenced by the display file (vestigial -- see 23.5).

---

## 3. Functional Specification

### 3.1 Startup

1. Parameter INNUMB received from controller.
2. Z-ADD *ZERO EXGRNO; SETOF 33; CHAIN MENUCTL 99.
3. CALL DATE10 (SCDATE with century); TIME TTIME.
4. START: EXFMT SCRN1; MOVEA '0000000' *IN 21; ERROR blank.

### 3.2 Header Screen (SCRN1, 'SXM518-1')

Fields: Exam Grade Code (SHRTNM, input, 8 chars, row 9 col 30, indicator 21), Grade
Description (GRDDSC, output, row 9 col 39, blue), Exam Grade Number (EXGRNO, output, 6Y
zero-edited, row 10 col 30, green), error line (row 19 col 11, red), SCDATE (output row
1 col 71), TIME (row 2 col 71). Keys: CF01, CF02, CF03, CF05, CF07, ROLLUP(88),
ROLLDOWN(89). Labels: 'Cmd 01 = Return', 'Cmd 02 = Srch Exam Duration', 'Cmd 03 = Srch
Exam Grade', 'Cmd 05 = Print', 'Cmd 07 = Accept', 'Roll keys To Page'.

- KA (Cmd01): GOTO END.
- KB (Cmd02): CALL SXM520 PARM SHRTNM (duration records search). Blank return: EXGRDS
  blank, GOTO START. Non-blank: SETOF 33, EXSR ASSVAL, GOTO TAG02.
- KC (Cmd03): CALL SXM508 PARM SHRTNM (grade master search). Same pattern as KB.
- KE (Cmd05): CALL SBMPGM PARM 'SXM519' (batch print submission); GOTO START.
- Roll 88 (up): READ SGMDUR 55; N55: EXGRNO=0, SETLL SGMDUR, READ SGMDUR 55;
  EXGRNO=SXDGNU; CHAIN SGMGRD by EXGRNO 56; SHRTNM=SXMGNM; EXGRNO=SXDGNU;
  EXGRDS=SXDDTX; GOTO START.
- Roll 89 (down): READP SGMDUR 55; N55: EXGRNO=*HIVAL, SETGT SGMDUR, READP SGMDUR 55;
  same resolution as Roll 88.
- Enter (NKG) path:
  - SHRTNM blank -> GRDDSC blank, EXGRNO=0, ERROR=ERR,1, SETON 21, GOTO START.
  - SHRTNM non-blank: CHAIN SGMGRD (GRDTBL) by SHRTNM 99. Found (N99): GRDDSC=SXMGDS,
    EXGRNO=SXMGNU. Not found (99): clear both, ERROR=ERR,6 ("Examiniation Grade not
    exist !", source spelling), SETON 21. GOTO START (header redisplays with resolved
    grade info; Enter alone does NOT open the detail screen).
- KG (Cmd07) path: EXGRNO CHAIN SGMDUR 9998.
  - Found (98 off): EXSR ASSVAL; TAG02: EXFMT SCRN2; MOVEA '0000000' *IN 21; ERROR blank.
  - Not found (98 on): 98 DO loop -- CALL 'DEV500' (CMDKEY, PGMNAM 'SXM518', FILNAM
    'SGMDUR', CMD01 'Y', WRNMSG ERR,5 "Determine who is using Exam Duration before
    pressing Cmd 05"); CMDKEY='1' -> GOTO START; ELSE -> GOTO GETREC (re-chain and
    re-prompt). The GETREC tag (line 149) is ACTIVE -- column 7 is blank; the stray
    leading byte is sequence-area residue (verified at byte level, same pattern as
    SXM507/SXM526).

### 3.3 Detail Screen (SCRN2, 'SXM518-2')

Fields: Grade Short Name (SHRTNM, output, row 4 col 30, blue), Exam Grade Number
(EXGRNO, output row 4 col 39), Grade Description (GRDDSC, output row 5 col 30, pink),
Examination Code (EXMSHT, output row 8 col 30, pink), Exam Name (EXAMNM, output row 7
col 30, blue), Examination Duration (DUR, input 2Y0, row 9 col 30, indicator 21, hint
"( in Min eg.15,22,59 )"), Record Status (EXMSTS, input 1A, row 13 col 30, indicator 23,
hint "( A=Active, I=Inactive )"), Duration Description (EXGRDS, input 40A, row 11 col
30, indicator 22), audit block rows 15-19 (CREID/CRENAM, CREDTE/CRETIM, UPDID/UPDNAM,
UPDDTE/UPDTIM), error line (row 20 col 11). Keys: CF01, CF02, CF03, CF07, CF24 ('Cmd 24
= Delete', row 22 col 66, pink), CF04 (declared without a handler -- see 23.4).

- KA (Cmd01): UNLCK SGMDUR; SETOF 33; GOTO START (return without saving).
- KY (Cmd24): EXGRNO CHAIN SGMDUR 99; found (N99): DELE SGMDUR; GOTO START. Not found:
  falls through to validation.
- Validation (on key press):
  1. DUR = 0 -> ERR,1 ("Examination Duration must not be blank !"), SETON 21, TAG02.
  2. DUR <= 0 or DUR >= 60 -> ERR,4 ("Invalid Duration keyed in !"), SETON 21, TAG02.
  3. EXMSTS blank -> ERR,3 ("Exam Duration record status must not be blank !"), SETON 23.
  4. EXMSTS not 'A' and not 'I' -> ERR,2 ("Please key in A=Active , I=Inactive only !"),
     SETON 23.
- NKG (Cmd07 not pressed): GOTO TAG02 (redisplay, no save).
- KG (Cmd07) save path: EXGRNO CHAIN SGMDUR 10.
  - Found (N10): move DUR->SXDDUR, EXGRDS->SXDDTX, EXMSTS->SXDSTS; DAT507 SCDATE
    DMY->YMD; TIME SXDUTI; SXDUDT=OTDATE; SXDUID=INNUMB; UPDAT SGMDUR.
  - Not found (10): SXDGNU=EXGRNO; DUR->SXDDUR; EXMSTS->SXDSTS; EXGRDS->SXDDTX;
    creation stamps (SXDCDT via DAT507, SXDCID=INNUMB, SXDCTI via TIME) and update
    stamps (SXDUDT/SXDUTI/SXDUID); WRIT SGMDUR; SETOF 33.
  - Then GOTO START (return to header).

### 3.4 ASSVAL Subroutine (record load)

On CHAIN GRDTBL by SHRTNM (95): found -> EXGRNO=SXMGNU; on CHAIN SGMDUR by EXGRNO (10):
found -> DUR=SXDDUR, EXGRDS=SXDDTX, EXMSTS=SXDSTS, CREID=SXDCID, CRETIM=SXDCTI,
CREDTE=DAT507(SXDCDT YMD->DMY), UPDID=SXDUID, UPDTIM=SXDUTI, UPDDTE=DAT507(SXDUDT);
not found -> clear DUR/EXGRDS/EXMSTS and all audit fields. Then CHAIN SGMGRD by EXGRNO
(97): found -> EXMNO=SXMNUM, GRDDSC=SXMGDS, SHRTNM=SXMGNM. CHAIN SGMEXM by EXMNO (96):
found -> EXMSHT=SXMSNM, EXAMNM=SXMNAM; else blank both. CHAIN SCHUSR by SXDCID (88) ->
CRENAM=SCHNAM (else blank); CHAIN SCHUSR by SXDUID (89) -> UPDNAM=SCHNAM (else blank).

---

## 4. Logical Application Structure

| Section | Responsibility |
|---|---|
| SXM518CL | Retrieve IBM i user profile (RTVUSRPRF), call SGM580 (type 'SCH', MINLVL 1, PRGNM 'SXM518'); on CANCOD <> 'OK' end silently; else CALL SXM518 PARM(INNBR) |
| SXM518 main loop | START / TAG02 control blocks; SCRN1 and SCRN2 exchange via EXFMT; letter-key command routing (KA/KB/KC/KE/KG/KY, NKG, 88/89) |
| ASSVAL subroutine | Load all screen fields from GRDTBL, SGMDUR, SGMGRD, SGMEXM, SCHUSR |
| Shared utilities | DATE10 (screen date), DAT507 (date conversion), DEV500 (prompt), SBMPGM (batch print) |
| Companions | SXM520 (duration search, Cmd02), SXM508 (grade search, Cmd03), SXM519 (listing print via SBMPGM) -- none staged |

---

## 5. Process Flow

### 5.1 Narrative

1. Menu selection -> SXM518CL auth gate (SGM580, silent exit on failure).
2. SCRN1 opens. The user keys a grade code; Enter resolves the grade (description and
   number) or shows ERR,6 when the grade does not exist. Cmd02/Cmd03 search; Cmd05
   prints; roll keys page duration records.
3. Cmd07 on the header opens the detail screen when the grade's duration record exists;
   a missing record triggers the DEV500 prompt loop.
4. On SCRN2, Cmd07 validates (duration 1-59, status A/I) and saves (UPDAT existing or
   WRIT new); Cmd24 deletes; Cmd01 returns without saving.

### 5.2 Figure 1 -- Process Flow

> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Exam Grade Duration Master Maintenance] --> B{SGM580 auth type SCH min level 1}
    B -- not authorised --> C[Silent exit to menu]
    B -- authorised --> D[SCRN1 header screen]
    D --> E{User action}
    E -- Cmd01 --> F[Program end]
    E -- Cmd02 --> G[Call SXM520 duration search, ASSVAL, open SCRN2]
    E -- Cmd03 --> H[Call SXM508 grade search, ASSVAL, open SCRN2]
    E -- Cmd05 --> I[SBMPGM submit SXM519 print job] --> D
    E -- Roll keys --> J[Page duration records, refresh header] --> D
    E -- Enter --> K{Grade code blank?}
    K -- yes --> L[ERR,1 highlight 21] --> D
    K -- no --> M{Grade code in grade master?}
    M -- no --> N[ERR,6 Examiniation Grade not exist] --> D
    M -- yes --> O[Show grade description and number] --> D
    E -- Cmd07 --> P{Duration record exists for grade number?}
    P -- yes --> Q[ASSVAL load, open SCRN2]
    P -- no --> R[DEV500 prompt ERR,5]
    R -- answer 1 --> D
    R -- other answer --> R
    Q --> S{SCRN2 action}
    S -- Cmd01 --> T[Unlock, return without save] --> D
    S -- Cmd24 --> U{Record exists?}
    U -- yes --> V[Delete record] --> D
    U -- no --> S
    S -- Cmd07 --> W{Validate duration 1-59 and status A or I}
    W -- invalid --> X[Error message, highlight, redisplay] --> S
    W -- valid --> Y{Record exists?}
    Y -- yes --> Z[UPDAT with update audit stamp] --> D
    Y -- no --> AA[WRIT new record with creation and update stamps] --> D
```

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| Auth gate | CANCOD = 'OK' (SGM580) | CALL SXM518 | End silently |
| Header Enter | SHRTNM blank | ERR,1 + SETON 21 + redisplay | Chain GRDTBL |
| Header Enter | GRDTBL chain found (N99) | GRDDSC/EXGRNO resolved, redisplay | ERR,6 + SETON 21 + redisplay |
| Header Cmd07 | SGMDUR chain found (98 off) | ASSVAL -> TAG02 (SCRN2) | DEV500 prompt loop (ERR,5) |
| DEV500 reply | CMDKEY = '1' | GOTO START (header) | GOTO GETREC (re-chain, re-prompt) |
| SCRN2 delete | SGMDUR chain found (N99) | DELE SGMDUR -> START | Fall through to validation |
| SCRN2 validation | DUR = 0 | ERR,1 + SETON 21 + redisplay | Continue |
| SCRN2 validation | DUR <= 0 or >= 60 | ERR,4 + SETON 21 + redisplay | Continue |
| SCRN2 validation | EXMSTS blank | ERR,3 + SETON 23 + redisplay | Continue |
| SCRN2 validation | EXMSTS not 'A'/'I' | ERR,2 + SETON 23 + redisplay | Continue |
| SCRN2 save | SGMDUR chain found (N10) | UPDAT with update stamp | WRIT with creation + update stamps |

---

## 7. State Transitions

| State | Entry | Exit |
|---|---|---|
| Header (SCRN1) | START / after save / delete / DEV500 answer '1' | Cmd01 end; Cmd02/Cmd03 -> Detail; Cmd07 (record exists) -> Detail |
| Detail (SCRN2) | Header Cmd07 (found) / Cmd02 / Cmd03 via ASSVAL | Cmd01 -> Header; Cmd24 -> delete -> Header; Cmd07 -> save -> Header |
| DEV500 prompt loop | Header Cmd07 with missing duration record | '1' -> Header; other -> re-prompt |

---

## 8. Business Rules

Full text of each rule is in SXM518-Business-Rules-Wiki.md (BR-001..BR-013). Summary:

| ID | Rule |
|---|---|
| BR-001 | SGM580 School User auth (type 'SCH', min level 1); silent exit on failure |
| BR-002 | INNUMB (internal user number) stamped into creation/update audit fields; names resolved from SCHUSR |
| BR-003 | Two-screen pattern: header resolves the grade code, Cmd07 opens detail; Enter alone refreshes; Cmd01 returns without saving |
| BR-004 | Grade without a duration record (Cmd07) -> DEV500 prompt loop ("Determine who is using Exam Duration before pressing Cmd 05"); answer '1' returns to header |
| BR-005 | Cmd02 -> SXM520 duration records search; blank return resets header; returned code loads record via ASSVAL |
| BR-006 | Cmd03 -> SXM508 grade master search; same load pattern |
| BR-007 | Cmd05 -> SBMPGM 'SXM519' batch print of duration listing |
| BR-008 | Duration must be 1-59 minutes (0 -> ERR,1; <=0 or >=60 -> ERR,4) |
| BR-009 | Record status must be 'A' or 'I' (blank -> ERR,3; other -> ERR,2) |
| BR-010 | Cmd07 save: UPDAT existing or WRIT new (creation + update stamps); create branch reachable via search landing on a grade without a duration record |
| BR-011 | Cmd24 deletes the duration record when found; immediate, no confirmation in source |
| BR-012 | Roll keys page one duration record at a time and refresh header fields |
| BR-013 | Each duration record links to an examination grade (grade number) and, through the grade master, to an examination |

---

## 9. User Stories

Full stories are in SXM518-User-Stories.md (US-001..US-007):

| ID | Story | Priority |
|---|---|---|
| US-001 | Secure access to the duration maintenance (SGM580 gate, audit stamping) | P0 |
| US-002 | Locate a duration record by grade code (Enter resolution, Cmd07 open, DEV500 loop) | P0 |
| US-003 | Search helpers for duration records (SXM520, Cmd02) and grade codes (SXM508, Cmd03) | P1 |
| US-004 | Update the duration, status, and description (validation 1-59 / A-I, UPDAT or WRIT) | P0 |
| US-005 | Delete a duration record (Cmd24) | P1 |
| US-006 | Print the duration listing (Cmd05 -> SBMPGM 'SXM519') | P2 |
| US-007 | Page through duration records with the roll keys | P2 |

---

## 9A. Embedded ERD (Business View)

> Full ERD content, embedded per the document standard (not summarised). Physical file
> names appear only in the Entity Overview table and Entity Definitions headings;
> Mermaid entities use business terms in UPPER_SNAKE.

**Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC

### 9A.1 Entity Overview

Six database files are declared by the SXM518 module (one of them, SGMGRDL1, is declared
but never used). The central entity is the **Examination Duration Record** (SGMDUR -- the
maintained rows, keyed by grade number). The **Examination Grade Master** (SGMGRD)
resolves the grade code/number/description link; the **Examination Master** (SGMEXM)
resolves the exam number to exam code/name; **School User** (SCHUSR) supplies audit
names; **System Control** (MENUCTL) supplies screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Duration Record | SGMDUR | SCSRC | Grade number (keyed) -- UF | Central -- chain / update / write / delete; roll paging |
| Examination Grade Master | SGMGRD (renamed GRDTBL) | SCSRC | Grade code (8 chars) / grade number (chain) | Read-only -- resolve grade code to grade number/description; exam number for the exam link |
| Examination Duration Keyed Companion | SGMGRDL1 | SCSRC | (keyed) | Declared in the F-specs but NO operation references it -- dead declaration |
| Examination Master | SGMEXM | SCSRC | Exam number (chain) | Read-only -- resolve exam number to exam short name/name |
| School User | SCHUSR | SCSRC | User number (5-digit) -- keyed | Creation-by / update-by names for the audit display |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_DURATION {
        numeric GradeNumber PK
        numeric DurationMinutes
        string RecordStatus
        string DurationDescription
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_GRADE_MASTER {
        string GradeCode PK
        numeric GradeNumber
        string GradeDescription
        numeric ExamNumber
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortName
        string ExamName
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_DURATION }o--|| EXAM_GRADE_MASTER : "duration defined for grade"
    EXAM_GRADE_MASTER }o--|| EXAM_MASTER : "grade belongs to exam"
    SCHOOL_USER ||--o{ EXAM_DURATION : "audit stamp by"
    SYSTEM_CONTROL ||--o{ EXAM_DURATION : "screen header for"
```

The SCHOOL_USER and SYSTEM_CONTROL relationships are application-level lookups, not
stored constraints. EXAM_DURATION and EXAM_GRADE_MASTER are linked by grade number
(application-enforced only).

### 9A.3 Entity Definitions

**Examination Duration Record (SGMDUR)** -- central data store; opened UF and keyed.
Gap: file source not staged; fields below are provable from SXM518.RPG usage only. Full
record layout and key definition: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXDGNU | Numeric 6,0 (inferred) | PK (inferred) | Chain key; taken from the grade master's grade number |
| Duration Minutes | SXDDUR | Numeric 2,0 (inferred) | -- | Valid range 1-59 (screen validates) |
| Record Status | SXDSTS | Character 1 (inferred) | -- | 'A' = Active, 'I' = Inactive |
| Duration Description | SXDDTX | Character 40 (inferred) | -- | 40-char screen field |
| Creation Date | SXDCDT | Numeric 8,0 (inferred) | -- | YMD; set on write |
| Creation Time | SXDCTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on write |
| Creation By | SXDCID | Numeric 5,0 (inferred) | -- | Internal user number; set on write |
| Update Date | SXDUDT | Numeric 8,0 (inferred) | -- | YMD; set on update and write |
| Update Time | SXDUTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on update and write |
| Update By | SXDUID | Numeric 5,0 (inferred) | -- | Internal user number; set on update and write |

**Examination Grade Master (SGMGRD, renamed GRDTBL)** -- register of examination grades;
read-only. Chained on the grade code (header resolution and ASSVAL) and on the grade
number (ASSVAL). Gap: file source not staged; full record layout: Unable to determine
from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | SXMGNM | Character 8 | PK (inferred) | The screen's Exam Grade Code |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Stored into new duration records; chains SGMGRD in ASSVAL |
| Grade Description | SXMGDS | Character 40 (inferred) | -- | Displayed as GRDDSC on both screens |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Used to chain the Examination Master in ASSVAL |

**Examination Duration Keyed Companion (SGMGRDL1)** -- declared in the F-specs (IF,
keyed) but NO operation in the staged source references it. Dead declaration.

**Examination Master (SGMEXM)** -- register of examinations; read-only; chained on the
exam number. Gap: file source not staged; full record layout: Unable to determine from
source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric 6,0 | PK (inferred) | Chain field in ASSVAL |
| Exam Short Name | SXMSNM | Character 8 | -- | Displayed as EXMSHT (Examination Code) |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as EXAMNM |

**School User (SCHUSR)** -- user names for the audit display; chained by user number.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained on the record's creation-by / update-by value |
| User Name | SCHNAM | Character 30 | -- | Displayed as Created-by / Updated-by name |

**System Control (MENUCTL)** -- centred system name and screen footer; single control
record (chain on key 1); read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`
(staged).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign key
constraints.

| ID | From | To | Type | Description |
|---|---|---|---|---|
| R-001 | Examination Duration Record | Examination Grade Master | Many-to-one (grade number / grade code) | Each duration record carries the grade number of its examination grade; both files are chained to resolve grade code to grade number to description |
| R-002 | Examination Grade Master | Examination Master | Many-to-one (exam number) | ASSVAL resolves the grade's exam number to the exam short name and name for display |
| R-003 | School User | Examination Duration Record | Application-level lookup | Creation/update user numbers resolved to names for display; numbers stamped from the calling user |
| R-004 | Examination Duration Record | System Control | Screen header | Screens display centred system name and footer from System Control; read at startup; no writes |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Duration key | Duration records are keyed by grade number (SXDGNU); the grade code is resolved through the grade master |
| Duration range | Screen validation restricts the duration to 1-59 minutes (0 -> blank error; <=0 or >=60 -> invalid) |
| Status domain | Record status restricted to 'A' (Active) / 'I' (Inactive) |
| Add vs update | On save: chain-found -> UPDAT (update stamp only); not found -> WRIT (creation + update stamps); create branch reachable only via a search that lands on a grade without a duration record |
| Audit model | Dates YMD numerics converted from the screen date (DMY from DATE10) via DAT507; times from TIME; user ids from the controller parameter |
| Delete | Cmd24 on the detail screen: chain-found -> DELE, immediate (no confirmation in source) |
| Roll navigation | Roll-Up/Down step one duration record via READ/SETLL+READ / READP+SETGT *HIVAL+READP against SGMDUR, resolving the grade code from SGMGRD |
| Dead declarations | SGMGRDL1 (declared, unused); indicator 33 set/cleared but not referenced by the display file; ERR slots 7-15 unused |

---

## 10. Validation Rules

| ID | Screen | Field / Condition | Check | Failure |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', min level 1 | Silent program end |
| V-002 | SCRN1 | Exam Grade Code | Not blank | ERR,1, indicator 21 |
| V-003 | SCRN1 | Grade code existence | Chain SGMGRD by grade code | ERR,6 "Examiniation Grade not exist !", indicator 21 |
| V-004 | SCRN1 (Cmd07) | Duration record existence | Chain SGMDUR by grade number | DEV500 prompt loop (ERR,5 text) |
| V-005 | SCRN2 | Examination Duration | Not blank; 1 to 59 minutes | ERR,1 / ERR,4, indicator 21 |
| V-006 | SCRN2 | Record Status | Not blank; 'A' or 'I' only | ERR,3 / ERR,2, indicator 23 |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| SHRTNM | Screen field | Exam Grade Code -- record locator (header input, detail output) |
| GRDDSC | Screen field | Grade description (resolved from SGMGRD) |
| EXGRNO | Screen field / work field | Grade number -- the duration record key |
| DUR | Screen field | Examination duration in minutes (2-digit, input) |
| EXMSTS | Screen field | Record status 'A'/'I' (input) |
| EXGRDS | Screen field | Duration description (input on detail) |
| EXAMNO | Work field | Exam number resolved from the grade master |
| EXMSHT / EXAMNM | Screen fields | Exam code / name (output) |
| CRENAM / UPDNAM (+ CREDTE/CRETIM/CREID, UPDDTE/UPDTIM/UPDID) | Screen fields | Audit display block |
| ERR array | Compile-time array (15 elements declared, 6 defined, 60 chars) | Error messages |
| Indicator 21/22/23 | Indicators | Field highlight (DUR / EXGRDS / EXMSTS) |
| Indicator 33 | Indicator | Set/cleared by program; NOT referenced by the display file (vestigial) |

---

## 12. Database Analysis

### 12.1 SGMDUR (Examination Duration Records)

Physical file, opened UF and keyed -- the central store. Operations observed: CHAIN by
grade number (header Cmd07, ASSVAL, save path, delete), READ/SETLL+READ and
READP/SETGT *HIVAL+READP (roll paging), UNLCK, UPDAT, WRIT, DELE. Definition not staged.

### 12.2 SGMGRD (Examination Grade Master, renamed GRDTBL)

Read-only (IF). Chained by grade code (header Enter resolution; ASSVAL) and by grade
number (ASSVAL exam-number resolution; roll-key resolution). Definition not staged.

### 12.3 SGMGRDL1

Declared (IF, keyed) but never referenced by any C-spec operation. Dead declaration.

### 12.4 SGMEXM (Examination Master)

Read-only (IF). Chained by exam number in ASSVAL. Definition not staged.

### 12.5 SCHUSR (School User)

Read-only. Chained on SCHNUM (creation-by and update-by) in ASSVAL. Staged in
_SUBPROGRAMS.

### 12.6 MENUCTL (System Control)

Chained on key 1 at startup. Read-only. Staged in _SUBPROGRAMS. ERD reference: see
Section 9A and `diagrams/fig4_erd.jpg` (to be rendered separately).

---

## 13. Data Flow

| Flow | Source | Destination | Content |
|---|---|---|---|
| Auth | SXM518CL (RTVUSRPRF -> SGM580) | SXM518 PARM | Internal user number INNUMB |
| Header resolve | SGMGRD by grade code | Screen fields | GRDDSC, EXGRNO |
| Record load | SGMDUR / SGMGRD / SGMEXM / SCHUSR | ASSVAL -> screen fields | Duration record + grade/exam info + audit names |
| Save | Screen fields + DATE10/TIME/INNUMB | SGMDUR (UPDAT/WRIT) | Updated/new duration record with audit stamps |
| Delete | EXGRNO | SGMDUR (DELE) | Record removal |
| Print | SBMPGM | SXM519 (batch job) | Duration listing submission |

---

## 14. User Interface Analysis

### 14.1 SCRN1 ('SXM518-1' -- header screen)

| Row / Col | Field / Label | Attributes |
|---|---|---|
| 1 | CTLCTR (system name) | Output, centred, reverse image |
| 2 / 18 | 'Maintain Examination Duration Master' title | Reverse image |
| 9 / 12 | 'Exam Grade Code.:' label | -- |
| 9 / 30 | Exam Grade Code (SHRTNM) | Input 8 chars, indicator 21 (RI/PC) |
| 9 / 39 | Grade Description (GRDDSC) | Output 40 chars, blue |
| 10 / 30 | Exam Grade Number (EXGRNO) | Output 6Y zero-edited, green |
| 19 / 11 | Error line (ERROR) | Output 60 chars, red |
| 21 | CTLSCR footer | Output, underline |
| 22 / 2 | 'Cmd 01 = Return' | -- |
| 22 / 25 | 'Cmd 02 = Srch Exam Duration' | -- |
| 22 / 56 | 'Cmd 03 = Srch Exam Grade' | -- |
| 23 / 2 | 'Cmd 05 = Print' | -- |
| 23 / 25 | 'Cmd 07 = Accept' | Highlight/blink, red |
| 23 / 63 | 'Roll keys To Page' | Green |

Keys: CF01, CF02, CF03, CF05, CF07; ROLLUP(88), ROLLDOWN(89) at display-file level.

### 14.2 SCRN2 ('SXM518-2' -- detail screen)

| Row / Col | Field / Label | Attributes |
|---|---|---|
| 4 / 30 | Grade Short Name (SHRTNM) | Output 8 chars, blue |
| 4 / 39 | Exam Grade Number (EXGRNO) | Output 6Y zero-edited |
| 5 / 30 | Grade Description (GRDDSC) | Output 40 chars, pink |
| 7 / 30 | Exam Name (EXAMNM) | Output 40 chars, blue |
| 8 / 30 | Examination Code (EXMSHT) | Output 8 chars, pink |
| 9 / 30 | Examination Duration (DUR) | Input 2Y0, indicator 21, hint "( in Min eg.15,22,59 )" at 9/34 |
| 11 / 30 | Duration Description (EXGRDS) | Input 40A, indicator 22 (RI/PC) |
| 13 / 30 | Record Status (EXMSTS) | Input 1A, indicator 23, hint "( A=Active, I=Inactive )" at 13/33 |
| 15-19 | Audit block | CREID/CRENAM (15), CREDTE/CRETIM (16), UPDID/UPDNAM (18), UPDDTE/UPDTIM (19) |
| 20 / 11 | Error line (ERROR) | Output 60 chars, red |
| 22 / 2 | 'Cmd 01 = Return' | -- |
| 22 / 32 | 'Cmd 07 = Accept' | Highlight/blink, red |
| 22 / 66 | 'Cmd 24 = Delete' | Pink |

Keys: CF01, CF02, CF03, CF07, CF24, CF04 (CF04 declared without a handler; CF02/CF03
have no detail-screen handler code -- see 23.4).

---

## 15. Reports

The duration listing print is produced by companion program SXM519 submitted via SBMPGM
(Cmd05). SXM519 is NOT staged -- its layout and content: Unable to determine from source
code.

---

## 16. External Interfaces

| Interface | Direction | Notes |
|---|---|---|
| SXM520 (duration records search) | Called by Cmd02 | Source not staged |
| SXM508 (grade master search) | Called by Cmd03 | Source not staged |
| SBMPGM -> SXM519 (print) | Called by Cmd05 | SBMPGM Available (CTLSRC); SXM519 not staged |
| DATE10 / DAT507 / DEV500 | Called | All Available (CTLSRC; staged in _SUBPROGRAMS) |
| SGM580 | Called by controller | Available (SCSRC) |

---

## 17. Error Handling

| Error ID | Message | Trigger | Indicator |
|---|---|---|---|
| ERR,1 | "Examination Duration must not be blank !" | Grade code blank on header Enter, or duration blank at save | 21 |
| ERR,2 | "Please key in A=Active , I=Inactive only !" | Record status not 'A' or 'I' at save | 23 |
| ERR,3 | "Exam Duration record status must not be blank !" | Record status blank at save | 23 |
| ERR,4 | "Invalid Duration keyed in !" | Duration <= 0 or >= 60 at save | 21 |
| ERR,5 | "Determine who is using Exam Duration before pressing Cmd 05" | DEV500 prompt text for a grade with no duration record | n/a |
| ERR,6 | "Examiniation Grade not exist !" (source spelling) | Grade code not found in the Examination Grade master | 21 |
| ERR,7-15 | (declared, never defined or used) | -- | -- |

Errors display on the error line (SCRN1 row 19 / SCRN2 row 20, col 11, red) with field
highlighting; the program never abends on validation -- it re-displays the screen. No
error display for the auth gate (silent exit).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SXM518CL calls SGM580 (type 'SCH', MINLVL 1, PRGNM 'SXM518') |
| Failure behaviour | Silent program end, no message |
| Audit identity | INNUMB parameter stamped as creation/update user number |
| Per-record authority | None -- any authorised user can maintain any duration record |
| Write authority | Update, create (search-reachable branch), and DELETE (Cmd24) |

---

## 19. Program Call Hierarchy

> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> CLP[SXM518CL controller]
    CLP --> G580[SGM580 auth gate]
    CLP --> RPG[SXM518 main program]
    RPG --> D10[DATE10]
    RPG --> C520[SXM520 duration search - Not found]
    RPG --> C508[SXM508 grade search - Not found]
    RPG --> BMP[SBMPGM batch print]
    BMP --> C519[SXM519 listing print - Not found]
    RPG --> DV5[DEV500 prompt]
    RPG --> DT7[DAT507 date conversion]
```

---

## 20. Component Dependency Diagram

> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    SXM518[SXM518] --> SXM518FM[SXM518FM display file]
    SXM518 --> SGMDUR[(SGMDUR)]
    SXM518 --> SGMGRD[(SGMGRD grade master)]
    SXM518 --> SGMEXM[(SGMEXM exam master)]
    SXM518 --> SCHUSR[(SCHUSR)]
    SXM518 --> MENUCTL[(MENUCTL)]
    SXM518 --> UTIL[Shared utilities DATE10 DAT507 DEV500 SBMPGM]
    SXM518 --> COMP[Companions SXM520 SXM508 SXM519 - Not found]
```

---

## 21. Logical Architecture

| Layer | Component |
|---|---|
| Presentation | SCRN1 header, SCRN2 detail (SXM518FM) |
| Control | Letter-key routing, validation gate before save |
| Persistence | SGMDUR duration records (UF), SGMGRD/SGMEXM masters (IF), SCHUSR, MENUCTL |
| Shared services | SGM580 auth, DATE10/DAT507 dates, DEV500 prompt, SBMPGM print |
| Companions | SXM520 search, SXM508 search, SXM519 print (all not staged) |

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

### 23.1 Save branch behaviour

The save path uses "EXGRNO CHAIN SGMDUR 10" and branches on the chain result: the
record-exists branch performs UPDAT with the update stamp only, and the record-missing
branch performs WRIT with creation + update stamps. This matches the family idiom
observed consistently in SXM507/SXM518/SXM526 (same CHAIN-then-branch-on-result
structure at the same code positions).

### 23.2 GETREC tag active (byte-level verification)

The GETREC tag (line 149) has column 7 = blank and is therefore an ACTIVE tag statement;
the stray leading byte (value 732) is columns 1-5 sequence-area residue, verified at byte
level. The DEV500 loop's non-'1' answer (GOTO GETREC, line 167) re-chains SGMDUR and
re-prompts -- the same loop structure as SXM507/SXM526.

### 23.3 SGMGRDL1 declared but unused

The F-spec declares SGMGRDL1 (IF, keyed) but no C-spec operation references it. Dead
declaration.

### 23.4 Keys declared without handlers

SCRN2 declares CF02 and CF03 (and CF04), but the SCRN2 code section handles only KA,
KY, validation, NKG, and KG. Cmd02/Cmd03/Cmd04 pressed on the detail screen fall through
to validation and redisplays. SCRN1 has no unhandled keys.

### 23.5 Indicator 33 vestigial

Indicator 33 is SETOF at startup, after KB/KC, after KA on SCRN2, and after WRIT -- but
the display file contains no DSPATR(33) keywords. Unlike sibling module SXM507 (where
indicator 33 guards the grade short name field in add mode), SXM518's indicator 33 has
no screen effect.

### 23.6 Create branch reachability

The WRIT (create) branch requires the detail screen to be open for a grade number with
no duration record. The header Cmd07 path loops in DEV500 when the record is missing, so
the only route is Cmd02/Cmd03 -> ASSVAL (fields cleared on not-found) -> Cmd07 -> WRIT.
There is no dedicated add key.

### 23.7 Sequence-area residue

Leading stray bytes on RPG lines are columns 1-5 sequence-area residue and are ignored
per the fixed-format parsing rules.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SXM518FM | Workstation (EXFMT) | Available (staged with the module) | SCRN1 / SCRN2 |
| SGMDUR | Read/Write/Update/Delete (UF, keyed) | Not found | Duration records; definition not staged |
| SGMGRD | Read (IF, chain; renamed GRDTBL) | Not found | Grade master; definition not staged |
| SGMGRDL1 | Declared only | Not found | Dead declaration -- no operation uses it |
| SGMEXM | Read (IF, chain) | Not found | Examination master; definition not staged |
| SCHUSR | Read (IF/K, chain) | Available | Staged in _SUBPROGRAMS\SCHUSR.pf |
| MENUCTL | Read (IF, chain 1) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM518CL | Controller (SGM580 gate + launch) | This module |
| SXM518 | Main screen program | This module |
| SGM580 | School User authentication (type 'SCH', MINLVL=1) | Available (SCSRC) |
| SXM520 | Exam Duration Records Search (Cmd02) | Not found |
| SXM508 | Examination Grade Master Search (Cmd03) | Not found |
| SBMPGM | Batch print submission (Cmd05 -> SXM519) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SXM519 | Duration listing print (submitted via SBMPGM) | Not found |
| DEV500 | Prompt utility (missing duration record loop) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DATE10 | Screen date with century | Available (CTLSRC; staged in _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM518FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SXM518; SXM519 owns the print output, not staged) | -- |

### A.5 Summary

7 database/display files (2 available staged references: SCHUSR, MENUCTL; 4 not found:
SGMDUR, SGMGRD, SGMGRDL1, SGMEXM; SXM518FM staged). 10 programs in the call map (2 this
module, 5 available shared utilities/callees, 3 not found: SXM520, SXM508, SXM519).
1 display file (staged). No printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM518CL.CLP | 27 | 01_SOURCE_FILE\SXM518_Exam_Grade_Duration_Maintenance\SXM518CL.CLP |
| SXM518.RPG | 354 | 01_SOURCE_FILE\SXM518_Exam_Grade_Duration_Maintenance\SXM518.RPG |
| SXM518FM.DSPF | 157 | 01_SOURCE_FILE\SXM518_Exam_Grade_Duration_Maintenance\SXM518FM.DSPF |
| SCHUSR.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DAT507.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg |
| DATE10.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg |
| DEV500.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\DEV500.rpg |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S451_S500_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SXM518CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (type 'SCH', MINLVL=1, PRGNM='SXM518') | Available (SCSRC) |
| SXM518 | Main program (parm: internal user number) | This module |

### D.2 SXM518 (called programs)

| CALL target | Purpose | Call site (line) | Where staged |
|---|---|---|---|
| DATE10 | Screen date with century | 36 | Available (CTLSRC; _SUBPROGRAMS) |
| SXM520 | Duration records search (Cmd02) | 52 | Not found |
| SXM508 | Grade master search (Cmd03) | 72 | Not found |
| SBMPGM | Batch print (Cmd05 -> SXM519) | 91 | Available (CTLSRC; _SUBPROGRAMS) |
| DEV500 | Prompt (missing duration record loop) | 158 | Available (CTLSRC; _SUBPROGRAMS) |
| DAT507 | Date conversion (save path; ASSVAL) | 232, 252, 289, 299 | Available (CTLSRC; _SUBPROGRAMS) |

---

*End of SXM518 Functional Specification -- Business View v2.0*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM518_Exam_Grade_Duration_Maintenance\SXM518FM.DSPF*
*All rules traced to staged source: SXM518.RPG (354 lines), SXM518CL.CLP (27 lines), SXM518FM.DSPF (157 lines)*
*Document standard: Business View v2 | December 2026*
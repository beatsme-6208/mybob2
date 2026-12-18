# SXM507 -- Exam Grade Master Maintenance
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

**Module:** Exam Grade Master Maintenance
**Primary Program:** SXM507 (OPM RPG, fixed format)
**Controller:** SXM507CL (CL)
**Screen File:** SXM507FM (record formats SCRN1 'SXM507-1', SCRN2 'SXM507-2')
**Business Area:** Music School Administration -- Exam

SXM507 maintains examination grade records: the grade codes (SXMGNM, 8 chars) each
linked to an examination (exam number SXMNUM) and an applicant type (SXMTYP). The module
presents a two-screen pattern: a header screen (SCRN1) that locates a grade record by
grade code, and a detail screen (SCRN2) that maintains the record -- grade description,
examination code (with resolved exam number and name), and applicant type (with
description from the shared table-field facility). Cmd03 calls companion search program
SXM508; Cmd02 calls companion search program SXM505; Cmd05 submits the grade listing
print job SXM509 via SBMPGM; Cmd09 starts an add-record session; Cmd07 saves (update or
add with auto-assigned grade number); Cmd01 returns without saving.

The DELETE function was removed on 30/07/2012 (source modification header; the Cmd24
handler is commented out and the display file no longer declares CF24).

Authorisation: the controller performs a silent SGM580 School User check (program type
'SCH', minimum level 1, program name 'SXM507') and passes the resolved internal user
number (INNBR) to the program for audit stamping.

---

## 2. Program Overview

### 2.1 Identity

| Property | Value |
|---|---|
| Module name (menu) | Exam Grade Master Maintenance |
| Primary program | SXM507 |
| Controller | SXM507CL |
| Language | OPM RPG (fixed format), CL |
| Source staged | 01_SOURCE_FILE\SXM507_Exam_Grade_Master_Maintenance\ (SXM507.RPG 453 lines, SXM507CL.CLP 27 lines, SXM507FM.DSPF 158 lines) |
| Modification history | Header: "Modified Date: 30/07/2012 NOTE: Remove DELETE function"; DSPF change timestamp 20120730 |

### 2.2 Files Accessed (F-spec)

| File | Type | Access | Open mode | Role |
|---|---|---|---|---|
| SXM507FM | Display | Workstation | EXFMT SCRN1 / SCRN2 | Screens |
| MENUCTL | Database | IF | Chain key 1 | Screen header/footer text |
| SGMGRD | Database | UF | Keyed (write/update) | Examination grade records (physical) |
| SGMGRDL1 | Database | IF/K | Keyed (chain, roll, unlock) | Examination grade records (keyed companion, renamed EXMGRD) |
| SGMEXML1 | Database | IF/K | Keyed (chain) | Examination master keyed companion (renamed EXMTBL) |
| SGMEXM | Database | IF | Keyed (chain) | Examination master |
| SCHUSR | Database | IF/K | Keyed (chain) | School user master (audit names) |
| TBLFLD | Database | IF/K | Keyed (chain) | Table field values (applicant type description) |

Note: the SXM507F record format is declared in the RPG as WORKSTN with file SXM507FM.
SGMGRD/SGMGRDL1 are declared as renamed records EXMGRD; SGMEXML1 renamed EXMTBL.

### 2.3 Program Parameters

| Parameter | Type | Description |
|---|---|---|
| INNUMB | Numeric 5,0 | Internal user number (SCHUSR number) resolved by SXM507CL via SGM580; used for audit stamping |

### 2.4 Control Flow Idiom

The module uses the family's letter-key command routing idiom (indicator-driven):
KA (Cmd01) ends or returns, KC (Cmd03) grade search, KE (Cmd05) print, KI (Cmd09) add,
KG (Cmd07) accept/save, NKG = Cmd07 not pressed. KB (Cmd02) exam search on SCRN2.
Roll indicators 88/89 step grade records. Indicator 33 = add mode.

---

## 3. Functional Specification

### 3.1 Startup

1. Parameter INNUMB received from controller.
2. MOVEL ' ' ADDFLG (clear add flag); call DATE10 for the screen date.
3. Read MENUCTL (chain key 1) -> CTLCTR (header), CTLSCR (footer).
4. EXFMT SCRN1 (header screen).

### 3.2 Header Screen (SCRN1, 'SXM507-1')

Fields: Exam Grade Code (SHRTNM, input, 8 chars, row 9 col 30, indicator 21), Exam
Grade Number (EXGRNO, output, row 10 col 30), Exam Grade Description (EXGRDS, output,
row 9 col 39), error line (row 19 col 11, red). Keys: CF01, CF03, CF05, CF07, CF09,
ROLLUP(88), ROLLDOWN(89).

- KA (Cmd01): clear, unlock, program end.
- KC (Cmd03): CALL SXM508 (grade search, parm SHRTNM). Blank return: clear EXGRDS and
  EXGRNO, restart (START). Non-blank: clear ADDFLG and indicator 33, EXSR ASSVAL, GOTO
  TAG02 (open detail screen).
- KE (Cmd05): CALL SBMPGM with PARM 'SXM509' (batch print submission of the grade
  listing); restart.
- KI (Cmd09): MOVEL 'A' ADDFLG; SETON 33; clear ALL fields (SHRTNM, EXGRNO, EXGRDS,
  EXAMNO, EXMSHT, EXAMNM, EXMTYP, APPDES, and all audit fields); GOTO TAG02 (open
  detail screen in add mode).
- Roll 88 (up): READ SGMGRDL1 (next); on EOF SETLL SHRTNM then READ; on found copy
  EXGRNO/EXGRDS/SXMGNM and restart; otherwise re-exfmt with current values.
- Roll 89 (down): READP/SETGT sequence against SGMGRDL1; found -> copy fields and
  restart; otherwise re-exfmt.
- Accept (Enter / NKG path with non-blank code):
  - SHRTNM blank -> ERR,1 ("Exam Grade Code must not be blank !"), SETON 21, re-exfmt.
  - Otherwise GOTO GETREC. NOTE: the staged source contains an unconditional GOTO
    GETREC at line 141 that BYPASSES the following chain/ERR,7/NKG block (lines
    143-156, dead code). See Section 23.4.
- GETREC (line 158, active tag): CHAIN SGMGRDL1 by SHRTNM (record EXMGRD).
  - Found: EXSR ASSVAL; GOTO TAG02 (open SCRN2 with loaded record).
  - Not found: 98 DO loop -- CALL 'DEV500' (CMDKEY, PGMNAM 'SXM507', FILNAM 'SGMGRD',
    CMD01 'Y', WRNMSG ERR,10 "Determine who is using Exam Grade before pressing Cmd 05
    10"); if CMDKEY = '1' -> GOTO START; else -> GOTO GETREC (loop).

### 3.3 Detail Screen (SCRN2, 'SXM507-2')

Fields: Grade Short Name (SHRTNM, input row 5 col 29, indicator 23, protected unless
indicator 33 = add mode), Exam Grade Description (EXGRDS, input row 7 col 29,
indicator 22), Examination Code (EXMSHT, input row 9 col 29, indicator 24), Exam Number
(EXAMNO, output), Exam Name (EXAMNM, output), Applicant Type (EXMTYP, input row 11 col
29, indicator 25, '?' list help at col 31), Applicant Type Description (APPDES, output
row 11 col 33), audit block (creation and update date/time/by, rows 13-17), error line
(row 20 col 11). Keys: CF01, CF02, CF07 (and CF04 declared without a handler -- see
23.4).

Validation before accept (KG):
1. ADDFLG = 'A' and SHRTNM blank -> ERR,3 ("Exam Short Name must not blank !"), SETON
   23, re-exfmt.
2. EXGRDS blank -> ERR,2 ("Exam Grade Description must not be blank !"), SETON 22,
   re-exfmt.
3. EXMSHT blank -> ERR,4 ("Examination Code must not be blank !"), SETON 24, re-exfmt.
4. EXMSHT not found in SGMEXML1 (chain, record EXMTBL) -> ERR,5 ("Examination Code is
   not exist, please check !"), SETON 24, re-exfmt. Found -> EXAMNO/EXAMNM resolved.
5. EXMTYP blank -> ERR,8 ("Applicant Type must not be blank !"), SETON 25, re-exfmt.
6. TBLFLD chain (TBLNAM 'SXMTYP', TBLVAL EXMTYP) -> APPDES = TBLDSC.
7. EXMTYP = '?' or blank -> CALL TBLF03 (table 'SXMTYP'): returns a valid value ->
   EXMTYP; otherwise keeps the previously seen valid value XXMTYP. Then CALL TBLF04 for
   the description -> APPDES.

KG (Cmd07) save path (N10):
- CHAIN SGMGRDL1 by SHRTNM:
  - FOUND: ADDFLG = 'A' -> ERR,6 ("Exam Grade Number is already exist, <ADD> is not
    allowed !"), SETON 21, re-exfmt. ELSE: UPDAT EXMGRD with SXMGDS, SXMGNM, SXMTYP,
    and update stamps SXGUDT (DAT507 YMD of DATE10 screen date), SXGUTI (TIME), SXGUID
    (INNUMB). -> GOTO START.
  - NOT FOUND: if ADDFLG = 'A': SETGT SGMGRD *HIVAL; READP 95 (on EOF -> Z-ADD 1000
    SXMGNU); found -> SXMGNU = last + 1. Build the new record (SXMGNU auto, SXMNUM =
    EXAMNO, SXMTYP, SXMGDS, SXMGNM = SHRTNM) with creation stamps (SXGCDT/SXGCTI/SXGCID)
    and update stamps (SXGUDT/SXGUTI/SXGUID = DATE10/TIME/INNUMB); WRIT. Clear ADDFLG,
    EXGRNO, EXGRDS; SETOF 33. -> GOTO START.
  - NOT FOUND and not add mode: no write; GOTO START.

NKG (Cmd07 not pressed): unlock and re-exfmt SCRN2 (no save).
KA (Cmd01): UNLCK, SETOF 33, GOTO START (return to header without saving).
KB (Cmd02): CALL SXM505 (exam short name search, parm EXMSHT); a returned code is
chained against SGMEXML1 and EXAMNO/EXAMNM resolved (blank when not found); re-exfmt.

### 3.4 ASSVAL Subroutine (record load)

On CHAIN SGMGRDL1 by SHRTNM (found): EXGRNO = SXMGNU; EXGRDS = SXMGDS; EXAMNO =
SXMNUM; EXMTYP = SXMTYP (blank -> XXMTYP fallback). On CHAIN SGMEXM by EXAMNO (found):
EXMSHT = SXMSNM; EXAMNM = SXMNAM. On CHAIN SCHUSR by SXGCID / SXGUID: CRENAM / UPDNAM
user names. TBLFLD chain (TBLNAM 'SXMTYP', TBLVAL EXMTYP): APPDES = TBLDSC. Dates
converted from YMD to DMY via DAT507 for the audit display.

---

## 4. Logical Application Structure

| Section | Responsibility |
|---|---|
| SXM507CL | Retrieve IBM i user profile (RTVUSRPRF), call SGM580 (type 'SCH', MINLVL 1, PRGNM 'SXM507'); on CANCOD <> 'OK' end silently; else CALL SXM507 PARM(INNBR) |
| SXM507 main loop | START / TAG02 / GETREC control blocks; SCRN1 and SCRN2 exchange via EXFMT; letter-key command routing (KA/KC/KE/KI/KG/KB, NKG, 88/89) |
| ASSVAL subroutine | Load all screen fields from SGMGRDL1, SGMEXM, SCHUSR, TBLFLD |
| Shared utilities | DATE10 (screen date), DAT507 (date conversion), DEV500 (prompt), SBMPGM (batch print), TBLF03/TBLF04 (table values/descriptions), SGM580 (auth) |
| Companions | SXM508 (grade search, Cmd03), SXM505 (exam search, SCRN2 Cmd02), SXM509 (listing print via SBMPGM) -- none staged |

---

## 5. Process Flow

### 5.1 Narrative

1. Menu selection -> SXM507CL auth gate (SGM580, silent exit on failure).
2. SCRN1 opens. User keys a grade code (Enter/Cmd07 -> GETREC), uses Cmd03 (SXM508
   search), Cmd09 (add), Cmd05 (print), or roll keys.
3. GETREC: chain SGMGRDL1. Found -> ASSVAL -> SCRN2. Not found -> DEV500 prompt loop
   (answer '1' -> back to SCRN1).
4. SCRN2: Cmd07 validates and saves (UPDAT existing, or WRIT new with auto grade number
   in add mode); Cmd01 returns without saving; Cmd02 resolves the exam code via SXM505.
5. Delete is unavailable (removed 30/07/2012).

### 5.2 Figure 1 -- Process Flow

> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Exam Grade Master Maintenance] --> B{SGM580 auth type SCH min level 1}
    B -- not authorised --> C[Silent exit to menu]
    B -- authorised --> D[SCRN1 header screen]
    D --> E{User action}
    E -- Cmd01 --> F[Program end]
    E -- Cmd03 --> G[Call SXM508 search, ASSVAL, open SCRN2]
    E -- Cmd05 --> H[SBMPGM submit SXM509 print job]
    E -- Cmd09 --> I[Add mode, clear fields, open SCRN2]
    E -- Enter --> J{Grade code blank?}
    J -- yes --> K[ERR,1 highlight 21] --> D
    J -- no --> L{SGMGRDL1 record found?}
    L -- yes --> M[ASSVAL load, open SCRN2]
    L -- no --> N[DEV500 prompt ERR,10]
    N -- answer 1 --> D
    N -- other --> L
    M --> O{SCRN2 action}
    O -- Cmd01 --> P[Return without save] --> D
    O -- Cmd02 --> Q[Call SXM505, resolve exam no and name]
    O -- Cmd07 --> R{Validate fields}
    R -- invalid --> S[Error message, highlight, redisplay] --> O
    R -- valid --> T{Record exists?}
    T -- yes --> U{Add flag set?}
    U -- yes --> V[ERR,6 duplicate not allowed] --> O
    U -- no --> W[UPDAT with update audit stamp] --> D
    T -- no --> X{Add flag set?}
    X -- yes --> Y[Auto grade number, WRIT new record] --> D
    X -- no --> D
    E -- Roll keys --> Z[Step grade records, refresh header] --> D
```

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| Auth gate | CANCOD = 'OK' (SGM580) | CALL SXM507 | End silently |
| Header accept | SHRTNM blank | ERR,1 + SETON 21 + redisplay | GOTO GETREC |
| GETREC | SGMGRDL1 chain found | ASSVAL -> TAG02 (SCRN2) | DEV500 prompt loop |
| DEV500 reply | CMDKEY = '1' | GOTO START (header) | GOTO GETREC (re-prompt) |
| SCRN2 add-mode check | ADDFLG = 'A' and SHRTNM blank | ERR,3 + SETON 23 | Continue validation |
| Exam code check | SGMEXML1 chain not found | ERR,5 + SETON 24 | Resolve EXAMNO/EXAMNM |
| Applicant type blank | EXMTYP = ' ' | ERR,8 + SETON 25 | Continue |
| Table help | EXMTYP = '?' or blank | CALL TBLF03 -> EXMTYP (or XXMTYP) | Skip list help |
| Save duplicate | Found and ADDFLG = 'A' | ERR,6 + SETON 21 | UPDAT (update path) |
| New record | Not found and ADDFLG = 'A' | Auto SXMGNU + WRIT | No write; return |
| Empty file on add | READP 95 (EOF) | SXMGNU = 1000 | SXMGNU = last + 1 |

---

## 7. State Transitions

| State | Entry | Exit |
|---|---|---|
| Header (SCRN1) | START / after save / after DEV500 answer '1' | Cmd01 end; Cmd03/GETREC -> Detail; Cmd09 -> Detail (add); Cmd05 print loop back to header |
| Detail view (SCRN2) | GETREC found / Cmd03 returned code | Cmd01 -> Header; Cmd07 -> Save then Header |
| Detail add mode (SCRN2, indicator 33 on) | Cmd09 | Cmd07 save -> Header; Cmd01 -> Header (33 cleared) |
| DEV500 prompt loop | GETREC not found | '1' -> Header; other -> re-chain |

---

## 8. Business Rules

Full text of each rule is in SXM507-Business-Rules-Wiki.md (BR-001..BR-015). Summary:

| ID | Rule |
|---|---|
| BR-001 | SGM580 School User auth (type 'SCH', min level 1); silent exit on failure |
| BR-002 | INNUMB (internal user number) stamped into creation/update audit fields; names resolved from SCHUSR |
| BR-003 | Two-screen pattern: header lookup by grade code, then detail maintenance; Cmd01 returns without saving |
| BR-004 | Non-existent grade code -> DEV500 prompt loop ("Determine who is using Exam Grade before pressing Cmd 05 10"); answer '1' returns to header |
| BR-005 | Cmd03 -> SXM508 grade search; blank return resets header; returned code loads record via ASSVAL |
| BR-006 | Cmd05 -> SBMPGM 'SXM509' batch print of grade listing |
| BR-007 | Cmd09 -> add mode: clear all fields, SETON 33, grade short name becomes editable |
| BR-008 | Detail required fields: short name (add mode), description, exam code (exists in master), applicant type |
| BR-009 | Applicant type description from TBLFLD (table 'SXMTYP'); '?' or blank -> TBLF03 valid value (XXMTYP fallback); TBLF04 description |
| BR-010 | Add-mode duplicate grade code -> ERR,6, save rejected |
| BR-011 | Grade number auto-assigned: last record + 1 (SETGT *HIVAL + READP); 1000 when file empty |
| BR-012 | Cmd07 save: UPDAT (update stamp) or WRIT (creation + update stamps); after add, clear add state and return to header |
| BR-013 | Delete removed 30/07/2012 (header note; Cmd24 handler commented out; no CF24 in DSPF) |
| BR-014 | Roll keys step one grade record at a time and refresh header fields |
| BR-015 | Each grade record links exam number (resolved from exam short name) and applicant type; reverse resolution shown on detail screen |

---

## 9. User Stories

Full stories are in SXM507-User-Stories.md (US-001..US-008):

| ID | Story | Priority |
|---|---|---|
| US-001 | Secure access to the grade maintenance (SGM580 gate, audit stamping) | P0 |
| US-002 | Locate a grade record by grade code (Enter/GETREC, DEV500 loop, roll keys) | P0 |
| US-003 | Search helpers for grade code (SXM508, Cmd03) and exam code (SXM505, Cmd02) | P1 |
| US-004 | Add a new grade record (Cmd09, validation, auto grade number, duplicate rejection) | P0 |
| US-005 | Update an existing grade record (Cmd07 UPDAT, Cmd01 discard) | P0 |
| US-006 | Pick the applicant type with list help (TBLF03/TBLF04, table 'SXMTYP') | P1 |
| US-007 | Print the grade listing (Cmd05 -> SBMPGM 'SXM509') | P2 |
| US-008 | Note the removed delete function (removed 30/07/2012) | P2 |

---

## 9A. Embedded ERD (Business View)

> Full ERD content, embedded per the document standard (not summarised). Physical file
> names appear only in the Entity Overview table and Entity Definitions headings;
> Mermaid entities use business terms in UPPER_SNAKE.

**Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC

### 9A.1 Entity Overview

Seven database files are accessed by the SXM507 module. The central entity is the
**Examination Grade Record** (SGMGRD physical / SGMGRDL1 keyed companion -- the
maintained rows, keyed by grade code). The **Examination Master** (SGMEXM / SGMEXML1)
resolves the examination link; **Table Field Values** (TBLFLD) supplies the applicant
type description; **School User** (SCHUSR) supplies audit names; **System Control**
(MENUCTL) supplies screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Grade Record | SGMGRD / SGMGRDL1 | SCSRC | Grade code (8 chars) -- keyed | Central -- chain / update / write; roll navigation; auto grade number |
| Examination Master | SGMEXM / SGMEXML1 | SCSRC | Exam number (keyed) / exam short name (chain) | Resolves exam short name to exam number/name |
| Table Field Values | TBLFLD | MMSRC | Table name + value | Applicant type ('SXMTYP') description lookup |
| School User | SCHUSR | SCSRC | User number (5-digit) -- keyed | Creation-by / update-by names for the audit display |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE {
        string GradeCode PK
        numeric GradeNumber
        string GradeDescription
        numeric ExamNumber
        string ApplicantType
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortName
        string ExamName
    }
    TABLE_FIELD_VALUE {
        string TableName PK
        string TableValue PK
        string TableDescription
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_GRADE }o--|| EXAM_MASTER : "grade defined for exam"
    TABLE_FIELD_VALUE ||--o{ EXAM_GRADE : "applicant type description for"
    SCHOOL_USER ||--o{ EXAM_GRADE : "audit stamp by"
    SYSTEM_CONTROL ||--o{ EXAM_GRADE : "screen header for"
```

The TABLE_FIELD_VALUE, SCHOOL_USER and SYSTEM_CONTROL relationships are application-
level lookups, not stored constraints.

### 9A.3 Entity Definitions

**Examination Grade Record (SGMGRD / SGMGRDL1)** -- central data store; SGMGRD opened
update-capable (write/update); SGMGRDL1 keyed companion for chained reads, roll
navigation, and unlock. Gap: file sources not staged; fields below are provable from
SXM507.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | SXMGNM | Character 8 | PK (inferred) | Chain key (screen's Exam Grade Code / Grade Short Name) |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Auto-assigned on add (last + 1; 1000 when empty) |
| Grade Description | SXMGDS | Character (inferred) | -- | 40-char screen field |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Resolved from exam short name; stored on write |
| Applicant Type | SXMTYP | Character 1 (inferred) | -- | Table 'SXMTYP' value |
| Creation Date | SXGCDT | Numeric 8,0 (inferred) | -- | YMD; set on write |
| Creation Time | SXGCTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on write |
| Creation By | SXGCID | Numeric 5,0 (inferred) | -- | Internal user number; set on write |
| Update Date | SXGUDT | Numeric 8,0 (inferred) | -- | YMD; set on update and write |
| Update Time | SXGUTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on update and write |
| Update By | SXGUID | Numeric 5,0 (inferred) | -- | Internal user number; set on update and write |

**Examination Master (SGMEXM / SGMEXML1)** -- register of examinations; read-only here;
SGMEXML1 chained on the exam short name (resolution), SGMEXM on the exam number (reverse
resolution in ASSVAL). Gap: file sources not staged; full record layout: Unable to
determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric 6,0 | PK (inferred) | Chain field in ASSVAL; stored into the grade record |
| Exam Short Name | SXMSNM | Character 8 | -- (inferred key on SGMEXML1) | The screen's Examination Code |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as the exam name |

**Table Field Values (TBLFLD)** -- shared table of valid field values and descriptions,
keyed by table name + value. Used for the applicant type description (table name
'SXMTYP'). Available (MMSRC). Full physical layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name | TBLNAM | Character 6 | PK (part 1) | 'SXMTYP' for the applicant type |
| Table Value | TBLVAL | Character 6 | PK (part 2) | The typed applicant type value |
| Table Description | TBLDSC | Character 35 | -- | Copied to the screen's applicant type description |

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
| R-001 | Examination Grade Record | Examination Master | Many-to-one (exam number / short name) | Each grade record carries an exam number resolved from the exam short name; the module chains both files to resolve the link either direction |
| R-002 | Table Field Values | Examination Grade Record | Application-level lookup | Applicant type value (table 'SXMTYP') resolved to description at load and before save |
| R-003 | School User | Examination Grade Record | Application-level lookup | Creation/update user numbers resolved to names for display; numbers stamped from the calling user |
| R-004 | Examination Grade Record | System Control | Screen header | Screens display centred system name and footer from System Control; read at startup; no writes |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Grade code key | Records keyed by 8-char grade code (SXMGNM); numeric grade number (SXMGNU) is a separate auto-assigned value |
| Auto grade number | On add: SETGT *HIVAL + READP -> last number + 1; 1000 when no previous record (empty file) |
| Add vs update | Single code path branches on chain-found: found -> UPDAT (update stamp only); not found -> WRIT (creation + update stamps); add mode guards the duplicate check |
| Audit model | Dates YMD numerics converted from the screen date (DMY from DATE10) via DAT507; times from TIME; user ids from the controller parameter |
| Field protection by mode | Indicator 33 (add mode) makes the grade short name input-capable; protected otherwise |
| Applicant type list help | '?' triggers TBLF03 for a valid 'SXMTYP' value; TBLF04 supplies the description |
| Roll navigation | Roll-Up/Down step one record via READ/SETLL+READ / READP+SETGT+READP against the grade file |

---

## 10. Validation Rules

| ID | Screen | Field / Condition | Check | Failure |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', min level 1 | Silent program end |
| V-002 | SCRN1 | Exam Grade Code | Not blank | ERR,1, indicator 21 |
| V-003 | SCRN1 | Grade record existence | Chain SGMGRDL1 | DEV500 prompt loop (ERR,10 text) |
| V-004 | SCRN2 add | Grade Short Name | Not blank in add mode | ERR,3, indicator 23 |
| V-005 | SCRN2 | Grade Description | Not blank | ERR,2, indicator 22 |
| V-006 | SCRN2 | Examination Code | Not blank; exists in Examination Master | ERR,4 / ERR,5, indicator 24 |
| V-007 | SCRN2 | Applicant Type | Not blank | ERR,8, indicator 25 |
| V-008 | SCRN2 add | Duplicate grade code | No existing record for same code | ERR,6, indicator 21 |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| ADDFLG | Work field (1 char) | 'A' = add mode; cleared on load/save |
| XXMTYP | Work field | Fallback applicant type value when TBLF03 returns blank |
| SHRTNM | Screen field | Exam Grade Code (SCRN1) / Grade Short Name (SCRN2) -- record key |
| EXGRNO / EXGRDS | Screen fields | Grade number / description |
| EXAMNO / EXMSHT / EXAMNM | Screen fields | Exam number / code / name |
| EXMTYP / APPDES | Screen fields | Applicant type / description |
| CRENAM / UPDNAM | Screen fields | Created-by / updated-by names (from SCHUSR) |
| ERR array | Compile-time array (15 elements declared, 10 defined, 60 chars) | Error messages |
| Indicator 33 | Indicator | Add mode (protects grade short name field) |

---

## 12. Database Analysis

### 12.1 SGMGRD / SGMGRDL1 (Examination Grade Records)

Physical file (UF, keyed) for write/update; keyed logical companion for chain/roll/
unlock. Operations observed: CHAIN by grade code (GETREC, save path, ASSVAL), SETGT
*HIVAL + READP (auto grade number), READ/SETLL+READ and READP/SETGT+READP (roll keys),
UNLCK, UPDAT, WRIT. Definition not staged.

### 12.2 SGMEXM / SGMEXML1 (Examination Master)

SGMEXML1 chained on exam short name (resolution to EXAMNO/EXAMNM before save and after
SXM505); SGMEXM chained on exam number (ASSVAL reverse resolution). Read-only.
Definition not staged.

### 12.3 TBLFLD (Table Field Values)

Chained on KEYFDS (TBLNAM 'SXMTYP' + TBLVAL). Read-only. Available (MMSRC).

### 12.4 SCHUSR (School User)

Chained on SCHNUM (creation-by and update-by). Read-only. Staged in _SUBPROGRAMS.

### 12.5 MENUCTL (System Control)

Chained on key 1 at startup. Read-only. Staged in _SUBPROGRAMS.

### 12.6 ERD Reference

See Section 9A (embedded ERD) and `diagrams/fig4_erd.jpg` (to be rendered separately).

---

## 13. Data Flow

| Flow | Source | Destination | Content |
|---|---|---|---|
| Auth | SXM507CL (RTVUSRPRF -> SGM580) | SXM507 PARM | Internal user number INNUMB |
| Record load | SGMGRDL1 / SGMEXM / SCHUSR / TBLFLD | ASSVAL -> screen fields | Grade record + exam info + audit names + type description |
| Save | Screen fields + DATE10/TIME/INNUMB | SGMGRD (UPDAT/WRIT) | Updated/new grade record with audit stamps |
| Exam resolution | SXM505 return | SGMEXML1 chain | EXAMNO / EXAMNM |
| Type list help | TBLF03 ('SXMTYP') | EXMTYP (or XXMTYP) -> TBLF04 -> APPDES | Valid type value + description |
| Print | SBMPGM | SXM509 (batch job) | Grade listing submission |

---

## 14. User Interface Analysis

### 14.1 SCRN1 ('SXM507-1' -- header screen)

| Row / Col | Field / Label | Attributes |
|---|---|---|
| 1 | CTLCTR (system name) | Output, centred |
| 9 / 30 | Exam Grade Code (SHRTNM) | Input 8 chars, indicator 21 |
| 9 / 39 | Exam Grade Description (EXGRDS) | Output 40 chars |
| 10 / 30 | Exam Grade Number (EXGRNO) | Output 6-digit zero-edited |
| 19 / 11 | Error line | Output, red |
| 21 | CTLSCR footer | Output |
| 22-23 | Cmd labels | Cmd 01 / Cmd 03 = Srch Exam Grade Code / Cmd 05 = Print / Cmd 07 / Cmd 09 = Add |

Keys: CF01, CF03, CF05, CF07, CF09, ROLLUP(88), ROLLDOWN(89).

### 14.2 SCRN2 ('SXM507-2' -- detail screen)

| Row / Col | Field / Label | Attributes |
|---|---|---|
| 1 | CTLCTR | Output, centred |
| 5 / 29 | Grade Short Name (SHRTNM) | Input 8 chars, indicator 23, N33 DSPATR(PR) -- editable only in add mode |
| 7 / 29 | Exam Grade Description (EXGRDS) | Input 40 chars, indicator 22 |
| 9 / 29 | Examination Code (EXMSHT) | Input 8 chars, indicator 24 |
| 9-10 | Exam Number (EXAMNO) / Exam Name (EXAMNM) | Output |
| 11 / 29 | Applicant Type (EXMTYP) | Input 1 char, indicator 25; '?' marker red at col 31; description output at col 33 (APPDES) |
| 13-17 | Audit block | Creation By/Date/Time (CRENAM + SXGCDT/SXGCTI), Updated By/Date/Time (UPDNAM + SXGUDT/SXGUTI) |
| 20 / 11 | Error line | Output, red |
| 21 | CTLSCR footer | Output |
| 22 | Cmd labels | Cmd 01 / Cmd 02 = Srch Exam Code / Cmd 07 = Accept |

Keys: CF01, CF02, CF07, CF04 (declared without a handler -- see 23.4).

---

## 15. Reports

The grade listing print is produced by companion program SXM509 submitted via SBMPGM
(Cmd05). SXM509 is NOT staged -- its layout and content: Unable to determine from
source code.

---

## 16. External Interfaces

| Interface | Direction | Notes |
|---|---|---|
| SXM508 (grade search) | Called by Cmd03 | Returns a grade code; source not staged |
| SXM505 (exam short name search) | Called by SCRN2 Cmd02 | Returns an exam short name; source not staged |
| SBMPGM -> SXM509 (print) | Called by Cmd05 | SBMPGM Available (CTLSRC); SXM509 not staged |
| DATE10 / DAT507 / DEV500 | Called | All Available (CTLSRC; staged in _SUBPROGRAMS) |
| TBLF03 / TBLF04 | Called | Available (MMSRC) |
| SGM580 | Called by controller | Available (SCSRC) |

---

## 17. Error Handling

| Error ID | Message | Trigger | Indicator |
|---|---|---|---|
| ERR,1 | "Exam Grade Code must not be blank !" | Blank grade code on header accept | 21 |
| ERR,2 | "Exam Grade Description must not be blank !" | Blank description at save | 22 |
| ERR,3 | "Exam Short Name must not blank !" | Add mode with blank grade short name | 23 |
| ERR,4 | "Examination Code must not be blank !" | Blank exam code at save | 24 |
| ERR,5 | "Examination Code is not exist, please check !" | Exam code not in Examination Master | 24 |
| ERR,6 | "Exam Grade Number is already exist, <ADD> is not allowed !" | Add-mode duplicate grade code | 21 |
| ERR,7 | "Exam Grade Code is not exist, please check !" | Declared; its display block is dead code (bypassed by unconditional GOTO) | -- |
| ERR,8 | "Applicant Type must not be blank !" | Blank applicant type at save | 25 |
| ERR,9 | "Applicant Type not exist, please check !" | Declared; never referenced in staged source | -- |
| ERR,10 | "Determine who is using Exam Grade before pressing Cmd 05 10" | DEV500 prompt text for non-existent grade code | n/a |

Errors 1-8 display on the error line (SCRN1 row 19 / SCRN2 row 20, col 11, red) with
field highlighting; the program never abends on validation -- it re-displays the screen.
No error display for the auth gate (silent exit).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SXM507CL calls SGM580 (type 'SCH', MINLVL 1, PRGNM 'SXM507') |
| Failure behaviour | Silent program end, no message |
| Audit identity | INNUMB parameter stamped as creation/update user number |
| Per-record authority | None -- any authorised user can maintain any grade record |
| Write authority | Add / update only; DELETE removed 30/07/2012 |

---

## 19. Program Call Hierarchy

> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> CLP[SXM507CL controller]
    CLP --> G580[SGM580 auth gate]
    CLP --> RPG[SXM507 main program]
    RPG --> D10[DATE10]
    RPG --> C508[SXM508 grade search - Not found]
    RPG --> C505[SXM505 exam search - Not found]
    RPG --> BMP[SBMPGM batch print]
    BMP --> C509[SXM509 listing print - Not found]
    RPG --> DV5[DEV500 prompt]
    RPG --> DT7[DAT507 date conversion]
    RPG --> TF3[TBLF03 table values]
    RPG --> TF4[TBLF04 table descriptions]
```

---

## 20. Component Dependency Diagram

> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    SXM507[SXM507] --> SXM507FM[SXM507FM display file]
    SXM507 --> SGMGRD[(SGMGRD / SGMGRDL1)]
    SXM507 --> SGMEXM[(SGMEXM / SGMEXML1)]
    SXM507 --> TBLFLD[(TBLFLD)]
    SXM507 --> SCHUSR[(SCHUSR)]
    SXM507 --> MENUCTL[(MENUCTL)]
    SXM507 --> UTIL[Shared utilities DATE10 DAT507 DEV500 SBMPGM TBLF03 TBLF04]
    SXM507 --> COMP[Companions SXM508 SXM505 SXM509 - Not found]
```

---

## 21. Logical Architecture

| Layer | Component |
|---|---|
| Presentation | SCRN1 header, SCRN2 detail (SXM507FM) |
| Control | Letter-key routing, indicator state (33 add mode), validation gate before save |
| Persistence | SGMGRD grade records (UF), SGMEXM exam master (IF), TBLFLD, SCHUSR, MENUCTL |
| Shared services | SGM580 auth, DATE10/DAT507 dates, DEV500 prompt, SBMPGM print, TBLF03/TBLF04 table field |
| Companions | SXM508 search, SXM505 search, SXM509 print (all not staged) |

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

### 23.1 Dead validation block (lines 143-156)

After the blank-code check (ERR,1), line 141 contains an unconditional `GOTO GETREC`
that skips the subsequent chain/ERR,7/NKG block. The intended behaviour -- chain
SGMGRDL1, show ERR,7 "Exam Grade Code is not exist, please check !" when not found --
never executes. The active path (GETREC) instead runs the DEV500 prompt loop for
non-existent codes. The staged source is internally inconsistent on this path.

### 23.2 ERR,9 unused

ERR,9 ("Applicant Type not exist, please check !") is declared in the compile-time
table but never referenced in the staged source. The ERR array declares 15 elements but
only 10 messages are defined (indices 11-15 unused).

### 23.3 GETREC tag active

The `GETREC` tag (line 158) sits on a statement line with column 7 blank -- it is an
ACTIVE tag statement, confirmed by column-position verification.

### 23.4 CF04 declared without a handler

SCRN2's key list includes CF04, but no program code handles indicator for Cmd04 on that
screen. Pressing Cmd04 on the detail screen has no defined effect in the staged source.

### 23.5 Commented-out delete block (lines 219-226)

The Cmd24/KY handler (CHAIN SGMGRDL1 + DELE) is commented out per the 30/07/2012
modification "Remove DELETE function"; the DSPF (changed 20120730) declares no CF24 on
either screen.

### 23.6 Auto-assign concurrency

The add path derives the new grade number as last record + 1 (SETGT *HIVAL + READP).
Concurrent add sessions can collide; no retry or file-locking logic beyond the record
lock is visible.

### 23.7 Sequence-area residue

Leading stray bytes on RPG lines are columns 1-5 sequence-area residue and are ignored
per the fixed-format parsing rules.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SXM507FM | Workstation (EXFMT) | Available (staged with the module) | SCRN1 / SCRN2 |
| SGMGRD | Read/Write/Update (UF, keyed) | Not found | Grade records physical file; definition not staged |
| SGMGRDL1 | Read/Update/Unlock (IF/K, chain, roll) | Not found | Grade records keyed companion; definition not staged |
| SGMEXM | Read (IF, chain) | Not found | Examination master; definition not staged |
| SGMEXML1 | Read (IF/K, chain) | Not found | Exam master keyed companion; definition not staged |
| TBLFLD | Read (IF/K, chain) | Available (MMSRC) | Table field values |
| SCHUSR | Read (IF/K, chain) | Available | Staged in _SUBPROGRAMS\SCHUSR.pf |
| MENUCTL | Read (IF, chain 1) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM507CL | Controller (SGM580 gate + launch) | This module |
| SXM507 | Main screen program | This module |
| SGM580 | School User authentication (type 'SCH', MINLVL=1) | Available (SCSRC) |
| SXM508 | Examination Grade Master Search (Cmd03) | Not found |
| SXM505 | Examination Short Name Search (SCRN2 Cmd02) | Not found |
| SBMPGM | Batch print submission (Cmd05 -> SXM509) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SXM509 | Grade listing print (submitted via SBMPGM) | Not found |
| DEV500 | Prompt utility (non-existent grade code loop) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DATE10 | Screen date with century | Available (CTLSRC; staged in _SUBPROGRAMS) |
| TBLF03 | Table-field valid-value retrieval ('SXMTYP') | Available (MMSRC) |
| TBLF04 | Table-field description retrieval | Available (MMSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM507FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SXM507; SXM509 owns the print output, not staged) | -- |

### A.5 Summary

8 database/display files (2 available staged references: SCHUSR, MENUCTL; 4 not found:
SGMGRD, SGMGRDL1, SGMEXM, SGMEXML1; TBLFLD Available MMSRC; SXM507FM staged).
12 programs in the call map (2 this module, 7 available shared utilities/callees, 3 not
found: SXM508, SXM505, SXM509). 1 display file (staged). No printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM507CL.CLP | 27 | 01_SOURCE_FILE\SXM507_Exam_Grade_Master_Maintenance\SXM507CL.CLP |
| SXM507.RPG | 453 | 01_SOURCE_FILE\SXM507_Exam_Grade_Master_Maintenance\SXM507.RPG |
| SXM507FM.DSPF | 158 | 01_SOURCE_FILE\SXM507_Exam_Grade_Master_Maintenance\SXM507FM.DSPF |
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

### D.1 SXM507CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (type 'SCH', MINLVL=1, PRGNM='SXM507') | Available (SCSRC) |
| SXM507 | Main program (parm: internal user number) | This module |

### D.2 SXM507 (called programs)

| CALL target | Purpose | Call site (line) | Where staged |
|---|---|---|---|
| DATE10 | Screen date with century | Startup | Available (CTLSRC; _SUBPROGRAMS) |
| SXM508 | Grade search (Cmd03) | KC block | Not found |
| SXM505 | Exam short name search (SCRN2 Cmd02) | KB block | Not found |
| SBMPGM | Batch print (Cmd05 -> SXM509) | KE block | Available (CTLSRC; _SUBPROGRAMS) |
| DEV500 | Prompt (non-existent grade code loop) | GETREC block | Available (CTLSRC; _SUBPROGRAMS) |
| DAT507 | Date conversion (audit stamps; ASSVAL) | Save path / ASSVAL | Available (CTLSRC; _SUBPROGRAMS) |
| TBLF03 | Table-field valid values ('SXMTYP') | SCRN2 validation | Available (MMSRC) |
| TBLF04 | Table-field descriptions | SCRN2 validation | Available (MMSRC) |

---

*End of SXM507 Functional Specification -- Business View v2.0*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM507_Exam_Grade_Master_Maintenance\SXM507FM.DSPF*
*All rules traced to staged source: SXM507.RPG (453 lines), SXM507CL.CLP (27 lines), SXM507FM.DSPF (158 lines)*
*Document standard: Business View v2 | December 2026*
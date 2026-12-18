# SXM529 -- Exam Subjects Master Maintenance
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

**Module:** Exam Subjects Master Maintenance
**Primary Program:** SXM529 (OPM RPG, fixed format)
**Controller:** SXM529CL (CL)
**Screen File:** SXM529FM (record formats SCRN1 'SXM529-1', SCRN2 'SXM529-2')
**Business Area:** Music School Administration -- Exam

SXM529 maintains examination subject records: each subject code (SXMSBJ, 8 chars) with a
description (SXMSDS) and a record status (SXMSST, 'A' = Active / 'I' = Inactive). The
module presents a two-screen pattern: a header screen (SCRN1) that resolves a Subject
Code against the subject master and, on Cmd07, opens the detail screen (SCRN2); Cmd02
calls companion search program SXM588 (subject records), Cmd05 submits the subject
listing print job SXM587 via SBMPGM, Cmd09 starts an add session (indicator 14), Cmd07
saves (update existing or write new), Cmd24 deletes -- gated by an in-use check against
the application subject details file (SXMESJ, added under change marker 04057): the
Delete key and label are hidden and the delete block is not entered while the subject is
referenced there. Roll keys page through subject records.

Authorisation: the controller performs a silent SGM580 School User check (program type
'SCH', minimum level 1, program name 'SXM529') and passes the resolved internal user
number (INNBR) to the program for audit stamping.

---

## 2. Program Overview

### 2.1 Identity

| Property | Value |
|---|---|
| Module name (menu) | Exam Subjects Master Maintenance |
| Primary program | SXM529 |
| Controller | SXM529CL |
| Language | OPM RPG (fixed format), CL |
| Source staged | 01_SOURCE_FILE\SXM529_Exam_Subjects_Master_Maintenance\ (SXM529.RPG 363 lines, SXM529CL.CLP 27 lines, SXM529FM.DSPF 136 lines) |
| Program header | "Program Name: SXM529, Written By: TEECH, MODIFIED ON: 23 July 2003, NOTE: Exam Subjects Master Maintenance"; change marker "04057" on the SXMESJ F-spec, delete block, and usage-check lines; DSPF change timestamp 20170504 (TAYLH) |

### 2.2 Files Accessed (F-spec)

| File | Type | Access | Open mode | Role |
|---|---|---|---|---|
| SXM529FM | Display | Workstation | EXFMT SCRN1 / SCRN2 | Screens |
| MENUCTL | Database | IF | Chain key 1 | Screen header/footer text |
| SXMESJ | Database | IF/K | SETLL *LOVAL + READ scan | Application subject details -- usage check (change marker 04057) |
| SXMMSJ | Database | UF/K | Keyed (chain/read/write/update/delete/unlock) | Examination subject master (central file) |
| SCHUSR | Database | IF/K | Keyed (chain) | School user master (audit names) |

### 2.3 Program Parameters

| Parameter | Type | Description |
|---|---|---|
| INNUMB | Numeric 5,0 | Internal user number (SCHUSR number) resolved by SXM529CL via SGM580; used for audit stamping |

### 2.4 Control Flow Idiom

The module uses the family's letter-key command routing idiom (indicator-driven):
KA (Cmd01) end/return, KB (Cmd02) subject search, KE (Cmd05) print, KI (Cmd09) add,
KG (Cmd07) accept/save, KY delete (SCRN2 only, usage-gated), NKG = Cmd07 not pressed.
Roll indicators 88/89 page subject records. Indicator 14 = add mode. Indicator 61 =
subject in use (SXMESJ scan). Indicator 33 is set/cleared but not referenced by the
display file (vestigial).

---

## 3. Functional Specification

### 3.1 Startup

1. Parameter INNUMB received from controller.
2. MOVEL *BLANKS SCODE; MOVEL *BLANK ADDFLG; SETOF 14; SETOF 33.
3. CHAIN MENUCTL 99.
4. CALL 'DAT508' (SCDATE with century); TIME TTIME.
5. START: EXFMT SCRN1; MOVEA '0000000' *IN 21; MOVEA '0000000' *IN 28; ERROR blank.

### 3.2 Header Screen (SCRN1, 'SXM529-1')

Fields: Subject Code (SCODE, input, 8 chars, row 9 col 30, indicator 21 RI/PC, turquoise),
Subject Description (SUBDSC, output, row 9 col 39, pink), error line (row 19 col 11,
red), SCDATE (output row 1 col 71), TIME (row 2 col 71). Keys: CF01, CF02, CF05, CF07,
CF09. Labels: 'Cmd 01 = Return' (22,2), 'Cmd 02 = Srch Subjects' (22,29), 'Cmd 05 =
Print' (22,63), 'Cmd 07 = Accept' (23,2, red), 'Cmd 09 = Add Record' (23,29, yellow),
'Roll keys To Page' (23,63, green). Title 'Maintain Examination Subject Master' (2,18).

- KA (Cmd01): GOTO END.
- KB (Cmd02): CALL SXM588 PARM SCODE (subject records search). Blank return: SUBDSC
  blank, GOTO START. Non-blank: SETOF 91; CHAIN SXMMSJ by SCODE -- found: EXSR RTRREC,
  GOTO TAG02; not found: SUBDSC blank, ERROR=ERR,5 ("Subject does not exist, please
  check !"), SETON 21, GOTO START. (A residual SETOF 33 / GOTO START tail after the
  branches is unreachable -- see 23.5.)
- KE (Cmd05): CALL SBMPGM PARM 'SXM587' (batch print submission); GOTO START.
- KI (Cmd09): MOVEL 'A' ADDFLG; EXSR INITA (clear SCODE/SUBDSC/STS and all audit
  fields); SETON 14; GOTO TAG02 (open detail screen in add mode).
- Roll 88 (up): READ SXMMSJ N 55; N55: SCODE blank, SETLL, READ 55; SCODE=SXMSBJ;
  SUBDSC=SXMSDS; GOTO START.
- Roll 89 (down): READP SXMMSJ N 55; N55: SCODE=*HIVAL, SETGT, READP; same refresh.
- Enter (NKG) path:
  - SCODE blank -> SUBDSC blank, ERROR=ERR,1 ("Subject Code must not be blank !"),
    SETON 22, GOTO START. NOTE: indicator 22 is not the header field's highlight
    indicator (21) -- the message shows but the field highlight does not trigger (23.3).
  - SETOF 91; SCODE CHAIN SXMMSJ: found -> EXSR RTRREC; not found -> ERROR=ERR,6
    ("Grade Subject Record not exist, please check !"), SETON 2122, GOTO START.
  - NKG -> GOTO START (header redisplays with the resolved description).
- KG (Cmd07) path: GETREC (line 143, ACTIVE tag -- column 7 blank; stray leading byte
  is sequence-area residue): SCODE CHAIN SXMMSJ 9998.
  - Found: EXSR RTRREC; TAG02: EXFMT SCRN2; MOVEA '0000000' *IN 21; MOVEA '0000000'
    *IN 28; ERROR blank.
  - Not found: 98 DO loop -- CALL 'DEV500' (CMDKEY, PGMNAM 'SXM529', FILNAM 'SXMMSJ',
    CMD01 'Y', WRNMSG ERR,4 "Determine who is using Grade Subject before pressing Cmd
    05"); CMDKEY='1' -> GOTO START; ELSE -> GOTO GETREC (re-chain, re-prompt).

### 3.3 Detail Screen (SCRN2, 'SXM529-2')

Fields: Subject Code (SCODE, input, row 5 col 28, indicator 21 RI/PC; protected via N14
DSPATR(PR), turquoise in add mode), Description (SUBDSC, input 40A, row 7 col 28),
Record Status (STS, input 1A, row 9 col 28, indicator 22 RI/PC, hint "( A=Active,
I=Inactive )" at 9/31), audit block rows 11-17 (CREID/CRENAM row 11, CREDTE/CRETIM row
13, UPDID/UPDNAM row 15, UPDDTE/UPDTIM row 17), error line (row 20 col 11). Keys:
CF01, CF07, CF24 -- CF24 key AND the 'Cmd 24 = Delete' label (22,65, red) are both
conditioned on N61 (visible only while the subject is NOT in use).

- KA (Cmd01): UNLCK SXMMSJ; SETOF 33; SETOF 14; ADDFLG blank; GOTO START (return
  without saving, add mode cleared).
- Delete block (lines 190-196; the older simple "KY DO" header at line 190 is commented
  out under change marker 04057; the active DO at line 191 carries the staged compound
  factor "KYN14N61" -- Cmd24 pressed, add mode off, subject not in use): SETOF 99;
  SCODE CHAIN SXMMSJ 99; record exists -> DELE SXMMSJ; GOTO START.
- Validation (on key press, after the delete block):
  1. SCODE blank -> ERR,1, SETON 21, TAG02.
  2. STS blank -> ERR,2 ("Please key in A or I only !"), SETON 22, TAG02.
  3. STS not 'A' and not 'I' -> ERR,2, SETON 22, TAG02.
  4. Add mode (ADDFLG non-blank): SETOF 10; SCODE CHAIN SXMMSJ; record exists ->
     ERR,7 ("Grade Subject Record already exist,<ADD> not Allowed !"), SETON 21, TAG02.
- NKG (Cmd07 not pressed): GOTO TAG02 (redisplay, no save).
- KG (Cmd07) save path: CALL DAT507 (SCDATE DMY->YMD -> OTDATE); SCODE CHAIN SXMMSJ 10.
  - Record exists: SUBDSC->SXMSDS, STS->SXMSST, TIME->SXMUTI, OTDATE->SXMUDT,
    INNUMB->SXMUID; UPDAT SXMMSJ.
  - Not exists: SCODE->SXMSBJ, SUBDSC->SXMSDS, STS->SXMSST, TIME->SXMCTI, OTDATE->
    SXMCDT, INNUMB->SXMCID, plus update stamps (SXMUTI/SXMUDT/SXMUID); WRIT SXMMSJ.
  - Then SETOF 14; ADDFLG blank; GOTO START.

### 3.4 Subroutines

**INITA (add initialisation, lines 277-292):** clears SCODE, SUBDSC, STS, CREID/CRETIM/
CREDTE/CRENAM, UPDID/UPDTIM/UPDDTE/UPDNAM.

**RTRREC (record retrieval, lines 297-346):** CHAIN SXMMSJ by SCODE 10; found:
SUBDSC=SXMSDS, STS=SXMSST, CREID=SXMCID, CRETIM=SXMCTI, CREDTE=DAT507(SXMCDT YMD->DMY),
UPDID=SXMUID, UPDTIM=SXMUTI, UPDDTE=DAT507(SXMUDT); CHAIN SCHUSR by SXMCID 88 ->
CRENAM=SCHNAM (else blank); CHAIN SCHUSR by SXMUID 89 -> UPDNAM=SCHNAM (else blank).
Then the usage check (change marker 04057, lines 334-344): SETOF 61; SETLL SXMESJ
*LOVAL; READ SXMESJ 65; while 65 off: if SXSSJC = SCODE -> SETON 61, LEAVE; else READ
SXMESJ 65. Indicator 61 on = subject in use.

---

## 4. Logical Application Structure

| Section | Responsibility |
|---|---|
| SXM529CL | Retrieve IBM i user profile (RTVUSRPRF), call SGM580 (type 'SCH', MINLVL 1, PRGNM 'SXM529'); on CANCOD <> 'OK' end silently; else CALL SXM529 PARM(INNBR) |
| SXM529 main loop | START / TAG02 / GETREC control blocks; SCRN1 and SCRN2 exchange via EXFMT; letter-key command routing (KA/KB/KE/KI/KG/KY, NKG, 88/89); add mode via indicator 14 |
| INITA subroutine | Clear all fields for add mode |
| RTRREC subroutine | Load screen fields from SXMMSJ, resolve audit names from SCHUSR, run the SXMESJ usage check (indicator 61) |
| Shared utilities | DAT508 (screen date), DAT507 (date conversion), DEV500 (prompt), SBMPGM (batch print) |
| Companions | SXM588 (subject search, Cmd02), SXM587 (listing print via SBMPGM) -- neither staged |

---

## 5. Process Flow

### 5.1 Narrative

1. Menu selection -> SXM529CL auth gate (SGM580, silent exit on failure).
2. SCRN1 opens. The user keys a subject code; Enter resolves and redisplays; Cmd07
   opens the detail screen; Cmd02 searches (SXM588); Cmd09 adds; Cmd05 prints; roll
   keys page.
3. Cmd07 with a missing record triggers the DEV500 prompt loop (ERR,4 text).
4. On SCRN2, Cmd07 validates and saves (UPDAT existing or WRIT new); Cmd24 deletes only
   when the subject is not in use (key hidden otherwise); Cmd01 returns without saving.

### 5.2 Figure 1 -- Process Flow

> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Exam Subjects Master Maintenance] --> B{SGM580 auth type SCH min level 1}
    B -- not authorised --> C[Silent exit to menu]
    B -- authorised --> D[SCRN1 header screen]
    D --> E{User action}
    E -- Cmd01 --> F[Program end]
    E -- Cmd02 --> G[Call SXM588 subject search]
    G -- found --> H[RTRREC load, open SCRN2]
    G -- not found --> I[ERR,5 Subject does not exist] --> D
    E -- Cmd05 --> J[SBMPGM submit SXM587 print job] --> D
    E -- Cmd09 --> K[Add mode indicator 14, INITA, open SCRN2]
    E -- Roll keys --> L[Page subject records, refresh header] --> D
    E -- Enter --> M{Subject code blank?}
    M -- yes --> N[ERR,1 code blank] --> D
    M -- no --> O{Subject record exists?}
    O -- yes --> P[RTRREC load, redisplay header] --> D
    O -- no --> Q[ERR,6 record not exist] --> D
    E -- Cmd07 --> R{Subject record exists?}
    R -- yes --> S[RTRREC load, open SCRN2]
    R -- no --> T[DEV500 prompt ERR,4]
    T -- answer 1 --> D
    T -- other answer --> R
    S --> U{SCRN2 action}
    U -- Cmd01 --> V[Unlock, clear add mode, return] --> D
    U -- Cmd24 --> W{Subject not in use per SXMESJ scan?}
    W -- yes --> X[Delete record] --> D
    W -- no --> U
    U -- Cmd07 --> Y{Validate status A or I and duplicate in add mode}
    Y -- invalid --> Z[Error message, highlight, redisplay] --> U
    Y -- valid --> AA{Record exists?}
    AA -- yes --> AB[UPDAT with update audit stamp] --> D
    AA -- no --> AC[WRIT new record with creation and update stamps] --> D
```

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| Auth gate | CANCOD = 'OK' (SGM580) | CALL SXM529 | End silently |
| Header Enter | SCODE blank | ERR,1 + SETON 22 + redisplay | Chain SXMMSJ |
| Header Enter | Chain found | RTRREC, redisplay header | ERR,6 + SETON 2122 + redisplay |
| Header Cmd02 | SCODE blank (from SXM588) | SUBDSC blank + redisplay | Chain SXMMSJ: found -> RTRREC -> SCRN2; not found -> ERR,5 |
| Header Cmd07 | Chain found (98 off) | RTRREC -> TAG02 (SCRN2) | DEV500 prompt loop (ERR,4) |
| DEV500 reply | CMDKEY = '1' | GOTO START (header) | GOTO GETREC (re-chain, re-prompt) |
| Delete block | Cmd24 + add mode off + indicator 61 off | Chain; found -> DELE -> START | Block not entered (key hidden while in use) |
| SCRN2 validation | SCODE blank | ERR,1 + SETON 21 + redisplay | Continue |
| SCRN2 validation | STS blank or not 'A'/'I' | ERR,2 + SETON 22 + redisplay | Continue |
| SCRN2 validation (add mode) | Record exists for SCODE | ERR,7 + SETON 21 + redisplay | Continue |
| SCRN2 save | Chain found | UPDAT with update stamp | WRIT with creation + update stamps |
| Usage scan (RTRREC) | SXSSJC = SCODE found in SXMESJ | SETON 61 (in use), LEAVE | 61 stays off (delete offered) |

---

## 7. State Transitions

| State | Entry | Exit |
|---|---|---|
| Header (SCRN1) | START / after save / delete / DEV500 answer '1' | Cmd01 end; Cmd02 (found) -> Detail; Cmd07 (found) -> Detail; Cmd09 -> Detail (add) |
| Detail (SCRN2) | Header Cmd07/Cmd02 found / Cmd09 add mode | Cmd01 -> Header (add cleared); Cmd24 -> delete -> Header; Cmd07 -> save -> Header |
| Add mode (indicator 14 on) | Cmd09 | Cmd07 save / Cmd01 -> Header (14 cleared) |
| DEV500 prompt loop | Header Cmd07 with missing record | '1' -> Header; other -> re-prompt |

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).


### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller (SXM529CL) retrieves the IBM i user profile and calls SGM580 (program type
'SCH', minimum access level 1, program name 'SXM529') before launching SXM529. If the
check fails, the program ends silently with no message.

Source: SXM529CL.CLP lines 13-29 (DCL &PRGNM 'SXM529'; RTVUSRPRF &ASUSR; CALL SGM580
PARM 'SCH' ...; IF &CANCOD *NE 'OK' GOTO END; CALL PGM(SXM529) PARM(&INNBR)).

---

### BR-002: The Internal User Number Is Used for Audit Stamping

**Rule:** The internal user number passed by the controller (parameter INNUMB) is stamped
into the record's creation-by (new records) and update-by (update and new records)
fields; the program resolves the users' names from the School User master (SCHUSR) for
the audit display on the detail screen.

Source: SXM529.RPG lines 22-23 (PARM INNUMB 50), 247/260/263 (Z-ADD INNUMB ->
SXMUID/SXMCID), 325-331 (CHAIN SCHUSR on SXMCID/SXMUID -> SCHNAM for CRENAM/UPDNAM).

---

### BR-003: Two-Screen Pattern -- Header Lookup Then Detail Maintenance

**Rule:** The header screen (SCRN1) locates the subject record by Subject Code; the
detail screen (SCRN2) maintains it. On the header, a blank subject code shows "Subject
Code must not be blank !" (ERR,1). Enter resolves the code against the subject master:
an existing code loads the record and redisplays the header; a missing code shows "Grade
Subject Record not exist, please check !" (ERR,6). Cmd07 (Accept) opens the detail
screen for an existing record. Cmd01 on the detail screen returns to the header WITHOUT
saving and clears add mode.

Source: SXM529.RPG lines 125-141 (blank check -> ERR,1; CHAIN SXMMSJ -> found: RTRREC;
not found: ERR,6; NKG -> START), 143-167 (GETREC: CHAIN SXMMSJ 9998; DEV500 loop; found
-> RTRREC -> TAG02), 178-184 (KA: UNLCK, SETOF 33, SETOF 14, ADDFLG blank, START).

---

### BR-004: Missing Subject Record Triggers the DEV500 Prompt Loop

**Rule:** When Cmd07 is pressed on the header with a subject code that has no record, the
module calls DEV500 with the program name 'SXM529', file name 'SXMMSJ', and the warning
text "Determine who is using Grade Subject before pressing Cmd 05" (ERR,4). If the
operator answers '1' the module returns to the header screen; any other answer re-chains
and re-prompts (loop).

Source: SXM529.RPG lines 143-163 (GETREC: SCODE CHAIN SXMMSJ 9998; 98 DO: CALL 'DEV500'
PARM CMDKEY PGMNAM('SXM529') FILNAM('SXMMSJ') CMD01('Y') WRNMSG(ERR,4); CMDKEY='1' ->
START; ELSE -> GOTO GETREC).

---

### BR-005: Cmd02 -- Search Subject Codes (Companion Program SXM588)

**Rule:** Cmd02 calls companion program SXM588 (Exam Subject Records Search), which
returns a subject code. A blank return clears the description and returns to the header.
A returned code is chained against the subject master: when found, the record is loaded
(RTRREC) and the detail screen opens; when not found, "Subject does not exist, please
check !" (ERR,5) is shown and the header redisplays. SXM588's source is NOT staged --
its internal behaviour is Unable to determine from source code.

Source: SXM529.RPG lines 53-78 (KB: CALL 'SXM588' PARM SCODE; blank -> reset + START;
ELSE SETOF 91, CHAIN SXMMSJ: found -> RTRREC + TAG02; not found -> ERR,5 + SETON 21 +
START).

---

### BR-006: Cmd05 -- Print the Subject Listing via Batch Print Utility

**Rule:** Cmd05 (header screen) calls the shared batch-print utility SBMPGM with program
name 'SXM587', submitting the examination subject listing as a batch print job. The
print program SXM587 is NOT staged -- its behaviour is Unable to determine from source
code.

Source: SXM529.RPG lines 84-88 (KE: CALL 'SBMPGM' PARM 'SXM587' PGMNAM 10); DSPF label
'Cmd 05 = Print' at row 22, col 63.

---

### BR-007: Cmd09 -- Add a New Subject Record

**Rule:** Cmd09 (header screen) sets add mode (indicator 14, add flag 'A'), clears ALL
fields (subject code, description, status, and all audit fields) via subroutine INITA,
and opens the detail screen. In add mode the subject code becomes editable; outside add
mode it is protected (DSPATR driven by indicator 14 in the display file).

Source: SXM529.RPG lines 94-99 (KI: MOVEL 'A' ADDFLG; EXSR INITA; SETON 14; GOTO TAG02);
INITA lines 277-292; DSPF SCRN2 subject code field keywords N14 DSPATR(PR) / 14
COLOR(TRQ).

---

### BR-008: Record Status Must Be A (Active) or I (Inactive)

**Rule:** Before saving, the record status is validated: a blank status or any value
other than 'A' or 'I' shows "Please key in A or I only !" (ERR,2, indicator 22). The
screen hint reads "( A=Active, I=Inactive )".

Source: SXM529.RPG lines 206-217 (STS IFEQ *BLANK -> ERR,2/22; STS IFNE 'A' ANDNE 'I'
-> ERR,2/22); DSPF row 9 col 31 hint text.

---

### BR-009: Add Mode -- Duplicate Subject Code Rejected

**Rule:** When saving in add mode, if a subject record already exists for the entered
subject code, the save is rejected with "Grade Subject Record already exist,<ADD> not
Allowed !" (ERR,7, indicator 21).

Source: SXM529.RPG lines 219-227 (ADDFLG IFNE *BLANK: SETOF 10, CHAIN SXMMSJ by SCODE;
record exists -> ERR,7, SETON 21, redisplay).

---

### BR-010: Cmd07 on the Detail Screen Saves -- Update Existing or Write New

**Rule:** On Cmd07 (Accept) from the detail screen, after validation passes, the current
screen date is converted (DAT507 DMY->YMD) and:
- If the record EXISTS: it is UPDATED with the description and status; the update audit
  fields carry the converted date, the current time, and the current user number.
- If the record does NOT exist: a new record is WRITTEN with the subject code,
  description, status, and full creation and update audit stamps.
After saving, add mode is cleared (indicator 14 off, add flag blank) and the module
returns to the header screen.

Source: SXM529.RPG lines 229-269 (DAT507; SCODE CHAIN SXMMSJ 10: record exists -> UPDAT
with SXMUTI/SXMUDT/SXMUID; not exists -> WRIT with SXMSBJ/SXMSDS/SXMSST + SXMCID/
SXMCDT/SXMCTI + update stamps; then SETOF 14, ADDFLG blank, START).

---

### BR-011: Cmd24 -- Delete Only When the Subject Is Not in Use

**Rule:** On the detail screen, Cmd24 (Delete) is offered ONLY when the subject code is
NOT referenced in the application subject details file (SXMESJ): the display file
activates the CF24 key and shows the 'Cmd 24 = Delete' label only while indicator 61 is
off, and the delete block in the program is conditioned on the same indicator (together
with Cmd24 pressed and add mode off). When offered, the module chains the subject record
and deletes it when found, then returns to the header. No confirmation prompt is visible
in the staged source.

The usage check (change marker 04057) runs inside the record-load subroutine: it scans
SXMESJ from the beginning and turns indicator 61 on when a record's subject code
(SXSSJC) equals the current subject code.

Source: SXM529.RPG lines 190-196 (delete block, conditioned per the staged factor
"KYN14N61"; the older simple "KY DO" header is commented out under the same change
marker), 334-344 (usage scan: SETLL SXMESJ *LOVAL; READ loop; SXSSJC = SCODE -> SETON
61, LEAVE); SXM529FM.DSPF lines 68, 82-83 (N61-conditioned CF24 key and Delete label).

---

### BR-012: Roll Keys Page Through Subject Records

**Rule:** The display file's Roll-Up (indicator 88) and Roll-Down (indicator 89) keys
step one subject record at a time: Roll-Up reads the NEXT record after the current
position and Roll-Down the PREVIOUS record, refreshing the header (subject code =
SXMSBJ, description = SXMSDS).

Source: SXM529.RPG lines 103-123 (88: READ SXMMSJ, SETLL/READ on 55; 89: READP, SETGT
*HIVAL, READP); DSPF ROLLUP(88) ROLLDOWN(89).

---

### BR-013: Subject Records Carry Description and Status Only

**Rule:** Each subject record carries the subject code (key), description, and record
status ('A'/'I'). No marks, grades, or grade-subject attributes are maintained in this
module -- the unused error messages about grade codes, maximum/passing marks and grades
(ERR,8 to ERR,14) suggest such fields existed or were planned elsewhere; their meaning
in this module: Unable to determine from source code (they are declared but never used).

Source: SXM529.RPG error table lines 350-363 (ERR,8-14 defined, never referenced); F-spec
SXMMSJ usage (SXMSBJ/SXMSDS/SXMSST + audit fields only).

---


---

## 9. User Stories

Full stories (also in the User Stories document).

### Epic 1: Access and Security

---

### US-001 | Secure Access to the Subject Maintenance

**As a** School administration user,
**I want to** be sure that only authorised staff can open the examination subject
maintenance,
**so that** exam subject definitions can only be changed by authorised staff.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users with
  a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the controller passes the
  resolved internal user number to the program and the header screen opens.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given a user saves or creates a record, then the record is stamped with that user's
  internal number as creation-by and update-by, and the users' names (from the School
  User master) are displayed in the audit section.

**Business Rules Covered:** BR-001, BR-002

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (Green-screen titles: 'SXM529-1' header screen, 'SXM529-2' detail screen.)

---

### Epic 2: Locating Subject Records

---

### US-002 | Locate a Subject Record by Subject Code

**As a** Exam administration user,
**I want to** locate a subject record by typing its Subject Code,
**so that** I can view and maintain that record.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a subject code and press Enter, then the module chains the subject master:
  when the record exists it is loaded and the header redisplays with the subject
  description; when it does not exist, "Grade Subject Record not exist, please check !"
  is shown.
- Given the subject code is blank, then "Subject Code must not be blank !" is shown.
- Given the code exists and I press Cmd07 (Accept), then the detail screen opens with
  the description, status, and audit information loaded.
- Given the code has no record and I press Cmd07, then the DEV500 prompt ("Determine who
  is using Grade Subject before pressing Cmd 05") is shown; answering '1' returns to the
  header, any other answer re-checks and re-prompts.

**Business Rules Covered:** BR-003, BR-004

#### User Interface

Header screen (SCRN1): 'Subject Code....:' input (8 chars, row 9 col 30) with resolved
description (40 chars, row 9 col 39, pink). Error line at row 19 col 11 (red).

---

### US-003 | Search Helper for Subject Codes

**As a** Exam administration user,
**I want to** search for subject codes instead of remembering them,
**so that** I can find the right record quickly.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd02 on the header screen, then companion program SXM588 (Exam Subject
  Records Search) is called and returns a subject code; when the code is found in the
  subject master the record is loaded and the detail screen opens; when not found,
  "Subject does not exist, please check !" is shown and the header redisplays; a blank
  return clears the description and returns to the header.
- Given the companion program's internal behaviour: Unable to determine from source code
  (SXM588 is not staged).

**Business Rules Covered:** BR-005

#### User Interface

'Cmd 02 = Srch Subjects' (row 22, col 29 on SCRN1).

---

### US-008 | Page Through Subject Records with the Roll Keys

**As a** Exam administration user,
**I want to** page through the subject records with the roll keys,
**so that** I can browse the master without typing codes.

**Priority:** P2 -- Could Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Roll-Up on the header screen, then the module reads the next subject
  record and refreshes the header (subject code, description).
- Given I press Roll-Down, then the module reads the previous record with the same
  refresh.

**Business Rules Covered:** BR-012

#### User Interface

'Roll keys To Page' label at row 23, col 63 (green); ROLLUP(88) / ROLLDOWN(89) on the
display file.

---

### Epic 3: Maintaining Subject Records

---

### US-004 | Add a New Subject Record

**As a** Exam administration user,
**I want to** add a new examination subject record,
**so that** new subjects can be configured for examinations.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 on the header screen, then all fields are cleared (code,
  description, status, audit), add mode is set (indicator 14), and the detail screen
  opens with the subject code editable.
- Given I fill the description and record status and press Cmd07, then the status is
  validated ('A' or 'I' only) and the subject code is checked for duplicates.
- Given a record already exists for the entered subject code in add mode, then "Grade
  Subject Record already exist,<ADD> not Allowed !" is shown and nothing is saved.
- Given validation passes, then a new record is written with creation and update audit
  stamps, add mode is cleared, and the module returns to the header screen.

**Business Rules Covered:** BR-007, BR-008, BR-009, BR-010

#### User Interface

Detail screen (SCRN2) in add mode: 'Subject Code......:' input (8 chars, row 5 col 28,
editable only in add mode), 'Description.......:' input (40 chars, row 7 col 28),
'Record Status.....:' input (1 char, row 9 col 28) with hint "( A=Active, I=Inactive )".
'Cmd 09 = Add Record' on the header screen (row 23, col 29, yellow).

---

### US-005 | Update an Existing Subject Record

**As a** Exam administration user,
**I want to** update an existing subject record's description and status,
**so that** subject definitions can be corrected over time.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a record is loaded (via header Cmd07 or subject search Cmd02), then I can change
  the description and record status; the subject code is protected outside add mode.
- Given I press Cmd07, then the fields are validated and, if valid, the existing record
  is UPDATED with my user number, the current screen date, and the current time as the
  update stamp.
- Given I press Cmd01, then the module unlocks the record, clears add mode, and returns
  to the header screen WITHOUT saving.

**Business Rules Covered:** BR-003, BR-008, BR-010

#### User Interface

Detail screen shows read-only creation info (Creation By / Date / Time) and update info
(Updated By / Date / Time), each resolved with user names from the School User master.

---

### US-006 | Delete a Subject Only When It Is Not in Use

**As a** Exam administration user,
**I want to** delete an obsolete subject record, but only when no application still
references it,
**so that** in-use subjects cannot be removed by mistake.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the subject code is NOT referenced in the application subject details file, then
  the 'Cmd 24 = Delete' key and label are visible on the detail screen; pressing Cmd24
  deletes the record and returns to the header.
- Given the subject code IS referenced (the usage check turns the in-use indicator on),
  then the Delete key and label are hidden and the delete path is not entered.
- Given no confirmation prompt appears in the staged source -- deletion is immediate once
  offered.

**Business Rules Covered:** BR-011

#### User Interface

'Cmd 24 = Delete' label at row 22, col 65 (red), visible only while the subject is not
in use (indicator 61 off).

---

### Epic 4: Printing

---

### US-007 | Print the Subject Listing

**As a** Exam administration user,
**I want to** print the examination subject listing,
**so that** I have a paper copy for reference.

**Priority:** P2 -- Could Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd05 on the header screen, then the batch print utility SBMPGM is
  called with program name 'SXM587' and the subject listing is submitted as a batch
  print job.
- Given the print program's layout and content: Unable to determine from source code
  (SXM587 is not staged).

**Business Rules Covered:** BR-006

#### User Interface

'Cmd 05 = Print' at header screen row 22, col 63.

---


---

## 9A. Embedded ERD (Business View)

> Full ERD content, embedded per the document standard (not summarised). Physical file
> names appear only in the Entity Overview table and Entity Definitions headings;
> Mermaid entities use business terms in UPPER_SNAKE.

**Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC

### 9A.1 Entity Overview

Four database files are accessed by the SXM529 module. The central entity is the
**Examination Subject Record** (SXMMSJ -- the maintained rows, keyed by subject code).
The **Application Subject Detail** (SXMESJ) supplies the in-use check that gates the
delete function; **School User** (SCHUSR) supplies audit names; **System Control**
(MENUCTL) supplies screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Subject Record | SXMMSJ | SCSRC | Subject code (8 chars) -- keyed, UF | Central -- chain / update / write / delete; roll paging |
| Application Subject Detail | SXMESJ | SCSRC | Subject code (scan field SXSSJC) | Read-only usage check (added under change marker 04057): in-use subjects cannot be deleted |
| School User | SCHUSR | SCSRC | User number (5-digit) -- keyed | Creation-by / update-by names for the audit display |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SUBJECT {
        string SubjectCode PK
        string SubjectDescription
        string RecordStatus
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    APPLICATION_SUBJECT_DETAIL {
        string SubjectCode
        string DetailAttributes
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    APPLICATION_SUBJECT_DETAIL ||--o{ EXAM_SUBJECT : "usage check gates delete for"
    SCHOOL_USER ||--o{ EXAM_SUBJECT : "audit stamp by"
    SYSTEM_CONTROL ||--o{ EXAM_SUBJECT : "screen header for"
```

All three relationships are application-level lookups, not stored constraints.
APPLICATION_SUBJECT_DETAIL attributes beyond the subject-code scan field are Unable to
determine from source code (the file is not staged).

### 9A.3 Entity Definitions

**Examination Subject Record (SXMMSJ)** -- central data store; opened UF and keyed by
subject code. Gap: file source not staged; fields below are provable from SXM529.RPG
usage only. Full record layout and key definition: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Subject Code | SXMSBJ | Character 8 | PK (inferred) | Chain key; the screen's Subject Code |
| Subject Description | SXMSDS | Character 40 (inferred) | -- | 40-char screen field |
| Record Status | SXMSST | Character 1 (inferred) | -- | 'A' = Active, 'I' = Inactive |
| Creation Date | SXMCDT | Numeric 8,0 (inferred) | -- | YMD; set on write |
| Creation Time | SXMCTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on write |
| Creation By | SXMCID | Numeric 5,0 (inferred) | -- | Internal user number; set on write |
| Update Date | SXMUDT | Numeric 8,0 (inferred) | -- | YMD; set on update and write |
| Update Time | SXMUTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on update and write |
| Update By | SXMUID | Numeric 5,0 (inferred) | -- | Internal user number; set on update and write |

**Application Subject Detail (SXMESJ)** -- read-only usage-check file (F-spec added
under change marker 04057). RTRREC scans it from the beginning (SETLL *LOVAL + READ
loop) for a record whose subject code (SXSSJC) equals the current subject code; a match
sets indicator 61 (in use), hiding the Delete key/label and blocking the delete block.
Gap: file source not staged; owning module not identifiable. Full record layout: Unable
to determine from source code. Only the scan field is provable.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Subject Code (scan field) | SXSSJC | Character 8 (inferred) | -- | Compared against the current subject code |
| Other attributes | (unknown) | -- | -- | Unable to determine from source code |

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
| R-001 | Application Subject Detail | Examination Subject Record | Application-level check | When a subject record is loaded, SXMESJ is scanned for the same subject code; a match marks the subject in use and suppresses delete. No stored relationship. |
| R-002 | School User | Examination Subject Record | Application-level lookup | Creation/update user numbers resolved to names for display; numbers stamped from the calling user |
| R-003 | Examination Subject Record | System Control | Screen header | Screens display centred system name and footer from System Control; read at startup; no writes |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Subject code key | Records keyed by the 8-char subject code; no auto-assignment -- the code is keyed by the user (add mode) |
| Status domain | Record status restricted to 'A' / 'I'; blank or other -> ERR,2 |
| Add vs update | On save: record exists -> UPDAT (update stamp only); not exists -> WRIT (creation + update stamps); add mode guards the duplicate check |
| Audit model | Dates YMD numerics converted from the screen date (DMY from DAT508) via DAT507; times from TIME; user ids from the controller parameter |
| Field protection by mode | Indicator 14 (add mode) makes the subject code input-capable; DSPATR(PR) otherwise; indicator 33 set/cleared but not referenced by the display file |
| Usage-gated delete | Indicator 61 (in use per SXMESJ scan) hides CF24 and the Delete label and conditions the delete block |
| Roll navigation | Roll-Up/Down step one record via READ/SETLL+READ / READP+SETGT *HIVAL+READP against SXMMSJ |
| Indicator reuse | Indicators 88/89 serve both as roll-key indicators and as CHAIN result indicators in RTRREC |

---

## 10. Validation Rules

| ID | Screen | Field / Condition | Check | Failure |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', min level 1 | Silent program end |
| V-002 | SCRN1 | Subject Code | Not blank | ERR,1, error line (highlight quirk -- see 23.3) |
| V-003 | SCRN1 | Subject record existence | Chain SXMMSJ | ERR,6 "Grade Subject Record not exist, please check !" |
| V-004 | SCRN1 (Cmd07) | Subject record existence | Chain SXMMSJ | DEV500 prompt loop (ERR,4 text) |
| V-005 | SCRN1 (Cmd02) | Returned code | Chain SXMMSJ | ERR,5 "Subject does not exist, please check !" |
| V-006 | SCRN2 | Subject Code | Not blank | ERR,1, indicator 21 |
| V-007 | SCRN2 | Record Status | 'A' or 'I' only | ERR,2, indicator 22 |
| V-008 | SCRN2 (add mode) | Duplicate check | No existing record for the same code | ERR,7, indicator 21 |
| V-009 | SCRN2 (Cmd24) | Usage check | Subject not referenced in SXMESJ (61 off) | Delete key/label hidden; delete block not entered |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| ADDFLG | Work field (1 char) | 'A' = add mode flag; cleared after save/Cmd01 |
| SCODE | Screen field | Subject Code -- record key (header input, detail input in add mode) |
| SUBDSC | Screen field | Subject description |
| STS | Screen field | Record status 'A'/'I' |
| CRENAM / UPDNAM (+ CREID/CREDTE/CRETIM, UPDID/UPDDTE/UPDTIM) | Screen fields | Audit display block |
| ERR array | Compile-time array (15 elements declared, 14 defined, 60 chars) | Error messages |
| Indicator 14 | Indicator | Add mode (protects subject code field; SETON by Cmd09) |
| Indicator 61 | Indicator | Subject in use (SXMESJ scan result; gates delete) |
| Indicator 33 | Indicator | Set/cleared by program; NOT referenced by the display file (vestigial) |

---

## 12. Database Analysis

### 12.1 SXMMSJ (Examination Subject Master)

Physical file, opened UF and keyed -- the central store. Operations observed: CHAIN by
subject code (header, save path, delete, RTRREC), READ/SETLL+READ and
READP/SETGT *HIVAL+READP (roll paging), UNLCK, UPDAT, WRIT, DELE. Definition not staged.

### 12.2 SXMESJ (Application Subject Details)

Read-only (IF). Scanned from the beginning (SETLL *LOVAL + READ loop) for SXSSJC =
SCODE; sets indicator 61 on match. Added under change marker 04057. Definition and
owning module not staged/identifiable.

### 12.3 SCHUSR (School User)

Read-only. Chained on SCHNUM (creation-by and update-by) in RTRREC. Staged in
_SUBPROGRAMS.

### 12.4 MENUCTL (System Control)

Chained on key 1 at startup. Read-only. Staged in _SUBPROGRAMS.

### 12.5 ERD Reference

See Section 9A (embedded ERD) and `diagrams/fig4_erd.jpg` (to be rendered separately).

---

## 13. Data Flow

| Flow | Source | Destination | Content |
|---|---|---|---|
| Auth | SXM529CL (RTVUSRPRF -> SGM580) | SXM529 PARM | Internal user number INNUMB |
| Record load | SXMMSJ / SCHUSR | RTRREC -> screen fields | Subject record + audit names |
| Usage check | SXMESJ scan | Indicator 61 | In-use flag gating delete |
| Save | Screen fields + DAT508/DAT507/TIME/INNUMB | SXMMSJ (UPDAT/WRIT) | Updated/new subject record with audit stamps |
| Delete | SCODE | SXMMSJ (DELE) | Record removal (usage-gated) |
| Print | SBMPGM | SXM587 (batch job) | Subject listing submission |

---

## 14. User Interface Analysis

### 14.1 SCRN1 ('SXM529-1' -- header screen)

| Row / Col | Field / Label | Attributes |
|---|---|---|
| 1 | CTLCTR (system name) | Output, centred, reverse image |
| 2 / 18 | 'Maintain Examination Subject Master' title | Reverse image |
| 9 / 12 | 'Subject Code....:' label | -- |
| 9 / 30 | Subject Code (SCODE) | Input 8 chars, indicator 21 (RI/PC), turquoise |
| 9 / 39 | Subject Description (SUBDSC) | Output 40 chars, pink |
| 19 / 11 | Error line (ERROR) | Output 60 chars, red |
| 21 | CTLSCR footer | Output, underline |
| 22 / 2 | 'Cmd 01 = Return' | -- |
| 22 / 29 | 'Cmd 02 = Srch Subjects' | -- |
| 22 / 63 | 'Cmd 05 = Print' | -- |
| 23 / 2 | 'Cmd 07 = Accept' | Red |
| 23 / 29 | 'Cmd 09 = Add Record' | Yellow |
| 23 / 63 | 'Roll keys To Page' | Green |

Keys: CF01, CF02, CF05, CF07, CF09; ROLLUP(88), ROLLDOWN(89) at display-file level.

### 14.2 SCRN2 ('SXM529-2' -- detail screen)

| Row / Col | Field / Label | Attributes |
|---|---|---|
| 5 / 28 | Subject Code (SCODE) | Input 8 chars, indicator 21 (RI/PC); N14 DSPATR(PR) -- protected unless add mode; 14 -> turquoise |
| 7 / 28 | Description (SUBDSC) | Input 40 chars, turquoise |
| 9 / 28 | Record Status (STS) | Input 1 char, indicator 22 (RI/PC); hint "( A=Active, I=Inactive )" at 9/31 |
| 11 / 28-34 | Creation By (CREID / CRENAM) | Output |
| 13 / 28-39 | Creation Date/Time (CREDTE / CRETIM) | Output |
| 15 / 28-34 | Updated By (UPDID / UPDNAM) | Output |
| 17 / 28-39 | Updated Date/Time (UPDDTE / UPDTIM) | Output |
| 20 / 11 | Error line (ERROR) | Output 60 chars, red |
| 22 / 2 | 'Cmd 01 = Return' | -- |
| 22 / 34 | 'Cmd 07 = Accept' | -- |
| 22 / 65 | 'Cmd 24 = Delete' | Red; visible only while N61 (not in use) |

Keys: CF01, CF07, CF24 (CF24 conditioned on N61).

---

## 15. Reports

The subject listing print is produced by companion program SXM587 submitted via SBMPGM
(Cmd05). SXM587 is NOT staged -- its layout and content: Unable to determine from source
code.

---

## 16. External Interfaces

| Interface | Direction | Notes |
|---|---|---|
| SXM588 (subject records search) | Called by Cmd02 | Source not staged |
| SBMPGM -> SXM587 (print) | Called by Cmd05 | SBMPGM Available (CTLSRC); SXM587 not staged |
| DAT508 / DAT507 / DEV500 | Called | DAT508 staged in _SUBPROGRAMS; DAT507/DEV500 Available (CTLSRC; staged) |
| SGM580 | Called by controller | Available (SCSRC) |

---

## 17. Error Handling

| Error ID | Message | Trigger | Indicator |
|---|---|---|---|
| ERR,1 | "Subject Code must not be blank !" | Subject code blank on header Enter or detail save | Header: 22 (no visual highlight -- 23.3); detail: 21 |
| ERR,2 | "Please key in A or I only !" | Record status blank or not 'A'/'I' at save | 22 |
| ERR,3 | "Please key in P or W only !" | Declared; never used | -- |
| ERR,4 | "Determine who is using Grade Subject before pressing Cmd 05" | DEV500 prompt text for a missing subject record | n/a |
| ERR,5 | "Subject does not exist, please check !" | Cmd02 returned a code with no record | 21 |
| ERR,6 | "Grade Subject Record not exist, please check !" | Header code has no record (Enter/Cmd07) | 21+22 |
| ERR,7 | "Grade Subject Record already exist,<ADD> not Allowed !" | Add-mode duplicate subject code | 21 |
| ERR,8-14 | Grade-code / Y-N / M-G / marks / grades messages | Declared; never used (fields not maintained here) | -- |

Errors display on the error line (SCRN1 row 19 / SCRN2 row 20, col 11, red) with field
highlighting; the program never abends on validation -- it re-displays the screen. No
error display for the auth gate (silent exit).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SXM529CL calls SGM580 (type 'SCH', MINLVL 1, PRGNM 'SXM529') |
| Failure behaviour | Silent program end, no message |
| Audit identity | INNUMB parameter stamped as creation/update user number |
| Per-record authority | None -- any authorised user can maintain any subject record |
| Write authority | Add / update / delete; delete suppressed while the subject is in use (SXMESJ check) |

---

## 19. Program Call Hierarchy

> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> CLP[SXM529CL controller]
    CLP --> G580[SGM580 auth gate]
    CLP --> RPG[SXM529 main program]
    RPG --> D508[DAT508 screen date]
    RPG --> C588[SXM588 subject search - Not found]
    RPG --> BMP[SBMPGM batch print]
    BMP --> C587[SXM587 listing print - Not found]
    RPG --> DV5[DEV500 prompt]
    RPG --> DT7[DAT507 date conversion]
```

---

## 20. Component Dependency Diagram

> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    SXM529[SXM529] --> SXM529FM[SXM529FM display file]
    SXM529 --> SXMMSJ[(SXMMSJ subject master)]
    SXM529 --> SXMESJ[(SXMESJ usage check)]
    SXM529 --> SCHUSR[(SCHUSR)]
    SXM529 --> MENUCTL[(MENUCTL)]
    SXM529 --> UTIL[Shared utilities DAT508 DAT507 DEV500 SBMPGM]
    SXM529 --> COMP[Companions SXM588 SXM587 - Not found]
```

---

## 21. Logical Architecture

| Layer | Component |
|---|---|
| Presentation | SCRN1 header, SCRN2 detail (SXM529FM) |
| Control | Letter-key routing, add mode (indicator 14), usage gate (indicator 61), validation before save |
| Persistence | SXMMSJ subject master (UF), SXMESJ usage scan (IF), SCHUSR, MENUCTL |
| Shared services | SGM580 auth, DAT508/DAT507 dates, DEV500 prompt, SBMPGM print |
| Companions | SXM588 search, SXM587 print (both not staged) |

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

### 23.1 Change marker 04057 (usage-gated delete)

The SXMESJ F-spec (line 9), the delete block (lines 190-191), and the usage-scan lines
in RTRREC (lines 334-344) carry the sequence-area marker "04057" -- a later change that
added the in-use protection to the delete function. The original simple delete
("KY DO") is commented out at line 190. The active delete DO (line 191) carries the
staged compound factor "KYN14N61" (Cmd24 + add mode off + not in use); the display file
corroborates the N61 gate by conditioning CF24 and the Delete label on N61. The exact
date encoding of the marker: Unable to determine from source code.

### 23.2 GETREC tag active (byte-level verification)

The GETREC tag (line 143) has column 7 = blank and is an ACTIVE tag statement; the
stray leading byte is columns 1-5 sequence-area residue (verified at byte level, same
pattern as SXM507/SXM518/SXM526). The DEV500 loop's non-'1' answer re-chains and
re-prompts.

### 23.3 Header blank-code highlight mismatch

On SCRN1, the blank-code path (ERR,1) sets indicator 22, but the header's subject code
field is highlighted by indicator 21 -- the message displays but the field highlight
does not trigger. On SCRN2 the same error sets 21, matching the field. Likely a source
typo; flagged for repair.

### 23.4 Indicator reuse (88/89)

Indicators 88/89 are the display file's ROLLUP/ROLLDOWN keys AND the result indicators
of the two SCHUSR chains in RTRREC. Harmless in the staged flow (the roll blocks jump to
START before RTRREC runs; the chain results are consumed immediately) but fragile --
restructuring could cross the uses.

### 23.5 Dead code in the Cmd02 path

After the found branch (GOTO TAG02) and the not-found branch (GOTO START), lines 75-77
(SETOF 33 / GOTO START) are unreachable.

### 23.6 Unused declarations

ERR,3 and ERR,8-14 are defined but never referenced (they describe grade-code, mark,
grade, Y/N, and M/G fields this module does not maintain). Indicator 33 is set/cleared
by the program but not referenced by the display file.

### 23.7 Delete without confirmation

The delete block executes DELE immediately when entered; no confirmation prompt exists
in the staged source (the N61 gate is the only protection).

### 23.8 Sequence-area residue

Leading stray bytes on RPG lines (e.g. value 732, and the "04057" change markers) are
columns 1-5 sequence-area residue and are ignored per the fixed-format parsing rules.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SXM529FM | Workstation (EXFMT) | Available (staged with the module) | SCRN1 / SCRN2 |
| SXMMSJ | Read/Write/Update/Delete (UF, keyed) | Not found | Subject master; definition not staged |
| SXMESJ | Read (IF, SETLL/READ scan) | Not found | Usage check; definition not staged; owning module unknown |
| SCHUSR | Read (IF/K, chain) | Available | Staged in _SUBPROGRAMS\SCHUSR.pf |
| MENUCTL | Read (IF, chain 1) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM529CL | Controller (SGM580 gate + launch) | This module |
| SXM529 | Main screen program | This module |
| SGM580 | School User authentication (type 'SCH', MINLVL=1) | Available (SCSRC) |
| SXM588 | Exam Subject Records Search (Cmd02) | Not found |
| SBMPGM | Batch print submission (Cmd05 -> SXM587) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SXM587 | Subject listing print (submitted via SBMPGM) | Not found |
| DEV500 | Prompt utility (missing subject record loop) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT508 | Screen date with century | Available (staged in _SUBPROGRAMS\DAT508.rpg) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM529FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SXM529; SXM587 owns the print output, not staged) | -- |

### A.5 Summary

5 database/display files (2 available staged references: SCHUSR, MENUCTL; 2 not found:
SXMMSJ, SXMESJ; SXM529FM staged). 9 programs in the call map (2 this module, 5 available
shared utilities/callees, 2 not found: SXM588, SXM587). 1 display file (staged). No
printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM529CL.CLP | 27 | 01_SOURCE_FILE\SXM529_Exam_Subjects_Master_Maintenance\SXM529CL.CLP |
| SXM529.RPG | 363 | 01_SOURCE_FILE\SXM529_Exam_Subjects_Master_Maintenance\SXM529.RPG |
| SXM529FM.DSPF | 136 | 01_SOURCE_FILE\SXM529_Exam_Subjects_Master_Maintenance\SXM529FM.DSPF |
| SCHUSR.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |
| MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DAT507.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg |
| DAT508.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg |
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

### D.1 SXM529CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (type 'SCH', MINLVL=1, PRGNM='SXM529') | Available (SCSRC) |
| SXM529 | Main program (parm: internal user number) | This module |

### D.2 SXM529 (called programs)

| CALL target | Purpose | Call site (line) | Where staged |
|---|---|---|---|
| DAT508 | Screen date with century | 35 | Available (_SUBPROGRAMS\DAT508.rpg) |
| SXM588 | Subject records search (Cmd02) | 55 | Not found |
| SBMPGM | Batch print (Cmd05 -> SXM587) | 85 | Available (CTLSRC; _SUBPROGRAMS) |
| DEV500 | Prompt (missing subject record loop) | 152 | Available (CTLSRC; _SUBPROGRAMS) |
| DAT507 | Date conversion (save path; RTRREC) | 233, 308, 318 | Available (CTLSRC; _SUBPROGRAMS) |

---

*End of SXM529 Functional Specification -- Business View v2.0*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM529_Exam_Subjects_Master_Maintenance\SXM529FM.DSPF*
*All rules traced to staged source: SXM529.RPG (363 lines), SXM529CL.CLP (27 lines), SXM529FM.DSPF (136 lines)*
*Document standard: Business View v2 | December 2026*

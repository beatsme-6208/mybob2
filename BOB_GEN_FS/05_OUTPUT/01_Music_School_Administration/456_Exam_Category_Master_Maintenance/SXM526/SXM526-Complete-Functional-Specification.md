# SXM526 -- Exam Category Master Maintenance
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

The Exam Category Master Maintenance module (SXM526) maintains Examination Category
records -- 2-character category codes that classify examination subjects for re-take and
all-subjects policy. The module runs on two screens: a header screen (SCRN1) where the
user locates a record by Examination Code + Category Code (with search helpers Cmd02/
Cmd03, a print job Cmd05, and an add-record start Cmd09), and a detail screen (SCRN2)
where the record's description, default-category flag, allowed-to-re-take flag, take-all-
subjects flag, and status (A/I) are maintained, with Cmd07 saving (update or add, fully
audit-stamped), Cmd24 deleting immediately, and Cmd01 returning without saving.

The module enforces one business rule at data level: each examination may have at most
ONE default category. When the default flag is set to 'Y', a scan of the category
logical file rejects the save if another category record for the same examination
already carries the default flag.

The module runs as fixed-format OPM RPG III under a School User security gate (SGM580,
type 'SCH', minimum level 1) applied by the CL controller. The internal user number
passed by the controller is used for creation/update audit stamping.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM526CL.CLP | CL controller (SGM580 gate + launch) | 01_SOURCE_FILE\SXM526_Exam_Category_Master_Maintenance\SXM526CL.CLP |
| SXM526.RPG | Main RPG program (552 lines) | 01_SOURCE_FILE\SXM526_Exam_Category_Master_Maintenance\SXM526.RPG |
| SXM526FM.DSPF | Display file (SCRN1/SCRN2) | 01_SOURCE_FILE\SXM526_Exam_Category_Master_Maintenance\SXM526FM.DSPF |
| SCHUSR.pf | School User layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf |
| MENUCTL.pf | System Control layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| DAT507.rpg | Date conversion utility (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg |
| DATE10.rpg | Screen date utility (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg |
| DEV500.rpg | Development prompt utility (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\DEV500.rpg |

### 1.2 Scope

**In scope:** everything done by SXM526CL and SXM526 with the staged sources, including
the authentication gate, the two-screen lookup/maintenance flow, all validations, the
one-default-category rule, the add/update/delete operations, and the audit stamping.

**Out of scope (source not staged, marked Not found in Appendix A):** companion programs
SXM527 (category search), SXM505 (exam code search), SXM528 (listing print), and the
physical/logical file definitions of SXMECA, SXMECAL1, and SGMEXM.

---

## 2. Program Overview

### 2.1 SXM526CL -- CL Controller

The controller performs the standard School User gate:

1. Declares the SGM580 parameter variables, including &MINLVL = 1 and &PRGNM = 'SXM526'.
2. Retrieves the current IBM i user profile (RTVUSRPRF &ASUSR).
3. Calls SGM580 with program type 'SCH', the user profile, minimum level 1; SGM580
   returns the internal user number (&INNBR), user level, school number, and special
   level. If &CANCOD is not 'OK', the program ends silently.
4. Calls SXM526 passing the internal user number (&INNBR).

### 2.2 SXM526 -- Examination Category Maintenance RPG

A fixed-format OPM program (552 lines staged). Main characteristics:

- Opens the work-station display file SXM526FM and the database files MENUCTL (system
  header), SGMEXM (Examination Master, keyed, renamed EXMTBL), SXMECA (Examination
  Category records, update-capable keyed, renamed CATTBL), SXMECAL1 (category logical
  file, keyed), SCHUSR (School User, keyed).
- Accepts one parameter: INNUMB (the internal user number) -- used for audit stamping.
- Initialisation: zeros the exam number, sets ADDFLG blank, clears indicators 14/33;
  chains MENUCTL key 1; calls DATE10 for the screen date with century (SCDATE); gets the
  time (TTIME).
- Main loop (EXFMT on SCRN1, then TAG02 EXFMT SCRN2) routing on the command keys
  (KA/KC/KI/KE/KB/KY/KG letter-key idiom: Cmd01/Cmd03/Cmd09/Cmd05/Cmd02/Cmd24/Cmd07)
  and the roll keys (indicators 88/89 from the DSPF ROLLUP/ROLLDOWN declarations).
- Two subroutines: ASSVAL (load the located record's fields plus audit info and user
  names for the detail screen) and INITA (clear all fields for add mode).
- Ten error messages in the compile-time table (ERR,8 declared but never used).

### 2.3 SXM526FM -- Display File

Two record formats:

- **SCRN1** (header/lookup): header 'SXM526-1' (row 2, col 2), centred system name
  (row 1), title 'Maintain Examination Category Master' (row 2, col 18), Date/Time
  (row 1-2, col 65+), 'Examination Code:' input SHRTNM (8 chars, row 9 col 30, indicator
  21 highlight) with resolved EXMNUM (6-digit zero-edited, row 10 col 30) and EXMDSC
  (40 chars, row 9 col 39), 'Category Code...' input CCODE (2 chars, row 12 col 30,
  indicator 22 highlight) with DDSC output (40 chars, row 12 col 33), error line ERROR
  (60 chars, row 19 col 11, red), footer CTLSCR (row 21), and command labels: Cmd 01 =
  Return, Cmd 02 = Srch Exam Category, Cmd 03 = Srch Exam Code, Cmd 05 = Print, Cmd 07 =
  Accept, Cmd 09 = Add Rec, Roll keys To Page.
- **SCRN2** (detail/maintenance): header 'SXM526-2'; Examination Code input (row 4 col
  30) with EXMNUM/EXMDSC outputs; Category Code input (row 7 col 30); Category
  Description input (row 8 col 30); Default Category Cd? input (row 9 col 30, hint
  "( Y=Default, N=Otherwise )"); Allowed To Re-take (row 11 col 30, hint "( Y=Allowed,
  N=Not-allowed )"); To Take All Subjects (row 12 col 30, hint "( Y=All-subjects,
  N=Otherwise )"); Record Status (row 14 col 30, hint "( A=Active, I=Inactive )");
  read-only Creation By/Date/Time (rows 16-17) and Updated By/Date/Time (rows 18-19)
  with user names; error line (row 20 col 11, red); labels Cmd 01 = Return, Cmd 03 =
  Srch Exam Code, Cmd 07 = Accept, Cmd 24 = Delete. Indicator 14 (add mode) switches the
  category-code and status fields between protected and input-capable.

---

## 3. Functional Specification

### 3.1 SXM526CL -- User Authentication and Program Launch

When the user selects the module from the menu, the controller retrieves the IBM i user
profile and calls SGM580 (program type 'SCH', minimum level 1, program name 'SXM526'). If
the returned code is not 'OK', the program ends without any message. Otherwise SXM526 is
launched with the internal user number.

### 3.2 SXM526 -- Initialisation (before the loop)

1. Zeros EXMNUM; sets ADDFLG blank; clears indicators 14 and 33.
2. Chains MENUCTL key 1 for the screen header/footer text.
3. Calls DATE10 for the screen date with century (SCDATE); reads the time (TTIME).

### 3.3 SXM526 -- Header Screen (SCRN1)

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (KA) | Exit | Ends the program (SETON LR). |
| Cmd02 (KB) | Category search | CALL 'SXM527' with SHRTNM/EXMNUM/CCODE. Blank return: reset fields, START. Returned code: CHAIN SXMECA -- found: ASSVAL + open SCRN2 (TAG02); not found: ERR,5 text (quirk), indicator 21, START. |
| Cmd03 (KC) | Exam code search | CALL 'SXM505' with SHRTNM. Blank: reset fields, START. Code: CHAIN EXMTBL -- found: EXMNUM/EXMDSC loaded; not found: ERR,5, indicator 21. Then START. |
| Cmd05 (KE) | Print | CALL 'SBMPGM' with 'SXM528' (batch print job), then START. |
| Cmd09 (KI) | Add record | ADDFLG = 'A'; EXSR INITA (clear all fields); SETON 14 (add mode); open SCRN2 (TAG02). |
| Cmd07 (KG) | Accept | Falls through to validation (3.4); when valid: ASSVAL + open SCRN2. |
| Enter (no key) | Validate + redisplay | Validation runs; when valid, NKG GOTO START redisplays SCRN1 (DDSC shows the found category description). |
| Roll-Up (88) / Roll-Down (89) | Step records | Position at the current key (SETLL / SETGT) and READ / READP the next / previous category record; refresh header fields; START. |

### 3.4 SXM526 -- Header Validation (runs on every non-key pass)

1. SHRTNM blank -> CCODE/DDSC/EXMDSC blanked, EXMNUM = 0, ERR,7 text (source quirk),
   indicator 21, START.
2. SHRTNM not blank -> CHAIN EXMTBL: found -> EXMDSC = exam name, EXMNUM = exam number;
   not found -> fields blanked, ERR,5, indicator 21, START.
3. CCODE blank -> DDSC blanked, ERR,1, indicator 22, START.
4. CHAIN SXMECA (exam number + category code): found -> DDSC = category description;
   not found -> ERR,6, indicators 21/22, START.
5. A second CHAIN SXMECA with a DEV500 prompt block follows (indicator 98); because step
   4 already guarantees the record exists, this block is unreachable in practice (see
   Section 23.4).
6. If no command key was pressed (NKG), GOTO START (redisplay). Otherwise ASSVAL loads
   the detail fields and TAG02 opens SCRN2.

### 3.5 SXM526 -- Detail Screen (SCRN2)

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (KA) | Return | UNLCK SXMECA; clear indicators 33/14; ADDFLG blank; START (no save). |
| Cmd03 (KC) | Exam code search | Same as SCRN1; then redisplay SCRN2 (TAG02). |
| Cmd24 (KY) | Delete | CHAIN SXMECA; found -> DELE immediately; START. No confirmation. |
| Cmd07 (KG) | Save | Falls through to validation (3.6) and then the save branch (3.7). |
| Enter (no key) | Validate + redisplay | Validation runs; NKG GOTO TAG02 redisplays SCRN2. |

### 3.6 SXM526 -- Detail Validation

1. SHRTNM CHAIN EXMTBL: found -> reload EXMDSC/EXMNUM; not found -> ERR,5, indicator 21,
   redisplay.
2. CCODE blank -> ERR,1, indicator 22, redisplay.
3. DFFLG (Default Category) blank or not Y/N -> ERR,9, indicator 23, redisplay.
4. RETAKE (Re-take) blank or not Y/N -> ERR,2, indicator 24, redisplay.
5. ALLSUB (All Subjects) blank or not Y/N -> ERR,3, indicator 25, redisplay.
6. CATSTS (Status) not A and not I -> ERR,3 text reused (quirk), indicator 26,
   redisplay.
7. Add mode (ADDFLG not blank): CHAIN SXMECA; found -> ERR,7 "record already exist",
   indicators 21/22, redisplay.
8. Default uniqueness (only when DFFLG = 'Y'): SETLL the category logical file at (exam
   number, default flag 'Y'); READE forward, skipping the record's own category code;
   first OTHER record found -> ERR,10, indicators 21/22/23, redisplay.
9. No command key -> redisplay (TAG02). Otherwise save (3.7).

### 3.7 SXM526 -- Save (Cmd07 on the detail screen)

- Record EXISTS (chain found): copy the entered values into the record image
  (SXECAT, SXECDS, SXEDFT, SXEREF, SXEASF, SXECST); convert the screen date (DMY) to YMD
  via DAT507; set update date/time/by = current date, TIME, and INNUMB; UPDAT SXMECA.
- Record does NOT exist: same field copy plus SXEXM# = exam number; creation
  date/time/by (SXCCDT/SXCCTI/SXCCID) and update date/time/by all set from the current
  screen date, TIME, and INNUMB; WRIT SXMECA.
- After the save: SETON 33, clear indicator 14, ADDFLG blank, GOTO START (header screen).

### 3.8 SXM526 -- ASSVAL Subroutine (detail screen load)

Chains SXMECA; when the record is found, loads CCODE/DDSC (from SXECAT/SXECDS), RETAKE,
ALLSUB, CATSTS, DFFLG, the creation info (SXCCID -> CREID, SXCCTI -> CRETIM, SXCCDT ->
CREDTE via DAT507 YMD->DMY), the update info (SXCUID/ SXCUTI/ SXCUDT -> UPDID/UPDTIM/
UPDDTE), and resolves the creation/update user NAMES from SCHUSR (CHAIN on SXCCID/SXCUID
-> SCHNAM; blank when the user record is missing).

### 3.9 SXM526 -- INITA Subroutine (add mode)

Blanks SHRTNM, EXMDSC, DFFLG, CCODE, DDSC, CATDSC, RETAKE, ALLSUB, CATSTS and zeros all
creation/update audit fields and name fields.

### 3.10 SXM526 -- Exit

Cmd01 on SCRN1 ends the program (SETON LR, RETRN).

---

## 4. Logical Application Structure

```
SXM526CL (CL controller)
 |-- SGM580            School User authentication (type SCH, MINLVL = 1, PRGNM = SXM526)
 |-- SXM526            Main screen program (parm: internal user number -- audit stamp)
 |-- SXM526 internals
 |    |-- Initialisation
 |    |    |-- MENUCTL        Screen header/footer (chain key 1)
 |    |    |-- DATE10         Screen date with century (SCDATE)
 |    |    |-- TIME           Current time (TTIME)
 |    |-- SCRN1        Header lookup: exam code + category code + search/print/add keys
 |    |-- SCRN2        Detail maintenance: flags, status, audit info, save/delete keys
 |    |-- ASSVAL       Load record + audit info + user names (SCHUSR chains)
 |    |-- INITA        Clear all fields (add mode)
 |    |-- Save path    CHAIN SXMECA -> UPDAT (exists) or WRIT (add); DAT507 date conversion
 |    |-- Delete path  CHAIN SXMECA -> DELE (immediate)
 |    |-- Files accessed
 |         |-- SXMECA    Examination Category records (chain/read/update/write/delete)
 |         |-- SXMECAL1  Category logical file (default-uniqueness scan)
 |         |-- SGMEXM    Examination Master (chain)
 |         |-- SCHUSR    School User (chain, names)
 |         |-- MENUCTL   System Control (header/footer)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects the module from the menu. SXM526CL performs the SGM580 School User
   check (type 'SCH', minimum level 1). On failure the program ends silently.
2. The header screen opens. The user keys an Examination Code and Category Code, or uses
   Cmd02 (category search), Cmd03 (exam code search), Cmd09 (add), or Cmd05 (print).
3. Cmd07 on the header validates the codes and opens the detail screen with the located
   record and its audit information.
4. On the detail screen Cmd07 validates (flags Y/N, status A/I, add duplicate, one
   default per exam) and saves (update or add); Cmd24 deletes immediately; Cmd01 returns
   without saving.
5. Roll keys step through category records on the header screen.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Category Master Maintenance] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM526: header screen SCRN1 opens]
    D --> E{User action}
    E -- Cmd01 --> F[Program ends]
    E -- Cmd02 --> G[Call SXM527 category search, load record if found]
    E -- Cmd03 --> H[Call SXM505 exam code search, resolve exam number and name]
    E -- Cmd05 --> I[Submit SXM528 listing via SBMPGM batch print]
    E -- Cmd09 --> J[Clear fields, add mode, open detail SCRN2]
    E -- Cmd07 --> K{Validate exam code and category code, record must exist}
    K -- invalid --> L[Error on error line, field highlighted, redisplay] --> D
    K -- valid --> M[Load detail fields with audit info, open SCRN2]
    M --> N{User action on SCRN2}
    N -- Cmd01 --> O[Return without saving, clear add mode] --> D
    N -- Cmd24 --> P{Record exists?}
    P -- yes --> Q[Delete record immediately] --> D
    P -- no --> D
    N -- Cmd07 --> R{Validate flags Y/N, status A/I, add duplicate, one default per exam}
    R -- invalid --> S[Error, field highlighted, redisplay SCRN2] --> N
    R -- valid --> T{Record exists?}
    T -- yes --> U[Update record with audit stamp] --> D
    T -- no --> V[Write new record with creation and update audit stamps] --> D
    E -- Roll keys --> W[Step to next or previous category record, refresh header] --> D
```

---

## 6. Decision Logic

### 6.1 Header Lookup

Blank exam code -> ERR,7 (quirk); exam code not in master -> ERR,5; blank category code
-> ERR,1; no category record -> ERR,6. Only a fully valid lookup proceeds to the detail
screen (Cmd07) or redisplay (Enter).

### 6.2 Detail Validation Order

Exam code resolution -> category code presence -> default flag Y/N -> re-take flag Y/N
-> all-subjects flag Y/N -> status A/I -> add-mode duplicate check -> default-uniqueness
scan (only when default flag = 'Y'). Each failure highlights its field (indicators
21-26) and redisplays.

### 6.3 Save Branch

Chain SXMECA on exam number + category code: found -> UPDATE (update stamp only);
not found -> WRITE (creation + update stamps). The add flag is only set by Cmd09; in
update mode the chain is always found for an existing record.

### 6.4 Delete

Cmd24: chain found -> immediate DELE; not found -> silent return to header.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Header lookup | SCRN1 shown, waiting for codes | Program start; return from detail | Cmd02/03/05/07/09, roll keys, Cmd01 |
| Detail view | SCRN2 shown with a loaded record | Header Cmd07/Cmd02 (found), Cmd09 (add mode) | Cmd07 save, Cmd24 delete, Cmd01 return |
| Add mode | Indicator 14 on; fields input-capable | Cmd09 | Cmd07 save, Cmd01 return |
| Validation error | Error line + field highlight | Any failed validation | Corrected input, next key |
| Program ended | Return to menu | Cmd01 on header | -- |

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. SXM526CL calls
SGM580 (program type 'SCH', minimum level 1, program name 'SXM526') before launching
SXM526; on failure the program ends silently.

Source: SXM526CL.CLP lines 20-29.

### BR-002: The Internal User Number Is Used for Audit Stamping

The internal user number (INNUMB) is stamped into creation-by (write) and update-by
(update/write) fields; user names are resolved from SCHUSR for display.

Source: SXM526.RPG lines 26-27, 427, 448, 504-510.

### BR-003: Two-Screen Pattern -- Header Lookup Then Detail Maintenance

SCRN1 locates the record (exam code + category code); SCRN2 maintains it. Cmd01 on
SCRN2 returns without saving.

Source: SXM526.RPG lines 54-55, 247-260.

### BR-004: Header Screen Lookup -- Both Codes Required, Record Must Exist

Blank exam code rejected (ERR,7 text -- quirk); exam code must exist in the Examination
Master (ERR,5); blank category code rejected (ERR,1); missing category record rejected
(ERR,6).

Source: SXM526.RPG lines 182-219.

### BR-005: Cmd02 -- Search Examination Category (SXM527)

SXM527 returns exam + category codes; found -> load record and open detail; blank ->
reset; not found -> ERR,5 text (quirk). SXM527 not staged: Unable to determine from
source code.

Source: SXM526.RPG lines 64-95.

### BR-006: Cmd03 -- Search Examination Code (SXM505)

SXM505 returns an exam code; the module resolves the exam number/name from the
Examination Master or shows ERR,5. SXM505 not staged: Unable to determine from source
code.

Source: SXM526.RPG lines 100-127, 265-292.

### BR-007: Cmd05 -- Print the Category Listing via SBMPGM

CALL 'SBMPGM' with 'SXM528' submits the batch print job. SXM528 not staged.

Source: SXM526.RPG lines 133-137.

### BR-008: Cmd09 -- Add a New Category Record

Clears all fields, sets add mode (indicator 14), opens the detail screen.

Source: SXM526.RPG lines 143-148, 517-539.

### BR-009: Detail Screen Field Validation

Default flag Y/N (ERR,9/23), re-take Y/N (ERR,2/24), all-subjects Y/N (ERR,3/25),
status A/I (ERR,3 reused -- quirk/26).

Source: SXM526.RPG lines 319-369.

### BR-010: Add Mode -- Duplicate Record Rejected

Existing record for the same exam number + category code -> ERR,7, indicators 21/22.

Source: SXM526.RPG lines 371-379.

### BR-011: Only One Default Category per Examination

When the default flag is 'Y', a logical-file scan finds any OTHER default-flagged
category for the same exam -> ERR,10, indicators 21/22/23.

Source: SXM526.RPG lines 383-404.

### BR-012: Cmd07 Saves -- Update Existing or Write New, with Full Audit Stamp

Found -> UPDAT with update date/time/by; not found -> WRIT with creation and update
stamps; then clear add mode and return to header.

Source: SXM526.RPG lines 410-459.

### BR-013: Cmd24 Deletes Immediately -- No Confirmation

Chain found -> DELE; return to header. No prompt, no dependent-data check.

Source: SXM526.RPG lines 298-303.

### BR-014: Roll Keys Step Through Category Records

Indicator 88 (Roll-Up): SETLL at the current key, READ next. Indicator 89 (Roll-Down):
SETGT, READP previous. Header fields refreshed from the reached record.

Source: SXM526.RPG lines 150-180; DSPF ROLLUP(88)/ROLLDOWN(89).

### BR-015: Key Fields Are Protected in Update Mode

Indicator 14 (add mode) switches CCODE and CATSTS between protected and input-capable.

Source: DSPF indicator-14 keywords; SXM526.RPG lines 307-317.

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Secure Access to the Category Maintenance

**As a** School administration user,
**I want to** be sure that only authorised staff can open the examination category
maintenance,
**so that** exam policy settings can only be changed by authorised staff.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users with
  a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the controller passes the
  resolved internal user number to the program and the header screen opens.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given a user saves a record, then the record is stamped with that user's internal
  number and the user's name is displayed in the audit section.

**Business Rules Covered:** BR-001, BR-002

### US-002 | Locate a Category Record by Examination Code and Category Code

**As a** Exam administration user,
**I want to** locate a category record by typing its examination code and category code,
**so that** I can view and maintain that record.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given I type both codes and press Cmd07, then the system validates both codes and the
  record's existence before opening the detail screen.
- Given a blank exam code, then the ERR,7 text is shown (source quirk, BR-004).
- Given Roll-Up/Roll-Down, then the module steps to the next/previous category record.

**Business Rules Covered:** BR-003, BR-004, BR-014

### US-003 | Search Helpers for Exam Code and Category

**As a** Exam administration user,
**I want to** search for examination codes and categories instead of remembering codes,
**so that** I can find the right record quickly.

**Priority:** P1 -- Should Have | **Confidence:** Medium

**Acceptance Criteria**

- Given Cmd02, then SXM527 is called and its returned codes load the record (detail
  screen opens) or reset the header; a miss shows the ERR,5 text (quirk).
- Given Cmd03, then SXM505 is called and the exam number/name are resolved or ERR,5 is
  shown.
- Given the companion programs' internals: Unable to determine from source code.

**Business Rules Covered:** BR-005, BR-006

### US-004 | Add a New Category Record

**As a** Exam administration user,
**I want to** add a new examination category record,
**so that** new exam categories can be configured.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given Cmd09, then all fields are cleared and the detail screen opens in add mode.
- Given Cmd07 with valid values, then a duplicate check runs and a new record is written
  with full audit stamps.
- Given a duplicate exam + category code, then ERR,7 is shown and nothing is saved.

**Business Rules Covered:** BR-008, BR-009, BR-010, BR-012

### US-005 | Update an Existing Category Record

**As a** Exam administration user,
**I want to** update an existing category record's description, flags, and status,
**so that** exam policy can be corrected over time.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given a loaded record, then the editable fields are description, default flag, re-take
  flag, all-subjects flag, and status (category code and status protected outside add
  mode).
- Given Cmd07 with valid values, then the record is updated with my user number, the
  current date, and the current time as the update stamp.
- Given Cmd01, then the module returns without saving.

**Business Rules Covered:** BR-003, BR-009, BR-012, BR-015

### US-006 | Enforce the One-Default-Category Rule

**As a** Exam administration user,
**I want to** the system to prevent two default categories for the same examination,
**so that** exam records always have exactly one unambiguous default category.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria**

- Given the default flag is set to 'Y' on save, then a scan of the category records for
  that exam runs.
- Given another default-flagged record exists for the same exam, then ERR,10 is shown
  and the save is rejected.
- Given the default flag is 'N', then no scan runs.

**Business Rules Covered:** BR-011

### US-007 | Delete a Category Record

**As a** Exam administration user,
**I want to** delete an obsolete category record,
**so that** the category master stays clean.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria**

- Given Cmd24 on a loaded record, then the record is deleted immediately and the module
  returns to the header screen.
- Given no confirmation exists: deletion is immediate (documented risk).

**Business Rules Covered:** BR-013

### US-008 | Print the Category Listing

**As a** Exam administration user,
**I want to** print the examination category listing,
**so that** I have a paper copy for reference.

**Priority:** P2 -- Could Have | **Confidence:** Medium

**Acceptance Criteria**

- Given Cmd05, then SBMPGM is called with 'SXM528' and the listing is submitted as a
  batch print job.
- Given the print program's content: Unable to determine from source code (not staged).

**Business Rules Covered:** BR-007

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Category Master Maintenance (SXM526CL / SXM526)
> **Physical Files:** SXMECA, SXMECAL1, SGMEXM, SCHUSR, MENUCTL

### 9A.1 Entity Overview

Five database files are accessed by the SXM526 module. The central entity is the
**Examination Category Record** (SXMECA -- the maintained rows, keyed by exam number +
category code). The **Examination Category Default View** (SXMECAL1) drives the
one-default-per-exam uniqueness scan; the **Examination Master** (SGMEXM) resolves the
exam code the user keys; **School User** (SCHUSR) supplies audit names; **System
Control** (MENUCTL) supplies screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Category Record | SXMECA | SCSRC | Exam number + Category code (2 chars) -- keyed | Central -- chain / update / write / delete; add duplicate check |
| Examination Category Default View | SXMECAL1 | SCSRC | Exam number + default flag (inferred) | SETLL/READE scan enforcing one default category per exam |
| Examination Master | SGMEXM | SCSRC | Exam short name (8 chars) -- keyed | Resolves numeric exam number and exam name from the keyed exam code |
| School User | SCHUSR | SCSRC | User number (5-digit) -- keyed | Creation-by / update-by names for the audit display |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_CATEGORY {
        numeric ExamNumber PK
        string CategoryCode PK
        string CategoryDescription
        string DefaultFlag
        string RetakeFlag
        string AllSubjectsFlag
        string CategoryStatus
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_CATEGORY_DEFAULT_VIEW {
        numeric ExamNumber
        string DefaultFlag
    }
    EXAM_MASTER {
        string ExamShortName PK
        numeric ExamNumber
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
    EXAM_CATEGORY }o--|| EXAM_MASTER : "category belongs to exam"
    EXAM_CATEGORY_DEFAULT_VIEW ||--o{ EXAM_CATEGORY : "default uniqueness scan over"
    SCHOOL_USER ||--o{ EXAM_CATEGORY : "audit stamp by"
    SYSTEM_CONTROL ||--o{ EXAM_CATEGORY : "screen header for"
```

> **Rendering note:** the EXAM_CATEGORY_DEFAULT_VIEW entity is a logical view over
> EXAM_CATEGORY rows (positioned by exam number + default flag); SCHOOL_USER and
> SYSTEM_CONTROL relationships are application-level lookups, not stored constraints.

### 9A.3 Entity Definitions

#### 9A.3.1 Examination Category Record (SXMECA)

The central data store: one record per examination + category code. Read/write/update/
delete. Gap: file source not staged; fields provable from SXM526.RPG usage only. Full
layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXEXM# | Numeric | PK (part 1, inferred) | Chain/SETLL key part; resolved from the keyed exam code |
| Category Code | SXECAT | Character 2 | PK (part 2, inferred) | The maintained 2-character category code |
| Category Description | SXECDS | Character (inferred) | -- | 40-char screen field |
| Default Category Flag | SXEDFT | Character 1 (inferred) | -- | 'Y' = default for the exam; drives the uniqueness scan |
| Allowed To Re-take Flag | SXEREF | Character 1 (inferred) | -- | 'Y' / 'N' |
| Take All Subjects Flag | SXEASF | Character 1 (inferred) | -- | 'Y' / 'N' |
| Record Status | SXECST | Character 1 (inferred) | -- | 'A' = Active, 'I' = Inactive |
| Creation Date | SXCCDT | Numeric 8,0 (inferred) | -- | YMD; set on write |
| Creation Time | SXCCTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on write |
| Creation By | SXCCID | Numeric 5,0 (inferred) | -- | Internal user number; set on write |
| Update Date | SXCUDT | Numeric 8,0 (inferred) | -- | YMD; set on update and write |
| Update Time | SXCUTI | Numeric 6,0 (inferred) | -- | HHMMSS; set on update and write |
| Update By | SXCUID | Numeric 5,0 (inferred) | -- | Internal user number; set on update and write |

#### 9A.3.2 Examination Category Default View (SXMECAL1)

Logical file over the category records for the one-default-per-exam scan. Gap: file
source not staged; key composition inferred from the RTRCAD key list. Full layout:
Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (chain field EXMNUM) | Numeric | Key (inferred) | SETLL key part 1 |
| Default Flag | (chain field FLAG = 'Y') | Character 1 | Key (inferred) | SETLL key part 2 |
| Category Code | SXECAT | Character 2 | -- | Compared against the record being saved (skipped if equal) |

#### 9A.3.3 Examination Master (SGMEXM)

Register of examinations. Read-only; chained on the keyed exam short name. Gap: file
source not staged. Full layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Short Name | SXMSNM | Character 8 | PK (inferred) | Chain key (the screen's Examination Code) |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Resolved into the category record's exam number |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as the exam description |

#### 9A.3.4 School User (SCHUSR)

Supplies user names for the audit display. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Chained on the record's creation-by / update-by value |
| User Name | SCHNAM | Character 30 | -- | Displayed as Created-by / Updated-by name |

#### 9A.3.5 System Control (MENUCTL)

Screen header/footer source. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer at row 21 |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | Examination Category Record | Examination Master | SXMECA -> SGMEXM | Many-to-one (by exam number) | Each category record carries an exam number resolved from the keyed exam short name. |
| R-002 | Examination Category Default View | Examination Category Record | SXMECAL1 over SXMECA | Logical view | The uniqueness scan positions at (exam number, default flag 'Y') and reads forward, skipping the record being saved. |
| R-003 | School User | Examination Category Record | SCHUSR -> SXMECA | Application lookup | Creation/update user numbers are resolved to names for display. |
| R-004 | Examination Category Record | System Control | SXMECA -> MENUCTL | n/a (screen header) | Header/footer text read at startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Composite key | Category records keyed by exam number + category code (2-char). |
| One default per exam | Enforced at save time only (application logic); no database constraint. |
| Add vs update | Single code path branches on chain-found: found -> UPDAT; not found -> WRIT. |
| Audit model | YMD dates converted from the screen date via DAT507; times from TIME; user ids from the controller parameter. |
| Field protection by mode | Indicator 14 (add mode) switches key fields between protected and input-capable. |
| Roll navigation | Roll-Up/Down step one record via SETLL+READ / SETGT+READP. |

---

## 10. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | School User account (controller) | SGM580, type 'SCH', minimum level 1 | Silent exit, no message |
| V-002 | Examination Code (header) | Not blank; exists in Examination Master | ERR,7 text (blank -- quirk) / ERR,5, indicator 21 |
| V-003 | Category Code (header) | Not blank | ERR,1, indicator 22 |
| V-004 | Category record (header) | Exists for exam number + category code | ERR,6, indicators 21/22 |
| V-005 | Default Category flag (detail) | 'Y' or 'N' | ERR,9, indicator 23 |
| V-006 | Allowed To Re-take flag (detail) | 'Y' or 'N' | ERR,2, indicator 24 |
| V-007 | Take All Subjects flag (detail) | 'Y' or 'N' | ERR,3, indicator 25 |
| V-008 | Record Status (detail) | 'A' or 'I' | ERR,3 text reused (quirk), indicator 26 |
| V-009 | Add-mode duplicate | No existing record for the same key | ERR,7, indicators 21/22 |
| V-010 | Default uniqueness | No other default category for the same exam | ERR,10, indicators 21/22/23 |

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Lookup Criteria | Exam code + category code (header screen) | Entered per pass; drives the locate/save path |
| Category Record Image | The SXMECA record fields being displayed/edited | Loaded by ASSVAL; saved by Cmd07 |
| Add Flag | ADDFLG ('A' in add mode, blank otherwise) | Set by Cmd09; cleared on save/return |
| Audit Stamp | Creation/update date, time, user number (+ names) | Assembled at save time from screen date, TIME, INNUMB |
| Default Scan Position | SETLL/READE position on the category logical file | Per-save when default flag = 'Y' |

---

## 12. Database Analysis

### 12.1 SXMECA -- Examination Category Records

Opened update-capable (UF, keyed). Chained on exam number + category code for lookup,
load, duplicate check, and delete; written on add; updated on save. Fields used: exam
number (SXEXM#), category code (SXECAT), description (SXECDS), default flag (SXEDFT),
re-take flag (SXEREF), all-subjects flag (SXEASF), status (SXECST), creation/update
audit fields. File definition not staged: full layout Unable to determine from source
code.

### 12.2 SXMECAL1 -- Examination Category Default View

Opened read-only (IF, keyed). SETLL/READE scan positioned at exam number + default flag
'Y' for the one-default-per-exam rule. File definition not staged.

### 12.3 SGMEXM -- Examination Master

Opened read-only (IF, keyed, renamed EXMTBL). Chained on the exam short name to resolve
the numeric exam number (SXMNUM) and exam name (SXMNAM). File definition not staged.

### 12.4 SCHUSR -- School User

Opened read-only (IF, keyed). Chained on creation-by/update-by user numbers for names
(SCHNAM). Staged at `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

### 12.5 MENUCTL -- System Control

Single control record (chain on key 1) for the header (CTLCTR) and footer (CTLSCR).
Staged at `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_CATEGORY {
        numeric ExamNumber PK
        string CategoryCode PK
        string CategoryDescription
        string DefaultFlag
        string RetakeFlag
        string AllSubjectsFlag
        string CategoryStatus
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_CATEGORY_DEFAULT_VIEW {
        numeric ExamNumber
        string DefaultFlag
    }
    EXAM_MASTER {
        string ExamShortName PK
        numeric ExamNumber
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
    EXAM_CATEGORY }o--|| EXAM_MASTER : "category belongs to exam"
    EXAM_CATEGORY_DEFAULT_VIEW ||--o{ EXAM_CATEGORY : "default uniqueness scan over"
    SCHOOL_USER ||--o{ EXAM_CATEGORY : "audit stamp by"
    SYSTEM_CONTROL ||--o{ EXAM_CATEGORY : "screen header for"
```

(The EXAM_CATEGORY_DEFAULT_VIEW / SCHOOL_USER / SYSTEM_CONTROL relationships are
application-level, not database constraints.)

---

## 13. Data Flow

```
User selection (menu)
  |
  v
SXM526CL
  |-- RTVUSRPRF -> &ASUSR
  |-- SGM580 ('SCH', MINLVL 1, PRGNM 'SXM526') -> &INNBR, &CANCOD
  |-- CANCOD <> OK -> end silently
  |-- CALL SXM526 PARM(&INNBR)
  v
SXM526 initialisation
  |-- read: MENUCTL key 1 (header/footer)
  |-- call: DATE10 -> SCDATE (screen date with century); TIME -> TTIME
  v
SCRN1 (header)
  |-- Cmd02 -> CALL SXM527 (not staged) -> codes -> CHAIN SXMECA -> found: ASSVAL -> SCRN2
  |-- Cmd03 -> CALL SXM505 (not staged) -> SHRTNM -> CHAIN EXMTBL -> EXMNUM/EXMDSC
  |-- Cmd05 -> CALL SBMPGM 'SXM528' (print job)
  |-- Cmd09 -> ADDFLG = 'A', INITA, add mode -> SCRN2
  |-- Enter/Cmd07 -> validate codes (blank/not-exist/blank-code/no-record)
  v
ASSVAL
  |-- read: SXMECA (load record)
  |-- read: SGMEXM (exam name)
  |-- call: DAT507 (YMD -> DMY for creation/update dates)
  |-- read: SCHUSR (creation/update user names)
  v
SCRN2 (detail)
  |-- Cmd01 -> UNLCK, clear add mode -> SCRN1
  |-- Cmd24 -> CHAIN SXMECA -> DELE (immediate) -> SCRN1
  |-- Cmd07 -> validate flags/status -> add duplicate check -> default uniqueness scan
  |            |-- exists -> UPDAT SXMECA (update stamp: SCDATE via DAT507, TIME, INNUMB)
  |            |-- new    -> WRIT SXMECA (creation + update stamps)
  |            v
  |         clear add mode -> SCRN1
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Header / Lookup (SXM526FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 2,2 | 'SXM526-1' | Text | Screen id |
| 1,18 | Centred system name (System Control) | Output | System branding |
| 1,71 | 'Date:' + screen date (yellow, '  /  /    ' separators) | Output (DATE10) | Screen date |
| 2,18 | Title 'Maintain Examination Category Master' | Text | Screen purpose |
| 2,71 | 'Time:' + current time | Output | Current time |
| 9,12 | 'Examination Code:' label | Text | Code prompt |
| 9,30 | Examination Code (SHRTNM) | Input, 8 chars; red/protected when indicator 21 | Keyed exam short name |
| 10,30 | Exam number (EXMNUM) | Output, 6-digit zero-edited, green | Resolved numeric exam number |
| 9,39 | Exam name (EXMDSC) | Output, 40 chars, blue | Resolved exam name |
| 12,12 | 'Category Code...:' label | Text | Code prompt |
| 12,30 | Category Code (CCODE) | Input, 2 chars; red/protected when indicator 22 | The category code |
| 12,33 | Category description (DDSC) | Output, 40 chars, pink | Found record's description |
| 19,11 | Error message (60 chars, red) | Output | Validation text |
| 21,2 | Screen footer (System Control) | Output | Standard footer |
| 22-23 | Command labels: Cmd 01/02/03/05/07/09, Roll keys | Text | Key help |

### 14.2 SCRN2 -- Detail / Maintenance (SXM526FM)

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 2,2 | 'SXM526-2' | Text | Screen id |
| 4,8 | 'Examination Code....:' + input SHRTNM (row 4 col 30) | Input, 8 chars, indicator 21 | Keyed exam short name |
| 4,39 | Exam number (EXMNUM) | Output, 6-digit zero-edited | Resolved exam number |
| 5,30 | Exam name (EXMDSC) | Output, 40 chars, pink | Resolved exam name |
| 7,30 | Category Code (CCODE) | Input, 2 chars, indicator 22; protected outside add mode | Category code |
| 8,30 | Category Description (CATDSC) | Input, 40 chars | Description |
| 9,30 | Default Category Cd? (DFFLG) | Input, 1 char, indicator 23; hint "( Y=Default, N=Otherwise )" | Default flag |
| 11,30 | Allowed To Re-take (RETAKE) | Input, 1 char, indicator 24; hint "( Y=Allowed, N=Not-allowed )" | Re-take flag |
| 12,30 | To Take All Subjects (ALLSUB) | Input, 1 char, indicator 25; hint "( Y=All-subjects, N=Otherwise )" | All-subjects flag |
| 14,30 | Record Status (CATSTS) | Input, 1 char, indicator 26; hint "( A=Active, I=Inactive )"; protected outside add mode | Status |
| 16-17 | Creation By (CREID/CRENAM) / Creation Date/Time (CREDTE/CRETIM) | Output | Audit: who created the record |
| 18-19 | Updated By (UPDID/UPDNAM) / Updated Date/Time (UPDDTE/UPDTIM) | Output | Audit: who last updated |
| 20,11 | Error message (60 chars, red) | Output | Validation text |
| 22-23 | Command labels: Cmd 01/03/07/24 | Text | Key help |

---

## 15. Reports

The module submits no report itself. Cmd05 submits the batch print program SXM528 (not
staged) via SBMPGM; its layout is Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SXM526CL | Menu | Controller (SGM580 gate + launch) | This module |
| SXM526 | SXM526CL | Main screen program | This module |
| SGM580 | SXM526CL | School User authentication gate | Available (SCSRC) |
| SXM527 | SXM526 | Examination Category Search (Cmd02) | Not found |
| SXM505 | SXM526 | Examination Master Search (Cmd03) | Not found |
| SBMPGM | SXM526 | Batch print submission (Cmd05 -> SXM528) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DEV500 | SXM526 | Development prompt (dead block) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT507 | SXM526 | Date format conversion | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DATE10 | SXM526 | Screen date with century | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SXM528 | SBMPGM (submitted) | Category listing print | Not found |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SXM526FM | SCRN1 (header/lookup), SCRN2 (detail/maintenance) | Lookup, maintenance, error line |

---

## 17. Error Handling

Errors are handled with a compile-time message table (ERR, 15 elements declared, 10
messages defined, 60 characters). No errors are raised to the operating system; failures
are shown on the error line with field highlighting and the user corrects and retries.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | Category Code must not be blank ! | Blank category code |
| ERR,2 | Please key in Y=Allowed, N=Not-allowed only ! | Re-take flag not Y/N |
| ERR,3 | Please key in Y=All Subjects, N=Otherwise only ! | All-subjects flag not Y/N; also reused for invalid status (quirk) |
| ERR,4 | Determine who is using Exam Category before pressing Cmd 0504 | DEV500 prompt text (unreachable block) |
| ERR,5 | Exam Code not exist, please check ! | Exam code not in master; also reused for category-search miss (quirk) |
| ERR,6 | Examination Category Record not exist, please check ! | No category record for the codes |
| ERR,7 | Exam Category Record already exist,<ADD> not Allowed ! | Add-mode duplicate; also reused for blank exam code (quirk) |
| ERR,8 | Exam Code must not be blanks ! | Declared but never used |
| ERR,9 | Default Category must be in 'Y' or 'N' only ! | Default flag not Y/N |
| ERR,10 | There is another Default Category Code exist, please check! | Another default category exists |

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SXM526CL with type 'SCH' and minimum level 1 |
| Access level | Hardcoded as 1 in SXM526CL (fixed value) |
| Internal user number | Passed to the program and used for creation/update audit stamping |
| Per-school authority | None visible -- any authorised user can maintain any category record |
| Write authority | Add / update / delete; delete is immediate with no confirmation |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SXM526CL]
    CLP --> SGM580[SGM580 School User check]
    CLP --> MAIN[SXM526 main program]
    MAIN --> SXM527[SXM527 category search, not staged]
    MAIN --> SXM505[SXM505 exam code search, not staged]
    MAIN --> SBMPGM[SBMPGM batch print, submits SXM528]
    MAIN --> DEV500[DEV500 dev prompt, dead block]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN --> DATE10[DATE10 screen date]
    MAIN -->|read write| SXMECA[(SXMECA category records)]
    MAIN -->|read| SXMECAL1[(SXMECAL1 default scan view)]
    MAIN -->|read| SGMEXM[(SGMEXM exam master)]
    MAIN -->|read| SCHUSR[(SCHUSR school user)]
    MAIN -->|read| MENUCTL[(MENUCTL system control)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | SXM526CL | 1 |
| 2 | SGM580, SXM526 | 2 |
| 3 | SXM527, SXM505, SBMPGM, DEV500, DAT507, DATE10 | 3 |
| 4 | SXM528 (submitted by SBMPGM, not staged) | 4 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SXM526FM screen file] --> RPG[SXM526]
    CLP[SXM526CL] --> RPG
    CLP --> SGM580[SGM580]
    RPG --> SXMECA[SXMECA not staged]
    RPG --> SXMECAL1[SXMECAL1 not staged]
    RPG --> SGMEXM[SGMEXM not staged]
    RPG --> SCHUSR[SCHUSR staged]
    RPG --> MENUCTL[MENUCTL]
    RPG --> UTILS[DAT507, DATE10, DEV500]
    RPG --> SXM527[SXM527 not staged]
    RPG --> SXM505[SXM505 not staged]
    RPG --> SBMPGM[SBMPGM] --> SXM528[SXM528 not staged]
```

Dependencies not available in staging: SXMECA, SXMECAL1, SGMEXM file definitions and
programs SXM527, SXM505, SXM528 (marked Not found).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III; files and
  programs referenced by simple name without library qualification.
- **Screen processing:** classic work-station display file with EXFMT-driven main loop,
  letter-key command routing (KA/KC/KI/KE/KB/KY/KG idiom), and roll-key navigation
  (indicators 88/89).
- **Data access:** keyed composite-key access (exam number + category code) with
  CHAIN/READ/UPDATE/WRITE/DELETE; a logical-file scan for the default-uniqueness rule;
  reference chains to the exam master, school user, and system control.
- **Controller pattern:** standard SGM580 gate controller; the CLP contributes no
  post-call logic.
- **Audit model:** every save stamps the current screen date (DATE10 -> DAT507), the
  current time, and the calling user's internal number; names are resolved for display.
- **Error model:** a compile-time message table with screen-level errors and per-field
  highlighting; three message texts are reused for the wrong fields (source quirks).

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including lookup, validation, save/delete paths |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu through controller to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A.2 / 12.6 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: one display file with two record formats, two subroutines (ASSVAL, INITA),
  a composite-key maintenance path (chain/update/write/delete), and a logical-file
  uniqueness scan.
- Control flow is tag/goto based (START, TAG, TAG02, AGAIN, LEFT, END), typical of OPM
  RPG III.

### 23.2 Notable Patterns

- Standard SGM580 School User gate with program type 'SCH' and a hardcoded minimum level
  (1); PRGNM matches the program's own name ('SXM526') -- no PRGNM quirk.
- Letter-key command routing idiom (KA = Cmd01, KB = Cmd02, KC = Cmd03, KE = Cmd05,
  KI = Cmd09, KG = Cmd07, KY = Cmd24) as used across the SXM/STC family.
- Indicator 14 doubles as the add-mode flag: it drives field protection in the DSPF and
  the duplicate check in the RPG.
- One-default-per-exam enforced by an application scan of the logical file, not by a
  database constraint.
- The internal user number parameter IS used (audit stamping) -- unlike enquiry modules
  in the family.

### 23.3 Missing Documentation

- SXMECA, SXMECAL1, and SGMEXM file definitions not staged; key definitions and full
  layouts inferred from usage only.
- SXM527, SXM505, and SXM528 not staged; their behaviour cannot be documented.

### 23.4 Commented-out / Removed Code

- **Dead DEV500 block:** after the header validation already guarantees the category
  record exists, a SECOND CHAIN SXMECA (indicator 9998) with a DEV500 prompt block
  (lines 224-243) runs only if the record disappears between the two chains -- effectively
  unreachable. Its ELSE branch (CMDKEY not '1') loops back to the ACTIVE GETREC tag
  (line 223; the stray bytes in columns 1-5 are sequence-area residue, column 7 is blank,
  so the tag is a valid statement), re-chaining and re-prompting. Whether the block is
  reachable in production cannot be determined from the staged source.
- **Stale comment:** the Cmd09 block is labelled "*CMD 09 = Print Listing" (line 142) but
  the code performs ADD RECORD.
- **ERR,8 declared but never used** ("Exam Code must not be blanks !"); the blank-exam-
  code path shows ERR,7 instead.
- **Message-text reuse (quirks):** blank exam code -> ERR,7; category-search miss ->
  ERR,5; invalid Record Status -> ERR,3.
- **Indicator 33** is set after a successful write (line 454) and cleared on various
  paths, but no DSPF field consumes indicator 33.
- **Sequence-area residue:** several lines carry stray characters in the leading
  sequence-number area (columns 1-5). In OPM fixed-format RPG the sequence area is
  ignored; a line is a comment only when column 7 holds a star or dash.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SXMECA | Read/Write/Update/Delete (UF, keyed) | Not found | Category records; definition not staged |
| SXMECAL1 | Read (IF, SETLL/READE) | Not found | Default-uniqueness view; definition not staged |
| SGMEXM | Read (IF, chain) | Not found | Examination master; definition not staged |
| SCHUSR | Read (IF, chain) | Available | Staged in _SUBPROGRAMS\SCHUSR.pf |
| MENUCTL | Read (IF, chain 1) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM526CL | Controller | This module |
| SXM526 | Main program | This module |
| SGM580 | School User authentication | Available (SCSRC) |
| SXM527 | Category search (Cmd02) | Not found |
| SXM505 | Exam code search (Cmd03) | Not found |
| SBMPGM | Batch print submission | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DEV500 | Development prompt (dead block) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT507 | Date conversion | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DATE10 | Screen date with century | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SXM528 | Category listing print (via SBMPGM) | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM526FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none in SXM526; SXM528 owns the print output, not staged) | -- |

### A.5 Summary

5 database files (2 available: SCHUSR, MENUCTL; 3 not found: SXMECA, SXMECAL1, SGMEXM).
10 programs in the call map (2 this module, 7 available shared utilities/callees, 3 not
found: SXM527, SXM505, SXM528). 1 display file (staged). No printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM526CL.CLP | 31 | 01_SOURCE_FILE\SXM526_Exam_Category_Master_Maintenance\SXM526CL.CLP |
| SXM526.RPG | 552 | 01_SOURCE_FILE\SXM526_Exam_Category_Master_Maintenance\SXM526.RPG |
| SXM526FM.DSPF | 188 | 01_SOURCE_FILE\SXM526_Exam_Category_Master_Maintenance\SXM526FM.DSPF |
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
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S401_S450_DOC_BUILD_INSTRUCTIONS.md |

---

## Appendix D: Program Call Matrix

### D.1 SXM526CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth (type 'SCH', MINLVL=1, PRGNM='SXM526') | Available (SCSRC) |
| SXM526 | Main program (parm: internal user number) | This module |

### D.2 SXM526 (7 called programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DATE10 | Screen date with century | 39 | Available (CTLSRC; _SUBPROGRAMS) |
| SXM527 | Category search (Cmd02) | 66 | Not found |
| SXM505 | Exam code search (Cmd03) | 102, 267 | Not found |
| SBMPGM | Batch print (Cmd05 -> SXM528) | 134 | Available (CTLSRC; _SUBPROGRAMS) |
| DEV500 | Dev prompt (dead block) | 232 | Available (CTLSRC; _SUBPROGRAMS) |
| DAT507 | Date conversion (audit stamps; ASSVAL) | 419, 441, 486, 496 | Available (CTLSRC; _SUBPROGRAMS) |

### D.3 Summary Statistics

- Total CALL sites in SXM526: 8 (DATE10 x1, SXM527 x1, SXM505 x2, SBMPGM x1, DEV500 x1,
  DAT507 x4 - lines 419/441/486/496); 6 distinct programs called.
- Total CALL sites in SXM526CL: 2.
- Total database files opened by SXM526: 5 (SXMECA update-capable; 4 read-only).
- Total subroutines: 2 (ASSVAL, INITA).
- Error messages: 10 defined of 15 declared (ERR,8 unused).

---

*End of SXM526 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: SXM526CL.CLP, SXM526.RPG, SXM526FM.DSPF plus staged reference layouts SCHUSR.pf, MENUCTL.pf, DAT507.rpg, DATE10.rpg, DEV500.rpg*
*Document standard: Business View v2 | December 2026*
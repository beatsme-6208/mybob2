# SXM500 -- Exam Board Code Maintenance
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.4 |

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

The Exam Board Code Maintenance module (SXM500, S No S454) is a two-screen maintenance
function over the Examination Board Code table (SGMEXB) -- the only write-capable file
in this build batch (add, update, and delete are all performed here). The controller
(SXM500CL) runs the shared SGM580 security check (group 'SCH', program 'SXM500',
minimum level 1) and calls SXM500 with a user-number parameter that it always passes as
0 -- so stored audit stamps carry user id 0 for menu-path changes.

The header screen (SCRN1, 'SXM500-1', "Maintain Examination Board Table") shows the
board code and description; the roll keys step through the file with wrap-around at both
ends; Cmd03 searches via the SXM501 popup, Cmd05 submits the print program SXM503 via
SBMPGM, and Cmd09 opens the detail screen in ADD mode. Enter validates the code (ERR 01
blank / ERR 04 not-exist).

The detail screen (SCRN2, 'SXM500-2') maintains the full record: description, exam
organizer code (supplier name via APSUPP; search via AP0002, vendor type '2'), GST
registration number, commission vendor (same pattern), and the create/update audit
display (names via SCHUSR, dates via DAT507). Cmd07 saves -- update for an existing
code (with the duplicate guard ERR 07 when the add flag is set), write for a new code
(with create + update stamps); organizer/vendor codes are validated against APSUPP when
non-zero (ERR 05/06). Cmd24 deletes the displayed code immediately, with no
confirmation. The error table defines nine messages; five are reachable in live code,
two sit in a commented-out validation block, and two are never referenced.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM500CL.CLP | CL controller (SGM580 check + launch with user number 0) | 01_SOURCE_FILE\SXM500_Exam_Board_Code_Maintenance\SXM500CL.CLP |
| SXM500.RPG | Main maintenance program (359 lines staged) | 01_SOURCE_FILE\SXM500_Exam_Board_Code_Maintenance\SXM500.RPG |
| SXM500FM.DSPF | Display file (SCRN1, SCRN2) | 01_SOURCE_FILE\SXM500_Exam_Board_Code_Maintenance\SXM500FM.DSPF |
| APSUPP.pf / SCHUSR.pf / MENUCTL.pf | Reference files | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### 1.2 Scope

**In scope:** everything done by SXM500CL and SXM500 with the staged sources, including
security gating, browse/search/add/update/delete, vendor searches, and the audit stamp
logic.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical/logical
file definition of SGMEXB; the behaviour of the launched programs SXM501, SXM503, and
AP0002; and the handling inside any caller.

---

## 2. Program Overview

### 2.1 SXM500CL -- CL Controller

The controller declares the security variables (&MINLVL = 1, &PRGNM = 'SXM500',
&ASUSR, &INNBR = 0, &USRLVL, &CANCOD, &STRNUM, &SPELVL) plus unused leftovers
(&FLAG, &INCNTR, &NAME, &CMD). It retrieves the user profile (RTVUSRPRF), calls SGM580
with group 'SCH', gates on &CANCOD = 'OK', and calls SXM500 PARM(&INNBR) -- always 0.

### 2.2 SXM500 -- Examination Board Code Maintenance

A fixed-format OPM RPG program (359 lines staged; header records "Examination Board
Code Maintenance", modified 08 DEC 2000, written by TEECH). Main characteristics:

- Opens the work-station display file SXM500FM and four database files: MENUCTL
  (input), SGMEXB (UPDATE-enabled, keyed), SCHUSR (input), APSUPP (input).
- Accepts one parameter: INNUMB (5-digit user number; 0 from the menu controller).
- Two screens: SCRN1 (header/browse: code + description, validation on Enter) and SCRN2
  (detail/maintenance: full record + audit display).
- Key blocks per the project convention (indicator/key blocks): KA=Cmd01, KB=Cmd02
  (organizer search), KC=Cmd03 (code search on SCRN1 / vendor search on SCRN2),
  KE=Cmd05 (print), KG=Cmd07 (accept/save), KI=Cmd09 (add), KY=Cmd24 (delete);
  roll keys map to indicators 88 (next) / 89 (previous) via device-level
  ROLLUP(88)/ROLLDOWN(89).
- ASSVAL subroutine: loads the current record's fields, resolved names (APSUPP x2,
  SCHUSR x2), and converted dates (DAT507 YMD -> DMY) into the display fields.
- Error message table: nine entries; five reachable in live code (01, 04, 05, 06, 07).

### 2.3 SXM500FM -- Display File

Two record formats:

- **SCRN1** (header/browse, KEEP): 'SXM500-1' (row 2, col 2), centred system name
  (row 1, col 18), title "Maintain Examination Board Table" (row 2, col 18), footer
  CTLSCR (row 21), 'Date:' + SCDATE (row 1, col 65/71), 'Time:' + TIME (row 2). Fields:
  "Exam Board Code..:" EXMCDE (8 alpha, input, row 9 col 31, error indicators 21) and
  DESC (40 chars, output, row 9 col 40). Hints: "Cmd 01 = Return" (22,2), "Cmd 03 =
  Srch Exam Brd Code" (22,29), "Cmd 05 = Print" (23,2), "Cmd 07 = Accept" (23,29,
  blink red), "Cmd 09 = Add" (22,63), "Roll keys To Page" (23,63). ERROR (60 chars,
  red, row 19 col 11). Function keys: CF01, CF03, CF05, CF07, CF09.
- **SCRN2** (detail/maintenance, KEEP): 'SXM500-2' + same title/footer. Fields: MISNUM
  (6-digit output, row 5 col 28, NOT-displayed under indicator 33 -- never populated in
  the staged source); "Exam Board Code....:" EXMCDE (row 4 col 28, protected unless
  add mode, turquoise in add mode); "Description Text...:" DESC (40 alpha, row 6 col
  28, error indicator 22); "Exam Organizer Code:" ORGNUM (6-digit, row 8 col 28,
  error 23) + ORGDSC (40, output, pink); "GST Registration #.:" GSTREG (20 alpha, row
  10 col 28); "Commission Vendor..:" COMVDR (6-digit, row 12 col 28, error 24) + VDRDSC
  (40, output, blue); audit block: CREID/CRENAM/CREDTE/CRETIM (rows 14-15) and
  UPDID/UPDNAM/UPDDTE/UPDTIM (rows 17-18). Hints: "Cmd 01 = Return" (22,2), "Cmd 02 =
  Srch Organizer" (22,29), "Cmd 03 = Srch Vendor" (22,59), "Cmd 07 = Accept" (23,2),
  "Cmd 24 = Delete" (23,59, red). ERROR (60 chars, red, row 20 col 11). Function keys:
  CF01, CF02, CF03, CF07, CF24. Device-level: ROLLUP(88), ROLLDOWN(89), CHGINPDFT,
  MSGLOC(24), PRINT.

---

## 3. Functional Specification

### 3.1 SXM500CL -- Security Check and Launch

RTVUSRPRF -> CALL SGM580 ('SCH', user, MINLVL 1, INNBR 0, USRLVL, 'SXM500', CANCOD,
STRNUM, SPELVL); gate on CANCOD = 'OK'; CALL SXM500 PARM(&INNBR = 0).

### 3.2 SXM500 -- Startup

1. EXMCDE cleared, add flag cleared, indicator 28 off.
2. Chain MENUCTL (header/footer text).
3. DATE10 -> SCDATE (screen date); TIME -> TTIME.
4. START loop: SETOF 28, add flag cleared, EXFMT SCRN1; indicators 21-27 cleared;
   ERROR cleared.

### 3.3 SXM500 -- Header Screen (SCRN1) Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (KA) | Return | GOTO END -- program ends (LR). |
| Cmd03 (KC) | Code search | INCDE = EXMCDE; CALL SXM501 PARM(INCDE). Blank return -> START. Returned code -> EXMCDE = code, add flag cleared, indicator 28 off, EXSR ASSVAL, GOTO TAG02 (detail screen). |
| Cmd05 (KE) | Print listing | CALL SBMPGM PARM 'SXM503' PGMNAM; GOTO START. |
| Cmd09 (KI) | Add | ADDFLG = 'A'; SETON 28; clear all fields (code, description, organizer, GST, vendor, audit fields, audit names); GOTO TAG02. |
| Roll-Up (88) | Next code | SETOF 55; READ SGMEXB; at end-of-file: EXMCDE = blank, SETLL SGMEXB, READ -- wraps to the first code; move SXMBRD/SXMDSC into display; GOTO START. |
| Roll-Down (89) | Previous code | SETOF 55; READP SGMEXB; before start-of-file: EXMCDE = *HIVAL, SETGT, READP -- wraps to the last code; move fields; GOTO START. |
| Enter (no key) | Validate code | EXMCDE blank -> ERR 01 + indicator 21, START. EXMCDE chained: found -> DESC = SXMDSC; not found -> DESC blank + ERR 04 + indicator 21, START. |
| Cmd07 (KG) | Accept | EXSR ASSVAL; TAG02: EXFMT SCRN2. |

### 3.4 SXM500 -- Detail Screen (SCRN2) Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (KA) | Back | GOTO START (header screen). |
| Cmd02 (KB) | Search organizer | VTYPE = '2'; CALL AP0002 PARM(VTYPE, ORGNUM). Zero return -> ORGDSC blank; else CHAIN APSUPP: found -> ORGDSC = ASNAME; not found -> blank. |
| Cmd03 (KC) | Search vendor | Same pattern for COMVDR/VDRDSC. |
| Cmd24 (KY) | Delete | EXMCDE CHAIN SGMEXB; found -> DELET SGMEXB; GOTO START. (No confirmation prompt.) |
| Save checks (before Cmd07 completes) | Organizer/vendor validity | ORGNUM non-zero: CHAIN APSUPP; not found -> ORGDSC blank + ERR 05 + indicator 23, TAG02. COMVDR non-zero: CHAIN APSUPP; not found -> ERR 06 + indicator 24, TAG02; zero -> VDRDSC blank. |
| Cmd07 (KG) | Save | CHAIN SGMEXB: FOUND (N10) -> if ADDFLG = 'A': ERR 07 + indicator 21, TAG02; else move fields, update stamp (TIME -> SXBUTI, DAT507 SCDATE DMY->YMD -> SXBUDT, INNUMB -> SXBUID), UPDAT RSGMEXB. NOT FOUND (10) -> move fields, create stamp (TIME -> SXBCTI, SCDATE converted -> SXBCDT, INNUMB -> SXBCID) + update stamp, WRITERSGMEXB, clear add flag, SETOF 28. GOTO START. |
| Enter (no key) | Redisplay | NKG -> TAG02. |

### 3.5 SXM500 -- ASSVAL (Load Record into Display)

CHAIN SGMEXB by EXMCDE: found -> EXMCDE/SXMBRD, DESC/SXMDSC, ORGNUM/SXORGC,
GSTREG/SXMGST, COMVDR/SXMVDR, CREID/SXBCID, CRETIM/SXBCTI; creation date SXBCDT
converted YMD -> DMY (DAT507) -> CREDTE; UPDID/SXBUID, UPDTIM/SXBUTI; update date
SXBUDT converted -> UPDDTE. Then: ORGNUM CHAIN APSUPP -> ORGDSC = ASNAME (blank on
miss); COMVDR CHAIN APSUPP -> VDRDSC = ASNAME (blank on miss); SXBCID CHAIN SCHUSR ->
CRENAM = SCHNAM (blank on miss); SXBUID CHAIN SCHUSR -> UPDNAM = SCHNAM (blank on
miss).

---

## 4. Logical Application Structure

```
SXM500CL (CL controller -- SGM580 security check)
 |-- CALL SXM500 PARM(INNUMB = 0)
 |-- SXM500 internals
      |-- Startup: MENUCTL, DATE10, TIME
      |-- SCRN1 (header/browse)
      |    |-- KA  Cmd01 -> end
      |    |-- KC  Cmd03 -> CALL SXM501 search -> ASSVAL -> SCRN2
      |    |-- KE  Cmd05 -> CALL SBMPGM 'SXM503' (print listing)
      |    |-- KI  Cmd09 -> add mode, clear fields -> SCRN2
      |    |-- 88/89  Roll-Up/Down -> READ/READP SGMEXB (wrap-around)
      |    |-- Enter   validate code (ERR 01 / ERR 04)
      |    |-- KG  Cmd07 -> ASSVAL -> SCRN2
      |-- SCRN2 (detail/maintenance)
      |    |-- KA  Cmd01 -> back to SCRN1
      |    |-- KB/KC  Cmd02/Cmd03 -> CALL AP0002 vendor search -> APSUPP names
      |    |-- KY  Cmd24 -> DELET SGMEXB -> back
      |    |-- KG  Cmd07 -> validity checks (ERR 05/06) ->
      |    |         found+add -> ERR 07; found -> UPDAT; not found -> WRITE
      |-- ASSVAL   load record + APSUPP names + SCHUSR names + DAT507 dates
      |-- Files
      |    |-- SGMEXB  Board code table (UF: READ/WRITE/UPDATE/DELETE)
      |    |-- APSUPP  Supplier master (chain; names + validity)
      |    |-- SCHUSR  Staff/user names (chain x2)
      |    |-- MENUCTL System control (header/footer)
      |-- Utilities
           |-- DATE10  Screen date with century
           |-- DAT507  Date conversion (YMD <-> DMY)
           |-- SBMPGM  Batch-print submitter (for SXM503)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The controller runs the SGM580 security check, then calls SXM500 with user number 0.
2. The header screen browses codes (typed, searched via SXM501, or rolled with
   wrap-around). Enter validates the code; Cmd07/Cmd03-hit opens the detail screen.
3. The detail screen maintains the full record; Cmd07 saves (add or update with the
   duplicate guard), Cmd24 deletes immediately, Cmd01 returns.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu via SXM500CL] --> B[SGM580 security check group SCH]
    B -- cancel code not OK --> Z[Controller ends, program not called]
    B -- OK --> C[SXM500: header screen SCRN1, INNUMB = 0]
    C --> D{User action on SCRN1}
    D -- Cmd01 --> H[Program ends]
    D -- Cmd03 --> E[Search popup SXM501]
    E -- code returned --> F[Load record, open detail SCRN2]
    E -- blank --> C
    D -- Cmd05 --> P[SBMPGM submits print program SXM503] --> C
    D -- Cmd09 --> N[Add mode: clear fields, open detail SCRN2]
    D -- Roll Up / Roll Down --> R[Next / previous code with wrap-around] --> C
    D -- Enter --> V{Code valid?}
    V -- blank --> C2[Error: code must not be blank] --> C
    V -- not found --> C3[Error: code is not exist] --> C
    V -- found --> C4[Show description] --> C
    D -- Cmd07 --> F
    F --> G{User action on SCRN2}
    G -- Cmd01 --> C
    G -- Cmd02 / Cmd03 --> W[AP0002 vendor search, resolve names] --> G
    G -- Cmd24 --> X[Delete record, return to header] --> C
    G -- Cmd07 --> S{Save checks}
    S -- organizer or vendor missing --> G
    S -- code exists and add flag --> G2[Error: already exist, ADD not allowed] --> G
    S -- code exists, edit --> U[Update record with update stamp] --> C
    S -- code new --> Wt[Write record with create and update stamps] --> C
```

---

## 6. Decision Logic

### 6.1 Code Validation on the Header Screen

Blank code -> ERR 01. Non-blank chained: found -> description shown; not found -> ERR
04. Both paths redisplay.

### 6.2 Save Decision (Cmd07 on Detail)

Organizer non-zero must exist in APSUPP (ERR 05); vendor non-zero likewise (ERR 06).
Then: found + add flag -> ERR 07 (no write). Found + edit -> UPDATE with update stamp.
Not found -> WRITE with create + update stamps; add mode cleared.

### 6.3 Add Mode (Indicator 28)

Set by Cmd09; cleared at START cycle and after a successful write. While on, the
detail screen's board-code field is unprotected (editable) and turquoise; off, the code
field is protected.

### 6.4 Roll Wrap-Around

Roll-Up at end-of-file wraps to the first code (SETLL at blank, READ); Roll-Down
before start-of-file wraps to the last code (SETGT at *HIVAL, READP).

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Header browse | SCRN1 shows code + description | Program start; after every save/delete/return | Any key/Enter |
| Detail edit | SCRN2 shows the full record | Cmd07 from header; Cmd03 search hit; Cmd09 (add) | Cmd01 (back); Cmd07 (save); Cmd24 (delete) |
| Add mode | Add flag 'A', indicator 28 on, fields cleared | Cmd09 | Successful write; START cycle reset |
| Error shown | ERR text on the red line, field-highlight indicators 21-24 | Validation failure | Next cycle start (MOVEA clears 21-27) |
| Program ended | -- | Cmd01 on header | -- |

Screen state note: indicator 28 is reset at every START cycle and after a successful
write, so add mode cannot persist across screens.

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: The Controller Enforces a Security Check Before Launch

SGM580 check (group 'SCH', PRGNM 'SXM500', MINLVL 1); CANCOD gate; then CALL SXM500
PARM(&INNBR = 0).

Source: SXM500CL.CLP lines 20-29.

### BR-002: The Header Screen Browses Codes One at a Time with Wrap-Around

Roll-Up (88) READ forward with wrap to first; Roll-Down (89) READP backward with wrap
to last; Enter validates (ERR 01 blank / ERR 04 not-exist).

Source: SXM500.RPG lines 92-130; DSPF lines 9-10.

### BR-003: Cmd03 Searches by Code and Jumps to the Detail Screen

CALL SXM501 with the current code; returned code -> ASSVAL + detail screen; blank ->
redisplay. (On the detail screen Cmd03 means vendor search instead.)

Source: SXM500.RPG lines 47-59.

### BR-004: Cmd05 Submits the Print Listing

CALL SBMPGM with program name 'SXM503'. What it prints: Unable to determine from
source code (not staged).

Source: SXM500.RPG lines 63-67.

### BR-005: Cmd09 Opens the Detail Screen in Add Mode

ADDFLG = 'A', indicator 28 on, all fields cleared.

Source: SXM500.RPG lines 71-90; DSPF SCRN2 lines 146-151.

### BR-006: Cmd07 Saves -- Update, Add, or Duplicate-Error

Organizer/vendor validity (ERR 05/06) then: found + add flag -> ERR 07; found ->
UPDATE with update stamp; not found -> WRITE with create + update stamps. OPM chain
convention: indicator ON = not found.

Source: SXM500.RPG lines 209-290.

### BR-007: Cmd02/Cmd03 on the Detail Screen Search Vendors via AP0002

VTYPE = '2' (expense vendor); AP0002 returns a code; APSUPP resolves the name (zero
return clears it).

Source: SXM500.RPG lines 147-179.

### BR-008: Cmd24 Deletes the Displayed Board Code

CHAIN + DELET SGMEXB when the record exists; no confirmation prompt.

Source: SXM500.RPG lines 183-187.

### BR-009: The Detail Screen Shows the Full Record with Resolved Names and Audit Trail

ASSVAL loads record fields, APSUPP names, SCHUSR names, DAT507-converted dates.

Source: SXM500.RPG lines 299-345.

### BR-010: Audit User Ids Come from the Incoming Parameter -- Always 0 from the Menu

INNUMB stamps SXBCID/SXBUID; the controller passes 0; names resolve blank.

Source: SXM500.RPG lines 22-23, 261, 281, 284; SXM500CL.CLP lines 8, 29.

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Reach Board-Code Maintenance Under Security Control

P0 | High. SGM580 gate; menu path passes user number 0 (audit gap). BR-001, BR-010.

### US-002 | Browse Board Codes One at a Time

P1 | High. Roll keys step with wrap-around; Enter validates (ERR 01/04). BR-002.

### US-003 | Search for a Board Code

P0 | Medium (SXM501 not staged). Popup return loads the record and opens the detail
screen. BR-003, BR-009.

### US-004 | Add a New Board Code

P0 | High. Cmd09 -> add mode -> Cmd07 writes with stamps; duplicate guard ERR 07;
blank-field checks removed (risk). BR-005, BR-006.

### US-005 | Maintain an Existing Board Code

P0 | High. Full record + audit display; organizer/vendor searches via AP0002; Cmd07
updates with update stamp; code field protected outside add mode. BR-006, BR-007,
BR-009.

### US-006 | Delete a Board Code

P1 | High (behaviour), risk-flagged. Cmd24 deletes immediately, no confirmation.
BR-008.

### US-007 | Print the Board-Code Listing

P2 | Medium (SXM503 not staged). Cmd05 submits via SBMPGM. BR-004.

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Board Code Maintenance (SXM500CL / SXM500)
> **Physical Files:** SGMEXB, APSUPP, SCHUSR, MENUCTL

### 9A.1 Entity Overview

Four database files are accessed. The central entity is the **Examination Board Code
Table** (SGMEXB), the only write-capable file in this module. The rest are read-only
references.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Board Code Table | SGMEXB | SCSRC | Board code (8-char) | Central -- browse (READ), add (WRITE), edit (UPDATE), delete (DELETE) |
| AP Supplier Master | APSUPP | -- (staged in _SUBPROGRAMS) | Supplier code | Organizer and commission-vendor name resolution |
| Staff/User File | SCHUSR | -- (staged in _SUBPROGRAMS) | User id | Audit-trail name display |
| System Control | MENUCTL | CTLSRC | (chain on key) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    BOARD_CODE {
        string BoardCode PK
        string Description
        numeric OrganizerCode FK
        string GstRegNumber
        numeric CommissionVendor FK
        numeric CreateUserId
        numeric CreateDate
        numeric CreateTime
        numeric UpdateUserId
        numeric UpdateDate
        numeric UpdateTime
    }
    AP_SUPPLIER {
        numeric SupplierCode PK
        string SupplierName
    }
    STAFF_USER {
        string UserId PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    AP_SUPPLIER ||--o{ BOARD_CODE : "organizer name"
    AP_SUPPLIER ||--o{ BOARD_CODE : "vendor name"
    STAFF_USER ||--o{ BOARD_CODE : "audit names"
    SYSTEM_CONTROL ||--o{ BOARD_CODE : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Examination Board Code Table (SGMEXB)

One record per examination board; opened UPDATE-enabled. Gap: file source not staged;
fields provable from SXM500.RPG usage and the display file only. Full layout: Unable to
determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Board Code | SXMBRD | Character 8 | PK (inferred) | Browse/save key |
| Description | SXMDSC | Character 40 | -- | Both screens |
| Organizer Code | SXORGC | Numeric 6 | FK (inferred) | -> APSUPP; validated at save when non-zero |
| GST Registration Number | SXMGST | Character 20 | -- | Free text |
| Commission Vendor | SXMVDR | Numeric 6 | FK (inferred) | -> APSUPP; validated at save when non-zero |
| Create User Id | SXBCID | Numeric 5 | -- | = INNUMB (0 from menu) |
| Create Date / Time | SXBCDT / SXBCTI | Numeric 8 / 6 | -- | YMD; HHMMSS |
| Update User Id | SXBUID | Numeric 5 | -- | = INNUMB (0 from menu) |
| Update Date / Time | SXBUDT / SXBUTI | Numeric 8 / 6 | -- | YMD; HHMMSS |

#### 9A.3.2 AP Supplier Master (APSUPP)

Supplier register; organizer/vendor names. Source: `01_SOURCE_FILE\_SUBPROGRAMS\APSUPP.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Supplier Code | (chain key) | Numeric 6 | PK (inferred) | = organizer / vendor code |
| Supplier Name | ASNAME | Character 40 | -- | Name display; blank on miss |

#### 9A.3.3 Staff/User File (SCHUSR)

Audit name display. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | (chain key) | Numeric 5 | PK (inferred) | = SXBCID / SXBUID |
| User Name | SCHNAM | Character 40 | -- | Creator/updater name; blank on miss |

#### 9A.3.4 System Control (MENUCTL)

Screen header/footer source. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer row 21 |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | Examination Board Code Table | AP Supplier Master | SGMEXB -> APSUPP | Many-to-one (x2) | Organizer/vendor names; save-time validity (ERR 05/06). |
| R-002 | Examination Board Code Table | Staff/User File | SGMEXB -> SCHUSR | Many-to-one (x2), best effort | Audit display names; blanks on miss. |
| R-003 | Examination Board Code Table | System Control | SGMEXB -> MENUCTL | n/a (screen header) | Header/footer at startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Update-enabled file | SGMEXB: WRITE (add), UPDATE (edit), DELETE (Cmd24). |
| Chain indicator convention | OPM RPG III: indicator ON = NOT found (N branches are the found branches). |
| Add-mode indicator | 28 = add mode; guards duplicates via ERR 07; resets after write. |
| Wrap-around browse | Roll keys wrap at both file ends. |
| Audit stamps | Create + update stamps on every save; user id from the parameter (0 from menu). |
| Dual Cmd03 | Code search on the header; vendor search on the detail. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|---|
| ERR-01 | SCRN1 | Exam Board Code | Not blank on Enter | "Examination Board Code must not be blank !" |
| ERR-04 | SCRN1 | Exam Board Code | Exists in SGMEXB on Enter | "Examination Board Code is not exist, please check !" |
| ERR-05 | SCRN2 | Organizer code | Exists in APSUPP at save (non-zero) | "Organiser code is not exist, please check !" |
| ERR-06 | SCRN2 | Commission vendor | Exists in APSUPP at save (non-zero) | "Commission Vendor is not exist, please check !" |
| ERR-07 | SCRN2 | Board code | Not already present in ADD mode | "Exam Board Code is already exist, <ADD> is not allowed !" |

Commented out (not raised): ERR-02 "Description must not be blank !", ERR-03 "Exam
Organizer must not be blank !". Never referenced: ERR-08 "Miscellaneous Header must be
updated first !", ERR-09 "Code Keyed in is not valid !".

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Board Code (EXMCDE) | The current record's key; browse and save key | Edited on header; protected on detail outside add mode |
| Add Flag (ADDFLG / indicator 28) | Marks add mode; enables the code field and the duplicate guard | Set by Cmd09; cleared after write or START reset |
| Organizer / Vendor Codes | FK values resolved to APSUPP names | Typed or chosen via AP0002; validated at save |
| Audit Stamp | Create/update user id, date, time per record | Written on every save (user id = parameter, 0 from menu) |
| User Number (INNUMB) | Incoming parameter used for audit stamps | Fixed at startup (0 from the controller) |

---

## 12. Database Analysis

### 12.1 SGMEXB -- Examination Board Code Table

Opened UPDATE-enabled (UF, keyed). Read paths: CHAIN (load/save/delete), sequential
READ/READP (roll browse with SETLL/SETGT wrap). Write paths: WRITERSGMEXB (add),
UPDAT RSGMEXB (edit), DELET SGMEXB (delete). Fields used: SXMBRD, SXMDSC, SXORGC,
SXMGST, SXMVDR, SXBCID/SXBCDT/SXBCTI, SXBUID/SXBUDT/SXBUTI. File definition not staged:
full layout Unable to determine from source code.

### 12.2 APSUPP -- AP Supplier Master

Opened read-only (IF, keyed). Chained by organizer code and vendor code for names, and
again at save time for validity. Staged in _SUBPROGRAMS.

### 12.3 SCHUSR -- Staff/User File

Opened read-only (IF, keyed). Chained twice per ASSVAL (creator, updater) for names.
Staged in _SUBPROGRAMS.

### 12.4 MENUCTL -- System Control

Single control record for the header (CTLCTR) and footer (CTLSCR). Staged at
`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.5 Write Summary

| Operation | File | Trigger |
|---|---|---|
| WRITE | SGMEXB | Cmd07 save, code not found (add) |
| UPDATE | SGMEXB | Cmd07 save, code found (edit) |
| DELETE | SGMEXB | Cmd24 |

---

## 13. Data Flow

```
Menu (SXM500CL)
  |  RTVUSRPRF -> SGM580('SCH', user, 1, 'SXM500') -> CANCOD gate
  |  CALL SXM500 PARM(INNUMB = 0)
  v
SXM500 startup
  |-- read: MENUCTL (header/footer); call: DATE10 (screen date)
  v
SCRN1 header loop
  |-- Enter: CHAIN SGMEXB (ERR 01 blank / ERR 04 not-exist / found -> DESC)
  |-- Roll 88/89: READ/READP SGMEXB (wrap at file ends) -> EXMCDE + DESC
  |-- Cmd03: CALL SXM501 -> code -> ASSVAL -> SCRN2
  |-- Cmd05: CALL SBMPGM 'SXM503' (print)
  |-- Cmd09: add mode, clear fields -> SCRN2
  |-- Cmd07: ASSVAL -> SCRN2
  v
SCRN2 detail loop
  |-- Cmd02/Cmd03: CALL AP0002 (type '2') -> ORGNUM/COMVDR -> CHAIN APSUPP names
  |-- Cmd24: CHAIN SGMEXB -> DELET -> back
  |-- Cmd07 save:
  |     ORGNUM non-zero -> CHAIN APSUPP (ERR 05)
  |     COMVDR non-zero -> CHAIN APSUPP (ERR 06)
  |     CHAIN SGMEXB:
  |       found + add flag -> ERR 07
  |       found             -> UPDAT (update stamp: TIME, DAT507 date, INNUMB)
  |       not found         -> WRITE (create + update stamps); add mode off
  v
ASSVAL (load display)
  |-- CHAIN SGMEXB -> record fields + DAT507 (YMD->DMY) for CREDTE/UPDDTE
  |-- CHAIN APSUPP x2 -> ORGDSC/VDRDSC (ASNAME)
  |-- CHAIN SCHUSR x2 -> CRENAM/UPDNAM (SCHNAM)
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Header/Browse Screen

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1,18 | Centred system name (CTLCTR) | Output | System branding |
| 2,2 / 2,18 | 'SXM500-1' / "Maintain Examination Board Table" | Text | Screen identity |
| 1,65/71 | 'Date:' + SCDATE (yellow) | Output (DATE10) | Screen date |
| 2,65/71 | 'Time:' + TIME | Output | Current time |
| 9,12/31 | 'Exam Board Code..:' + EXMCDE | Input, 8 alpha, errors on 21 | Current board code |
| 9,40 | DESC | Output, 40 chars, blue | Description of the current code |
| 19,11 | ERROR (60 chars, red) | Output | Error line |
| 21,2 | CTLSCR footer | Output | Standard footer |
| 22,2 / 22,29 / 22,63 | 'Cmd 01 = Return' / 'Cmd 03 = Srch Exam Brd Code' / 'Cmd 09 = Add' | Text | Key help |
| 23,2 / 23,29 / 23,63 | 'Cmd 05 = Print' / 'Cmd 07 = Accept' (blink red) / 'Roll keys To Page' | Text | Key help |

### 14.2 SCRN2 -- Detail/Maintenance Screen

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 2,2 / 2,18 | 'SXM500-2' / title | Text | Screen identity |
| 5,28 | MISNUM (ND under 33) | Output, 6-digit | Never populated in staged source (flagged) |
| 4,7/28 | 'Exam Board Code....:' + EXMCDE | Input (protected unless add mode) | The record key |
| 6,7/28 | 'Description Text...:' + DESC | Input, 40 alpha, error 22 | Description |
| 8,7/28/35 | 'Exam Organizer Code:' + ORGNUM + ORGDSC | Input + output, error 23 | Organizer + supplier name |
| 10,7/28 | 'GST Registration #.:' + GSTREG | Input, 20 alpha | GST registration number |
| 12,7/28/35 | 'Commission Vendor..:' + COMVDR + VDRDSC | Input + output, error 24 | Vendor + supplier name |
| 14-15 | Creation By / Date / Time (CREID, CRENAM, CREDTE, CRETIM) | Output | Create audit |
| 17-18 | Updated By / Date / Time (UPDID, UPDNAM, UPDDTE, UPDTIM) | Output | Update audit |
| 20,11 | ERROR (60 chars, red) | Output | Error line |
| 21,2 | CTLSCR footer | Output | Standard footer |
| 22,2/29/59, 23,2/59 | Cmd 01 / Cmd 02 / Cmd 03 / Cmd 07 / Cmd 24 help | Text | Key help |

---

## 15. Reports

The module submits the print listing program SXM503 via SBMPGM on Cmd05 (content
Unable to determine from source code -- program not staged). The display files carry
the PRINT keyword for printer-file passthrough of the screen image, standard for this
family.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SXM500CL | Menu | Controller (SGM580 check + launch) | This module |
| SXM500 | SXM500CL | Main maintenance program | This module |
| SGM580 | SXM500CL | Security check | Available |
| SXM501 | SXM500 (Cmd03 header) | Board-code search popup | Not found |
| SXM503 | SXM500 via SBMPGM (Cmd05) | Print listing | Not found |
| SBMPGM | SXM500 | Batch-print submitter | Available (CTLSRC) |
| AP0002 | SXM500 (Cmd02/Cmd03 detail) | AP vendor search (type '2') | Not found (README: possibly MMSRC/CTLSRC) |
| DATE10 | SXM500 | Screen date with century | Available (CTLSRC) |
| DAT507 | SXM500 | Date conversion (YMD <-> DMY) | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SXM500FM | SCRN1 (header/browse), SCRN2 (detail/maintenance) | Code browse + validation; full-record maintenance |

---

## 17. Error Handling

Nine messages are defined; five are reachable: ERR 01/04 (header validation), ERR
05/06 (save-time organizer/vendor validity), ERR 07 (duplicate add). ERR 02/03 exist
only in a commented-out validation block; ERR 08/09 are never referenced. Indicators
21-24 highlight the offending fields and are cleared at each cycle start (MOVEA
'0000000' from indicator 21). File-level or message-queue errors would fall through to
operating system default handling: Unable to determine from source code (no monitoring
is coded) -- note that a failed WRITE/UPDATE/DELETE (e.g. duplicate-key on write, file
locked on delete) has no coded recovery.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 in the controller: group 'SCH', program 'SXM500', minimum level 1; cancel code must be 'OK' |
| Access level | User level against SXM500 within group 'SCH' |
| Write authority | SGMEXB opened update-enabled: any user passing the check can add/change/delete |
| Delete | Cmd24 deletes immediately with NO confirmation prompt (documented risk) |
| Audit | Stamps are written but the user id is the incoming parameter -- always 0 from the menu path |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SXM500CL]
    CLP --> SGM580[SGM580 security check]
    CLP --> MAIN[SXM500 main program]
    MAIN --> SXM501[SXM501 code search, not staged]
    MAIN --> SBMPGM[SBMPGM batch-print submitter]
    SBMPGM --> SXM503[SXM503 print listing, not staged]
    MAIN --> AP0002[AP0002 vendor search, not staged]
    MAIN --> DATE10[DATE10 screen date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN -->|read/write| SGMEXB[(SGMEXB board codes)]
    MAIN -->|read| REFS[(APSUPP, SCHUSR, MENUCTL)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | SXM500CL -> SXM500 | 1 |
| 2 | SXM501, AP0002, SBMPGM -> SXM503, DATE10, DAT507 | 2 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SXM500FM screen file] --> RPG[SXM500]
    CLP[SXM500CL] --> RPG
    CLP --> SGM580[SGM580]
    RPG --> SGMEXB[SGMEXB not staged, UPDATE]
    RPG --> REFSTAGED[APSUPP, SCHUSR, MENUCTL staged]
    RPG --> SXM501[SXM501 not staged]
    RPG --> AP0002[AP0002 not staged]
    RPG --> SBMPGM[SBMPGM available]
    SBMPGM --> SXM503[SXM503 not staged]
    RPG --> UTILS[DATE10, DAT507]
```

Dependencies not available in staging: SGMEXB file definition, SXM501, SXM503, AP0002
(marked Not found).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III; files and
  programs referenced by simple name without library qualification.
- **Screen processing:** classic work-station display file, EXFMT-driven loops on two
  screens; command-key blocks per screen (the same indicator letter means different
  things on SCRN1 vs SCRN2 -- Cmd03); device-level ROLLUP(88)/ROLLDOWN(89) for
  wrap-around browse.
- **Data access:** one update-enabled keyed file (SGMEXB) with chain/sequential reads
  and WRITE/UPDATE/DELETE; chains for all name resolutions.
- **Controller pattern:** CLP with the shared security check and a fixed parameter
  (user number 0).
- **Error model:** nine-message ERR table with field-highlight indicators 21-24;
  indicator 28 doubles as the add-mode flag.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including browse, search, add/edit/delete |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu through controller to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A.2 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Medium: two screens, one subroutine (ASSVAL), seven key blocks, and a security-check
  controller. The staged RPG is 359 lines.
- Control flow is tag/goto/indicator-block based (START, END, TAG02), typical of OPM
  RPG III.

### 23.2 Notable Patterns

- Dual-purpose Cmd03: board-code search on the header screen, vendor search on the
  detail screen.
- Indicator 28 as add-mode flag: drives field protection on SCRN2 and the duplicate
  guard on save.
- Wrap-around browse: both roll keys reposition the file when they hit an end (SETLL at
  blank / SETGT at *HIVAL).
- Stamped audit: create + update stamps written together on add; update-only on edit.

### 23.3 Missing Documentation

- SGMEXB file definition not staged; keys and layout inferred from usage only.
- SXM501, SXM503, AP0002 not staged; only their call interfaces are documented.

### 23.4 Commented-out / Removed Code

- **Commented-out validation block (lines 189-205):** the EXMCDE-blank (ERR 01),
  DESC-blank (ERR 02), and ORGNUM-zero (ERR 03) checks on the detail screen are
  commented out (column 7 = '-'). Description and organizer can therefore be saved
  blank/zero.
- **Unreferenced messages:** ERR 08 ("Miscellaneous Header must be updated first !")
  and ERR 09 ("Code Keyed in is not valid !") appear only in the ERR table.
- **MISNUM residue:** the detail screen displays MISNUM (row 5, col 28, NOT-displayed
  under indicator 33) but the staged source never moves a value into it -- consistent
  with a removed miscellaneous-header check (cf. ERR 08).
- **Duplicate controller declarations:** SXM500CL.CLP line 4 declares &FLAG and line 5
  redeclares &INCNTR-style leftovers (&FLAG, &INCNTR, &NAME, &CMD) that are never used.
- **Sequence-area residue:** header lines carry stray characters in columns 1-5; in OPM
  fixed-format RPG these areas are ignored unless column 7 holds a star/dash.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SGMEXB | Read + Write + Update + Delete (UF, keyed) | Not found | Central entity; definition not staged |
| APSUPP | Read (IF, chain) | Available | Staged in _SUBPROGRAMS\APSUPP.pf |
| SCHUSR | Read (IF, chain x2) | Available | Staged in _SUBPROGRAMS\SCHUSR.pf |
| MENUCTL | Read (IF, chain) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM500CL | Controller | This module |
| SXM500 | Main program | This module |
| SGM580 | Security check (controller) | Available |
| SXM501 | Board-code search popup | Not found |
| SXM503 | Print listing (via SBMPGM) | Not found |
| SBMPGM | Batch-print submitter | Available (CTLSRC) |
| AP0002 | AP vendor search popup | Not found (README: possibly MMSRC/CTLSRC -- check at runtime) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM500FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none opened by SXM500; printing is delegated to SXM503 via SBMPGM) | -- |

### A.5 Summary

4 database files (3 available: APSUPP, SCHUSR, MENUCTL; 1 not found: SGMEXB). 9 live
programs in the call map (5 available: SXM500CL/SXM500 module-internal plus SGM580,
SBMPGM, DATE10, DAT507; 3 not found: SXM501, SXM503, AP0002). 1 display file (staged).
No printer files opened directly.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM500CL.CLP | 31 | 01_SOURCE_FILE\SXM500_Exam_Board_Code_Maintenance\SXM500CL.CLP |
| SXM500.RPG | 359 | 01_SOURCE_FILE\SXM500_Exam_Board_Code_Maintenance\SXM500.RPG |
| SXM500FM.DSPF | 162 | 01_SOURCE_FILE\SXM500_Exam_Board_Code_Maintenance\SXM500FM.DSPF |
| APSUPP.pf / SCHUSR.pf / MENUCTL.pf (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\ |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S451_S500_DOC_BUILD_INSTRUCTIONS.md; module S No S454 |

---

## Appendix D: Program Call Matrix

### D.1 SXM500CL (2 called programs)

| CALL target | Purpose | Notes |
|---|---|---|
| SGM580 | Security check | PARM('SCH', &ASUSR, &MINLVL=1, &INNBR=0, &USRLVL, &PRGNM='SXM500', &CANCOD, &STRNUM, &SPELVL); gate on CANCOD='OK' |
| SXM500 | Main program | PARM(&INNBR = 0) |

### D.2 SXM500 (5 distinct called programs)

| CALL target | Purpose | Call sites (lines) | Where staged |
|---|---|---|---|
| DATE10 | Screen date with century | 33 | Available (CTLSRC) |
| DAT507 | Date conversions (save stamps; ASSVAL display) | 253, 274, 310, 320 | Available (CTLSRC) |
| SXM501 | Board-code search popup | 49 | Not found |
| SBMPGM | Batch-print submitter ('SXM503') | 64 | Available (CTLSRC) |
| AP0002 | AP vendor search (Cmd02/Cmd03 on detail) | 150, 169 | Not found |

### D.3 Summary Statistics

- Total CALL sites in SXM500: 5 distinct programs (DATE10 once; DAT507 four sites;
  SXM501 once; SBMPGM once; AP0002 twice).
- Total database files opened by SXM500: 4 (1 update-enabled: SGMEXB; 3 read-only).
- Total subroutines: 1 (ASSVAL).
- Error messages: 9 defined, 5 reachable (01, 04, 05, 06, 07).

---

*End of SXM500 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: SXM500CL.CLP, SXM500.RPG, SXM500FM.DSPF plus staged reference files in 01_SOURCE_FILE\_SUBPROGRAMS*
*Document standard: Business View v2 | December 2026*
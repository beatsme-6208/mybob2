# SXM504 -- Exam Master Maintenance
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

The Exam Master Maintenance module (SXM504, S No S455) is a two-screen maintenance
function over the Examination Master -- one record per exam: number, name, short code,
base, exam board, GL interface number, GST flag, and create/update audit trail. Writes
go to two update-enabled files: the master (via SGMEXML1's extended record format) and
the extension record (SGMEXE: status, GST flag, exam-period reference flag). SGMEXM
(read-only) supplies the next-number allocation source (highest existing + 1).

The controller (SXM504CL) runs the shared SGM580 security check (group 'SCH', program
'SXM504', minimum level 1) and calls SXM504 with a user-number parameter it always
passes as 0 -- so stored audit stamps carry user id 0 for menu-path changes.

The header screen (SCRN1, 'SXM504-1', "Maintain Examination Master") takes the
Examination Code (short name), validates on Enter (ERR 01 blank / ERR 12 not-exist),
browses with wrap-around roll keys, searches via SXM505 (a missing record triggers the
DEV500 prompt dialog), prints via SBMPGM/SXM506, and adds via Cmd09.

The detail screen (SCRN2, 'SXM504-2') maintains the full record with three reference
searches (base SGM510 -- returns the four-part base key; board SXM501; GL interface
SCH503 -- returns the Wave number) and the GST flag (Y/N, stored on the extension
record). Cmd07 saves: update for an existing code (master + extension GST flag), or
add for a new one (auto-number, master + extension written with status 'A', GST flag,
and period flag 'Y'). Validity checks: base in SGMBSE (ERR 08), board in SGMEXB
(ERR 09), GL number non-zero (ERR 07) and present in SCHGLR (ERR 10) with Wave = 2
(ERR 14), GST flag Y/N (ERR 15), duplicate guard in add mode (ERR 11). The delete
function was REMOVED on 30/07/2012.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM504CL.CLP | CL controller (SGM580 check + launch with user number 0) | 01_SOURCE_FILE\SXM504_Exam_Master_Maintenance\SXM504CL.CLP |
| SXM504.RPG | Main maintenance program (526 lines staged) | 01_SOURCE_FILE\SXM504_Exam_Master_Maintenance\SXM504.RPG |
| SXM504FM.DSPF | Display file (SCRN1, SCRN2) | 01_SOURCE_FILE\SXM504_Exam_Master_Maintenance\SXM504FM.DSPF |
| SGMBSE.pf / SCHUSR.pf / MENUCTL.pf / DEV500.rpg | Reference files | 01_SOURCE_FILE\_SUBPROGRAMS\ |

### 1.2 Scope

**In scope:** everything done by SXM504CL and SXM504 with the staged sources, including
security gating, browse/search/add/update, reference searches, number allocation, and
the audit stamp logic.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical/logical
file definitions of SGMEXML1, SGMEXE, SGMEXM, SGMEXB, SCHGLR, BLFLD; the behaviour of
the launched programs SXM505, SXM506, SGM510, SXM501, SCH503; and the handling inside
any caller.

---

## 2. Program Overview

### 2.1 SXM504CL -- CL Controller

The controller declares the security variables (&MINLVL = 1, &PRGNM = 'SXM504',
&ASUSR, &INNBR = 0, &USRLVL, &CANCOD, &STRNUM, &SPELVL) plus unused leftovers
(&FLAG, &INCNTR, &NAME, &CMD). It retrieves the user profile (RTVUSRPRF), calls SGM580
with group 'SCH', gates on &CANCOD = 'OK', and calls SXM504 PARM(&INNBR) -- always 0.

### 2.2 SXM504 -- Examination Master Maintenance

A fixed-format OPM RPG program (526 lines staged; header records "Examination Master
Maintenance", written by TEECH, modified 30/07/2012 "Remove DELETE function" and
05/12/2012 "Added GST flag", plus a 16-Mar-2016 modification adding SXMEXE field
SXAPRF). Main characteristics:

- Opens the work-station display file SXM504FM and nine database files: MENUCTL
  (input), SGMEXML1 (UPDATE-enabled, keyed -- extended record format for writes),
  SGMEXE (UPDATE-enabled, keyed), SGMEXM (input -- number allocation), SGMBSE
  (input), SGMEXB (input), SCHGLR (input), SCHUSR (input), BLFLD (opened, never used).
- Accepts one parameter: INNUMB (5-digit user number; 0 from the menu controller).
- Two screens: SCRN1 (header/browse: code + name + number, validation on Enter) and
  SCRN2 (detail/maintenance: full record + audit display + GST flag).
- Key blocks per the project convention: KA=Cmd01, KB=Cmd02 (base search), KC=Cmd03
  (code search on SCRN1 / board search on SCRN2), KD=Cmd04 (GL search), KE=Cmd05
  (print), KG=Cmd07 (accept/save), KI=Cmd09 (add); roll keys map to indicators 88
  (next) / 89 (previous) via device-level ROLLUP(88)/ROLLDOWN(89). The former Cmd24
  delete block (KY) is commented out.
- GETREC block: chains the returned code against the exam master; not found -> DEV500
  prompt dialog (cancel key -> header, other key -> retry loop).
- ASSVAL subroutine: loads the current record's fields, resolved names (SGMBSE, SGMEXB,
  SCHGLR, SCHUSR x2), converted dates (DAT507 YMD -> DMY), and the GST flag from the
  extension record (blank when absent). NOTE: the creator-ID display field is loaded
  from SXMCTI (creation TIME) instead of SXMCID -- source bug.
- Error message table: fifteen entries (01-15).

### 2.3 SXM504FM -- Display File

Two record formats:

- **SCRN1** (header/browse, KEEP): 'SXM504-1' + centred system name + title "Maintain
  Examination Master" + footer CTLSCR + date/time line. Fields: Examination Code input
  (short name), Exam Name output, Exam Number output. Hints: Cmd 01 Return, Cmd 03
  Search, Cmd 05 Print, Cmd 07 Accept, Cmd 09 Add, Roll keys To Page. ERROR (60 chars,
  red, row 19 col 11). Function keys: CF01, CF03, CF05, CF07, CF09.
- **SCRN2** (detail/maintenance, KEEP): 'SXM504-2' + same title/footer. Fields:
  Examination Code (protected unless add mode, indicator 33), Exam Name, Base Number +
  Base Name, Exam Board Code + Description, GL Interface Number + Description, GST
  flag (Y/N); audit block (creation and update id/name/date/time). Hints: Cmd 01
  Return, Cmd 02 Base, Cmd 03 Board, Cmd 04 GL, Cmd 07 Accept. NO delete key (delete
  removed 30/07/2012). ERROR (60 chars, red, row 20 col 11). Function keys: CF01,
  CF02, CF03, CF04, CF07. Device-level: ROLLUP(88), ROLLDOWN(89), CHGINPDFT,
  MSGLOC(24), PRINT.

---

## 3. Functional Specification

### 3.1 SXM504CL -- Security Check and Launch

RTVUSRPRF -> CALL SGM580 ('SCH', user, MINLVL 1, INNBR 0, USRLVL, 'SXM504', CANCOD,
STRNUM, SPELVL); gate on CANCOD = 'OK'; CALL SXM504 PARM(&INNBR = 0).

### 3.2 SXM504 -- Startup

1. SHRTNM cleared, add flag cleared, indicator 33 off.
2. Chain MENUCTL (header/footer text).
3. DATE10 -> SCDATE (screen date); TIME -> TTIME.
4. START loop: SETOF 33, add flag cleared, EXFMT SCRN1; indicators cleared; ERROR
   cleared.

### 3.3 SXM504 -- Header Screen (SCRN1) Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (KA) | Return | GOTO END -- program ends (LR). |
| Cmd03 (KC) | Code search | SHRTNM passed to SXM505. Blank return -> name/number cleared, START. Returned code -> GOTO GETREC (chain against master; found -> ASSVAL + detail; not found -> DEV500 prompt). |
| Cmd05 (KE) | Print listing | CALL SBMPGM PARM 'SXM506' PGMNAM; GOTO START. |
| Cmd09 (KI) | Add | ADDFLG = 'A'; SETON 33; clear all fields (code, name, base, board, GL, GST, audit fields); GOTO ADDREC -> TAG02 (detail screen). |
| Roll-Up (88) | Next record | SETOF 55; READ SGMEXML1; at end-of-file: reposition to first (wrap); move fields; GOTO START. |
| Roll-Down (89) | Previous record | SETOF 55; READP; before start-of-file: reposition to last (wrap); move fields; GOTO START. |
| Enter (no key) | Validate code | SHRTNM blank -> ERR 01, START. Chained: found -> EXAMNM/EXAMNO shown; not found -> ERR 12, number zeroed, START. |
| Cmd07 (KG) | Accept | ASSVAL; TAG02: EXFMT SCRN2. |

### 3.4 SXM504 -- GETREC (Search-Hit Load)

CHAIN SGMEXML1 by the returned code: found -> EXSR ASSVAL, GOTO TAG02 (detail). Not
found -> PGMNAM='SXM504', FILNAM='SGMEXM', WRNMSG=ERR 13 ("Determine who is using Exam
Code before pressing Cmd 05"), CALL DEV500; CMDKEY '1' (cancel/exit) -> GOTO START,
any other key -> loop back to the lookup. (Lines after the unconditional GOTO GETREC
in the Cmd03 block are unreachable -- technical observation.)

### 3.5 SXM504 -- Detail Screen (SCRN2) Key Routing

| Key | Function | Behaviour |
|---|---|---|
| Cmd01 (KA) | Back | GOTO START (header screen). |
| Cmd02 (KB) | Search base | CALL SGM510 with five parameters (returns base number, sub-base, category, sub-category, short name); returned number fills BSENUM; base name resolves from SGMBSE. |
| Cmd03 (KC) | Search board | CALL SXM501 PARM INCDE; returned code fills EXMBRD; BRDDSC resolves from SGMEXB. Blank return leaves the field unchanged (clear commented out). |
| Cmd04 (KD) | Search GL | CALL SCH503 PARM GLNUM + XGLBCH (Wave#); returned GL number fills GLNUM; GLDSC resolves from SCHGLR. |
| Cmd24 | (removed) | The delete key block is commented out (delete removed 30/07/2012); no delete key on the screen. |
| Save checks (Cmd07) | Validity | See section 6.2. |
| Cmd07 (KG) | Save | CHAIN SGMEXML1: FOUND -> add flag: ERR 11; else UPDATE master + UPDAT extension GST flag when extension exists. NOT FOUND -> number allocation (add mode only), WRITERSGMEXM + WRITERSGMEXE (status 'A', GST flag, period flag 'Y'); clear add flag. GOTO START. |

### 3.6 SXM504 -- ASSVAL (Load Record into Display)

CHAIN SGMEXML1 by SHRTNM: found -> name/number/base/board/GL/audit fields; creation
date SXMCDT converted YMD -> DMY (DAT507) -> CREDTE; update date SXMUDT converted ->
UPDDTE. Then: BSECDE CHAIN SGMBSE -> BSENAM = SGBBSD (blank on miss); EXMBRD CHAIN
SGMEXB -> BRDDSC = SXMDSC (blank on miss); GLNUM CHAIN SCHGLR -> GLDSC = SGLDSC (blank
on miss); SXMCID CHAIN SCHUSR -> CRENAM = SCHNAM (blank on miss); SXMUID CHAIN SCHUSR
-> UPDNAM = SCHNAM (blank on miss). GSTFLG cleared; EXAMNO CHAIN SGMEXE: found ->
GSTFLG = SXAGST. (Creator-ID display field loaded from SXMCTI -- source bug, noted.)

---

## 4. Logical Application Structure

```
SXM504CL (CL controller -- SGM580 security check)
 |-- CALL SXM504 PARM(INNUMB = 0)
 |-- SXM504 internals
      |-- Startup: MENUCTL, DATE10, TIME
      |-- SCRN1 (header/browse)
      |    |-- KA  Cmd01 -> end
      |    |-- KC  Cmd03 -> CALL SXM505 search -> GETREC -> DEV500 prompt on miss
      |    |-- KE  Cmd05 -> CALL SBMPGM 'SXM506' (print listing)
      |    |-- KI  Cmd09 -> add mode, clear fields -> SCRN2
      |    |-- 88/89  Roll-Up/Down -> READ/READP SGMEXML1 (wrap-around)
      |    |-- Enter   validate code (ERR 01 / ERR 12)
      |    |-- KG  Cmd07 -> ASSVAL -> SCRN2
      |-- SCRN2 (detail/maintenance)
      |    |-- KA  Cmd01 -> back to SCRN1
      |    |-- KB/KC/KD  Cmd02/Cmd03/Cmd04 -> SGM510 / SXM501 / SCH503 searches
      |    |-- KG  Cmd07 -> validity checks -> found+add -> ERR 11;
      |    |         found -> UPDATE master + extension GST; not found ->
      |    |         number allocation + WRITE master + WRITE extension
      |-- ASSVAL   load record + SGMBSE/SGMEXB/SCHGLR names + SCHUSR names + DAT507 dates
      |-- Files
      |    |-- SGMEXML1 Exam master (UF: READ/WRITE/UPDATE)
      |    |-- SGMEXE   Exam extension (UF: status/GST/period flag)
      |    |-- SGMEXM   Exam master read copy (number allocation)
      |    |-- SGMBSE   Base master (chain; name + validity)
      |    |-- SGMEXB   Exam board table (chain; name + validity)
      |    |-- SCHGLR   GL interface register (chain; name + wave check)
      |    |-- SCHUSR   Staff/user names (chain x2)
      |    |-- MENUCTL  System control (header/footer)
      |    |-- BLFLD    opened, never used
      |-- Utilities
           |-- DATE10  Screen date with century
           |-- DAT507  Date conversion (YMD <-> DMY)
           |-- DEV500  Prompt dialog (search-hit-not-found)
           |-- SBMPGM  Batch-print submitter (for SXM506)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The controller runs the SGM580 security check, then calls SXM504 with user number 0.
2. The header screen browses/searches exam codes; Enter validates; Cmd07 or a search
   hit opens the detail screen; a search hit not in the master triggers the DEV500
   prompt (cancel -> header, other key -> retry).
3. The detail screen maintains the full record; Cmd07 saves (add with auto-number, or
   update); Cmd01 returns. There is no delete.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu via SXM504CL] --> B[SGM580 security check group SCH]
    B -- cancel code not OK --> Z[Controller ends, program not called]
    B -- OK --> C[SXM504: header screen SCRN1, INNUMB = 0]
    C --> D{User action on SCRN1}
    D -- Cmd01 --> H[Program ends]
    D -- Cmd03 --> E[Search popup SXM505]
    E -- blank return --> C
    E -- code returned --> F{Code in exam master?}
    F -- yes --> L[Load record, open detail SCRN2]
    F -- no --> P[DEV500 prompt dialog]
    P -- cancel key --> C
    P -- any other key --> F
    D -- Cmd05 --> PR[SBMPGM submits print program SXM506] --> C
    D -- Cmd09 --> N[Add mode: clear fields, open detail SCRN2]
    D -- Roll Up / Roll Down --> R[Next / previous code with wrap-around] --> C
    D -- Enter --> V{Code valid?}
    V -- blank --> C2[Error: code must not be blank] --> C
    V -- not found --> C3[Error: code is not exist] --> C
    V -- found --> C4[Show name and number] --> C
    D -- Cmd07 --> L
    L --> G{User action on SCRN2}
    G -- Cmd01 --> C
    G -- Cmd02 / Cmd03 / Cmd04 --> W[Reference searches: base SGM510, board SXM501, GL SCH503] --> G
    G -- Cmd07 --> S{Save checks}
    S -- base or board or GL invalid --> G
    S -- GL blank or wave not 2 or GST invalid --> G
    S -- code exists and add flag --> G2[Error: already exist, ADD not allowed] --> G
    S -- code exists, edit --> U[Update master and extension GST flag] --> C
    S -- code new, add mode --> AN[Assign number: highest plus 1, write master and extension] --> C
```

---

## 6. Decision Logic

### 6.1 Code Validation on the Header Screen

Blank code -> ERR 01. Non-blank chained: found -> name + number shown; not found ->
ERR 12, number zeroed. Both paths redisplay.

### 6.2 Save Decision (Cmd07 on Detail)

1. Base number non-zero must exist in SGMBSE on the 4-part key (ERR 08).
2. Board code non-blank must exist in SGMEXB (ERR 09).
3. GL number must not be zero (ERR 07); non-zero must exist in SCHGLR (ERR 10) with
   Wave/batch = 2 (ERR 14).
4. GST flag must be 'Y' or 'N' (ERR 15).
5. CHAIN SGMEXML1: found + add flag -> ERR 11 (no write). Found -> UPDATE master +
   UPDAT extension GST flag when the extension exists. Not found -> add-mode number
   allocation (SETGT *HIVAL SGMEXM + READP + 1; 1 when empty), WRITE master, WRITE
   extension (status 'A', GST flag, period flag 'Y'), clear add flag.

### 6.3 Add Mode (Indicator 33)

Set by Cmd09; cleared at START cycle and after a successful write. While on, the
detail screen's code field is unprotected (editable). Note: the not-found write branch
executes even without the add flag in the staged source (number assignment only
happens in add mode) -- documented risk.

### 6.4 Roll Wrap-Around

Roll-Up at end-of-file wraps to the first record; Roll-Down before start-of-file wraps
to the last record.

### 6.5 Search-Miss Prompt (DEV500)

Search hit not in master -> DEV500 with ERR 13 text; cancel key -> header; any other
key -> retry the lookup (loop).

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Header browse | SCRN1 shows code + name + number | Program start; after every save/return | Any key/Enter |
| Detail edit | SCRN2 shows the full record | Cmd07 from header; Cmd03 search hit; Cmd09 (add) | Cmd01 (back); Cmd07 (save) |
| Add mode | Add flag 'A', indicator 33 on, fields cleared | Cmd09 | Successful write; START cycle reset |
| DEV500 prompt | Search miss, user prompted | Search hit not in master | Cancel key (-> header); other key (-> retry) |
| Error shown | ERR text on the red line, field-highlight indicators | Validation failure | Next cycle start |
| Program ended | -- | Cmd01 on header | -- |

---

## 8. Business Rules

Full rule set (also in the Business Rules Wiki).

### BR-001: The Controller Enforces a Security Check Before Launch

SGM580 check (group 'SCH', PRGNM 'SXM504', MINLVL 1); CANCOD gate; then CALL SXM504
PARM(&INNBR = 0).

Source: SXM504CL.CLP lines 20-29.

### BR-002: The Header Screen Validates and Browses by Examination Code

Enter validates (ERR 01 blank / ERR 12 not-exist, number zeroed); roll keys step with
wrap-around.

Source: SXM504.RPG lines 123-169; DSPF lines 9-10.

### BR-003: Cmd03 Searches via SXM505; a Missing Record Triggers the DEV500 Prompt

CALL SXM505; blank -> clear + redisplay; returned code -> GETREC: found -> ASSVAL +
detail; not found -> DEV500 prompt with ERR 13 (cancel -> header, other key -> retry).

Source: SXM504.RPG lines 69-86, 173-193.

### BR-004: Cmd05 Submits the Print Listing

CALL SBMPGM with program name 'SXM506'. What it prints: Unable to determine from
source code (not staged).

Source: SXM504.RPG lines 90-94.

### BR-005: Cmd09 Opens the Detail Screen in Add Mode

ADDFLG = 'A', indicator 33 on, all fields cleared.

Source: SXM504.RPG lines 97-121; DSPF SCRN2 code-field protection.

### BR-006: Cmd07 Saves -- Update, Add with Auto-Number, or Duplicate-Error

Validity checks (ERR 08/09/07/10/14/15) then: found + add flag -> ERR 11; found ->
UPDATE master + extension GST; not found -> number allocation + WRITE master +
extension (status 'A', GST flag, period flag 'Y').

Source: SXM504.RPG lines 288-443.

### BR-007: The Three Reference Searches on the Detail Screen

Cmd02 base (SGM510, 4-part key), Cmd03 board (SXM501), Cmd04 GL (SCH503, returns
Wave#); names resolve from SGMBSE/SGMEXB/SCHGLR.

Source: SXM504.RPG lines 216-263.

### BR-008: The GST Flag Lives on the Extension Record

GST flag (Y/N, added 05/12/2012) stored on SGMEXE (SXAGST); loaded from the extension
(blank when absent); add writes the extension; edit updates the flag when the
extension exists. The 16-Mar-2016 modification also writes the exam-period reference
flag 'Y' on add.

Source: SXM504.RPG lines 396-400, 431-435, 504-506.

### BR-009: The Delete Function Was Removed

Header note 30/07/2012 "Remove DELETE function"; Cmd24 block commented out; no delete
key on the detail screen.

Source: SXM504.RPG header lines 7-10, lines 266-272; DSPF SCRN2 key list.

### BR-010: Audit User Ids Come from the Incoming Parameter -- Always 0 from the Menu

INNUMB stamps SXMCID/SXMUID; the controller passes 0; names resolve from SCHUSR (blank
for id 0).

Source: SXM504.RPG lines 42-43, 393, 425, 428, 496-502; SXM504CL.CLP lines 8, 29.

---

## 9. User Stories

Full stories (also in the User Stories document).

### US-001 | Reach Exam Master Maintenance Under Security Control

P0 | High. SGM580 gate; menu path passes user number 0 (audit gap). BR-001, BR-010.

### US-002 | Browse and Search Exam Codes

P0 | High (browse), Medium (search popup not staged). Roll keys with wrap-around;
Enter validates; search miss triggers the DEV500 prompt. BR-002, BR-003.

### US-003 | Add a New Exam Code

P0 | High. Cmd09 -> add mode -> Cmd07 writes with auto-number and a new extension
record (status 'A', GST flag, period flag 'Y'); duplicate guard ERR 11; blank-field
checks removed (risk). BR-005, BR-006, BR-008.

### US-004 | Maintain an Existing Exam Code

P0 | High. Full record + audit display; three reference searches (base/board/GL);
Cmd07 updates master + extension GST flag; code field protected outside add mode; no
delete (removed 30/07/2012). BR-006, BR-007, BR-008, BR-009.

### US-005 | Print the Exam Listing

P2 | Medium (SXM506 not staged). Cmd05 submits via SBMPGM. BR-004.

### US-006 | Exit the Module

P1 | High. Cmd01 on header ends; Cmd01 on detail returns. BR-001.

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Master Maintenance (SXM504CL / SXM504)
> **Physical Files:** SGMEXML1, SGMEXE, SGMEXM, SGMBSE, SGMEXB, SCHGLR, SCHUSR, MENUCTL, BLFLD

### 9A.1 Entity Overview

The module accesses nine database files. The central entities are the **Examination
Master** (written via SGMEXML1's extended record format) and the **Exam Extension**
(SGMEXE). SGMEXM (read-only) supplies the highest-number allocation source. The rest
are read-only references; BLFLD is opened but never referenced.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Master (write target) | SGMEXML1 | SCSRC | Exam number / short name | Central -- READ, WRITE (add), UPDATE (edit) via extended record format |
| Exam Extension | SGMEXE | SCSRC | Exam number | Status, GST flag, exam-period reference flag -- READ, WRITE, UPDATE |
| Examination Master (number source) | SGMEXM | SCSRC | Exam number | Read-only; SETGT *HIVAL + READP for next-number allocation |
| Base Master | SGMBSE | -- (staged in _SUBPROGRAMS) | 4-part base key | Base name resolution + save validity |
| Exam Board Table | SGMEXB | SCSRC | Board code | Board description resolution + save validity |
| GL Interface Register | SCHGLR | SCSRC | GL number | GL description + Wave/batch check (must be 2) |
| Staff/User File | SCHUSR | -- (staged in _SUBPROGRAMS) | User id | Audit-trail name display |
| System Control | MENUCTL | CTLSRC | (chain on key) | Screen header and footer text |
| (unnamed reference) | BLFLD | -- | -- | Opened in F-specs but never referenced (residue) |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamName
        string ExamCode
        numeric BaseNumber FK
        string BoardCode FK
        numeric GlInterfaceNumber FK
        numeric CreateUserId
        numeric CreateDate
        numeric CreateTime
        numeric UpdateUserId
        numeric UpdateDate
        numeric UpdateTime
    }
    EXAM_EXTENSION {
        numeric ExamNumber PK
        string Status
        string GstFlag
        string PeriodRefFlag
    }
    BASE_MASTER {
        numeric BaseNumber PK
        numeric SubBase
        string Category
        string SubCategory
        string BaseName
    }
    EXAM_BOARD {
        string BoardCode PK
        string BoardDescription
    }
    GL_INTERFACE {
        numeric GlNumber PK
        string GlDescription
        numeric WaveNumber
    }
    STAFF_USER {
        string UserId PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_MASTER ||--|| EXAM_EXTENSION : "extension record"
    BASE_MASTER ||--o{ EXAM_MASTER : "base name"
    EXAM_BOARD ||--o{ EXAM_MASTER : "board name"
    GL_INTERFACE ||--o{ EXAM_MASTER : "GL name and wave"
    STAFF_USER ||--o{ EXAM_MASTER : "audit names"
    SYSTEM_CONTROL ||--o{ EXAM_MASTER : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Examination Master (SGMEXML1 / SGMEXM)

One record per exam; SGMEXML1 opened UPDATE-enabled (extended record format), SGMEXM
read-only (number allocation). Gap: file sources not staged; fields provable from
SXM504.RPG usage and the display file only. Full layout: Unable to determine from
source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric 4 | PK (inferred) | Auto-assigned on add (highest + 1) |
| Exam Name | SXMNAM | Character 40 | -- | Full exam name |
| Exam Code (short name) | SXMSNM | Character 8 | Alt key (inferred) | On-screen key; add-mode editable |
| Base Number | SGBNUM | Numeric 4 | FK (inferred) | -> Base Master; 4-part key validation at save |
| Exam Board Code | SXMBRD | Character 4 | FK (inferred) | -> Exam Board; validated at save when non-blank |
| GL Interface Number | SGLNUM | Numeric 6 | FK (inferred) | -> GL Interface Register; Wave = 2 required |
| Create User Id | SXMCID | Numeric 5 | -- | = INNUMB (0 from menu) |
| Create Date / Time | SXMCDT / SXMCTI | Numeric 8 / 6 | -- | YMD; HHMMSS. Detail screen's creator-ID display loaded from SXMCTI (source bug) |
| Update User Id | SXMUID | Numeric 5 | -- | = INNUMB (0 from menu) |
| Update Date / Time | SXMUDT / SXMUTI | Numeric 8 / 6 | -- | YMD; HHMMSS |

#### 9A.3.2 Exam Extension (SGMEXE)

One extension record per exam; UPDATE-enabled. Gap: file source not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXANUM | Numeric 4 | PK (inferred) | = master exam number |
| Status | SXASTS | Character 1 | -- | 'A' written on add |
| GST Flag | SXAGST | Character 1 | -- | 'Y'/'N' (05/12/2012 addition) |
| Exam-Period Reference Flag | SXAPRF | Character 1 | -- | 'Y' written on add (16-Mar-2016 addition) |

#### 9A.3.3 Base Master (SGMBSE)

Course-structure base register, 4-part key; supplies the base name (SGBBSD). Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SGMBSE.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Base Number | (key part 1) | Numeric 4 | PK part | With parts 2-4 forms the 4-part key |
| Sub-Base | (key part 2) | -- | PK part | Returned by SGM510 |
| Category | (key part 3) | -- | PK part | Returned by SGM510 |
| Sub-Category | (key part 4) | -- | PK part | Returned by SGM510 |
| Base Name | SGBBSD | Character 40 | -- | Name display; blank on miss |

#### 9A.3.4 Exam Board Table (SGMEXB)

Board register (sibling module SXM500). Definition not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Board Code | (chain key) | Character 4 | PK (inferred) | = SXMBRD |
| Board Description | SXMDSC | Character 40 | -- | Name display; blank on miss |

#### 9A.3.5 GL Interface Register (SCHGLR)

GL interface register. Definition not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| GL Number | (chain key) | Numeric 6 | PK (inferred) | = SGLNUM |
| GL Description | SGLDSC | Character 40 | -- | Name display; blank on miss |
| Wave/Batch Number | SGLBCH | Numeric 2 | -- | Must equal 2 at save (ERR 14) |

#### 9A.3.6 Staff/User File (SCHUSR)

Audit name display. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | (chain key) | Numeric 5 | PK (inferred) | = SXMCID / SXMUID |
| User Name | SCHNAM | Character 40 | -- | Creator/updater name; blank on miss |

#### 9A.3.7 System Control (MENUCTL)

Screen header/footer source. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer row |

#### 9A.3.8 BLFLD (unused)

Opened in the F-specs, never referenced. Unable to determine from source code what it
was intended for (residue of a removed feature).

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Description |
|---|---|---|---|---|---|
| R-001 | Examination Master | Exam Extension | SGMEXML1 -> SGMEXE | One-to-one | Add writes both; edit updates extension GST flag when it exists; load reads GST flag (blank when absent). |
| R-002 | Examination Master | Base Master | SGMEXML1 -> SGMBSE | Many-to-one | Base name + 4-part-key validity (ERR 08). |
| R-003 | Examination Master | Exam Board Table | SGMEXML1 -> SGMEXB | Many-to-one | Board description + validity (ERR 09). |
| R-004 | Examination Master | GL Interface Register | SGMEXML1 -> SCHGLR | Many-to-one | GL description + Wave = 2 check (ERR 10/14). |
| R-005 | Examination Master | Staff/User File | SGMEXML1 -> SCHUSR | Many-to-one (x2), best effort | Audit display names; blanks on miss. |
| R-006 | Examination Master | System Control | SGMEXML1 -> MENUCTL | n/a (screen header) | Header/footer at startup. |
| R-007 | Examination Master | Examination Master (read copy) | SGMEXML1 <- SGMEXM | Self (number allocation) | Highest-number allocation reads SGMEXM at its high value. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Update-enabled files | SGMEXML1 (extended record format) + SGMEXE: WRITE (add), UPDATE (edit). No DELETE. |
| Number allocation | SETGT SGMEXM *HIVAL + READP + 1; 1 when empty. |
| Chain indicator convention | OPM RPG III: indicator ON = NOT found (N branches are found). |
| Add-mode indicator | 33 = add mode; guards duplicates via ERR 11; resets after write. |
| Wrap-around browse | Roll keys wrap at both file ends. |
| Four-part base key | Base validity uses base number + sub-base + category + sub-category. |
| Wave 2 constraint | GL record's Wave/batch must equal 2 (hard rule). |
| GST flag placement | On the extension record (SXAGST), not the master. |
| Creator-ID display bug | Display loads SXMCTI (time) into the creator-ID field. |
| DEV500 retry loop | Search miss: cancel -> header, other key -> retry. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|---|
| ERR-01 | SCRN1 | Examination Code | Not blank on Enter | "Examination Code must not be blank !" |
| ERR-12 | SCRN1 | Examination Code | Exists on Enter | "Examination Code is not exist, please check !"; number zeroed |
| ERR-13 | (prompt) | Search hit missing | DEV500 prompt dialog | "Determine who is using Exam Code before pressing Cmd 05"; cancel -> header, other key -> retry |
| ERR-08 | SCRN2 | Base Number | Exists in SGMBSE (4-part key) at save (non-zero) | "Base Number is not exist, please check !"; name blanked |
| ERR-09 | SCRN2 | Exam Board Code | Exists in SGMEXB at save (non-blank) | "Exam Board Code is not exist, please check !"; description blanked |
| ERR-07 | SCRN2 | GL Interface Number | Not zero at save | "GL Interface Number must not be blank !" |
| ERR-10 | SCRN2 | GL Interface Number | Exists in SCHGLR at save | "GL Interface Number is not exist, please check !" |
| ERR-14 | SCRN2 | GL Wave/Batch | Found GL record must have Wave/batch = 2 | "Interface# is not valid.Pls select interface# with Wave# 2."; description blanked |
| ERR-15 | SCRN2 | GST Flag | Must be 'Y' or 'N' at save | "GST flag must be 'Y=withGST or N=withNoGST' !" |
| ERR-11 | SCRN2 | Examination Code | Not already present in ADD mode | "Exam Code is already exist, <ADD> is not allowed !" |

Commented out (not raised): ERR-02 "Examination Name must not be blank !", ERR-04 "Base
Number must not be blank !", ERR-05 "Examination Board Code must not be blank !". Never
referenced: ERR-03 "Exam Short Name must not blank !", ERR-06 "Exam Grade Code must not
be blank !".

---

## 11. Business Objects

| Business Object | Description | Lifetime in this module |
|---|---|---|
| Examination Code (SHRTNM) | The current record's on-screen key | Edited on header; protected on detail outside add mode |
| Add Flag (ADDFLG / indicator 33) | Marks add mode; enables the code field and the duplicate guard | Set by Cmd09; cleared after write or START reset |
| Exam Number (EXAMNO / SXMNUM) | Auto-assigned number (highest + 1) | Allocated on add; read-only thereafter |
| Base / Board / GL References | FK values resolved to names | Typed or chosen via SGM510/SXM501/SCH503; validated at save |
| GST Flag | Y = with GST, N = without; on the extension record | Read on load; written on add; updated on edit |
| Audit Stamp | Create/update user id, date, time per record | Written on every save (user id = parameter, 0 from menu) |
| User Number (INNUMB) | Incoming parameter used for audit stamps | Fixed at startup (0 from the controller) |

---

## 12. Database Analysis

### 12.1 SGMEXML1 -- Examination Master (write target)

Opened UPDATE-enabled (keyed; extended record format declared in the F-specs). Read
paths: CHAIN (load/save), sequential READ/READP (roll browse with wrap). Write paths:
WRITERSGMEXM-format write (add, extended format), UPDATE (edit). Fields used: SXMNUM,
SXMNAM, SXMSNM, SGBNUM, SXMBRD, SGLNUM, SXMCID/SXMCDT/SXMCTI, SXMUID/SXMUDT/SXMUTI.
File definition not staged: full layout Unable to determine from source code.

### 12.2 SGMEXE -- Exam Extension

Opened UPDATE-enabled (keyed on exam number). CHAIN on load (GST flag); CHAIN + UPDAT
on edit (GST flag when the extension exists); WRITERSGMEXE on add (SXANUM, SXASTS =
'A', SXAGST = GST flag, SXAPRF = 'Y'). File definition not staged.

### 12.3 SGMEXM -- Examination Master (read copy, number allocation)

Opened read-only. Add-mode allocation: SETGT at *HIVAL, READP (95 = empty -> number 1;
else SXMNUM + 1). File definition not staged.

### 12.4 SGMBSE / SGMEXB / SCHGLR -- Reference Files

All read-only (IF, keyed, chained): SGMBSE base name (4-part key) + save validity;
SGMEXB board description + save validity; SCHGLR GL description + Wave = 2 check.
SGMBSE staged in _SUBPROGRAMS; SGMEXB/SCHGLR definitions not staged.

### 12.5 SCHUSR / MENUCTL -- Support Files

SCHUSR: chained twice per ASSVAL for audit names. MENUCTL: single control record for
header/footer. Both staged in _SUBPROGRAMS.

### 12.6 BLFLD -- Unused

Opened in the F-specs, never referenced in the staged code. Residue.

### 12.7 Write Summary

| Operation | File | Trigger |
|---|---|---|
| WRITE | SGMEXML1 (extended format) | Cmd07 save, code not found, add mode (number allocated) |
| WRITE | SGMEXE | Same save: new extension (status 'A', GST flag, period flag 'Y') |
| UPDATE | SGMEXML1 | Cmd07 save, code found (edit) |
| UPDATE | SGMEXE | Same save, when the extension exists (GST flag) |
| DELETE | (none) | Delete removed 30/07/2012 |

---

## 13. Data Flow

```
Menu (SXM504CL)
  |  RTVUSRPRF -> SGM580('SCH', user, 1, 'SXM504') -> CANCOD gate
  |  CALL SXM504 PARM(INNUMB = 0)
  v
SXM504 startup
  |-- read: MENUCTL (header/footer); call: DATE10 (screen date)
  v
SCRN1 header loop
  |-- Enter: CHAIN SGMEXML1 (ERR 01 blank / ERR 12 not-exist / found -> name + number)
  |-- Roll 88/89: READ/READP SGMEXML1 (wrap at file ends)
  |-- Cmd03: CALL SXM505 -> code -> GETREC: found -> ASSVAL -> SCRN2;
  |           not found -> CALL DEV500 (ERR 13) -> cancel -> START / retry
  |-- Cmd05: CALL SBMPGM 'SXM506' (print)
  |-- Cmd09: add mode, clear fields -> SCRN2
  |-- Cmd07: ASSVAL -> SCRN2
  v
SCRN2 detail loop
  |-- Cmd02: CALL SGM510 -> base number + 4-part key -> SGMBSE name
  |-- Cmd03: CALL SXM501 -> board code -> SGMEXB description
  |-- Cmd04: CALL SCH503 -> GL number + Wave# -> SCHGLR description
  |-- Cmd07 save:
  |     base non-zero -> CHAIN SGMBSE (ERR 08)
  |     board non-blank -> CHAIN SGMEXB (ERR 09)
  |     GL zero -> ERR 07; GL -> CHAIN SCHGLR (ERR 10); Wave <> 2 -> ERR 14
  |     GST not Y/N -> ERR 15
  |     CHAIN SGMEXML1:
  |       found + add flag -> ERR 11
  |       found             -> UPDATE master + UPDAT extension GST
  |       not found         -> number allocation (SGMEXM *HIVAL + 1),
  |                            WRITE master, WRITE extension ('A', GST, 'Y')
  v
ASSVAL (load display)
  |-- CHAIN SGMEXML1 -> record fields + DAT507 (YMD->DMY) for CREDTE/UPDDTE
  |-- CHAIN SGMBSE/SGMEXB/SCHGLR -> BSENAM/BRDDSC/GLDSC
  |-- CHAIN SCHUSR x2 -> CRENAM/UPDNAM (SCHNAM)
  |-- CHAIN SGMEXE -> GSTFLG (blank when absent)
```

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Header/Browse Screen

| Position | Item | Type | Business meaning |
|---|---|---|---|
| 1 | Centred system name (CTLCTR) | Output | System branding |
| 2 | 'SXM504-1' / "Maintain Examination Master" | Text | Screen identity |
| 1-2 | 'Date:' + SCDATE (yellow), 'Time:' + TIME | Output | Screen date/time |
| -- | Examination Code input (short name), error indicator 21 | Input, 8 alpha | Current exam code |
| -- | Exam Name output | Output, 40 chars | Full exam name |
| -- | Exam Number output | Output, numeric | Resolved exam number (zeroed on miss) |
| 19,11 | ERROR (60 chars, red) | Output | Error line |
| -- | CTLSCR footer | Output | Standard footer |
| -- | Cmd 01/03/05/07/09 + Roll keys hints | Text | Key help |

### 14.2 SCRN2 -- Detail/Maintenance Screen

| Item | Type | Business meaning |
|---|---|---|
| 'SXM504-2' + title/footer | Text | Screen identity |
| Examination Code | Input (protected unless add mode) | The record key |
| Exam Name | Input, 40 alpha | Full exam name |
| Base Number + Base Name | Input + output, error 24 | Base + resolved name |
| Exam Board Code + Description | Input + output, error 25 | Board + resolved description |
| GL Interface Number + Description | Input + output, error 26 | GL + resolved description |
| GST Flag | Input, error 27 | Y = with GST, N = without |
| Creation By / Date / Time | Output | Create audit (creator-ID display bug: loaded from time field) |
| Updated By / Date / Time | Output | Update audit |
| 20,11 | ERROR (60 chars, red) | Error line |
| Cmd 01/02/03/04/07 hints | Text | Key help (no delete key) |

---

## 15. Reports

The module submits the print listing program SXM506 via SBMPGM on Cmd05 (content
Unable to determine from source code -- program not staged). The display files carry
the PRINT keyword for printer-file passthrough of the screen image, standard for this
family.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Caller | Purpose | Availability |
|---|---|---|---|
| SXM504CL | Menu | Controller (SGM580 check + launch) | This module |
| SXM504 | SXM504CL | Main maintenance program | This module |
| SGM580 | SXM504CL | Security check | Available |
| SXM505 | SXM504 (Cmd03 header) | Exam search popup | Not found |
| SXM506 | SXM504 via SBMPGM (Cmd05) | Print listing | Not found |
| SBMPGM | SXM504 | Batch-print submitter | Available (CTLSRC) |
| SGM510 | SXM504 (Cmd02 detail) | Base search popup | Not found |
| SXM501 | SXM504 (Cmd03 detail) | Exam board search popup | Not found |
| SCH503 | SXM504 (Cmd04 detail) | GL interface search popup | Not found |
| DEV500 | SXM504 (search miss) | Prompt/dialog program | Available (CTLSRC; staged) |
| DATE10 | SXM504 | Screen date with century | Available (CTLSRC) |
| DAT507 | SXM504 | Date conversion (YMD <-> DMY) | Available (CTLSRC) |

### 16.2 Display Files

| Display File | Record Format(s) | Purpose |
|---|---|---|
| SXM504FM | SCRN1 (header/browse), SCRN2 (detail/maintenance) | Code browse + validation; full-record maintenance |

---

## 17. Error Handling

Fifteen messages are defined (ERR 01-15). Live-reachable: ERR 01/12 (header validation),
ERR 13 (DEV500 prompt text), ERR 07/08/09/10/14/15 (save-time validity), ERR 11
(duplicate add). ERR 02/04/05 exist only in a commented-out validation block; ERR 03/06
are never referenced. Field-highlight indicators 21-27 mark the offending field. File-
level or message-queue errors would fall through to operating system default handling:
Unable to determine from source code (no monitoring is coded) -- a failed WRITE/UPDATE
(e.g. duplicate-key on write, file locked) has no coded recovery.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 in the controller: group 'SCH', program 'SXM504', minimum level 1; cancel code must be 'OK' |
| Access level | User level against SXM504 within group 'SCH' |
| Write authority | SGMEXML1 and SGMEXE opened update-enabled: any user passing the check can add/change exam masters |
| Delete | None (removed 30/07/2012) |
| Audit | Stamps are written but the user id is the incoming parameter -- always 0 from the menu path |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[SXM504CL]
    CLP --> SGM580[SGM580 security check]
    CLP --> MAIN[SXM504 main program]
    MAIN --> SXM505[SXM505 exam search, not staged]
    MAIN --> DEV500[DEV500 prompt dialog]
    MAIN --> SBMPGM[SBMPGM batch-print submitter]
    SBMPGM --> SXM506[SXM506 print listing, not staged]
    MAIN --> SGM510[SGM510 base search, not staged]
    MAIN --> SXM501[SXM501 board search, not staged]
    MAIN --> SCH503[SCH503 GL search, not staged]
    MAIN --> DATE10[DATE10 screen date]
    MAIN --> DAT507[DAT507 date conversion]
    MAIN -->|read/write| FILES[(SGMEXML1, SGMEXE, SGMEXM)]
    MAIN -->|read| REFS[(SGMBSE, SGMEXB, SCHGLR, SCHUSR, MENUCTL, BLFLD)]
```

### Hierarchy Table

| Level | Component | Depth |
|---|---|---|
| 0 | Menu | 0 |
| 1 | SXM504CL -> SXM504 | 1 |
| 2 | SXM505, DEV500, SBMPGM -> SXM506, SGM510, SXM501, SCH503, DATE10, DAT507 | 2 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    DSPF[SXM504FM screen file] --> RPG[SXM504]
    CLP[SXM504CL] --> RPG
    CLP --> SGM580[SGM580]
    RPG --> WRITES[(SGMEXML1, SGMEXE not staged, UPDATE)]
    RPG --> READS[(SGMEXM, SGMBSE, SGMEXB, SCHGLR, SCHUSR, MENUCTL, BLFLD)]
    RPG --> SXM505[SXM505 not staged]
    RPG --> SGM510[SGM510 not staged]
    RPG --> SXM501[SXM501 not staged]
    RPG --> SCH503[SCH503 not staged]
    RPG --> DEV500[DEV500 available, staged]
    RPG --> SBMPGM[SBMPGM available]
    SBMPGM --> SXM506[SXM506 not staged]
    RPG --> UTILS[DATE10, DAT507]
```

Dependencies not available in staging: SGMEXML1/SGMEXE/SGMEXM/SGMEXB/SCHGLR file
definitions, SXM505, SXM506, SGM510, SXM501, SCH503, BLFLD (marked Not found).

---

## 21. Logical Architecture

- **Compilation model:** OPM (Open Production Library), fixed-format RPG III; files and
  programs referenced by simple name without library qualification.
- **Screen processing:** classic work-station display file, EXFMT-driven loops on two
  screens; command-key blocks per screen (Cmd03 means different things on SCRN1 vs
  SCRN2); device-level ROLLUP(88)/ROLLDOWN(89) for wrap-around browse.
- **Data access:** two update-enabled keyed files (SGMEXML1 extended format, SGMEXE)
  plus a read-only number-allocation source (SGMEXM); chains for all name resolutions.
- **Controller pattern:** CLP with the shared security check and a fixed parameter
  (user number 0).
- **Error model:** fifteen-message ERR table with field-highlight indicators 21-27;
  indicator 33 doubles as the add-mode flag; DEV500 provides the shared prompt dialog.

---

## 22. Diagram Index

| Figure | File | Section | Content |
|---|---|---|---|
| 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow including browse, search, prompt, add/update |
| 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependencies (programs, files, utilities) |
| 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Call hierarchy from menu through controller to leaf programs |
| 4 | diagrams/fig4_erd.jpg | 9A.2 | Entity relationship diagram (business terms) |

All diagrams are provided as Mermaid source in this document and in the companion
Business Rules Wiki / ERD documents; image rendering is to be done separately.

---

## 23. Technical Observations

### 23.1 Code Complexity

- Medium-high: two screens, one subroutine (ASSVAL), seven key blocks, a GETREC/DEV500
  prompt loop, and a security-check controller. The staged RPG is 526 lines.
- Control flow is tag/goto/indicator-block based (START, END, TAG02, ADDREC, GETREC).

### 23.2 Notable Patterns

- Dual-purpose Cmd03: exam-code search on the header screen, board search on the detail
  screen.
- Indicator 33 as add-mode flag: drives field protection on SCRN2 and the duplicate
  guard on save.
- Number allocation: read-only scan of SGMEXM at *HIVAL + 1 (1 when empty).
- Split storage: master record (SGMEXML1) vs extension record (SGMEXE) -- GST flag and
  period flag live on the extension.
- DEV500 retry loop: search miss prompts with ERR 13 text; cancel exits, other key
  retries.

### 23.3 Missing Documentation

- SGMEXML1/SGMEXE/SGMEXM/SGMEXB/SCHGLR/BLFLD file definitions not staged; keys and
  layouts inferred from usage only.
- SXM505, SXM506, SGM510, SXM501, SCH503 not staged; only their call interfaces are
  documented.

### 23.4 Commented-out / Removed / Buggy Code

- **Removed delete function (30/07/2012):** the Cmd24 (KY) block is commented out and
  the detail screen declares no delete key.
- **Commented-out validation block:** the ERR 02 (name blank), ERR 04 (base zero), and
  ERR 05 (board blank) checks are commented out; ERR 03/06 are never referenced.
- **Unreachable code:** lines after the unconditional GOTO GETREC in the Cmd03 block
  (clear-add-flag + ASSVAL) cannot execute in the staged source.
- **Creator-ID display bug:** ASSVAL loads the creation-TIME field (SXMCTI) into the
  detail screen's creation-by ID field instead of SXMCID; the creator NAME resolves
  correctly from SCHUSR via SXMCID.
- **Not-found write outside add mode:** the write branch executes even when the add
  flag is not set (number assignment only happens in add mode) -- reachable only via
  unusual paths since header validation gates the normal flow.
- **Unused BLFLD file:** opened in the F-specs, never referenced.
- **Unused controller declarations:** SXM504CL.CLP declares &FLAG, &INCNTR, &NAME, &CMD
  that are never used.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability | Notes |
|---|---|---|---|
| SGMEXML1 | Read + Write + Update (UF, keyed, extended format) | Not found | Exam master write target; definition not staged |
| SGMEXE | Read + Write + Update (UF, keyed) | Not found | Exam extension; definition not staged |
| SGMEXM | Read (chain, SETGT *HIVAL + READP) | Not found | Number allocation source; definition not staged |
| SGMBSE | Read (IF, chain, 4-part key) | Available | Staged in _SUBPROGRAMS\SGMBSE.pf |
| SGMEXB | Read (IF, chain) | Not found | Board table (sibling module SXM500); definition not staged |
| SCHGLR | Read (IF, chain) | Not found | GL interface register; definition not staged |
| SCHUSR | Read (IF, chain x2) | Available | Staged in _SUBPROGRAMS\SCHUSR.pf |
| MENUCTL | Read (IF, chain) | Available (CTLSRC) | Staged in _SUBPROGRAMS\MENUCTL.pf |
| BLFLD | Opened, never referenced | Not found | Residue |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SXM504CL | Controller | This module |
| SXM504 | Main program | This module |
| SGM580 | Security check (controller) | Available |
| SXM505 | Exam search popup | Not found |
| SXM506 | Print listing (via SBMPGM) | Not found |
| SBMPGM | Batch-print submitter | Available (CTLSRC) |
| SGM510 | Base search popup | Not found |
| SXM501 | Board search popup | Not found |
| SCH503 | GL interface search popup | Not found |
| DEV500 | Prompt/dialog program | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM504FM | Available (staged with the module) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none opened by SXM504; printing is delegated to SXM506 via SBMPGM) | -- |

### A.5 Summary

9 database files opened (4 available: SGMBSE, SCHUSR, MENUCTL -- CTLSRC -- plus DEV500
program staged separately; 5 not found: SGMEXML1, SGMEXE, SGMEXM, SGMEXB, SCHGLR,
BLFLD). 12 live programs in the call map (5 available: SXM504CL/SXM504 module-internal
plus SGM580, SBMPGM, DEV500, DATE10, DAT507; 5 not found: SXM505, SXM506, SGM510,
SXM501, SCH503). 1 display file (staged). No printer files opened directly.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines (staged) | Staged Path |
|---|---|---|
| SXM504CL.CLP | 31 | 01_SOURCE_FILE\SXM504_Exam_Master_Maintenance\SXM504CL.CLP |
| SXM504.RPG | 526 | 01_SOURCE_FILE\SXM504_Exam_Master_Maintenance\SXM504.RPG |
| SXM504FM.DSPF | 177 | 01_SOURCE_FILE\SXM504_Exam_Master_Maintenance\SXM504FM.DSPF |
| SGMBSE.pf / SCHUSR.pf / MENUCTL.pf / DEV500.rpg (reference) | staged | 01_SOURCE_FILE\_SUBPROGRAMS\ |

Full text of every file is in the staged source folder; line references in this document
point to the staged copies.

---

## Appendix C: Prompt Version History

| Version | Date | Basis |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document standard; staged-source-only build (BIBASSRC mirror); section plan per S451_S500_DOC_BUILD_INSTRUCTIONS.md; module S No S455 |

---

## Appendix D: Program Call Matrix

### D.1 SXM504CL (2 called programs)

| CALL target | Purpose | Notes |
|---|---|---|
| SGM580 | Security check | PARM('SCH', &ASUSR, &MINLVL=1, &INNBR=0, &USRLVL, &PRGNM='SXM504', &CANCOD, &STRNUM, &SPELVL); gate on CANCOD='OK' |
| SXM504 | Main program | PARM(&INNBR = 0) |

### D.2 SXM504 (7 distinct called programs)

| CALL target | Purpose | Call sites | Where staged |
|---|---|---|---|
| DATE10 | Screen date with century | startup | Available (CTLSRC) |
| DAT507 | Date conversions (save stamps; ASSVAL display) | save + ASSVAL blocks | Available (CTLSRC) |
| DEV500 | Prompt dialog (search miss) | GETREC block (~line 182) | Available (CTLSRC; staged) |
| SBMPGM | Batch-print submitter ('SXM506') | line 92 | Available (CTLSRC) |
| SXM505 | Exam search popup | Cmd03 header block | Not found |
| SGM510 | Base search popup | Cmd02 detail block (line 218) | Not found |
| SXM501 | Board search popup | Cmd03 detail block | Not found |
| SCH503 | GL interface search popup | Cmd04 detail block (line 256) | Not found |

### D.3 Summary Statistics

- Total CALL sites in SXM504: 8 distinct programs (SXM505, SXM506 via SBMPGM, SGM510,
  SXM501, SCH503, DEV500, DATE10, DAT507).
- Total database files opened by SXM504: 9 (2 update-enabled: SGMEXML1, SGMEXE; 7
  read-only/opened).
- Total subroutines: 1 (ASSVAL).
- Error messages: 15 defined, 10 reachable (01, 07, 08, 09, 10, 11, 12, 13, 14, 15).

---

*End of SXM504 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source: SXM504CL.CLP, SXM504.RPG, SXM504FM.DSPF plus staged reference files in 01_SOURCE_FILE\_SUBPROGRAMS*
*Document standard: Business View v2 | December 2026*
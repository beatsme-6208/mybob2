# Exam Payment Set Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Payment Set Enquiry module (SXM686) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is a search/browse popup over the Examination Payment Set records
("Search For Exam Payment Set Rec" on screen). It lists, for an exam grade starting point
entered by the user, every payment set record whose exam type is 32, showing the exam
grade, its description, the linked bundle ("other") grade and its description, and the
payment set's type, option (O/M), and status.

The module has two operating modes, controlled by the flag parameter the caller passes:
'I' (Enquiry) runs browse-only -- the Sel column is protected and nothing is returned;
'M' enables selection -- marking a row with 'X' and pressing Enter returns both the exam
grade number and the linked bundle grade number to the caller through the parameters.
When launched from the menu (via the CL controller), the module always runs in enquiry
mode.

**DDS screen references:** SCRN1 (control record with the "Start From Exam Grade" field),
SCRN2 (subfile detail rows), SCRN3 (overlay: footer, command-key labels) -- confirmed
from local read of
01_SOURCE_FILE\SXM686_Exam_Payment_Set_Enquiry\SXM686FM.DSPF.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Exam Payment Set Enquiry module lists the examination payment set records for exam
type 32. The screen shows, for the starting exam grade code entered (or the beginning of
the grade master): the exam grade code, the exam grade description, the linked bundle
grade code, the bundle grade description, the payment set type, the option (O/M), and the
status.

The module has two operating modes, controlled by the flag parameter the caller passes:

- **Enquiry mode ('I', the menu path):** the controller SXM686CL always passes 'I'. The
  Sel column is protected -- the user can only look, not select.
- **Selection mode ('M'):** when a caller passes 'M', the Sel column becomes active.
  Marking a row 'X' and pressing Enter returns the exam grade number AND the linked
  bundle grade number to the caller through the parameters.

There is no field validation and no error-message table in this module: it is a pure
lookup screen. The listing reads the grade master forward from the positioning point and,
for each grade, reads that grade's payment set records (exam type 32) -- with no page cap
in the load loop; the on-screen subfile displays 14 rows per page and the Roll-Up key
pages forward. Changing the starting grade (or any field) and pressing Enter reloads the
listing.

| Property | Value |
|---|---|
| Module Name | Exam Payment Set Enquiry |
| Primary Program | SXM686 |
| Controller | SXM686CL |
| Screen File | SXM686FM (record formats SCRN1, SCRN2, SCRN3) |
| Primary Database Files | SGMSET (Examination Payment Set records), SGMGRDL1 (Examination Grade Master logical), SGMGRD (Examination Grade Master) |
| Related Files | MENUCTL (System Control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. The module's own controller
performs NO authentication check of its own -- it declares the mode flag as 'I' and the
grade-number variables, then calls SXM686. Access control therefore relies on the calling
menu and IBM i object authority.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Payment Set Enquiry |
| 3 | Select the option |
| 4 | SXM686CL passes mode flag 'I' (enquiry) and calls SXM686 directly -- no security check runs in the module itself |
| 5 | The payment set listing opens in browse-only mode |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM686-User-Stories.md.

- **US-001:** Browse the examination payment sets (menu, enquiry only)
- **US-002:** Start the listing from a specific exam grade
- **US-003:** Page through the payment set listing (Roll-Up)
- **US-004:** Select a payment set pair for a calling program (selection mode, flag 'M')
- **US-005:** Exit the enquiry

---

## 4. Business Rules

### BR-001: The Module's Controller Performs No Authentication Check

**Rule:** SXM686CL contains no security call. It declares the mode flag (&FLG) with the
default value 'I', two grade-number variables, and calls SXM686 directly. No user check,
no access level check, no menu-authority check runs inside this module.

**Business Impact:** Protection of the payment set data depends entirely on the calling
menu's own controls and on IBM i object authority to the programs and files.

Source: SXM686CL.CLP lines 1-12 (DCL &FLG VALUE('I'); CALL PGM(SXM686) PARM(&GRD# &OGRD#
&FLG); no other statements).

---

### BR-002: The Mode Flag Controls Selection

**Rule:** The single-character flag parameter is the mode switch (its comment reads
"I-Enq, M-Mtd"):

- **'I' (Enquiry):** the allow-selection indicator stays OFF -- the Sel column is
  protected and the 'Select with an X' help text is hidden. Nothing is ever returned.
- **'M':** the allow-selection indicator turns ON -- the Sel column becomes active and the
  'X' column header appears. Marking a row 'X' and pressing Enter returns the row's exam
  grade number and bundle grade number to the caller.

In both modes the two grade-number parameters are output-only in practice: they are
blanked at startup (WXMGNM/WXMGDS) and only written on a successful selection.

Source: SXM686.RPG lines 20-31 (PARM WGPNUM/WGPONM/WFLG; SETOF 61; WFLG IFEQ 'M' ->
SETON 61), lines 90-95 (SEL IFEQ 'X' ANDEQ 'M' -> WGPNUM = XGPNUM, WGPONM = XGPONM,
END), DSPF indicators 61/N61.

---

### BR-003: Menu Access Is Browse-Only

**Rule:** Because the menu controller always passes 'I', users who open this module from
the menu can browse the payment sets but cannot select a row; the Sel column is protected
and no grade numbers are returned.

Source: SXM686CL.CLP line 5 (VALUE('I')) combined with SXM686.RPG lines 25-28 and DSPF
indicators 61/N61 on the Sel column and the 'X' header / 'Select with an X' label.

---

### BR-004: The Listing Is Limited to Exam Type 32

**Rule:** The payment set records are read through a two-field key: exam type fixed to
'32' plus the grade number. Only payment set records whose exam type is 32 are ever
listed. (The program header states: "Only select exam type=32".) The business meaning of
exam type 32 beyond the source comment is Unable to determine from source code.

Source: SXM686.RPG lines 139-142 (KLIST KSET: KFLD XGPTXN + KFLD XGPNUM; Z-ADD 32
XGPTXN), lines 153-154 (SETLL/READE SGMSET by KSET), header comment line 6.

---

### BR-005: The Listing Reads Grade Master Rows Forward and Each Grade's Payment Sets

**Rule:** The subfile is loaded by reading the Examination Grade Master (through the
SGMGRDL1 logical) sequentially from the positioning point (the starting grade code, or
the beginning of the file). For each grade row, the module reads that grade's payment set
records (exam type 32) and writes one subfile row per payment set record. The load runs
to the end of the grade master -- there is no page cap in the load loop.

Source: SXM686.RPG subroutine LDSFLE lines 137-182 (READ SGMGRDL1 loop; SETLL/READE
SGMSET loop per grade).

---

### BR-006: Each Listed Row Shows the Exam Grade and Its Linked Bundle Grade

**Rule:** Each row shows: the exam grade code and description (from the grade master row
being read), the linked "bundle" grade code and description (the payment set's SGPONM
number resolved through the Examination Grade Master -- if that grade record is missing,
the description/name fields are left blank, no error), and the payment set's type
(SGPTYP), option (SGPOPT, the O/M column), and status (SGPSTS). The full business
meaning of the type/option/status codes is Unable to determine from source code (SGMSET
definition not staged).

Source: SXM686.RPG lines 147-164 (XGPNUM/XGPSNM/XGPDSC from the grade row; XGPTYP/
XGPSTS/XGPOPT/XGPONM from the payment set record; CHAIN SGMGRD on XGPONM -> XGPODS/
XGPOSM best effort).

---

### BR-007: The Starting Grade Code Resolves Its Description

**Rule:** The "Start From Exam Grade" field accepts an 8-character grade code. When a
code is entered and exists, its description is displayed next to the field; the listing is
then positioned at that code (SETLL). A code that does not exist simply leaves the
description blank and positions at the next existing code -- no error is raised. A blank
code starts at the beginning of the grade master.

Source: SXM686.RPG subroutine NEWOPT lines 109-132 (WXMGNM IFNE *BLANK -> CHAIN
SGMGRDL1, found -> WXMGDS = SXMGDS; SETLL SGMGRDL1).

---

### BR-008: Selection Returns the First X-Marked Pair and Ends

**Rule:** When selection is allowed (caller passed 'M'), scanning the loaded rows for a
'X' mark returns the FIRST marked row's exam grade number and bundle grade number
through the two parameters and ends the program. If no row is marked, the program returns
to the screen. When selection is NOT allowed, a 'X' mark has no effect (the Sel column is
protected, and the return branch requires the flag to be 'M').

Source: SXM686.RPG lines 86-102 (RRN1 loop 1..SAVRRN with CHAIN SCRN2; SEL IFEQ 'X'
ANDEQ 'M' -> WGPNUM/WGPONM set, END; SEL IFNE 'X' -> clear SEL, UPDAT SCRN2).

---

### BR-009: Cmd01 Exits Without Returning Anything

**Rule:** Pressing Cmd01 (End) ends the program immediately. The grade-number parameters
carry no selection value, so the caller receives whatever it passed in (the menu controller
passes uninitialised variables).

Source: SXM686.RPG lines 65-66 (KA -> GOTO END) and 104-105 (END: SETON LR).

---

### BR-010: No Validation, No Filtering Beyond Exam Type, No Authority Check

**Rule:** The module applies no status filter on the payment set rows, no per-user or
per-school authority check, and defines no error messages. Every payment set record
(exam type 32) from the positioning point to the end of the file is a candidate row.

Source: SXM686.RPG subroutine LDSFLE lines 137-182 (unconditional read/write loops);
absence of any ERR array or validation block in the program.

---

### BR-011: Change Detection Reloads; Roll-Up Appends the Next Rows

**Rule:** The screen detects field changes (change indicator). After a change and Enter,
the listing is re-positioned at the current starting grade and reloaded. The Roll-Up key
loads further rows from the current read position (the load loop has no page cap, so each
Roll-Up continues where the previous load stopped).

Source: SXM686.RPG lines 68-78 (02 -> NEWOPT; 03 -> LDSFLE) and DSPF CHANGE(02),
ROLLUP(03) gated on N55.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Caller: menu via SXM686CL or direct program call] --> B{Mode flag parameter}
    B -- I Enquiry --> C[Browse mode: Sel column protected]
    B -- M --> D[Selection mode: Sel column active]
    C --> E[NEWOPT: resolve start grade description, position at grade code]
    D --> E
    E --> F[Load: grade rows forward, each grade payment sets exam type 32]
    F --> G[SCRN1/SCRN2: payment set listing opens]
    G --> H{User action}
    H -- Cmd01 End --> I[Program ends, nothing selected]
    H -- Edit start grade or any field, Enter --> J[NEWOPT reload from new starting grade] --> G
    H -- Roll-Up --> K[LDSFLE continues loading further rows] --> G
    H -- Enter, no changes --> L{Selection allowed and any row marked X?}
    L -- no --> G
    L -- yes --> M[Return first X row exam grade number and bundle grade number, end]
```

Narrative:

1. A caller invokes SXM686 with three parameters: exam grade number, bundle grade number,
   and the mode flag. The menu controller always passes 'I' (enquiry).
2. The program sets the allow-selection indicator from the flag, resolves the starting
   grade's description, positions the grade master read, and loads the listing (grade
   rows forward; each grade's payment sets with exam type 32).
3. The user browses, pages forward with Roll-Up, or edits the starting grade and presses
   Enter to reload.
4. In selection mode, marking a row 'X' and pressing Enter returns the exam grade number
   and the bundle grade number to the caller; Cmd01 exits without selecting.

---

## 6. Validation Rules

This module performs no field validation. There are no error messages.

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| -- | -- | (none) | The module has no validation rules; the grade master and payment sets are read as-is. | -- |

The only conditional behaviour is the Sel-column protection driven by the caller's mode
flag (BR-002/BR-008): in enquiry mode a 'X' mark cannot be entered because the column is
protected.

---

## 7. Data Entities

### Examination Payment Set (SGMSET)

**Purpose:** The central data store: payment set records linking an exam grade to a
bundle ("other") grade, keyed by exam type + grade number (this module reads only exam
type 32). Read-only. Fields provable from this module's source: type (SGPTYP), status
(SGPSTS), option (SGPOPT), other/bundle grade number (SGPONM). The complete physical
layout and key field names are Unable to determine from source code (SGMSET file source
is not staged).

### Examination Grade Master (SGMGRDL1 logical over SGMGRD)

**Purpose:** Register of examination grades. Read-only. SGMGRDL1 is the keyed logical
this module reads sequentially (positioned at the starting grade); SGMGRD is the
underlying master chained by grade number to resolve the bundle grade's description and
name. Fields provable from this module: grade code (SXMGNM, 8 chars), grade description
(SXMGDS), grade number (SXMGNU, numeric). Full layouts: Unable to determine from source
code (file sources are not staged).

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and screen footer title (CTLSCR)
shown on the screen. Read-only (staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM686CL | Controller (no auth; passes flag 'I', launches SXM686) | This module |
| SXM686 | Main search/browse program | This module |
| DATE10 | Retrieve screen date (DDMMYYYY) | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD) | Available (CTLSRC) |

No other programs are called. This module does not call any search popup or writer.

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMSET | Read (SETLL/READE by exam type 32 + grade number) | Primary entity; definition not staged |
| SGMGRDL1 | Read (SETLL + sequential READ) | Grade master logical; positioning + row source; definition not staged |
| SGMGRD | Read (chain by grade number) | Bundle grade description/name resolution; definition not staged |
| MENUCTL | Read | Screen header/footer |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE in this module. SXM686CL performs no security check; it passes flag 'I' and calls SXM686 directly. |
| Access level | Not applicable inside the module; relies on the calling menu and IBM i object authority |
| Write authority | None -- the module only reads |
| Delete | No delete function |
| Selection control | The Sel column is protected unless the caller passes mode flag 'M' (selection mode) |

---

## 10. Error Messages

The module defines no error-message table and raises no messages of its own. File-level
or message-queue errors would be handled by the operating system default handling:
Unable to determine from source code (no monitoring is coded in the program).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No authentication in the module | Anyone who can reach SXM686 (e.g. via the menu or a direct CALL, subject to IBM i object authority) can browse the payment set data. There is no user check inside the module. | BR-001, BR-010 |
| Primary file definitions missing | SGMSET, SGMGRDL1, and SGMGRD are not in staging. The complete record layouts, key field names, and the meanings of the type/option/status codes cannot be confirmed. | BR-004, BR-005, BR-006 |
| Exam type 32 hard-coded | The listing is hard-wired to exam type 32 (program header: "Only select exam type=32"). Any other payment set type is invisible to this module. | BR-004 |
| No page cap in the load loop | LDSFLE reads the grade master to end of file in one pass, writing every qualifying row; on a large master the screen is slow and loads far more rows than the display shows. | BR-005 |
| Flag coupling | The enquiry/selection mode switch relies on the single-character flag ('I' vs 'M'); the menu path is permanently enquiry-only. | BR-002, BR-003 |
| X marks survive in enquiry mode | In enquiry mode a 'X' entered programmatically (the column is protected on screen) is never cleared by the scan -- the clear branch only handles values other than 'X'. Cosmetic only, since users cannot key 'X' when protected. | BR-008 |
| Uninitialised caller variables on the menu path | SXM686CL passes &GRD#/&OGRD# without VALUE(); unlike the code field, the program does not blank these numeric parameters at startup, so on the menu path they simply retain their initial values (numeric zero) at exit. | BR-009 |

---

## 12. Considerations for Modernisation

1. **Add an explicit mode design** instead of the single-character flag, or split the
   browse popup from the selection popup.
2. **Add roll-down paging** so users can move backward through the list.
3. **Add an authentication gate** (SGM580 or equivalent) if the module is menu-reachable,
   so access does not depend solely on object authority.
4. **Restore a page cap** in the load loop (one page per pass) for performance.
5. **Recover the SGMSET/SGMGRDL1/SGMGRD file definitions** from the live system before
   migration; document the type/option/status code meanings and the business meaning of
   exam type 32.
6. **Make the exam type configurable** if other payment set types must ever be browsable.
7. **Replace shared date utilities** (DATE10, DAT507) with native IBM i RPG IV date
   handling.

---

*End of SXM686 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM686_Exam_Payment_Set_Enquiry\SXM686FM.DSPF*
*Business rules traced to local staged source: SXM686.RPG, SXM686CL.CLP, SXM686FM.DSPF, plus staged reference MENUCTL.pf*
*Document standard: Business View v2 | December 2026*
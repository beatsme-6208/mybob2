# Exam Grade Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Grade Enquiry module (SXM508) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation
work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is a search/browse popup over the Examination Grade Master ("Search
Examination Grade Master" on screen). It lists grade records starting from an optional
starting grade code, up to 14 rows per page load, and -- when the calling program allows
it -- returns the grade code of the row the user marks with 'X'. When launched from the
menu (via the CL controller), the module runs in browse-only mode.

**DDS screen references:** SCRN1 (control record with the "Start at Exam Grade Code"
field), SCRN2 (subfile detail rows), SCRN3 (overlay: footer and command-key labels) --
confirmed from local read of 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508FM.DSPF.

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

The Exam Grade Enquiry module lists examination grade master records. For the entered
starting point (or the beginning of the file), each row shows: the grade code, grade
description, grade type, grade number, exam number, exam name (resolved from the exam
master), the user who last updated the record, and the update date.

The module has two operating modes, controlled by the parameter the caller passes:

- **Browse-only mode (menu path):** the controller SXM508CL always passes the sentinel
  value '88888888'. The listing starts at the beginning of the grade master and the Sel
  column is protected -- the user can only look, not select.
- **Selection mode (direct calls):** when a caller passes a real 8-character grade code,
  the listing is positioned at that code and the Sel column becomes active. Marking a row
  with 'X' and pressing Enter returns that row's grade code to the caller through the same
  parameter.

There is no field validation and no error-message table in this module: it is a pure
lookup screen. Paging is forward-only via the Roll-Up key (up to 14 rows per page load,
stopping at end of file -- no wrap-around). Changing the starting code (or any field) and
pressing Enter reloads the listing from the new starting point.

| Property | Value |
|---|---|
| Module Name | Exam Grade Enquiry |
| S Number | S566 |
| Primary Program | SXM508 |
| Controller | SXM508CL |
| Screen File | SXM508FM (record formats SCRN1, SCRN2, SCRN3) |
| Primary Database File | SGMGRDL1 -- Examination Grade Master (keyed logical) |
| Related Files | SGMEXM (Exam Master), MENUCTL (System Control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. The module's own controller
performs NO authentication check of its own -- it simply passes the browse-only sentinel
and calls SXM508. Access control therefore relies on the calling menu and IBM i object
authority.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Grade Enquiry |
| 3 | Select the option |
| 4 | SXM508CL passes the sentinel '88888888' and calls SXM508 directly -- no security check runs in the module itself |
| 5 | The grade master listing opens in browse-only mode |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM508-User-Stories.md.

- **US-001:** Reach the grade enquiry through the menu (enquiry only)
- **US-002:** Browse the examination grade master
- **US-003:** Start the listing from a specific grade code
- **US-004:** Page through the grade listing (Roll-Up)
- **US-005:** Select a grade code for a calling program (selection mode)
- **US-006:** Exit the enquiry

---

## 4. Business Rules

### BR-001: The Module's Controller Performs No Authentication Check

**Rule:** SXM508CL contains no security call. It declares the grade parameter with the
default sentinel value '88888888' and calls SXM508 directly. No user check, access level
check, or menu-authority check runs inside this module.

**Business Impact:** Protection of the grade master data depends entirely on the calling
menu's own controls and on IBM i object authority to the programs and files.

Source: SXM508CL.CLP lines 1-9 (DCL &GRDE VALUE('88888888'); CALL PGM(SXM508) PARM(&GRDE); no other statements).

---

### BR-002: The Single Parameter Works in Both Directions and Controls Selection

**Rule:** The single 8-character parameter is both input and output:

- If it equals the sentinel '88888888': the internal starting code is cleared, the
  listing runs from the beginning of the grade master, and the "allow selection" flag is
  left OFF -- the Sel column is protected and the 'X' help text is hidden.
- If it holds any other value: that value becomes the starting grade code (the listing is
  positioned at it) and the "allow selection" flag is turned ON -- the Sel column becomes
  active and the 'X' help text appears.

In both cases the parameter itself is cleared immediately after the test, so it only ever
carries a value back to the caller at the end of the call.

Source: SXM508.RPG lines 24-34 (PLIST INCDEX; IFEQ '88888888' -> INCDE blank + SETON 61 "Alw sel"; ELSE INCDE = INCDEX; then INCDEX blanked).

---

### BR-003: Menu Access Is Browse-Only

**Rule:** Because the menu controller always passes the sentinel, users who open this
module from the menu can browse the grade master but cannot select a row; the Sel column
is protected and no grade code is ever returned.

Source: SXM508CL.CLP line 4 (VALUE('88888888')) combined with SXM508.RPG lines 28-33 and DSPF indicators 61/N61 on the Sel column and the 'Select with an X' label.

---

### BR-004: The Listing Reads Grade Master Rows Sequentially, Stopping at End of File

**Rule:** The subfile is loaded by reading the Examination Grade Master sequentially from
the positioning point (the starting code, or the beginning of the file). A page load
iterates the 14-row page constant and stops when the end-of-file indicator is set --
there is no wrap-around to the beginning of the file.

Source: SXM508.RPG line 35 (SCRNSZ = 14), lines 104-114 (NEWOPT: SETLL at the starting code, subfile reset, first load), lines 118-149 (LDSFLE: read loop bounded by the page constant, end-of-file indicator stops the load).

---

### BR-005: Each Listed Row Shows Grade Details with Best-Effort Exam Name

**Rule:** Each row shows: the grade code, the grade description, the grade type, the
grade number, the exam number, the exam name (looked up from the Exam Master by the
grade's exam number -- if the exam record is missing the name field is simply left blank,
no error), the user who last updated the record, and the update date (converted from
year-month-day to day/month/year by the shared date utility DAT507).

Source: SXM508.RPG lines 123-142 (NAME from SXMGDS; DAT507 call on SXGUDT to UPDDTE; CHAIN SGMEXM by SXMNUM with no error branching; WRITESCRN2) and DSPF field positions.

---

### BR-006: Changing a Field Reloads the Listing from the New Starting Point

**Rule:** The screen detects field changes (change indicator). After a change and Enter,
the listing is re-positioned at the current starting code and reloaded from there. The
starting code can itself be edited on the screen ("Start at Exam Grade Code").

Source: SXM508.RPG lines 59-62 (indicator 02 -> EXSR NEWOPT, GOTO START) and DSPF SCRN1 (CHANGE(02)).

---

### BR-007: Roll-Up Pages Forward Only

**Rule:** The Roll-Up key loads the next page of grade rows. Only the Roll-Up key is
declared on the screen -- there is no roll-down (backward) handler, so the user cannot
page backward without editing the starting code and reloading.

Source: SXM508.RPG lines 67-70 (indicator 03 -> EXSR LDSFLE, GOTO START) and DSPF SCRN1 (ROLLUP(03) only; no ROLLDOWN keyword).

---

### BR-008: Selection Returns the First X-Marked Grade Code and Ends

**Rule:** Scanning the loaded rows for a 'X' mark returns the FIRST marked row's grade
code through the parameter and ends the program. The scan is gated by the
allow-selection flag set during the startup sentinel test, so a 'X' mark only takes
effect when that flag is on. If no row is marked (or the flag is off), the program simply
returns to the screen.

Source: SXM508.RPG lines 80-95 (READC scan; SEL IFEQ 'X' AND *IN61 -> MOVEL SXMGNM INCDEX, GOTO END; no selection -> GOTO START).

---

### BR-009: Cmd01 Exits Without Returning Anything

**Rule:** Pressing Cmd01 (End) ends the program immediately. Because the parameter was
cleared at startup, nothing is returned to the caller -- the caller sees an empty value.

Source: SXM508.RPG line 52 (KA -> GOTO END) and line 34 (parameter blanked at startup).

---

### BR-010: No Validation, No Filtering, No Authority Check on the Data

**Rule:** The module applies no status filter, no range limit, and no per-school or
per-user authority check to the grade rows it lists, and it defines no error messages.
Every grade record from the positioning point to the end of file is a candidate row.

Source: SXM508.RPG subroutine LDSFLE lines 118-149 (unconditional read/write loop); absence of any ERR array or validation block in the program.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Caller: menu via SXM508CL or direct program call] --> B{Parameter value}
    B -- sentinel 88888888 --> C[Browse mode: start at beginning of grade master, allow-selection flag off]
    B -- real grade code --> D[Selection mode: position listing at that code]
    C --> E[Load subfile: grade rows from start point, up to 14 per page, stop at end of file]
    D --> E
    E --> F[Grade listing screen opens]
    F --> G{User action}
    G -- Cmd01 End --> H[Program ends, nothing returned]
    G -- Edit start code or any field, Enter --> I[Reload listing from new starting code] --> F
    G -- Roll-Up --> J[Load next page of grade rows] --> F
    G -- Enter, no changes --> K{Selection flag on and any row marked X}
    K -- no --> F
    K -- yes --> L[Return first X row grade code via parameter, end]
```

Narrative:

1. A caller invokes SXM508 with an 8-character parameter: the menu controller always
   passes the sentinel '88888888' (browse-only); a calling screen passes a real starting
   grade code.
2. The program clears the parameter, reads the system header text, gets the current
   date, and loads the first page of grade rows from the positioning point.
3. The user browses, pages forward with Roll-Up, or edits the starting code and presses
   Enter to reload.
4. When the allow-selection flag is on, marking a row 'X' and pressing Enter returns that
   grade code to the caller; Cmd01 exits without returning anything.

---

## 6. Validation Rules

This module performs no field validation. There are no error messages.

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| -- | -- | (none) | The module has no validation rules; the grade master is read as-is. | -- |

The only conditional behaviour is the allow-selection gating driven by the caller's
parameter (BR-002/BR-008): when the flag is off, a 'X' mark has no effect on the
returned value.

---

## 7. Data Entities

### Examination Grade Master (SGMGRDL1)

**Purpose:** The central data store: one record per examination grade. Read-only in this
module. Fields provable from this module's source: grade code (SXMGNM, 8 chars), grade
description (SXMGDS, 26 chars), grade type (SXMTYP, 1 char), grade number (SXMGNU,
numeric), exam number (SXMNUM, numeric), update date (SXGUDT, year-month-day numeric),
update user id (SXGUID, numeric). The complete physical layout is Unable to determine
from source code (SGMGRDL1 file source is not staged).

### Exam Master (SGMEXM)

**Purpose:** Register of exams. Read-only; chained by exam number to resolve the exam
name shown on each grade row. Fields provable from this module: exam number (SXMNUM),
exam short name (SXMSNM). Full layout: Unable to determine from source code (SGMEXM file
source is not staged).

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and screen footer title (CTLSCR)
shown on the screen. Read-only (staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM508CL | Controller (no auth; passes sentinel, launches SXM508) | This module (staged) |
| SXM508 | Main search/browse program | This module (staged) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY) | Available (CTLSRC) |

No other programs are called. This module does not call any search popup or writer.

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMGRDL1 | Read (SETLL + sequential READ) | Primary entity; grade master logical keyed by grade code; definition not staged |
| SGMEXM | Read (chain by exam number) | Exam name resolution, best effort; definition not staged |
| MENUCTL | Read | Screen header/footer |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE in this module. SXM508CL performs no security check; it passes the sentinel and calls SXM508 directly. |
| Access level | Not applicable inside the module; relies on the calling menu and IBM i object authority |
| Write authority | None -- the module only reads |
| Delete | No delete function |
| Selection control | The Sel column is protected from selection effects unless the allow-selection flag (startup sentinel test) is on |

---

## 10. Error Messages

The module defines no error-message table and raises no messages of its own. File-level
or message-queue errors would be handled by the operating system default handling:
Unable to determine from source code (no monitoring is coded in the program).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No authentication in the module | Anyone who can reach SXM508 (e.g. via the menu or a direct CALL, subject to IBM i object authority) can browse the whole grade master. There is no user check inside the module. | BR-001, BR-010 |
| Primary file definition missing | SGMGRDL1 (and SGMEXM) are not staged; the complete record layout and key definition cannot be confirmed. | BR-004, BR-005 |
| Forward paging only | There is no roll-down handler; users cannot page backward except by reloading from the starting code. | BR-007 |
| Sentinel coupling | The browse/selection mode switch relies on the magic value '88888888'. Any caller passing that value gets the sentinel branch; the contract is undocumented in data. | BR-002, BR-003 |
| No filtering | The listing shows every grade record from the start point with no status or authority filter; on a large master this can be slow and exposes all rows to the viewer. | BR-010 |
| Update-date display dependency | DAT507 must be available in the target environment or the update date will not display. | BR-005 |

---

## 12. Considerations for Modernisation

1. **Add an explicit mode parameter** instead of the '88888888' sentinel, or split the
   browse popup from the selection popup.
2. **Add roll-down paging** so users can move backward through the list.
3. **Add an authentication gate** (SGM580 or equivalent) if the module is
   menu-reachable, so access does not depend solely on object authority.
4. **Filter or paginate efficiently.** A keyed read from the start code is fine for
   lookup, but consider server-side paging for a large grade master.
5. **Recover the SGMGRDL1/SGMEXM file definitions** from the live system before
   migration; the staged source only proves the fields this module touches.
6. **Replace shared date utilities** (DATE10, DAT507) with native IBM i RPG IV date
   handling.

---

*End of SXM508 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM508_Exam_Grade_Enquiry\SXM508FM.DSPF*
*Business rules traced to local staged source: SXM508.RPG, SXM508CL.CLP, SXM508FM.DSPF, plus staged reference MENUCTL.pf*
*Document standard: Business View v2 | December 2026*

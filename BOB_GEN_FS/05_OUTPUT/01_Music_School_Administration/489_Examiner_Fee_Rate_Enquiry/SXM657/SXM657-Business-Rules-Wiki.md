# Examiner Fee Rate Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> Provenance: copy+adapt of the S448 documentation set (448_Examiner_Fee_Rate_Enquiry\SXM657); S-No metadata updated 448 -> 489; spot-checked against staged sources in 01_SOURCE_FILE\SXM657_Examiner_Fee_Rate_Enquiry\ (BR count, auth section, file names -- all current).

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Examiner
Fee Rate Enquiry module (S489, SXM657CL / SXM657) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lists the examiner fee rates held per exam grade: for each exam grade it shows
every fee-rate record with its start date, end date, fee amount, and fee type. The list
can be positioned at a starting Exam Grade, filtered by record status (all / active /
inactive relative to today), and any row can be opened in a detail view with the full
audit trail.

**DDS screen references:** SCRN1/SCRN2/SCRN3 (search + subfile list), SCRN4 (fee rate
detail) -- confirmed from local read of 01_SOURCE_FILE\SXM657_Examiner_Fee_Rate_Enquiry\SXM657FM.DSPF.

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

The Examiner Fee Rate Enquiry module shows the examiner fee rates maintained per exam
grade. Each list row shows: the Grade (name), the Grade Description, the fee-rate Start
Date, End Date, the Examiner Fee Rate (amount), and the fee Rate Type.

The user can:

- enter a starting Exam Grade ("Start from Exam Grade :") -- the list is positioned at
  that grade; the resolved numeric grade number is displayed beside the entry field;
- choose a Record Status filter: blank = all, A = currently effective, I = not currently
  effective (future or expired);
- page/scroll the loaded list with the Roll keys;
- select 'I' on a row to open the Examiner Fee Rate Detail screen (SCRN4), which adds
  the fee-rate type description and the full create/update audit trail (user names
  resolved from the School User master);
- when the program is called in maintenance mode (flag 'M'), select 'X' on a row to
  return the grade number and fee-rate effective date to the caller and end.

The menu controller always starts the program with grade 0, effective date 0, and flag
'I', so menu users browse in enquiry mode with the selection key hidden.

| Property | Value |
|---|---|
| Module Name | Examiner Fee Rate Enquiry (S489) |
| Primary Program | SXM657 |
| Controller | SXM657CL |
| Screen File | SXM657FM (SCRN1/SCRN2/SCRN3/SCRN4) |
| Primary Database File | SXMERF -- Examiner Fee Rate records |
| Related Files | SGMGRD (Exam Grade Master), SGMGRDL1 (grade lookup view), SCHUSR (School User Master), MENUCTL (System Control) |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Examiner Fee Rate Enquiry |
| 3 | Select the option; the system runs SXM657CL |
| 4 | SXM657CL checks the School User registration via SGM580 (minimum level 1) |
| 5 | If authorised, SXM657 is called (grade 0, effective date 0, flag 'I') and the enquiry screen opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM657-User-Stories.md.

- **US-001:** Secure access to the Examiner Fee Rate Enquiry
- **US-002:** Browse examiner fee rates with status filtering and a starting grade
- **US-003:** View the full detail of one fee-rate record (Sel 'I')
- **US-004:** Return a selected fee rate to a calling maintenance program (Sel 'X')

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only registered School Users with access level 1 or higher can open this
module. The controller retrieves the IBM i user profile and calls SGM580 with the
program name 'SXM657' and minimum level 1 before launching SXM657. If the check fails,
the program ends silently.

Source: SXM657CL.CLP lines 9, 16, 23-26 (RTVUSRPRF, CALL SGM580 'SCH', MINLVL=1,
PRGNM='SXM657', IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Enquiry Mode Versus Maintenance-Selection Mode

**Rule:** The program accepts a mode flag: 'I' (enquiry, the menu path) or 'M' (called by
a maintenance program). In 'M' mode the 'X - Sel Rec' key is shown and selecting a row
returns the grade number and the fee-rate effective date to the caller (written back into
the program's parameter fields) before ending. In 'I' mode the 'X' key is hidden and a
selection cannot be returned.

Source: SXM657.RPG lines 27, 49-52 (QFLG='M' -> SETON 11), 98-106 (SEL='X' with *IN11:
QXFGRN=YXMGNU, QXFEDT=YXFEDT, GOTO END); SXM657CL.CLP line 6 (&FLAG VALUE('I')).

### BR-003: Starting Exam Grade Positions the List

**Rule:** The user may enter an Exam Grade code ("Start from Exam Grade :"). The program
looks the code up in the grade lookup view: when found, the numeric grade number is
displayed beside the entry field and the list is positioned at that grade; when the code
is not found (or blank), the resolved number shows zero and the list starts from the
beginning of the grade file.

Source: SXM657.RPG lines 124-136 (NEWOPT: GRDCDE CHAIN SGMGRDL1 -> INCDE=SXMGNU or 0;
SETLL SGMGRDL1; clear subfile; LDSFLE).

### BR-004: Record Status Filter Must Be Blank, A, or I

**Rule:** The Record Status selection accepts only blank (all), A (active), or I
(inactive). Any other value is rejected with "Please key in A=Active, I-Inactive or
Blank only !".

Source: SXM657.RPG lines 67-73 (WSTS not blank/A/I -> ERR,1, indicator 22) and lines
287-288 (message text).

### BR-005: Status Filter Semantics (Currently Effective Versus Not)

**Rule:** Each fee-rate record has a Start Date and an End Date; a stored End Date of 0
means open-ended and is treated as 99999999 (far future) for filtering. Compared with
the current system date:

- **A (active):** only records whose Start Date is on or before today AND whose End Date
  is on or after today are shown (currently effective).
- **I (inactive):** only records that are NOT currently effective are shown (future or
  expired).
- **Blank:** all records are shown.

Source: SXM657.RPG lines 158-177 (YXFNDT=99999999 when SXFNDT=0; WSTS='A' skip when
YXFEDT>SYSDT8 OR YXFNDT<SYSDT8; WSTS='I' skip when YXFEDT<=SYSDT8 AND YXFNDT>=SYSDT8).

### BR-006: List Rows Combine Grade and Fee-Rate Data

**Rule:** The list is built grade by grade: for each exam grade (from the grade file, in
grade-number order from the positioned start) every fee-rate record attached to that
grade is listed with its grade name, grade description, fee-rate Start Date, End Date,
amount, and type. Dates are stored as YYYYMMDD and displayed as DD/MM/YYYY (a change
made on 19 Aug 2015 per the source header).

Source: SXM657.RPG lines 141-205 (LDSFLE nested loops: READ SGMGRDL1 outer, SETLL/READE
SXMERF inner per grade), lines 179-194 (DAT507 conversions; YXFEEA=SXFEEA;
YXFTYP=SXFTYP); header lines 7-8.

### BR-007: Detail View (Sel 'I') Shows the Full Rate Record and Audit Trail

**Rule:** Selecting 'I' on a row chains the fee-rate record on Grade Number + Effective
Date and opens the detail screen showing: Exam Grade Code and name/description, Fee Rate
Start and End Dates, Examiner Fee Rate amount, Fee Rate Type with its description
(business table SXFTYP via TBLF04), and both audit trails -- Create By (name resolved
from the School User master) with date/time, and Update By (name resolved) with
date/time.

Source: SXM657.RPG lines 209-282 (DSPDTL: FEEKEY chain SXMERF; SXFGRN CHAIN SGMGRD;
TBLF04 'SXFTYP'; DAT507 conversions; SXFCID/SXFUID CHAIN SCHUSR).

### BR-008: Open-Ended End Dates Are Stored as Zero

**Rule:** A fee-rate record with End Date = 0 is open-ended. For filtering, 0 is treated
as 99999999 so the record counts as effective indefinitely. The displayed End Date is
converted from the stored value by DAT507; the exact on-screen rendering of a zero date
is Unable to determine from source code.

Source: SXM657.RPG lines 159-163 (SXFNDT IFEQ 0 -> YXFNDT=99999999), 186-191 (DAT507 on
SXFNDT).

### BR-009: The List Is Loaded in a Single Pass

**Rule:** When the list is (re)loaded, the program reads every grade from the positioned
start and every fee-rate record of each grade in one pass, writing all qualifying rows
into the subfile. The source contains no explicit row-count cap in the load routine; the
subfile is defined for 13 rows per page (size 14). Roll-key paging behaviour beyond the
loaded pass is Unable to determine from source code (no roll-key handler exists in the
mainline).

Source: SXM657.RPG lines 141-205 (LDSFLE, no page counter); SXM657FM.DSPF lines 32-33
(SFLSIZ(0014) SFLPAG(0013)).

### BR-010: Read-Only Module

**Rule:** The module performs no database writes. The 'X' selection only copies values
into the program's parameter fields in memory.

Source: SXM657.RPG (all file opens are input-only: FSXM657FMCF WORKSTN, FSCHUSR IF,
FSXMERF IF, FSGMGRD IF, FSGMGRDL1 IF, FMENUCTL IF).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Examiner Fee Rate Enquiry] --> B{SGM580 School User check, minimum level 1, program SXM657}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM657 called with grade 0, date 0, flag I]
    D --> E[Enquiry mode: X-Select key hidden]
    E --> F[SCRN1 opens, list positioned at first grade]
    F --> G{User action}
    G -- Cmd01 Return --> H[Exit module]
    G -- Enter with status --> I{Status blank, A, or I?}
    I -- no --> J[Error: Please key in A=Active, I-Inactive or Blank only] --> F
    I -- yes --> K[Reload list from entered grade with filter] --> F
    G -- Enter with grade code --> L[Resolve grade number, reposition list] --> F
    G -- Sel I --> M[Open detail screen SCRN4 with type description and audit trail] --> F
    G -- Sel X in maintenance mode --> N[Return grade number and effective date to caller and end]
```

Narrative:

1. SXM657CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently.
2. SXM657 opens in enquiry mode ('I'): the selection key is hidden, and the list starts
   from the first exam grade.
3. The user can enter a starting Exam Grade, set the status filter (blank/A/I), view a
   row's detail (Sel I), or -- in maintenance mode only -- pick a row (Sel X) which
   returns the grade number and fee-rate effective date and ends the program.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM657' | Program ends silently, no screen shown |
| V-002 | SCRN1 | Record Status (Enter) | Must be blank, A, or I | "Please key in A=Active, I-Inactive or Blank only !" |
| V-003 | SCRN1 | Exam Grade code (Enter) | Looked up in the grade view for display of the numeric grade number | Not found: numeric grade shows zero; list starts from the beginning (no error) |

---

## 7. Data Entities

### Examiner Fee Rate (SXMERF)

**Purpose:** The central data store. Each record holds one examiner fee rate for an exam
grade, with a start date, an optional end date (0 = open-ended), an amount, a fee type,
and full create/update audit fields. Read-only in this module. Fields confirmed from
usage: Grade Number (1st key), Effective Date (2nd key), End Date, Fee Amount, Fee Type,
Created By/Date/Time, Updated By/Date/Time. Complete layout: Unable to determine from
source code (SXMERF file source is not staged).

### Exam Grade Master (SGMGRD) and Grade Lookup View (SGMGRDL1)

**Purpose:** Register of exam grades keyed by grade number, providing the Grade Name
(8 characters) and Grade Description. SGMGRDL1 is a logical file over SGMGRD used for
code-based lookup and positioned browsing. Neither is staged; the lookup key of SGMGRDL1
is Unable to determine from source code.

### School User Master (SCHUSR)

**Purpose:** Resolves create/update user numbers to user names on the detail screen.
Read-only; staged in _SUBPROGRAMS.

### System Control (MENUCTL)

**Purpose:** Screen header and footer text. Read-only; staged in _SUBPROGRAMS.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1), called by SXM657CL | Available (SCSRC) |
| TBLF04 | Fee-type description lookup (business table SXFTYP) | Available (MMSRC) |
| DAT507 | Date format conversion (YMD->DMY) | Available (CTLSRC) |
| DAT508 | Retrieve current screen date with century | Available (staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMERF | Read (positioned sequential browse + keyed detail chain) | Primary entity; not staged |
| SGMGRD | Read | Grade name/description; not staged |
| SGMGRDL1 | Read | Grade lookup view over SGMGRD; not staged |
| SCHUSR | Read | User-name resolution; staged in _SUBPROGRAMS |
| MENUCTL | Read | Screen header; staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM657' from SXM657CL |
| Access level | Hardcoded as 1 in SXM657CL; requires a source change to modify |
| Write authority | None -- the module is read-only |
| Selection return | The 'X' path (maintenance mode only) returns values in memory to the caller; nothing is written |

---

## 10. Error Messages

Error messages are stored in a compile-time array (ERR, 5 elements, 60 characters each);
only one is assigned in the staged source.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Please key in A=Active, I-Inactive or Blank only !" | Record Status is not blank/A/I | SCRN3 row 22 |

> **Note:** ERR,2 through ERR,5 are declared in the array but never assigned in the
> staged source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Primary file definitions missing | SXMERF, SGMGRD, and SGMGRDL1 sources are not staged; full layouts, keys, and the grade-lookup key cannot be confirmed. | BR-003, BR-006 |
| Maintenance-mode caller unknown | The program supports a 'M' selection-return mode, but no calling maintenance program is staged; its identity and behaviour are unknown. | BR-002 |
| Zero-date rendering | Open-ended records store End Date 0; how DAT507 renders a zero date on screen is not provable. | BR-008 |
| Single-pass load | The load routine has no row cap in the source; with large fee tables the subfile (13 rows/page) behaviour beyond one pass is unclear. | BR-009 |
| Minimum access level hardcoded | MINLVL=1 is fixed in SXM657CL; changing it requires a source change and recompile. | BR-001 |

---

## 12. Considerations for Modernisation

1. **Recover the missing file definitions** (SXMERF, SGMGRD, SGMGRDL1) before migration;
   the central data model cannot be rebuilt from staging alone.
2. **Identify the maintenance-mode caller** of the 'M' selection-return path so the
   integration can be re-implemented.
3. **Add explicit paging.** The single-pass load should be replaced with bounded
   page-at-a-time retrieval for large fee tables.
4. **Make the access level configurable** instead of hardcoding MINLVL=1 in the
   controller.
5. **Replace shared date utilities** (DAT507, DAT508) with native IBM i date handling.
6. **Normalise open-ended dates.** Using 0 as "open-ended" and 99999999 as the filter
   sentinel should become an explicit nullable end date in a modern schema.

---

*End of SXM657 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM657_Examiner_Fee_Rate_Enquiry\SXM657FM.DSPF*
*Business rules traced to local staged source: SXM657.RPG, SXM657CL.CLP*
*Document standard: Business View v2 | December 2026*

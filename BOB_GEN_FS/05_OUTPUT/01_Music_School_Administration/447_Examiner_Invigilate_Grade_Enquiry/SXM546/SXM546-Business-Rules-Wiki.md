# Examiner Invigilate Grade Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Examiner
Invigilate Grade Enquiry module (S447, SXM546CL / SXM546) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lists, for examiners (teachers or non-teachers), the exam grades each
examiner is assigned to invigilate, with effective and end dates. A starting Examiner Id
can be entered; the list can be filtered by record status (all / active / inactive);
individual rows can be viewed in detail, and -- when the program is called from another
(maintenance) program -- a row can be selected and returned to the caller.

**DDS screen references:** SCRN1/SCRN3 (search + subfile list), SCRN4 (invigilate grade
detail) -- confirmed from local read of 01_SOURCE_FILE\SXM546_Examiner_Invigilate_Grade_Enquiry\SXM546FM.DSPF.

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

The Examiner Invigilate Grade Enquiry module shows which exam grades each examiner is
registered to invigilate. Each list row shows: Examiner Id, the Examiner's Teacher/Examiner
Number, the entity Type, the Grade name and Description, the Effective Date, and the End
Date.

The user can:

- enter a starting Examiner Id ("Start at Examiner Id...") -- the list is positioned at
  that examiner;
- choose a Record Status filter: blank = all, A = active (not expired), I = inactive
  (expired);
- press Cmd02 to open the examiner search (SXM543CL) and reposition the list at the
  picked examiner;
- page through records with the Roll keys (12 rows per page);
- select 'I' on a row to open the Invigilate Grade detail screen (SCRN4), which adds the
  entity-type description, the grade description, and the last-updated audit trail
  (user name resolved from the School User master);
- when the program is called with selection enabled (maintenance-program mode), select
  'X' on a row to return the Examiner Id, Grade Number, and Effective Date to the caller
  and end.

| Property | Value |
|---|---|
| Module Name | Examiner Invigilate Grade Enquiry (S447) |
| Primary Program | SXM546 |
| Controller | SXM546CL |
| Screen File | SXM546FM (SCRN1/SCRN2/SCRN3/SCRN4) |
| Primary Database File | SXMIVG -- Examiner Invigilate Grade assignments |
| Related Files | SXMENR (Examiner Master), SGMGRD (Exam Grade Master), STCMST (Teacher Master), SXMTCH (Non-Teacher/Examiner Master), SCHUSR (School User Master), MENUCTL (System Control) |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Examiner Invigilate Grade Enquiry |
| 3 | Select the option; the system runs SXM546CL |
| 4 | SXM546CL calls SXM546 with the sentinel Examiner Id 99999999 (list starts at the beginning, selection key hidden) |
| 5 | The search screen (SCRN1) opens |

Note: the controller performs NO School User (SGM580) check (see BR-001).

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM546-User-Stories.md.

- **US-001:** Open the enquiry with secure, controlled entry
- **US-002:** Browse invigilate grade assignments with status filtering
- **US-003:** Position the list at a specific examiner (direct entry or Cmd02 search)
- **US-004:** View the full detail of one invigilate grade assignment (Sel 'I')
- **US-005:** Return a selected assignment to a calling maintenance program (Sel 'X')

---

## 4. Business Rules

### BR-001: No Controller-Level Authorisation Check

**Rule:** The controller SXM546CL contains no authorisation logic. It does not call
SGM580 or check the user profile; it only declares two variables and calls SXM546.
Access control relies entirely on the calling menu and IBM i object authority.

Source: SXM546CL.CLP lines 7-13 (full program body).

---

### BR-002: Sentinel Values Control Startup Mode and Selection

**Rule:** When the program receives Examiner Id = 99999999 or Grade Number = 999999, it
treats them as "no value specified": the search fields are zeroed and the 'X - Select
Grade' key is hidden. Any other values are kept as the starting point and the 'X'
selection key is shown. The menu controller always sends 99999999 for the Examiner Id,
so menu users always start at the beginning of the list with selection hidden.

Source: SXM546.RPG lines 39-51 (YIRNUM IFEQ 99999999 / YXIGNU OREQ 999999 -> SETOF 72,
zero fields; ELSE SETON 72); SXM546CL.CLP line 8 (&EXM VALUE(99999999)).

---

### BR-003: Controller Passes Two of Three Declared Parameters

**Rule:** The RPG program declares three parameters (Examiner Id, Grade Number, Start
Date), but the controller SXM546CL passes only two (Examiner Id and Grade Number). The
Grade Number variable in the controller has no explicit initial value in the source. The
third parameter (Start Date) is therefore not supplied by the controller.

Source: SXM546.RPG lines 34-37 (three PARMs); SXM546CL.CLP lines 8-12 (two PARMs, &GRD
declared without VALUE).

---

### BR-004: Record Status Filter Must Be Valid

**Rule:** The Record Status selection accepts blank (all), A (active), or I (inactive).
Entering '?' opens the status-value prompt (business table SZSTSF via TBLF03). Any other
value is rejected with "Please enter valid status code."

Source: SXM546.RPG lines 106-129 (WSTS='?' -> CALL TBLF03 SZSTSF; WSTS non-blank -> CALL
TBLF04 SZSTSF; TBLYN<>'Y' -> ERR,1, indicator 22).

---

### BR-005: Status Filter Semantics (Active / Inactive / All)

**Rule:** The list filter is based on the assignment's End Date compared with the current
system date:

- **A (active):** rows are skipped when an End Date exists and is earlier than today
  (expired rows are hidden; rows without an End Date always show).
- **I (inactive):** only rows whose End Date exists and is earlier than today are shown
  (expired rows only).
- **Blank:** all rows are shown.

Note: the Effective Date is NOT part of the filter -- only the End Date is compared.

Source: SXM546.RPG lines 246-257 (LDSFLE: WSTS='A' skip when SXIEDT<>0 AND SXIEDT<WSYSD;
WSTS='I' skip when SXIEDT=0 OR SXIEDT>=WSYSD).

---

### BR-006: Examiner Id Search Positions the List

**Rule:** Cmd02 opens the examiner search program SXM543CL, passing the current search
Examiner Id. If the user picks an examiner (non-zero number returned), the list is
repositioned at that examiner and the examiner's name is resolved and displayed. If the
search is cancelled (zero returned), the program simply redisplays the screen.

Source: SXM546.RPG lines 84-102 (KB handler: CALL SXM543CL; OUTNM1 zero -> START; else
WIRNUM=OUTNM1, CHAIN SXMENR, name resolution, SETON 02).

---

### BR-007: Examiner Names Are Resolved by Entity Type

**Rule:** Each examiner in the Examiner Master (SXMENR) has an Entity Type. Type '1'
means the examiner is a teacher: the Teacher Number is resolved against the Teacher
Master (STCMST). Any other type means a non-teacher: the number is resolved against the
Non-Teacher/Examiner Master (SXMTCH). The display name is assembled from the three name
parts by the shared name utility ARR004. If the reference record is missing, the name is
left blank (no error on the browse path).

Source: SXM546.RPG lines 91-100, 196-223, 357-379 (SXETTY='1' -> CHAIN STCMST + GTTNAM;
ELSE -> CHAIN SXMTCH + GTNNAM; both use CALL ARR004 with the three name parts).

---

### BR-008: Subfile Pages Sequentially at 12 Rows

**Rule:** The list is loaded from the Examiner Invigilate Grade file (SXMIVG) starting
at the current Examiner Id position, 12 rows per page. The Roll-Up key loads the next
page. Each row is enriched with the examiner's Teacher/Examiner Number and Type (from
SXMENR), the grade name and description (from the Exam Grade Master SGMGRD), and both
dates converted from stored YYYYMMDD to DD/MM/YYYY.

Source: SXM546.RPG lines 53 (SCRNSZ=12), 141-144 (indicator 03 -> LDSFLE), 237-300
(LDSFLE: READ SXMIVG loop, chains and DAT507 conversions, WRITESCRN2).

---

### BR-009: Detail View (Sel 'I')

**Rule:** Selecting 'I' on a row opens the Invigilate Grade detail screen (SCRN4). It
shows the Examiner Id and name, Teacher Number and Teacher Type (with the type
description from business table STCTTY), the Invigilate Grade (number, name, description),
the Effective and End Dates, and the Last Updated By/Date/Time (the updating user's name
resolved from the School User master SCHUSR).

Source: SXM546.RPG lines 304-353 (DSPDTL: CHAIN SXMIVG on 3-part key Examiner Id + Grade
Number + Effective Date; CALL TBLF04 'STCTTY'; CHAIN SGMGRD; CHAIN SCHUSR on update user
number); DSPF SCRN4 field layout.

---

### BR-010: Selection (Sel 'X') Returns the Row to the Caller

**Rule:** When selection is enabled (*IN72 on -- i.e. the program was called with real
values, not sentinels), selecting 'X' on a row copies that row's Examiner Id, Grade
Number, and Effective Date into the program's parameter fields and ends the program.
This is the "call by maintenance program" path: the caller receives the picked
assignment. On the menu path (sentinel start) the 'X' key is hidden, so this path cannot
be triggered.

Source: SXM546.RPG lines 158-167 (SEL='X': *IN72 -> YIRNUM=XIRNUM, YXIGNU=XXIGNU,
YXISDT=XXISDT, GOTO END).

---

### BR-011: Invigilate Grade Rows Are Keyed by a 3-Part Key

**Rule:** An invigilate grade assignment is uniquely identified by Examiner Id + Grade
Number + Effective Date. The detail view chains SXMIVG on exactly this 3-part key, and
the sequential browse positions the file by Examiner Id (first key component).

Source: SXM546.RPG lines 225 (SETLL SXMIVG on WIRNUM), 306-309 and 339 (KEYS1 KLIST =
XIRNUM + XXIGNU + XXISDT).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Examiner Invigilate Grade Enquiry] --> B[SXM546CL calls SXM546 with sentinel 99999999]
    B --> C{Sentinel examiner or grade?}
    C -- yes --> D[Zero search fields, hide X-Select key]
    C -- no --> E[Keep values, show X-Select key]
    D --> F[SCRN1 opens, list loaded from first examiner]
    E --> F
    F --> G{User action}
    G -- Cmd01 Return --> H[Exit module]
    G -- Cmd02 Examiner --> I[Open examiner search SXM543CL]
    I --> J{Examiner picked?}
    J -- no --> F
    J -- yes --> K[Reposition list at examiner, resolve name] --> F
    G -- Enter --> L{Status blank, A, or I?}
    L -- no --> M[Error: Please enter valid status code] --> F
    L -- yes --> N[Reload subfile with status filter] --> F
    G -- Roll keys --> O[Load next page of 12 rows] --> F
    G -- Sel I --> P[Open detail screen SCRN4 with audit trail] --> F
    G -- Sel X when enabled --> Q[Return Examiner Id, Grade, Effective Date to caller and end]
```

Narrative:

1. SXM546CL calls SXM546 with the sentinel Examiner Id; the list starts at the beginning
   with the selection key hidden.
2. The user can filter by status (blank/A/I -- validated against business table SZSTSF),
   search an examiner (Cmd02 via SXM543CL), page with the Roll keys, view a row's detail
   (Sel I), or -- in maintenance-caller mode -- pick a row (Sel X) which returns the
   Examiner Id, Grade Number, and Effective Date and ends the program.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Record Status (Enter) | Must be blank, A, I, or '?' (prompt); validated against business table SZSTSF via TBLF04 | "Please enter valid status code." (row 20) |

Note: no other field validation exists; the starting Examiner Id is not checked for
existence before the list is positioned (a missing examiner simply yields an empty list).

---

## 7. Data Entities

### Examiner Invigilate Grade Assignment (SXMIVG)

**Purpose:** The central data store. Each record assigns an examiner to an exam grade
with an effective date and an optional end date. Read-only in this module. Fields
confirmed from usage: Examiner Id (1st key), Grade Number (2nd key), Effective Date
(3rd key), End Date, plus last-update audit fields (date, time, user number). The
complete physical layout is Unable to determine from source code (SXMIVG file source is
not staged).

### Examiner Master (SXMENR)

**Purpose:** Register of examiners, keyed by Examiner Id. Provides the Entity Type ('1' =
teacher) and the related Teacher/Examiner Number. Read-only; not staged.

### Exam Grade Master (SGMGRD)

**Purpose:** Register of exam grades, keyed by Grade Number. Provides the Grade Name
(8 characters) and Grade Description. Read-only; not staged.

### Teacher Master (STCMST) / Non-Teacher Master (SXMTCH)

**Purpose:** Name sources for entity type '1' (teacher) and other types (non-teacher).
Each provides three name parts assembled by ARR004. STCMST is staged (SST930 folder);
SXMTCH is not staged.

### School User Master (SCHUSR)

**Purpose:** Resolves the "Last Updated By" user number on the detail screen to a user
name. Read-only; staged in _SUBPROGRAMS.

### System Control (MENUCTL)

**Purpose:** Screen header text. Read-only; staged in _SUBPROGRAMS.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM543CL | Examiner Id search popup (Cmd02) | Not found (not staged; sibling SXM543 also not staged) |
| ARR004 | Assemble display name from three name parts | Available (staged in _SUBPROGRAMS) |
| TBLF03 | Business-table value prompt ('?' support) | Available (MMSRC) |
| TBLF04 | Business-table value validation and description (SZSTSF, STCTTY) | Available (MMSRC) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC) |
| DAT508 | Retrieve current screen date with century | Available (staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMIVG | Read (sequential browse + keyed detail) | Primary entity; file source not staged |
| SXMENR | Read | Examiner master; file source not staged |
| SGMGRD | Read | Exam grade master; file source not staged |
| STCMST | Read | Teacher names (type '1'); staged in SST930 folder |
| SXMTCH | Read | Non-teacher names (other types); file source not staged |
| SCHUSR | Read | Updater name on detail; staged in _SUBPROGRAMS |
| MENUCTL | Read | Screen header; staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE. SXM546CL performs no SGM580 or user-profile check |
| Access level | Not applicable -- no check is made |
| Write authority | None -- this module is read-only |
| Selection return | The 'X' path only returns values to a calling program in memory; it writes nothing |

---

## 10. Error Messages

Error messages are stored in a compile-time array (ERR, 4 elements, 60 characters each);
only one is assigned in the staged source.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Please enter valid status code." | Record Status is not blank/A/I and fails the SZSTSF table check | SCRN3 row 20 |

> **Note:** ERR,2 through ERR,4 are declared but never assigned in the staged source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No authorisation in controller | The module has no School User check; access depends on menu placement and IBM i object authority only. | BR-001 |
| Examiner search program missing | SXM543CL (and SXM543) are not staged; the Cmd02 search layout and criteria cannot be documented. | BR-006 |
| Primary file definitions missing | SXMIVG, SXMENR, SGMGRD, SXMTCH sources are not staged; full record layouts and key definitions cannot be confirmed. | BR-011 |
| Parameter mismatch | The controller passes 2 of the 3 declared parameters; the Start Date parameter has no controller-supplied value. | BR-003 |
| Effective date not filtered | The active/inactive filter uses only the End Date; future-effective assignments appear under both filters. | BR-005 |
| Orphaned references | Missing teacher/non-teacher references leave names blank without warning on the browse path. | BR-007 |

---

## 12. Considerations for Modernisation

1. **Add an authorisation gate.** Introduce the SGM580-style School User check used by
   sibling modules (e.g. SXM657CL, SXM625CL) so the module is not dependent on menu
   placement alone.
2. **Fix the parameter contract.** The controller should pass all three parameters (or
   the program should declare only two) so the interface is unambiguous.
3. **Filter on the effective date as well.** Users likely expect "active" to also exclude
   future-effective assignments; the current End-Date-only filter should be reviewed.
4. **Recover the missing file definitions and SXM543CL** before migration; the central
   data model cannot be rebuilt from staging alone.
5. **Replace shared utilities.** DAT507/DAT508/ARR004/TBLF03/TBLF04 can be replaced by
   native date handling and direct table access in a modernised system.

---

*End of SXM546 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM546_Examiner_Invigilate_Grade_Enquiry\SXM546FM.DSPF*
*Business rules traced to local staged source: SXM546.RPG, SXM546CL.CLP*
*Document standard: Business View v2 | December 2026*
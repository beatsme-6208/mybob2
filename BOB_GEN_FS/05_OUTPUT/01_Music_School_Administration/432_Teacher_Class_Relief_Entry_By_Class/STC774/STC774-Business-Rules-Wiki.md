# Teacher Class Relief Entry By Class
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Class Relief Entry By Class module (STC774) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module ("Update Teacher Relief Information by Group", created 02/10/2014 by Janice
Tay; leave type table added 07/09/18) lets an authorised user pick a teacher leave
application, optionally restrict to one class, review the list of class records waiting
for relief update, choose a relief (replacement) teacher, select the affected records
with 'X', and proceed -- the actual relief update is delegated to STC724.

**DDS screen references:** SCRN0 (leave application / class selection) and SCRN1/SCRN2/
SCRN3 (subfile screen overlay) -- confirmed from local read of
01_SOURCE_FILE\STC774_Teacher_Class_Relief_Entry_By_Class\STC774FM.DSPF.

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

The module runs on two screens:

1. **Selection screen (SCRN0):** Leave Application number (typed or searched with
   Cmd02 via STC720) and an optional Class number ("Blank for all classes"). Cmd07
   validates the application (not blank, exists, not VOIDED) and, when a class number
   is given, that the class exists in the application batch and has at least one record
   waiting for relief update.
2. **Subfile screen (SCRN1 control + SCRN2 detail rows + SCRN3 footer):** shows the
   header (leave application, teacher on leave with name, leave type with description)
   and a paginated list (12 rows per page) of the application's class detail records
   that are waiting for relief update (detail status 'A'). Each row shows class, course
   unit, school/branch, affected lesson date, day, start/end times, hours, student
   count, creation date, and record status. The user enters a Relief Teacher number,
   marks rows with 'X', and presses Cmd07 (Proceed). Selected rows are passed to
   STC724 one by one with the relief teacher and the pay-deduction flag; the subfile is
   then reloaded.

A per-school access check (SGM527) hides detail rows for schools the logged-in user is
not authorised for. Rows whose class matches an entered Class number are pre-selected
with 'X'.

| Property | Value |
|---|---|
| Module Name | Teacher Class Relief Entry By Class |
| Primary Program | STC774 |
| Controller | STC774CL |
| Screen File | STC774FM |
| DDS Record Formats | SCRN0 (selection), SCRN1/SCRN2/SCRN3 (subfile overlay) |
| Primary Database Files | STCAPL (Leave Application), STCREL via STCRELL5 (Leave Application Detail) |
| Related Files | STCMST (Teacher Master), STCLVT (Leave Type), MENUPRF (User Profile), MENUCTL (System Control) |
| Called Programs | STC720 (search), STC724 (relief update), SGM527 (school access), SST508 (name format), DAT507/DAT508 (dates) |
| Business Area | Music School Administration -- Teacher Leave / Class Relief |

---

## 2. How to Access This Module

This module is accessed from the Teacher Leave / Class Relief area of the Music School
Administration menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Teacher Class Relief Entry By Class |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1, program name 'STC774') |
| 5 | If authorised, the selection screen (SCRN0) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC774-User-Stories.md.

- **US-001:** Secure access to Teacher Class Relief Entry By Class
- **US-002:** Select a leave application (search or direct entry, optional class filter)
- **US-003:** Review the class records waiting for relief update
- **US-004:** Assign a relief teacher and select records to update
- **US-005:** Proceed the selection to the relief update program

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account (access level 1 or higher)
can open this module.

**Detail:** STC774CL retrieves the IBM i user profile and calls SGM580 with program
name 'STC774' and minimum level 1; failure ends the program silently. The RPG then
looks up the job user in the User Profile master (MENUPRF) to derive the internal user
number (0 if not found).

Source: STC774CL.CLP lines 20-29; STC774.RPG lines 69-71 (CHAIN MENUPRF, Z-ADD MENUSR
-> INUSR#, N97 -> Z-ADD 0).

---

### BR-002: Leave Application Number Cannot Be Blank

**Rule:** A Leave Application number must be supplied (typed or via Cmd02 search) before
proceeding.

**Detail:** Zero/blank on Cmd07 shows "Leave Application# must not be BLANK." (ERR 01).

Source: STC774.RPG lines 108-112; message table line 430 (ERR 01).

---

### BR-003: Leave Application Must Exist and Must Not Be VOIDED

**Rule:** The application must exist in STCAPL and its status must not be 'V'.

**Detail:** Missing record -> "Leave Application# is not exist, please check." (ERR
02); status 'V' -> "Leave Application batch is VOIDED, not allowed to proceed." (ERR
04). The same chain is re-run on the number returned by the Cmd02 search.

Source: STC774.RPG lines 87-104 (Cmd02 path), 114-126 (validate path); lines 431, 433.

---

### BR-004: Class Filter Is Optional But Validated

**Rule:** The Class number field may be blank (all classes) or filled (single class).

**Detail:** When filled, the class must exist in the application batch (chain the
detail logical file on application + class -> ERR 09 "Class # does not exist in this
application batch#."), and at least one detail record for that class must have status
'A' (waiting for relief update) -> otherwise ERR 03 "This class does not have any rec
waiting for relief update."

Source: STC774.RPG lines 130-152; lines 432, 438 (ERR 03, ERR 09).

---

### BR-005: Only Detail Records With Status 'A' Are Shown and Updatable

**Rule:** The subfile lists only detail records whose relief status is 'A'.

**Detail:** Both the class-filter search and the subfile loader skip records whose
status is not 'A'. The screen shows the record status column as "ToBeR" for the rows
loaded.

Source: STC774.RPG lines 143-148, 337-339, 395-396 (SCRSTS IFEQ 'A'; RECSTS = 'ToBeR').

---

### BR-006: Per-School Access Filtering of Detail Rows

**Rule:** A detail row is hidden from users not authorised for that school.

**Detail:** For each candidate row, the program calls SGM527 with the internal user
number and the row's school/branch number; if the returned status flag is not 'Y', the
row is skipped.

Source: STC774.RPG lines 346-354 (CALL 'SGM527' PARM INUSR# SCCSTR OUTCD1; OUTCD1 IFNE
'Y' -> skip).

---

### BR-007: Relief Teacher Must Be a Valid, Still-Active Teacher

**Rule:** On the subfile screen the Relief Teacher number is mandatory and must
reference an active teacher.

**Detail:** Blank -> ERR 05 "Teacher# cannot be BLANK."; unknown teacher -> ERR 06
"Teacher# is not valid."; a teacher whose quit date (STQDAT) is set and not in the
future (less than or equal to today, and not zero) -> ERR 07 "Teacher is no longer
ACTIVE." The teacher's formatted name is displayed next to the number via SST508.

Source: STC774.RPG lines 189-213; lines 434-436 (ERR 05-07).

---

### BR-008: At Least One Record Must Be Selected With 'X'

**Rule:** Proceeding requires at least one detail row marked 'X'.

**Detail:** Selection values other than blank or 'X' are silently reset to blank. If no
'X' is found on the current page, ERR 08 "Please select by 'X' the record." is shown.

Source: STC774.RPG lines 259-277; line 437 (ERR 08).

---

### BR-009: Proceed Delegates the Relief Update to STC724

**Rule:** This module performs no update itself; STC724 applies the relief.

**Detail:** On Cmd07 (Proceed), for each 'X'-selected row the program calls STC724 with:
the internal user number, the application number, the detail sequence number, the relief
teacher number, a pay-deduction level flag ('N' if the row's deduct-teacher-pay flag is
'Y', otherwise 'Y'), and the literal '2' (source screen identifier). Then the subfile is
reloaded. STC724 is not staged.

Source: STC721 sibling pattern aside, STC774.RPG lines 281-304 (CALL 'STC724' PARM
INUSR# MAPP# YCASEQ WCRTC# GOTLVL CKEY '2').

---

### BR-010: Rows Matching an Entered Class Are Pre-Selected

**Rule:** When a Class number was entered on the selection screen, its rows appear
pre-selected with 'X' in the subfile.

**Detail:** During subfile load, a row whose class equals the entered class number gets
selection 'X'; all others get blank.

Source: STC774.RPG lines 398-404.

---

### BR-011: Dates Stored as YYYYMMDD Numeric, Displayed as DD/MM/YYYY

**Rule:** Affected lesson date and creation date are converted for display.

**Detail:** DAT507 converts YMD to DMY for the affected date and creation date columns;
the header date uses the same utilities at start-up.

Source: STC774.RPG lines 57-65, 366-390.

---

### BR-012: Leave Type Description Comes from the Leave Type Master

**Rule:** The header shows the application's leave type code with its description.

**Detail:** The application's leave type is moved to the screen and chained against the
Leave Type master (STCLVT); the description fills the adjacent field. This lookup was
added in the 07/09/18 change.

Source: STC774.RPG lines 170-173, 21 (F-spec STCLVT, change marker 07098).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open module SCRN0] --> B{Cmd01 Return}
    B -->|yes| Z[End program]
    B -->|no| C{Cmd02 Search Leave Application}
    C -->|yes| D[Call STC720 search]
    D --> E{Number returned}
    E -->|zero| A
    E -->|returned| F[Validate application and optional class]
    C -->|no| F
    F --> G{Application valid and class ok}
    G -->|no| H[Red message on SCRN0]
    H --> A
    G -->|Enter only| A
    G -->|Cmd07 Accept| I[Load header teacher on leave and leave type]
    I --> J[Open subfile screen with status A rows filtered by school access]
    J --> K{User action on subfile}
    K -->|Cmd01| A
    K -->|change field and Enter| L[Reload subfile]
    L --> J
    K -->|Enter with selection pending| M[Reset invalid selection values]
    M --> J
    K -->|Cmd07 Proceed| N{Relief teacher valid and at least one X selected}
    N -->|no| O[Red message on subfile screen]
    O --> J
    N -->|yes| P[Call STC724 per selected row with user, application, sequence, relief teacher, pay flag, source 2]
    P --> Q[Reload subfile]
    Q --> J
```

---

## 6. Validation Rules

| # | Field / Action | Condition | On Failure |
|---|---|---|---|
| V-001 | Leave Application number (SCRN0) | Not blank on Cmd07 | ERR 01 |
| V-002 | Leave Application number | Exists in STCAPL | ERR 02 |
| V-003 | Leave Application status | Not 'V' | ERR 04 |
| V-004 | Class number (if filled) | Exists in the application batch (STCRELL5 chain) | ERR 09 |
| V-005 | Class number (if filled) | At least one detail record with status 'A' | ERR 03 |
| V-006 | Relief Teacher number (subfile) | Not blank | ERR 05 |
| V-007 | Relief Teacher number | Exists in Teacher Master | ERR 06 |
| V-008 | Relief Teacher quit date | Zero or in the future | ERR 07 |
| V-009 | Subfile selection | At least one row 'X' on Cmd07 Proceed | ERR 08 |

---

## 7. Data Entities

### Leave Application (STCAPL)

Read-only here: existence and status ('V' blocked); supplies teacher on leave and leave
type for the header.

### Leave Application Detail (STCREL, via STCRELL5)

The class-day detail rows of an application. Read here (chain, positioned read); the
update itself is delegated to STC724. Key fields used: application number, sequence,
class number, course unit, school/branch, affected lesson date, day, start/end time,
hours, student count, creation date, relief status ('A' = waiting), deduct-pay flag,
relief-pay flag.

### Teacher Master (STCMST)

Read for the relief teacher validation and name. Fields used: teacher number, name
parts, quit date.

### Leave Type (STCLVT)

Read for the leave type description (staged in _SUBPROGRAMS).

### User Profile (MENUPRF)

Read by job user name to get the internal user number (staged in _SUBPROGRAMS).

### System Control (MENUCTL)

Screen header/footer control text.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authority check (min level 1, 'STC774') -- in CLP | Available (SCSRC) |
| STC720 | Leave application search | Not found |
| STC724 | Relief update (receives user, application, sequence, relief teacher, pay flag, '2') | Not found |
| SGM527 | School access check (user number, school number -> status flag) | Available (staged in _SUBPROGRAMS) |
| SST508 | Teacher name formatting (first/last/other name parts -> 44-char name) | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| DAT508 | Century-inclusive date | Available (staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| STC774FM | Workstation | Screens SCRN0 + subfile |
| STCAPL | Read (chain) | Application validation and header |
| STCRELL5 | Read (chain, SETLL/READE) | Detail rows (logical over STCREL) |
| STCMST | Read (chain) | Relief teacher validation |
| STCLVT | Read (chain) | Leave type description |
| MENUPRF | Read (chain) | Internal user number |
| MENUCTL | Read (chain) | Screen control text |

---

## 9. Security and Authorization

Two layers: (1) SGM580 School User check in the CLP (silent exit on failure); (2)
per-row SGM527 school access check while loading the subfile -- rows for schools the
user is not authorised for are hidden. The internal user number (from MENUPRF) is
passed to SGM527 and STC724.

Source: STC774CL.CLP lines 20-29; STC774.RPG lines 69-71, 346-354.

---

## 10. Error Messages

| Code | Message (verbatim) | Trigger |
|---|---|---|
| 01 | Leave Application# must not be BLANK. | Blank number on Cmd07 |
| 02 | Leave Application# is not exist, please check. | No STCAPL record |
| 03 | This class does not have any rec waiting for relief update. | Class filter with no status-'A' row |
| 04 | Leave Application batch is VOIDED, not allowed to proceed. | Status 'V' |
| 05 | Teacher# cannot be BLANK. | Blank relief teacher on subfile |
| 06 | Teacher# is not valid. | Relief teacher not in Teacher Master |
| 07 | Teacher is no longer ACTIVE. | Quit date set and not in the future |
| 08 | Please select by 'X' the record. | No 'X' selection on Cmd07 Proceed |
| 09 | Class # does not exist in this application batch#. | Class not found for the application |

---

## 11. Known Gaps and Business Risks

- **STC720 and STC724 are not staged** -- search behaviour and the actual relief update
  logic cannot be documented. "Unable to determine from source code."
- **STCREL / STCRELL5 definitions are not staged**; field meanings are inferred from
  field usage and the sibling module STC772's staged source.
- The **pay-deduction flag mapping** inverts the row's deduct-teacher-pay value into the
  flag passed to STC724 ('Y' deduct -> 'N' flag). The exact meaning of that flag inside
  STC724 cannot be determined from source code.
- The literal **'2'** passed as the last STC724 parameter is a source/screen identifier
  (this is the "by class" entry); the sibling selector STC721 passes nothing comparable
  -- the full parameter domain is Unable to determine from source code.
- Exact menu option number not confirmed from source code.

---

## 12. Considerations for Modernisation

- The two-step flow (select application, then select rows) could merge into a single
  guided screen with the teacher and leave-type context always visible.
- The per-row SGM527 call is N+1; a pre-filtered query would be faster.
- Status 'A' / 'V' single-character domains should be reference tables.
- Selection handling (page-local 'X' scan, invalid-value reset) is fragile; a checkbox
  column with server-side validation is safer.
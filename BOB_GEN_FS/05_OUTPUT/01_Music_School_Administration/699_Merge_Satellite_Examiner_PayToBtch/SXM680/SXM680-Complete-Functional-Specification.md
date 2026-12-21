# SXM680 -- Merge Satellite Examiner PayToBtch
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | section 9A / 12.1.1 |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

---

## 1. Executive Summary

### 1.1 Source Files Analyzed

| File | Lines | Staged Path |
|---|---|---|
| SXM680.RPG | 246 | 01_SOURCE_FILE\SXM680CL_Merge_Satellite_Examiner_PayToBtch\ |
| SXM680CL.CLP | 29 | same folder |
| SXM680FM.DSPF | 84 | same folder |

### 1.2 Scope

Module S699. Controller SXM680CL with an SGM580 authorisation gate. SXM680 is read-only
against MENUCTL, SGMTRD and STCPRH; batch creation is delegated to STC543 and the merge
writing to SXM681 (not staged). The program itself never writes to any file.

## 2. Program Overview

### 2.1 SXM680CL.CLP -- Controller

RTVUSRPRF returns the user profile; CALL SGM580 with PARM('SCH' &ASUSR &MINLVL(1) &INNBR
&USRLVL &PRGNM('SXM680') &CANCOD &STRNUM &SPELVL); a cancel code other than 'OK' ends the
program; otherwise CALL SXM680 with the internal number as the single parameter. No
SBMPGM/SBMJOB and no MSGJOBQ -- the module is interactive only, despite the "PayToBtch"
menu name.

### 2.2 SXM680.RPG -- Main Program

*ENTRY takes the internal number (5 digits) as its only parameter. Startup: chain MENUCTL
(screen text; fail indicator set but never tested), get the screen date via DAT508,
convert to century-inclusive YMD via DAT507, chain SGMTRD on the current year/month for
the payroll processing day, and compute the payroll period (current month, rolled forward
one month when today is at or past the processing day, +88 arithmetic for the December
rollover). Main loop: EXFMT SCRN1 with Cmd01 (exit), Cmd03 (STC544 search loop), Cmd09
(STC543 creation of a type-'3' NEW batch, SCRN2 window on success), and Cmd07 (blank
batch-number test, CHKACC batch check, exam-period validity via SGM525 and DAT506,
accept-key gate, second CHKACC, CALL SXM681). The CHKACC subroutine validates batch
existence, NEW status, current payroll period, school authority (SGM527), and batch type
'3'. Exit: SETON LR.

### 2.3 SXM680FM.DSPF -- Display File

SCRN1: 24x80 workstation record with KEEP; title "Merge Satellite Examiner Fee To
AdjBatch"; centered system name (MENUCTL); Date/Time at top right; highlighted system
Date; red ERROR line; "Teacher Payrol Yr/Mth:" with the payroll period display-only
(Z-edit, YYYYMM hint); "Payroll Batch Number.:" input (Z-edit; required/protected
attributes raised by an error indicator); "Exam Period..........:" input (Z-edit,
YYYYMM; required/protected attributes raised by an error indicator); help lines Cmd 01 =
Return, Cmd 03 = SearchBatch#, Cmd 07 = Accept, Cmd 09 = CrtNewBatch#. SCRN2: 10x40
window with border, "You have created Teacher Adjustment", the new batch number, and
Cmd 07 = to Continue.

## 3. Functional Specification

### 3.1 Controller authorisation

SGM580 is called once at entry with function group 'SCH', minimum level 1, and program
name 'SXM680' (matching the module's own name). A non-'OK' cancel code ends SXM680CL
before any screen. The returned internal number is the only value passed to SXM680.

### 3.2 Startup defaults

Screen date (DAT508, DDMMYYYY) is converted to century-inclusive YYYYMMDD (DAT507).
SGMTRD is chained on the current YYYYMM; on a miss the module continues but the error
field is preloaded with the ERR,5 text (a misused message -- see Known Gaps). The
payroll period starts as the current YYYYMM and is advanced one month when today's day of
month is greater than or equal to the payroll processing day; when the month part would
exceed 12 the period gets +88 (e.g. 202612 + 1 + 88 = 202701).

### 3.3 Search Batch# (Cmd03)

A loop calls STC544 with the batch number (by reference), the system YYYYMM, and the
internal number. A non-zero return runs CHKACC and re-displays SCRN1 with the found
number; a zero return ends the loop and the screen flow continues with the current field
value.

### 3.4 Create New Batch# (Cmd09)

The batch number is reset to zero, the new-record flag set to 'A', the command-key field
blanked, and the batch type set to '3' (Examiner Fee). STC543 is called with the internal
number, the school number, the batch number (by reference), the payroll period, status
'1', the new-record flag, the command-key field (by reference), and the batch type. When
the returned command key is 'KG' the SCRN2 confirmation window is shown with the new
batch number. SCRN1 is then re-displayed.

### 3.5 Accept (Cmd07)

Validations in order: batch number not zero (ERR,1); CHKACC -- batch exists (ERR,8),
status 'N' (ERR,2), payroll month equals the current payroll period (ERR,4), SGM527
school authority (ERR,3), transaction type '3' (ERR,5); exam period not zero (ERR,6),
first-day-of-month date valid per SGM525 (ERR,7), year within the configured range per
DAT506 (its own message text); then the accept-key gate (re-display if this pass was not
driven by Cmd07); a second CHKACC; and CALL SXM681 with the internal number, the payroll
period, the exam period, and the batch number. SXM681 internals: Unable to determine
from source code.

## 4. Logical Application Structure

One screen set (SCRN1 + SCRN2 confirmation window), one subroutine (CHKACC batch check),
no work files, no print chain. Search, creation, and merging are delegated programs
(STC544, STC543, SXM681).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

Menu -> SXM680CL -> SGM580 gate -> SXM680 startup (date, payroll period from SGMTRD) ->
SCRN1 -> the user searches (Cmd03) or creates (Cmd09) a batch -> Cmd07 validations
(batch, exam period, school authority) -> CALL SXM681 -> repeat, or Cmd01 exit.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be rendered separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Merge Satellite Examiner PayToBtch] --> B[SXM680CL: SGM580 gate, function SCH, level 1]
    B --> C{Authorised, cancel code OK}
    C -- no --> Z[Controller ends, no screen shown]
    C -- yes --> D[Startup: screen date and time, chain payroll processing day]
    D --> E{SGMTRD record for current month found}
    E -- no --> F[Error 05 text shown: NOT for Examiner Fee, misleading] --> H
    E -- yes --> G[Payroll period rolls forward when day at or past processing day] --> H
    H[SCRN1: payroll batch number and exam period entry] --> I{User action}
    I -- Cmd01 Return --> X[Exit program]
    I -- Cmd03 Search --> J[STC544 search loop, fill batch number, run batch check] --> H
    I -- Cmd09 Create New --> K[STC543 creates type 3 NEW batch for current period] --> L{Batch created, command key KG}
    L -- no --> M[SCRN1 redisplayed without window] --> H
    L -- yes --> N[SCRN2 window: You have created Teacher Adjustment, shows new batch number] --> H
    I -- Cmd07 Accept --> O{Batch number entered}
    O -- no --> P[Error 01: batch number must not be blank] --> H
    O -- yes --> Q{Batch exists, NEW, current period, school authority, type 3}
    Q -- no --> R[Error 02, 03, 04, 05 or 08 on screen] --> H
    Q -- yes --> S{Exam period not blank, valid month, year in range}
    S -- no --> T[Error 06 or 07, or DAT506 year range message] --> H
    S -- yes --> U[Call SXM681 with user number, payroll period, exam period, batch number] --> H
```

## 6. Decision Logic

| Point | Test | Result |
|---|---|---|
| CLP | SGM580 cancel code | not 'OK' => program ends |
| Startup | MENUCTL chain | miss => fail indicator set, never tested |
| Startup | SGMTRD chain | miss => ERR,5 text shown (misused message) |
| Startup | Day of month vs processing day | at or past => payroll period +1 month (+88 rollover) |
| Cmd03 | STC544 return | non-zero => CHKACC, redisplay; zero => loop ends |
| Cmd09 | STC543 command key | 'KG' => SCRN2 window; else => redisplay only |
| Cmd07 | Batch number | zero => ERR,1 |
| Cmd07 | CHKACC (twice) | exists ERR,8; NEW ERR,2; current period ERR,4; school authority ERR,3; type 3 ERR,5 |
| Cmd07 | Exam period | zero => ERR,6; invalid date => ERR,7; year out of range => DAT506 message |
| Cmd07 | Accept-key gate | pass not driven by Cmd07 => redisplay |
| Cmd07 | all pass | CALL SXM681 |

## 7. State Transitions

The batch lifecycle is managed elsewhere: STC543 creates the batch as status 'N' (NEW)
for the current payroll period; SXM680 requires status 'N' on every validation pass, so a
batch that has already been merged (assuming the merge changes the status) cannot be
re-merged from this screen. The status change performed by SXM681: Unable to determine
from source code (SXM681 not staged).

---

## 8. Business Rules

# Merge Satellite Examiner PayToBtch
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Merge
Satellite Examiner PayToBtch module (SXM680, module S699) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning migration
or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module merges the satellite examiner fee records of an exam period into an Examiner
Fee Teacher Adjustment payroll batch (batch transaction type '3'). The user can search for
an existing NEW batch or create a fresh type-'3' batch for the current payroll period, and
then hands off to the merge program SXM681, which is NOT staged.

**Screen reference:** SCRN1 (Date/Time display, Teacher Payrol Yr/Mth display, Payroll
Batch Number input, Exam Period input; keys Cmd01/Cmd03/Cmd07/Cmd09) and SCRN2
(confirmation window after batch creation) -- confirmed from local read of
01_SOURCE_FILE\SXM680CL_Merge_Satellite_Examiner_PayToBtch\SXM680FM.DSPF. The on-screen
title reads "Merge Satellite Examiner Fee To AdjBatch".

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

| Property | Value |
|---|---|
| Module Name | Merge Satellite Examiner PayToBtch |
| Primary Program | SXM680 |
| Controller | SXM680CL (SGM580 authorisation gate) |
| Screen File | SXM680FM |
| DDS Record Formats | SCRN1 (merge entry), SCRN2 (batch-created confirmation window) |
| Primary Database Files | STCPRH (adjustment batch header), SGMTRD (payroll processing day) |
| Reference Files | MENUCTL (screen text), OPTIONS (valid year range, via DAT506) |
| Business Area | Music School Administration -- Teacher Payroll / Satellite Examiner Fee |

The module supports:

1. **Controller gate**: SXM680CL retrieves the signed-in user profile (RTVUSRPRF) and calls
   SGM580 with function group 'SCH', minimum level 1, and program name 'SXM680'. When the
   returned cancel code is not 'OK' the controller ends without showing any screen;
   otherwise it calls SXM680 with the user's internal number.
2. **Startup defaults**: the screen date and time, and the current Teacher Payroll
   Yr/Mth. The payroll period starts as the system month and rolls forward one month when
   today's day of month has reached or passed the payroll processing day from SGMTRD.
3. **Search Batch# (Cmd03)**: the shared adjustment batch search STC544.
4. **Create New Batch# (Cmd09)**: creates a NEW type-'3' (Examiner Fee) batch for the
   current payroll period through STC543 and shows the confirmation window SCRN2.
5. **Accept (Cmd07)**: validates the batch number, the batch record, the exam period, and
   the user's school authority, then calls the merge program SXM681 with the user number,
   payroll period, exam period, and batch number.

---

## 2. How to Access This Module

Menu option "Merge Satellite Examiner PayToBtch" -> SXM680CL -> SGM580 gate -> SXM680.

The controller performs the entry authorisation itself: RTVUSRPRF returns the user
profile, then SGM580 is called with PARM('SCH' &ASUSR &MINLVL(1) &INNBR &USRLVL
&PRGNM('SXM680') &CANCOD &STRNUM &SPELVL). A cancel code other than 'OK' ends the program
before any screen is shown. The program name passed to SGM580 matches the module's own
name (no SGM664CL-style mismatch). The controller runs interactively: it contains no
SBMJOB and no MSGJOBQ, despite the "PayToBtch" menu name.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM680-User-Stories.md.

- **US-001:** Merge satellite examiner fees for an exam period into an adjustment batch
- **US-002:** Create a fresh Examiner Fee batch for the merge
- **US-003:** Find an existing batch through the shared search
- **US-004:** Be blocked with clear reasons when the batch cannot be used
- **US-005:** Be admitted only when authorised for the function and the school
- **US-006:** Return to the menu without merging

---

## 4. Business Rules

### BR-001: Controller Enforces SGM580 Authorisation

**Rule:** The CLP controller SXM680CL retrieves the user profile (RTVUSRPRF) and calls
SGM580 with function group 'SCH', minimum level 1, and program name 'SXM680'. When the
returned cancel code is not 'OK' the controller ends (no screen is shown). On success the
user's internal number is passed to SXM680 as its only parameter.

Source: SXM680CL.CLP lines 20-27 (RTVUSRPRF line 20, CALL SGM580 lines 21-22, cancel code
test line 23, CALL SXM680 line 27).

---

### BR-002: Payroll Period Is Derived From the Payroll Processing Day

**Rule:** The Teacher Payroll Yr/Mth shown on the screen starts as the current system
year/month. When today's day of month is greater than or equal to the payroll processing
day (from the SGMTRD record for the current month) the period is advanced one month, with
the +88 arithmetic rollover for December-to-January. A missing SGMTRD record for the
current month blocks the module at startup -- but with the wrong message: the code reuses
the "Payroll Batch is NOT for Examiner Fee, Merge not allowed." text (ERR,5) for this
condition, which is misleading (see Known Gaps).

Source: SXM680.RPG lines 38-69 (DAT508/DAT507 date setup lines 38-47, SGMTRD chain line
49, processing day copy line 50, ERR,5 on chain miss lines 51-55, month roll-forward
lines 59-65, +88 rollover line 63).

---

### BR-003: The Exam Period Is User-entered and Validated

**Rule:** Unlike the sibling grade-incentive module, the exam period is typed by the user
on SCRN1 (YYYYMM). On Accept it must not be blank ("Exam Period must not be blank.",
ERR,6). The code then builds the first day of that month (year-month-01), converts it to
day-month-year format through DAT507, and validates it twice: SGM525 rejects it as a
calendar date ("Exam Period not valid.", ERR,7) when the month is not 01-12 or the date
cannot exist, and DAT506 rejects it when the year falls outside the configured valid year
range (the message text is supplied by DAT506 itself, e.g. "Year MUST be within  xxxx
and yyyy.").

Source: SXM680.RPG lines 130-168 (blank test lines 130-134, first-day-of-month build
lines 135-141, DAT507 call lines 142-146, SGM525 call and ERR,7 lines 149-157, DAT506
call lines 159-167).

---

### BR-004: Search Batch# Uses the Shared Search Program

**Rule:** Cmd03 opens the shared adjustment batch search STC544 in a loop: each call is
passed the batch number (by reference), the system year/month, and the user's internal
number. When STC544 returns a non-zero batch number the program runs the batch validation
(BR-006) and re-displays SCRN1 with the found number in place. When STC544 returns zero
(the user cancelled the search or no further match) the loop ends and the screen flow
continues with whatever batch number is on the screen.

Source: SXM680.RPG lines 81-92 (KC block; CALL STC544 lines 83-86; non-zero test line 88;
CHKACC line 89).

---

### BR-005: Create New Batch# Builds a Type-'3' NEW Batch

**Rule:** Cmd09 resets the batch number to zero, sets the new-record flag to 'A', and
calls STC543 with the user's internal number, the school number, the batch number (by
reference), the current payroll period, status '1', the new-record flag, a command-key
return field, and batch type '3' (Examiner Fee). When STC543 returns the command key 'KG'
(batch created) the confirmation window SCRN2 is shown with the new batch number; the
window text reads "You have created Teacher Adjustment" -- generic template wording
copied from the teacher-adjustment family, not examiner-fee-specific (see Known Gaps).
In either case the program re-displays SCRN1 so the user can press Cmd07 to merge.

Source: SXM680.RPG lines 95-118 (KI block; resets lines 96-100 with ADJTYP '3' line 100;
CALL STC543 lines 102-110; 'KG' test line 112; SCRN2 window lines 113-115); SXM680FM.DSPF
SCRN2 lines 69-84.

---

### BR-006: Accept Runs a Five-Part Batch Validation

**Rule:** On Cmd07 the program first requires a non-blank batch number ("Payroll Batch#
must not be BLANK !", ERR,1). It then runs the CHKACC batch check, which validates in
order: (1) the batch exists in the header file ("Payroll Batch does not exist.", ERR,8);
(2) the batch status is 'N' -- NEW ("Batch# is not 'NEW Adjustment Batch', access not
allowed!", ERR,2); (3) the batch's payroll month equals the current payroll period
("Payroll Batch selected is not for current Payroll Period.", ERR,4); (4) the user holds
school authority for the batch's school, checked by SGM527 ("You have no authority to
access the Payroll Batch !", ERR,3); and (5) the batch transaction type is '3' -- Examiner
Fee ("Payroll Batch is NOT for Examiner Fee, Merge not allowed.", ERR,5). CHKACC is run
twice on the Accept path: once after the blank-number test and once again immediately
before the merge call.

Source: SXM680.RPG lines 121-126 (blank-number test, inline CHKACC) and CHKACC subroutine
lines 188-234 (ERR,1 line 192, ERR,8 line 198, ERR,2 line 204, ERR,4 line 210, SGM527
lines 217-226 with ERR,3 line 224, ERR,5 line 229).

---

### BR-007: The Merge Is Delegated to SXM681

**Rule:** When every validation passes, the program calls SXM681 with four parameters: the
user's internal number, the current payroll period (Yr/Mth), the exam period (Yr/Mth), and
the batch number. Everything SXM681 does -- which examiner-fee records it picks up, the
amounts it posts to the batch, and the status changes it performs -- is "Unable to
determine from source code" because SXM681 is not staged. After the call the program
re-displays SCRN1 for further use.

Source: SXM680.RPG lines 172-181 (NEXTS tag line 172, second CHKACC line 173, CALL SXM681
lines 175-179).

---

### BR-008: The Merge Runs Only On an Accept Pass

**Rule:** After the validations there is an explicit gate: if the Accept key (Cmd07) was
not the command that drove this pass through the validations, the program simply
re-displays SCRN1. In practice only the Cmd07 path reaches this point, so the gate
behaves as a defensive check that the merge is never triggered by any other command
sequence.

Source: SXM680.RPG line 170 (accept-key gate, GOTO START).

---

### BR-009: School Number for Creation and Authority Checks Is Not Traceable

**Rule:** The school number is passed to STC543 (batch creation) and to SGM527 (school
authority check), but no assignment to it appears anywhere in the staged SXM680.RPG. The
controller does obtain a school number from SGM580, yet it passes only the internal user
number to SXM680. The field's definition and origin (likely in a D-spec not present in the
staged member, consistent with the sibling SXM701 staging) are "Unable to determine from
source code."

Source: SXM680.RPG lines 104 and 220 (school number passed to STC543 and SGM527, no
assignment found in staged member); SXM680CL.CLP lines 21-22 (SGM580 returns a school
number) and line 27 (only the internal number is passed on).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Merge Satellite Examiner PayToBtch] --> B[SXM680CL: SGM580 gate, function SCH, level 1]
    B --> C{Authorised, cancel code OK}
    C -- no --> Z[Controller ends, no screen shown]
    C -- yes --> D[Startup: screen date and time, chain payroll processing day]
    D --> E{SGMTRD record for current month found}
    E -- no --> F[Error 05 text shown: NOT for Examiner Fee, misleading] --> H
    E -- yes --> G[Payroll period rolls forward when day at or past processing day] --> H
    H[SCRN1: payroll batch number and exam period entry] --> I{User action}
    I -- Cmd01 Return --> X[Exit program]
    I -- Cmd03 Search --> J[STC544 search loop, fill batch number, run batch check] --> H
    I -- Cmd09 Create New --> K[STC543 creates type 3 NEW batch for current period] --> L{Batch created, command key KG}
    L -- no --> M[SCRN1 redisplayed without window] --> H
    L -- yes --> N[SCRN2 window: You have created Teacher Adjustment, shows new batch number] --> H
    I -- Cmd07 Accept --> O{Batch number entered}
    O -- no --> P[Error 01: batch number must not be blank] --> H
    O -- yes --> Q{Batch exists, NEW, current period, school authority, type 3}
    Q -- no --> R[Error 02, 03, 04, 05 or 08 on screen] --> H
    Q -- yes --> S{Exam period not blank, valid month, year in range}
    S -- no --> T[Error 06 or 07, or DAT506 year range message] --> H
    S -- yes --> U[Call SXM681 with user number, payroll period, exam period, batch number] --> H
```

---

## 6. Validation Rules

| ID | Where | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | (CLP) | SGM580 cancel code | Equals 'OK' | Program ends before any screen |
| V-002 | (startup) | SGMTRD record | Payroll processing day exists for current month | "Payroll Batch is NOT for Examiner Fee, Merge not allowed." (ERR,5 -- misused text) |
| V-003 | SCRN1 | Payroll Batch Number | Not zero | "Payroll Batch# must not be BLANK !" |
| V-004 | SCRN1 | STCPRH | Batch exists | "Payroll Batch does not exist." |
| V-005 | SCRN1 | Batch status | = 'N' (NEW) | "Batch# is not 'NEW Adjustment Batch', access not allowed!" |
| V-006 | SCRN1 | Batch payroll month vs current period | Equal | "Payroll Batch selected is not for current Payroll Period." |
| V-007 | SCRN1 | SGM527 school authority | User authorised for the school | "You have no authority to access the Payroll Batch !" |
| V-008 | SCRN1 | Batch transaction type | = '3' (Examiner Fee) | "Payroll Batch is NOT for Examiner Fee, Merge not allowed." |
| V-009 | SCRN1 | Exam Period | Not zero | "Exam Period must not be blank." |
| V-010 | SCRN1 | Exam Period as first-day-of-month date | Valid calendar date (SGM525) | "Exam Period not valid." |
| V-011 | SCRN1 | Exam Period year | Within configured range (DAT506) | DAT506 message, e.g. "Year MUST be within  xxxx and yyyy." |

---

## 7. Data Entities

### Adjustment Batch Header (STCPRH)

**Purpose:** Teacher Payroll Transaction Header -- one record per batch. Chained on the
batch number for every validation pass. Staged in _SUBPROGRAMS (STCPRH.pf).

### Teacher Payroll Processing Day (SGMTRD)

**Purpose:** Teacher Payroll/Royalty Processing Dates. Chained on the current year/month;
supplies the payroll processing day that decides whether the payroll period rolls forward.
Staged in _SUBPROGRAMS (SGMTRD.pf).

### Examiner Fee Source Data (read by SXM681)

**Purpose:** The satellite examiner fee records that SXM681 merges into the batch. File
name and layout: Unable to determine from source code (SXM681 not staged).

### System Options (OPTIONS, via DAT506)

**Purpose:** Holds the valid year range (from-year / to-year) used by DAT506 to reject an
exam period whose year is out of range. Staged in _SUBPROGRAMS (OPTIONS.pf, DAT506.rpg).

### Reference Files

- **MENUCTL:** screen control text (centered name, screen name). Staged in _SUBPROGRAMS.
  The chain's fail indicator is set but never tested (see Known Gaps).
- **SXM680FM:** the module display file (staged in this folder).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM680CL | Controller with the SGM580 gate | Available (staged in this folder) |
| SGM580 | Entry authorisation ('SCH', level 1, PRGNM 'SXM680') | Available (staged in _SUBPROGRAMS) |
| DAT508 | System date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| STC544 | Adjustment Batch Search (Cmd03) | Available (staged in _SUBPROGRAMS) |
| STC543 | Create Adjustment Batch (Cmd09, type '3') | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date validity check (Exam Period) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year range check (Exam Period) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School authority check | Available (staged in _SUBPROGRAMS) |
| SXM681 | Merge examiner fees into the batch (Cmd07) | **Not found** -- not staged; internals Unable to determine from source code. |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| MENUCTL | Read (CHAIN) | Screen text; fail indicator untested |
| SGMTRD | Read (CHAIN) | Payroll processing day for current month |
| STCPRH | Read (CHAIN) | Batch validation on every pass |
| SXM680FM | Workstation (EXFMT) | SCRN1 entry screen, SCRN2 window |

---

## 9. Security and Authorization

Entry: SXM680CL -> SGM580 with function group 'SCH', minimum level 1, program name
'SXM680'; a non-'OK' cancel code ends the program before any screen. The program name
matches the module name (no mismatch quirk). In-program: the SGM527 school-authority check
gates every validation pass (batch creation and the merge). SXM681's own checks: Unable to
determine from source code.

---

## 10. Error Messages

Compile-time ERR table ("ERR 1 10 60", 8 messages, all used), shown in the red ERROR
field on SCRN1 (line 19).

| ID | Message Text (verbatim) | When Shown |
|---|---|---|
| ERR,1 | "Payroll Batch# must not be BLANK !" | Batch number zero on Cmd07 (and inside CHKACC) |
| ERR,2 | "Batch# is not 'NEW Adjustment Batch', access not allowed!" | Batch status <> 'N' |
| ERR,3 | "You have no authority to access the Payroll Batch !" | SGM527 school authority fails |
| ERR,4 | "Payroll Batch selected is not for current Payroll Period." | Batch month <> current payroll period |
| ERR,5 | "Payroll Batch is NOT for Examiner Fee, Merge not allowed." | Batch type <> '3'; ALSO misused at startup when the SGMTRD record is missing |
| ERR,6 | "Exam Period must not be blank." | Exam period zero on Cmd07 |
| ERR,7 | "Exam Period not valid." | Exam period fails the SGM525 date check |
| ERR,8 | "Payroll Batch does not exist." | Batch number not found in STCPRH |

A year-range failure is reported with DAT506's own text (not from the ERR table).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| SXM681 not staged | The actual merge -- which examiner-fee records are picked up, amounts posted, and batch status changes -- is "Unable to determine from source code." | BR-007 |
| ERR,5 double duty | The "NOT for Examiner Fee" text is also shown at startup when the SGMTRD payroll-processing-day record for the current month is missing -- a misleading message for a different condition. | BR-002 |
| MENUCTL chain untested | The screen-text chain sets a fail indicator that is never tested; if the control record were ever missing the program would continue with blank screen text instead of failing clearly. | BR-002 area (startup) |
| SCRN2 template wording | The confirmation window says "You have created Teacher Adjustment" even though the batch created is type '3' Examiner Fee -- copy-paste residue from the teacher-adjustment family. | BR-005 |
| School number not traceable | The school number used for batch creation and the authority check is never assigned in the staged member; its origin is "Unable to determine from source code." | BR-009 |
| Double CHKACC on Accept | The five-part batch check runs twice on the Accept path (redundant I/O, no behavioural difference found). | BR-006 |
| +88 month rollover | The December-to-January rollover uses arithmetic (+88) -- fragile for migration. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Obtain SXM681 source** -- the merge itself is undocumented without it.
2. **Fix the startup SGMTRD-missing message** -- give it its own text instead of reusing
   the "NOT for Examiner Fee" message.
3. **Replace the SCRN2 wording** with examiner-fee-specific text.
4. **Test the MENUCTL chain** (or remove it) so a missing control record fails clearly.
5. **Clarify the school-number origin** (D-spec missing in staging) before migration.
6. **Replace the +88 rollover** with native date arithmetic.

---

*End of SXM680 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\SXM680CL_Merge_Satellite_Examiner_PayToBtch\SXM680FM.DSPF*
*Business rules traced to local staged source: SXM680.RPG, SXM680CL.CLP, plus staged references STCPRH.pf, SGMTRD.pf, MENUCTL.pf, OPTIONS.pf, DAT506.rpg, DAT507.rpg, DAT508.rpg, SGM525.rpg, SGM527.rpg, SGM580.rpg, STC543.rpg, STC544.rpg*
*Document standard: Business View v2 | December 2026*

## 9. User Stories

# Merge Satellite Examiner PayToBtch
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the Merge Satellite Examiner PayToBtch module (S699, SXM680), written in
plain business language. Acceptance criteria are traceable to the staged source
(SXM680.RPG, SXM680CL.CLP, SXM680FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S699 -- Merge Satellite Examiner PayToBtch |
| Primary Program | SXM680 |
| Controller | SXM680CL (SGM580 gate: function 'SCH', minimum level 1, program 'SXM680') |
| Menu | Music School Administration -- menu option "Merge Satellite Examiner PayToBtch" |
| Access Level | SGM580-gated entry plus SGM527 school-authority check on every pass |
| Source Files | 01_SOURCE_FILE\SXM680CL_Merge_Satellite_Examiner_PayToBtch\ (SXM680.RPG, SXM680CL.CLP, SXM680FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and batch selection | US-001, US-003, US-004 |
| Epic 2: Batch creation, merge and exit | US-002, US-005, US-006 |

## How to Access This Module

From the Music School Administration menu, select the option "Merge Satellite Examiner
PayToBtch". The controller SXM680CL authorises the user through SGM580 (function 'SCH',
minimum level 1); an unauthorised user sees no screen. The screen title reads "Merge
Satellite Examiner Fee To AdjBatch".

---

## Epic 1: Entry and batch selection

### US-001 | Merge satellite examiner fees for an exam period into an adjustment batch

**As a** school administration user,
**I want** to point an exam period's satellite examiner fees at a NEW Examiner Fee
adjustment batch,
**so that** the examiner fees flow into teacher payroll.

#### Acceptance Criteria

- On Accept, the batch number must not be blank, the batch must exist, its status must be
  'N' (NEW), its payroll month must equal the current payroll period, I must hold school
  authority for the batch's school, and its transaction type must be '3' (Examiner Fee).
- The exam period must not be blank, must be a valid year-month, and its year must be
  within the configured valid range.
- On success the merge program SXM681 is called with my user number, the payroll period,
  the exam period, and the batch number (its internals: Unable to determine from source
  code -- not staged).
- After the merge the screen re-displays for further use.
- Source: SXM680.RPG lines 121-181 (validations, accept gate, CALL SXM681).

### US-003 | Find an existing batch through the shared search

**As a** school administration user,
**I want** Cmd03 to open the shared batch search,
**so that** I can pick a batch I cannot remember the number of.

#### Acceptance Criteria

- Cmd03 calls STC544 in a loop with the batch number, the system year/month, and my user
  number; a picked number is validated and filled into the batch field.
- When the search ends without a pick, the screen flow continues with the current batch
  field value (a blank field is rejected on Accept).
- Source: SXM680.RPG lines 81-92.

### US-004 | Be blocked with clear reasons when the batch cannot be used

**As a** school administration user,
**I want** a specific message for each rejection reason,
**so that** I know what to fix.

#### Acceptance Criteria

- Messages: batch blank (ERR,1), not NEW (ERR,2), no school authority (ERR,3), wrong
  period (ERR,4), wrong type (ERR,5), exam period blank (ERR,6), exam period invalid
  (ERR,7), batch does not exist (ERR,8); a year-range failure shows DAT506's own text.
- Known defect: the missing-payroll-processing-day condition at startup reuses the ERR,5
  "NOT for Examiner Fee" text.
- Source: SXM680.RPG error table lines 239-246; usage lines 52, 122, 131, 154, 192-229.

---

## Epic 2: Batch creation, merge and exit

### US-002 | Create a fresh Examiner Fee batch for the merge

**As a** school administration user,
**I want** Cmd09 to create a new type-'3' Examiner Fee batch for the current payroll
period,
**so that** the examiner fees have their own payroll batch.

#### Acceptance Criteria

- Creation calls STC543 with my user number, the school number, the batch number, the
  current payroll period, status '1', new-record flag 'A', and batch type '3'.
- When the batch is created, the confirmation window SCRN2 shows the new batch number;
  Cmd07 closes it.
- Known gap: the window text reads "You have created Teacher Adjustment" (template
  wording, not examiner-fee-specific).
- Source: SXM680.RPG lines 95-118; SXM680FM.DSPF SCRN2 lines 69-84.

### US-005 | Be admitted only when authorised for the function and the school

**As a** system owner,
**I want** entry and merge gated by authorisation,
**so that** only users entitled to the function and to the school can merge.

#### Acceptance Criteria

- The controller calls SGM580 with function 'SCH', minimum level 1, and program name
  'SXM680'; a non-'OK' cancel code ends the program before any screen.
- On every validation pass SGM527 confirms my authority for the batch's school; a failure
  shows "You have no authority to access the Payroll Batch !".
- SXM681's own checks: Unable to determine from source code.
- Source: SXM680CL.CLP lines 20-27; SXM680.RPG lines 217-226.

### US-006 | Return to the menu without merging

**As a** school administration user,
**I want** Cmd01 to leave immediately,
**so that** I can back out before accepting.

#### Acceptance Criteria

- Cmd01 exits the program; no merge call is made.
- Source: SXM680.RPG line 77 (Cmd01 to END, SETON LR lines 183-184).

---

## Known Gaps and Business Risks

- SXM681 (the merge program) is NOT staged: merge behaviour is "Unable to determine from
  source code."
- The startup missing-processing-day condition reuses the ERR,5 "NOT for Examiner Fee"
  message.
- The school number used for creation and authority checks is not assigned in the staged
  member (origin: Unable to determine from source code).
- The MENUCTL screen-text chain fail indicator is set but never tested.

## Considerations for Modernisation

- Source SXM681 before migration; fix the reused ERR,5 startup message and the SCRN2
  template wording; clarify the school-number origin.

---

*End of SXM680 User Stories (Business View v2.0)*

## 9A. Embedded ERD (Business View)

# Merge Satellite Examiner PayToBtch
## Entity Relationship Diagram (Business View)

> **Module:** Merge Satellite Examiner PayToBtch (SXM680)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** STCPRH, SGMTRD, MENUCTL, OPTIONS, SXM680FM
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Adjustment Batch Header | STCPRH | Batch number | Merge target validation (exists / NEW / period / type 3) |
| Teacher Payroll Processing Day | SGMTRD | Year/month | Payroll-period roll-forward decision at startup |
| Examiner Fee Source Data | (read by SXM681; file unknown) | Unable to determine from source code | Records merged into the batch |
| System Control Questions | OPTIONS | Question number | Valid year range for the exam period (via DAT506) |
| Sales Team/Staff Record | TBLSTX (via SGM527; DDS not staged) | Unable to determine from source code | School-authority check before merge |
| Screen Control | MENUCTL | Control record | Screen text |
| Merge Screen | SXM680FM | -- | Display file (SCRN1, SCRN2 window) |

## 2. ERD Diagrams

### Figure 4 -- Merge to Adjustment Batch (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER ||--o{ ADJUSTMENT_BATCH_DETAIL : "contains"
    EXAMINER_FEE_SOURCE_DATA }o--|| ADJUSTMENT_BATCH_HEADER : "merged into by SXM681"
    TEACHER_PAYROLL_PROCESSING_DAY ||--|| ADJUSTMENT_BATCH_HEADER : "sets payroll period"
    SYSTEM_CONTROL_QUESTIONS ||--|| EXAMINER_FEE_SOURCE_DATA : "limits exam year range"
    SALES_TEAM_STAFF_RECORD ||--o{ ADJUSTMENT_BATCH_HEADER : "authorises school access"
    ADJUSTMENT_BATCH_HEADER {
        number BatchNumber
        number SchoolNumber
        number PayrollMonth
        string Status
        string TransactionType
        string Creator
    }
    TEACHER_PAYROLL_PROCESSING_DAY {
        number YearMonth
        number PayrollProcessingDay
    }
    EXAMINER_FEE_SOURCE_DATA {
        string Layout unknown, SXM681 not staged
    }
    SYSTEM_CONTROL_QUESTIONS {
        number QuestionNumber
        string Description
    }
```

## 3. Entity Definitions

### 3.1 Adjustment Batch Header (STCPRH)

Definition staged in _SUBPROGRAMS (STCPRH.pf). "Teacher Payroll Transaction Header", one
record per batch, UNIQUE keyed on the batch number. Fields referenced here:

| Field | Type | Business meaning |
|---|---|---|
| STPNUM | packed(8,0) | Teacher Payroll Batch Number -- CHAIN key |
| STRNUM | packed(3,0) | School number of the batch |
| STPMTH | packed(6,0) | Teacher Payroll Month, YYYYMM -- must equal the current payroll period |
| STPBAM | packed(9,2) | Batch amount (maintained by the merge program) |
| STPTYP | char(1) | Payroll Transaction Type ('3' = Examiner Fee) |
| STPSTS | char(1) | Transaction Status ('N' = NEW) |
| STPCID | char(5) | Created By |
| STPCDT / STPCTI | -- | Created Date / Time |
| STPAID / STPADT / STPATI | -- | Approved By / Date / Time |
| STPPDT / STPPTI | -- | Processed Date / Time |

### 3.2 Teacher Payroll Processing Day (SGMTRD)

Definition staged in _SUBPROGRAMS (SGMTRD.pf). "Teacher Payroll/Royalty Processing Dates
File", keyed on the processing year/month.

| Field | Type | Business meaning |
|---|---|---|
| SGMYMN | packed(6,0) | Processing Yr/Mth -- CHAIN key |
| SGMPRD | packed(2,0) | Payroll Processing Day -- day of month; payroll period rolls forward when today is at or past this day |
| SGMRYD | packed(2,0) | Royalty Processing Day |

### 3.3 Examiner Fee Source Data (SXM681)

The satellite examiner fee records that SXM681 merges into the batch. SXM681 is not
staged; file name and layout: Unable to determine from source code.

### 3.4 System Control Questions (OPTIONS, via DAT506)

Definition staged in _SUBPROGRAMS (OPTIONS.pf). A question-style control table
(question number, description, status, numeric/alpha values). DAT506 (staged) chains it
and reads the from-year and to-year out of the record layout to validate that the exam
period's year is within range; its message text ("Year MUST be within ... and ...") is
taken from the same record.

### 3.5 Sales Team/Staff Record (TBLSTX, via SGM527)

SGM527 (staged) performs the school-authority check; its change history states the check
reads the sales team/staff file (TBLSTX) only. The TBLSTX definition is not staged;
layout: Unable to determine from source code.

### 3.6 Screen Control (MENUCTL) and Merge Screen (SXM680FM)

MENUCTL (staged) supplies the centered system name and screen name shown at the top of
SCRN1; its chain fail indicator is set but never tested in SXM680. SXM680FM (staged in
this folder) defines SCRN1 (24x80 workstation record with KEEP) and the SCRN2 10x40
confirmation window.

## 4. Relationship Descriptions

- One **Adjustment Batch Header** groups the batch's detail lines (STCPRD-style detail
  files are not touched directly by SXM680; SXM681 performs the merge writing).
- The **Teacher Payroll Processing Day** record for the current month decides whether the
  payroll period shown on the screen is the current month or the next month.
- The **Examiner Fee Source Data** is merged by SXM681 from the exam period into the
  batch's payroll period (behaviour: Unable to determine from source code).
- The **System Control Questions** table supplies the valid year range checked against the
  user-entered exam period.
- The **Sales Team/Staff Record** authorises the user for the batch's school before the
  merge.

## 5. Key Design Notes

1. SXM680 itself never writes to any file: creation is delegated to STC543 and merging to
   SXM681.
2. The batch header is chained (not set/relative reads) on every validation pass; the
   same five-part check runs twice on the Accept path.
3. The exam period is validated by building the first day of its month and reusing the
   generic date (SGM525) and year-range (DAT506) utilities.
4. The +88 arithmetic rolls December to January in the payroll-period calculation.

## 6. Known Gaps and Migration Notes

- SXM681 (merge writer) is not staged; the Examiner Fee Source Data entity is therefore
  undefined.
- TBLSTX (school-authority source inside SGM527) is not staged.
- The SXM680.RPG staged member carries no D-specs; work-field definitions (including the
  school number) are Unable to determine from source code.
- STCPRH, SGMTRD, MENUCTL, OPTIONS, and the utility programs are staged in
  _SUBPROGRAMS.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SXM680 (S699) from staged source |

## 10. Validation Rules

| ID | Where | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | (CLP) | SGM580 cancel code | Equals 'OK' | Program ends before any screen |
| V-002 | (startup) | SGMTRD record | Payroll processing day exists for current month | "Payroll Batch is NOT for Examiner Fee, Merge not allowed." (ERR,5 -- misused text) |
| V-003 | SCRN1 | Payroll Batch Number | Not zero | "Payroll Batch# must not be BLANK !" |
| V-004 | SCRN1 | STCPRH | Batch exists | "Payroll Batch does not exist." |
| V-005 | SCRN1 | Batch status | = 'N' (NEW) | "Batch# is not 'NEW Adjustment Batch', access not allowed!" |
| V-006 | SCRN1 | Batch payroll month vs current period | Equal | "Payroll Batch selected is not for current Payroll Period." |
| V-007 | SCRN1 | SGM527 school authority | User authorised for the school | "You have no authority to access the Payroll Batch !" |
| V-008 | SCRN1 | Batch transaction type | = '3' (Examiner Fee) | "Payroll Batch is NOT for Examiner Fee, Merge not allowed." |
| V-009 | SCRN1 | Exam Period | Not zero | "Exam Period must not be blank." |
| V-010 | SCRN1 | Exam Period as first-day-of-month date | Valid calendar date (SGM525) | "Exam Period not valid." |
| V-011 | SCRN1 | Exam Period year | Within configured range (DAT506) | DAT506 message, e.g. "Year MUST be within  xxxx and yyyy." |

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Payroll period (Teacher Payrol Yr/Mth) | Derived display | Current payroll period, rolled forward past the processing day |
| Payroll Batch Number | Input field | Merge target batch |
| Exam Period | Input field | Exam year/month whose satellite examiner fees are merged |
| Batch create delegate | Program call | STC543 (type '3') |
| Merge delegate | Program call | SXM681 (not staged) |

## 12. Database Analysis

### 12.1 STCPRH -- Adjustment Batch Header

Chained on the batch number on every validation pass (existence, status, period, type).
Staged in _SUBPROGRAMS (STCPRH.pf); UNIQUE keyed on the batch number.

### 12.2 SGMTRD -- Teacher Payroll Processing Day

Chained once at startup on the current year/month; supplies the payroll processing day
used for the period roll-forward. Staged in _SUBPROGRAMS (SGMTRD.pf).

### 12.3 MENUCTL, OPTIONS, SXM680FM

MENUCTL: chained at startup for the centered system name and screen name (fail indicator
untested); staged in _SUBPROGRAMS. OPTIONS: not accessed directly by SXM680 -- chained
inside DAT506 for the valid year range; staged in _SUBPROGRAMS. SXM680FM: the workstation
display file (staged in this folder).

### 12.1.1 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be rendered separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER ||--o{ ADJUSTMENT_BATCH_DETAIL : "contains"
    EXAMINER_FEE_SOURCE_DATA }o--|| ADJUSTMENT_BATCH_HEADER : "merged into by SXM681"
    ADJUSTMENT_BATCH_HEADER {
        number BatchNumber
        number PayrollMonth
        string Status
        string TransactionType
    }
```

## 13. Data Flow

Controller (user profile, SGM580) -> RPG startup (DAT508/DAT507 date, SGMTRD processing
day, payroll period) -> SCRN1 -> STC544 search or STC543 creation -> CHKACC against
STCPRH (+ SGM527 authority) -> SGM525/DAT506 exam-period checks (OPTIONS via DAT506) ->
SXM681 (internal number, payroll period, exam period, batch number).

## 14. User Interface Analysis

### SCRN1 -- Merge Satellite Examiner Fee To AdjBatch

24x80 workstation record, KEEP. Centered system name and screen name from MENUCTL.
Date/Time labels at top right with the highlighted system Date (DD/MM/YYYY word edit).
Red ERROR line (60 chars, line 19). "Teacher Payrol Yr/Mth:" label with the payroll
period displayed (Z-edit, "( YYYYMM )" hint) -- display only. "Payroll Batch Number.:"
input (Z-edit; required and protected display attributes raised by an error indicator,
cleared on each redisplay). "Exam Period..........:" input (Z-edit, YYYYMM; required and
protected display attributes raised by an error indicator). Help: Cmd 01 = Return,
Cmd 03 = SearchBatch#, Cmd 07 = Accept, Cmd 09 = CrtNewBatch#.

### SCRN2 -- Batch Created Window

10x40 window at row 4, column 2 with a character border; "You have created Teacher
Adjustment" (template wording -- the batch is type '3' Examiner Fee); "Batch# :" with the
new batch number highlighted; Cmd 07 = to Continue.

## 15. Reports

None.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Entry authorisation ('SCH', level 1, PRGNM 'SXM680') | Available (staged in _SUBPROGRAMS) |
| DAT508 | System date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| STC544 | Adjustment Batch Search (Cmd03) | Available (staged in _SUBPROGRAMS) |
| STC543 | Create Adjustment Batch (Cmd09, type '3') | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date validity check (Exam Period) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year range check (Exam Period) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School authority check | Available (staged in _SUBPROGRAMS) |
| SXM681 | Merge examiner fees into the batch (Cmd07) | **Not found** -- Unable to determine from source code. |

### 16.2 Display Files

SXM680FM (SCRN1, SCRN2 window). MENUCTL supplies shared screen text.

## 17. Error Handling

Compile-time ERR table ("ERR 1 10 60") with 8 messages, all used. The error field is the
red 60-char line on SCRN1; it is cleared on every redisplay. The batch-number field's
required/protected display attributes are raised on batch errors and cleared on each
redisplay; the exam-period field's are raised on exam-period errors. ERR,5 serves two
conditions (batch type '3' check and the startup SGMTRD miss). A year-range failure is
reported with DAT506's own message text written into the error field.

## 18. Security

Entry: SXM680CL -> SGM580 with function group 'SCH', minimum level 1, program name
'SXM680'; a non-'OK' cancel code ends the program before any screen. The program name
matches the module name (no SGM664CL-style mismatch). In-program: SGM527 school-authority
check on every validation pass (batch creation and merge). SXM681's own checks: Unable to
determine from source code.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be rendered separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu option] --> CLP[SXM680CL]
    CLP --> SGM580[SGM580]
    CLP --> RPG[SXM680]
    RPG --> D508[DAT508]
    RPG --> D507[DAT507]
    RPG --> SRCH[STC544]
    RPG --> CRT[STC543]
    RPG --> D525[SGM525]
    RPG --> D506[DAT506]
    RPG --> AUTH[SGM527]
    RPG --> MRG[SXM681 -- not staged]
```

| Caller | Callee | Purpose |
|---|---|---|
| SXM680CL | SGM580 | Entry authorisation |
| SXM680CL | SXM680 | Main program with the internal number |
| SXM680 | DAT508 / DAT507 | Date utilities |
| SXM680 | STC544 | Batch search |
| SXM680 | STC543 | Batch create (type 3) |
| SXM680 | SGM525 / DAT506 | Exam-period date and year-range validation |
| SXM680 | SGM527 | School authority check |
| SXM680 | SXM681 | Merge (not staged) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SXM680CL[SXM680CL.CLP] --> SGM580P[SGM580]
    SXM680CL --> SXM680R[SXM680.RPG]
    SXM680R --> DSPF[SXM680FM.DSPF]
    SXM680R --> MENUCTL[MENUCTL]
    SXM680R --> SGMTRD[SGMTRD]
    SXM680R --> STCPRH[STCPRH]
    SXM680R --> DEPS[STC544 / STC543 / SXM681]
```

## 21. Logical Architecture

Presentation: SXM680FM. Application: SXM680CL (authorisation gate) + SXM680 (startup
defaults, command routing, validations). Delegation: STC544 (search), STC543 (create),
SXM681 (merge); utilities DAT508/DAT507 (dates), SGM525 (date validity), DAT506 (year
range), SGM527 (school authority). Data: STCPRH, SGMTRD, MENUCTL, OPTIONS (via DAT506).

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1 | Process flow | section 5.2 |
| fig2 | Component dependency | section 20 |
| fig3 | Call hierarchy | section 19 |
| fig4 | ERD | sections 9A / 12.1.1 |

## 23. Technical Observations

### 23.1 Code Complexity

Low-medium -- one screen set, one subroutine (CHKACC), linear command handling. The
notable points are the double CHKACC on the Accept path, the reused ERR,5 startup
message, and the untested MENUCTL chain fail indicator.

### 23.2 Notable Patterns

- +88 arithmetic month rollover for the payroll period.
- ERR,5 text serving two distinct conditions (type check; SGMTRD miss at startup).
- The work-date template area (three overlaid subfields) reused codebase-wide; the day
  subfield is fixed to 01 to build the first day of the exam month.
- The accept-key gate before the merge call (defensive: only the Cmd07 path can reach it).
- The SCRN2 confirmation window with generic "Teacher Adjustment" wording -- template
  residue from the teacher-adjustment merge family.

### 23.3 Missing Documentation

- SXM681 source is not staged; the merge behaviour and the examiner-fee source file are
  undocumented.
- The staged SXM680.RPG carries no D-specs; work-field definitions (including the school
  number used for creation and authority checks) are Unable to determine from source
  code.
- TBLSTX (school-authority source inside SGM527) is not staged.

### 23.4 Commented-out / removed code

No col-7 '-' commented-out code lines exist in the staged SXM680.RPG (64 col-7 '*'
comment lines out of 246); nothing to report. The copy-paste residue (SCRN2 template
text, ERR,5 reuse) suggests derivation from the teacher-adjustment merge family.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| STCPRH | Available (staged in _SUBPROGRAMS) |
| SGMTRD | Available (staged in _SUBPROGRAMS) |
| MENUCTL | Available (CTLSRC; staged in _SUBPROGRAMS) |
| OPTIONS | Available (staged in _SUBPROGRAMS) -- accessed via DAT506 |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM680 | Available (staged in this folder) |
| SXM680CL | Available (staged in this folder) |
| SGM580 | Available (staged in _SUBPROGRAMS) |
| DAT508 | Available (staged in _SUBPROGRAMS) |
| DAT507 | Available (CTLSRC; staged in _SUBPROGRAMS) |
| STC544 | Available (staged in _SUBPROGRAMS) |
| STC543 | Available (staged in _SUBPROGRAMS) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| DAT506 | Available (staged in _SUBPROGRAMS) |
| SGM527 | Available (staged in _SUBPROGRAMS) |
| SXM681 | **Not found** |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM680FM | Available (staged in this folder) |

### A.4 Printer Files

None.

### A.5 Summary

4 database files, 11 programs (including the controller; SXM681 not found), 1 display
file. Not found: SXM681.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM680.RPG | 246 | 01_SOURCE_FILE\SXM680CL_Merge_Satellite_Examiner_PayToBtch\ (full text in staged source folder) |
| SXM680CL.CLP | 29 | same folder |
| SXM680FM.DSPF | 84 | same folder |

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial FS for S699 (SXM680) from staged source, per S601-S765 batch build instructions |

## Appendix D: Program Call Matrix

### SXM680CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Entry authorisation | _SUBPROGRAMS |
| SXM680 | Main program | this folder |

### SXM680.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date | _SUBPROGRAMS |
| DAT507 | Date conversion | CTLSRC / _SUBPROGRAMS |
| STC544 | Batch search | _SUBPROGRAMS |
| STC543 | Batch create (type 3) | _SUBPROGRAMS |
| SGM525 | Date validity check | _SUBPROGRAMS |
| DAT506 | Year range check | _SUBPROGRAMS |
| SGM527 | School authority check | _SUBPROGRAMS |
| SXM681 | Merge examiner fees | Not found |

---

*End of SXM680 Functional Specification (Business View v2.0) -- Module S699*

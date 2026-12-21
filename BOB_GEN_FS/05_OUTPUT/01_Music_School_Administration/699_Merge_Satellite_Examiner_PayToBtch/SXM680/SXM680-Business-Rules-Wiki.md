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

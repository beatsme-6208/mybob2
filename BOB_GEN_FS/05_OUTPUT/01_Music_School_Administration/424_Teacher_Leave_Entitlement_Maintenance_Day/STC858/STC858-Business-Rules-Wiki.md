# Teacher Leave Entitlement Maintenance Day
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Leave Entitlement Maintenance Day module (STC858, no CLP wrapper) in plain business
language. It is intended for business stakeholders, system analysts, testers, and anyone
planning migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine
from source code" indicate areas where the source does not provide sufficient evidence
to make a definitive claim.

**Staged source references:** STC858.RPG (932 lines), STC858FM.DSPF (161 lines, record
formats SCRN1 and SCRN2) -- confirmed from local read of
01_SOURCE_FILE\STC858_Teacher_Leave_Entitlement_Maintenance_Day\. Callee sources STC501,
STC770 (staged module folder), SST508, SGM525, TBLF04 and the date utilities
(DAT508/DAT507/DAT506/DAT505/DATCHG/DATE02/DATE06/DAT512) confirmed from the local
staged sources. STC841 (leave type search) was NOT found in staging.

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

The Teacher Leave Entitlement Maintenance Day module maintains day-based teacher leave
entitlement records for the Education (EDU) department. A teacher's day-based
entitlement is stored as a period (start date to end date) with a number of days, plus
one monthly detail row per calendar month the period spans, plus a summary entitlement
balance row. The user enters a teacher number and a leave type (day unit of measure
only), and either loads an existing entitlement period (Cmd07 after Cmd04 search, or
typed keys) or adds a new one (Cmd09). New records are validated (active teacher, valid
day-based authorised leave type, valid non-overlapping date period), then saved with an
immediate approve stamp, a generated entitlement balance row, and generated monthly
detail rows. Existing records can be voided (Cmd06) when they start today or later (and
are not already void) or are waiting for approval; voiding marks the header and the
monthly details void and deletes the entitlement balance row.

The program header identifies it as "Teacher Leave Entitlement Mtd (Day) -EDU", written
by Janice Tay on 30 Apr 2019, with two logged amendments: "141220 TAYLH Skip check 'CC'
& 'LA'" and "060821 TAYLH Do not allow multi rec for same month".

| Property | Value |
|---|---|
| Module Name | Teacher Leave Entitlement Maintenance Day |
| Primary Program | STC858 |
| Controller | None -- no CLP wrapper; called directly from the menu/job |
| Screen File | STC858FM |
| DDS Record Formats | SCRN1 (key entry / search), SCRN2 (entitlement detail / maintenance) |
| Primary Database Files | STCMLH (entitlement period header, update), STCMLD (monthly entitlement detail, update), STCETL (entitlement balance summary, write/delete) |
| Reference Files | STCLVT (leave type master), STCMST (teacher master), EDUUSR (education users), MENUPRF (menu user profile), MENUCTL (system control), STCMLDL1 (logical over the monthly detail file) |
| Business Area | Music School Administration -- Teacher Leave / Entitlement (EDU) |

---

## 2. How to Access This Module

There is NO CLP wrapper: the program is called directly from the menu/job. Per the batch
documentation rules: "No CLP wrapper -- called directly from the menu/job; authorisation
enforced by the calling menu and IBM i object authority." The program itself performs no
authorisation-program call (no SGM580, no GETUSR). Instead, at start-up it reads the
menu user profile for the running job user (to obtain the staff/user number used on all
audit stamps) and checks the education-user file (to flag whether the running user is an
EDU user -- see BR-002).

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the teacher leave menu area |
| 3 | Select the Teacher Leave Entitlement Maintenance Day option |
| 4 | The program opens directly on the key-entry screen (no silent auth check) |

---

## 3. User Stories

Full stories with acceptance criteria are in `STC858-User-Stories.md`.

1. US-001 -- Add a new day-based leave entitlement for a teacher
2. US-002 -- Find the teacher and leave type through the shared searches
3. US-003 -- Rely on automatic day-count calculation and period validation
4. US-004 -- Locate an existing entitlement through the entitlement enquiry
5. US-005 -- Load an existing entitlement record for display and audit viewing
6. US-006 -- Void an entitlement record
7. US-007 -- Keep a full audit trail of who created, approved, and voided each record

---

## 4. Business Rules

### BR-001: No CLP Wrapper -- Direct Call, No In-Program Authorisation Gate

**Rule:** The module has no CLP controller. It is called directly from the menu/job and
performs no authorisation-program call of its own. Entry is governed by the calling menu
and IBM i object authority. The program does read the menu user profile for the running
job user (user number defaults to zero when no profile exists) and uses it for all audit
stamps.

Source: STC858.RPG F-specs/I-specs (no controller member staged); lines 78-84 and
99-101 (CHAIN MENUPRF by job user id, MENUSR into the audit user number, 0 when the
profile record is not found).

### BR-002: Day-Based Leave Types Are Restricted to EDU-Authorised Users

**Rule:** A leave type is accepted for this module only when all of the following hold:
its unit of measure is "D" (Days), its authorised user group is "E", and the running
user exists in the education-user file (EDU flag set at start-up). Otherwise the program
shows "You are not authorised to access/approve this leave type." The start-up check
chains the education-user file by the job user's staff number taken from the menu user
profile.

Source: STC858.RPG lines 82-84 (EDU flag set when the job user is found in EDUUSR),
lines 210-218 and 430-438 (unit of measure = D AND authorised user group = E AND EDU
flag, else error 13); STCLVT.pf (SLVUOM D=Days/H=Hours, SLVAUG = Authorised User Group).

### BR-003: Leave Type Must Exist and Be Active

**Rule:** The leave type must not be blank (error 11) and must exist in the leave type
master with status "A" (error 12 otherwise). On the key-entry screen the program also
rejects a found-but-inactive record. When a leave type is chosen through the Cmd02
search, its description is displayed next to the code; an unknown code leaves the
description blank and is rejected by the subsequent validation.

Source: STC858.RPG lines 114-127 (Cmd02 search via STC841, description fill, chain
STCLVT with status "A"), lines 190-220 (SCRN1 validation incl. status "A" test at line
204), lines 416-440 (SCRN2 validation for new records).

### BR-004: Teacher Must Exist and Be Active

**Rule:** The teacher number must not be zero (error 3) and must exist in the teacher
master (error 1 otherwise). If the teacher's quit date is a real date on or before
today, the program rejects the record with "Teacher is no longer ACTIVE." (error 2).
The teacher's display name is resolved by concatenating the three teacher-master name
parts into a 40-character name.

Source: STC858.RPG lines 224-245 (SCRN1) and 442-465 (SCRN2 new-record path); RTRNAM
subroutine lines 727-735 (CALL SST508 with the three name parts, result into the
display name field).

### BR-005: Start Date Is Mandatory and Must Be a Valid Date

**Rule:** The leave start date must not be blank (error 5). It is checked for valid date
format (shared date-format validator; error 6 on failure) and for an acceptable year
range (shared year-range utility, which writes its own error text). The date is then
converted to the internal year-month-day form and its year/month derived for the
entitlement keys.

Source: STC858.RPG lines 247-282 (SCRN1) and 473-508 (SCRN2): blank check, CALL SGM525,
CALL DAT506, CALL DAT507 conversion, year/month derived by division by 100.

### BR-006: End Date Is Mandatory (Validation Path) and Must Not Precede the Start Date

**Rule:** On the validation path the end date ("Until") must not be blank (error 7),
must pass the same date-format (error 6 on failure) and year-range checks, and the
start date must not be after the end date (error 9, which highlights both date fields).
Note: the SCRN1 pre-validation block checks only the start date; the end-date checks run
on the SCRN2 validation block.

Source: STC858.RPG lines 468-550 (VALDAT block): end-date blank check with error 7,
SGM525 format check reusing error 6, DAT506 year-range check, start <= end test with
error 9.

### BR-007: New Periods Must Not Overlap an Existing Non-Void Entitlement

**Rule:** Before saving, the program scans every entitlement header record of the same
teacher (read forward from the teacher number). It skips records of leave type "CC" or
"LA", skips the record being edited (same start and end year/month, edit mode), and
skips void records. If the new period overlaps an existing record -- defined as the new
start date falling inside an existing record's period, or the new end date falling
inside an existing record's period -- the save is rejected with "Leave entitlement
created overlapping with other rec." (error 10). Note: a new period that completely
contains an existing record is NOT detected by this test (based on code analysis, the
test only checks whether the new start or new end lies within an existing record).

Source: STC858.RPG lines 565-599 (SETLL/READE scan on STCMLH by teacher number; CC/LA
skip lines 571-575 stamped 14120C; self-record skip lines 577-582; void skip lines
583-586; overlap test lines 588-596 with error 10).

### BR-008: Only One Entitlement Per Teacher, Leave Type and Month (Except CC/LA)

**Rule:** Per the 060821 amendment ("Do not allow multi rec for same month"), the
program checks the monthly entitlement detail file for an existing record with the same
teacher, leave type and start date. If one exists, the save is rejected with "Leave
entitlement for the same month exist." (error 16) -- except when the leave type is "CC"
or "LA", which are exempt per the 141220 amendment ("Skip check 'CC' & 'LA'"). The
physical/logical file definitions of the detail file and its logical are not staged; the
exact key ordering of the logical is Unable to determine from source code.

Source: STC858.RPG lines 552-563 (CHAIN STCMLDL1 on teacher + leave type + start date,
stamp 06081C; CC/LA skip), lines 15-16 (F-spec for STCMLDL1 with rename keyword),
header change log lines 8-9.

### BR-009: Number of Days Is Auto-Calculated; It Cannot Be Zero or Exceed the Entitlement

**Rule:** When adding a new record the number of days is always recalculated as the
inclusive calendar-day count between the start and end dates (shared date-arithmetic
utility plus one), overwriting anything typed. A zero result is rejected ("No. Of Days
cannot be zero.", error 14). When a value already exists (edit path), the entered/loaded
day count must not exceed the stored entitlement ("No. Of Days cannot be > no. of days
calculated.", error 15). On existing records the day-count field is protected on the
screen (display-only).

Source: STC858.RPG lines 601-610 (recalculation when day count or entitlement is zero;
GETDAY subroutine lines 739-797: DAT507/DAT505/DATCHG conversions + CALL DATE02, result
+ 1), lines 612-622 (zero and greater-than checks); STC858FM.DSPF SCRN2 line 146-150
(WDAY protected under the existing-record indicator).

### BR-010: New Records Are Saved Immediately with an Approve Stamp

**Rule:** When a new record is accepted (Cmd07), the program: (1) writes the entitlement
period header with status "W" (waiting) and the running user's creation audit; (2) if no
entitlement balance row exists for the teacher/leave-type/start-month key, creates it
with entitlement = balance = the day count and all utilisation counters (utilised,
pending, carried forward, adjustment, pre-allocated, date fields) zero, stamped with the
creation and update audit; (3) generates one monthly detail row per calendar month the
period spans -- the first month carries the actual start date and the full day count,
later months start on the first of the month with zero days, each capped at the period
end date, each carrying the leave type's payroll attributes (pay-class commission,
deduct teacher pay, paid reliever) and status "A"; (4) re-reads the header and updates
it to status "A" with an approval stamp (approver = running user). On a header write
error the program retries the write indefinitely.

Source: STC858.RPG lines 649-674 (Cmd07 new-record write, status "W", error 86 -> RETRY
loop, line 672), lines 678-720 (WRTETL: STCETL creation lines 681-705, CRTMLD subroutine
call line 706, header approve update to "A" with approval audit lines 707-719),
CRTMLD subroutine lines 801-875.

### BR-011: Void Is Limited to Records Starting Today or Later, or Waiting for Approval

**Rule:** Cmd06 (Void) is offered on the detail screen only for an existing record whose
start date is on or after today and which is not already void, or whose status is "W".
Voiding sets the header status to "V" with the void audit (user/date/time), reads and
marks the monthly detail records under the same key as "V" with the void audit, and
DELETES the entitlement balance row for the teacher/leave-type/start-month. The program
then returns to the key-entry screen. The exact selection extent of the detail records
(the logical/physical key definition of STCMLD/STCMLDL1 is not staged) is Unable to
determine from source code.

Source: STC858.RPG lines 378-409 (Cmd06 block: condition lines 383-385, header void
update lines 386-390, detail read/update loop lines 392-401, STCETL delete lines
403-404), lines 324-335 (the same condition plus "entitlement equals balance" gates the
void-allowed flag when a record is loaded).

### BR-012: Existing Records Cannot Be Edited In Place

**Rule:** When an existing record is loaded, the detail screen's data fields are
protected (display-only); only Cmd01 (return) and, when allowed, Cmd06 (Void) are
active. Cmd07 on an existing record re-runs the validation block and then ends the
program -- there is no update path for an existing header in the source. Because the
same-month detail check (BR-008) also runs on this path, accepting a loaded non-CC/LA
record is expected to be rejected with error 16 by its own existing detail row (based on
code analysis; the unstaged logical's key ordering is Unable to determine from source
code).

Source: STC858FM.DSPF SCRN2 lines 111-150 (fields protected under the existing-record
indicator; CF02/CF03/CF07 active only under the new-record indicator; CF06 under
existing + void-allowed indicators); STC858.RPG lines 470-471 (validation runs for new
or loaded records), lines 650 and 680 (write blocks gated on the new-record indicator),
lines 722-723 (end-of-program tag reached when no write path applies).

### BR-013: Cmd04 Locates an Entitlement Through the Entitlement Enquiry

**Rule:** Cmd04 opens the Teacher Leave Entitlement Enquiry (STC770) called directly
(selection mode: the user marks a row). The enquiry returns the chosen row's teacher
number, entitlement start year/month and leave type. The program then reads the
teacher's entitlement headers and picks the record whose period contains the returned
start year/month; that record's start date is loaded and the normal validation/display
flow continues. If nothing matches, the start date stays zero and validation reports the
missing/invalid keys.

Source: STC858.RPG lines 143-176 (Cmd04 block: CALL STC770 with teacher number in/out,
start YM, leave type in/out; SETLL/READE scan on STCMLH by teacher + leave type; period
containment test on start/end year/month; date conversion for display).

### BR-014: The Loaded Record's Status Is Shown as a Description

**Rule:** When an existing record is loaded, its status code is converted to a
description through the shared code-table lookup (table name "SMLSTS") and displayed at
the top of the detail screen. The entitlement's start/end dates, year/months, day count
and stored entitlement are loaded into the screen fields for display.

Source: STC858.RPG lines 293-336 (GETREC block: TBLF04 call with table "SMLSTS" lines
296-305, field loads lines 306-322).

### BR-015: All Writes Carry a Full Audit Trail

**Rule:** Every write stamps the running user's number (taken from the menu user profile
at start-up; zero when no profile exists), the current date and the current time:
creation audit on insert, update audit on every update, and a separate approval audit
and void audit on the header. The monthly details carry the update and void audits.

Source: STC858.RPG lines 648-671 (creation/update stamps on header write), lines
707-716 (approval stamps), lines 386-399 (void stamps on header and details), lines
695-700 (STCETL creation/update stamps), lines 864-867 (detail stamps).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start - called directly from the menu] --> B[Read system control header and screen date]
    B --> C[Resolve user number from menu user profile and set EDU flag from education user file]
    C --> D[Display key entry screen SCRN1]
    D --> E{User action}
    E -->|Cmd02 Leave Type| F[Open leave type search STC841 and fill description]
    E -->|Cmd03 Search Teacher| G[Open common teacher search STC501 and fill name]
    E -->|Cmd04 Search Leave Entitlement| H[Open entitlement enquiry STC770 and load matching period start date]
    E -->|Cmd09 Add Rec| I[Clear fields, set new-record mode, go to detail screen SCRN2]
    E -->|Cmd07 Accept| J[Validate teacher, leave type, start date]
    F --> D
    G --> D
    H --> J
    J -->|Keys complete and valid| K[Load existing entitlement header if one matches exactly]
    K --> L[Display detail screen SCRN2]
    I --> L
    L --> M{User action on SCRN2}
    M -->|Cmd01| N[Re-initialise and return to key entry screen]
    M -->|Cmd07 on new record| O[Validate dates and day count]
    O --> P[Write header status W, create entitlement balance row, generate monthly details, approve header status A]
    P --> D
    M -->|Cmd06 Void on eligible existing record| Q[Set header and monthly details void, delete entitlement balance row]
    Q --> D
    M -->|Cmd07 on existing record| R[Re-validation only - no update path in source, program ends]
```

**Figure 1:** STC858 Teacher Leave Entitlement Maintenance Day -- main process flow.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Leave Type | Not blank; exists in leave type master with status "A"; unit of measure = D; authorised user group = E; running user is an EDU user | Error 11 (blank), 12 (not found/inactive), or 13 (not authorised); screen redisplays |
| V-002 | SCRN1 / SCRN2 | Teacher Number | Not zero; exists in teacher master; quit date is zero or after today | Error 3 (blank), 1 (not found), or 2 (no longer active); screen redisplays |
| V-003 | SCRN1 / SCRN2 | Leave Start From | Not blank; valid date format; acceptable year range | Error 5 (blank) or 6 (format); year-range utility shows its own message |
| V-004 | SCRN2 | Until (End Date) | Not blank; valid date format; acceptable year range; start date not after end date | Error 7 (blank) or 6 (format); error 9 with both date fields highlighted |
| V-005 | SCRN2 | Same-month detail | No monthly detail exists for the same teacher + leave type + start date (CC and LA exempt) | Error 16; screen redisplays |
| V-006 | SCRN2 | Overlap | New period does not start or end inside an existing non-void entitlement of the same teacher (self-record skipped in edit mode) | Error 10; screen redisplays |
| V-007 | SCRN2 | No. Of Days | Not zero; not greater than the stored entitlement (new records: auto-calculated from the date span) | Error 14 (zero) or 15 (too large); screen redisplays |
| V-008 | SCRN2 | New-record existence | For a new record, no entitlement header may already exist for the exact teacher + leave type + start date | Error 4; screen redisplays |
| V-009 | SCRN2 | Loaded-record existence | For an existing record being accepted, the header must still exist for the loaded keys | Error 8; screen redisplays |

---

## 7. Data Entities

### Entitlement Period Header (STCMLH)

**Purpose:** One record per teacher leave entitlement period (teacher, leave type, start
date, end date), with status (W = waiting, A = approved, V = void) and full creation /
update / approval / void audit. Not staged; fields documented from program usage.

| Business Field Name | Description |
|---|---|
| Teacher Number | The teacher the entitlement belongs to (5-digit) |
| Leave Type | 2-character leave type code |
| Start Date / End Date | The entitlement period (8-digit dates; year/month derived by division) |
| Unit of Measure | D (days) |
| No. Of Days Entitled | The entitlement day count |
| Status | W / A / V |
| Created / Updated / Approved / Void audit | User number, date, time for each event |

Source: field usage in STC858.RPG (SMLTC#, SMLLVT, SMLSDT, SMLEDT, SMLUOM, SMLENT,
SMLSTS, SMLCID/CDT/CTI, SMLUID/UDT/UTI, SMLAID/ADT/ATI, SMLVID/VDT/VTI).

### Monthly Entitlement Detail (STCMLD, via logical STCMLDL1)

**Purpose:** One row per calendar month an entitlement period spans, so leave usage can
be tracked per month. Not staged; fields documented from program usage.

| Business Field Name | Description |
|---|---|
| Start Date / End Date | The month slice of the period (first slice starts on the actual start date and carries the full day count; later slices start on the first of the month with zero days; the last slice is capped at the period end date) |
| Year/Month | The detail's year/month |
| No. Of Days | Day count (full entitlement on the first month, zero thereafter) |
| Pay Attributes | Copied from the leave type master: pay-class commission, deduct teacher pay, paid reliever |
| Status | A on creation, V when voided |
| Update / Void audit | User number, date, time |

Source: field usage in STC858.RPG (SMDSDT, SMDEDT, SMDYMN, SMDDAY, SMDCPY, SMDDPY,
SMDPAY, SMDSTS, SMDUID/UDT/UTI, SMDVID... as updated), CRTMLD subroutine lines 801-875;
F-spec lines 15-16 (STCMLDL1 with rename keyword).

### Entitlement Balance Summary (STCETL)

**Purpose:** One balance row per teacher / leave type / entitlement start month, shared
with the Teacher Leave Entitlement Enquiry module. Created with entitlement = balance =
the day count and zero counters; deleted when the period is voided. Not staged; fields
documented from program usage (and the sibling STC770 documentation).

| Business Field Name | Description |
|---|---|
| Teacher Number / Leave Type / Start YM / End YM | Keys and period |
| Unit of Measure | D |
| Entitlement / Balance | The day count at creation |
| Utilised / Pending / Carried Forward / Adjustment / Pre-allocated / Start-FROM / TO / Threshold | Counters, all zeroed at creation |
| Created / Updated audit | User number, date, time |

Source: field usage in STC858.RPG WRTETL block lines 681-704 (STENUM, STELTY, STESYM,
STEEYM, STEUOM, STEENT, STEBAL, STEPST, STEUTL, STECFD, STEADJ, STEADD, STECBY/CDT/CTI,
STELUB/LUD/LUT, STESFR, STEETO, STETHR).

### Teacher Master (STCMST)

**Purpose:** The teacher register. Read to validate existence/activity and to resolve
the display name. Staged physical file available.

| Business Field Name | Description |
|---|---|
| Teacher Number | Key (unique) |
| First / Middle-or-Last / Last-or-Maiden Name | The three name parts, concatenated for display |
| Quit Date | Zero or a future date for an active teacher |

Source: staged physical file `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`.

### Leave Type Master (STCLVT)

**Purpose:** Leave types with description, unit of measure, authorised user group and
payroll attributes. Read for validation and to copy pay attributes onto the monthly
details. Staged physical file available.

| Business Field Name | Description |
|---|---|
| Leave Type / Status | Composite key (status "A" = active) |
| Description | Shown next to the leave type code |
| Unit of Measure | D = Days, H = Hours |
| Authorised User Group | "E" required for this EDU module |
| Pay Attributes | Pay-class commission, deduct teacher pay, paid reliever (copied to monthly details) |

Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf`.

### Education User File (EDUUSR) and Menu User Profile (MENUPRF)

**Purpose:** EDUUSR (staged) flags whether the running job user is an education user
(sets the EDU flag used by the authorisation check). MENUPRF (staged) resolves the job
user's staff/user number, used on every audit stamp (zero when no profile exists).

### System Control (MENUCTL)

**Purpose:** Provides the screen header text (centred system name and footer title).
Read-only, chained positionally. Staged.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| STC841 | Leave type search popup (returns a 2-character leave type code; Cmd02) | **Not found** in staging -- no staged folder, no _SUBPROGRAMS entry; interface documented from the CALL statement only |
| STC501 | Common teacher search (teacher number in/out; Cmd03) | Available (staged in _SUBPROGRAMS) |
| STC770 | Teacher Leave Entitlement Enquiry, called directly in selection mode (teacher number, start YM, leave type in/out; Cmd04) | Available (staged module folder) |
| SST508 | Concatenate the three teacher name parts into a 40-character display name | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date format validity check (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range validation (writes its own error text) | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| DAT508 | Current screen date with century | Available (staged in _SUBPROGRAMS) |
| DAT505 | Date conversion (century + 6-digit to 8-digit) | Available (CTLSRC) |
| DATCHG | Date format conversion (MDY/YMD/DMY/SYS) | Available (CTLSRC) |
| DATE02 | Date arithmetic (difference between two dates) | Available (CTLSRC) |
| DATE06 | Date subtraction utility | Available (CTLSRC) |
| DAT512 | Date conversion (century + 6-digit to 8-digit) | Available (CTLSRC) |
| TBLF04 | Code/description lookup (status description, table "SMLSTS") | Available (MMSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCMLH | Read + Write + Update | Entitlement period header (chains, scans, writes, approves, voids) |
| STCMLD (via STCMLDL1) | Read + Write + Update | Monthly entitlement detail (chains, write loop, void loop) |
| STCETL | Read + Write + Delete | Entitlement balance summary (create on save, delete on void) |
| STCLVT | Read | Leave type master (validation, description, pay attributes) |
| STCMST | Read | Teacher master (validation, name) |
| EDUUSR | Read | Education user flag for the running user |
| MENUPRF | Read | User profile -> audit user number |
| MENUCTL | Read | Screen header text (chain on 1) |

---

## 9. Security and Authorization

| Aspect | Implementation | Notes |
|---|---|---|
| Entry gate | None in-program (no CLP, no auth call) | "No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling menu and IBM i object authority." |
| Functional scoping | EDU user check: day-based leave types with authorised user group "E" are only processable when the running job user exists in the education user file | Error 13 otherwise |
| User identity | Staff/user number taken from the menu user profile for the job user (0 when no profile exists) | Used on every audit stamp; a user without a profile still gets writes stamped with 0 |
| Record locking | Standard file update; no explicit lock handler is called | -- |
| Audit trail | Creation, update, approval and void stamps on the header; update and void stamps on the monthly details; creation/update stamps on the entitlement balance row | Full traceability of who did what and when |

---

## 10. Error Messages

Error messages are held in a compile-time array (16 entries, 60 characters each) and
displayed in the red ERROR field at row 20 of both screens. Field-level highlight
indicators mark the offending field(s). The staged member's data-definition section is
missing (see Known Gaps); the message text below is taken from the message table
appended at the end of the staged source.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Teacher Record not exist, please check." | Teacher number not found in the teacher master |
| ERR,2 | "Teacher is no longer ACTIVE." | Teacher quit date is on or before today |
| ERR,3 | "Teacher# cannot be BLANK." | Teacher number is zero |
| ERR,4 | "Leave entitlement record exist, please check." | New record: a header already exists for the exact keys |
| ERR,5 | "Start date must not be blank." | Leave start date is zero |
| ERR,6 | "Date format is invalid, please check." | Start or end date fails the format check |
| ERR,7 | "End date must not be blank." | End date is zero (validation path) |
| ERR,8 | "Leave entitlement record does not exist." | Loaded/accepted record not found in the header file |
| ERR,9 | "Start date must be <= end date." | Start date after end date (both fields highlighted) |
| ERR,10 | "Leave entitlement created overlapping with other rec." | New period overlaps an existing non-void entitlement |
| ERR,11 | "Leave type must not be blank." | Leave type is blank |
| ERR,12 | "Leave type is not valid." | Leave type not found or not active |
| ERR,13 | "You are not authorised to access/approve this leave type." | Not a day unit, not EDU-authorised group, or user is not an EDU user |
| ERR,14 | "No. Of Days cannot be zero." | Calculated/entered day count is zero |
| ERR,15 | "No. Of Days cannot be > no. of days calculated." | Day count exceeds the stored entitlement |
| ERR,16 | "Leave entitlement for the same month exist." | A monthly detail already exists for the same teacher/leave type/start date (CC/LA exempt) |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Leave type search program not staged | STC841 (Cmd02 leave type search) was not found in the staged sources (no folder under 01_SOURCE_FILE, no _SUBPROGRAMS entry). Only its call interface (returns a 2-character leave type) is documented; its internal behaviour is Unable to determine from source code. | BR-003 |
| No update path for existing records | Existing entitlement periods cannot be amended -- fields are protected and Cmd07 on a loaded record re-validates then ends the program. Corrections require a void plus a new record. Whether this is intentional is Unable to determine from source code. | BR-012 |
| Void deletes the balance row | Voiding deletes the STCETL entitlement balance row entirely (history of that entitlement is lost from the balance file, though the header and monthly details remain with status V). | BR-011 |
| Overlap test is one-sided | The overlap check only detects a new start or new end falling inside an existing record; a new period that completely contains an existing one passes the test (based on code analysis). | BR-007 |
| New records are auto-approved | The save flow writes the header as "W" and immediately updates it to "A" with the running user as approver -- there is no separate approval step in this module (approval happens in the leave application family, not here). | BR-010 |
| Same-month check vs error text | Error 16's text ("...same month exist.") is raised when the same-month detail is FOUND (the guard blocks duplicates); CC and LA types are exempt by the 141220 amendment. | BR-008 |
| Staged member is incomplete | The staged RPG has no data-definition section: the ERR array, the KA-KI command-key indicators and other working fields are referenced but not defined in the staged text; change stamps (22097C, 26078C, 06081C, 14120C) are embedded in the left margin, indicating the copy was annotated during staging. The member as staged cannot be the exact compile source. | All |
| Physical file sources not staged | STCMLH, STCMLD, STCETL and STCMLDL1 definitions were not found in staging; key structures and full field catalogues are documented from usage only. | BR-007, BR-008, BR-010, BR-011 |
| Write-error retry loop | A header write error (indicator 86) sends the program back to retry the write indefinitely; a persistently failing write would hang the session. | BR-010 |
| Vestigial date block in detail generation | Inside the monthly-detail generator, two date-utility call blocks compute values into fields that are never referenced afterwards; the detail end-date logic uses the month counter directly. | BR-010 |

---

## 12. Considerations for Modernisation

1. **Locate or recover STC841.** The leave type search is a hard dependency of Cmd02;
   recover its source before migration or reimplement it against the leave type master.

2. **Decide the edit story.** If amending an entitlement period is a real business need,
   add a controlled update path (or void-and-recreate guidance); today Cmd07 on an
   existing record does nothing but re-validate and end the program.

3. **Recover the physical file definitions.** STCMLH, STCMLD, STCETL and STCMLDL1 keys
   and full field lists are needed for any data migration; document from the live system.

4. **Tighten the overlap test.** Extend the overlap detection to the containment case
   (new period fully surrounding an existing record) if the business requires strict
   non-overlap.

5. **Review the void semantics.** Deleting the STCETL balance row on void discards
   utilisation history; consider voiding (status flag) instead of deleting.

6. **Replace the write-retry loop.** The indefinite RETRY on write error should become
   a bounded retry with a user-facing message.

7. **Clean the staged member.** Restore the data-definition section and strip the
   embedded change stamps so the member compiles as staged; then re-verify the
   last-compiled program against the repaired source.

8. **Consolidate the validation duplication.** The teacher/leave-type validation block
   is written out twice (SCRN1 and SCRN2 paths) with small differences (the SCRN2 path
   omits the status "A" test); factor it out during modernisation.

---

*End of STC858 Business Rules Wiki (Business View v2.0)*
*Source files: STC858.RPG (932 lines), STC858FM.DSPF (161 lines) -- 01_SOURCE_FILE\STC858_Teacher_Leave_Entitlement_Maintenance_Day\*
*Reference sources: 01_SOURCE_FILE\_SUBPROGRAMS\ (STC501, SST508, SGM525, TBLF04, EDUUSR.pf, MENUPRF.pf, MENUCTL.pf, STCLVT.pf, date utilities); 01_SOURCE_FILE\STC770_Teacher_Leave_Entitlement_Enquiry\; 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf*
*Document standard: Business View v2 | December 2026*
# Void Exam Schedule -- Business Rules Wiki
## SXM563CL / SXM563 -- Music School Administration System

> **Module:** S475 -- Void Exam Schedule
> **Controller:** SXM563CL (CL program, 31 lines)
> **Screen program:** SXM563 (OPM RPG III, 588 lines, written by TEECH 21 Aug 2003;
> modified 26 Dec 2003, 03 Dec 2004, 30 Oct 2007, 08 Oct 2008, 15 Oct 2009, 18 Feb 2011,
> 08 Mar 2012)
> **Display file:** SXM563FM (record format SCRN1, 24x80)
> **Document standard:** Business View v2 -- business terms only, no RPG field names or
> indicator numbers in the prose. Source-traced; ASCII only.
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Module Summary](#1-module-summary)
2. [Business Rule Catalogue](#2-business-rule-catalogue)
3. [Validation Message Inventory](#3-validation-message-inventory)
4. [Program Call Inventory](#4-program-call-inventory)
5. [Known Gaps and Source Anomalies](#5-known-gaps-and-source-anomalies)

---

## 1. Module Summary

The Void Exam Schedule module lets an authorised exam-administration user retrieve an
existing examination schedule batch by its batch number, review it, and VOID it. Unlike
the modification module (SXM639), this module performs real file updates: on Cmd07
(Confirm Void) it sets the batch header status to 'V', voids every non-void schedule
detail row (stamping void date/time/user), resets each linked exam application's status
to 'A' (with audit stamps), and zeroes the scheduled date/time fields of every linked
exam session row -- all stamped with the current date, time, and user number.

Voiding is guarded by five gates: the batch must exist; no detail row may already be in
status 'C'; the user must be authorised for the batch's school (SGM527, enforced on
every Enter); the batch header status must be 'S' (only uncompleted schedules may be
voided); and the exam's fundamental-flag record must not carry flag value 'N' (which the
message text identifies with fundamental exams -- fundamental exams may not be voided).

---

## 2. Business Rule Catalogue

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
(SXM563CL) retrieves the IBM i user profile and calls SGM580 (program type 'SCH',
minimum access level 1, program name 'SXM563') before launching SXM563. If the check
fails, the program ends silently with no message.
Source: SXM563CL.CLP lines 13, 20-23.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.
Source: SXM563CL.CLP line 6 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

### BR-003: User Number Passed to the Screen Program

The controller passes the internal user number resolved by SGM580 to SXM563 as its only
parameter; the screen program uses it for the school-authority check and to stamp the
void audit fields (updated-by user).
Source: SXM563CL.CLP line 29; SXM563.RPG lines 68-69.

### BR-004: Examination Batch Number Is Required

On Cmd03 (View Detail) and on every Enter the Examination Batch# must be keyed
(non-zero). Fail: "Examination Schedule Batch# cannot be blank !".
Source: SXM563.RPG lines 128-132 (Cmd03) and 182-186 (Enter).

### BR-005: Examination Batch Must Exist in the Schedule Header

The batch record is chained in the Exam Schedule Header file (SXMSDH). If the record does
not exist: on Cmd03 the error "Examination Schedule Batch# not exist, please check!" is
shown; on Enter the screen is cleared and the same error is shown.
Source: SXM563.RPG lines 134-153 (Cmd03) and 319-320, 526-576 (GETREC chain-miss branch).

### BR-006: User Must Be Authorised for the Batch's School

The shared authority program SGM527 checks whether the signed-in user's internal user
number is authorised for the batch's school (STRNO). This check runs twice per screen
cycle: inside Cmd03 (View Detail) and again on every Enter before the Cmd07 branch. If
SGM527 does not return 'Y', the action is refused. (The older per-store user-access file
check SCHUAL was commented out in March 2008 in this copy.) Fail: "You are not
authorised to access this school.".
Source: SXM563.RPG lines 113-126 (Cmd03) and 223-240 (Enter).

### BR-007: Fundamental Exams May Not Be Voided

The scheduled exam's record in the Exam Fundamental Flag file (SXMECA) is chained. When
the record is found and its fundamental flag field equals 'N', voiding is refused. The
message text identifies this case as the fundamental exam: "Fundamental Exam Schedule is
not allowd to 'VOID' !". (The business meaning of flag value 'N' is taken from the
message; the source comment copied from the create module is stale.)
Source: SXM563.RPG lines 190-199.

### BR-008: Batches With Completed Detail Rows May Not Be Voided

The program scans the Schedule Detail file (SXMSDD) for all rows of the batch. If ANY
detail row is in status 'C', the void is refused: "Schedule had been updated, Void is not
allowed !".
Source: SXM563.RPG lines 201-221.

### BR-009: Only Uncompleted Schedules (Status 'S') May Be Voided

At Cmd07 (Confirm Void) the batch header status must equal 'S'; otherwise: "Schedule had
been Completed/Voided, Void not allowed !".
Source: SXM563.RPG lines 244-252.

### BR-010: Cmd07 (Confirm Void) Voids the Batch Across Four Files

When all gates pass, Cmd07 performs the void cascade with the current YMD date, current
time, and the user's internal number as audit stamps:

1. Schedule Detail (SXMSDD): every detail row of the batch whose status is not already
   'V' is set to 'V' with void date/time/user stamped, and updated.
2. Exam Application (SXMEAP): for each detail row's application number, if the
   application record exists and its status is not already 'A', it is set to 'A' with
   update date/time/user stamped, and updated.
3. Exam Session (SXMESJ): every session row linked to the application number has its
   scheduled date/time fields zeroed, its update date/time/user stamped, and -- when its
   batch-number field matches the voided batch -- its studio-number and batch-number
   fields also zeroed; each row is updated.
4. Exam Schedule Header (SXMSDH): the batch header status is set to 'V' with update
   date/time/user stamped, and updated.

After the header update the program ends (no redisplay).
Source: SXM563.RPG lines 254-313.

### BR-011: Retrieved Schedule Data Is Displayed with Name and Date Resolution

When the batch record is found on Enter, the module resolves for display: the centre
short name from the School Master (blank on miss); the schedule date from YMD to
DD/MM/YYYY (DAT507); the studio number; the exam code and name from the Exam Master
(SGMEXM) keyed by the schedule's exam number (blank on miss); the start/end times and the
tea-break 1, lunch, and tea-break 2 windows; the batch status character and its
description from the Field Lookup table (TBLFLD, keyed by the literal field name 'SXSSTS'
plus the status value); the three examiner slots (real number and type from the Examiner
Master, name from the Teacher or Contract-Teacher Master via SST508, type '0' = contract
teacher here -- inverted vs the create modules); and the creation/update audit trail
(names from the Schedule User file SCHUSR). Missing master records leave the related
display fields blank without error.
Source: SXM563.RPG GETREC subroutine lines 317-524.

### BR-012: Cmd02 (Search Schedule Batch)

Pressing Cmd02 zeroes the batch number and opens the schedule batch search (SXM558, not
staged), which returns a batch number; the screen redisplays. The roll-up/roll-down keys
also run guarded SXMSDH scans that re-resolve the batch number from the batch field
(SXSBCH); their exact indicator-guarded branch semantics cannot be fully proven from the
staged source: Unable to determine from source code.
Source: SXM563.RPG lines 101-178.

### BR-013: Cmd03 (View Detail) Opens the Schedule in Display-Only Mode

After the SGM527 authority check and the batch existence check, Cmd03 calls SXM542 (not
staged) with the batch number, five output slots (runtime, from-date, to-date, base
number, exam type), and an option flag set to '2' (display only). SXM542's internals:
Unable to determine from source code.
Source: SXM563.RPG lines 111-156.

### BR-014: Cmd01 (Return) Exits

Pressing Cmd01 at any point ends the program; the controller then ends.
Source: SXM563.RPG lines 96, 312-313.

---

## 3. Validation Message Inventory

6 messages are declared; all 6 are reachable.

| # | Message | Shown? |
|---|---|---|
| 01 | Examination Schedule Batch# cannot be blank ! | Yes (Cmd03 and Enter) |
| 02 | Examination Schedule Batch# not exist, please check! | Yes (Cmd03 chain miss; Enter chain miss with screen clear) |
| 03 | Schedule had been updated, Void is not allowed ! | Yes (a detail row in status 'C' exists) |
| 04 | Schedule had been Completed/Voided, Void not allowed! | Yes (header status not 'S' at Cmd07) |
| 05 | You are not authorised to access this school. | Yes (SGM527 failure, Cmd03 and Enter) |
| 06 | Fundamental Exam Schedule is not allowd to 'VOID' ! | Yes (fundamental flag = 'N') |

---

## 4. Program Call Inventory

| Callee | Caller | Purpose | Availability |
|---|---|---|---|
| SGM580 | SXM563CL | Auth gate (type 'SCH', level 1, PRGNM 'SXM563') | Available (SCSRC) |
| DATE10 | SXM563 | Current date with century | Available (CTLSRC) |
| DAT507 | SXM563 | Date conversion YMD<->DMY | Available (CTLSRC; staged _SUBPROGRAMS) |
| SXM558 | SXM563 Cmd02 | Schedule batch search | Not found |
| SXM542 | SXM563 Cmd03 | View schedule detail (display-only, option '2') | Not found |
| SST508 | SXM563 | Name formatting | Available (_SUBPROGRAMS) |
| SGM527 | SXM563 | School authority check | Available (_SUBPROGRAMS) |

---

## 5. Known Gaps and Source Anomalies

| Item | Detail |
|---|---|
| SXM558 / SXM542 not staged | The batch search and the display-only detail view cannot be re-implemented from staging alone. |
| File layouts not staged | SXMSDH, SXMSDD, SXMEAP, SXMESJ, SXMECA, SGMEXM, SXMENR, STCMST, SXMTCH, SCHUSR, TBLSTR, TBLFLD -- fields inferred from usage only. |
| Examiner name defect | In the contract-teacher branch for examiner slot 2 the formatted name is moved to the slot-1 name field instead of slot 2 (line 437), so slot 2 can overwrite slot 1. Slot 3 is correct in this program (unlike SXM639). |
| Fundamental flag semantics | The source comment (line 190) is stale (copied from the create module); the code refuses void when the flag equals 'N' and the message calls it the fundamental exam. Independent confirmation of flag semantics: Unable to determine from source code. |
| Dead initialisation | ADDFLG is blanked at startup and never used again. |
| Commented-out file declaration | SCHUAL (line 56, 08032F) -- per-store user-access file removed; replaced by unconditional SGM527 checks. |
| Cmd03 authority before STRNO resolution | Cmd03 runs the SGM527 check before GETREC resolves STRNO from the batch; on a fresh screen STRNO is zero, so the authority check likely fails until a batch has been retrieved. Behaviour as coded: Unable to determine whether intentional. |
| Void ends the program | After a successful Cmd07 void cascade the program ends immediately; there is no confirmation redisplay. |

---

*End of SXM563 Business Rules Wiki -- Business View v2.0*
*All rules traced to staged source: SXM563CL.CLP, SXM563.RPG, SXM563FM.DSPF*
*Document standard: Business View v2 | December 2026*
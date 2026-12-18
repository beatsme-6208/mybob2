# Examination Schedule Modification -- Business Rules Wiki
## SXM639CL / SXM639 -- Music School Administration System

> **Module:** S474 -- Examination Schedule Modification
> **Controller:** SXM639CL (CL program, 31 lines)
> **Screen program:** SXM639 (OPM RPG III, 395 lines, written by TEECH; modified 17 Aug
> 2003; header note: "Examination Schedule Modification")
> **Display file:** SXM639FM (record format SCRN1, 24x80)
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

The Examination Schedule Modification module lets an authorised exam-administration user
look up an existing examination schedule batch by its batch number and review it. The
screen is effectively READ-ONLY: the Examination Batch# is the only keyed field; every
other field (centre, date, studio, exam code and description, start/end times, tea-break
and lunch windows, batch status, three examiners with names, and the creation/update
audit trail) is displayed from the schedule header record and the reference masters.

Cmd02 opens the schedule batch search (SXM558, not staged). On Enter, the batch record is
chained in the Exam Schedule Header file (SXMSDH); the batch must exist and must be in
status 'S' or modification is refused. Cmd07 ("Accept to View Detail") calls SXM640
(not staged) with the batch number plus time/date/base/type outputs, then redisplays the
retrieved record. SXM639 performs NO file writes on any path.

---

## 2. Business Rule Catalogue

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
(SXM639CL) retrieves the IBM i user profile and calls SGM580 (program type 'SCH',
minimum access level 1) before launching SXM639. If the check fails, the program ends
silently with no message. NOTE (source anomaly): the controller passes program name
'SXM541' -- not 'SXM639' -- to SGM580 as the PRGNM parameter. The authority record
therefore keys on SXM541; whether this is intentional or a copy leftover cannot be
determined from source code. Fail: the program exits silently and the user returns to the
calling menu.
Source: SXM639CL.CLP lines 13, 20-23.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.
Source: SXM639CL.CLP line 6 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

### BR-003: User Number Passed to the Screen Program

The controller passes the internal user number resolved by SGM580 to SXM639 as its only
parameter. The screen program itself does not appear to use it further (no SGM527
authority check exists in this module).
Source: SXM639CL.CLP line 29; SXM639.RPG lines 29-30.

### BR-004: Examination Batch Number Is Required

On every Enter the Examination Batch# must be keyed (non-zero). Fail: "Examination
Schedule Batch# cannot be blank !".
Source: SXM639.RPG lines 93-97.

### BR-005: Examination Batch Must Exist in the Schedule Header

The batch record is chained in the Exam Schedule Header file (SXMSDH) on the batch
number. If the record does not exist, the screen is cleared and the error "Examination
Schedule Batch# not exist, please check!" is shown.
Source: SXM639.RPG lines 129-130 and 336-386 (GETREC subroutine, chain-miss branch).

### BR-006: Only Batches in Status 'S' May Be Modified

After a successful chain, the schedule status must equal 'S'; otherwise modification is
refused. Fail: "Exam Batch is not in 'S' status, modification not allowed!".
Source: SXM639.RPG lines 101-105.

### BR-007: Retrieved Schedule Data Is Displayed with Name and Date Resolution

When the batch record is found, the module resolves for display: the centre short name
from the School Master (defaulting to the literal 'Licencee' when the school record is
missing); the schedule date from YMD to DD/MM/YYYY (DAT507); the studio number; the exam
code and name from the Exam Master (SGMEXM) keyed by the schedule's exam number (blank
on miss); the start/end times and the tea-break 1, lunch, and tea-break 2 windows; the
batch status character and its description from the Field Lookup table (TBLFLD, keyed by
the literal field name 'SXSSTS' plus the status value); the three examiner slots (real
number and type from the Examiner Master); and the creation/update audit trail (user IDs,
names from the Schedule User file SCHUSR, dates/time converted for display). Missing
master records leave the related display fields blank without error.
Source: SXM639.RPG GETREC subroutine lines 127-334.

### BR-008: Examiner Names Are Resolved by Examiner Type (Inverted Test)

For each examiner slot the Examiner Master's type field decides the name source. HERE
(the display module) the test is inverted compared with the create modules: type '0'
resolves the name from the Contract Teacher Master (SXMTCH) and any other type from the
Teacher Master (STCMST), via SST508 name formatting. Missing master records leave the
name blank. NOTE (source anomaly): in the contract-teacher branch for examiner slot 2 the
formatted name is moved to the slot-1 name field instead of slot 2, and in the
teacher branch for examiner slot 3 no name is moved at all -- so slot 2 can overwrite
slot 1's name and slot 3's teacher name stays blank. These are source-level defects;
the intended behaviour is clearly one name per slot.
Source: SXM639.RPG lines 196-305 (anomalies at lines 247 and 294-302).

### BR-009: Cmd02 (Search Schedule Batch)

Pressing Cmd02 zeroes the batch number and opens the schedule batch search (SXM558, not
staged), which returns a batch number. The program then resolves the batch number from
the Exam Schedule Header file's batch field via guarded sequential scans (a forward
position/read path and a reverse position/read path); when no record is found the batch
number is zeroed or set to its high value. The exact indicator-guarded branch semantics
of these two scans cannot be fully proven from the staged source: Unable to determine
from source code. The screen then redisplays with the resolved batch number.
Source: SXM639.RPG lines 62-89 (Cmd02 handler and the two guarded scan blocks).

### BR-010: Cmd07 (Accept to View Detail) Calls SXM640

Pressing Cmd07 calls SXM640 (not staged) with the batch number and five output slots
(runtime value, from-date, to-date, base number, exam type). After the call the module
re-runs the retrieval (GETREC) and redisplays. What SXM640 does with these parameters
(the "view detail" action) cannot be determined from source code.
Source: SXM639.RPG lines 107-120.

### BR-011: Cmd01 (Return) Exits

Pressing Cmd01 at any point ends the program; the controller then ends.
Source: SXM639.RPG lines 57, 122-123.

### BR-012: No Schedule Data Is Editable and Nothing Is Written

Every schedule field on the screen is output-only; the sole input is the batch number.
SXM639 contains no WRITE/UPDATE/DELETE operation on any file -- the module is a review
front end; any actual modification must happen inside SXM640's downstream flow (not
staged).
Source: SXM639FM.DSPF (all schedule fields typed O); SXM639.RPG (no write operations).

---

## 3. Validation Message Inventory

Only 3 messages are declared, and all 3 are reachable.

| # | Message | Shown? |
|---|---|---|
| 01 | Examination Schedule Batch# cannot be blank ! | Yes |
| 02 | Examination Schedule Batch# not exist, please check! | Yes (also on chain miss, with screen clear) |
| 03 | Exam Batch is not in 'S' status, modification not allowed! | Yes |

---

## 4. Program Call Inventory

| Callee | Caller | Purpose | Availability |
|---|---|---|---|
| SGM580 | SXM639CL | Auth gate (type 'SCH', level 1, PRGNM 'SXM541') | Available (SCSRC) |
| DATE10 | SXM639 | Current date with century | Available (CTLSRC) |
| DAT507 | SXM639 | Date conversion YMD<->DMY | Available (CTLSRC; staged _SUBPROGRAMS) |
| SXM558 | SXM639 Cmd02 | Schedule batch search | Not found |
| SXM640 | SXM639 Cmd07 | Accept to View Detail | Not found |
| SST508 | SXM639 | Name formatting | Available (_SUBPROGRAMS) |

---

## 5. Known Gaps and Source Anomalies

| Item | Detail |
|---|---|
| SXM558 / SXM640 not staged | The batch search and the "Accept to View Detail" action cannot be re-implemented from staging alone. |
| File layouts not staged | SXMSDH, SGMEXM, SXMENR, STCMST, SXMTCH, SCHUSR, TBLSTR, TBLFLD -- fields inferred from usage only. |
| PRGNM anomaly | SGM580 is called with 'SXM541' instead of 'SXM639'; authority keying cannot be confirmed. |
| Examiner name defects | Slot 2 contract-teacher name moved to slot 1 field; slot 3 teacher name never moved (lines 247, 294-302). |
| Dead initialisation | ADDFLG is blanked at startup and never used again. |
| Commented-out file declarations | XMEAP and XMSDD are declared as comments only (lines 11, 14). |
| Cmd02 scan semantics | The indicator-guarded forward/reverse SXMSDH scans after SXM558 cannot be fully proven: Unable to determine from source code. |

---

*End of SXM639 Business Rules Wiki -- Business View v2.0*
*All rules traced to staged source: SXM639CL.CLP, SXM639.RPG, SXM639FM.DSPF*
*Document standard: Business View v2 | December 2026*
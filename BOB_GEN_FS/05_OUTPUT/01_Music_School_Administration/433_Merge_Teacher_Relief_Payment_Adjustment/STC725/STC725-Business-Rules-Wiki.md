# Merge Teacher Relief Payment Adjustment
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Merge
Teacher Relief Payment Adjustment module (STC725) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The program header names it "Branch Head Approval of Teacher Class Relief Payment by
Payroll Yr/Mth" (created 14 Mar 2013; modified 29 Apr 2014 to display the newly created
batch number; warning message added 2011; current-month payroll payment date check added
2025). The module merges a teacher's class-relief payment adjustment into a teacher
payroll adjustment batch: the user picks (or creates) a payroll batch for the current
payroll period, the module validates it, and the merge itself is delegated to STC726.

**DDS screen references:** SCRN1 (batch selection with merge warning) and SCRN2
(new-batch confirmation window) -- confirmed from local read of
01_SOURCE_FILE\STC725_Merge_Teacher_Relief_Payment_Adjustment\STC725FM.DSPF.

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

The module shows one payroll period (Teacher Payroll Yr/Mth, read-only, YYYYMM) and a
Payroll Batch Number field. The payroll period is derived at start-up from the current
date and the payroll processing day defined in the Teacher Payroll/Royalty Processing
Dates file: if today is on or after the processing day, the period rolls to the next
month (December rolls to January of the next year).

Four actions exist on the main screen:

- **Cmd03 (Search Batch#):** opens the payroll batch search (STC544) for the current
  period and the logged-in user; a picked batch is validated and shown.
- **Cmd09 (Crt New Batch#):** creates a new teacher adjustment batch for the payroll
  period via STC543 (adjustment type '1'); a confirmation window shows the new batch
  number and Cmd07 continues with it.
- **Cmd07 (Accept):** validates the entered batch and merges the relief payment
  adjustment into it via STC726.
- **Cmd01:** return.

The screen carries a permanent warning (blinking): "VOID/CHANGE OF PAYMENT ADJUSTMENT -
IS NOT ALLOW AFTER MERGE" -- merging is intended to be irreversible.

| Property | Value |
|---|---|
| Module Name | Merge Teacher Relief Payment Adjustment |
| Primary Program | STC725 |
| Controller | STC725CL |
| Screen File | STC725FM |
| DDS Record Formats | SCRN1 (batch selection), SCRN2 (new-batch window) |
| Primary Database Files | STCPRH (Payroll Transaction Header), SGMTRD (Processing Dates), SCHUAL (User Access Level) |
| Related Files | MENUCTL (System Control) |
| Called Programs | STC544 (batch search), STC543 (batch creation), STC726 (merge), DAT507/DAT508 (dates), SGM580 (auth, in CLP) |
| Business Area | Music School Administration -- Teacher Payroll / Class Relief |

---

## 2. How to Access This Module

This module is accessed from the Teacher Payroll / Class Relief area of the Music
School Administration menu. The exact menu option number was not confirmed from source
code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Merge Teacher Relief Payment Adjustment |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1, program name 'STC725') |
| 5 | If authorised, the batch selection screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC725-User-Stories.md.

- **US-001:** Secure access to Merge Teacher Relief Payment Adjustment
- **US-002:** See the correct payroll period for the merge
- **US-003:** Find an existing payroll batch (Cmd03)
- **US-004:** Create a new payroll batch (Cmd09)
- **US-005:** Merge the relief payment adjustment into a batch (Cmd07)

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account (access level 1 or higher)
can open this module.

**Detail:** STC725CL retrieves the IBM i user profile, calls SGM580 ('SCH', minimum
level 1, program name 'STC725'), exits silently on failure, and passes the teacher/user
number and school number to the RPG.

Source: STC725CL.CLP lines 20-29.

---

### BR-002: Current-Month Payroll Processing Date Must Exist

**Rule:** The payroll processing dates file must have a record for the current month,
or the module refuses to run.

**Detail:** At start-up the module chains the Teacher Payroll/Royalty Processing Dates
file (SGMTRD) on the current YYYYMM. If no record exists, the error "Payroll payment
date for current month not found." is shown. The same check is repeated on every screen
refresh (added in the 2025 change).

Source: STC725.RPG lines 54-60 (start-up) and lines 84-89 (25011C re-check); message
table line 221 (ERR 11).

---

### BR-003: Payroll Period Rolls After the Processing Day

**Rule:** The merge targets the current payroll period, which advances once the monthly
payroll processing day has been reached.

**Detail:** The module compares today's day-of-month with the processing day (SGMPRD)
from SGMTRD. If today is on or after the processing day, the target period is the next
month; month 13 rolls to January of the following year. The screen shows this target
period (read-only) and batch validation compares against it.

Source: STC725.RPG lines 62-72 (PYYMM arithmetic, ADD 88 year rollover), line 183
(STPMTH IFNE WYYMM).

---

### BR-004: Payroll Batch Number Cannot Be Blank on Accept

**Rule:** A batch number must be supplied (typed, searched, or newly created) before
the merge proceeds.

**Detail:** Blank batch number on the accept path, or an empty search result, shows
"Payroll Batch# must not be BLANK."

Source: STC725.RPG lines 139-143 and 165-169; message table line 213 (ERR 03).

---

### BR-005: Batch Search (Cmd03) Delegates to STC544

**Rule:** Cmd03 searches payroll batches for the current period and the logged-in user.

**Detail:** The module calls STC544 with the batch number field, the current YYYYMM,
and the user number. A non-zero result is validated and redisplays; a zero result
shows ERR 03.

Source: STC725.RPG lines 94-105.

---

### BR-006: New Batch Creation (Cmd09) Delegates to STC543

**Rule:** Cmd09 creates a new teacher adjustment batch for the target payroll period.

**Detail:** The module calls STC543 with the user number, school number, batch number
field (returned), the target period, a status parameter, new-flag 'A', the command key,
and adjustment type '1'. If the user confirms in STC543 (command key 'KG'), a window
displays the newly created batch number and Cmd07 continues to the merge. Cancel returns
to the main screen. (The 29 Apr 2014 change added this window "to avoid creating of
dummy batch#".)

Source: STC725.RPG lines 109-137; STC725FM.DSPF lines 72-87 (SCRN2 window).

---

### BR-007: Batch Must Exist in the Payroll Transaction Header

**Rule:** The batch number must reference an existing header record.

**Detail:** Chain on the Payroll Transaction Header (STCPRH); not found -> "Payroll
Batch# is not EXIST, please check."

Source: STC725.RPG lines 170-175; message table line 216 (ERR 06).

---

### BR-008: Batch Must Be a NEW Adjustment Batch

**Rule:** Only batches with transaction status 'N' (NEW adjustment batch) can receive
the merge.

**Detail:** Status other than 'N' -> "Batch# is not 'NEW Adjustment Batch', access not
allowed."

Source: STC725.RPG lines 177-181; message table line 217 (ERR 07).

---

### BR-009: Batch Must Belong to the Current Payroll Period

**Rule:** The batch's payroll month must equal the target period computed at start-up.

**Detail:** Mismatch -> "Payroll Batch selected is not for current Payroll period."

Source: STC725.RPG lines 183-187; message table line 219 (ERR 09).

---

### BR-010: User Must Have School Access Authority

**Rule:** The logged-in user must have a User Access Level record for their school
number.

**Detail:** Chain on the User Access Level Control file (SCHUAL) by user number +
school number; not found -> "You have no authority to access the Payroll Batch."

Source: STC725.RPG lines 189-198; message table line 218 (ERR 08).

---

### BR-011: Batch Must Be of Class Relief Type

**Rule:** Only payroll batches of transaction type '1' (class relief) may be merged.

**Detail:** Type other than '1' -> "Payroll Batch is NOT for Class Relief, Merge not
allowed."

Source: STC725.RPG lines 200-204; message table line 220 (ERR 10).

---

### BR-012: Merge Is Delegated to STC726 and Is Irreversible

**Rule:** After validation passes, the module calls STC726 with the user number, the
target payroll period, and the batch number; the merge itself happens inside STC726.

**Detail:** The screen warns that void/change of payment adjustment is not allowed
after merge. STC726's internals are not staged.

Source: STC725.RPG lines 147-155 (NEXTS: EXSR CHKACC; CALL 'STC726'); STC725FM.DSPF
lines 62-71 (warning text).

---

### BR-013: Dates Stored as YYYYMMDD Numeric, Displayed as DD/MM/YYYY

**Rule:** Period values are YYYYMM numerics; the screen date is display-formatted.

**Detail:** DAT508/DAT507 build the century-inclusive display date; CURYM takes the
leading six digits (YYYYMM) of the stored date.

Source: STC725.RPG lines 39-52.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start-up chain processing dates for current month] --> B{Processing date record found}
    B -->|no| C[Error: Payroll payment date for current month not found]
    C --> Z[Stay on screen loop]
    B -->|yes| D[Compute target payroll period rolling after processing day]
    D --> E[Open SCRN1 batch selection]
    E --> F{Cmd01 Return}
    F -->|yes| Y[End program]
    F -->|no| G{Cmd03 Search Batch}
    G -->|yes| H[Call STC544 batch search for current period and user]
    H --> I{Batch returned}
    I -->|zero| J[Error: Payroll Batch number must not be BLANK]
    I -->|returned| K[Validate batch chain]
    G -->|no| L{Cmd09 Crt New Batch}
    L -->|yes| M[Call STC543 create batch for target period type 1]
    M --> N{User confirmed}
    N -->|yes| O[Window shows new Batch number, Cmd07 continues]
    N -->|no| E
    O --> K
    L -->|Cmd07 on typed batch| K
    L -->|Enter only| E
    K --> L2{Batch exists, status NEW, period matches, user has school access, type is class relief}
    L2 -->|any fail| J2[Red error message]
    J2 --> E
    L2 -->|all pass| P[Call STC726 merge with user, period, batch number]
    P --> E
```

---

## 6. Validation Rules

Validation runs in subroutine CHKACC (batch number, existence, status, period, access,
type) before the merge, and after a Cmd03 search pick.

| # | Condition | On Failure |
|---|---|---|
| V-001 | Processing date record for current month exists | ERR 11 |
| V-002 | Batch number not blank | ERR 03 |
| V-003 | Batch exists in STCPRH | ERR 06 |
| V-004 | Batch status = 'N' (NEW adjustment) | ERR 07 |
| V-005 | Batch payroll month = target period | ERR 09 |
| V-006 | SCHUAL record for user + school exists | ERR 08 |
| V-007 | Batch type = '1' (class relief) | ERR 10 |

---

## 7. Data Entities

### Payroll Transaction Header (STCPRH)

Teacher payroll transaction/batch header: batch number (key), store number, payroll
month (YYYYMM), amount, transaction type, transaction status, creation/approval/
processing audit fields. Read-only in this module (definition staged in _SUBPROGRAMS).

### Teacher Payroll/Royalty Processing Dates (SGMTRD)

Per-month processing day definitions (processing year/month key, payroll processing
day, royalty processing day). Read-only (definition staged in _SUBPROGRAMS).

### User Access Level Control (SCHUAL)

Per user + store access level records. Read-only here (definition staged in
_SUBPROGRAMS).

### System Control (MENUCTL)

Screen header/footer text.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authority check (min level 1, 'STC725') -- in CLP | Available (SCSRC) |
| STC544 | Payroll batch search (batch no., current YYYYMM, user no.) | Available (staged in _SUBPROGRAMS) |
| STC543 | Teacher adjustment batch creation (type '1', new flag 'A') | Available (staged in _SUBPROGRAMS) |
| STC726 | Merge relief payment adjustment into the batch | Not found |
| DAT507 / DAT508 | Date utilities | Available (CTLSRC / staged) |

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| STC725FM | Workstation | Screens SCRN1, SCRN2 |
| STCPRH | Read (chain) | Batch existence/status/period/type validation |
| SGMTRD | Read (chain) | Processing day -> target period |
| SCHUAL | Read (chain) | User school access authority |
| MENUCTL | Read (chain) | Screen control text |

---

## 9. Security and Authorization

Three layers: (1) SGM580 School User check in the CLP (silent exit); (2) SCHUAL chain
by user number + school number -- no record means no authority (ERR 08); (3) batch
type/status constraints keep the merge limited to NEW class-relief batches of the
current period.

Source: STC725CL.CLP lines 20-29; STC725.RPG lines 177-204.

---

## 10. Error Messages

| Code | Message (verbatim) | Trigger |
|---|---|---|
| 01 | Payroll Year/Mth must not be blank. | Defined but never referenced by this program |
| 02 | Leave Application# is not exist, please check. | Defined but never referenced (leftover) |
| 03 | Payroll Batch# must not be BLANK. | Blank batch on accept or empty search result |
| 04 | Student General Payment record not exist, please check. | Defined but never referenced (leftover) |
| 05 | Pls check who is accessing student before pressing Cmd 05. | Defined but never referenced (leftover) |
| 06 | Payroll Batch# is not EXIST, please check. | No STCPRH record |
| 07 | Batch# is not 'NEW Adjustment Batch', access not allowed. | Status not 'N' |
| 08 | You have no authority to access the Payroll Batch. | No SCHUAL record for user + school |
| 09 | Payroll Batch selected is not for current Payroll period. | Batch month != target period |
| 10 | Payroll Batch is NOT for Class Relief, Merge not allowed. | Type not '1' |
| 11 | Payroll payment date for current month not found. | No SGMTRD record for current month |

---

## 11. Known Gaps and Business Risks

- **STC726 is not staged** -- the merge logic (what is copied, how amounts are
  accumulated, what statuses change) cannot be documented. "Unable to determine from
  source code."
- **Adjustment type '1'** is passed to STC543 and checked on the batch; its meaning
  ("class relief") is inferred from the module's purpose and error 10's wording --
  flagged as inference.
- **Messages 01, 02, 04, 05 are unused** (leftovers from a shared message block; 02
  and 04/05 reference leave applications and students, which this module never touches).
- **Irreversibility risk:** the screen warns that void/change is not allowed after
  merge; enforcement lives in STC726/downstream (not staged).
- Exact menu option number not confirmed from source code.

---

## 12. Considerations for Modernisation

- The period-roll arithmetic (ADD 88 for month 13) is clever but fragile; a date
  service would be clearer.
- Batch validation is a chain of six checks; consolidate into one eligibility service
  with typed results.
- The "no void after merge" rule should be a documented domain constraint, not only a
  screen warning.
- SCHUAL access check duplicates what a session-scope service could provide.
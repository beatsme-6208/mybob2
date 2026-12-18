# Satellite Exam Royalty Reports
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Satellite Exam Royalty Reports** module
(module S483, primary program SXM679). Plain business language; every rule is traceable
to the staged source files.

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

The Satellite Exam Royalty Reports module lets a school administration user request the
satellite exam royalty payable report for one or more examinations of a given exam
period (year/month). The screen lists every satellite examination code recorded in the
exam period detail listing for the entered period -- specifically the rows whose fee id
field is NOT zero (the satellite family), excluding void entries -- and the user marks
the exams with an 'X'. On Accept, each selected exam is handed to the exam royalty
payable report chain (submit controller SXM656CL) with fee id 999, which runs the
report program SXM656 in a separate background job; results are spooled to printer
files SXM656RP and SXM656R2.

## 2. How to Access This Module

- Menu name: **Satellite Exam Royalty Reports** (module S483).
- The primary program SXM679 has **no CLP wrapper staged**; it is called directly from
  the menu, so authorisation is enforced by the calling menu and IBM i object authority.
- Screen title line: "Print Satellite Exam Royalty Payable Rpt" (screen SXM679).
- Operator keys: Cmd01 = Return, Cmd06 = Select All, Cmd07 = Accept.

## 3. User Stories

Short list (full text in `SXM679-User-Stories.md`):

1. US-001 -- Request satellite royalty reports for selected exams of a period
2. US-002 -- Select all listed exams at once
3. US-003 -- Get immediate feedback for an invalid or empty exam period
4. US-004 -- Receive one batch job per selected exam via the shared royalty chain

## 4. Business Rules

### BR-001: Exam period is mandatory and must be in year-month format
The user must enter an exam period as a six-digit year-month value (YYYYMM). A blank
period stops processing with the message "Exam Period must not be blank."
Source: SXM679.RPG lines 64-67 and error table line 214.

### BR-002: Exam period format and year range are validated by shared date utilities
The entered period is converted to a day-month-year date (first day of the period) and
checked by the date-format validator (SGM525) -- failure gives "Exam Period not valid."
-- then by the year-range validator (DAT506) -- failure returns the validator's own
error text. Either failure re-displays the screen.
Source: SXM679.RPG lines 68-102 (CALL 'SGM525', CALL 'DAT506').

### BR-003: The selection list shows only satellite (non-zero fee id) rows for the period
The subfile is loaded by positioning the exam period detail listing (SXMEPRL1) at the
entered period and reading forward. Only rows whose fee id field is NOT zero are listed
(this is the inverse filter of the YMS panels, which list only fee id = 0).
Source: SXM679.RPG lines 160-183 (SETLL/READE on SXMEPRL1, SXPFID IFNE 0).

### BR-004: Void exam period entries are excluded from the list
Rows in the exam period detail listing whose status is 'V' (void) are skipped and never
appear in the selection list.
Source: SXM679.RPG lines 185-187 (SXPSTS IFEQ 'V' -> skip).

### BR-005: Each exam code appears at most once in the list (first occurrence wins)
Duplicate detail rows for one exam code collapse into a single list line; the program
compares each row's exam code with the last one written.
Source: SXM679.RPG lines 179, 189-201 (SXPEXC vs XXPEXC).

### BR-006: Exam descriptions are resolved from the exam master on a best-effort basis
For each listed exam number, the exam master (SGMEXM) is read for the description; if
no master record exists the description is left blank and no error is raised.
Source: SXM679.RPG lines 193-194 (CHAIN SGMEXM, indicator 96 not branched on).

### BR-007: Selection marks must be 'X' only
On Accept, every subfile line whose selection field is neither blank nor 'X' causes the
message "Please key in 'X' to select exam code."; the screen is re-displayed and nothing
is submitted.
Source: SXM679.RPG lines 127-133 and error table line 216.

### BR-008: An empty selection list is rejected
If the load found no qualifying rows for the entered period, the message "No Records
available for select, please check." is shown and the screen restarts.
Source: SXM679.RPG lines 115-118 and error table line 217.

### BR-009: Cmd06 marks every loaded line
The Select All command walks the subfile storage and sets 'X' on every existing line.
Source: SXM679.RPG lines 52-60 (Cmd06 / KF loop, CHAIN SCRN2, MOVEL 'X').

### BR-010: One batch job is submitted per selected exam, for fee id 999
On Cmd07 the program calls the submit controller SXM656CL once per 'X'-marked line with
exam number, exam period, and fee id 999 (the satellite fee-id family value). SXM656CL
resolves the run queue via MENU16 (queue reference 8228) and submits job SXM656JQ to
it, which overrides printer files SXM656RP and SXM656R2 and calls report program
SXM656 (the shared Exam Royalty Payable Reports engine, changed 020216 to print both
YMS & Satellite).
Source: SXM679.RPG lines 139-149 (CALL 'SXM656CL' with PARM 999); SXM656CL.CLP;
SXM656JQ.CLP; SXM656.RPG header.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open screen SXM679] --> B{Exam Period entered}
    B -->|blank| C[Error: period must not be blank]
    C --> A
    B -->|entered| D{SGM525 format valid}
    D -->|no| E[Error: Exam Period not valid]
    E --> A
    D -->|yes| F{DAT506 year range valid}
    F -->|no| G[Show validator error]
    G --> A
    F -->|yes| H[Load subfile: only non-zero fee id rows, skip void]
    H --> I{Any rows loaded}
    I -->|no| J[Error: No Records available]
    J --> A
    I -->|yes| K{User command}
    K -->|Cmd01| Z[End program]
    K -->|Cmd06| L[Mark all lines X]
    L --> M
    K -->|edit period| H
    K -->|Cmd07| M{Any mark other than X}
    M -->|yes| N[Error: key in X to select]
    N --> A
    M -->|no| O[For each X line call SXM656CL with fee id 999]
    O --> P[Submit batch job SXM656JQ to run queue 8228]
    P --> Q[SXM656 prints satellite royalty payable report]
    Q --> Z
```

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Exam Period | Must not be blank | Message "Exam Period must not be blank." (error 1), restart |
| V-02 | Exam Period | Valid calendar date in first-day-of-period form (SGM525) | Message "Exam Period not valid." (error 2), restart |
| V-03 | Exam Period | Year inside accepted range (DAT506) | Validator's own error text, restart |
| V-04 | Selection list | At least one row for the period | Message "No Records available for select, please check." (error 4), restart |
| V-05 | Selection marks | Only blank or 'X' | Message "Please key in 'X' to select exam code." (error 3), restart |

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Exam Period Detail Listing | SXMEPRL1 | Read (positioned by period; non-zero fee id rows only) -- source of the selection list |
| Exam Master | SGMEXM | Read (chain by exam number) -- description |
| System Control | MENUCTL | Read (chain key 1) -- screen header/footer |
| Exam Royalty Rate Listing | SXMRYTL1 | Read by report program SXM656 (shared chain) |
| School Master | TBLSTR | Read by report program SXM656 (shared chain) |
| Store/Class String Table | SFCSTR | Read by report program SXM656 (shared chain) |
| Report printer files | SXM656RP, SXM656R2 | Write by report program SXM656 (shared chain) |

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM679 | DATE10 | System date with century | Available (CTLSRC) |
| SXM679 | DAT507 | Date format conversion | Available (CTLSRC) |
| SXM679 | SGM525 | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM679 | DAT506 | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM679 | SXM656CL | Submit one report job per selected exam (fee id 999) | Available (staged -- duplicate copy in this folder and canonical copy in the SXM655 folder) |
| SXM656CL | MENU16 | Run queue for reference 8228 | Available (CTLSRC) |
| SXM656CL | SXM656JQ (SBMJOB) | Batch job wrapper | Available (staged, duplicate copy as above) |
| SXM656JQ | SXM656 | Exam Royalty Payable Reports engine | Available (staged, duplicate copy as above) |

### Database Files Used

Read-only access to SXMEPRL1, SGMEXM, MENUCTL (panel). No database writes; the shared
report chain writes only printer files SXM656RP / SXM656R2.

## 9. Security and Authorization

No CLP wrapper is staged for SXM679. Rule applied: "No CLP wrapper -- called directly
from the menu/job; authorisation enforced by the calling menu and IBM i object
authority." SXM656CL performs no user-authority check of its own; the batch job runs
under the submitting profile's authority.

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| 1 | Exam Period must not be blank. | Period zero/blank on Cmd07 |
| 2 | Exam Period not valid. | SGM525 format check fails |
| 3 | Please key in 'X' to select exam code. | Mark neither blank nor 'X' |
| 4 | No Records available for select, please check. | No rows loaded |
| (DAT506) | Text supplied by the year-range validator | Year outside accepted range |

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| Staging-folder overlap | The staged folder also contains SXM656.RPG, SXM656CL.CLP, SXM656JQ.CLP, SXM656R2.PRTF and SXM656RP.PRTF. These are byte-identical duplicates of the members staged in the SXM655 folder; the satellite module reaches them through its call to SXM656CL. See Technical Observations of the FS. |
| File layouts not staged | SXMEPRL1, SGMEXM and the report-side file layouts are not staged; fields are provable from RPG usage only. Full layouts: Unable to determine from source code. |
| Report interior logic | SXM656 is the shared royalty report engine; its line-level formatting is documented at provable level only in the S482 set. |
| No completion feedback | The panel returns after submitting jobs; no on-screen confirmation. |

## 12. Considerations for Modernisation

- The panel duplicates SXM655 logic with an inverted fee-id filter; a single
  parameterised panel (YMS / Satellite / Both) would remove the near-copy program.
- Fee id 999 as the satellite family value is a magic number; document enumerations.
- MENU16 queue reference 8228 hard-coded in the shared submit CLP.

---

*End of SXM679 Business Rules Wiki -- Business View v2.0, module S483.*
*Sources: 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\ (primary: SXM679.RPG, SXM679FM.DSPF; staging-overlap companions: SXM656.RPG, SXM656CL.CLP, SXM656JQ.CLP, SXM656RP.PRTF, SXM656R2.PRTF).*
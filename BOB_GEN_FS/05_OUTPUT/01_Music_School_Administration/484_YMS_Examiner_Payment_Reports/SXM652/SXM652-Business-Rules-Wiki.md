# YMS Examiner Payment Reports
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **YMS Examiner Payment Reports** module
(module S484, primary program SXM652). Plain business language; every rule is traceable
to the staged source files listed in the Functional Specification.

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

The YMS Examiner Payment Reports module lets a school administration user request the
examiner fee (payment) report for one or more examinations of a given exam period
(year/month). The screen lists every examination code recorded in the exam period
detail listing for the entered period (excluding void entries and rows carrying a
non-zero fee id), and the user marks the exams with an 'X'. On Accept, each selected
exam is handed to a batch submission chain that runs the examiner fee report program
(SXM651) in a separate background job; results are spooled to printer files SXM651RP
and SXM651R2, not shown on screen.

## 2. How to Access This Module

- Menu name: **YMS Examiner Payment Reports** (module S484).
- The primary program SXM652 has **no CLP wrapper staged**; it is called directly from
  the menu, so authorisation is enforced by the calling menu and IBM i object authority.
- Screen title line: "Generate YMS Examiner Payment Report" (screen SXM652).
- Operator keys: Cmd01 = Return, Cmd06 = Select All, Cmd07 = Accept.

## 3. User Stories

Short list (full text in `SXM652-User-Stories.md`):

1. US-001 -- Request examiner payment reports for selected exams of a period
2. US-002 -- Select all listed exams at once
3. US-003 -- Get immediate feedback for an invalid or empty exam period
4. US-004 -- Receive one batch job per selected exam

## 4. Business Rules

### BR-001: Exam period is mandatory and must be in year-month format
The user must enter an exam period as a six-digit year-month value (YYYYMM). A blank
period stops processing with the message "Exam Period must not be blank."
Source: SXM652.RPG lines 73-76 and error table line 223.

### BR-002: Exam period format and year range are validated by shared date utilities
The entered period is converted to a day-month-year date (first day of the period) and
checked by the date-format validator (SGM525) -- failure gives "Exam Period not valid."
-- then by the year-range validator (DAT506) -- failure returns the validator's own
error text. Either failure re-displays the screen.
Source: SXM652.RPG lines 77-111 (CALL 'SGM525', CALL 'DAT506').

### BR-003: The selection list is built from the exam period detail listing for the entered period only
The subfile is loaded by positioning the exam period detail listing (SXMEPRL1) at the
entered period and reading forward. Only rows whose fee id field is zero are listed.
Source: SXM652.RPG lines 169-192 (SETLL/READE on SXMEPRL1, SXPFID IFEQ 0).

### BR-004: Void exam period entries are excluded from the list
Rows in the exam period detail listing whose status is 'V' (void) are skipped and never
appear in the selection list.
Source: SXM652.RPG lines 194-196 (SXPSTS IFEQ 'V' -> skip).

### BR-005: Each exam code appears at most once in the list (first occurrence wins)
Duplicate detail rows for one exam code collapse into a single list line; the program
compares each row's exam code with the last one written.
Source: SXM652.RPG lines 188, 198-210 (SXPEXC vs XXPEXC).

### BR-006: Exam descriptions are resolved from the exam master on a best-effort basis
For each listed exam number, the exam master (SGMEXM) is read for the description; if
no master record exists the description is left blank and no error is raised.
Source: SXM652.RPG lines 202-203 (CHAIN SGMEXM, indicator 96 not branched on).

### BR-007: Selection marks must be 'X' only
On Accept, every subfile line whose selection field is neither blank nor 'X' causes the
message "Please key in 'X' to select exam code."; the screen is re-displayed and nothing
is submitted.
Source: SXM652.RPG lines 136-142 and error table line 225.

### BR-008: An empty selection list is rejected
If the load found no qualifying rows for the entered period, the message "No Records
available for select, please check." is shown and the screen restarts.
Source: SXM652.RPG lines 124-127 and error table line 226.

### BR-009: Cmd06 marks every loaded line
The Select All command walks the subfile storage and sets 'X' on every existing line.
Source: SXM652.RPG lines 61-69 (Cmd06 / KF loop, CHAIN SCRN2, MOVEL 'X').

### BR-010: One batch job is submitted per selected exam, for fee id zero
On Cmd07 the program calls the submit controller SXM651CL once per 'X'-marked line with
exam number, exam period, and fee id 0. SXM651CL resolves the run queue via MENU16
(queue reference 8228) and submits job SXM651JQ to it.
Source: SXM652.RPG lines 148-158 (CALL 'SXM651CL'); SXM651CL.CLP lines 19-29.

### BR-011: The batch report job overrides two printer files with different page settings before printing
The submitted job SXM651JQ overrides printer file SXM651RP (page size *N 240, 15 CPI)
and printer file SXM651R2 (page size *N 132, 10 CPI), then calls report program SXM651
with exam code, report year-month and fee id. SXM651 prints the Examiner Fee Report
(YMS & Satellite; changed 171215) on its printer files.
Source: SXM651JQ.CLP lines 9-12; SXM651.RPG header lines 1-9 and file/printer specs.

### BR-012: The examiner fee report reads teacher, assignment, examiner-fee-rate and royalty data
The report program references the teacher master (TCMST), exam teacher assignment
(SXMTCH), examiner fee rate (SXMERF), grade detail (SGMGRDL2), royalty rate listing
(SXMRYTL1), exam master (SGMEXM), exam period detail listing (SXMEPRL1) and the string
tables TBLSTR/SFCSTR while producing examiner payment figures; date display uses
DAT508/DAT507 and the ARR004 array utility supports its sorting.
Source: SXM651.RPG file specs and CALL lines (DAT508, DAT507, ARR004).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open screen SXM652] --> B{Exam Period entered}
    B -->|blank| C[Error: period must not be blank]
    C --> A
    B -->|entered| D{SGM525 format valid}
    D -->|no| E[Error: Exam Period not valid]
    E --> A
    D -->|yes| F{DAT506 year range valid}
    F -->|no| G[Show validator error]
    G --> A
    F -->|yes| H[Load subfile from exam period detail listing]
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
    M -->|no| O[For each X line call SXM651CL]
    O --> P[Submit batch job SXM651JQ to run queue 8228]
    P --> Q[SXM651 prints examiner fee report]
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
| Exam Period Detail Listing | SXMEPRL1 | Read (positioned by period) -- source of the selection list |
| Exam Master | SGMEXM | Read (chain by exam number) -- description |
| System Control | MENUCTL | Read (chain key 1) -- screen header/footer |
| Teacher Master | TCMST | Read by batch report SXM651 (name tentative) |
| Exam Teacher Assignment | SXMTCH | Read by batch report SXM651 (name tentative) |
| Examiner Fee Rate | SXMERF | Read by batch report SXM651 (name tentative) |
| Grade Detail | SGMGRDL2 | Read by batch report SXM651 |
| Exam Royalty Rate Listing | SXMRYTL1 | Read by batch report SXM651 |
| School Master | TBLSTR | Read by batch report SXM651 |
| Store/Class String Table | SFCSTR | Read by batch report SXM651 |
| Report printer files | SXM651RP, SXM651R2, SXM651R3 | Write by batch report SXM651 |

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM652 | DATE10 | System date with century | Available (CTLSRC) |
| SXM652 | DAT507 | Date format conversion | Available (CTLSRC) |
| SXM652 | SGM525 | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM652 | DAT506 | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM652 | SXM651CL | Submit one report job per selected exam | Available (staged, same folder) |
| SXM651CL | MENU16 | Run queue for reference 8228 | Available (CTLSRC) |
| SXM651CL | SXM651JQ (SBMJOB) | Batch job wrapper | Available (staged, same folder) |
| SXM651JQ | SXM651 | Examiner fee report | Available (staged, same folder) |
| SXM651 | DAT508, DAT507 | Date display/conversion | Available (staged _SUBPROGRAMS) |
| SXM651 | ARR004 | Array utility for report sorting | Available (staged _SUBPROGRAMS) |

### Database Files Used

Read-only access to SXMEPRL1, SGMEXM, MENUCTL (panel) and the report files listed in
section 7 (batch program). No database writes; the report writes only printer files.

## 9. Security and Authorization

No CLP wrapper is staged for SXM652. Rule applied: "No CLP wrapper -- called directly
from the menu/job; authorisation enforced by the calling menu and IBM i object
authority." SXM651CL performs no user-authority check of its own; the batch job runs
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
| File layouts not staged | SXMEPRL1, SGMEXM, TCMST, SXMTCH, SXMERF and the other report-side file layouts are not staged; fields are provable from RPG usage only. Full layouts: Unable to determine from source code. |
| Report interior logic | SXM651.RPG (~50 KB) reviewed at header/file-spec/call level; full line-level formatting: Unable to determine from source code. |
| Third printer file | The report declares three printer files (SXM651RP/R2/R3); which outputs use R3: Unable to determine from source code. |
| No completion feedback | The panel returns after submitting jobs; no on-screen confirmation and no MSGJOBQ call in this chain. |

## 12. Considerations for Modernisation

- Same panel pattern as SXM653/SXM655/SXM679 -- unify selection screens.
- Fee id 0 hard-coded for this panel; document fee-id enumerations.
- MENU16 queue reference 8228 hard-coded in the submit CLP.

---

*End of SXM652 Business Rules Wiki -- Business View v2.0, module S484.*
*Sources: 01_SOURCE_FILE\SXM652_YMS_Examiner_Payment_Reports\ (SXM652.RPG, SXM652FM.DSPF, SXM651.RPG, SXM651CL.CLP, SXM651JQ.CLP, SXM651RP.PRTF, SXM651R2.PRTF, SXM651R3.PRTF).*
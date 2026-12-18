# YMS Exam Fee Collection Reports
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **YMS Exam Fee Collection Reports** module
(module S481, primary program SXM653). It is written in plain business language for
functional readers; program identifiers appear only where they are the evidence source.
Every rule is traceable to the staged source files listed in Appendix B of the Functional
Specification.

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
11. [Known Gaps and Business Risks](#11-known-gaps-and-migration-notes)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The YMS Exam Fee Collection Reports module lets a school administration user request the
exam fee collection reports for one or more examinations of a given exam period
(year/month). The screen lists every examination code recorded in the exam period detail
listing for the entered period (excluding void entries and rows carrying a non-zero fee
id), and the user marks the exams to be reported with an 'X'. On Accept, each selected
exam is handed to a batch submission chain that runs the exam fee summary and detail
report program (SXM654) in a separate background job; results are spooled to printer
files, not shown on screen.

## 2. How to Access This Module

- Menu name: **YMS Exam Fee Collection Reports** (module S481).
- The primary program SXM653 has **no CLP wrapper staged**; it is called directly from
  the menu, so authorisation is enforced by the calling menu and IBM i object authority.
- Screen title line: "Print YMS Exam Fee Collection Report" (screen SXM653).
- Operator keys: Cmd01 = Return, Cmd06 = Select All, Cmd07 = Accept.

## 3. User Stories

Short list (full text in `SXM653-User-Stories.md`):

1. US-001 -- Request fee collection reports for selected exams of a period
2. US-002 -- Select all listed exams at once
3. US-003 -- Get immediate feedback for an invalid or empty exam period
4. US-004 -- Receive one batch job per selected exam

## 4. Business Rules

### BR-001: Exam period is mandatory and must be in year-month format
The user must enter an exam period as a six-digit year-month value (YYYYMM). A blank
period stops processing with the message "Exam Period must not be blank."
Source: SXM653.RPG lines 73-76 and error table line 223.

### BR-002: Exam period format and year range are validated by shared date utilities
The entered period is converted to a day-month-year date (first day of the period) and
checked twice: first by the date-format validator (SGM525) -- failure gives "Exam Period
not valid." -- then by the year-range validator (DAT506) -- failure returns the
validator's own error text. Either failure re-displays the screen with the period field
flagged.
Source: SXM653.RPG lines 77-111 (CALL 'SGM525', CALL 'DAT506').

### BR-003: The selection list is built from the exam period detail listing for the entered period only
The subfile is loaded by positioning the exam period detail listing (SXMEPRL1) at the
entered period and reading forward. Only rows whose fee id field is zero are listed.
Source: SXM653.RPG lines 169-192 (SETLL/READE on SXMEPRL1, SXPFID IFEQ 0).

### BR-004: Void exam period entries are excluded from the list
Rows in the exam period detail listing whose status is 'V' (void) are skipped and never
appear in the selection list.
Source: SXM653.RPG lines 194-196 (SXPSTS IFEQ 'V' -> skip).

### BR-005: Each exam code appears at most once in the list (first occurrence wins)
While loading, the program remembers the last exam code written; a subsequent detail row
with the same exam code is skipped, so duplicate detail rows for one exam produce a
single list line.
Source: SXM653.RPG lines 188, 198-210 (SXPEXC compared with previous code XXPEXC).

### BR-006: Exam descriptions are resolved from the exam master on a best-effort basis
For each listed exam number, the exam master (SGMEXM) is read to obtain the exam
description; if no master record exists the description is left blank and no error is
raised.
Source: SXM653.RPG lines 199-203 (CHAIN SGMEXM, indicator 96 not branched on).

### BR-007: Selection marks must be 'X' only
On Accept, every subfile line whose selection field is neither blank nor 'X' causes the
message "Please key in 'X' to select exam code."; the screen is re-displayed with the
offending line flagged and nothing is submitted.
Source: SXM653.RPG lines 136-142 and error table line 225.

### BR-008: An empty selection list is rejected
If the load found no qualifying rows for the entered period, the message "No Records
available for select, please check." is shown and the screen restarts.
Source: SXM653.RPG lines 124-127 and error table line 226.

### BR-009: Cmd06 marks every loaded line
The Select All command walks the subfile storage (up to the loaded record count) and
sets the selection flag 'X' on every existing line.
Source: SXM653.RPG lines 61-69 (Cmd06 / KF loop, CHAIN SCRN2, MOVEL 'X').

### BR-010: One batch job is submitted per selected exam, for fee id zero
On Cmd07 the program walks the subfile and calls the submit controller SXM654CL once per
'X'-marked line, passing the exam number, the exam period, and fee id 0. SXM654CL asks
the menu control utility (MENU16, queue reference 8228) for the run queue and submits
job SXM654JQ to that queue.
Source: SXM653.RPG lines 148-158 (CALL 'SXM654CL'); SXM654CL.CLP lines 19-29 (MENU16, SBMJOB).

### BR-011: The batch report job overrides the main printer file before printing
The submitted job SXM654JQ overrides printer file SXM654RP (page size not limited,
15 characters per inch) and then calls report program SXM654 with the exam number,
report year-month, and fee id. SXM654 produces the Exam Fee Summary & Details report
(YMS & Satellite) on printer files SXM654RP and SXM654R2.
Source: SXM654JQ.CLP lines 9-11; SXM654.RPG header lines 1-10 and file/printer specs
lines 11-30.

### BR-012: Exams 59 and 85 carry an extra "PFT" fee-rate line
In the report program, when the requested exam number is 59 or 85, an additional fee
rate is looked up (grade '88' from the exam period rate detail, exam 85 family) and
carried into the fee summary as an extra rate/count/amount line.
Source: SXM654.RPG lines 107-145 ("If exam code= 'YMP', add PFT"; WEXM IFEQ 59 OREQ 85).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open screen SXM653] --> B{Exam Period entered}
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
    M -->|no| O[For each X line call SXM654CL]
    O --> P[Submit batch job SXM654JQ to run queue 8228]
    P --> Q[SXM654 prints fee summary and details]
    Q --> Z
```

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Exam Period | Must not be blank | Message "Exam Period must not be blank." (error 1), screen flagged, restart |
| V-02 | Exam Period | Must be a valid calendar date in the first-day-of-period form (SGM525) | Message "Exam Period not valid." (error 2), restart |
| V-03 | Exam Period | Year must be inside the accepted range (DAT506) | Validator's own error text returned in the error line, restart |
| V-04 | Selection list | Must contain at least one row for the period | Message "No Records available for select, please check." (error 4), restart |
| V-05 | Selection marks | Only blank or 'X' accepted | Message "Please key in 'X' to select exam code." (error 3), offending line flagged, restart |

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Exam Period Detail Listing | SXMEPRL1 | Read (positioned read by period) -- source of the selection list |
| Exam Master | SGMEXM | Read (chain by exam number) -- exam description |
| System Control | MENUCTL | Read (chain key 1) -- screen header/footer text |
| Exam Period Rate Detail | SXMEPRL2 | Read by batch report SXM654 -- fee rate lookup |
| Exam Royalty Rate Listing | SXMRYTL1 | Read by batch report SXM654 |
| Exam Application | SXMEAP | Read by batch report SXM654 |
| Student Master | SSTMST | Read by batch report SXM654 |
| Payment Header / History / Detail | SPMPAY, SPMPYHL3, SPMPYD | Read by batch report SXM654 -- payment amounts |
| Exam Schedule Detail | SXMSDDL2 | Read by batch report SXM654 |
| Grade Master / Grade Detail | SGMGRD, SGMGRDL2 | Read by batch report SXM654 -- grade names and PFT rate |
| School Master | TBLSTR | Read by batch report SXM654 -- school names |
| Store/Class string table | SFCSTR | Read by batch report SXM654 |
| Report printer files | SXM654RP, SXM654R2 | Write by batch report SXM654 |

Field-level layouts for the files other than the display/controller files are not staged;
see Known Gaps.

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM653 | DATE10 | System date with century | Available (CTLSRC) |
| SXM653 | DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| SXM653 | SGM525 | Date format validation | Available (staged in _SUBPROGRAMS) |
| SXM653 | DAT506 | Year-range validation | Available (staged in _SUBPROGRAMS) |
| SXM653 | SXM654CL | Submit one report job per selected exam | Available (staged, same folder) |
| SXM654CL | MENU16 | Resolve run queue for queue reference 8228 | Available (CTLSRC) |
| SXM654CL | SXM654JQ (via SBMJOB) | Batch job wrapper | Available (staged, same folder) |
| SXM654JQ | SXM654 | Exam fee summary & detail report | Available (staged, same folder) |
| SXM654 | DAT508, DAT507 | Date display/conversion | Available (staged in _SUBPROGRAMS) |
| SXM654 | ARR004 | Array utility for report sorting | Available (staged in _SUBPROGRAMS) |

### Database Files Used

Read-only access to SXMEPRL1, SGMEXM, MENUCTL (panel) and the report files listed in
section 7 (batch program). No file is written by the panel program; the batch program
writes only the printer files SXM654RP and SXM654R2.

## 9. Security and Authorization

No CLP wrapper is staged for SXM653. Rule applied: "No CLP wrapper -- called directly
from the menu/job; authorisation enforced by the calling menu and IBM i object
authority." The submit controller SXM654CL performs no user-authority check of its own
(it resolves the run queue via MENU16 and submits SXM654JQ); the batch job therefore
runs under the submitting profile's authority. The report printer files use the standard
OVRPRTF override set by SXM654JQ.

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| 1 | Exam Period must not be blank. | Period entered as zero/blank on Cmd07 |
| 2 | Exam Period not valid. | SGM525 format check fails |
| 3 | Please key in 'X' to select exam code. | A subfile mark is neither blank nor 'X' |
| 4 | No Records available for select, please check. | Subfile load produced no rows |
| (DAT506) | Text supplied by the year-range validator | Period year outside accepted range |

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| File layouts not staged | Physical file definitions for SXMEPRL1, SGMEXM, SXMEPRL2 and the SXM654 report files are not in staging; fields above are provable from RPG usage only. Full layouts: Unable to determine from source code. |
| Report interior logic | SXM654.RPG (companion batch report) was reviewed at header, file-spec and key-logic level; its full line-level report formatting is documented in the Functional Specification at the level provable from source. Detailed per-line layouts: Unable to determine from source code. |
| No authority check in submit chain | SXM654CL/SXM654JQ do not re-check user authority; security rests on menu entry and object authority. |
| Third printer file removed | A third printer file spec (SXM654R3) is commented out in SXM654.RPG (see Technical Observations of the FS); only SXM654RP and SXM654R2 are active. |
| No confirmation of job completion | The panel returns immediately after submitting jobs; there is no on-screen confirmation that the reports printed. MSGJOBQ is not called by this chain. |

## 12. Considerations for Modernisation

- The panel pattern (period entry + 'X'-mark subfile + one SBMJOB per selection) repeats
  across the SXM652/SXM655/SXM679 report families and could be unified into a single
  parameterised selection screen with a job-submission service.
- Fee id semantics (0 from this panel, 999 from the satellite panel, 100 in the
  SXM666 chain) are hard-coded magic numbers; a documented enumeration would ease
  migration.
- MENU16 queue reference 8228 is hard-coded in every submit CLP; move to configuration.
- Printer overrides live in the job CLPs; a spool management service would centralise
  page-size/ CPI settings.

---

*End of SXM653 Business Rules Wiki -- Business View v2.0, module S481.*
*Sources: 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\ (SXM653.RPG, SXM653FM.DSPF, SXM654.RPG, SXM654CL.CLP, SXM654JQ.CLP, SXM654RP.PRTF, SXM654R2.PRTF).*
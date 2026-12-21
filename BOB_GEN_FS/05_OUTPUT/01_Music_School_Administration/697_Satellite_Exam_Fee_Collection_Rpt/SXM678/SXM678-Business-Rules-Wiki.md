# Satellite Exam Fee Collection Rpt
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Satellite Exam Fee Collection Rpt**
module (module S697, primary program SXM678). It is written in plain business language
for functional readers; program identifiers appear only where they are the evidence
source. Every rule is traceable to the staged source files listed in Appendix B of the
Functional Specification.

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

The Satellite Exam Fee Collection Rpt module lets a school administration user request
the exam fee collection reports for one or more examinations of a given exam period
(year/month), for the satellite exam-fee family. The screen lists every examination
code recorded in the exam period detail listing for the entered period (excluding void
entries and rows carrying a non-zero fee id), and the user marks the exams to be
reported with an 'X'. On Accept (Cmd07), each selected exam is handed to a batch
submission chain that runs the exam fee summary and detail report program (SXM654) in
a separate background job; the chain is called with fee id 999, which selects the
satellite family of the shared report. Results are spooled to printer files, not shown
on screen.

## 2. How to Access This Module

- Menu name: **Satellite Exam Fee Collection Rpt** (module S697).
- The primary program SXM678 has **no CLP wrapper staged** in its module folder; it is
  called directly from the menu, so authorisation is enforced by the calling menu and
  IBM i object authority. The calling menu definition itself is not staged: Unable to
  determine from source code.
- Screen title line: "Print Satellite Exam Fee Collection Rpt".
- Operator keys: Cmd01 = Return, Cmd06 = Select All, Cmd07 = Accept.

## 3. User Stories

Short list (full text in `SXM678-User-Stories.md`):

1. US-001 -- Request satellite fee collection reports for selected exams of a period
2. US-002 -- Select all listed exams at once
3. US-003 -- Get immediate feedback for an invalid or empty exam period
4. US-004 -- Receive one batch job per selected exam

## 4. Business Rules

### BR-001: Exam period is mandatory and must be in year-month format
The user must enter an exam period as a six-digit year-month value (YYYYMM). A blank
period stops processing with the message "Exam Period must not be blank."
Source: SXM678.RPG lines 70-73 (period zero check) and error table line 220.

### BR-002: Exam period format and year range are validated by shared date utilities
The entered period is converted to a day-month-year date (first day of the period) and
checked twice: first by the date-format validator (SGM525) -- failure gives "Exam
Period not valid." -- then by the year-range validator (DAT506) -- failure returns the
validator's own error text. Either failure re-displays the screen with the period field
flagged. These checks run on every command cycle, not only on Accept.
Source: SXM678.RPG lines 75-107 (conversion, CALL 'SGM525', CALL 'DAT506').

### BR-003: The selection list is built from the exam period detail listing for the entered period only
The subfile is loaded by positioning the exam period detail listing (SXMEPRL1) at the
entered period and reading forward. Only rows whose fee id field is zero are listed;
the satellite-vs-YMS family is NOT selected here -- it is selected by the fee id
parameter passed downstream (BR-012).
Source: SXM678.RPG lines 166-214 (SETLL/READE on SXMEPRL1, non-zero fee id rows skipped
at line 189).

### BR-004: Void exam period entries are excluded from the list
Rows in the exam period detail listing whose status is 'V' (void) are skipped and never
appear in the selection list.
Source: SXM678.RPG lines 191-193 (void status check, skip to next row).

### BR-005: Each exam code appears at most once in the list (first occurrence wins)
While loading, the program remembers the last exam code written; a subsequent detail
row with the same exam code is skipped, so duplicate detail rows for one exam produce a
single list line.
Source: SXM678.RPG lines 185, 195-207 (current exam code compared with the previously
written code).

### BR-006: Exam descriptions are resolved from the exam master on a best-effort basis
For each listed exam number, the exam master (SGMEXM) is read to obtain the exam
description; if no master record exists the description is left blank and no error is
raised.
Source: SXM678.RPG lines 199-200 (chain by exam number; missing row leaves the
description blank).

### BR-007: Selection marks must be 'X' only
On Accept, every subfile line whose selection field is neither blank nor 'X' causes the
message "Please key in 'X' to select exam code."; the screen is re-displayed with the
offending line flagged and nothing is submitted.
Source: SXM678.RPG lines 129-141 (mark scan loop) and error table line 222.

### BR-008: An empty selection list is rejected
If the load found no qualifying rows for the entered period, the message "No Records
available for select, please check." is shown and the screen restarts.
Source: SXM678.RPG lines 121-124 and error table line 223.

### BR-009: Cmd06 marks every loaded line
The Select All command walks the subfile storage (up to the loaded record count) and
sets the selection flag 'X' on every existing line. Cmd06 never submits jobs.
Source: SXM678.RPG lines 58-66 (Cmd06 loop, chain each stored line, mark 'X').

### BR-010: One batch job is submitted per selected exam, for fee id 999 (satellite)
The submission loop is reached only when the Accept key (Cmd07) is pressed; on any
other command cycle the program returns to the screen display without submitting. On
Accept, the program walks the subfile and calls the submit controller SXM654CL once per
'X'-marked line, passing the exam number, the exam period, and fee id 999. SXM654CL
asks the menu control utility (MENU16, queue reference 8228) for the run queue and
submits job SXM654JQ to that queue.
Source: SXM678.RPG lines 143-155 (accept gate at line 143; CALL 'SXM654CL' at line 149
with fee id 999 at line 152); SXM654CL.CLP lines 19-29 (MENU16, SBMJOB).

### BR-011: The batch report job overrides the main printer file before printing
The submitted job SXM654JQ overrides printer file SXM654RP (page size not limited,
15 characters per inch) and then calls report program SXM654 with the exam number,
report year-month, and fee id. SXM654 produces the Exam Fee Summary & Details report
(YMS & Satellite) on printer files SXM654RP and SXM654R2. The panel returns
immediately after submitting the jobs; no completion message is shown.
Source: SXM654JQ.CLP lines 9-11; SXM654.RPG header lines 1-10 and printer file specs
lines 28-30.

### BR-012: The fee id parameter selects the report family (999 = satellite)
This panel always submits fee id 999; the twin YMS panel (SXM653, module S481) always
submits fee id 0. Inside the shared report program, fee id 0 restricts processing to
the YMS-only rows (fee id = 0 rows), while a non-zero fee id (999 from this panel)
removes that fee-id restriction so the satellite rows are reported.
Source: SXM678.RPG line 152 (PARM 999); SXM653.RPG line 155 (PARM 0); SXM654.RPG
lines 162-178 and 329-337 (fee id filter active only for fee id 0, with the "Only YMS"
comment at line 329).

### BR-013: Exams 59 and 85 carry an extra "PFT" fee-rate line
In the report program, when the requested exam number is 59 or 85, an additional fee
rate is looked up (grade '88' from the grade detail / exam period rate detail) and
carried into the fee summary as an extra rate/count/amount line. This applies to the
satellite run as well.
Source: SXM654.RPG lines 107-145 ("If exam code= 'YMP', add PFT"; exam number 59 or 85
check).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open screen SXM678] --> B{Exam Period entered}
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
    L --> A
    K -->|edit period| H
    K -->|Cmd07| M{Any mark other than X}
    M -->|yes| N[Error: key in X to select]
    N --> A
    M -->|no| O[For each X line call SXM654CL with fee id 999]
    O --> P[Submit batch job SXM654JQ to run queue 8228]
    P --> Q[SXM654 prints satellite fee summary and details]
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

Note: validations V-01 to V-03 execute on every command cycle (the validation code
sits before the command-specific branches), so an invalid period also blocks Cmd06
(Select All). Job submission happens only on Cmd07 (Accept).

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
| Report printer files | SXM654RP, SXM654R2 | Written by batch report SXM654 |

Field-level layouts for the physical files are not staged; see Known Gaps.

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM678 | DATE10 | System date with century | Available (CTLSRC) |
| SXM678 | DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| SXM678 | SGM525 | Date format validation | Available (staged in _SUBPROGRAMS) |
| SXM678 | DAT506 | Year-range validation | Available (staged in _SUBPROGRAMS) |
| SXM678 | SXM654CL | Submit one report job per selected exam (fee id 999) | Available (staged, SXM653 folder -- shared with module S481) |
| SXM654CL | MENU16 | Resolve run queue for queue reference 8228 | Available (CTLSRC) |
| SXM654CL | SXM654JQ (via SBMJOB) | Batch job wrapper | Available (staged, SXM653 folder) |
| SXM654JQ | SXM654 | Exam fee summary and detail report | Available (staged, SXM653 folder) |
| SXM654 | DAT508, DAT507 | Date display/conversion | Available (staged in _SUBPROGRAMS) |
| SXM654 | ARR004 | Name resolution utility for report detail lines | Available (staged in _SUBPROGRAMS) |

### Database Files Used

Read-only access to SXMEPRL1, SGMEXM, MENUCTL (panel) and the report files listed in
section 7 (batch program). No file is written by the panel program; the batch program
writes only the printer files SXM654RP and SXM654R2.

## 9. Security and Authorization

No CLP wrapper is staged for SXM678. Rule applied: "No CLP wrapper -- called directly
from the menu/job; authorisation enforced by the calling menu and IBM i object
authority." No SGM580/GETUSR call exists in the staged entry path. The submit
controller SXM654CL performs no user-authority check of its own (it resolves the run
queue via MENU16 and submits SXM654JQ); the batch job therefore runs under the
submitting profile's authority.

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| 1 | Exam Period must not be blank. | Period entered as zero/blank on any command cycle |
| 2 | Exam Period not valid. | SGM525 format check fails |
| 3 | Please key in 'X' to select exam code. | A subfile mark is neither blank nor 'X' |
| 4 | No Records available for select, please check. | Subfile load produced no rows |
| (DAT506) | Text supplied by the year-range validator | Period year outside accepted range |

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| Entry CLP not staged | No CLP member exists in the SXM678 module folder; the calling menu definition is not staged, so the exact menu entry (call parameters, menu authority level): Unable to determine from source code. |
| File layouts not staged | Physical file definitions for SXMEPRL1, SGMEXM and the SXM654 report files are not in staging; fields above are provable from RPG usage only. Full layouts: Unable to determine from source code. |
| Report interior logic | SXM654.RPG (companion batch report, shared with module S481) is documented at the level provable from source in the S481 Functional Specification; per-line report layouts: Unable to determine from source code. |
| No authority check in submit chain | SXM654CL/SXM654JQ do not re-check user authority; security rests on menu entry and object authority. |
| No confirmation of job completion | The panel returns immediately after submitting jobs; there is no on-screen confirmation that the reports printed. MSGJOBQ is not called by this chain. |
| Cut-and-paste family | SXM678 is a structural twin of SXM669 (module S698, satellite examiner payment reports) and SXM653 (module S481, YMS); the only differences are the program id, display file, screen title and the submit-target CLP. A fix to one panel is not automatically applied to the others. |
| Commented-out code | SXM678.RPG and SXM678FM.DSPF contain no column-7 dashed commented-out code (0 lines, verified). The companion SXM654.RPG contains commented-out code, documented in the S481 Functional Specification (Technical Observations). |

## 12. Considerations for Modernisation

- The panel pattern (period entry + 'X'-mark subfile + one SBMJOB per selection)
  repeats across the SXM653/SXM669/SXM678 report family and could be unified into a
  single parameterised selection screen with a job-submission service.
- Fee id semantics (0 from the YMS panel, 999 from this satellite panel) are hard-coded
  magic numbers; a documented enumeration would ease migration.
- MENU16 queue reference 8228 is hard-coded in the submit CLP; move to configuration.
- Printer overrides live in the job CLP; a spool management service would centralise
  page-size/CPI settings.
- Surface spool status to the user instead of fire-and-forget submission.

---

*End of SXM678 Business Rules Wiki -- Business View v2.0, module S697.*
*Sources: 01_SOURCE_FILE\SXM678_Satellite_Exam_Fee_Collection_Rpt\ (SXM678.RPG, SXM678FM.DSPF) and shared companion chain in 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\ (SXM654.RPG, SXM654CL.CLP, SXM654JQ.CLP, SXM654RP.PRTF, SXM654R2.PRTF).*

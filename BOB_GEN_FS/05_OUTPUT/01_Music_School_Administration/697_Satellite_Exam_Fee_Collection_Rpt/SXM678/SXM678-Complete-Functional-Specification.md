# SXM678 -- Satellite Exam Fee Collection Rpt
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | To be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | To be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | To be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.5 |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The Satellite Exam Fee Collection Rpt module (S697) lets a school administration user
select one or more examinations for an exam period (YYYYMM) from a subfile built out of
the exam period detail listing, and submit the satellite Exam Fee Summary & Details
report as background batch jobs -- one job per selected exam. The panel program (SXM678)
validates the period, lists qualifying exams (fee id 0 rows, not void, deduplicated by
exam code), and on Accept (Cmd07) calls the shared submit controller SXM654CL per
selection, always passing fee id 999. Fee id 999 selects the satellite family of the
shared report program SXM654 (the YMS panel SXM653 passes 0, which restricts the report
to YMS-only rows). SXM654CL resolves the run queue via MENU16 (queue reference 8228)
and submits job SXM654JQ, which overrides printer file SXM654RP and calls report
program SXM654. The module targets OPM RPG III on IBM i (AS/400), fixed-format,
command-key driven. No CLP wrapper is staged for the panel; the menu calls the RPG
directly.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM678.RPG | Panel program (selection screen) | 01_SOURCE_FILE\SXM678_Satellite_Exam_Fee_Collection_Rpt\SXM678.RPG |
| SXM678FM.DSPF | Display file (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\SXM678_Satellite_Exam_Fee_Collection_Rpt\SXM678FM.DSPF |
| SXM654.RPG | Batch report program (companion, shared with module S481) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654.RPG |
| SXM654CL.CLP | Per-exam submit controller (companion) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654CL.CLP |
| SXM654JQ.CLP | Batch job wrapper (companion) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654JQ.CLP |
| SXM654RP.PRTF | Printer file -- main report (companion) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654RP.PRTF |
| SXM654R2.PRTF | Printer file -- second report (companion) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654R2.PRTF |

### 1.2 Scope

**In scope:** panel behaviour (validation, subfile load, selection, per-exam submit
calls) and the shared companion print chain (submit controller, job wrapper, report
program entry logic, satellite fee-id handling, PFT special case).

**Out of scope (Not found or not staged):** the entry CLP for the menu (no CLP member
staged; menu definition: Unable to determine from source code); SXM654's full line-level
report formatting (documented at provable level only, with module S481); physical file
definitions of all database files; MENU16 interior logic (Available (CTLSRC), interface
documented from the call).

---

## 2. Program Overview

### 2.1 SXM678 -- Panel Program (primary)

Opens MENUCTL (chain key 1) for the screen header/footer text, fetches the
century-inclusive system date (DATE10, then DAT507 to convert it to year-month-day for
the screen date line), and loops on the control screen and footer screen. Cmd01 exits.
Cmd06 marks every stored subfile line. Every command cycle re-validates the exam period
(blank -> error 1; format via SGM525 -> error 2; year range via DAT506 -> validator
text). When the period field changed, the subfile is reloaded from the exam period
detail listing (SXMEPRL1) positioned at the period: rows with non-zero fee id and rows
with void status are skipped, duplicate exam codes collapse to one line, and the exam
description is resolved from the exam master (SGMEXM) on a best-effort basis. Job
submission is reached only when the Accept key (Cmd07) is pressed: the marks are
checked (blank or 'X' only), and SXM654CL is called once per 'X' line with exam number,
period, and fee id 999.

### 2.2 SXM678FM -- Display File

SCRN1 (subfile control: SFLSIZ 14 / SFLPAG 13, KEEP/BLINK/OVERLAY, command keys Cmd01,
Cmd07, Cmd06, change detection on the period field, subfile clear and display
control), SCRN2 (subfile: selection box, exam code, exam number, exam description),
SCRN3 (footer with command help and the 60-character error line). Screen header shows
program id SXM678, title "Print Satellite Exam Fee Collection Rpt", and the system
date/time. The subfile description column is displayed in colour, the exam number in a
zero-suppressed six-digit edit.

### 2.3 SXM654CL -- Submit Controller (companion, Available, staged in the SXM653 folder)

Parameters: exam number (numeric 6), year-month (numeric 6), fee id (numeric 3). Calls
MENU16 with queue reference 8228 to obtain the run queue, then SBMJOBs
`CALL PGM(SXM654JQ)` with the three parameters converted to character, on that queue.
No authority check. Shared with module S481 (YMS Exam Fee Collection Reports).

### 2.4 SXM654JQ -- Batch Job Wrapper (companion, Available, staged in the SXM653 folder)

OVRPRTF FILE(SXM654RP) PAGESIZE(*N 240) CPI(15); then CALL SXM654 with exam code,
report YM, fee id.

### 2.5 SXM654 -- Batch Report Program (companion, Available, staged in the SXM653 folder)

"Exam Fee Summary & Details (YMS & Satellite)". Reads MENUCTL and the reference/payment
files listed in section 12, writes printer files SXM654RP and SXM654R2 (a third spec,
SXM654R3, is commented out in SXM654.RPG). Calls DAT508/DAT507 for dates and ARR004 as
a name-resolution utility. Fee id handling: fee id 0 restricts processing to YMS-only
rows (fee id = 0 rows, "Only YMS" comment in source); a non-zero fee id (999, as
submitted by this panel) removes the fee-id restriction so the satellite rows are
reported. Special case: for exam numbers 59 or 85 an additional PFT fee rate (grade
'88' from the grade detail / exam period rate detail) is added to the fee summary.

---

## 3. Functional Specification

### 3.1 Screen entry and period validation
The user keys an exam period (YYYYMM). On every command cycle the program: clears the
error flags and error line; exits on Cmd01; on Cmd06 marks all stored subfile lines
'X'; validates the period (blank -> error 1; format via SGM525 -> error 2; year range
via DAT506 -> validator text); and reloads the subfile when the period field changed
(New Search option routine).

### 3.2 Subfile load
Positions the exam period detail listing at the period (set-lower-limit), reads
forward to end-of-file. For each row: skip if the fee id is not zero; skip if the
status is void; skip if the exam code equals the previously written code; otherwise
write a subfile line (selection box blank, exam code, exam number, description from the
exam master when found). The subfile display is enabled when the first row is written;
the loaded count is remembered for the select-all and submit walks.

### 3.3 Accept processing
If no rows were loaded, the "No Records available for select, please check." message is
shown and the screen restarts. The program then scans every stored subfile line: any
selection value that is not blank and not 'X' causes the "Please key in 'X' to select
exam code." message, flags the line, and restarts. Submission is gated on the Accept
key (Cmd07): if Accept was not pressed, control returns to the screen display without
submitting. On Accept, for each line marked 'X' the program calls the submit
controller with exam number, period, and fee id 999 (satellite family).

### 3.4 Batch print chain
SXM654CL -> MENU16 (queue reference 8228) -> SBMJOB SXM654JQ -> OVRPRTF SXM654RP ->
SXM654 -> printer files SXM654RP / SXM654R2. One job per selected exam; the panel
returns immediately with no completion feedback.

---

## 4. Logical Application Structure

- Presentation: SXM678FM (SCRN1 control, SCRN2 subfile, SCRN3 footer).
- Control: SXM678 (validation, subfile build, accept-gated dispatch).
- Integration: SXM654CL (queue resolution + SBMJOB), SXM654JQ (spool override),
  SXM654 (report engine) -- shared companion chain, staged with module S481.
- Shared services: DATE10, DAT507, DAT508, DAT506, SGM525, MENU16, ARR004, MENUCTL.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
See section 3. The flow is: enter period -> validate (every cycle) -> load subfile on
period change -> mark -> Accept (Cmd07) -> submit one batch job per mark with fee id
999 -> panel ends.

### 5.2 Process Flow Diagram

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

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| Period blank | Period = 0 | Error 1, restart | Continue |
| Format check | SGM525 returns 'Y' | Error 2, restart | Continue |
| Year range | DAT506 returns 'Y' | Validator error text, restart | Continue |
| Row fee id | Fee id = 0 | Eligible for the list | Skip row |
| Row status | Status = 'V' (void) | Skip row | Continue |
| Duplicate code | Exam code = previous code | Skip row | Write line |
| Master found | Exam master chain hit | Description shown | Description blank |
| Marks valid | Mark blank or 'X' | Continue | Error 3, restart |
| Accept gate | Accept key (Cmd07) pressed | Proceed to submission | Re-display, no submission |
| Submission | Line marked 'X' (on Accept) | CALL SXM654CL with fee id 999 | Skip line |
| Report fee-id filter (SXM654) | Fee id parameter = 0 | YMS-only rows (fee id 0) processed | Fee-id restriction removed (satellite, fee id 999) |
| PFT special (SXM654) | Exam number 59 or 85 | Add grade-88 PFT rate line | Normal rate handling |

---

## 7. State Transitions

The panel holds no persistent state. Subfile lines transition blank -> marked ('X') ->
submitted (job created, on Accept) or rejected (bad mark -> screen flagged). Batch jobs
transition submitted -> running (on the run queue resolved via MENU16 reference 8228)
-> spooled (SXM654RP / SXM654R2). Job completion is not reported back to the panel.

---

## 8. Business Rules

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


---

## 9. User Stories

# Satellite Exam Fee Collection Rpt
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Satellite Exam Fee Collection Rpt** module (S697, primary
program SXM678). Roles are expressed in plain business terms. Each acceptance criterion
is testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S697 -- Satellite Exam Fee Collection Rpt |
| Primary Program | SXM678 (panel) with batch companion chain SXM654CL / SXM654JQ / SXM654 (shared, staged in the SXM653 folder) |
| Controller | None staged for the panel; SXM654CL is the per-exam submit controller |
| Menu | Satellite Exam Fee Collection Rpt (screen title "Print Satellite Exam Fee Collection Rpt") |
| Access Level | No CLP wrapper -- authorisation enforced by the calling menu and IBM i object authority |
| Source Files | 01_SOURCE_FILE\SXM678_Satellite_Exam_Fee_Collection_Rpt\ (SXM678.RPG, SXM678FM.DSPF); companion chain in 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\ (SXM654.RPG, SXM654CL.CLP, SXM654JQ.CLP, SXM654RP.PRTF, SXM654R2.PRTF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Request satellite exam fee collection reports | US-001, US-002, US-003 |
| Epic 2: Batch submission and output | US-004 |

## How to Access This Module

Menu: Satellite Exam Fee Collection Rpt. The screen shows the exam period field, a
selection subfile of exam codes with descriptions, and the command line (Cmd01 Return,
Cmd06 Select All, Cmd07 Accept). No CLP wrapper is staged; the menu calls the panel
program directly.

## Epic 1: Request satellite exam fee collection reports

### US-001 | Request satellite fee collection reports for selected exams of a period

As a school administration user,
I want to enter an exam period (YYYYMM), mark the satellite examinations I want
reported, and accept,
So that the satellite exam fee collection reports are produced for exactly those
examinations.

Acceptance Criteria:
- The exam period field accepts a six-digit year-month value; blank input is rejected
  with "Exam Period must not be blank." (BR-001).
- An invalid period format is rejected with "Exam Period not valid."; an out-of-range
  year is rejected with the year-range validator's own text (BR-002).
- Changing the period reloads the selection subfile from the exam period detail listing
  (BR-003), excluding void rows (BR-004) and duplicate exam codes (BR-005).
- On Accept (Cmd07) with valid 'X' marks, the panel calls the submit controller once
  per marked exam, passing exam number, period, and fee id 999 (BR-010).
- Only the Accept key submits; other command cycles re-display without submitting
  (BR-010).

### US-002 | Select all listed exams at once

As a school administration user,
I want a Select All command,
So that I can request reports for every examination listed for the period without
marking each line individually.

Acceptance Criteria:
- Cmd06 sets the 'X' mark on every existing subfile line (BR-009).
- Lines added by a later period change start unmarked (subfile is cleared and reloaded).
- Cmd06 never submits jobs; submission still requires Accept (BR-010).

### US-003 | Get immediate feedback for an invalid or empty exam period

As a school administration user,
I want the screen to tell me when my period entry is wrong or when no exams exist for
it,
So that I do not submit empty or meaningless report jobs.

Acceptance Criteria:
- Blank period, invalid format, and out-of-range year each stop processing with their
  specific message and re-display the screen (BR-001, BR-002; Validation Rules
  V-01..V-03).
- If the load finds no qualifying rows, "No Records available for select, please
  check." is shown (BR-008).
- Any selection mark other than blank/'X' is rejected with "Please key in 'X' to select
  exam code." and nothing is submitted (BR-007).

## Epic 2: Batch submission and output

### US-004 | Receive one batch job per selected exam

As a school administration user,
I want each selected exam's report generated in the background,
So that my workstation is not tied up while the reports print.

Acceptance Criteria:
- SXM654CL resolves the run queue from the menu control utility (queue reference 8228)
  and submits job SXM654JQ to it (BR-010).
- SXM654JQ overrides printer file SXM654RP (page size not limited, 15 CPI) and calls
  report program SXM654 (BR-011).
- SXM654 prints the Exam Fee Summary & Details report on printer files SXM654RP and
  SXM654R2; because the fee id is 999, the satellite family (no fee-id restriction) is
  reported, unlike the YMS panel which reports fee id 0 rows only (BR-012).
- For exam numbers 59 and 85 an additional PFT fee-rate line is included (BR-013).
- The panel returns to the user immediately after submitting the jobs; no on-screen
  print confirmation exists (Known Gaps).

## Known Gaps and Business Risks

- No entry CLP is staged for SXM678; the calling menu definition is not staged, so the
  menu-level access control: Unable to determine from source code.
- File layouts for SXMEPRL1, SGMEXM and the SXM654 report files are not staged;
  behaviour statements rest on RPG usage only.
- No authority re-check inside the submit chain; no completion message to the user.
- The panel is a cut-and-paste twin of SXM669 (S698) and SXM653 (S481); changes must be
  replicated across the family.

## Considerations for Modernisation

- Replace per-exam SBMJOB with a single batch job iterating the selection.
- Surface spool status to the user instead of fire-and-forget submission.
- Replace the hard-coded fee id magic numbers (0 / 999) with a documented enumeration.

---

*End of SXM678 User Stories -- Business View v2.0, module S697.*


---

## 9A. Embedded ERD (Business View)

# Satellite Exam Fee Collection Rpt
## Entity Relationship Diagram (Business View)

> **Module:** Satellite Exam Fee Collection Rpt (SXM678; batch companion chain SXM654CL / SXM654JQ / SXM654)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMEPRL1, SGMEXM, MENUCTL (panel); SXMEPRL2, SXMRYTL1, SXMEAP, SSTMST, SPMPAY, SPMPYHL3, SPMPYD, SXMSDDL2, SGMGRD, SGMGRDL2, TBLSTR, SFCSTR (batch report); printers SXM654RP, SXM654R2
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

---

## 1. Entity Overview

The panel program (SXM678) reads three files: the exam period detail listing, the exam
master, and the system control file. The batch report program (SXM654), submitted per
selected exam with fee id 999 (satellite family), reads the fee-rate, royalty-rate,
application, payment, student, grade and school reference files and writes two printer
files.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Period Detail Listing | SXMEPRL1 | SCSRC | Period + exam code (inferred) | Central -- subfile rows are read positioned at the period; fee id and status filter the rows |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam description resolution for listed rows and report headings |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen header/footer text |
| Exam Period Rate Detail | SXMEPRL2 | SCSRC | Report YM + exam code + grade (inferred) | Fee rate lookup for the report (batch) |
| Exam Royalty Rate Listing | SXMRYTL1 | SCSRC | Exam number / level (inferred) | Royalty rate reference (batch) |
| Exam Application | SXMEAP | SCSRC | Application number (inferred) | Candidate/application detail (batch) |
| Student Master | SSTMST | SCSRC | Student number (inferred) | Student identity for detail lines (batch) |
| Payment Header | SPMPAY | SCSRC | Payment number (inferred) | Payment amounts (batch) |
| Payment History Header | SPMPYHL3 | SCSRC | -- | Payment history (batch) |
| Payment Detail | SPMPYD | SCSRC | School + payment number (inferred) | Payment detail lines (batch) |
| Exam Schedule Detail | SXMSDDL2 | SCSRC | Batch + group (inferred) | Schedule detail (batch) |
| Grade Master | SGMGRD | SCSRC | Grade (inferred) | Grade names (batch) |
| Grade Detail | SGMGRDL2 | SCSRC | Grade + name (inferred) | PFT fee-rate grade lookup for exams 59/85 (batch) |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | School names (batch) |
| Store/Class String Table | SFCSTR | SCSRC | -- | String/table reference (batch) |
| Exam Fee Report (main) | SXM654RP (printer) | -- | -- | Written by batch report; overridden by SXM654JQ |
| Exam Fee Report (second) | SXM654R2 (printer) | -- | -- | Written by batch report |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Exam Period Detail Listing, Exam Master, and Report Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PERIOD_DETAIL_LISTING {
        numeric ExamPeriod
        string ExamCode
        numeric ExamNumber
        numeric FeeId
        string EntryStatus
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortCode
        string ExamName
    }
    EXAM_PERIOD_RATE_DETAIL {
        numeric ReportYearMonth
        string ExamCode
        string Grade
        numeric FeeRate
        numeric FeeId
    }
    EXAM_ROYALTY_RATE {
        numeric ExamNumber
        numeric Level
    }
    EXAM_APPLICATION {
        numeric ApplicationNumber
    }
    PAYMENT_HEADER {
        numeric PaymentNumber
    }
    PAYMENT_DETAIL {
        numeric SchoolNumber
        numeric PaymentNumber
    }
    GRADE_DETAIL {
        string GradeName
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
    }
    EXAM_FEE_REPORT_MAIN {
        string ReportLines
    }
    EXAM_PERIOD_DETAIL_LISTING }o--|| EXAM_MASTER : "exam code resolves to exam"
    EXAM_PERIOD_RATE_DETAIL }o--|| EXAM_MASTER : "rates per exam code"
    PAYMENT_HEADER ||--o{ PAYMENT_DETAIL : "has details"
    PAYMENT_DETAIL }o--|| SCHOOL_MASTER : "paid at school"
    EXAM_APPLICATION }o--|| EXAM_MASTER : "applies to exam"
    GRADE_DETAIL }o--|| EXAM_MASTER : "PFT grade rate for exams 59 and 85"
    EXAM_PERIOD_DETAIL_LISTING ||--o{ EXAM_FEE_REPORT_MAIN : "selection drives report"
```

> **Rendering note:** relationships among the report-side files are application-level
> reads inside batch program SXM654; their join keys are inferred from RPG chain/read
> usage because the file definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Exam Period Detail Listing (SXMEPRL1)

**Purpose:** Per-period list of exams with their fee id and status. The panel positions
a read at the entered period and lists qualifying rows into the selection subfile.

> **Gap:** the SXMEPRL1 file source is not staged. Fields below are provable from
> SXM678.RPG / SXM654.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Period | (record key field, position read) | Numeric 6,0 (inferred) | Key part 1 | SETLL at the entered YYYYMM; READE forward |
| Exam Code | SXPEXC | Character 8 | Key part 2 (inferred) | Shown in the subfile; duplicate codes deduplicated by the panel |
| Exam Number | SXPEXN | Numeric 6,0 (inferred) | -- | Chained to the exam master for the description; passed to the submit controller |
| Fee Id | SXPFID | Numeric 3,0 (inferred) | -- | Panel lists only rows with fee id = 0; the report family is selected downstream by the fee id parameter (999 from this panel) |
| Entry Status | SXPSTS | Character 1 | -- | 'V' (void) rows are skipped by the panel |

### 3.2 Exam Master (SGMEXM)

**Purpose:** Register of examinations. Read-only; resolves exam short code and name.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM (chain field, inferred) | Numeric 6,0 | PK (inferred) | From SXPEXN on the detail listing |
| Exam Short Code | SXMSNM | Character 8 (inferred) | -- | Read by the batch report for the report exam code |
| Exam Name | SXMNAM | Character (inferred) | -- | Panel description column; blank when the master row is missing (no error) |

### 3.3 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Read at program startup (chain key 1).
Source: shared control file, Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header (SCRN1 row 1) |
| Screen Title | CTLSCR | Character 78 | Footer line (SCRN3 row 22) |

### 3.4 Exam Period Rate Detail (SXMEPRL2)

**Purpose:** Fee rates per exam period, exam code and grade; the batch report's rate
source. Read with SETLL/READE on a report-YM + exam-code + grade key with fee-id
matching logic.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Report Year-Month | (key field, inferred) | Numeric 6,0 | Key part 1 | From the report parameter |
| Exam Code | (key field, inferred) | Character 8 | Key part 2 | Matched against the requested exam code family |
| Grade | SXPGRC | Character (inferred) | Key part 3 | Matched against the summary grade accumulator |
| Fee Rate | SXPEFR | Numeric (inferred) | -- | Loaded into the rate accumulator; also used for the PFT rate of exams 59/85 |
| Fee Id | SXPFID | Numeric 3,0 (inferred) | -- | Matched against the requested fee id (999 from this panel) |

### 3.5 Batch Report Reference Files (summarised)

| Business Entity | Physical File | Provable usage |
|---|---|---|
| Exam Royalty Rate Listing | SXMRYTL1 | Read positioned/forward by exam number and level (SXYLVL) in SXM654 |
| Exam Application | SXMEAP | Chained by application number (SXDAP#) in SXM654 |
| Student Master | SSTMST | Referenced by SXM654 (fields: Unable to determine from source code) |
| Payment Header | SPMPAY | Chained by payment number (SXNUMB) in SXM654 |
| Payment History Header | SPMPYHL3 | Referenced by SXM654 (fields: Unable to determine from source code) |
| Payment Detail | SPMPYD | Read by school + payment number key (SPHTRM, SPHNUM) in SXM654 |
| Exam Schedule Detail | SXMSDDL2 | Read by batch + group key (SXPEBH, SXPGRN) in SXM654 |
| Grade Master | SGMGRD | Referenced by SXM654 (chain usage commented out in the 020216 amendment; Unable to determine from source code whether still active) |
| Grade Detail | SGMGRDL2 | Chained by grade for the PFT rate (grade '88') for exams 59/85 |
| School Master | TBLSTR | School name resolution (JDA Store Table; layout Available in staging reference copy) |
| Store/Class String Table | SFCSTR | Referenced by SXM654 (fields: Unable to determine from source code) |

### 3.6 Report Printer Files (SXM654RP, SXM654R2)

**Purpose:** Spooled output of the batch report. SXM654JQ overrides SXM654RP to
page size *N 240, 15 CPI before calling SXM654. SXM654 writes summary, grade, detail
and break line output records. A third printer file spec (SXM654R3) is commented out in
SXM654.RPG. Layouts: the staged PRTF sources define the record formats; field-level
report content: Unable to determine from source code beyond the record formats in the
.PRTF members.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Period Detail Listing | Exam Master | SXMEPRL1 -> SGMEXM | Many-to-one, read-only | Confirmed | Panel chains the master by exam number for the description; missing rows leave it blank. |
| R-002 | Exam Period Rate Detail | Exam Master | SXMEPRL2 -> SGMEXM | Many-to-one, read-only | Confirmed | Report rates are keyed by report YM + exam code + grade; the PFT lookup for exams 59/85 chains grade detail for grade '88'. |
| R-003 | Payment Header | Payment Detail | SPMPAY -> SPMPYD | One-to-many | Confirmed (usage) | Report reads payment details by school + payment number. |
| R-004 | Exam Application | Exam Master | SXMEAP -> SGMEXM | Many-to-one, read-only | Inferred | Application detail is chained per application number; exam context comes from the report parameter. |
| R-005 | Exam Period Detail Listing | Exam Fee Report | (selection) -> SXM654RP/R2 | Control flow | Confirmed | Each selected detail row's exam number + period + fee id 999 becomes one batch job's parameters. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Fee id parameter selects the family | This panel lists fee id = 0 rows of the detail listing (same filter as the YMS panel) but submits fee id 999; the YMS panel (SXM653) submits 0. Inside the report program, fee id 0 restricts processing to YMS-only rows, while the non-zero fee id (999) removes the fee-id restriction for the satellite run. |
| Deduplication at load | Duplicate detail rows per exam code collapse into one subfile line (first occurrence wins). |
| Void exclusion | Status 'V' rows never reach the user. |
| Best-effort name resolution | Missing exam master rows leave the description blank without error. |
| One job per exam | Selections are submitted individually (one per Accept); there is no combined job and no completion feedback. |
| Print settings in the job CLP | Page size and CPI are set by OVRPRTF inside SXM654JQ, not by the report program. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SXMEPRL1, SXMEPRL2, SXMRYTL1, SXMEAP, SSTMST, SPMPAY, SPMPYHL3, SPMPYD, SXMSDDL2, SGMGRD, SGMGRDL2, SFCSTR layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| SGMEXM layout not staged | Exam master fields inferred from usage. | Same as above |
| Entry CLP not staged | No CLP member in the SXM678 folder; the calling menu is not staged. | Menu-level control: Unable to determine from source code |
| Report interior | SXM654.RPG line-level formatting reviewed at logic level only (shared with module S481, documented there). | Report layout fidelity requires live spool comparison |
| No database-level referential integrity | R-001..R-004 are application-enforced. | Data integrity risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Exam Period Detail Listing, Exam Master, report reference files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM678 (module S697) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM678 ERD -- Business View v2.0, module S697.*


---

## 10. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Exam Period | Must not be blank | Message "Exam Period must not be blank." (error 1), screen flagged, restart |
| V-02 | Exam Period | Must be a valid calendar date in the first-day-of-period form (SGM525) | Message "Exam Period not valid." (error 2), restart |
| V-03 | Exam Period | Year must be inside the accepted range (DAT506) | Validator's own error text returned in the error line, restart |
| V-04 | Selection list | Must contain at least one row for the period | Message "No Records available for select, please check." (error 4), restart |
| V-05 | Selection marks | Only blank or 'X' accepted | Message "Please key in 'X' to select exam code." (error 3), offending line flagged, restart |

V-01 to V-03 execute on every command cycle (the validation code precedes the
command-specific branches); submission occurs only on Accept (Cmd07).

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| Exam period | Input value | Selects the reporting period (YYYYMM) |
| Exam selection | Subfile line | One exam code + description + mark |
| Report job | Batch job | SXM654JQ job carrying exam number, period, fee id 999 |
| Fee report | Spool file | SXM654RP / SXM654R2 output of SXM654 (satellite family) |

---

## 12. Database Analysis

### 12.1 Exam Period Detail Listing (SXMEPRL1)
Read positioned at the period; fields per section 9A.2.1. No writes.

### 12.2 Exam Master (SGMEXM)
Chained by exam number for the description. No writes.

### 12.3 System Control (MENUCTL)
Chained key 1 at startup. No writes.

### 12.4 Batch report files (SXMEPRL2, SXMRYTL1, SXMEAP, SSTMST, SPMPAY, SPMPYHL3, SPMPYD, SXMSDDL2, SGMGRD, SGMGRDL2, TBLSTR, SFCSTR)
Read-only reference/transaction sources for SXM654. Layouts: Unable to determine from
source code (file definitions not staged); usage-provable keys per section 9A.2.5.
Printers SXM654RP / SXM654R2 are the only write targets (spool).

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See the mermaid block in section 9A.5 (same figure).

---

## 13. Data Flow

Screen period -> SXMEPRL1 positioned read -> subfile lines -> (mark + Accept) ->
SXM654CL parameters (exam number, period, fee id 999) -> SBMJOB SXM654JQ -> SXM654 ->
report files (SXMEPRL2 rates, SXMEAP/SPMPAY amounts, SGMEXM/TBLSTR names) -> spool
SXM654RP / SXM654R2.

---

## 14. User Interface Analysis

### 14.1 SCRN1/SCRN3 -- Control and footer
Program id SXM678, title "Print Satellite Exam Fee Collection Rpt", system date/time
on the header row, exam period input field (YYYYMM, zero-suppressed), command help
lines (Cmd01 = Return, Cmd06 = Select All, Cmd07 = Accept, "Select with an 'X'"),
60-character red error line at row 21.

### 14.2 SCRN2 -- Selection subfile
13 rows per page (subfile size 14). Columns: selection box (position 7), exam code
(8 characters), exam number (6 digits, zero-suppressed edit), exam description (40
characters, coloured). Row 23 carries the error/positioning indicators.

---

## 15. Reports

| Report | Printer file | Produced by | Content |
|---|---|---|---|
| Exam Fee Summary & Details (main) | SXM654RP | SXM654 (batch job SXM654JQ, fee id 999 run) | Fee summary, grade lines, detail and break lines (satellite family). Line-level layout beyond the staged PRTF: Unable to determine from source code. |
| Second report | SXM654R2 | SXM654 (batch job SXM654JQ, fee id 999 run) | Secondary report of the same job (candidate payment detail lines); content: Unable to determine from source code beyond the PRTF record format. |
| Third (removed) | SXM654R3 | -- | Printer spec commented out in SXM654.RPG; not produced. |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Mode | Purpose | Availability |
|---|---|---|---|---|
| SXM678 | DATE10 | CALL | System date with century | Available (CTLSRC) |
| SXM678 | DAT507 | CALL | Date format conversion | Available (CTLSRC) |
| SXM678 | SGM525 | CALL | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM678 | DAT506 | CALL | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM678 | SXM654CL | CALL (per selection, on Accept) | Submit one report job with fee id 999 | Available (staged, SXM653 folder -- shared with S481) |
| SXM654CL | MENU16 | CALL | Run queue for reference 8228 | Available (CTLSRC) |
| SXM654CL | SXM654JQ | SBMJOB | Batch job wrapper | Available (staged, SXM653 folder) |
| SXM654JQ | SXM654 | CALL | Report engine | Available (staged, SXM653 folder) |
| SXM654 | DAT508, DAT507 | CALL | Date display/conversion | Available (staged _SUBPROGRAMS) |
| SXM654 | ARR004 | CALL | Name-resolution utility | Available (staged _SUBPROGRAMS) |

### 16.2 Display Files

| File | Used by | Formats |
|---|---|---|
| SXM678FM | SXM678 | SCRN1, SCRN2 (subfile), SCRN3 |

---

## 17. Error Handling

All panel errors are on-screen messages via the error table (rows 1-4) shown on the
footer error line, with the period field flagged for period errors and the offending
subfile line flagged for mark errors. DAT506 supplies its own error text for the
year-range failure. The batch chain has no interactive error handling; job failures
would appear on the job log (no specific handling coded: Unable to determine from
source code beyond the absence of coded handling).

---

## 18. Security

No CLP wrapper is staged for SXM678: "No CLP wrapper -- called directly from the
menu/job; authorisation enforced by the calling menu and IBM i object authority." No
SGM580/GETUSR call exists in the staged entry path; the calling menu definition is not
staged (Unable to determine from source code). SXM654CL performs no user-authority
check; the batch job runs under the submitting profile. MENU16 supplies the run queue
(reference 8228).

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu / calling program, no CLP staged] --> SXM678[SXM678 panel]
    SXM678 --> DATE10[DATE10]
    SXM678 --> DAT507[DAT507]
    SXM678 --> SGM525[SGM525]
    SXM678 --> DAT506[DAT506]
    SXM678 --> SXM654CL[SXM654CL submit controller]
    SXM654CL --> MENU16[MENU16]
    SXM654CL --> SXM654JQ[SXM654JQ batch job]
    SXM654JQ --> SXM654[SXM654 report program]
    SXM654 --> DAT508[DAT508]
    SXM654 --> DAT507b[DAT507]
    SXM654 --> ARR004[ARR004]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (no CLP staged) | Entry point -- calls SXM678 directly |
| 1 | SXM678 | Panel (primary) |
| 2 | SXM654CL | Submit controller (companion, Available, staged in the SXM653 folder -- shared with S481) |
| 3 | SXM654JQ | Batch job wrapper (companion, Available, staged in the SXM653 folder) |
| 4 | SXM654 | Report program (companion, Available, staged in the SXM653 folder) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    DSPF[SXM678FM display file] --> RPG[SXM678 panel]
    RPG --> EPRL1[(SXMEPRL1)]
    RPG --> GMEXM[(SGMEXM)]
    RPG --> MUCTL[(MENUCTL)]
    RPG --> CLP[SXM654CL]
    CLP --> M16[MENU16]
    CLP --> JQ[SXM654JQ]
    JQ --> PRTF1[(SXM654RP printer)]
    JQ --> RPT[SXM654]
    RPT --> PRTF1
    RPT --> PRTF2[(SXM654R2 printer)]
    RPT --> FILES[(report reference and payment files)]
```

---

## 21. Logical Architecture

Presentation (DSPF) / control (SXM678) / integration (SXM654CL, SXM654JQ) / reporting
(SXM654) / shared services (date utilities, MENU16, ARR004) / data (read-only files,
spool printers). Classic OPM three-tier RPG pattern with batch offload; the panel and
the print chain are decoupled by an SBMJOB boundary.

---

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | 5.2 (also BR wiki section 5) |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | 9A.5 / 12.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity
SXM678.RPG is 223 lines (67 column-7 comment lines, 0 column-7 dashed commented-out
lines, verified). SXM678FM.DSPF is 84 lines. The companion SXM654.RPG is 975 lines (the
report engine, documented with module S481). The panel logic is a standard
subfile-selection pattern repeated across the SXM report family.

### 23.2 Notable Patterns
- Cut-and-paste family: SXM678 is structurally identical to SXM669 (module S698,
  Satellite Examiner Payment Reports) and to SXM653 (module S481, YMS Exam Fee
  Collection Reports). Verified differences: program id, display file name, screen
  title, and the submit-target CLP (SXM654CL here; SXM651CL in SXM669). Both
  satellite panels hard-code fee id 999; the YMS panel hard-codes 0.
- No amendment/change-mark history appears in the SXM678.RPG header (created
  17/12/2015 by TAYLH; no dated change lines).
- One SBMJOB per selected exam -- N selections produce N background jobs.
- Indicator-driven control: error flags cleared on entry, period-field and subfile-line
  flagging, subfile clear/first-row/end-of-data control, period-change flag, and an
  Accept-key gate before submission.
- Validation runs on every command cycle, so Cmd06 (Select All) also rejects an invalid
  period.

### 23.3 Missing Documentation
- No CLP member is staged for the module; the calling menu (entry parameters and menu
  authority) is not staged: Unable to determine from source code.
- SXMEPRL1/SXMEPRL2/SGMEXM and the other SXM654 report file definitions are not staged;
  keys inferred from RPG usage.
- SXM654's full report formatting is documented only at the level provable from the
  staged source (module S481 documentation).

### 23.4 Commented-out / removed code
- SXM678.RPG and SXM678FM.DSPF: no column-7 dashed commented-out code (0 lines,
  verified) -- nothing to note for the panel itself.
- Companion SXM654.RPG (not part of this module's folder): contains commented-out code
  -- the third printer file spec (SXM654R3) and grade/fee-id key-field and
  grade-master chain logic replaced by the 17125/02026 amendments (fee-id matching
  instead of the grade-master chain). Documented in the S481 Functional Specification,
  section 23.4.
- SXM678 header modification history: none beyond the creation line (17/12/2015, TAYLH).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| SXMEPRL1 | Not found (layout); accessed by SXM678 and by SXM654 -- staging mirror of BIBASSRC does not include its .pf |
| SGMEXM | Not found (layout); accessed by panel and report |
| MENUCTL | Available (CTLSRC) |
| SXMEPRL2 | Not found (layout); accessed by SXM654 |
| SXMRYTL1 | Not found (layout); accessed by SXM654 |
| SXMEAP | Not found (layout); accessed by SXM654 |
| SSTMST | Not found (layout); accessed by SXM654 |
| SPMPAY / SPMPYHL3 / SPMPYD | Not found (layout); accessed by SXM654 |
| SXMSDDL2 | Not found (layout); accessed by SXM654 |
| SGMGRD / SGMGRDL2 | Not found (layout); accessed by SXM654 |
| TBLSTR | Available (staged reference copy _SUBPROGRAMS\TBLSTR.pf) |
| SFCSTR | Not found (layout); accessed by SXM654 |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM678 | Available (staged, primary) |
| SXM678CL (hypothetical menu wrapper) | Not found -- no CLP member staged in the module folder; the menu is understood to call SXM678 directly |
| SXM654CL | Available (staged, SXM653 folder -- companion print chain shared with module S481) |
| SXM654JQ | Available (staged, SXM653 folder) |
| SXM654 | Available (staged, SXM653 folder) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (staged _SUBPROGRAMS) |
| DAT506 | Available (staged _SUBPROGRAMS) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| MENU16 | Available (CTLSRC) |
| ARR004 | Available (staged _SUBPROGRAMS) |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM678FM | Available (staged) |

### A.4 Printer Files

| File | Mark |
|---|---|
| SXM654RP | Available (staged, SXM653 folder -- companion print chain) |
| SXM654R2 | Available (staged, SXM653 folder -- companion print chain) |
| SXM654R3 | Commented out in SXM654.RPG -- not used |

### A.5 Summary

Primary program SXM678 plus a shared 5-member companion print chain (SXM654CL.CLP,
SXM654JQ.CLP, SXM654.RPG, SXM654RP.PRTF, SXM654R2.PRTF), all Available (staged in the
SXM653 folder with module S481). Shared date/menu utilities Available. No entry CLP
staged (Not found). All transactional/master file .pf definitions Not found in staging
(behaviour documented from RPG usage only).

---

## Appendix B: Source Code Listing

| File | Lines | Staged Path |
|---|---|---|
| SXM678.RPG | 223 | 01_SOURCE_FILE\SXM678_Satellite_Exam_Fee_Collection_Rpt\SXM678.RPG |
| SXM678FM.DSPF | 84 | 01_SOURCE_FILE\SXM678_Satellite_Exam_Fee_Collection_Rpt\SXM678FM.DSPF |
| SXM654.RPG | 975 | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654.RPG |
| SXM654CL.CLP | 30 | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654CL.CLP |
| SXM654JQ.CLP | 13 | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654JQ.CLP |
| SXM654RP.PRTF | -- | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654RP.PRTF |
| SXM654R2.PRTF | -- | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654R2.PRTF |

Full text of every member is in the staged source folders above.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source (S601-S765 batch instructions, batch 10) |
| 2.0 | December 2026 | Business View v2 formatting; ERD embedded in section 9A |

---

## Appendix D: Program Call Matrix

### SXM678.RPG (panel)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century | BIBASSRC/CTLSRC -- Available |
| DAT507 | Date conversion | BIBASSRC/CTLSRC -- Available |
| SGM525 | Date validation | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg -- Available |
| DAT506 | Year-range check | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg -- Available |
| SXM654CL | Submit report job per selection (fee id 999) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654CL.CLP -- Available (staged, SXM653 folder) |

### SXM654CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MENU16 | Run queue for reference 8228 | BIBASSRC/CTLSRC -- Available |
| SXM654JQ (SBMJOB) | Batch job | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654JQ.CLP -- Available (staged, SXM653 folder) |

### SXM654JQ.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM654 | Report engine | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654.RPG -- Available (staged, SXM653 folder) |

### SXM654.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 / DAT507 | Date display/conversion | 01_SOURCE_FILE\_SUBPROGRAMS -- Available |
| ARR004 | Name-resolution utility | 01_SOURCE_FILE\_SUBPROGRAMS\ARR004.rpg -- Available |

---

*End of SXM678 Complete Functional Specification -- Business View v2.0, module S697.*

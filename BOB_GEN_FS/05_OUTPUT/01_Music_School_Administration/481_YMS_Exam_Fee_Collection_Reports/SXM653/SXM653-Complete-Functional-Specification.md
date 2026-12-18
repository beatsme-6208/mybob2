# SXM653 -- YMS Exam Fee Collection Reports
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

The YMS Exam Fee Collection Reports module (S481) lets an authorised school
administration user select one or more examinations for an exam period (YYYYMM) from a
subfile built out of the exam period detail listing, and submit the Exam Fee Summary &
Details report (YMS & Satellite) as background batch jobs -- one job per selected
exam. The panel program (SXM653) validates the period, lists qualifying exams (fee id 0,
not void, deduplicated by exam code), and on Accept calls the submit controller
SXM654CL per selection. SXM654CL resolves the run queue via MENU16 (queue reference
8228) and submits job SXM654JQ, which overrides printer file SXM654RP and calls report
program SXM654. The module targets OPM RPG III on IBM i (AS/400), fixed-format,
command-key driven.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM653.RPG | Panel program (selection screen) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM653.RPG |
| SXM653FM.DSPF | Display file (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM653FM.DSPF |
| SXM654.RPG | Batch report program (companion) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654.RPG |
| SXM654CL.CLP | Per-exam submit controller (companion) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654CL.CLP |
| SXM654JQ.CLP | Batch job wrapper (companion) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654JQ.CLP |
| SXM654RP.PRTF | Printer file -- main report (companion) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654RP.PRTF |
| SXM654R2.PRTF | Printer file -- second report (companion) | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654R2.PRTF |

### 1.2 Scope

**In scope:** panel behaviour (validation, subfile load, selection, per-exam submit
calls) and the companion print chain (submit controller, job wrapper, report program
entry logic, PFT special case).

**Out of scope (Not found or not staged):** SXM654's full line-level report formatting
(documented at provable level only); physical file definitions of all database files;
MENU16 interior logic (Available (CTLSRC), interface documented from the call).

---

## 2. Program Overview

### 2.1 SXM653 -- Panel Program (primary)

Opens MENUCTL, fetches the century-inclusive system date (DATE10, DAT507), and loops on
screen SCRN1/SCRN3. On period change (indicator 02) it reloads the subfile SCRN2 from
the exam period detail listing (SXMEPRL1) positioned at the period: rows with non-zero
fee id and status 'V' are skipped, duplicate exam codes collapse, and the exam
description is resolved from the exam master (SGMEXM). Cmd01 exits; Cmd06 marks all
lines; Cmd07 validates marks and calls SXM654CL once per 'X' line with exam number,
period, and fee id 0.

### 2.2 SXM653FM -- Display File

SCRN1 (control, SFLSIZ 14 / SFLPAG 13, KEEP/BLINK/OVERLAY), SCRN2 (subfile: selection
box, exam code, exam number, description), SCRN3 (footer with command help and the 60-char
error line). Screen header shows program id SXM653, title "Print YMS Exam Fee
Collection Report", date and time.

### 2.3 SXM654CL -- Submit Controller (companion, Available, staged in the same folder)

Parameters: exam number (numeric 6), year-month (numeric 6), fee id (numeric 3). Calls
MENU16 with queue reference 8228 to obtain the run queue, then SBMJOBs
`CALL PGM(SXM654JQ)` with the three parameters converted to character, on that queue.
No authority check.

### 2.4 SXM654JQ -- Batch Job Wrapper (companion, Available, staged in the same folder)

OVRPRTF FILE(SXM654RP) PAGESIZE(*N 240) CPI(15); then CALL SXM654 with exam code,
report YM, fee id.

### 2.5 SXM654 -- Batch Report Program (companion, Available, staged in the same folder)

"Exam Fee Summary & Details (YMS & Satellite)". Reads MENUCTL and the reference/payment
files listed in section 12, writes printer files SXM654RP and SXM654R2 (a third spec,
SXM654R3, is commented out). Calls DAT508/DAT507 for dates and ARR004 as an array
utility. Special case: for exam numbers 59 or 85 an additional PFT fee rate (grade '88'
from the grade detail / exam period rate detail) is added to the fee summary.

---

## 3. Functional Specification

### 3.1 Screen entry and period validation
The user keys an exam period (YYYYMM). On any command the program: clears indicators 21-26
and the error line; exits on Cmd01; on Cmd06 marks all loaded subfile lines 'X';
validates the period (blank -> error 1; format via SGM525 -> error 2; year range via
DAT506 -> validator text); reloads the subfile when the period field changed
(indicator 02 -> NEWOPT subroutine).

### 3.2 Subfile load (LDSFLE subroutine)
Positions SXMEPRL1 at the period (SETLL), reads forward to end-of-file (indicator 55).
For each row: skip if fee id <> 0; skip if status = 'V'; skip if the exam code equals
the previously written code; otherwise write a subfile line (selection box blank, exam
code, exam number, description from SGMEXM when found). Sets indicator 51 when the
first row is written. Up to 50 lines are stored per session loop.

### 3.3 Accept processing
If indicator 51 is off (no rows) -> error 4 and restart. Reads every subfile line: any
selection value that is not blank and not 'X' -> error 3, flag the line, restart. For
each line marked 'X': CALL SXM654CL(exam number, period, 0). Then return to the menu
(Cmd 'KG' handling is via the standard workstation loop).

### 3.4 Batch print chain
SXM654CL -> MENU16 (8228) -> SBMJOB SXM654JQ -> OVRPRTF SXM654RP -> SXM654 -> printer
files SXM654RP / SXM654R2. One job per selected exam.

---

## 4. Logical Application Structure

- Presentation: SXM653FM (SCRN1 control, SCRN2 subfile, SCRN3 footer).
- Control: SXM653 (validation, subfile build, dispatch).
- Integration: SXM654CL (queue resolution + SBMJOB), SXM654JQ (spool override),
  SXM654 (report engine).
- Shared services: DATE10, DAT507, DAT508, DAT506, SGM525, MENU16, ARR004, MENUCTL.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
See section 3. The flow is: enter period -> validate -> load subfile -> mark -> accept
-> submit one batch job per mark -> panel ends.

### 5.2 Process Flow Diagram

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

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| Period blank | PERIOD = 0 | Error 1, restart | Continue |
| Format check | SGM525 returns 'Y' | Error 2, restart | Continue |
| Year range | DAT506 returns 'Y' | Validator error text, restart | Continue |
| Row fee id | SXPFID = 0 | Eligible | Skip row |
| Row status | SXPSTS = 'V' | Skip row | Continue |
| Duplicate code | SXPEXC = previous code | Skip row | Write line |
| Master found | SGMEXM chain hit | Description shown | Description blank |
| Mark valid | SEL blank or 'X' | Continue | Error 3, restart |
| Accept | SEL = 'X' | CALL SXM654CL | Skip line |
| PFT special (SXM654) | Exam number 59 or 85 | Add grade-88 PFT rate line | Normal rate handling |

---

## 7. State Transitions

The panel holds no persistent state. Subfile lines transition blank -> marked ('X') ->
submitted (job created) or rejected (bad mark -> screen flagged). Batch jobs transition
submitted -> running (on queue 8228) -> spooled (SXM654RP / SXM654R2). Job completion is
not reported back to the panel.

---

## 8. Business Rules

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

---

## 9. User Stories

### US-001 | Request fee collection reports for selected exams of a period

As a school administration user,
I want to enter an exam period (YYYYMM), mark the examinations I want reported, and
accept,
So that the exam fee collection reports are produced for exactly those examinations.

Acceptance Criteria:
- The exam period field accepts a six-digit year-month value; blank input is rejected
  with "Exam Period must not be blank." (BR-001).
- An invalid period format is rejected with "Exam Period not valid." (BR-002).
- Changing the period reloads the selection subfile from the exam period detail listing
  (BR-003), excluding void rows (BR-004) and duplicate exam codes (BR-005).
- On Accept with valid 'X' marks, the panel calls the submit controller once per marked
  exam, passing exam number, period, and fee id 0 (BR-010).

### US-002 | Select all listed exams at once

As a school administration user,
I want a Select All command,
So that I can request reports for every examination listed for the period without
marking each line individually.

Acceptance Criteria:
- Cmd06 sets the 'X' mark on every existing subfile line (BR-009).
- Lines added by a later period change start unmarked (subfile is cleared and reloaded).

### US-003 | Get immediate feedback for an invalid or empty exam period

As a school administration user,
I want the screen to tell me when my period entry is wrong or when no exams exist for
it,
So that I do not submit empty or meaningless report jobs.

Acceptance Criteria:
- Blank period, invalid format, and out-of-range year each stop processing with their
  specific message and re-display the screen (BR-001, BR-002; Validation Rules V-01..V-03).
- If the load finds no qualifying rows, "No Records available for select, please check."
  is shown (BR-008).
- Any selection mark other than blank/'X' is rejected with "Please key in 'X' to select
  exam code." and nothing is submitted (BR-007).

### US-004 | Receive one batch job per selected exam

As a school administration user,
I want each selected exam's report generated in the background,
So that my workstation is not tied up while the reports print.

Acceptance Criteria:
- SXM654CL resolves the run queue from the menu control utility (queue reference 8228)
  and submits job SXM654JQ to it (BR-010).
- SXM654JQ overrides printer file SXM654RP (page size not limited, 15 CPI) and calls
  report program SXM654 (BR-011).
- SXM654 prints the Exam Fee Summary & Details report (YMS & Satellite) on printer files
  SXM654RP and SXM654R2; for exam numbers 59 and 85 an additional PFT fee-rate line is
  included (BR-011, BR-012).
- The panel returns to the user immediately after submitting the jobs; no on-screen
  print confirmation exists (Known Gaps).

---

## 9A. Embedded ERD (Business View)

> **Module:** YMS Exam Fee Collection Reports (SXM653; batch companion chain SXM654CL / SXM654JQ / SXM654)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMEPRL1, SGMEXM, MENUCTL (panel); SXMEPRL2, SXMRYTL1, SXMEAP, SSTMST, SPMPAY, SPMPYHL3, SPMPYD, SXMSDDL2, SGMGRD, SGMGRDL2, TBLSTR, SFCSTR (batch report); printers SXM654RP, SXM654R2
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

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

### 9A.2 Entity Definitions

#### 9A.2.1 Exam Period Detail Listing (SXMEPRL1)

Per-period list of exams with their fee id and status. The panel positions a read at the
entered period and lists qualifying rows into the selection subfile. File source not
staged; fields provable from RPG usage only. Full record layout: Unable to determine
from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Period | (record key field, position read) | Numeric 6,0 (inferred) | Key part 1 | SETLL at the entered YYYYMM; READE forward |
| Exam Code | SXPEXC | Character 8 | Key part 2 (inferred) | Shown in the subfile; duplicate codes deduplicated by the panel |
| Exam Number | SXPEXN | Numeric 6,0 (inferred) | -- | Chained to the exam master for the description; passed to the submit controller |
| Fee Id | SXPFID | Numeric 3,0 (inferred) | -- | Panel lists only rows with fee id = 0; satellite panels list only non-zero rows |
| Entry Status | SXPSTS | Character 1 | -- | 'V' (void) rows are skipped by the panel |

#### 9A.2.2 Exam Master (SGMEXM)

Register of examinations. Read-only; resolves exam short code and name. File source not
staged; fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM (chain field, inferred) | Numeric 6,0 | PK (inferred) | From SXPEXN on the detail listing |
| Exam Short Code | SXMSNM | Character 8 (inferred) | -- | Read by the batch report for the report exam code |
| Exam Name | SXMNAM | Character (inferred) | -- | Panel description column; blank when the master row is missing (no error) |

#### 9A.2.3 System Control (MENUCTL)

Screen header/footer text. Read at program startup (chain key 1). Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header (SCRN1 row 1) |
| Screen Title | CTLSCR | Character 78 | Footer line (SCRN3 row 22) |

#### 9A.2.4 Exam Period Rate Detail (SXMEPRL2)

Fee rates per exam period, exam code and grade; the batch report's rate source. Read
with SETLL/READE on a report-YM + exam-code + grade key with fee-id matching logic.
File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Report Year-Month | (key field, inferred) | Numeric 6,0 | Key part 1 | From the report parameter |
| Exam Code | (key field, inferred) | Character 8 | Key part 2 | Matched against the requested exam code family |
| Grade | SXPGRC | Character (inferred) | Key part 3 | Matched against the summary grade accumulator |
| Fee Rate | SXPEFR | Numeric (inferred) | -- | Loaded into the rate accumulator; also used for the PFT rate of exams 59/85 |
| Fee Id | SXPFID | Numeric 3,0 (inferred) | -- | Matched against the requested fee id (0 from this panel) |

#### 9A.2.5 Batch Report Reference Files (summarised)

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
| School Master | TBLSTR | School name resolution (JDA Store Table) |
| Store/Class String Table | SFCSTR | Referenced by SXM654 (fields: Unable to determine from source code) |

#### 9A.2.6 Report Printer Files (SXM654RP, SXM654R2)

Spooled output of the batch report. SXM654JQ overrides SXM654RP to page size *N 240,
15 CPI before calling SXM654. SXM654 writes summary, grade, detail and brake line
output records. A third printer file spec (SXM654R3) is commented out. Field-level
report content beyond the staged .PRTF record formats: Unable to determine from source code.

### 9A.3 Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Period Detail Listing | Exam Master | SXMEPRL1 -> SGMEXM | Many-to-one, read-only | Confirmed | Panel chains the master by exam number for the description; missing rows leave it blank. |
| R-002 | Exam Period Rate Detail | Exam Master | SXMEPRL2 -> SGMEXM | Many-to-one, read-only | Confirmed | Report rates are keyed by report YM + exam code + grade; the PFT lookup for exams 59/85 chains grade detail for grade '88'. |
| R-003 | Payment Header | Payment Detail | SPMPAY -> SPMPYD | One-to-many | Confirmed (usage) | Report reads payment details by school + payment number. |
| R-004 | Exam Application | Exam Master | SXMEAP -> SGMEXM | Many-to-one, read-only | Inferred | Application detail is chained per application number; exam context comes from the report parameter. |
| R-005 | Exam Period Detail Listing | Exam Fee Report | (selection) -> SXM654RP/R2 | Control flow | Confirmed | Each selected detail row's exam number + period + fee id 0 becomes one batch job's parameters. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Fee id filter selects the family | This panel lists only fee id = 0 rows; the satellite panel (SXM679) lists only non-zero rows; the SXM666 chain maps option 1/2/3 to fee id 0/100/999. Fee id is the YMS-vs-Satellite family selector. |
| Deduplication at load | Duplicate detail rows per exam code collapse into one subfile line (first occurrence wins). |
| Void exclusion | Status 'V' rows never reach the user. |
| Best-effort name resolution | Missing exam master rows leave the description blank without error. |
| One job per exam | Selections are submitted individually; there is no combined job and no completion feedback. |
| Print settings in the job CLP | Page size and CPI are set by OVRPRTF inside SXM654JQ, not by the report program. |

### 9A.5 ERD Diagram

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

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | All database file layouts absent; keys/fields inferred from RPG usage. | Migration risk -- recover from the live system |
| Report interior | SXM654.RPG line-level formatting reviewed at logic level only. | Report layout fidelity requires live spool comparison |
| No database-level referential integrity | R-001..R-004 are application-enforced. | Data integrity risk |

---

## 10. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Exam Period | Must not be blank | Message "Exam Period must not be blank." (error 1), screen flagged, restart |
| V-02 | Exam Period | Must be a valid calendar date in the first-day-of-period form (SGM525) | Message "Exam Period not valid." (error 2), restart |
| V-03 | Exam Period | Year must be inside the accepted range (DAT506) | Validator's own error text returned in the error line, restart |
| V-04 | Selection list | Must contain at least one row for the period | Message "No Records available for select, please check." (error 4), restart |
| V-05 | Selection marks | Only blank or 'X' accepted | Message "Please key in 'X' to select exam code." (error 3), offending line flagged, restart |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| Exam period | Input value | Selects the reporting period (YYYYMM) |
| Exam selection | Subfile line | One exam code + description + mark |
| Report job | Batch job | SXM654JQ job carrying exam number, period, fee id 0 |
| Fee report | Spool file | SXM654RP / SXM654R2 output of SXM654 |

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

Screen period -> SXMEPRL1 positioned read -> subfile lines -> (mark) -> SXM654CL
parameters (exam number, period, fee id 0) -> SBMJOB SXM654JQ -> SXM654 -> report
files (SXMEPRL2 rates, SXMEAP/SPMPAY amounts, SGMEXM/TBLSTR names) -> spool
SXM654RP / SXM654R2.

---

## 14. User Interface Analysis

### 14.1 SCRN1/SCRN3 -- Control and footer
Program id SXM653, title "Print YMS Exam Fee Collection Report", system date/time from
the control record, exam period input field (YYYYMM, zero-suppressed), command help
line (Cmd01 Return, Cmd06 Select All, Cmd07 Accept, "Select with an 'X'"), 60-character
red error line at row 21.

### 14.2 SCRN2 -- Selection subfile
13 rows per page (subfile size 14). Columns: selection box (position 7), exam code
(8 chars), exam number (6, edit code 4), exam description (40 chars). Row 23 carries
the error/positioning indicators.

---

## 15. Reports

| Report | Printer file | Produced by | Content |
|---|---|---|---|
| Exam Fee Summary & Details (main) | SXM654RP | SXM654 (batch job SXM654JQ) | Fee summary, grade lines, detail and brake lines (YMS & Satellite). Line-level layout beyond the staged PRTF: Unable to determine from source code. |
| Second report | SXM654R2 | SXM654 (batch job SXM654JQ) | Secondary report of the same job; content: Unable to determine from source code beyond the PRTF record format. |
| Third (removed) | SXM654R3 | -- | Printer spec commented out in SXM654.RPG; not produced. |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Mode | Purpose | Availability |
|---|---|---|---|---|
| SXM653 | DATE10 | CALL | System date with century | Available (CTLSRC) |
| SXM653 | DAT507 | CALL | Date format conversion | Available (CTLSRC) |
| SXM653 | SGM525 | CALL | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM653 | DAT506 | CALL | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM653 | SXM654CL | CALL (per selection) | Submit one report job | Available (staged, same folder) |
| SXM654CL | MENU16 | CALL | Run queue for reference 8228 | Available (CTLSRC) |
| SXM654CL | SXM654JQ | SBMJOB | Batch job wrapper | Available (staged, same folder) |
| SXM654JQ | SXM654 | CALL | Report engine | Available (staged, same folder) |
| SXM654 | DAT508, DAT507 | CALL | Date display/conversion | Available (staged _SUBPROGRAMS) |
| SXM654 | ARR004 | CALL | Array utility | Available (staged _SUBPROGRAMS) |

### 16.2 Display Files

| File | Used by | Formats |
|---|---|---|
| SXM653FM | SXM653 | SCRN1, SCRN2 (subfile), SCRN3 |

---

## 17. Error Handling

All panel errors are on-screen messages via the ERR table (rows 1-4) shown on the SCRN3
error line with indicator 22/23 flagging. DAT506 supplies its own error text. The batch
chain has no interactive error handling; job failures would appear on the job log
(Unable to determine from source code for specific handling -- none coded).

---

## 18. Security

No CLP wrapper is staged for SXM653: "No CLP wrapper -- called directly from the
menu/job; authorisation enforced by the calling menu and IBM i object authority."
SXM654CL performs no user-authority check; the batch job runs under the submitting
profile. MENU16 supplies the run queue.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu / calling program] --> SXM653[SXM653 panel]
    SXM653 --> DATE10[DATE10]
    SXM653 --> DAT507[DAT507]
    SXM653 --> SGM525[SGM525]
    SXM653 --> DAT506[DAT506]
    SXM653 --> SXM654CL[SXM654CL submit controller]
    SXM654CL --> MENU16[MENU16]
    SXM654CL --> SXM654JQ[SXM654JQ batch job]
    SXM654JQ --> SXM654[SXM654 report program]
    SXM654 --> DAT508[DAT508]
    SXM654 --> DAT507b[DAT507]
    SXM654 --> ARR004[ARR004]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (not staged) | Entry point |
| 1 | SXM653 | Panel (primary) |
| 2 | SXM654CL | Submit controller (companion, Available, staged in the same folder) |
| 3 | SXM654JQ | Batch job wrapper (companion, Available, staged in the same folder) |
| 4 | SXM654 | Report program (companion, Available, staged in the same folder) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    DSPF[SXM653FM display file] --> RPG[SXM653 panel]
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

Presentation (DSPF) / control (SXM653) / integration (SXM654CL, SXM654JQ) / reporting
(SXM654) / shared services (date utilities, MENU16, ARR004) / data (read-only files,
spool printers). Classic OPM three-tier RPG pattern with batch offload.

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
SXM653.RPG is ~226 lines; the companion SXM654.RPG is ~43 KB (the report engine). The
panel logic is a standard subfile-selection pattern repeated across the SXM family.

### 23.2 Notable Patterns
- Fee id parameter added 171215 ("Add parameter for SXM654 - FID") and always passed as
  0 by this panel.
- One SBMJOB per selected exam -- N selections produce N jobs.
- Indicator-driven control (21-26 error flags, 50/51/55 subfile control, 02 change flag).

### 23.3 Missing Documentation
- SXMEPRL1/SXMEPRL2/SGMEXM file definitions are not staged; keys inferred.
- SXM654's full report formatting is documented only at the level provable from the
  staged source.

### 23.4 Commented-out / removed code
- SXM654.RPG line 30: `F*XM654R3O E 03 PRINTER` -- a third printer file spec is
  commented out (removed third report).
- SXM654.RPG lines 75-77, 84-85, 125-126, 155-157: grade/FID key-field and grade-master
  chain logic commented out by the 17125/02026 amendments -- the rate lookup now keys on
  fee id matching instead of the grade-master chain.
- Modification history: SXM653 header shows 171215 (FID parameter); SXM654 header shows
  171215 (print both YMS & Satellite) and 020216 (amend logic).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| SXMEPRL1 | Not found (layout); accessed by SXM653/SXM654 -- staging mirror of BIBASSRC does not include its .pf |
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
| SXM653 | Available (staged, primary) |
| SXM654 | Available (staged, same folder -- companion print chain) |
| SXM654CL | Available (staged, same folder -- companion print chain) |
| SXM654JQ | Available (staged, same folder -- companion print chain) |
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
| SXM653FM | Available (staged) |

### A.4 Printer Files

| File | Mark |
|---|---|
| SXM654RP | Available (staged, same folder -- companion print chain) |
| SXM654R2 | Available (staged, same folder -- companion print chain) |
| SXM654R3 | Commented out in SXM654.RPG -- not used |

### A.5 Summary

Primary program plus a 4-member companion print chain (SXM654CL.CLP, SXM654JQ.CLP,
SXM654.RPG, SXM654RP.PRTF, SXM654R2.PRTF), all Available (staged in the same folder).
Shared date/menu utilities Available. All transactional/master file .pf definitions Not
found in staging (behaviour documented from RPG usage only).

---

## Appendix B: Source Code Listing

| File | Lines (approx) | Staged Path |
|---|---|---|
| SXM653.RPG | 226 | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM653.RPG |
| SXM653FM.DSPF | 84 | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM653FM.DSPF |
| SXM654.RPG | ~900 | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654.RPG |
| SXM654CL.CLP | 30 | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654CL.CLP |
| SXM654JQ.CLP | 13 | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654JQ.CLP |
| SXM654RP.PRTF | -- | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654RP.PRTF |
| SXM654R2.PRTF | -- | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654R2.PRTF |

Full text of every member is in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source (S481 batch instructions) |
| 2.0 | December 2026 | Business View v2 formatting; ERD embedded in section 9A |

---

## Appendix D: Program Call Matrix

### SXM653.RPG (panel)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date | BIBASSRC/CTLSRC -- Available |
| DAT507 | Date conversion | BIBASSRC/CTLSRC -- Available |
| SGM525 | Date validation | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg -- Available |
| DAT506 | Year-range check | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg -- Available |
| SXM654CL | Submit report job per selection | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654CL.CLP -- Available (staged, same folder) |

### SXM654CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MENU16 | Run queue for reference 8228 | BIBASSRC/CTLSRC -- Available |
| SXM654JQ (SBMJOB) | Batch job | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654JQ.CLP -- Available (staged, same folder) |

### SXM654JQ.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM654 | Report engine | 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\SXM654.RPG -- Available (staged, same folder) |

### SXM654.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 / DAT507 | Date display/conversion | 01_SOURCE_FILE\_SUBPROGRAMS -- Available |
| ARR004 | Array utility | 01_SOURCE_FILE\_SUBPROGRAMS\ARR004.rpg -- Available |

---

*End of SXM653 Complete Functional Specification -- Business View v2.0, module S481.*
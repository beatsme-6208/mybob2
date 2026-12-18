# SXM655 -- YMS Exam Royalty Payable Reports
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A / 12.4 |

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

The YMS Exam Royalty Payable Reports module (S482) lets an authorised school
administration user select one or more examinations for an exam period (YYYYMM) from a
subfile built out of the exam period detail listing, and submit the Exam Royalty
Payable Reports as background batch jobs -- one job per selected exam. The panel
program (SXM655) validates the period, lists qualifying exams (fee id 0, not void,
deduplicated by exam code), and on Accept calls the submit controller SXM656CL per
selection. SXM656CL resolves the run queue via MENU16 (queue reference 8228) and
submits job SXM656JQ, which overrides printer files SXM656RP and SXM656R2 and calls
report program SXM656. The module targets OPM RPG III on IBM i (AS/400), fixed-format,
command-key driven. The same report chain is reused by the Satellite Exam Royalty
Reports module (S483/SXM679) with fee id 999.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM655.RPG | Panel program (selection screen) | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM655.RPG |
| SXM655FM.DSPF | Display file (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM655FM.DSPF |
| SXM656.RPG | Batch report program (companion) | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656.RPG |
| SXM656CL.CLP | Per-exam submit controller (companion) | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656CL.CLP |
| SXM656JQ.CLP | Batch job wrapper (companion) | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656JQ.CLP |
| SXM656RP.PRTF | Printer file -- main report (companion) | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656RP.PRTF |
| SXM656R2.PRTF | Printer file -- second report (companion) | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656R2.PRTF |

### 1.2 Scope

**In scope:** panel behaviour (validation, subfile load, selection, per-exam submit
calls) and the companion print chain (submit controller, job wrapper, report program
entry structure).

**Out of scope (Not found or not staged):** SXM656's full line-level report formatting
(documented at provable level only); physical file definitions of all database files;
MENU16 interior logic (Available (CTLSRC), interface documented from the call).

---

## 2. Program Overview

### 2.1 SXM655 -- Panel Program (primary)

Opens MENUCTL, fetches the century-inclusive system date (DATE10, DAT507), and loops on
screen SCRN1/SCRN3. On period change (indicator 02) it reloads subfile SCRN2 from the
exam period detail listing (SXMEPRL1) positioned at the period: rows with non-zero fee
id and status 'V' are skipped, duplicate exam codes collapse, and the exam description
is resolved from the exam master (SGMEXM). Cmd01 exits; Cmd06 marks all lines; Cmd07
validates marks and calls SXM656CL once per 'X' line with exam number, period, and
fee id 0 (added 180216: "Add parameter for SXM656 - FID").

### 2.2 SXM655FM -- Display File

SCRN1 (control, subfile control), SCRN2 (subfile: selection box, exam code, exam
number, description), SCRN3 (footer with command help and the error line). Screen
header shows program id SXM655 and title "Generate Exam Royalty Payable Report".

### 2.3 SXM656CL -- Submit Controller (companion, Available, staged in the same folder)

Parameters: exam number (numeric 6), year-month (numeric 6), fee id (numeric 3). Calls
MENU16 with queue reference 8228 to obtain the run queue, then SBMJOBs
`CALL PGM(SXM656JQ)` with the three parameters converted to character. No authority
check.

### 2.4 SXM656JQ -- Batch Job Wrapper (companion, Available, staged in the same folder)

OVRPRTF FILE(SXM656RP) and OVRPRTF FILE(SXM656R2), both PAGESIZE(*N 240) CPI(15); then
CALL SXM656 with exam code, report YM, fee id.

### 2.5 SXM656 -- Batch Report Program (companion, Available, staged in the same folder)

"Exam Royalty Payable Reports" (created 20/10/2015; changed 020216 "Chg to print both
YMS & Satellite"). Reads MENUCTL, SGMEXM, TBLSTR, SFCSTR, SXMRYTL1, SXMEPRL1 and
writes printer files SXM656RP and SXM656R2. Calls DAT508/DAT507 for date display.

---

## 3. Functional Specification

### 3.1 Screen entry and period validation
The user keys an exam period (YYYYMM). On any command the program clears the error line;
exits on Cmd01; on Cmd06 marks all loaded subfile lines 'X'; validates the period
(blank -> error 1; format via SGM525 -> error 2; year range via DAT506 -> validator
text); reloads the subfile when the period field changed (indicator 02 -> NEWOPT).

### 3.2 Subfile load (LDSFLE subroutine)
Positions SXMEPRL1 at the period (SETLL), reads forward to end-of-file (indicator 55).
For each row: skip if fee id <> 0; skip if status = 'V'; skip if the exam code equals
the previously written code; otherwise write a subfile line (selection blank, exam code,
exam number, description from SGMEXM when found). Sets indicator 51 when the first row
is written.

### 3.3 Accept processing
If indicator 51 is off (no rows) -> error 4 and restart. Reads every subfile line: any
selection value that is not blank and not 'X' -> error 3, flag the line, restart. For
each line marked 'X': CALL SXM656CL(exam number, period, 0). Then the program ends.

### 3.4 Batch print chain
SXM656CL -> MENU16 (8228) -> SBMJOB SXM656JQ -> OVRPRTF SXM656RP + SXM656R2 -> SXM656
-> printer files SXM656RP / SXM656R2. One job per selected exam.

---

## 4. Logical Application Structure

- Presentation: SXM655FM (SCRN1 control, SCRN2 subfile, SCRN3 footer).
- Control: SXM655 (validation, subfile build, dispatch).
- Integration: SXM656CL (queue resolution + SBMJOB), SXM656JQ (spool overrides),
  SXM656 (report engine).
- Shared services: DATE10, DAT507, DAT508, DAT506, SGM525, MENU16, MENUCTL.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
Enter period -> validate -> load subfile -> mark -> accept -> submit one batch job per
mark -> panel ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open screen SXM655] --> B{Exam Period entered}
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
    M -->|no| O[For each X line call SXM656CL]
    O --> P[Submit batch job SXM656JQ to run queue 8228]
    P --> Q[SXM656 prints royalty payable reports]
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
| Accept | SEL = 'X' | CALL SXM656CL | Skip line |

---

## 7. State Transitions

The panel holds no persistent state. Subfile lines transition blank -> marked ('X') ->
submitted (job created) or rejected (bad mark -> screen flagged). Batch jobs transition
submitted -> running (on queue 8228) -> spooled (SXM656RP / SXM656R2). Job completion
is not reported back to the panel.

---

## 8. Business Rules

### BR-001: Exam period is mandatory and must be in year-month format
The user must enter an exam period as a six-digit year-month value (YYYYMM). A blank
period stops processing with the message "Exam Period must not be blank."
Source: SXM655.RPG lines 67-70 and error table line 217.

### BR-002: Exam period format and year range are validated by shared date utilities
The entered period is converted to a day-month-year date (first day of the period) and
checked by the date-format validator (SGM525) -- failure gives "Exam Period not valid."
-- then by the year-range validator (DAT506) -- failure returns the validator's own
error text. Either failure re-displays the screen.
Source: SXM655.RPG lines 71-105 (CALL 'SGM525', CALL 'DAT506').

### BR-003: The selection list is built from the exam period detail listing for the entered period only
The subfile is loaded by positioning the exam period detail listing (SXMEPRL1) at the
entered period and reading forward. Only rows whose fee id field is zero are listed.
Source: SXM655.RPG lines 163-186 (SETLL/READE on SXMEPRL1, SXPFID IFEQ 0).

### BR-004: Void exam period entries are excluded from the list
Rows in the exam period detail listing whose status is 'V' (void) are skipped and never
appear in the selection list.
Source: SXM655.RPG lines 188-190 (SXPSTS IFEQ 'V' -> skip).

### BR-005: Each exam code appears at most once in the list (first occurrence wins)
Duplicate detail rows for one exam code collapse into a single list line; the program
compares each row's exam code with the last one written.
Source: SXM655.RPG lines 182, 192-204 (SXPEXC vs XXPEXC).

### BR-006: Exam descriptions are resolved from the exam master on a best-effort basis
For each listed exam number, the exam master (SGMEXM) is read for the description; if
no master record exists the description is left blank and no error is raised.
Source: SXM655.RPG lines 196-197 (CHAIN SGMEXM, indicator 96 not branched on).

### BR-007: Selection marks must be 'X' only
On Accept, every subfile line whose selection field is neither blank nor 'X' causes the
message "Please key in 'X' to select exam code."; the screen is re-displayed and nothing
is submitted.
Source: SXM655.RPG lines 130-136 and error table line 219.

### BR-008: An empty selection list is rejected
If the load found no qualifying rows for the entered period, the message "No Records
available for select, please check." is shown and the screen restarts.
Source: SXM655.RPG lines 118-121 and error table line 220.

### BR-009: Cmd06 marks every loaded line
The Select All command walks the subfile storage and sets 'X' on every existing line.
Source: SXM655.RPG lines 55-63 (Cmd06 / KF loop, CHAIN SCRN2, MOVEL 'X').

### BR-010: One batch job is submitted per selected exam, for fee id zero
On Cmd07 the program calls the submit controller SXM656CL once per 'X'-marked line with
exam number, exam period, and fee id 0. SXM656CL resolves the run queue via MENU16
(queue reference 8228) and submits job SXM656JQ to it.
Source: SXM655.RPG lines 142-152 (CALL 'SXM656CL'); SXM656CL.CLP lines 19-29.

### BR-011: The batch report job overrides both printer files before printing
The submitted job SXM656JQ overrides printer files SXM656RP and SXM656R2 (page size
*N 240, 15 CPI) and calls report program SXM656 with exam code, report year-month and
fee id. SXM656 produces the Exam Royalty Payable Reports (changed 020216 to print both
YMS & Satellite) on those printer files.
Source: SXM656JQ.CLP lines 9-12; SXM656.RPG header lines 1-9 and file specs.

### BR-012: The royalty report reads royalty-rate and exam-period-rate data
The report program references the exam royalty rate listing (SXMRYTL1), the exam period
detail listing (SXMEPRL1), the exam master (SGMEXM) and the string tables TBLSTR/SFCSTR
while producing the payable figures; date display uses DAT508/DAT507.
Source: SXM656.RPG file specs (MENUCTL, SGMEXM, TBLSTR, SFCSTR, SXMRYTL1, SXMEPRL1)
and CALL lines (DAT508, DAT507).

---

## 9. User Stories

### US-001 | Request royalty payable reports for selected exams of a period

As a school administration user,
I want to enter an exam period (YYYYMM), mark the examinations I want reported, and
accept,
So that the exam royalty payable reports are produced for exactly those examinations.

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
- Lines added by a later period change start unmarked (subfile cleared and reloaded).

### US-003 | Get immediate feedback for an invalid or empty exam period

As a school administration user,
I want the screen to tell me when my period entry is wrong or when no exams exist for
it,
So that I do not submit empty or meaningless report jobs.

Acceptance Criteria:
- Blank period, invalid format, and out-of-range year each stop processing with their
  specific message and re-display the screen (BR-001, BR-002; V-01..V-03).
- If the load finds no qualifying rows, "No Records available for select, please check."
  is shown (BR-008).
- Any selection mark other than blank/'X' is rejected with "Please key in 'X' to select
  exam code." and nothing is submitted (BR-007).

### US-004 | Receive one batch job per selected exam

As a school administration user,
I want each selected exam's royalty report generated in the background,
So that my workstation is not tied up while the reports print.

Acceptance Criteria:
- SXM656CL resolves the run queue from the menu control utility (queue reference 8228)
  and submits job SXM656JQ to it (BR-010).
- SXM656JQ overrides printer files SXM656RP and SXM656R2 (page size *N 240, 15 CPI) and
  calls report program SXM656 (BR-011).
- SXM656 produces the Exam Royalty Payable Reports from royalty-rate and exam period
  data (BR-012).
- The panel returns to the user immediately after submitting the jobs; no on-screen
  print confirmation exists (Known Gaps).

---

## 9A. Embedded ERD (Business View)

> **Module:** YMS Exam Royalty Payable Reports (SXM655; batch companion chain SXM656CL / SXM656JQ / SXM656)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMEPRL1, SGMEXM, MENUCTL (panel); SXMRYTL1, TBLSTR, SFCSTR (batch report); printers SXM656RP, SXM656R2
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Period Detail Listing | SXMEPRL1 | SCSRC | Period + exam code (inferred) | Central -- subfile rows read positioned at the period; fee id and status filter rows |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam description resolution for listed rows and report headings |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen header/footer text |
| Exam Royalty Rate Listing | SXMRYTL1 | SCSRC | Exam number / level (inferred) | Royalty rate source for the payable report (batch) |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | School names (batch) |
| Store/Class String Table | SFCSTR | SCSRC | -- | String/table reference (batch) |
| Royalty Payable Report (main) | SXM656RP (printer) | -- | -- | Written by batch report; overridden by SXM656JQ |
| Royalty Payable Report (second) | SXM656R2 (printer) | -- | -- | Written by batch report; overridden by SXM656JQ |

### 9A.2 Entity Definitions

#### 9A.2.1 Exam Period Detail Listing (SXMEPRL1)

Per-period list of exams with fee id and status. The panel positions a read at the
entered period and lists qualifying rows into the selection subfile. File source not
staged; fields provable from SXM655.RPG usage only. Full record layout: Unable to
determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Period | (record key field, position read) | Numeric 6,0 (inferred) | Key part 1 | SETLL at the entered YYYYMM; READE forward |
| Exam Code | SXPEXC | Character 8 | Key part 2 (inferred) | Shown in the subfile; duplicates deduplicated |
| Exam Number | SXPEXN | Numeric 6,0 (inferred) | -- | Chained to the exam master; passed to the submit controller |
| Fee Id | SXPFID | Numeric 3,0 (inferred) | -- | Panel lists only rows with fee id = 0 |
| Entry Status | SXPSTS | Character 1 | -- | 'V' (void) rows are skipped |

#### 9A.2.2 Exam Master (SGMEXM)

Register of examinations. Read-only. File source not staged; fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM (chain field, inferred) | Numeric 6,0 | PK (inferred) | From SXPEXN on the detail listing |
| Exam Short Code | SXMSNM | Character 8 (inferred) | -- | Report exam code |
| Exam Name | SXMNAM | Character (inferred) | -- | Panel description; blank when the master row is missing |

#### 9A.2.3 System Control (MENUCTL)

Screen header/footer text. Read at program startup (chain key 1). Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header (SCRN1 row 1) |
| Screen Title | CTLSCR | Character 78 | Footer line (SCRN3 row 22) |

#### 9A.2.4 Exam Royalty Rate Listing (SXMRYTL1)

Royalty rates per exam and level; the batch report's rate source. File source not
staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (key field, inferred) | Numeric 6,0 | Key (inferred) | Read positioned by the report's exam parameter |
| Level | (level field, inferred) | Numeric | -- | Level grouping confirmed in sibling report SXM654 usage |
| Royalty Rate | (rate field, inferred) | Numeric | -- | Unable to determine from source code |

#### 9A.2.5 School Master (TBLSTR) and Store/Class String Table (SFCSTR)

School names (JDA Store Table; TBLSTR layout Available as a staged reference copy in
_SUBPROGRAMS) and string/table references for the report. SFCSTR fields: Unable to
determine from source code.

#### 9A.2.6 Report Printer Files (SXM656RP, SXM656R2)

Spooled output of the batch report. SXM656JQ overrides both files to page size *N 240,
15 CPI before calling SXM656. Field-level report content beyond the staged .PRTF record
formats: Unable to determine from source code.

### 9A.3 Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Period Detail Listing | Exam Master | SXMEPRL1 -> SGMEXM | Many-to-one, read-only | Confirmed | Panel chains the master by exam number for the description; missing rows leave it blank. |
| R-002 | Exam Royalty Rate Listing | Exam Master | SXMRYTL1 -> SGMEXM | Many-to-one, read-only | Inferred | Royalty rates are held per exam; the report resolves exam identity from the master. |
| R-003 | Exam Period Detail Listing | Royalty Payable Report | (selection) -> SXM656RP/R2 | Control flow | Confirmed | Each selected row's exam number + period + fee id 0 becomes one batch job's parameters. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Fee id filter selects the family | This panel lists only fee id = 0 rows (the satellite panel SXM679 lists only non-zero rows and reuses this same report chain with fee id 999). |
| Deduplication at load | Duplicate detail rows per exam code collapse into one subfile line. |
| Void exclusion | Status 'V' rows never reach the user. |
| Best-effort name resolution | Missing exam master rows leave the description blank without error. |
| One job per exam | Selections are submitted individually; no combined job, no completion feedback. |
| Print settings in the job CLP | Both printer overrides live in SXM656JQ, not in the report program. |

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
    EXAM_ROYALTY_RATE_LISTING {
        numeric ExamNumber
        numeric Level
        numeric RoyaltyRate
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
    }
    ROYALTY_PAYABLE_REPORT_MAIN {
        string ReportLines
    }
    EXAM_PERIOD_DETAIL_LISTING }o--|| EXAM_MASTER : "exam code resolves to exam"
    EXAM_ROYALTY_RATE_LISTING }o--|| EXAM_MASTER : "royalty rates per exam"
    EXAM_PERIOD_DETAIL_LISTING ||--o{ ROYALTY_PAYABLE_REPORT_MAIN : "selection drives report"
```

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SXMEPRL1, SGMEXM, SXMRYTL1, SFCSTR layouts absent; keys/fields inferred from RPG usage. | Migration risk -- recover from the live system |
| Report interior | SXM656.RPG reviewed at header/file-spec/call level only. | Report layout fidelity requires live spool comparison |
| No database-level referential integrity | R-001..R-002 are application-enforced. | Data integrity risk |

---

## 10. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Exam Period | Must not be blank | Message "Exam Period must not be blank." (error 1), restart |
| V-02 | Exam Period | Valid calendar date in first-day-of-period form (SGM525) | Message "Exam Period not valid." (error 2), restart |
| V-03 | Exam Period | Year inside accepted range (DAT506) | Validator's own error text, restart |
| V-04 | Selection list | At least one row for the period | Message "No Records available for select, please check." (error 4), restart |
| V-05 | Selection marks | Only blank or 'X' | Message "Please key in 'X' to select exam code." (error 3), restart |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| Exam period | Input value | Selects the reporting period (YYYYMM) |
| Exam selection | Subfile line | One exam code + description + mark |
| Report job | Batch job | SXM656JQ job carrying exam number, period, fee id 0 |
| Royalty payable report | Spool file | SXM656RP / SXM656R2 output of SXM656 |

---

## 12. Database Analysis

### 12.1 Exam Period Detail Listing (SXMEPRL1)
Read positioned at the period; fields per section 9A.2.1. No writes.

### 12.2 Exam Master (SGMEXM)
Chained by exam number for the description. No writes.

### 12.3 System Control (MENUCTL)
Chained key 1 at startup. No writes.

### 12.4 Batch report files (SXMRYTL1, TBLSTR, SFCSTR)
Read-only reference sources for SXM656. Layouts: Unable to determine from source code
(file definitions not staged; TBLSTR reference layout staged). Printers SXM656RP /
SXM656R2 are the only write targets (spool).

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See the mermaid block in section 9A.5 (same figure).

---

## 13. Data Flow

Screen period -> SXMEPRL1 positioned read -> subfile lines -> (mark) -> SXM656CL
parameters (exam number, period, fee id 0) -> SBMJOB SXM656JQ -> SXM656 -> royalty
rate and reference files -> spool SXM656RP / SXM656R2.

---

## 14. User Interface Analysis

### 14.1 SCRN1/SCRN3 -- Control and footer
Program id SXM655, title "Generate Exam Royalty Payable Report", system date/time,
exam period input field (YYYYMM, zero-suppressed), command help line (Cmd01 Return,
Cmd06 Select All, Cmd07 Accept, "Select with an 'X'"), error line.

### 14.2 SCRN2 -- Selection subfile
Subfile rows: selection box, exam code (8 chars), exam number, exam description (40
chars). Standard KEEP/scroll behaviour of the SXM family panels.

---

## 15. Reports

| Report | Printer file | Produced by | Content |
|---|---|---|---|
| Exam Royalty Payable Reports (main) | SXM656RP | SXM656 (batch job SXM656JQ) | Royalty payable summary/detail (YMS & Satellite since 020216). Line-level layout beyond the staged PRTF: Unable to determine from source code. |
| Second report | SXM656R2 | SXM656 (batch job SXM656JQ) | Secondary report of the same job; content: Unable to determine from source code beyond the PRTF record format. |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Mode | Purpose | Availability |
|---|---|---|---|---|
| SXM655 | DATE10 | CALL | System date with century | Available (CTLSRC) |
| SXM655 | DAT507 | CALL | Date format conversion | Available (CTLSRC) |
| SXM655 | SGM525 | CALL | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM655 | DAT506 | CALL | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM655 | SXM656CL | CALL (per selection) | Submit one report job | Available (staged, same folder) |
| SXM656CL | MENU16 | CALL | Run queue for reference 8228 | Available (CTLSRC) |
| SXM656CL | SXM656JQ | SBMJOB | Batch job wrapper | Available (staged, same folder) |
| SXM656JQ | SXM656 | CALL | Report engine | Available (staged, same folder) |
| SXM656 | DAT508, DAT507 | CALL | Date display/conversion | Available (staged _SUBPROGRAMS) |

### 16.2 Display Files

| File | Used by | Formats |
|---|---|---|
| SXM655FM | SXM655 | SCRN1, SCRN2 (subfile), SCRN3 |

---

## 17. Error Handling

All panel errors are on-screen messages via the ERR table (rows 1-4) shown on the error
line with indicators 22/23 flagging. DAT506 supplies its own error text. The batch
chain has no interactive error handling; job failures would appear on the job log
(Unable to determine from source code for specific handling -- none coded).

---

## 18. Security

No CLP wrapper is staged for SXM655: "No CLP wrapper -- called directly from the
menu/job; authorisation enforced by the calling menu and IBM i object authority."
SXM656CL performs no user-authority check; the batch job runs under the submitting
profile. MENU16 supplies the run queue.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu / calling program] --> SXM655[SXM655 panel]
    SXM655 --> DATE10[DATE10]
    SXM655 --> DAT507[DAT507]
    SXM655 --> SGM525[SGM525]
    SXM655 --> DAT506[DAT506]
    SXM655 --> SXM656CL[SXM656CL submit controller]
    SXM656CL --> MENU16[MENU16]
    SXM656CL --> SXM656JQ[SXM656JQ batch job]
    SXM656JQ --> SXM656[SXM656 report program]
    SXM656 --> DAT508[DAT508]
    SXM656 --> DAT507b[DAT507]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (not staged) | Entry point |
| 1 | SXM655 | Panel (primary) |
| 2 | SXM656CL | Submit controller (companion, Available, staged in the same folder) |
| 3 | SXM656JQ | Batch job wrapper (companion, Available, staged in the same folder) |
| 4 | SXM656 | Report program (companion, Available, staged in the same folder) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    DSPF[SXM655FM display file] --> RPG[SXM655 panel]
    RPG --> EPRL1[(SXMEPRL1)]
    RPG --> GMEXM[(SGMEXM)]
    RPG --> MUCTL[(MENUCTL)]
    RPG --> CLP[SXM656CL]
    CLP --> M16[MENU16]
    CLP --> JQ[SXM656JQ]
    JQ --> PRTF1[(SXM656RP printer)]
    JQ --> PRTF2[(SXM656R2 printer)]
    JQ --> RPT[SXM656]
    RPT --> PRTF1
    RPT --> PRTF2
    RPT --> FILES[(royalty and reference files)]
```

---

## 21. Logical Architecture

Presentation (DSPF) / control (SXM655) / integration (SXM656CL, SXM656JQ) / reporting
(SXM656) / shared services (date utilities, MENU16) / data (read-only files, spool
printers). Classic OPM three-tier RPG pattern with batch offload. The SXM656 report
engine is shared with the Satellite module (S483).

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
SXM655.RPG is ~220 lines; the companion SXM656.RPG is ~43 KB (the report engine). The
panel logic is the standard SXM subfile-selection pattern.

### 23.2 Notable Patterns
- Fee id parameter added 180216 ("Add parameter for SXM656 - FID") and always passed as
  0 by this panel; the satellite panel SXM679 passes 999 to the same chain.
- One SBMJOB per selected exam.
- Indicator-driven control (21-26 error flags, 50/51/55 subfile control, 02 change flag).

### 23.3 Missing Documentation
- SXMEPRL1/SXMRYTL1/SGMEXM/SFCSTR file definitions are not staged; keys inferred.
- SXM656's full report formatting is documented only at the level provable from the
  staged source.

### 23.4 Commented-out / removed code
- No commented-out code blocks identified in the panel program; the companion report's
  interior comment markers were not exhaustively analysed (report interior out of scope
  at line level).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| SXMEPRL1 | Not found (layout); accessed by SXM655/SXM656 |
| SGMEXM | Not found (layout); accessed by panel and report |
| MENUCTL | Available (CTLSRC) |
| SXMRYTL1 | Not found (layout); accessed by SXM656 |
| TBLSTR | Available (staged reference copy _SUBPROGRAMS\TBLSTR.pf) |
| SFCSTR | Not found (layout); accessed by SXM656 |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM655 | Available (staged, primary) |
| SXM656 | Available (staged, same folder -- companion print chain) |
| SXM656CL | Available (staged, same folder -- companion print chain) |
| SXM656JQ | Available (staged, same folder -- companion print chain) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (staged _SUBPROGRAMS) |
| DAT506 | Available (staged _SUBPROGRAMS) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| MENU16 | Available (CTLSRC) |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM655FM | Available (staged) |

### A.4 Printer Files

| File | Mark |
|---|---|
| SXM656RP | Available (staged, same folder -- companion print chain) |
| SXM656R2 | Available (staged, same folder -- companion print chain) |

### A.5 Summary

Primary program plus a 5-member companion print chain (SXM656CL.CLP, SXM656JQ.CLP,
SXM656.RPG, SXM656RP.PRTF, SXM656R2.PRTF), all Available (staged in the same folder).
Shared date/menu utilities Available. Transactional/master file .pf definitions Not
found in staging (behaviour documented from RPG usage only).

---

## Appendix B: Source Code Listing

| File | Lines (approx) | Staged Path |
|---|---|---|
| SXM655.RPG | 220 | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM655.RPG |
| SXM655FM.DSPF | ~84 | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM655FM.DSPF |
| SXM656.RPG | ~900 | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656.RPG |
| SXM656CL.CLP | 30 | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656CL.CLP |
| SXM656JQ.CLP | 15 | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656JQ.CLP |
| SXM656RP.PRTF | -- | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656RP.PRTF |
| SXM656R2.PRTF | -- | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656R2.PRTF |

Full text of every member is in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source (S482 batch instructions) |
| 2.0 | December 2026 | Business View v2 formatting; ERD embedded in section 9A |

---

## Appendix D: Program Call Matrix

### SXM655.RPG (panel)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date | BIBASSRC/CTLSRC -- Available |
| DAT507 | Date conversion | BIBASSRC/CTLSRC -- Available |
| SGM525 | Date validation | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg -- Available |
| DAT506 | Year-range check | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg -- Available |
| SXM656CL | Submit report job per selection | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656CL.CLP -- Available (staged, same folder) |

### SXM656CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MENU16 | Run queue for reference 8228 | BIBASSRC/CTLSRC -- Available |
| SXM656JQ (SBMJOB) | Batch job | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656JQ.CLP -- Available (staged, same folder) |

### SXM656JQ.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM656 | Report engine | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\SXM656.RPG -- Available (staged, same folder) |

### SXM656.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 / DAT507 | Date display/conversion | 01_SOURCE_FILE\_SUBPROGRAMS -- Available |

---

*End of SXM655 Complete Functional Specification -- Business View v2.0, module S482.*
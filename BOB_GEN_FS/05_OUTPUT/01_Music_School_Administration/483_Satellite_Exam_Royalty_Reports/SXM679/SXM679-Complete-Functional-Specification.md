# SXM679 -- Satellite Exam Royalty Reports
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

The Satellite Exam Royalty Reports module (S483) lets an authorised school
administration user select one or more satellite examinations for an exam period
(YYYYMM) from a subfile built out of the exam period detail listing -- listing only
rows whose fee id is NOT zero (the satellite family) -- and submit the satellite exam
royalty payable report as background batch jobs, one job per selected exam. The panel
program (SXM679, created 02/02/2016, "Satellite Exam Royalty Payable Report Prompt")
validates the period, deduplicates exam codes, excludes void entries, and on Accept
calls the shared submit controller SXM656CL per selection with fee id 999. SXM656CL
resolves the run queue via MENU16 (queue reference 8228) and submits job SXM656JQ,
which overrides printer files SXM656RP and SXM656R2 and calls the shared report engine
SXM656 (Exam Royalty Payable Reports; changed 020216 to print both YMS & Satellite).
The module targets OPM RPG III on IBM i (AS/400), fixed-format, command-key driven.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM679.RPG | Panel program (primary) | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM679.RPG |
| SXM679FM.DSPF | Display file (primary) | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM679FM.DSPF |
| SXM656.RPG | Shared batch report program (staging overlap copy) | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM656.RPG |
| SXM656CL.CLP | Shared submit controller (staging overlap copy) | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM656CL.CLP |
| SXM656JQ.CLP | Shared batch job wrapper (staging overlap copy) | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM656JQ.CLP |
| SXM656RP.PRTF / SXM656R2.PRTF | Shared printer files (staging overlap copies) | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\ |

### 1.2 Scope

**In scope:** SXM679 panel behaviour (validation, satellite-filtered subfile load,
selection, per-exam submit calls with fee id 999) and the shared print chain it
invokes.

**Out of scope (Not found or not staged):** the interior line-level formatting of
shared report program SXM656 (documented for module S482); physical file definitions of
all database files; MENU16 interior logic.

---

## 2. Program Overview

### 2.1 SXM679 -- Panel Program (primary)

Opens MENUCTL, fetches the century-inclusive system date (DATE10, DAT507), and loops on
screen SCRN1/SCRN3. On period change (indicator 02) it reloads subfile SCRN2 from the
exam period detail listing (SXMEPRL1) positioned at the period: rows with a ZERO fee id
are skipped (satellite rows have non-zero fee id), status 'V' rows are skipped,
duplicate exam codes collapse, and the exam description is resolved from the exam
master (SGMEXM). Cmd01 exits; Cmd06 marks all lines; Cmd07 validates marks and calls
SXM656CL once per 'X' line with exam number, period, and fee id 999.

### 2.2 SXM679FM -- Display File

SCRN1 (control, subfile control), SCRN2 (subfile: selection box, exam code, exam
number, description), SCRN3 (footer with command help and the error line). Screen
header shows program id SXM679 and title "Print Satellite Exam Royalty Payable Rpt".

### 2.3 Shared chain -- SXM656CL / SXM656JQ / SXM656 (staging overlap copies in this folder)

SXM656CL (parameters exam number, year-month, fee id) calls MENU16 with queue reference
8228, then SBMJOBs SXM656JQ. SXM656JQ overrides printer files SXM656RP and SXM656R2
(PAGESIZE *N 240, CPI 15) and calls SXM656, the Exam Royalty Payable Reports engine
used by both module S482 (fee id 0) and this module (fee id 999). These five members
are byte-size-identical duplicates of the copies staged in the SXM655 folder; see
Technical Observations 23.4.

---

## 3. Functional Specification

### 3.1 Screen entry and period validation
The user keys an exam period (YYYYMM). On any command the program clears the error
line; exits on Cmd01; on Cmd06 marks all loaded subfile lines 'X'; validates the period
(blank -> error 1; format via SGM525 -> error 2; year range via DAT506 -> validator
text); reloads the subfile when the period field changed (indicator 02 -> NEWOPT).

### 3.2 Subfile load (LDSFLE subroutine)
Positions SXMEPRL1 at the period (SETLL), reads forward to end-of-file (indicator 55).
For each row: SKIP if fee id = 0 (only satellite rows pass -- inverse of the YMS
panels); skip if status = 'V'; skip if the exam code equals the previously written
code; otherwise write a subfile line (selection blank, exam code, exam number,
description from SGMEXM when found). Sets indicator 51 when the first row is written.

### 3.3 Accept processing
If indicator 51 is off (no rows) -> error 4 and restart. Reads every subfile line: any
selection value that is not blank and not 'X' -> error 3, flag the line, restart. For
each line marked 'X': CALL SXM656CL(exam number, period, 999). Then the program ends.

### 3.4 Batch print chain
SXM656CL -> MENU16 (8228) -> SBMJOB SXM656JQ -> OVRPRTF SXM656RP + SXM656R2 -> SXM656
-> printer files SXM656RP / SXM656R2. One job per selected exam.

---

## 4. Logical Application Structure

- Presentation: SXM679FM (SCRN1 control, SCRN2 subfile, SCRN3 footer).
- Control: SXM679 (validation, satellite-filtered subfile build, dispatch).
- Integration: SXM656CL (queue resolution + SBMJOB), SXM656JQ (spool overrides),
  SXM656 (shared report engine).
- Shared services: DATE10, DAT507, DAT508, DAT506, SGM525, MENU16, MENUCTL.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
Enter period -> validate -> load satellite-filtered subfile -> mark -> accept -> submit
one batch job per mark (fee id 999) -> panel ends.

### 5.2 Process Flow Diagram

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

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| Period blank | PERIOD = 0 | Error 1, restart | Continue |
| Format check | SGM525 returns 'Y' | Error 2, restart | Continue |
| Year range | DAT506 returns 'Y' | Validator error text, restart | Continue |
| Row fee id | SXPFID <> 0 | Eligible (satellite row) | Skip row (YMS-family row) |
| Row status | SXPSTS = 'V' | Skip row | Continue |
| Duplicate code | SXPEXC = previous code | Skip row | Write line |
| Master found | SGMEXM chain hit | Description shown | Description blank |
| Mark valid | SEL blank or 'X' | Continue | Error 3, restart |
| Accept | SEL = 'X' | CALL SXM656CL with fee id 999 | Skip line |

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

---

## 9. User Stories

### US-001 | Request satellite royalty reports for selected exams of a period

As a school administration user,
I want to enter an exam period (YYYYMM), mark the satellite examinations I want
reported, and accept,
So that the satellite exam royalty payable report is produced for exactly those
examinations.

Acceptance Criteria:
- The exam period field accepts a six-digit year-month value; blank input is rejected
  with "Exam Period must not be blank." (BR-001).
- An invalid period format is rejected with "Exam Period not valid." (BR-002).
- Changing the period reloads the selection subfile from the exam period detail listing,
  listing ONLY rows with a non-zero fee id (satellite family), excluding void rows
  (BR-003, BR-004) and duplicate exam codes (BR-005).
- On Accept with valid 'X' marks, the panel calls the shared submit controller once per
  marked exam, passing exam number, period, and fee id 999 (BR-010).

### US-002 | Select all listed exams at once

As a school administration user,
I want a Select All command,
So that I can request reports for every satellite examination listed for the period
without marking each line individually.

Acceptance Criteria:
- Cmd06 sets the 'X' mark on every existing subfile line (BR-009).
- Lines added by a later period change start unmarked (subfile cleared and reloaded).

### US-003 | Get immediate feedback for an invalid or empty exam period

As a school administration user,
I want the screen to tell me when my period entry is wrong or when no satellite exams
exist for it,
So that I do not submit empty or meaningless report jobs.

Acceptance Criteria:
- Blank period, invalid format, and out-of-range year each stop processing with their
  specific message and re-display the screen (BR-001, BR-002; V-01..V-03).
- If the load finds no qualifying rows (for example, a period with only YMS exams),
  "No Records available for select, please check." is shown (BR-008).
- Any selection mark other than blank/'X' is rejected with "Please key in 'X' to select
  exam code." and nothing is submitted (BR-007).

### US-004 | Receive one batch job per selected exam via the shared royalty chain

As a school administration user,
I want each selected satellite exam's royalty report generated in the background,
So that my workstation is not tied up while the reports print.

Acceptance Criteria:
- SXM656CL resolves the run queue from the menu control utility (queue reference 8228)
  and submits job SXM656JQ to it with fee id 999 (BR-010).
- SXM656JQ overrides printer files SXM656RP and SXM656R2 and calls report program
  SXM656, the shared Exam Royalty Payable Reports engine (BR-010).
- The panel returns to the user immediately after submitting the jobs; no on-screen
  print confirmation exists (Known Gaps).

---

## 9A. Embedded ERD (Business View)

> **Module:** Satellite Exam Royalty Reports (SXM679; shared report chain SXM656CL / SXM656JQ / SXM656 with fee id 999)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMEPRL1, SGMEXM, MENUCTL (panel); SXMRYTL1, TBLSTR, SFCSTR (shared report SXM656); printers SXM656RP, SXM656R2
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Period Detail Listing | SXMEPRL1 | SCSRC | Period + exam code (inferred) | Central -- subfile rows read positioned at the period; only NON-ZERO fee id rows are listed |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam description resolution for listed rows and report headings |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen header/footer text |
| Exam Royalty Rate Listing | SXMRYTL1 | SCSRC | Exam number / level (inferred) | Royalty rate source for the payable report (shared batch) |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | School names (shared batch) |
| Store/Class String Table | SFCSTR | SCSRC | -- | String/table reference (shared batch) |
| Royalty Payable Report (main) | SXM656RP (printer) | -- | -- | Written by shared report SXM656; overridden by SXM656JQ |
| Royalty Payable Report (second) | SXM656R2 (printer) | -- | -- | Written by shared report SXM656; overridden by SXM656JQ |

### 9A.2 Entity Definitions

#### 9A.2.1 Exam Period Detail Listing (SXMEPRL1)

Per-period list of exams with fee id and status. The panel positions a read at the
entered period and lists qualifying rows -- in this module ONLY rows whose fee id is
non-zero (the satellite family), the inverse of the YMS panels. File source not staged;
fields provable from SXM679.RPG usage only. Full record layout: Unable to determine
from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Period | (record key field, position read) | Numeric 6,0 (inferred) | Key part 1 | SETLL at the entered YYYYMM; READE forward |
| Exam Code | SXPEXC | Character 8 | Key part 2 (inferred) | Shown in the subfile; duplicates deduplicated |
| Exam Number | SXPEXN | Numeric 6,0 (inferred) | -- | Chained to the exam master; passed to the submit controller |
| Fee Id | SXPFID | Numeric 3,0 (inferred) | -- | Panel lists only rows with fee id <> 0; the panel passes 999 to the submit chain |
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

Royalty rates per exam and level; the shared report's rate source. File source not
staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (key field, inferred) | Numeric 6,0 | Key (inferred) | Read positioned by the report's exam parameter |
| Level | (level field, inferred) | Numeric | -- | Level grouping confirmed in sibling report SXM654 usage |
| Royalty Rate | (rate field, inferred) | Numeric | -- | Unable to determine from source code |

#### 9A.2.5 School Master (TBLSTR) and Store/Class String Table (SFCSTR)

School names (JDA Store Table; TBLSTR layout Available as a staged reference copy in
_SUBPROGRAMS) and string/table references for the shared report. SFCSTR fields: Unable
to determine from source code.

#### 9A.2.6 Report Printer Files (SXM656RP, SXM656R2)

Spooled output of the shared report. SXM656JQ overrides both files to page size *N 240,
15 CPI before calling SXM656. Field-level report content beyond the staged .PRTF record
formats: Unable to determine from source code.

### 9A.3 Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Period Detail Listing | Exam Master | SXMEPRL1 -> SGMEXM | Many-to-one, read-only | Confirmed | Panel chains the master by exam number for the description; missing rows leave it blank. |
| R-002 | Exam Royalty Rate Listing | Exam Master | SXMRYTL1 -> SGMEXM | Many-to-one, read-only | Inferred | Royalty rates are held per exam; the shared report resolves exam identity from the master. |
| R-003 | Exam Period Detail Listing | Satellite Royalty Report | (selection) -> SXM656RP/R2 | Control flow | Confirmed | Each selected row's exam number + period + fee id 999 becomes one batch job's parameters. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Inverted fee-id filter | This panel lists only NON-ZERO fee id rows (satellite family); the YMS panel SXM655 lists only fee id = 0 rows. Both use the same SXMEPRL1 file and the same submit chain. |
| Shared report engine | SXM679 calls SXM656CL with fee id 999; the engine (SXM656) was changed 020216 to print both YMS & Satellite, so the fee-id parameter selects the data family. |
| Deduplication at load | Duplicate detail rows per exam code collapse into one subfile line. |
| Void exclusion | Status 'V' rows never reach the user. |
| Best-effort name resolution | Missing exam master rows leave the description blank without error. |
| One job per exam | Selections are submitted individually; no combined job, no completion feedback. |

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
    SATELLITE_ROYALTY_REPORT {
        string ReportLines
    }
    EXAM_PERIOD_DETAIL_LISTING }o--|| EXAM_MASTER : "exam code resolves to exam"
    EXAM_ROYALTY_RATE_LISTING }o--|| EXAM_MASTER : "royalty rates per exam"
    EXAM_PERIOD_DETAIL_LISTING ||--o{ SATELLITE_ROYALTY_REPORT : "selection with fee id 999 drives report"
```

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Staging-folder overlap | SXM656.* members staged in both this folder and the SXM655 folder (byte-identical sizes). | Migration inventory must de-duplicate |
| File definitions not staged | SXMEPRL1, SGMEXM, SXMRYTL1, SFCSTR layouts absent; keys/fields inferred from RPG usage. | Migration risk -- recover from the live system |
| Report interior | SXM656 reviewed at header/file-spec/call level only (shared with S482). | Report layout fidelity requires live spool comparison |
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
| Satellite exam selection | Subfile line | One satellite exam code + description + mark |
| Report job | Batch job | SXM656JQ job carrying exam number, period, fee id 999 |
| Royalty payable report | Spool file | SXM656RP / SXM656R2 output of SXM656 |

---

## 12. Database Analysis

### 12.1 Exam Period Detail Listing (SXMEPRL1)
Read positioned at the period; only non-zero fee id rows are listed; fields per section
9A.2.1. No writes.

### 12.2 Exam Master (SGMEXM)
Chained by exam number for the description. No writes.

### 12.3 System Control (MENUCTL)
Chained key 1 at startup. No writes.

### 12.4 Shared report files (SXMRYTL1, TBLSTR, SFCSTR)
Read-only reference sources for SXM656. Layouts: Unable to determine from source code
(file definitions not staged; TBLSTR reference layout staged). Printers SXM656RP /
SXM656R2 are the only write targets (spool).

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See the mermaid block in section 9A.5 (same figure).

---

## 13. Data Flow

Screen period -> SXMEPRL1 positioned read (non-zero fee id rows) -> subfile lines ->
(mark) -> SXM656CL parameters (exam number, period, fee id 999) -> SBMJOB SXM656JQ ->
SXM656 -> royalty rate and reference files -> spool SXM656RP / SXM656R2.

---

## 14. User Interface Analysis

### 14.1 SCRN1/SCRN3 -- Control and footer
Program id SXM679, title "Print Satellite Exam Royalty Payable Rpt", system date/time,
exam period input field (YYYYMM, zero-suppressed), command help line (Cmd01 Return,
Cmd06 Select All, Cmd07 Accept, "Select with an 'X'"), error line.

### 14.2 SCRN2 -- Selection subfile
Subfile rows: selection box, exam code (8 chars), exam number, exam description (40
chars). Standard KEEP/scroll behaviour of the SXM family panels.

---

## 15. Reports

| Report | Printer file | Produced by | Content |
|---|---|---|---|
| Satellite royalty payable report (main) | SXM656RP | SXM656 (batch job SXM656JQ, fee id 999) | Shared Exam Royalty Payable Reports engine output filtered to the satellite fee-id family. Line-level layout: Unable to determine from source code. |
| Second report | SXM656R2 | SXM656 (batch job SXM656JQ, fee id 999) | Secondary report of the same job; content: Unable to determine from source code beyond the PRTF record format. |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Mode | Purpose | Availability |
|---|---|---|---|---|
| SXM679 | DATE10 | CALL | System date with century | Available (CTLSRC) |
| SXM679 | DAT507 | CALL | Date format conversion | Available (CTLSRC) |
| SXM679 | SGM525 | CALL | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM679 | DAT506 | CALL | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM679 | SXM656CL | CALL (per selection, fee id 999) | Submit one report job | Available (staged -- duplicate copy in this folder; canonical copy in the SXM655 folder) |
| SXM656CL | MENU16 | CALL | Run queue for reference 8228 | Available (CTLSRC) |
| SXM656CL | SXM656JQ | SBMJOB | Batch job wrapper | Available (staged, duplicate copy) |
| SXM656JQ | SXM656 | CALL | Shared report engine | Available (staged, duplicate copy) |

### 16.2 Display Files

| File | Used by | Formats |
|---|---|---|
| SXM679FM | SXM679 | SCRN1, SCRN2 (subfile), SCRN3 |

---

## 17. Error Handling

All panel errors are on-screen messages via the ERR table (rows 1-4) shown on the error
line with indicators 22/23 flagging. DAT506 supplies its own error text. The batch
chain has no interactive error handling; job failures would appear on the job log
(Unable to determine from source code for specific handling -- none coded).

---

## 18. Security

No CLP wrapper is staged for SXM679: "No CLP wrapper -- called directly from the
menu/job; authorisation enforced by the calling menu and IBM i object authority."
SXM656CL performs no user-authority check; the batch job runs under the submitting
profile. MENU16 supplies the run queue.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu / calling program] --> SXM679[SXM679 panel]
    SXM679 --> DATE10[DATE10]
    SXM679 --> DAT507[DAT507]
    SXM679 --> SGM525[SGM525]
    SXM679 --> DAT506[DAT506]
    SXM679 --> SXM656CL[SXM656CL submit controller - shared chain]
    SXM656CL --> MENU16[MENU16]
    SXM656CL --> SXM656JQ[SXM656JQ batch job - shared chain]
    SXM656JQ --> SXM656[SXM656 report engine - shared chain]
    SXM656 --> DAT508[DAT508]
    SXM656 --> DAT507b[DAT507]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (not staged) | Entry point |
| 1 | SXM679 | Panel (primary) |
| 2 | SXM656CL | Submit controller (shared chain; Available, staged -- duplicate copy in this folder) |
| 3 | SXM656JQ | Batch job wrapper (shared chain; Available, staged -- duplicate copy in this folder) |
| 4 | SXM656 | Report engine (shared chain; Available, staged -- duplicate copy in this folder) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    DSPF[SXM679FM display file] --> RPG[SXM679 panel]
    RPG --> EPRL1[(SXMEPRL1)]
    RPG --> GMEXM[(SGMEXM)]
    RPG --> MUCTL[(MENUCTL)]
    RPG --> CLP[SXM656CL]
    CLP --> M16[MENU16]
    CLP --> JQ[SXM656JQ]
    JQ --> RPT[SXM656]
    RPT --> PRTF1[(SXM656RP printer)]
    RPT --> PRTF2[(SXM656R2 printer)]
    RPT --> FILES[(royalty and reference files)]
```

---

## 21. Logical Architecture

Presentation (DSPF) / control (SXM679) / integration (SXM656CL, SXM656JQ) / reporting
(SXM656, shared with module S482) / shared services (date utilities, MENU16) / data
(read-only files, spool printers). Classic OPM three-tier RPG pattern with batch
offload; the only module-specific behaviour is the inverted fee-id filter and the fee
id 999 parameter.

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
SXM679.RPG is ~217 lines and is a near-copy of SXM655.RPG with two differences: the
fee-id filter is inverted (lists SXPFID <> 0 instead of = 0) and the submit call passes
fee id 999 instead of 0.

### 23.2 Notable Patterns
- Fee id 999 is the satellite family selector passed to the shared chain; the SXM666
  chain maps option 3 ("Both") to the same 999 value and option 2 (satellite) to 100.
- One SBMJOB per selected exam.
- Indicator-driven control (21-26 error flags, 50/51/55 subfile control, 02 change flag).

### 23.3 Missing Documentation
- SXMEPRL1/SGMEXM/SXMRYTL1/SFCSTR file definitions are not staged; keys inferred.
- SXM656's full report formatting is documented only at the level provable from the
  staged source (see module S482 set).

### 23.4 Commented-out / removed code and staging-folder overlap
- STAGING-FOLDER OVERLAP: this folder also contains SXM656.RPG, SXM656CL.CLP,
  SXM656JQ.CLP, SXM656R2.PRTF and SXM656RP.PRTF. These members are byte-size-identical
  (43337 / 1426 / 646 / 27227 / 20285 bytes) to the copies staged in the
  SXM655_YMS_Exam_Royalty_Payable_Reports folder -- staging overlap, not separate
  members. Per batch rule 10.3 they are treated as staging-folder overlap; the call
  from SXM679 to SXM656CL (fee id 999) is nevertheless documented because it is
  explicit in the primary program's source (SXM679.RPG line 143).
- No commented-out code blocks identified in SXM679.RPG itself.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| SXMEPRL1 | Not found (layout); accessed by SXM679 and shared report |
| SGMEXM | Not found (layout); accessed by panel and report |
| MENUCTL | Available (CTLSRC) |
| SXMRYTL1 | Not found (layout); accessed by SXM656 |
| TBLSTR | Available (staged reference copy _SUBPROGRAMS\TBLSTR.pf) |
| SFCSTR | Not found (layout); accessed by SXM656 |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM679 | Available (staged, primary) |
| SXM656CL | Available (staged -- duplicate copy in this folder; canonical copy in the SXM655 folder) |
| SXM656JQ | Available (staged -- duplicate copy in this folder; canonical copy in the SXM655 folder) |
| SXM656 | Available (staged -- duplicate copy in this folder; canonical copy in the SXM655 folder) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (staged _SUBPROGRAMS) |
| DAT506 | Available (staged _SUBPROGRAMS) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| MENU16 | Available (CTLSRC) |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM679FM | Available (staged, primary) |

### A.4 Printer Files

| File | Mark |
|---|---|
| SXM656RP | Available (staged -- duplicate copy in this folder; canonical copy in the SXM655 folder) |
| SXM656R2 | Available (staged -- duplicate copy in this folder; canonical copy in the SXM655 folder) |

### A.5 Summary

Primary program (SXM679.RPG + SXM679FM.DSPF) plus the shared print chain
(SXM656CL.CLP, SXM656JQ.CLP, SXM656.RPG, SXM656RP.PRTF, SXM656R2.PRTF) staged as
duplicate copies in this folder (overlap with the SXM655 folder). Shared date/menu
utilities Available. Transactional/master file .pf definitions Not found in staging
(behaviour documented from RPG usage only).

---

## Appendix B: Source Code Listing

| File | Lines (approx) | Staged Path |
|---|---|---|
| SXM679.RPG | 217 | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM679.RPG |
| SXM679FM.DSPF | ~84 | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM679FM.DSPF |
| SXM656.RPG (overlap copy) | ~900 | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM656.RPG |
| SXM656CL.CLP (overlap copy) | 30 | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM656CL.CLP |
| SXM656JQ.CLP (overlap copy) | 15 | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM656JQ.CLP |
| SXM656RP.PRTF / SXM656R2.PRTF (overlap copies) | -- | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\ |

Full text of every member is in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source (S483 batch instructions) |
| 2.0 | December 2026 | Business View v2 formatting; ERD embedded in section 9A |

---

## Appendix D: Program Call Matrix

### SXM679.RPG (panel -- primary)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date | BIBASSRC/CTLSRC -- Available |
| DAT507 | Date conversion | BIBASSRC/CTLSRC -- Available |
| SGM525 | Date validation | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg -- Available |
| DAT506 | Year-range check | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg -- Available |
| SXM656CL | Submit report job per selection (fee id 999) | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM656CL.CLP (overlap copy) / canonical: SXM655 folder -- Available |

### SXM656CL.CLP (shared chain -- overlap copy in this folder)

| CALL target | Purpose | Where staged |
|---|---|---|
| MENU16 | Run queue for reference 8228 | BIBASSRC/CTLSRC -- Available |
| SXM656JQ (SBMJOB) | Batch job | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM656JQ.CLP (overlap copy) -- Available |

### SXM656JQ.CLP (shared chain -- overlap copy in this folder)

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM656 | Report engine | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\SXM656.RPG (overlap copy) -- Available |

### SXM656.RPG (shared chain -- overlap copy in this folder)

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 / DAT507 | Date display/conversion | 01_SOURCE_FILE\_SUBPROGRAMS -- Available |

---

*End of SXM679 Complete Functional Specification -- Business View v2.0, module S483.*
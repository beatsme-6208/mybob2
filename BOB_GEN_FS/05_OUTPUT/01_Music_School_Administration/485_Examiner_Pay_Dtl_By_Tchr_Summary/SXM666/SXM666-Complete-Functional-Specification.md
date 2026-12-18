# SXM666 -- Examiner Payment Details By Teacher and Summary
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

The Examiner Payment Details By Teacher / Summary module (S485) lets an authorised
school administration user request examiner payment detail reports for one exam period
(YYYYMM), choosing the examination family (1 = YMS, 2 = Satellite, 3 = Both) and
optionally scheduling the batch job at a future date and time. The wrapper CLP
SXM666CL first enforces authorisation via SGM580 (program 'SXM666', security group
'SCH', minimum level 1; exit unless 'OK'). The panel program SXM666 ("Examiner Payment
By Teacher#/Summary"; created 24/11/2004, changed 130916 "Add Examiner Payment Summary
By Sch") validates the period, option and optional run-at schedule; on success it sets
command key 'KG' and returns. The wrapper then obtains the run queue via MENU16
(reference 8228) and submits job SXM667JQ (with SCDDATE/SCDTIME when a run-at date and
time are both given), followed by a MSGJOBQ notification. SXM667JQ maps the option to
a fee id (1 -> 0, 2 -> 100, 3 -> 999), calls report program SXM667 ("Examiner Payment
Details By Teacher"), and then calls SXM688CL -- whose source is Not found. SXM667
reads MENUCTL, TCMST, SXMTCH, TBLSTR, SFCSTR and SXMEPRL3, runs its print-data
routine twice, filters fee ids (QFID=0 -> rows with fee id = 0; QFID=100 -> rows with
fee id < 100), and writes printer files SXM667RP and SXM667R2. The module targets OPM
RPG III on IBM i (AS/400), fixed-format.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM666.RPG | Panel program (primary) | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM666.RPG |
| SXM666FM.DSPF | Display file (primary) | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM666FM.DSPF |
| SXM666CL.CLP | Wrapper CLP -- auth + submit (companion) | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM666CL.CLP |
| SXM667JQ.CLP | Batch submit job (companion) | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM667JQ.CLP |
| SXM667.RPG | Batch report program (companion) | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM667.RPG |
| SXM667RP.PRTF / SXM667R2.PRTF | Printer files (companion) | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\ |

### 1.2 Scope

**In scope:** SXM666CL wrapper behaviour (authorisation, submit, notification), SXM666
panel behaviour (validation, family option, deferred run), and the batch chain
SXM667JQ -> SXM667 -> SXM688CL (call level; SXM688CL Not found).

**Out of scope (Not found or not staged):** SXM688CL entirely (no source); SXM667's
full line-level report formatting (documented at provable level only); physical file
definitions of all database files.

---

## 2. Program Overview

### 2.1 SXM666CL -- Wrapper CLP (companion)

Reads the current user profile (RTVUSRPRF), calls SGM580 with program name 'SXM666',
user group 'SCH', minimum level 1; unless the return is 'OK' the CLP ends. Otherwise it
calls SXM666 with parameters YYMM, OPT, XRUNDT, XRUNTM, KEY1. If the panel returns
'KA' (user Return) the CLP ends without submitting. Otherwise it sets CTLQS=8228, calls
MENU16 to resolve the run queue, and SBMJOBs `CALL PGM(SXM667JQ) PARM(&YYMMC &OPT)`
under job name SXM667JQ -- adding SCDDATE/SCDTIME when both run-at date and run-at
time are non-zero. Finally it calls MSGJOBQ with job name 'SXM667JQ'.

### 2.2 SXM666 -- Panel Program (primary)

Opens MENUCTL, fetches the century-inclusive system date (DATE10, DAT507), and loops on
its screen. Fields: Exam Period (yyyymm), Print For option (1=YMS, 2=Satellite,
3=Both), Run at Date (dd/mm/yyyy), Run at Time (hh:mm:ss). Validates the period (SGM525
format, DAT506 year range), the option (blank / not 1-2-3), and the optional run-at
schedule (date not before today; time required with a date; valid clock time). On
success sets command key 'KG'. Header note: the program header block reads
"PROGRAM NAME : SPM666" -- a probable typo for SXM666 (see Technical Observations).

### 2.3 SXM667JQ -- Batch Submit Job (companion)

Maps the option to a fee id (1 -> 0, 2 -> 100, 3 -> 999), calls SXM667 with the period
and fee id, then calls SXM688CL with the period and option. SXM688CL's source is Not
found.

### 2.4 SXM667 -- Batch Report Program (companion)

"Examiner Payment Details By Teacher". Files: MENUCTL, TCMST, SXMTCH, TBLSTR, SFCSTR,
SXMEPRL3; printers SXM667RP and SXM667R2. Calls DAT508/DAT507 (dates) and ARR004
(array utility). The main routine runs its print-data routine twice (pad area 'Y' then
'N'); the fee-id filter matches QFID=0 to rows with fee id = 0 and QFID=100 to rows
with fee id < 100.

---

## 3. Functional Specification

### 3.1 Authorisation gate
SXM666CL checks SGM580 before opening the panel. Failure -> silent exit (no panel).

### 3.2 Panel entry and validation
The user keys Exam Period (YYYYMM), the Print For option (1/2/3), and optionally a
Run at Date (dd/mm/yyyy) and Run at Time (hh:mm:ss). Validation order: period blank
(error 06); SGM525 format; DAT506 year range; option blank (error 07); option not
1/2/3 (error 08); run-at date before current date (error 03); date with zero time
(error 04); invalid time (error 05). Each failure re-displays the screen.

### 3.3 Success and submission
On all-pass the panel sets command key 'KG' and returns. The wrapper submits job
SXM667JQ (optionally scheduled via SCDDATE/SCDTIME) to the MENU16-resolved queue and
notifies MSGJOBQ. Cmd01/'KA' returns end the wrapper with no submission.

### 3.4 Batch chain
SXM667JQ: option -> fee id (0/100/999); CALL SXM667(period, fee id); CALL SXM688CL
(period, option). SXM667 prints the examiner payment detail report to SXM667RP /
SXM667R2.

---

## 4. Logical Application Structure

- Presentation: SXM666FM.
- Control: SXM666 (validation, scheduling input).
- Integration: SXM666CL (authorisation, submit, notify), SXM667JQ (option map + calls).
- Reporting: SXM667 (+ SXM688CL, Not found).
- Shared services: SGM580, MENU16, MSGJOBQ (CTLSRC); DATE10, DAT507, DAT508, DAT506,
  SGM525, ARR004.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
Auth check -> open panel -> enter period + option + optional schedule -> validate ->
success key 'KG' -> wrapper submits batch job (immediate or scheduled) -> notify ->
panel ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[CLP SXM666CL auth check SGM580] -->|not OK| Z1[End - no panel]
    A -->|OK| B[Open screen SXM666]
    B --> C{Exam Period entered}
    C -->|blank| D[Error 06 period blank]
    D --> B
    C -->|entered| E{SGM525 format valid}
    E -->|no| F[Error period not valid]
    F --> B
    E -->|yes| G{DAT506 year range valid}
    G -->|no| H[Show validator error]
    H --> B
    G -->|yes| I{Option 1 2 3}
    I -->|blank| J[Error 07 option blank]
    J --> B
    I -->|other| K[Error 08 invalid option]
    K --> B
    I -->|valid| L{Run-at date given}
    L -->|yes| M{Date not before today}
    M -->|no| N[Error 03 date before current]
    N --> B
    M -->|yes| O{Run-at time given}
    O -->|zero| P[Error 04 time required]
    P --> B
    O -->|given| Q{Time valid}
    Q -->|no| R[Error 05 invalid time]
    R --> B
    Q -->|yes| S[Set command key KG]
    L -->|no| S
    S --> T[CLP submits job SXM667JQ - scheduled when date and time given]
    T --> U[CALL MSGJOBQ for job SXM667JQ]
    U --> V[SXM667JQ maps option to fee id - calls SXM667 - calls SXM688CL]
    V --> Z[End]
```

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| Authorisation | SGM580 returns 'OK' | Open panel | Wrapper exits |
| Period blank | PERIOD = 0 | Error 06, restart | Continue |
| Format check | SGM525 fails | Error, restart | Continue |
| Year range | DAT506 fails | Validator text, restart | Continue |
| Option blank | OPT blank | Error 07, restart | Continue |
| Option valid | OPT in 1/2/3 | Continue | Error 08, restart |
| Run-at date given | DATE <> 0 | Check date >= today; time required | Skip schedule checks |
| Run-at time valid | Time parses | Continue | Error 05, restart |
| Panel exit key | KEY1 = 'KA' | Wrapper ends, no submit | Wrapper submits |
| Scheduling | date and time both non-zero | SBMJOB with SCDDATE/SCDTIME | Immediate SBMJOB |
| Report fee-id filter | QFID = 0 | Match record fee id = 0 | (QFID=100) match fee id < 100 |

---

## 7. State Transitions

The panel holds no persistent state. The batch job transitions submitted (immediately
or scheduled at SCDDATE/SCDTIME) -> running -> spooled (SXM667RP / SXM667R2). A panel
Return ('KA') leaves no job. Job completion is not reported back to the user's screen;
MSGJOBQ fires once at submit time.

---

## 8. Business Rules

### BR-001: The user must hold at least SCH-group level 1 authority for program SXM666
The wrapper CLP SXM666CL reads the current user profile (RTVUSRPRF), calls SGM580 with
program name 'SXM666', user group 'SCH' and minimum level 1; unless SGM580 returns
'OK' the CLP ends and the panel never opens.
Source: SXM666CL.CLP (RTVUSRPRF + CALL SGM580 PARM 'SXM666' ... group SCH, MINLVL 1;
exit unless CANCOD='OK').

### BR-002: The exam period is mandatory and must pass the shared period checks
The user must enter an exam period (YYYYMM). A blank period gives error 06; the period
is then checked by SGM525 (format) and DAT506 (year range) -- any failure re-displays
the screen with the specific error.
Source: SXM666.RPG error table lines 280-292 (errors 06/07/08 and validator paths).

### BR-003: The family option is mandatory and must be one of 1, 2, 3
The "Print For" field accepts 1 (YMS), 2 (Satellite) or 3 (Both). A blank option gives
error 07; any other value gives error 08.
Source: SXM666.RPG error table lines 280-292.

### BR-004: A run-at date must not be earlier than the current date
When the user supplies a run-at date (dd/mm/yyyy), a date earlier than the system date
gives error 03.
Source: SXM666.RPG (date comparison against system date) and error table.

### BR-005: A run-at date requires a run-at time
When a run-at date is given but the run-at time is zero (blank), error 04 is raised.
Source: SXM666.RPG error table lines 280-292.

### BR-006: The run-at time must be a valid clock time
A supplied run-at time is validated; invalid values give error 05.
Source: SXM666.RPG error table lines 280-292.

### BR-007: Success sets the exit command key 'KG'
When all validations pass the panel sets command key 'KG' and returns to the wrapper,
which then submits the batch job.
Source: SXM666.RPG (XCMDKY='KG' on success).

### BR-008: The wrapper submits job SXM667JQ and stops on exit code 'KA'
SXM666CL calls SXM666 with the period, option, run-at date, run-at time and command
key. If the panel returns 'KA' (user chose Return) the CLP ends without submitting.
Otherwise it submits `CALL PGM(SXM667JQ) PARM(&YYMMC &OPT)` under job name SXM667JQ to
the run queue obtained from MENU16 (queue reference 8228); when both run-at date and
run-at time are non-zero the submission carries SCDDATE/SCDTIME so the job is
scheduled. Afterwards the CLP calls MSGJOBQ with job name 'SXM667JQ'.
Source: SXM666CL.CLP (SBMJOB ... SCDDATE/SCDTIME when both non-zero; CALL PGM(MSGJOBQ)).

### BR-009: The batch job maps the family option to a fee id and runs the detail report
SXM667JQ maps option 1 -> fee id 0 (YMS), option 2 -> fee id 100 (Satellite),
option 3 -> fee id 999 (Both), then calls SXM667 with the period and fee id. SXM667
("Examiner Payment Details By Teacher") reads MENUCTL, TCMST, SXMTCH, TBLSTR, SFCSTR
and SXMEPRL3 and writes printer files SXM667RP and SXM667R2. Its main routine runs the
print data routine twice (with and without the pad area), filtering fee ids so that
fee id 0 matches YMS rows (record fee id = 0) and fee id 100 matches Satellite rows
(record fee id < 100).
Source: SXM667JQ.CLP (option-to-fee-id map; CALL SXM667; CALL SXM688CL); SXM667.RPG
header, file specs and main-routine logic.

### BR-010: The wrapper chain also calls SXM688CL after submitting the report job
After CALL SXM667, SXM667JQ calls SXM688CL with the period and the option. The source
for SXM688CL is NOT staged and was not found in the staged libraries -- its behaviour
cannot be documented from source.
Source: SXM667JQ.CLP (CALL PGM(SXM688CL) PARM(&YYMMC &OPT)).

---

## 9. User Stories

### US-001 | Request examiner payment reports for one exam period by family

As a school administration user,
I want to enter an exam period (YYYYMM), choose which examination family to print, and
accept,
So that the examiner payment detail report is produced for exactly that scope.

Acceptance Criteria:
- Blank period is rejected with the "Exam Period must not be blank." message (BR-002).
- Period format (SGM525) and year range (DAT506) failures each re-display the screen
  with the specific error (BR-002; V-03, V-04).
- The family option must be 1, 2 or 3; blank gives the blank-option error and any
  other value gives the invalid-option error (BR-003; V-05, V-06).
- On success the panel sets command key 'KG' and the wrapper submits the batch job
  (BR-007, BR-008).

### US-002 | Print the YMS, Satellite, or both families in one request

As a school administration user,
I want one request to cover YMS exams, Satellite exams, or both,
So that I do not have to run the report twice for combined periods.

Acceptance Criteria:
- Option 1 maps to fee id 0 (YMS), option 2 to fee id 100 (Satellite), option 3 to
  fee id 999 (Both) inside the batch job SXM667JQ (BR-009).
- SXM667 runs its print-data routine twice (with and without the pad area) and filters
  fee ids so option 0 matches YMS rows and option 100 matches Satellite rows (BR-009).
- Output spools to printer files SXM667RP and SXM667R2 (BR-009).

### US-003 | Schedule the report job for a future date and time

As a school administration user,
I want to hand the request to the system at a chosen date and time,
So that heavy reporting runs off-peak without my staying at the screen.

Acceptance Criteria:
- A run-at date earlier than the current date is rejected (BR-004; V-07).
- A run-at date with a zero/blank time is rejected -- the time is required (BR-005;
  V-08).
- An invalid clock time is rejected (BR-006; V-09).
- When both date and time are supplied, the wrapper's SBMJOB carries SCDDATE/SCDTIME
  so the job runs at that moment; otherwise it runs immediately (BR-008).

### US-004 | Get immediate feedback for every invalid entry

As a school administration user,
I want each of my entry mistakes reported specifically,
So that I can correct it without trial and error.

Acceptance Criteria:
- Errors 03-08 are raised for the specific conditions listed in the Validation Rules
  table (section 10), and the screen re-displays for correction.
- Validator programs (SGM525, DAT506) supply their own error text (BR-002).

### US-005 | Be authorised before the module opens

As a system administrator,
I want the module gated by the standard authorisation utility,
So that only users holding SCH-group level 1 authority for SXM666 can use it.

Acceptance Criteria:
- SXM666CL reads the user profile and calls SGM580 with program 'SXM666', group 'SCH',
  minimum level 1; unless 'OK' is returned the panel never opens (BR-001; V-01).
- If the user exits the panel with command key 'KA' (Return), the wrapper ends without
  submitting any job (BR-008).

---

## 9A. Embedded ERD (Business View)

> **Module:** Examiner Payment Details By Teacher / Summary (SXM666 panel; wrapper SXM666CL; batch chain SXM667JQ / SXM667)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** MENUCTL (panel); SXMEPRL3, TCMST, SXMTCH, TBLSTR, SFCSTR (batch report SXM667); printers SXM667RP, SXM667R2
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen header/footer text (panel and report) |
| Payment Detail Listing 3 | SXMEPRL3 | SCSRC | Period + fee id + teacher (inferred) | Examiner payment detail source for the report |
| Teacher Master | TCMST | SCSRC | Teacher number (inferred) | Examiner identity (report) |
| Exam Teacher Assignment | SXMTCH | SCSRC | Exam + teacher (inferred) | Examiner assignment per exam (report) |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | School names (report) |
| Store/Class String Table | SFCSTR | SCSRC | -- | String/table reference (report) |
| Examiner Payment Detail Report (main) | SXM667RP (printer) | -- | -- | Written by report SXM667 |
| Examiner Payment Detail Report (second) | SXM667R2 (printer) | -- | -- | Written by report SXM667 |

### 9A.2 Entity Definitions

#### 9A.2.1 System Control (MENUCTL)

Screen header/footer text. Read at program startup (chain key 1). Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header (SCRN1 row 1) |
| Screen Title | CTLSCR | Character 78 | Footer line |

#### 9A.2.2 Payment Detail Listing 3 (SXMEPRL3)

Examiner payment detail rows per exam period, keyed by fee id family (0 = YMS; values
< 100 select differently from values >= 100 in the report's filter). Distinct from the
SXMEPRL1/SXMEPRL2 listings used by the sibling report modules. File source not staged;
fields provable from SXM667.RPG usage only. Full record layout: Unable to determine
from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Period | (key field, inferred) | Numeric 6,0 | Key part (inferred) | Position read from the job's period parameter |
| Fee Id | (fee id field, inferred) | Numeric | -- | Report filter: QFID=0 matches rows with fee id = 0; QFID=100 matches rows with fee id < 100 |
| Teacher Number | (teacher field, inferred) | Numeric | -- | Examiner identity for the "By Teacher" grouping |
| Payment Amount | (amount field, inferred) | Numeric | -- | Unable to determine from source code |

#### 9A.2.3 Teacher Master (TCMST) and Exam Teacher Assignment (SXMTCH)

Examiner identity and assignment reference for the report's per-teacher detail lines.
File sources not staged; fields: Unable to determine from source code. Business names
tentative (derived from module purpose "Examiner Payment Details By Teacher").

#### 9A.2.4 School Master (TBLSTR) and Store/Class String Table (SFCSTR)

School names (JDA Store Table; TBLSTR layout Available as a staged reference copy in
_SUBPROGRAMS) and string/table references for the report. SFCSTR fields: Unable to
determine from source code.

#### 9A.2.5 Report Printer Files (SXM667RP, SXM667R2)

Spooled output of report program SXM667. Field-level report content beyond the staged
.PRTF record formats: Unable to determine from source code.

### 9A.3 Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Payment Detail Listing | Teacher Master | SXMEPRL3 -> TCMST | Many-to-one, read-only | Inferred | Detail rows name the examiner; the report resolves the teacher identity. |
| R-002 | Exam Teacher Assignment | Teacher Master | SXMTCH -> TCMST | Many-to-one, read-only | Inferred | Examiner assignments reference teacher identity. |
| R-003 | School Master | Examiner Payment Detail Report | TBLSTR -> SXM667RP/R2 | Reference lookup | Inferred | School names are resolved for report headings/lines. |
| R-004 | Panel request | Examiner Payment Detail Report | (SXM666 -> SXM667JQ -> SXM667) | Control flow | Confirmed | Period + family option (fee id 0/100/999) become the batch job's parameters. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Distinct detail file | This module reads SXMEPRL3 -- not SXMEPRL1 (fee modules) or SXMEPRL2 (other report modules). |
| Family option map | Option 1 -> fee id 0, option 2 -> 100, option 3 -> 999 (SXM667JQ). |
| Fee-id filter semantics | QFID=0 matches record fee id = 0; QFID=100 matches record fee id < 100; fee id 999 ("Both") takes both passes. |
| Double print-data pass | SXM667's main routine runs its print-data routine twice (pad area 'Y' then 'N'). |
| Real authorisation gate | Only module in the batch with a wrapper CLP doing an SGM580 check before the panel opens. |
| Deferred-run semantics | Scheduled submission relies on SCDDATE/SCDTIME; job failure at the scheduled moment would not be visible on the panel. |
| Post-report call | SXM667JQ calls SXM688CL after SXM667 -- Not found in staging. |

### 9A.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    PAYMENT_DETAIL_LISTING {
        numeric ExamPeriod
        numeric FeeId
        numeric TeacherNumber
        numeric PaymentAmount
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string TeacherName
    }
    EXAM_TEACHER_ASSIGNMENT {
        numeric ExamNumber
        numeric TeacherNumber
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
    }
    EXAMINER_PAYMENT_DETAIL_REPORT {
        string ReportLines
    }
    PAYMENT_DETAIL_LISTING }o--|| TEACHER_MASTER : "detail rows name the examiner"
    EXAM_TEACHER_ASSIGNMENT }o--|| TEACHER_MASTER : "assigns examiner"
    PAYMENT_DETAIL_LISTING ||--o{ EXAMINER_PAYMENT_DETAIL_REPORT : "family-filtered detail drives report"
    SCHOOL_MASTER ||--o{ EXAMINER_PAYMENT_DETAIL_REPORT : "school names on report"
```

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SXMEPRL3, TCMST, SXMTCH, SFCSTR layouts absent; keys/fields inferred from RPG usage. | Migration risk -- recover from the live system |
| SXM688CL Not found | Called by SXM667JQ with the period and option; no source staged. | Cannot document its data relationships or failures |
| Report interior | SXM667.RPG reviewed at header/file-spec/call level only. | Report layout fidelity requires live spool comparison |
| No database-level referential integrity | R-001..R-003 are application-enforced. | Data integrity risk |

---

## 10. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | User profile | SGM580 must return 'OK' for SXM666, group SCH, level 1 | Wrapper exits; panel never opens |
| V-02 | Exam Period | Must not be blank | Error 06, restart |
| V-03 | Exam Period | SGM525 format validation | Validator/panel error text, restart |
| V-04 | Exam Period | DAT506 year-range validation | Validator's own error text, restart |
| V-05 | Print For option | Must not be blank | Error 07, restart |
| V-06 | Print For option | Must be 1, 2 or 3 | Error 08, restart |
| V-07 | Run at Date | Not earlier than current date (when given) | Error 03, restart |
| V-08 | Run at Time | Required when Run at Date is given | Error 04, restart |
| V-09 | Run at Time | Valid hh:mm:ss clock time | Error 05, restart |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| Exam period | Input value | Selects the reporting period (YYYYMM) |
| Family option | Input value | 1 = YMS, 2 = Satellite, 3 = Both |
| Run-at schedule | Input value | Optional deferred-run date (dd/mm/yyyy) + time (hh:mm:ss) |
| Report job | Batch job | SXM667JQ job carrying period + option, immediately or scheduled |
| Examiner payment detail report | Spool file | SXM667RP / SXM667R2 output of SXM667 |

---

## 12. Database Analysis

### 12.1 System Control (MENUCTL)
Chained key 1 at startup. No writes.

### 12.2 Payment Detail Listing 3 (SXMEPRL3)
Read positioned at the period by report SXM667; family filter per section 9A.2.2. No
writes.

### 12.3 Teacher / Assignment / School reference files (TCMST, SXMTCH, TBLSTR, SFCSTR)
Read-only reference sources for SXM667. Layouts: Unable to determine from source code
(file definitions not staged; TBLSTR reference layout staged). Printers SXM667RP /
SXM667R2 are the only write targets (spool).

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See the mermaid block in section 9A.5 (same figure).

---

## 13. Data Flow

Screen inputs (period, option, optional schedule) -> SXM666CL submit parameters ->
SBMJOB SXM667JQ (optionally scheduled) -> SXM667JQ fee-id map -> SXM667 -> SXMEPRL3
positioned read + teacher/assignment/school references -> spool SXM667RP / SXM667R2;
then SXM667JQ -> SXM688CL (period + option; behaviour Not found).

---

## 14. User Interface Analysis

### 14.1 SXM666 -- Main screen
Fields: Exam Period (yyyymm), Print For option (1=YMS, 2=Satellite, 3=Both), Run at
Date (dd/mm/yyyy), Run at Time (hh:mm:ss). Command line Cmd01 (Return -> 'KA') and
Cmd07 (Accept -> validations then 'KG'). System date/time and MENUCTL header text
displayed. Error line shows ERR-table text (errors 03-08).

---

## 15. Reports

| Report | Printer file | Produced by | Content |
|---|---|---|---|
| Examiner payment detail report (main) | SXM667RP | SXM667 (batch job SXM667JQ) | Examiner Payment Details By Teacher, family-filtered (YMS / Satellite / Both). Line-level layout beyond the staged PRTF: Unable to determine from source code. |
| Second report | SXM667R2 | SXM667 (batch job SXM667JQ) | Secondary report; content: Unable to determine from source code beyond the PRTF record format. |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Mode | Purpose | Availability |
|---|---|---|---|---|
| SXM666CL | SGM580 | CALL | Authorisation check (group SCH, level 1) | Available (CTLSRC) |
| SXM666CL | SXM666 | CALL | Open the panel | Available (staged, same folder) |
| SXM666CL | MENU16 | CALL | Run queue for reference 8228 | Available (CTLSRC) |
| SXM666CL | SXM667JQ | SBMJOB | Batch submit job (optionally scheduled) | Available (staged, same folder) |
| SXM666CL | MSGJOBQ | CALL | Job-queue notification for SXM667JQ | Available (CTLSRC) |
| SXM666 | DATE10 / DAT507 | CALL | System date | Available (CTLSRC) |
| SXM666 | SGM525 / DAT506 | CALL | Period validation | Available (staged _SUBPROGRAMS) |
| SXM667JQ | SXM667 | CALL | Examiner payment detail report | Available (staged, same folder) |
| SXM667JQ | SXM688CL | CALL | Post-report call (period + option) | **Not found** |
| SXM667 | DAT508 / DAT507 | CALL | Date display/conversion | Available (staged _SUBPROGRAMS) |
| SXM667 | ARR004 | CALL | Array utility | Available (staged _SUBPROGRAMS) |

### 16.2 Display Files

| File | Used by | Formats |
|---|---|---|
| SXM666FM | SXM666 | Main control screen |

---

## 17. Error Handling

Panel errors are on-screen messages via the ERR table (errors 03-08) on the error line;
SGM525/DAT506 supply their own text. The wrapper has no error trapping: if MENU16 or
the SBMJOB fails, the failure surfaces in the job log only (Unable to determine from
source code for specific handling -- none coded). MSGJOBQ is called unconditionally
after a non-'KA' return.

---

## 18. Security

Real authorisation gate: SXM666CL performs RTVUSRPRF + SGM580 (program 'SXM666', group
'SCH', minimum level 1) and exits unless 'OK'. The batch job inherits the submitting
profile; SXM667JQ and SXM667 perform no further authority checks.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENUPGM[Menu / calling program] --> CLP[SXM666CL wrapper CLP]
    CLP --> SGM580[SGM580 authorisation]
    CLP --> RPG[SXM666 panel]
    CLP --> M16[MENU16]
    CLP --> JQ[SXM667JQ batch submit job]
    CLP --> MSG[MSGJOBQ]
    RPG --> DATE10[DATE10]
    RPG --> DAT507[DAT507]
    RPG --> SGM525[SGM525]
    RPG --> DAT506[DAT506]
    JQ --> RPT[SXM667 report program]
    JQ --> X688[SXM688CL - Not found]
    RPT --> DAT508[DAT508]
    RPT --> DAT507b[DAT507]
    RPT --> ARR[ARR004]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (not staged) | Entry point |
| 1 | SXM666CL | Wrapper CLP -- authorisation + submit (companion, Available, staged in the same folder) |
| 2 | SXM666 | Panel (primary) |
| 2 | SXM667JQ | Batch submit job (companion, Available, staged in the same folder) |
| 3 | SXM667 | Report program (companion, Available, staged in the same folder) |
| 3 | SXM688CL | Post-report call -- **Not found** |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    DSPF[SXM666FM display file] --> RPG[SXM666 panel]
    CLP[SXM666CL wrapper] --> RPG
    CLP --> SGM580[SGM580]
    CLP --> JQ[SXM667JQ]
    CLP --> MSG[MSGJOBQ]
    JQ --> RPT[SXM667]
    JQ --> X688[SXM688CL Not found]
    RPT --> EPRL3[(SXMEPRL3)]
    RPT --> TCMST[(TCMST)]
    RPT --> MTCH[(SXMTCH)]
    RPT --> STR[(TBLSTR SFCSTR)]
    RPT --> PRTF1[(SXM667RP printer)]
    RPT --> PRTF2[(SXM667R2 printer)]
```

---

## 21. Logical Architecture

Presentation (DSPF) / control (SXM666) / integration (SXM666CL, SXM667JQ) / reporting
(SXM667, SXM688CL) / shared services (SGM580, MENU16, MSGJOBQ, date utilities, ARR004)
/ data (read-only files, spool printers). The only batch module with an interactive
authorisation gate and deferred-run scheduling.

---

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | 5.2 (also BR wiki section 5) |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | 9A.5 / 12.4 |

---

## 23. Technical Observations

### 23.1 Code Complexity
SXM666.RPG is ~292 lines with five distinct validation errors -- the most heavily
validated panel in this batch. SXM666CL.CLP (~75 lines) and SXM667JQ.CLP carry the
submission and option mapping.

### 23.2 Notable Patterns
- Only module in the batch with a real authorisation wrapper (SGM580, group SCH,
  level 1).
- Deferred-run support via SCDDATE/SCDTIME in SBMJOB.
- Fee-id family map 0/100/999 mirrors the SXM679 satellite panel's 999 constant.
- MSGJOBQ notification after submit (the SXM653/SXM655/SXM652 panels have none).
- Distinct detail file SXMEPRL3 (siblings use SXMEPRL1/SXMEPRL2).

### 23.3 Missing Documentation
- SXMEPRL3/TCMST/SXMTCH/SFCSTR file definitions are not staged; keys inferred.
- SXM667's full report formatting is documented only at the level provable from the
  staged source.

### 23.4 Missing Sources and Header Anomalies
- SXM688CL: called by SXM667JQ (CALL PGM(SXM688CL) PARM(&YYMMC &OPT)); source Not
  found in any staged library -- listed in Known Gaps of every S485 document.
- Header typo: SXM666.RPG's program header block reads "PROGRAM NAME : SPM666"
  (probable typo for SXM666); modification history line "130916 Add Examiner Payment
  Summary By Sch". Recorded here as a source anomaly, not corrected.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| MENUCTL | Available (CTLSRC) |
| SXMEPRL3 | Not found (layout); accessed by SXM667 |
| TCMST | Not found (layout); accessed by SXM667 |
| SXMTCH | Not found (layout); accessed by SXM667 |
| TBLSTR | Available (staged reference copy _SUBPROGRAMS\TBLSTR.pf) |
| SFCSTR | Not found (layout); accessed by SXM667 |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM666 | Available (staged, primary) |
| SXM666CL | Available (staged, same folder -- wrapper) |
| SXM667JQ | Available (staged, same folder -- batch submit job) |
| SXM667 | Available (staged, same folder -- report) |
| SXM688CL | **Not found** (called by SXM667JQ; no source staged) |
| SGM580 | Available (CTLSRC) |
| MENU16 | Available (CTLSRC) |
| MSGJOBQ | Available (CTLSRC) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (staged _SUBPROGRAMS) |
| DAT506 | Available (staged _SUBPROGRAMS) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| ARR004 | Available (staged _SUBPROGRAMS) |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM666FM | Available (staged, primary) |

### A.4 Printer Files

| File | Mark |
|---|---|
| SXM667RP | Available (staged, same folder -- companion) |
| SXM667R2 | Available (staged, same folder -- companion) |

### A.5 Summary

Primary program (SXM666.RPG + SXM666FM.DSPF) plus companion chain (SXM666CL.CLP,
SXM667JQ.CLP, SXM667.RPG, SXM667RP.PRTF, SXM667R2.PRTF), all Available (staged in the
same folder). Shared utilities Available (CTLSRC / _SUBPROGRAMS). One called program
-- SXM688CL -- is **Not found**. Transactional/master file .pf definitions Not found
in staging (behaviour documented from RPG usage only).

---

## Appendix B: Source Code Listing

| File | Lines (approx) | Staged Path |
|---|---|---|
| SXM666.RPG | 292 | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM666.RPG |
| SXM666FM.DSPF | -- | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM666FM.DSPF |
| SXM666CL.CLP | 75 | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM666CL.CLP |
| SXM667JQ.CLP | -- | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM667JQ.CLP |
| SXM667.RPG | -- | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM667.RPG |
| SXM667RP.PRTF / SXM667R2.PRTF | -- | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\ |

Full text of every member is in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source (S485 batch instructions) |
| 2.0 | December 2026 | Business View v2 formatting; ERD embedded in section 9A |

---

## Appendix D: Program Call Matrix

### SXM666CL.CLP (wrapper)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Authorisation (program 'SXM666', group SCH, MINLVL 1) | BIBASSRC/CTLSRC -- Available |
| SXM666 | Open the panel | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM666.RPG -- Available |
| MENU16 | Run queue for reference 8228 | BIBASSRC/CTLSRC -- Available |
| SXM667JQ (SBMJOB) | Batch submit job, optionally scheduled | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM667JQ.CLP -- Available |
| MSGJOBQ | Job-queue notification | BIBASSRC/CTLSRC -- Available |

### SXM666.RPG (panel)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date | BIBASSRC/CTLSRC -- Available |
| DAT507 | Date conversion | BIBASSRC/CTLSRC -- Available |
| SGM525 | Date validation | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg -- Available |
| DAT506 | Year-range check | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg -- Available |

### SXM667JQ.CLP (batch submit job)

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM667 | Examiner payment detail report (period + fee id 0/100/999) | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\SXM667.RPG -- Available |
| SXM688CL | Post-report call (period + option) | **Not found** -- no source staged |

### SXM667.RPG (report)

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 / DAT507 | Date display/conversion | 01_SOURCE_FILE\_SUBPROGRAMS -- Available |
| ARR004 | Array utility | 01_SOURCE_FILE\_SUBPROGRAMS\ARR004.rpg -- Available |

---

*End of SXM666 Complete Functional Specification -- Business View v2.0, module S485.*
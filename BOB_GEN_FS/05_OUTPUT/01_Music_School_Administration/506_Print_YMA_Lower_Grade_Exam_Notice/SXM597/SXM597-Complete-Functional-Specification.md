# SXM597 -- Print YMA Lower Grade Exam Notice
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. Interfaces and Dependencies
15. Reports and Outputs
16. Security and Authorisation
17. Error Handling
18. Modification History
19. Call Hierarchy
20. Component Graph
21. Technical Observations
22. Appendix A -- Dependency Availability

---

## 1. Executive Summary

The Print YMA Lower Grade Exam Notice module (S506) allows examination staff to
select a Lower Grade Yamaha Music Academy examination by period and exam code,
review the scheduled examination lines and candidate counts, and print exam
notices either individually (one line at a time) or in batch (all selected
lines). Access is controlled by the central authorisation program SGM580.

The module is a screen-and-delegate design: SXM597 performs all selection and
validation, then delegates the actual printing to SXM542 (individual) or the
batch controller SXM596CL. No master data is updated by this module.

---

## 2. Program Overview

| Item | Value |
|---|---|
| Controller | SXM597CL (CL) |
| Program | SXM597 (OPM RPG) |
| Display file | SXM597FM (subfile screens SCRN1 / SCRN2 / SCRN3) |
| Input files | SXMSDHL2, SXMSDD, SGMEXML1, SXMECA, TBLSTR, MENUCTL (all read) |
| Output files | none (printing delegated) |
| Called programs | SGM580, SXM505, SXM542, SXM596CL, SGM525, DAT506, DAT507, DATE10, TBLSTR, MENUCTL |
| Screen commands | Cmd 01 Return, Cmd 02 Srch Exam, Cmd 06 Select All, Cmd 07 Accept |

---

## 3. Functional Specification

### 3.1 Screen fields (SXM597FM)

| Field | Input / Output | Notes |
|---|---|---|
| Date / Time | O | system date and time header |
| Exam Period (YYYYMM) | I/O | examination period to list |
| Exam Code | I/O | exam code to list / validate |
| Subfile | O | examination lines with candidate counts; selection column |
| Selection column | I | 'X' = select for batch, 'I' = view detail / print individual |
| Reporting time | I | minutes, 1 to 60 |

### 3.2 Commands

| Cmd | Function | Behaviour |
|---|---|---|
| 01 | Return | leave the screen, no action |
| 02 | Srch Exam | call exam search SXM505 to find exam codes |
| 06 | Select All | mark all subfile lines 'X' |
| 07 | Accept | validate and run individual / batch printing |

---

## 4. Logical Application Structure

1. **Authorisation block (CLP):** RTVUSRPRF, CALL SGM580, cancel-code gate.
2. **Period and date helpers:** DATE10, DAT507, DAT506, SGM525 -- date
   conversion and exam-period validity.
3. **Exam lookup:** SXM505 call for interactive exam search.
4. **Subfile build:** keyed read of SXMSDHL2 (status 'S', period match) with a
   candidate count from SXMSDD (detail status 'S').
5. **Validation block:** ERR1 to ERR10 checks (Section 10).
6. **Individual print:** CALL SXM542 with option '1' and exam type.
7. **Batch print:** CALL SXM596CL with choice '3' (base 101) or '2'
   (base 100 / 102 / 103).

---

## 5. Process Flow

### 5.1 Narrative

The controller retrieves the user profile and calls SGM580. If the cancel code
is not 'OK' the program ends. Otherwise SXM597 displays the screen. The user
enters the exam period and exam code (or uses Cmd 02 to search), the subfile is
populated with scheduled lines and candidate counts, and lines are marked 'X'
(batch) or 'I' (individual). On Cmd 07 the entered data is validated. Valid
input routes to individual printing (SXM542) for 'I' lines and to batch
printing (SXM596CL) for 'X' lines, with the choice code derived from the exam
base number.

### 5.2 Process flow diagram (mermaid source)

```mermaid
flowchart TD
    A[Start SXM597CL] --> B[Read user profile RTVUSRPRF]
    B --> C[Call SGM580 with SCH and SXM597]
    C --> D{Cancel code is OK}
    D -- no --> E[End - return to menu]
    D -- yes --> F[Display SXM597FM screen]
    F --> G[Enter exam period and exam code]
    G --> H[Cmd 02 Srch Exam via SXM505]
    H --> F
    F --> I[Build subfile from SXMSDHL2 where status is S]
    I --> J[Count candidates from SXMSDD where detail status is S]
    J --> K[Mark lines X for batch or I for individual]
    K --> L[Cmd 07 Accept]
    L --> M[Validate ERR1 to ERR10]
    M -- invalid --> F
    M -- valid I line --> N[Call SXM542 individual notice option 1]
    M -- valid X lines --> O{Exam base number}
    O -- 101 --> P[Call SXM596CL choice 3]
    O -- 100 102 103 --> Q[Call SXM596CL choice 2]
    O -- other --> F
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Authorised? | SGM580 cancel code = 'OK' | continue, else end |
| Exam code valid? | present + exists in SGMEXML1 + passes SXMECA check | else ERR1 / ERR2 / ERR8 |
| Category allowed? | category in {LG, LP, AT} | else ERR7 |
| Period valid? | present + format + SGM525 / DAT506 validity | else ERR3 / ERR4 |
| Reporting time valid? | 1 to 60 minutes | else ERR9 / ERR10 |
| Print route | line marked 'I' or 'X' | individual vs batch |
| Batch choice | base number 101 vs 100 / 102 / 103 | choice '3' vs '2'; other base numbers start no batch job |

---

## 7. State Transitions

No data-state transitions occur in this module. The only state change is the
user session state (unauthenticated to authenticated) established by the
SGM580 check in the controller.

---

## 8. Business Rules

Full business rule set (identical to the Business Rules Wiki for this module).

### 8.1 Access and Authorisation

| ID | Rule |
|---|---|
| AU-1 | Before the screen is displayed, SXM597CL retrieves the user profile (RTVUSRPRF) and calls SGM580 with environment 'SCH', the user, menu authority, program name 'SXM597', school number and special level. |
| AU-2 | If the cancel code from SGM580 is not 'OK', the controller ends the program immediately and the user is returned to the calling menu. |
| AU-3 | The program name passed to SGM580 is 'SXM597', so authorisation is maintained per program. |

### 8.2 Exam Selection and Subfile Display

| ID | Rule |
|---|---|
| SF-1 | The subfile lists SXMSDHL2 schedule lines with schedule status 'S' whose period matches the entered examination period. |
| SF-2 | The candidate count per line is derived from SXMSDD detail records with detail status 'S'. |
| SF-3 | Cmd 02 calls SXM505 exam search. |
| SF-4 | Cmd 06 marks all subfile lines selected. |
| SF-5 | Lines are marked 'X' for batch or 'I' for individual printing. |

### 8.3 Input Validation

| ID | Error | Rule |
|---|---|---|
| V-1 | ERR1 | Exam code required. |
| V-2 | ERR2 | Exam code must exist (SGMEXML1). |
| V-3 | ERR3 | Exam period (YYYYMM) present and valid format. |
| V-4 | ERR4 | Exam period valid per SGM525 / DAT506. |
| V-5 | ERR7 | Exam category must be one of 'LG', 'LP', 'AT'; other categories refused. Code-letter meanings not defined in staged source. |
| V-6 | ERR8 | Second exam code validity check against SXMECA; exact boundary vs ERR2 unable to determine from source code. |
| V-7 | ERR9 | Reporting time required. |
| V-8 | ERR10 | Reporting time must be 1 to 60 minutes. |

### 8.4 Individual Printing

| ID | Rule |
|---|---|
| IV-1 | An 'I' line calls SXM542 with option '1' and the exam type of the selected exam. |
| IV-2 | Notice layout is inside SXM542, not staged: unable to determine from source code. |

### 8.5 Batch Printing

| ID | Rule |
|---|---|
| BT-1 | Selected 'X' lines plus Cmd 07 call batch controller SXM596CL, which submits the batch job. |
| BT-2 | Choice code: base number 101 (Lower Grade) passes '3'; base 100 / 102 / 103 passes '2'; any other base number starts no batch job. Base-number meanings not defined in staged source. |
| BT-3 | Batch job behaviour is inside SXM596CL, not staged: unable to determine from source code. |

### 8.6 Reporting Time

| ID | Rule |
|---|---|
| RT-1 | Reporting time in minutes is mandatory, 1 to 60, and is passed to the printing process; downstream use inside SXM542 / SXM596CL. |

---

## 9. User Stories

Full user story set (identical to the User Stories document for this module).

### Theme A -- Access and Authorisation

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S506-01 | As examination staff I want to be checked for authorisation before I can open the module, so that only authorised users can print exam notices. | High | AU-1, AU-2 |
| US-S506-02 | As examination staff I want the authorisation check to use my own user and school, so that authority is applied per user, per program and per school. | High | AU-1, AU-3 |

### Theme B -- Selecting the Examination

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S506-03 | As examination staff I want to search for available exam codes, so that I do not have to type codes from memory. | Medium | SF-3 |
| US-S506-04 | As examination staff I want the system to reject an invalid exam code, so that notices are never produced for a non-existent exam. | High | V-1, V-2 |
| US-S506-05 | As examination staff I want the system to reject exams that are not Lower Grade exams, so that this screen cannot be misused for other exam families. | High | V-5 |
| US-S506-06 | As examination staff I want the examination period to be validated, so that notices cannot be produced for a non-existent period. | High | V-3, V-4 |

### Theme C -- Reviewing and Selecting Examination Lines

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S506-07 | As examination staff I want to see the scheduled examination lines for the period with candidate counts, so that I can verify the scope before printing. | High | SF-1, SF-2 |
| US-S506-08 | As examination staff I want to select every line at once, so that I do not have to mark each line by hand for a full run. | Medium | SF-4 |
| US-S506-09 | As examination staff I want to mark individual lines for selection, so that I can print a subset only. | High | SF-5 |

### Theme D -- Printing Individual Notices

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S506-10 | As examination staff I want to print the notice for a single examination line, so that I can issue a replacement or single notice. | High | IV-1 |
| US-S506-11 | As examination staff I want the individual notice to carry the correct exam type, so that the right notice version is produced. | Medium | IV-1, IV-2 |

### Theme E -- Printing Batch Notices

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S506-12 | As examination staff I want to submit all selected lines as a batch print, so that a full notice run can be produced in one operation. | High | BT-1 |
| US-S506-13 | As examination staff I want the batch job to receive the right notice variant for the exam, so that Lower Grade notices use the correct layout path. | High | BT-2 |
| US-S506-14 | As examination staff I want to set the reporting time in minutes before printing, so that the print run uses the required reporting window. | High | RT-1, V-7, V-8 |
| US-S506-15 | As examination staff I want to return to the menu without printing, so that I can abandon the operation safely. | Medium | -- |

---

## 9A. Embedded ERD (Business View)

Full ERD content (identical to the ERD document for this module).

**Entities:** Exam Schedule Line (SXMSDHL2), Schedule Detail (SXMSDD), Exam
Code (SGMEXML1), Exam Code Detail (SXMECA), Table String (TBLSTR), Menu
Control (MENUCTL).

### 9A.1 ERD diagram (mermaid source)

```mermaid
erDiagram
    EXAM_CODE ||--o{ EXAM_CODE_DETAIL : "carries detail"
    EXAM_CODE ||--o{ EXAM_SCHEDULE_LINE : "scheduled in period"
    EXAM_SCHEDULE_LINE ||--o{ SCHEDULE_DETAIL : "breaks down into"
```

### 9A.2 Entity attributes (as evidenced in staged source)

| Entity | Evidence-backed attributes |
|---|---|
| Exam Schedule Line | key fields for exam code / period; SXSSTS schedule status ('S' = scheduled) |
| Schedule Detail | key fields joining to schedule line; SXDSTS detail status ('S' = active candidate, counted) |
| Exam Code | key exam code (validated, ERR2) |
| Exam Code Detail | key exam code; exam category (must be LG / LP / AT, ERR7); base number (101 vs 100 / 102 / 103 drives batch choice) |

### 9A.3 Relationships

1. Exam Code 1..n Exam Code Detail -- detail carries category and base number.
2. Exam Code 1..n Exam Schedule Line -- an exam is scheduled as lines per period; only status 'S' lines are listed.
3. Exam Schedule Line 1..n Schedule Detail -- candidate-level detail; live count of status 'S' records forms the candidate count.

### 9A.4 Gaps

Physical key fields not evidenced in staged RPG; SXM542 / SXM596CL not staged
(notice layout and batch behaviour: unable to determine from source code);
category codes and base-number meanings not defined in staged source.

---

## 10. Validation Rules

| Code | Field | Rule | Action on failure |
|---|---|---|---|
| ERR1 | Exam Code | required | on-screen error, stay on screen |
| ERR2 | Exam Code | must exist in SGMEXML1 | on-screen error |
| ERR3 | Exam Period | required, YYYYMM format | on-screen error |
| ERR4 | Exam Period | must pass SGM525 / DAT506 validity | on-screen error |
| ERR7 | Exam Category | must be LG, LP or AT | on-screen error |
| ERR8 | Exam Code | SXMECA validity check | on-screen error |
| ERR9 | Reporting Time | required | on-screen error |
| ERR10 | Reporting Time | 1 to 60 minutes | on-screen error |

Exact message texts are displayed by the display file and are not reproduced
here (not preserved in staged RPG text).

---

## 11. Business Objects

| Object | Description |
|---|---|
| Examination Period | YYYYMM period of the YMA examination cycle |
| Exam Code | identifier of a specific examination |
| Exam Category | family of the exam; this screen accepts LG / LP / AT only |
| Base Number | numeric class of the exam driving the batch choice code |
| Schedule Line | one scheduled session of an exam in a period (status SXSSTS) |
| Schedule Detail | candidate-level record under a schedule line (status SXDSTS) |
| Candidate Count | live count of active detail records per line |
| Reporting Time | window in minutes, 1 to 60, passed to the print process |

---

## 12. Database Analysis

| File | Access | Use |
|---|---|---|
| SXMSDHL2 | IF E K (read, keyed) | subfile source of scheduled lines |
| SXMSDD | IF E K (read, keyed) | candidate count |
| SGMEXML1 | IF E K (read, keyed) | exam code validation |
| SXMECA | IF E K (read, keyed) | category / base number / second validity check |
| TBLSTR | IF E K (read, keyed) | reference-table lookups |
| MENUCTL | IF E (read, update-capable) | user session control record |

No file is opened for output by SXM597.

---

## 13. Data Flow

User input (period, exam code, line selections, reporting time) -> validation ->
either SXM542 (individual) or SXM596CL (batch) carrying the exam code, period,
selected lines, exam type and reporting time. Screen output only; no data is
persisted by this module.

---

## 14. Interfaces and Dependencies

| Dependency | Kind | Availability |
|---|---|---|
| SGM580 | authorisation call | Available |
| SXM505 | exam search program | Not found |
| SXM542 | individual notice program | Not found |
| SXM596CL | batch print controller | Not found |
| SGM525 | period validity | Available |
| DAT506 | period check | Available |
| DAT507 | date format | Available |
| DATE10 | date | Available |
| TBLSTR | reference lookup | Available |
| MENUCTL | session control | Available |

---

## 15. Reports and Outputs

- Individual exam notice -- produced by SXM542 (not staged: layout unable to
  determine from source code).
- Batch exam notice run -- produced by the job submitted by SXM596CL (not
  staged: layout and spool routing unable to determine from source code).
- Screen subfile -- the only output produced directly by SXM597.

---

## 16. Security and Authorisation

Standard S500-series pattern: RTVUSRPRF in the CLP, SGM580 call with
environment 'SCH', program name 'SXM597', user, menu authority, school number
and special level; hard stop unless cancel code 'OK'. No further in-program
security checks are evident in the staged source.

---

## 17. Error Handling

All errors are input-validation errors raised on Cmd 07 Accept and displayed on
the screen (Section 10). There is no file-level error handling visible in the
staged source; no log or audit write is performed by this module.

---

## 18. Modification History

No change-log entries beyond the staged source headers were recorded in this
documentation pass. See SXM597.RPG / SXM597CL headers for original author and
compile history.

---

## 19. Call Hierarchy (mermaid source)

```mermaid
flowchart TD
    SXM597CL[SXM597CL controller] --> SGM580[SGM580 authorisation]
    SXM597CL --> SXM597[SXM597 screen program]
    SXM597 --> SXM505[SXM505 exam search]
    SXM597 --> SXM542[SXM542 individual notice]
    SXM597 --> SXM596CL[SXM596CL batch controller]
    SXM597 --> SGM525[SGM525 period validity]
    SXM597 --> DAT506[DAT506 period check]
    SXM597 --> DAT507[DAT507 date format]
    SXM597 --> DATE10[DATE10 date]
    SXM597 --> TBLSTR[TBLSTR lookup]
    SXM597 --> MENUCTL[MENUCTL control record]
```

---

## 20. Component Graph (mermaid source)

```mermaid
flowchart TD
    subgraph Screen Layer
        SXM597FM[SXM597FM display file]
        SXM597[SXM597 RPG]
    end
    subgraph Data Layer
        SXMSDHL2[SXMSDHL2 schedule lines]
        SXMSDD[SXMSDD schedule detail]
        SGMEXML1[SGMEXML1 exam code]
        SXMECA[SXMECA exam code detail]
        TBLSTR[TBLSTR reference]
        MENUCTL[MENUCTL control]
    end
    subgraph Downstream
        SXM542[SXM542 individual]
        SXM596CL[SXM596CL batch]
        SXM505[SXM505 search]
    end
    SXM597FM -- bound to --> SXM597
    SXM597 -- reads --> SXMSDHL2
    SXM597 -- reads --> SXMSDD
    SXM597 -- reads --> SGMEXML1
    SXM597 -- reads --> SXMECA
    SXM597 -- reads --> TBLSTR
    SXM597 -- reads --> MENUCTL
    SXM597 -- calls --> SXM542
    SXM597 -- calls --> SXM596CL
    SXM597 -- calls --> SXM505
```

---

## 21. Technical Observations

- No commented-out code requiring record was identified in SXM597.RPG during
  this trace pass.
- SXM597FM uses three subfile screens (SCRN1 / SCRN2 / SCRN3) and ROLLUP /
  ROLLDOWN navigation.
- The screen footer confirms: Cmd 01 Return, Cmd 02 Srch Exam, Cmd 06 Select
  All, Cmd 07 Accept, selection with 'X', 'I' for view detail / individual
  print.

---

## 22. Appendix A -- Dependency Availability

| Dependency | Availability |
|---|---|
| SGM580 | Available |
| SGM525 | Available |
| DAT506 | Available |
| DAT507 | Available |
| DATE10 | Available |
| TBLSTR | Available |
| MENUCTL | Available |
| SXM505 | Not found |
| SXM542 | Not found |
| SXM596CL | Not found |

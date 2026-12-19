# SXM595 -- Print YMA Higher Grade Exam Notice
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

The Print YMA Higher Grade Exam Notice module (S507) allows examination staff
to select a Higher Grade Yamaha Music Academy examination by period and exam
code, review the scheduled examination lines and candidate counts, and print
exam notices individually (SXM542), in batch (SXM596CL), by candidate
(SXM592) or by school (SXM593). Access is controlled by the central
authorisation program SGM580.

This is the Higher Grade counterpart of S506 (SXM597). The main differences are
the exam category check (must be 'HG'), the exam type passed to the printing
programs (Practical 'P' / Written 'W'), and the two additional print routes
(by candidate and by school).

---

## 2. Program Overview

| Item | Value |
|---|---|
| Controller | SXM595CL (CL) |
| Program | SXM595 (OPM RPG) |
| Display file | SXM595FM (subfile screen) |
| Input files | SXMSDHL2, SXMSDD, SGMEXML1, SXMECA, TBLSTR, MENUCTL (all read) |
| Output files | none (printing delegated) |
| Called programs | SGM580, SXM505, SXM592, SXM593, SXM542, SXM596CL, SGM525, DAT506, DAT507, DATE10, TBLSTR, MENUCTL |
| Screen commands | Cmd 01 Return, Cmd 03 Srch Exam, Cmd 04 by candidate, Cmd 05 by school, Cmd 07 Accept |

---

## 3. Functional Specification

### 3.1 Screen fields (SXM595FM)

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
| 03 | Srch Exam | call exam search SXM505 to find exam codes |
| 04 | By candidate | call SXM592 to print by candidate number |
| 05 | By school | call SXM593 to print by school |
| 07 | Accept | validate and run individual / batch printing |

---

## 4. Logical Application Structure

1. **Authorisation block (CLP):** RTVUSRPRF, CALL SGM580, cancel-code gate.
2. **Period and date helpers:** DATE10, DAT507, DAT506, SGM525 -- date
   conversion and exam-period validity.
3. **Exam lookup:** SXM505 call for interactive exam search (Cmd 03).
4. **Subfile build:** keyed read of SXMSDHL2 (status 'S', period match) with a
   candidate count from SXMSDD (detail status 'S').
5. **Validation block:** ERR1 to ERR4, ERR9 / ERR10 (reporting time via the
   VALIDP subroutine) and ERR11 (category 'HG') checks (Section 10).
6. **Individual print:** CALL SXM542 with option '1', exam type ETYPE.
7. **Batch print:** CALL SXM596CL with exam type ETYPE.
8. **Alternative routes:** CALL SXM592 (Cmd 04, by candidate), CALL SXM593
   (Cmd 05, by school).

---

## 5. Process Flow

### 5.1 Narrative

The controller retrieves the user profile and calls SGM580. If the cancel code
is not 'OK' the program ends. Otherwise SXM595 displays the screen. The user
enters the exam period and exam code (or uses Cmd 03 to search), the subfile
is populated with scheduled lines and candidate counts, and lines are marked
'X' (batch) or 'I' (individual). Cmd 04 / Cmd 05 open the by-candidate and
by-school print programs directly. On Cmd 07 the entered data is validated,
including the category check (must be 'HG') and the reporting time check.
Valid input routes to SXM542 for 'I' lines and to SXM596CL for 'X' lines, each
receiving the exam type (Practical / Written).

### 5.2 Process flow diagram (mermaid source)

```mermaid
flowchart TD
    A[Start SXM595CL] --> B[Read user profile RTVUSRPRF]
    B --> C[Call SGM580 with SCH and SXM595]
    C --> D{Cancel code is OK}
    D -- no --> E[End - return to menu]
    D -- yes --> F[Display SXM595FM screen]
    F --> G[Enter exam period and exam code]
    G --> H[Cmd 03 Srch Exam via SXM505]
    H --> F
    F --> I[Build subfile from SXMSDHL2 where status is S]
    I --> J[Count candidates from SXMSDD where detail status is S]
    J --> K[Mark lines X for batch or I for individual]
    K --> L[Cmd 07 Accept]
    L --> M[Validate ERR1 to ERR4, ERR9 ERR10, ERR11]
    M -- invalid --> F
    M -- valid I line --> N[Call SXM542 option 1 with exam type P or W]
    M -- valid X lines --> O[Call SXM596CL with exam type P or W]
    F --> P[Cmd 04 Call SXM592 print by candidate]
    F --> Q[Cmd 05 Call SXM593 print by school]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Authorised? | SGM580 cancel code = 'OK' | continue, else end |
| Exam code valid? | present + exists in SGMEXML1 | else ERR1 / ERR2 |
| Category allowed? | category = 'HG' | else ERR11 |
| Period valid? | present + format + SGM525 / DAT506 validity | else ERR3 / ERR4 |
| Reporting time valid? | VALIDP: present and 1 to 60 minutes | else ERR9 / ERR10 |
| Exam type | exam is Practical or Written | ETYPE 'P' or 'W' passed to printers |
| Print route | Cmd 04 / Cmd 05 / 'I' line / 'X' lines | SXM592 / SXM593 / SXM542 / SXM596CL |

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
| AU-1 | Before the screen is displayed, SXM595CL retrieves the user profile (RTVUSRPRF) and calls SGM580 with environment 'SCH', the user, menu authority, program name 'SXM595', school number and special level. |
| AU-2 | If the cancel code from SGM580 is not 'OK', the controller ends the program immediately and the user is returned to the calling menu. |
| AU-3 | The program name passed to SGM580 is 'SXM595', so authorisation is maintained per program. |

### 8.2 Exam Selection and Subfile Display

| ID | Rule |
|---|---|
| SF-1 | The subfile lists SXMSDHL2 schedule lines with schedule status 'S' whose period matches the entered examination period. |
| SF-2 | The candidate count per line is derived from SXMSDD detail records with detail status 'S'. |
| SF-3 | Cmd 03 calls SXM505 exam search (note: Cmd 03 on this screen, Cmd 02 on the Lower Grade screen). |
| SF-4 | Lines are marked 'X' for batch or 'I' for individual printing. |
| SF-5 | Cmd 04 calls SXM592, the print-by-candidate program. |
| SF-6 | Cmd 05 calls SXM593, the print-by-school program. |

### 8.3 Input Validation

| ID | Error | Rule |
|---|---|---|
| V-1 | ERR1 | Exam code required. |
| V-2 | ERR2 | Exam code must exist (SGMEXML1). |
| V-3 | ERR3 | Exam period (YYYYMM) present and valid format. |
| V-4 | ERR4 | Exam period valid per SGM525 / DAT506. |
| V-5 | ERR11 | Exam category must be 'HG'; other categories refused. Code-letter meanings not defined in staged source. |
| V-6 | ERR9 / ERR10 | Reporting time validated by the VALIDP subroutine: present and 1 to 60 minutes. |

### 8.4 Individual Printing

| ID | Rule |
|---|---|
| IV-1 | An 'I' line calls SXM542 with option '1' and the exam type of the selected exam. |
| IV-2 | The exam type (ETYPE) is 'P' = Practical or 'W' = Written and is passed to the printing programs. |
| IV-3 | Notice layout is inside SXM542, not staged: unable to determine from source code. |

### 8.5 Batch Printing

| ID | Rule |
|---|---|
| BT-1 | Selected 'X' lines plus Cmd 07 call batch controller SXM596CL with the exam type; the controller submits the batch job. |
| BT-2 | Batch job behaviour is inside SXM596CL, not staged: unable to determine from source code. |

### 8.6 Candidate and School Printing

| ID | Rule |
|---|---|
| CS-1 | Cmd 04 opens SXM592 (print by candidate). Internal behaviour not staged: unable to determine from source code. |
| CS-2 | Cmd 05 opens SXM593 (print by school). Internal behaviour not staged: unable to determine from source code. |

---

## 9. User Stories

Full user story set (identical to the User Stories document for this module).

### Theme A -- Access and Authorisation

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S507-01 | As examination staff I want to be checked for authorisation before I can open the module, so that only authorised users can print exam notices. | High | AU-1, AU-2 |
| US-S507-02 | As examination staff I want the authorisation check to use my own user and school, so that authority is applied per user, per program and per school. | High | AU-1, AU-3 |

### Theme B -- Selecting the Examination

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S507-03 | As examination staff I want to search for available exam codes, so that I do not have to type codes from memory. | Medium | SF-3 |
| US-S507-04 | As examination staff I want the system to reject an invalid exam code, so that notices are never produced for a non-existent exam. | High | V-1, V-2 |
| US-S507-05 | As examination staff I want the system to reject exams that are not Higher Grade exams, so that this screen cannot be misused for other exam families. | High | V-5 |
| US-S507-06 | As examination staff I want the examination period to be validated, so that notices cannot be produced for a non-existent period. | High | V-3, V-4 |

### Theme C -- Reviewing and Selecting Examination Lines

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S507-07 | As examination staff I want to see the scheduled examination lines for the period with candidate counts, so that I can verify the scope before printing. | High | SF-1, SF-2 |
| US-S507-08 | As examination staff I want to mark individual lines for selection, so that I can print a subset only. | High | SF-4 |

### Theme D -- Printing Individual and Batch Notices

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S507-09 | As examination staff I want to print the notice for a single examination line, so that I can issue a replacement or single notice. | High | IV-1 |
| US-S507-10 | As examination staff I want the notice to reflect whether the exam is Practical or Written, so that the right notice version is produced. | High | IV-2 |
| US-S507-11 | As examination staff I want to submit all selected lines as a batch print, so that a full notice run can be produced in one operation. | High | BT-1 |
| US-S507-12 | As examination staff I want to set the reporting time in minutes before printing, so that the print run uses the required reporting window. | High | V-6 |
| US-S507-13 | As examination staff I want to return to the menu without printing, so that I can abandon the operation safely. | Medium | -- |

### Theme E -- Printing by Candidate or by School

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-S507-14 | As examination staff I want to print a notice for one specific candidate, so that I can issue a targeted replacement notice. | Medium | CS-1 |
| US-S507-15 | As examination staff I want to print notices for a whole school, so that a school-level run can be produced without selecting lines one by one. | Medium | CS-2 |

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
| Exam Code Detail | key exam code; exam category (must be 'HG', ERR11); exam type (ETYPE 'P' Practical / 'W' Written) |

### 9A.3 Relationships

1. Exam Code 1..n Exam Code Detail -- detail carries category and exam type.
2. Exam Code 1..n Exam Schedule Line -- an exam is scheduled as lines per period; only status 'S' lines are listed.
3. Exam Schedule Line 1..n Schedule Detail -- candidate-level detail; live count of status 'S' records forms the candidate count.

### 9A.4 Gaps

Physical key fields not evidenced in staged RPG; SXM542 / SXM596CL / SXM592 /
SXM593 not staged (print behaviour: unable to determine from source code);
category and type code meanings beyond documented values not defined in staged
source.

---

## 10. Validation Rules

| Code | Field | Rule | Action on failure |
|---|---|---|---|
| ERR1 | Exam Code | required | on-screen error, stay on screen |
| ERR2 | Exam Code | must exist in SGMEXML1 | on-screen error |
| ERR3 | Exam Period | required, YYYYMM format | on-screen error |
| ERR4 | Exam Period | must pass SGM525 / DAT506 validity | on-screen error |
| ERR9 / ERR10 | Reporting Time | VALIDP: present, 1 to 60 minutes | on-screen error |
| ERR11 | Exam Category | must be 'HG' | on-screen error |

Exact message texts are displayed by the display file and are not reproduced
here (not preserved in staged RPG text).

---

## 11. Business Objects

| Object | Description |
|---|---|
| Examination Period | YYYYMM period of the YMA examination cycle |
| Exam Code | identifier of a specific examination |
| Exam Category | family of the exam; this screen accepts 'HG' only |
| Exam Type | Practical ('P') or Written ('W') -- passed to the print programs |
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
| SXMECA | IF E K (read, keyed) | category / exam type |
| TBLSTR | IF E K (read, keyed) | reference-table lookups |
| MENUCTL | IF E (read, update-capable) | user session control record |

No file is opened for output by SXM595.

---

## 13. Data Flow

User input (period, exam code, line selections, reporting time) -> validation ->
SXM542 (individual) or SXM596CL (batch) carrying the exam code, period,
selected lines, exam type (P / W) and reporting time; Cmd 04 / Cmd 05 route to
SXM592 / SXM593 with the user's candidate or school selection. Screen output
only; no data is persisted by this module.

---

## 14. Interfaces and Dependencies

| Dependency | Kind | Availability |
|---|---|---|
| SGM580 | authorisation call | Available |
| SXM505 | exam search program | Not found |
| SXM592 | print by candidate | Not found |
| SXM593 | print by school | Not found |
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
  staged: unable to determine from source code).
- By-candidate notice -- produced by SXM592 (not staged).
- By-school notice run -- produced by SXM593 (not staged).
- Screen subfile -- the only output produced directly by SXM595.

---

## 16. Security and Authorisation

Standard S500-series pattern: RTVUSRPRF in the CLP, SGM580 call with
environment 'SCH', program name 'SXM595', user, menu authority, school number
and special level; hard stop unless cancel code 'OK'. No further in-program
security checks are evident in the staged source.

---

## 17. Error Handling

All errors are input-validation errors raised on Cmd 07 Accept and displayed on
the screen (Section 10). There is no file-level error handling visible in the
staged source; no log or audit write is performed by this module.

---

## 18. Modification History

- A commented-out second grade check (GRD2 line) exists in SXM595.RPG; the
  active control is the exam category check ERR11 (category 'HG'). Recorded
  per the modification policy; the commented line is not active logic.
- No further change-log entries beyond the staged source headers were recorded
  in this documentation pass.

---

## 19. Call Hierarchy (mermaid source)

```mermaid
flowchart TD
    SXM595CL[SXM595CL controller] --> SGM580[SGM580 authorisation]
    SXM595CL --> SXM595[SXM595 screen program]
    SXM595 --> SXM505[SXM505 exam search]
    SXM595 --> SXM592[SXM592 print by candidate]
    SXM595 --> SXM593[SXM593 print by school]
    SXM595 --> SXM542[SXM542 individual notice]
    SXM595 --> SXM596CL[SXM596CL batch controller]
    SXM595 --> SGM525[SGM525 period validity]
    SXM595 --> DAT506[DAT506 period check]
    SXM595 --> DAT507[DAT507 date format]
    SXM595 --> DATE10[DATE10 date]
    SXM595 --> TBLSTR[TBLSTR lookup]
    SXM595 --> MENUCTL[MENUCTL control record]
```

---

## 20. Component Graph (mermaid source)

```mermaid
flowchart TD
    subgraph Screen Layer
        SXM595FM[SXM595FM display file]
        SXM595[SXM595 RPG]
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
        SXM592[SXM592 by candidate]
        SXM593[SXM593 by school]
        SXM505[SXM505 search]
    end
    SXM595FM -- bound to --> SXM595
    SXM595 -- reads --> SXMSDHL2
    SXM595 -- reads --> SXMSDD
    SXM595 -- reads --> SGMEXML1
    SXM595 -- reads --> SXMECA
    SXM595 -- reads --> TBLSTR
    SXM595 -- reads --> MENUCTL
    SXM595 -- calls --> SXM542
    SXM595 -- calls --> SXM596CL
    SXM595 -- calls --> SXM592
    SXM595 -- calls --> SXM593
    SXM595 -- calls --> SXM505
```

---

## 21. Technical Observations

- Commented-out GRD2 grade check recorded (see Section 18); active control is
  ERR11 on the exam category.
- The VALIDP subroutine centralises the reporting-time validation for both the
  'X' and 'I' selection paths.
- Screen footer confirms: Cmd 01 Return, Cmd 03 Srch Exam, Cmd 07 Accept,
  selection with 'X', 'I' for view detail / individual print.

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
| SXM592 | Not found |
| SXM593 | Not found |
| SXM542 | Not found |
| SXM596CL | Not found |

# SXM716 -- Exam Grade Incentive Generate Enq
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1 | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately | section 9A / 12.1 |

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
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

---

## 1. Executive Summary

SXM716 is a read-only enquiry over the exam grade incentive rate master. The user filters
by exam code (blank = all) and by record status ('A' Active default, 'I' Inactive, '?'
prompts the status table), and browses a 12-row subfile listing each rate's exam, validity
window, per-student percentage/amount, and last-update date. No writes, no selection
actions.

### 1.1 Source Files Analyzed

| File | Lines | Staged Path |
|---|---|---|
| SXM716.RPG | 215 | 01_SOURCE_FILE\SXM716_Exam_Grade_Incentive_Generate_Enq\ |
| SXM716FM.DSPF | 98 | same folder |

### 1.2 Scope

Module S499. No CLP wrapper (none staged). Read-only.

## 2. Program Overview

### 2.1 SXM716.RPG -- Main Program (no CLP)

Startup: resolve user number (MENUPRF), system date (DAT508/DAT507 -> CURDTE/CURYM),
default status 'A' with description from table SZSTSF via TBLF04, name display default
"(Blank for all)". Main loop: EXFMT SCRN1; validate exam code (CHAIN SGMEXML1) and status
('? -> TBLF03 prompt); on change/Enter run NEWOPT -> LDSFLE to build the subfile.

### 2.2 SXM716FM.DSPF -- Display File

SCRN1: title 'Exam Grade Incentive Generation Mth Enq'; Exam Code input (WGTEXM) with name
display (WXMNAM); Status input (WSTS) with description display (WSTT) and '?' hint; subfile
control (SFLSIZ 14 / SFLPAG 13, roll-up paging). SCRN2: result rows -- exam code, name,
start month, end month, per-student %, per-student amount, update date. SCRN3: footer
"Cmd 01 = Return / Roll Keys to Page" and red ERROR line.

## 3. Functional Specification

### 3.1 Search fields

Exam code (blank = all exams; validated against the exam master when entered) and status
('A' default, 'I', '?' prompt). Descriptions resolve through the SZSTSF table via TBLF03/
TBLF04.

### 3.2 List build (LDSFLE)

Positioned read of SXMGIT (on the exam code when entered, otherwise from the start). Skip
rules: exam-code mismatch when a code is entered; status 'A' -- skip when (end month <
current AND end <> 0) OR (start month > current); status 'I' -- skip per the coded
compound condition (not-yet-started open-ended rates hidden; records with an end month
listed). Each kept record shows exam code, name (SGMEXML1 chain, blank on miss), start and
end months, percent, amount, and the update date converted YMD -> DMY via DAT507.

### 3.3 Exit

Cmd01 sets LR and returns. No write operations exist anywhere in the program.

## 4. Logical Application Structure

One screen set + two subroutines (NEWOPT, LDSFLE). No work files, no batch, no print.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

Menu -> direct call SXM716 -> startup defaults -> SCRN1 -> validate inputs -> LDSFLE
builds the filtered list -> browse/page -> repeat or Cmd01 exit.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Grade Incentive Generate Enq] --> B[Direct call -- no CLP wrapper]
    B --> C[Startup: user number, system date, default status A]
    C --> D[SCRN1: Exam Code and Status inputs]
    D --> E{User action}
    E -- Cmd01 Return --> F[Exit module]
    E -- Enter or change --> G{Exam code valid?}
    G -- miss --> H[Error shown, reload] --> D
    G -- ok or blank --> I{Status value}
    I -- question mark --> J[TBLF03 status prompt] --> D
    I -- A or I or blank --> K[Read rate master with filters]
    K --> L{Status filter}
    L -- A --> M[List rates whose window covers current month]
    L -- I --> N[List rates per the inactive rule]
    M --> O[Show subfile with name, window, percent, amount, update date]
    N --> O
    O --> D
```

## 6. Decision Logic

| Point | Test | Result |
|---|---|---|
| Exam code blank | skip name resolution | "(Blank for all)" |
| Exam code entered | CHAIN SGMEXML1 | miss => error + reload; hit => name |
| Status '?' | TBLF03 on SZSTSF | picked value becomes filter |
| Status 'A' | (SGTEYM < CURYM and SGTEYM<>0) or SGTSYM > CURYM | skip record |
| Status 'I' | coded compound condition | skip per source |
| Row build | CHAIN SGMEXML1 | name or blank; DAT507 converts update date |

## 7. State Transitions

None -- pure enquiry.

## 8. Business Rules

### BR-001: No Controller -- Read-Only Enquiry

No CLP is staged. The menu calls SXM716 directly. The program performs no SGM580-style
check; it only resolves the user's internal number (MENUPRF chain on the user profile; zero
when unregistered). All file access is read-only.

Source: SXM716.RPG lines 33-35; file specifications (no output operations).

### BR-002: Default Status Is 'A' (Active) With a Table-Driven Description

On startup the status field defaults to 'A'; its description is read via TBLF04 on table
'SZSTSF'. The exam-code name display defaults to "(Blank for all)" whenever the code is
blank.

Source: SXM716.RPG lines 56-64.

### BR-003: Exam Code Filter

Blank = all. Non-blank is chained against SGMEXML1 (miss => error + reload); in the list,
records are read positioned on the code.

Source: SXM716.RPG lines 80-91, 162-165.

### BR-004: Status Filter -- 'A' Shows Rates Active This Month

Keep only rates whose window covers the current system month: skip when (end month < current
AND end <> 0) OR (start month > current).

Source: SXM716.RPG lines 167-173.

### BR-005: Status Filter -- 'I' Shows Records Outside the Active Rule (as coded)

With status 'I' the program skips, exactly as the conditional chain evaluates: records whose
end month is zero AND whose start month has not yet been reached ("(current <= start AND
current >= end) OR current <= start AND end = 0"). Not-yet-started open-ended rates are
hidden; records with an end month set are listed. Intent beyond the coded condition:
Unable to determine from source code.

Source: SXM716.RPG lines 175-182.

### BR-006: Status Input '?' Prompts the Status Table

'?' calls TBLF03 on 'SZSTSF'; a returned non-blank value becomes the filter; TBLF04 supplies
the description.

Source: SXM716.RPG lines 94-115.

### BR-007: Result Row Content

Exam code, name (SGMEXML1, blank on miss), start month, end month, per-student percent,
per-student amount, update date (YMD -> DMY via DAT507). 12 data rows per page; roll keys
page the list.

Source: SXM716.RPG lines 184-207; SXM716FM.DSPF SCRN2.

## 9. User Stories

### US-001 | Browse the incentive rate master

**As a** school administration user, **I want** to see every rate with its window, percent,
amount and update date, **so that** I can review how incentives are configured. (Full list
with no filters.)

### US-002 | Filter by exam code

**As a** school administration user, **I want** to narrow the list to one exam code,
**so that** I can review a single exam's rate. (Blank = all; validated code.)

### US-003 | Filter by record status (active / inactive)

**As a** school administration user, **I want** to switch between 'A' (default) and 'I',
with '?' prompting the status table, **so that** current and lapsed rates are separate
views.

### US-004 | Page through long result lists

**As a** school administration user, **I want** roll-key paging of the 12-row list,
**so that** I can review beyond one page.

### US-005 | Return to the menu without changing anything

**As a** school administration user, **I want** Cmd01 to leave immediately, **so that** I
can back out. (No writes exist in the module.)

## 9A. Embedded ERD (Business View)

> **Module:** Exam Grade Incentive Generate Enq (SXM716)
> **Physical Files:** SXMGIT, SGMEXML1, MENUCTL, MENUPRF

### Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Grade Incentive Rate | SXMGIT | Exam code + rate window | The only business file read; provides every listed row |
| Exam Master | SGMEXML1 | Exam code | Exam name for display and code validation |
| Screen Control | MENUCTL | Control record | Screen text |
| User Menu Profile | MENUPRF | User profile | Internal user number (resolved, not used to filter) |

### Entity Definitions

#### 9A.1 Exam Grade Incentive Rate (SXMGIT)

Definition not staged; fields referenced by the staged program:

| Field | Type | Business meaning |
|---|---|---|
| SGTEXM | char(8) | Exam code |
| SGTSYM | packed(6) | Rate validity start month (YYYYMM) |
| SGTEYM | packed(6) | Rate validity end month (YYYYMM); 0 = open-ended |
| SGTPRA | packed(5,2) | Per-student incentive percentage |
| SGTPSA | packed(5,2) | Per-student incentive amount |
| SGTUDT | packed(8) | Last update date (shown as DDMMYYYY) |

#### 9A.2 Exam Master (SGMEXML1)

| Field | Type | Business meaning |
|---|---|---|
| SGTEXM (key) | char(8) | Exam code |
| SXMNAM | char(40) | Exam name shown beside the code field and per row |

#### 9A.3 Reference Files

MENUCTL (screen text) and MENUPRF (user -> internal number) -- both staged in _SUBPROGRAMS.

### Relationship Descriptions

- Each **Exam Grade Incentive Rate** belongs to one **Exam Master** entry (by exam code).
- The enquiry lists rates filtered by exam code (positioned read) and by the status rule
  (window vs current system month for 'A'; the coded inactive rule for 'I').

### Key Design Notes

1. SETLL/READ positioned read on the rate master.
2. Update date converted YMD -> DMY per row via DAT507.
3. User number resolved but never used to restrict the list.

### Figure 4 -- ERD (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER ||--o{ EXAM_GRADE_INCENTIVE_RATE : "priced by"
    EXAM_GRADE_INCENTIVE_RATE {
        string ExamCode
        number StartMonth
        number EndMonth
        number PerStudentPercent
        number PerStudentAmount
        number UpdateDate
    }
    EXAM_MASTER {
        string ExamCode
        string ExamName
    }
```

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Exam Code (when not blank) | Chain on SGMEXML1 | Error text shown, reload |
| V-002 | SCRN1 | Status = '?' | TBLF03 on SZSTSF | Blank/invalid leaves filter unchanged |

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Exam Code (WGTEXM) | Input field | Rate filter |
| Status (WSTS) | Input field | Active/Inactive filter |
| Rate list (SCRN2) | Subfile | Result rows |

## 12. Database Analysis

### 12.1 SXMGIT -- Exam Grade Incentive Rate Master

SETLL/READ; positioned on exam code when entered. Window/status filters as documented.
Definition not staged.

### 12.2 SGMEXML1 -- Exam Master

CHAIN on exam code for the name. Definition not staged.

### 12.3 MENUCTL / MENUPRF

CHAIN reads for screen text and user number. Staged in _SUBPROGRAMS.

### 12.1.1 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER ||--o{ EXAM_GRADE_INCENTIVE_RATE : "priced by"
    EXAM_GRADE_INCENTIVE_RATE {
        string ExamCode
        number StartMonth
        number EndMonth
    }
```

## 13. Data Flow

Filters -> positioned read of SXMGIT -> status/window filter -> name resolution (SGMEXML1)
-> date conversion (DAT507) -> subfile.

## 14. User Interface Analysis

### SCRN1 -- Exam Grade Incentive Generation Mth Enq

Exam Code input + name display; Status input + description display ('?' hint); subfile
control; error line on indicator 21/22.

### SCRN2 -- Result Subfile

Columns: Exam code, Description (name), Exam YM From, Exam YM To, % per Student, Amount,
Update Date. No input fields -- browse only.

### SCRN3 -- Footer

"Cmd 01 = Return" and "Roll Keys to Page"; red ERROR line.

## 15. Reports

None.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Purpose | Availability |
|---|---|---|
| DAT508 / DAT507 | System date / conversion | Available (CTLSRC) |
| TBLF03 | Status value prompt | Available (MMSRC) |
| TBLF04 | Status description lookup | Available (MMSRC) |

### 16.2 Display Files

SXM716FM (SCRN1/SCRN2/SCRN3). MENUCTL supplies shared text records.

## 17. Error Handling

Two error texts + one text-table default. ERR,1 ("Status input is not VALID.") is also
used for an invalid exam code (wording mismatch, flagged in Technical Observations).
ERR,2 is declared but never shown.

## 18. Security

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling
menu and IBM i object authority. No in-program access filtering.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu -- direct call] --> RPG[SXM716]
    RPG --> D508[DAT508]
    RPG --> D507[DAT507]
    RPG --> T3[TBLF03]
    RPG --> T4[TBLF04]
```

| Caller | Callee | Purpose |
|---|---|---|
| SXM716 | DAT508 / DAT507 | Date utilities |
| SXM716 | TBLF03 / TBLF04 | Status table prompt / description |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SXM716[SXM716.RPG] --> DSPF[SXM716FM.DSPF]
    SXM716 --> MENUCTL[MENUCTL]
    SXM716 --> MENUPRF[MENUPRF]
    SXM716 --> SXMGIT[SXMGIT]
    SXM716 --> SGMEXML1[SGMEXML1]
```

## 21. Logical Architecture

Presentation: SXM716FM. Application: SXM716 (filter + list build). Data: SXMGIT, SGMEXML1,
MENUCTL, MENUPRF. Utilities: DAT508/DAT507, TBLF03/TBLF04.

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1 | Process flow | section 5.2 |
| fig2 | Component dependency | section 20 |
| fig3 | Call hierarchy | section 19 |
| fig4 | ERD | sections 9A / 12.1.1 |

## 23. Technical Observations

### 23.1 Code Complexity

Low -- one main loop + two subroutines (~215 lines). The 'I' status compound conditional is
the only hard-to-read logic.

### 23.2 Notable Patterns

- Negative filter lists (skip rules) instead of positive matches.
- Per-row date conversion via DAT507.
- TBLF03/TBLF04 used as a generic value/description service.

### 23.3 Missing Documentation

- SXMGIT and SGMEXML1 file definitions are not staged.
- SZSTSF table content is data, not source.

### 23.4 Commented-out / removed code

- ERR,2 ("From Exam Month must be in YYYYMM format.") is declared but never assigned --
  suggests a planned or removed month filter.
- ERR,1 wording is reused for exam-code errors (misleading message).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| MENUCTL | Available (staged in _SUBPROGRAMS) |
| MENUPRF | Available (staged in _SUBPROGRAMS) |
| SXMGIT | Not found (not staged) |
| SGMEXML1 | Not found |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM716 | Available (staged in this folder) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (staged in _SUBPROGRAMS) |
| TBLF03 | Available (MMSRC) |
| TBLF04 | Available (MMSRC) |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM716FM | Available (staged in this folder) |

### A.4 Printer Files

None.

### A.5 Summary

4 files, 5 programs, 1 display file. Not found: SXMGIT, SGMEXML1 (definitions only; the
program itself is staged).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM716.RPG | 215 | 01_SOURCE_FILE\SXM716_Exam_Grade_Incentive_Generate_Enq\ (full text in staged source folder) |
| SXM716FM.DSPF | 98 | same folder |

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial FS for S499 (SXM716) from staged source, per S451-S500 build instructions |

## Appendix D: Program Call Matrix

### SXM716.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date | _SUBPROGRAMS |
| DAT507 | Date conversion | CTLSRC / _SUBPROGRAMS |
| TBLF03 | Status value prompt | MMSRC |
| TBLF04 | Status description | MMSRC |

---

*End of SXM716 Functional Specification (Business View v2.0) -- Module S499*
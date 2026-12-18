# SXM711 -- Exam Grade Incentive Enquiry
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

SXM711 is a read-only per-teacher summary enquiry for exam grade incentives. The user
searches by ONE teacher number OR ONE payroll year/month; the program reads the matching
incentive detail records, filters voided/unauthorised entries, aggregates per
(teacher, pay-month) group into summary rows (count, payable total, paid total from the
payroll detail's 'M' component), shows running grand totals, and offers two row-selection
detail views (SXM712 / SXM713, not staged).

### 1.1 Source Files Analyzed

| File | Lines | Staged Path |
|---|---|---|
| SXM711.RPG | 400 | 01_SOURCE_FILE\SXM711_Exam_Grade_Incentive_Enquiry\ |
| SXM711FM.DSPF | 110 | same folder |

### 1.2 Scope

Module S500. No CLP wrapper (none staged). Read-only.

## 2. Program Overview

### 2.1 SXM711.RPG -- Main Program (no CLP)

Startup: user number (MENUPRF), default school (SCHUALL1 -> DEFSCH), system date
(DAT508/507), first SXMGIDL2 record latch (WGIPYM/ZGIPYM, sentinel QGIPYM=999999 when the
period is zero). Main loop: EXFMT SCRN1; Cmd01 return, Cmd02 teacher search (STC501);
validation of the one-key search; NEWOPT -> LDSFLE builds the summary subfile with
break-based aggregation.

### 2.2 SXM711FM.DSPF -- Display File

SCRN1: title 'Teacher Exam Grade Incentive Enquiry'; Teacher# input (WGITCH) OR Payroll
Yr/Mth input (WGIPYM); subfile control (SFLSIZ 13 / SFLPAG 12); Cmd01/Cmd02. SCRN2:
summary rows -- Sel (CHECK(ER)), Month, Teacher#/Name, Count, Amount Payble, Paid. SCRN3:
footer with Total payable/paid amounts and the Sel legend ('P' - View Incentive by
Tchr#/PayYM/ExamYM; 'C' - View Incentive by Tchr#/Candidates).

## 3. Functional Specification

### 3.1 Search

Exactly one of teacher# or pay month. Both blank -> ERR,2; both entered -> ERR,3. Pay month
validated by SGM525 (ERR,1) and DAT506. A changed pay month is latched and the list
reloaded.

### 3.2 List build (LDSFLE)

Teacher mode: READE over SXMGIDL3 (renamed RSXMGID) positioned on the teacher. Pay-month
mode: sequential READ of SXMGIDL2. Skip rules: status 'V' or school 0; teacher mismatch;
pay-month mismatch; SGM527 school-access failure (school 150 passes only when the user's
default school is 150). Groups: accumulate SGIPAM (payable) and record count; on key change
or end-of-list, write a row: month, teacher#/name (STCMST chain, SST508 fallback), count,
payable; paid = STCPRD chain on (branch, sequence) with payment code 'M'. Grand totals
GTTPAY/GATPAY accumulate across the whole list.

### 3.3 Row selection

Sel='P' -> CALL SXM712(teacher#, pay month). Sel='C' -> CALL SXM713(teacher#, pay month,
0, 0). Sel cleared and row updated afterwards. Both callees not staged.

### 3.4 Exit

Cmd01 sets LR and returns. No writes anywhere in the program.

## 4. Logical Application Structure

One screen set + three subroutines (NEWOPT, LDSFLE, INTDAT). Aggregation is inline in
LDSFLE (first-group init, group-change flush, accumulation, trailing flush). No work files,
no batch, no print.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

Menu -> direct call SXM711 -> startup latches -> SCRN1 -> one-key validation -> LDSFLE
reads and filters details -> group aggregation -> summary rows + footer totals -> optional
row-selection detail call -> repeat or Cmd01 exit.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Grade Incentive Enquiry] --> B[Direct call -- no CLP wrapper]
    B --> C[Startup: user number, default school, first pay month latch]
    C --> D[SCRN1: Teacher# OR Payroll Yr/Mth]
    D --> E{User action}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd02 Search Teacher --> G[STC501 teacher search, fill teacher#] --> D
    E -- Enter --> H{Exactly one of teacher# or pay month?}
    H -- neither --> I[Error: pay month required] --> D
    H -- both --> J[Error: enter either one] --> D
    H -- one --> K{Pay month format valid and year in range?}
    K -- no --> L[Error: YYYYMM format] --> D
    K -- yes --> M[Read detail list by teacher or by pay month]
    M --> N[Skip voided, zero-school, and filtered records]
    N --> O{School access for the record?}
    O -- no --> N
    O -- yes --> P[Accumulate group: count and payable]
    P --> Q{Group key changed or end of list?}
    Q -- no --> N
    Q -- yes --> R[Write summary row with name, paid from payroll detail] --> D
    R --> S{User picks a row}
    S -- P --> T[Call SXM712 detail view -- not staged] --> D
    S -- C --> U[Call SXM713 candidate view -- not staged] --> D
```

## 6. Decision Logic

| Point | Test | Result |
|---|---|---|
| Search | both keys zero | ERR,2 |
| Search | both keys entered | ERR,3 (indicators 21+22) |
| Search | pay month SGM525 | 'Y' => ERR,1 |
| Search | pay month DAT506 | error text into ERROR field |
| Read source | teacher# entered | READE SXMGIDL3 (teacher key) |
| Read source | pay month entered | READ SXMGIDL2 sequential |
| Record | SGISTS='V' or SGITSC=0 | skip |
| Record | SGM527(user, school) <> 'Y' (EDU case aside) | skip |
| Group | key change or end | flush summary row |
| Paid | STCPRD chain hit with STPPCF='M' | paid += STPAMT |
| Sel | 'P' / 'C' | CALL SXM712 / SXM713 |

## 7. State Transitions

None -- pure enquiry. The only latched state is the pay-month value (ZGIPYM/WGIPYM) used to
avoid rebuilding the list for the same month.

## 8. Business Rules

### BR-001: No Controller -- Read-Only Summary Enquiry

No CLP is staged. The menu calls SXM711 directly; there is no SGM580-style gate. The
program resolves the internal user number (MENUPRF; zero when unregistered) and the user's
default school (SCHUALL1 -> DEFSCH). All business file access is read-only.

Source: SXM711.RPG lines 45-49.

### BR-002: Search Is Teacher# OR Payroll Month -- Never Both, Never Neither

Both blank -> "Pay Month must be input if teacher # is blank." (ERR,2). Both entered ->
"Enter either Pay Month or Teacher#." (ERR,3). A non-zero pay month is date-validated
(SGM525, ERR,1) and year-range-checked (DAT506). A changed valid month is latched and the
list reloaded.

Source: SXM711.RPG lines 105-160; error table lines 398-400.

### BR-003: Two List Sources -- Teacher List or Pay-Month List

Teacher mode reads SXMGIDL3 (renamed RSXMGID) positioned on the teacher; pay-month mode
reads SXMGIDL2 sequentially. Voided ('V') and school-0 records are always skipped; the
entered filters are applied.

Source: SXM711.RPG lines 216-236, 249-266.

### BR-004: Rows Are Teacher/Pay-Month Groups, Not Individual Records

Consecutive records with the same teacher + pay month accumulate (amount sum SGIPAM,
record count); a row is written on key change or list end, including a trailing flush.

Source: SXM711.RPG lines 283-378.

### BR-005: School Access Hides Unauthorised Groups

School 150 (EDU) passes when the user's default school is 150; otherwise SGM527(user,
school) must return 'Y' or the record is skipped silently. A source comment records the
check was moved from before to after the teacher-master read.

Source: SXM711.RPG lines 268-281.

### BR-006: Teacher Name Resolution

Name from STCMST chain; fallback SST508 concatenation of the name parts into a 40-char
display name.

Source: SXM711.RPG lines 300-308, 351-359.

### BR-007: Paid Amount Comes From the Payroll Detail (Payment Code 'M')

STCPRD is chained once per group on the record's branch/sequence keys; payment code 'M'
contributes STPAMT to the group's paid total; a miss leaves it zero.

Source: SXM711.RPG lines 314-321, 364-371.

### BR-008: Grand Totals Are Accumulated Across the Whole List

Payable and paid running totals (GTTPAY / GATPAY) display on the SCRN3 footer.

Source: SXM711.RPG lines 312-313, 321-322, 362-363, 371-372.

### BR-009: Row Selection Opens Detail Views That Are Not Staged

Sel='P' -> SXM712(teacher#, pay month); Sel='C' -> SXM713(teacher#, pay month, 0, 0).
SXM712/SXM713 internals: Unable to determine from source code.

Source: SXM711.RPG lines 177-205.

### BR-010: Startup Defaults the Pay Month From the Detail List

The first SXMGIDL2 record's period is latched (WGIPYM/ZGIPYM); a zero period latches the
sentinel QGIPYM=999999 used by the validation logic.

Source: SXM711.RPG lines 62-79.

## 9. User Stories

### US-001 | Summarise incentives for one teacher

**As a** school administration user, **I want** teacher-keyed summary rows (count,
payable, paid), **so that** I can review one teacher's earnings and payments.

### US-002 | Summarise incentives for one payroll month across teachers

**As a** school administration user, **I want** pay-month-keyed rows for every teacher,
**so that** I can reconcile a payroll run. (Exactly one search key; YYYYMM validated.)

### US-003 | See payable vs paid amounts and grand totals

**As a** school administration user, **I want** per-row payable/paid amounts and footer
grand totals, **so that** I can spot gaps.

### US-004 | Open the per-teacher or per-candidate detail view

**As a** school administration user, **I want** Sel 'P' / 'C' to open SXM712 / SXM713,
**so that** I can inspect underlying records. (Callees not staged.)

### US-005 | Be limited to schools the user is authorised for

**As a** school administration user, **I want** unauthorised records hidden, **so that**
only allowed data is shown. (Per-record SGM527 check; silent skip.)

### US-006 | Return to the menu without changing anything

**As a** school administration user, **I want** Cmd01 to leave immediately. (No writes.)

## 9A. Embedded ERD (Business View)

> **Module:** Exam Grade Incentive Enquiry (SXM711)
> **Physical Files:** SXMGIDL2, SXMGIDL3, STCMST, STCPRD, MENUCTL, MENUPRF, SCHUALL1

### Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Grade Incentive Detail L2 (pay month) | SXMGIDL2 | Pay period | List source in pay-month mode; startup latch |
| Exam Grade Incentive Detail L3 (teacher) | SXMGIDL3 | Teacher | List source in teacher mode |
| Teacher Master | STCMST | Teacher number | Teacher name for summary rows |
| Teacher Payroll Detail | STCPRD | Branch + sequence | Paid amount (payment code 'M') |
| Screen Control | MENUCTL | Control record | Screen text |
| User Menu Profile | MENUPRF | User profile | Internal user number |
| User School Access | SCHUALL1 | User | Default school (EDU special case) |

### Entity Definitions

#### 9A.1 Exam Grade Incentive Detail Lists (SXMGIDL2 / SXMGIDL3)

Definitions not staged; fields referenced by the staged program:

| Field | Type | Business meaning |
|---|---|---|
| SGIPYM | packed(6) | Pay period (YYYYMM) of the incentive |
| SGITCH | packed(5) | Teacher number |
| SGITSC | packed(3) | School code (0 = skipped) |
| SGIBCH / SGIBSQ | packed(10)/packed(6) | Branch / sequence keys -- payroll-detail chain |
| SGIPAM | packed | Per-record incentive amount |
| SGISTS | char(1) | Status ('V' = voided, skipped) |

#### 9A.2 Teacher Master (STCMST)

Teacher number (chain key) and name parts resolved to a display name (SST508 fallback).
Definition not staged in this folder.

#### 9A.3 Teacher Payroll Detail (STCPRD)

| Field | Type | Business meaning |
|---|---|---|
| STPPCF | char(1) | Payment code ('M' = paid incentive component) |
| STPAMT | packed | Paid amount |

Definition staged in _SUBPROGRAMS.

#### 9A.4 Reference Files

MENUCTL, MENUPRF, SCHUALL1 -- staged in _SUBPROGRAMS.

### Relationship Descriptions

- One **Teacher Master** entry relates to many **Incentive Detail** records in both list
  files.
- Each detail's branch/sequence keys point at the **Teacher Payroll Detail** record with the
  paid amount.
- Summary rows aggregate per (teacher, pay month); footer totals aggregate all rows.

### Key Design Notes

1. Two list files, one aggregation routine.
2. Break-based aggregation with trailing flush.
3. Paid amount is a single-hit chain.
4. School filtering is per record and silent.

### Figure 4 -- ERD (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ INCENTIVE_DETAIL_PAY_MONTH : "earns"
    TEACHER_MASTER ||--o{ INCENTIVE_DETAIL_TEACHER : "earns"
    INCENTIVE_DETAIL_PAY_MONTH ||--o{ INCENTIVE_DETAIL_TEACHER : "same detail family"
    INCENTIVE_DETAIL_TEACHER }o--|| TEACHER_PAYROLL_DETAIL : "paid via"
    TEACHER_PAYROLL_DETAIL {
        string PaymentCode
        number Amount
    }
    INCENTIVE_DETAIL_PAY_MONTH {
        number PayPeriod
        number TeacherNumber
        number SchoolCode
        number Amount
        string Status
    }
    INCENTIVE_DETAIL_TEACHER {
        number TeacherNumber
        number PayPeriod
        number SchoolCode
        number Amount
        string Status
    }
    TEACHER_MASTER {
        number TeacherNumber
        string TeacherName
    }
```

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher# + Pay month | Exactly one entered | ERR,2 / ERR,3 |
| V-002 | SCRN1 | Pay month | YYYYMM valid (SGM525) | "Pay Month must be in YYYYMM format." |
| V-003 | SCRN1 | Pay month | DAT506 year range | DAT506 error text |
| V-004 | (list) | SGISTS / SGITSC | Not 'V', not 0 | Record skipped |
| V-005 | (list) | SGM527 | School access | Record skipped |

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Teacher# (WGITCH) | Input field | Teacher-mode search key |
| Pay month (WGIPYM) | Input field | Pay-month-mode search key |
| Summary subfile (SCRN2) | Subfile | Per-group rows with Sel |
| Footer totals | Fields | GTTPAY / GATPAY |
| Detail delegates | Program calls | SXM712 ('P') / SXM713 ('C') |

## 12. Database Analysis

### 12.1 SXMGIDL3 -- Incentive Detail List L3 (teacher key)

READE positioned on the teacher (file renamed RSXMGID). Definition not staged.

### 12.2 SXMGIDL2 -- Incentive Detail List L2 (pay-month key)

Sequential READ in pay-month mode; first record latched at startup. Definition not staged.

### 12.3 STCMST -- Teacher Master

CHAIN for the name. Definition not staged in this folder.

### 12.4 STCPRD -- Teacher Payroll Detail

Single CHAIN per group on (branch, sequence); payment code 'M' gives the paid amount.
Staged in _SUBPROGRAMS.

### 12.5 MENUCTL / MENUPRF / SCHUALL1

CHAIN reads; staged in _SUBPROGRAMS.

### 12.1.1 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ INCENTIVE_DETAIL_TEACHER : "earns"
    INCENTIVE_DETAIL_TEACHER }o--|| TEACHER_PAYROLL_DETAIL : "paid via"
    TEACHER_PAYROLL_DETAIL {
        string PaymentCode
        number Amount
    }
```

## 13. Data Flow

Search key -> detail list read (L2 or L3) -> filters (status, school access) -> group
aggregation (payable, count) -> name resolution (STCMST/SST508) -> paid lookup (STCPRD 'M')
-> summary row + footer totals.

## 14. User Interface Analysis

### SCRN1 -- Teacher Exam Grade Incentive Enquiry

Teacher# input OR Payroll Yr/Mth input (error-highlighted on indicators 21/22); Cmd01
Return, Cmd02 Search Teacher; subfile control.

### SCRN2 -- Summary Subfile

Columns: Sel (CHECK(ER)), Month, Teacher#/Name, Count, Amount Payble, Paid. 12 rows/page.

### SCRN3 -- Footer

Total payable / Total paid amounts; Sel legend for 'P' and 'C'; red ERROR line.

## 15. Reports

None.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Purpose | Availability |
|---|---|---|
| DAT508 / DAT507 | Date utilities | Available (CTLSRC) |
| SGM525 / DAT506 | Date validation | Available (staged in _SUBPROGRAMS) |
| STC501 | Teacher search (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access check | Available (staged in _SUBPROGRAMS) |
| SST508 | Name concatenation | Available (staged in _SUBPROGRAMS) |
| SXM712 | Detail view 'P' | **Not found** |
| SXM713 | Candidate view 'C' | **Not found** |

### 16.2 Display Files

SXM711FM (SCRN1/SCRN2/SCRN3). MENUCTL supplies shared text records.

## 17. Error Handling

Three error texts, all used. Indicator 21 (and 22 together on the "both entered" case)
gates the error highlight.

## 18. Security

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling
menu and IBM i object authority. In-program per-record SGM527 school check with the EDU
(150) special case.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu -- direct call] --> RPG[SXM711]
    RPG --> D508[DAT508]
    RPG --> D507[DAT507]
    RPG --> D525[SGM525]
    RPG --> D506[DAT506]
    RPG --> TCH[STC501]
    RPG --> AUTH[SGM527]
    RPG --> NAM[SST508]
    RPG --> V1[SXM712 -- not staged]
    RPG --> V2[SXM713 -- not staged]
```

| Caller | Callee | Purpose |
|---|---|---|
| SXM711 | DAT508/DAT507/SGM525/DAT506 | Date utilities |
| SXM711 | STC501 | Teacher search |
| SXM711 | SGM527 | School access |
| SXM711 | SST508 | Name fallback |
| SXM711 | SXM712 / SXM713 | Detail views (not staged) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SXM711[SXM711.RPG] --> DSPF[SXM711FM.DSPF]
    SXM711 --> MENUCTL[MENUCTL]
    SXM711 --> MENUPRF[MENUPRF]
    SXM711 --> SCHUALL1[SCHUALL1]
    SXM711 --> SXMGIDL2[SXMGIDL2]
    SXM711 --> SXMGIDL3[SXMGIDL3]
    SXM711 --> STCMST[STCMST]
    SXM711 --> STCPRD[STCPRD]
```

## 21. Logical Architecture

Presentation: SXM711FM. Application: SXM711 (search validation, filtering, aggregation).
Delegation: SXM712/SXM713 (not staged). Data: SXMGIDL2/L3, STCMST, STCPRD, MENUCTL,
MENUPRF, SCHUALL1. Utilities: date programs, STC501, SGM527, SST508.

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1 | Process flow | section 5.2 |
| fig2 | Component dependency | section 20 |
| fig3 | Call hierarchy | section 19 |
| fig4 | ERD | sections 9A / 12.1.1 |

## 23. Technical Observations

### 23.1 Code Complexity

Medium -- break-based aggregation duplicated across the group-change flush and the
trailing flush (near-identical code blocks at lines ~294-335 and ~343-378).

### 23.2 Notable Patterns

- File RENAME (RSXMGID -> SXMGIDL3) to reuse one record layout under two access paths.
- Sentinel 999999 for the "no period" case.
- SETON 2122 (two indicators at once) on the "both entered" error.

### 23.3 Missing Documentation

- SXMGIDL2 / SXMGIDL3 / STCMST definitions not staged.
- SXM712 / SXM713 not staged.

### 23.4 Commented-out / removed code

- Source comment (lines 268-269) documents moving the school-authority check to after the
  teacher-master read. No commented-out code blocks otherwise.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| MENUCTL | Available (staged in _SUBPROGRAMS) |
| MENUPRF | Available (staged in _SUBPROGRAMS) |
| SCHUALL1 | Available (staged in _SUBPROGRAMS) |
| STCPRD | Available (staged in _SUBPROGRAMS) |
| SXMGIDL2 | Not found |
| SXMGIDL3 | Not found |
| STCMST | Not found |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM711 | Available (staged in this folder) |
| DAT507 / DAT508 | Available (CTLSRC / _SUBPROGRAMS) |
| SGM525 / DAT506 | Available (staged in _SUBPROGRAMS) |
| STC501 | Available (staged in _SUBPROGRAMS) |
| SGM527 | Available (staged in _SUBPROGRAMS) |
| SST508 | Available (staged in _SUBPROGRAMS) |
| SXM712 | **Not found** |
| SXM713 | **Not found** |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM711FM | Available (staged in this folder) |

### A.4 Printer Files

None.

### A.5 Summary

7 files, 10 programs, 1 display file. Not found: SXMGIDL2, SXMGIDL3, STCMST (definitions)
and SXM712, SXM713 (detail-view programs).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM711.RPG | 400 | 01_SOURCE_FILE\SXM711_Exam_Grade_Incentive_Enquiry\ (full text in staged source folder) |
| SXM711FM.DSPF | 110 | same folder |

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial FS for S500 (SXM711) from staged source, per S451-S500 build instructions |

## Appendix D: Program Call Matrix

### SXM711.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 / DAT507 | Date utilities | _SUBPROGRAMS / CTLSRC |
| SGM525 | Date validity | _SUBPROGRAMS |
| DAT506 | Year range | _SUBPROGRAMS |
| STC501 | Teacher search | _SUBPROGRAMS |
| SGM527 | School access | _SUBPROGRAMS |
| SST508 | Name concatenation | _SUBPROGRAMS |
| SXM712 | Detail view 'P' | Not found |
| SXM713 | Candidate view 'C' | Not found |

---

*End of SXM711 Functional Specification (Business View v2.0) -- Module S500*
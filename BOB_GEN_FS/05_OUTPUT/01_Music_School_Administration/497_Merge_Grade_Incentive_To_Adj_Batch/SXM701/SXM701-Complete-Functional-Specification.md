# SXM701 -- Merge Grade Incentive To Adj Batch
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

SXM701 merges the exam grade incentive records generated for an exam period into a Teacher
Adjustment payroll batch of transaction type '7'. It derives the current payment month from
the payroll processing day, pre-selects (or creates via STC543) a NEW type-7 batch for the
user, validates the batch (exists / NEW / current period / type 7 / school access), and
calls SXM702 with the payment month, exam period, and batch number. SXM702 is not staged.

### 1.1 Source Files Analyzed

| File | Lines | Staged Path |
|---|---|---|
| SXM701.RPG | 264 | 01_SOURCE_FILE\SXM701_Merge_Grade_Incentive_To_Adj_Batch\ |
| SXM701FM.DSPF | 85 | same folder |

### 1.2 Scope

Module S497. No CLP wrapper (none staged). Read-only against STCPRH/SXMGIDL2; batch
creation delegated to STC543; merge writing delegated to SXM702 (not staged).

## 2. Program Overview

### 2.1 SXM701.RPG -- Main Program (no CLP)

Startup resolves the user number (MENUPRF), default school (SCHUALL1 'Y' row), payment
month (SGMTRD processing day + rollover), pre-selects an own NEW type-7 batch (STCPRHL1
scan), and reads "From Exam Period" from SXMGIDL2 (key 0). Main loop: EXFMT SCRN1 with
Cmd01/Cmd03/Cmd07/Cmd09 handling.

### 2.2 SXM701FM.DSPF -- Display File

SCRN1: title 'Merge Exam Grade Incentive To Adjustment'; read-only Teacher Payroll Yr/Mth
(PYYMM); Payroll Batch Number input (PBTH#, indicator-21 highlight); From Exam Period
input (EYYMM); warning "VOID/CHANGE OF PAYMENT ADJUSTMENT - IS NOT ALLOW AFTER MERGE";
keys Cmd01/Cmd03/Cmd07/Cmd09. SCRN2: small window "You have created Teacher Adjustment
Batch# : ..." with Cmd07 to continue.

## 3. Functional Specification

### 3.1 Startup defaults

Payment month PYYMM = system YYYYMM, rolled forward one month (with +88 arithmetic for the
December rollover) when today >= payroll processing day. Missing SGMTRD record blocks the
module (ERR,4). From Exam Period EYYMM = SXMGIDL2 record keyed 0 -> SGIEYM.

### 3.2 Pre-selection of own NEW batch

SETLL/READE over STCPRHL1 at (PYYMM, WTRNUM): first record with STPBAM=0, STPCID=INUSR#,
STPSTS='N', STPTYP='7' fills PBTH# and raises indicator 11.

### 3.3 Search Batch# (Cmd03)

CALL STC544 with the current batch number, system year/month, user number; a returned
non-zero number fills the batch field.

### 3.4 Create New Batch# (Cmd09)

Refused when indicator 11 is set (ERR,9). Re-reads SXMGIDL2 (ERR,7 on miss). Resets batch
number, calls STC543 with ADJTYP='7', NEWFLG='A', the payment month, and the user/school.
Non-'KG' return -> ERR,8. Success -> SCRN2 confirmation window shows the new batch number;
Cmd07 closes it.

### 3.5 Accept (Cmd07)

Validations: SGMTRD record; batch number not zero (ERR,1); STCPRH chain (ERR,2); status
'N' (ERR,3); STPMTH = WYYMM (ERR,5); STPTYP = '7' (ERR,6); SCHUAL access (ERR,8 text).
Then CALL SXM702 with PYYMM, EYYMM, PBTH#. SXM702 internals: Unable to determine from
source code.

## 4. Logical Application Structure

One screen set (SCRN1 + confirmation window), no subroutines, no work files, no print
chain. Batch creation and merge are delegated programs (STC543, SXM702).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

Menu -> direct call SXM701 -> startup defaults -> SCRN1 -> user searches/creates/picks a
batch -> Cmd07 validations -> CALL SXM702 -> repeat or Cmd01 exit.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Merge Grade Incentive To Adj Batch] --> B[Direct call -- no CLP wrapper]
    B --> C[Startup: user number, default school, processing day]
    C --> D{Processing day record found?}
    D -- no --> E[Error: payment date not found] --> F[Return to menu]
    D -- yes --> G[Compute payment month, pre-select own NEW type-7 batch]
    G --> H[SCRN1: batch number and exam period entry]
    H --> I{User action}
    I -- Cmd01 Return --> F
    I -- Cmd03 Search --> J[STC544 search, fill batch number] --> H
    I -- Cmd09 Create New --> K{Own NEW batch already found?}
    K -- yes --> L[Error: batch created by you and zero amt exist] --> H
    K -- no --> M{Incentive record for payment?}
    M -- no --> N[Error: incentive record not found] --> H
    M -- yes --> O[STC543 creates type-7 batch] --> P{Created?}
    P -- no --> Q[Error: creation cancelled] --> H
    P -- yes --> R[SCRN2 window shows new batch number] --> H
    I -- Cmd07 Accept --> S{Month, batch exists, status NEW, current period, type 7, school access?}
    S -- no --> T[Error on screen] --> H
    S -- yes --> U[Call SXM702 merge with payment month, exam period, batch number] --> H
```

## 6. Decision Logic

| Point | Test | Result |
|---|---|---|
| Startup | SGMTRD chain | miss => ERR,4 |
| Startup | STCPRHL1 scan | own NEW type-7 batch => pre-fill, indicator 11 |
| Cmd09 | indicator 11 | set => ERR,9 |
| Cmd09 | SXMGIDL2 chain | miss => ERR,7; hit => EYYMM |
| Cmd09 | STC543 CMDKEY | <> 'KG' => ERR,8; 'KG' => SCRN2 |
| Cmd07 | STCPRH chain | miss => ERR,2 |
| Cmd07 | STPSTS | <> 'N' => ERR,3 |
| Cmd07 | STPMTH vs WYYMM | <> => ERR,5 |
| Cmd07 | STPTYP | <> '7' => ERR,6 |
| Cmd07 | SCHUAL chain | miss => ERR,8 text |
| Cmd07 | all pass | CALL SXM702 |

## 7. State Transitions

The batch lifecycle is managed elsewhere: STC543 creates it as status 'N'; the screen
warns that void/change is locked after merge; the status change performed by the merge is
Unable to determine from source code (SXM702 not staged).

## 8. Business Rules

### BR-001: No Controller -- Menu-Level Authorisation Only

No CLP is staged for this module. The menu calls SXM701 directly; the program has no
SGM580-style gate of its own. It resolves the internal user number (INUSR#) by chaining
MENUPRF on the user profile (zero when the profile is not registered), and the default
school number (WTRNUM) from the user's school-access list (SCHUALL1 with access flag 'Y').

Source: SXM701.RPG lines 43-49.

### BR-002: Payment Month Is Derived From the Payroll Processing Day

PYYMM starts as the system year/month and rolls forward by one month when today's day has
reached or passed the payroll processing day (SGMPRD from SGMTRD), using +88 arithmetic for
the December rollover. A missing SGMTRD record blocks the module with "Payroll payment date
for current month not found." (ERR,4).

Source: SXM701.RPG lines 70-86.

### BR-003: The From Exam Period Comes From the Incentive Detail List

EYYMM is read by chaining SXMGIDL2 on key 0; on a hit, SGIEYM becomes the default. On
Cmd09 a miss reports "Exam grade incentive record not found for payment." (ERR,7).

Source: SXM701.RPG lines 103-105, 145-152.

### BR-004: A NEW Type-7 Batch Created by This User Is Pre-selected

The startup scan of STCPRHL1 takes the first record with zero amount, this user as creator,
status 'N', and type '7' for the current payment month; it pre-fills the batch number and
raises indicator 11.

Source: SXM701.RPG lines 88-101.

### BR-005: Create New Batch Is Blocked When an Own NEW Batch Already Exists

Cmd09 refuses when indicator 11 is set (ERR,9); otherwise it re-checks the incentive record
(ERR,7) and calls STC543 with ADJTYP='7'. Non-'KG' return => ERR,8; success => SCRN2
confirmation window with the new batch number.

Source: SXM701.RPG lines 137-176.

### BR-006: Accept Runs a Five-Part Batch Validation

On Cmd07: SGMTRD record (ERR,4); batch not zero (ERR,1); STCPRH exists (ERR,2); status 'N'
(ERR,3); payment month = window month (ERR,5); type '7' (ERR,6 -- message text names
student leave relief, a mismatch flagged in Known Gaps).

Source: SXM701.RPG lines 181-219.

### BR-007: School Access Is Checked Before the Merge

The SCHUAL chain (user + school) must hit; a miss shows the ERR,8 text. Then CALL SXM702
with PYYMM, EYYMM, PBTH#. SXM702 internals: Unable to determine from source code.

Source: SXM701.RPG lines 221-246.

### BR-008: Search Batch# Uses the Shared Search Program

Cmd03 calls STC544 with the current batch number, system year/month, and user number; a
non-zero returned number fills the field.

Source: SXM701.RPG lines 122-134.

### BR-009: The Screen Warns That Void/Change Is Locked After Merge

SCRN1 carries the standing warning "VOID/CHANGE OF PAYMENT ADJUSTMENT - IS NOT ALLOW AFTER
MERGE". Enforcement after a merge relies on the batch no longer being status 'N' (merge
program status handling: Unable to determine from source code).

Source: SXM701FM.DSPF lines 62-65; SXM701.RPG lines 201-206.

## 9. User Stories

### US-001 | Merge generated incentives into an adjustment batch

**As a** school administration user, **I want** to point an exam period's generated
incentives at a NEW type-7 adjustment batch, **so that** the incentives flow into teacher
payroll. (Acceptance criteria: batch not blank / exists / NEW / current period / type 7 /
school access; then CALL SXM702.)

### US-002 | Create a dedicated new batch for the merge

**As a** school administration user, **I want** Cmd09 to create a fresh type-7 batch via
STC543, **so that** the incentives have their own payroll batch. (Blocked when an own NEW
batch exists or no incentive record.)

### US-003 | Reuse a NEW batch I already created

**As a** school administration user, **I want** the program to remember my NEW type-7
batch, **so that** I do not create duplicates.

### US-004 | Find an existing batch through the shared search

**As a** school administration user, **I want** Cmd03 to open the shared batch search
(STC544), **so that** I can pick a batch by criteria.

### US-005 | Be blocked with clear reasons when the batch cannot be used

**As a** school administration user, **I want** a specific message for each rejection
reason (ERR,1-9), **so that** I know what to fix. Known defect: ERR,6 names student leave
relief although the check is type '7'.

### US-006 | Return to the menu without merging

**As a** school administration user, **I want** Cmd01 to leave immediately, **so that** I
can back out before accepting.

## 9A. Embedded ERD (Business View)

> **Module:** Merge Grade Incentive To Adj Batch (SXM701)
> **Physical Files:** STCPRH, STCPRHL1, SXMGIDL2, SGMTRD, MENUCTL, MENUPRF, SCHUAL, SCHUALL1, SXM701FM

### Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Adjustment Batch Header | STCPRH | Batch number | Merge target validation |
| Adjustment Batch Header List | STCPRHL1 | Payment month + school | Pre-selects own NEW type-7 batch |
| Exam Grade Incentive Detail List L2 | SXMGIDL2 | Period key (0) -> exam period | Supplies "From Exam Period"; gates creation |
| Teacher Payroll Processing Day | SGMTRD | Year/month | Payment-month rollover decision |
| User Menu Profile | MENUPRF | User profile | Internal user number |
| User School Access | SCHUAL / SCHUALL1 | User + school | Default school; merge-time access gate |
| Screen Control | MENUCTL | Control record | Screen text |
| Merge Screen | SXM701FM | -- | Display file |

### Entity Definitions

#### 9A.1 Adjustment Batch Header (STCPRH, via STCPRHL1)

Definitions staged in _SUBPROGRAMS. Fields referenced here:

| Field | Type | Business meaning |
|---|---|---|
| (batch key) | numeric | Batch number -- CHAIN key on STCPRH |
| STPMTH | packed(6) | Payment year/month of the batch |
| STRNUM | numeric | School number of the batch |
| STPTYP | char(1) | Transaction type ('7' = Exam Grade Incentive) |
| STPSTS | char(1) | Status ('N' = NEW) |
| STPCID | numeric | Creator user number |
| STPBAM | numeric | Batch amount (pre-selection requires 0) |
| STPNUM | numeric | Batch number within the header list |

#### 9A.2 Exam Grade Incentive Detail List L2 (SXMGIDL2)

| Field | Type | Business meaning |
|---|---|---|
| SGIPYM | packed(6) | Period key; record keyed 0 holds the current generation target |
| SGIEYM | packed(6) | Exam year/month ("From Exam Period") |

Definition not staged; full layout Unable to determine from source code.

#### 9A.3 Teacher Payroll Processing Day (SGMTRD)

| Field | Type | Business meaning |
|---|---|---|
| (key) | packed(6) | Year/month |
| SGMPRD | numeric | Processing day of month |

#### 9A.4 User Identity and Access (MENUPRF, SCHUAL, SCHUALL1)

MENUPRF maps the user profile to the internal user number. SCHUALL1 ('Y' row) gives the
default school. SCHUAL is the per-school access record checked before the merge. Staged in
_SUBPROGRAMS.

### Relationship Descriptions

- One **Adjustment Batch Header** groups the batch's detail lines (SXM702 writes them).
- The **Header List** indexes headers by (payment month, school) for the pre-selection scan.
- The **Detail List L2** supplies the exam period merged from, into the batch's payment month.
- The **Processing Day** decides current vs next payment month.

### Key Design Notes

1. Pre-selection is a sequential scan with a four-part test.
2. ERR,8 text serves two failures (cancelled creation; missing school access).
3. +88 arithmetic rolls December to January.
4. The program never writes; STC543 and SXM702 write.

### Figure 4 -- ERD (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER ||--o{ ADJUSTMENT_BATCH_DETAIL : "contains"
    ADJUSTMENT_BATCH_HEADER_LIST ||--|| ADJUSTMENT_BATCH_HEADER : "indexes"
    EXAM_GRADE_INCENTIVE_DETAIL_LIST_L2 }o--|| ADJUSTMENT_BATCH_HEADER : "merged into"
    TEACHER_PAYROLL_PROCESSING_DAY ||--|| ADJUSTMENT_BATCH_HEADER : "sets payment month"
    USER_MENU_PROFILE ||--o{ USER_SCHOOL_ACCESS : "owns"
    USER_SCHOOL_ACCESS ||--o{ ADJUSTMENT_BATCH_HEADER : "accesses"
    ADJUSTMENT_BATCH_HEADER {
        number BatchNumber
        number PaymentMonth
        number SchoolNumber
        string Status
        string TransactionType
        string Creator
    }
    EXAM_GRADE_INCENTIVE_DETAIL_LIST_L2 {
        number PeriodKey
        number ExamPeriod
    }
    TEACHER_PAYROLL_PROCESSING_DAY {
        number YearMonth
        number ProcessingDay
    }
    USER_SCHOOL_ACCESS {
        number UserNumber
        number SchoolNumber
    }
```

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | (startup) | SGMTRD record | Processing day exists | "Payroll payment date for current month not found." |
| V-002 | SCRN1 | Batch number | Not zero | "Payroll Batch# must not be BLANK." |
| V-003 | SCRN1 | STCPRH | Batch exists | "Payroll Batch# is not EXIST, please check." |
| V-004 | SCRN1 | STPSTS | Status = 'N' | "Batch# is not 'NEW Adjustment Batch', access not allowed." |
| V-005 | SCRN1 | STPMTH vs WYYMM | Equal | "Payroll Batch selected is not for current Payroll period." |
| V-006 | SCRN1 | STPTYP | = '7' | "Payroll Batch is NOT for Student leave relief payment." (text mismatch) |
| V-007 | SCRN1 | SCHUAL | Access row exists | ERR,8 text |
| V-008 | Cmd09 | Indicator 11 | Not set | "Payroll Batch# created by you and zero amt exist." |
| V-009 | Cmd09 | SXMGIDL2 | Record exists | "Exam grade incentive record not found for payment." |

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Payment month (PYYMM) | Derived field | Target payroll period |
| Payroll Batch Number (PBTH#) | Input field | Merge target batch |
| From Exam Period (EYYMM) | Input field | Incentive period to merge |
| Batch create delegate | Program call | STC543 (ADJTYP='7') |
| Merge delegate | Program call | SXM702 (not staged) |

## 12. Database Analysis

### 12.1 STCPRH / STCPRHL1 -- Adjustment Batch Header (+ List)

STCPRHL1: sequential scan for pre-selection. STCPRH: CHAIN on batch number for validation.
Staged in _SUBPROGRAMS.

### 12.2 SXMGIDL2 -- Exam Grade Incentive Detail List L2

CHAIN on key 0 -> SGIEYM. Definition not staged.

### 12.3 SGMTRD, MENUPRF, SCHUAL, SCHUALL1, MENUCTL

CHAIN reads for processing day, user number, school access, screen text. All staged in
_SUBPROGRAMS.

### 12.1.1 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ADJUSTMENT_BATCH_HEADER ||--o{ ADJUSTMENT_BATCH_DETAIL : "contains"
    EXAM_GRADE_INCENTIVE_DETAIL_LIST_L2 }o--|| ADJUSTMENT_BATCH_HEADER : "merged into"
    ADJUSTMENT_BATCH_HEADER {
        number BatchNumber
        number PaymentMonth
        string Status
        string TransactionType
    }
```

## 13. Data Flow

Startup defaults -> screen -> STC544 search or STC543 creation -> validations against
STCPRH -> SXM702(payment month, exam period, batch number).

## 14. User Interface Analysis

### SCRN1 -- Merge Exam Grade Incentive To Adjustment

Teacher Payroll Yr/Mth (output), Payroll Batch Number (input, indicator-21 highlight),
From Exam Period (input), warning line about void/change lock after merge, red ERROR line.

### SCRN2 -- Batch Created Window

Shows the new batch number; Cmd07 to continue.

## 15. Reports

None.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Purpose | Availability |
|---|---|---|
| DAT508 / DAT507 | System date / conversion | Available (CTLSRC) |
| STC544 | Batch search (Cmd03) | Available (staged in _SUBPROGRAMS) |
| STC543 | Batch create (Cmd09, ADJTYP='7') | Available (staged in _SUBPROGRAMS) |
| SXM702 | Merge (Cmd07) | **Not found** -- Unable to determine from source code. |

### 16.2 Display Files

SXM701FM (SCRN1, SCRN2 window). MENUCTL supplies shared text records.

## 17. Error Handling

Compile-time ERR table (9 texts, all used). Indicator 21 highlights the batch field and
error line on SCRN1.

## 18. Security

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling
menu and IBM i object authority. In-program: user number gates pre-selection/creation
creator; SCHUAL gates the merge by school. SXM702 checks: Unable to determine from source
code.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu -- direct call] --> RPG[SXM701]
    RPG --> D508[DAT508]
    RPG --> D507[DAT507]
    RPG --> SRCH[STC544]
    RPG --> CRT[STC543]
    RPG --> MRG[SXM702 -- not staged]
```

| Caller | Callee | Purpose |
|---|---|---|
| SXM701 | DAT508 / DAT507 | Date utilities |
| SXM701 | STC544 | Batch search |
| SXM701 | STC543 | Batch create (type 7) |
| SXM701 | SXM702 | Merge (not staged) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SXM701[SXM701.RPG] --> DSPF[SXM701FM.DSPF]
    SXM701 --> MENUCTL[MENUCTL]
    SXM701 --> MENUPRF[MENUPRF]
    SXM701 --> SCHUALL1[SCHUALL1]
    SXM701 --> SCHUAL[SCHUAL]
    SXM701 --> SGMTRD[SGMTRD]
    SXM701 --> STCPRHL1[STCPRHL1]
    SXM701 --> STCPRH[STCPRH]
    SXM701 --> SXMGIDL2[SXMGIDL2]
```

## 21. Logical Architecture

Presentation: SXM701FM. Application: SXM701 (defaults, pre-selection, validation).
Delegation: STC544 (search), STC543 (create), SXM702 (merge). Data: STCPRH/STCPRHL1,
SXMGIDL2, SGMTRD, MENUPRF, SCHUAL/SCHUALL1, MENUCTL.

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1 | Process flow | section 5.2 |
| fig2 | Component dependency | section 20 |
| fig3 | Call hierarchy | section 19 |
| fig4 | ERD | sections 9A / 12.1.1 |

## 23. Technical Observations

### 23.1 Code Complexity

Low-medium -- linear command handling, no subroutines. The four-part pre-selection scan and
the repeated ERR,8 reuse are the notable points.

### 23.2 Notable Patterns

- +88 arithmetic month rollover.
- Indicator 11 as the "own NEW batch exists" latch.
- One error text (ERR,8) serving two distinct failures.

### 23.3 Missing Documentation

- SXM702 source and the SXMGIDL2 file definition are not staged.

### 23.4 Commented-out / removed code

- The ERR,6 message text mismatch (student-leave-relief wording on a type-7 check) suggests
  a copy from a sibling merge program; no commented code blocks found in the staged source.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| STCPRH | Available (staged in _SUBPROGRAMS) |
| STCPRHL1 | Available (staged in _SUBPROGRAMS) |
| SGMTRD | Available (staged in _SUBPROGRAMS) |
| MENUCTL | Available (staged in _SUBPROGRAMS) |
| MENUPRF | Available (staged in _SUBPROGRAMS) |
| SCHUAL | Available (staged in _SUBPROGRAMS) |
| SCHUALL1 | Available (staged in _SUBPROGRAMS) |
| SXMGIDL2 | Not found |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM701 | Available (staged in this folder) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available (staged in _SUBPROGRAMS) |
| STC543 | Available (staged in _SUBPROGRAMS) |
| STC544 | Available (staged in _SUBPROGRAMS) |
| SXM702 | **Not found** |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM701FM | Available (staged in this folder) |

### A.4 Printer Files

None.

### A.5 Summary

8 files, 6 programs, 1 display file. Not found: SXM702 and SXMGIDL2.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM701.RPG | 264 | 01_SOURCE_FILE\SXM701_Merge_Grade_Incentive_To_Adj_Batch\ (full text in staged source folder) |
| SXM701FM.DSPF | 85 | same folder |

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial FS for S497 (SXM701) from staged source, per S451-S500 build instructions |

## Appendix D: Program Call Matrix

### SXM701.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date | _SUBPROGRAMS |
| DAT507 | Date conversion | CTLSRC / _SUBPROGRAMS |
| STC544 | Batch search | _SUBPROGRAMS |
| STC543 | Batch create (type 7) | _SUBPROGRAMS |
| SXM702 | Merge incentives | Not found |

---

*End of SXM701 Functional Specification (Business View v2.0) -- Module S497*
# SXM699 -- Generate Exam Grade Incentive Rec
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

SXM699 is the menu-driven entry point of the exam grade incentive family. The user enters
an exam period (YYYYMM); the program lists every exam whose incentive rate record's
validity window covers that period and that does not yet have a generated incentive record
for the period; the user marks exams with 'X' (or Cmd06 to select all) and the program
calls SXM700CL once per marked exam with the internal exam number and period. All actual
record generation happens inside SXM700CL, which is not staged.

### 1.1 Source Files Analyzed

| File | Lines | Staged Path |
|---|---|---|
| SXM699.RPG | 256 | 01_SOURCE_FILE\SXM699_Generate_Exam_Grade_Incentive_Rec\ |
| SXM699CL.CLP | 22 | same folder |
| SXM699FM.DSPF | 82 | same folder |

### 1.2 Scope

Module S496 of the S451-S500 batch. Read-only against the rate/exam files; one delegated
write path (SXM700CL, not staged).

## 2. Program Overview

### 2.1 SXM699CL.CLP -- Controller (staged)

Retrieves the user profile, calls SGM580 (school type 'SCH', MINLVL=1, PRGNM='SXM699');
on CANCOD <> 'OK' ends silently; otherwise CALL SXM699 with no parameters.

### 2.2 SXM699.RPG -- Main Program

Single-threaded interactive program. Startup: chain MENUCTL; DATE10 + DAT507 to derive the
system date (CURDTE) and year/month (CURYM = CURDTE / 100). Main loop: EXFMT SCRN1, then
dispatch on the command key (Cmd01 return, Cmd06 select all, Cmd07 accept with period
validation, subfile scan, generation). Subroutines: NEWOPT (reload subfile) and LDSFLE
(window filter + exclusion filter + row writes).

### 2.3 SXM699FM.DSPF -- Display File

SCRN1: title 'Exam Grade Incentive Generation', Exam Period input (WEXMYM, YYYYMM),
subfile control (SFLSIZ 12 / SFLPAG 11), CF01/CF06/CF07. SCRN2: subfile rows -- SEL
(1A), YEXM (exam code), YXMNAM (exam name, yellow), YEXM# (hidden internal exam number).
SCRN3: footer with "Cmd 01 = Return", "Cmd 06 = Select All", "Cmd 07 = Accept" and the red
ERROR line.

## 3. Functional Specification

### 3.1 Period entry and validation

The user keys the Exam Period (YYYYMM). On Accept the program requires a non-zero period,
rejects a period later than the current system month, converts YYYYMM01 from YMD to DMY
(DAT507) for a calendar validity check (SGM525), and checks the year range (DAT506).

### 3.2 Eligible exam list (LDSFLE)

Reads SXMGIT sequentially from the beginning. A rate record is kept only when
SGTSYM <= entered period AND (SGTEYM = 0 OR SGTEYM >= entered period). For each kept rate,
the program chains SXMGIDL1 on (period, exam code); the subfile row is written ONLY when
that chain misses. The exam name comes from SGMEXML1 (miss => blank name, zero internal
number). Row counter capped at 50.

### 3.3 Selection and generation

Every row must be blank or 'X' (otherwise ERR,5). For each 'X' row, CALL SXM700CL with
the internal exam number and the period. Afterwards NEWOPT reloads the subfile for the same
period. SXM700CL internals: Unable to determine from source code.

### 3.4 Exit

Cmd01 sets LR and returns.

## 4. Logical Application Structure

One control record (MENUCTL) + one subfile screen set + two subroutines (NEWOPT, LDSFLE).
No work files, no batch jobs, no print chain.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

Menu -> (optional SXM699CL SGM580 gate) -> SXM699 startup (system date) -> SCRN1 ->
period validation -> LDSFLE builds the eligible list -> user marks rows -> Cmd07 ->
per-marked-row CALL SXM700CL -> reload -> repeat or Cmd01 exit.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Generate Exam Grade Incentive Rec] --> B{Call path}
    B -- via SXM699CL --> C{SGM580 School User check, minimum level 1}
    C -- not authorised --> D[Controller ends silently]
    C -- authorised --> E[SXM699 called with no parameters]
    B -- direct menu call --> E
    E --> F[SCRN1: Exam Period entry opens]
    F --> G{User action}
    G -- Cmd01 Return --> H[Exit module]
    G -- Cmd06 Select All --> I[Mark every subfile row X] --> F
    G -- Cmd07 Accept --> J{Period not blank and not later than system month and valid date and year in range}
    J -- no --> K[Error on screen, reload subfile] --> F
    J -- yes --> L{Subfile has rows?}
    L -- no --> M[Error: no records available for select] --> F
    L -- yes --> N{Every row blank or X?}
    N -- no --> O[Error: key in X to select] --> F
    N -- yes --> P[For each row marked X: call SXM700CL with exam number and period]
    P --> Q[Rebuild subfile for same period] --> F
```

## 6. Decision Logic

| Point | Test | Result |
|---|---|---|
| Period blank | WEXMYM = 0 | ERR,3, reload |
| Period vs system | WEXMYM > CURYM | ERR,7, reload |
| Calendar validity | SGM525 returns 'Y' | ERR,4, reload |
| Year range | DAT506 returns 'Y' | DAT506 text into ERROR field, reload |
| Rate window | SGTSYM <= period and (SGTEYM = 0 or >= period) | keep/skip rate |
| Exclusion | SXMGIDL1 (period, exam) chain | MISS => list the exam |
| Row mark | SEL blank or 'X' | else ERR,5 |
| Generation | SEL = 'X' | CALL SXM700CL |

## 7. State Transitions

The module holds no batch state. Indirect state change: a generated incentive record
(created inside SXM700CL) removes the exam from the eligible list on the next reload --
inferred from the exclusion filter; the write itself is Unable to determine from source
code (SXM700CL not staged).

## 8. Business Rules

### BR-001: Authentication Depends on the Call Path

When entered through the staged controller SXM699CL, the controller retrieves the IBM i
user profile (RTVUSRPRF) and calls SGM580 with school type 'SCH', minimum level 1 and
program name 'SXM699'; if the returned cancel code is not 'OK' the controller ends silently
without calling SXM699. When the menu calls SXM699 directly (the manifest's called
program), SXM699 itself performs NO authentication of its own -- authorisation is then
enforced by the calling menu and IBM i object authority.

Source: SXM699CL.CLP; SXM699.RPG (no entry parameter list, no SGM580 call).

### BR-002: Exam Period Is Required and Cannot Exceed the System Month

On Cmd07 the entered Exam Period (YYYYMM) must not be zero ("Exam Period must not be
blank.", ERR,3) and must not be greater than the current system year/month ("Exam Period
cannot greater than system month.", ERR,7). The period is converted from YYYYMMDD (day
forced to 01) via DAT507, checked for calendar validity by SGM525 ("Exam Period not
valid.", ERR,4) and for year-range validity by DAT506 (its error text is passed into the
screen error field on failure).

Source: SXM699.RPG lines 87-131; error table lines 250-256.

### BR-003: The Subfile Lists Only Exams Due for the Period Without an Existing Record

LDSFLE reads the incentive rate master (SXMGIT) and keeps a rate record only when its
validity window covers the entered period: records with start month (SGTSYM) later than
the period are skipped, and records with a non-zero end month (SGTEYM) earlier than the
period are skipped. Each kept rate record's exam code is then checked against the
incentive detail list (SXMGIDL1) keyed by (period, exam code): a row is added to the
selection subfile ONLY when that chain MISSES. The exam name is resolved from the exam
master (SGMEXML1); a miss leaves the name blank and the internal exam number zero.

Source: SXM699.RPG LDSFLE lines 203-244.

### BR-004: Only Rows Marked 'X' Are Generated

Any subfile row whose Sel field is not 'X' and not blank is rejected with "Please key in
X=SELECT and I=VIEW Detail only." (ERR,5). The error text mentions an 'I' (VIEW) option,
but the staged program contains no 'I' handling.

Source: SXM699.RPG lines 156-164; error table line 254.

### BR-005: Generation Calls SXM700CL Per Selected Exam

For each subfile row marked 'X', the program calls SXM700CL with the internal exam number
and the exam period. SXM700CL is NOT staged: what it writes, and its own validation, is
"Unable to determine from source code." The staged program contains no database write of
its own.

Source: SXM699.RPG lines 168-177. SXM700CL not found in staging.

### BR-006: Cmd06 Selects All Rows

Cmd06 walks every subfile row (up to 50) and sets Sel='X' on each row that exists, then
rewrites the subfile. Cmd01 returns to the menu.

Source: SXM699.RPG lines 75-83.

### BR-007: An Empty Eligible List Is Rejected

If the subfile holds no rows for the entered period, the program displays "No Records
available for select, please check." (ERR,6) and returns to the top without generating.

Source: SXM699.RPG lines 144-147.

### BR-008: After Generation the List Is Rebuilt

After the SXM700CL calls finish, NEWOPT -> LDSFLE rebuilds the subfile for the same period;
exams whose records were just generated no longer appear (their SXMGIDL1 chain now hits),
unless SXM700CL stores the generated records elsewhere -- Unable to determine from source
code (SXM700CL not staged).

Source: SXM699.RPG lines 178-179; NEWOPT lines 188-199.

## 9. User Stories

### US-001 | Secure access to the generation screen

**As a** school administration user, **I want** the module to check my School User
registration before opening, **so that** only authorised staff can trigger incentive
generation.

- When entered through SXM699CL, the controller calls SGM580 with school type 'SCH',
  minimum level 1 and program name 'SXM699'; a cancelled check ends the program silently.
- When the menu calls SXM699 directly, no in-program check occurs (menu-level authority
  applies).

### US-002 | Generate incentive records for selected exams in one period

**As a** school administration user, **I want** to enter an exam period and generate
incentive records for the exams I mark, **so that** teacher exam grade incentives are
created for that period.

- Period must not be blank; not later than the system month; valid calendar date; year in
  DAT506 range.
- Only exams whose rate window covers the period and that lack an existing record are
  listed.
- Each 'X' row triggers CALL SXM700CL with the internal exam number and period.

### US-003 | Select all exams with one command key

**As a** school administration user, **I want** Cmd06 to mark every listed exam, **so
that** generating a full period takes one key sequence.

### US-004 | Be told when no exams are eligible for a period

**As a** school administration user, **I want** a clear message when the period has no
exams due, **so that** I do not wait on an empty list.

### US-005 | Get clear guidance when a selection is rejected

**As a** school administration user, **I want** a clear error when I type anything other
than 'X', **so that** I know exactly how to mark rows. (The advertised 'I' option has no
handling in the staged source.)

### US-006 | Return to the menu without generating anything

**As a** school administration user, **I want** Cmd01 to leave immediately, **so that** I
can back out before accepting.

## 9A. Embedded ERD (Business View)

> **Module:** Generate Exam Grade Incentive Rec (SXM699CL / SXM699)
> **Physical Files:** SXMGIT, SXMGIDL1, SGMEXML1, MENUCTL, SXM699FM

### Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Grade Incentive Rate | SXMGIT | Exam code + rate validity window | Source of rate records; window filter decides which exams are eligible for the period |
| Exam Grade Incentive Detail List L1 | SXMGIDL1 | Exam period + exam code | "Already generated?" filter -- a hit suppresses the exam from the selection list |
| Exam Master | SGMEXML1 | Exam code | Resolves internal exam number and exam name for display and for the generation call |
| Screen Control | MENUCTL | Control record | Header/footer text for the screen |
| Selection Screen | SXM699FM | -- | Display file (SCRN1/SCRN2/SCRN3) |

### Entity Definitions

#### 9A.1 Exam Grade Incentive Rate (SXMGIT)

Definition not staged in this folder; fields below are those referenced by the staged
program logic.

| Field | Type | Business meaning |
|---|---|---|
| SGTEXM | char(8) | Exam code the rate applies to |
| SGTSYM | packed(6) | Rate validity start month (YYYYMM) |
| SGTEYM | packed(6) | Rate validity end month (YYYYMM); 0 = open-ended |
| SGTPRA | packed(5,2) | Per-student incentive percentage (displayed in companion enquiry SXM716) |
| SGTPSA | packed(5,2) | Per-student incentive amount (displayed in companion enquiry SXM716) |
| SGTUDT | packed(8) | Last update date (displayed in companion enquiry SXM716) |

#### 9A.2 Exam Grade Incentive Detail List L1 (SXMGIDL1)

| Field | Type | Business meaning |
|---|---|---|
| (key part 1) | packed(6) | Exam period (YYYYMM) -- matched against the entered period |
| (key part 2) | char(8) | Exam code -- matched against the rate record's exam code |

A chain HIT means an incentive record already exists for that period + exam, so the exam is
excluded from the selection subfile. Full field list: Unable to determine from source code.

#### 9A.3 Exam Master (SGMEXML1)

| Field | Type | Business meaning |
|---|---|---|
| SGTEXM (key) | char(8) | Exam code |
| SXMNUM | numeric | Internal exam number -- passed to the generation program |
| SXMNAM | char(40) | Exam name -- shown in the subfile |

#### 9A.4 Screen Control (MENUCTL) and Selection Screen (SXM699FM)

MENUCTL supplies the CTLCTR/CTLSCR text records. SXM699FM defines SCRN1 (Exam Period
input, subfile control, 11 rows/page), SCRN2 (subfile row: Sel, exam code, exam name,
hidden internal exam number) and SCRN3 (command footer and red error line).

### Relationship Descriptions

- An **Exam Grade Incentive Rate** belongs to one **Exam Master** entry (by exam code) and
  defines a validity window in months.
- The entered **exam period** must fall inside a rate's window for the exam to be offered.
- The **Exam Grade Incentive Detail List L1** records which (period, exam) combinations
  already have generated records; those are excluded.
- On Accept, the internal exam number and period go to SXM700CL, which creates the
  **Generated Incentive Record** -- structure Unable to determine from source code.

### Key Design Notes

1. The rate master is read sequentially with a window filter -- not keyed access.
2. The exclusion filter is a negative chain (write row only on MISS) -- inverted logic.
3. Rows are capped at 50 in both loops.
4. The program never writes; SXM700CL does all writes.

### Figure 4 -- ERD (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE_INCENTIVE_RATE ||--o{ EXAM_GRADE_INCENTIVE_DETAIL_LIST : "rates apply to"
    EXAM_MASTER ||--o{ EXAM_GRADE_INCENTIVE_RATE : "priced by"
    EXAM_MASTER ||--o{ EXAM_GRADE_INCENTIVE_DETAIL_LIST : "incentivised by"
    EXAM_GRADE_INCENTIVE_DETAIL_LIST ||--|| GENERATED_INCENTIVE_RECORD : "excludes exams with"
    EXAM_MASTER {
        string ExamCode
        string ExamName
        string InternalExamNumber
    }
    EXAM_GRADE_INCENTIVE_RATE {
        string ExamCode
        number StartMonth
        number EndMonth
        number PerStudentPercent
        number PerStudentAmount
    }
    EXAM_GRADE_INCENTIVE_DETAIL_LIST {
        number ExamPeriod
        string ExamCode
    }
    GENERATED_INCENTIVE_RECORD {
        note "written by SXM700CL -- not staged"
    }
```

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | (entry) | SXM699CL path | SGM580 school user check, min level 1 | Controller ends silently (direct-call path has no check) |
| V-002 | SCRN1 | Exam Period (WEXMYM) | Not zero | "Exam Period must not be blank." |
| V-003 | SCRN1 | Exam Period vs system month | Not greater than current YYYYMM | "Exam Period cannot greater than system month." |
| V-004 | SCRN1 | Exam Period | Calendar-valid date (SGM525) | "Exam Period not valid." |
| V-005 | SCRN1 | Exam Period | Year within DAT506 range | DAT506 error text shown |
| V-006 | SCRN1 | Subfile | At least one eligible exam row | "No Records available for select, please check." |
| V-007 | SCRN2 | Sel column | Blank or 'X' only | "Please key in X=SELECT and I=VIEW Detail only." |

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Exam period (WEXMYM) | Input field | Generation target period |
| Eligible exam subfile | Subfile | Exams due for the period without an existing record |
| Selection flag (SEL) | Field | 'X' marks a row for generation |
| Generation delegate | Program call | SXM700CL(exam number, period) |

## 12. Database Analysis

### 12.1 SXMGIT -- Exam Grade Incentive Rate Master

Read sequentially (READ with EOF indicator 67). Window filter on SGTSYM/SGTEYM against the
entered period. File definition not staged.

### 12.2 SXMGIDL1 -- Exam Grade Incentive Detail List L1

Keyed CHAIN on (WEXMYM, SGTEXM). Hit => exam excluded. File definition not staged.

### 12.3 SGMEXML1 -- Exam Master

Keyed CHAIN on SGTEXM. Provides SXMNUM (internal exam number) and SXMNAM (exam name).
File definition not staged.

### 12.4 MENUCTL -- Screen Control

Keyed CHAIN on '1'. Supplies CTLCTR/CTLSCR text. Staged in _SUBPROGRAMS.

### 12.1.1 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_GRADE_INCENTIVE_RATE ||--o{ EXAM_GRADE_INCENTIVE_DETAIL_LIST : "rates apply to"
    EXAM_MASTER ||--o{ EXAM_GRADE_INCENTIVE_RATE : "priced by"
    EXAM_MASTER ||--o{ EXAM_GRADE_INCENTIVE_DETAIL_LIST : "incentivised by"
    EXAM_MASTER {
        string ExamCode
        string ExamName
        string InternalExamNumber
    }
```

## 13. Data Flow

User keys period -> window filter on SXMGIT -> exclusion chain on SXMGIDL1 -> name
resolution on SGMEXML1 -> subfile -> user marks rows -> SXM700CL(exam number, period) per
marked row -> reload.

## 14. User Interface Analysis

### SCRN1 -- Generate Exam Grade Incentive Generation

- Exam Period (WEXMYM): required input, format YYYYMM, error-highlighted on indicator 22.
- Subfile control: 11 data rows per page, cleared when indicator 50.
- Keys: Cmd01 Return, Cmd06 Select All, Cmd07 Accept.

### SCRN2 -- Exam Selection Subfile

Columns: Sel (input, 1 char), Exam Code (output, yellow name), hidden internal exam number.

### SCRN3 -- Command Footer

"Cmd 01 = Return / Cmd 06 = Select All / Cmd 07 = Accept"; red ERROR line (60 chars).

## 15. Reports

None -- no print chain in this module.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User auth gate (via SXM699CL) | Available (staged in _SUBPROGRAMS) |
| DATE10 | System date with century | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| SGM525 | Date validity check | Available (staged in _SUBPROGRAMS) |
| DAT506 | Date year-range check | Available (staged in _SUBPROGRAMS) |
| SXM700CL | Incentive record generation | **Not found** -- internals Unable to determine from source code. |

### 16.2 Display Files

SXM699FM (SCRN1/SCRN2/SCRN3). MENUCTL supplies shared text records.

## 17. Error Handling

All errors are shown in the SCRN3 red ERROR field from the compile-time ERR table (7
texts; 5 used). Indicators 22 (period error highlight) and 23 (selection error) gate
screen emphasis. Indicator 23 has no matching field in the staged DSPF -- effect Unable to
determine from source code.

## 18. Security

| Aspect | Implementation |
|---|---|
| Controller path | SXM699CL: RTVUSRPRF + SGM580 ('SCH', MINLVL=1, PRGNM='SXM699'); silent exit on failure |
| Direct-call path | Manifest calls SXM699 directly; no CLP wrapper on this path -- authorisation enforced by the calling menu and IBM i object authority |
| In-module authority | None; all writes delegated to SXM700CL (not staged) |

The staged CLP passes PRGNM='SXM699' -- same as the called program (no quirk).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> CLP[SXM699CL]
    MENU -. direct call .-> RPG[SXM699]
    CLP --> AUTH[SGM580]
    CLP --> RPG
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> D525[SGM525]
    RPG --> D506[DAT506]
    RPG --> GEN[SXM700CL -- not staged]
```

| Caller | Callee | Purpose |
|---|---|---|
| SXM699CL | SGM580 | Auth gate |
| SXM699CL | SXM699 | Main program |
| SXM699 | DATE10 / DAT507 / SGM525 / DAT506 | Date utilities |
| SXM699 | SXM700CL | Generation (per selected exam) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SXM699[SXM699.RPG] --> DSPF[SXM699FM.DSPF]
    SXM699 --> MENUCTL[MENUCTL]
    SXM699 --> SXMGIT[SXMGIT]
    SXM699 --> SXMGIDL1[SXMGIDL1]
    SXM699 --> SGMEXML1[SGMEXML1]
    SXM699CL[SXM699CL.CLP] --> SXM699
    SXM699CL --> SGM580[SGM580]
```

## 21. Logical Architecture

Presentation layer: SXM699FM subfile screen. Application layer: SXM699 (selection logic).
Delegation layer: SXM700CL (generation, not staged). Data layer: SXMGIT, SXMGIDL1,
SGMEXML1, MENUCTL.

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1 | Process flow | section 5.2 |
| fig2 | Component dependency | section 20 |
| fig3 | Call hierarchy | section 19 |
| fig4 | ERD | sections 9A / 12.1.1 |

## 23. Technical Observations

### 23.1 Code Complexity

Low -- one main loop, two subroutines, ~250 lines. The inverted exclusion chain (write row
only on chain MISS) is the only non-obvious logic.

### 23.2 Notable Patterns

- CURYM derived by integer division (CURDTE / 100).
- Window filter expressed as two skip tests on SGTSYM/SGTEYM.
- Both loops hard-capped at 50 rows (Do SAVRRN YRRN 50).

### 23.3 Missing Documentation

- SXM700CL source and the generated-record file definition are not staged.
- SXMGIT/SXMGIDL1/SGMEXML1 file definitions are not staged in this folder.

### 23.4 Commented-out / removed code

- None found in the staged SXM699.RPG (only banner comments).
- Indicator 23 is set on a selection error but has no matching field in SXM699FM.DSPF.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| MENUCTL | Available (staged in _SUBPROGRAMS) |
| SXMGIT | Not found (not staged in this folder or _SUBPROGRAMS) |
| SXMGIDL1 | Not found |
| SGMEXML1 | Not found |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM699 | Available (staged in this folder) |
| SXM699CL | Available (staged in this folder) |
| SGM580 | Available (staged in _SUBPROGRAMS) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| DAT506 | Available (staged in _SUBPROGRAMS) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| SXM700CL | **Not found** |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM699FM | Available (staged in this folder) |

### A.4 Printer Files

None.

### A.5 Summary

4 files, 8 programs, 1 display file. The only Not-found dependency is SXM700CL (the
generation delegate) plus the three SXM data files whose definitions are not staged.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM699.RPG | 256 | 01_SOURCE_FILE\SXM699_Generate_Exam_Grade_Incentive_Rec\ (full text in staged source folder) |
| SXM699CL.CLP | 22 | same folder |
| SXM699FM.DSPF | 82 | same folder |

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial FS for S496 (SXM699) from staged source, per S451-S500 build instructions |

## Appendix D: Program Call Matrix

### SXM699CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Auth gate | _SUBPROGRAMS |
| SXM699 | Main program | this folder |

### SXM699.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date | CTLSRC / _SUBPROGRAMS |
| DAT507 | Date conversion | CTLSRC / _SUBPROGRAMS |
| SGM525 | Date validity | _SUBPROGRAMS |
| DAT506 | Year range | _SUBPROGRAMS |
| SXM700CL | Generation per selected exam | Not found |

---

*End of SXM699 Functional Specification (Business View v2.0) -- Module S496*
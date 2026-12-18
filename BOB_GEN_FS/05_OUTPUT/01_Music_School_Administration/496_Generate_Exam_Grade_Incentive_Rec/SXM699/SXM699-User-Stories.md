# Generate Exam Grade Incentive Rec
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the Generate Exam Grade Incentive Rec module (S496, SXM699/SXM699CL),
written in plain business language. Each story's acceptance criteria are traceable to the
staged source (SXM699.RPG, SXM699CL.CLP, SXM699FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S496 -- Generate Exam Grade Incentive Rec |
| Primary Program | SXM699 |
| Controller | SXM699CL (staged; manifest calls SXM699 directly -- both paths documented) |
| Menu | Exam / Teacher Payroll area -- exact menu option number not confirmed from source code |
| Access Level | School User account, minimum level 1 (via SXM699CL/SGM580 on the controller path) |
| Source Files | 01_SOURCE_FILE\SXM699_Generate_Exam_Grade_Incentive_Rec\ (SXM699.RPG, SXM699CL.CLP, SXM699FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and period control | US-001, US-004 |
| Epic 2: Selection and generation | US-002, US-003, US-005 |
| Epic 3: Exit | US-006 |

## How to Access This Module

From the Music School Administration menu, select the option for Generate Exam Grade
Incentive Rec. On the controller path the system checks the user's School User registration
(SGM580, minimum level 1) before the screen opens.

---

## Epic 1: Access and period control

### US-001 | Secure access to the generation screen

**As a** school administration user,
**I want** the module to check my School User registration before opening,
**so that** only authorised staff can trigger incentive generation.

#### Acceptance Criteria

- When entered through SXM699CL, the controller calls SGM580 with school type 'SCH',
  minimum level 1 and program name 'SXM699'; a cancelled check ends the program silently.
- When the menu calls SXM699 directly, no in-program check occurs (menu-level authority
  applies).
- Source: SXM699CL.CLP lines 16-21.

### US-004 | Be told when no exams are eligible for a period

**As a** school administration user,
**I want** a clear message when the period I enter has no exams due for generation,
**so that** I do not wait on an empty list or re-run pointlessly.

#### Acceptance Criteria

- After Accept, if the subfile has no rows, the message "No Records available for select,
  please check." is shown and the screen stays open.
- Source: SXM699.RPG lines 144-147 (N51 test, ERR,6).

---

## Epic 2: Selection and generation

### US-002 | Generate incentive records for selected exams in one period

**As a** school administration user,
**I want** to enter an exam period and generate incentive records for the exams I mark,
**so that** teacher exam grade incentives are created for that period.

#### Acceptance Criteria

- The exam period (YYYYMM) must not be blank; otherwise "Exam Period must not be blank."
- The period must not be later than the current system month; otherwise "Exam Period
  cannot greater than system month."
- The period must be a valid calendar date (SGM525) and within the DAT506 year range.
- Only exams whose incentive rate record's validity window (start month through end month,
  0 = open-ended) covers the entered period are listed.
- Exams that already have an incentive record for the period are not listed.
- For each exam marked 'X', SXM700CL is called with the exam's internal number and the
  period; the staged program performs no writes itself.
- Source: SXM699.RPG lines 87-131 (validation), LDSFLE lines 203-244 (window filter and
  detail-list exclusion), lines 168-177 (CALL SXM700CL).

### US-003 | Select all exams with one command key

**As a** school administration user,
**I want** Cmd06 to mark every listed exam,
**so that** generating a full period takes one key sequence.

#### Acceptance Criteria

- Cmd06 sets Sel='X' on every existing subfile row (up to 50 rows) and refreshes the list.
- Source: SXM699.RPG lines 75-83.

### US-005 | Get clear guidance when a selection is rejected

**As a** school administration user,
**I want** a clear error when I type anything other than 'X' in the Sel column,
**so that** I know exactly how to mark rows.

#### Acceptance Criteria

- Any Sel value other than blank or 'X' triggers "Please key in X=SELECT and I=VIEW Detail
  only." and returns to the top of the screen.
- Note: the advertised 'I' (VIEW) option has no handling in the staged source.
- Source: SXM699.RPG lines 156-164; error table line 254.

---

## Epic 3: Exit

### US-006 | Return to the menu without generating anything

**As a** school administration user,
**I want** Cmd01 to leave the module immediately,
**so that** I can back out before accepting.

#### Acceptance Criteria

- Cmd01 exits the program without calling SXM700CL for any row.
- Source: SXM699.RPG line 70 (KA GOTO END).

---

## Known Gaps and Business Risks

- SXM700CL (the generation program) is NOT staged: what it validates and writes is
  "Unable to determine from source code."
- The 50-row cap on both selection loops may silently truncate large periods.
- The ERR,5 text advertises an 'I' = VIEW option that does not exist in the staged code.

## Considerations for Modernisation

- Consolidate the two call paths (CLP-gated vs direct) into one secured entry point.
- Paginate or raise the subfile cap; implement or remove the 'I' option.

---

*End of SXM699 User Stories (Business View v2.0)*
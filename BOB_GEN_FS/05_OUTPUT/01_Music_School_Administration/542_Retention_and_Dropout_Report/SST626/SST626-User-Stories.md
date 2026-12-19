# Retention and Dropout Report
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Retention and Dropout Report** module (S542, primary program
SST626). Roles are expressed in plain business terms. Each acceptance criterion is
testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S542 -- Retention and Dropout Report |
| Primary Program | SST626 (panel) with batch companion chain SST627JQ / SST627 and report programs SST634/635/636/637/629/630/631/748 (not staged) |
| Controller | SST626CL (allocates working-file members, submits the batch job) |
| Menu | Retention and Dropout Report (screen title "School Retention Report") |
| Access Level | SCHUCT entry gate: listed users are passed to SGM580 (program 'SST626', group 'SCH', min level 9) and the panel exits; unlisted users proceed with a base-access check (ERR16) unless subscription level A |
| Source Files | 01_SOURCE_FILE\SST626_Retention_and_Dropout_Report\ (SST626CL.CLP, SST626.RPG, SST626FM.DSPF, SST627.RPG, SST627JQ.CLP) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Request the retention/dropout reports | US-001, US-002, US-003, US-004 |
| Epic 2: Batch submission and output | US-005 |

## How to Access This Module

Menu: Retention and Dropout Report. The screen shows School, Course Unit, Start From
Commencement Month, Report Month As At (defaults to the current year-month), five
report selection flags (X), Run at Date and Run at Time, plus the command line (Cmd01
Return, Cmd02 Multi School, Cmd04 Multi Course Unit, Cmd07 Accept Selections).

## Epic 1: Request the retention/dropout reports

### US-001 | Request retention/dropout reports for a period with school and course unit scope

As a school administration user,
I want to define a period (Start From Commencement Month and Report Month As At) and
optionally restrict the reports to a school and a course unit, and accept,
So that the retention/dropout statistics are produced for exactly that scope and
period.

Acceptance Criteria:
- The Report Month As At defaults to the current system year-month; both months must
  be non-blank, valid YYYYMM values (ERR09-ERR12).
- The As-At month must be later than the commencement month (ERR13) and the period
  must not exceed 12 months (ERR14).
- A school that does not exist is rejected with "School selected does not exist." and
  a course unit that does not exist with "Course unit selected does not exist."
  (ERR01, ERR02).
- The selected course unit's course code must not appear on the course control list
  (ERR18), and the user must have base access to the course unit's base unless the
  user's subscription level is A (ERR16).
- A blank school means all authorised schools and a blank course unit means all
  (BR-006, BR-007); the batch job expands blank selections (BR-013).

### US-002 | Multi-select schools or course units

As a school administration user,
I want to pick several schools or several course units instead of typing one,
So that the reports cover exactly the schools/course units I choose.

Acceptance Criteria:
- Cmd02 opens the multi-school selection screen (SST632) and Cmd04 opens the
  multi-course-unit selection screen (SST633); both write their selections to the
  working lists used by the batch job.
- After selection the panel shows the multi-selected state and the corresponding
  single-entry field is write-protected.

### US-003 | Choose which of the five reports to produce

As a school administration user,
I want to mark one or more of the five reports with X,
So that only the reports I need are produced.

Acceptance Criteria:
- The five reports are: 1. Active Students Count By Course Unit; 2. Active Students
  Count By Course Unit (Termly); 3. Active Students Count By Teacher Number;
  4. Dropout By Course Unit (Last 3 months); 5. Dropout By Teacher Number (Last 3
  months).
- At least one report flag must be X -- otherwise "At least one report must be
  selected." (ERR03).
- The batch job produces the selected reports in the fixed sequence defined by the
  job wrapper (retention reports 1/2 first, then report 3, then dropout reports 4/5)
  (BR-017).

### US-004 | Schedule the reports for a later run date and time

As a school administration user,
I want to enter a run-at date and time,
So that the report job runs when I schedule it rather than immediately.

Acceptance Criteria:
- Run at Date and Run at Time are both optional. When a date is entered it must be a
  valid calendar date and not earlier than the current date (ERR05, ERR06) and the
  time must be a valid HH:MM:SS, non-zero, and not earlier than the current time on
  the same day (ERR07, ERR08).
- When a valid run-at date/time is present the CL wrapper schedules the job with
  SCDDATE/SCDTIME; otherwise the job runs immediately (BR-016).

## Epic 2: Batch submission and output

### US-005 | Receive the reports as a batch job without tying up the workstation

As a school administration user,
I want the reports computed and printed in the background,
So that my workstation is released as soon as I accept.

Acceptance Criteria:
- The CL wrapper submits a single job (RET_RPT) to the run queue resolved from the
  menu control utility (queue reference 9322) and announces it with a job-queue
  message (BR-016).
- The batch job applies the period as a class commencement date window on the class
  master and extracts the matching class records for the selected scope before
  running the reports (BR-014, BR-015).
- The panel returns to the menu immediately after submission; no on-screen completion
  confirmation exists (Known Gaps).
- All working-file members are released by the batch job on completion (BR-019).

## Known Gaps and Business Risks

- The five report programs (SST634/635/636/637/629/630/631/748) are not staged; the
  report content and layout cannot be verified from source.
- The SCHUCT entry gate (SGM580 call followed by panel exit for listed users) and the
  school-authorisation gate (ERR15, commented-out SGM527 call) cannot be fully
  traced; see the Business Rules Wiki.
- File layouts (DDS) for the master and working files are outside this module's
  staged source set.

## Considerations for Modernisation

- Re-activate or replace the commented school-authorisation check so ERR15 is
  enforced deterministically.
- Make the SCHUCT/SGM580 entry gate's intent explicit and documented.
- Surface spool status (ready/failed) back to the requesting user.
- Replace working-file members with a parameter object and the OPNQRYF query-file
  pattern with a parameterised query.

---

*End of SST626 User Stories -- Business View v2.0, module S542.*

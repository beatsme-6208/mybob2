# Student Retention to Extension Courses
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Student Retention to Extension Courses** module (S543,
primary program SST693). Roles are expressed in plain business terms. Each
acceptance criterion is testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S543 -- Student Retention to Extension Courses |
| Primary Program | SST693 (panel) with batch companion chain SST694JQ / SST627 (shared) / SST694 and report programs SST695-699 (not staged) |
| Controller | SST693CL (allocates working-file members, submits the batch job) |
| Menu | Student Retention to Extension Courses |
| Access Level | SCHUCT entry gate: listed users are passed to SGM580 (group 'SCH', min level 9, program 'SST693') and the panel exits; unlisted users proceed with a base-access check (ERR19) unless subscription level A |
| Source Files | 01_SOURCE_FILE\SST693_Retention_To_Extension_Crses\ (SST693CL.CLP, SST693.RPG, SST693FM.DSPF, SST694.RPG, SST694JQ.CLP) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Request the retention-to-extension reports | US-001, US-002, US-003, US-004 |
| Epic 2: Batch submission and output | US-005, US-006 |

## How to Access This Module

Menu: Student Retention to Extension Courses. The screen shows School, Course
Unit, Teacher #, Commencement Month, Student End Month (defaults to the current
year-month), four report selection flags (X), Run at Date and Run at Time, plus
the command line (Cmd01 Return, Cmd02 Multi School, Cmd04 Multi Course Unit,
Cmd06 Search Teacher#, Cmd07 Accept Selections).

## Epic 1: Request the retention-to-extension reports

### US-001 | Request retention-to-extension reports for a period with scope

As a school administration user,
I want to define a Commencement Month and a Student End Month and optionally
restrict the reports to a school and a course unit, and accept,
So that the reports show how many students completing classes in that period go
on to take extension (advancement) courses.

Acceptance Criteria:
- The Student End Month defaults to the current system year-month; both months
  must be non-blank, valid YYYYMM values (ERR09-ERR12).
- The Student End Month must be later than the Commencement Month (ERR13) and
  the period must not exceed 12 months (ERR14).
- A school that does not exist is rejected with "School selected does not
  exist." and a course unit that does not exist with "Course unit selected does
  not exist." (ERR01, ERR02).
- The selected course unit's course code must not appear on the course control
  list (ERR18), and the user must have base access to the course unit's base
  unless the user's subscription level is A (ERR19).
- A blank school means all authorised schools and a blank course unit means all
  (BR-006, BR-007); the batch job expands blank selections (BR-012).

### US-002 | Multi-select schools or course units

As a school administration user,
I want to pick several schools or several course units instead of typing one,
So that the reports cover exactly the schools/course units I choose.

Acceptance Criteria:
- Cmd02 opens the multi-school selection screen (SST632) and Cmd04 opens the
  multi-course-unit selection screen (SST633); both write their selections to
  the working lists used by the batch job.
- After selection the panel shows the multi-selected state and the
  corresponding single-entry field is write-protected.

### US-003 | Restrict the reports to one teacher

As a school administration user,
I want to enter a Teacher # to limit the analysis,
So that the reports cover only that teacher's classes.

Acceptance Criteria:
- The Teacher # is optional (blank = all teachers). When entered it must exist
  in the teacher master -- otherwise "Teacher # is not valid." (ERR16) is shown.
- When valid, the teacher's name is displayed beside the number.
- In the batch job, classes whose schedule shows a different teacher are
  excluded when a Teacher # was entered (BR-015).

### US-004 | Choose which of the four reports to produce

As a school administration user,
I want to mark one or more of the four reports with X,
So that only the reports I need are produced.

Acceptance Criteria:
- The four reports are: 1. Details report; 2. Summary report by school,
  teachers; 3. Summary report by teacher; 4. Summary report by course unit to,
  School.
- At least one report flag must be X -- otherwise "At least one report must be
  selected." (ERR03).
- The batch job produces the selected reports in the fixed sequence defined by
  the job wrapper (report 1 details first, then the summary build and reports
  2/3/4) (BR-019).

## Epic 2: Batch submission and output

### US-005 | Schedule the reports for a later run date and time

As a school administration user,
I want to enter a run-at date and time,
So that the report job runs when I schedule it rather than immediately.

Acceptance Criteria:
- Run at Date and Run at Time are both optional. When a date is entered it must
  be a valid calendar date and not earlier than the current date (ERR05, ERR06)
  and the time must be a valid HH:MM:SS, non-zero, and not earlier than the
  current time on the same day (ERR07, ERR08).
- When a valid run-at date/time is present the CL wrapper schedules the job with
  SCDDATE/SCDTIME; otherwise the job runs immediately (BR-018).

### US-006 | Receive the reports as a batch job without tying up the workstation

As a school administration user,
I want the reports computed and printed in the background,
So that my workstation is released as soon as I accept.

Acceptance Criteria:
- The CL wrapper submits a single job (SST694JQ) to the run queue resolved from
  the menu control utility (queue reference 8228) and announces it with a
  job-queue message (BR-018).
- The batch job extracts the classes commencing in the Commencement Month,
  collects the students whose enrolment ended in the Student End Month, and
  records up to three advancement matches per student before running the
  reports (BR-013, BR-014, BR-016).
- The panel returns to the menu immediately after submission; no on-screen
  completion confirmation exists (Known Gaps).
- All working-file members are released by the batch job on completion (BR-021).

## Known Gaps and Business Risks

- The four report programs (SST695/696/697/698/699) are not staged; the report
  content and layout cannot be verified from source.
- The SCHUCT entry gate (SGM580 call followed by panel exit for listed users)
  and the school-authorisation gate (ERR15, commented-out SGM527 call) cannot be
  fully traced; see the Business Rules Wiki.
- The SGMCUA advance-detail loop is commented out; its intended contribution to
  the advancement lookup is uncertain.
- The Cmd06 Search Teacher # command has no visible handler in the staged RPG.
- File layouts (DDS) for the master and working files are outside this module's
  staged source set.

## Considerations for Modernisation

- Re-activate or replace the commented school-authorisation check so ERR15 is
  enforced deterministically.
- Make the SCHUCT/SGM580 entry gate's intent explicit and documented.
- Implement or remove Cmd06; decide the fate of the commented SGMCUA block.
- Surface spool status (ready/failed) back to the requesting user.
- Replace working-file members with a parameter object and the OPNQRYF
  query-file pattern with parameterised queries.

---

*End of SST693 User Stories -- Business View v2.0, module S543.*

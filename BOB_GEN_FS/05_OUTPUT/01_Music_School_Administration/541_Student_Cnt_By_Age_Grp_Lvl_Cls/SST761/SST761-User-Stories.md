# Student Cnt By Age Grp/Lvl/Cls Typ
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Student Cnt By Age Grp/Lvl/Cls Typ** module (S541, primary
program SST761). Roles are expressed in plain business terms. Each acceptance criterion
is testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S541 -- Student Cnt By Age Grp/Lvl/Cls Typ |
| Primary Program | SST761 (panel) with batch companion chain SST762JQ / SST762 |
| Controller | SST761CL (allocates working-file members, submits the batch job) |
| Menu | Student Cnt By Age Grp/Lvl/Cls Typ (report title "Student Count By Age Group/Level/Class Type") |
| Access Level | No SGM580/GETUSR call in the CL wrapper; a per-school authorisation rule (ERR09) exists in the panel but its upstream call is commented out in staged source |
| Source Files | 01_SOURCE_FILE\SST761_Student_Cnt_By_Age_Grp_Lvl_Cls\ (SST761CL.CLP, SST761.RPG, SST761FM.DSPF, SST762JQ.CLP, SST762.RPG, SST762RP.PRTF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Request the student count report | US-001, US-002, US-003 |
| Epic 2: Batch submission and output | US-004, US-005 |

## How to Access This Module

Menu: Student Cnt By Age Grp/Lvl/Cls Typ. The screen shows Report Month (defaults to the
current year-month), School, Course Code, Run at Date and Run at Time, plus the command
line (Cmd01 Return, Cmd02 Multi School, Cmd04 Multi Course Code, Cmd07 Accept).

## Epic 1: Request the student count report

### US-001 | Request a student count report by age group, level and class type

As a school administration user,
I want to enter a report month and optionally restrict the report to a school and a
course code, and accept,
So that the student count by age group, level and class type is produced for exactly
that scope.

Acceptance Criteria:
- The report month defaults to the current system year-month and can be changed; a blank
  month is rejected with "Report month must not be blank !" and a bad format with
  "Report month must be in YYYYMM format." (BR-001, BR-002).
- A school that does not exist is rejected with "School selected does not exist." and a
  course code that does not exist with "Course code selected does not exist." (BR-003,
  BR-004).
- A blank school means all schools (BR-008) and a blank course code means all courses
  (BR-009); the selected schools and courses are stored to the working lists before the
  job is submitted.
- On Accept, one batch job is submitted carrying the report month and the working-file
  member (BR-010).

### US-002 | Multi-select schools or course codes

As a school administration user,
I want to pick several schools or several course codes instead of typing one,
So that the report covers exactly the schools/courses I choose.

Acceptance Criteria:
- Cmd02 opens the multi-school selection screen (SST632) and Cmd04 opens the
  multi-course-code selection screen (SST640); both write their selections to the
  working lists used by the batch job.
- After selection the panel shows the multi-selected state and Accept reports the
  selected schools/courses (BR-008, BR-009).

### US-003 | Schedule the report for a later run date and time

As a school administration user,
I want to enter a run-at date and time,
So that the report job runs when I schedule it rather than immediately.

Acceptance Criteria:
- Run at Date and Run at Time are both optional. When a date is entered it must be a
  valid calendar date and not earlier than the current date (ERR03, ERR04) and the
  time must be a valid HH:MM:SS, non-zero, and not earlier than the current time on
  the same day (ERR05, ERR06).
- When a valid run-at date/time is present the CL wrapper schedules the job with
  SCDDATE/SCDTIME; otherwise the job runs immediately (BR-010).
- If no run-at date is given, the run-at time must be zero; otherwise
  "Run at Time can only be 0 if the Run at Date is blank." (BR-007).

## Epic 2: Batch submission and output

### US-004 | Receive the report as a batch job without tying up the workstation

As a school administration user,
I want the count computed and printed in the background,
So that my workstation is released as soon as I accept.

Acceptance Criteria:
- The CL wrapper submits a single job (SST762JQ) to the run queue resolved from the
  menu control utility (queue reference 8228) and announces it with a job-queue message
  (BR-010).
- The panel returns to the menu immediately after submission; no on-screen print
  confirmation exists (Known Gaps).

### US-005 | Get a correct count by age group, level and class type

As a school administration user,
I want the report to count students correctly,
So that the figures I print are reliable.

Acceptance Criteria:
- The batch job uses the entered report month, or the current system year-month when the
  month was blank (BR-011).
- Only enrolment rows that carry an age group are counted (BR-013); in-movement rows are
  counted only for statuses NWI, RJN, ACT and COV, while out-movement rows are counted
  for every status (BR-014).
- The report prints one section per enrolment status and, per course code, buckets the
  counts by age group (Children/Teenager/Adult), class type (Individual/Group) and level
  (00-08, with 09 and above rolled into 09), with level totals CT/TT/AT (BR-015, BR-016).
- The report header reads "For <month name> <year>" and the report ends with
  "**** END OF REPORT ****" (BR-017).

## Known Gaps and Business Risks

- The per-school authorisation rule (ERR09) has its upstream call (SGM527) commented out
  in the staged source while its indicator gate remains active; whether users are really
  restricted to authorised schools cannot be determined from the staged files.
- No completion message reaches the user; the job is fire-and-forget.
- SST632/SST640 selection limits and SENENR/SGMCCTL1/TBLSTR layouts are outside this
  module's staged source set.

## Considerations for Modernisation

- Re-activate or replace the commented school-authorisation check so ERR09 is enforced
  deterministically.
- Surface spool status (ready/failed) back to the requesting user.
- Replace working-file members with a parameter object and the scheduled CLP with a
  single report service.

---

*End of SST761 User Stories -- Business View v2.0, module S541.*

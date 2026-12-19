# Active Student By Sch/Base/Course
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Active Student By Sch/Base/Course** module (S544,
primary program SST912). Roles are expressed in plain business terms. Each
acceptance criterion is testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S544 -- Active Student By Sch/Base/Course |
| Primary Program | SST912 (panel) with batch chain SST913JQ / SST914 (school list, not staged) / SST913 (report) |
| Controller | SST912CL (calls the panel, submits the batch job) |
| Menu | Active Student By Sch/Base/Course (screen title "Active Student Count By Sch/Base/Course") |
| Access Level | No panel/CL entry gate (menu-level and object authority only); the report applies a base-access filter (SCHCPD) for users not on SCHUCT with subscription level other than A |
| Source Files | 01_SOURCE_FILE\SST912_Active_Student_By_Sch_Base_Course\ (SST912CL.CLP, SST912.RPG, SST912FM.DSPF, SST913.RPG, SST913JQ.CLP, SST913RP.PRTF, SST913R2.PRTF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Request the report | US-001, US-002 |
| Epic 2: Batch submission and output | US-003 |

## How to Access This Module

Menu: Active Student By Sch/Base/Course. The screen shows "To Print Report
For: Year / Month" (YYYYMM, defaults to the current year-month), Run at Date,
Run at Time, plus the command line (Cmd01 Return, Cmd07 Accept Print).

## Epic 1: Request the report

### US-001 | Request the active student count report for a year-month

As a school administration user,
I want to choose a Year/Month (or accept the current one) and print,
So that I get the active student counts for that month organised by school,
base and course.

Acceptance Criteria:
- The Year/Month field defaults to the current system year-month.
- A blank Year/Month is rejected with "Printing Year / Month must not be
  blank !" (ERR01); an invalid format with "Report Year/Month must be in
  YYYYMM format." (ERR06).
- A Year/Month later than the current system year-month is rejected with
  "Report Year/Month must not greater than system YM." (ERR07).
- The report covers the enrolment inventory records for that month with
  active status (BR-007).
- Only schools on the working school list appear in the report (BR-008); for
  users without full subscription, only their authorised bases are counted
  (BR-009).
- The report shows, per school, per base and per course, the counts with base
  subtotals and a grand total (BR-010, BR-011).

### US-002 | Schedule the report for a later run date and time

As a school administration user,
I want to enter a run-at date and time,
So that the report job runs when I schedule it rather than immediately.

Acceptance Criteria:
- Run at Date and Run at Time are both optional. When a date is entered it
  must be a valid calendar date and not earlier than the current date (ERR02,
  ERR03) and the time must be a valid HH:MM:SS, non-zero, and not earlier than
  the current time on the same day (ERR04, ERR05).
- When a valid run-at date/time pair is present the CL wrapper schedules the
  job with SCDDATE/SCDTIME; otherwise the job runs immediately (BR-006).

## Epic 2: Batch submission and output

### US-003 | Receive the report as a batch spool without tying up the workstation

As a school administration user,
I want the report computed and printed in the background,
So that my workstation is released as soon as I accept.

Acceptance Criteria:
- The CL wrapper submits a single job (SST913JQ) to the run queue resolved
  from the menu control utility (queue reference 8228) and announces it with
  a job-queue message (BR-006).
- The report header carries the period (month name and year), the user id,
  the system date and the page number (BR-012).
- When more than 16 schools are involved the report continues with a second
  set of school columns (17-32) on the extended printer file (BR-011,
  BR-013).
- The panel returns to the menu immediately after submission; no on-screen
  completion confirmation exists (Known Gaps).
- The working-file member is released by the batch job on completion (BR-014).

## Known Gaps and Business Risks

- SST914 (school list population) is not staged; which schools appear in the
  report cannot be fully verified from source.
- The staged SST913.RPG copy is truncated before its O-spec; the exact
  printed line layout of the detail/subtotal/total records is only partially
  verifiable from the staged printer files.
- The school header builder (PRTSCH) is commented out of the active path; the
  current population of the school header names is unknown from the staged
  files.
- The enrolment inventory file (SENENR) definition is not staged; the meaning
  of the filter fields and the counted measure rests on field names and
  usage.
- DAT509 (month name) is not staged.

## Considerations for Modernisation

- Recover or rebuild SST914 and document the school inclusion rule.
- Replace the fixed 32-school, 16-column-per-page layout with a dynamic
  layout.
- Surface spool status (ready/failed) back to the requesting user.
- Replace the working-file member and OPNQRYF query-view pattern with a
  parameter object and a parameterised query.

---

*End of SST912 User Stories -- Business View v2.0, module S544.*

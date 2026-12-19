# Course Income Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Course Income Listing** module (SPM806CL / SPM806 / SPM806FM, batch
companion SPM807JQ / SPM807), module S517. Each story is traceable to source logic;
acceptance criteria can be tested directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Course Income Listing -- S517 |
| Primary Program | SPM806 (OPM RPG, selection screen) |
| Controller | SPM806CL (submits batch job CI_RPT) |
| Batch Job | SPM807JQ -> SPM807 (workfile build) -> SPM808/809/810/811/087/086 (report writers) |
| Menu | Finance/Payroll menu via SPM806CL |
| Access Level | No CLP auth call; enforced by calling menu and IBM i object authority |
| Source Files | 01_SOURCE_FILE\SPM806_Course_Income_Listing\ (SPM806CL.CLP, SPM806.RPG, SPM806FM.DSPF, SPM807JQ.CLP, SPM807.RPG) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Select and run course income reports | US-001, US-002, US-003, US-004, US-005 |
| Epic 2: Access control | US-006 |
| Epic 3: Batch execution | US-007 |

## How to Access This Module

From the finance/payroll menu via SPM806CL. The screen "Course Income Reports" (SPM806FM)
offers the school / course-base / report checkboxes / date range / run-at fields and the
function keys Cmd 01 Return, Cmd 02 Multi School, Cmd 04 Multi Base, Cmd 07 Accept.

## Epic 1: Select and run course income reports

### US-001 | Choose which report formats to produce

**As a** school finance user
**I want to** tick one or more of the five course-income report formats
**So that** I get the detail and summary views I need in a single run

Acceptance Criteria:
- The screen shows five report options: (1) Details By Sch/Base/Course/Course Unit,
  (2) Summary By Sch/Base/Sub-Base/Course, (3) Summary By Base/Sub-Base/Course,
  (4) Summary By Base/Sub-Base, (5) Summary By Base/Course/School.
- Selecting none and pressing Enter shows error 10 "At least one report must be selected.".
- Each ticked report is produced by the batch job via its dedicated writer (SPM808/809/810/
  811, and SPM087+SPM086 for report 5).

Source: SPM806FM.DSPF SCRN1 lines 34-178; SPM806.RPG lines 266-280; SPM807JQ.CLP lines 91-169.

### US-002 | Restrict the reports to particular schools

**As a** school finance user
**I want to** select a single school or multi-select several schools
**So that** the reports cover exactly the schools I need

Acceptance Criteria:
- A single school number may be entered; it must exist (error 01) and must be one I am
  authorised for (error 11 otherwise).
- Cmd 02 opens a multi-school selector; when one or more schools are selected the School
  field is write-protected and shows "Multi-selected".
- Leaving the school blank means "all authorised schools"; the batch builder expands this
  to the schools the user is authorised for (SGM527).

Source: SPM806.RPG lines 83-97, 496-530; SPM807.RPG lines 132-153.

### US-003 | Restrict the reports to particular course bases

**As a** school finance user
**I want to** select a single course base (or multi-select bases) down to sub-category level
**So that** the reports cover the course bases in my scope

Acceptance Criteria:
- The entered base/sub-base/category/sub-category must exist in the course-base hierarchy
  (error 12 otherwise).
- Cmd 04 opens a multi-base selector; on multi-select the base fields are write-protected
  and show "Multi-selected".
- A user is only accepted for a base if they have a course assignment (error 14) and, where
  the scope is not 'All', a base-specific permission (error 15).

Source: SPM806.RPG lines 99-118, 534-619; ERR lines 12-15.

### US-004 | Set the report date range and the run-at date/time

**As a** school finance user
**I want to** set a report Date From/To and optionally schedule the run
**So that** the reports cover the right period and run when I want

Acceptance Criteria:
- The report Date From and To are entered as DD/MM/YYYY (8 numeric).
- An optional Run at Date / Run at Time may be entered; the run-at date must be a valid
  date not in the future (errors 03/04) and the run-at time valid and, if the date is
  today, in the future (errors 05/06). A run-at time of 0 is only allowed when the date is
  blank.
- With a run-at date the job is scheduled (SCDDATE/SCDTIME); without one it runs
  immediately on the chosen job queue.

Source: SPM806FM.DSPF lines 133-165; SPM806.RPG lines 281-392; SPM806CL.CLP lines 43-103.

### US-005 | Receive the reports in the chosen format

**As a** school finance user
**I want to** the selected reports printed from the school course-income workfile
**So that** I can review course income for the period

Acceptance Criteria:
- The batch job extracts school-audit records for the date window and builds the WRKSCH
  workfile.
- Report 5 (Base/Course/School) runs in two passes with a 240-line, 15 CPI printer
  override for the second pass.
- The exact printed layout of each report is "Unable to determine from source code."
  (writers not staged).

Source: SPM807JQ.CLP lines 82-169; SPM807.RPG full text.

## Epic 2: Access control

### US-006 | Be limited to the schools and bases I am authorised for

**As a** system security officer
**I want** course-income reporting limited to the schools and bases each user may access
**So that** users cannot report on data outside their authority

Acceptance Criteria:
- A single school the user is not authorised for is rejected (error 11 via SGM527).
- A base outside the user's assignment/permission is rejected (errors 13/14/15).
- An "all schools" or "all bases" selection is expanded in the batch builder only to the
  user's authorised scope.
- The controller itself performs no SGM580/GETUSR check; menu + object authority gate
  entry.

Source: SPM806.RPG CHKSTR/CHKCRS; SPM807.RPG lines 132-185; SPM806CL.CLP (no auth call).

## Epic 3: Batch execution

### US-007 | Have the job queued and be notified

**As a** school finance user
**I want to** the report job submitted to the configured job queue and notified when queued
**So that** I know the run has been accepted

Acceptance Criteria:
- On accept, the output job queue is resolved from option 8228 (MENU16).
- Job CI_RPT (running SPM807JQ) is submitted, scheduled if a run-at date was set.
- MSGJOBQ is called with the job name CI_RPT to raise the queued notification.
- The batch job deletes its workfile members (WRKDP/WRKDLC/WRKBSE/WRKSCH) on completion.

Source: SPM806CL.CLP lines 66-103; SPM807JQ.CLP lines 171-175.

## Known Gaps and Business Risks

- The six report writers (SPM808/809/810/811/086/087) are not staged; their printed output
  is "Unable to determine from source code.".
- Report-date From/To validation is commented out; a bad range is not caught pre-submit.
- The original course-income transaction-type filter in the workfile builder is commented
  out; the exact set of transaction types on reports 1-4 is "Unable to determine from
  source code.".
- Multi-selectors SST632/SGM639 and authority program SGM527 are not staged.

## Considerations for Modernisation

- Re-enable report-date validation and surface it on the selection screen.
- Document and stage the report writers to complete end-to-end behaviour.
- Replace per-user workfile members with a safer transaction-scoped mechanism.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View user stories (S517) |

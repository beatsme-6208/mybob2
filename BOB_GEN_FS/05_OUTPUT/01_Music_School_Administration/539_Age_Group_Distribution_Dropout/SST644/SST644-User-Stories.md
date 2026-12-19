# Age Group Distribution & Dropout
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This document lists the user stories for the **Age Group Distribution & Dropout**
module (S539). The module is a selection screen (SST644) that submits a batch job
(SST642JQ) printing the age-group enrolment distribution and dropout statistics for
a chosen month, by school, course base and course. The full business rules are in
`SST644-Business-Rules-Wiki.md`; the complete functional design is in
`SST644-Complete-Functional-Specification.md`. The selection screen is a copy of
the S538 screen (SST643); the batch side is specific to this module.

## Metadata

| Item | Value |
|---|---|
| Module | S539 -- Age Group Distribution & Dropout |
| Primary Program | SST644 (selection screen RPG) |
| Controller | SST644CL (menu entry CLP) |
| Batch Job | SST642JQ (CL) calling SST642 (RPG) |
| Menu | Age Group Distribution & Dropout (S539) |
| Access Level | None in source -- no SGM580/GETUSR call in the staged entry path; access enforced by the calling menu and IBM i object authority; printed data restricted by the running user's store/base access and school authorisation |
| Source Files | SST644CL.CLP, SST644.RPG, SST644FM.DSPF, SST642JQ.CLP, SST642.RPG, SST642RP.PRTF, SST642R2.PRTF (staged folder 01_SOURCE_FILE\SST644_Age_Group_Distribution_Dropout) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Run the Report | US-001, US-002, US-003 |
| Epic 2: Read the Report | US-004, US-005, US-006 |

## How to Access This Module

From the menu: select **Age Group Distribution & Dropout** (S539). The menu runs
SST644CL, which displays the selection screen "Age Group Distribution & Dropout".
Enter the report month and (optionally) a run date/time, then press Cmd 07
(Accept Print). The report runs as a batch job; a job-status message is shown. No
program-level user authority check exists in the staged entry path.

## Epic 1: Run the Report

### US-001 | Run the age group distribution & dropout report for the current month

As a **school administration user**, I want to **accept the defaulted selection
screen (current month, immediate run)** so that **I can get this month's
age-group distribution and dropout report printed without entering anything**.

Acceptance Criteria:
- The screen shows the title "Age Group Distribution & Dropout" with the system
  name, date and time in the header.
- The Year/Month field defaults to the current system month; Run at Date and
  Run at Time default to blank.
- Pressing Cmd 07 with the defaults submits the batch job immediately (no
  schedule) to the job queue assigned to the menu option, and a job-status
  message is displayed.
- The job reports on the summary data as it stands (no count refresh is run by
  this job, unlike the S538 job).

### US-002 | Choose a specific report month

As a **school administration user**, I want to **enter a different report
Year/Month (YYYYMM)** so that **I can report on a specific historical month**.

Acceptance Criteria:
- A blank month is rejected with "Printing Year / Month must not be blank !".
- An impossible month (e.g. month 13) is rejected with "Report Year/Month must
  be in YYYYMM format." or the year-range message.
- A month after the current system month is rejected with "Report Year/Month
  must not greater than system YM.".
- A valid past month is accepted and reported on the existing summary data.

### US-003 | Schedule the report for a later date and time

As a **school administration user**, I want to **enter a Run at Date and Run at
Time** so that **the report prints at a planned time instead of immediately**.

Acceptance Criteria:
- With both fields blank the job runs immediately.
- A date without a time is rejected with "Run at Time can only be 0 if the Run
  at Date is blank." (and a time without a date with "Invalid Run at Date
  entered.").
- An invalid calendar date, a date before today, a time outside 00:00:00-
  23:59:59, or a past time on today's date is rejected with the corresponding
  message (02/03/05).
- A valid future date/time submits the job to the job queue with the schedule
  date/time attached.

## Epic 2: Read the Report

### US-004 | See the per-school, per-course age group distribution

As a **school administration user or manager**, I want to **receive two reports
(by course/level and by course base), each organised by school then base then
course, with the previous-month, current-month and dropout figures for each age
group (children, teenager, adult)** so that **I can compare the age-group mix of
my courses across schools and bases**.

Acceptance Criteria:
- Each course line shows, per age group C/T/A: the previous-month active count,
  the current-month active count, the dropout count and the dropout percentage.
- The line then shows the overall course dropout count and percentage, and the
  six status counts TRM, CMP, TFS, GRD, COV, TFT.
- Base subtotal lines, school total lines and a grand total line are printed.
- The report header shows the "For <month name> <year>" label derived from the
  previous month of the report month, the system date/time and the school name
  for each school section.
- Reports are 132 columns wide with repeating headers across pages.

### US-005 | See only the schools, bases and courses I am authorised for

As a **user with limited store or base access**, I want the **batch job to apply
my access limits** so that **I only receive distribution and dropout figures for
the schools, bases and courses I am authorised for**.

Acceptance Criteria:
- If the running user has no store-access record, the job prints only the report
  footers (no data) and ends.
- If the user is base-level, records outside the user's authorised base list are
  skipped.
- Every record is tested against the user's school authorisation; records the
  user is not authorised for are skipped.

### US-006 | See the dropout rate per age group and the status mix

As a **course planner**, I want each **course line to carry the dropout count and
percentage per age group plus the termination/completion status mix** so that
**I can see which age groups are losing students and how those students left
(terminated, completed, graduated, cover, or other)** at a glance.

Acceptance Criteria:
- Dropout counts enrolments marked "out" in status TRM (terminated) or TFS only.
- The dropout percentage per age group is (dropouts / previous-month count) x 100;
  the overall percentage uses the combined previous-month total.
- The status mix counts TRM, CMP, TFS, GRD, COV, TFT for "out" enrolments only.
- Note: the previous-month figures come from re-searches of a query fixed to the
  single report month; their effective population in production is "Unable to
  determine from source code" (see Known Gaps).

## Known Gaps and Business Risks

- No program-level authority check exists in the staged entry path; menu and
  object authority gate the entry, while the batch job enforces store/base/school
  data limits.
- The staged SST642.RPG is truncated at the O-spec banner, so the exact WRITE
  field layout is not provable from source (the PRTF definitions are staged).
- Two file specs in SST642 (MENUPRF, SCHCPD) appear masked in the staged capture
  although the code still chains them; the compiled program's file list is
  "Unable to determine from source code."
- The enrolment summary file (SENENR) definition is not staged; field semantics
  are inferred from usage.
- The previous-month figures and dropout percentages rely on re-searching a query
  result fixed to one month; whether they are populated in production is "Unable
  to determine from source code."
- This job runs no count refresh (unlike S538); a missing SEN505 refresh leaves
  the report on stale data with no warning.

## Considerations for Modernisation

- A parameterised report request (month + schedule + user + report type) sent to
  one batch service would replace the screen/controller/job-queue/schedule chain
  and could serve both S538 and S539.
- School and base authorisation could be pre-fetched per user per job instead of
  a per-record utility call.
- The two 132-column report files would become one configurable report with
  school/base grouping options and paged grid output.
- The shared selection screen logic (identical in S538 and S539) would be a single
  parameterised screen.

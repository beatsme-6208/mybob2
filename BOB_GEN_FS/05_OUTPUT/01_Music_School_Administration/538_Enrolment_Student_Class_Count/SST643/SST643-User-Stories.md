# Enrolment Student/Class Count
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This document lists the user stories for the **Enrolment Student/Class Count**
module (S538). The module is a selection screen (SST643) that submits a batch job
(SST641JQ) printing the active student and class counts for a chosen month, by
school, course base, course and course level. The full business rules are in
`SST643-Business-Rules-Wiki.md`; the complete functional design is in
`SST643-Complete-Functional-Specification.md`. The sibling module S539 (Age Group
Distribution & Dropout) reuses the same selection screen (as program SST644).

## Metadata

| Item | Value |
|---|---|
| Module | S538 -- Enrolment Student/Class Count |
| Primary Program | SST643 (selection screen RPG) |
| Controller | SST643CL (menu entry CLP) |
| Batch Job | SST641JQ (CL) calling SST641 (RPG) and SST954 (RPG, not staged) |
| Menu | Enrolment Student/Class Count (S538) |
| Access Level | None in source -- no SGM580/GETUSR call in the staged entry path; access enforced by the calling menu and IBM i object authority; printed data restricted by the running user's store/base access and school authorisation |
| Source Files | SST643CL.CLP, SST643.RPG, SST643FM.DSPF, SST641JQ.CLP, SST641.RPG, SST641RP/R2/R3/R4.PRTF (staged folder 01_SOURCE_FILE\SST643_Enrolment_Student_Class_Count) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Run the Report | US-001, US-002, US-003 |
| Epic 2: Read the Report | US-004, US-005, US-006 |

## How to Access This Module

From the menu: select **Enrolment Student/Class Count** (S538). The menu runs
SST643CL, which displays the selection screen "Enrolment Active Student/Class
Count". Enter the report month and (optionally) a run date/time, then press
Cmd 07 (Accept Print). The report runs as a batch job; a job-status message is
shown. No program-level user authority check exists in the staged entry path.

## Epic 1: Run the Report

### US-001 | Run the active student/class count report for the current month

As a **school administration user**, I want to **accept the defaulted selection
screen (current month, immediate run)** so that **I can get this month's active
student and class counts printed without entering anything**.

Acceptance Criteria:
- The screen shows the title "Enrolment Active Student/Class Count" with the
  system name, date and time in the header.
- The Year/Month field defaults to the current system month; Run at Date and
  Run at Time default to blank.
- Pressing Cmd 07 with the defaults submits the batch job immediately (no
  schedule) to the job queue assigned to the menu option, and a job-status
  message is displayed.
- The job refreshes the enrolment count data before reporting because the month
  is the current month.

### US-002 | Choose a specific report month

As a **school administration user**, I want to **enter a different report
Year/Month (YYYYMM)** so that **I can report on a specific historical month**.

Acceptance Criteria:
- A blank month is rejected with "Printing Year / Month must not be blank !".
- An impossible month (e.g. month 13) is rejected with "Report Year/Month must
  be in YYYYMM format." or the year-range message.
- A month after the current system month is rejected with "Report Year/Month
  must not greater than system YM.".
- A valid past month is accepted and reported on the existing summary data
  (no count refresh is run for past months).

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

### US-004 | See the per-school, per-course, per-level breakdown

As a **school administration user or manager**, I want to **receive the four
reports (student by course/level, student by course base, class by course/level,
class by course base), each organised by school then base then course, with the
counts for levels 00-12 and each level's share of the course total** so that
**I can compare course sizes and level mix across schools and bases**.

Acceptance Criteria:
- Each course line shows the count per level 00-12 and the percentage of the
  course total for each level.
- Base subtotal lines, school total lines and a grand total line are printed.
- The report header shows the "For <month name> <year>" label derived from the
  previous month of the report month, the system date/time and the school name
  for each school section.
- Reports are 180 columns wide with repeating headers across pages.

### US-005 | See only the schools, bases and courses I am authorised for

As a **user with limited store or base access**, I want the **batch job to apply
my access limits** so that **I only receive counts for the schools, bases and
courses I am authorised for**.

Acceptance Criteria:
- If the running user has no store-access record, the job prints only the
  report footers (no data) and ends.
- If the user is base-level, records outside the user's authorised base list
  are skipped.
- Every record is tested against the user's school authorisation; records the
  user is not authorised for are skipped.

### US-006 | Compare counts with the previous month and with new/rejoined intake

As a **course planner**, I want each **course line to carry previous-month,
current-month, new/cover, rejoined and combined-total columns** so that **I can
see growth and churn per course at a glance**.

Acceptance Criteria:
- The detail line includes the PREV, CURR, NEW/COV, RJN and total columns after
  the per-level counts.
- The "new" figure combines new-intake (NWI) and in-house cover (COV with in/out
  marker 'I'); the rejoined figure uses status RJN.
- Note: because the batch query is fixed to the single report month with status
  ACTIVE, the actual population of these comparison columns cannot be confirmed
  from the staged source (see Known Gaps).

## Known Gaps and Business Risks

- No program-level authority check exists in the staged entry path; menu and
  object authority gate the entry, while the batch job enforces store/base/school
  data limits.
- The staged SST641.RPG is truncated at the O-spec banner, so the exact WRITE
  field layout is not provable from source (the PRTF definitions are staged).
- The enrolment summary file (SENENR) definition is not staged; field semantics
  are inferred from usage.
- The previous-month/intake comparison columns rely on re-searching a query
  result whose selection is fixed to one month and one status; whether they are
  populated in production is "Unable to determine from source code."
- The all-school report (SST954) and the count-refresh program (SEN505CL) are not
  staged; their detail is known only from the call sites.

## Considerations for Modernisation

- A parameterised report request (month + schedule + user) sent to one batch
  service would replace the screen/controller/job-queue/schedule chain.
- School and base authorisation could be pre-fetched per user per job instead of
  a per-record utility call.
- The four plus two report files would become one configurable report with
  school/base grouping options and paged grid output.
- The shared selection screen logic (identical in S538 and S539) would be a
  single parameterised screen.

# School Registration Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user-facing stories for the **School Registration Listing**
module (S No S654) in plain business language. Each story names a role, states the need and
its benefit, and lists testable acceptance criteria that are traceable to the staged source
(SPM016CL.CLP, SPM016.RPG, SPM016FM.DSPF and the staged helper programs). Roles are written
in business terms, not program names.

---

## Metadata

| Item | Value |
|------|-------|
| Module | School Registration Listing (S654) |
| Primary program | SPM016 |
| Controller | SPM016CL |
| Menu | School Registration Listing |
| Access level | School administration user; per-school data access enforced by the school access-authority check |
| Source files | SPM016CL.CLP, SPM016.RPG, SPM016FM.DSPF; staged helpers SST632, SGM527, SGM525, DAT505, DAT506, DAT507, DATE10, IDATE, MBRGET, ADDMBR, ZAPMBR, MENU16, MSGJOBQ |

---

## Story Map Overview

| Epic | Stories |
|------|---------|
| Epic 1: Choose the report parameters | US-001, US-002, US-003 |
| Epic 2: Schedule the report | US-004 |
| Epic 3: Get reliable, validated selections | US-005, US-006 |
| Epic 4: Submit and clean up | US-007, US-008 |

---

## How to Access This Module

A school administration user opens the **School Registration Listing** option from the menu.
The selection screen opens showing the current system date, a school field, a year/month
field, the two report-layout options, and the optional run-at date and time fields.

---

## Epic 1: Choose the report parameters

### US-001 | Select a report month for the listing
**As a** school administration user,
**I want to** choose the year and month the listing should cover,
**so that** I get the registration listing for exactly the period I need.

Acceptance criteria:
- I can enter the year and month in YYYYMM form.
- If I leave it blank, I am told "Report month must not be blank!" and can re-enter.
- If I enter a value that is not a real month, I am told "Report month must be in YYYYMM
  format." and can re-enter.
- If I enter a month later than the current system month, I am told "Report month must be <=
  system month." and cannot proceed past that error.

### US-002 | Choose one or both report layouts
**As a** school administration user,
**I want to** choose which report layout(s) to produce,
**so that** I can get a detailed listing, a summary, or both.

Acceptance criteria:
- I can mark "1. Details By School, Student #" and/or "2. Summary By School" with the letter X.
- If I do not mark at least one report, I am told "At least one report must be selected."
- Only the letter X is accepted to mark a report; any other marking is rejected with
  "Please use 'X' only".

### US-003 | Scope the listing to a school, several schools, or all authorised schools
**As a** school administration user,
**I want to** limit the listing to a particular school, a set of schools, or all of my
authorised schools,
**so that** the listing matches the scope I am working in.

Acceptance criteria:
- I can leave the school field blank to mean "all authorised schools".
- I can enter a specific school number; if it does not exist I am told "School selected does
  not exist." and the name field is blanked.
- I can press Cmd 02 to open the multi-school helper, tick one or many schools, and return;
  the school field then shows "Multi-selected" and is locked.
- If the multi-select helper returns no selection, the field reverts to the "all authorised
  schools" description.

## Epic 2: Schedule the report

### US-004 | Schedule the report for a later date and time
**As a** school administration user,
**I want to** optionally set a "run at" date and time,
**so that** the report can be generated later (for example off-peak) instead of right now.

Acceptance criteria:
- I can leave both run-at date and time blank; the report is then submitted immediately.
- If I enter a run-at date, it must be a valid date; otherwise "Invalid Run at Date entered."
- If I enter a run-at date earlier than today, I am told "Run at Date cannot be before
  Current Date."
- If I enter a run-at time, it must be a valid time; otherwise "Invalid Run at Time entered."
- A run-at time of 0 is only allowed when the run-at date is blank; otherwise I am told
  "Run at Time can only be 0 if the Run at Date is blank."
- If the run-at date is today, the run-at time must not be in the past.
- When a valid run-at date and time are given, the report job is scheduled to start at that
  date and time.

## Epic 3: Get reliable, validated selections

### US-005 | Have the system validate the selection before submission
**As a** school administration user,
**I want to** the selection to be validated before it is sent to the report job,
**so that** an invalid selection never runs as a background job.

Acceptance criteria:
- The report month, report flags, school and run-at date/time are all validated together.
- On any validation failure, the screen stays open with the relevant message and I can
  correct and re-submit; nothing is submitted until every check passes.

### US-006 | Be prevented from reporting on a school the user is not authorised for
**As a** school administration user,
**I want to** be blocked from selecting a school I have no authority over,
**so that** I can only produce listings for schools I am allowed to see.

Acceptance criteria:
- When I enter a specific school, the system checks my access authority for that school.
- If I am not authorised, I am told "You are not authorised to access this school." and the
  selection is not submitted.
- The same access-authority check applies when I pick schools through the multi-school helper.

## Epic 4: Submit and clean up

### US-007 | Submit the selection so the report runs as a background job
**As a** school administration user,
**I want to** confirm my selection and have the report generated as a background job,
**so that** I am not kept waiting at the screen while the report is produced.

Acceptance criteria:
- On confirming a valid selection, my chosen school(s) are recorded for the report job.
- The report job is submitted to my assigned report job queue.
- If I scheduled a run-at date/time, the job is scheduled for that time; otherwise it runs
  immediately.
- I receive a notification that the report job has been submitted.

### US-008 | Cancel without leaving any stray data behind
**As a** school administration user,
**I want to** be able to cancel the selection,
**so that** I leave the module without starting a report or leaving temporary data behind.

Acceptance criteria:
- Pressing Cmd 01 (Return) cancels the selection and closes the screen.
- On cancel, the temporary session work file created at start is removed.
- No report job is submitted when I cancel.

---

## Known Gaps and Business Risks

- The actual report generator (SPM017JQ) is not staged, so the exact listing contents and
  page layout are: Unable to determine from source code. The stories above cover the
  selection, validation, scheduling and submission that the staged source does document.
- Two date helper programs (DATCHG, DATGET) are only staged as stubs; their exact behaviour
  is: Unable to determine from source code. The validations they support are documented from
  the call parameters.
- The multi-select helper (SST632) performs its own per-school access checks; SPM016 trusts
  the helper's selection result in multi-school mode.

---

## Considerations for Modernisation

- The single screen with many indicator-driven states and several small date subroutines is a
  good candidate for a modern validated form with one consolidated date-validation service.
- The two-stage "record the selection, then submit a scheduled background job" pattern maps
  directly to a request/job-scheduler design, preserving the run-at date/time option.
- Centralising the school access-authority check (applied in both single and multi-select
  paths) keeps the per-school data access control consistent across the module.

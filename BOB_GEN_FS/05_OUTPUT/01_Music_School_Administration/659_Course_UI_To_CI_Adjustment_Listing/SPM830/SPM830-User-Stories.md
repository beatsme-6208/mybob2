# Course UI To CI Adjustment Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document
This document lists the business user stories for the Course UI To CI Adjustment Listing module.
The module is a report-request facility: the user selects the reporting scope and report variant,
and the system validates the request and schedules the report to run as a background job.

## Metadata
| Item | Value |
|---|---|
| Module | S659 -- Course UI To CI Adjustment Listing |
| Primary Program | SPM830 (selection screen RPG) |
| Controller | SPM830CL (CL) |
| Menu | S659 -- Course UI To CI Adjustment Listing |
| Access Level | Enforced by the calling menu + IBM i object authority; school-level access checked in-RPG via SGM527 |
| Source Files | SPM830CL.CLP, SPM830.RPG, SPM830FM.DSPF |

## Story Map Overview
| Epic | Stories |
|---|---|
| Epic 1: Define the reporting scope | US-001, US-002 |
| Epic 2: Choose the school scope | US-003, US-004, US-005 |
| Epic 3: Schedule and control the run | US-006, US-007 |

## How to Access This Module
Select menu S659 -- Course UI To CI Adjustment Listing. The selection screen (SCR1) opens with
the title "UI Adj To CI Listings". The user enters the report month, selects the report option(s),
optionally a school (or uses the multi-school selector), and optionally a run-at date/time, then
presses Accept Selections.

## Epic 1: Define the reporting scope

### US-001 | Select a report month for the adjustment listing
As a school administration user,
I want to specify the report month (in YYYYMM form) for the UI-to-CI adjustment listing,
So that I can review the course unearned-income to course-income adjustments for a specific month.

Acceptance Criteria:
- The report month field is mandatory; a blank value is rejected with a "Report month must not
  be blank" message.
- A value that is not a valid YYYYMM calendar month is rejected with a "must be in YYYYMM
  format" message.
- A month later than the current system month is rejected with a "must be <= system month"
  message.

### US-002 | Choose which report variant to produce
As a school administration user,
I want to select either the detail report (by school, base and course unit) or the summary report
(by school and item month),
So that I can get the level of detail I need.

Acceptance Criteria:
- Two report options are presented: "1. Details by School, Base, Course - Unit" and
  "2. Summary By School, Item Month".
- At least one option must be selected; if neither is selected the input is rejected with an
  "At least one report must be selected" message.
- Both options may be selected together.

## Epic 2: Choose the school scope

### US-003 | Restrict the report to a single authorised school
As a school administration user,
I want to enter a specific school number,
So that the report covers only that school.

Acceptance Criteria:
- If a school number that does not exist is entered, the input is rejected with a "School
  selected does not exist" message.
- If a valid school number is entered but the user is not authorised to access it, the input is
  rejected with a "You are not authorised to access this school" message.
- The accepted school is recorded for the report job.

### US-004 | Run the report for all authorised schools
As a school administration user,
I want to leave the school field blank,
So that the report covers all schools I am authorised for.

Acceptance Criteria:
- A blank school field displays "(Blank = all authorised schools)".
- An all-schools flag is passed to the report job in this case.

### US-005 | Multi-select more than one school
As a school administration user,
I want to use the multi-school selector to pick more than one school,
So that one report can cover several schools.

Acceptance Criteria:
- The "Multi School" command (Cmd 02) opens the multi-school selector.
- When one or more schools are selected, the school field shows "Multi-selected" and is locked
  (not editable).
- The chosen schools are written to the temporary selection work file for the report job.
- The multi-school selector only presents schools the user is authorised for.

## Epic 3: Schedule and control the run

### US-006 | Schedule the report to run at a future date and time
As a school administration user,
I want to optionally enter a run-at date and time,
So that the report can be produced at a convenient (e.g. off-peak) time.

Acceptance Criteria:
- If both run-at date and time are left blank, the job is run immediately.
- A supplied run-at date must be a valid date not before the current date, else it is rejected.
- A supplied run-at time must be valid (00:00:00 to 23:59:59); if the date is today, the time
  must be later than the current system time.
- A run-at date without a time is rejected.
- The controller submits the report job with the schedule (or immediately) to the system
  job queue and posts a status message.

### US-007 | Cancel the request cleanly
As a school administration user,
I want to cancel my request,
So that no report job is created.

Acceptance Criteria:
- Pressing Return (Cmd 01) cancels the request.
- On cancel, the temporary selection work-file member is removed and file overrides are
  released; no report job is submitted.

## Known Gaps and Business Risks
- The report job program (SPM831JQ) is not staged; the exact output of the adjustment listing is
  Unable to determine from source code.
- DATGET and DATCHG are staged only as placeholder stubs, so their internal behaviour is Unable
  to determine from source code (their intended effect is inferred from call context).
- The MKTSLP and TBLSTX file definitions are not staged; their exact fields are Unable to
  determine from source code.

## Considerations for Modernisation
- Replace the temporary work-file selection mechanism with an explicit selection object or
  database record.
- Centralise school-authority checks into one reusable service.
- Standardise controller-level authority checking for consistent audit of report requests.

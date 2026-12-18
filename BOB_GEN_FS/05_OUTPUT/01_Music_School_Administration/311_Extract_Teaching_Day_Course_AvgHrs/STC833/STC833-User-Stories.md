# Extract Teaching Day/Course/AvgHrs
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the Extract Teaching
Day/Course/AvgHrs module. Each story is written in plain business language,
carries testable acceptance criteria, and references the business rules it
covers (BR-xxx, defined in `STC833-Business-Rules-Wiki.md`).

## Metadata

| Item | Value |
|---|---|
| Module | Extract Teaching Day/Course/AvgHrs (S311) |
| Primary Program | STC833 |
| Controller | STC833CL |
| Menu | Not defined in staged source (Unable to determine from source code) |
| Access Level | School (SCH) group, minimum level 1 |
| Source Files | STC833CL.CLP, STC833.RPG, STC833FM.DSPF |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access the module securely | US-001 |
| Epic 2: Define the report selections | US-002, US-003 |
| Epic 3: Validate and submit | US-004, US-005 |
| Epic 4: Cancel safely | US-006 |

## How to Access This Module

The module is launched from the menu. The entry point is the controller
program STC833CL, which performs the authority check before opening the
selection screen. The user must be a School group user with access level at
least 1.

## Epic 1: Access the module securely

### US-001 | Secure Access to the Extraction Module
**As a** school administration user,
**I want to** be checked against the School user group before I can use the
extraction module,
**So that** only authorised users can define and submit teaching extraction
jobs.

**Acceptance Criteria**
- [ ] The controller calls the School (SCH) authority check with minimum
      level 1 and program identifier STC833 before the screen opens.
- [ ] If the check does not return OK, the module terminates without showing
      the screen.
- [ ] The user's access level returned by the check is available to the
      selection program.

**Business Rules Covered:** BR-001, BR-002

## Epic 2: Define the report selections

### US-002 | Define the Report Selections
**As a** school administration user,
**I want to** choose the report month, an optional school base, an optional
course base and a teaching group,
**So that** the extraction covers exactly the period and scope I need.

**Acceptance Criteria**
- [ ] The Report Month As At field is pre-filled with the current system
      month in YYYYMM format.
- [ ] Leaving School Base blank means "all authorised schools".
- [ ] Leaving Course Base blank means "all course bases".
- [ ] The Group field accepts the default character '?' which substitutes the
      table default value.
- [ ] The group entered must exist in the STCGRP code table; its description
      is displayed.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-008, BR-012

### US-003 | Choose Multiple Schools or Course Bases
**As a** school administration user,
**I want to** pick several schools (Cmd03) or several course bases (Cmd04)
through a subfile,
**So that** one job can cover many schools or course bases at once.

**Acceptance Criteria**
- [ ] Cmd03 opens the school multi-selection subfile; after a selection the
      school field is write-protected and shows "Multi-selected".
- [ ] Cmd04 opens the course base multi-selection subfile with the same
      write-protect / "Multi-selected" behaviour.
- [ ] If no items are picked in the subfile, the field falls back to "all".
- [ ] The chosen schools/course bases are written to the private work-file
      member for the batch job.

**Business Rules Covered:** BR-010, BR-011, BR-016

## Epic 3: Validate and submit

### US-004 | Validate the Selections Before Submission
**As a** school administration user,
**I want to** be told immediately if a value I entered is invalid,
**So that** I never submit a job that would fail or produce the wrong data.

**Acceptance Criteria**
- [ ] An entered school base that does not exist is rejected with
      "School selected does not exist."
- [ ] An entered course base that does not exist is rejected with "Course
      Base selected does not exist."
- [ ] A blank report month is rejected ("Month as at must not be blank !").
- [ ] A non-YYYYMM report month is rejected.
- [ ] A report month later than the current month is rejected.
- [ ] An invalid or future Run at Date is rejected.
- [ ] A Run at Time that is 0 while a date is entered, or out of the
      00:00:00-23:59:59 range, or in the past for today, is rejected.

**Business Rules Covered:** BR-004, BR-006, BR-009, BR-014, BR-015

### US-005 | Schedule the Extraction Job for a Later Date and Time
**As a** school administration user,
**I want to** optionally enter a Run at Date and Run at Time,
**So that** the extraction runs automatically when I want it instead of
immediately.

**Acceptance Criteria**
- [ ] With no Run at Date/Time, the job is submitted to run immediately.
- [ ] With a valid Run at Date/Time, the job is scheduled at that date and
      time on the configured job queue.
- [ ] The job is submitted with the report month, school flag, course base
      flag, group and the private work-file member name.
- [ ] A confirmation message is posted to the user's message queue after
      submission.

**Business Rules Covered:** BR-013, BR-014, BR-015, BR-016, BR-017

## Epic 4: Cancel safely

### US-006 | Cancel and Clean Up the Temporary Selections
**As a** school administration user,
**I want to** be able to cancel out of the module,
**So that** no partial or stale selections are left behind for the next run.

**Acceptance Criteria**
- [ ] Pressing Cmd01 (Return) ends the program with a cancel result.
- [ ] On cancel, the private members of both selection work files are
      removed (zapped).
- [ ] No background job is submitted when the user cancels.

**Business Rules Covered:** BR-016

## Known Gaps and Business Risks

- The background extraction job (STC834JQ) and the course base
  multi-selection subfile (SST681) are Not found in staging. Their exact
  behaviour, including the "skip teachers whose Letter of Appointment
  effective month is after the as-at month" rule, cannot be verified from
  source.
- The per-school authorisation check is commented out, so any level-1 user
  can currently select any school (see BR-007).

## Considerations for Modernisation

- Add an explicit role/permission for school selection rather than relying on
  a disabled code check.
- Provide a clear, confirmable "schedule for later" option with a visible
  reminder of the chosen date/time.
- Surface job status (submitted / running / done) to the user instead of a
  single message-queue entry.

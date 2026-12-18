# Teacher Medical Reimbursement List
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Medical
Reimbursement List module (STC806CL/STC806) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Medical Reimbursement List |
| Primary Program | STC806 |
| Controller | STC806CL |
| Menu | Music School Administration -- Teacher |
| Business Area | Music School Administration |
| Primary Users | Teacher/HR administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 3 user stories in this document are grouped into 2 epics. Each epic covers a distinct
business theme within the Teacher Medical Reimbursement List module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Selecting and Validating Reports | US-001, US-003 | Choosing which reports to run and getting valid selections |
| Epic 2: Scheduling and Submitting the Batch Run | US-002 | Running the reports now or later |

---

## How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu. The
module does not perform an in-module school-user authority check; access is enforced by the
calling menu and IBM i object authority.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher | (option not confirmed from source) | STC806CL |

---

## Epic 1: Selecting and Validating Reports

This epic covers choosing which teacher medical reimbursement reports to run for a given
month and making sure the selections are valid before the run is accepted.

---

### US-001 | Select Reports and Submit to Batch

**As a** Teacher/HR administration user,
**I want to** choose which teacher medical reimbursement reports I need, for a specific
report month, and submit them to run,
**so that** I get the reimbursement listings I need without running the job in the
foreground.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module: the report selection screen shows a blank report month, four
  blank report checkboxes, and blank schedule date/time fields.
- Given I enter a valid report month (YYYYMM) and mark at least one report with "X": pressing
  the Accept key submits the report job to a background job queue and the screen returns to
  the menu. I do not wait for the reports to finish.
- Given I try to accept with no report marked: the system shows "At least one report must be
  selected." and keeps me on the screen.
- Given I press the Return key: no job is submitted and the module exits.

**Business Rules Covered:** BR-001 (at least one report), BR-002 (month mandatory), BR-003
(month format), BR-004 (month not in future), BR-008 (batch submission), BR-009 (job queue
from option)

#### User Interface

**Screen:** Teacher Medical Reimbursement List (green-screen title: ' Teachers Medical
Reimbursement Listing ', DDS record format: SCRN1). The report month entry is on row 6, the
four report checkboxes on rows 9-12, and the schedule date/time on rows 15-16. Cmd01 returns;
Cmd07 accepts the selections. (green-screen program id 'STC806'.)

---

### US-003 | Validate the Selections Before Submission

**As a** Teacher/HR administration user,
**I want to** be stopped from submitting an invalid report month or an invalid schedule,
**so that** I do not accidentally queue a run that cannot produce meaningful results.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a blank report month and press Accept: the system shows "Report month must
  not be blank !" and I cannot submit.
- Given I enter a month that is not a valid YYYYMM value: the system shows "Report month must
  be in YYYYMM format."
- Given I enter a month later than the current month: the system shows "Report month must be
  <= system month."
- Given I enter a past run date: the system shows "Run at Date cannot be before Current
  Date."

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-006

#### User Interface

**Screen:** same SCRN1 as US-001. All validation errors are shown in the error field at row
21 with the offending field highlighted, and the user stays on the screen to correct them.

---

## Epic 2: Scheduling and Submitting the Batch Run

This epic covers running the reports immediately or at a future date and time.

---

### US-002 | Schedule the Report for a Future Run

**As a** Teacher/HR administration user,
**I want to** choose to run the reports immediately or at a specific future date and time,
**so that** I can time the batch run to a convenient moment.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both the Run at Date and Run at Time blank and press Accept: the report job
  is submitted to run immediately.
- Given I enter a future Run at Date and a valid Run at Time and press Accept: the report job
  is scheduled to run at that date and time.
- Given I enter a Run at Date but leave the Run at Time blank: the system shows "Run at Time
  can only be 0 if the Run at Date is blank."
- Given I enter a same-day Run at Date with a time earlier than now: the system shows
  "Invalid Run at Time entered."
- Given I enter an out-of-range Run at Time (e.g. minutes or seconds above 59): the system
  shows "Invalid Run at Time entered."

**Business Rules Covered:** BR-005 (schedule optional), BR-006 (valid run date), BR-007
(valid run time)

#### User Interface

**Screen:** same SCRN1 as US-001. Run at Date (DD/MM/YYYY) is on row 15 and Run at Time
(HH:MM:SS) on row 16. The Accept key (Cmd07) triggers the schedule validation and the
background submission.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch report program not staged | STC807JQ, which actually builds the four reports and reads the medical reimbursement data, was not staged. Its report layouts, data sources, and logic are Unable to determine from source code. | US-001 |
| No in-module authority check | The module does not call a school-user authority gate; access is enforced by the menu and object authority only. | US-001 |
| Job queue from a hidden option | The target job queue is resolved from system option 8228. If that option is not set, the run may target the default queue. | US-001 |
| Schedule date/time edge cases | Same-day runs require the time to be in the future; a mis-set server clock could block a legitimately scheduled run. | US-002 |

---

## Considerations for Modernisation

1. **Locate and document the batch job.** STC807JQ must be found and documented before this
   module can be migrated; its reports and data sources are currently unknown.

2. **Add an explicit access check.** Enforce a role/permission at the module level rather
   than relying solely on the menu.

3. **Surface the job queue.** Let the user see (or centrally manage) the batch queue the run
   will go to, rather than a hidden option value.

4. **Use native date/time controls.** Replace the multi-utility date and time validation with
   native IBM i date and time data types and built-in checks.

5. **Provide a submission confirmation.** After submit, show the job name and queue to the
   user so the run can be tracked.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen reference confirmed from local read of 01_SOURCE_FILE\STC806_Teacher_Medical_Reimbursement_Listing\STC806FM.dspf*

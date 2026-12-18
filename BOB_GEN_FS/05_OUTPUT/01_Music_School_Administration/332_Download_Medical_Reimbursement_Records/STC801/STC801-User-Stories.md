# Download Medical Reimbursement Rec
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Download Medical
Reimbursement Rec module (STC801CL/STC801) from the perspective of the people who use it.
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
| Module | Download Medical Reimbursement Rec |
| Primary Program | STC801 |
| Controller | STC801CL |
| Batch Job | STC801JQ (dispatches to STC811JQ/STC814JQ/STC815JQ/STC816JQ) |
| Menu | Music School Administration -- Teacher |
| Business Area | Music School Administration |
| Primary Users | Teacher/HR administration users (must have an email address) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 4 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the Download Medical Reimbursement Rec module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Selecting and Validating Downloads | US-001, US-004 | Choosing which downloads to generate and getting valid selections |
| Epic 2: Scheduling and Submitting the Batch Run | US-002 | Running the downloads now or later |
| Epic 3: User Eligibility | US-003 | Only users with an email address can run this module |

---

## How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu. The
module does not perform an in-module school-user authority check; access is enforced by the
calling menu and IBM i object authority. The logged-in user must have an email address on
file, otherwise the module is refused at start-up.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher | (option not confirmed from source) | STC801CL |

---

## Epic 1: Selecting and Validating Downloads

This epic covers choosing which teacher medical reimbursement record downloads to generate
for a given process month and making sure the selections are valid before the run is
accepted.

---

### US-001 | Select Downloads and Submit to Batch

**As a** Teacher/HR administration user,
**I want to** choose which teacher medical reimbursement record downloads I need, for a
specific process month, and submit them to run,
**so that** I get the benefit, deletion, and changes downloads I need without running the
work in the foreground.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module (and I have an email address): the selection screen shows a blank
  process month, four blank download checkboxes, and blank schedule date/time fields.
- Given I enter a valid process month (YYYYMM) and mark at least one download with "X":
  pressing the Accept key submits the download job (STC801JQ) to a background job queue and
  the screen returns to the menu. I do not wait for the downloads to finish.
- Given I try to accept with no download marked: the system shows "At least one options must
  be selected." and keeps me on the screen.
- Given I mark several downloads: only the marked downloads are run in the background; each
  runs through its own sub-batch program.
- Given I press the Return key: no job is submitted and the module exits.

**Business Rules Covered:** BR-002 (at least one download), BR-003 (month mandatory),
BR-004 (month format), BR-005 (month not in future), BR-009 (batch submission), BR-010
(batch dispatch), BR-011 (job queue from option)

#### User Interface

**Screen:** Download Teachers Medical Reimbursement Rec (green-screen title: 'Download
Tchrs Medical Reimbursement Rec', DDS record format: SCRN1). The process month entry is on
row 7, the four download checkboxes on rows 11-14 under the heading 'Download include (X)',
and the schedule date/time on rows 17-18. Cmd01 returns; Cmd07 accepts the selections.
(green-screen program id 'STC801'.)

The four downloads offered are:
- Benefit List 1 -- Existing Teachers Who Are Eligible Both Round
- Benefit List 2 -- Newly Added This Round
- Deletion List -- Exiting Teachers Who Are Not Eligible This Round/Resigned
- Changes List -- Exiting Teachers Who Changed This Round/Newly Added

---

### US-004 | Validate the Selections Before Submission

**As a** Teacher/HR administration user,
**I want to** be stopped from submitting an invalid process month or an invalid schedule,
**so that** I do not accidentally queue a run that cannot produce meaningful results.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a blank process month and press Accept: the system shows "Process month must
  not be blank !" and I cannot submit.
- Given I enter a month that is not a valid YYYYMM value: the system shows "Process month
  must be in YYYYMM format."
- Given I enter a month later than the current month: the system shows "Process month must
  be <= system month."
- Given I enter a past run date: the system shows "Run at Date cannot be before Current
  Date."

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-007

#### User Interface

**Screen:** same SCRN1 as US-001. All validation errors are shown in the error field at row
21 with the offending field highlighted, and the user stays on the screen to correct them.

---

## Epic 2: Scheduling and Submitting the Batch Run

This epic covers running the downloads immediately or at a future date and time.

---

### US-002 | Schedule the Download for a Future Run

**As a** Teacher/HR administration user,
**I want to** choose to run the downloads immediately or at a specific future date and time,
**so that** I can time the batch run to a convenient moment.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both the Run at Date and Run at Time blank and press Accept: the download
  job is submitted to run immediately.
- Given I enter a future Run at Date and a valid Run at Time and press Accept: the download
  job is scheduled to run at that date and time.
- Given I enter a Run at Date but leave the Run at Time blank: the system shows "Run at Time
  can only be 0 if the Run at Date is blank."
- Given I enter a same-day Run at Date with a time earlier than now: the system shows
  "Invalid Run at Time entered."
- Given I enter an out-of-range Run at Time (e.g. minutes or seconds above 59): the system
  shows "Invalid Run at Time entered."

**Business Rules Covered:** BR-006 (schedule optional), BR-007 (valid run date), BR-008
(valid run time)

#### User Interface

**Screen:** same SCRN1 as US-001. Run at Date (DD/MM/YYYY) is on row 17 and Run at Time
(HH:MM:SS) on row 18. The Accept key (Cmd07) triggers the schedule validation and the
background submission.

---

## Epic 3: User Eligibility

This epic covers the email-address requirement that is specific to this module.

---

### US-003 | Be Required to Have an Email Address

**As a** Teacher/HR administration user,
**I want to** be told at once if I do not have an email address on file,
**so that** I can get my email details corrected before trying to run the downloads (which
are produced for delivery by email).

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module without an email address in the employee master: the system shows
  "You do not have email address in employee master." and I cannot proceed to make a
  selection or submit anything.
- Given I have an email address on file: the module opens normally.

**Business Rules Covered:** BR-001 (email address required)

#### User Interface

**Screen:** same SCRN1 as US-001. The email check runs when the screen first opens and is
re-checked each time the user presses Accept; the error is shown in the error field at row
21.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Sub-batch programs not staged | STC811JQ, STC814JQ, STC815JQ and STC816JQ (which actually build the four downloads and read the medical data) were not staged. Their outputs, destinations, data sources, and logic are Unable to determine from source code. | US-001 |
| No in-module authority check | The module does not call a school-user authority gate; access is enforced by the menu and object authority only. | US-001 |
| Email dependency | If a user's email address is missing from the employee master, they cannot run the module at all. | US-003 |
| Job queue from a hidden option | The target job queue is resolved from system option 8228. If that option is not set, the run may target the default queue. | US-001 |
| Schedule date/time edge cases | Same-day runs require the time to be in the future; a mis-set server clock could block a legitimately scheduled run. | US-002 |

---

## Considerations for Modernisation

1. **Locate and document the sub-batch jobs.** STC811JQ/STC814JQ/STC815JQ/STC816JQ must be
   found and documented before this module can be migrated; their outputs and data sources
   are currently unknown.

2. **Add an explicit access check.** Enforce a role/permission at the module level rather
   than relying solely on the menu.

3. **Relax or surface the email requirement.** Consider allowing the selection to be
   reviewed and only blocking the email delivery step, instead of refusing the whole module.

4. **Surface the job queue.** Let the user see (or centrally manage) the batch queue the run
   will go to, rather than a hidden option value.

5. **Use native date/time controls.** Replace the multi-utility date and time validation
   with native IBM i date and time data types and built-in checks.

6. **Fix the grammatical error in the selection error message.** "At least one options must
   be selected." should read "At least one option must be selected."

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen reference confirmed from local read of 01_SOURCE_FILE\STC801_Download_Medical_Reimbursement_Records\STC801FM.dspf*

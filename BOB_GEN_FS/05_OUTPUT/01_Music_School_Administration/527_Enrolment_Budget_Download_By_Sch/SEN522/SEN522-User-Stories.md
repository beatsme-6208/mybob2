# Enrolment/Budget Download By Sch
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Enrolment/Budget Download By
Sch module (SEN522CL/SEN522/SEN523JQ/SEN523) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get a
business outcome]. Acceptance criteria describe what must be true for the story to be considered
complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Enrolment/Budget Download By Sch (S527) |
| Primary Program | SEN522 |
| Controller | SEN522CL |
| Batch Job | SEN523JQ |
| CSV Writer | SEN523 |
| Menu | Music School Administration -- Enrolment/Budget Download By Sch |
| Business Area | Music School Administration |
| Primary Users | School administration users, enrolment data consumers |
| Access Level | No program-level check -- menu and object authority only |
| Source Files | SEN522CL.CLP, SEN522.RPG, SEN522FM.DSPF, SEN523.RPG, SEN523JQ.CLP (staged) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the Enrolment/Budget Download By Sch module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | How users reach the module (and what is NOT checked) |
| Epic 2: Preparing the Download Request | US-002, US-003 | Choosing the report month and optional scheduling |
| Epic 3: Delivery and Notification | US-004, US-005 | CSV e-mail delivery and job completion message |

---

## How to Access This Module

This module is accessed from the Music School Administration menu (menu name: "Enrolment/Budget
Download By Sch"). The exact menu option number was not confirmed from source code. There is no
program-level school user check in the staged entry point; access is enforced by the calling
menu and IBM i object authority.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option not confirmed from source) | SEN522CL |

---

## Epic 1: Access and Security

This epic covers how the module is reached and what access control exists in the staged source.

---

### US-001 | Open the Module Directly from the Menu

**As a** school administration user,
**I want to** open the Enrolment/Budget Download By Sch module directly from the menu without
an extra sign-in or school user screen,
**so that** I can prepare an enrolment/budget download with a single menu selection.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I have a user profile that can reach the Enrolment/Budget Download By Sch menu option,
  when I select it, then the selection screen opens immediately -- no authentication screen, no
  access-level prompt, no error message for unregistered users.
- Given I have no authority to run the module program, when I select the menu option, then
  access is denied by the menu or by IBM i object authority (the module source performs no check
  of its own).

**Business Rules Covered:** BR-001 (no program-level authentication in staged entry point)

#### User Interface

**Screen:** Enrolment/Budget Download By Sch selection screen (green-screen title: 'School
Enrolment/Budget Download By Sch', DDS record format: SCRN1). The screen opens with a blank
report month and blank run-at date/time. Cmd01 returns to the menu; Cmd07 accepts the
selections.

---

## Epic 2: Preparing the Download Request

This epic covers how the user describes the download: which month, and optionally when the
background job should run. There are no per-extract options in this module.

---

### US-002 | Choose a Valid Report Month

**As a** school administration user,
**I want to** enter the month whose enrolment/budget data I want downloaded, and have the
system reject impossible months before I submit,
**so that** I never queue a job for a month that cannot produce data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Report Month blank and press Enter, when the screen validates, then the
  system shows "Report month must not be blank !" and highlights the month field.
- Given I enter a value that is not a real month (for example 202613), when the screen
  validates, then the system shows "Report month must be in YYYYMM format."
- Given I enter a month outside the allowed year range, when the screen validates, then the
  system shows the range error message and highlights the month field.
- Given I enter any non-zero month, when the screen validates the "at most one month after the
  system month" rule, then the system currently shows "Report month must be <= system month + 1
  Month." for EVERY month -- the intended next-month cap is not computed in the staged source, so
  the screen cannot be accepted. (See BR-005; this acceptance criterion documents the ACTUAL
  staged behaviour, which is a blocking defect.)
- Given the month cap defect is fixed, then I can enter a past or current month and no month
  error is shown.

**Business Rules Covered:** BR-002 (month mandatory), BR-003 (valid year-month), BR-004 (year
range), BR-005 (month cap -- currently defective)

#### User Interface

**Screen:** SCRN1. The Report Month field (row 7) takes 6 digits in YYYYMM format. The current
system date is shown at the top right for reference. The month field is highlighted (red reverse
image) with a cursor placed on it when a month validation fails.

---

### US-003 | Schedule the Download for a Later Date and Time

**As a** school administration user,
**I want to** optionally specify a run-at date and time for the download job, with the system
checking the values are real and in the future,
**so that** I can prepare the request now and have the download run automatically later.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank, then the job is submitted to run
  immediately.
- Given I enter a Run at Date but leave the Run at Time zero, when the screen validates, then
  the system shows "Invalid Run at Date entered."
- Given I enter a Run at Time but leave the Run at Date blank, when the screen validates, then
  the system shows "Run at Time can only be 0 if the Run at Date is blank."
- Given I enter an impossible date (for example 31/02), when the screen validates, then the
  system shows "Invalid Run at Date entered."
- Given I enter a date before today, when the screen validates, then the system shows
  "Run at Date cannot be before Current Date."
- Given I enter a time with minutes or seconds above 59, when the screen validates, then the
  system shows "Invalid Run at Time entered."
- Given I choose today as the run-at date but a time that has already passed, when the screen
  validates, then the system shows "Invalid Run at Time entered."
- Given I enter a valid future date and time, then the background job is scheduled to start at
  that date and time.

**Business Rules Covered:** BR-006 (date/time pairing), BR-007 (valid date), BR-008 (year
range), BR-009 (not before today), BR-010 (valid, not-yet-past time), BR-021 (scheduled or
immediate submission)

#### User Interface

**Screen:** SCRN1. Run at Date (row 15, DD/MM/YYYY) and Run at Time (row 17, HH:MM:SS) are both
optional. The offending field is highlighted when its validation fails.

---

## Epic 3: Delivery and Notification

This epic covers what happens after the user accepts a valid selection: the CSV is produced and
e-mailed, and the user is told when the job finishes.

---

### US-004 | Have the Per-School CSV E-Mailed to Me

**As a** school administration user,
**I want to** have the per-school enrolment/budget CSV assembled for my chosen month and
e-mailed to a configured recipient,
**so that** I receive the data without manual file handling.

**Priority:** P0 -- Must Have | **Confidence:** Medium (delivery helpers not staged)

#### Acceptance Criteria

- Given the job runs, then the per-school enrolment counts for the report month are written to a
  CSV with columns for school name, school code, last month's count, new enrolment, withdrawal,
  graduation/completion, transfer in/out, conversion in/out, computed number of students with
  percentage, last-year count with percentage, and budget count with percentage.
- Given a school has no movement for the period (all ten measure fields zero), then that school
  does not appear in the CSV.
- Given at least one school qualifies, then a total row is written at the end of the CSV.
- Given no school qualifies (no records produced), then no e-mail is sent and the job ends after
  cleanup.
- Given records are produced, then the CSV is e-mailed as an attachment to a recipient resolved
  from menu configuration. The exact e-mail mechanics are Unable to determine from source code
  (the delivery helpers are not staged).

**Business Rules Covered:** BR-011 (single background job), BR-014 (skip zero schools + total
row), BR-015 (no e-mail when no data), BR-016 (CSV e-mailed via configured target), BR-017
(counts and percentages), BR-018 (school name resolution)

#### User Interface

No screen is shown while the job runs. The user returns to the menu after pressing Cmd07. The
CSV arrives as an e-mail attachment.

---

### US-005 | Be Told When the Job Finishes

**As a** school administration user,
**I want to** receive a job queue message when the background download job completes,
**so that** I know the download has finished and whether the e-mail was expected.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 with a valid selection, then ONE background job (named SEN523JQ) is
  submitted.
- Given the job is submitted, then a job queue notification message identifying the job as
  "SEN523JQ" is sent for me when the job completes.
- Given the target job queue name is maintained in the menu system, then the job is placed on
  that queue without any change to this module.

**Business Rules Covered:** BR-011 (one job for the download), BR-020 (job queue from menu
option 8228), BR-019 (completion notification)

#### User Interface

No screen is shown while the job runs. The user returns to the menu after pressing Cmd07. The
completion message arrives on the user's job queue.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these when
planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Month range check defective | As staged, the "system month + 1" cap is always zero, so every non-zero report month is rejected and the module cannot submit a job. This blocks the entire module. | US-002 |
| No program-level authentication | The module relies on the calling menu and IBM i object authority only. There is no school user registration check or access level in the staged source. | US-001 |
| Email-address gate disabled | A former rule required users to have an email address before downloading data. The check is commented out, so the rule is not enforced. | US-004 |
| Delivery helpers not staged | SEN524 (month derivation), DEV567/DEV584/DEV568 (CSV/message assembly), and SMLFTPC1 (e-mail/FTP) are not staged, so the exact output and delivery behaviour cannot be fully documented. | US-004 |
| WRKDBT/SGPOST1 populators not staged | Who fills the per-run work members that feed the CSV is not in the staged source, so the source data cannot be confirmed. | US-004 |
| WORKFILE members not cleaned up | The WORKFILE member removal is commented out (temporary stop), so work members accumulate -- a storage risk. | US-004 |
| Job queue and e-mail targets resolved at runtime | The destination job queue and e-mail targets come from menu configuration values, invisible to the user. | US-004, US-005 |
| No confirmation before submission | Accepting immediately queues a job that e-mails a file. There is no "Are you sure?" step. | US-004 |

---

## Considerations for Modernisation

1. **Fix the month cap defect** (BR-005) -- the top priority, as it fully blocks the module.
2. **Add an explicit authorization check** (for example a role/permission or the school user
   authentication used elsewhere in the system) before showing the selection screen.
3. **Resolve the email-address gate:** re-enable it if the business still requires it, or remove
   the dead message and empty conditional.
4. **Document or stage the delivery helpers** so the CSV layout, month derivation, and e-mail
   behaviour are available for migration.
5. **Clean up all per-run work members** (re-enable the WORKFILE removal or use a single
   job-local scratch area).
6. **Show and validate the e-mail target** in the UI or in validated application configuration
   instead of an opaque menu option value.
7. **Add a confirmation summary** (month, scheduled start time) before the job is submitted.
8. **Replace the shared date utilities** with native date handling in modern RPG.
9. **Fix the stale DDS screen text** ("Event performance reporting selection screen").

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SEN522_Enrolment_Budget_Download_By_Sch\SEN522FM.DSPF*

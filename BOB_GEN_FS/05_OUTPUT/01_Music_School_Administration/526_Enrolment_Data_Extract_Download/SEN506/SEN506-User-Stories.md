# Enrolment Data Extract & Download
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Enrolment Data Extract &
Download module (SEN506CL/SEN506/SEN506JQ) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get a
business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Enrolment Data Extract & Download (S526) |
| Primary Program | SEN506 |
| Controller | SEN506CL |
| Batch Job | SEN506JQ |
| Menu | Music School Administration -- Enrolment Data Extract & Download |
| Business Area | Music School Administration |
| Primary Users | School administration users, data extract consumers |
| Access Level | No program-level check -- menu and object authority only |
| Source Files | SEN506CL.CLP, SEN506.RPG, SEN506FM.DSPF, SEN506JQ.CLP (staged) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the Enrolment Data Extract & Download module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | How users reach the module (and what is NOT checked) |
| Epic 2: Preparing the Extract Request | US-002, US-003, US-004 | Choosing month, options, and optional scheduling |
| Epic 3: Submission and Notification | US-005 | Background job submission and completion message |

---

## How to Access This Module

This module is accessed from the Music School Administration menu (menu name: "Enrolment
Data Extract & Download"). The exact menu option number was not confirmed from source code.
There is no program-level school user check in the staged entry point; access is enforced by
the calling menu and IBM i object authority.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option not confirmed from source) | SEN506CL |

---

## Epic 1: Access and Security

This epic covers how the module is reached and what access control exists in the staged
source.

---

### US-001 | Open the Module Directly from the Menu

**As a** school administration user,
**I want to** open the Enrolment Data Extract & Download module directly from the menu
without an extra sign-in or school user screen,
**so that** I can prepare a data extract with a single menu selection.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I have a user profile that can reach the Enrolment Data Extract & Download menu
  option, when I select it, then the selection screen opens immediately -- no
  authentication screen, no access-level prompt, no error message for unregistered users.
- Given I have no authority to run the module program, when I select the menu option, then
  access is denied by the menu or by IBM i object authority (the module source performs no
  check of its own).

**Business Rules Covered:** BR-001 (no program-level authentication in staged entry point)

#### User Interface

**Screen:** Enrolment Data Extract & Download selection screen (green-screen title:
'Student Enrolment Extract & Download', DDS record format: SCRN1). The screen opens with a
blank extract month, blank run-at date/time, and no options marked. Cmd01 returns to the
menu; Cmd07 accepts the selections.

---

## Epic 2: Preparing the Extract Request

This epic covers how the user describes the extract: which month, which of the four extract
types, and optionally when the background job should run.

---

### US-002 | Choose a Valid Report Month

**As a** school administration user,
**I want to** enter the month whose enrolment data I want extracted, and have the system
reject impossible months before I submit,
**so that** I never queue a job for a month that cannot produce data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Extract Month blank and press Enter, when the screen validates, then the
  system shows "Report month must not be blank !" and highlights the month field.
- Given I enter a value that is not a real month (for example 202613), when the screen
  validates, then the system shows "Report month must be in YYYYMM format."
- Given I enter a month after the current system month, when the screen validates, then the
  system shows "Report month must be <= system month."
- Given I enter a month outside the allowed year range, when the screen validates, then the
  system shows the range error message and highlights the month field.
- Given I enter a valid past or current month, then no month error is shown.

**Business Rules Covered:** BR-002 (month mandatory), BR-003 (valid year-month), BR-004
(year range), BR-005 (not in the future)

#### User Interface

**Screen:** SCRN1. The Extract Month field (row 7) takes 6 digits in YYYYMM format. The
current system date is shown at the top right for reference. The month field is highlighted
(red reverse image) with a cursor placed on it when a month validation fails.

---

### US-003 | Select the Extract Types to Run

**As a** school administration user,
**I want to** mark any combination of the four extract types -- by school/course/level, by
school/course/class type, dropout count, and by school/course/day from student class --
**so that** the background job produces exactly the data I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark one or more options with "X" next to each option label, then those extract
  types are included in the background job.
- Given I mark no options and try to continue, when the screen validates, then the system
  shows "At least one options must be selected." and highlights the option positions.
- Given I mark the Dropout Count option, then the background job runs TWO extract programs
  for that option, one after the other.
- Given I mark the "Enrolment Data By School, Course, Day" option, then the background job
  runs the student-class-based extract program for that option.
- Given I press Cmd01 at any point, then no job is submitted and I return to the menu.

**Business Rules Covered:** BR-006 (at least one option), BR-012 (single background job),
BR-016 (option-to-extract mapping)

#### User Interface

**Screen:** SCRN1. Under the label "Download include (X)" (row 10), four option lines appear
at rows 11-14: "Enrolment Data By School, Course, Level", "Enrolment Data By School, Course,
Class Type", "Download Dropout Count", and "Enrolment Data By School, Course, Day (Extract
from Student Class)". Each option has a one-character input position where the user types
X to include it.

---

### US-004 | Schedule the Extract for a Later Date and Time

**As a** school administration user,
**I want to** optionally specify a run-at date and time for the extract job, with the
system checking the values are real and in the future,
**so that** I can prepare the request now and have the extract run automatically later.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank, then the job is submitted to run
  immediately.
- Given I enter a Run at Date but leave the Run at Time zero, when the screen validates,
  then the system shows "Invalid Run at Date entered."
- Given I enter a Run at Time but leave the Run at Date blank, when the screen validates,
  then the system shows "Run at Time can only be 0 if the Run at Date is blank."
- Given I enter an impossible date (for example 31/02), when the screen validates, then the
  system shows "Invalid Run at Date entered."
- Given I enter a date before today, when the screen validates, then the system shows
  "Run at Date cannot be before Current Date."
- Given I enter a time with minutes or seconds above 59, when the screen validates, then the
  system shows "Invalid Run at Time entered."
- Given I choose today as the run-at date but a time that has already passed, when the
  screen validates, then the system shows "Invalid Run at Time entered."
- Given I enter a valid future date and time, then the background job is scheduled to start
  at that date and time.

**Business Rules Covered:** BR-007 (date/time pairing), BR-008 (valid date), BR-009 (year
range), BR-010 (not before today), BR-011 (valid, not-yet-past time), BR-014 (scheduled
submission)

#### User Interface

**Screen:** SCRN1. Run at Date (row 17, DD/MM/YYYY) and Run at Time (row 19, HH:MM:SS) are
both optional. The offending field is highlighted when its validation fails.

---

## Epic 3: Submission and Notification

This epic covers what happens after the user accepts a valid selection.

---

### US-005 | Have the Extract Run in the Background and Be Told When It Finishes

**As a** school administration user,
**I want to** submit my selection as a single background job and receive a message when it
completes,
**so that** I can continue working and know when the extract output is ready.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 (Accept Selections) with a valid month, at least one option, and
  either no schedule or a valid future schedule, then ONE background job (named SEN506JQ)
  is submitted regardless of how many options I marked.
- Given I marked three options, then the single job runs the three corresponding extract
  programs in the fixed order option 1, option 2, option 3 (two programs), option 4 --
  skipping any option I did not mark.
- Given the job is submitted, then a job queue notification message identifying the job as
  "SEN506" is sent for me when the job completes.
- Given the target job queue name is maintained in the menu system, then the job is placed
  on that queue without any change to this module.
- The detailed content and output of each extract program is Unable to determine from
  source code (the extract programs are not staged).

**Business Rules Covered:** BR-012 (one job for all extracts), BR-013 (job queue from menu
option 8228), BR-014 (scheduled or immediate), BR-015 (completion notification), BR-016
(option mapping)

#### User Interface

No screen is shown while the job runs. The user returns to the menu after pressing Cmd07.
The completion message arrives on the user's job queue.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these when
planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No program-level authentication | The module relies on the calling menu and IBM i object authority only. There is no school user registration check or access level in the staged source. | US-001 |
| Email-address gate disabled | A former rule required users to have an email address in the employee master before downloading data. The check is commented out of the current source, so the rule is not enforced. | US-005 |
| Extract programs not staged | The five extract programs (SEN507C1-C4, SST910JQ) are not in the staged source, so the exact data content, output destination, and failure behaviour of the extracts cannot be documented. | US-003, US-005 |
| Job queue resolved at runtime | The destination job queue comes from a menu configuration value (8228). A misconfiguration is invisible to the user. | US-005 |
| No confirmation before submission | Accepting immediately queues up to five extract programs. There is no "Are you sure?" step. | US-005 |
| Retrievable but unused user number | The module looks up the logged-on user's preference record at startup but does not use the result in the staged source; its purpose is unclear. | US-001 |

---

## Considerations for Modernisation

1. **Add an explicit authorization check** (for example a role/permission or the school user
   authentication used elsewhere in the system) before showing the selection screen.
2. **Resolve the email-address gate:** re-enable it if the business still requires it, or
   remove the dead message and empty conditional from the source.
3. **Document or stage the extract programs** so the data dictionary of each extract is
   available for migration.
4. **Show the target job queue** on the screen or manage it in validated application
   configuration instead of an opaque menu option value.
5. **Add a confirmation summary** (month, options, scheduled start time) before the job is
   submitted.
6. **Add job status tracking** so users can see queued/running/finished/failed state and
   where output files are written.
7. **Replace the seven shared date utilities** with native date handling in modern RPG.
8. **Fix the ERR,8 grammar** ("At least one options must be selected.") and the stale DDS
   screen text ("Event performance reporting selection screen").

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SEN506_Enrolment_Data_Extract_Download\SEN506FM.DSPF*

# Act Student Cls & Initial Cls Download
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Act Student
Cls & Initial Cls Download module (SST985CL/SST985) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so
that [I get a business outcome]. Acceptance criteria describe what must be true
for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Act Student Cls & Initial Cls Download |
| Primary Program | SST985 |
| Controller | SST985CL |
| Batch Job | SST986JQ (calls SST987, then SST986) |
| Menu | Music School Administration -- Student |
| Business Area | Music School Administration |
| Primary Users | Student administration users with access to the menu |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 4 user stories in this document are grouped into 4 epics. Each epic covers a
distinct business theme within the Act Student Cls & Initial Cls Download
module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Selecting the Extraction Scope | US-001, US-002 | Choosing schools, course units and the As-At date |
| Epic 2: Scheduling and Submitting the Run | US-003 | Running the extraction now or at a future date and time |
| Epic 3: Receiving the Result | US-004 | Getting the active-student extract by email in CSV format |
| Epic 4: Safe Cancellation | (see US-001 AC) | Leaving the screen without leaving temporary data behind |

---

## How to Access This Module

This module is accessed from the Student area of the Music School Administration
menu. The module does not perform an in-module program authority check; access
is enforced by the calling menu and IBM i object authority. A typed school code
is checked for existence only; the school-authorization rejection is not active
in this module's source.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Student | (option not confirmed from source) | SST985CL |

---

## Epic 1: Selecting the Extraction Scope

This epic covers choosing which schools and course units are covered by the
active-student extract and the As-At date the extract is based on.

---

### US-001 | Pick Schools and Course Units for the Extract

**As a** student administration user,
**I want to** restrict the active-student extract to specific schools and
specific course units (or select many at once),
**so that** the extract only covers the part of the business I am responsible
for.

**Acceptance criteria**
- I can enter one school code; if the code does not exist I am told the school
  code does not exist and the entry is not accepted.
- I can pick several schools in one multi-select screen and the selection is
  confirmed on the main screen.
- I can enter one course unit; if the unit does not exist I am told the course
  unit does not exist and the entry is not accepted.
- I can pick several course units in one multi-select screen.
- If I enter nothing, the run covers the default scope (all).
- Pressing Return (Cmd 01) leaves the screen without submitting a run and
  removes my temporary selection data.

### US-002 | Pick the As-At Date

**As a** student administration user,
**I want to** choose the date the extract is taken "as at",
**so that** the extract lists the students and classes that were active on the
exact date I am reviewing, rather than on a calendar-month basis.

**Acceptance criteria**
- The As-At date field is pre-filled with today's date when the screen opens.
- The As-At date is required; a blank value is rejected with an error message.
- An invalid date or a date in an unsupported year range is rejected with an
  error message.
- The extract is date-based (DD/MM/YYYY); there is no report-month or From/To
  range selection.

---

## Epic 2: Scheduling and Submitting the Run

This epic covers running the extraction immediately or at a later scheduled time.

---

### US-003 | Run the Extract Now or Schedule It

**As a** student administration user,
**I want to** either let the extract run straight away or schedule it for a
future date and time,
**so that** I can time the email delivery to my working day.

**Acceptance criteria**
- If I leave both Run at Date and Run at Time blank, the run is submitted
  immediately and I see a message that the batch job has been submitted.
- I can enter a future Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS); the
  job is scheduled for that time on the batch queue.
- Entering only the date, or only the time, is rejected.
- An invalid date, a date in an unsupported year, or a date before the current
  date is rejected with an error message.
- An invalid time (for example minutes or seconds above 59, or an earlier time
  on the current date) is rejected with an error message.
- Accepting the screen (Cmd 07) saves the selections and hands over to the
  submission step.

---

## Epic 3: Receiving the Result

This epic covers delivery of the extract to the requester.

---

### US-004 | Receive the Active-Student Extract by Email

**As a** student administration user,
**I want to** receive the active-student result as a CSV attachment by email,
**so that** I can analyse it in my own spreadsheet tools.

**Acceptance criteria**
- The background run builds the list of students active as at the chosen date,
  within my school / course-unit scope.
- Each student row shows the student number and name, the school, the As-At
  class number, course unit and description, and the class start and end dates.
- Each student row also shows the initial class block: initial school, initial
  class number, initial course unit and description, and the initial class
  start and end dates.
- Each student row shows the As-At course fee (tuition, faculty, miscellaneous
  and assistant components combined, looked up as at the chosen date) and the
  GST amount computed with the GST rate effective on that date.
- Students are listed in a stable order (student number first).
- The result is emailed as a CSV file plus a message file to the configured
  mail target.
- If the email attachment cannot be prepared, the run finishes without
  delivering the email and leaves no temporary files behind.

---

## Out of Scope / Not Determinable From Source

- The exact rules that decide which students are "active as at" a date are in
  program SST987, whose source was not found in any searched library. Unable to
  determine from source code.
- The email server target and attachment target are configured in menu options
  200 and 214; their configured values are environment data, not source.
- The email address and message text parameters passed to the email-setup
  program are blank in the source; how the recipient is determined is Unable to
  determine from source code.

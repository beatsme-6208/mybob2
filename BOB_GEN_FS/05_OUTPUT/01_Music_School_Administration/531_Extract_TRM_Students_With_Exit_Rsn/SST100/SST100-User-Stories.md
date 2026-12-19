# Extract TRM Students With Exit Rsn
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Extract TRM
Students With Exit Rsn module (SST100CL/SST100) from the perspective of the people
who use it. Stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners, and testers can review them without needing to
understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Extract TRM Students With Exit Rsn |
| Primary Program | SST100 |
| Controller | SST100CL |
| Batch Job | SST101JQ (calls SST101, then SST102, SST103, SST104) |
| Menu | Music School Administration -- Student |
| Business Area | Music School Administration |
| Primary Users | Student administration users with access to the menu |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 5 user stories in this document are grouped into 4 epics. Each epic covers a
distinct business theme within the Extract TRM Students With Exit Rsn module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Selecting the Extraction Scope | US-001, US-002 | Choosing schools, courses, exit reasons and the termination month window |
| Epic 2: Scheduling and Submitting the Run | US-003 | Running the extraction now or at a future date and time |
| Epic 3: Receiving the Result | US-004 | Getting the termination extract by email in CSV format |
| Epic 4: Safe Cancellation | US-005 | Leaving the screen without leaving temporary data behind |

---

## How to Access This Module

This module is accessed from the Student area of the Music School Administration
menu. The module does not perform an in-module program authority check; access is
enforced by the calling menu and IBM i object authority. School scope is additionally
limited to the schools the user is authorised for.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Student | (option not confirmed from source) | SST100CL |

---

## Epic 1: Selecting the Extraction Scope

This epic covers choosing which schools, courses and exit reasons are covered by the
termination extract and which termination month window it spans.

---

### US-001 | Pick Schools and Courses for the Extract

**As a** student administration user,
**I want to** restrict the terminated-student extract to specific schools and specific
course codes (or select many at once),
**so that** the extract only covers the part of the business I am responsible for.

**Acceptance criteria**
- I can enter one school code; if the code does not exist I am told the school code
  does not exist and the entry is not accepted.
- I can enter a school I am not authorised for; I am told I am not authorised and the
  entry is not accepted.
- I can pick several schools in one multi-select screen and the selection is confirmed
  on the main screen.
- I can enter one course code; if the code does not exist I am told the course code
  does not exist.
- I can pick several course codes in one multi-select screen by course base.
- If I enter nothing, the run later covers all my authorised schools and all standard
  courses.

### US-002 | Pick the Exit Reason and the Termination Month Window

**As a** student administration user,
**I want to** choose an exit reason and a termination month range (From month and To
month),
**so that** the extract lists exactly the students who left in my window and for the
reason I am investigating.

**Acceptance criteria**
- I can enter an exit reason code; a code that does not exist is rejected with an
  error message.
- I can pick several exit reasons in one multi-select screen.
- Both From month and To month must be entered in YYYYMM format; blank or badly
  formatted months are rejected with an error message.
- A window wider than 12 months is rejected with an error message.

---

## Epic 2: Scheduling and Submitting the Run

This epic covers running the extraction immediately or at a later scheduled time.

---

### US-003 | Run the Extract Now or Schedule It

**As a** student administration user,
**I want to** either let the extract run straight away or schedule it for a future
date and time,
**so that** I can time the email delivery to my working day.

**Acceptance criteria**
- If I leave both Run at Date and Run at Time blank, the run is submitted immediately
  and I see a message that the batch job has been submitted.
- I can enter a future Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS); the job is
  scheduled for that time on the batch queue and I see a submission confirmation.
- Entering only the date, or only the time, is rejected.
- An invalid date, a date in an unsupported year, or a date before the current date is
  rejected with an error message.
- An invalid time (for example seconds above 59, or an earlier time on the current
  date) is rejected with an error message.
- Accepting the screen (Cmd 07) saves the selections and hands over to the submission
  step.

---

## Epic 3: Receiving the Result

This epic covers delivery of the extract to the requester.

---

### US-004 | Receive the Termination Extract by Email

**As a** student administration user,
**I want to** receive the terminated-students result as a CSV attachment by email,
**so that** I can analyse it in my own spreadsheet tools.

**Acceptance criteria**
- The batch run builds the list of school and class combinations whose class period
  overlaps the termination month window.
- Only classes whose course exists and whose course code is within my selection are
  included.
- The result is emailed as a CSV file plus a message file to the configured mail
  target.
- If the email attachment cannot be prepared, the run finishes without delivering the
  email (no partial files are left on the shared folder).

---

## Epic 4: Safe Cancellation

This epic covers leaving the screen without side effects.

---

### US-005 | Cancel Without Leaving Temporary Data

**As a** student administration user,
**I want to** press Return (Cmd 01) to leave the screen at any time,
**so that** no partial selection is run and no temporary work data is left behind.

**Acceptance criteria**
- Pressing Return ends the request without submitting any batch job.
- The temporary selection files created for my request are removed.
- I am returned to the calling menu.

---

## Out of Scope / Not Determinable From Source

- The exact layout and column contents of the final report are produced by programs
  SST102, SST103 and SST104, whose source was not found in any searched library.
  Unable to determine from source code.
- The multi exit-reason selection program (SGM713) source was not found; its screen
  behaviour is: Unable to determine from source code.
- The email server target and attachment target are configured in menu options 200 and
  214; their configured values are environment data, not source.

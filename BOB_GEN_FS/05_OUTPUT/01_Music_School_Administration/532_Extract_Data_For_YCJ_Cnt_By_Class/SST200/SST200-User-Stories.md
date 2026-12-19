# Extract Data For YCJ Cnt By Class#
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Extract Data
For YCJ Cnt By Class# module (SST200CL/SST200) from the perspective of the people
who use it. Stories are written in plain business language, grouped by theme, so
that business stakeholders, product owners, and testers can review them without
needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so
that [I get a business outcome]. Acceptance criteria describe what must be true
for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Extract Data For YCJ Cnt By Class# |
| Primary Program | SST200 |
| Controller | SST200CL |
| Batch Job | SST201JQ (calls SST201, then SST202, SST204) |
| Menu | Music School Administration -- Student |
| Business Area | Music School Administration |
| Primary Users | Student administration users with access to the menu |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 4 user stories in this document are grouped into 4 epics. Each epic covers a
distinct business theme within the Extract Data For YCJ Cnt By Class# module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Selecting the Extraction Scope | US-001, US-002 | Choosing schools, courses and the report month |
| Epic 2: Scheduling and Submitting the Run | US-003 | Running the extraction now or at a future date and time |
| Epic 3: Receiving the Result | US-004 | Getting the YCJ-by-class extract by email in CSV format |
| Epic 4: Safe Cancellation | (see US-001 AC) | Leaving the screen without leaving temporary data behind |

---

## How to Access This Module

This module is accessed from the Student area of the Music School Administration
menu. The module does not perform an in-module program authority check; access is
enforced by the calling menu and IBM i object authority. School scope is
additionally limited to the schools the user is authorised for.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Student | (option not confirmed from source) | SST200CL |

---

## Epic 1: Selecting the Extraction Scope

This epic covers choosing which schools and course codes are covered by the YCJ
by-class extract and which report month it is for.

---

### US-001 | Pick Schools and Courses for the Extract

**As a** student administration user,
**I want to** restrict the YCJ-by-class extract to specific schools and specific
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
- I can pick several course codes in one multi-select screen.
- If I enter nothing, the run later covers all my authorised schools and all standard
  courses.
- Pressing Return (Cmd 01) leaves the screen without submitting a run and removes my
  temporary selection data.

### US-002 | Pick the Report Month

**As a** student administration user,
**I want to** choose the report month for the YCJ-by-class extract,
**so that** the extract lists the classes that were running in the month I am
reviewing.

**Acceptance criteria**
- The report month field is pre-filled with the current year-month when the screen
  opens.
- I must enter the report month in YYYYMM format; a blank month is rejected with an
  error message.
- A badly formatted month is rejected with an error message.
- This extract uses a single report month; there is no From/To range and no exit
  reason selection.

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

### US-004 | Receive the YCJ-by-Class Extract by Email

**As a** student administration user,
**I want to** receive the YCJ-by-class result as a CSV attachment by email,
**so that** I can analyse it in my own spreadsheet tools.

**Acceptance criteria**
- The batch run converts the report month to a day window (first day to last day of
  the month).
- The batch builds the list of classes whose class period overlaps that month window.
- Only classes whose course exists and whose course code is within my selection are
  included.
- Each included class is enriched with its class schedule details: class day, start
  time and class teacher from the matching schedule record.
- The YCJ count columns are added by the downstream report programs (SST202/SST204).
- The result is emailed as a CSV file plus a message file to the configured mail
  target.
- If the email attachment cannot be prepared, the run finishes without delivering the
  email (no partial files are left on the shared folder).

---

## Out of Scope / Not Determinable From Source

- The exact YCJ count columns and report layout are produced by programs SST202 and
  SST204, whose source was not found in any searched library. Unable to determine
  from source code.
- The specific multi-select programs used by this screen were not re-confirmed from
  the staged source for this module; the selection family follows the shared
  multi-select pattern.
- The email server target and attachment target are configured in menu options 200
  and 214; their configured values are environment data, not source.

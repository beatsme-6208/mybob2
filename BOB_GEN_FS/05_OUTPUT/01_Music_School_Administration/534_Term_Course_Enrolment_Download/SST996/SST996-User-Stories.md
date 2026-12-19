# New Term Course Enrolement Download
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the New Term
Course Enrolement Download module (SST996CL/SST996) from the perspective of the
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
| Module | Term Course Enrolment Download (New Term Course Enrolement Download) |
| Primary Program | SST996 |
| Controller | SST996CL |
| Batch Job | SST998JQ (calls SST999, then SST998) |
| Menu | Music School Administration -- Student |
| Business Area | Music School Administration |
| Primary Users | Student administration users with access to the menu |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 4 user stories in this document are grouped into 4 epics. Each epic covers a
distinct business theme within the Term Course Enrolment Download module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Selecting the Extraction Scope | US-001, US-002 | Choosing schools, course codes and the report month |
| Epic 2: Scheduling and Submitting the Run | US-003 | Running the extraction now or at a future date and time |
| Epic 3: Receiving the Result | US-004 | Getting the term-course enrolment extract by email in CSV format |
| Epic 4: Safe Cancellation | (see US-001 AC) | Leaving the screen without leaving temporary data behind |

---

## How to Access This Module

This module is accessed from the Student area of the Music School Administration
menu. The module does not perform an in-module program authority check; access
is enforced by the calling menu and IBM i object authority. A typed school code
is checked for existence only; when no school is chosen, the run is limited to
the schools the user is authorised for.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Student | (option not confirmed from source) | SST996CL |

---

## Epic 1: Selecting the Extraction Scope

This epic covers choosing which schools and course codes are covered by the
term-course enrolment extract and which report month it is for.

---

### US-001 | Pick Schools and Course Codes for the Extract

**As a** student administration user,
**I want to** restrict the term-course enrolment extract to specific schools
and specific course codes (or select many at once),
**so that** the extract only covers the part of the business I am responsible
for.

**Acceptance criteria**
- I can enter one school code; if the code does not exist I am told the school
  selected does not exist and the entry is not accepted.
- I can pick several schools in one multi-select screen and the selection is
  confirmed on the main screen.
- I can enter one course code; if the code does not exist I am told the course
  code selected does not exist and the entry is not accepted.
- I can pick several course codes in one multi-select screen.
- If I enter no school, the run later covers every school I am authorised for.
- If I enter no course code, the run later covers every course code.
- Pressing Return (Cmd 01) leaves the screen without submitting a run and
  removes my temporary selection data.

### US-002 | Pick the Report Month

**As a** student administration user,
**I want to** choose the report month for the term-course enrolment extract,
**so that** the extract reflects the new-intake enrolment position for the
month I am reviewing.

**Acceptance criteria**
- The report month field is pre-filled with the current year-month when the
  screen opens.
- The report month is required; a blank month is rejected with an error
  message.
- The report month must be in YYYYMM form; a badly formed month is rejected
  with an error message.
- A month in an unsupported year range is rejected with an error message.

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

### US-004 | Receive the Term-Course Enrolment Extract by Email

**As a** student administration user,
**I want to** receive the term-course enrolment result as a CSV attachment by
email,
**so that** I can analyse it in my own spreadsheet tools.

**Acceptance criteria**
- The background run builds a per-course list for the report month within my
  school / course-code scope.
- Each course row shows the school name and school code.
- Each course row shows the course base, the course, the level, and whether it
  is a group or individual course.
- Each course row shows the peak classification (peak, non-peak, or Sat/Sun).
- Each course row shows the maximum number of students and the current active
  student count.
- Each course row shows the class number and the actual start and end dates.
- The result is prefixed by a title row for the report month and a column
  header row.
- The result is emailed as a CSV file plus a message file to the configured
  mail target.
- If the email attachment cannot be prepared, the run finishes without
  delivering the email and leaves no temporary files behind.

---

## Out of Scope / Not Determinable From Source

- The exact rules that decide which courses appear per school for the report
  month are in program SST999, whose source was not found in any searched
  library. Unable to determine from source code.
- The multi-course-code selection program (SST997) was not found in any
  searched library; its screen and selection behaviour are Unable to determine
  from source code.
- The email server target and attachment target are configured in menu options
  200 and 214; their configured values are environment data, not source.
- The email address and message text parameters passed to the email-setup
  program are blank in the source; how the recipient is determined is Unable to
  determine from source code.

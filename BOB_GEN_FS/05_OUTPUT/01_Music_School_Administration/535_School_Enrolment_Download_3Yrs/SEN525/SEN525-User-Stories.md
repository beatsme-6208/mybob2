# School Enrolment Download ( 3 Years )
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the School
Enrolment Download ( 3 Years ) module (SEN525CL/SEN525) from the perspective of
the people who use it. Stories are written in plain business language, grouped
by theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so
that [I get a business outcome]. Acceptance criteria describe what must be true
for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | School Enrolment Download ( 3 Years ) |
| Primary Program | SEN525 |
| Controller | SEN525CL |
| Batch Job | SEN525JQ (calls SEN527, SEN529, SEN528) |
| Menu | Music School Administration -- Student |
| Business Area | Music School Administration |
| Primary Users | Student administration users with access to the menu and an email address on file |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 4 user stories in this document are grouped into 4 epics. Each epic covers a
distinct business theme within the School Enrolment Download ( 3 Years ) module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Being Eligible to Use the Module | US-001 | Having program access and an email address on file |
| Epic 2: Setting the Report Period | US-002 | Choosing the As-At month; the 3-year period is derived automatically |
| Epic 3: Scheduling and Submitting the Run | US-003 | Running the extraction now or at a future date and time |
| Epic 4: Receiving the Result | US-004 | Getting the 3-year enrolment extract by email in CSV format |

---

## How to Access This Module

This module is accessed from the Student area of the Music School Administration
menu. The controller performs a program authorization check (SGM580, category
SCH, program SEN525) before the screen is shown, and the module additionally
requires the user to have an email address in the employee master.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Student | (option not confirmed from source) | SEN525CL |

---

## Epic 1: Being Eligible to Use the Module

This epic covers the prerequisites a user must satisfy before the extract can be
run.

---

### US-001 | Be Authorised and Have an Email Address

**As a** student administration user,
**I want to** be able to open the 3-year enrolment download only if I am
authorised for the program and have an email address on file,
**so that** the extract is delivered to me and restricted to people who may use
it.

**Acceptance criteria**
- If I am not authorised for the program, the module ends without showing the
  screen.
- If I do not have an email address in the employee master, I am told "You do
  not have email address in employee master." and I cannot accept the screen.
- Once my email address is on file, I can use the module normally.

---

## Epic 2: Setting the Report Period

This epic covers choosing the reference month from which the 3-year period is
derived.

---

### US-002 | Pick the As-At Month and See the Derived 3-Year Period

**As a** student administration user,
**I want to** enter a single "As At Month" and have the 3-year report period
derived for me,
**so that** I always get a consistent three-year enrolment history ending at the
month I care about.

**Acceptance criteria**
- The As At Month is required, in YYYYMM form; a blank month is rejected with
  an error message.
- A badly formed month or a month in an unsupported year range is rejected with
  an error message.
- The screen shows the computed Period From and Period To: the period is the
  36 months (3 years) ending at the As At Month.
- I cannot edit the Period From or Period To directly; they are derived from the
  As At Month.
- There is no school or course selection; the extract covers the full business
  scope (all schools).

---

## Epic 3: Scheduling and Submitting the Run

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
- Accepting the screen (Cmd 07) hands over to the submission step.

---

## Epic 4: Receiving the Result

This epic covers delivery of the extract to the requester.

---

### US-004 | Receive the 3-Year Enrolment Extract by Email

**As a** student administration user,
**I want to** receive the 3-year school enrolment result as a CSV attachment by
email,
**so that** I can analyse the enrolment history in my own spreadsheet tools.

**Acceptance criteria**
- The background run builds the school enrolment data for the 36-month period
  ending at my As At Month.
- The report is produced for the full business scope (all schools).
- The result is emailed to my email address as a CSV file plus a message file
  to the configured mail target.
- If the email attachment cannot be prepared, the run finishes without
  delivering the email.
- Temporary working files for the run are removed, except the output file
  member which is currently retained after the run.

---

## Out of Scope / Not Determinable From Source

- The exact enrolment report columns, title and layout are produced by
  programs SEN527, SEN529 and SEN528, whose source was not found in any
  searched library. Unable to determine from source code.
- The email server target and attachment target are configured in menu options
  200 and 214; their configured values are environment data, not source.
- The email address and message text parameters passed to the email-setup
  program are blank in the source; how the recipient is determined is Unable to
  determine from source code.

# Enrolment & Dropout By Comm. Month
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Enrolment & Dropout
By Comm. Month module (SST783CL/SST783/SST784/SST784JQ) from the perspective of the
people who use it. Stories are written in plain business language, grouped by theme,
so that business stakeholders, product owners, and testers can review them without
needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Enrolment & Dropout By Comm. Month |
| Primary Program | SST783 |
| Controller | SST783CL |
| Screen File | SST783FM (SCRN1) |
| Batch Driver | SST784JQ |
| Batch Aggregation | SST784 |
| Menu | Music School Administration (exact option number not confirmed from source) |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

---

## Table of Contents

1. [Roles](#1-roles)
2. [Theme A -- Making the Selection](#2-theme-a--making-the-selection)
3. [Theme B -- Validation and Errors](#3-theme-b--validation-and-errors)
4. [Theme C -- Job Submission](#4-theme-c--job-submission)
5. [Theme D -- Report Production (Batch)](#5-theme-d--report-production-batch)
6. [Theme E -- Cancellation and Cleanup](#6-theme-e--cancellation-and-cleanup)
7. [Out of Scope](#7-out-of-scope)

---

## 1. Roles

| Role | Description |
|---|---|
| Reporter | An authorised staff user who runs enrolment/dropout performance reports for management review |
| System (batch) | The unattended batch job that extracts, counts, and prints the selected reports |

---

## 2. Theme A -- Making the Selection

### US-001: Select the commencement-month period and as-at month

**As a** Reporter, **I want to** key a commencement-month From and To period plus a
"month as at" reference month, **so that** the report covers exactly the student
cohort I need and the counts run up to a consistent reference point.

**Acceptance Criteria:**
- From, To and As At are six-digit YYYYMM months.
- The As At field is pre-filled with the current month when the screen opens.
- To must be on or after From; As At must be after From, on/after To, and no more than
  12 months after From (the screen message reads "greater than 13 months" -- see
  US-006 note).
- Each Enter re-validates the whole selection set.

### US-002: Narrow the run to a teacher

**As a** Reporter, **I want to** enter a teacher number (optionally), **so that** the
counts are restricted to that teacher's classes when I need a single-teacher view.

**Acceptance Criteria:**
- Teacher # is optional; blank means all teachers.
- When entered, the teacher must exist in the Teacher Master; otherwise
  "Teacher # is not valid." is shown and the field is highlighted.
- The teacher's full name is resolved and displayed once the number is validated.

### US-003: Narrow the run to school base(s)

**As a** Reporter, **I want to** either key a single school base number or open the
multi-school selection, **so that** the report covers one school or any combination
of schools I need.

**Acceptance Criteria:**
- A single keyed school number must exist in the School Master; otherwise
  "School base selected does not exist."
- Cmd02 opens the multi-school selection program (SST632); on return the field shows
  "Multi-selected" and is write-protected.
- When no school is selected at all, the run is intended to cover all schools
  (the per-user school authority check for this case is disabled in the current
  source -- see US-008).

### US-004: Narrow the run to course unit(s)

**As a** Reporter, **I want to** either key a single course unit or open the
multi-course-unit selection, **so that** the report covers specific course units or
all of them.

**Acceptance Criteria:**
- A single keyed course unit must exist; otherwise "Course unit selected does not
  exist."
- Cmd04 opens the multi-course-unit selection program (SST633); on return the field
  shows "Multi-selected" and is write-protected.
- Blank means all course units are included.

### US-005: Choose which reports to produce

**As a** Reporter, **I want to** tick report 1 (Active & Dropout Count By Teacher),
report 2 (Summary Of Dropout By Teacher, Course), or both, **so that** I only pay
print cost for what I need.

**Acceptance Criteria:**
- Each report box accepts 'X' (selected) or blank.
- At least one report must be marked; otherwise "At least one report must be
  selected. Please use 'X' only" is shown and both boxes are highlighted.
- In batch, only the marked reports are printed.

---

## 3. Theme B -- Validation and Errors

### US-006: Get clear, field-level error feedback

**As a** Reporter, **I want to** see a specific error message on the error line and
the offending field highlighted, **so that** I can correct the selection quickly
without guessing which value is wrong.

**Acceptance Criteria:**
- Each rule (blank month, bad YYYYMM, ordering, span, report selection, run date/time)
  has its own message; the full list is in the Business Rules Wiki section 10.
- Note: the span-limit message reads "Months difference must not be greater than 13
  months." although the enforced limit is a difference greater than 12 months.
- The year-range message for a month value is supplied by the shared utility (DAT506)
  rather than a fixed text.
- Errors do not discard other valid entries; the screen is redisplayed for correction.

### US-007: Schedule the run for a later date and time

**As a** Reporter, **I want to** optionally give a run-at date and time, **so that**
the report is produced off-peak or before a meeting without me staying at the
terminal.

**Acceptance Criteria:**
- Date (DD/MM/YYYY) and time (HH:MM:SS) are both optional but must be given
  together.
- The date must be a valid, allowed year range date, not in the future.
- The time must be within 00:00:00..23:59:59; if the date is today the time must not
  be earlier than the current time.
- If a schedule was given, the job is submitted with that schedule instead of running
  immediately.

### US-008: See only the schools I am authorised for

**As a** Reporter, **I want to** have my school scope restricted by my user profile
authorisation, **so that** I cannot extract data for schools outside my area of
responsibility.

**Acceptance Criteria:**
- The source contains a per-school authority check (user profile, sales team/staff
  scope) that is present but disabled (commented out) in the current code version.
- Therefore this story is currently NOT satisfied for the all-schools and
  single-school cases; behaviour in production cannot be confirmed from staged source
  ("Unable to determine from source code").
- Flag for business: confirm whether the restriction is enforced elsewhere (menu
  level) or has been intentionally removed.

---

## 4. Theme C -- Job Submission

### US-009: Submit the report job to the print queue

**As a** Reporter, **I want to** press Accept Selections and have the report job
submitted to the department print job queue, **so that** I get confirmation and can
continue working while it runs.

**Acceptance Criteria:**
- Accept (Cmd07) is only honoured after the full validation chain passes.
- The job queue is taken from the system menu configuration (menu option 9322), not
  hard-coded.
- The submitted job is named RET_DRP.
- A job-queue message with display text "Ret_Drp" is raised for the submitted job.

---

## 5. Theme D -- Report Production (Batch)

### US-010: Produce the Active & Dropout Count By Teacher report (report 1)

**As a** Reporter, **I want** the batch job to count, for every month from the From
month to the As At month, how many students are active and how many dropped out, per
teacher and class, **so that** I can see cohort retention trend month by month.

**Acceptance Criteria:**
- Only classes whose actual start date falls inside the From..To month window are
  included.
- An "active" count for a month includes a student record whose enrolment span covers
  that month (an open-ended record with no end date is treated as active to 9999).
- A "dropout" count for a month is based on records ending in the previous month's
  window.
- Teacher attribution uses the class-teacher assignment effective dates around the
  middle of each month; the teacher filter and school filter are applied.
- Output is a 180-line, 12 CPI print via printer file SST785RP/SST785R2 (exact
  columns: Unable to determine from source code -- print program not staged).

### US-011: Produce the Summary Of Dropout By Teacher, Course report (report 2)

**As a** Reporter, **I want** the batch job to summarise dropouts by teacher and
course, **so that** I can see which courses lose students most.

**Acceptance Criteria:**
- The report is built from the same per-month aggregation as report 1.
- Rows are grouped/ordered by school, teacher, course base and course name.
- Output is a 180-line, 12 CPI print via printer file SST786RP (exact columns:
  Unable to determine from source code -- print program not staged).
- Known defect to verify: the staged sort key lists the course name twice; the
  intended second key is probably the course unit name.

### US-012: Leave no temporary data behind after the batch run

**As a** Reporter, **I want** the batch job to clean up all of its temporary work
files after finishing, **so that** leftover data from a failed or abandoned run can
not contaminate a later run.

**Acceptance Criteria:**
- On completion, all file overrides are removed and the temporary members (class
  extraction, aggregation and its view, school set, course set) are zeroed.
- The controller similarly zeroes its members if the user cancels.

---

## 6. Theme E -- Cancellation and Cleanup

### US-013: Cancel without side effects

**As a** Reporter, **I want to** press Return (Cmd01) at any point and be returned to
the menu with no job submitted, **so that** a changed mind has no consequence.

**Acceptance Criteria:**
- No report job is submitted.
- The temporary work-file members allocated for this run are zeroed and file
  overrides removed.

---

## 7. Out of Scope

The following are intentionally not covered by this module:

- Maintenance of students, classes, teachers, or schools (separate administration
  modules).
- The report layouts themselves (owned by the unstaged print programs SST785/SST786
  and their printer files).
- Class-set extraction detail (owned by the unstaged program SST791).
- Enrolment/dropout reporting by ACTIVE month -- that is a different module
  (SST787), which uses a different dropout rule (no dropout counted in the first
  month; prior-month active minus current-month active, with end-month alignment for
  transfer/termination transactions).

---

*End of SST783 User Stories (Business View v2.0)*
*Stories traced to local staged source: SST783CL.CLP, SST783.RPG, SST783FM.DSPF, SST784.RPG, SST784JQ.CLP*
*Document standard: Business View v2 | December 2026*

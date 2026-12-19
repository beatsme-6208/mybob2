# Intake & Rejoin Report By Teacher
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Intake & Rejoin
Report By Teacher module (SST792CL/SST792/SST793/SST793JQ) from the perspective of
the people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review them
without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Intake & Rejoin Report By Teacher |
| Primary Program | SST792 |
| Controller | SST792CL |
| Screen File | SST792FM (SCRN1) |
| Batch Driver | SST793JQ (job name RET_DRP) |
| Batch Aggregation | SST793 (per-class intake/rejoin counts); SST791 (class extraction, not staged) |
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
| Reporter | An authorised staff user who runs new-intake and rejoin reports by teacher and course for management review |
| System (batch) | The unattended batch job that extracts the class set, counts new-intake and rejoin students per class commencement month, and prints both reports |

---

## 2. Theme A -- Making the Selection

### US-001: Select the commencement-month period, school, course unit, and teacher

**As a** Reporter
**I want to** choose the commencement-month period (From and To, YYYYMM), a school,
a course unit, and an optional teacher
**so that** the batch job produces exactly the intake/rejoin view I need.

**Acceptance criteria:**

1. When I open the screen, the Commencement Month From and Commencement Month To
   fields are blank (no default); I must enter both.
2. I may leave the School field blank; the label then shows "(Blank = all
   authorised schools)".
3. I may leave the Course Unit field blank; the label then shows "(Blank = all)".
4. I may enter a Teacher # (optional). If I do, the teacher must exist, and the
   report is restricted to that teacher.
5. There is no report selection: both reports (detail and summary) always run.
6. Every change I make re-validates the screen and displays the resolved school
   name, course unit description, and teacher name next to the fields I have keyed.
7. I cannot proceed until all entered values are valid.

### US-002: Multi-select schools and course units

**As a** Reporter
**I want to** pick several schools (Cmd02) and several course units (Cmd04) in one
go
**so that** one report run covers a group of schools or course units instead of one
at a time.

**Acceptance criteria:**

1. Cmd02 opens a school multi-selection screen; after I confirm a set of schools, the
   single school field is cleared, shown as protected, and labelled "Multi-selected".
2. Cmd04 opens a course unit multi-selection screen with the same single-field
   behaviour.
3. I can change my mind and clear the multi-selection, then key a single value
   instead.
4. The batch run uses exactly the school and course sets I chose (they are written
   into the per-run work files that the batch reads).

---

## 3. Theme B -- Validation and Errors

### US-003: See clear errors when my selections are invalid

**As a** Reporter
**I want to** see a specific error message and a highlighted field whenever I enter
something invalid
**so that** I can correct my input without guessing what was wrong.

**Acceptance criteria:**

1. A single school that does not exist shows "School base selected does not exist."
   with the school field highlighted.
2. A single school I am not authorised for shows "You are not authorised to access
   this school." with the school field highlighted.
3. A course unit that does not exist shows "Course unit selected does not exist."
   with the course unit field highlighted.
4. A teacher number that does not exist shows "Teacher # is not valid." with the
   teacher field highlighted.
5. A blank From month shows "Commencement month start from must not be blank !"; a
   non-YYYYMM value shows "Commencement month must be in YYYYMM format."; an out-of-
   range year shows the year-range message supplied by the date utility.
6. The To month is validated the same way (its own "must not be blank !", "must be
   in YYYYMM format." messages).
7. A To month before the From month shows "Commencement month to must be >=
   Commencement month from." with both month fields highlighted.
8. When I enter a Run at Date/Time, an invalid or future date shows "Invalid Run at
   Date entered." or "Run at Date cannot be before Current Date."; a time of zero
   with a date set shows "Run at Time can only be 0 if the Run at Date is blank.";
   an out-of-range time shows "Invalid Run at Time entered."
9. All error messages appear on the red error line near the bottom of the screen;
   the screen is not closed and I can correct and retry.

---

## 4. Theme C -- Job Submission

### US-004: Submit the report job (immediately or scheduled)

**As a** Reporter
**I want to** either run the report now or schedule it for a later date and time
**so that** I can produce reports for a future point in time without re-entering
the selections.

**Acceptance criteria:**

1. Leaving Run at Date and Run at Time both blank submits the job immediately to the
   print job queue.
2. Entering a Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS) submits the job
   to the same queue scheduled at that date and time.
3. After submission I see a job message ('NWI_RJN') confirming the submission.
4. The job always runs under the job name RET_DRP in the print job queue configured
   by menu option 9322.

---

## 5. Theme D -- Report Production (Batch)

### US-005: Receive the intake & rejoin reports by teacher and by course

**As a** Reporter
**I want to** receive a detail report per class and a summary report by teacher and
course
**so that** I can review new intake and rejoin students from classes that
commenced in my selected period.

**Acceptance criteria:**

1. Only classes that commenced (actual commencement date within the From..To period)
   are included.
2. For each such class, students who started in the month the class commenced are
   counted: new intakes (new or converted entries) in one count and rejoins in
   another count.
3. Each class is attributed to the teacher assigned to the class on the 15th of the
   class commencement month.
4. The detail report is ordered by school, teacher, class commencement month,
   course name, course unit name, store, and class.
5. The summary report is ordered by school, teacher, course number, and course unit
   name.
6. Both reports are always produced (there is no selection); the detail report
   carries the From and To months with it.
7. The exact column layout and page format of the printed pages: Unable to
   determine from source code (print programs not staged).

### US-006: Know that only my authorised schools are processed

**As a** Reporter
**I want to** be sure that the report only covers schools I am authorised for
**so that** I do not see other schools' student data.

**Acceptance criteria:**

1. If I key a single school, it must be one I am authorised for; otherwise the
   screen rejects it.
2. If I leave the school blank, only the schools I am authorised for are written to
   the per-run selection and processed.
3. In batch, a class is reported under a teacher only when that teacher's school is
   among the selected schools (unless I explicitly requested that teacher).

---

## 6. Theme E -- Cancellation and Cleanup

### US-007: Cancel my selection without side effects

**As a** Reporter
**I want to** press Cmd01 (Return) to abandon my selection
**so that** nothing is submitted and no temporary data is left behind.

**Acceptance criteria:**

1. Cmd01 closes the screen without submitting any job.
2. The per-run selection members allocated for my session are zeroed and the file
   overrides are removed.

### US-008: Batch run leaves no residue

**As a** system administrator
**I want to** have the batch job remove all of its per-run members when it finishes
**so that** repeated runs do not accumulate stale data.

**Acceptance criteria:**

1. At the end of the batch job, all per-run members (class set, aggregation rows and
   its view, school and course selections, and the residual WRKSCN members) are
   zeroed.
2. All file overrides set by the batch job are removed.
3. Each run starts from an empty class set and aggregation file (cleared before
   extraction and aggregation).

---

## 7. Out of Scope

- The internal layout of the printed reports (print programs SST796/SST800 and their
  printer files are not staged).
- The class-extraction rules inside SST791 (program not staged).
- Multi-select screen behaviour inside SST632/SST633 (shared programs, documented
  only at the interface level here).
- Any on-screen "as at" month or report selection: these do not exist in this
  module.

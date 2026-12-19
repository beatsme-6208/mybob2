# Retention To Extension By End Mth
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Retention To
Extension By End Mth module (SST820CL/SST820/SST821JQ) from the perspective of the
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
| Module | Retention To Extension By End Mth |
| Primary Program | SST820 |
| Controller | SST820CL |
| Screen File | SST820FM (SCRN1) |
| Batch Driver | SST821JQ (job name SST821JQ) |
| Batch Extraction / Aggregation | SST781 (extraction) / SST778 (aggregation), shared SST777-family programs, not staged |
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
| Reporter | An authorised staff user who runs the retention-to-extension reports (details and summary by school base and teacher) for management review |
| System (batch) | The unattended batch job that selects the classes ending within the period, extracts and aggregates the data, and prints the selected report(s) |

---

## 2. Theme A -- Making the Selection

### US-001: Select the class end-month period, school, course unit, teacher, and reports

**As a** Reporter
**I want to** choose the class actual end-month period (From and To, YYYYMM), a
school, a course unit, an optional teacher, and at least one of the two reports
**so that** the batch job produces exactly the retention-to-extension view I need.

**Acceptance criteria:**

1. When I open the screen, the Class Actual End Month From field is blank (no
   default); I must enter it. The Class Actual End Month To field opens pre-filled
   with the current month, which I may keep or change.
2. I may leave the School field blank; the label then shows "(Blank = all
   authorised schools)".
3. I may leave the Course Unit field blank; the label then shows "(Blank = all)".
4. I may enter a Teacher # (optional). If I do, the teacher must exist, and the
   report run is passed that teacher number for the batch extraction.
5. Under "Report(s) Include" I must mark at least one of the two boxes with 'X':
   "1. Details report" and "2. Summary report by School Base, Teacher". Marking
   neither shows "At least one report must be selected." and highlights both boxes.
6. Every change I make re-validates the screen and displays the resolved school
   name, course unit description, and teacher name next to the fields I have keyed.
7. I cannot proceed until all entered values are valid.

### US-002: Multi-select schools and course units

**As a** Reporter
**I want to** pick several schools (Cmd02) and several course codes (Cmd04) in one
go
**so that** one report run covers a group of schools or course units instead of one
at a time.

**Acceptance criteria:**

1. Cmd02 opens a school multi-selection screen; after I confirm a set of schools,
   the single school field is cleared, shown as protected, and labelled
   "Multi-selected".
2. Cmd04 opens a course code multi-selection screen with the same single-field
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
5. A blank Class Actual End Month From shows "Class actual end month from must not
   be blank !"; an invalid From month shows the YYYYMM format message; the same
   applies to the To month.
6. If the To month is earlier than the From month, the screen shows "Actual end
   month to must be >=Actual end month from." with both month fields highlighted.
7. If I mark no report box, the screen shows "At least one report must be selected."
   with both report boxes highlighted.
8. An invalid run-at date shows "Invalid Run at Date entered." or "Run at Date
   cannot be before Current Date."; an invalid run-at time shows the run-at time
   message (the time can only be 0 if the run-at date is blank; the time must be
   valid and not before now when the date is today).
9. Errors appear on the dedicated red error line at the bottom of the screen; the
   screen does not close and my other entries are preserved.

---

## 4. Theme C -- Job Submission

### US-004: Submit the report job (immediately or scheduled)

**As a** Reporter
**I want to** accept my selections (Cmd07) and have the report job submitted right
away, or scheduled for a later date and time
**so that** I can plan the run to suit the day's workload or a known output window.

**Acceptance criteria:**

1. When I press Cmd07 with valid selections, the school and course sets are written
   to the per-run work files and my selections (including the report boxes) are
   passed to the batch job.
2. If I did not enter a Run at Date, the job is submitted to the print job queue
   immediately under the job name SST821JQ.
3. If I entered a valid Run at Date (and time), the job is scheduled for that
   moment in the same print job queue.
4. The job queue used is the one configured in the system control option (menu
   option 8228) -- I do not need to know queue names.
5. A job message ('SST821JQ') is posted to my job so I can see that the report job
   was submitted.

---

## 5. Theme D -- Report Production (Batch)

### US-005: Receive the details and summary reports by school base and teacher

**As a** Reporter
**I want to** receive only the report(s) I marked, covering the classes that
ACTUALLY ENDED within my selected end-month period
**so that** I can review the retention-to-extension position by school and teacher.

**Acceptance criteria:**

1. The batch covers classes whose actual end date falls between day 01 of the From
   month and day 31 of the To month; classes that started in the period but have
   not ended are out of scope for this report.
2. When "1. Details report" is marked, the detail report is produced, sorted by
   school, teacher, class commencement month, course unit, store, and class.
3. When "2. Summary report by School Base, Teacher" is marked, the summary report
   is produced, sorted by school, teacher, and course.
4. When both are marked, both reports are produced in one run.
5. The exact column layouts of the reports: Unable to determine from source code
   (the print programs SST822, SST782 and SST823 are not staged).

### US-006: Know that only my authorised schools are processed

**As a** Reporter
**I want to** be limited to the schools I am authorised for
**so that** I cannot accidentally run a report covering schools outside my area.

**Acceptance criteria:**

1. If I key a single school I am not authorised for, the run is rejected on screen
   with "You are not authorised to access this school."
2. If I leave the school blank, the run covers every school I am authorised for
   (not every school in the system).
3. The batch works only from the school set built on screen, so the same limit
   applies in batch.

---

## 6. Theme E -- Cancellation and Cleanup

### US-007: Cancel my selection without side effects

**As a** Reporter
**I want to** press Cmd01 (Return) at any point to cancel
**so that** no report job is submitted and no working data is left behind.

**Acceptance criteria:**

1. Cmd01 returns to the caller without submitting any job.
2. The per-run selection work-file members are zeroed and all file overrides are
   removed, so a later run starts from a clean state.

### US-008: Batch run leaves no residue

**As a** System (batch) user
**I want to** have the batch job clean up all of its per-run working files when it
finishes
**so that** repeated runs never reuse stale data from a previous run.

**Acceptance criteria:**

1. At the end of the batch job, all file overrides are removed.
2. Every per-run work-file member created by the run is zeroed: the aggregation,
   class, student-position, class-list, end, school and course set members,
   including their logical members (12 members in total).
3. If I run the same selection again, the run is based only on current data.

---

## 7. Out of Scope

- The report column layouts, page breaks, and print destination (print programs
  SST822, SST782, SST823 and their printer files are not staged).
- The exact class/student extraction rules and the aggregation counting rules
  (SST781 and SST778 are shared SST777-family programs and are not staged).
- Maintenance of master data (schools, course units, teachers, classes, enrolment
  movements).
- The sibling retention-to-extension modules of the SST777 family (e.g. the
  commencement-month view).
- The Cmd06 "Search Teacher#" function: the key is declared on the screen but has
  no handler in the staged source (dead button).

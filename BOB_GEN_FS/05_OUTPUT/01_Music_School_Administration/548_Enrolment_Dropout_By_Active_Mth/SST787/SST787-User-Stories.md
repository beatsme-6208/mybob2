# Enrolment & Dropout By Active Mth
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Enrolment &
Dropout By Active Mth module (SST787CL/SST787/SST788/SST788JQ) from the perspective
of the people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review them
without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Enrolment & Dropout By Active Mth |
| Primary Program | SST787 |
| Controller | SST787CL |
| Screen File | SST787FM (SCRN1) |
| Batch Driver | SST788JQ (job name SST788JQ) |
| Batch Aggregation | SST788 (monthly active/dropout counts); SST791 (class extraction, not staged) |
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
| Reporter | An authorised staff user who runs active (enrolment) and dropout reports by active month for management review |
| System (batch) | The unattended batch job that extracts the class set, counts active and dropout students per month, and prints the selected reports |

---

## 2. Theme A -- Making the Selection

### US-001: Select the active-month period, school, course unit, teacher, and reports

**As a** Reporter
**I want to** choose the active-month period (From and To, YYYYMM), a school, a
course unit, an optional teacher (with an include-inactive-teacher flag), and which
of the two reports to produce
**so that** the batch job produces exactly the enrolment/dropout view I need.

**Acceptance criteria:**

1. When I open the screen, the Active Month From and Active Month To fields are
   blank (no default); I must enter both.
2. I may leave the School field blank; the label then shows "(Blank = all
   authorised schools)".
3. I may leave the Course Unit field blank; the label then shows "(Blank = all)".
4. I may enter a Teacher # (optional). If I do, the Include Inactive Teacher flag
   must be 'Y', and if I left the School blank, the teacher's own school is used.
5. I can mark either or both of the two report boxes with 'X':
   1. Active & Dropout Count By Teacher
   2. Summary Of Active & Dropout By Teacher, Course
6. Every change I make re-validates the screen and displays the resolved school
   name, course unit description, and teacher name next to the fields I have keyed.
7. I cannot proceed until at least one report is marked and all entered values are
   valid.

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
   this school." with the field highlighted.
3. A single course unit that does not exist shows "Course unit selected does not
   exist." with the field highlighted.
4. A teacher number that does not exist shows "Teacher # is not valid." with the
   field highlighted.
5. Blank From/To months, malformed months (not YYYYMM), or out-of-range years show
   the corresponding "Commencement month ..." message with the field highlighted.
6. If the To month is not after the From month, "Commencement month to must be
   >=Commencement month from." is shown.
7. If the period would span more than a 12-month difference, "Months difference must
   not be greater than 13 months." is shown.
8. An include-inactive-teacher value other than 'Y'/'N' shows "Include inactive
   teacher flag must be 'Y' or 'N.'"; a teacher number entered with the flag 'N'
   shows "Include inactive tchr must be 'Y' if tchr# is entered."
9. If no report box is marked 'X', "At least one report must be selected." is shown.
10. An invalid Run at Date or Time (or a future date, or a time before now for
    today) is rejected with the matching "Invalid Run at Date/Time" message.
11. Errors are shown on the red error line at the bottom of the screen; the screen
    remains open so I can correct and re-enter.

---

## 4. Theme C -- Job Submission

### US-004: Submit the report job immediately or schedule it

**As a** Reporter
**I want to** accept my selections (Cmd07) and, optionally, give a Run at Date and
Time
**so that** the report is produced right away or at a scheduled moment without me
staying at the screen.

**Acceptance criteria:**

1. When I press Cmd07 with valid selections, my school and course selections are
   saved for the run and the screen returns the success response.
2. If I did not enter a Run at Date/Time, the report job is submitted to the
   configured print job queue immediately under the job name SST788JQ.
3. If I entered a Run at Date and Time, the job is scheduled to start at that
   date/time in the same queue.
4. A message about the submitted job is raised so I can confirm the submission.
5. The print job queue is the one configured for this menu option (control option
   9322); I do not name it on the screen.

---

## 5. Theme D -- Report Production (Batch)

### US-005: Receive the active & dropout reports by teacher and by course

**As a** Reporter
**I want** the background job to extract the classes active during my period and
print each report I selected
**so that** I can review active (enrolment) and dropout counts by teacher, and a
summary by teacher and course, month by month.

**Acceptance criteria:**

1. The batch run considers only classes that were active at some point during my
   From..To period (started on or before the end of the period and not ended before
   the start of the period).
2. For each such class and each month in the period, the run counts the students
   active during that month and, from the second month of the period onwards, the
   students whose enrolment ended in the PREVIOUS month (the first month of the
   period shows no dropout count by design).
3. When a student left in the class's final active month, only termination (TRM) and
   transfer-out (TFR) exits are counted as dropouts for that month.
4. Each counted month is attributed to the teacher assigned to the class around the
   15th of the relevant month; a class/month with no identifiable teacher is not
   listed.
5. Report 1, when selected, produces the active & dropout count by teacher, sorted
   by school, teacher, class commencement month, course, course unit, store, and
   class.
6. Report 2, when selected, produces the summary of active & dropout by teacher and
   course, sorted by school, teacher, and course.
7. All selected reports are printed from the batch job to the configured print
   output.

### US-006: Know that only my authorised schools are processed

**As a** Reporter
**I want** the batch run to be limited to the schools and course units I am
authorised for
**so that** I cannot obtain enrolment/dropout data outside my scope.

**Acceptance criteria:**

1. When no school was selected, only schools for which my user profile passes the
   school authority check are written to the run's school set and therefore
   processed.
2. When no course unit was selected, all course units are used (the course
   dimension is not authority-filtered in this module).
3. In batch, a counted month is attributed to a teacher only when that teacher's
   school is in my school set, unless I explicitly requested that teacher number.
4. The batch never reads or prints data outside those derived sets.

---

## 6. Theme E -- Cancellation and Cleanup

### US-007: Cancel my selection without side effects

**As a** Reporter
**I want to** press Cmd01 (Return) at any point before accepting
**so that** nothing is submitted and no leftover data remains for the next user.

**Acceptance criteria:**

1. Cmd01 returns me to the menu without submitting any job.
2. The work-file members allocated for my run are cleared, so a later user's run
   starts from a clean state.
3. No report is printed for a cancelled run.

### US-008: Batch run leaves no residue

**As a** Reporter
**I want** the batch job to clean up its temporary data when it finishes
**so that** the work files do not accumulate run data.

**Acceptance criteria:**

1. Before counting, any leftover aggregation records from an earlier run are
   deleted, so a re-run starts clean.
2. When the batch driver completes (after printing the selected reports), all of its
   temporary members are zeroed and its file overrides are removed.

---

## 7. Out of Scope

- Maintenance of the enrolment/termination transactions that produce the counts
  (handled by the enrolment/termination transaction modules).
- Definition of the report column layouts (print programs SST789/SST790 and the
  extraction program SST791 are not staged in this documentation set).
- Management of print job queues (system administration).
- Authorisation model changes (menu access, school and course authorisation
  tables).

---

*End of SST787 User Stories (Business View v2.0)*
*Business behaviour traced to local staged source: SST787CL.CLP, SST787.RPG, SST787FM.DSPF, SST788.RPG, SST788JQ.CLP*
*Document standard: Business View v2 | December 2026*

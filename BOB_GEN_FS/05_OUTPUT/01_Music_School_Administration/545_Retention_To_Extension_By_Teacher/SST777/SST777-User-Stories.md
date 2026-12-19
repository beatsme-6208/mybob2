# Retention to Extension Course By Teacher
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Retention to Extension Course By Teacher** module
(S545, primary program SST777). Roles are expressed in plain business terms.
Each acceptance criterion is testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S545 -- Retention to Extension Course By Teacher |
| Primary Program | SST777 (panel) with batch chain SST778JQ / SST781 (class extraction, not staged) / SST778 (extraction + matching) / SST779 + SST782 + SST780 (reports, not staged) |
| Controller | SST777CL (allocates working members, calls the panel, submits the batch job) |
| Menu | Retention to Extension Course By Teacher |
| Access Level | No panel/CL entry gate (menu-level and object authority only); the per-user store-access check (SCHUAL + SGM527) is commented out in the staged copy (24022) |
| Source Files | 01_SOURCE_FILE\SST777_Retention_To_Extension_By_Teacher\ (SST777CL.CLP, SST777.RPG, SST777FM.DSPF, SST778.RPG, SST778JQ.CLP) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Build the selection | US-001, US-002, US-003 |
| Epic 2: Batch submission and output | US-004, US-005 |

## How to Access This Module

Menu: Retention to Extension Course By Teacher. The screen shows School Base
(number, blank = all), Course Unit (code, blank = all), Teacher # (blank =
all teachers), Commencement Month From/To (YYYYMM), two report checkboxes
(1. Details report, 2. Summary report by School Base, Teacher), and Run at
Date / Run at Time. Commands: Cmd01 Return, Cmd02 Multi School, Cmd04 Multi
Course Code, Cmd06 Search Teacher# (no handler in the staged code), Cmd07
Accept Selections.

## Epic 1: Build the selection

### US-001 | Select school base, course unit, teacher and commencement month range

As a school administration user,
I want to restrict the report to particular schools, course units, teachers
and a range of commencement months,
So that I see retention-to-extension results only for the population I am
interested in.

Acceptance Criteria:
- Blank School Base means all schools; a single number must exist in the
  school master ("School Base selected does not exist." ERR01).
- Blank Course Unit means all course units; a single code must exist in the
  course unit master ("Course unit selected does not exist." ERR02).
- A Teacher #, when entered, must exist in the teacher master ("Teacher # is
  not valid." ERR16) and the teacher's full name is displayed.
- Commencement Month From and To are mandatory (ERR09, ERR11), must be valid
  YYYYMM (ERR10, ERR12) and To must be greater than or equal to From
  (ERR13). To defaults to the current system year-month.
- At least one report must be selected (ERR03).

### US-002 | Use multi-selection subfiles for schools or course units

As a school administration user,
I want to pick many schools or many course units from a subfile,
So that I do not have to run the report once per value.

Acceptance Criteria:
- Cmd02 opens the school multi-selection subfile; Cmd04 opens the course unit
  multi-selection subfile (BR-002).
- After a multi-selection, the corresponding field is write-protected and the
  subfile's working list is used as-is on accept.
- Multi-select and single value are mutually exclusive for each field.

### US-003 | Schedule the report for a later run date and time

As a school administration user,
I want to enter a run-at date and time,
So that the report job runs when I schedule it rather than immediately.

Acceptance Criteria:
- Run at Date and Run at Time are both optional. When a date is entered it
  must be a valid calendar date and not earlier than the current date (ERR05,
  ERR06) and the time must be a valid HH:MM:SS, non-zero, and not earlier
  than the current time on the same day (ERR07, ERR08).
- When a valid run-at date/time is present the CL wrapper schedules the job
  with SCDDATE/SCDTIME; otherwise the job runs immediately (BR-010).

## Epic 2: Batch submission and output

### US-004 | Receive the details report of retention-to-extension matches

As a school administration user,
I want a details report listing, per student, the retention class record and
the extension class(es) the student subsequently joined,
So that I can see at individual level how students moved on.

Acceptance Criteria:
- The class master is limited to classes with an activity date between the
  1st of the From month and the 31st of the To month (BR-012).
- Teacher class records are extracted by SST781 (not staged); the exact
  extraction criteria are Unable to determine from source code (BR-013).
- A retention record is written per student class record whose class end date
  falls inside the selected teacher class's month window; same-day
  start/end class records are skipped (BR-014, BR-015).
- For each retention record, up to three extension matches are found: the
  same student, a class starting after the retention class end date, in a
  candidate course unit (selected units, their attached class units, and the
  units themselves); each match records the extension class start date, class
  number, course unit and class teacher (BR-016, BR-017, BR-018).
- The details report (sorted by SchoolBase/Teacher#) is printed by SST779
  (not staged); its exact printed content is Unable to determine from source
  code (BR-019).

### US-005 | Receive the summary report by school base and teacher

As a school administration user,
I want a summary of retention-to-extension results grouped by school base and
teacher,
So that I can compare teachers' course-unit continuation performance.

Acceptance Criteria:
- The summary is produced only when the second report flag is set.
- It is printed by SST782 (from the student detail work file, sorted by
  school, teacher, commencement month, course number, course unit, school
  base, class) and SST780 (from the class-record work file, sorted by base,
  teacher, months, item, school, class, student). Both programs are not
  staged; the printed content is Unable to determine from source code
  (BR-020).
- Both reports, when requested, are produced in the same batch job.

## Known Gaps and Business Risks

- SST781, SST779, SST780 and SST782 are not staged; extraction criteria and
  all printed report content cannot be verified from source.
- The unit-advance source (SGMCUA) that would widen the candidate extension
  set is commented out (06083) in the staged copy.
- The store-access check (SCHUAL + SGM527) is commented out in the staged
  panel (24022); the ERR15 message exists but has no active code path.
- Cmd06 Search Teacher# is shown on screen but has no handler in the staged
  code.
- No on-screen confirmation that the job completed; only the job-queue
  message at submission.

## Considerations for Modernisation

- Recover or rebuild the four companion programs and document their criteria
  and layouts.
- Re-enable or formally retire the store-access check and the unit-advance
  source; record the decision.
- Replace the 12-working-file family with a parameter object and
  parameterised queries.
- Surface spool status (ready/failed) back to the requesting user.
- Implement or remove the dead Cmd06 command.

---

*End of SST777 User Stories -- Business View v2.0, module S545.*

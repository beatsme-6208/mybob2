# New Intake Report Fr Student Class
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **New Intake Report Fr Student Class** module (S551, primary program
SST867). Roles are expressed in plain business terms. Each acceptance criterion is
testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S551 -- New Intake Report Fr Student Class |
| Primary Program | SST867 (selection panel) |
| Controller | SST867CL (creates work member, submits batch job) |
| Batch chain | SST868JQ -> SST872 -> SST868 -> SST869 -> SST871 / SST870 |
| Menu | New Intake Report Fr Student Class (screen title "New Intake Generate from Student Class") |
| Access Level | No auth program call in staged entry point; enforced by calling menu and IBM i object authority |
| Source Files | 01_SOURCE_FILE\SST867_New_Intake_Report_Fr_Student_Class\ (SST867CL.CLP, SST867.RPG, SST867FM.DSPF, SST868.RPG, SST868JQ.CLP) |

---

## User Stories

### US-001 -- Request the new intake report for a start-month span

**As a** school administration user
**I want to** request the new intake report for a span of student start months
**so that** I can review the students who started classes within that period.

**Acceptance criteria**

1. Given the panel is open, when I enter a start month from and a start month to in
   YYYYMM format and press Accept, then the selections are validated and a background
   report job is submitted.
2. Given the from-month is blank, zero, not a valid YYYYMM value, or outside the
   accepted year range, when I press Accept, then I am told the from-month is invalid
   and can correct it (the screen returns with my other entries retained).
3. Given the to-month is invalid or earlier than the from-month, when I press
   Accept, then I am told the to-month must be valid and at least the from-month.
4. Given the adjusted month difference of the span is 12 or more, when I press
   Accept, then I am told the months difference must not be greater than 12 months.
5. Given valid selections, when the job is scheduled, then a notification is posted to
   me that the intake report job was scheduled (job name NWI_RPT, notification key
   NWI_INTAKE).

**Source evidence:** SST867.RPG validation block and error table; SST867CL.CLP
(SBMJOB job NWI_RPT, MSGJOBQ 'NWI_INTAKE').

### US-002 -- Limit the report to selected schools and course units

**As a** school administration user
**I want to** restrict the report to particular schools and/or course units
**so that** the report covers only the area I am responsible for.

**Acceptance criteria**

1. Given I enter a single school number that exists in the store master, when I press
   Accept, then the report scope is that school only.
2. Given I enter a single school number that does not exist, when I press Accept,
   then I am told the school selected does not exist.
3. Given I press the Multi School key, when I select one or many schools in the
   multi-school selector, then the school field shows "Multi-selected" and the report
   scope is the selected schools.
4. Given I leave the school field blank, when I press Accept, then the scope is all
   stores in the store master.
5. Given I enter a single course unit code that exists in the course unit listing,
   when I press Accept, then the report scope for course units is that unit only; an
   unknown code is rejected with "Course unit selected does not exist."
6. Given I press the Multi Course Unit key, when I select one or many course units,
   then the unit field shows "Multi-selected" and the scope is the selected units.
7. Given I leave the course unit field blank, when I press Accept, then the scope is
   all course units in the course unit listing.

**Source evidence:** SST867.RPG Cmd02/Cmd04 handlers, CHKSTR, CHKCRU, WRTDTA.

### US-003 -- Get immediate feedback for an invalid selection

**As a** school administration user
**I want to** see exactly which entry is wrong
**so that** I can correct it without re-entering the whole request.

**Acceptance criteria**

1. Given any validation fails, when I press Accept, then the offending field is
   flagged on screen, an explanatory message is displayed at the message line, and my
   other entries remain for correction.
2. Given the month-span rule fails, when I press Accept, then both month fields are
   flagged together with the 12-month rule message.

**Source evidence:** SST867.RPG error-handling indicators and the error message table.

### US-004 -- Optionally schedule the report run for a later time today

**As a** school administration user
**I want to** specify a run-at date and time for the report job
**so that** the report is produced at a convenient time.

**Acceptance criteria**

1. Given I leave both run-at fields blank, when I press Accept, then the job is
   submitted immediately.
2. Given I enter a run-at date, when I also leave the run-at time blank, then I am
   told the run-at time can only be 0 if the run-at date is blank.
3. Given I enter a run-at date that is not a valid date, outside the accepted year
   range, or later than today, then the corresponding error is shown.
4. Given I enter a run-at time outside 000000-235959, or a time that has already
   passed when the run-at date is today, then the run-at time error is shown.
5. Given a valid run-at date and time, when I press Accept, then the job is scheduled
   for that date and time.

**Source evidence:** SST867.RPG run-at validation block; SST867CL.CLP (SCDDATE/SCDTIME
scheduling).

---

*End of SST867 User Stories -- Business View v2.0, module S551.*

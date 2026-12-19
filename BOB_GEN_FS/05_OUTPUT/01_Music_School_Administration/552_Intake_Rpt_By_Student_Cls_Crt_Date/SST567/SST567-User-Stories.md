# Intake Rpt By Student Cls Crt Date
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Intake Rpt By Student Cls Crt Date** module (S552, primary
program SST567). Roles are expressed in plain business terms. Each acceptance
criterion is testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S552 -- Intake Rpt By Student Cls Crt Date |
| Primary Program | SST567 (selection panel) |
| Controller | SST567CL (creates work member, submits batch job) |
| Batch chain | SST568JQ -> SST568 -> SST569 -> SST570 |
| Menu | Intake Rpt By Student Cls Crt Date |
| Access Level | No auth program call in staged entry point; enforced by calling menu and IBM i object authority; user store authorisation (SGM527) active on the panel |
| Source Files | 01_SOURCE_FILE\SST567_Intake_Rpt_By_Student_Cls_Crt_Date\ (SST567CL.CLP, SST567.RPG, SST567FM.DSPF, SST568.RPG, SST568JQ.CLP) |

---

## User Stories

### US-001 -- Request the intake report by student class creation date span

**As a** school administration user
**I want to** request the intake report for student classes created within a date span
**so that** I can review intake activity by the date the student classes were created.

**Acceptance criteria**

1. Given the panel is open, when I enter a creation date from and a creation date to
   and press Accept, then the selections are validated and a background report job is
   submitted (notification key INTAKE_RPT).
2. Given an invalid creation date or an inconsistent span, when I press Accept, then
   the date fields are flagged with the date error and my other entries are retained.
3. Given I also enter a student class start date from and to, when I press Accept,
   then the values are staged for the batch job (note: the batch-level start-date
   filter is commented out in the staged source as of the 271117 amendment, so the
   start-date range does not restrict the batch rows in this version).

**Source evidence:** SST567.RPG date fields and conversion; SST568.RPG SETLL WFRDT
on SSTMTML5; commented filter block (27117C).

### US-002 -- Choose which entry statuses to include

**As a** school administration user
**I want to** mark which student entry statuses (NEW, NWI, RJN, COV, ADV, TFR) the
report should cover
**so that** I can focus on the intake types I care about.

**Acceptance criteria**

1. Given I mark at least one status with 'X', when I press Accept, then the selection
   is accepted and staged.
2. Given I press Accept with no status marked, then I am told at least one entry
   status must be selected and can correct it.
3. Given I enter any character other than 'X' in a status field, then I am told to
   use 'X' only.
4. Note: the batch-level matching of the selected statuses against record entry
   transaction codes is commented out in the staged source (271117); the selection is
   collected and staged but does not filter the batch rows in this version.

**Source evidence:** SST567.RPG status validation (errors 3 and 4); SST568.RPG
commented SMTETX matching.

### US-003 -- Limit the report to selected schools and course units

**As a** school administration user
**I want to** restrict the report to particular schools and/or course units
**so that** the report covers only the area I am responsible for.

**Acceptance criteria**

1. Given I enter a single school number that exists and for which I am authorised,
   when I press Accept, then the report scope is that school only.
2. Given I enter a single school number that does not exist, then I am told the
   school selected does not exist.
3. Given I enter a single school number for which I am not authorised, then I am told
   I am not authorised to access this school (SGM527 check, active in this panel).
4. Given I press the Multi School key and select one or many schools, then the school
   field shows "Multi-selected" and the scope is the selected schools.
5. Given I leave the school field blank, then the scope is the stores I am authorised
   for, per the user store authorisation read.
6. Given I enter a single course unit code that exists in the course unit listing,
   then the unit scope is that unit only; an unknown code is rejected.
7. Given I press the Multi Course Unit key and select one or many units, then the
   unit field shows "Multi-selected"; a blank unit expands to all course units.

**Source evidence:** SST567.RPG Cmd02/Cmd04 handlers, CHKSTR (SGM527 active),
CHKCRU, WRTDTA.

### US-004 -- Optionally schedule the report run for a later time today

**As a** school administration user
**I want to** specify a run-at date and time for the report job
**so that** the report is produced at a convenient time.

**Acceptance criteria**

1. Given I leave both run-at fields blank, when I press Accept, then the job is
   submitted immediately.
2. Given I enter a run-at date without a run-at time, then I am told the run-at time
   can only be 0 if the run-at date is blank.
3. Given I enter a run-at date that is not a valid date, outside the accepted year
   range, or later than today, then the corresponding error is shown.
4. Given I enter a run-at time outside 000000-235959, or a time that has already
   passed when the run-at date is today, then the run-at time error is shown.
5. Given a valid run-at date and time, when I press Accept, then the job is scheduled
   for that date and time (SCDDATE/SCDTIME).

**Source evidence:** SST567.RPG run-at validation block; SST567CL.CLP.

---

*End of SST567 User Stories -- Business View v2.0, module S552.*

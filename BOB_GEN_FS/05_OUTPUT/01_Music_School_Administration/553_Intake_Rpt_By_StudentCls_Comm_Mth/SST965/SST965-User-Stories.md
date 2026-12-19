# Intake Rpt By StudentCls Comm.Mth
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Intake Rpt By StudentCls Comm.Mth** module (S553, primary
program SST965). Roles are expressed in plain business terms. Each acceptance
criterion is testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S553 -- Intake Rpt By StudentCls Comm.Mth |
| Primary Program | SST965 (selection panel) |
| Controller | SST965CL (creates work member, submits batch job) |
| Batch chain | SST966JQ -> SST966 -> SST968 -> SST967 |
| Menu | Intake Rpt By StudentCls Comm.Mth |
| Access Level | No auth program call in staged entry point; enforced by calling menu and IBM i object authority; user store authorisation (SGM527) active on the panel |
| Source Files | 01_SOURCE_FILE\SST965_Intake_Rpt_By_StudentCls_Comm_Mth\ (SST965CL.CLP, SST965.RPG, SST965FM.DSPF, SST966.RPG, SST966JQ.CLP) |

---

## User Stories

### US-001 -- Request the intake report by commencement month span

**As a** school administration user
**I want to** request the intake report for student classes commencing within a
month span
**so that** I can review new intake activity by the month classes start.

**Acceptance criteria**

1. Given the panel is open, when I enter a commencement month from and a
   commencement month to in YYYYMM format and press Accept, then the selections are
   validated and the batch job SST966JQ is submitted (notification key SST966JQ).
2. Given either month is blank, not a valid YYYYMM value, or outside the accepted
   year range, when I press Accept, then the month field is flagged with the month
   error and my other entries are retained.
3. Given the to-month is earlier than the from-month, when I press Accept, then I am
   told the to-month must be at or after the from-month (error 13).
4. Given any span (no twelve-month cap in this module), when the months are valid,
   then the span is accepted and the batch derives first-day/last-day dates for the
   class start date selection.

**Source evidence:** SST965.RPG month validation; SST966JQ.CLP span date derivation
and OPNQRYF on SGMCLS.

### US-002 -- Choose which report form(s) to include

**As a** school administration user
**I want to** choose report form 1, form 2, or both
**so that** I get the output layout(s) I need.

**Acceptance criteria**

1. Given I mark REP1 with 'X', when I press Accept, then the batch job directs the
   report to the 180-line CPI 12 printer form (SST967RP).
2. Given I mark REP2 with 'X', when I press Accept, then the batch job directs the
   report to the 132-line CPI 10 printer form (SST967R2).
3. Given I press Accept with neither form marked, then I am told at least one report
   must be selected (error 3).

**Source evidence:** SST965.RPG report validation; SST966JQ.CLP OVRPRTF.

### US-003 -- Limit the report to selected schools and course units

**As a** school administration user
**I want to** restrict the report to particular schools and/or course units
**so that** the report covers only the area I am responsible for.

**Acceptance criteria**

1. Given I enter a single school number that exists and for which I am authorised,
   when I press Accept, then the report scope is that school only.
2. Given I enter a single school number that does not exist, then I am told the
   school selected does not exist.
3. Given I enter a single school number for which I am not authorised, then I am
   told I am not authorised to access this school (error 14 in this panel; SGM527
   active).
4. Given I press the Multi School key and select one or many schools, then the school
   field shows "Multi-selected" and the scope is the selected schools.
5. Given I leave the school field blank, then the scope is the stores I am authorised
   for.
6. Given I enter a single course unit code that exists, then the unit scope is that
   unit only; an unknown code is rejected.
7. Given I press the Multi Course Unit key and select one or many units, then the
   unit field shows "Multi-selected"; a blank unit expands to all course units.

**Source evidence:** SST965.RPG Cmd02/Cmd04 handlers, CHKSTR (SGM527 active, error
14), CHKCRU, WRTDTA.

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

**Source evidence:** SST965.RPG run-at validation block; SST965CL.CLP.

---

*End of SST965 User Stories -- Business View v2.0, module S553.*

# User Stories -- School Debtor Ageing Report As At

**Program:** SPM675 (Controller: SPM675CL)
**Menu Entry:** S No 215 -- School Debtor Ageing Report As At

---

## US-001 -- Generate Debtor Ageing Report

**As a** school finance manager,
**I want to** generate a debtor ageing report as at a specific date,
**So that** I can review outstanding balances aged into time brackets.

**Acceptance Criteria:**
- Must be authenticated via SGM580 (SCH group, level 1+)
- I enter an as-at date (DDMMYYYY) on the parameter screen
- I select filter options SEL1-SEL4
- If SEL4='Y', I enter custom ageing bracket date ranges (5 brackets)
- Report is submitted to the job queue retrieved from MENU16 option 8228
- I receive a job submission notification via MSGJOBQ

---

## US-002 -- Schedule Report for Later

**As a** school finance manager,
**I want to** schedule the debtor ageing report to run at a specific date/time,
**So that** the report runs automatically during off-peak hours.

**Acceptance Criteria:**
- I can enter a scheduled date/time (XRUNDT/XRUNTM) on the screen
- If set, job is submitted with SCDDATE/SCDTIME
- If not set, job runs immediately in the queue

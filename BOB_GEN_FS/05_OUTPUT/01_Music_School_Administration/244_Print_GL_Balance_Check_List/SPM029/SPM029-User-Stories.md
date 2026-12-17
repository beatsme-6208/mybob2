# User Stories -- Print G/L Balance Check List

**Program:** SPM029 / SPM029CL
**Module:** School Payment Management

---

## US-01: Reconcile School Payment Records Against the General Ledger

**As a** school accounts officer,
**I want to** print a G/L balance check list for a chosen date range,
**So that** I can verify that the school payment sub-ledger agrees with the General Ledger.

### Acceptance Criteria
- I can enter a From Date and To Date (in YYMMDD format) on the selection screen.
- After confirming, the report is submitted as a background job under job name CHKBAL.
- The report compares sub-ledger balances against G/L balances and highlights differences.
- A confirmation message is displayed after the job is submitted.

---

## US-02: Schedule the Report for a Future Date and Time

**As a** school accounts officer,
**I want to** schedule the G/L balance check list to run at a specific date and time,
**So that** the report is produced outside peak hours without manual intervention.

### Acceptance Criteria
- I can enter a Run Date and Run Time on the selection screen.
- If both are provided, the batch job is scheduled accordingly.
- If left blank, the job runs immediately.

---

## US-03: Cancel Without Printing

**As a** school accounts officer,
**I want to** exit the G/L balance check list screen without submitting a report,
**So that** I can cancel if I entered the wrong date range or changed my mind.

### Acceptance Criteria
- Cancelling at the selection screen exits without submitting a job.
- No batch job is created when the user cancels.

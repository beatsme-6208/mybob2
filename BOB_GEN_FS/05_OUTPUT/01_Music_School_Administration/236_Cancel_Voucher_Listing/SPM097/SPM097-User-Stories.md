# User Stories -- Cancel Voucher Listing

**Program:** SPM097 / SPM097CL
**Module:** School Payment Management

---

## US-01: Generate Cancel Voucher Listing for a Date Range

**As a** school accounts officer,
**I want to** print a listing of all cancelled payment vouchers within a chosen date range,
**So that** I can review and reconcile voided transactions for a given period.

### Acceptance Criteria
- I can enter a From Date and a To Date on the selection screen.
- After confirming with F7, the report is submitted as a background job.
- The report covers only cancelled vouchers within the specified date range.
- A confirmation message is displayed after the job is submitted.

---

## US-02: Schedule the Report for a Future Date and Time

**As a** school accounts officer,
**I want to** schedule the cancel voucher listing to run at a specific date and time,
**So that** the report is produced outside peak hours without manual intervention.

### Acceptance Criteria
- I can enter a Run Date and Run Time on the selection screen.
- If both are provided, the batch job is scheduled accordingly.
- If left blank, the job runs immediately.

---

## US-03: Cancel Without Printing

**As a** school accounts officer,
**I want to** exit the cancel voucher listing screen without submitting a report,
**So that** I can cancel if I entered the wrong date range or changed my mind.

### Acceptance Criteria
- Pressing F1 (Cmd 01 = Return) exits the screen without submitting a job.
- No batch job is created when the user cancels.

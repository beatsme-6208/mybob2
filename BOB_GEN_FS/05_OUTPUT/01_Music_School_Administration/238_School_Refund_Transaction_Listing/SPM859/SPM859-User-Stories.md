# User Stories -- School Refund Transaction Listing

**Program:** SPM859 / SPM859CL
**Module:** School Payment Management

---

## US-01: Generate School Refund Transaction Listing for a Date Range

**As a** school accounts officer,
**I want to** print a listing of all refund transactions within a chosen date range,
**So that** I can review and reconcile refund activity for a given period.

### Acceptance Criteria
- I can enter a From Date and a To Date on the selection screen.
- After confirming, the report is submitted as a background job.
- The report covers only refund transactions within the specified date range.
- A confirmation message is displayed after the job is submitted.

---

## US-02: Filter Refund Transactions by Type

**As a** school accounts officer,
**I want to** filter the refund listing by transaction type,
**So that** I can focus the report on a specific category of refunds.

### Acceptance Criteria
- I can enter a transaction type code on the selection screen.
- Only refund records matching the specified type are included in the report.

---

## US-03: Schedule the Report for a Future Date and Time

**As a** school accounts officer,
**I want to** schedule the refund transaction listing to run at a specific date and time,
**So that** the report is produced outside peak hours without manual intervention.

### Acceptance Criteria
- I can enter a Run Date and Run Time on the selection screen.
- If both are provided, the batch job is scheduled accordingly.
- If left blank, the job runs immediately.

---

## US-04: Cancel Without Printing

**As a** school accounts officer,
**I want to** exit the refund transaction listing screen without submitting a report,
**So that** I can cancel if I entered the wrong parameters or changed my mind.

### Acceptance Criteria
- Cancelling at the selection screen exits without submitting a job.
- The temporary work file member is released on cancel.
- No batch job is created when the user cancels.

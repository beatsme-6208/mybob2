# User Stories -- Print School GST Discrepancy Check List

**Program:** SPM836 / SPM836CL
**Module:** School Payment Management

---

## US-01: Identify GST Discrepancies for a Chosen GST Rate and Date Range

**As a** school accounts officer,
**I want to** print a check list of transactions where the recorded GST does not match the expected GST for a chosen rate code,
**So that** I can identify and correct GST posting errors before filing.

### Acceptance Criteria
- I can enter a GST code and a From/To Date range on the selection screen.
- After confirming, the report is submitted as a background job.
- The report lists only transactions with GST discrepancies for the chosen code and period.
- A confirmation message is displayed after the job is submitted.

---

## US-02: Schedule the Report for a Future Date and Time

**As a** school accounts officer,
**I want to** schedule the GST discrepancy check list to run at a specific date and time,
**So that** the report is produced outside peak hours without manual intervention.

### Acceptance Criteria
- I can enter a Run Date and Run Time on the selection screen.
- If both are provided, the batch job is scheduled accordingly.
- If left blank, the job runs immediately.

---

## US-03: Cancel Without Printing

**As a** school accounts officer,
**I want to** exit the GST discrepancy check list screen without submitting a report,
**So that** I can cancel if I entered the wrong parameters or changed my mind.

### Acceptance Criteria
- Cancelling at the selection screen exits without submitting a job.
- No batch job is created when the user cancels.

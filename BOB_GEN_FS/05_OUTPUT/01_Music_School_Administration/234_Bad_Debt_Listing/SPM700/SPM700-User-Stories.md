# User Stories -- Write-Off Bad Debt Listing

**Program:** SPM700 / SPM700CL
**Module:** School Payment Management

---

## US-01: Generate Bad Debt Listing for a Date Range

**As a** school accounts officer,
**I want to** print a listing of all accounts written off as bad debts within a chosen date range,
**So that** I can review and reconcile bad debt write-off activity for a given period.

### Acceptance Criteria
- I can enter a From Date and a To Date on the selection screen.
- After confirming with F7, the report is submitted as a background job.
- The report covers only write-off records falling within the specified date range.
- A confirmation message is displayed after the job is submitted.

---

## US-02: Schedule the Report for a Future Date and Time

**As a** school accounts officer,
**I want to** schedule the bad debt listing to run at a specific date and time,
**So that** the report is produced outside peak hours without manual intervention.

### Acceptance Criteria
- I can enter a Run Date and Run Time on the selection screen.
- If both are provided, the batch job is scheduled accordingly.
- If left blank, the job runs immediately.

---

## US-03: Cancel Without Printing

**As a** school accounts officer,
**I want to** exit the bad debt listing screen without submitting a report,
**So that** I can cancel if I entered the wrong date range or changed my mind.

### Acceptance Criteria
- Pressing F1 (Cmd 01 = Return) exits the screen without submitting a job.
- No batch job is created when the user cancels.

---

## US-04: Restrict Access to Authorised Users

**As a** system administrator,
**I want to** ensure only authorised school payment users can access the bad debt listing function,
**So that** sensitive financial write-off data is protected.

### Acceptance Criteria
- The system checks user authorisation before displaying the selection screen.
- Unauthorised users cannot access the function and are returned to the menu immediately.

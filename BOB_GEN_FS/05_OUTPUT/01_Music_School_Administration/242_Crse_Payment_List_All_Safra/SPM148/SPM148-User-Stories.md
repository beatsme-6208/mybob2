# User Stories -- Course Payment List For All/Safra Member

**Program:** SPM148 / SPM148CL
**Module:** School Payment Management

---

## US-01: Generate Course Payment List for All Students

**As a** school accounts officer,
**I want to** print a course payment listing covering all students for a chosen year-month range,
**So that** I can review total course payment activity across all enrolments.

### Acceptance Criteria
- I can enter a From Year-Month and To Year-Month on the selection screen.
- I can select "All" as the student type filter.
- After confirming, the report is submitted as a background job.
- A confirmation message is displayed after the job is submitted.

---

## US-02: Generate Course Payment List for Safra Members Only

**As a** school accounts officer,
**I want to** print a course payment listing for Safra member students only,
**So that** I can report on course payments made by Safra-subsidised students separately.

### Acceptance Criteria
- I can select "Safra" as the student type filter on the selection screen.
- Only course payment records for Safra member students are included in the report.

---

## US-03: Include Download Output Alongside the Print

**As a** school accounts officer,
**I want to** generate a downloadable data file at the same time as the printed report,
**So that** I can use the payment data in further analysis or reporting.

### Acceptance Criteria
- I can set the download flag to Yes on the selection screen.
- When the flag is Yes, the batch job generates both a printed report and a download file.

---

## US-04: Specify an As-At Date for Point-in-Time Reporting

**As a** school accounts officer,
**I want to** enter an as-at date for the report,
**So that** the payment data reflects balances and statuses as of a specific date.

### Acceptance Criteria
- I can enter an as-at date on the selection screen.
- The report uses this date as a reference point for calculations.

---

## US-05: Schedule the Report for a Future Date and Time

**As a** school accounts officer,
**I want to** schedule the course payment list to run at a specific date and time,
**So that** the report is produced outside peak hours without manual intervention.

### Acceptance Criteria
- I can enter a Run Date and Run Time on the selection screen.
- If both are provided, the batch job is scheduled accordingly.
- If left blank, the job runs immediately.

---

## US-06: Restrict Access to Authorised Users

**As a** system administrator,
**I want to** ensure only authorised school payment users can access this report,
**So that** course payment data is protected from unauthorised access.

### Acceptance Criteria
- The system checks user authorisation before displaying the selection screen.
- Unauthorised users cannot access the function.

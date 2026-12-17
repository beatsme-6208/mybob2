# User Stories -- Print Payment Statement Full Address

**Program:** SPM249 / SPM249CL
**Module:** School Payment Management

---

## US-01: Re-Print a Payment Statement With Full Student Address

**As a** school accounts officer,
**I want to** re-print a payment statement that includes the student's full mailing address,
**So that** I can send the statement to the student by post.

### Acceptance Criteria
- I can enter the transaction number on the selection screen.
- After confirming, the statement with full address is submitted as a background print job.
- A confirmation message is displayed after the job is submitted.

---

## US-02: Schedule the Statement Print for a Future Date and Time

**As a** school accounts officer,
**I want to** schedule the statement print to run at a specific date and time,
**So that** the print job runs outside peak hours without manual intervention.

### Acceptance Criteria
- I can enter a Run Date and Run Time on the selection screen.
- If both are provided, the batch job is scheduled accordingly.
- If left blank, the job runs immediately.

---

## US-03: Cancel Without Printing

**As a** school accounts officer,
**I want to** exit the payment statement screen without submitting a print job,
**So that** I can cancel if I entered the wrong transaction number or changed my mind.

### Acceptance Criteria
- Cancelling at the selection screen exits without submitting a job.
- No batch job is created when the user cancels.

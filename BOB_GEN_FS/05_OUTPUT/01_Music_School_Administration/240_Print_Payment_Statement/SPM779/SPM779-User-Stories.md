# User Stories -- Print Payment Statement

**Program:** SPM779 / SPM779CL
**Module:** School Payment Management

---

## US-01: Re-Print a Student Payment Statement

**As a** school accounts officer,
**I want to** re-print a student payment statement by entering the transaction number,
**So that** I can provide a copy of the statement to the student or for record-keeping.

### Acceptance Criteria
- I can enter the transaction number on the selection screen.
- After confirming, the statement is submitted as a background print job.
- A confirmation message is displayed after the job is submitted.

---

## US-02: Print a Specific Page Range of the Statement

**As a** school accounts officer,
**I want to** specify a From Page and To Page when re-printing a payment statement,
**So that** I can print only the pages I need without reprinting the entire document.

### Acceptance Criteria
- I can optionally enter a From Page and To Page on the selection screen.
- If a page range is specified, only those pages are printed.
- If no page range is entered, all pages are printed.

---

## US-03: Schedule the Statement Print for a Future Date and Time

**As a** school accounts officer,
**I want to** schedule the statement print to run at a specific date and time,
**So that** the print job runs outside peak hours without manual intervention.

### Acceptance Criteria
- I can enter a Run Date and Run Time on the selection screen.
- If both are provided, the batch job is scheduled accordingly.
- If left blank, the job runs immediately.

---

## US-04: Cancel Without Printing

**As a** school accounts officer,
**I want to** exit the payment statement screen without submitting a print job,
**So that** I can cancel if I entered the wrong transaction number or changed my mind.

### Acceptance Criteria
- Cancelling at the selection screen exits without submitting a job.
- No batch job is created when the user cancels.

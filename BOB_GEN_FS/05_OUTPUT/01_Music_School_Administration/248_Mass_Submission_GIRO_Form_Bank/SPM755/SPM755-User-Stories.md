# User Stories -- Mass Submission of GIRO Forms to Bank

**Program:** SPM755 / SPM755CL
**Module:** School Payment Management

---

## US-01: Submit All Pending GIRO Forms to the Bank

**As a** school accounts officer,
**I want to** initiate a mass submission of all pending GIRO applications for my school,
**So that** GIRO deductions are sent to the bank in one consolidated operation.

### Acceptance Criteria
- The system checks my authorisation before displaying the submission screen.
- The submission covers only GIRO applications for my school.
- I can review the pending applications before confirming the submission.
- Confirming the submission sends all pending GIRO forms to the bank.

---

## US-02: Review Pending GIRO Forms Before Submission

**As a** school accounts officer,
**I want to** review the list of pending GIRO forms before submitting them to the bank,
**So that** I can verify the submissions are correct before they are sent.

### Acceptance Criteria
- The submission screen displays all GIRO waiting account records ready for submission.
- I can review each record before confirming.

---

## US-03: Restrict Mass Submission to Authorised Users

**As a** system administrator,
**I want to** ensure only authorised school payment users can perform mass GIRO submissions,
**So that** bulk bank submissions are controlled and auditable.

### Acceptance Criteria
- Unauthorised users cannot access the mass GIRO submission function.
- The system terminates immediately if authorisation fails.

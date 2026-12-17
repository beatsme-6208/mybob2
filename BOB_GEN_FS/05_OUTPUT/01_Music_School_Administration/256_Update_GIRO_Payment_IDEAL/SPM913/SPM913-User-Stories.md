# User Stories -- Update GIRO Payment (IDEAL)

**Program:** SPM913 / SPM913CL
**Module:** School Payment Management

---

## US-01: Update GIRO Payment Records With IDEAL Results

**As a** school accounts officer,
**I want to** update GIRO payment records with the results received from the IDEAL bank system,
**So that** each student's GIRO payment status accurately reflects the bank's processing outcome.

### Acceptance Criteria
- I can enter the batch number, submission date, and value date on the selection screen.
- After confirming, the system submits a background job to update payment records for that batch.
- A job queue confirmation is displayed.

---

## US-02: Schedule the Update Job

**As a** school accounts officer,
**I want to** schedule the GIRO payment update job to run at a specific time,
**So that** processing occurs outside peak hours.

### Acceptance Criteria
- I can enter a Run Date and Run Time to schedule the job.
- If left blank, the job runs immediately.

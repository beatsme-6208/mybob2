# User Stories -- GIRO Payment Rejection Update

**Program:** SPM906 / SPM906CL
**Module:** School Payment Management

---

## US-01: Process GIRO Payment Rejections for a Batch

**As a** school accounts officer,
**I want to** process GIRO payment rejections for a specific bank submission batch,
**So that** rejected GIRO payments are correctly recorded and students can be followed up.

### Acceptance Criteria
- I can enter the batch number, submission date, and value date on the selection screen.
- After confirming, the system submits a background job to update all rejection records for that batch.
- A job queue confirmation is displayed.

---

## US-02: Schedule the Rejection Update Job

**As a** school accounts officer,
**I want to** schedule the GIRO rejection update job to run at a specific time,
**So that** processing occurs outside peak hours.

### Acceptance Criteria
- I can enter a Run Date and Run Time to schedule the job.
- If left blank, the job runs immediately.

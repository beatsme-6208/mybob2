# Business Rules Wiki -- GIRO Payment Rejection Update

**Program:** SPM906 / SPM906CL
**Module:** School Payment Management
**Menu Title:** GIRO Payment Rejection Update

---

## Overview

This function allows authorised school payment staff to process GIRO payment rejections received from the bank. The user enters the batch number, submission date, and value date. The CLP submits a batch job (SPM912JQ) to update the rejection records, with optional scheduling. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).
- Unauthorised users are denied access immediately.

### BR-02: Selection Parameters
- The user enters a submission date (SDATE), value date (VDATE), and batch number (BTCH#) on the selection screen.
- These identify the specific GIRO batch whose rejection records are to be updated.

### BR-03: Scheduled or Immediate Submission
- The user may optionally enter a Run Date and Run Time to schedule the job.
- If both are non-zero, the job runs at the scheduled time; otherwise it runs immediately.
- Batch queue retrieved from MENU16 option 8228.

### BR-04: Batch Job Submission
- Batch program: SPM912JQ (receives SDATEC, VDATEC, BTCH#C).
- Job name: SPM912JQ.
- After submission, MSGJOBQ confirms the job.

### BR-05: Exit Without Processing
- If the user cancels at the selection screen (KEY1 = 'KA'), the function exits without submitting.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation check |
| SPM906 | Selection screen (SDATE, VDATE, BTCH#, run schedule) |
| SPM912JQ | Batch GIRO rejection update program |
| MENU16 (8228) | Retrieves batch queue name |
| MSGJOBQ | Job queue confirmation |

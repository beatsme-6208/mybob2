# Business Rules Wiki -- Update GIRO Payment (IDEAL)

**Program:** SPM913 / SPM913CL
**Module:** School Payment Management
**Menu Title:** Update GIRO Payment (IDEAL)

---

## Overview

This function allows authorised school payment staff to update GIRO payment records with IDEAL bank processing results. The user enters the batch number, submission date, and value date. The CLP submits SPM933CL as a batch job to update the GIRO payment records. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).
- Unauthorised users are denied access immediately.

### BR-02: Selection Parameters
- The user enters a submission date (SDATE), value date (VDATE), and batch number (BTCH#).
- The school number (INNBR) from authorisation is also passed to the batch job.

### BR-03: Scheduled or Immediate Submission
- If both Run Date and Run Time are non-zero, the job runs at the scheduled time; otherwise immediately.
- Batch queue retrieved from MENU16 option 8228.

### BR-04: Batch Job Submission
- Batch program: SPM933CL (receives BTCH#C, SDATEC, VDATEC, INNBRC).
- Job name: SPM933CL.
- After submission, MSGJOBQ confirms the job.

### BR-05: Exit Without Processing
- If the user cancels (KEY1 = 'KA'), the function exits without submitting.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation check |
| SPM913 | Selection screen (SDATE, VDATE, BTCH#, run schedule) |
| SPM933CL | Batch GIRO payment update CLP |
| MENU16 (8228) | Retrieves batch queue name |
| MSGJOBQ | Job queue confirmation |

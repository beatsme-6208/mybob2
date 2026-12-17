# Business Rules Wiki -- Students With No GIRO or Deposit Listing

**Program:** SST805 / SST805CL
**Module:** School Payment Management
**Menu Title:** Students With No GIRO or Deposit Listing

---

## Overview

This function produces a listing of students who have neither a GIRO arrangement nor a deposit payment on record. The user enters a reference date, school number, and institution number. The batch job SST806JQ is submitted immediately. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).

### BR-02: Selection Parameters
- REQDTE: Reference date (8-digit) for the listing.
- SCHNO: School number (3-digit) entered by the user.
- INNUMB: Institution number (5-digit) entered by the user.
- These scope the report to the desired school/institution combination.

### BR-03: Immediate Batch Submission
- After the user confirms, SST806JQ is submitted immediately as job SST806JQ.
- Receives REQDTC, SCHNOC, INNUMC.
- MSGJOBQ confirms the job.

### BR-04: Exit Without Printing
- If the user cancels (KEY1 = 'KA'), no job is submitted.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | Authorisation |
| SST805 | Selection screen (REQDTE, SCHNO, INNUMB) |
| SST806JQ | Batch listing |
| MENU16 (8228) | Batch queue |
| MSGJOBQ | Confirmation |

# Business Rules Wiki -- GIRO Applications Submission Check List

**Program:** SPM771 / SPM771CL
**Module:** School Payment Management
**Menu Title:** GIRO Applications Submission Check List

---

## Overview

This function produces a check list of GIRO applications submitted to the bank for a specific period (PDMY = period date YYYYMM). The user selects the period and a choice code. The background job SPM772CL is submitted immediately. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).

### BR-02: Selection Parameters
- The user enters a period date (PDMY, format YYYYMM) to identify the submission period.
- A choice code (CHOICE) is also specified to control report scope.
- The school number (INNBR) scopes the listing to the user's school.

### BR-03: Immediate Batch Submission (No Scheduling)
- After the user confirms, the batch job SPM772CL is submitted immediately.
- Batch queue retrieved from MENU16 option 8228.
- Job name: SPM772CL.

### BR-04: Exit Without Printing
- If the user cancels (KEY1 = 'KA'), no job is submitted.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation |
| SPM771 | Selection screen (period date, choice) |
| SPM772CL | Batch GIRO submission check list |
| MENU16 (8228) | Batch queue |
| MSGJOBQ | Job queue confirmation |

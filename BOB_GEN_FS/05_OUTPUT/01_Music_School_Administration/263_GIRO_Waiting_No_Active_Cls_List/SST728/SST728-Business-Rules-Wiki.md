# Business Rules Wiki -- GIRO Waiting With No Active Class Listing

**Program:** SST728 / SST728CL
**Module:** School Payment Management
**Menu Title:** GIRO Waiting With No Active Class Listing

---

## Overview

This function produces a report of students in the GIRO waiting queue who have no active class. The user selects a school strand (STR) and the report is submitted as a background job immediately. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).
- The batch queue is retrieved from MENU16 option 8228 before the selection screen is displayed.

### BR-02: Selection Parameters
- The user enters a school strand number (STR) and implicitly the school number (INNBR from auth).
- The STR parameter identifies a school sub-grouping for the report.

### BR-03: Immediate Batch Submission
- After the user confirms, SST730JQ is submitted immediately as job SST730.
- Receives INNBRC and STRC.
- MSGJOBQ confirms with job name 'SST730'.

### BR-04: Exit Without Printing
- If the user cancels (KEY = 'KA'), no job is submitted.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | Authorisation |
| SST728 | Selection screen (STR) |
| SST730JQ | Batch report (job name SST730) |
| MENU16 (8228) | Batch queue |
| MSGJOBQ | Confirmation |

# Business Rules Wiki -- eDDA Confirmed By School Listing

**Program:** SPM892 / SPM892CL
**Module:** School Payment Management
**Menu Title:** eDDA Confirmed By School Listing

---

## Overview

This function produces a printed listing of eDDA (electronic Direct Debit Authorisation) records confirmed by the school for a specific period. The user enters the period date and optional schedule. The report is submitted as a background batch job. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).

### BR-02: Selection Parameters
- The user enters a period date (PDMY, format YYYYMM) and optional schedule.
- The school number (INNBR) scopes the listing to the user's school.

### BR-03: Scheduled or Immediate Submission
- If both Run Date and Run Time are non-zero, the job runs at the scheduled time; otherwise immediately.
- Batch queue retrieved from MENU16 option 8228.
- Batch program: SPM893JQ (receives INNBRC and PDMYC).
- Job name: SPM893JQ.

### BR-04: Exit Without Printing
- If the user cancels (KEY1 = 'KA'), no job is submitted.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation |
| SPM892 | Selection screen (PDMY, schedule) |
| SPM893JQ | Batch eDDA confirmed listing |
| MENU16 (8228) | Batch queue |
| MSGJOBQ | Job queue confirmation |

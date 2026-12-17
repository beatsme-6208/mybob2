# Business Rules Wiki -- GIRO Applications Waiting Listing

**Program:** SPM777 / SPM777CL
**Module:** School Payment Management
**Menu Title:** GIRO Applications Waiting Listing

---

## Overview

This function produces a printed listing of GIRO applications in the waiting queue for a school, filtered by date range and status. The user enters the selection criteria and a background job generates the report immediately (no scheduling). Access requires authorisation.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).

### BR-02: Selection Parameters
- The user enters a From Date (FRDTE) and To Date (TODTE) to define the date range.
- A status filter (STATUS) and a choice code (CHOICE) are also specified.
- The school number (INNBR) scopes the listing to the user's school.

### BR-03: Immediate Batch Submission (No Scheduling)
- After the user confirms, the batch job SPM778CL is submitted immediately with no scheduling option.
- Batch queue retrieved from MENU16 option 8228.
- Job name: SPM778CL.

### BR-04: Exit Without Printing
- If the user cancels (KEY1 = 'KA'), no job is submitted.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation |
| SPM777 | Selection screen (date range, status, choice) |
| SPM778CL | Batch GIRO applications waiting listing |
| MENU16 (8228) | Batch queue |
| MSGJOBQ | Job queue confirmation |

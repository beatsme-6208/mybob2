# Business Rules Wiki -- GIRO Submission Detail Listing

**Program:** SPM925 / SPM925CL
**Module:** School Payment Management
**Menu Title:** GIRO Submission Detail Listing

---

## Overview

This function produces a detailed listing of a GIRO submission batch. The user enters a batch number and submission date. The report is submitted as a background job immediately. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control -- SGM580, SCH, minimum level 1.

### BR-02: Selection -- Batch number (BTCH#) and submission date (SDATE) entered by the user.

### BR-03: Batch Submission -- SPM926 submitted immediately as job SPM926; MENU16 opt 8228 for queue.

### BR-04: Exit -- KEY1 = 'KA' exits without submitting.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | Authorisation |
| SPM925 | Selection screen (BTCH#, SDATE) |
| SPM926 | Batch GIRO submission detail listing |
| MENU16 (8228) | Batch queue |
| MSGJOBQ | Confirmation |

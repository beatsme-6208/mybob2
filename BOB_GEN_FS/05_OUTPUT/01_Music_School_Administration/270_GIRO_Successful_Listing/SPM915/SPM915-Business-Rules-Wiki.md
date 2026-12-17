# Business Rules Wiki -- GIRO Successful Listing

**Program:** SPM915 / SPM915CL
**Module:** School Payment Management
**Menu Title:** GIRO Successful Listing

---

## Overview

This function produces a listing of successful GIRO payments for a batch. The user enters the batch number and submission date. The report is submitted as background job SPM914 immediately. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control -- SGM580, SCH, minimum level 1.
### BR-02: Selection -- Batch number (BTCH#) and submission date (SDATE).
### BR-03: Batch Submission -- SPM914 submitted immediately as job SPM914; MENU16 opt 8228 for queue.
### BR-04: Exit -- KEY1 = 'KA' exits without submitting.

---

## Dependencies

SGM580 (auth), SPM915 (selection), SPM914 (batch successful GIRO listing), MENU16 opt 8228, MSGJOBQ.

# Business Rules Wiki -- Print eDDA Payment Costing Summary

**Program:** SPM896 / SPM896CL
**Module:** School Payment Management
**Menu Title:** Print eDDA Payment Costing Summary

---

## Overview

This function produces a costing summary of eDDA payments for a date range. The user enters From Date and To Date. The report is submitted immediately as SPM896JQ. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control -- SGM580, SCH, minimum level 1.
### BR-02: Selection -- From Date (FRDAT1) and To Date (TODAT1) in DD/MM/YYYY format.
### BR-03: Batch Submission -- SPM896JQ submitted immediately as job SPM896JQ; MENU16 opt 8228 for queue. MSGJOBQ confirmation uses 'SPM896' (not 'SPM896JQ').
### BR-04: Exit -- KEY1 = 'KA' exits without submitting.

---

## Dependencies

SGM580 (auth), SPM896 (selection), SPM896JQ (batch costing summary), MENU16 opt 8228, MSGJOBQ.

# Business Rules Wiki -- GIRO Payment Rejection Listing

**Program:** SPM916 / SPM916CL
**Module:** School Payment Management
**Menu Title:** GIRO Payment Rejection Listing

---

## Overview

This function produces a listing of GIRO payment rejections for a school, filtered by schedule date, value date, strand, and batch number. The report is submitted as a background job immediately. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control -- SGM580, SCH, minimum level 1.

### BR-02: Selection -- School number (INNBR from auth), schedule date (SCHDTE), value date (VALUED), strand (STRNO), batch number (BTCH#).

### BR-03: Batch Submission -- SPM917 submitted immediately as job SPM917; MENU16 opt 8228 for queue.

### BR-04: Exit -- KEY1 = 'KA' exits without submitting.

---

## Dependencies

SGM580 (auth), SPM916 (selection), SPM917 (batch listing), MENU16 opt 8228, MSGJOBQ.

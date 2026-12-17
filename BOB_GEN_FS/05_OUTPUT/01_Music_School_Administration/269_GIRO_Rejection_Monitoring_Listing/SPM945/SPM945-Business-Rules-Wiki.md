# Business Rules Wiki -- GIRO Payment Rejection Monitoring Listing

**Program:** SPM945 / SPM945CL
**Module:** School Payment Management
**Menu Title:** GIRO Payment Rejection Monitoring Listing

---

## Overview

This function monitors GIRO payment rejection trends for a school over a specified batch, with optional scheduling. The report is submitted as a background job (SPM944JQ). Access requires authorisation.

---

## Business Rules

### BR-01: Access Control -- SGM580, SCH, minimum level 1.
### BR-02: Selection -- School number (INNBR from auth) and batch number (BTCH#). Optional Run Date/Time for scheduling.
### BR-03: Scheduled or Immediate -- SPM944JQ submitted as SPM944JQ; scheduled if XRUNDT/XRUNTM non-zero, else immediate. MENU16 opt 8228 for queue.
### BR-04: Exit -- KEY1 = 'KA' exits without submitting.

---

## Dependencies

SGM580 (auth), SPM945 (selection), SPM944JQ (batch monitoring listing), MENU16 opt 8228, MSGJOBQ.

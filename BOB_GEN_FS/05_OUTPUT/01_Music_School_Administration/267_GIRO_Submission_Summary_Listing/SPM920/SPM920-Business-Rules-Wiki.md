# Business Rules Wiki -- GIRO Submission Summary Listing

**Program:** SPM920 / SPM920CL
**Module:** School Payment Management
**Menu Title:** GIRO Submission Summary Listing

---

## Overview

This function produces a summary listing of a GIRO submission batch, using a temporary work file (WRKDBA) for session isolation. The user enters a batch number and submission date. The batch job SPM921CL is submitted immediately. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control -- SGM580, SCH, minimum level 1.

### BR-02: Selection -- Batch number (BTCH#) and submission date (SDATE) entered by the user.

### BR-03: Work File Allocation -- MBRGET/ADDMBR/ADDLFMBR allocate a WRKDBA member. The CLP also registers a logical file member (WRKDBAL1). The member name (MBR) is passed to SPM921CL.

### BR-04: Batch Submission -- SPM921CL submitted immediately as job SPM921CL; MENU16 opt 8228 for queue.

### BR-05: Exit -- KEY1 = 'KA' exits without submitting. END1 label removes WRKDBA override and releases WRKDBAL1 member via ZAPMBR.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | Authorisation |
| SPM920 | Selection screen (BTCH#, SDATE) |
| MBRGET / ADDMBR / ADDLFMBR | Work file allocation |
| ZAPMBR | Work file release |
| SPM921CL | Batch GIRO submission summary |
| MENU16 (8228) | Batch queue |
| WRKDBA / WRKDBAL1 | Work files |

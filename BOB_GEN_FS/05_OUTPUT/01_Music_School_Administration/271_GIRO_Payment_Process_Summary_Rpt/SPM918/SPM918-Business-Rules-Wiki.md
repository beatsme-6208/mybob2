# Business Rules Wiki -- GIRO Payment Process Summary Report

**Program:** SPM918 / SPM918CL
**Module:** School Payment Management
**Menu Title:** GIRO Payment Process Summary Report

---

## Overview

This function produces a process summary report for a GIRO payment batch, using a temporary work file (WRKDBA / WRKDBAL1) for session isolation. The report is submitted as background CLP SPM919CL immediately. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control -- SGM580, SCH, minimum level 1.
### BR-02: Selection -- Batch number (BTCH#) and submission date (SDATE).
### BR-03: Work File -- MBRGET/ADDMBR/ADDLFMBR allocate WRKDBA member (also WRKDBAL1 logical file member). MBR name passed to SPM919CL.
### BR-04: Batch Submission -- SPM919CL submitted immediately as job SPM919CL; MENU16 opt 8228 for queue.
### BR-05: Exit -- KEY1 = 'KA' exits without submitting.

---

## Dependencies

SGM580 (auth), SPM918 (selection), MBRGET/ADDMBR/ADDLFMBR (work file), ZAPMBR (release), SPM919CL (batch report), MENU16 opt 8228, WRKDBA/WRKDBAL1.

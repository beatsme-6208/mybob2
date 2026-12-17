# Business Rules Wiki -- Batch Upload eDDA From IDEAL

**Program:** SPM887 / SPM887CL
**Module:** School Payment Management
**Menu Title:** Batch Upload eDDA From IDEAL
**Written:** 10 Oct 2005

---

## Overview

This function allows school payment staff to process the return file from IDEAL (the bank's eDDA electronic direct debit authorisation system). The user enters the eDDA creation date from the IDEAL return file, and the system processes the uploaded data. No authorisation check is performed.

---

## Business Rules

### BR-01: No Access Restriction
- This function does not perform a user authorisation check.
- Access is controlled by menu-level authority only.

### BR-02: eDDA Creation Date Input
- The user enters the eDDA creation date (IDATE, 8 digits) corresponding to the IDEAL return file being processed.
- This date identifies which batch of eDDA records to upload and process.

### BR-03: Interactive Processing
- The processing program SPM887 receives the creation date and a cancellation code.
- If the user cancels at the screen, the function exits without processing.
- No batch job is submitted; processing is handled directly by SPM887.

### BR-04: Minimal CLP
- SPM887CL is a minimal CLP that declares IDATE, IDATEC, and CANCOD, then calls SPM887 and exits.
- The MENU16 batch queue variables are declared in the CLP but are unused — the program does not submit a batch job.

---

## Dependencies

| Component | Role |
|---|---|
| SPM887 | Interactive eDDA upload processing program |

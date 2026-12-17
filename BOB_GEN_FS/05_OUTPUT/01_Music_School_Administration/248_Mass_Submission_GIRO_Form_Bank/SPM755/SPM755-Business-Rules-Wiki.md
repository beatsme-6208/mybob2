# Business Rules Wiki -- Mass Submission of GIRO Forms to Bank

**Program:** SPM755 / SPM755CL
**Module:** School Payment Management
**Menu Title:** Mass Submission of GIRO Forms to Bank

---

## Overview

This function allows authorised school payment staff to initiate a mass submission of GIRO forms to the bank for a school. All GIRO applications in the waiting account that are ready for submission are processed in bulk through the interactive maintenance program SPM755.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users.
- The system validates the user against the School Payment Management (SPM) security table using program SGM580 with a minimum access level of 1.
- If the user is not authorised, the function terminates immediately.

### BR-02: School-Scoped Submission
- The school number (INNBR) returned by the authorisation check is passed directly to the submission program SPM755.
- Only GIRO applications belonging to the user's authorised school are included in the mass submission.

### BR-03: Interactive Mass Submission
- The submission program SPM755 provides an interactive screen for reviewing and confirming the mass GIRO submission.
- Users can review the pending GIRO forms before confirming the submission to the bank.
- No batch job is submitted from the CLP; all processing is handled within SPM755.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation check |
| SPM755 | Interactive mass GIRO submission program |

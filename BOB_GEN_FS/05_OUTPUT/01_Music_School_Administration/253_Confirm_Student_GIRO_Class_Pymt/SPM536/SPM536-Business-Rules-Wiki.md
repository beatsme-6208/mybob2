# Business Rules Wiki -- Confirm Student GIRO Class Payment

**Program:** SPM536 / SPM536CL
**Module:** School Payment Management
**Menu Title:** Confirm Student GIRO Class Payment

---

## Overview

This function allows authorised school payment staff to confirm GIRO class payment records for students. The confirmation links the student's GIRO account to class fee deductions.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).
- Unauthorised users are denied access immediately.

### BR-02: School-Scoped Confirmation
- The school number (INNBR) from authorisation is passed to SPM536.
- Confirmation is restricted to the user's authorised school.

### BR-03: Interactive Processing
- SPM536 provides an interactive interface for confirming student GIRO class payment records.
- No batch job is submitted.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation check |
| SPM536 | Interactive GIRO class payment confirmation |

# Business Rules Wiki -- Student Electronic Payment Maintenance

**Program:** SPM529 / SPM529CL
**Module:** School Payment Management
**Menu Title:** Student Electronic Payment Maintenance

---

## Overview

This function allows authorised school payment staff to maintain student electronic payment records. The user accesses a maintenance screen scoped to their school to manage electronic payment details for individual students.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).
- Unauthorised users are denied access immediately.

### BR-02: School-Scoped Maintenance
- The school number (INNBR) from authorisation is passed to SPM529.
- All maintenance is restricted to the user's authorised school.

### BR-03: Interactive Processing
- SPM529 provides a single-screen interactive interface for managing student electronic payment records.
- No batch job is submitted.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation check |
| SPM529 | Interactive student electronic payment maintenance screen |

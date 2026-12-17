# Business Rules Wiki -- GIRO Schedule Date Table

**Program:** SPM500 / SPM500CL
**Module:** School Payment Management
**Menu Title:** GIRO Schedule Date Table

---

## Overview

This function provides maintenance access to the GIRO schedule date table, which defines the dates on which GIRO deductions are submitted to the bank. Authorised school staff can add, change, or delete GIRO schedule date entries through the interactive maintenance program.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users.
- The system validates the user against the School Payment Management (SPM) security table using program SGM580 with a minimum access level of 1.
- If the user is not authorised, the function terminates immediately.

### BR-02: School-Scoped Maintenance
- The school number (INNBR) returned by the authorisation check is passed directly to the maintenance program SPM500.
- The maintenance program operates within the scope of the user's authorised school.

### BR-03: Interactive Maintenance
- The maintenance program SPM500 provides an interactive screen for managing GIRO schedule date entries.
- Users can view, add, change, or delete schedule dates within their school's scope.
- No batch job is submitted; all processing is interactive.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation check |
| SPM500 | Interactive GIRO schedule date maintenance program |

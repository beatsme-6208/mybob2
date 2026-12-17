# Business Rules Wiki -- GIRO Account Confirmation

**Program:** SPM745 / SPM745CL
**Module:** School Payment Management
**Menu Title:** GIRO Account Confirmation

---

## Overview

This function allows authorised school payment staff to confirm GIRO account applications for students. The user reviews pending GIRO account applications in a subfile and confirms each one for processing. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users.
- The system validates the user via SGM580 with a minimum access level of 1 (module: SCH).
- If not authorised, the function terminates immediately.

### BR-02: School-Scoped Processing
- The school number (INNBR) from authorisation is passed to SPM745.
- The confirmation function operates within the user's authorised school only.

### BR-03: Interactive Confirmation
- SPM745 displays pending GIRO account applications in a subfile format for review and confirmation.
- No batch job is submitted from the CLP; all processing is handled interactively within SPM745.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation check |
| SPM745 | Interactive GIRO account confirmation (subfile) |
